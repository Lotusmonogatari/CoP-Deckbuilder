class_name RunStance
extends RefCounted
## A bill level's stance (BillStance, 2026-10-18) and the laws a won vote writes, moved out of GameState.gd on 2026-12-23 (phase 3 of
## design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed. Pure rules stay in BillStance, LawEffects
## and friends (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## The Floor Vote bill the level in progress votes on ({} when it has none).
static func level_bill(gs: Node) -> Dictionary:
	if gs.level_runner == null:
		return {}
	return RunAmendment.bill_in_force(gs, DataDB.get_floor_vote(str(gs.level_runner.level.get("level_id", ""))))


## Records the lean picked on the Level Intro screen. Ignored for a bill with
## nobody on either side to hear it.
static func set_bill_lean(gs: Node, bill_id: String, lean: String) -> void:
	if bill_id.is_empty() or not BillStance.is_lean(lean):
		return
	gs.bill_stance = {"bill_id": bill_id, "lean": lean, "cost": {}, "voted": false}
	RunStaffBills.on_lean(gs, bill_id, lean)
	# A topic level draws its rooms' opponents again, now leaning toward the side against the player (BattleSetup.reseat_for_stance).
	if bill_id.begins_with(DataDB.TOPIC_PREFIX) and gs.level_runner != null:
		BattleSetup.reseat_for_stance(gs.level_runner.level, gs.level_runner.stages)
	# A whip fight that plays only against the party's line is decided by the lean just taken (Plays If, 2026-12-15).
	RunScenes.skip_unplayed_stages(gs)


static func stance_lean(gs: Node) -> String:
	return str(gs.bill_stance.get("lean", ""))


## { "supporters": [...], "opponents": [...] } for the stance's bill. Party
## Bodies are left out: they follow your party, not the bill's Law Effects.
static func stance_sides(gs: Node) -> Dictionary:
	if gs.bill_stance.is_empty():
		return {"supporters": [], "opponents": []}
	var bill: Dictionary = DataDB.get_subject(str(gs.bill_stance.get("bill_id", "")))
	return BillStance.sides(bill, DataDB.law_effects, _party_tier_booster_ids(gs))


static func _party_tier_booster_ids(gs: Node) -> Array:
	var ids: Array = []
	for booster: Dictionary in DataDB.boosters:
		if str(booster.get("tier", "")) == "Party":
			ids.append(str(booster.get("booster_id", "")))
	return ids


## The Balance numbers BillStance.vote() reads. Once an amendment is tabled the vote moves organizations less; once it has carried, neither
## a vote nor a switch of sides moves them further than its Balance number (2026-12-23, Cameron).
static func stance_config(gs: Node) -> Dictionary:
	var balance := DataDB.balance
	var cfg := {
		"vote_delta": int(balance.get("stance_vote_delta", 0)),
		"abandoned_penalty": int(balance.get("stance_flip_abandoned_penalty", balance.get("stance_vote_delta", 0))),
		"recovery_percent": int(balance.get("stance_flip_recovery_percent", 0)),
		"party_away": int(balance.get("stance_flip_party_support_away", 0)),
		"party_toward": int(balance.get("stance_flip_party_support_toward", 0)),
	}
	cfg["vote_delta"] = RunAmendment.org_move(gs, int(cfg["vote_delta"]))
	if RunAmendment.state(gs) == Amendment.CARRIED:
		cfg["abandoned_penalty"] = RunAmendment.org_move(gs, int(cfg["abandoned_penalty"]))
		cfg["recovery_percent"] = 0
	return cfg


## A stage's booster tally with the rhetoric rule applied: answers that would
## please an organization on the side against your lean count for less. A copy;
## the same tally the Outcome panel and the preview read.
## The organisations whose backing the player owns (each owned modifier's
## trigger organisations). Their tastes in rhetoric show on the battle screen.
static func backed_booster_ids(gs: Node) -> Array[String]:
	var out: Array[String] = []
	for mod_id: String in gs.owned_modifiers:
		for booster_id: String in (DataDB.get_modifier(mod_id).get("trigger_booster_ids", []) as Array):
			if not out.has(booster_id):
				out.append(booster_id)
	return out


static func stance_adjust_tally(gs: Node, tally: Dictionary) -> Dictionary:
	var lean := stance_lean(gs)
	if lean.is_empty() or tally.is_empty():
		return tally
	return BillStance.adjust_tally(tally, BillStance.other_side(stance_sides(gs), lean),
		Levers.whole("stance_other_side_please_percent"))


static func _stance_bill_name(gs: Node) -> String:
	return str(DataDB.get_subject(str(gs.bill_stance.get("bill_id", ""))).get("bill_name", ""))


## Winning a Combat stage in a bill level: the side against your lean loses,
## your own side gains. What the far side lost is remembered, because a switch
## at the vote can win a quarter of it back.
static func _apply_stance_win_drift(gs: Node) -> void:
	var lean := stance_lean(gs)
	if lean.is_empty():
		return
	var drift := BillStance.win_drift(stance_sides(gs), lean, RunAmendment.org_move(gs, Levers.whole("stance_win_drift")))
	var cost: Dictionary = gs.bill_stance.get("cost", {})
	for id: String in drift:
		var delta := int(drift[id])
		RunMeta._under_cause(gs, Text.say("record.cause_stance_drift", {"bill": _stance_bill_name(gs)}),
			func() -> void: RunMeta._apply_booster_delta(gs, id, delta))
		if delta < 0:
			cost[id] = int(cost.get(id, 0)) - delta
	gs.bill_stance["cost"] = cost


## Your own vote on the stance's bill: moves its supporters and opponents, and
## prices a switch (the side you leave loses more, the side you join wins a
## little back, Party support moves). Returns BillStance.vote()'s result, or {}
## when there is no stance or it was already applied.
static func apply_stance_vote(gs: Node, choice: String) -> Dictionary:
	if gs.bill_stance.is_empty() or bool(gs.bill_stance.get("voted", false)):
		return {}
	gs.bill_stance["voted"] = true
	var result := preview_stance_vote(gs, choice)
	var bill: Dictionary = DataDB.floor_votes.get(str(gs.bill_stance.get("bill_id", "")), {})
	var vote_cause := Text.say("record.cause_stance_switch" if bool(result.get("flip", false))
		else "record.cause_stance_vote", {"bill": str(bill.get("bill_name", ""))})
	for id: String in (result["deltas"] as Dictionary):
		var moved := int((result["deltas"] as Dictionary)[id])
		if moved == 0:
			continue
		RunMeta._under_cause(gs, vote_cause, func() -> void: RunMeta._apply_booster_delta(gs, id, moved))
	var party_delta := int(result["party_delta"])
	if party_delta != 0:
		RunParties.apply_floor_vote_favorability(gs, {str(DataDB.player.get("party", "")): party_delta},
			Text.say("record.cause_stance_switch", {"bill": str(bill.get("bill_name", ""))}))
	RunStaffBills.on_vote(gs, str(gs.bill_stance.get("bill_id", "")), choice)
	# Kept on the bill's statute entry so Your Record can show what the vote
	# itself moved, next to what the outcome did (2026-11-04, Cameron).
	for law: Dictionary in gs.statute_book:
		if str(law.get("bill_id", "")) == str(gs.bill_stance.get("bill_id", "")):
			law["vote_effects"] = (result["deltas"] as Dictionary).duplicate()
	return result


## What voting `choice` would do under the current stance, without doing it
## (the vote screen's preview and apply_stance_vote() share this). { } with no
## stance.
static func preview_stance_vote(gs: Node, choice: String) -> Dictionary:
	if gs.bill_stance.is_empty():
		return {}
	var bill_id := str(gs.bill_stance.get("bill_id", ""))
	var bill := RunAmendment.bill_in_force(gs, DataDB.floor_votes.get(bill_id, {}))
	var own: String = RunParties.own_party_id(gs)
	var disposition := ""
	for position: Dictionary in bill.get("positions", []):
		if str(position.get("party_id", "")) == own:
			disposition = str(position.get("disposition", ""))
	var result := BillStance.vote(stance_sides(gs), stance_lean(gs), choice,
		gs.bill_stance.get("cost", {}), disposition, stance_config(gs))
	result["bill_id"] = bill_id
	return result


## What winning a Combat stage would do to the stance's stakeholders, for the
## Outcome panel. { } with no stance.
static func stance_drift_preview(gs: Node) -> Dictionary:
	var lean := stance_lean(gs)
	if lean.is_empty():
		return {}
	return BillStance.win_drift(stance_sides(gs), lean, RunAmendment.org_move(gs, Levers.whole("stance_win_drift")))


## What LawGate reads: { bill_id: { "result", "day" } } for every decided bill (After Law cells on scenes, events and levels).
static func law_facts(gs: Node) -> Dictionary:
	return StatuteBook.law_facts(StatuteBook.standing(gs.statute_book))


## bill_id -> "passed"/"failed", for Office Notices and the Ticker.
static func law_statuses(gs: Node) -> Dictionary:
	return StatuteBook.status_map(StatuteBook.standing(gs.statute_book))


## Applies Law Effects rows: their Effects cell through the same reward path
## shop items and visitors use (boosters, segments, modifiers, items), and
## their meta and XP columns as rewards, so Your Record shows the change.
static func _apply_law_effect_rows(gs: Node, rows: Array) -> void:
	for row: Dictionary in rows:
		var effects: Variant = row.get("effects")
		if effects is Array:
			RunMeta._apply_reward_entries(gs, effects)
		for change: Variant in (row["bar_effects"] if row.get("bar_effects") is Array else []):
			var bar_id := str((change as Dictionary).get("target", ""))
			var moved := RunBars.move(gs, bar_id, SafeNum.to_int((change as Dictionary).get("delta")), RunBars.WHY_LAW, str(row.get("bill_id", "")))
			if moved != 0:
				gs.last_law_lines.append(RunBars.change_line(bar_id, moved))
		var deltas := StatuteBook.meta_deltas(row)
		var bill_id := str(row.get("bill_id", ""))
		gs._cause = Text.say("record.cause_law", {"bill": str(
			DataDB.floor_votes.get(bill_id, {}).get("bill_name", bill_id))})
		for name: String in deltas:
			RunMeta._apply_meta_reward(gs, name, int(deltas[name]))
		gs._cause = ""
		RunMeta._move_xp(gs, StatuteBook.xp_delta(row))
		var fund_delta := StatuteBook.campaign_fund_delta(row)
		if fund_delta > 0:
			gs.campaign_fund = int(CampaignOffice.fund_after_income(gs.campaign_fund, fund_delta)["fund"])
		elif fund_delta < 0:
			gs.campaign_fund = maxi(0, gs.campaign_fund + fund_delta)
		var staff_delta := StatuteBook.staff_loyalty_delta(row)
		if staff_delta != 0:
			RunStaffBills.on_law(gs, bill_id, StatuteBook.staff_loyalty_who(row), staff_delta)


## Every segment favorability change goes through here, clamped 0-100
## (segments.json carries no range of its own).
static func _apply_segment_delta(gs: Node, segment_id: String, delta: int) -> void:
	if delta == 0:
		return
	var before := int(gs.segment_favorability.get(segment_id, 50))
	var after := clampi(before + delta, 0, 100)
	gs.segment_favorability[segment_id] = after
	if after != before:
		gs.last_segment_change[segment_id] = int(gs.last_segment_change.get(segment_id, 0)) + (after - before)


## A target_delta_list entry's delta, resolved to a real number: null is no
## magnitude (0), a plain number passes through, and a {"min","max"} range is
## rolled — unseeded, the same as every other range roll in the game
## (_roll_range() itself, BattleSetup._opponent_count()).
static func _resolve_delta(gs: Node, delta: Variant) -> int:
	if delta is Dictionary and (delta as Dictionary).has("min"):
		return RunMeta._roll_range(gs, delta)
	if delta == null:
		return 0
	return int(delta)

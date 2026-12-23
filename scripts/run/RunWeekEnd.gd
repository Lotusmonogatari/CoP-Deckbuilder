class_name RunWeekEnd
extends RefCounted
## What a week's end does to the run (dues, awareness start bonus, training coupons, and the decay of Political Capital, Party support, awareness and standing).
## Moved out of GameState.gd on 2026-12-23 (phase 5 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in WeekEnd, MetaRules and friends (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## What the awareness effects take off the base dues (National Awareness at 80
## or more). Filled in with the Awareness Effects tab; nothing yet.
static func _dues_reduction(gs: Node) -> int:
	return AwarenessEffects.dues_reduction(DataDB.awareness_effects, gs.awareness)


## Starting support a room gets from awareness (State rows), for BattleSetup.
static func awareness_start_bonus(gs: Node, stage_id: String) -> int:
	return AwarenessEffects.stage_start_bonus(DataDB.awareness_effects, gs.awareness, stage_id)


static func _apply_awareness_week_end(gs: Node) -> Array[String]:
	var lines: Array[String] = []
	gs.awareness_standing_report = []
	var result := AwarenessEffects.week_end(DataDB.awareness_effects, gs.awareness, gs.awareness_streaks, RunCapital._month_key(gs), gs.awareness_paid_months)
	gs.awareness_streaks = result["streaks"]
	for paid: Variant in result["monthly"]:
		gs.awareness_paid_months[str(paid)] = RunCapital._month_key(gs)
	for entry: Dictionary in result["applied"]:
		var effect: Dictionary = entry["effect"]
		var amount := int(entry["amount"])
		match str(effect.get("effect_type", "")):
			AwarenessEffects.STANDING_CHANGE:
				var names: Array[String] = []
				for id: String in _awareness_standing_targets(gs, effect):
					RunMeta._under_cause(gs, Text.say("record.cause_awareness"),
						func() -> void: RunMeta._apply_booster_delta(gs, id, amount))
					names.append(str(DataDB.get_booster(id).get("name_en", id)))
				if not names.is_empty():
					var standing_line := Text.say("awareness.week_standing",
						{"names": ", ".join(PackedStringArray(names)), "count": amount})
					lines.append(standing_line)
					gs.awareness_standing_report.append({"amount": amount, "ids": _awareness_standing_targets(gs, effect), "line": standing_line})
			AwarenessEffects.XP_CHANGE:
				RunMeta._move_xp(gs, amount)
				lines.append(Text.say("awareness.week_xp", {"count": amount}))
			AwarenessEffects.FREE_TRAINING_COUPON:
				if _give_training_coupons(gs, amount):
					lines.append(Text.say("awareness.week_coupon"))
	return lines


## The organization ids a STANDING_CHANGE row hits: named ids, or every
## organization of a tier ("TIER:National").
static func _awareness_standing_targets(gs: Node, effect: Dictionary) -> Array[String]:
	var found: Array[String] = []
	for target: String in AwarenessEffects.targets_of(effect):
		if target.begins_with("TIER:"):
			for booster: Dictionary in DataDB.boosters:
				if str(booster.get("tier", "")) == target.substr(5):
					found.append(str(booster.get("booster_id", "")))
		else:
			found.append(target)
	return found


## Adds Training Session Coupons (Rules: training_coupon_item) up to the item's own stack cap.
static func _give_training_coupons(gs: Node, count: int) -> bool:
	var coupon := str(DataDB.get_rule("training_coupon_item", ""))
	var item := DataDB.get_shop_item(coupon)
	if item.is_empty() or count <= 0:
		return false
	var cap := int(item.get("stack_cap", 5)) if item.get("stack_cap") != null else 5
	var before := int(gs.inventory.get(coupon, 0))
	gs.inventory[coupon] = mini(cap, before + count)
	return int(gs.inventory[coupon]) > before


## What the party is owed at this week's end: { week_dues, owed (carried),
## total, funds }. Shown above the week button.
static func dues_preview(gs: Node) -> Dictionary:
	var cfg := PartyDues.settings(DataDB.balance, RunMeta.funds_limit(gs))
	var week_dues := PartyDues.week_dues(cfg, int(gs.meta.get("Party support", 0)),
		gs.week_funds_earned, _dues_reduction(gs))
	# The first weeks of a run owe nothing (Balance "Dues Holiday Weeks"; Campaign Pressure sets it).
	if Difficulty.dues_holiday(int(gs.calendar.get("week", 0)), Levers.whole("dues_holiday_weeks")):
		week_dues = 0
	return {"week_dues": week_dues, "owed": gs.dues_balance, "total": week_dues + gs.dues_balance,
		"funds": int(gs.meta.get("Funds", 0))}


## What going home will cost and pay (panel P4, 2026-11-17), worked out with the very
## functions that settle the week (PartyDues.settle and overdue_penalties and party_backings,
## StaffLoyalty.pay_order and settle_wages), in the order go_home() uses them: dues first, then
## the confirmed staff day's Funds, then wages. Returns:
##   dues:   { base, share, earned, relief, week_dues, carried, total, paid, owed }
##   staff:  { wages, count, wages_paid, wages_missed, funds_before_wages }
##   funds:  { now, after }  (after dues, the confirmed staff day and wages)
##   short:  the Funds the dues fall short by (0 when they can be paid)
##   penalties: PartyDues.overdue_penalties for what stays owed ({} when nothing is owed)
##   withdrawn: names of the party's backings that would be withdrawn
static func week_end_preview(gs: Node) -> Dictionary:
	var cfg := PartyDues.settings(DataDB.balance, RunMeta.funds_limit(gs))
	var due := dues_preview(gs)
	var support := int(gs.meta.get("Party support", 0))
	var reduction := _dues_reduction(gs)
	var holiday := Difficulty.dues_holiday(int(gs.calendar.get("week", 0)), Levers.whole("dues_holiday_weeks"))
	var base_full := PartyDues.base_dues(cfg, support, 0)
	var base_after := PartyDues.base_dues(cfg, support, reduction)
	var share := maxi(0, PartyDues.week_dues(cfg, support, gs.week_funds_earned, reduction) - base_after)
	var settled := PartyDues.settle(int(due["total"]), int(due["funds"]))
	var penalties := PartyDues.overdue_penalties(cfg, int(settled["owed"]))
	var withdrawn: Array[String] = []
	if int(settled["owed"]) > 0:
		for mod_id: String in PartyDues.party_backings(gs.owned_modifiers, DataDB.modifiers, DataDB.boosters):
			withdrawn.append(str(DataDB.get_modifier(mod_id).get("name_en", mod_id)))
	# The confirmed staff day settles before wages and may move Funds.
	var staff_funds := 0
	if gs.staff_day_confirmed and not gs.staff_day_pool.is_empty() and not RunStaffPay.staff_members(gs).is_empty():
		staff_funds = int((RunStaffDay.staff_projection(gs)["meta"] as Dictionary).get("Funds", 0))
	var entries: Array = []
	for member: Dictionary in RunStaffPay.staff_members(gs):
		var id := str(member["staff_id"])
		entries.append({"staff_id": id, "name": str(DataDB.get_staff(id).get("name", id)), "primary": member["primary"],
			"loyalty": RunStaffPay.staff_loyalty_of(gs, id), "wage": RunStaffPay.staff_wage_of(gs, id), "raised": bool(gs.staff_raise_pay.get(id, false))})
	# The same functions the week end uses, in the same order (WeekPayments).
	var payments := WeekPayments.build(int(due["total"]), gs.dues_balance, int(due["funds"]), staff_funds, entries)
	var wage_result := {"spent": int(payments["wages_paid"]), "missed": payments["unpaid"]}
	var wages_total := int(payments["wages_total"])
	var funds_before_wages := int(due["funds"]) - int(settled["paid"]) + staff_funds
	return {
		"dues": {"base": 0 if holiday else base_after, "share": 0 if holiday else share, "earned": gs.week_funds_earned,
			"relief": 0 if holiday else base_full - base_after,
			"limit": int(cfg["max_per_week"]) if not holiday and PartyDues.is_capped(cfg, support, gs.week_funds_earned) else 0,
			"week_dues": int(due["week_dues"]), "carried": gs.dues_balance, "total": int(due["total"]),
			"paid": int(settled["paid"]), "owed": int(settled["owed"]), "holiday": holiday},
		"staff": {"wages": wages_total, "count": entries.size(), "wages_paid": int(wage_result["spent"]),
			"wages_missed": (wage_result["missed"] as Array).size(), "funds_before_wages": funds_before_wages},
		"funds": {"now": int(due["funds"]), "after": funds_before_wages - int(wage_result["spent"])},
		"short": int(settled["owed"]), "penalties": penalties, "withdrawn": withdrawn,
		"payments": payments,
	}


## Pays the party at the week's end with whatever Funds there are. Anything
## unpaid rolls over; an unpaid week costs Party support, withdraws the
## party's backings, and applies the scaled overdue penalties.
## Returns { week_dues, carried, total, paid, owed, penalized, withdrawn }.
static func _settle_dues(gs: Node) -> Dictionary:
	var cfg := PartyDues.settings(DataDB.balance, RunMeta.funds_limit(gs))
	var preview := dues_preview(gs)
	var settled := PartyDues.settle(int(preview["total"]), int(preview["funds"]))
	var report := {"week_dues": int(preview["week_dues"]), "carried": gs.dues_balance,
		"total": int(preview["total"]), "paid": int(settled["paid"]),
		"owed": int(settled["owed"]), "penalized": false, "withdrawn": []}
	var cause := Text.say("record.cause_dues")
	if int(settled["paid"]) > 0:
		# Paying the party is not "spending Funds" to the Standing Links.
		gs._links_suspended = true
		RunMeta._under_cause(gs, cause, func() -> void: RunMeta._apply_meta_reward(gs, "Funds", -int(settled["paid"])))
		gs._links_suspended = false
	gs.dues_balance = int(settled["owed"])
	gs.week_funds_earned = 0
	if gs.dues_balance <= 0:
		return report

	var penalties := PartyDues.overdue_penalties(cfg, gs.dues_balance)
	report["penalized"] = true
	report["penalties"] = penalties
	RunMeta._under_cause(gs, cause, func() -> void:
		RunMeta._apply_meta_reward(gs, "Party support", -int(penalties["party_support"]))
		RunMeta._apply_booster_delta(gs, str(DataDB.get_rule("party_dues_hq_organization", "")), -int(penalties["hq"]))
		RunMeta._apply_booster_delta(gs, str(DataDB.get_rule("party_dues_selection_organization", "")), -int(penalties["selection"])))
	var own_party := str(DataDB.player.get("party", ""))
	for party: Dictionary in DataDB.parties:
		var party_name := str(party.get("name", ""))
		if not party_name.is_empty() and party_name != own_party:
			RunParties._apply_party_delta(gs, party_name, int(penalties["other_parties"]))
	var withdrawn: Array = []
	for mod_id: String in PartyDues.party_backings(gs.owned_modifiers, DataDB.modifiers, DataDB.boosters):
		gs.owned_modifiers.erase(mod_id)
		gs.modifier_expires.erase(mod_id)
		withdrawn.append(str(DataDB.get_modifier(mod_id).get("name_en", mod_id)))
	report["withdrawn"] = withdrawn
	return report


## Decay at a week's end, in bigger steps (Week Decay Multiplier) because a
## week is about two and a half levels. Replaces the per-hour decay interval
## (Balance "Decay Interval", now 0).
static func _apply_week_decay(gs: Node) -> void:
	gs._decay_scale = maxf(0.0, Levers.num("week_decay_multiplier"))
	gs._decaying = true
	_apply_neglect_decay(gs)
	_apply_standing_decay(gs)
	_apply_meta_decay(gs)
	gs._decaying = false
	gs._decay_scale = 1.0
	gs.booster_moved_in_period = {}


## Neglect (2026-10-16, Cameron): at the end of a level, every organisation
## whose standing did not move at all this level (last_booster_change, which
## covers answers, visitors, items and laws alike) drifts `neglect_decay`
## points toward its own starting standing. Standing has to be maintained.
static func _apply_neglect_decay(gs: Node) -> void:
	var step := int(DataDB.booster_standing.get("neglect_decay", 0))
	if step <= 0:
		return
	step = maxi(1, roundi(step * gs._decay_scale))
	var default_start := int(DataDB.booster_standing.get("start", 30))
	var touched: Variant = gs.booster_moved_in_period.keys()
	for held: Variant in gs.decay_holds:
		if str(held).begins_with("org:"):
			touched.append(str(held).substr(4))   # a held organization does not drift either
	var starts := {}
	for booster: Dictionary in DataDB.boosters:
		var own_start: Variant = booster.get("starting_standing")
		starts[str(booster.get("booster_id"))] = default_start if own_start == null else int(own_start)
	for booster_id: String in gs.booster_standing.keys():
		if touched.has(booster_id):
			continue
		var now := int(gs.booster_standing[booster_id])
		var target := BoosterStanding.decayed(now, int(starts.get(booster_id, default_start)), step)
		if target != now:
			gs._links_suspended = true
			RunMeta._under_cause(gs, Text.say("record.cause_neglect"),
				func() -> void: RunMeta._apply_booster_delta(gs, booster_id, target - now))
			gs._links_suspended = false


## Meta values that carry a Decay Percent on the Sanban tab (Reputation and
## Constituency support today) settle back toward the protagonist's starting
## value by that percent of the distance (at least 1 point) at the end of
## every level (2026-10-18, balance audit: they sat at 100 from level 40).
static func _apply_meta_decay(gs: Node) -> void:
	var starts := BattleSetup.starting_meta_for(DataDB.player)
	for variable: Dictionary in DataDB.sanban:
		var percent: Variant = variable.get("decay_percent")
		if percent == null:
			continue
		var name := str(variable.get("name_en", ""))
		if gs.decay_holds.has("meter:" + name):
			continue
		var now := int(gs.meta.get(name, 0))
		var target := BoosterStanding.decayed_percent(now, int(starts.get(name, now)), float(percent) * gs._decay_scale)
		if target != now:
			gs._links_suspended = true
			gs._cause = Text.say("record.cause_decay")
			RunMeta._apply_meta_reward(gs, name, target - now)
			gs._cause = ""
			gs._links_suspended = false


## Every organization settles back toward its starting standing by its own
## Decay Percent of the distance (the Boosters tab; blank falls back to
## booster_standing.json's decay_percent). Triggers no Standing Links.
static func _apply_standing_decay(gs: Node) -> void:
	var default_percent := float(DataDB.booster_standing.get("decay_percent", 0))
	var default_start := int(DataDB.booster_standing.get("start", 30))
	for booster: Dictionary in DataDB.boosters:
		var id := str(booster.get("booster_id", ""))
		if not gs.booster_standing.has(id) or gs.decay_holds.has("org:" + id):
			continue
		var own_start: Variant = booster.get("starting_standing")
		var own_percent: Variant = booster.get("decay_percent")
		var now := int(gs.booster_standing[id])
		var target := BoosterStanding.decayed_percent(now,
			default_start if own_start == null else int(own_start),
			(default_percent if own_percent == null else float(own_percent)) * gs._decay_scale)
		if target != now:
			gs._links_suspended = true
			RunMeta._under_cause(gs, Text.say("record.cause_decay"),
				func() -> void: RunMeta._apply_booster_delta(gs, id, target - now))
			gs._links_suspended = false


## The five parties the player isn't in, back to where party_standing.json
## starts them. The player's own party is never in here — see
## party_favorability()'s own comment.
static func reset_party_standing(gs: Node) -> void:
	gs.party_standing = {}
	gs.last_party_change = {}

	var start := int(DataDB.party_standing.get("start", 50))
	var own_party := str(DataDB.player.get("party", ""))
	for party: Dictionary in DataDB.parties:
		var name := str(party.get("name", ""))
		if not name.is_empty() and name != own_party:
			gs.party_standing[name] = start


## Every segment back to its own "Initial Favorability %" from the workbook.
## Unlike booster_standing, there's no hand-written config file for this —
## the workbook already gives each segment its own starting number, so there
## is nothing left for a config file to add. 50 is the fallback only for a
## segment row that somehow has no value at all.
static func reset_segment_favorability(gs: Node) -> void:
	gs.segment_favorability = {}
	gs.last_segment_change = {}

	for segment: Dictionary in DataDB.segments:
		var segment_id := str(segment.get("segment_id"))
		var start: Variant = segment.get("initial_favorability_pct")
		gs.segment_favorability[segment_id] = int(start) if start != null else 50

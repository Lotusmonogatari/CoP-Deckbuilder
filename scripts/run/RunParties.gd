class_name RunParties
extends RefCounted
## Party opinion on the run, and the record of votes: favorability, flips bought with a backing, and how a settled floor vote is written down.
## Moved out of GameState.gd on 2026-12-23 (core step of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Every function takes `gs`, the GameState autoload, which still owns the run's fields and the saved-field list.
##
## Party opinion (2026-10-10, Cameron): how each party sees the player. See
## PartyOpinion.gd for the maths. DIRECT is party_favorability() (the Party
## support meta for the player's own party, party_standing for the rest);
## STAKEHOLDER is the weighted standing of the organisations the workbook's
## Party Standing tab ties to that party.


## Where the player stands with `party_name`. The player's own party reads
## straight off `meta["Party support"]` — see party_standing's own doc
## comment for why that is the one deliberate exception.
static func party_favorability(gs: Node, party_name: String) -> int:
	if party_name == str(DataDB.player.get("party", "")):
		return int(gs.meta.get("Party support", 0))
	return int(gs.party_standing.get(party_name, 50))


## The player's own party as a party_id ("" when there is none).
static func own_party_id(gs: Node) -> String:
	var own := DataDB.get_party(str(DataDB.player.get("party", "")))
	return str(own.get("party_id", ""))


## Everything the Parties page and the rules need about one party:
## {party_id, name, direct, stakeholder (-1 = none), opinion, band,
## contributions}.
static func party_opinion_detail(gs: Node, party_id: String) -> Dictionary:
	var party := {}
	for row: Dictionary in DataDB.parties:
		if str(row.get("party_id", "")) == party_id:
			party = row
	var party_name := str(party.get("name", ""))
	var rows := PartyOpinion.rows_for(DataDB.party_stakeholders, party_id, own_party_id(gs))
	var held := PartyOpinion.stakeholder(rows, gs.booster_standing,
		int(DataDB.booster_standing.get("start", 30)))
	var direct := party_favorability(gs, party_name)
	var score := PartyOpinion.opinion(direct, int(held["score"]), DataDB.balance)
	return {"party_id": party_id, "name": party_name, "direct": direct,
		"stakeholder": int(held["score"]), "opinion": score,
		"band": PartyOpinion.band(score, DataDB.balance),
		"contributions": held["contributions"]}


static func party_opinion(gs: Node, party_id: String) -> int:
	return int(party_opinion_detail(gs, party_id)["opinion"])


## Every party's opinion of the player now, { party id: opinion }.
static func opinions(gs: Node) -> Dictionary:
	var now := {}
	for party: Dictionary in DataDB.parties:
		now[str(party["party_id"])] = party_opinion(gs, str(party["party_id"]))
	return now


## The parties whose opinion moved since the week began, [ { id, change, now } ], biggest gain first; the next week is counted from here. A save made
## before this was recorded reports none the first time.
static func settle_week(gs: Node) -> Array:
	var now := opinions(gs)
	var changes: Array = []
	for id: String in now:
		var change := int(now[id]) - int(gs.party_opinion_week.get(id, now[id]))
		if change != 0:
			changes.append({"id": id, "change": change, "now": int(now[id])})
	changes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["change"]) > int(b["change"]))
	gs.party_opinion_week = now
	return changes


## What every "Party support" rule reads for the player's own party (Option A,
## Cameron 2026-10-10): the blended opinion, so organisations matter. Stage
## rewards, votes and leans still add to the stored meta number. With no
## player party, or no data for it, this is simply the stored number.
static func party_support_effective(gs: Node) -> int:
	var own := own_party_id(gs)
	if own.is_empty():
		return int(gs.meta.get("Party support", 0))
	return party_opinion(gs, own)


## How far the live Party support number (party_support_effective()) moved
## this level, counting both halves: what votes/rewards did to the stored
## number AND what the level did to the organisations tied to the party.
## Works backwards from the current state: the direct number minus its change,
## each organisation's standing minus its own change, then the same blend.
static func party_support_change_this_level(gs: Node) -> int:
	var own := own_party_id(gs)
	if own.is_empty():
		return int(gs.last_meta_change.get("Party support", 0))
	var before_standing: Variant = gs.booster_standing.duplicate()
	for booster_id: String in gs.last_booster_change.keys():
		before_standing[booster_id] = int(before_standing.get(booster_id, 0)) \
			- int(gs.last_booster_change[booster_id])
	var rows := PartyOpinion.rows_for(DataDB.party_stakeholders, own, own)
	var held := PartyOpinion.stakeholder(rows, before_standing,
		int(DataDB.booster_standing.get("start", 30)))
	var direct_before := int(gs.meta.get("Party support", 0)) - int(gs.last_meta_change.get("Party support", 0))
	return party_support_effective(gs) - PartyOpinion.opinion(direct_before, int(held["score"]), DataDB.balance)


## `meta` with Party support replaced by the effective (blended) number, for
## rules that read the whole dictionary (the Floor Vote influence gate).
static func effective_meta(gs: Node) -> Dictionary:
	var copy: Variant = gs.meta.duplicate()
	copy["Party support"] = party_support_effective(gs)
	return copy


## Every OTHER party's favorability change goes through here: clamped to
## party_standing.json's range, added to what the last vote did. The
## player's own party is routed through _move_meta() instead (the ordinary
## "Party support" path every other stage already uses), never through
## here — see party_favorability().
static func _apply_party_delta(gs: Node, party_name: String, delta: int) -> void:
	if delta == 0 or party_name == str(DataDB.player.get("party", "")):
		return
	var low := int(DataDB.party_standing.get("min", 0))
	var high := int(DataDB.party_standing.get("max", 100))
	var before := int(gs.party_standing.get(party_name, 50))
	var after := clampi(before + delta, low, high)
	gs.party_standing[party_name] = after
	if after != before:
		gs.last_party_change[party_name] = int(gs.last_party_change.get(party_name, 0)) + (after - before)


## Applies what a Floor Vote (ST23) did to every party's favorability —
## { party_name: delta, ... }, straight from FloorVoteEngine.choose()'s own
## "favorability_deltas". The player's own party's share lands on "Party
## support" the same way any other stage's win_delta_party_support does;
## everything else lands on party_standing.
static func apply_floor_vote_favorability(gs: Node, deltas: Dictionary, cause: String = "") -> void:
	gs._cause = cause
	var own_party := str(DataDB.player.get("party", ""))
	for party_name: String in deltas:
		var delta := int(deltas[party_name])
		if party_name == own_party:
			RunMeta._apply_meta_reward(gs, "Party support", delta)
		else:
			_apply_party_delta(gs, party_name, delta)
	gs._cause = ""


## The Floor Vote influence swing's own bonus (2026-09-28, §7.7): a bill's
## optional "Influence Bonus (Reputation)"/"Influence Bonus (Party support)"
## columns, applied only when the swing actually flipped that bill's own
## pass/fail outcome. Both blank read as 0, same as every other delta column
## — a no-op call is fine and expected for the common case of no bonus set.
static func apply_floor_vote_influence_bonus(gs: Node, reputation_delta: int, party_support_delta: int, cause: String = "") -> void:
	gs._cause = cause
	RunMeta._apply_meta_reward(gs, "Reputation", reputation_delta)
	RunMeta._apply_meta_reward(gs, "Party support", party_support_delta)
	gs._cause = ""


## Spends stored Party support (whipping a vote, 2026-10-22). Refused, changing
## nothing, when it would leave less than the floor (Balance: Whip: Party
## Support Floor) so a whip can never push the player into the party crisis.
static func spend_party_support(gs: Node, amount: int, cause: String = "") -> bool:
	if amount <= 0:
		return true
	var floor_value := Levers.whole("whip_party_support_floor")
	if int(gs.meta.get("Party support", 0)) - amount < floor_value:
		return false
	gs._cause = cause
	RunMeta._apply_meta_reward(gs, "Party support", -amount)
	gs._cause = ""
	return true


## M48-style backing (PARTY_BILL_FLIP_BONUS): when the player's influence
## turns a bill their own party backs from failing to passing, an owned
## backing whose organization still holds pays its Party support. Returns the
## amount paid (0 when nothing applies).
static func apply_flip_backing(gs: Node, bill: Dictionary, result: Dictionary) -> int:
	if not bool(result.get("outcome_flipped_by_influence", false)) or not bool(result.get("passed", false)):
		return 0
	var own := own_party_id(gs)
	var backed := false
	for position: Dictionary in bill.get("positions", []):
		if str(position.get("party_id", "")) == own and str(position.get("disposition", "")) == "Supportive":
			backed = true
	if not backed:
		return 0
	var total := 0
	for modifier: Dictionary in RunPurchases._effectively_owned_modifiers(gs):
		if ModifierEffects.type_of(modifier) == ModifierEffects.PARTY_BILL_FLIP_BONUS \
				and MetaRules.booster_trigger_met(modifier, gs.booster_standing):
			total += int(round(ModifierEffects.value_of(modifier)))
	if total != 0:
		gs._cause = Text.say("record.cause_flip_backing", {"bill": str(bill.get("bill_name", ""))})
		RunMeta._apply_meta_reward(gs, "Party support", total)
		gs._cause = ""
	return total


## Every bill_id the influence swing has flipped (§7.7), in the order they
## happened. A bill can only be voted once — every real Floor Vote level is
## One-Time (§8) — so this never needs deduplicating in practice, but
## guarded anyway, the same caution FloorVoteEngine._reallocate_player_
## vote() already takes for its own single-seat move.
static func record_bill_flip(gs: Node, bill_id: String) -> void:
	if bill_id.is_empty() or gs.bills_flipped_by_influence.has(bill_id):
		return
	gs.bills_flipped_by_influence.append(bill_id)
	RunAwareness.apply_delta(gs, "national", Levers.whole("awareness_flipped_bill_national"))


## An Act whose bill passed, or was rejected by 51 or more Nay votes, never comes
## back; a bill that failed with fewer Nays returns after its replay timer, 1,248
## hours, six months (Cameron, 2026-12-07; before that the player's own vote
## decided). The level list and level purchases leave a settled Act out.
static func act_is_settled(gs: Node, level: Dictionary) -> bool:
	var bill := DataDB.get_floor_vote(str(level.get("level_id", "")))
	return not bill.is_empty() and StatuteBook.is_closed(gs.statute_book, str(bill.get("bill_id", "")))


## A bill level (an Act) that the player lost or abandoned still comes to a vote,
## with the player abstaining (2026-11-12, Cameron). The bill's own engine runs
## with no whips and no influence; whichever way it goes is recorded as a
## limited "absent" entry and takes effect like any vote, with nothing added.
## Does nothing outside a lost bill level, for a patron bill, or when the bill
## is already in the book.
static func record_absent_vote_if_lost_act(gs: Node) -> void:
	if gs.level_runner == null or gs.last_level_outcome != LevelRunner.LOST:
		return
	var level_id := str(gs.level_runner.level.get("level_id", ""))
	if DataDB.is_runtime_level(level_id):
		return
	var source := RunStance.level_bill(gs)
	# A promise about the vote is broken by never reaching it, as by abstaining (Cameron, 2026-12-24).
	RunPromises.vote_cast(gs, str(source.get("bill_id", "")), "Absent", true)
	if source.is_empty() or StatuteBook.has_bill(gs.statute_book, str(source.get("bill_id", ""))):
		return
	var bill := BattleSetup.enriched_floor_vote(source)
	var vote := FloorVoteEngine.new()
	if not vote.setup({
		"bill": bill,
		"player_party": str(DataDB.player.get("party", "")),
		"meta": effective_meta(gs),
		"booster_standing": gs.booster_standing,
		"triggers": DataDB.vote_influence_triggers,
		"default_threshold": Levers.whole("vote_influence_default_threshold"),
		"default_resistance": Levers.whole("vote_swing_resistance_default"),
		"supermajority_percent": Levers.whole("supermajority_percent_of_house"),
		"assist": gs.bill_assist,
	}):
		return
	record_floor_vote(gs, bill, vote.choose("Abstain"), "Absent", true)


## Writes one Floor Vote into the statute book and applies that bill's
## "once" Law Effects for how it went (passed or failed). A bill already in
## the book is ignored, so a replayed screen can never apply it twice.
## Called from FloorVoteScreen._on_vote() (and the playtest bot).
static func record_floor_vote(gs: Node, bill: Dictionary, result: Dictionary, choice: String, absent: bool = false) -> void:
	gs.last_patron_outcome = {}
	gs.last_promise_line = ""
	gs.last_law_lines.clear()
	var bill_id := str(bill.get("bill_id", ""))
	if bill_id.is_empty():
		return
	if not absent:
		RunPromises.vote_cast(gs, bill_id, choice)
	if StatuteBook.has_bill(gs.statute_book, bill_id):
		# Only a failed bill with fewer than 51 Nays can be voted on again
		# (it came back after its replay timer, 2026-12-07); a law, or a bill the
		# house rejected outright, is final.
		if absent or not StatuteBook.is_replaceable(gs.statute_book, bill_id):
			return
		StatuteBook.remove_bill(gs.statute_book, bill_id)
	var level_id := ""
	if gs.level_runner != null:
		level_id = str(gs.level_runner.level.get("level_id", ""))
	var law := StatuteBook.entry(bill, result, choice, level_id, gs.levels_completed_count, absent, RunCampaign.campaign_today(gs))
	gs.statute_book.append(law)
	RunLastCall.on_law(gs, law)
	RunCodex.codex_sync_laws(gs)
	RunStance._apply_law_effect_rows(gs, StatuteBook.effects_for(
		DataDB.law_effects, bill_id, bool(law["passed"]), StatuteBook.ONCE, RunAmendment.law_size(bool(law.get("amended", false)))))
	_apply_party_tier_lean(gs, bill_id, bool(law["passed"]))
	gs.last_law_lines.append_array(RunExtremes.on_law_decided(gs, bill_id, bool(law["passed"])))
	if not absent:
		gs.last_law_lines.append_array(RunPartyCards.vote_recorded(gs, bill, choice))
	if gs.patron_requests.has(bill_id):
		RunPatron._resolve_patron_vote(gs, bill_id, bool(law["passed"]))


## Party-tier organisations (Party Headquarters, Party Faction) answer to
## where the player's own party stood on the bill, not to a fixed row, so
## each protagonist's party sees a bill differently. Sizes come from the
## Balance tab (law_lean_party_tier_pass_delta / law_lean_party_tier_fail_delta).
static func _lean_multiplier(gs: Node, booster: Dictionary) -> float:
	var raw: Variant = booster.get("party_lean_multiplier")
	return 1.0 if raw == null else float(raw)


static func _apply_party_tier_lean(gs: Node, bill_id: String, passed: bool) -> void:
	var bill := RunAmendment.bill_in_force(gs, DataDB.floor_votes.get(bill_id, {}))
	var own := own_party_id(gs)
	var disposition := ""
	var scale := 1.0
	for position: Dictionary in bill.get("positions", []):
		if str(position.get("party_id", "")) == own:
			disposition = str(position.get("disposition", ""))
			scale = BattleSetup.salience_factor(position)
	var delta := StatuteBook.party_tier_delta(disposition, passed,
		PartySalience.scaled(Levers.whole("law_lean_party_tier_pass_delta"), scale),
		PartySalience.scaled(Levers.whole("law_lean_party_tier_fail_delta"), scale))
	if delta == 0:
		return
	for booster: Dictionary in DataDB.boosters:
		if str(booster.get("tier", "")) == "Party":
			var party_body := str(booster.get("booster_id", ""))
			# Each Party Body reacts at its own strength (Boosters tab, Party
			# Lean Multiplier; blank = 1.0).
			var own_delta := PartySalience.scaled(delta, _lean_multiplier(gs, booster))
			RunMeta._under_cause(gs, Text.say("record.cause_party_lean", {"bill": str(bill.get("bill_name", ""))}),
				func() -> void: RunMeta._apply_booster_delta(gs, party_body, own_delta))


## The party a lobbyist room's flipped vote would come from: the one with the most seats outside the player's lean on the level's
## bill ("" when there is no bill or no such seat). The result panel names it before the stage is counted.
static func lobbyist_flip_party(gs: Node) -> String:
	var bill := RunStance.level_bill(gs)
	if bill.is_empty():
		return ""
	return LobbyistFlip.party_for_flip(bill.get("positions", []) as Array, LobbyistFlip.pick_for_lean(RunStance.stance_lean(gs)))


## One vote comes round: a won-over seat, the same kind a member visit gives (Lobbyist Flip: Seats in Balance).
static func _apply_lobbyist_flip(gs: Node) -> void:
	var party_id := lobbyist_flip_party(gs)
	if party_id.is_empty():
		return
	RunLevel.add_won_over(gs, party_id, Levers.whole("lobbyist_flip_seats"))

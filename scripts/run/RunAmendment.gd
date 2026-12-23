class_name RunAmendment
extends RefCounted
## The Amendment Debate on the run (2026-12-23, Cameron): when the offer is made, what tabling it does to standing, and what carrying it does to the vote.
## The rules are in Amendment (scripts/rules/); every function here takes `gs`, the GameState autoload, which owns the run's fields.
## `gs.bill_amendment` is { "bill_id", "state" } for the level in progress, {} until the offer is answered: one offer a level.


## The bill of the level in progress that has an amendment written ({} when there is none).
static func _bill(gs: Node) -> Dictionary:
	if not RunLevel.is_in_level(gs):
		return {}
	var bill := DataDB.get_floor_vote(str(gs.level_runner.level.get("level_id", "")))
	return bill if Amendment.is_written(bill) else {}


static func state(gs: Node) -> String:
	return str(gs.bill_amendment.get("state", ""))


## True when the next thing to show is the offer: the coming stage is the floor debate of a bill with an amendment, the vote is still
## ahead, nothing has been answered yet, and the debate has not already begun (a save made inside it).
static func offer_due(gs: Node) -> bool:
	var bill := _bill(gs)
	if bill.is_empty() or not state(gs).is_empty() or gs.mid_stage or not gs.stage_checkpoint.is_empty():
		return false
	return Amendment.is_floor_debate(gs.level_runner.current_stage(), bill) and not _vote_stage(gs).is_empty()


## Everything the offer shows: { "bill", "text", "hours", "refusal" (Amendment's word, "" when it can be tabled), "free_hours", "reaction" }.
static func offer(gs: Node) -> Dictionary:
	var bill := _bill(gs)
	if bill.is_empty():
		return {}
	var hours := TimeClock.units_for_stage(DataDB.get_stage(Amendment.room_of(bill)))
	var free := maxi(0, RunCalendar.work_hours_left(gs) - _hours_ahead(gs))
	var locked := str(RunScenes.vote_lock(gs, str(bill.get("bill_id", ""))).get("state", "free")) != "free"
	return {"bill": bill, "text": Amendment.text_of(bill), "hours": hours, "free_hours": free,
		"refusal": Amendment.refusal(locked, hours, free), "reaction": reaction(gs)}


## The player goes straight to the floor debate.
static func decline(gs: Node) -> void:
	_answer(gs, Amendment.DECLINED)


## The player tables it: both sides react, once, and the bill's Amendment Debate becomes the next stage. False (and nothing changes) when it cannot be tabled.
static func table(gs: Node) -> bool:
	if not offer_due(gs) or not str(offer(gs).get("refusal", "")).is_empty():
		return false
	var bill := _bill(gs)
	var stage := BattleSetup.build_inserted_stage(str(gs.level_runner.level.get("level_id", "")), Amendment.room_of(bill))
	if stage.is_empty():
		return false
	stage["amends"] = str(bill.get("bill_id", ""))
	gs.level_runner.insert_stage(stage, gs.level_runner.index)
	RunLevel.record_faced(gs, stage)
	_react(gs)
	_answer(gs, Amendment.TABLED)
	return true


## True for the Amendment Debate a player tabled.
static func is_debate(stage: Dictionary) -> bool:
	return not str(stage.get("amends", "")).is_empty()


## Called as a stage ends, once the runner has moved on. A carried amendment sets the floor debate aside and puts the amended bill before
## the chamber; after a failed one the floor debate and the original vote follow. A debate that ended undecided is played again, so nothing is settled yet.
static func settle(gs: Node, stage: Dictionary, outcome: String) -> void:
	if not is_debate(stage) or outcome not in [LevelRunner.WON, LevelRunner.LOST]:
		return
	if outcome == LevelRunner.LOST:
		gs.bill_amendment["state"] = Amendment.FAILED
		return
	gs.bill_amendment["state"] = Amendment.CARRIED
	var bill := _bill(gs)
	var runner: LevelRunner = gs.level_runner
	while not runner.is_finished() and Amendment.is_floor_debate(runner.current_stage(), bill):
		runner.skip_current()
	var vote := _vote_stage(gs)
	if not vote.is_empty():
		vote["floor_vote"] = BattleSetup.enriched_floor_vote(Amendment.amended(bill))


## The bill as it now stands: amended once this level's amendment to it has carried, else as written.
static func bill_in_force(gs: Node, bill: Dictionary) -> Dictionary:
	if state(gs) == Amendment.CARRIED and str(gs.bill_amendment.get("bill_id", "")) == str(bill.get("bill_id", "")):
		return Amendment.amended(bill)
	return bill


## How far a won room or the player's vote moves an organization on the level's bill: `usual`, or less once an amendment is tabled.
static func org_move(gs: Node, usual: int) -> int:
	return Amendment.org_move(state(gs), usual, Levers.whole("amendment_tabled_organization_move"),
		Levers.whole("amendment_carried_organization_move"))


## The most a bill's Law Effects move an organization: no limit of their own for a bill voted on as written.
static func law_size(amended: bool) -> int:
	return Levers.whole("amendment_law_effect") if amended else StatuteBook.FULL_SIZE


## What tabling the amendment does to standing: { "orgs": {id: change}, "parties": {party id: change} }.
static func reaction(gs: Node) -> Dictionary:
	var bill := _bill(gs)
	return Amendment.reaction(bill, BillStance.sides(bill, DataDB.law_effects, RunStance._party_tier_booster_ids(gs)),
		Levers.whole("amendment_reaction"))


## Who presents the offer: the hired Policy Research Assistant, else anyone on staff, else a party whip.
static func presenter(gs: Node) -> String:
	var briefer := RunVoteRead.vote_briefer(gs)
	if str(briefer.get("kind", "")) != StageTransition.BRIEFING_STAFF:
		for staff_id: String in RunStaffHire.all_hired_staff_ids(gs):
			return staff_id
	return str(briefer.get("presenter", ""))


static func _answer(gs: Node, answer: String) -> void:
	gs.bill_amendment = {"bill_id": str(_bill(gs).get("bill_id", "")), "state": answer}
	SaveManager.autosave(true)


## The hours the stages still to play will take.
static func _hours_ahead(gs: Node) -> int:
	var total := 0
	for i in range(gs.level_runner.index, gs.level_runner.stages.size()):
		total += TimeClock.units_for_stage(gs.level_runner.stages[i])
	return total


## The Floor Vote still ahead ({} when the level has none left).
static func _vote_stage(gs: Node) -> Dictionary:
	for i in range(gs.level_runner.index, gs.level_runner.stages.size()):
		var stage: Dictionary = gs.level_runner.stages[i]
		if str(stage.get("mode", "")) == "Vote":
			return stage
	return {}


## Moves the standing, exactly as the offer said it would: allied and rival organizations do not follow along.
static func _react(gs: Node) -> void:
	var change := reaction(gs)
	var cause := Text.say("record.cause_amendment", {"bill": str(_bill(gs).get("bill_name", ""))})
	var linked: bool = gs._links_suspended
	gs._links_suspended = true
	RunMeta._under_cause(gs, cause, func() -> void:
		for org_id: String in change["orgs"]:
			RunMeta._apply_booster_delta(gs, org_id, int(change["orgs"][org_id])))
	gs._links_suspended = linked
	var parties := {}
	for party_id: String in change["parties"]:
		parties[str(DataDB.get_party_by_id(party_id).get("name", ""))] = int(change["parties"][party_id])
	RunParties.apply_floor_vote_favorability(gs, parties, cause)

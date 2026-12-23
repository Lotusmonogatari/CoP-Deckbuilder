class_name RunVoteRead
extends RefCounted
## How well the player can read a bill's vote, on the run (2026-12-07, Cameron): the Read earned in Committees, Caucuses and Floor Debates, the briefing, and the research the player buys.
## Moved out of GameState.gd on 2026-12-23 (phase 5 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in VoteRead (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## The tier of the primary Policy Research Assistant; -1 when none is hired.
## (Extra staff do not count: the primary is the one every scene reads.)
static func research_tier(gs: Node) -> int:
	var primary: Dictionary = gs.staff_hired.get(DataDB.staff_role_for(DataDB.JOB_BRIEFS), {})
	return int(primary.get("tier", 0)) if not primary.is_empty() else -1


## Read the Vote Intention Research adds at the assistant's tier (VoteRead: 20, 25 or 30).
static func research_briefing_points(gs: Node) -> int:
	return VoteRead.research_points(research_tier(gs), VoteRead.config())


## A fresh reading for a new level: nothing won, nothing researched, and a new hidden draw.
static func reset_vote_read(gs: Node) -> void:
	gs.vote_read = {"stages": {}, "research": 0, "draw": randi_range(-100, 100)}


## The hidden draw behind the best guess (-100 to 100). An old save, or a screen opened before any level began, makes it now, once.
static func vote_read_draw(gs: Node) -> int:
	if not gs.vote_read.has("draw"):
		gs.vote_read["draw"] = randi_range(-100, 100)
	return int(gs.vote_read["draw"])


## What winning `stage_id` adds to the Read (a Committee, Caucus or Floor Debate; the stage's own Stage Type), from the margins recorded in the
## battle. A stage played again keeps the better of its two results.
static func _note_vote_read(gs: Node, stage_id: String, win_margins: Array) -> void:
	var kind := str(DataDB.get_stage(stage_id).get("stage_type", ""))
	var points := VoteRead.stage_points(kind, win_margins, VoteRead.config())
	if points <= 0:
		return
	if not gs.vote_read.has("stages"):
		gs.vote_read["stages"] = {}
	var stages: Dictionary = gs.vote_read["stages"]
	stages[stage_id] = maxi(int(stages.get(stage_id, 0)), points)
	# A won Committee or Caucus in a level that ends in a vote is followed by a briefing on where the vote stands.
	if VoteRead.earns_a_briefing(kind) and _level_has_a_vote(gs):
		gs.vote_read["briefing"] = true


## True when the level in progress has a Floor Vote stage.
static func _level_has_a_vote(gs: Node) -> bool:
	return not _vote_bill(gs).is_empty()


## The bill of the level's Floor Vote stage ({} when the level has none): the stage's own floor_vote dictionary, with its party positions.
static func _vote_bill(gs: Node) -> Dictionary:
	if gs.level_runner == null:
		return {}
	for stage: Dictionary in gs.level_runner.stages:
		if str(stage.get("mode", "")) == "Vote" and stage.get("floor_vote") is Dictionary:
			return stage["floor_vote"] as Dictionary
	return {}


## True when a briefing on the vote is waiting to be given (the next screen between two stages gives it).
static func vote_briefing_due(gs: Node) -> bool:
	return RunLevel.is_in_level(gs) and bool(gs.vote_read.get("briefing", false)) and not _vote_bill(gs).is_empty()


## Takes the waiting briefing: { "presenter": id, "kind": BRIEFING_STAFF or BRIEFING_WHIP, "bill": the bill } and clears it. The hired Policy
## Research Assistant gives it; with none hired, one of the party whips does.
static func take_vote_briefing(gs: Node) -> Dictionary:
	gs.vote_read["briefing"] = false
	var bill := _vote_bill(gs)
	if bill.is_empty():
		return {}
	var briefer := vote_briefer(gs)
	if not briefer.is_empty():
		briefer["bill"] = bill
	return briefer


## Who briefs the player on a vote, { "presenter": id, "kind" }: the hired Policy Research Assistant, else one of the party whips.
static func vote_briefer(gs: Node) -> Dictionary:
	var assistants: Array[Dictionary] = RunStaffHire.staff_in_role(gs, DataDB.staff_role_for(DataDB.JOB_BRIEFS))
	if not assistants.is_empty():
		return {"presenter": str(assistants[0].get("staff_id", "")), "kind": StageTransition.BRIEFING_STAFF}
	var whips: Array[String] = []
	for person: Dictionary in DataDB.opponents:
		if str(person.get("role", "")) == "Party Whip's Office":
			whips.append(str(person.get("opp_id", "")))
	if whips.is_empty():
		return {}
	return {"presenter": whips[randi_range(0, whips.size() - 1)], "kind": StageTransition.BRIEFING_WHIP}


## The Read (0 to 100) the player has of this level's Floor Vote.
static func vote_read_points(gs: Node) -> int:
	return VoteRead.read(gs.vote_read.get("stages", {}) as Dictionary, int(gs.vote_read.get("research", 0)))


## True once the Vote Intention Research has been commissioned for this level.
static func vote_research_done(gs: Node) -> bool:
	return int(gs.vote_read.get("research", 0)) > 0


## True when nothing is left in doubt: research done, the top staff tier, and `whips` whipped votes (the Floor Vote screen's own count).
static func vote_confirmed(gs: Node, whips: int) -> bool:
	return VoteRead.is_confirmed(vote_research_done(gs), research_tier(gs), whips, VoteRead.config())


## Why a Research Briefing cannot be bought now, as a sentence; "" when it can.
static func research_briefing_refusal(gs: Node) -> String:
	if research_tier(gs) < 0:
		return Text.say("floor_vote.research_no_assistant")
	if vote_research_done(gs):
		return Text.say("floor_vote.research_done")
	if vote_read_points(gs) >= 100:
		return Text.say("floor_vote.research_nothing_left")
	var hours_refusal: String = RunInventory._hours_refusal(gs, Levers.whole("research_assistant_briefing_hours"))
	if not hours_refusal.is_empty():
		return hours_refusal
	var cost := Levers.whole("research_assistant_briefing_xp")
	if gs.xp < cost:
		return Text.say("floor_vote.research_no_xp", {"xp": cost})
	return ""


## Buys the briefing: hours and XP are paid, and the Unknown share shrinks by
## the tier's points. Returns false (and charges nothing) when refused.
static func buy_research_briefing(gs: Node) -> bool:
	if not research_briefing_refusal(gs).is_empty():
		return false
	gs.spend_hours(Levers.whole("research_assistant_briefing_hours"))
	RunMeta._move_xp(gs, -Levers.whole("research_assistant_briefing_xp"))
	gs.vote_read["research"] = maxi(research_briefing_points(gs), 1)
	return true

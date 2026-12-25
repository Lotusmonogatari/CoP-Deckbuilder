class_name RunTalk
extends RefCounted
## The run's side of the day's talk (2026-12-25, Cameron; the draw is in DailyTalk): which topics and undecided bills are open to the player.
## Every function takes `gs`, the GameState autoload. Nothing here is saved: the day and the run's seed give the same talk after a reload.

const PARTS := ["stage_1", "stage_2", "stage_3", "stage_4", "stage_5", "stage_6", "stage_7", "stage_8", "stage_9", "stage_10"]


## True while a level is one the player could play, now or once it has cooled down, at either office.
static func is_open(gs: Node, level: Dictionary) -> bool:
	return not SpecialLevels.is_special(level) and not gs.is_event_only(level) and not gs.is_retired(level) \
		and not Ledger.level_is_hidden(level, gs.level_last_completed_at) and (level.get("seasons") == null or gs.in_season(level)) \
		and RunLevel.is_level_discovered(gs, level) and RunLevel.level_is_for_player(gs, level) and RunLevel.level_law_open(gs, level)


## True once the event that starts an event-only level has come, whatever the player answered: the news is out (the minister's remark, TP06).
static func is_out(gs: Node, level: Dictionary) -> bool:
	return gs.is_event_only(level) and not gs.is_retired(level) and DataDB.event_choices.any(func(choice: Dictionary) -> bool:
		return gs.event_choice_level(choice) == str(level["level_id"]) and gs.event_last_at.has(str(choice["event_id"])))


## The topics of the open levels, and of the event-only levels whose event has come.
static func open_topics(gs: Node) -> Array[String]:
	var found: Array[String] = []
	for level: Dictionary in DataDB.levels:
		if level.get("topic") != null and (is_open(gs, level) or is_out(gs, level)):
			found.append(str(level["topic"]))
	return found


## The bills with no result yet that an open level carries, or that a Decision! scene is on its way to putting to the vote.
static func open_bills(gs: Node) -> Array[String]:
	var decided := RunStance.law_statuses(gs)
	var found: Array[String] = []
	for level: Dictionary in DataDB.levels:
		var bill_id := _bill_of(level)
		if not bill_id.is_empty() and not decided.has(bill_id) and is_open(gs, level):
			found.append(bill_id)
	for scene: Dictionary in DataDB.decision_scenes:
		var vote: Variant = scene.get("vote_bill")
		if vote != null and DecisionScenes.is_for(scene, gs.protagonist_id) and not decided.has(str(vote)) and gs.decision_log.has(str(scene.get("follows", ""))) and not gs.decision_log.has(str(scene["scene_id"])):
			found.append(str(vote))
	return found


## Adds today's talk to what ticker lines and hallway lines are tested against: "topic:TP01" for a topic, "pending" as the status of a bill.
static func add_facts(gs: Node, facts: Dictionary, today: int) -> void:
	for topic_id: String in DailyTalk.pick(open_topics(gs), Levers.whole("talk_topics_per_day"), gs.run_seed, today):
		facts["topic:%s" % topic_id] = "open"
	for bill_id: String in DailyTalk.pick(open_bills(gs), Levers.whole("talk_bills_per_day"), gs.run_seed, today):
		facts[bill_id] = LawGate.PENDING


static func _bill_of(level: Dictionary) -> String:
	for column: String in PARTS:
		var part: Variant = level.get(column)
		if part != null and BattleSetup._is_bill_id(str(part)):
			return str(part)
	return ""

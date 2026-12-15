extends GutTest
## A workbook level can name the member its Member Visit stage sends (2026-12-15, Cameron):
## the person is fixed, the questions are about the level's Visit Topic, the visit is kept
## with the run (so rapport and the result are saved), and a new level starts it afresh.

var _saved: Dictionary = {}
const LEVEL_ID := "LVTESTVISIT"


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")


func after_each() -> void:
	DataDB.clear_runtime()
	GameState.load_save(_saved)
	DataDB.clear_runtime()


## The first opponent who sits in a party (journalists have none).
func _member() -> Dictionary:
	for opponent: Dictionary in DataDB.opponents:
		if not DataDB.get_party(str(opponent.get("party", ""))).is_empty():
			return opponent
	return {}


func _register(member_id: String) -> void:
	DataDB.register_runtime_level({
		"level_id": LEVEL_ID, "stage_1": MpVisit.VISIT_STAGE, "stage_2": MpVisit.FIGHT_STAGE,
		"visit_members": [member_id], "visit_topic": "repeal the old rules",
	})


func test_the_named_member_is_visited_and_the_topic_fills_the_questions() -> void:
	var member: Dictionary = _member()
	_register(str(member.get("opp_id")))
	var visit := GameState.level_visit(LEVEL_ID, 1)
	assert_false(visit.is_empty(), "a named member gives a visit")
	assert_eq(str(visit.get("opp_id")), str(member.get("opp_id")))
	assert_eq((visit.get("questions", []) as Array).size(), Levers.whole("mp_visit_questions"))
	for question: Dictionary in visit.get("questions", []):
		assert_false(str(question.get("text", "")).contains("{component}"))
		assert_true(str(question.get("text", "")).contains("repeal the old rules"))


func test_the_visit_is_kept_so_its_state_is_saved() -> void:
	_register(str(_member().get("opp_id", "")))
	GameState.level_visit(LEVEL_ID, 1)["rapport"] = 2
	assert_eq(int(GameState.level_visit(LEVEL_ID, 1).get("rapport")), 2, "asked again, it is the same visit")
	assert_true((GameState.level_visits as Dictionary).has(LEVEL_ID), "kept in the saved run state")
	assert_true(GameState._SAVED_FIELDS.has("level_visits"))


func test_the_stage_carries_the_visit_and_the_fight_the_member() -> void:
	var member: Dictionary = _member()
	_register(str(member.get("opp_id")))
	var level := BattleSetup.expand_level(DataDB.get_level(LEVEL_ID))
	var stages: Array = level.get("stages", [])
	assert_eq(stages.size(), 2)
	assert_eq(str((stages[0].get("visit", {}) as Dictionary).get("opp_id")), str(member.get("opp_id")))
	assert_eq(str((stages[1].get("opponents", [{}])[0] as Dictionary).get("opp_id")), str(member.get("opp_id")))


func test_winning_the_fight_wins_the_member_over_once() -> void:
	var member: Dictionary = _member()
	_register(str(member.get("opp_id")))
	var runner := LevelRunner.new(BattleSetup.expand_level(DataDB.get_level(LEVEL_ID)))
	GameState.begin_level(runner)
	assert_eq(str(GameState.current_visit().get("opp_id")), str(member.get("opp_id")))
	GameState._won_over_member()
	GameState._won_over_member()
	assert_eq(BillAssist.total(GameState.bill_assist, "won_over"), Levers.whole("mp_visit_seats_won"))


func test_no_named_member_means_no_visit() -> void:
	DataDB.register_runtime_level({"level_id": LEVEL_ID, "stage_1": MpVisit.VISIT_STAGE})
	assert_true(GameState.level_visit(LEVEL_ID, 1).is_empty())

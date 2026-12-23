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
	var visit := RunLevel.level_visit(GameState, LEVEL_ID, 1)
	assert_false(visit.is_empty(), "a named member gives a visit")
	assert_eq(str(visit.get("opp_id")), str(member.get("opp_id")))
	assert_eq((visit.get("questions", []) as Array).size(), Levers.whole("mp_visit_questions"))
	for question: Dictionary in visit.get("questions", []):
		assert_false(str(question.get("text", "")).contains("{component}"))
		assert_true(str(question.get("text", "")).contains("repeal the old rules"))


func test_the_visit_is_kept_so_its_state_is_saved() -> void:
	_register(str(_member().get("opp_id", "")))
	RunLevel.level_visit(GameState, LEVEL_ID, 1)["rapport"] = 2
	assert_eq(int(RunLevel.level_visit(GameState, LEVEL_ID, 1).get("rapport")), 2, "asked again, it is the same visit")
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
	RunLevel.begin_level(GameState, runner)
	assert_eq(str(RunLevel.current_visit(GameState).get("opp_id")), str(member.get("opp_id")))
	RunLevel._won_over_member(GameState)
	RunLevel._won_over_member(GameState)
	assert_eq(BillAssist.total(GameState.bill_assist, "won_over"), Levers.whole("mp_visit_seats_won"))


func test_no_named_member_means_any_seated_member_visits() -> void:
	DataDB.register_runtime_level({"level_id": LEVEL_ID, "stage_1": MpVisit.VISIT_STAGE})
	var visit := RunLevel.level_visit(GameState, LEVEL_ID, 1)
	assert_false(visit.is_empty(), "a level naming nobody still gets a visit")
	assert_false(DataDB.get_opponent(str(visit.get("opp_id", ""))).is_empty(), "the visitor is a real member")
	assert_false(str(visit.get("party_id", "")).is_empty(), "who belongs to a party")
	assert_eq(RunLevel.level_visit(GameState, LEVEL_ID, 1).get("opp_id"), visit.get("opp_id"), "and is the same one when asked again")


## BI60's level (2026-12-16) has a visit and a fight of its own, after the Policy Study Session and before the Floor Debate.
func test_the_assistance_dogs_level_sends_its_own_member_after_the_study_session() -> void:
	var level := DataDB.get_level("LV132")
	assert_false(level.is_empty())
	var expanded := BattleSetup.expand_level(level)
	var ids: Array = []
	for stage: Dictionary in expanded.get("stages", []):
		ids.append(str(stage.get("stage_id", "")))
	var at := ids.find("ST390")
	assert_gt(at, -1)
	assert_eq(ids.slice(at + 1, at + 4), ["ST392", "ST393", "ST391"])
	var stages: Array = expanded.get("stages", [])
	var visit: Dictionary = stages[at + 1].get("visit", {})
	assert_eq(str(visit.get("opp_id", "")), str((level.get("visit_members", []) as Array)[0]))
	assert_true(bool(stages[at + 2].get("member_fight", false)), "the room after the visit is the one-on-one fight")
	assert_false(bool(stages[at + 3].get("member_fight", false)), "the Floor Debate is not")
	assert_eq(str((stages[at + 2].get("opponents", [{}])[0] as Dictionary).get("opp_id", "")), str(visit.get("opp_id", "")))
	assert_eq(LevelRunner.new(expanded).problems().size(), 0)


## Protagonists as colleagues (2026-12-16): a level names a protagonist's Opponents row only when it is locked to others.
func test_no_level_names_the_protagonist_who_plays_it() -> void:
	var by_name := {}
	for opponent: Dictionary in DataDB.opponents:
		by_name[str(opponent.get("name", ""))] = str(opponent.get("opp_id", ""))
	# The loop below asserts only on a violation, so this keeps the test from being reported "risky" when none exists.
	assert_gt(by_name.size(), 0, "opponents are loaded")
	for level: Dictionary in DataDB.levels:
		var locked: Array = level.get("protagonist", []) if level.get("protagonist") is Array else []
		for member: Variant in (level.get("visit_members", []) if level.get("visit_members") is Array else []):
			for protagonist: Dictionary in DataDB.protagonists:
				if by_name.get(str(protagonist.get("name_en", ""))) == str(member):
					assert_false(locked.is_empty() or locked.has(str(protagonist.get("player_id"))),
						"%s names %s, who may play it" % [level.get("level_id"), member])


## Every workbook level that names visit members builds a visit then a one-on-one
## fight against that same person (2026-12-16: 18 older bill levels got the pair).
func test_every_level_with_visit_members_builds_its_visit_and_fight() -> void:
	var checked := 0
	for level: Dictionary in DataDB.levels:
		var members: Array = level.get("visit_members", []) if level.get("visit_members") != null else []
		if members.is_empty():
			continue
		var built := BattleSetup.expand_level(level)
		var index := 0
		var stages: Array = built.get("stages", [])
		for slot in stages.size():
			var stage: Dictionary = stages[slot]
			if not stage.has("visit"):
				continue
			var member_id := str(members[index])
			assert_eq(str((stage.get("visit", {}) as Dictionary).get("opp_id")), member_id,
				"%s visit %d is %s" % [level.get("level_id"), index + 1, member_id])
			var fight: Dictionary = stages[slot + 1]
			assert_true(bool(fight.get("member_fight", false)), "%s: the room after a visit is its fight" % level.get("level_id"))
			assert_eq(str((fight.get("opponents", [{}])[0] as Dictionary).get("opp_id")), member_id)
			index += 1
		assert_eq(index, members.size(), "%s: one visit room per named member" % level.get("level_id"))
		checked += 1
	assert_gt(checked, 18, "the 18 added levels and LV132 are all checked")

extends GutTest
## The Speech Coach's gaffe lessons (Cameron, 2026-12-13): a card that would end the stage glows red after lesson 1, and one that would leave a
## single gaffe before the limit glows yellow after lesson 2. Plus the lessons' own order and one-time rule.


func _engine(sense: int) -> BattleEngine:
	var stage := DataDB.get_stage("ST02").duplicate(true)
	stage["opponents"] = [DataDB.get_opponents_for_stage("ST02")[0]]
	var config := BattleSetup.for_playtest_stage(stage)
	config["seed"] = 7
	config["gaffe_sense"] = sense
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	return engine


func test_no_lesson_no_tint() -> void:
	var engine := _engine(0)
	engine.state.gaffe = engine.state.gaffe_limit - 1
	assert_eq(engine.gaffe_warning(DataDB.get_card("C23")), BattleEngine.WARN_NONE)


func test_lesson_one_shows_red_only_at_the_limit() -> void:
	var engine := _engine(1)
	var added := int(engine.preview(DataDB.get_card("C23")).get("gaffe", 0)) * engine._gaffe_multiplier()
	engine.state.gaffe = engine.state.gaffe_limit - added
	assert_eq(engine.gaffe_warning(DataDB.get_card("C23")), BattleEngine.WARN_LIMIT)
	engine.state.gaffe = engine.state.gaffe_limit - added - 1
	assert_eq(engine.gaffe_warning(DataDB.get_card("C23")), BattleEngine.WARN_NONE, "yellow needs lesson 2")


func test_lesson_two_adds_yellow_one_short() -> void:
	var engine := _engine(2)
	var added := int(engine.preview(DataDB.get_card("C23")).get("gaffe", 0)) * engine._gaffe_multiplier()
	engine.state.gaffe = engine.state.gaffe_limit - added - 1
	assert_eq(engine.gaffe_warning(DataDB.get_card("C23")), BattleEngine.WARN_SHORT)
	engine.state.gaffe = 0
	assert_eq(engine.gaffe_warning(DataDB.get_card("C23")), BattleEngine.WARN_NONE)


func test_a_card_with_no_gaffe_never_glows() -> void:
	var engine := _engine(2)
	engine.state.gaffe = engine.state.gaffe_limit - 1
	assert_eq(engine.gaffe_warning(DataDB.get_card("C26")), BattleEngine.WARN_NONE, "a gaffe-removing card")


func test_the_lessons_are_in_the_workbook_in_order() -> void:
	var tiers: Array[int] = []
	for row: Dictionary in DataDB.venue_activities:
		if str(row.get("kind", "")) == "learn" and not RunVenues.is_cool_off_lesson(row):
			tiers.append(int(row["condition_value"]))
			assert_eq(str(row["venue_id"]), "VN04", "at the Speech Coach")
	tiers.sort()
	assert_eq(tiers, [1, 2])

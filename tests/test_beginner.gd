extends GutTest
## The beginner start (2026-12-30, Cameron): which Office buttons arrive when, the two cards the lesson asks for, and that a run
## without it (an older save too) has everything from the first day. The screens are walked by tests/interaction/beginner_test.


func before_each() -> void:
	GameState.start_new_run("PC01")


func after_all() -> void:
	GameState.start_new_run("PC01")


func _numbers() -> Dictionary:
	return {"results_after": 1, "staff_after": 2, "market_after": 3, "market_share": 0.8, "whole_week": 2}


func test_nothing_has_arrived_on_the_first_day() -> void:
	assert_eq(BeginnerOffice.earned({"gauntlets": 0, "week": 0, "funds": 100, "funds_limit": 100}, _numbers()), [] as Array[String])


func test_each_button_arrives_in_its_turn() -> void:
	assert_eq(BeginnerOffice.earned({"gauntlets": 1}, _numbers()), [BeginnerOffice.RESULTS] as Array[String])
	assert_true(BeginnerOffice.earned({"gauntlets": 2}, _numbers()).has(BeginnerOffice.STAFF))
	assert_false(BeginnerOffice.earned({"gauntlets": 2, "funds": 10, "funds_limit": 100}, _numbers()).has(BeginnerOffice.MARKET))
	assert_true(BeginnerOffice.earned({"gauntlets": 3}, _numbers()).has(BeginnerOffice.MARKET))
	assert_true(BeginnerOffice.earned({"gauntlets": 1, "funds": 80, "funds_limit": 100}, _numbers()).has(BeginnerOffice.MARKET), "Funds near the limit bring the Market early")


func test_a_button_that_is_needed_early_comes_early() -> void:
	for pair: Array in [["event", BeginnerOffice.EVENTS], ["promise", BeginnerOffice.PROMISES], ["request", BeginnerOffice.RESULTS],
			["hired", BeginnerOffice.STAFF], ["weekend", BeginnerOffice.STEP_OUT]]:
		assert_eq(BeginnerOffice.earned({pair[0]: true}, _numbers()), [pair[1]] as Array[String], str(pair[0]))


func test_the_second_week_has_the_whole_office() -> void:
	assert_eq(BeginnerOffice.earned({"week": 1}, _numbers()), BeginnerOffice.ALL)


func test_a_plain_run_and_an_older_save_have_every_button() -> void:
	for key: String in BeginnerOffice.ALL:
		assert_true(RunBeginner.has_button(GameState, key), key)
	var saved := GameState.to_save()
	saved.erase("beginner")
	RunBeginner.begin(GameState)
	assert_false(RunBeginner.has_button(GameState, BeginnerOffice.EVENTS), "a beginner's first day has not")
	GameState.load_save(saved)
	assert_false(RunBeginner.is_on(GameState))
	assert_false(RunBeginner.lesson_due(GameState) or RunBeginner.story_due(GameState))


func test_a_beginners_run_is_saved() -> void:
	RunBeginner.begin(GameState)
	GameState.levels_completed_count = 1
	RunBeginner.update(GameState)
	RunBeginner.lesson_done(GameState)
	RunBeginner.note_read(GameState, RunBeginner.GAFFE)
	var saved: Dictionary = JSON.to_native(JSON.parse_string(JSON.stringify(JSON.from_native(GameState.to_save()))))
	GameState.start_new_run("PC02")
	GameState.load_save(saved)
	assert_true(RunBeginner.has_button(GameState, BeginnerOffice.RESULTS))
	assert_false(RunBeginner.has_button(GameState, BeginnerOffice.STEP_OUT))
	assert_true(RunBeginner.story_due(GameState), "a story that was not finished comes back")
	assert_false(RunBeginner.lesson_due(GameState))
	assert_false(RunBeginner.note_due(GameState, RunBeginner.GAFFE))
	assert_true(RunBeginner.note_due(GameState, RunBeginner.PRESS))


func test_a_new_button_is_told_of_once() -> void:
	RunBeginner.begin(GameState)
	GameState.levels_completed_count = 1
	GameState.meta["Funds"] = 0
	RunBeginner.update(GameState)
	RunBeginner.update(GameState)
	assert_eq(RunBeginner.take_news(GameState), [BeginnerOffice.RESULTS] as Array[String])
	assert_false(RunBeginner.has_news(GameState))
	GameState.calendar["week"] = 1
	RunBeginner.update(GameState)
	assert_false(RunBeginner.take_news(GameState).has(BeginnerOffice.PROMISES), "nothing was promised: the button comes without a card")
	assert_true(RunBeginner.has_button(GameState, BeginnerOffice.PROMISES))


## Every protagonist can walk from the story into the first gauntlet, and its first arena can teach.
func test_the_first_gauntlet_teaches_every_protagonist() -> void:
	for row: Dictionary in DataDB.protagonists:
		GameState.start_new_run(str(row["player_id"]))
		RunBeginner.begin(GameState)
		RunBeginner.story_told(GameState)
		assert_true(RunBeginner.start_first_gauntlet(GameState), str(row["name_en"]))
		assert_true(BattleLesson.teaches(_first_arena()), "%s: a bar with two sides" % row["name_en"])
		RunLevel.end_level(GameState)


func _first_arena() -> BattleEngine:
	var runner := GameState.level_runner
	var engine := BattleEngine.new()
	engine.setup(BattleSetup.for_playtest_stage(runner.current_stage(), runner.carried_buffs(), GameState.meta))
	return engine


## The lesson's two cards: affordable together, doing what the lesson says, and brought in without a card lost or gained.
func test_the_lesson_finds_its_two_cards_in_any_opening_deck() -> void:
	var short := 0
	for roll in 400:
		var opened := Ledger.opening_deck(DataDB.cards, DataDB.balance, roll)
		GameState.deck.assign(opened)
		RunBeginner.start_first_gauntlet(GameState)
		var engine := _first_arena()
		var before: Array = (engine.state.hand + engine.state.deck)
		var found := LessonCards.find(engine)
		LessonCards.bring(engine.state, [str(found["gain"]), str(found["hit"])] as Array[String])
		var after: Array = (engine.state.hand + engine.state.deck)
		before.sort()
		after.sort()
		assert_eq(after, before, "roll %d: the same cards" % roll)
		assert_true(engine.state.hand.has(found["gain"]), "roll %d: a Gain card in hand" % roll)
		var gain := engine.preview(engine.card_row(str(found["gain"])))
		assert_gt(int(gain["self_plus"]), 0)
		assert_eq(int(gain["gaffe"]), 0, "the lesson never asks for a gaffe")
		if str(found["hit"]).is_empty():
			short += 1
			RunLevel.end_level(GameState)
			continue
		assert_true(engine.state.hand.has(found["hit"]), "roll %d: an Opponent card in hand" % roll)
		assert_true(engine.play_card(str(found["gain"]), []).get("ok", false))
		assert_true(engine.play_card(str(found["hit"]), []).get("ok", false), "roll %d: both can be paid for" % roll)
		RunLevel.end_level(GameState)
	assert_lt(short, 8, "fewer than two decks in a hundred leave the Opponent step out")


func test_how_to_play_tells_the_story_and_the_lesson_again() -> void:
	var cards := HowToPlayPanel.cards(OfficeFrameStyles.look())
	var names := cards.map(func(card: Control) -> String: return str(card.name))
	for wanted: String in ["HowToCard_Story1", "HowToCard_Story3", "HowToCard_Lesson_bar", "HowToCard_Lesson_turn"]:
		assert_true(names.has(wanted), wanted)
	for card: Control in cards:
		card.free()

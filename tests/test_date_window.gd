extends GutTest
## Activation Duration keeps an event of any Trigger, a follow-up scene's event and a level inside its dates (2026-12-24, Cameron).

const SPAN := "19.03.01 to 19.03.10"


func _day(text: String) -> int:
	return WeekCalendar.parse_date(text)


func test_both_end_days_count_and_a_blank_cell_is_always_open() -> void:
	for case: Array in [["19.02.28", false], ["19.03.01", true], ["19.03.10", true], ["19.03.11", false]]:
		assert_eq(DateWindow.open_on(SPAN, _day(case[0])), case[1], case[0])
	assert_true(DateWindow.open_on(null, _day("19.02.28")))


func test_train_and_dated_events_keep_to_their_dates() -> void:
	var train := {"event_id": "T1", "trigger": "Train", "weight": 1, "activation_duration": SPAN}
	assert_eq(EventEngine.train_events([train], _day("19.02.01")).size(), 0)
	assert_eq(EventEngine.train_events([train], _day("19.03.05")).size(), 1)
	var dated := {"event_id": "D1", "trigger": "Dated", "on_date": "19.03.01", "activation_duration": SPAN}
	assert_eq(EventEngine.due_dated([dated], _day("19.03.08"), []).size(), 1, "still due after a long level")
	assert_eq(EventEngine.due_dated([dated], _day("19.04.01"), []).size(), 0, "too late: it is gone")


func test_a_level_is_offered_only_inside_its_dates() -> void:
	var saved := GameState.to_save()
	GameState.start_new_run("PC01")
	var today := WeekCalendar.date_label(WeekCalendar.today_number(GameState.calendar, RunCalendar.calendar_config(GameState)))
	assert_true(RunLevel.level_law_open(GameState, {"activation_duration": "%s to 29.12.31" % today}), "from %s" % today)
	assert_false(RunLevel.level_law_open(GameState, {"activation_duration": "29.01.01 to 29.12.31"}))
	assert_true(RunLevel.level_law_open(GameState, {}))
	GameState.load_save(saved)

extends GutTest
## Exhaustion (2026-12-21, Cameron): hours that run past a week's pool make the next week's stages start with less energy.

var _calendar_before: Dictionary = {}
var _units_before := 0
var _exhausted_before := false
var _overtime_before := 0
var _pending_before: Dictionary = {}


func before_each() -> void:
	_calendar_before = GameState.calendar.duplicate()
	_units_before = GameState.time_units
	_exhausted_before = GameState.exhausted
	_overtime_before = GameState.week_overtime
	_pending_before = GameState.pending_stage_bonuses.duplicate()
	GameState.awareness = {"district": 60, "national": 50}


func after_each() -> void:
	GameState.calendar = _calendar_before
	GameState.time_units = _units_before
	GameState.exhausted = _exhausted_before
	GameState.week_overtime = _overtime_before
	GameState.pending_stage_bonuses = _pending_before


func test_overflow_counts_only_the_hours_past_the_pool() -> void:
	var cfg := RunCalendar.calendar_config(GameState)
	var pool := WeekCalendar.pool_hours(WeekCalendar.WEEKEND, cfg)
	var state := {"week": 0, "phase": WeekCalendar.WEEKEND, "hours": pool - 2}
	assert_eq(WeekCalendar.overflow(state, 2, cfg), 0, "hours that fit are not overtime")
	assert_eq(WeekCalendar.overflow(state, 2 + 3, cfg), 3, "three hours past the end")


func test_a_week_that_ran_over_exhausts_the_next_one_and_a_quiet_week_clears_it() -> void:
	var cfg := RunCalendar.calendar_config(GameState)
	GameState.calendar = {"week": 0, "phase": WeekCalendar.WEEKEND, "hours": WeekCalendar.pool_hours(WeekCalendar.WEEKEND, cfg) - 1}
	GameState.week_overtime = 0
	GameState.spend_hours(4)
	assert_gt(GameState.week_overtime, 0, "the spill is remembered")
	var result := GameState.go_home()
	assert_true(bool(result["exhausted"]), "the new-week report is told")
	assert_eq(int(RunInventory.take_item_bonuses_for_stage(GameState).get("ENERGY", 0)), -Levers.whole("exhaustion_energy_lost"),
		"every stage starts with the energy taken off")
	GameState.go_home()
	assert_false(GameState.exhausted, "a week without overtime clears it")
	assert_false(RunInventory.take_item_bonuses_for_stage(GameState).has("ENERGY"), "and the penalty is gone")


func test_the_notice_is_in_the_text_tab() -> void:
	assert_ne(Text.say("newweek.exhausted"), "newweek.exhausted")

extends GutTest
## Name awareness (2026-10-23): two meters, and gaffes left at a stage's end
## counting against both.

var _awareness_before: Dictionary = {}
var _runner_before: LevelRunner = null


func before_each() -> void:
	_awareness_before = GameState.awareness.duplicate()
	_runner_before = GameState.level_runner
	RunAwareness.reset(GameState)


func after_each() -> void:
	GameState.awareness = _awareness_before
	GameState.level_runner = _runner_before


func test_a_fresh_run_starts_both_meters_from_balance() -> void:
	assert_eq(int(GameState.awareness["district"]), 20)
	assert_eq(int(GameState.awareness["national"]), 10)


func test_meters_stay_between_zero_and_the_maximum() -> void:
	RunAwareness.apply_delta(GameState, "national", -50)
	assert_eq(int(GameState.awareness["national"]), 0)
	RunAwareness.apply_delta(GameState, "district", 500)
	assert_eq(int(GameState.awareness["district"]), 100)


func test_leftover_gaffes_add_up_into_one_run_total() -> void:
	# P21 phase B (2026-11-26): one total; each threshold it passes is a seeded roll (Blunders), not a certain point.
	RunAwareness.apply_gaffes(GameState, 34)
	RunAwareness.apply_gaffes(GameState, 1)
	assert_eq(GameState.gaffe_total, 35)
	assert_eq(RunAwareness.progress(GameState)["awareness_at"], 60)
	assert_eq(RunAwareness.progress(GameState)["blunder_at"], 50)


func test_the_gaffe_total_is_saved_and_reset_with_a_new_run() -> void:
	RunAwareness.apply_gaffes(GameState, 20)
	assert_eq(int(GameState.to_save()["gaffe_total"]), 20)
	RunAwareness.reset(GameState)
	assert_eq(GameState.gaffe_total, 0)


func test_no_gaffes_left_costs_nothing() -> void:
	RunAwareness.apply_gaffes(GameState, 0)
	assert_eq(int(GameState.awareness["district"]), 20)


func test_finishing_a_combat_stage_applies_the_gaffes_it_ended_with() -> void:
	RunLevel.begin_level(GameState, LevelRunner.new({"level_id": "LV_AW", "stages": [
		{"seq": 1, "stage_id": "ST05", "mode": "Combat", "time_units": 2}]}))
	# A stage lost to gaffes ends with the whole limit on the counter.
	RunLevel.finish_stage(GameState, LevelRunner.LOST, 0, [], true, 5)
	assert_eq(GameState.gaffe_total, 5, "the gaffes go on the total")
	assert_eq(int(GameState.awareness["district"]), 20, "5 is under both thresholds")
	GameState.level_cleared_units.erase("LV_AW")
	GameState.level_last_completed_at.erase("LV_AW")


func test_a_non_combat_stage_never_costs_awareness() -> void:
	RunLevel.begin_level(GameState, LevelRunner.new({"level_id": "LV_AW2", "stages": [
		{"seq": 1, "stage_id": "ST07", "mode": "Non-combat", "time_units": 2}]}))
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 4)
	assert_eq(int(GameState.awareness["district"]), 20)
	GameState.level_cleared_units.erase("LV_AW2")
	GameState.level_last_completed_at.erase("LV_AW2")


func test_awareness_is_saved_with_the_run() -> void:
	RunAwareness.apply_delta(GameState, "district", 7)
	assert_eq(int((GameState.to_save()["awareness"] as Dictionary)["district"]), 27)


func test_winning_a_town_hall_raises_district_awareness() -> void:
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level({"level_id": "LVAW3", "stage_1": "ST05"})))
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 0)
	assert_eq(int(GameState.awareness["district"]), 22)
	assert_eq(int(GameState.awareness["national"]), 10)
	GameState.level_cleared_units.erase("LVAW3")
	GameState.level_last_completed_at.erase("LVAW3")


func test_losing_a_press_conference_earns_no_national_awareness() -> void:
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level({"level_id": "LVAW4", "stage_1": "ST04"})))
	RunLevel.finish_stage(GameState, LevelRunner.LOST, 0, [], false, 0)
	assert_eq(int(GameState.awareness["national"]), 10)
	GameState.level_cleared_units.erase("LVAW4")
	GameState.level_last_completed_at.erase("LVAW4")


func test_a_flipped_bill_adds_national_awareness() -> void:
	var before := int(GameState.awareness["national"])
	GameState.bills_flipped_by_influence.erase("BI99")
	RunParties.record_bill_flip(GameState, "BI99")
	assert_eq(int(GameState.awareness["national"]), before + 3)
	GameState.bills_flipped_by_influence.erase("BI99")

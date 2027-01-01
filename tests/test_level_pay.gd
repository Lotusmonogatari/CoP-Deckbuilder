extends GutTest
## The bonus for finishing a gauntlet (RunLevelPay): rolled once, told on the last result card, and paid as told. And what every
## giver of Funds says when the Funds limit turns some of them away (2026-12-30).

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.owned_modifiers = []


func after_each() -> void:
	RunLevel.end_level(GameState)
	GameState.load_save(_saved)


## A two-stop level on its last stop, with a bonus wide enough that two rolls would not agree by luck.
func _on_last_stop(extra: Dictionary = {}) -> Dictionary:
	var level: Dictionary = DataDB.playtest_level.duplicate(true)
	level.merge({"level_id": "LV_PAY", "bonus_win_range_yen": {"min": 1000, "max": 60000}, "bonus_win_range_xp": {"min": 3, "max": 3},
		"win_delta_bo03": {"min": 2, "max": 2}}, true)
	RunLevel.begin_level(GameState, LevelRunner.new(level))
	GameState.level_runner.index = GameState.level_runner.stage_count() - 1
	(GameState.level_runner.current_stage() as Dictionary).merge(extra, true)
	return GameState.level_runner.current_stage()


func _room(amount: int) -> void:
	GameState.meta["Funds"] = RunMeta.funds_limit(GameState) - amount


func test_the_bonus_is_rolled_once_and_paid_as_told() -> void:
	var stage := _on_last_stop({"win_delta_yen": 5000})
	GameState.meta["Funds"] = 0
	var told := StageWorth.of(stage, 0, "win")
	var bonus := int(RunLevelPay.planned(GameState)["meta"]["Funds"])
	assert_string_contains("\n".join(told["lines"]), Phrase.meta_amount("Funds", bonus, true))
	assert_eq(StageWorth.of(stage, 0, "win"), told, "asking twice does not roll twice")
	assert_eq(int(told["orgs"]["BO03"]), 2)
	var standing := int(GameState.booster_standing["BO03"])
	assert_true(RunLevel.finish_stage(GameState, "win"), "the level is over")
	assert_eq(int(GameState.meta["Funds"]), int(RunLevel.paid_stage_of(GameState, stage, "win")["win_delta_yen"]) + bonus)
	assert_eq(int(GameState.booster_standing["BO03"]), standing + 2)


## The bonus's organizations never read as part of the list before them (Cameron's report, 2027-01-01: one medal both up and down).
func test_the_bonus_organizations_have_a_heading() -> void:
	var stage := _on_last_stop()
	var column := VBoxContainer.new()
	var body := Label.new()
	column.add_child(body)
	add_child_autofree(column)
	StageWorth.add_to(body, stage)
	var box := column.get_node("BonusChips")
	assert_eq((box.get_child(0) as Label).text, Text.say("outcome.gauntlet_orgs"))
	assert_not_null(box.find_child("OrgChip_BO03", true, false))


func test_what_the_limit_turned_away_counts_the_bonus_too() -> void:
	var stage := _on_last_stop({"win_delta_yen": 5000})
	_room(1000)
	var told := StageWorth.of(stage, 0, "win")
	var asked := int(RunLevel.paid_stage_of(GameState, stage, "win")["win_delta_yen"]) + int(RunLevelPay.planned(GameState)["meta"]["Funds"])
	assert_eq(int(told["over"]), asked - 1000)
	RunLevel.finish_stage(GameState, "win")
	assert_eq(int(GameState.meta["Funds"]), RunMeta.funds_limit(GameState))


func test_no_bonus_before_the_last_stop_or_for_a_loss() -> void:
	var stage := _on_last_stop()
	assert_false(RunLevelPay.is_won_by(GameState, "retry"))
	assert_eq(RunLevelPay.is_won_by(GameState, "loss"), not LevelRunner.loss_ends_level(stage))
	GameState.level_runner.index = 0
	assert_false(RunLevelPay.is_won_by(GameState, "win"))
	assert_eq(StageWorth.of(GameState.level_runner.current_stage(), 0, "win")["orgs"], {})


func test_closing_the_game_on_the_card_keeps_the_roll() -> void:
	_on_last_stop()
	var keep: bool = SaveManager.enabled
	SaveManager.enabled = false
	RunLevel.record_pending_stage_result(GameState, {"outcome": "win"})
	SaveManager.enabled = keep
	var plan: Dictionary = GameState.level_pay_plan.duplicate(true)
	assert_false(plan.is_empty(), "rolled before the save is written")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.load_save(saved)
	assert_eq(int(GameState.level_pay_plan["meta"]["Funds"]), int(plan["meta"]["Funds"]))


func test_a_new_level_starts_with_no_roll_left_over() -> void:
	_on_last_stop()
	RunLevelPay.planned(GameState)
	RunLevel.begin_level(GameState, LevelRunner.new(DataDB.playtest_level))
	assert_true((GameState.level_pay_plan as Dictionary).is_empty())


func test_an_event_says_the_funds_that_landed_and_the_rest() -> void:
	_room(4000)
	var lines := RunEvents._apply_choice_numbers(GameState, {"funds_delta": {"min": 10000, "max": 10000}}, StaffTasks.STRONG, "x")
	assert_string_contains(lines[0], Phrase.meta_amount("Funds", 4000, true))
	assert_eq(lines[1], RunMeta.funds_over_line(GameState, 6000))


func test_a_venue_gift_at_the_limit_is_not_silent() -> void:
	_room(0)
	assert_eq(RunVenues._give_activity_effects(GameState, null, null, 5000), [RunMeta.funds_over_line(GameState, 5000)] as Array[String])


func test_a_bars_weekly_pay_is_reported_as_it_landed() -> void:
	var row: Dictionary = DataDB.bars[0]
	_room(0)
	GameState.alignment_bars = GameState.alignment_bars.duplicate(true)
	var pay := RunBars._pay(GameState, row)
	assert_eq(int(pay["funds"]), 0, "nothing fits")
	assert_eq(int(pay["funds_over"]), int(RunBars.weekly_pay(GameState, str(row["bar_id"]), RunBars.value_of(GameState, str(row["bar_id"])))["funds"]))

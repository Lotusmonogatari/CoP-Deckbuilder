extends GutTest
## The party whip's weekly Directive (2026-11-29, Cameron): PartyWeeklyTarget's rules, the data, and the run's week-end settlement.


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	_vote_held_days_ago(100)   # the whip waits for this vote (2026-12-28); the tests about the wait set their own


## Puts the vote the whip waits for in the log, that many days before today.
func _vote_held_days_ago(days: int) -> void:
	GameState.decision_log[str(DataDB.get_rule("directive_after_scene", ""))] = {"day": WeekCalendar.today_number(GameState.calendar, RunCalendar.calendar_config(GameState)) - days, "choice": "A"}


# --- The rules --------------------------------------------------------------

func test_a_range_reads_low_to_high_and_a_broken_one_is_not_ok() -> void:
	assert_eq(PartyWeeklyTarget.parse_range("40-100"), {"ok": true, "low": 40, "high": 100})
	assert_eq(PartyWeeklyTarget.parse_range(" 0-30 "), {"ok": true, "low": 0, "high": 30})
	assert_false(bool(PartyWeeklyTarget.parse_range("40")["ok"]))
	assert_false(bool(PartyWeeklyTarget.parse_range("a-b")["ok"]))
	assert_false(bool(PartyWeeklyTarget.parse_range("")["ok"]))


func test_only_the_partys_rows_whose_range_holds_the_standing_are_eligible() -> void:
	var rows := [
		{"party_id": "PT01", "booster_id": "BO10", "range": "0-30", "target_change": 5},
		{"party_id": "PT01", "booster_id": "BO10", "range": "40-100", "target_change": -15},
		{"party_id": "PT02", "booster_id": "BO10", "range": "0-30", "target_change": 5},
		{"party_id": "PT01", "booster_id": "BO11", "range": "0-100", "target_change": 10},
	]
	var found := PartyWeeklyTarget.eligible(rows, "PT01", {"BO10": 20, "BO11": 50})
	assert_eq(found.size(), 2, "the low range of BO10 and the open range of BO11; not another party's row")
	assert_eq(PartyWeeklyTarget.eligible(rows, "PT01", {"BO10": 35}).size(), 0, "35 is in neither BO10 range")
	assert_eq(PartyWeeklyTarget.eligible(rows, "PT01", {"BO10": 40})[0]["target_change"], -15, "the range includes its ends")
	assert_eq(PartyWeeklyTarget.eligible(rows, "PT01", {}).size(), 0, "an organization with no standing never matches")


func test_a_row_with_no_target_change_is_never_eligible() -> void:
	assert_eq(PartyWeeklyTarget.eligible([{"party_id": "PT01", "booster_id": "BO10", "range": "0-100", "target_change": 0}], "PT01", {"BO10": 50}).size(), 0)


func test_the_roll_picks_a_row_and_an_empty_list_picks_nothing() -> void:
	var rows := [{"id": "a"}, {"id": "b"}, {"id": "c"}]
	assert_eq(PartyWeeklyTarget.pick(rows, 0.0)["id"], "a")
	assert_eq(PartyWeeklyTarget.pick(rows, 0.5)["id"], "b")
	assert_eq(PartyWeeklyTarget.pick(rows, 0.999)["id"], "c")
	assert_eq(PartyWeeklyTarget.pick(rows, 1.0)["id"], "c", "a roll of 1 stays inside the list")
	assert_eq(PartyWeeklyTarget.pick([], 0.4), {})


func test_a_rise_is_met_by_that_much_or_more_and_a_fall_by_that_much_or_more() -> void:
	var rise := PartyWeeklyTarget.make({"party_id": "PT01", "booster_id": "BO10", "target_change": 10, "reward": [], "penalty": []}, 3, 40)
	assert_false(PartyWeeklyTarget.is_met(rise, 49), "+9 is short")
	assert_true(PartyWeeklyTarget.is_met(rise, 50), "+10 is enough")
	assert_true(PartyWeeklyTarget.is_met(rise, 60), "more is fine")
	assert_false(PartyWeeklyTarget.is_met(rise, 30), "a fall does not meet a rise")
	var fall := PartyWeeklyTarget.make({"party_id": "PT01", "booster_id": "BO10", "target_change": -15, "reward": [], "penalty": []}, 3, 60)
	assert_false(PartyWeeklyTarget.is_met(fall, 46), "-14 is short")
	assert_true(PartyWeeklyTarget.is_met(fall, 45), "-15 is enough")
	assert_true(PartyWeeklyTarget.is_met(fall, 10), "more is fine")
	assert_false(PartyWeeklyTarget.is_met(fall, 70), "a rise does not meet a fall")
	assert_eq(PartyWeeklyTarget.moved(fall, 45), -15)


func test_the_cue_names_the_organization_and_the_party_leader() -> void:
	var directive := {"cue": "{Party Leader} is meeting the {Booster Name} next week."}
	assert_eq(PartyWeeklyTarget.cue_text(directive, "Labor Federation", "Kenji Aoki"), "Kenji Aoki is meeting the Labor Federation next week.")


# --- The data ---------------------------------------------------------------

func test_every_row_names_a_real_party_and_organization_with_a_usable_range_and_target() -> void:
	assert_gt(DataDB.party_weekly_targets.size(), 100)
	for row: Dictionary in DataDB.party_weekly_targets:
		var where := "%s %s" % [row["party_id"], row["booster_id"]]
		assert_false(DataDB.get_party_by_id(str(row["party_id"])).is_empty(), where)
		assert_false(DataDB.get_booster(str(row["booster_id"])).is_empty(), where)
		assert_true(bool(PartyWeeklyTarget.parse_range(str(row["range"]))["ok"]), where)
		assert_ne(int(row["target_change"]), 0, where)
		assert_false((row["reward"] as Array).is_empty(), where)
		assert_false((row["penalty"] as Array).is_empty(), where)


# --- The run ----------------------------------------------------------------

func _row(booster: String, low: int, high: int, target: int) -> Dictionary:
	return {"party_id": RunVenues._player_party_id(GameState), "booster_id": booster, "booster_name": "x", "directive_cue": "Cue for the {Booster Name}.",
		"range": "%d-%d" % [low, high], "target_change": target, "reward": [{"target": "BO01", "delta": 3}], "penalty": [{"target": "BO01", "delta": -4}]}


func test_a_week_with_a_matching_row_gets_a_directive_with_the_starting_standing() -> void:
	DataDB.party_weekly_targets = [_row("BO10", 0, 100, 10)]
	GameState.booster_standing["BO10"] = 42
	RunDirective.ensure_weekly_directive(GameState)
	assert_true(RunDirective.weekly_directive_active(GameState))
	assert_true(RunDirective.weekly_directive_unseen(GameState))
	assert_eq(GameState.weekly_directive["start"], 42)
	assert_eq(GameState.weekly_directive["target"], 10)
	var view := RunDirective.weekly_directive_view(GameState)
	assert_eq(view["booster"], str(DataDB.get_booster("BO10")["name_en"]))
	assert_eq(str(view["cue"]), "Cue for the %s." % str(DataDB.get_booster("BO10")["name_en"]))
	RunDirective.mark_weekly_directive_seen(GameState)
	assert_false(RunDirective.weekly_directive_unseen(GameState))


func test_a_directive_reaches_the_player_in_two_steps_cue_then_information() -> void:
	DataDB.party_weekly_targets = [_row("BO10", 0, 100, 10)]
	GameState.booster_standing["BO10"] = 40
	RunDirective.ensure_weekly_directive(GameState)
	assert_true(RunDirective.weekly_directive_cue_unseen(GameState), "first the whip's cue")
	assert_true(RunDirective.weekly_directive_unseen(GameState))
	RunDirective.mark_weekly_directive_cue_seen(GameState)
	assert_false(RunDirective.weekly_directive_cue_unseen(GameState), "the cue is read")
	assert_true(RunDirective.weekly_directive_unseen(GameState), "the information card is still to come")
	RunDirective.mark_weekly_directive_seen(GameState)
	assert_false(RunDirective.weekly_directive_unseen(GameState))
	assert_eq(str(RunDirective.weekly_directive_view(GameState)["whip_id"]), str(DataDB.get_party_by_id(RunVenues._player_party_id(GameState))["chief_whip_opp_id"]), "the whip is the party's Chief Whip")


func test_the_vote_the_whip_waits_for_is_a_real_scene() -> void:
	var id := str(DataDB.get_rule("directive_after_scene", ""))
	assert_true(id.is_empty() or DataDB.decision_scenes.any(func(scene: Dictionary) -> bool: return str(scene.get("scene_id", "")) == id), id)


func test_no_directive_comes_before_the_vote_or_within_the_wait_after_it() -> void:
	DataDB.party_weekly_targets = [_row("BO10", 0, 100, 10)]
	GameState.booster_standing["BO10"] = 40
	var wait := Levers.whole("directive_wait_days")
	GameState.decision_log.clear()
	RunDirective.ensure_weekly_directive(GameState)
	assert_false(RunDirective.weekly_directive_active(GameState), "the vote has not been held")
	GameState.weekly_directive = {}
	_vote_held_days_ago(wait - 1)
	RunDirective.ensure_weekly_directive(GameState)
	assert_false(RunDirective.weekly_directive_active(GameState), "held, but too lately")
	GameState.weekly_directive = {}
	_vote_held_days_ago(wait)
	RunDirective.ensure_weekly_directive(GameState)
	assert_true(RunDirective.weekly_directive_active(GameState), "the wait is over at this week's start")


func test_a_vote_in_midweek_waits_for_the_monday_after_the_wait() -> void:
	DataDB.party_weekly_targets = [_row("BO10", 0, 100, 10)]
	GameState.booster_standing["BO10"] = 40
	var cfg := RunCalendar.calendar_config(GameState)
	GameState.calendar = {"week": 4, "phase": WeekCalendar.WORK, "hours": 2 * int(cfg["workday_hours"])}   # a Wednesday
	_vote_held_days_ago(0)
	var began := -1
	for week in range(5, 9):
		GameState.calendar = {"week": week, "phase": WeekCalendar.WORK, "hours": 0}
		RunDirective.ensure_weekly_directive(GameState)
		if RunDirective.weekly_directive_active(GameState):
			began = week
			break
	assert_eq(began, 4 + ceili((2 + Levers.num("directive_wait_days")) / 7.0))


func test_a_week_with_no_matching_row_has_no_directive_and_is_not_rolled_again() -> void:
	DataDB.party_weekly_targets = [_row("BO10", 90, 100, 5)]
	GameState.booster_standing["BO10"] = 20
	RunDirective.ensure_weekly_directive(GameState)
	assert_false(RunDirective.weekly_directive_active(GameState))
	GameState.booster_standing["BO10"] = 95   # the standing moves into the range mid-week: still nothing this week
	RunDirective.ensure_weekly_directive(GameState)
	assert_false(RunDirective.weekly_directive_active(GameState), "a week with nothing to give stays that way")
	assert_eq(RunDirective.settle_weekly_directive(GameState), [] as Array[String])


func test_meeting_the_target_pays_the_reward_and_missing_it_charges_the_penalty() -> void:
	DataDB.party_weekly_targets = [_row("BO10", 0, 100, 10)]
	GameState.booster_standing["BO10"] = 40
	GameState.booster_standing["BO01"] = 50
	RunDirective.ensure_weekly_directive(GameState)
	GameState.booster_standing["BO10"] = 52
	var lines := RunDirective.settle_weekly_directive(GameState)
	assert_eq(lines.size(), 1)
	assert_eq(GameState.booster_standing["BO01"], 53, "the reward +3")
	assert_false(RunDirective.weekly_directive_active(GameState), "settling clears the Directive")
	GameState.calendar["week"] = int(GameState.calendar["week"]) + 1
	GameState.booster_standing["BO10"] = 40
	RunDirective.ensure_weekly_directive(GameState)
	GameState.booster_standing["BO10"] = 45
	RunDirective.settle_weekly_directive(GameState)
	assert_eq(GameState.booster_standing["BO01"], 49, "the penalty -4 after a +5 that fell short of +10")


func test_going_home_settles_the_week_before_anything_else_moves_and_rolls_the_next() -> void:
	DataDB.party_weekly_targets = [_row("BO10", 0, 100, 5)]
	GameState.booster_standing["BO10"] = 40
	GameState.booster_standing["BO01"] = 50
	RunDirective.ensure_weekly_directive(GameState)
	GameState.booster_standing["BO10"] = 46
	var result := GameState.go_home()
	assert_eq((result["directive"] as Array).size(), 1, "the report says what happened")
	assert_true(RunDirective.weekly_directive_active(GameState), "the new week has its own Directive")
	assert_eq(int(GameState.weekly_directive["week"]), int(GameState.calendar["week"]))
	assert_false(bool(GameState.weekly_directive["seen"]), "and it waits to be read")


func test_the_directive_is_saved_with_the_run_and_comes_back() -> void:
	DataDB.party_weekly_targets = [_row("BO10", 0, 100, 10)]
	GameState.booster_standing["BO10"] = 40
	RunDirective.ensure_weekly_directive(GameState)
	RunDirective.mark_weekly_directive_seen(GameState)
	var saved: Dictionary = GameState.to_save()
	assert_true(saved.has("weekly_directive"))
	GameState.weekly_directive = {}
	GameState.load_save(saved)
	assert_true(RunDirective.weekly_directive_active(GameState))
	assert_eq(GameState.weekly_directive["start"], 40)
	assert_true(bool(GameState.weekly_directive["seen"]), "a card already read is not shown again")

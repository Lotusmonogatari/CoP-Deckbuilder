extends GutTest
## The alignment bars (2026-12-24, Cameron): bands, drift, weekly pay after the first landing, a moment every few weeks, rooms on a
## topic, and saving.

var _saved: Dictionary = {}


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	GameState.run_seed = 4242


func after_each() -> void:
	GameState.load_save(_saved)


func _active_bar() -> Dictionary:
	for bar: Dictionary in DataDB.bars:
		if AlignmentBars.is_active(bar):
			return bar
	return {}


func _region_of(bar_id: String) -> String:
	for link: Dictionary in DataDB.region_bars:
		if str(link["bar_id"]) == bar_id:
			return str(link["region_id"])
	return ""


func _open() -> String:
	var bar_id := str(_active_bar()["bar_id"])
	RunBars.open_for_region(GameState, _region_of(bar_id))
	return bar_id


func test_every_value_of_a_bar_has_one_band() -> void:
	for bar: Dictionary in DataDB.bars:
		for value in range(int(bar["min"]), int(bar["max"]) + 1):
			var hits := AlignmentBars.bands_of(DataDB.bar_bands, bar).filter(func(b: Dictionary) -> bool: return AlignmentBars.in_range(b, value))
			assert_eq(hits.size(), 1, "%s at %d" % [bar["bar_id"], value])


func test_drift_stays_in_its_limits_and_repeats_for_the_same_run() -> void:
	var bar := _active_bar()
	var kinds := {}
	for week in 200:
		var step := AlignmentBars.drift(bar, 7, week)
		assert_between(step, int(bar["drift_min"]), int(bar["drift_max"]))
		assert_eq(step, AlignmentBars.drift(bar, 7, week))
		kinds[step] = true
	assert_eq(kinds.size(), int(bar["drift_max"]) - int(bar["drift_min"]) + 1, "every step of the drift comes up")


func test_a_bar_never_leaves_its_ends() -> void:
	var bar := _active_bar()
	assert_eq(AlignmentBars.moved(bar, int(bar["max"]) - 1, 50), int(bar["max"]))
	assert_eq(AlignmentBars.moved(bar, int(bar["min"]) + 1, -50), int(bar["min"]))


func test_before_the_first_landing_the_bar_rests_and_pays_nothing() -> void:
	var bar := _active_bar()
	for week in 5:
		assert_eq(RunBars.settle_week(GameState), [] as Array[Dictionary])
		GameState.calendar["week"] = int(GameState.calendar["week"]) + 1
	assert_eq(RunBars.value_of(GameState, str(bar["bar_id"])), AlignmentBars.start_of(bar))
	assert_eq(RunBars.move(GameState, str(bar["bar_id"]), 5, RunBars.WHY_TOPIC), 0, "nothing moves it either")


func test_landing_opens_only_active_bars_and_only_once() -> void:
	var bar_id := _open()
	assert_true(RunBars.is_open(GameState, bar_id))
	assert_eq(RunBars.open_for_region(GameState, _region_of(bar_id)), [] as Array[String])
	for link: Dictionary in DataDB.region_bars:
		if not AlignmentBars.is_active(AlignmentBars.find(DataDB.bars, str(link["bar_id"]))):
			assert_eq(RunBars.open_for_region(GameState, str(link["region_id"])), [] as Array[String])


func test_an_open_bar_pays_the_players_party_only_in_its_range() -> void:
	var bar_id := _open()
	var own := RunParties.own_party_id(GameState)
	for goal: Dictionary in DataDB.bar_goals:
		if str(goal["bar_id"]) != bar_id or str(goal["kind"]) != AlignmentBars.PARTY:
			continue
		var pay := RunBars.weekly_pay(GameState, bar_id, int(goal["min"]))
		if str(goal["who"]) == own:
			assert_eq(int(pay["party"]), int(goal["party_support"]))
			assert_eq(int(pay["funds"]), int(goal["funds"]))
		elif not AlignmentBars.in_range(_goal_of(bar_id, own), int(goal["min"])):
			assert_eq(int(pay["party"]), 0, "another party's range pays nothing")


func _goal_of(bar_id: String, who: String) -> Dictionary:
	for goal: Dictionary in DataDB.bar_goals:
		if str(goal["bar_id"]) == bar_id and str(goal["who"]) == who:
			return goal
	return {}


func test_the_week_pays_for_where_the_bar_stood_before_it_drifts() -> void:
	var bar_id := _open()
	var goal := _goal_of(bar_id, RunParties.own_party_id(GameState))
	GameState.alignment_bars[bar_id]["value"] = int(goal["max"])   # any upward drift would leave the range
	GameState.meta["Party support"] = 40
	var report: Dictionary = RunBars.settle_week(GameState)[0]
	assert_eq(int(report["party"]), int(goal["party_support"]))
	assert_eq(int(GameState.meta["Party support"]), 40 + int(goal["party_support"]))
	assert_eq(int(report["after"]), clampi(int(goal["max"]) + int(report["drift"]) + int(report["moment_change"]), 0, 100))


func test_an_organization_gains_while_the_bar_stands_in_its_range() -> void:
	var bar_id := _open()
	for goal: Dictionary in DataDB.bar_goals:
		if str(goal["bar_id"]) == bar_id and str(goal["kind"]) == AlignmentBars.ORGANIZATION:
			var pay: Dictionary = RunBars.weekly_pay(GameState, bar_id, int(goal["min"]))["organizations"]
			assert_true(pay.has(str(goal["who"])), str(goal["who"]))


func test_a_moment_comes_every_third_week_and_is_in_the_news() -> void:
	var bar_id := _open()
	var every := Levers.whole("bar_moment_every_weeks")
	for week in every * 4:
		var report: Dictionary = RunBars.settle_week(GameState)[0]
		assert_eq(str(report["moment"]) != "", (week + 1) % every == 0, "week %d" % week)
		if str(report["moment"]) != "":
			assert_true(GameState.ticker_facts().has("news:" + str(report["moment"])))
		GameState.calendar["week"] = int(GameState.calendar["week"]) + 1
	assert_eq(GameState.bar_moments_seen.size(), 4, "no moment repeats inside its cooldown")


func test_every_moment_has_a_line_on_the_ticker() -> void:
	for moment: Dictionary in DataDB.bar_moments:
		var lines := OfficeTicker.eligible_lines(DataDB.office_ticker.filter(func(r: Dictionary) -> bool: return str(r.get("condition_target", "")) == str(moment["moment_id"])),
			{}, {}, "", {"news:" + str(moment["moment_id"]): "active"})
		assert_gt(lines.size(), 0, str(moment["moment_id"]))


func test_a_moment_keeps_to_its_season_its_band_and_its_once() -> void:
	var rows := [{"moment_id": "A", "bar_id": "X", "delta": 1, "seasons": ["Winter"]}, {"moment_id": "B", "bar_id": "X", "delta": 1, "only_in_band": "Friction"},
		{"moment_id": "C", "bar_id": "X", "delta": 1, "once": "Y"}, {"moment_id": "D", "bar_id": "X", "delta": 1, "cooldown_weeks": 4}]
	var ids := func(band: String, week: int, seen: Dictionary, month: int) -> Array:
		return AlignmentBars.eligible_moments(rows, "X", band, week, seen, month, {"Winter": [1]}).map(func(m: Dictionary) -> String: return m["moment_id"])
	assert_eq(ids.call("Friction", 10, {}, 1), ["A", "B", "C", "D"])
	assert_eq(ids.call("Stasis", 10, {"C": 1, "D": 8}, 6), [])
	assert_eq(ids.call("Stasis", 12, {"C": 1, "D": 8}, 6), ["D"])


func test_a_won_room_moves_the_bar_to_the_side_the_player_argued() -> void:
	var stage := {"bar_effects_support": [{"target": "BR01", "delta": 4}], "bar_effects_oppose": [{"target": "BR01", "delta": -4}]}
	assert_eq(AlignmentBars.stage_effects(stage, "Support"), {"BR01": 4})
	assert_eq(AlignmentBars.stage_effects(stage, "Oppose"), {"BR01": -4})
	assert_eq(AlignmentBars.stage_effects(stage, ""), {})
	assert_eq(AlignmentBars.stage_effects({}, "Support"), {})


func test_the_bar_remembers_what_moved_it_and_survives_a_save() -> void:
	var bar_id := _open()
	RunBars.move(GameState, bar_id, 3, RunBars.WHY_TOPIC, "TP01")
	RunBars.move(GameState, bar_id, -1, RunBars.WHY_DRIFT)
	var written: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.alignment_bars = {}
	GameState.load_save(written)
	assert_eq(RunBars.value_of(GameState, bar_id), AlignmentBars.start_of(_active_bar()) + 2)
	assert_eq(str(RunBars.history_of(GameState, bar_id)[0]["why"]), RunBars.WHY_DRIFT, "latest first")
	for i in Levers.whole("bar_history_kept") + 5:
		RunBars.move(GameState, bar_id, 1 if i % 2 == 0 else -1, RunBars.WHY_DRIFT)
	assert_eq(RunBars.history_of(GameState, bar_id).size(), Levers.whole("bar_history_kept"))

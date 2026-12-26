extends GutTest
## What happens at the ends of an alignment bar (2026-12-24, Cameron): the folder, the law that stops the drift, the donor group, and the
## emergency motion that overturns the law. test_bar_extreme_rows.gd plays the real rows; these tests bring a country of
## their own: made-up scenes around a real topic level and a real bill level.

const FOLDER := BarExtremeCountry.FOLDER
const ANNOUNCEMENT := BarExtremeCountry.ANNOUNCEMENT
const MOTION := BarExtremeCountry.MOTION

var _saved: Dictionary = {}
var _data: Dictionary = {}
var _bar := ""
var _bill := ""
var _topic_level := ""
var _bill_level := ""


func before_each() -> void:
	_saved = GameState.to_save()
	_data = BarExtremeCountry.keep()
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	GameState.run_seed = 4242
	GameState.dated_events_done = Array(DataDB.events.map(func(e: Dictionary) -> String: return str(e["event_id"])), TYPE_STRING, "", null)
	var made := BarExtremeCountry.build()
	_bar = made["bar"]
	_bill = made["bill"]
	_topic_level = made["topic_level"]
	_bill_level = made["bill_level"]


func after_each() -> void:
	BarExtremeCountry.put_back(_data)
	GameState.load_save(_saved)


func _row() -> Dictionary:
	return DataDB.bar_extremes[0]


func _to(value: int) -> void:
	RunBars.move(GameState, _bar, value - RunBars.value_of(GameState, _bar), RunBars.WHY_TOPIC)


func _edge() -> int:
	return int(RunExtremes.band_of(_row())["max"])


func _vote(bill_id: String, passed: bool, choice: String = "Yes", absent: bool = false) -> void:
	var totals := {"Yes": 60, "No": 30, "Abstain": 11} if passed else {"Yes": 40, "No": 45, "Abstain": 16}
	RunParties.record_floor_vote(GameState, {"bill_id": bill_id}, {"passed": passed, "totals": totals}, choice, absent)


func _next_week() -> void:
	GameState.calendar["week"] = int(GameState.calendar["week"]) + 1


func _on_offer() -> Array:
	return [RunLevel.is_level_discovered(GameState, DataDB.get_level(_topic_level)), RunLevel.is_level_discovered(GameState, DataDB.get_level(_bill_level))]


func _pass_the_law(choice: String = "Yes") -> void:
	_to(_edge())
	RunEvents.apply_event_choice(GameState, FOLDER, "A")
	_vote(_bill, true, choice)


func test_entering_the_extreme_brings_the_folder_and_nothing_else() -> void:
	assert_eq(RunScenes.due_dated_event(GameState), "")
	_to(_edge() + 1)
	assert_eq(RunScenes.due_dated_event(GameState), "", "one point short")
	_to(_edge())
	assert_eq(RunScenes.due_dated_event(GameState), FOLDER)
	assert_eq(_on_offer(), [false, false], "the folder has to be opened")
	assert_false(RunExtremes.drift_stopped(GameState, _bar), "reaching the extreme changes nothing by itself")
	_to(_edge() + 10)
	assert_eq(RunScenes.due_dated_event(GameState), FOLDER, "it stays when the bar drifts back")


func test_taking_it_up_opens_both_levels_for_good() -> void:
	_to(_edge())
	assert_true(bool(RunEvents.apply_event_choice(GameState, FOLDER, "A")["ok"]))
	assert_eq(_on_offer(), [true, true])
	_to(50)
	assert_eq(_on_offer(), [true, true], "the bar drifting back does not close them")
	for week in Levers.whole("bar_folder_gap_weeks") + 1:
		_next_week()
	_to(_edge())
	assert_eq(RunExtremes.due_event(GameState), "", "an open question is not offered again")


func test_a_folder_left_closed_comes_back_with_the_bar_after_the_gap() -> void:
	_to(_edge())
	RunEvents.apply_event_choice(GameState, FOLDER, "B")
	assert_eq(_on_offer(), [false, false])
	_to(50)
	_next_week()
	_to(_edge())
	assert_eq(RunExtremes.due_event(GameState), "", "too soon")
	_to(50)
	for week in Levers.whole("bar_folder_gap_weeks"):
		_next_week()
	_to(_edge())
	assert_eq(RunExtremes.due_event(GameState), FOLDER)
	assert_false(GameState.decision_log.has("DS_T1"), "its scenes can be answered again")


func test_one_folder_a_week_and_a_motion_before_any_folder() -> void:
	var queue := [{"key": "a", "kind": BarExtremes.FOLDER}, {"key": "b", "kind": BarExtremes.FOLDER}, {"key": "c", "kind": BarExtremes.OVERTURN}]
	assert_eq(BarExtremes.next_in_line(queue, -1, 5)["key"], "c")
	assert_eq(BarExtremes.next_in_line(queue.slice(0, 2), -1, 5)["key"], "a", "the oldest first")
	assert_eq(BarExtremes.next_in_line(queue.slice(1, 2), 5, 5), {}, "one a week")
	assert_eq(BarExtremes.next_in_line(queue, 5, 5)["key"], "c", "a motion does not wait for the week")


func test_folders_wait_while_the_player_is_abroad() -> void:
	_to(_edge())
	GameState.office_location = str(DataDB.regions[0]["zone"])
	assert_eq(RunExtremes.due_event(GameState), "")
	GameState.office_location = Offices.CAPITOL
	assert_eq(RunExtremes.due_event(GameState), FOLDER)


func test_the_law_moves_the_bar_stops_its_drift_and_pays_an_aye() -> void:
	_to(_edge())
	RunEvents.apply_event_choice(GameState, FOLDER, "A")
	_vote(_bill, true)
	assert_eq(RunBars.value_of(GameState, _bar), _edge() - 5)
	assert_has(StatuteBook.effect_chips(DataDB.law_effects, _bill, true, StatuteBook.ONCE), {"id": _bar, "delta": -5}, "the result shows the country's chip")
	GameState.meta["Funds"] = 0
	var fund := GameState.campaign_fund
	for week in 5:
		for report: Dictionary in RunBars.settle_week(GameState):
			if str(report["bar_id"]) == _bar:
				assert_eq(int(report["drift"]), 0)
				assert_eq((report["donors"] as Array).size(), 1)
	assert_eq(int(GameState.meta["Funds"]), 5 * int(_row()["weekly_funds"]))
	assert_eq(GameState.campaign_fund, fund + 5 * int(_row()["weekly_campaign_fund"]))
	assert_ne(RunBars.move(GameState, _bar, 3, RunBars.WHY_TOPIC), 0, "a won room still moves it")


func test_only_an_aye_earns_the_donors() -> void:
	for choice: String in ["No", "Abstain", "Absent"]:
		GameState.statute_book = []
		_vote(_bill, true, choice, choice == "Absent")
		assert_true(RunExtremes.drift_stopped(GameState, _bar), "the law stops the drift however the player voted")
		assert_eq(RunExtremes.pay_donors(GameState, _bar), [] as Array[Dictionary], choice)


func test_a_failed_bill_only_moves_the_bar() -> void:
	_to(_edge())
	_vote(_bill, false)
	assert_eq(RunBars.value_of(GameState, _bar), _edge() + 2)
	assert_false(RunExtremes.drift_stopped(GameState, _bar))


func test_an_amended_law_moves_the_bar_less() -> void:
	var small := Levers.whole("amendment_law_effect")
	assert_eq(int(StatuteBook.bar_effects(DataDB.law_effects, _bill, true, RunAmendment.law_size(true))[0]["delta"]), maxi(-5, -small))
	assert_eq(int(StatuteBook.bar_effects(DataDB.law_effects, _bill, true)[0]["delta"]), -5, "the row itself is not changed")


func test_the_motion_comes_when_the_bar_is_back_and_its_whip_and_vote_follow() -> void:
	_pass_the_law()
	_to(49)
	assert_eq(RunExtremes.due_event(GameState), "")
	_to(50)
	assert_eq(RunScenes.due_dated_event(GameState), ANNOUNCEMENT)
	RunEvents.apply_event_choice(GameState, ANNOUNCEMENT, "A")
	assert_eq(RunScenes.due_dated_event(GameState), "EV_TEST_WHIP", "the whip the same day")
	RunEvents.apply_event_choice(GameState, "EV_TEST_WHIP", "A")
	RunEvents.apply_event_choice(GameState, "EV_TEST_VOTE", "A")
	assert_eq(str(GameState.pending_activations[-1]["id"]), MOTION, "then the vote, with no debate")
	assert_true(RunExtremes.drift_stopped(GameState, _bar), "the law stands until the vote")
	_to(40)
	_to(55)
	assert_eq(RunExtremes.due_event(GameState), "", "tabled once")


func test_an_overturned_law_ends_and_the_country_opens_again() -> void:
	var city := RunBars.city_of(_bar)
	var level: Dictionary = DataDB.get_level(_topic_level).duplicate(true)
	level["level_id"] = "LV_TEST_CITY"
	level["location"] = city
	level["topic"] = null
	DataDB.levels.append(level)
	_pass_the_law()
	assert_true(RunParties.act_is_settled(GameState, DataDB.get_level(_bill_level)))
	GameState.level_cleared_units = {"LV_TEST_CITY": GameState.time_units, _bill_level: GameState.time_units}
	_to(50)
	for scene: String in [ANNOUNCEMENT, "EV_TEST_WHIP", "EV_TEST_VOTE"]:
		RunEvents.apply_event_choice(GameState, scene, "A")
	_vote(MOTION, true)
	assert_false(RunExtremes.drift_stopped(GameState, _bar))
	assert_eq(RunExtremes.pay_donors(GameState, _bar), [] as Array[Dictionary])
	assert_false(LawGate.met(_bill + " passed", RunStance.law_facts(GameState)), "no line speaks of it as law")
	assert_eq(LawRecord.entry_for({"unlock": "law", "unlock_value": _bill + " passed"}, GameState.statute_book)["bill_id"], _bill, "the Library remembers it")
	assert_false(GameState.level_cleared_units.has("LV_TEST_CITY"), "the country's own levels can be played again")
	assert_eq(_on_offer(), [false, false], "the extreme's levels are held back")
	assert_false(RunParties.act_is_settled(GameState, DataDB.get_level(_bill_level)))
	_next_week()
	_to(_edge())
	assert_eq(RunScenes.due_dated_event(GameState), FOLDER, "until the bar reaches the extreme again")


func test_the_whole_story_can_happen_twice() -> void:
	for round_no in 2:
		_pass_the_law()
		assert_true(BarExtremes.donors_pay(_row(), GameState.statute_book), "round %d" % round_no)
		_to(50)
		assert_eq(RunScenes.due_dated_event(GameState), ANNOUNCEMENT, "round %d" % round_no)
		RunEvents.apply_event_choice(GameState, ANNOUNCEMENT, "A")
		RunEvents.apply_event_choice(GameState, "EV_TEST_WHIP", "A")
		RunEvents.apply_event_choice(GameState, "EV_TEST_VOTE", "A")
		_vote(MOTION, true)
		assert_false(BarExtremes.in_force(_row(), GameState.statute_book), "round %d" % round_no)
		_next_week()


func test_a_bar_already_past_the_middle_has_to_come_back_from_the_extremes_side() -> void:
	var low := {"min": 0, "max": 30}
	var high := {"min": 90, "max": 100}
	assert_true(BarExtremes.came_back(low, 50, 48, 51))
	assert_false(BarExtremes.came_back(low, 50, 57, 50), "falling to 50 from above")
	assert_true(BarExtremes.came_back(high, 50, 52, 50))
	assert_false(BarExtremes.came_back(high, 50, 45, 50))
	assert_true(BarExtremes.entered(high, 89, 90))
	assert_false(BarExtremes.entered(high, 95, 92))
	assert_eq([BarExtremes.points_away(high, 86), BarExtremes.points_away(low, 33), BarExtremes.points_away(low, 12)], [4, 3, 0])


func test_the_line_survives_a_save_and_an_older_save_catches_up() -> void:
	_to(_edge())
	var written: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.bar_extremes = {}
	GameState.load_save(written)
	assert_eq(RunExtremes.due_event(GameState), FOLDER)
	GameState.bar_extremes = {}   # a save from before the extremes were built
	assert_eq(RunExtremes.due_event(GameState), "")
	RunExtremes.catch_up(GameState)
	assert_eq(RunExtremes.due_event(GameState), FOLDER)


func test_a_country_switched_off_never_opens() -> void:
	_row()["active"] = "No (content to come)"
	_to(_edge())
	assert_eq(RunExtremes.due_event(GameState), "")
	assert_eq(InternationalModel.extremes(_bar), [] as Array[Dictionary])


func test_the_player_reads_what_the_vote_does_before_and_after_it() -> void:
	var before := "\n".join(PackedStringArray(RunExtremes.stakes(_bill)))
	assert_string_contains(before, str(_row()["donor_group"]))
	assert_has(StatuteBook.bar_chips(DataDB.law_effects, _bill, true), {"id": _bar, "delta": -5})
	assert_string_contains("\n".join(PackedStringArray(RunExtremes.stakes(MOTION))), RunExtremes.bill_name(_row()))
	assert_eq(RunExtremes.stakes("BI_NONE"), [] as Array[String])
	_to(_edge() + 1)
	assert_eq(InternationalModel.near_extreme(_bar), {"band": str(_row()["band"]), "points": 1})
	_pass_the_law("No")
	assert_true(GameState.last_law_lines.has(Text.say("extreme.donors_missed", RunExtremes.donor_words(_row()))))
	assert_eq(InternationalModel.near_extreme(_bar), {})


func test_every_row_of_the_tab_names_a_bar_and_an_end_band_of_it() -> void:
	var seen := {}
	for row: Dictionary in _data["bar_extremes"]:
		var bar := AlignmentBars.find(DataDB.bars, str(row["bar_id"]))
		var bands := AlignmentBars.bands_of(DataDB.bar_bands, bar)
		assert_true(str(row["band"]) in [str(bands[0]["band"]), str(bands[-1]["band"])], BarExtremes.key_of(row))
		assert_false(seen.has(BarExtremes.key_of(row)))
		seen[BarExtremes.key_of(row)] = true

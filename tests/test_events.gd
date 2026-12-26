extends GutTest
## Events (2026-10-23): Buyable and Random events, fixed choices, variable
## rewards, a level an event can reveal.

var _meta_before: Dictionary = {}
var _xp_before := 0
var _calendar_before: Dictionary = {}
var _units_before := 0
var _discovered_before: Array = []
var _last_before: Dictionary = {}
var _awareness_before: Dictionary = {}
var _dues_before := 0
var _dated_before: Array = []


## A fresh run first: an alignment bar left at an extreme by an earlier test file makes its folder the event that is due (2026-12-26).
func before_all() -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


func before_each() -> void:
	_meta_before = GameState.meta.duplicate()
	_xp_before = GameState.xp
	_calendar_before = GameState.calendar.duplicate()
	_units_before = GameState.time_units
	_discovered_before = GameState.discovered_levels.duplicate()
	_last_before = GameState.event_last_at.duplicate()
	_awareness_before = GameState.awareness.duplicate()
	_dues_before = GameState.dues_balance
	_dated_before = GameState.dated_events_done.duplicate()
	GameState.calendar = WeekCalendar.fresh()
	GameState.event_last_at = {}
	GameState.discovered_levels = []
	GameState.meta["Funds"] = 200000


func after_each() -> void:
	GameState.meta = _meta_before
	GameState.xp = _xp_before
	GameState.calendar = _calendar_before
	GameState.time_units = _units_before
	GameState.discovered_levels.assign(_discovered_before)
	GameState.event_last_at = _last_before
	GameState.awareness = _awareness_before
	GameState.dues_balance = _dues_before
	GameState.dated_events_done.assign(_dated_before)


func _ctx(over: Dictionary = {}) -> Dictionary:
	var base := {"weekend": false, "week_full": false, "hours_left": 40, "funds": 100000, "xp": 0,
		"now": 100, "last_at": {}, "default_cooldown": 24, "district": 30, "national": 30}
	base.merge(over, true)
	return base


func test_the_tabs_ship_events_with_choices() -> void:
	assert_gte(DataDB.events.size(), 12)
	for event: Dictionary in DataDB.events:
		var found := EventEngine.choices_for(DataDB.event_choices, str(event["event_id"]))
		# A vote scene (P15) has one choice, taking your seat; every other event has a real choice to make.
		var is_vote_scene := not DecisionScenes.vote_bill(DecisionScenes.of_event(DataDB.decision_scenes, str(event["event_id"]))).is_empty()
		# A Campaign Moment! that only tells you something (EV127's note, EV134 Stepping Aside; P20) has one choice, going on.
		var scene := DecisionScenes.of_event(DataDB.decision_scenes, str(event["event_id"]))
		var is_narration := CampaignMoments.is_campaign_card(scene) and DecisionScenes.is_mandatory(scene) and found.size() == 1
		# A Mandatory scene that only sets off a hand-made Rumor! or Scandal! (EV139, 2026-12-15) has one choice, facing it.
		var is_accusation_note := false
		if DecisionScenes.is_mandatory(scene) and found.size() == 1:
			for entry: Dictionary in DecisionScenes.parse_activates(scene.get("activates")):
				if str(entry.get("kind")) == DecisionScenes.KIND_ACCUSATION:
					is_accusation_note = true
		assert_gt(found.size(), 0 if (is_vote_scene or is_narration or is_accusation_note) else 1, "%s has choices" % event["event_id"])


func test_choices_come_back_in_letter_order() -> void:
	var letters: Array = []
	for row: Dictionary in EventEngine.choices_for(DataDB.event_choices, "EV32"):
		letters.append(str(row["choice"]))
	assert_eq(letters, ["A", "B", "C"])


func test_weekday_and_weekend_availability() -> void:
	var weekday := {"event_id": "X", "available": "Weekday", "hours": 2}
	var weekend := {"event_id": "Y", "available": "Weekend", "hours": 2}
	assert_eq(EventEngine.refusal(weekday, _ctx()), "")
	assert_eq(EventEngine.refusal(weekday, _ctx({"weekend": true, "hours_left": 8})), EventEngine.REFUSE_WEEKDAY)
	assert_eq(EventEngine.refusal(weekend, _ctx()), EventEngine.REFUSE_WEEKEND)
	assert_eq(EventEngine.refusal(weekend, _ctx({"weekend": true, "hours_left": 8})), "")


func test_a_weekend_event_must_fit_in_the_hours_left() -> void:
	var tour := {"event_id": "X", "available": "Both", "hours": 4}
	assert_eq(EventEngine.refusal(tour, _ctx({"weekend": true, "hours_left": 3})), EventEngine.REFUSE_HOURS)
	assert_eq(EventEngine.refusal(tour, _ctx({"hours_left": 1})), "", "weekdays let the extra hours spill")


func test_a_finished_work_week_refuses_everything() -> void:
	var tour := {"event_id": "X", "available": "Both", "hours": 1}
	assert_eq(EventEngine.refusal(tour, _ctx({"week_full": true})), EventEngine.REFUSE_WEEK_OVER)


func test_price_and_cooldown_refuse() -> void:
	var paid := {"event_id": "X", "available": "Both", "hours": 1, "cost_funds": 50000, "cost_xp": 10}
	assert_eq(EventEngine.refusal(paid, _ctx({"funds": 1000})), EventEngine.REFUSE_FUNDS)
	assert_eq(EventEngine.refusal(paid, _ctx({"xp": 0})), EventEngine.REFUSE_XP)
	assert_eq(EventEngine.refusal(paid, _ctx({"xp": 10})), "")
	assert_eq(EventEngine.refusal(paid, _ctx({"xp": 10, "last_at": {"X": 90}})), EventEngine.REFUSE_COOLDOWN)
	assert_eq(EventEngine.refusal(paid, _ctx({"xp": 10, "last_at": {"X": 70}})), "", "24 hours later")


func test_random_events_wait_for_enough_awareness() -> void:
	var events := [{"event_id": "R1", "trigger": "Random", "available": "Both", "weight": 5, "min_national_awareness": 20},
		{"event_id": "B1", "trigger": "Buyable", "available": "Both", "weight": 5}]
	assert_eq(EventEngine.eligible_random(events, _ctx({"national": 10})).size(), 0)
	assert_eq(EventEngine.eligible_random(events, _ctx({"national": 20})).size(), 1, "never a Buyable event")


func test_a_weighted_pick_follows_the_roll() -> void:
	var events := [{"event_id": "A", "weight": 1}, {"event_id": "B", "weight": 3}]
	assert_eq(str(EventEngine.pick_weighted(events, 0.1)["event_id"]), "A")
	assert_eq(str(EventEngine.pick_weighted(events, 0.5)["event_id"]), "B")
	assert_eq(EventEngine.pick_weighted([], 0.5), {})


func test_arranging_an_event_charges_its_price() -> void:
	assert_true(RunEvents.start_event(GameState, "EV32"))
	assert_eq(int(GameState.meta["Funds"]), 180000)
	GameState.meta["Funds"] = 100
	assert_false(RunEvents.start_event(GameState, "EV32"), "cannot afford it")
	assert_eq(int(GameState.meta["Funds"]), 100)


func test_a_choice_applies_its_rewards_and_spends_the_hours() -> void:
	GameState.awareness = {"district": 20, "national": 10}
	var result := RunEvents.apply_event_choice(GameState, "EV32", "A")
	assert_true(result["ok"])
	assert_eq(int(GameState.calendar["hours"]), 2)
	assert_gte(int(GameState.awareness["district"]), 22)
	assert_lte(int(GameState.awareness["district"]), 23)
	assert_gt((result["lines"] as Array).size(), 0)
	assert_true(GameState.event_last_at.has("EV32"))


func test_a_choice_with_a_price_needs_the_money() -> void:
	GameState.meta["Funds"] = 1000
	assert_false(RunEvents.apply_event_choice(GameState, "EV31", "C")["ok"], "the whole week of spots costs 10,000")
	assert_eq(int(GameState.calendar["hours"]), 0, "nothing happened")
	GameState.meta["Funds"] = 15000
	assert_true(RunEvents.apply_event_choice(GameState, "EV31", "C")["ok"])


func test_a_choice_can_reveal_a_level_that_stays_hidden_until_then() -> void:
	var level := DataDB.get_level("LV35")
	assert_false(RunLevel.is_level_discovered(GameState, level), "LV35 needs discovering")
	var result := RunEvents.apply_event_choice(GameState, "EV17", "A")
	assert_ne(str(result["revealed"]), "")
	assert_true(RunLevel.is_level_discovered(GameState, level))
	assert_true(GameState.discovered_levels.has("LV35"))


func test_ordinary_levels_are_always_discovered() -> void:
	assert_true(RunLevel.is_level_discovered(GameState, DataDB.get_level("LV01")))


func test_a_quiet_roll_consumes_the_chance() -> void:
	DataDB.balance["event_random_chance_percent"] = 0
	GameState.event_roll_due = true
	assert_eq(RunEvents.roll_random_event(GameState), "")
	assert_false(GameState.event_roll_due)
	DataDB.balance["event_random_chance_percent"] = 35


func test_events_are_saved_with_the_run() -> void:
	GameState.discovered_levels = ["LV34"]
	GameState.event_last_at = {"EV32": 12}
	var saved := GameState.to_save()
	assert_eq((saved["discovered_levels"] as Array), ["LV34"])
	assert_eq(int((saved["event_last_at"] as Dictionary)["EV32"]), 12)


func test_the_overdue_reminder_only_arrives_while_dues_are_owed() -> void:
	var found := func(ctx: Dictionary) -> bool:
		for event: Dictionary in EventEngine.eligible_random(DataDB.events, _ctx(ctx)):
			if str(event["event_id"]) == "EV44":
				return true
		return false
	assert_false(found.call({"dues_owed": 0}))
	assert_true(found.call({"dues_owed": 40000}))
	assert_true(GameState.event_context().has("dues_owed"))


func test_paying_part_of_the_dues_writes_down_the_carried_balance() -> void:
	GameState.dues_balance = 100000
	var result := RunEvents.apply_event_choice(GameState, "EV44", "A")
	assert_true(result["ok"])
	assert_eq(GameState.dues_balance, 70000)
	assert_eq(int(GameState.meta["Funds"]), 190000, "the choice costs 10,000")
	GameState.dues_balance = 10000
	GameState.event_last_at = {}
	RunEvents.apply_event_choice(GameState, "EV44", "A")
	assert_eq(GameState.dues_balance, 0, "never below nothing")


func test_a_dues_change_does_nothing_when_nothing_is_owed() -> void:
	GameState.dues_balance = 0
	var result := RunEvents.apply_event_choice(GameState, "EV45", "A")
	assert_eq(GameState.dues_balance, 0)
	for line: String in result["lines"]:
		assert_false(line.begins_with("Dues owed"))


func test_dates_read_as_the_calendar_square_shows_them() -> void:
	var cfg := WeekCalendar.settings(DataDB.balance)
	assert_eq(WeekCalendar.parse_date("18.10.01"), WeekCalendar.today_number(WeekCalendar.fresh(), cfg))
	assert_eq(WeekCalendar.parse_date("18.10.09") - WeekCalendar.parse_date("18.10.01"), 8)
	assert_eq(WeekCalendar.parse_date("18.02.31"), -1, "not a real date")
	assert_eq(WeekCalendar.parse_date("nonsense"), -1)


func test_a_dated_event_is_due_from_its_day_and_only_once() -> void:
	var events := [{"event_id": "E1", "trigger": "Dated", "on_date": "18.10.09"},
		{"event_id": "E2", "trigger": "Random", "on_date": "18.10.09"}]
	var day := WeekCalendar.parse_date("18.10.09")
	assert_eq(EventEngine.due_dated(events, day - 1, []).size(), 0, "the day before")
	assert_eq(EventEngine.due_dated(events, day, []).size(), 1, "the day itself, and never a Random one")
	assert_eq(EventEngine.due_dated(events, day + 20, []).size(), 1, "still due after being busy in a level")
	assert_eq(EventEngine.due_dated(events, day, ["E1"]).size(), 0, "already played")


func test_the_prime_ministers_address_opens_parliament_on_october_15() -> void:
	# Monday 18.10.15 (Cameron, 2026-11-23: parliament opens on October 15): nothing through the first week, its weekend and
	# the second week's Friday before.
	GameState.dated_events_done = []
	GameState.calendar = {"week": 0, "phase": "work", "hours": 39}
	assert_eq(RunScenes.due_dated_event(GameState), "", "Friday 18.10.05")
	GameState.calendar = {"week": 0, "phase": "weekend", "hours": 0}
	assert_eq(RunScenes.due_dated_event(GameState), "", "the weekend before")
	GameState.calendar = {"week": 1, "phase": "work", "hours": 0}
	assert_eq(RunScenes.due_dated_event(GameState), "", "Monday 18.10.08: parliament has not opened")
	GameState.calendar = {"week": 1, "phase": "work", "hours": 39}
	assert_eq(RunScenes.due_dated_event(GameState), "", "Friday 18.10.12")
	GameState.calendar = {"week": 2, "phase": "work", "hours": 0}
	assert_eq(RunScenes.due_dated_event(GameState), "EV47", "Monday 18.10.15, the first thing in the week")
	assert_true(RunEvents.apply_event_choice(GameState, "EV47", "A")["ok"])
	assert_eq(RunScenes.due_dated_event(GameState), "", "played once")
	assert_true(GameState.dated_events_done.has("EV47"))
	assert_true((GameState.to_save()["dated_events_done"] as Array).has("EV47"))


func test_the_address_has_no_choice_that_needs_the_district() -> void:
	# A Decision! event moves the player to the Capitol (the two-offices rules), so
	# none of its choices may send them to the district.
	var found := 0
	for choice: Dictionary in DataDB.event_choices:
		if str(choice.get("event_id", "")) != "EV47":
			continue
		found += 1
		assert_false(str(choice.get("choice_text", "")).to_lower().contains("district"),
			"EV47 %s" % str(choice.get("choice", "")))
	assert_eq(found, 3, "the three choices are still there")


func test_the_speaker_is_found_by_the_titles_column() -> void:
	var speaker := RunScenes.event_speaker(GameState, "EV47")
	assert_eq(str(speaker.get("opp_id", "")), "OP10")
	assert_true(RunScenes.event_speaker(GameState, "EV31").is_empty(), "an event with no speaker")

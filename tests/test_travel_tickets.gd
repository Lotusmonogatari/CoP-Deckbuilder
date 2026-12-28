extends GutTest
## Two offices, slice 4 (2026-11-20): the three tickets, the modes a player can use, what a ticket does when used, and
## the encounters on the train.

var _saved_one_in: Variant


func before_each() -> void:
	GameState.start_new_run("PC04")
	GameState.calendar = WeekCalendar.fresh()
	GameState.office_location = Offices.CAPITOL
	GameState.level_travel = {}
	GameState.inventory = {}
	GameState.travel_encounter = ""
	_saved_one_in = DataDB.balance.get("travel_encounter_one_in")


func after_each() -> void:
	GameState.office_location = Offices.CAPITOL
	GameState.inventory = {}
	DataDB.balance["travel_encounter_one_in"] = _saved_one_in


func test_each_protagonist_is_sold_the_right_tickets() -> void:
	assert_eq(RunOffices.travel_item_id(GameState, Travel.TICKET), "SH42", "the paid train ticket is sold to everyone")
	assert_eq(RunOffices.travel_item_id(GameState, Travel.PLANE), "SH44", "PC04 flies")
	assert_eq(RunOffices.travel_item_id(GameState, Travel.CAR), "", "and has no private car")
	GameState.start_new_run("PC01")
	assert_eq(RunOffices.travel_item_id(GameState, Travel.CAR), "SH43")
	assert_eq(RunOffices.travel_item_id(GameState, Travel.PLANE), "")


func test_the_modes_are_the_pass_and_whatever_tickets_are_held() -> void:
	assert_eq(RunOffices.travel_modes(GameState), [Travel.PASS] as Array[String])
	RunInventory.add_item(GameState, "SH42")
	RunInventory.add_item(GameState, "SH44")
	assert_eq(RunOffices.travel_modes(GameState), [Travel.PASS, Travel.TICKET, Travel.PLANE] as Array[String])


func test_a_paid_ticket_has_the_trains_hours_and_pleases_the_commuter_committee_alone() -> void:
	RunInventory.add_item(GameState, "SH42")
	var before := int(GameState.booster_standing.get("BO14", 0))
	var taxpayers := int(GameState.booster_standing.get("BO23", 0))
	var chamber := int(GameState.booster_standing.get("BO05", 0))
	var left := WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState))
	assert_true(RunOffices.travel(GameState, Travel.TICKET))
	assert_eq(RunInventory.item_count(GameState, "SH42"), 0, "the ticket is handed over")
	assert_eq(WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState)), left - 7, "the same seven hours as the pass")
	assert_eq(int(GameState.booster_standing.get("BO14", 0)), before + 1, "+1 with the Commuter Committee (P17, 2026-11-24)")
	assert_eq(int(GameState.booster_standing.get("BO23", 0)), taxpayers, "no change with the Taxpayers' Alliance any more")
	assert_eq(int(GameState.booster_standing.get("BO05", 0)), chamber, "or the Chamber of Commerce")
	assert_eq(GameState.office_location, Offices.DISTRICT)


func test_a_ticket_mode_is_refused_when_none_is_held() -> void:
	assert_eq(RunOffices.travel_refusal(GameState, Travel.PLANE), Text.say("travel.refuse_no_ticket", {"mode": "plane ticket"}))
	assert_false(RunOffices.travel(GameState, Travel.PLANE))
	assert_eq(GameState.office_location, Offices.CAPITOL)


func test_a_plane_takes_two_hours_from_noheji() -> void:
	RunInventory.add_item(GameState, "SH44")
	var left := WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState))
	assert_true(RunOffices.travel(GameState, Travel.PLANE))
	assert_eq(WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState)), left - 2)
	assert_eq(RunInventory.item_count(GameState, "SH44"), 0)


func test_each_direction_of_a_mixed_level_is_paid_on_its_own() -> void:
	var level := DataDB.get_level("LV10")   # 27 hours, two trips: out and back
	assert_eq(RunOffices.level_travel_rows(GameState, level, []), [], "no ticket, no choice")
	RunInventory.add_item(GameState, "SH44")
	var one_way := [Travel.PLANE, Travel.PASS]
	assert_eq(RunOffices.level_travel_refusal(GameState, level, one_way), "")
	assert_eq(RunOffices.level_trip_hours(GameState, level, one_way), 9, "two by plane, seven by rail")
	assert_ne(RunOffices.level_travel_refusal(GameState, level, [Travel.PLANE, Travel.PLANE]), "", "one ticket is not two")
	RunInventory.add_item(GameState, "SH44")
	var both := [Travel.PLANE, Travel.PLANE]
	assert_eq(RunOffices.level_travel_refusal(GameState, level, both), "")
	assert_eq(RunOffices.level_trip_hours(GameState, level, both), 4)
	assert_eq(RunCalendar.level_calendar_refusal(GameState, level, both), "", "LV10 fits the week by plane (31 hours)")
	RunOffices.pay_level_travel(GameState, level, one_way)
	assert_eq(RunInventory.item_count(GameState, "SH44"), 1, "one trip by plane, one ticket: the other is saved")


func test_the_briefing_has_a_row_for_each_direction_and_counts_the_tickets_left() -> void:
	var level := DataDB.get_level("LV10")
	RunInventory.add_item(GameState, "SH44")
	var rows := RunOffices.level_travel_rows(GameState, level, [])
	assert_eq(rows.map(func(r: Dictionary) -> Array: return [r["to"], r["back"]]), [[Offices.DISTRICT, false], [Offices.CAPITOL, true]])
	for row: Dictionary in rows:
		var by_mode := {}
		for option: Dictionary in row["options"]:
			by_mode[option["mode"]] = option
		assert_true(by_mode[Travel.PASS]["chosen"], "the rail pass until something else is picked")
		assert_eq(by_mode[Travel.PLANE]["left"], 1)
		assert_true(by_mode[Travel.PLANE]["enough"])
	rows = RunOffices.level_travel_rows(GameState, level, [Travel.PLANE])
	var out: Dictionary = rows[0]["options"][1]
	var back: Dictionary = rows[1]["options"][1]
	assert_true(out["chosen"] and out["enough"] and int(out["left"]) == 0, "the ticket is spent on the way out")
	assert_false(back["enough"], "so it cannot pay for the way back")


func test_the_marketplace_sells_a_ticket_only_to_who_it_is_for() -> void:
	assert_true(RunOffices.item_offered(GameState, DataDB.get_shop_item("SH42")))
	assert_true(RunOffices.item_offered(GameState, DataDB.get_shop_item("SH44")))
	assert_false(RunOffices.item_offered(GameState, DataDB.get_shop_item("SH43")))


# --- encounters -------------------------------------------------------------------------

func test_there_are_six_train_encounters_with_a_free_choice_each() -> void:
	var pool := EventEngine.train_events(DataDB.events)
	assert_eq(pool.size(), 6)
	for event: Dictionary in pool:
		var choices := EventEngine.choices_for(DataDB.event_choices, str(event["event_id"]))
		assert_eq(choices.size(), 3, "%s has three choices" % event["event_id"])
		var free := false
		for choice: Dictionary in choices:
			free = free or (choice.get("rewards") == null and choice.get("funds_cost") == null)
		assert_true(free, "%s has a choice that costs and gives nothing" % event["event_id"])
		assert_eq(Offices.normalize(event.get("location")), Offices.EITHER)


func test_an_encounter_happens_by_pass_or_ticket_but_never_by_car_or_plane() -> void:
	OS.unset_environment("COP_NO_RANDOM_EVENTS")
	DataDB.balance["travel_encounter_one_in"] = 1
	var found := RunOffices.roll_travel_encounter(GameState, Travel.PASS)
	assert_eq(str(RunScenes.get_event(GameState, found).get("trigger", "")), "Train", "one in one: always")
	assert_ne(RunOffices.roll_travel_encounter(GameState, Travel.TICKET), "")
	assert_eq(RunOffices.roll_travel_encounter(GameState, Travel.PLANE), "", "a plane skips it")
	assert_eq(RunOffices.roll_travel_encounter(GameState, Travel.CAR), "", "and so does a car")
	DataDB.balance["travel_encounter_one_in"] = 0
	assert_eq(RunOffices.roll_travel_encounter(GameState, Travel.PASS), "", "switched off")
	OS.set_environment("COP_NO_RANDOM_EVENTS", "1")


func test_a_trip_that_brings_an_encounter_keeps_it_until_it_is_shown() -> void:
	OS.unset_environment("COP_NO_RANDOM_EVENTS")
	DataDB.balance["travel_encounter_one_in"] = 1
	assert_true(RunOffices.travel(GameState, Travel.PASS))
	var encounter := RunOffices.take_travel_encounter(GameState)
	assert_ne(encounter, "")
	assert_eq(RunOffices.take_travel_encounter(GameState), "", "said once")
	OS.set_environment("COP_NO_RANDOM_EVENTS", "1")


func test_the_encounter_rate_is_one_trip_in_eight() -> void:
	assert_eq(Levers.whole("travel_encounter_one_in"), 8)


func test_only_pc04_starts_with_plane_tickets() -> void:
	# Cameron, 2026-11-20: PC04 (Noheji, seven hours by rail) starts with four plane tickets; nobody else gets a ticket.
	GameState.start_new_run("PC04")
	assert_eq(RunInventory.item_count(GameState, "SH44"), 4, "PC04 starts with four plane tickets")
	assert_eq(RunOffices.travel_tickets(GameState, Travel.PLANE), 4, "and they count as tickets for the trip")
	for pid: String in ["PC02", "PC03", "PC01"]:
		GameState.start_new_run(pid)
		for item: String in ["SH42", "SH43", "SH44"]:
			assert_eq(RunInventory.item_count(GameState, item), 0, "%s starts with no %s" % [pid, item])
	GameState.start_new_run("PC04")


func test_every_ticket_the_briefing_shows_can_be_used() -> void:
	# A player held one ticket and one car for a gauntlet with two trips, and both buttons were gray (problem report, 2026-12-28).
	GameState.start_new_run("PC02")
	RunInventory.add_item(GameState, "SH42")
	RunInventory.add_item(GameState, "SH43")
	var tried := 0
	for level: Dictionary in DataDB.levels:
		for row: Dictionary in RunOffices.level_travel_rows(GameState, level, []):
			for option: Dictionary in row["options"]:
				tried += 1
				assert_true(bool(option["enough"]), "%s by %s" % [level["level_id"], option["mode"]])
	assert_gt(tried, 0)


func test_a_ticket_out_and_a_car_back_uses_one_of_each() -> void:
	GameState.start_new_run("PC02")
	RunInventory.add_item(GameState, "SH42")
	RunInventory.add_item(GameState, "SH43")
	RunOffices.pay_level_travel(GameState, {"level_id": "X", "travel_trips": 2}, [Travel.TICKET, Travel.CAR])
	assert_eq(RunInventory.item_count(GameState, "SH42"), 0)
	assert_eq(RunInventory.item_count(GameState, "SH43"), 0)

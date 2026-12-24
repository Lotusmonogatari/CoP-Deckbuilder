extends GutTest
## Trips abroad (2026-12-24, Cameron): leaving only from the Capitol on a weekend with a ticket, landing on Monday, a full work week there,
## and home on the Monday after the next weekend. Nothing that belongs at home reaches the player there, and the way home is always open.

var _region: Dictionary


var _saved: Dictionary = {}


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	_region = RunTrips.active_regions()[0]


func after_each() -> void:
	GameState.load_save(_saved)


func _ticket() -> void:
	RunInventory.add_item(GameState, str(_region["ticket_item"]), 1)


## Puts the run on the weekend before `landing` (YY.MM.DD, a Monday).
func _weekend_before(landing: String) -> void:
	var cfg := RunCalendar.calendar_config(GameState)
	GameState.calendar = {"week": 0, "phase": WeekCalendar.WEEKEND, "hours": 0}
	while RunTrips.landing_day(GameState) < WeekCalendar.parse_date(landing):
		GameState.calendar["week"] = int(GameState.calendar["week"]) + 1
	for event: Dictionary in EventEngine.due_dated(DataDB.events, WeekCalendar.today_number(GameState.calendar, cfg), []):
		GameState.dated_events_done.append(str(event["event_id"]))
	for cycle: Dictionary in ElectionCycle.normalized(DataDB.election_cycles):
		if int(cycle["day"]) < RunTrips.landing_day(GameState):
			GameState.election_results.append({"cycle_id": str(cycle["id"])})


func _fly() -> Dictionary:
	_weekend_before("18.11.19")
	_ticket()
	return RunTrips.fly_out(GameState, str(_region["region_id"]))


func test_a_flight_uses_the_weekend_and_lands_on_monday_with_a_full_week() -> void:
	_weekend_before("18.11.19")
	_ticket()
	var landing := RunTrips.landing_day(GameState)
	assert_eq(RunTrips.fly_refusal(GameState, str(_region["region_id"])), "")
	var result := RunTrips.fly_out(GameState, str(_region["region_id"]))
	assert_string_contains(str(result["trip"][0]), WeekCalendar.date_label(landing))
	assert_eq(GameState.office_location, str(_region["zone"]))
	assert_eq(WeekCalendar.today_number(GameState.calendar, RunCalendar.calendar_config(GameState)), landing)
	assert_eq(RunCalendar.work_hours_left(GameState), WeekCalendar.pool_hours(WeekCalendar.WORK, RunCalendar.calendar_config(GameState)))
	assert_eq(RunTrips.tickets_held(GameState, _region), 0, "one ticket, handed over once")
	for bar_id: String in AlignmentBars.bars_of_region(DataDB.region_bars, DataDB.bars, str(_region["region_id"])):
		assert_true(RunBars.is_open(GameState, bar_id), "the first landing starts the bar")


func test_the_player_can_always_get_home() -> void:
	_fly()
	var back := RunTrips.landing_day(GameState)
	assert_eq(RunTrips.home_refusal(GameState), "", "with a full week still ahead")
	assert_false(RunTrips.fly_home(GameState).is_empty())
	assert_eq(GameState.office_location, Offices.CAPITOL)
	assert_eq(WeekCalendar.today_number(GameState.calendar, RunCalendar.calendar_config(GameState)), back, "home on the Monday after the weekend")
	_fly()
	GameState.spend_hours(RunCalendar.work_hours_left(GameState))
	assert_false(RunTrips.fly_home(GameState).is_empty(), "and with no hours left")


func test_when_a_flight_is_refused() -> void:
	var id := str(_region["region_id"])
	_weekend_before("18.11.19")
	assert_ne(RunTrips.fly_refusal(GameState, id), "", "no ticket")
	_ticket()
	GameState.office_location = Offices.DISTRICT
	assert_ne(RunTrips.fly_refusal(GameState, id), "", "from the District")
	GameState.office_location = Offices.CAPITOL
	GameState.spend_hours(RunCalendar.work_hours_left(GameState) - Levers.whole("trip_flight_hours") + 1)
	assert_ne(RunTrips.fly_refusal(GameState, id), "", "too little of the weekend left")
	GameState.calendar["phase"] = WeekCalendar.WORK
	GameState.calendar["hours"] = 0
	assert_ne(RunTrips.fly_refusal(GameState, id), "", "on a workday")
	GameState.spend_hours(RunCalendar.work_hours_left(GameState))
	assert_eq(RunTrips.fly_refusal(GameState, id), "", "the full work week opens the weekend")
	assert_true(RunTrips.fly_out(GameState, "RG_none").is_empty())


func test_a_scene_that_needs_the_player_keeps_them_home() -> void:
	var dated: Dictionary = {}
	for event: Dictionary in DataDB.events:
		var scene := RunScenes.decision_scene_of(GameState, str(event["event_id"]))
		if str(event.get("trigger", "")) == "Dated" and WeekCalendar.parse_date(str(event["on_date"])) > RunTrips.sold_from(_region) \
				and event.get("after_law") == null and (scene.is_empty() or DecisionScenes.is_mandatory(scene)):
			dated = event
			break
	assert_false(dated.is_empty(), "the data has a dated event after the first tickets are sold")
	var day := WeekCalendar.parse_date(str(dated["on_date"]))
	_weekend_before(WeekCalendar.date_label(day - 6))
	GameState.dated_events_done.erase(str(dated["event_id"]))
	_ticket()
	assert_eq(int(RunTrips.needed_at_home(GameState).get("day", -1)), day)
	assert_string_contains(RunTrips.fly_refusal(GameState, str(_region["region_id"])), str(dated["title"]))


func test_nothing_from_home_reaches_the_player_abroad() -> void:
	_fly()
	var zone := GameState.office_location
	for level: Dictionary in RunCalendar.levels_on_offer(GameState):
		assert_eq(str(level.get("location")), zone, str(level["level_id"]))
	for event: Dictionary in RunEvents.buyable_events(GameState):
		assert_eq(str(event.get("location")), zone, str(event["event_id"]))
	for venue: Dictionary in RunVenues.venues_here(GameState):
		assert_eq(str(venue["zone"]), zone)
	assert_false(RunVenues.venues_here(GameState).is_empty(), "there are places to go")
	assert_true(RunVenues.office_activity(GameState).is_empty(), "the desk is at home")
	assert_eq(RunScenes.due_dated_event(GameState), "")
	assert_false(Offices.is_here(Offices.EITHER, zone))
	assert_false(Offices.is_here(null, zone))
	assert_true(Offices.is_told_at(null, zone), "the news is still told")


func test_places_abroad_are_not_on_the_map_at_home() -> void:
	for office: String in [Offices.CAPITOL, Offices.DISTRICT]:
		GameState.office_location = office
		for venue: Dictionary in RunVenues.venues_here(GameState):
			assert_false(Offices.is_abroad(venue["zone"]), str(venue["venue_id"]))


func test_a_week_abroad_has_enough_to_do_every_day() -> void:
	_fly()
	var by_day := 0
	for venue: Dictionary in RunVenues.venues_here(GameState):
		for activity: Dictionary in RunVenues.venue_activities_of(GameState, str(venue["venue_id"])):
			assert_true(VenueRules.is_built(activity), str(activity["activity_id"]))
			by_day += int(activity["hours"]) * (int(activity["per_day"]) if activity.get("per_day") != null else 0)
	assert_gte(by_day, int(RunCalendar.calendar_config(GameState)["workday_hours"]))


func test_the_market_sells_the_ticket_from_its_day_and_never_the_gifts() -> void:
	var ticket := RunTrips.ticket_item(_region)
	_weekend_before("18.11.12")
	assert_false(RunTrips.market_sells(GameState, ticket), "the weekend before")
	GameState.calendar = {"week": int(GameState.calendar["week"]) + 1, "phase": WeekCalendar.WORK, "hours": 0}
	assert_true(RunTrips.market_sells(GameState, ticket))
	assert_true(RunTrips.goods_here(GameState).is_empty(), "nothing at home")
	_fly()
	var goods := RunTrips.goods_here(GameState)
	assert_false(goods.is_empty())
	for item: Dictionary in goods:
		assert_false(RunTrips.market_sells(GameState, item), str(item["item_id"]))
		assert_ne(str(item["item_id"]), str(ticket["item_id"]))
	for item: Dictionary in DataDB.shop:
		if item.get("travel_mode") == "region" and str(item["item_id"]) != str(ticket["item_id"]):
			assert_false(RunTrips.market_sells(GameState, item), "no flights there yet: " + str(item["item_id"]))


func test_a_visit_counts_toward_its_milestones() -> void:
	for activity: Dictionary in DataDB.venue_activities:
		if not VenueRules.deals_lines(activity):
			continue
		var first := DataDB.venue_milestones.filter(func(m: Dictionary) -> bool: return str(m["activity_id"]) == str(activity["activity_id"]) and int(m["count"]) == 1)
		if first.is_empty():
			continue
		if Offices.is_abroad(RunVenues.venue_row(GameState, str(activity["venue_id"])).get("zone")):
			_fly()
		else:
			GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
		var visit := RunVenues.venue_visit(GameState, str(activity["venue_id"]))
		assert_true(bool(visit["ok"]), str(activity["activity_id"]))
		assert_eq((visit["gifts"] as Array).size(), first.size(), str(activity["activity_id"]))
		assert_eq(RunVenues.activity_times_done(GameState, str(activity["activity_id"])), 1)


func test_an_activity_moves_its_bar() -> void:
	_fly()
	for activity: Dictionary in DataDB.venue_activities:
		if not activity.get("bar_effects") is Array:
			continue
		var entry: Dictionary = activity["bar_effects"][0]
		var before := RunBars.value_of(GameState, str(entry["target"]))
		RunMeta._apply_meta_reward(GameState, "Funds", int(activity.get("funds", 0)))
		assert_true(bool(RunVenues.do_activity(GameState, str(activity["activity_id"]))["ok"]))
		assert_eq(RunBars.value_of(GameState, str(entry["target"])), before + int(entry["delta"]))


func test_what_moves_a_bar_is_limited_by_the_week() -> void:
	_fly()
	for activity: Dictionary in DataDB.venue_activities:
		if not activity.get("bar_effects") is Array:
			continue
		var id := str(activity["activity_id"])
		assert_gt(int(activity.get("per_week") if activity.get("per_week") != null else 0), 0, id + " has a weekly limit")
		for _i in int(activity["per_week"]):
			GameState.venue_activity_log = VenueActivities.with_use(GameState.venue_activity_log, id, RunVenues.venue_today(GameState))
		GameState.spend_hours(int(RunCalendar.calendar_config(GameState)["workday_hours"]))
		assert_eq(RunVenues.activity_refusal(GameState, id), Text.say("venue.refuse_week_limit"), "the next day is the same week")
		GameState.calendar = {"week": int(GameState.calendar["week"]) + 1, "phase": WeekCalendar.WORK, "hours": 0}
		assert_eq(RunVenues.activity_left_this_week(GameState, id), int(activity["per_week"]), "a new week starts again")


func test_a_trip_survives_saving() -> void:
	_fly()
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	GameState.load_save(saved)
	assert_eq(GameState.office_location, str(_region["zone"]))

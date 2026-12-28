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


## Puts the run on the weekend before `landing` (YYYY.MM.DD, a Monday).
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
		assert_true(RunBars.is_visited(GameState, bar_id), "from the first landing on, the bar pays")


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


## Answers the scene `scene` follows so that it comes due in the middle of the week abroad, and returns its event's title.
func _due_while_away(scene: Dictionary) -> String:
	var letter := "A"
	for word: String in DecisionScenes.follow_if(scene):
		if word.length() == 1:
			letter = word
			break
	GameState.decision_log[str(scene["follows"])] = {"choice": letter, "day": RunTrips.landing_day(GameState) + 2 - int(scene["delay"])}
	return str(RunScenes.get_event(GameState, str(scene["event_id"])).get("title", ""))


func test_a_follow_up_waits_at_home_and_never_stops_a_flight() -> void:
	# The case Cameron met (2026-12-28): a campaign chain's next visit fell in the week of the freshman delegation.
	var tried := 0
	for scene: Dictionary in DataDB.decision_scenes:
		if not DecisionScenes.is_follow_up(scene) or not DecisionScenes.is_mandatory(scene) or scene.get("delay") == null or scene.get("protagonist") != null \
				or Offices.is_abroad(DecisionScenes.office(scene)) or DecisionScenes.is_whip(scene) or not scene.get("card") in ["Campaign", "Decision"] \
				or RunScenes.get_event(GameState, str(scene["event_id"])).get("after_law") != null:
			continue
		if DecisionScenes.follow_if(scene).any(func(word: String) -> bool: return word.length() > 1):
			continue   # it hangs on a challenge, a vote, or a level, not on the day alone
		GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
		_weekend_before("18.11.19")
		_ticket()
		var title := _due_while_away(scene)
		assert_true(RunTrips.needed_at_home(GameState).is_empty(), title)
		assert_eq(RunTrips.fly_refusal(GameState, str(_region["region_id"])), "", title)
		assert_true(RunTrips.notes(GameState).has(Text.say("trip.waits_line", {"title": title})), "the card names it: " + title)
		RunTrips.fly_out(GameState, str(_region["region_id"]))
		GameState.spend_hours(RunCalendar.work_hours_left(GameState) - 1)
		assert_ne(RunScenes.due_dated_event(GameState), str(scene["event_id"]), "never abroad: " + title)
		RunTrips.fly_home(GameState)
		assert_true(DecisionScenes.due_follow_ups(RunScenes.scenes(GameState), GameState.decision_log, RunTrips._today(GameState)).has(scene), "still due at home: " + title)
		tried += 1
		if tried >= 12:
			break
	assert_gt(tried, 0, "the data has follow-ups to try")


func test_a_donors_test_stands_still_while_the_player_is_away() -> void:
	_weekend_before("18.11.19")
	_ticket()
	var scene_id := ""
	for scene: Dictionary in DataDB.decision_scenes:
		if str(scene.get("activates", "")).contains("challenge:"):
			scene_id = str(scene["scene_id"])
			break
	var today := RunTrips._today(GameState)
	var home := RunTrips.return_day(GameState)
	GameState.campaign_challenges = [CampaignMoments.start_challenge(scene_id, {"activity": "CM01", "count": 3, "days": 14}, today)]
	var title := str(RunScenes.get_event(GameState, str(DecisionScenes.find(DataDB.decision_scenes, scene_id)["event_id"])).get("title", ""))
	assert_true(RunTrips.notes(GameState).has(Text.say("trip.challenge_line", {"title": title})))
	RunTrips.fly_out(GameState, str(_region["region_id"]))
	RunTrips.fly_home(GameState)
	assert_eq(RunTrips._today(GameState), home)
	assert_eq(CampaignMoments.verdict(GameState.campaign_challenges[0], home + 13), "", "all fourteen days are left at home")
	assert_eq(CampaignMoments.verdict(GameState.campaign_challenges[0], home + 14), CampaignMoments.CHALLENGE_FAILED)
	var lost := CampaignMoments.start_challenge(scene_id, {"activity": "CM01", "count": 3, "days": 1}, today - 5)
	assert_eq(CampaignMoments.paused(lost, today, home), lost, "one already lost stays lost")


func test_the_card_says_how_many_campaign_days_a_flight_costs() -> void:
	var cycle: Dictionary = ElectionCycle.normalized(DataDB.election_cycles).filter(func(row: Dictionary) -> bool: return bool(row["player_runs"]))[0]
	_weekend_before("18.11.19")
	assert_true(RunTrips.campaign_days_missed(GameState).is_empty(), "years away")
	_weekend_before(WeekCalendar.date_label(int(cycle["open"]) - 6))
	_ticket()
	var missed := RunTrips.campaign_days_missed(GameState)
	assert_eq(int(missed["count"]), RunTrips.return_day(GameState) - int(cycle["open"]))
	assert_eq(int(missed["total"]), int(cycle["day"]) - int(cycle["open"]))
	assert_true(RunTrips.warnings(GameState).has(Text.say("trip.campaign_warning", {"count": missed["count"], "total": missed["total"],
		"date": WeekCalendar.date_label(int(cycle["open"]))})))
	assert_eq(RunTrips.fly_refusal(GameState, str(_region["region_id"])), "", "a warning, not a refusal")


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
	var due := RunScenes.get_event(GameState, RunScenes.due_dated_event(GameState))
	assert_true(due.is_empty() or str(due["location"]) == zone, "only the city's own story may open")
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
		if item.get("travel_mode") == "region":
			assert_eq(RunTrips.market_sells(GameState, item), RunTrips.tickets_on_sale(GameState, RunTrips.region(str(item["region_id"]))),
				"on sale only for a city with flights, from its day: " + str(item["item_id"]))


func test_a_visit_counts_toward_its_milestones() -> void:
	for activity: Dictionary in DataDB.venue_activities:
		if not VenueRules.deals_lines(activity):
			continue
		var first := DataDB.venue_milestones.filter(func(m: Dictionary) -> bool: return str(m["activity_id"]) == str(activity["activity_id"]) and int(m["count"]) == 1)
		if first.is_empty():
			continue
		var zone := str(RunVenues.venue_row(GameState, str(activity["venue_id"])).get("zone"))
		if Offices.is_abroad(zone):
			_region = RunTrips.active_regions().filter(func(row: Dictionary) -> bool: return str(row["zone"]) == zone)[0]
			GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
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


# --- Scenes on a trip (2026-12-24): one meets the player on the first landing, the rest follow it, there and at home. ----------------

## A city whose trip has a story, and its first scene.
func _story() -> Dictionary:
	for row: Dictionary in RunTrips.active_regions():
		var scene := RunScenes.landing_scene(GameState, str(row["zone"]))
		if not scene.is_empty():
			return {"region": row, "scene": scene}
	return {}


func _land_in_story() -> Dictionary:
	var story := _story()
	_region = story["region"]
	_fly()
	return story["scene"]


func _answer(event_id: String) -> void:
	assert_true(bool(RunEvents.apply_event_choice(GameState, event_id, "A")["ok"]), event_id)


func test_a_scene_meets_the_player_on_the_first_landing_only() -> void:
	var scene := _land_in_story()
	assert_eq(RunScenes.due_dated_event(GameState), str(scene["event_id"]), "it opens on the day of the landing")
	_answer(str(scene["event_id"]))
	assert_ne(RunScenes.due_dated_event(GameState), str(scene["event_id"]))
	GameState.office_location = Offices.CAPITOL
	GameState.office_location = str(_region["zone"])
	assert_ne(RunScenes.due_dated_event(GameState), str(scene["event_id"]), "and never again on a later visit")


func test_a_landing_scene_never_opens_at_home() -> void:
	_story()
	var home := RunScenes.due_dated_event(GameState)
	for scene: Dictionary in DataDB.decision_scenes:
		if DecisionScenes.is_landing(scene):
			assert_ne(home, str(scene["event_id"]))


func test_the_way_home_leads_past_every_scene_that_waits_in_the_city() -> void:
	var first := _land_in_story()
	_answer(str(first["event_id"]))
	var met := 0
	while not RunTrips.waiting_here(GameState).is_empty() and met < 10:
		RunTrips.go_on_to_waiting(GameState)
		var due := RunScenes.due_dated_event(GameState)
		assert_ne(due, "", "the scene opens once its day has come")
		assert_false(RunCalendar.in_weekend(GameState))
		_answer(due)
		met += 1
	assert_gt(met, 0, "the story goes on during the week")
	RunTrips.fly_home(GameState)
	var home := RunScenes.due_dated_event(GameState)
	assert_ne(home, "", "and it is waiting on the Monday at home")
	assert_eq(Offices.normalize(DecisionScenes.office(DecisionScenes.of_event(DataDB.decision_scenes, home))), Offices.CAPITOL)


func test_a_choice_on_a_trip_moves_the_bar_and_is_remembered() -> void:
	_land_in_story()
	for choice: Dictionary in DataDB.event_choices:
		if not (choice.get("bar_effects") is Array):
			continue
		var bar_id := str((choice["bar_effects"] as Array)[0]["target"])
		var before := RunBars.value_of(GameState, bar_id)
		assert_eq(RunBars.on_event_choice(GameState, choice).size(), 1)
		assert_eq(RunBars.value_of(GameState, bar_id) - before, int((choice["bar_effects"] as Array)[0]["delta"]))
		assert_ne(str(InternationalModel.history_line(RunBars.history_of(GameState, bar_id)[0])["text"]), "", "the page names what moved it")
		return
	fail_test("no choice moves a bar")


func test_a_level_abroad_says_what_it_does_to_the_bar() -> void:
	_land_in_story()
	var found := 0
	for level: Dictionary in DataDB.levels:
		if str(level.get("location", "")) != str(_region["zone"]):
			continue
		found += 1
		var expanded := BattleSetup.expand_level(level)
		# One row for each country it moves: the city's own, and since 2026-12-26 sometimes a second.
		var moves := RunBars.level_effects(GameState, expanded, "Support")
		assert_gt(moves.size(), 0, str(level["level_id"]))
		assert_eq(InternationalModel.briefing_countries(expanded).size(), moves.size(), str(level["level_id"]))
		assert_true(RunLevel.is_level_discovered(GameState, level), "%s can be found: nothing else would reveal it" % level["level_id"])
	assert_gt(found, 0)


## A place on the map of a city the player can fly to always has something to do: none is greyed out as Coming soon.
func test_every_place_abroad_has_something_to_do() -> void:
	for region: Dictionary in RunTrips.active_regions():
		for venue: Dictionary in DataDB.venues:
			if str(venue.get("zone", "")) == str(region["zone"]):
				assert_true(DataDB.venue_activities.any(func(activity: Dictionary) -> bool:
					return str(activity.get("venue_id", "")) == str(venue["venue_id"])), "%s has something to do" % venue["venue_id"])


## The cities open one after another, and every list of them follows that order (2026-12-24, Cameron).
func test_cities_open_one_at_a_time_in_the_order_they_are_listed() -> void:
	var before := -1
	for region: Dictionary in RunTrips.active_regions():
		assert_gt(RunTrips.sold_from(region), before, "%s opens after the city listed before it" % region["city"])
		before = RunTrips.sold_from(region)


## The city's own character (who meets the player on landing) has the first seat in every room there that is not a press room, and in its
## Office Hours; a press room is asked by reporters (2026-12-24, Cameron). Holds before and after a side is picked.
func test_the_citys_own_character_leads_every_room_but_the_press() -> void:
	var checked := 0
	for region: Dictionary in RunTrips.active_regions():
		var host := _host_of(region)
		for level: Dictionary in DataDB.levels:
			if str(level.get("location", "")) != str(region["zone"]):
				continue
			for lean: String in ["", "Support", "Oppose"]:
				GameState.bill_stance = {"bill_id": str(level.get("topic", "")), "lean": lean}
				for stage: Dictionary in BattleSetup.expand_level(level)["stages"]:
					var label := "%s %s" % [level["level_id"], stage["stage_id"]]
					if str(stage["mode"]) == "Non-combat":
						assert_eq(str(stage["visitors"][0]["name_en"]), str(host["name"]), label)
					elif str(stage["stage_type"]) == "Colleague Meeting":
						assert_ne(str(stage["opponents"][0]["opp_id"]), str(host["opp_id"]), label + " is a talk with a colleague")
					elif str(stage["stage_type"]) == "Press Conference":
						assert_eq(str(stage["opponents"][0]["role"]), "Journalist", label)
					else:
						assert_eq(str(stage["opponents"][0]["opp_id"]), str(host["opp_id"]), label)
						assert_eq(str(stage["lead_id"]), str(host["opp_id"]), label)
						for verb: String in ["attack", "gain", "block"]:
							assert_false(DataDB.get_bill_opponent_cue_lines(str(level["topic"]), str(host["opp_id"]), str(host["suit_1"]),
								verb, [MemberStance.NEUTRAL], false, str(stage["stage_id"])).is_empty(), "%s has a line of their own to %s" % [label, verb])
					checked += 1
	assert_gt(checked, 0)


## Going back to a city brings new faces: the second Office Hours there seats nobody from the first but the city's own character
## (2026-12-24, Cameron).
func test_a_second_trip_brings_new_visitors() -> void:
	for region: Dictionary in RunTrips.active_regions():
		for level: Dictionary in DataDB.levels:
			if str(level.get("location", "")) != str(region["zone"]):
				continue
			GameState.office_location = str(region["zone"])
			# Half of the room's people are old acquaintances from home, which must not cost them their chair on the second trip.
			GameState.faced_people = {}
			for index in range(0, DataDB.visitors.size(), 2):
				GameState.faced_people[str(DataDB.visitors[index]["visitor_id"])] = 3
			var met: Array[String] = []
			var topic_asked := 0
			for trip in 2:
				for stage: Dictionary in BattleSetup.expand_level(level)["stages"]:
					if str(stage["mode"]) != "Non-combat":
						continue
					for visitor: Dictionary in (stage["visitors"] as Array):
						var who := str(visitor["name_en"])
						assert_true(visitor["question"].get("bill_ids") is Array, "%s asks about the level's topic" % who)
						topic_asked += 1
						if who != str(_host_of(region)["name"]):
							assert_false(met.has(who), "%s was already here last time (%s)" % [who, level["level_id"]])
							met.append(who)
						var id := str(visitor["visitor_id"])
						GameState.faced_people[id] = int(GameState.faced_people.get(id, 0)) + 1
			assert_eq(met.is_empty(), topic_asked == 0)


## Each city's borrowed office has one plain file name, which its trip scenes use too.
func test_a_citys_office_picture_is_a_plain_file_name() -> void:
	var names := {}
	for region: Dictionary in RunTrips.active_regions():
		var picture := RunTrips.office_picture(str(region["zone"]))
		assert_not_null(RegEx.create_from_string("^OFFICE_[A-Z_]+$").search(picture), picture)
		names[picture] = true
	assert_eq(names.size(), RunTrips.active_regions().size())


## Who greets the player in this city: the speaker of its landing scene.
func _host_of(region: Dictionary) -> Dictionary:
	for scene: Dictionary in DataDB.decision_scenes:
		if Offices.normalize(DecisionScenes.office(scene)) == str(region["zone"]):
			var who := DataDB.get_opponent(str(scene.get("speaker", "")))
			if not who.is_empty():
				return who
	return {}


# --- Whose story it is (2026-12-25): the Protagonist column, and two arrivals in one city. ---------------------------------------------

func test_a_scene_marked_for_a_protagonist_never_reaches_another() -> void:
	var marked := DataDB.decision_scenes.filter(func(row: Dictionary) -> bool: return not (row.get("protagonist") as Array if row.get("protagonist") is Array else []).is_empty())
	assert_false(marked.is_empty(), "some scenes belong to one protagonist")
	for person: Dictionary in DataDB.protagonists:
		GameState.start_new_run(str(person["player_id"]))
		var mine := RunScenes.scenes(GameState)
		for scene: Dictionary in marked:
			assert_eq(mine.has(scene), (scene["protagonist"] as Array).has(str(person["player_id"])), "%s for %s" % [scene["scene_id"], person["player_id"]])


## Every protagonist is met by one scene in a city, whatever the day: the freshman's arrival gives way to the committee's.
func test_one_arrival_waits_for_each_protagonist_on_any_day() -> void:
	for person: Dictionary in DataDB.protagonists:
		GameState.start_new_run(str(person["player_id"]))
		for region: Dictionary in RunTrips.active_regions():
			var met := {}
			for landing: Dictionary in DecisionScenes.landing_scenes(RunScenes.scenes(GameState), {}, str(region["zone"])):
				var days: Variant = RunScenes.get_event(GameState, str(landing["event_id"])).get("activation_duration")
				for week in range(0, 60):
					var day := WeekCalendar.parse_date("18.11.12") + week * 7
					if DateWindow.open_on(days, day):
						assert_false(met.has(day), "%s: two scenes meet %s on day %d" % [region["zone"], person["player_id"], day])
						met[day] = true


## Accepting a trip puts its ticket in the inventory, and the result says so.
func test_an_invitation_that_gives_a_ticket_says_so() -> void:
	var tickets := DataDB.regions.map(func(row: Dictionary) -> String: return str(row["ticket_item"]))
	var checked := 0
	for choice: Dictionary in DataDB.event_choices:
		for entry: Variant in (choice["rewards"] as Array if choice.get("rewards") is Array else []):
			var item := str((entry as Dictionary).get("target", ""))
			if tickets.has(item):
				GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
				var result := RunEvents.apply_event_choice(GameState, str(choice["event_id"]), str(choice["choice"]))
				assert_eq(RunInventory.item_count(GameState, item), 1)
				assert_true((result["lines"] as Array).has(Text.say("shop.item_bought", {"name": str(DataDB.get_shop_item(item)["name"])})), str(choice["event_id"]))
				checked += 1
	assert_gt(checked, 0)


## The committee's invitation names every protagonist's levels; each player gets their own three and hears of no others.
func test_an_invitation_opens_only_the_players_own_levels() -> void:
	for person: Dictionary in DataDB.protagonists:
		GameState.start_new_run(str(person["player_id"]))
		for scene: Dictionary in RunScenes.scenes(GameState):
			var named: Array = DecisionScenes.parse_activates(scene.get("activates")).filter(func(entry: Dictionary) -> bool:
				return str(entry["kind"]) == DecisionScenes.KIND_UNLOCK and DataDB.get_level(str(entry["id"])).get("protagonist") is Array)
			if named.is_empty():
				continue
			assert_true(bool(RunEvents.apply_event_choice(GameState, str(scene["event_id"]), "A")["ok"]), str(scene["event_id"]))
			for entry: Dictionary in named:
				var level := DataDB.get_level(str(entry["id"]))
				assert_eq(GameState.discovered_levels.has(str(entry["id"])), RunLevel.level_is_for_player(GameState, level), "%s and %s" % [entry["id"], person["player_id"]])

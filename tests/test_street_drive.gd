extends GutTest
## Senkyokā Drive (2026-12-26): the countdown, the honking, the noise limit, the route and what a drive leaves behind.


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	RunPurchases.open_venue(GameState, GameState.CAMPAIGN_VENUE)


func _people(prefix: String, count: int) -> Array:
	return range(count).map(func(i: int) -> Dictionary: return {"id": "%s%d" % [prefix, i], "name": "x", "title": "", "org": "", "suit": "", "kin": "", "known": true})


func _drive(slower: float = 1.0) -> StreetDrive:
	var game := StreetDrive.new()
	game.setup([{"site": {"site_id": "A"}, "people": _people("a", 3), "limit": 3}, {"site": {"site_id": "B"}, "people": _people("b", 2), "limit": 5}], slower)
	return game


func test_the_countdown_grows_with_the_crowd_and_the_setting_doubles_it() -> void:
	assert_eq(_drive().seconds_left, 3 * Levers.num("drive_seconds_per_visitor"))
	assert_eq(_drive(2.0).seconds_left, 6 * Levers.num("drive_seconds_per_visitor"))


func test_after_zero_the_noise_climbs_to_the_limit_and_nobody_takes_anything() -> void:
	var game := _drive()
	assert_true(game.give("a0", StreetGifts.FINE, 1))
	assert_eq(game.noise(), 0)
	assert_true(game.tick(game.seconds_left), "the first honk")
	assert_eq(game.noise(), 1)
	game.tick(Levers.num("drive_honk_seconds"))
	assert_eq(game.noise(), 2)
	assert_true(game.can_give("a1"))
	game.tick(Levers.num("drive_honk_seconds"))
	assert_true(game.too_loud())
	assert_false(game.give("a1", StreetGifts.FINE, 1))
	assert_eq(game.warmth, 1, "what was taken still counts")


func test_the_megaphone_is_heard_once_by_each_and_adds_noise() -> void:
	var game := _drive()
	assert_eq(game.megaphone(), 3)
	assert_eq(game.megaphone(), 0)
	assert_eq(game.noise(), 2 * Levers.whole("drive_megaphone_noise"))
	assert_eq(game.heard_count(), 3)


func test_nothing_of_a_stop_goes_on_to_the_next_and_the_van_never_turns_back() -> void:
	var game := _drive()
	game.megaphone()
	game.tick(1000.0)
	assert_true(game.drive_on())
	assert_eq(game.noise(), 0)
	assert_false(game.can_give("a1"))
	assert_true(game.can_give("b0"))
	assert_false(game.drive_on())
	assert_true(game.over)


func test_one_thing_for_each_person() -> void:
	var game := _drive()
	assert_true(game.give("a0", StreetGifts.LIKED, 3))
	assert_false(game.give("a0", StreetGifts.LIKED, 3))
	assert_eq(int(game.tally()["liked"]), 1)


func test_the_route_takes_the_stops_not_seen_for_longest_in_order() -> void:
	var ids := ["s1", "s2", "s3", "s4", "s5", "s6"]
	var per_hour := Levers.whole("drive_sites_per_hour")
	assert_eq(StreetDrive.route(ids, 1, {}), ids.slice(0, per_hour))
	assert_eq(StreetDrive.route(ids, 1, {"s1": 5, "s2": 5}), ids.slice(2, 2 + per_hour))
	assert_eq(StreetDrive.route(ids, 3, {"s1": 5}), ids)


## Puts the run into its first campaign, as a candidate with the first van.
func _campaign() -> void:
	RunTestStart.apply(GameState, RunTestStart.row("close"))
	var cycle: Dictionary = ElectionCycle.normalized(DataDB.election_cycles)[0]
	GameState.selection_results = [{"cycle_id": str(cycle["id"]), "outcome": "smd"}]
	GameState.campaign_van_tier = 0


func test_drives_are_for_the_campaign_and_long_ones_need_a_better_van() -> void:
	var by_hours := {}
	for area: Dictionary in RunStreet.areas(GameState):
		by_hours[int(area["hours"])] = str(area["area_id"])
	assert_ne(RunDrive.refusal(GameState, by_hours[1]), "", "not before the campaign")
	_campaign()
	assert_true(RunStreet.campaigning(GameState))
	assert_eq(RunDrive.refusal(GameState, by_hours[1]), "")
	assert_eq(RunDrive.refusal(GameState, by_hours[2]), "")
	assert_ne(RunDrive.refusal(GameState, by_hours[3]), "")
	GameState.campaign_van_tier = 1
	assert_eq(RunDrive.refusal(GameState, by_hours[3]), "")
	GameState.campaign_van_tier = -1
	assert_ne(RunDrive.refusal(GameState, by_hours[1]), "", "no van")


func test_a_drive_warms_its_area_moves_awareness_and_is_done_for_the_day() -> void:
	_campaign()
	var area := str(RunStreet.areas(GameState)[0]["area_id"])
	RunInventory.add_item(GameState, "SH84", 20)
	var set_off := RunDrive.begin(GameState, area, RunOuting.last_box(GameState), 1.0)
	var game: StreetDrive = set_off["game"]
	assert_eq(game.stops.size(), RunDrive.hours_of(area) * Levers.whole("drive_sites_per_hour"))
	var before := RunStreet.warmth(GameState, area)
	var district := int(GameState.awareness["district"])
	var ids: Array = []
	while not game.over:
		game.megaphone()
		for person: Dictionary in game.stop()["people"]:
			assert_false(ids.has(person["id"]), "nobody twice in one drive")
			ids.append(person["id"])
			RunDrive.give(GameState, game, set_off["outing"], person, "SH84")
		game.drive_on()
	var record := RunDrive.finish(GameState, game, set_off["outing"])
	assert_gt(int(record["warmth"]), 0)
	assert_gt(RunStreet.warmth(GameState, area), before)
	assert_true(int(GameState.awareness["district"]) >= district)
	assert_ne(RunDrive.refusal(GameState, area), "", "one drive a day")
	assert_eq(RunOuting.refusal(GameState, RunOuting.STAND), "", "a stand is still open")
	assert_eq(str(RunStreet.main_cause(GameState, area)["cause"]), RunStreet.CAUSE_DRIVE)
	var next := StreetDrive.route(RunStreet.area(area)["sites"], RunDrive.hours_of(area), GameState.street["sites_seen"])
	assert_true(next.any(func(id: String) -> bool: return not (GameState.street["sites_seen"] as Dictionary).has(id)), "the next drive sees new stops")


func test_a_market_gift_fits_in_the_box() -> void:
	for item: Dictionary in DataDB.shop:
		if StreetGifts.is_gift(item):
			RunInventory.add_item(GameState, str(item["item_id"]), 1)
			assert_eq(RunOuting.room_for(GameState, str(item["item_id"]), {}), 1, str(item["name"]))
			return

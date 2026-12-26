extends GutTest
## Hitting the Pavement (2026-12-26): people stop, wait, ask and walk off.


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	RunPurchases.open_venue(GameState, GameState.CAMPAIGN_VENUE)


func _game(extra: Dictionary = {}) -> StreetPavement:
	var people := range(20).map(func(i: int) -> Dictionary: return {"id": "p%d" % i, "name": "x", "title": "", "org": "BO04", "suit": "Earnest", "kin": "Data Driven", "known": true})
	var cards := {}
	for suit: String in ["Earnest", "Emotional", "Data Driven", "Divisive"]:
		cards[suit] = {"card_id": suit, "suit": suit}
	var cfg := {"people": people, "seconds": 60.0, "arrival": 1.0, "patience": 10.0, "one_in": 0, "limit": 2, "seed": 3, "deck": cards.keys(), "cards": cards,
		"ask": func(_p: Dictionary) -> Dictionary: return {"id": "Q", "text": "?", "grades": {"Earnest": "M", "Emotional": "S", "Data Driven": "W", "Divisive": "W"}}}
	cfg.merge(extra, true)
	var game := StreetPavement.new()
	game.setup(cfg)
	return game


func _filled(game: StreetPavement) -> int:
	return game.places.filter(func(p: Dictionary) -> bool: return not p.is_empty()).size()


func test_people_stop_one_by_one_up_to_the_places() -> void:
	var game := _game()
	game.tick(0.01)
	assert_eq(_filled(game), 1)
	for i in 8:
		game.tick(1.0)
	assert_eq(_filled(game), game.places.size())


func test_a_gift_sends_someone_on_and_opens_the_place() -> void:
	var game := _game()
	var at := int(game.tick(0.01)[0]["place"])
	assert_true(game.give(at, 3))
	assert_eq(game.warmth, 3)
	assert_eq(_filled(game), 0)
	assert_false(game.give(at, 3))


func test_patience_runs_out_and_too_many_walk_offs_end_it() -> void:
	var game := _game()
	for i in 40:
		game.tick(1.0)
		if game.over:
			break
	assert_true(game.moved_along)
	assert_eq(game.walked_off, game.limit + 1)


func test_a_question_stops_the_clock_and_pays_for_the_grade_and_the_group() -> void:
	var game := _game({"one_in": 1})
	var at := int(game.tick(0.01)[0]["place"])
	assert_true(game.has_question(at))
	assert_false(game.give(at, 1), "they came for an answer")
	assert_true(game.hear(at))
	var left := game.seconds_left
	game.tick(5.0)
	assert_eq(game.seconds_left, left)
	assert_eq((game.asking["cards"] as Array).size(), Levers.whole("pavement_cards"))
	game.asking["cards"] = ["Earnest", "Emotional", "Data Driven"]
	assert_eq(int(game.worth("Emotional")["warmth"]), Levers.whole("street_grade_strong"))
	assert_eq(int(game.worth("Earnest")["warmth"]), Levers.whole("street_grade_medium") + Levers.whole("pavement_group_match"))
	assert_eq(int(game.worth("Data Driven")["warmth"]), Levers.whole("street_grade_weak") + Levers.whole("pavement_group_kin"))
	game.answer("Emotional")
	assert_eq(game.warmth, Levers.whole("street_grade_strong"))
	assert_true(game.asking.is_empty())


func test_the_announcer_deals_again_once_and_helpers_reach_for_the_one_who_waited_longest() -> void:
	var game := _game({"one_in": 1, "announcer": true})
	game.hear(int(game.tick(0.01)[0]["place"]))
	assert_true(game.redeal())
	assert_false(game.redeal())
	var helped := _game({"staff": 1, "patience": 30.0})
	var first := int(helped.tick(0.01)[0]["place"])
	var events: Array = []
	for i in int(Levers.num("pavement_staff_seconds")) + 1:
		events.append_array(helped.tick(1.0))
	var staff := events.filter(func(e: Dictionary) -> bool: return e["kind"] == "staff")
	assert_eq(staff.size(), 1)
	assert_eq(int(staff[0]["place"]), first)


func test_more_time_makes_everything_slower() -> void:
	var game := _game({"slower": 2.0})
	assert_eq(game.seconds_left, 120.0)
	assert_eq(float(game.tick(0.01)[0]["place"] * 0 + game.places.filter(func(p: Dictionary) -> bool: return not p.is_empty())[0]["patience"]), 20.0)


func test_a_whole_stand_on_the_run() -> void:
	RunInventory.add_item(GameState, "SH84", 30)
	var site := ""
	for id: String in RunStreet.areas(GameState)[0]["sites"]:
		if RunOuting.crowd_percent(GameState, RunStreet.site(id), "lunch") > 0:
			site = id
	var set_off := RunStand.begin_pavement(GameState, site, "lunch", [] as Array[String], {"SH84": 30}, 1.0)
	var game: StreetPavement = set_off["game"]
	while not game.over:
		game.tick(0.25)
		for at in game.places.size():
			if game.has_question(at):
				game.hear(at)
				RunStand.answer_at(GameState, game, game.asking["cards"][0])
			else:
				RunStand.give_at(GameState, game, set_off["outing"], at, "SH84")
	var record := RunStand.finish_pavement(GameState, game, set_off["outing"])
	assert_eq(int(record["walked_off"]), 0)
	assert_gt(int(record["stopped"]), 3)
	assert_eq((record["gifts"] as Array).size() + (record["answers"] as Array).size(), int(record["stopped"]))
	assert_ne(RunOuting.refusal(GameState, RunOuting.STAND), "", "one stand a day, whichever game")

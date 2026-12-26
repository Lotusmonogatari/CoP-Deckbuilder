extends GutTest
## Streetside Speech (2026-12-26): the sky, the gifts, the crowd's moves, and what a stand earns. Numbers are read from the workbook, never typed.


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false


func _person(id: String, suit: String = "", kin: String = "") -> Dictionary:
	return {"id": id, "name": id, "title": "", "org": "BO04" if not suit.is_empty() else "", "suit": suit, "kin": kin, "known": true}


## A speech with six people who all prefer Earnest (kin Data Driven), two passers-by, and one card of each suit twice over.
func _speech(extra: Dictionary = {}) -> StreetSpeech:
	var cards := {}
	var deck: Array = []
	for suit: String in ["Earnest", "Emotional", "Appeal", "Data Driven", "Divisive", "Duplicitous"]:
		cards[suit] = {"card_id": suit, "suit": suit, "gaffe": 0}
		deck.append(suit)
	var crowd: Array = []
	for i in 4:
		crowd.append(_person("E%d" % i, "Earnest", "Data Driven"))
	for i in 2:
		crowd.append(_person("W%d" % i))
	var cfg := {"crowd": crowd, "start": 6, "new_people": 0, "questions": 4, "deck": deck, "cards": cards, "gaffe_limit": 5, "seed": 7,
		"ask": func(_p: Dictionary) -> Dictionary: return {"id": "Q", "text": "?", "grades": {"Earnest": "M", "Emotional": "S", "Divisive": "W"}}}
	cfg.merge(extra, true)
	var game := StreetSpeech.new()
	game.setup(cfg)
	game.hand.assign(deck)   # every suit to choose from
	return game


func test_everyone_stands_in_the_middle_or_the_back_at_first() -> void:
	var game := _speech()
	assert_eq(game.rows[StreetSpeech.FRONT].size(), 0)
	assert_eq(game.people().size(), 6)
	assert_eq(game.number, 1)


func test_the_suit_they_prefer_brings_them_closer_and_the_preview_says_so() -> void:
	var game := _speech()
	var plan := game.preview("Earnest")
	assert_eq(int(plan["closer"]), 4)
	assert_eq(int(plan["stay"]), 2, "a fair answer leaves passers-by where they are")
	var middle := (game.rows[StreetSpeech.MIDDLE] as Array).filter(func(p: Dictionary) -> bool: return p["suit"] == "Earnest").size()
	var done := game.answer("Earnest")
	assert_eq((done["closer"] as Array).size(), 4)
	assert_eq(game.rows[StreetSpeech.FRONT].size(), middle)
	assert_eq(int(done["warmth"]), Levers.whole("street_grade_medium"))


func test_kin_suits_hold_people_and_weak_answers_send_them_back() -> void:
	assert_eq(StreetSpeech.step_for(_person("a", "Earnest", "Data Driven"), "Data Driven", "W"), 0)
	assert_eq(StreetSpeech.step_for(_person("a", "Earnest", "Data Driven"), "Divisive", "W"), -1)
	assert_eq(StreetSpeech.step_for(_person("a", "Earnest", "Data Driven"), "Divisive", "S"), 0)
	assert_eq(StreetSpeech.step_for(_person("a"), "Divisive", "S"), 1)
	assert_eq(StreetSpeech.step_for(_person("a"), "Divisive", "W"), -1)


func test_the_same_suit_twice_running_moves_nobody() -> void:
	var game := _speech()
	game.answer("Earnest")
	game.next()
	game.hand.assign(["Earnest"])
	var plan := game.preview("Earnest")
	assert_true(bool(plan["repeat"]))
	assert_eq(int(plan["closer"]), 0)
	assert_eq((game.answer("Earnest")["closer"] as Array).size(), 0)


func test_leaving_from_the_back_costs_warmth_and_the_announcer_can_hold_them_once() -> void:
	var game := _speech()
	var back: int = game.rows[StreetSpeech.BACK].size()
	var done := game.answer("Divisive")
	assert_eq((done["left"] as Array).size(), back)
	assert_eq(game.warmth, Levers.whole("street_grade_weak") + back * Levers.whole("speech_leave_warmth"))
	var held := _speech({"announcer": true})
	assert_true(held.hold_the_back())
	assert_eq((held.answer("Divisive")["left"] as Array).size(), 0)
	assert_false(held.can_hold_the_back(), "once a stand")


func test_a_liked_gift_wins_a_person_from_the_front_row_only() -> void:
	var game := _speech({"staff": 1})
	game.answer("Earnest")
	var front: Dictionary = game.rows[StreetSpeech.FRONT][0]
	var middle: Dictionary = game.rows[StreetSpeech.MIDDLE][0]
	assert_false(game.give(str(middle["id"]), "x", StreetGifts.LIKED, 3))
	var before := game.warmth
	assert_true(game.give(str(front["id"]), "x", StreetGifts.LIKED, 3))
	assert_eq(game.warmth, before + 3)
	assert_eq(game.row_of(str(front["id"])), -1, "they leave happy")
	assert_eq(game.gifts_left, Levers.whole("speech_gifts"), "one more a turn for each staff member")


func test_a_blunder_too_many_and_the_site_asks_the_player_to_move_along() -> void:
	var game := _speech({"gaffe_limit": 2})
	game._cards["Emotional"]["gaffe"] = 2
	assert_true(bool(game.answer("Emotional")["moved_along"]))
	var warmth := game.warmth
	assert_eq(game.finish(), warmth, "nobody left standing close counts")


func test_the_speech_ends_after_its_questions_and_counts_who_is_close() -> void:
	var game := _speech()
	for suit: String in ["Earnest", "Emotional", "Earnest", "Emotional"]:
		assert_false(game.over)
		game.hand.assign([suit])
		game.answer(suit)
		game.next()
	assert_true(game.over)
	var warmth := game.warmth
	assert_eq(game.finish(), warmth + game.rows[0].size() * Levers.whole("speech_end_front") + game.rows[1].size() * Levers.whole("speech_end_middle"))


func test_the_weather_is_fixed_for_a_day_and_changed_by_the_hour() -> void:
	var seasons := DataDB.weather_seasons
	var effects := DataDB.weather_effects
	var seen := {}
	for day in 400:
		var sky := StreetWeather.of_day(day, 1, 5, seasons, effects)
		assert_eq(sky, StreetWeather.of_day(day, 1, 5, seasons, effects))
		seen[str(sky["name"])] = true
	var winter: Array = seasons.filter(func(r: Dictionary) -> bool: return (r["months"] as Array).map(func(m: Variant) -> int: return int(m)).has(1))
	assert_eq(seen.size(), winter.size(), "every kind of winter day comes round")
	var clear := StreetWeather.by_id(effects, "clear")
	assert_eq(str(StreetWeather.at_time(clear, "dark", 12, effects)["weather_id"]), "bitter")
	assert_eq(str(StreetWeather.at_time(clear, "dark", 7, effects)["weather_id"]), "clear")
	var blizzard := StreetWeather.by_id(effects, "blizzard")
	assert_eq(StreetWeather.crowd_percent(blizzard, false), 0, "open sites close")
	assert_gt(StreetWeather.crowd_percent(blizzard, true), 100)


func test_every_month_has_weather() -> void:
	for month in range(1, 13):
		assert_false(StreetWeather.of_day(3, month, 1, DataDB.weather_seasons, DataDB.weather_effects).is_empty(), "month %d" % month)


func test_gifts_follow_tastes_and_an_area_remembers() -> void:
	var gift := {"gift_tags": ["farm", "juice"]}
	assert_eq(StreetGifts.reaction(gift, {"likes": ["farm"], "dislikes": []}, 50, false), StreetGifts.LIKED)
	assert_eq(StreetGifts.reaction(gift, {"likes": ["farm"], "dislikes": []}, 50, true), StreetGifts.FINE)
	assert_eq(StreetGifts.reaction(gift, {"likes": [], "dislikes": ["juice"]}, 50, false), StreetGifts.DISLIKED)
	assert_eq(StreetGifts.reaction(gift, {"likes": ["farm"], "dislikes": ["juice"]}, 50, false), StreetGifts.FINE)
	var poster := {"street_use": "posters"}
	assert_eq(StreetGifts.reaction(poster, {}, Levers.whole("street_poster_liked_from"), false), StreetGifts.LIKED)
	assert_eq(StreetGifts.reaction(poster, {}, Levers.whole("street_poster_disliked_below") - 1, false), StreetGifts.DISLIKED)
	assert_eq(StreetGifts.reaction(poster, {}, -1, false), StreetGifts.FINE)


func test_the_van_and_the_fundraiser_make_the_box_bigger() -> void:
	var foot := StreetGifts.load_limits(-1, -1)
	var van := StreetGifts.load_limits(0, -1)
	var best := StreetGifts.load_limits(2, 2)
	for key: String in foot.keys():
		assert_gt(int(van[key]), int(foot[key]), key)
		assert_gt(int(best[key]), int(van[key]), key)


func test_every_street_question_grades_and_every_organization_can_ask() -> void:
	for row: Dictionary in DataDB.street_questions:
		var question := RunOuting.street_question(str(row["question_id"]))
		assert_false((question.get("grades", {}) as Dictionary).is_empty(), str(row["question_id"]))
	for area: Dictionary in DataDB.drive_areas:
		for id: String in area["pool"]:
			var org := RunOuting.org_of(DataDB.get_visitor(id))
			assert_false(org.is_empty(), "%s speaks for nobody" % id)
			assert_false(RunOuting.suit_of_org(org).is_empty(), "%s prefers no suit" % org)


func test_every_site_has_a_picture() -> void:
	for site: Dictionary in DataDB.drive_sites:
		var path := StreetScenes.path_for(site, "PC01", 1)
		assert_true(ResourceLoader.exists(path), "%s: %s" % [site["site_id"], path])


# --- On the run ----------------------------------------------------------------------------------------------------------------------

func _open_office() -> void:
	RunPurchases.open_venue(GameState, GameState.CAMPAIGN_VENUE)


func _first_site() -> Dictionary:
	return RunStreet.site(str((RunStreet.areas(GameState)[0]["sites"] as Array)[0]))


func test_a_stand_costs_its_hours_once_a_day_and_pays_the_area() -> void:
	_open_office()
	var site: Dictionary = {}
	for id: String in RunStreet.areas(GameState)[0]["sites"]:
		if RunOuting.crowd_percent(GameState, RunStreet.site(id), "lunch") > 0:
			site = RunStreet.site(id)
	assert_eq(RunOuting.refusal(GameState, RunOuting.STAND, 1), "")
	var hours := RunCalendar.work_hours_left(GameState)
	var set_off := RunStand.begin_speech(GameState, str(site["site_id"]), "lunch", [] as Array[String], {})
	assert_eq(RunCalendar.work_hours_left(GameState), hours - int(RunOuting.time_row("lunch")["hours"]))
	assert_ne(RunOuting.refusal(GameState, RunOuting.STAND, 1), "", "one stand a day")
	var game: StreetSpeech = set_off["game"]
	assert_gt(game.people().size(), 1)
	var week := str(int(GameState.calendar.get("week", 0)))
	while not game.over:
		assert_false(game.question.is_empty())
		RunStand.answer(GameState, game, game.hand[0])
		game.next()
	assert_gt((GameState.suit_plays.get(week, {}) as Dictionary).size(), 0, "answers count toward the week's suits")
	set_off["outing"]["warmth"] = 0
	var record := RunStand.finish_speech(GameState, game, set_off["outing"])
	assert_true(bool(record["stored"]), "between elections the warmth is stored")
	assert_eq(int(record["area_moved"]), Levers.whole("street_offseason_warmth") if int(record["warmth"]) > 0 or game.warmth > 0 else 0)
	assert_false(((GameState.street["met"] as Dictionary)[str(site["area_id"])] as Array).is_empty(), "the groups met are known from now on")


func test_a_gift_moves_the_persons_groups_within_the_cap_and_leaves_the_inventory() -> void:
	_open_office()
	var gift: Dictionary = {}
	var person: Dictionary = {}
	for item: Dictionary in DataDB.shop:
		if not StreetGifts.is_gift(item):
			continue
		for id: String in RunStreet.areas(GameState)[0]["pool"]:
			var org := RunOuting.org_of(DataDB.get_visitor(id))
			for row: Dictionary in DataDB.organization_tastes:
				if str(row["booster_id"]) == org and person.is_empty() and StreetGifts.reaction(item, row, 50, false) == StreetGifts.LIKED:
					gift = item
					person = {"id": id, "org": org}
	assert_false(person.is_empty(), "somebody likes something")
	var gift_id := str(gift["item_id"])
	RunInventory.add_item(GameState, gift_id, 2)
	var outing := RunOuting.begin(GameState, RunOuting.STAND, str(RunStreet.areas(GameState)[0]["area_id"]), "lunch", 1, [] as Array[String], {gift_id: 2})
	var done := RunOuting.hand_over(GameState, outing, person, gift_id, true)
	assert_eq(str(done["reaction"]), StreetGifts.LIKED)
	assert_eq(RunInventory.item_count(GameState, gift_id), 1)
	assert_eq(int(outing["box"][gift_id]), 1)
	for org: String in outing["standing"]:
		assert_true(absi(int(outing["standing"][org])) <= Levers.whole("street_standing_cap"))
	RunOuting.settle(GameState, outing, RunStreet.CAUSE_STAND)
	outing = RunOuting.begin(GameState, RunOuting.STAND, str(outing["area"]), "lunch", 0, [] as Array[String], {gift_id: 1})
	assert_eq(str(RunOuting.reaction(GameState, outing, person, gift_id, true)["reaction"]), StreetGifts.FINE, "the area remembers it")


func test_supplies_are_bought_with_the_campaign_fund() -> void:
	var item: Dictionary = RunOuting.supplies()[0]
	GameState.campaign_fund = 0
	assert_ne(RunOuting.buy_supply(GameState, str(item["item_id"])), "")
	GameState.campaign_fund = int(item["campaign_price"])
	assert_eq(RunOuting.buy_supply(GameState, str(item["item_id"])), "")
	assert_eq(GameState.campaign_fund, 0)
	assert_eq(int(RunOuting.last_box(GameState)[str(item["item_id"])]), mini(int(item["pack_size"]), int(RunOuting.load_limits(GameState)[str(item["street_use"])])))


func test_nobody_turns_up_twice_and_half_are_regulars_when_there_are_enough() -> void:
	var site := _first_site()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var people := RunOuting.people_for(GameState, str(site["area_id"]), site, 10, rng, [])
	var ids := people.map(func(p: Dictionary) -> String: return str(p["id"]))
	for id: String in ids:
		assert_eq(ids.count(id), 1)
	assert_true(people.filter(func(p: Dictionary) -> bool: return (site["regulars"] as Array).has(p["org"])).size() >= 5)

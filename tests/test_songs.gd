extends GutTest
## Songs on CD (2027-01-01, Cameron): which tracks are the player's, which CDs are sold where and when, and what plays. Everything is read
## from data/sounds.json and the Shop tab; nothing here types a title or a price.

func before_each() -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


func after_each() -> void:
	GameState.office_location = Offices.CAPITOL
	GameState.inventory = {}
	Audio.stop_music()
	Audio._playlist_file = ""


func _cds() -> Array:
	return DataDB.playlist.filter(func(entry: Dictionary) -> bool: return not RunMusic.item_of(entry).is_empty())


func _performers() -> Array:
	var out: Array = []
	for entry: Dictionary in _cds():
		if entry.has("performer") and not out.has(str(entry["performer"])):
			out.append(str(entry["performer"]))
	return out


func _cities() -> Array:
	return DataDB.regions.filter(func(row: Dictionary) -> bool:
		return _cds().any(func(entry: Dictionary) -> bool: return str(DataDB.get_shop_item(RunMusic.item_of(entry)).get("region_id", "")) == str(row["region_id"])))


func _next_day() -> void:
	GameState.calendar = {"week": int(GameState.calendar["week"]) + 1, "phase": WeekCalendar.WORK, "hours": 0}


func test_every_cd_is_a_shop_item_sold_by_a_performer_or_a_city() -> void:
	assert_false(_cds().is_empty())
	for entry: Dictionary in _cds():
		var item := DataDB.get_shop_item(RunMusic.item_of(entry))
		assert_false(item.is_empty(), str(entry["file"]))
		assert_gt(int(Items.costs(item)["Funds"]), 0, "%s has a price" % item.get("name"))
		assert_eq(Items.stack_cap(item), 1, "one copy is enough")
		assert_true(str(item.get("name", "")).contains(str(entry["title"])), "the CD is named for its song: " + str(item.get("name")))
		var performer := str(entry.get("performer", ""))
		assert_ne(performer.is_empty(), item.get("region_id") == null, "%s is sold by a performer or in a city, never both" % item.get("name"))
		if not performer.is_empty():
			assert_false(DataDB.get_area_character(performer).is_empty(), performer)


func test_every_track_names_itself_in_english_first() -> void:
	for entry: Dictionary in DataDB.playlist:
		assert_false(str(entry.get("title", "")).is_empty(), str(entry["file"]))
		for letter in str(entry["title"]):
			assert_lt(letter.unicode_at(0), 0x3040, "%s: Japanese belongs in title_jp" % entry["title"])


func test_a_new_game_has_the_tracks_with_no_cd_and_sells_none() -> void:
	assert_eq(RunMusic.mine(GameState).size(), DataDB.playlist.size() - _cds().size())
	for entry: Dictionary in _cds():
		assert_false(RunTrips.market_sells(GameState, DataDB.get_shop_item(RunMusic.item_of(entry))), str(entry["title"]))


func test_each_day_a_performer_is_heard_one_more_cd_comes_out() -> void:
	for performer: String in _performers():
		var songs := _cds().filter(func(entry: Dictionary) -> bool: return str(entry.get("performer", "")) == performer)
		for count in songs.size():
			var heard := RunMusic.hear(GameState, performer, "a%d" % count)
			assert_eq(RunMusic.item_of(heard["song"]), str(heard["released"]), "the song heard is the one whose CD comes out")
			assert_eq(str(RunMusic.hear(GameState, performer, "b%d" % count)["released"]), "", "once a day")
			var sold := songs.filter(func(entry: Dictionary) -> bool: return RunTrips.market_sells(GameState, DataDB.get_shop_item(RunMusic.item_of(entry))))
			assert_eq(sold.size(), count + 1, performer)
			_next_day()
		var again := RunMusic.hear(GameState, performer, "later")
		assert_eq(str(again["released"]), "", "no CD is left to come out")
		assert_false((again["song"] as Dictionary).is_empty(), "a song still plays")


func test_someone_with_no_songs_plays_none() -> void:
	assert_true(RunMusic.hear(GameState, "", "x").is_empty())
	assert_true(GameState.songs_heard.is_empty())


func test_a_bought_cd_joins_the_music_and_leaves_the_market() -> void:
	var performer: String = _performers()[0]
	var id := str(RunMusic.hear(GameState, performer, "x")["released"])
	GameState.meta["Funds"] = int(Items.costs(DataDB.get_shop_item(id))["Funds"])
	assert_eq(RunInventory.buy_shop_item(GameState, id), "")
	assert_eq(int(GameState.meta["Funds"]), 0, "its price is paid")
	assert_false(RunTrips.market_sells(GameState, DataDB.get_shop_item(id)))
	assert_true(Audio.tracks().has(str(RunMusic.song_of(id)["file"])))


func test_the_heard_songs_are_saved() -> void:
	var performer: String = _performers()[0]
	var id := str(RunMusic.hear(GameState, performer, "x")["released"])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	assert_false(RunMusic.on_sale(GameState, id))
	GameState.load_save(saved)
	assert_true(RunMusic.on_sale(GameState, id))
	assert_eq(str(RunMusic.hear(GameState, performer, "y")["released"]), "", "the same day after a reload gives no second CD")


func test_a_city_plays_its_own_songs_and_sells_them_one_at_a_time() -> void:
	assert_false(_cities().is_empty())
	for region: Dictionary in _cities():
		GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
		Audio.start_playlist()
		var home := Audio.playlist_now_playing()
		GameState.office_location = str(region["zone"])
		var songs := RunMusic.of_the_city(GameState)
		assert_eq(Audio.tracks(), MusicPlaylist.files(songs), str(region["city"]))
		Audio.start_playlist()
		assert_eq(Audio.playlist_now_playing(), str(songs[0]["file"]), "the city's music takes over on landing")
		for entry: Dictionary in songs:
			var cds := RunTrips.goods_here(GameState).filter(func(item: Dictionary) -> bool: return RunMusic.is_cd(str(item["item_id"])))
			assert_eq(cds.size(), 1, "one CD at a time")
			assert_eq(str(cds[0]["item_id"]), RunMusic.item_of(entry), "in the playlist's order")
			RunInventory.add_item(GameState, RunMusic.item_of(entry))
		assert_false(RunTrips.goods_here(GameState).any(func(item: Dictionary) -> bool: return RunMusic.is_cd(str(item["item_id"]))), "all bought")
		GameState.office_location = Offices.CAPITOL
		assert_true(Audio.tracks().has(home) and Audio.tracks().has(str(songs[0]["file"])), "home again, with the CDs")


func test_a_performers_song_plays_by_itself_and_the_music_goes_on_after_it() -> void:
	Audio.start_playlist()
	var before := Audio.playlist_now_playing()
	Audio.play_song(str(RunMusic.hear(GameState, _performers()[0], "x")["song"]["file"]))
	assert_eq(Audio.playlist_now_playing(), "", "the song is not the playlist")
	assert_true(Audio._music.playing)
	Audio._on_music_finished()
	assert_ne(Audio.playlist_now_playing(), "")
	assert_ne(Audio.playlist_now_playing(), before, "the next track, not the same one again")


# --- The stage director's offer ---------------------------------------------------------------------------------------------------------

func test_the_director_sells_a_heard_song_for_less_even_before_the_market_does() -> void:
	var song: Dictionary = _cds().filter(func(entry: Dictionary) -> bool: return entry.has("performer"))[0]
	var id := RunMusic.item_of(song)
	var full := int(Items.costs(DataDB.get_shop_item(id))["Funds"])
	var price := int(Items.costs(RunMusic.offer(GameState, id))["Funds"])
	assert_eq(price, full - Levers.whole("stage_cd_discount"))
	assert_eq(int(Items.costs(DataDB.get_shop_item(id))["Funds"]), full, "the Marketplace's own price stays")
	GameState.meta["Funds"] = price - 1
	assert_ne(RunMusic.offer_refusal(GameState, id), "")
	assert_false(RunMusic.take_offer(GameState, id))
	GameState.meta["Funds"] = price
	assert_true(RunMusic.take_offer(GameState, id))
	assert_eq(int(GameState.meta["Funds"]), 0)
	assert_true(RunMusic.offer(GameState, id).is_empty(), "nothing to offer once it is bought")
	# The CD bought here is not the one a later day brings out.
	for day in _cds().size():
		assert_ne(str(RunMusic.hear(GameState, str(song["performer"]), "d%d" % day)["released"]), id)
		_next_day()


func test_every_performers_cd_costs_more_than_the_discount() -> void:
	for entry: Dictionary in _cds():
		if entry.has("performer"):
			assert_gt(int(Items.costs(RunMusic.offer(GameState, RunMusic.item_of(entry)))["Funds"]), 0, str(entry["title"]))


func test_the_stage_has_a_director() -> void:
	for activity: Dictionary in DataDB.venue_activities:
		if str(activity.get("kind", "")) == "perform":
			assert_ne(RunVenues.venue_director(str(activity["venue_id"])), "")


func test_only_a_song_asked_for_by_itself_tells_its_end() -> void:
	watch_signals(Audio)
	Audio.start_playlist()
	Audio._on_music_finished()
	assert_signal_not_emitted(Audio, "song_finished")
	var file := str(_cds()[0]["file"])
	Audio.play_song(file)
	Audio._on_music_finished()
	assert_signal_emitted_with_parameters(Audio, "song_finished", [file])


## The Office at the Stage on a day with a performer whose songs are on CD; null when no day of the year has one.
func _office_on_a_day_with_music(venue_id: String) -> Control:
	GameState.meta["Funds"] = 100000
	for week in 60:
		for day in 5:
			GameState.calendar = {"week": week, "phase": WeekCalendar.WORK, "hours": day * 8}
			var on := RunVenues.stage_performers(GameState, venue_id)
			if on.size() == 1 and _performers().has(str(on[0]["character_id"])):
				var office: Control = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
				add_child_autofree(office)
				return office
	return null


func test_the_director_comes_up_when_the_song_ends_and_only_at_the_stage() -> void:
	var listen: Dictionary = DataDB.venue_activities.filter(func(a: Dictionary) -> bool: return str(a.get("kind", "")) == "listen")[0]
	var venue_id := str(listen["venue_id"])
	var office := _office_on_a_day_with_music(venue_id)
	assert_not_null(office)
	await get_tree().process_frame
	var offer := office.get_node("StageOfferPanel") as Overlay
	office._venues.show_venue(venue_id)
	office._venues._on_do_activity(str(listen["activity_id"]))
	await get_tree().process_frame
	assert_true(Audio._music_is_song, "the song is playing")
	assert_false(offer.visible, "not before it ends")
	var song := Audio._song_file
	Audio._on_music_finished()
	assert_true(offer.visible, "the offer comes up at the end")
	var funds := int(GameState.meta["Funds"])
	(offer.find_child("Confirm", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	assert_lt(int(GameState.meta["Funds"]), funds)
	assert_true(Audio.tracks().has(song), "the song is the player's")
	assert_true(offer.visible, "what it did is told")
	offer.close()
	# Another song, and the player has left the Stage before its end.
	office._venues._on_do_activity(str(listen["activity_id"]))
	office._venues.close_all()
	Audio.song_finished.emit(str(_cds().filter(func(e: Dictionary) -> bool: return e.has("performer") and str(e["file"]) != song)[0]["file"]))
	assert_false(offer.visible, "no offer away from the Stage")

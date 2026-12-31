extends GutTest
## The speech coach (2026-11-22, Cameron's upload; VEN01 in the Area Characters tab since 2026-11-25): a picture in the area characters
## folder, found by its ID, and shown at the top of the Rhetoric Training page with his name, kanji and title from his row.


func test_the_picture_is_found_by_id_in_the_area_folder() -> void:
	assert_eq(ArtLoader.character_folder("VEN01"), "res://assets/characters/area/")
	var path := ArtLoader.character_path("VEN01")
	assert_eq(path, "res://assets/characters/area/VEN01.png")
	assert_true(ArtLoader.exists(path), "the picture is imported")


func test_an_ordinary_id_is_not_sent_to_the_capitol_folder() -> void:
	assert_eq(ArtLoader.character_folder("VI05"), "res://assets/characters/visitors/")
	assert_eq(ArtLoader.character_folder("OP10"), "res://assets/characters/opponents/")


func _office() -> Control:
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.CAPITOL
	var office: Control = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
	add_child_autofree(office)
	return office


func test_the_coach_stands_in_his_room_and_not_on_the_training_page() -> void:
	var office := _office()
	await get_tree().process_frame
	office._venues.show_venue("VN04")
	var room := office.get_node("VenuePanel") as Overlay
	var host := room.find_child("VenueHost", true, false) as PlaceholderArt
	assert_not_null(host)
	assert_eq(host.art_id, "VEN01")
	var coach := DataDB.get_area_character("VEN01")
	assert_eq((room.find_child("HostName", true, false) as Label).text, str(coach["name"]))
	var japanese := room.find_child("HostNameJp", true, false) as Label
	assert_eq(japanese.text, UiKit.jp(coach), "his name in kanji beside it, when the workbook has one")
	assert_eq(japanese.visible, not japanese.text.is_empty(), "and nothing shown when it has none")
	var rows: Array = office._rhetoric_cards(OfficeFrameStyles.look())
	assert_eq((rows[0] as Control).name, "TrainingIntro")
	for row: Variant in rows:
		assert_null((row as Node).find_child("SpeechCoach", true, false), "the picture moved")
		(row as Node).queue_free()


func test_only_a_training_place_has_a_host() -> void:
	assert_eq(str(RunVenues.venue_host("VN04").get("character_id", "")), "VEN01")
	for venue: Dictionary in DataDB.venues:
		if str(venue["venue_id"]) != "VN04":
			assert_eq(RunVenues.venue_host(str(venue["venue_id"])), {}, str(venue["venue_id"]))


func test_he_introduces_himself_first_and_speaks_on_most_visits() -> void:
	GameState.start_new_run("PC01")
	GameState.office_location = Offices.CAPITOL
	var spoken := 0
	var his := 0
	var said := {}
	for i in 60:
		var heard := RunVenues.overheard_on_move(GameState, "VN04")
		if heard.is_empty():
			continue
		spoken += 1
		if str(heard["speaker"]) == "VEN01":
			his += 1
			said[str(heard["text"])] = true
			if his == 1:
				assert_eq(str((heard["line"] as Dictionary)["once"]), "Y", "his introduction is the first thing he says")
	assert_gt(spoken, 30, "someone speaks on most visits")
	assert_gt(his, int(spoken * 0.8), "and it is nearly always the coach: %d of %d" % [his, spoken])
	assert_gt(said.size(), 12, "with different advice")

extends GutTest
## Area Characters (2026-11-25): who appears where (VEN by Site, CA/CB/DI by zone, narrowed by Site), the seeded pick, the speaker word
## `area` in a venue line, the speech coach as VEN01, and the art folder for each prefix.

var _real_area_characters: Array
var _people := [
	{"character_id": "VEN01", "name": "Coach", "site": "VN04"},
	{"character_id": "VEN02", "name": "Two-venue", "site": "VN04; VN06"},
	{"character_id": "CA01", "name": "Area", "site": null},
	{"character_id": "CB01", "name": "Capitol", "site": null},
	{"character_id": "CB02", "name": "Library regular", "site": "VN02"},
	{"character_id": "DI01", "name": "District", "site": null},
]
var _cafeteria := {"venue_id": "VN01", "zone": "Capitol Building"}
var _library := {"venue_id": "VN02", "zone": "Capitol Building"}
var _coach_room := {"venue_id": "VN04", "zone": "Capital Area"}
var _district := {"venue_id": "VN08", "zone": "District"}


func before_each() -> void:
	_real_area_characters = DataDB.area_characters


func after_each() -> void:
	# Several tests below swap in made-up people; the real ones go back so later tests (the Rhetoric Training page) see the coach.
	DataDB.area_characters = _real_area_characters


func _ids(pool: Array) -> Array:
	return pool.map(func(c: Dictionary) -> String: return str(c["character_id"]))


func test_a_ven_person_appears_only_at_the_venues_in_their_site() -> void:
	assert_eq(_ids(AreaCharacters.pool_for(_people, _coach_room)), ["VEN01", "VEN02", "CA01"])
	assert_false(AreaCharacters.appears_at(_people[0], _cafeteria), "the coach is not in the Cafeteria")
	assert_eq(AreaCharacters.sites(_people[1]), ["VN04", "VN06"] as Array[String], "several venues, semicolon separated")


func test_a_zone_person_appears_across_their_zone_and_a_site_narrows_them() -> void:
	assert_eq(_ids(AreaCharacters.pool_for(_people, _cafeteria)), ["CB01"], "CB02 is narrowed to the Library")
	assert_eq(_ids(AreaCharacters.pool_for(_people, _library)), ["CB01", "CB02"])
	assert_eq(_ids(AreaCharacters.pool_for(_people, _district)), ["DI01"])
	assert_false(AreaCharacters.appears_at(_people[2], _district), "a Capital Area person is not in the District")


func test_a_ven_person_with_no_site_appears_nowhere() -> void:
	assert_false(AreaCharacters.appears_at({"character_id": "VEN09", "site": null}, _coach_room))


func test_the_pick_is_the_same_for_the_same_seed_and_empty_for_an_empty_pool() -> void:
	var pool := AreaCharacters.pool_for(_people, _library)
	assert_eq(AreaCharacters.pick(pool, 7), AreaCharacters.pick(pool, 7))
	assert_eq(AreaCharacters.pick([], 7), "")
	var seen := {}
	for seed_value in range(20):
		seen[AreaCharacters.pick(pool, seed_value)] = true
	assert_eq(seen.size(), 2, "both people come up over different seeds")


func test_ids_are_recognised_by_prefix() -> void:
	for id: String in ["VEN01", "CA01", "CB12", "DI03"]:
		assert_true(AreaCharacters.is_area_id(id), id)
	for id: String in ["CP01", "OP10", "VI05", "SF01", "PC01", "DIANA", "CAT", "VN04"]:
		assert_false(AreaCharacters.is_area_id(id), id)
	assert_eq(DecisionScenes.person_kind("VEN01"), "area")


func test_the_art_folder_follows_the_prefix() -> void:
	for id: String in ["VEN01", "CA01", "CB01", "DI01"]:
		assert_eq(ArtLoader.character_folder(id), "res://assets/characters/area/", id)
	assert_eq(ArtLoader.character_folder("CP09"), "res://assets/characters/opponents/", "a cosmetic package ID is not an area character")


func test_the_speech_coach_is_ven01_and_stands_at_the_speech_coach_only() -> void:
	var coach := DataDB.get_area_character("VEN01")
	assert_eq(str(coach["name"]), "Masayuki Katō")
	assert_eq(str(coach["site"]), "VN04")
	for venue: Dictionary in DataDB.venues:
		assert_eq(AreaCharacters.appears_at(coach, venue), str(venue["venue_id"]) == "VN04", str(venue["venue_id"]))


func test_a_line_that_names_area_takes_someone_from_the_venues_pool() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	var real_people := DataDB.area_characters
	var real_lines := DataDB.venue_lines
	DataDB.area_characters = [{"character_id": "CB01", "name": "Capitol regular", "site": null}]
	for row: Dictionary in DataDB.venue_lines:
		if str(row.get("line_id", "")) == "VL001":
			row["speaker"] = "area"
	var entry := RunVenues.venue_day(GameState, "VN01")
	(entry["dealt"] as Array)[0] = {"line_id": "VL001", "hint": {}}
	RunVenues.venue_visit(GameState, "VN01")
	var heard := RunVenues.venue_hear_next(GameState, "VN01")
	assert_eq(str(heard["speaker"]), "CB01", "the Cafeteria's pool is the Capitol interior's people")
	DataDB.area_characters = []
	var again := RunVenues._venue_speaker(GameState, "area", "VN01", "x")
	assert_eq(again, "", "an empty pool makes the line narration")
	DataDB.area_characters = real_people
	DataDB.venue_lines = real_lines
	for row: Dictionary in DataDB.venue_lines:
		if str(row.get("line_id", "")) == "VL001":
			row["speaker"] = null


# --- The overheard-line screen (2026-11-25): an area person stands over the venue's background; anyone else keeps the plain card --------

const SAMPLE_LINES := [
	["VN04", "CA01", "Heading to the office again only to join remote calls."],
	["VN06", "CA01", "When will the city fix the street parking signs?"],
	["VN09", "DI01", "Another chain restaurant opening soon?"],
	["VN08", "DI01", "The wind is nice today."],
	["VN01", "CB01", "Too many new staff getting lost all day."],
	["VN03", "CB01", "The new interns and their \"ideas.\" Ugh."],
]


func _office_with_people() -> Control:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	DataDB.area_characters = [{"character_id": "CB01", "name": "Passerby", "site": null}, {"character_id": "CA01", "name": "Passerby", "site": null},
		{"character_id": "DI01", "name": "Passerby", "site": null}]
	var office: Control = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
	add_child_autofree(office)
	await get_tree().process_frame
	return office


func _heard(speaker: String, text: String) -> Dictionary:
	return {"ok": true, "number": 1, "limit": 8, "kind": "gossip", "speaker": speaker, "text": text, "hint": {}, "unlocked": "", "last": false, "where": ""}


func test_each_sample_line_stands_the_speaker_over_the_venue_background() -> void:
	var real_people := DataDB.area_characters
	var office := await _office_with_people()
	for sample: Array in SAMPLE_LINES:
		office._venues._show_heard(sample[0], _heard(sample[1], sample[2]))
		var panel := office.get_node("VenueLinePanel") as Overlay
		var scene := panel.find_child("VenueScene", true, false)
		assert_not_null(scene, "%s: a scene stands behind the card" % sample[2])
		assert_eq((scene.find_child("ScenePerson", true, false) as PlaceholderArt).art_id, sample[1])
		var background := scene.find_child("SceneBackground", true, false) as PlaceholderArt
		assert_true(background.art_id.begins_with("CAPITOL_") or background.art_id.begins_with("AREA_"), "the venue's own picture (%s)" % background.art_id)
		assert_null(panel.find_child("SpeakerPortrait", true, false), "no thumbnail beside the quote: the person stands in the scene")
		assert_eq((panel.find_child("LineText", true, false) as Label).text, "“%s”" % sample[2])
	DataDB.area_characters = real_people


func test_a_line_with_no_character_or_no_picture_stays_in_the_venue_with_no_figure() -> void:
	# A tester (2026-12-06): without a character picture the card fell back over the Step out menu. It now keeps the venue's background.
	var office := await _office_with_people()
	office._venues._show_heard("VN01", _heard("", "A narrated line."))
	var panel := office.get_node("VenueLinePanel") as Overlay
	assert_not_null(panel.find_child("VenueScene", true, false), "narration keeps the venue behind the card")
	assert_null(panel.find_child("ScenePerson", true, false), "with no figure")
	assert_null(panel.find_child("NamePlate", true, false), "and no plate")
	# A speaker with no picture on disk keeps the venue, with the speaker named inside the card beside a small portrait placeholder.
	office._venues._show_heard("VN01", _heard("OP999", "Nobody has drawn this speaker."))
	assert_not_null(panel.find_child("VenueScene", true, false), "no picture, still the venue")
	assert_null(panel.find_child("ScenePerson", true, false), "no figure to stand there")
	assert_not_null(panel.find_child("SpeakerPortrait", true, false), "with its small portrait beside the quote")
	office._venues._show_heard("VN01", _heard("CB01", "A passerby speaks."))
	assert_not_null(panel.find_child("ScenePerson", true, false), "a person with a picture stands in the scene")
	office._venues._show_heard("VN01", _heard("", "Narration again."))
	await get_tree().process_frame
	assert_null(panel.find_child("ScenePerson", true, false), "the figure is taken down when the next line has no character")
	assert_eq(panel.find_children("VenueScene", "", true, false).size(), 1, "only one scene is ever up")


func test_an_opponent_with_a_picture_stands_in_the_scene_with_a_name_plate() -> void:
	var office := await _office_with_people()
	var drawn := ""
	for opponent: Dictionary in DataDB.opponents:
		if not ArtLoader.character_path(str(opponent.get("opp_id", ""))).is_empty():
			drawn = str(opponent["opp_id"])
			break
	assert_false(drawn.is_empty(), "some opponent has a picture")
	office._venues._show_heard("VN01", _heard(drawn, "An opponent speaks."))
	var panel := office.get_node("VenueLinePanel") as Overlay
	var scene := panel.find_child("VenueScene", true, false)
	assert_not_null(scene, "an opponent with a picture stands over the venue")
	assert_eq((scene.find_child("ScenePerson", true, false) as PlaceholderArt).art_id, drawn)
	var plate := scene.find_child("NamePlate", true, false)
	assert_not_null(plate, "the name is on a plate beside the figure")
	assert_eq((plate.find_child("SpeakerName", true, false) as Label).text, str(DataDB.get_opponent(drawn).get("name", "")))
	assert_null(panel.find_child("SpeakerPortrait", true, false), "no thumbnail in the card")
	assert_null(panel.find_child("GossipOnly", true, false), "no gossip note")


func test_the_name_plate_rests_on_the_card_and_rises_with_it() -> void:
	# Cameron, 2026-12-07: the plate is tied to the cue card's top edge, so a card that grows (more lines) pushes it up instead of covering it.
	var office := await _office_with_people()
	var drawn := ""
	for opponent: Dictionary in DataDB.opponents:
		if not ArtLoader.character_path(str(opponent.get("opp_id", ""))).is_empty():
			drawn = str(opponent["opp_id"])
			break
	var panel := office.get_node("VenueLinePanel") as Overlay
	var rests := func() -> Dictionary:
		var plate := panel.find_child("NamePlate", true, false) as Control
		var card := (panel.get_node("CardHost") as Control).get_child(0) as Control
		return {"plate_bottom": plate.get_global_rect().end.y, "card_top": card.get_global_rect().position.y}
	office._venues._show_heard("VN01", _heard(drawn, "A short line."))
	await get_tree().create_timer(0.6).timeout
	var short: Dictionary = rests.call()
	assert_lte(float(short["plate_bottom"]), float(short["card_top"]) + 1.0, "the plate sits above the card")
	assert_lt(float(short["card_top"]) - float(short["plate_bottom"]), 60.0, "and rests on it, not floating")
	office._venues._show_heard("VN01", _heard(drawn, "A short line."), false, "", ["One extra line of explanation that wraps onto more than one row for sure, since it is long enough.", "Another extra line.", "A third extra line."])
	await get_tree().create_timer(0.6).timeout
	var tall: Dictionary = rests.call()
	assert_lt(float(tall["card_top"]), float(short["card_top"]), "the card grew upward")
	assert_lte(float(tall["plate_bottom"]), float(tall["card_top"]) + 1.0, "the plate rose with it and is not covered")
	assert_lt(float(tall["card_top"]) - float(tall["plate_bottom"]), 60.0, "still resting on it")


func test_every_area_character_has_a_picture_and_every_picture_has_a_row() -> void:
	var ids := {}
	# Every named person has a picture; a placeholder row (no Name yet) is in the file, hidden in the game, and may wait for its picture.
	for row: Dictionary in DataDB.area_characters:
		assert_true(ArtLoader.exists(ArtLoader.character_path(str(row["character_id"]))), "%s has a picture" % row["character_id"])
	var all_rows: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/area_characters.json"))
	for row: Dictionary in (all_rows as Array):
		ids[str(row["character_id"])] = true
	var dir := DirAccess.open("res://assets/characters/area/")
	for file: String in dir.get_files():
		if file.ends_with(".png"):
			assert_true(ids.has(file.trim_suffix(".png")), "%s has a row in the Area Characters tab" % file)



func test_the_step_out_map_chips_follow_the_hours_a_venue_spends() -> void:
	# A tester (2026-12-06): the map under a venue said "4 hours left" while the venue said 0. The map's chips are read fresh after every spend.
	var office := await _office_with_people()
	office._venues.show_map()
	await get_tree().process_frame
	var map_panel := office.get_node("VenueMapPanel") as Overlay
	var before := RunCalendar.hours_left_line(GameState)
	GameState.spend_hours(1)
	assert_ne(RunCalendar.hours_left_line(GameState), before, "the line changed once an hour was spent")
	office._venues.hours_spent()
	await get_tree().process_frame
	var texts: Array = []
	for chip: Node in map_panel.current_frame().find_children("ChipText", "Label", true, false):
		texts.append((chip as Label).text)
	assert_has(texts, RunCalendar.hours_left_line(GameState), "the map's hours chip shows the hours left now")
	assert_does_not_have(texts, before, "and not the old line")


# --- A Site that names a whole zone and places besides (2026-12-31): the protesters ---------------------------------------------------

func test_a_site_with_a_zone_keeps_the_zone_and_adds_the_places_it_names() -> void:
	var person := {"character_id": "DI77", "site": "District; VN03"}
	assert_true(AreaCharacters.appears_at(person, {"venue_id": "VN09", "zone": "District"}), "still in their own zone")
	assert_true(AreaCharacters.appears_at(person, {"venue_id": "", "zone": "District"}), "and among the people of a District walk")
	assert_true(AreaCharacters.appears_at(person, {"venue_id": "VN03", "zone": "Capitol Building"}), "and at the place named")
	assert_false(AreaCharacters.appears_at(person, {"venue_id": "VN01", "zone": "Capitol Building"}), "and at no other place of that zone")


## Cameron, 2026-12-31: protesters oppose whichever way a bill went, at three places, in fewer than 20 words.
func test_the_protesters_oppose_either_outcome_of_every_bill() -> void:
	var protesters: Array = DataDB.area_characters.filter(func(row: Dictionary) -> bool: return str(row.get("title", "")) == "Protesters") \
		.map(func(row: Dictionary) -> String: return str(row["character_id"]))
	assert_gt(protesters.size(), 1)
	var found := {}
	for line: Dictionary in DataDB.venue_lines:
		if not str(line.get("note", "")).begins_with("The protesters against the outcome."):
			continue
		found[str(line["after_law"])] = true
		assert_lt(str(line["text"]).split(" ", false).size(), 20, str(line["line_id"]))
		for speaker: String in AreaCharacters.speakers_of(str(line["speaker"])):
			assert_true(protesters.has(speaker), "%s is spoken by a protester" % line["line_id"])
		assert_eq(OverheardLines.tokens(line["where"]).size(), 3, str(line["line_id"]))
	for bill_id: String in DataDB.floor_votes:
		for outcome: String in ["passed", "failed"]:
			assert_true(found.has("%s %s" % [bill_id, outcome]), "%s %s has a protest line" % [bill_id, outcome])


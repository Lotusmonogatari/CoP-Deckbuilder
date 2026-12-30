extends GutTest
## Credits and Legal (2026-12-30): the page must name every font the game ships and carry the licenses it owes.

const FONT_FOLDERS: Array[String] = ["res://assets/fonts/", "res://assets/fonts/city/"]


func _plain(text: String) -> String:
	return text.to_lower().replace(" ", "").replace("-", "")


func test_every_font_the_game_ships_is_credited() -> void:
	var credited := ""
	for text: String in CreditsPanel.ofl_fonts() + CreditsPanel.gfl_fonts():
		credited += _plain(text.get_slice(".", 0)) + "|"
	var seen := 0
	for folder: String in FONT_FOLDERS:
		for file: String in DirAccess.get_files_at(folder):
			if not file.get_extension() in ["ttf", "otf", "woff", "woff2"]:
				continue
			seen += 1
			var family := _plain(file.get_basename().get_slice("[", 0).get_slice("-", 0))
			assert_true(credited.contains(family), "%s has a line in the credits" % file)
	assert_gt(seen, 0, "the fonts were found")


func test_the_licenses_are_there_to_read() -> void:
	assert_true(Engine.get_license_info().has(CreditsPanel.OFL), "the engine carries the fonts' license")
	assert_string_contains(str(Engine.get_license_info()[CreditsPanel.OFL]), "goals of the Open Font License")
	assert_string_contains(Text.say("credits.gfl_text"), "LaTeX Project Public License")
	assert_string_contains(Engine.get_license_text(), "Permission is hereby granted")


func test_every_component_names_its_owner_and_its_license() -> void:
	for part: Dictionary in Engine.get_copyright_info():
		var lines := CreditsPanel.part_lines(part)
		assert_gt(lines.size(), 1, "%s has an owner and a license" % part["name"])


func test_the_privacy_card_is_true() -> void:
	# The card says that the game does not use the internet. If a script starts to, the card and the stores' forms must change with it.
	var asks: Array[String] = ["HTTPRequest", "HTTPClient", "WebSocketPeer", "StreamPeerTCP", "PacketPeerUDP", "shell_open"]
	var folders: Array[String] = ["res://scripts"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for sub: String in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub))
		for file: String in DirAccess.get_files_at(folder):
			if file.get_extension() == "gd":
				var code := FileAccess.get_file_as_string(folder.path_join(file))
				for word: String in asks:
					assert_false(code.contains(word), "%s uses %s: change the privacy text" % [file, word])


func test_rejoined_lines_keep_every_word() -> void:
	var texts: Array = Engine.get_license_info().values()
	texts.append_array([Engine.get_license_text(), Text.say("credits.gfl_text")])
	for text: String in texts:
		var before := " ".join(text.replace("\n", " ").replace("\t", " ").split(" ", false))
		var after := " ".join(CreditsPanel.reflowed(text).replace("\n", " ").replace("\t", " ").split(" ", false))
		assert_eq(after == before, true, "a license reads the same: " + before.left(40))
	assert_eq(CreditsPanel.reflowed("A line that was broken only because the line was full\nruns on.\n\n1. First\n2. Second"),
		"A line that was broken only because the line was full runs on.\n\n1. First\n2. Second")

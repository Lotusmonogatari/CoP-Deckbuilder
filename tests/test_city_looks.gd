extends GutTest
## A city abroad wears its own look (2026-12-25, Cameron): which look and which room come from the workbook, the look goes over the player's
## own style only while they are there, and everything it needs is in the workbook and on disk.

var _where: String


func before_each() -> void:
	_where = GameState.office_location


func after_each() -> void:
	GameState.office_location = _where


func _cities() -> Array:
	return RunTrips.active_regions().filter(func(region: Dictionary) -> bool: return not CityLooks.look_of(region).is_empty())


func test_a_room_is_the_hall_the_media_room_or_the_caucus_room() -> void:
	assert_eq(CityLooks.room_kind({"mode": "Non-combat"}), CityLooks.CAUCUS, "callers are met round the table")
	assert_eq(CityLooks.room_kind({"mode": "Combat", "stage_type": "TV Debate"}), CityLooks.MEDIA)
	assert_eq(CityLooks.room_kind({"mode": "Combat", "stage_type": "Policy Study"}), CityLooks.CAUCUS)
	assert_eq(CityLooks.room_kind({"mode": "Combat", "stage_type": "Committee"}), CityLooks.HALL)
	assert_eq(CityLooks.room_picture({"hall_picture": "A", "media_picture": null}, {"mode": "Combat", "stage_type": "Committee"}), "A")
	assert_eq(CityLooks.room_picture({"media_picture": null}, {"mode": "Combat", "stage_type": "TV Debate"}), "", "an empty cell is no picture")


func test_the_kinds_of_room_named_are_kinds_the_workbook_has() -> void:
	var known := {}
	for stage: Dictionary in DataDB.stages:
		known[str(stage.get("stage_type", ""))] = true
	for region: Dictionary in _cities():
		for level: Dictionary in DataDB.levels:
			if str(level.get("location", "")) != str(region["zone"]):
				continue
			for stage: Dictionary in BattleSetup.expand_level(level).get("stages", []):
				var picture := CityLooks.room_picture(region, stage)
				assert_false(picture.is_empty(), "%s has a room for %s" % [region["city"], stage.get("stage_id")])
	assert_true(known.has("TV Debate") and known.has("Policy Study"), "the lists in CityLooks still match the Stages tab")


func test_the_look_is_on_abroad_and_off_at_home() -> void:
	for region: Dictionary in _cities():
		GameState.office_location = str(region["zone"])
		assert_eq(UiStyle.look_id(), CityLooks.look_of(region), "%s wears its look" % region["city"])
		assert_eq(UiStyle.current(), UiStyles.LIVING_OFFICE, "shapes nothing else names are Living Office's")
		var own := UiStyle.equipped()
		GameState.office_location = Offices.CAPITOL
		assert_eq(UiStyle.city(), "", "none at home")
		assert_eq(UiStyle.look_id(), own, "the player's own style is back")


func test_a_city_without_a_look_leaves_the_players_own() -> void:
	assert_eq(CityLooks.look_of({"look": null}), "", "an empty cell is no look")
	for region: Dictionary in RunTrips.active_regions():
		if CityLooks.look_of(region).is_empty():
			GameState.office_location = str(region["zone"])
			assert_eq(UiStyle.look_id(), UiStyle.equipped(), str(region["city"]))


func test_what_a_look_leaves_out_is_living_offices() -> void:
	var rows := [{"style": "living_office", "group": "colour", "token": "accent", "value": "#111111"},
		{"style": "living_office", "group": "colour", "token": "ok", "value": "#222222"},
		{"style": "city_x", "group": "colour", "token": "accent", "value": "#333333"}]
	var idx := UiStyles.index(rows)
	assert_eq(UiStyles.token(idx, "city_x", "colour", "accent"), "#333333")
	assert_eq(UiStyles.token(idx, "city_x", "colour", "ok"), "#222222")


func test_every_picture_and_font_of_a_look_exists() -> void:
	for region: Dictionary in _cities():
		var look := CityLooks.look_of(region)
		for key: String in ["hall_picture", "media_picture", "caucus_picture"]:
			assert_true(ArtLoader.exists(ArtLoader.folder("background") + str(region[key]) + ".png"), "%s %s" % [region["city"], key])
		for token: String in ["ground", "map", "window"]:
			var file := UiStyles.token(UiStyle.idx(), look, "art", token)
			assert_true(ArtLoader.exists(ArtLoader.folder("background") + file + ".png"), "%s %s" % [region["city"], token])
		for role: String in ["display", "heading", "body", "strong", "sign"]:
			var path := UiStyleTheme.city_font(look, role, UiStyle.idx())
			assert_true(ResourceLoader.exists(path), path)


## Long vowels are the letters Yezo's names need most: they must be in the city's own fonts, not borrowed from another.
func test_the_long_vowels_are_in_the_citys_own_fonts() -> void:
	for region: Dictionary in _cities():
		for role: String in ["display", "heading", "body", "strong"]:
			var path := UiStyleTheme.city_font(CityLooks.look_of(region), role, UiStyle.idx())
			var font := load(path) as Font
			for letter: String in "ōūŌŪāīēĀĪĒ":
				assert_true(font.has_char(letter.unicode_at(0)), "%s has %s" % [path, letter])


## Every place abroad can be written on its sign, in the cities whose signs carry Japanese or Chinese.
func test_the_signs_letters_are_in_the_sign_font() -> void:
	for region: Dictionary in _cities():
		var font := load(UiStyleTheme.city_font(CityLooks.look_of(region), "sign", UiStyle.idx())) as Font
		var words := UiStyles.token(UiStyle.idx(), CityLooks.look_of(region), "art", "sign")
		if words.is_empty():
			continue   # its signs are in Latin letters; the small name beside one is the game's own Japanese font
		for venue: Dictionary in DataDB.venues:
			if str(venue.get("zone", "")) == str(region["zone"]):
				words += UiKit.jp(venue)
		for letter: String in words:
			assert_true(font.has_char(letter.unicode_at(0)) or letter == " ", "the sign font has %s" % letter)


func test_the_battle_figures_rule_is_one_the_screen_knows() -> void:
	assert_has([CityBattle.CHEST_UP, CityBattle.FULL], CityBattle.layout())


## Every pair of ink and paper a city draws with reads: 4.5 to 1, the usual mark for running words.
func test_every_ink_reads_on_its_paper() -> void:
	var pairs := [["ink_on_dark", "ground"], ["ink_quiet", "ground"], ["ink_on_dark", "panel"], ["ink_quiet", "panel"], ["warning", "panel"], ["label_ground", "ground"],
		["brief_ink", "quiet_fill"], ["brief_muted", "quiet_fill"], ["label", "quiet_fill"], ["label_b", "quiet_fill"], ["frame_up", "quiet_fill"], ["frame_down", "quiet_fill"],
		["button_ink", "button"], ["button_two_ink", "button_two"], ["blocked_ink", "blocked_fill"], ["letter_ink", "letter"], ["intent_ink", "intent"], ["brief_on_accent", "brief_accent"]]
	for region: Dictionary in _cities():
		var look := CityLooks.look_of(region)
		var wanted := pairs.duplicate()
		for turn: int in int(UiStyles.number(UiStyle.idx(), look, "shape", "sides", 2.0)):
			for ink: String in ["brief_ink", "brief_muted", "label"]:
				wanted.append([ink, "fill_" + CityLook.SIDES[turn]])
		for pair: Array in wanted:
			var ratio := IntentPill.contrast(UiStyles.colour(UiStyle.idx(), look, pair[0]), UiStyles.colour(UiStyle.idx(), look, pair[1]))
			assert_gt(ratio, 4.5, "%s: %s on %s is %.1f to 1" % [region["city"], pair[0], pair[1], ratio])


## A city whose rows list the seasons of its snow wears it only then, and has a picture without it for each of the others.
func test_snow_lies_only_in_its_seasons() -> void:
	var table: Dictionary = DataDB.rules.get("seasons", {})
	var calendar := GameState.calendar.duplicate(true)
	var snowy := 0
	for region: Dictionary in _cities():
		var look := CityLooks.look_of(region)
		var listed := UiStyles.token(UiStyle.idx(), look, "shape", "lip_seasons")
		if listed.is_empty():
			continue
		snowy += 1
		GameState.office_location = str(region["zone"])
		var seen := {}
		for week: int in 53:
			GameState.calendar["week"] = week + 1
			var season := CityLook.season()
			if seen.has(season):
				continue
			seen[season] = true
			var snow := listed.contains(season)
			assert_eq(CityLook.frame_box(0).lip_px != 0.0, snow, "%s in %s" % [region["city"], season])
			for token: String in ["ground", "map", "window"]:
				assert_eq(CityLook.art(token) == CityLook.text("art", token), snow, "%s: the %s in %s" % [region["city"], token, season])
		assert_eq(seen.size(), table.size(), "every season was looked at")
	GameState.calendar = calendar
	assert_gt(snowy, 0, "a city has snow")


func test_every_place_abroad_shows_a_picture_and_a_painted_one_wins() -> void:
	var stand_ins: Dictionary = DataDB.art["background_stand_ins"]
	for region: Dictionary in _cities():
		for venue: Dictionary in DataDB.venues:
			if str(venue.get("zone", "")) != str(region["zone"]):
				continue
			var id := str(venue["background"])
			var path := ArtLoader.background_path(id)
			assert_ne(path, "", "%s has a picture to show" % id)
			var own := ArtLoader.folder("background") + id + ".png"
			if ArtLoader.exists(own):
				assert_eq(path, own, "its own picture wins")
			else:
				assert_true(path.contains(str(stand_ins[id])), "%s shows the city's own room" % id)


func test_the_light_wraps_with_its_word() -> void:
	var title := Label.new()
	title.text = "A long name that wraps"
	add_child_autofree(title)
	NeonGlow.attach(title, Color.WHITE)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_constant_override("line_spacing", -7)
	title.draw.emit()
	for light: Node in title.get_children():
		assert_eq((light as Label).autowrap_mode, title.autowrap_mode, "the light breaks its lines where the word does")
		assert_eq((light as Label).get_theme_constant("line_spacing"), -7, "and sits on the same lines")

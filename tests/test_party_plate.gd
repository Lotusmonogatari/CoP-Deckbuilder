extends GutTest
## A party's name stands on a wash of its own color with blurred edges, in the page's ordinary letters (Cameron, 2026-12-27; before, it was
## in the party's color on a near-white or near-black plate).


## Dark letters on a light card and light letters on a dark one both read at least 4.5 to 1 on every party's wash, in every look and city.
func test_every_party_name_reads_on_its_wash_in_every_look() -> void:
	for style: String in [UiStyles.LIVING_OFFICE, UiStyles.WOODBLOCK, UiStyles.BROADCAST]:
		UiStyle.trying = style
		Layout.apply_ui_style()
		var look := OfficeFrameStyles.look()
		for party: Dictionary in DataDB.parties:
			var behind := (look["card"] as Color).blend(PartyLabel.wash(PartyDisplay.color_for(party)).bg_color)
			assert_gte(PartyDisplay.contrast(look["ink"], behind), 4.5, "%s in %s" % [party["name"], style])
	UiStyle.trying = ""
	Layout.apply_ui_style()


func test_the_wash_is_the_partys_own_color_see_through_and_fades_out() -> void:
	for party: Dictionary in DataDB.parties:
		var colour := PartyDisplay.color_for(party)
		var box := PartyLabel.wash(colour)
		assert_true(Color(box.bg_color, 1.0).is_equal_approx(colour), "%s keeps its color" % party["name"])
		assert_almost_eq(box.bg_color.a, float(DataDB.balance["party_name_wash"]), 0.01)
		assert_true(box.border_blend and box.border_color.a == 0.0 and box.border_width_left > 0, "the edge fades to nothing")


func test_a_plate_under_the_name_stays_solid() -> void:
	var box := PartyLabel.wash(Color(1, 0, 0), Color(0.1, 0.1, 0.1, 1.0))
	assert_almost_eq(box.bg_color.a, 1.0, 0.01)


func test_the_letters_are_left_to_the_page() -> void:
	var label := Label.new()
	add_child_autofree(label)
	var before := label.get_theme_color("font_color")
	PartyLabel.apply(label, DataDB.parties[0])
	assert_eq(label.get_theme_color("font_color"), before)
	assert_eq(str(label.get_meta(PartyLabel.META)), str(DataDB.parties[0]["party_id"]))


## No screen marks the player's own party with words after its name (Cameron, 2026-12-27).
func test_no_tag_marks_the_players_own_party() -> void:
	for key: String in DataDB.strings:
		var said := str(DataDB.strings[key]).to_lower()
		assert_false(said.contains("(your party)") or said.contains("(yours)") or said.contains("}, your party"), key)

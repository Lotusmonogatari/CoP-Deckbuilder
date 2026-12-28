extends GutTest
## OrgChip: the organization icon with a fade and a number (2026-10-20).


func test_a_chip_shows_the_signed_number_and_the_right_fade() -> void:
	var up := OrgChip.make("BO05", 3)
	var down := OrgChip.make("BO05", -2)
	var none := OrgChip.make("BO05", 0)
	for chip: Button in [up, down, none]:
		add_child_autofree(chip)
	assert_eq((up.find_child("Mark", true, false) as Label).text, "+3")
	assert_eq((down.find_child("Mark", true, false) as Label).text, "-2")
	assert_eq((none.find_child("Mark", true, false) as Label).text, "0")
	assert_eq((up.find_child("Shade", true, false) as TextureRect).modulate, OrgChip.GAIN)
	assert_eq((down.find_child("Shade", true, false) as TextureRect).modulate, OrgChip.LOSS)
	assert_eq((none.find_child("Shade", true, false) as TextureRect).modulate, OrgChip.NEUTRAL)


func test_tapping_a_chip_names_the_organization_and_a_tap_closes_it() -> void:
	var chip := OrgChip.make("BO05", 1)
	add_child_autofree(chip)
	chip.pressed.emit()
	var overlay := get_tree().root.get_node_or_null("OrgNameOverlay")
	assert_not_null(overlay)
	assert_eq((overlay.find_child("NameLabel", true, false) as Label).text, OrgChip.name_of("BO05"))
	overlay.free()


func test_rows_sort_gains_first_and_merge_repeats() -> void:
	var merged := OrgChip.merged([{"id": "BO05", "delta": 1}, {"id": "BO07", "delta": -2},
		{"id": "BO05", "delta": 2}, {"id": "XX99", "delta": 5}])
	assert_eq(merged.size(), 2, "an unknown target is dropped, repeats fold together")
	var ordered := OrgChip.sorted(merged)
	assert_eq(ordered[0]["id"], "BO05")
	assert_eq(int(ordered[0]["delta"]), 3)


func test_an_audience_group_is_a_valid_target() -> void:
	assert_false(OrgChip.name_of("SG01").is_empty())


func test_side_chips_carry_no_number() -> void:
	var row := OrgChip.side_row(["BO05"], true)
	add_child_autofree(row)
	assert_eq((row.find_child("Mark", true, false) as Label).text, "")


func test_every_country_and_party_has_a_chip_and_a_stand_in_until_it_is_drawn() -> void:
	for id: String in DataDB.bars.map(func(b: Dictionary) -> String: return str(b["bar_id"])) + DataDB.parties.map(func(p: Dictionary) -> String: return str(p["party_id"])):
		assert_false(OrgChip.name_of(id).is_empty(), id)
		for icon: Control in [OrgChip.make(id, 2), OrgChip.picture(id, 84.0)]:
			add_child_autofree(icon)
			assert_eq(icon.has_node("StandIn"), not ArtLoader.icon_is_drawn(id), "%s: words only while the icon is not drawn" % id)
	var drawn := OrgChip.picture("BO05", 84.0)
	add_child_autofree(drawn)
	assert_false(drawn.has_node("StandIn"), "an organization keeps its own icon")


func test_an_icon_is_never_smaller_than_the_smallest_and_follows_the_text_size() -> void:
	assert_eq(IconSize.scaled(40.0, 96.0, 1.0), 96.0)
	assert_eq(IconSize.scaled(120.0, 96.0, 1.0), 120.0)
	assert_eq(IconSize.scaled(120.0, 96.0, 1.2), 144.0)
	var icon: Control = autofree(OrgChip.picture("BO04", 10.0))
	assert_eq(icon.custom_minimum_size.x, IconSize.px(10.0))


func test_a_clear_chip_has_nothing_over_its_picture() -> void:
	var cell: Control = autofree(OrgChip.clear("BO04", -3, 140.0, OfficeFrameStyles.look()))
	assert_null(cell.find_child("Shade", true, false))
	assert_eq((cell.find_child("Change", true, false) as Label).text, "-3")

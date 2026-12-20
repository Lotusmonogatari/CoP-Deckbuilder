extends GutTest
## The search box (2026-12-20): the matcher, and the box narrowing a list without rebuilding it.


func test_empty_query_matches_everything() -> void:
	assert_true(ListFilter.matches("Anything at all", ""))
	assert_true(ListFilter.matches("", "   "))


func test_every_word_must_be_found_in_any_order() -> void:
	assert_true(ListFilter.matches("School tax relief", "tax school"))
	assert_false(ListFilter.matches("School tax relief", "tax ferry"))


func test_capitals_and_accents_do_not_matter() -> void:
	assert_true(ListFilter.matches("Ōno Haruka", "ono"))
	assert_true(ListFilter.matches("Café", "CAFE"))
	assert_true(ListFilter.matches("ono", "Ōno"))


func _list(names: Array) -> VBoxContainer:
	var column := VBoxContainer.new()
	for item: String in names:
		var row := Label.new()
		row.text = item
		row.set_meta(ListSearch.TEXT_META, item)
		column.add_child(row)
	return column


func test_typing_hides_rows_and_clear_shows_them() -> void:
	var column := _list(["Bear sightings", "Ferry fares", "Bear tax"])
	var search := ListSearch.make()
	add_child_autofree(column)
	add_child_autofree(search)
	search.bind([column])
	search.set_query("bear")
	assert_eq([column.get_child(0).visible, column.get_child(1).visible, column.get_child(2).visible], [true, false, true])
	search.set_query("zzz")
	assert_true(search.find_child("SearchEmpty", true, false).visible, "says nothing matches")
	search.clear()
	assert_true(column.get_child(1).visible)
	assert_false(search.find_child("SearchEmpty", true, false).visible)


func test_a_heading_hides_with_its_rows_and_a_card_with_its_grid() -> void:
	var column := VBoxContainer.new()
	var heading_one := Label.new()
	heading_one.set_meta(ListSearch.HEADING_META, true)
	column.add_child(heading_one)
	for item: String in ["Alpha", "Beta"]:
		var row := Label.new()
		row.set_meta(ListSearch.TEXT_META, item)
		column.add_child(row)
	var heading_two := Label.new()
	heading_two.set_meta(ListSearch.HEADING_META, true)
	column.add_child(heading_two)
	var gamma := Label.new()
	gamma.set_meta(ListSearch.TEXT_META, "Gamma")
	column.add_child(gamma)
	var card := Control.new()
	var grid := VBoxContainer.new()
	grid.set_meta(ListSearch.CARD_META, card)
	var delta := Label.new()
	delta.set_meta(ListSearch.TEXT_META, "Delta")
	grid.add_child(delta)
	var search := ListSearch.make()
	add_child_autofree(column)
	add_child_autofree(grid)
	add_child_autofree(card)
	add_child_autofree(search)
	search.bind([column, grid])
	search.set_query("gamma")
	assert_false(heading_one.visible)
	assert_true(heading_two.visible)
	assert_false(card.visible)
	search.set_query("")
	assert_true(heading_one.visible)
	assert_true(card.visible)

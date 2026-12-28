extends GutTest
## The filter buttons over the Gauntlets list (2026-12-28, Cameron): a row must belong to every filter that is on, a row that carries none is
## never hidden by them, and the search box narrows what is left.


func _row(words: String, filters: Variant = null) -> Label:
	var row := Label.new()
	row.text = words
	row.set_meta(ListSearch.TEXT_META, words)
	if filters != null:
		row.set_meta(ListSearch.FILTER_META, filters)
	return row


func _list(chosen: Array) -> Array:
	var column := VBoxContainer.new()
	add_child_autofree(column)
	var search := ListSearch.make("")
	search.add_filters([["a", "A"], ["b", "B"]], chosen)
	column.add_child(search)
	var heading := Label.new()
	heading.set_meta(ListSearch.HEADING_META, true)
	column.add_child(heading)
	var rows: Array = [_row("one", ["a"]), _row("two", ["a", "b"]), _row("three", [])]
	for row: Label in rows:
		column.add_child(row)
	search.bind([column])
	return [search, heading, rows]


func _shown(rows: Array) -> Array:
	return rows.filter(func(row: Label) -> bool: return row.visible).map(func(row: Label) -> String: return row.text)


func test_a_row_must_belong_to_every_filter_that_is_on() -> void:
	var list := _list([])
	var search: ListSearch = list[0]
	assert_eq(_shown(list[2]), ["one", "two", "three"])
	watch_signals(search)
	(search.find_child("Filter_a", true, false) as Button).button_pressed = true
	assert_eq(_shown(list[2]), ["one", "two"])
	(search.find_child("Filter_b", true, false) as Button).button_pressed = true
	assert_eq(_shown(list[2]), ["two"])
	assert_signal_emitted_with_parameters(search, "filters_changed", [["a", "b"]])
	search.set_query("one")
	assert_eq(_shown(list[2]), [])
	assert_false((list[1] as Label).visible, "a heading with nothing under it goes")
	assert_true((search.find_child("SearchEmpty", true, false) as Label).visible)


func test_filters_already_on_count_from_the_start() -> void:
	assert_eq(_shown(_list(["b"])[2]), ["two"])


func test_a_row_with_no_filters_of_its_own_always_stays() -> void:
	var list := _list(["b"])
	var due := _row("due")
	((list[1] as Label).get_parent()).add_child(due)
	(list[0] as ListSearch).apply()
	assert_true(due.visible)

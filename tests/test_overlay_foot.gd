extends GutTest
## A panel's Back (and Confirm) stay on the screen however long its list is (a tester's report, 2026-11-28: the Levels list is thousands
## of pixels tall and Back sat at its far end, "gone" at Large text). They live in a foot pinned below the scrolling column.

var _panel: Overlay


func before_each() -> void:
	_panel = Overlay.new()
	add_child_autofree(_panel)


func _long_rows(count: int) -> Array[Control]:
	var rows: Array[Control] = []
	for i in count:
		var line := Label.new()
		line.text = "Row %d" % i
		rows.append(line)
	return rows


func test_back_is_in_the_foot_not_in_the_scrolling_column() -> void:
	_panel.open("A long list", _long_rows(200))
	var back := _panel.find_child("Back", true, false) as Button
	var column := _panel.get_node("Margin/Scroll/Centre/Column")
	assert_not_null(back)
	assert_false(column.is_ancestor_of(back), "Back is not inside the column that scrolls")
	assert_true(_panel.get_node("Margin/Foot").is_ancestor_of(back), "it is in the foot")
	assert_true(back.is_visible_in_tree())


func test_confirm_sits_above_back_in_the_foot() -> void:
	_panel.open("A choice", _long_rows(3), "Do it")
	var foot := _panel.get_node("Margin/Foot/FootColumn")
	assert_eq(foot.get_child(0).name, "Confirm")
	assert_eq(foot.get_child(1).name, "Back")
	assert_true((foot.get_child(0) as Button).visible)


func test_the_foot_is_not_drawn_when_there_is_no_button_to_show() -> void:
	_panel.show_back = false
	_panel.open("Read this", _long_rows(2))
	assert_false(_panel.get_node("Margin/Foot").visible)
	_panel.show_back = true
	_panel.open("Read this", _long_rows(2))
	assert_true(_panel.get_node("Margin/Foot").visible)


func test_the_column_keeps_room_clear_for_the_foot() -> void:
	_panel.open("A list", _long_rows(5))
	await get_tree().process_frame
	await get_tree().process_frame
	var spacer := _panel.find_child("FootSpacer", true, false) as Control
	assert_not_null(spacer)
	assert_gt(spacer.custom_minimum_size.y, 100.0, "the last rows can scroll clear of the foot")


func test_a_tap_on_the_foot_is_not_a_tap_outside() -> void:
	_panel.open("A short list", _long_rows(1), "Do it")
	await get_tree().process_frame
	await get_tree().process_frame
	var back := _panel.find_child("Back", true, false) as Button
	assert_true(_panel.content_rect().has_point(back.get_global_rect().get_center()), "Back is inside the panel's content")

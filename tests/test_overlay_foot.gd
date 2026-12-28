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
	assert_true(_panel.get_node("Foot").is_ancestor_of(back), "it is in the foot")
	assert_true(back.is_visible_in_tree())


## One way back (2026-12-28, Cameron): Back at the bottom left, the main button to its right, also after a card or a frame borrowed them.
func test_back_stands_left_of_confirm_in_the_foot() -> void:
	for before: String in ["nothing", "a card", "a frame"]:
		if before == "a card":
			_panel.open_card({"title": "Card"}, "Yes", "No")
		elif before == "a frame":
			var frame := OfficeScreenFrame.new()
			frame.setup({"title": "Page", "rows": []})
			_panel.open_frame(frame)
		_panel.open("A choice", _long_rows(3), "Do it")
		await get_tree().process_frame
		await get_tree().process_frame
		var foot := _panel.get_node("Foot/FootColumn")
		var back := foot.get_node("Back") as Button
		var confirm := foot.get_node("Confirm") as Button
		assert_true(confirm.visible)
		assert_lt(back.get_global_rect().end.x, confirm.global_position.x + 1.0, "Back is left of the main button after " + before)
		assert_almost_eq(back.global_position.y, confirm.global_position.y, 1.0, "on one row after " + before)
		assert_gt(confirm.size.x, back.size.x, "the main button is the wide one after " + before)


func test_the_foot_is_not_drawn_when_there_is_no_button_to_show() -> void:
	_panel.show_back = false
	_panel.open("Read this", _long_rows(2))
	assert_false(_panel.get_node("Foot").visible)
	_panel.show_back = true
	_panel.open("Read this", _long_rows(2))
	assert_true(_panel.get_node("Foot").visible)


func test_the_list_ends_where_the_foot_begins() -> void:
	_panel.open("A list", _long_rows(5))
	await get_tree().process_frame
	await get_tree().process_frame
	var margin := _panel.get_node("Margin") as MarginContainer
	var foot := _panel.get_node("Foot") as Control
	assert_gt(margin.get_theme_constant("margin_bottom"), Overlay.PANEL_MARGIN + 100, "the margin is raised by the foot's height")
	assert_lte(margin.get_theme_constant("margin_bottom"), Overlay.PANEL_MARGIN + int(ceilf(foot.get_combined_minimum_size().y)) + 1)
	_panel.show_back = false
	_panel.open("Read this", _long_rows(5))
	await get_tree().process_frame
	assert_eq(margin.get_theme_constant("margin_bottom"), Overlay.PANEL_MARGIN, "no foot, no extra margin")


func test_a_tap_on_the_foot_is_not_a_tap_outside() -> void:
	_panel.open("A short list", _long_rows(1), "Do it")
	await get_tree().process_frame
	await get_tree().process_frame
	var back := _panel.find_child("Back", true, false) as Button
	assert_true(_panel.content_rect().has_point(back.get_global_rect().get_center()), "Back is inside the panel's content")


## A question the player backed out of must not be answered by the next one (2026-12-28: New game, Back, then Load a save ran both).
func test_only_the_question_on_screen_is_answered() -> void:
	var answered: Array[String] = []
	_panel.ask("First", _long_rows(1), "Yes", func() -> void: answered.append("first"))
	assert_true(_panel.has_card(), "a question is a card")
	_panel.go_back()
	assert_eq(answered.size(), 0, "Back answers nothing")
	_panel.ask("Second", _long_rows(1), "Yes", func() -> void: answered.append("second"))
	(_panel.find_child("Confirm", true, false) as Button).pressed.emit()
	assert_eq(answered, ["second"] as Array[String])
	assert_false(_panel.visible)

extends GutTest
## A frame drawn again in place of the same screen keeps the player's scroll place (a tester's report, 2026-11-29: screens that rebuild
## after a tap jumped to the top and caught). A screen opened afresh, or another tab, starts at the top.

var _panel: Overlay


func before_each() -> void:
	_panel = Overlay.new()
	add_child_autofree(_panel)


func _frame(title: String, tab: String = "") -> OfficeScreenFrame:
	var rows: Array[Control] = []
	for i in 60:
		var card := Label.new()
		card.text = "Row %d" % i
		card.custom_minimum_size = Vector2(0, 120)
		rows.append(card)
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": title, "chips": [], "tabs": [{"id": "a", "text": "A"}, {"id": "b", "text": "B"}], "active_tab": tab, "rows": rows})
	return frame


func _scroll_of(frame: OfficeScreenFrame) -> ScrollContainer:
	return frame.find_child("FrameScroll", true, false) as ScrollContainer


func test_the_same_screen_drawn_again_keeps_its_place() -> void:
	_panel.open_frame(_frame("Staff", "a"), "Back")
	await get_tree().process_frame
	await get_tree().process_frame
	_scroll_of(_panel.current_frame()).scroll_vertical = 700
	await get_tree().process_frame
	_panel.open_frame(_frame("Staff", "a"), "Back")
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(_scroll_of(_panel.current_frame()).scroll_vertical, 700, "the place survives the redraw")
	assert_almost_eq(_panel.current_frame().modulate.a, 1.0, 0.01, "and the screen is shown again")


func test_another_tab_or_screen_starts_at_the_top() -> void:
	_panel.open_frame(_frame("Staff", "a"), "Back")
	await get_tree().process_frame
	await get_tree().process_frame
	_scroll_of(_panel.current_frame()).scroll_vertical = 700
	await get_tree().process_frame
	_panel.open_frame(_frame("Staff", "b"), "Back")
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(_scroll_of(_panel.current_frame()).scroll_vertical, 0, "a new tab starts at the top")
	_panel.open_frame(_frame("Deck", "b"), "Back")
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(_scroll_of(_panel.current_frame()).scroll_vertical, 0, "another screen starts at the top")


func test_a_screen_opened_after_the_panel_was_closed_starts_at_the_top() -> void:
	_panel.open_frame(_frame("Staff", "a"), "Back")
	await get_tree().process_frame
	await get_tree().process_frame
	_scroll_of(_panel.current_frame()).scroll_vertical = 700
	await get_tree().process_frame
	_panel.close()
	_panel.open_frame(_frame("Staff", "a"), "Back")
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(_scroll_of(_panel.current_frame()).scroll_vertical, 0, "opened afresh after a close")

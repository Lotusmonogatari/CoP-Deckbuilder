extends GutTest
## Spare room goes to bigger text (ComfortFit, Cameron 2026-11-30): the scale is applied to labels only, and reset puts everything back.


func _column() -> VBoxContainer:
	var column := VBoxContainer.new()
	add_child_autofree(column)
	return column


func test_boost_scales_a_label_and_reset_restores_it() -> void:
	var column := _column()
	var label := Label.new()
	label.text = "Some body text"
	column.add_child(label)
	var base := label.get_theme_font_size("font_size")
	ComfortFit.boost(column, 1.3)
	assert_eq(label.get_theme_font_size("font_size"), roundi(float(base) * 1.3), "raised to 1.3 times")
	ComfortFit.boost(column, 1.2)
	assert_eq(label.get_theme_font_size("font_size"), roundi(float(base) * 1.2), "a second step starts from the standard size, not the raised one")
	ComfortFit.reset(column)
	assert_eq(label.get_theme_font_size("font_size"), base, "back to the standard size")
	assert_false(label.has_theme_font_size_override("font_size"), "and no override left behind")


func test_a_label_with_its_own_size_gets_it_back() -> void:
	var column := _column()
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 40)
	column.add_child(label)
	ComfortFit.boost(column, 1.2)
	assert_eq(label.get_theme_font_size("font_size"), 48)
	ComfortFit.reset(column)
	assert_eq(label.get_theme_font_size("font_size"), 40)
	assert_true(label.has_theme_font_size_override("font_size"))


func test_one_line_labels_buttons_and_marked_labels_are_left_alone() -> void:
	var column := _column()
	var badge := Label.new()
	badge.set_meta(UiKit.ONE_LINE_META, true)
	var marked := Label.new()
	marked.set_meta(ComfortFit.SKIP_META, true)
	var button := Button.new()
	for node: Control in [badge, marked, button]:
		column.add_child(node)
	var sizes := [badge.get_theme_font_size("font_size"), marked.get_theme_font_size("font_size"), button.get_theme_font_size("font_size")]
	ComfortFit.boost(column, 1.3)
	assert_eq([badge.get_theme_font_size("font_size"), marked.get_theme_font_size("font_size"), button.get_theme_font_size("font_size")], sizes)


func test_a_directive_that_has_not_moved_stays_one_line() -> void:
	var card := EventsView.directive_card(OfficeFrameStyles.look(), {"whip": "W", "whip_title": "T", "whip_id": "OP00", "cue": "c", "booster": "B",
		"target": 10, "moved": 0, "on_track": false, "reward": [], "penalty": []})
	add_child_autofree(card)
	assert_true(card.find_child("DirectiveChange", true, false) is Button, "a button, not a wrapping chip")

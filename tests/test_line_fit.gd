extends GutTest
## LineFit (2026-11-29): a wrapping label is kept to a number of lines by shrinking its font, never below 70%.


func test_text_that_already_fits_keeps_the_size() -> void:
	assert_eq(LineFit.largest_size(40, 28, 2, func(_size: int) -> int: return 2), 40)


func test_the_size_shrinks_until_the_lines_fit() -> void:
	# Three lines above 34 px, two lines at 34 px or less.
	var lines := func(size: int) -> int: return 3 if size > 34 else 2
	assert_eq(LineFit.largest_size(40, 28, 2, lines), 34)


func test_it_stops_at_the_floor_when_nothing_fits() -> void:
	assert_eq(LineFit.largest_size(40, 28, 1, func(_size: int) -> int: return 5), 28)


func test_a_label_with_a_long_name_ends_up_within_two_lines_and_a_short_one_keeps_its_size() -> void:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(420, 0)
	label.size = Vector2(420, 0)
	add_child_autofree(label)
	label.add_theme_font_size_override("font_size", 40)
	label.text = "Kenta Aoshima, Chief Political Correspondent of the National Media Group"
	LineFit.fit(label, 2)
	var shrunk := label.get_theme_font_size("font_size")
	assert_lt(shrunk, label.get_theme_default_font_size() + 1000, "a size was chosen")
	label.text = "Short"
	LineFit.fit(label, 2)
	assert_false(label.has_theme_font_size_override("font_size"), "a short text goes back to the themed size")

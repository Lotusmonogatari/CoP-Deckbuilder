extends GutTest
## Tester report 2026-12-19: a long surname ran past the name plate on the visitor screen.
## The plate now shrinks the name until its longest word fits.


func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"HeaderLabel"
	add_child_autofree(label)
	return label


func _widest_word(label: Label) -> float:
	var font := label.get_theme_font("font")
	var size := label.get_theme_font_size("font_size")
	var widest := 0.0
	for word: String in label.text.split(" ", false):
		widest = maxf(widest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x)
	return widest


func test_a_name_wider_than_the_plate_shrinks_to_fit() -> void:
	var label := _label("Wakabayashi-Kobayashi-Matsumoto")
	var usual := label.get_theme_font_size("font_size")
	VisitLayout._fit_name_font(label, 200.0)
	var shrunk := label.get_theme_font_size("font_size")
	assert_lt(shrunk, usual, "the name got smaller")
	assert_gte(float(shrunk), float(usual) * VisitLayout.NAME_SHRINK_FLOOR - 1.0, "never below the floor")


func test_a_short_name_is_left_alone() -> void:
	var label := _label("Ito")
	var usual := label.get_theme_font_size("font_size")
	VisitLayout._fit_name_font(label, 300.0)
	assert_eq(label.get_theme_font_size("font_size"), usual)
	assert_false(label.has_theme_font_size_override("font_size"))


func test_fitting_twice_does_not_keep_shrinking() -> void:
	var label := _label("Wakabayashi-Kobayashi")
	VisitLayout._fit_name_font(label, 200.0)
	var once := label.get_theme_font_size("font_size")
	VisitLayout._fit_name_font(label, 200.0)
	assert_eq(label.get_theme_font_size("font_size"), once)

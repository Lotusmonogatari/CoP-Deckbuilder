extends GutTest
## A title too long for its plate scrolls; one that fits stands still (TitleScroll, 2026-12-26).


func _title(text: String) -> Label:
	var label := Label.new()
	label.clip_text = true
	label.text = text
	add_child_autofree(label)
	label.size = Vector2(300.0, 60.0)
	return label


func test_the_words_rest_then_travel_then_start_again() -> void:
	assert_eq(TitleScroll.offset_at(1.0, 100.0, 50.0, 2.0), 0.0, "resting")
	assert_almost_eq(TitleScroll.offset_at(3.0, 100.0, 50.0, 2.0), 50.0, 0.01, "one second of travel")
	assert_almost_eq(TitleScroll.offset_at(4.5, 100.0, 50.0, 2.0), 0.0, 0.01, "the second copy has taken the first one's place")
	assert_eq(TitleScroll.offset_at(9.0, 0.0, 50.0, 2.0), 0.0, "nothing to travel")


func test_a_short_name_stands_still() -> void:
	var title := _title("Hall")
	var scroll := TitleScroll.attach(title)
	assert_false(scroll.is_scrolling())
	assert_eq(title.visible_characters, -1, "it draws its own letters")


func test_a_long_name_scrolls_and_the_title_keeps_its_text() -> void:
	var words := "A very long name ".repeat(10).strip_edges()
	var title := _title(words)
	var scroll := TitleScroll.attach(title)
	assert_true(scroll.is_scrolling())
	assert_eq(title.text, words)
	assert_eq(title.visible_characters, 0, "only the moving copy shows")
	assert_true(scroll.clip_contents)
	title.size.x = 20000.0
	await wait_frames(2)
	assert_false(scroll.is_scrolling(), "it fits now")
	assert_same(TitleScroll.attach(title), scroll, "one scroller for a title")


func test_the_rest_and_the_gap_are_in_the_workbook() -> void:
	assert_gt(float(DataDB.balance.get("stage_title_rest_seconds", 0)), 0.0)
	assert_gt(float(DataDB.balance.get("stage_title_gap", 0)), 0.0)


## The card in the hand whose name is longest (or shortest), shown the way the hand shows it.
func _card(longest: bool) -> CardView:
	var rows: Array = DataDB.cards.duplicate()
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["name_en"]).length() < str(b["name_en"]).length())
	var view := CardView.new()
	add_child_autofree(view)
	view.show_card(rows[-1 if longest else 0])
	return view


func test_a_long_card_name_scrolls_only_while_the_card_is_selected() -> void:
	var view := _card(true)
	var title := view._name_label
	var small := title.get_theme_font_size("font_size")
	assert_null(title.get_node_or_null("TitleScroll"), "in the hand it is shrunk to fit and stands still")
	view.selected = true
	await wait_physics_frames(2)
	var scroll := title.get_node("TitleScroll") as TitleScroll
	assert_true(scroll.is_scrolling(), "selected, it scrolls")
	assert_eq(title.get_theme_font_size("font_size"), CardView.NAME_FONT_SIZE, "at full size")
	assert_gt(CardView.NAME_FONT_SIZE, small)
	scroll._elapsed = 1.5
	view.show_card(view.card)
	view.selected = true
	await wait_physics_frames(2)
	assert_true(scroll.is_scrolling() and scroll._elapsed >= 1.5, "a redraw of the hand does not start it over")
	view.selected = false
	assert_false(scroll.is_scrolling(), "put back, it stands still")
	assert_eq(title.get_theme_font_size("font_size"), small)
	assert_eq(title.visible_characters, -1)
	view.selected = true
	assert_true(scroll.is_scrolling() and scroll._elapsed == 0.0, "selected again, it starts from the beginning")


func test_a_short_card_name_never_moves() -> void:
	var view := _card(false)
	view.selected = true
	await wait_physics_frames(2)
	assert_false((view._name_label.get_node("TitleScroll") as TitleScroll).is_scrolling())
	assert_eq(view._name_label.visible_characters, -1)

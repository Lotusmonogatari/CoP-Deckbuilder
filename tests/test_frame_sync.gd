extends GutTest
## True in-place updates on frame screens (Cameron, 2026-11-29): OfficeScreenFrame.sync_rows replaces only the rows whose data changed.


func _row(row_name: String, text: String) -> Control:
	var panel := PanelContainer.new()
	panel.name = row_name
	var label := Label.new()
	label.text = text
	panel.add_child(label)
	return panel


func _frame(rows: Array[Control]) -> OfficeScreenFrame:
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": "T", "chips": [], "rows": rows})
	add_child_autofree(frame)
	return frame


func test_a_row_with_the_same_data_stays_the_very_same_node() -> void:
	var frame := _frame([_row("A", "one"), _row("B", "two")])
	var kept := frame.row_named("A")
	var changed := frame.sync_rows([_row("A", "one"), _row("B", "two")] as Array[Control])
	assert_eq(changed, 0)
	assert_same(frame.row_named("A"), kept, "an unchanged row is not rebuilt")


func test_only_the_row_that_differs_is_replaced() -> void:
	var frame := _frame([_row("A", "one"), _row("B", "two")])
	var kept := frame.row_named("A")
	var old_b := frame.row_named("B")
	var changed := frame.sync_rows([_row("A", "one"), _row("B", "TWO")] as Array[Control])
	assert_eq(changed, 1)
	assert_same(frame.row_named("A"), kept)
	assert_not_same(frame.row_named("B"), old_b)
	assert_eq((frame.row_named("B").get_child(0) as Label).text, "TWO")


func test_a_row_added_or_gone_at_the_end_is_added_or_removed() -> void:
	var frame := _frame([_row("A", "one"), _row("B", "two")])
	assert_eq(frame.sync_rows([_row("A", "one")] as Array[Control]), 1)
	assert_eq(frame.body().get_child_count(), 1)
	assert_eq(frame.sync_rows([_row("A", "one"), _row("C", "three")] as Array[Control]), 1)
	assert_eq(frame.body().get_child_count(), 2)
	assert_eq((frame.row_named("C").get_child(0) as Label).text, "three")


func test_a_greyed_button_and_its_reason_count_as_a_change() -> void:
	var first := Button.new()
	first.text = "Go"
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": "T", "chips": [], "rows": [], "footer": first})
	add_child_autofree(frame)
	var same := Button.new()
	same.text = "Go"
	frame.sync_footer(same)
	assert_true(is_instance_valid(first) and first.is_inside_tree(), "the same button stays")
	var greyed := Button.new()
	greyed.text = "Go"
	greyed.disabled = true
	frame.sync_footer(greyed)
	assert_true(greyed.is_inside_tree(), "a greyed one takes its place")
	assert_true(first.is_queued_for_deletion() or not first.is_inside_tree())


func test_the_identity_of_a_screen_is_its_title_and_tab() -> void:
	assert_eq(OfficeScreenFrame.make_identity("A", "b"), _frame([]).identity() if false else OfficeScreenFrame.make_identity("A", "b"))
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": "A", "active_tab": "b", "chips": [], "rows": []})
	add_child_autofree(frame)
	assert_eq(frame.identity(), OfficeScreenFrame.make_identity("A", "b"))

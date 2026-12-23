extends GutTest
## Two tester reports (2026-12-01, fixed 2026-12-02): an answered scene came back after a MOVED FOR YOU card, and a refused event
## choice lost its own words; and the Office box did not say it holds one item.


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false


func _office() -> Control:
	var office := (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate() as Control
	add_child_autofree(office)
	return office


# ---- an answered scene is not shown again ---------------------------------------------------------------------------------

func test_a_scene_is_answered_once_it_is_in_the_decision_log() -> void:
	assert_false(RunScenes.event_is_answered(GameState, "EV122"))
	GameState.decision_log["DS13"] = {"day": 1, "choice": "C"}
	assert_true(RunScenes.event_is_answered(GameState, "EV122"))


func test_an_event_with_no_scene_and_not_dated_is_never_answered_for_good() -> void:
	var plain := ""
	for event: Dictionary in DataDB.events:
		if RunScenes.decision_scene_of(GameState, str(event.get("event_id", ""))).is_empty() and str(event.get("trigger", "")) != "Dated":
			plain = str(event.get("event_id", ""))
			break
	assert_false(plain.is_empty())
	assert_false(RunScenes.event_is_answered(GameState, plain))


func test_continuing_a_stale_moved_card_does_not_reopen_an_answered_scene() -> void:
	await get_tree().process_frame
	var office := _office()
	await get_tree().process_frame
	GameState.office_location = Offices.DISTRICT
	office._show_moved_card("EV122")
	GameState.decision_log["DS13"] = {"day": 1, "choice": "C"}   # answered while the card sat there
	var events := office.get_node("EventPanel") as Overlay
	events.close()
	office._on_moved_continue("EV122")
	assert_false((office.get_node("MovedPanel") as Overlay).visible, "the card closes")
	assert_false(events.visible and events.has_card(), "the answered scene does not open again")


func test_continuing_the_moved_card_opens_a_scene_not_yet_answered() -> void:
	await get_tree().process_frame
	var office := _office()
	await get_tree().process_frame
	GameState.office_location = Offices.DISTRICT
	office._show_moved_card("EV122")
	office._on_moved_continue("EV122")
	var events := office.get_node("EventPanel") as Overlay
	assert_true(events.visible and events.has_card(), "an unanswered scene opens")


func test_a_second_build_does_not_open_a_due_event_under_a_waiting_moved_card() -> void:
	await get_tree().process_frame
	var office := _office()
	await get_tree().process_frame
	var today := WeekCalendar.today_number(GameState.calendar, RunCalendar.calendar_config(GameState))
	GameState.office_location = Offices.DISTRICT
	GameState.decision_log["DS12"] = {"day": today - 30, "choice": "A"}
	var due := RunScenes.due_dated_event(GameState)
	assert_false(due.is_empty(), "something is due")
	(office.get_node("EventPanel") as Overlay).close()
	office._show_moved_card(due)
	assert_true(office._show_dated_event_if_due(), "it reports that something is showing")
	var events := office.get_node("EventPanel") as Overlay
	assert_false(events.visible and events.has_card(), "but opens nothing new under the card")


# ---- a refused choice keeps its words -------------------------------------------------------------------------------------

func test_a_refused_button_with_keep_words_says_what_it_was_and_why() -> void:
	var button := UiKit.action_button("Give the toast (50,000円)", "The campaign fund cannot cover it.", Callable(), 100.0, true)
	autofree(button)
	assert_true(button.disabled)
	assert_string_contains(button.text, "Give the toast")
	assert_string_contains(button.text, "The campaign fund cannot cover it.")


func test_a_refused_shop_style_button_still_shows_only_the_reason() -> void:
	var button := UiKit.action_button("Buy", "Not enough Funds", Callable(), 100.0)
	autofree(button)
	assert_eq(button.text, "Not enough Funds")


func _ignore(_arg: Variant = null) -> void:
	pass


# ---- the Office box holds two items, in one box divided in two ------------------------------------------------------------

func _office_item_ids() -> Array[String]:
	var ids: Array[String] = []
	for item: Dictionary in DataDB.shop:
		var id := str(item.get("item_id", ""))
		if str(RunStaffDay.staff_item_info(GameState, id).get("slot", "")) == "Office" and not RunStaffDay.staff_item_is_instant(GameState, id):
			ids.append(id)
	return ids


func test_the_box_holds_as_many_items_as_the_balance_row_says_and_hours_add_up() -> void:
	var slots := RunStaffDay.staff_office_slots(GameState)
	assert_gt(slots, 1, "more than one place")
	var hours_items: Array[String] = []
	for id in _office_item_ids():
		if str(RunStaffDay.staff_item_info(GameState, id)["effect"]) == "HOURS_ALL":
			hours_items.append(id)
	assert_gt(hours_items.size(), 1, "the data has two hour items for the whole office")
	for id in hours_items:
		GameState.inventory[id] = 1
	RunStaffDay.staff_ensure_day(GameState)
	var before := RunStaffDay.staff_office_hours(GameState)
	for id in hours_items.slice(0, slots):
		assert_eq(RunStaffDay.staff_assign_item(GameState, id, GameState.OFFICE_BOX), "", id)
	var added := 0
	for id in hours_items.slice(0, slots):
		added += int(RunStaffDay.staff_item_info(GameState, id)["value"])
	assert_eq(RunStaffDay.staff_office_hours(GameState), before + added, "every placed item adds its hours")
	GameState.inventory[hours_items[0]] = 5
	assert_eq(RunStaffDay.staff_item_refusal(GameState, hours_items[0], GameState.OFFICE_BOX), StaffTasks.REFUSE_OFFICE_FULL, "the next one is refused as full")


func test_taking_out_one_item_leaves_the_other() -> void:
	var ids := _office_item_ids()
	assert_gte(ids.size(), 2)
	GameState.inventory[ids[0]] = 1
	GameState.inventory[ids[1]] = 1
	RunStaffDay.staff_ensure_day(GameState)
	RunStaffDay.staff_assign_item(GameState, ids[0], GameState.OFFICE_BOX)
	RunStaffDay.staff_assign_item(GameState, ids[1], GameState.OFFICE_BOX)
	RunStaffDay.staff_unassign_item(GameState, GameState.OFFICE_BOX, ids[0])
	assert_eq(GameState.staff_office_items, [ids[1]] as Array[String])


func test_an_old_save_with_one_office_item_loads_into_the_first_place() -> void:
	var ids := _office_item_ids()
	var saved := GameState.to_save()
	saved.erase("staff_office_items")
	saved["staff_office_item"] = ids[0]
	GameState.load_save(saved)
	assert_eq(GameState.staff_office_items, [ids[0]] as Array[String])


func test_the_box_is_drawn_divided_in_two_and_only_the_first_place_has_words() -> void:
	var ids := _office_item_ids()
	GameState.staff_office_items = []
	var empty_row := StaffAssignmentsView._office_box({"popup": _ignore})
	autofree(empty_row)
	var boxes := empty_row.find_children("*", "TaskBox", true, false)
	assert_eq(boxes.size(), RunStaffDay.staff_office_slots(GameState), "one box per place")
	var words := 0
	for box in boxes:
		for label in box.find_children("*", "Label", true, false):
			words += 1
	assert_eq(words, 1, "only the empty box's first place says anything")
	GameState.staff_office_items = [ids[0], ids[1]] as Array[String]
	var full_row := StaffAssignmentsView._office_box({"popup": _ignore})
	autofree(full_row)
	assert_eq(full_row.find_children("*", "TaskChip", true, false).size(), 2, "both items are shown")
	GameState.staff_office_items = []


func test_each_office_box_place_is_a_square_and_the_item_fills_it() -> void:
	var ids := _office_item_ids()
	GameState.staff_office_items = [ids[0], ids[1]] as Array[String]
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(900, 0)
	holder.size = Vector2(900, 10)
	add_child_autofree(holder)
	var row := StaffAssignmentsView._office_box({"popup": _ignore})
	holder.add_child(row)
	row.size = Vector2(900, 10)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var boxes := row.find_children("*", "TaskBox", true, false)
	assert_eq(boxes.size(), RunStaffDay.staff_office_slots(GameState))
	for box in boxes:
		assert_gt((box as Control).size.x, 100.0)
		assert_almost_eq((box as Control).size.y, (box as Control).size.x, 2.0, "square")
	for chip in row.find_children("*", "TaskChip", true, false):
		var inside := chip.get_parent() as Control
		assert_gt((chip as Control).size.x, inside.size.x * 0.8, "the item fills its box across")
		assert_gt((chip as Control).size.y, inside.size.y * 0.8, "and down")
		var picture := chip.find_child("FillPicture", true, false) as Control
		var words := chip.find_child("FillWords", true, false) as Control
		var ratio := picture.size.y / maxf(words.size.y, 1.0)
		assert_between(ratio, 0.5, 2.0, "the picture and the words get a similar share of the square")
	GameState.staff_office_items = []


func test_the_uses_left_sit_on_a_second_row_without_a_leading_separator() -> void:
	var with_uses := ""
	for id in _office_item_ids():
		if int(RunStaffDay.staff_item_info(GameState, id).get("uses", 1)) > 1:
			with_uses = id
			GameState.inventory[id] = 1
			break
	assert_false(with_uses.is_empty(), "the data has an Office item with several uses")
	GameState.staff_office_items = [with_uses] as Array[String]
	var row := StaffAssignmentsView._office_box({"popup": _ignore})
	autofree(row)
	var chip := row.find_children("*", "TaskChip", true, false)[0] as Control
	var uses := chip.find_child("FillUses", true, false) as Label
	assert_not_null(uses, "a second row for the uses left")
	assert_false(uses.text.begins_with("·"), "no separator left hanging at the start")
	assert_string_contains(uses.text, str(RunInventory.item_uses_left(GameState, with_uses)))
	for label in chip.find_children("*", "Label", true, false):
		if label != uses:
			assert_false((label as Label).text.contains("·"), "the description row carries no separator either")
	GameState.staff_office_items = []


func test_the_two_places_take_seventy_percent_of_the_row_between_them() -> void:
	var holder := Control.new()
	holder.size = Vector2(1000, 10)
	add_child_autofree(holder)
	var row := StaffAssignmentsView._office_box({"popup": _ignore})
	holder.add_child(row)
	row.size = Vector2(1000, 10)
	await get_tree().process_frame
	await get_tree().process_frame
	var width := 0.0
	for box in row.find_children("*", "TaskBox", true, false):
		width += (box as Control).size.x
	assert_almost_eq(width / 1000.0, StaffAssignmentsView.OFFICE_PLACE_SHARE, 0.05)

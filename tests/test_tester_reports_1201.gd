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
	assert_false(GameState.event_is_answered("EV122"))
	GameState.decision_log["DS13"] = {"day": 1, "choice": "C"}
	assert_true(GameState.event_is_answered("EV122"))


func test_an_event_with_no_scene_and_not_dated_is_never_answered_for_good() -> void:
	var plain := ""
	for event: Dictionary in DataDB.events:
		if GameState.decision_scene_of(str(event.get("event_id", ""))).is_empty() and str(event.get("trigger", "")) != "Dated":
			plain = str(event.get("event_id", ""))
			break
	assert_false(plain.is_empty())
	assert_false(GameState.event_is_answered(plain))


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
	var today := WeekCalendar.today_number(GameState.calendar, GameState.calendar_config())
	GameState.office_location = Offices.DISTRICT
	GameState.decision_log["DS12"] = {"day": today - 30, "choice": "A"}
	var due := GameState.due_dated_event()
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


# ---- the Office box says it holds one item --------------------------------------------------------------------------------

func test_the_office_box_hint_says_it_holds_one_item_and_a_full_box_says_so() -> void:
	assert_string_contains(Text.say("assign.office_hint").to_lower(), "one item")
	var item_id := ""
	for item: Dictionary in DataDB.shop:
		var id := str(item.get("item_id", ""))
		if str(GameState.staff_item_info(id).get("slot", "")) == "Office" and not GameState.staff_item_is_instant(id):
			item_id = id
			break
	assert_false(item_id.is_empty(), "the data has an Office box item")
	GameState.staff_office_item = item_id
	var box := StaffAssignmentsView._office_box({"popup": _ignore})
	autofree(box)
	var found := false
	for label in box.find_children("*", "Label", true, false):
		if (label as Label).text == Text.say("assign.office_full"):
			found = true
	assert_true(found, "a placed item shows the box is full")
	GameState.staff_office_item = ""

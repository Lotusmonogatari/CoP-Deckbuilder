class_name PartyGiftDriver
extends Node
## The pop-up in which the whip or a party's leader hands over a card (2027-01-01): one at a time, read once, and the card is the player's.

var _failures: Array[String] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.calendar = {"week": 2, "phase": "work", "hours": 0}
	GameState.office_location = Offices.CAPITOL
	var small := RunPartyCards.card_of("PT03", RunPartyCards.STEP_DIRECTIVE)
	var keeper := RunPartyCards.card_of("PT05", RunPartyCards.STEP_OPINION)
	GameState.party_gifts.assign([str(small["card_id"]), str(keeper["card_id"])])
	await _open_office()
	var panel := get_tree().current_scene.get_node("PartyGiftPanel") as Overlay
	_expect(panel.visible, "the whip is waiting in the Office")
	_expect(_texts(panel).contains(str(DataDB.get_opponent("OP134")["name"])), "it says who is speaking")
	_expect(_texts(panel).contains(str(small["giver_line"])), "and what they say")
	_expect(panel.find_child("GiverPicture", true, false) != null and panel.find_child("GiftCard", true, false) != null, "with their picture and the card")
	await _click(_button_with(panel, Text.say("event.continue")))
	await get_tree().create_timer(0.8).timeout
	_expect(RunInventory.item_count(GameState, str(RunPartyCards.item_of(str(small["card_id"]))["item_id"])) == 1, "the card is in the inventory")
	panel = get_tree().current_scene.get_node("PartyGiftPanel") as Overlay
	_expect(panel.visible and _texts(panel).contains(str(keeper["giver_line"])), "then the party leader comes with the next one")
	await _click(_button_with(panel, Text.say("event.continue")))
	await get_tree().create_timer(0.8).timeout
	_expect(GameState.owned_cards.has(str(keeper["card_id"])), "that one is in the collection")
	_expect(not panel.visible and GameState.party_gifts.is_empty(), "and nobody else is waiting")
	_finish()


func _button_with(node: Node, text: String) -> Variant:
	for button in node.find_children("*", "Button", true, false):
		if (button as Button).text == text and (button as Button).is_visible_in_tree():
			return button
	return null


func _texts(node: Node) -> String:
	var out := ""
	for child in node.find_children("*", "Label", true, false):
		out += (child as Label).text + "\n"
	return out


func _open_office() -> void:
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout


func _click(control: Variant) -> void:
	if not (control is Control):
		_failures.append("a control this test needed does not exist")
		return
	await get_tree().process_frame
	await UiWait.settled(get_tree(), control)   # let the target come to rest before pressing it (UiWait, 2026-12-06)
	var where: Vector2 = get_viewport().get_screen_transform() * (control as Control).get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = where
		event.global_position = where
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().create_timer(0.2).timeout


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)


func _finish() -> void:
	SaveManager.delete_save()
	print("")
	if _failures.is_empty():
		print("PARTY GIFT TEST: PASS")
		get_tree().quit(0)
	else:
		print("PARTY GIFT TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

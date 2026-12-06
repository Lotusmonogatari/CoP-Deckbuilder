class_name MarketInPlaceDriver
extends Node
## Buying in the Market changes what changed and nothing else (a tester's report, 2026-11-29: the screen jolted after a purchase, as if it
## wanted to scroll back to the top and caught). The Market used to be thrown away and drawn again after every Buy, starting at the top for
## two frames. Now the same screen stays: the Funds chip, the "You have" card and the bought item's card change in place. This watches every
## frame after a real Buy press: the screen is the same node, the scroll place never moves, and it is never hidden.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.calendar = {"week": 2, "phase": "work", "hours": 0}
	GameState.office_location = Offices.CAPITOL
	GameState.meta["Funds"] = 60000
	GameState.xp = 400
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	var office := get_tree().current_scene
	await _click(office.find_child("InventoryButton", true, false) as Control)
	await get_tree().create_timer(0.5).timeout
	var panel := office.get_node("InventoryPanel") as InventoryPanel
	var frame := panel.current_frame()
	_expect(frame != null, "the Market opens on the Office frame")
	if frame == null:
		_finish()
		return
	var frame_id := frame.get_instance_id()
	var scroll := frame.find_child("FrameScroll", true, false) as ScrollContainer
	scroll.scroll_vertical = 280
	await get_tree().create_timer(0.4).timeout
	var place := scroll.scroll_vertical
	_expect(place > 0, "the list scrolls (at %d)" % place)

	# A Buy button on screen and not greyed.
	var target: Button = null
	for candidate: Node in frame.find_children("Buy", "Button", true, false):
		var button := candidate as Button
		if button.is_visible_in_tree() and not button.disabled and scroll.get_global_rect().has_point(button.get_global_rect().get_center()):
			target = button
			break
	_expect(target != null, "there is a Buy button to press")
	if target == null:
		_finish()
		return
	var funds_before := int(GameState.meta["Funds"])
	var chips_before := _chip_text(frame)
	await _click(target)
	var worst_alpha := 1.0
	var moved := false
	for i in 10:
		await get_tree().process_frame
		var shown := panel.current_frame()
		if shown == null:
			continue
		worst_alpha = minf(worst_alpha, shown.modulate.a)
		var shown_scroll := shown.find_child("FrameScroll", true, false) as ScrollContainer
		if shown_scroll != null and shown_scroll.scroll_vertical != place:
			moved = true
	_expect(int(GameState.meta["Funds"]) < funds_before, "the purchase was made")
	_expect(panel.current_frame() != null and panel.current_frame().get_instance_id() == frame_id, "the same screen is still showing: it was not drawn again")
	_expect(not moved, "the scroll place never moved after the Buy")
	_expect(worst_alpha > 0.99, "the screen was never hidden")
	_expect(panel.current_frame() != null and _chip_text(panel.current_frame()) != chips_before, "the Funds chip shows the new Funds")
	if panel.current_frame() == null:
		_finish()
		return

	# A tab change still starts at the top.
	var styles_tab := panel.current_frame().find_child("StylesTab", true, false) as Control
	await _click(styles_tab)
	await get_tree().create_timer(0.5).timeout
	var after := panel.current_frame().find_child("FrameScroll", true, false) as ScrollContainer if panel.current_frame() != null else null
	_expect(after != null and after.scroll_vertical == 0, "a new tab starts at the top")
	_finish()


func _chip_text(frame: Node) -> String:
	var out := ""
	if frame == null:
		return out
	var chips := frame.find_child("FrameChips", true, false)
	if chips != null:
		for label in chips.find_children("*", "Label", true, false):
			out += (label as Label).text + "|"
	return out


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
	await get_tree().create_timer(0.1).timeout


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)


func _finish() -> void:
	SaveManager.delete_save()
	print("")
	if _failures.is_empty():
		print("MARKET IN PLACE TEST: PASS")
		get_tree().quit(0)
	else:
		print("MARKET IN PLACE TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

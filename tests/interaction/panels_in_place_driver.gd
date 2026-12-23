class_name PanelsInPlaceDriver
extends Node
## Office Management and the Events list change what changed and nothing else (Cameron, 2026-11-29: true in-place updates). Each is
## drawn again after a change in the run (a hire, a purchase, an event arranged); the same screen must stay: the same scroll box and
## place, never hidden, the Funds chip renewed, and a row the change did not touch is the very same node.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.start_new_run("PC02")
	GameState.awaiting_new_game = false
	GameState.staff_recruitment_tier = 2
	GameState.calendar = {"week": 3, "phase": "work", "hours": 0}
	GameState.office_location = Offices.CAPITOL
	GameState.meta["Funds"] = 400000
	RunStaffHire.hire_staff(GameState, "SF04")
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	var office := get_tree().current_scene

	# Office Management, Staff tab.
	await _click(office.get_node("%ManagementButton"))
	await get_tree().create_timer(0.5).timeout
	await _check_in_place("Office Management", office.get("_management_panel") as Overlay, func() -> void:
		GameState.meta["Funds"] = int(GameState.meta["Funds"]) - 1000
		office.call("_show_management_tab", "staff"))
	var back := (office.get("_management_panel") as Overlay).find_child("BackButton", true, false)
	if back is Control:
		await _click(back)
	await get_tree().create_timer(0.3).timeout

	# The Events list.
	(office.get("_management_panel") as Overlay).close()
	office.call("_show_events_list")
	await get_tree().create_timer(0.5).timeout
	await _check_in_place("Events", office.get("_events_panel") as Overlay, func() -> void:
		GameState.meta["Funds"] = int(GameState.meta["Funds"]) - 1000
		office.call("_show_events", "here"), false)
	_finish()


## Draws the screen again where it stands after `change`, and checks nothing jumped.
func _check_in_place(label: String, panel: Overlay, change: Callable, chips_change: bool = true) -> void:
	var frame := panel.current_frame() if panel != null else null
	_expect(frame != null, "%s opens on the Office frame" % label)
	if frame == null:
		return
	var frame_id := frame.get_instance_id()
	var scroll := frame.find_child("FrameScroll", true, false) as ScrollContainer
	var first_row: Node = frame.body().get_child(0) if frame.body().get_child_count() > 0 else null
	_expect(first_row != null, "%s has rows" % label)
	var chips_before := _chip_text(frame)
	change.call()
	var worst_alpha := 1.0
	for i in 8:
		await get_tree().process_frame
		var shown := panel.current_frame()
		if shown != null:
			worst_alpha = minf(worst_alpha, shown.modulate.a)
	_expect(panel.current_frame() != null and panel.current_frame().get_instance_id() == frame_id, "%s: the same screen is still showing" % label)
	_expect(worst_alpha > 0.99, "%s: the screen was never hidden" % label)
	if chips_change:
		_expect(panel.current_frame() != null and _chip_text(panel.current_frame()) != chips_before, "%s: the Funds chip shows the new Funds" % label)
	_expect(scroll != null and is_instance_valid(scroll), "%s: its scroll box stays" % label)
	if first_row != null:
		_expect(is_instance_valid(first_row) and first_row.is_inside_tree(), "%s: a row the change did not touch is the very same node" % label)


func _chip_text(frame: Node) -> String:
	var out := ""
	var chips := frame.find_child("FrameChips", true, false) if frame != null else null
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
		print("PANELS IN PLACE TEST: PASS")
		get_tree().quit(0)
	else:
		print("PANELS IN PLACE TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

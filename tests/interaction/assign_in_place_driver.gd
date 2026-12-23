class_name AssignInPlaceDriver
extends Node
## Giving a task to a person on Staff Assignments changes what changed and nothing else (Cameron, 2026-11-29: true in-place updates).
## The screen used to be thrown away and drawn again after every assignment. Now the same screen stays: the scroll place never moves,
## the screen is never hidden, a card the assignment did not touch is the very same node, and the person's card shows the task.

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
	for id: String in ["SF04", "SF08"]:
		RunStaffHire.hire_staff(GameState, id)
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	var office := get_tree().current_scene
	await _click(office.get_node("%ManagementButton"))
	await get_tree().create_timer(0.4).timeout
	await _click(office.find_child("StaffAssignmentsButton", true, false))
	await get_tree().create_timer(0.6).timeout
	var panel := office.get("_assignments_panel") as Overlay
	var frame := panel.current_frame() if panel != null else null
	_expect(frame != null, "Staff Assignments opens on the Office frame")
	if frame == null:
		_finish()
		return
	var frame_id := frame.get_instance_id()
	var scroll := frame.find_child("FrameScroll", true, false) as ScrollContainer
	scroll.scroll_vertical = 240
	await get_tree().create_timer(0.4).timeout
	var place := scroll.scroll_vertical
	_expect(place > 0, "the screen scrolls (at %d)" % place)
	var items_card := frame.row_named("ItemsCard")
	_expect(items_card != null, "the Items card is on the screen")

	# A task and a person it can go to, by the rules (a refusal means it cannot).
	var uid := ""
	var who := ""
	for entry: Dictionary in GameState.staff_day_pool:
		for member: Dictionary in RunStaffPay.staff_members(GameState):
			if RunStaffDay.staff_assign_refusal(GameState, str(entry["uid"]), str(member["staff_id"])) == "":
				uid = str(entry["uid"])
				who = str(member["staff_id"])
				break
		if uid != "":
			break
	_expect(uid != "", "a task can be given to someone")
	if uid == "":
		_finish()
		return
	var plan_before := var_to_str(GameState.staff_day_plan)
	office.call("_on_task_given_from_popup", uid, who)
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
	_expect(var_to_str(GameState.staff_day_plan) != plan_before, "the task was given")
	_expect(panel.current_frame() != null and panel.current_frame().get_instance_id() == frame_id, "the same screen is still showing: it was not drawn again")
	_expect(not moved, "the scroll place never moved after the assignment")
	_expect(worst_alpha > 0.99, "the screen was never hidden")
	_expect(panel.current_frame() != null and panel.current_frame().row_named("ItemsCard") == items_card, "a card the assignment did not touch is the very same node")

	# A tester's idea (2026-12-04): No Assignment on a task nobody has still leaves the pop-up.
	var free_uid := ""
	for entry: Dictionary in GameState.staff_day_pool:
		if not (GameState.staff_day_plan.values() as Array).any(func(list: Variant) -> bool: return (list as Array).has(str(entry["uid"]))):
			free_uid = str(entry["uid"])
			break
	if free_uid != "":
		var popup := office.get("_task_popup_panel") as Overlay
		office.call("_on_task_tapped", free_uid)
		await get_tree().create_timer(0.5).timeout
		var plan_now := var_to_str(GameState.staff_day_plan)
		var none := popup.find_child("NoAssignmentButton", true, false) as Button
		_expect(none != null and not none.disabled, "No Assignment can be pressed on a task nobody has")
		if none != null:
			await _click(none)
			await get_tree().create_timer(0.3).timeout
			_expect(not popup.visible, "pressing No Assignment on a task nobody has closes the pop-up")
			_expect(var_to_str(GameState.staff_day_plan) == plan_now, "and changes nothing")
	_finish()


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
		print("ASSIGN IN PLACE TEST: PASS")
		get_tree().quit(0)
	else:
		print("ASSIGN IN PLACE TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

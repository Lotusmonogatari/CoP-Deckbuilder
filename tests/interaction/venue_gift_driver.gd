class_name VenueGiftDriver
extends Node
## A milestone reached on a listening activity is told to the player (Cameron, 2026-11-29: milestones work on every kind of activity).
## Sit and Listen and Watch the Performance end on the person's line over the Stage; the gift the use reached used to be given but
## never shown there. The first Sit and Listen reaches the Venue Milestones row for count 1: its sentence must be on the screen.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	DataDB.balance["overheard_every"] = 0
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.CAPITOL
	GameState.calendar = {"week": 1, "phase": "work", "hours": 0}
	GameState.dated_events_done = ["EV47"]
	var gift_text := ""
	for row: Dictionary in DataDB.venue_milestones:
		if str(row.get("activity_id", "")) == "VA05" and int(row.get("count", 0)) == 1:
			gift_text = str(row.get("result_text", ""))
	_expect(not gift_text.is_empty(), "Sit and Listen has a milestone at its first use")
	if gift_text.is_empty():
		_finish()
		return
	OS.set_environment("COP_NO_RANDOM_EVENTS", "1")
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	var office := get_tree().current_scene
	await _click(office.find_child("StepOutButton", true, false))
	var map := office.get_node("VenueMapPanel") as Overlay
	var vb := map.find_child("Venue_VN05", true, false) as Button
	# The Stage is down the map: bring its button into view before pressing it.
	var map_scroll := map.find_child("FrameScroll", true, false) as ScrollContainer
	if map_scroll != null and vb != null:
		map_scroll.ensure_control_visible(vb)
		await get_tree().create_timer(0.3).timeout
	await _click(vb)
	var venue := office.get_node("VenuePanel") as Overlay
	_expect(venue.visible, "the Stage's screen opens")
	var venue_scroll := venue.find_child("FrameScroll", true, false) as ScrollContainer
	var listen := venue.find_child("Activity_VA05", true, false) as Button
	if venue_scroll != null and listen != null:
		venue_scroll.ensure_control_visible(listen)
		await get_tree().create_timer(0.3).timeout
	_expect(listen != null and not listen.disabled, "Sit and Listen can be done")
	await _click(listen)
	await get_tree().create_timer(0.8).timeout
	# The person's card comes first and does not carry the milestone (a tester's note, 2026-11-30); the milestone has a card of its own after it.
	var line_panel := office.find_child("VenueLinePanel", true, false) as Overlay
	_expect(line_panel != null and line_panel.visible, "the person's card is up")
	_expect(not _all_text(line_panel).contains(gift_text.substr(0, 30)), "the person's card does not carry the milestone")
	await _click(line_panel.find_child("Confirm", true, false))
	await get_tree().create_timer(0.8).timeout
	var result_panel := office.find_child("VenueResultPanel", true, false) as Overlay
	_expect(result_panel != null and result_panel.visible, "a milestone card follows")
	_expect(_all_text(result_panel).contains(gift_text.substr(0, 30)), "the milestone's sentence is on its card")
	_expect(_all_text(result_panel).contains(Text.say("venue.tag_milestone")), "tagged as a milestone")
	_finish()


func _all_text(root: Node) -> String:
	var out := ""
	for label in root.find_children("*", "Label", true, false):
		out += (label as Label).text + "\n"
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
	await get_tree().create_timer(0.2).timeout


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)


func _finish() -> void:
	SaveManager.delete_save()
	print("")
	if _failures.is_empty():
		print("VENUE GIFT TEST: PASS")
		get_tree().quit(0)
	else:
		print("VENUE GIFT TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

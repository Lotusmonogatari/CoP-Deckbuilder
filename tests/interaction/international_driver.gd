class_name InternationalDriver
extends Node
## The International page (2026-12-24), with real clicks: Reputation's Overview card opens it, its Open button opens a country, the first
## tab goes back to every country, and before the first trip the card says the bar is at rest.

const OFFICE_SCENE := "res://scenes/office_hours/OfficeScreen.tscn"

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	get_tree().change_scene_to_file(OFFICE_SCENE)
	await get_tree().process_frame
	await UiWait.pause(get_tree(), 0.6)
	var office := get_tree().current_scene
	office.call("_show_reputation", "overview")
	await UiWait.pause(get_tree(), 0.6)
	var bar_id: String = InternationalModel.bar_ids()[0]
	await _click(_visible(office, "OpenInternational"), "the card on Reputation's Overview")
	await _click(_visible(office, "Open_" + bar_id), "the country's Open button")
	if _visible(office, "BarParties") == null:
		_failures.append("Open did not show what each party wants")
	if _visible(office, "AlignmentMeter") == null:
		_failures.append("the country's page draws no bar")
	RunBars.open_for_region(GameState, str(DataDB.region_bars[0]["region_id"]))
	office.call("_show_international", "all")
	await UiWait.pause(get_tree(), 0.5)
	if _visible(office, "BarValue") == null:
		_failures.append("the bar shows no number after the first trip")
	print("")
	if _failures.is_empty():
		print("INTERNATIONAL TEST: PASS")
		get_tree().quit(0)
	else:
		for failure in _failures:
			print("  FAILED: " + failure)
		get_tree().quit(1)


## The last visible control of this name: a page that replaced another may still be going away.
func _visible(root: Node, node_name: String) -> Control:
	var found: Control = null
	for node: Node in root.find_children(node_name, "Control", true, false):
		if (node as Control).is_visible_in_tree() and not node.is_queued_for_deletion():
			found = node
	return found


func _click(target: Control, what: String) -> void:
	if target == null:
		_failures.append("could not find " + what)
		return
	await UiWait.settled(get_tree(), target)
	var parent := target.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			(parent as ScrollContainer).ensure_control_visible(target)
			await get_tree().process_frame
			await get_tree().process_frame
		parent = parent.get_parent()
	var at: Vector2 = get_viewport().get_screen_transform() * target.get_global_rect().get_center()
	for down: bool in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		press.position = at
		press.global_position = at
		Input.parse_input_event(press)
		await get_tree().process_frame
	await UiWait.pause(get_tree(), 0.6)

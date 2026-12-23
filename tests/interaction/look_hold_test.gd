extends Node
## The two-finger hold that changes the look (2026-12-04, Cameron), with real input: two fingers held for the real two seconds take the Office
## round Living Office, Broadcast, Woodblock and back; one finger and three fingers do not change it.
##
##     xvfb-run .tools/godot --path . tests/interaction/look_hold_test.tscn

const OFFICE := "res://scenes/office_hours/OfficeScreen.tscn"

var _failures: PackedStringArray = []


func _ready() -> void:
	if name != "Runner":
		var runner := Node.new()
		runner.name = "Runner"
		runner.set_script(get_script())
		get_tree().root.add_child.call_deferred(runner)
		return
	_run.call_deferred()


func _run() -> void:
	DataDB.balance["overheard_every"] = 0
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.calendar = WeekCalendar.fresh()
	for style: String in UiStyles.ALL:
		var package := UiStyles.package_for(style, DataDB.cosmetic_packages)
		GameState.owned_cosmetic_packages.append(str(package["package_id"]))
	RunPurchases.equip_cosmetic(GameState, CosmeticPieces.UI_STYLE, str(UiStyles.package_for(UiStyles.LIVING_OFFICE, DataDB.cosmetic_packages)["package_id"]))
	UiStyle.forget()
	Layout.apply_ui_style()
	get_tree().change_scene_to_file(OFFICE)
	await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	_expect(UiStyle.current() == UiStyles.LIVING_OFFICE, "the run starts in Living Office")
	# One finger, however long, changes nothing.
	_touch(0, true, Vector2(400, 700))
	await get_tree().create_timer(2.4).timeout
	_touch(0, false, Vector2(400, 700))
	_expect(UiStyle.current() == UiStyles.LIVING_OFFICE, "one finger does not change the look")
	# Three fingers are the problem report's, not this.
	for index in 3:
		_touch(index, true, Vector2(300 + index * 200, 700))
	await get_tree().create_timer(1.2).timeout
	for index in 3:
		_touch(index, false, Vector2(300 + index * 200, 700))
	_expect(UiStyle.current() == UiStyles.LIVING_OFFICE, "three fingers do not change the look")
	# Two fingers, held: Broadcast, Woodblock, and round to Living Office.
	for expected: String in [UiStyles.BROADCAST, UiStyles.WOODBLOCK, UiStyles.LIVING_OFFICE]:
		_touch(0, true, Vector2(300, 700))
		_touch(1, true, Vector2(600, 700))
		await get_tree().create_timer(1.0).timeout
		_expect(_ring().visible, "a ring shows while two fingers are held")
		await get_tree().create_timer(1.3).timeout
		_touch(0, false, Vector2(300, 700))
		_touch(1, false, Vector2(600, 700))
		await get_tree().create_timer(1.0).timeout
		_expect(UiStyle.current() == expected, "two fingers held for two seconds change the look to %s (%s)" % [expected, UiStyle.current()])
		_expect(get_tree().current_scene != null and get_tree().current_scene.has_method("cycle_look"), "the Office is drawn again in it")
	if _failures.is_empty():
		print("LOOK HOLD TEST: PASS")
		get_tree().quit(0)
	else:
		print("LOOK HOLD TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)


func _ring() -> ReportHoldRing:
	return Layout.get_node("LookHoldWatcher").find_child("LookRing", true, false) as ReportHoldRing


func _touch(index: int, pressed: bool, at: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	event.position = at
	Input.parse_input_event(event)


func _expect(condition: bool, label: String) -> void:
	print("  %s  %s" % ["ok" if condition else "X ", label])
	if not condition:
		_failures.append(label)

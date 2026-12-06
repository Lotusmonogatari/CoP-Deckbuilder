class_name SoundSettingsDriver
extends Node
## Real clicks on the Sound card in Administration (2026-12-01, Cameron's audio plan): the five sliders are on the card,
## pressing a slider moves it and sets its bus, dragging it moves it again, and the level is saved. The player's own
## levels are put back at the end.

var _failures: PackedStringArray = []
var _saved := {}


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_saved = Layout.volume_levels.duplicate()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout
	var office := get_tree().current_scene

	await _click(office.find_child("AdministrationButton", true, false))
	for key in VolumeMath.KEYS:
		_expect(office.find_child("VolumeSlider_" + key, true, false) is HSlider, "the %s slider is on the card" % key)
	var slider := office.find_child("VolumeSlider_music", true, false) as HSlider
	if slider == null:
		return _finish()
	var rect := slider.get_global_rect()
	_expect(rect.size.y >= 60.0, "the slider is touch-sized (%s px tall)" % rect.size.y)

	# A press near three quarters of the way along puts the level there.
	await _click_at(Vector2(rect.position.x + rect.size.x * 0.75, rect.get_center().y))
	var level := Layout.volume_level("music")
	_expect(absi(level - 75) <= 10, "pressing three quarters along sets about 75 (it set %d)" % level)
	_expect(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(Audio.MUSIC)), VolumeMath.to_db(level)),
		"the Music bus follows the slider")

	# A drag to the far left puts it at 0, which mutes the bus.
	await _drag(Vector2(rect.position.x + rect.size.x * 0.75, rect.get_center().y), Vector2(-rect.size.x, 0.0))
	_expect(Layout.volume_level("music") <= 3, "dragging to the left end sets about 0 (it set %d)" % Layout.volume_level("music"))
	_expect(AudioServer.is_bus_mute(AudioServer.get_bus_index(Audio.MUSIC)), "a slider at the bottom mutes its bus")
	_finish()


func _click(control: Control) -> void:
	if control == null:
		_failures.append("a control this test needed does not exist")
		return
	await get_tree().process_frame
	await UiWait.settled(get_tree(), control)   # let the target come to rest before pressing it (UiWait, 2026-12-06)
	await _click_at(control.get_global_rect().get_center())


func _click_at(point: Vector2) -> void:
	var where: Vector2 = get_viewport().get_screen_transform() * point
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = where
		event.global_position = where
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().create_timer(0.2).timeout


func _drag(from: Vector2, by: Vector2) -> void:
	var start: Vector2 = get_viewport().get_screen_transform() * from
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = start
	press.global_position = start
	Input.parse_input_event(press)
	await get_tree().process_frame
	var steps := 8
	for i in steps:
		var move := InputEventMouseMotion.new()
		move.button_mask = MOUSE_BUTTON_MASK_LEFT
		move.relative = by / steps
		move.position = start + by * float(i + 1) / steps
		move.global_position = move.position
		Input.parse_input_event(move)
		await get_tree().process_frame
	var lift := press.duplicate() as InputEventMouseButton
	lift.pressed = false
	lift.position = start + by
	lift.global_position = lift.position
	Input.parse_input_event(lift)
	await get_tree().process_frame
	await get_tree().create_timer(0.2).timeout


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)


func _finish() -> void:
	Layout.volume_levels = _saved
	Layout._save_settings()
	Audio.apply_volumes()
	SaveManager.delete_save()
	print("")
	if _failures.is_empty():
		print("SOUND SETTINGS TEST: PASS")
		get_tree().quit(0)
	else:
		print("SOUND SETTINGS TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

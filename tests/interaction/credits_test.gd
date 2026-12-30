extends Node
## Credits and Legal with real taps (2026-12-30): Administration → Credits and Legal → a license opens and closes → Open-source software →
## Back lands on the page, and Back again on Administration. CREDITS_SHOTS=<folder> saves pictures; CREDITS_LOOK and CREDITS_SIZE pick
## another UI style or text size for them.

var _failures: PackedStringArray = []
var _shots := OS.get_environment("CREDITS_SHOTS")


func _ready() -> void:
	_go.call_deferred()


func _go() -> void:
	var tree := get_tree()
	tree.current_scene = null
	get_parent().remove_child(self)
	tree.root.add_child(self)
	if OS.has_environment("CREDITS_SIZE"):
		Layout.text_size_setting = OS.get_environment("CREDITS_SIZE")
		Layout.apply_text_scale()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	if OS.has_environment("CREDITS_LOOK"):
		UiStyle.trying = OS.get_environment("CREDITS_LOOK")
		Layout.apply_ui_style()
	SceneChange.to(tree, StageRouting.OFFICE_SCENE)
	await UiWait.until(tree, func() -> bool: return tree.current_scene != null and tree.current_scene.name == "OfficeScreen")
	var office := tree.current_scene
	await tree.create_timer(0.8).timeout
	await _tap(office.find_child("AdministrationButton", true, false) as Control)
	var menu := office.find_child("AdministrationMenuPanel", true, false) as Overlay
	await _tap(menu.find_child("CreditsButton", true, false) as Control)
	var page := office.find_child("CreditsPanel", true, false) as Overlay
	_expect(page.visible, "the button opens the page")
	await _shot("1_top")
	for node: String in ["ReadOfl", "ReadGfl"]:
		var text := page.find_child(node + "Text", true, false) as Control
		await _tap(page.find_child(node, true, false) as Control)
		_expect(text.visible and text.get_child_count() > 1, node + " shows its license")
		_expect(text.global_position.y < get_viewport().get_visible_rect().size.y * 0.5, node + ": the text comes up into view")
		await _shot("2_" + node)
		await _tap(page.find_child(node, true, false) as Control)
		_expect(not text.visible, node + " hides it again")
	await _shot("3_fonts")
	await _tap(page.find_child("EnginePartsButton", true, false) as Control)
	var parts := office.find_child("CreditsPartsPanel", true, false) as Overlay
	_expect(parts.visible, "the engine's components open")
	await _shot("4_parts")
	var longest := parts.find_child("License_MPL*", true, false) as Control
	await _tap(longest)
	_expect((parts.find_child(str(longest.name) + "Text", true, false) as Control).visible, "a long license opens")
	await _shot("5_license")
	parts.close()
	await tree.create_timer(0.4).timeout
	_expect(page.visible and not parts.visible, "closing the list lands on the page")
	page.close()
	await tree.create_timer(0.4).timeout
	_expect(menu.visible and not page.visible, "closing the page lands on Administration")
	print("CREDITS TEST: " + ("PASS" if _failures.is_empty() else "FAIL"))
	for line: String in _failures:
		print("  X " + line)
	tree.quit(0 if _failures.is_empty() else 1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_failures.append(what)


func _tap(target: Control) -> void:
	if target == null:
		_failures.append("a button is missing")
		return
	var up: Node = target.get_parent()
	while up != null and not up is ScrollContainer:
		up = up.get_parent()
	if up != null:
		(up as ScrollContainer).ensure_control_visible(target)
		await get_tree().create_timer(0.3).timeout
	await UiWait.settled(get_tree(), target)
	for down: bool in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		press.position = target.get_viewport().get_screen_transform() * target.get_global_rect().get_center()
		press.global_position = press.position
		Input.parse_input_event(press)
		await get_tree().process_frame
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout


func _shot(title: String) -> void:
	if _shots.is_empty():
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_shots.path_join(title + ".png"))

class_name VisitorLargeTextDriver
extends Node
## Office Hours at Large text on a phone-shaped window (a tester's report, 2026-11-28): after a choice that carries a promise the note under
## the choices pushed Continue below the bottom of the screen. The visitor screen now gives the picture's room back, so Continue stays
## on screen after every answer. Runs LV11's Office Hours with real answers; the window is 1080 x 2098, the shape of the reporting phone.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	get_window().size = Vector2i(1080, 2098)
	Layout.text_size_setting = TextScale.LARGE
	Layout.apply_text_scale()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	var runner := LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV11")))
	RunLevel.begin_level(GameState, runner)
	get_tree().change_scene_to_file(StageRouting.scene_for(runner.current_stage()))
	await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	var answered := 0
	while get_tree().current_scene.name == "VisitorScreen" and answered < 8:
		var screen := get_tree().current_scene
		var height := get_viewport().get_visible_rect().size.y
		var cont := screen.find_child("ContinueButton", true, false) as Button
		_expect(cont.get_global_rect().end.y <= height + 0.5, "question %d: Continue is on the screen before answering (%d of %d)" % [answered, int(cont.get_global_rect().end.y), int(height)])
		# The choice with the longest text is the one most likely to carry a promise.
		var pick: Button = null
		for choice_name: String in ["ChoiceA", "ChoiceB", "ChoiceC", "ChoiceD"]:
			var button := screen.find_child(choice_name, true, false) as Button
			if button != null and not button.disabled and (pick == null or button.text.length() > pick.text.length()):
				pick = button
		if pick == null:
			break   # the stage is over: nothing left to answer
		pick.pressed.emit()
		await get_tree().create_timer(0.8).timeout
		cont = screen.find_child("ContinueButton", true, false) as Button
		_expect(cont.get_global_rect().end.y <= height + 0.5, "question %d: Continue is on the screen after answering (%d of %d)" % [answered, int(cont.get_global_rect().end.y), int(height)])
		cont.pressed.emit()
		await get_tree().create_timer(0.8).timeout
		answered += 1
	_expect(answered > 0, "the Office Hours stage was answered")
	Layout.text_size_setting = TextScale.NORMAL
	Layout.apply_text_scale()
	_finish()


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)


func _finish() -> void:
	print("")
	if _failures.is_empty():
		print("VISITOR LARGE TEXT TEST: PASS")
		get_tree().quit(0)
	else:
		print("VISITOR LARGE TEXT TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

extends Node
## Real clicks on End turn while energy is left (2026-12-28, Cameron): the button says how much, the first press only asks, playing on or
## pressing again answers it, and the switch in Administration turns the question off. The second press waits for the hold (Balance
## "Commit: Hold Seconds"), and turning to a card takes the question back (2026-12-30, Cameron).

var _failures: PackedStringArray = []


func _ready() -> void:
	OS.unset_environment("COP_NO_END_TURN_CHECK")
	OS.unset_environment("COP_NO_CONTINUE_DELAY")
	Layout.energy_warning_enabled = true
	GameState.start_new_run("PC01")
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV01"))))
	var screen: Node = load("res://scenes/battle/BattleScreen.tscn").instantiate()
	add_child(screen)
	await get_tree().create_timer(0.8).timeout
	var engine: BattleEngine = screen.engine
	var button := screen.get_node("%EndTurnButton") as Button
	var turn := engine.state.turn
	_expect(engine.would_waste_energy(), "the first turn starts with energy to use")
	_expect(button.text == Text.say("battle.end_turn_left", {"count": engine.state.energy}), "the button says how much is left: " + button.text)
	await _click(button)
	_expect(engine.state.turn == turn, "the first press only asks")
	var hold := Levers.num("commit_hold_seconds")
	_expect(hold > 0.0 and button.disabled, "the button waits before it can be pressed again")
	_expect(button.text == Text.say("battle.end_turn_hold", {"count": engine.state.energy}), "and says so: " + button.text)
	await _press_only(button)
	_expect(engine.state.turn == turn, "a second tap at once does nothing")
	await get_tree().create_timer(hold).timeout
	_expect(not button.disabled and button.text == Text.say("battle.end_turn_sure"), "then the button asks: " + button.text)
	# A tap on a card in between takes the question back, so the next press asks again.
	var card := screen.find_child("HandRow", true, false).find_children("*", "Button", true, false)[0] as Button
	await _click(card)
	_expect(button.text == Text.say("battle.end_turn_left", {"count": engine.state.energy}), "picking a card takes the question back: " + button.text)
	await _click(button)
	_expect(engine.state.turn == turn, "and End turn asks again")
	screen._refresh()
	_expect(not button.disabled, "playing on ends the wait")
	_expect(button.text == Text.say("battle.end_turn_left", {"count": engine.state.energy}), "playing on takes the question back")
	await get_tree().create_timer(hold).timeout
	_expect(button.text == Text.say("battle.end_turn_left", {"count": engine.state.energy}), "and an old wait changes nothing: " + button.text)
	await _click(button)
	await get_tree().create_timer(hold).timeout
	await _click(button)
	_expect(engine.state.turn == turn + 1 or engine.state.is_over(), "the second press ends the turn")
	engine.state.energy = 0
	screen._refresh()
	_expect(button.text == Text.say("battle.end_turn"), "with nothing to waste it is plain End turn")
	engine.state.energy = 3
	Layout.energy_warning_enabled = false
	screen._refresh()
	_expect(button.text == Text.say("battle.end_turn"), "switched off, it never asks")
	Layout.energy_warning_enabled = true
	print("")
	print("END TURN CHECK TEST: " + ("PASS" if _failures.is_empty() else "FAIL"))
	for line: String in _failures:
		print("  X " + line)
	get_tree().quit(0 if _failures.is_empty() else 1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_failures.append(what)


func _click(control: Control) -> void:
	await UiWait.settled(get_tree(), control)
	await _press_only(control)


func _press_only(control: Control) -> void:
	# Injected clicks are window coordinates, control rectangles are viewport coordinates (loop_driver.gd says why).
	var where: Vector2 = get_viewport().get_screen_transform() * control.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = where
		event.global_position = where
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout

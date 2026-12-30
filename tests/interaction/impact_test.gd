extends Node
## Real taps while a move plays (BattleImpact, 2026-12-30): a card dragged up strikes before it counts, one tap ends the move without
## pressing what lies under it, and the settings button in Administration's words switches it off.

var _failures: PackedStringArray = []


func _ready() -> void:
	OS.unset_environment("COP_NO_IMPACT")
	Layout.energy_warning_enabled = false
	Layout.impact_setting = BattleImpact.FULL
	GameState.start_new_run("PC01")
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV04"))))
	var screen: Node = load("res://scenes/battle/BattleScreen.tscn").instantiate()
	add_child(screen)
	await get_tree().create_timer(0.8).timeout
	var engine: BattleEngine = screen.engine
	var impact: BattleImpact = screen._impact
	var button := screen.get_node("%EndTurnButton") as Button
	var turn := engine.state.turn
	await _tap(button)
	_expect(impact.playing, "End turn starts the opponent's move")
	_expect(engine.state.turn == turn, "which has not landed yet")
	await _tap(button)
	_expect(not impact.playing, "a tap ends the move")
	_expect(engine.state.turn == turn + 1, "the turn ended once, and the tap did not press End turn again")
	# Watched to its end, the same button, and the time the workbook gives it.
	screen._banner.clear()
	var began := Time.get_ticks_msec()
	await _tap(button)
	while impact.playing and Time.get_ticks_msec() - began < 20000:
		await get_tree().process_frame
	_expect(not impact.playing and engine.state.turn == turn + 2, "a watched move ends by itself")
	_expect(screen._banner.is_showing() or engine.state.is_over(), "and the line follows")
	screen._banner.clear()
	Layout.impact_setting = BattleImpact.OFF
	await _tap(button)
	_expect(not impact.playing and engine.state.turn == turn + 3, "switched off, the turn ends at once")
	Layout.impact_setting = BattleImpact.FULL
	print("")
	print("IMPACT TEST: " + ("PASS" if _failures.is_empty() else "FAIL"))
	for line: String in _failures:
		print("  X " + line)
	get_tree().quit(0 if _failures.is_empty() else 1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_failures.append(what)


func _tap(on: Control) -> void:
	var at := get_viewport().get_final_transform() * on.get_global_rect().get_center()
	for down: bool in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		press.position = at
		press.global_position = at
		Input.parse_input_event(press)
		await get_tree().process_frame
		await get_tree().process_frame

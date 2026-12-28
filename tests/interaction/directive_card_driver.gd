class_name DirectiveCardDriver
extends Node
## Real clicks through the party whip's weekly Directive (2026-11-29): the card comes up when the Office opens, says who asks, the
## target and what meeting or missing it pays; Understood closes it and it does not come back; going home after meeting the target
## says so in the new-week report and a new Directive is waiting. The row is added to the loaded data; the workbook is not changed.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.calendar = {"week": 2, "phase": "work", "hours": 0}
	GameState.office_location = Offices.CAPITOL
	DataDB.party_weekly_targets = [{"party_id": RunVenues._player_party_id(GameState), "booster_id": "BO10", "booster_name": "Agricultural Cooperatives",
		"directive_cue": "Our whips want to see you working well with the {Booster Name} more this week.", "range": "0-100", "target_change": 10,
		"reward": [{"target": "BO01", "delta": 3}], "penalty": [{"target": "BO01", "delta": -4}]}]
	GameState.booster_standing["BO10"] = 40
	GameState.booster_standing["BO01"] = 50
	GameState.weekly_directive = {}
	GameState.decision_log[str(DataDB.get_rule("directive_after_scene", ""))] = {"day": 0, "choice": "A"}   # the vote the whip waits for is long past
	OS.unset_environment("COP_NO_RANDOM_EVENTS")
	OS.unset_environment("COP_NO_DIRECTIVE_CARD")
	await _open_office()
	var office := get_tree().current_scene
	var panel := office.get_node("DirectivePanel") as Overlay
	# The page behind the card keeps its own look (it showed the plain list of buttons, 2026-12-28).
	_expect(not OfficeLayouts.shows_all() or office.find_child(OfficeLayouts.GRID_NAME, true, false) != null, "the Office behind the card is dressed")
	# Step one: the whip's picture and the cue.
	var shown := _texts(panel)
	_expect(panel.visible, "the whip's cue card is up when the Office opens")
	_expect(panel.find_child("WhipPicture", true, false) != null, "it shows the whip's picture")
	_expect(shown.contains("Nobuko Ezaki"), "it says who is speaking")
	_expect(shown.contains("working well with the Agricultural Cooperatives"), "it carries the cue with the organization's name")
	_expect(not shown.contains("Raise your standing"), "the information waits for the next card")
	_expect(RunDirective.weekly_directive_unseen(GameState) and RunDirective.weekly_directive_cue_unseen(GameState), "the cue has not been read yet")
	await _click(_button_with(panel, "Continue"))
	await get_tree().create_timer(0.6).timeout
	# Step two: the information card.
	shown = _texts(panel)
	_expect(panel.visible, "a second card follows the cue")
	_expect(panel.find_child("WhipPicture", true, false) == null, "it is the information card, not the picture again")
	_expect(shown.contains(Text.say("directive.title")), "it has its title")
	_expect(shown.contains(Text.say("directive.target_up", {"booster": str(DataDB.get_booster("BO10").get("name_en", "")), "count": 10})), "it states the target before the player acts")
	_expect(shown.contains("Party Headquarters +3") and shown.contains("Party Headquarters -4"), "it says what meeting it pays and missing it costs")
	_expect(not RunDirective.weekly_directive_cue_unseen(GameState) and RunDirective.weekly_directive_unseen(GameState), "the cue is read, the information is not")
	await _click(_button_with(panel, "Understood"))
	await get_tree().create_timer(0.6).timeout
	_expect(not panel.visible, "Understood closes it")
	_expect(not RunDirective.weekly_directive_unseen(GameState), "and it is not shown again")

	GameState.booster_standing["BO10"] = 52   # the week's work: +12
	office._go_home()
	await get_tree().create_timer(0.6).timeout
	var report := _texts(office.get_node("NewWeekPanel"))
	_expect(report.contains("Directive was met"), "going home says the target was met")
	_expect(RunDirective.weekly_directive_active(GameState) and RunDirective.weekly_directive_cue_unseen(GameState), "and the new week has a Directive waiting, from its cue")
	# Tester report 2026-11-30: the whip's card came up over "Choose your champion". With the New Game screen owed, no card is shown.
	GameState.weekly_directive = {"week": 9, "booster_id": "BO10", "target": 10, "moved": 0, "reward": [], "penalty": [], "none": false}
	GameState.awaiting_new_game = true
	await _open_office()
	var champion_office := get_tree().current_scene
	_expect(not (champion_office.get_node("DirectivePanel") as Overlay).visible, "no Directive card over the New Game screen")
	_expect((champion_office.get_node("NewGamePanel") as Overlay).visible, "the New Game screen is the one that is up")
	GameState.awaiting_new_game = false
	OS.set_environment("COP_NO_RANDOM_EVENTS", "1")
	OS.set_environment("COP_NO_DIRECTIVE_CARD", "1")
	_finish()


func _button_with(node: Node, text: String) -> Variant:
	for button in node.find_children("*", "Button", true, false):
		if (button as Button).text == text and (button as Button).is_visible_in_tree():
			return button
	return null


func _texts(node: Node) -> String:
	var out := ""
	for child in node.find_children("*", "Label", true, false):
		out += (child as Label).text + "\n"
	return out


func _open_office() -> void:
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout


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
		print("DIRECTIVE CARD TEST: PASS")
		get_tree().quit(0)
	else:
		print("DIRECTIVE CARD TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

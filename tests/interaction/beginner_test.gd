extends Node
## The beginner start with real taps (2026-12-30): the switch on New Game, the story, the guided first arena, the small card about
## gaffes, and the Office whose buttons arrive one at a time.
##
## BEGINNER_SHOTS=<folder> saves a picture of each screen; BEGINNER_WHO, BEGINNER_LOOK, and BEGINNER_SIZE pick another protagonist, UI
## style, or text size for them.

var _failures: PackedStringArray = []
var _shots := OS.get_environment("BEGINNER_SHOTS")


func _ready() -> void:
	_go.call_deferred()


func _go() -> void:
	# The test outlives the screens it walks through.
	var root := get_tree().root
	get_tree().current_scene = null
	get_parent().remove_child(self)
	root.add_child(self)
	Layout.energy_warning_enabled = false
	if OS.has_environment("BEGINNER_SIZE"):
		Layout.text_size_setting = OS.get_environment("BEGINNER_SIZE")
		Layout.apply_text_scale()
	if OS.has_environment("BEGINNER_LOOK"):
		UiStyle.trying = OS.get_environment("BEGINNER_LOOK")
		Layout.apply_ui_style()
	GameState.awaiting_new_game = true
	SceneChange.to(get_tree(), StageRouting.OFFICE_SCENE)
	await _until_scene("OfficeScreen")
	await _new_game()
	await _story()
	await _lesson()
	await _office()
	await _skipping()
	print("")
	print("BEGINNER TEST: " + ("PASS" if _failures.is_empty() else "FAIL"))
	for line: String in _failures:
		print("  X " + line)
	get_tree().quit(0 if _failures.is_empty() else 1)


func _new_game() -> void:
	var who := OS.get_environment("BEGINNER_WHO") if OS.has_environment("BEGINNER_WHO") else "PC01"
	await _tap("Pick_" + who)
	await UiWait.pause(get_tree(), 0.3)
	_expect(_find("BeginnerStrip_off") != null and (_find("BeginnerStrip_off") as Button).button_pressed, "a test run starts plain until the switch is tapped")
	await _tap("BeginnerStrip_on")
	await UiWait.pause(get_tree(), 0.3)
	_expect((_find("BeginnerStrip_on") as Button).button_pressed, "the switch is on")
	await _shot("0_new_game")
	await _tap("PlayAsButton")
	await _until_scene("StoryScreen")


func _story() -> void:
	for page in StoryScreen.pages().size():
		await _shot("1_story_%d" % (page + 1))
		if page == 1:
			_expect(_sees(str(DataDB.player["blurb"])), "the second page is the protagonist's own blurb")
		await _tap("ContinueStory")
		await UiWait.pause(get_tree(), 0.2)
	await _until_scene("BattleScreen")
	_expect(RunLevel.is_in_level(GameState) and str(GameState.level_runner.level.get("level_id", "")) == str(DataDB.get_rule("first_gauntlet")), "the story leads into the first gauntlet")


func _lesson() -> void:
	var screen := get_tree().current_scene
	var lesson: BattleLesson = screen._lesson
	var engine: BattleEngine = screen.engine
	_expect(lesson != null and lesson.is_teaching(), "the lesson is on")
	_expect(lesson._steps.size() >= 4, "it has its steps")   # a rare deck cannot pay for the Opponent card too, and leaves that step out
	for step: String in lesson._steps.duplicate():
		await UiWait.until(get_tree(), func() -> bool:
			screen._banner.skip()
			return lesson.visible and lesson.current() == step)
		await UiWait.pause(get_tree(), 0.2)
		_expect(lesson.visible and lesson.current() == step, "the lesson reaches the step '%s'" % step)
		await _shot("2_lesson_" + step)
		var turn := engine.state.turn
		if step == BattleLesson.BAR:
			# Everything outside the light is covered: End turn does nothing.
			await _tap_at((screen.get_node("%EndTurnButton") as Control).get_global_rect().get_center())
			_expect(engine.state.turn == turn, "the rest of the screen waits during a step")
		if step == BattleLesson.GAIN or step == BattleLesson.HIT:
			var played := engine.state.cards_played_this_turn
			await _tap_at(lesson._light_on(step).get_center())
			await UiWait.pause(get_tree(), 0.2)
			_expect((screen._card_zoom as Control).visible and not lesson.visible, "a tap in the light opens the card, and the lesson steps aside")
			await _tap_control(screen.get_node("%ZoomPlay") as Control)
			await UiWait.until(get_tree(), func() -> bool: return engine.state.cards_played_this_turn > played)
			_expect(engine.state.cards_played_this_turn == played + 1, "the card is played")
		else:
			await _tap("ContinueLesson")
	_expect(not lesson.is_teaching() and not RunBeginner.lesson_due(GameState), "the lesson is over")
	# The first card that adds a gaffe is explained once.
	EventBus.card_played.emit("", {"applied": {"gaffe": 1}})
	await UiWait.until(get_tree(), func() -> bool:
		screen._banner.skip()
		return lesson.visible)
	_expect(lesson.current() == RunBeginner.GAFFE, "a small card explains the first gaffe")
	await _shot("3_note_gaffe")
	await _tap("ContinueLesson")
	EventBus.card_played.emit("", {"applied": {"gaffe": 1}})
	_expect(lesson.current().is_empty(), "and only the first")
	# On to the press conference, which has nobody on the other side.
	RunLevel.finish_stage(GameState, "win", 60, [], false, 0, [], [], [], {}, "threshold", [], false)
	SceneChange.to(get_tree(), StageRouting.scene_for(GameState.level_runner.current_stage()))
	await UiWait.pause(get_tree(), 0.3)
	await _until_scene("BattleScreen")
	screen = get_tree().current_scene
	await UiWait.until(get_tree(), func() -> bool:
		screen._banner.skip()
		return screen._lesson != null and screen._lesson.visible)
	_expect(screen._lesson.current() == RunBeginner.PRESS, "the first press conference has its own small card")
	await _shot("3_note_press")
	await _tap("ContinueLesson")


func _office() -> void:
	RunLevel.end_level(GameState)
	GameState.levels_completed_count = 0
	GameState.meta["Funds"] = 0
	await _open_office()
	_expect(_shown() == [], "the first day has none of the buttons that arrive: %s" % str(_shown()))
	_expect((_find("AdministrationButton") as Control).is_visible_in_tree() and (_find("StartButton") as Control).is_visible_in_tree(), "but it can choose a gauntlet and open Administration")
	await _shot("4_office_day_1")
	GameState.levels_completed_count = 1
	await _open_office()
	await UiWait.until(get_tree(), func() -> bool: return (_find("ArrivalPanel") as Overlay).visible)
	_expect(_shown() == [BeginnerOffice.RESULTS], "Reputation arrives after a gauntlet: %s" % str(_shown()))
	_expect(_sees(Text.say("beginner.new_results")), "and a card tells of it")
	await _shot("4_office_reputation")
	await _tap_control((_find("ArrivalPanel") as Overlay)._confirm)
	await UiWait.pause(get_tree(), 0.3)
	_expect((_find("ReputationMenuPanel") as Overlay).visible, "Open it opens it")
	GameState.levels_completed_count = 3
	await _open_office()
	await UiWait.until(get_tree(), func() -> bool: return (_find("ArrivalPanel") as Overlay).visible)
	await _shot("4_office_two_at_once")
	await _tap_control((_find("ArrivalPanel") as Overlay)._confirm)
	GameState.calendar["week"] = 1
	await _open_office()
	await UiWait.until(get_tree(), func() -> bool: return (_find("ArrivalPanel") as Overlay).visible)
	_expect(_shown().size() >= BeginnerOffice.ALL.size() - 1, "the second week has the whole office: %s" % str(_shown()))
	await _shot("4_office_second_week")
	await _tap_control((_find("ArrivalPanel") as Overlay)._confirm)
	await UiWait.pause(get_tree(), 0.3)
	await _shot("4_office_whole")
	await _open_office()
	await UiWait.pause(get_tree(), 0.5)
	_expect(not (_find("ArrivalPanel") as Overlay).visible, "nothing is told twice")


## A second beginner who skips: the story leads to the same place, a closed app comes back to it, and the lesson lets go at once.
func _skipping() -> void:
	GameState.start_new_run("PC01")
	RunBeginner.begin(GameState)
	SceneChange.to(get_tree(), StageRouting.OFFICE_SCENE)
	await _until_scene("StoryScreen")
	await _tap("SkipStory")
	await _until_scene("BattleScreen")
	var screen := get_tree().current_scene
	await UiWait.until(get_tree(), func() -> bool:
		screen._banner.skip()
		return screen._lesson.visible)
	await _tap("SkipLesson")
	_expect(not screen._lesson.visible and not RunBeginner.lesson_due(GameState), "skipping ends the lesson")
	var turn: int = screen.engine.state.turn
	await _tap_control(screen.get_node("%EndTurnButton") as Control)
	await UiWait.until(get_tree(), func() -> bool: return screen.engine.state.turn > turn)
	_expect(screen.engine.state.turn == turn + 1, "and the arena goes on as any other")
	_expect((screen._lesson as BattleLesson).current().is_empty(), "with nothing left to teach")


## The buttons that arrive and can be seen now, in BeginnerOffice's order.
func _shown() -> Array:
	var names := {BeginnerOffice.RESULTS: "ReputationButton", BeginnerOffice.EVENTS: "EventsButton", BeginnerOffice.PROMISES: "PromisesButton",
		BeginnerOffice.STAFF: "ManagementButton", BeginnerOffice.MARKET: "InventoryButton", BeginnerOffice.STEP_OUT: "StepOutButton", BeginnerOffice.PAPERWORK: "PaperworkButton"}
	return BeginnerOffice.ALL.filter(func(key: String) -> bool: return (_find(names[key]) as Control).is_visible_in_tree())


func _open_office() -> void:
	SceneChange.to(get_tree(), StageRouting.OFFICE_SCENE)
	await UiWait.pause(get_tree(), 0.4)
	await _until_scene("OfficeScreen")


# --- Helpers -----------------------------------------------------------------------------------------------------------------------

func _until_scene(scene_name: String) -> void:
	var there := await UiWait.until(get_tree(), func() -> bool:
		return get_tree().current_scene != null and str(get_tree().current_scene.name) == scene_name and get_tree().current_scene.is_node_ready(), 15.0)
	_expect(there, "%s opens" % scene_name)
	await UiWait.pause(get_tree(), 0.4)


func _find(node_name: String) -> Node:
	return get_tree().current_scene.find_child(node_name, true, false)


func _sees(words: String) -> bool:
	for label: Node in get_tree().current_scene.find_children("*", "Label", true, false):
		if (label as Label).text == words and (label as Label).is_visible_in_tree():
			return true
	return false


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_failures.append(what)


func _shot(shot_name: String) -> void:
	if _shots.is_empty():
		return
	await UiWait.pause(get_tree(), 0.5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_shots, shot_name])


func _tap(node_name: String) -> void:
	var node := _find(node_name) as Control
	if node == null:
		_failures.append("no '%s' to tap" % node_name)
		return
	await _tap_control(node)


func _tap_control(node: Control) -> void:
	await UiWait.settled(get_tree(), node)
	await _tap_at(node.get_global_rect().get_center())


func _tap_at(where: Vector2) -> void:
	var at := get_viewport().get_final_transform() * where
	for down: bool in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		press.position = at
		press.global_position = at
		Input.parse_input_event(press)
		await get_tree().process_frame
		await get_tree().process_frame

class_name BattleLongTitleDriver
extends Node
## The battle at Large text on a 1080 x 1920 screen with the longest opponent title the game could meet (2026-11-29): every opponent is
## given a very long title in the loaded data (nothing is saved), and End Turn must still be on the screen. It used to fail whenever a
## long name and title ("Kenta Aoshima, Chief Political Correspondent") was drawn, because the line took three lines instead of two:
## the flaky aspect_matrix_test.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	Layout.text_size_setting = TextScale.LARGE
	Layout.apply_text_scale()
	for opponent: Dictionary in DataDB.opponents:
		opponent["title"] = "Chief Political Correspondent of the National Media Group and Spokesperson for the Press Gallery"
	for attempt in 3:
		GameState.start_new_run("PC01")
		RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV08"))))
		var viewport := SubViewport.new()
		viewport.size = Vector2i(1080, 1920)
		viewport.disable_3d = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(viewport)
		var scene: Control = (load("res://scenes/battle/BattleScreen.tscn") as PackedScene).instantiate()
		viewport.add_child(scene)
		await get_tree().create_timer(0.7).timeout
		var end_turn := scene.find_child("EndTurnButton", true, false) as Control
		_expect(end_turn != null and end_turn.get_global_rect().end.y <= 1920.5,
			"attempt %d: End Turn is on the screen (ends at %d of 1920)" % [attempt, int(end_turn.get_global_rect().end.y) if end_turn != null else -1])
		viewport.queue_free()
		await get_tree().process_frame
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
		print("BATTLE LONG TITLE TEST: PASS")
		get_tree().quit(0)
	else:
		print("BATTLE LONG TITLE TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)

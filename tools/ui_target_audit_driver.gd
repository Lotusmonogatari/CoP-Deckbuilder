extends Node
## The walking half of ui_target_audit.gd (see there).

const OFFICE := "res://scenes/office_hours/OfficeScreen.tscn"
const OFFICE_PANELS := ["_show_levels", "_show_marketplace", "_show_staff", "_show_backing", "_show_deck",
	"_show_record", "_show_administration_menu", "_show_reputation_menu", "_show_organisations",
	"_show_parties", "_show_events_list", "_show_rhetoric_training"]

var _rows: Array = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.start_new_run("PC02")
	GameState.xp = 2000
	GameState.meta["Funds"] = 400000
	RunInventory.add_item(GameState, "SH21")
	# The Office itself, then each panel on a fresh Office.
	await _go(OFFICE)
	_measure("Office")
	for panel: String in OFFICE_PANELS:
		await _go(OFFICE)
		var office := get_tree().current_scene
		if office.has_method(panel):
			office.call(panel)
			await get_tree().create_timer(0.5).timeout
			_measure("Office > " + panel.trim_prefix("_show_"))
	# The level briefing (P12, 2026-11-19): Back, Go in and the Levels link.
	await _go(OFFICE)
	var briefed := get_tree().current_scene
	briefed.set("_chosen_level", DataDB.get_level("LV11"))
	briefed.call("_show_briefing")
	await get_tree().create_timer(0.5).timeout
	_measure("Office > level briefing")
	# The Capitol venues (P16, 2026-11-23): the place map, a venue, a line pop-up and the Tips you hold pop-up.
	await _go(OFFICE)
	var venues_office := get_tree().current_scene
	GameState.held_tips = [{"kind": "stage_suit", "target": "ST16", "suit": "Data Driven", "where": "cafeteria", "day": RunVenues.venue_today(GameState)}]
	venues_office._venues.show_map()
	await get_tree().create_timer(0.5).timeout
	_measure("Office > place map")
	venues_office._venues.show_venue("VN01")
	await get_tree().create_timer(0.5).timeout
	_measure("Office > venue")
	venues_office._venues.show_venue("VN06")
	await get_tree().create_timer(0.5).timeout
	_measure("Office > station concourse")
	venues_office._venues._open_station_mode(Travel.fast_mode(DataDB.balance, GameState.protagonist_id))
	await get_tree().create_timer(0.5).timeout
	_measure("Office > station areas open")
	venues_office._venues._show_tracks("VN06")
	await get_tree().create_timer(0.5).timeout
	_measure("Office > station tracks")
	venues_office._venues.show_venue("VN02")
	await get_tree().create_timer(0.5).timeout
	_measure("Office > Library activities")
	RunVenues.venue_visit(GameState, "VN01")
	venues_office._venues._current_venue = "VN01"
	venues_office._venues._hear("VN01")
	await get_tree().create_timer(0.5).timeout
	_measure("Office > venue line")
	venues_office._venues.show_tips()
	await get_tree().create_timer(0.5).timeout
	_measure("Office > tips you hold")
	await _go(OFFICE)
	get_tree().current_scene.call("_show_travel")
	await get_tree().create_timer(0.5).timeout
	_measure("Office > trip popup")
	await _go(OFFICE)
	get_tree().current_scene.call("_open_draft", true)
	await get_tree().create_timer(0.5).timeout
	_measure("Office > draft a bill")
	# Battle (and its Details panel), a dilemma room, the Level Intro and its stance row.
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV01"))))
	await _go(StageRouting.BATTLE_SCENE)
	await get_tree().create_timer(0.8).timeout
	_measure("Battle")
	var battle := get_tree().current_scene
	if battle.get("_details_button") != null:
		(battle.get("_details_button") as Button).pressed.emit()
		await get_tree().create_timer(0.4).timeout
		_measure("Battle > details")
	GameState.level_runner.finish_stage(LevelRunner.WON)
	await _go(StageRouting.VISITOR_SCENE)
	_measure("Office Hours (a dilemma)")
	RunLevel.end_level(GameState)
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV66"))))
	await _go(StageRouting.LEVEL_INTRO_SCENE)
	_measure("Level Intro (first line)")
	var screen := get_tree().current_scene
	for _i in 12:
		if screen.get("_lean_shown"):
			break
		screen.get_node("CueBanner").call("clear")
		screen.set("_lines_accounted_for", screen.get("_total_lines"))
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	_measure("Level Intro (stance)")
	RunLevel.end_level(GameState)
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV66"))))
	while str(GameState.level_runner.current_stage().get("mode", "")) != "Vote":
		RunLevel.finish_stage(GameState, LevelRunner.WON)
	await _go(StageRouting.FLOOR_VOTE_SCENE)
	await get_tree().create_timer(0.8).timeout
	_measure("Floor Vote")
	var vote := get_tree().current_scene
	vote.call("_on_vote", "Yes")
	await get_tree().create_timer(0.8).timeout
	_measure("Floor Vote result")
	RunLevel.end_level(GameState)
	var out := OS.get_environment("AUDIT_OUT")
	if out.is_empty():
		out = "res://design/review/mc2t_targets.json"
	var file := FileAccess.open(out, FileAccess.WRITE)
	file.store_string(JSON.stringify(_rows, "  "))
	file.close()
	print("TARGET AUDIT: wrote %d targets to %s" % [_rows.size(), out])
	get_tree().quit(0)


func _go(path: String) -> void:
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout


## Every visible tappable control under the current scene, with its size.
func _measure(screen_name: String) -> void:
	# SHOT_DIR=/some/dir also saves a picture of each screen as it is measured.
	var shot_dir := OS.get_environment("SHOT_DIR")
	if shot_dir != "":
		var image := get_viewport().get_texture().get_image()
		image.save_png(shot_dir.path_join(screen_name.replace(" ", "_").replace(">", "").replace("(", "").replace(")", "") + ".png"))
	if get_tree().current_scene != null:
		_walk(get_tree().current_scene, screen_name)


func _walk(node: Node, screen_name: String) -> void:
	if node is Control:
		var control := node as Control
		var tappable := control is BaseButton or control is Range or str(control.get_script().get_global_name() if control.get_script() != null else "") in ["CardView"]
		if tappable and control.is_visible_in_tree() and control.size.x > 4.0 and control.size.y > 4.0 \
				and control.mouse_filter != Control.MOUSE_FILTER_IGNORE and control.modulate.a > 0.1:
			var text := ""
			if control is Button:
				text = (control as Button).text.substr(0, 40)
			var rect := control.get_global_rect()
			_rows.append({"screen": screen_name, "class": control.get_class(),
				"script": str(control.get_script().get_global_name() if control.get_script() != null else ""),
				"name": str(control.name), "text": text, "w": rect.size.x, "h": rect.size.y,
				"disabled": (control as BaseButton).disabled if control is BaseButton else false,
				"x": rect.position.x, "y": rect.position.y})
	for child in node.get_children():
		_walk(child, screen_name)

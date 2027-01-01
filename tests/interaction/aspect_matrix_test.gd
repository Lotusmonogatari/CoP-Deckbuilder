extends Node
## Plan step 2 of design/DYNAMIC_SCREEN_PLAN.md: every screen shape, drawn at
## several phone and tablet shapes, must keep all of its content inside the
## screen sideways. Each screen is instantiated inside a SubViewport of the
## given size (no stretching, so the layout sees the real shape).
##
##     xvfb-run .tools/godot --path . tests/interaction/aspect_matrix_test.tscn
##
## With ASPECT_SHOTS=dir set, also saves a PNG of each screen at each size.

const SIZES := [Vector2i(1080, 1920), Vector2i(1080, 2160), Vector2i(1080, 2340),
	Vector2i(1080, 2520), Vector2i(1600, 2000)]
const SCREENS := {
	"Intro": "res://scenes/menus/IntroScreen.tscn",
	"Office": "res://scenes/office_hours/OfficeScreen.tscn",
	"Battle": "res://scenes/battle/BattleScreen.tscn",
	"FloorVote": "res://scenes/office_hours/FloorVoteScreen.tscn",
	"Visitor": "res://scenes/office_hours/VisitorScreen.tscn",
	"LevelIntro": "res://scenes/office_hours/LevelIntroScreen.tscn",
}
## Nodes that scroll sideways on purpose (the hand of cards).
const SIDEWAYS_OK := ["HandScroll", "Hand", "Ticker"]

## Controls that must never be pushed off the bottom of a short screen.
const MUST_FIT := ["EndTurnButton", "ContinueButton", "StartButton"]

var _failures: PackedStringArray = []
## The city whose look the arena is checked in ("" = at home).
var _abroad := ""


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var shots := OS.get_environment("ASPECT_SHOTS")
	for screen_name: String in SCREENS:
		for size: Vector2i in SIZES:
			await _check(screen_name, SCREENS[screen_name], size, shots)
	# Large text must fit too: the two most demanding shapes.
	Layout.text_size_setting = TextScale.LARGE
	Layout.apply_text_scale()
	for screen_name: String in SCREENS:
		for size: Vector2i in [Vector2i(1080, 1920), Vector2i(1080, 2340)]:
			await _check(screen_name + "(large text)", SCREENS[screen_name], size, shots)
	# An arena in every city's look (2027-01-01: at Large text Tokyo's End Turn made it wider than the screen), also in a meeting that can be
	# finished early, when the row holds four buttons.
	for region: Dictionary in RunTrips.active_regions():
		_abroad = str(region["zone"])
		for text_size: String in [TextScale.LARGE, TextScale.NORMAL]:
			Layout.text_size_setting = text_size
			Layout.apply_text_scale()
			for with_finish: bool in [false, true]:
				await _check("Battle" + ("(large text)" if text_size == TextScale.LARGE else ""), SCREENS["Battle"], Vector2i(1080, 1920), shots, with_finish)
	_abroad = ""
	GameState.start_new_run("PC01")
	_wear_look()
	Layout.text_size_setting = TextScale.NORMAL
	Layout.apply_text_scale()
	print("")
	if _failures.is_empty():
		print("ASPECT MATRIX TEST: PASS (%d screens x %d sizes)" % [SCREENS.size(), SIZES.size()])
		get_tree().quit(0)
	else:
		print("ASPECT MATRIX TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)


func _wear_look() -> void:
	UiStyle.forget()
	Layout.apply_ui_style()


func _prepare(screen_name: String) -> void:
	GameState.start_new_run("PC01")
	if not _abroad.is_empty():
		GameState.office_location = _abroad
		_wear_look()
	match screen_name.trim_suffix("(large text)"):
		"Battle":
			RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV08"))))
		"FloorVote":
			var runner := LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV31")))
			RunLevel.begin_level(GameState, runner)
			runner.index = runner.stages.size() - 1
		"Visitor":
			var runner := LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV02")))
			RunLevel.begin_level(GameState, runner)
			for i in runner.stages.size():
				runner.index = i
				if str(runner.current_stage().get("mode", "")) == "Non-combat":
					return
		"LevelIntro":
			RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV31"))))


func _check(screen_name: String, path: String, size: Vector2i, shots: String, with_finish: bool = false) -> void:
	_prepare(screen_name)
	var viewport := SubViewport.new()
	viewport.size = size
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var scene: Control = (load(path) as PackedScene).instantiate()
	viewport.add_child(scene)
	if not _abroad.is_empty():   # the longest words End Turn ever has
		(scene.find_child("EndTurnButton", true, false) as Button).text = Text.say("battle.end_turn_hold", {"count": 3})
	if with_finish:
		await get_tree().process_frame   # a meeting is won long after the arena has its size
		await get_tree().process_frame
		(scene.find_child("FinishMeetingButton", true, false) as Button).show()
	await get_tree().create_timer(0.6).timeout

	if not _abroad.is_empty():
		screen_name = "%s%s %s" % [_abroad.replace(" ", "_"), "_with_finish" if with_finish else "", screen_name]
	var label := "%s at %dx%d" % [screen_name, size.x, size.y]
	var limit := float(size.x) + 1.0
	for control: Control in scene.find_children("*", "Control", true, false):
		if not control.is_visible_in_tree() or _scrolls_sideways(control, scene) \
				or _clipped(control, scene):
			continue
		var rect := control.get_global_rect()
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		if rect.position.x < -1.0 or rect.end.x > limit:
			_failures.append("%s: %s runs off the sides (x %d to %d)" % [
				label, scene.get_path_to(control), int(rect.position.x), int(rect.end.x)])
	for scroll: ScrollContainer in scene.find_children("*", "ScrollContainer", true, false):
		if scroll.is_visible_in_tree() and scroll.name not in SIDEWAYS_OK \
				and scroll.get_h_scroll_bar().visible and scroll.get_h_scroll_bar().max_value > scroll.get_h_scroll_bar().page + 1.0:
			_failures.append("%s: %s scrolls sideways" % [label, scene.get_path_to(scroll)])
	# The thing a player must always be able to reach stays on screen.
	for must_fit: String in MUST_FIT:
		var key := scene.find_child(must_fit, true, false) as Control
		if key != null and key.is_visible_in_tree() and key.get_global_rect().end.y > float(size.y) + 1.0:
			_failures.append("%s: %s is cut off the bottom (ends at %d)" % [
				label, must_fit, int(key.get_global_rect().end.y)])
	if not shots.is_empty():
		DirAccess.make_dir_recursive_absolute(shots)
		viewport.get_texture().get_image().save_png("%s/%s_%dx%d.png" % [shots, screen_name, size.x, size.y])
	print("  %s checked" % label)
	viewport.queue_free()
	await get_tree().process_frame


## True for a control that sits inside a scroll container meant to scroll sideways.
## Inside a box that clips its contents (a background picture that can be
## dragged, 2026-10-30): whatever hangs past that box is never drawn, and the
## box itself is checked on its own.
func _clipped(control: Control, root: Node) -> bool:
	var node: Node = control.get_parent()
	while node != null and node != root:
		if node is Control and (node as Control).clip_contents:
			return true
		node = node.get_parent()
	return false


func _scrolls_sideways(control: Control, root: Node) -> bool:
	var node: Node = control
	while node != null and node != root:
		if node.name in SIDEWAYS_OK:
			return true
		node = node.get_parent()
	return false

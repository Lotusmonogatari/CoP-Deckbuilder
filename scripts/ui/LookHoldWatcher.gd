class_name LookHoldWatcher
extends Node
## Two fingers held on the screen for two seconds change the look (2026-12-04, Cameron): the next one the player owns, in the order Living
## Office, Broadcast, Woodblock and back round (UiStyles.next_style). A ring fills while the fingers are down, as it does for the problem
## report's three-finger hold; the count is exact, so a three-finger hold stays the report's. The change happens in the Office (the
## current scene's `cycle_look`); anywhere else the player is told where to do it. Fingers and seconds are Balance rows.

var _hold: HoldGesture
var _points: Dictionary = {}
var _ring: ReportHoldRing


func _init() -> void:
	name = "LookHoldWatcher"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hold = HoldGesture.new(Levers.whole("look_hold_fingers"), Levers.num("look_hold_seconds"), true)
	var layer := CanvasLayer.new()
	layer.name = "LookHoldLayer"
	layer.layer = 139
	add_child(layer)
	_ring = ReportHoldRing.new()
	_ring.name = "LookRing"
	layer.add_child(_ring)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_hold.press(touch.index)
			_points[touch.index] = touch.position
		else:
			_hold.release(touch.index)
			_points.erase(touch.index)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if _points.has(drag.index):
			_points[drag.index] = drag.position


func _process(delta: float) -> void:
	if Reporter.is_open():
		_hold.reset()
		_points.clear()
		_ring.hide_ring()
		return
	var fired := _hold.tick(delta)
	var progress := _hold.progress()
	if progress > 0.0 and progress < 1.0 and not _points.is_empty():
		_ring.show_progress(progress, _centre(), Text.say("look.holding"))
	else:
		_ring.hide_ring()
	if fired:
		_change()


func _centre() -> Vector2:
	var total := Vector2.ZERO
	for point: Vector2 in _points.values():
		total += point
	return total / float(_points.size())


## Asks the screen in front to change the look; a screen that cannot says where it can be done.
func _change() -> void:
	var scene := get_tree().current_scene
	var words := Text.say("look.office_only")
	if scene != null and scene.has_method("cycle_look"):
		words = str(scene.call("cycle_look"))
	Layout.flash(words)

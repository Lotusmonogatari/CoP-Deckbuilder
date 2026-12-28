class_name TravelStrip
extends Control
## The strip along the bottom of the Office that takes a trip (two offices, slice 2, 2026-11-20): a train on a track.
## It carries no words (2026-12-28, Cameron): the card around it says where, how long, and by what, or why not. Drag the
## train along the track past the Balance row's share (about 60%) and let go to travel; short of that it springs
## back. A tap opens the same confirm instead, so the drag is the fast path and not the only one.
##
## The train is drawn here, in code, and is the main icon for now (Cameron, 2026-11-20: he likes it, so no TRAIN_STRIP
## picture is needed). `text` is the trip in words, or why it cannot be taken; it is not drawn.
## The station's private car and plane use the same slider with their own vehicle (2026-12-04, Cameron): set `vehicle`.

signal tapped
signal committed

const HEIGHT := 120.0
const TRAIN_W := 220.0
const TRAIN_H := 84.0
const NOSE := 28.0
const CAR_W := 170.0
const PLANE_W := 190.0
const PLANE_NOSE := 34.0
const MARGIN := 18.0
const TAP_SLOP := 14.0
const SPRING_TIME := 0.25
## The hop that shows the strip can be pulled (2026-12-28, Cameron): from the box's edge to the right edge of the train's first window.
const HOP := MARGIN + 18.0 + 48.0
const HOP_OUT := 0.3
const HOP_BACK := 0.6

var text: String = ""
## A greyed strip ignores drags and taps.
var disabled: bool = false:
	set(value):
		disabled = value
		modulate.a = 0.6 if value else 1.0
## What is pulled along the track: Travel.PASS or Travel.TICKET draw the train, Travel.CAR a car, Travel.PLANE a plane.
var vehicle: String = Travel.PASS:
	set(value):
		vehicle = value
		queue_redraw()
## +1: the train sits at the left and is pulled to the right (Capitol to District); -1 the reverse.
var direction: int = 1:
	set(value):
		direction = 1 if value >= 0 else -1
		queue_redraw()

var _progress := 0.0
var _pressing := false
var _dragging := false
var _press_x := 0.0
var _spring: Tween
var _idle := 0.0   # seconds on screen since the last touch or hop


func _ready() -> void:
	custom_minimum_size = Vector2(0, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP


## Left alone for the Balance row's seconds, the vehicle hops the way it travels and bounces back; again after each such wait.
func _process(delta: float) -> void:
	if disabled or _pressing or not is_visible_in_tree():
		_idle = 0.0
		return
	_idle += delta
	var wait := Levers.num("travel_swipe_hint_seconds")
	if wait > 0.0 and _idle >= wait:
		_idle = 0.0
		hop()


func hop() -> void:
	if track_length() <= 0.0:
		return
	if _spring != null:
		_spring.kill()
	_spring = create_tween()
	_spring.tween_method(_set_progress, 0.0, minf(1.0, HOP / track_length()), HOP_OUT).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_spring.tween_method(_set_progress, minf(1.0, HOP / track_length()), 0.0, HOP_BACK).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


## The length the train can travel.
func track_length() -> float:
	return maxf(0.0, size.x - 2.0 * MARGIN - _body_width() - _nose())


## The width of the thing pulled along the track, not counting its pointed nose.
func _body_width() -> float:
	match vehicle:
		Travel.CAR:
			return CAR_W
		Travel.PLANE:
			return PLANE_W
	return TRAIN_W


## How far a pointed nose reaches beyond the body (the car has none).
func _nose() -> float:
	match vehicle:
		Travel.CAR:
			return 0.0
		Travel.PLANE:
			return PLANE_NOSE
	return NOSE


## How far along the track the train is now (0 to 1).
func progress() -> float:
	return _progress


func _draw() -> void:
	var ink := UiStyle.colour("brief_ink", Color(0.1, 0.1, 0.1))
	var card := UiStyle.colour("brief_card", Color(1, 1, 1))
	var accent := UiStyle.colour("brief_accent", Color(0.9, 0.7, 0.2))
	var on_accent := UiStyle.colour("brief_on_accent", Color(0.1, 0.1, 0.1))
	var track := StyleBoxFlat.new()
	track.bg_color = card
	track.set_border_width_all(2)
	track.border_color = ink
	track.set_corner_radius_all(14)
	draw_style_box(track, Rect2(Vector2.ZERO, size))
	var along := _progress * track_length()
	var x := MARGIN + along if direction > 0 else size.x - MARGIN - _body_width() - along
	var y := (size.y - TRAIN_H) * 0.5
	if vehicle == Travel.CAR:
		_draw_car(x, y, accent, on_accent)
		return
	if vehicle == Travel.PLANE:
		_draw_plane(x, y, accent, on_accent)
		return
	# The train: a body, three windows and a nose that points the way it travels.
	var body := StyleBoxFlat.new()
	body.bg_color = accent
	body.set_corner_radius_all(10)
	draw_style_box(body, Rect2(x, y, TRAIN_W, TRAIN_H))
	for i in 3:
		var window := Rect2(x + 18.0 + float(i) * 66.0, y + 16.0, 48.0, 28.0)
		draw_rect(window, Color(on_accent.r, on_accent.g, on_accent.b, 0.32))
	draw_rect(Rect2(x + 12.0, y + TRAIN_H - 18.0, TRAIN_W - 24.0, 6.0), Color(on_accent.r, on_accent.g, on_accent.b, 0.5))
	var nose: PackedVector2Array
	if direction > 0:
		nose = PackedVector2Array([Vector2(x + TRAIN_W, y + 10.0), Vector2(x + TRAIN_W + NOSE, y + TRAIN_H * 0.5), Vector2(x + TRAIN_W, y + TRAIN_H - 10.0)])
	else:
		nose = PackedVector2Array([Vector2(x, y + 10.0), Vector2(x - NOSE, y + TRAIN_H * 0.5), Vector2(x, y + TRAIN_H - 10.0)])
	draw_colored_polygon(nose, accent)


## A point `along` the vehicle (0 at its tail, `_body_width()` at its front) and `up` from the top of its box, mirrored when it travels left.
func _at(x: float, y: float, along: float, up: float) -> Vector2:
	return Vector2(x + along if direction > 0 else x + _body_width() - along, y + up)


## A private car: a low body, a cabin with two windows and two wheels, the front toward the way it travels.
func _draw_car(x: float, y: float, accent: Color, on_accent: Color) -> void:
	var ink := UiStyle.colour("brief_ink", Color(0.1, 0.1, 0.1))
	var body := PackedVector2Array([_at(x, y, 0.0, 40.0), _at(x, y, CAR_W, 40.0), _at(x, y, CAR_W, 66.0), _at(x, y, 0.0, 66.0)])
	draw_colored_polygon(body, accent)
	var cabin := PackedVector2Array([_at(x, y, 34.0, 40.0), _at(x, y, 56.0, 14.0), _at(x, y, CAR_W - 62.0, 14.0), _at(x, y, CAR_W - 28.0, 40.0)])
	draw_colored_polygon(cabin, accent)
	var shade := Color(on_accent.r, on_accent.g, on_accent.b, 0.32)
	draw_colored_polygon(PackedVector2Array([_at(x, y, 44.0, 38.0), _at(x, y, 60.0, 20.0), _at(x, y, 84.0, 20.0), _at(x, y, 84.0, 38.0)]), shade)
	draw_colored_polygon(PackedVector2Array([_at(x, y, 92.0, 38.0), _at(x, y, 92.0, 20.0), _at(x, y, CAR_W - 66.0, 20.0), _at(x, y, CAR_W - 46.0, 38.0)]), shade)
	for wheel: float in [38.0, CAR_W - 38.0]:
		draw_circle(_at(x, y, wheel, 68.0), 14.0, ink)
		draw_circle(_at(x, y, wheel, 68.0), 6.0, accent)


## A plane seen from the side: a long body with a pointed nose, a wing under the middle and a tail fin.
func _draw_plane(x: float, y: float, accent: Color, on_accent: Color) -> void:
	var body := PackedVector2Array([_at(x, y, 0.0, 30.0), _at(x, y, PLANE_W - 40.0, 26.0), _at(x, y, PLANE_W + PLANE_NOSE, 42.0),
		_at(x, y, PLANE_W - 40.0, 58.0), _at(x, y, 0.0, 54.0)])
	draw_colored_polygon(body, accent)
	draw_colored_polygon(PackedVector2Array([_at(x, y, 0.0, 30.0), _at(x, y, 14.0, 4.0), _at(x, y, 40.0, 4.0), _at(x, y, 40.0, 30.0)]), accent)
	draw_colored_polygon(PackedVector2Array([_at(x, y, 66.0, 50.0), _at(x, y, 112.0, 50.0), _at(x, y, 82.0, 82.0), _at(x, y, 54.0, 82.0)]), accent)
	var shade := Color(on_accent.r, on_accent.g, on_accent.b, 0.32)
	for i in 5:
		draw_circle(_at(x, y, 62.0 + float(i) * 22.0, 38.0), 6.0, shade)
	draw_line(_at(x, y, 0.0, 54.0), _at(x, y, PLANE_W - 40.0, 58.0), Color(on_accent.r, on_accent.g, on_accent.b, 0.5), 4.0)


func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var click := event as InputEventMouseButton
		if click.pressed:
			_begin(click.position.x)
		else:
			_end()
		accept_event()
	elif event is InputEventMouseMotion and _pressing:
		_drag((event as InputEventMouseMotion).position.x)
		accept_event()


func _begin(x: float) -> void:
	if _spring != null:
		_spring.kill()
	_set_progress(0.0)   # it may have been caught in the middle of a hop
	_pressing = true
	_dragging = false
	_press_x = x


func _drag(x: float) -> void:
	var moved := x - _press_x
	if not _dragging and Swipe.is_tap(moved, TAP_SLOP):
		return
	_dragging = true
	_progress = Swipe.progress(moved, track_length(), direction)
	queue_redraw()


func _end() -> void:
	if not _pressing:
		return
	_pressing = false
	if not _dragging:
		tapped.emit()
		return
	_dragging = false
	if Swipe.commits(_progress, Levers.num("travel_swipe_commit_percent") / 100.0):
		_progress = 0.0   # the card takes over; the strip is back at rest for the next office
		queue_redraw()
		committed.emit()
		return
	_spring_back()


func _spring_back() -> void:
	_spring = create_tween()
	_spring.tween_method(_set_progress, _progress, 0.0, SPRING_TIME)


func _set_progress(value: float) -> void:
	_progress = value
	queue_redraw()

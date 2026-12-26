class_name CityEnergyMark
extends Control
## One point of energy in the shape of the city the player is in (2026-12-25): the UI Styles token shape/energy names it (Tokyo a lamp, Rome a
## coin, Washington a star, Lima a stepped diamond, Beijing a lantern, Singapore a tile). Filled while the point can be spent, an empty outline
## once it is. An unknown name shows the lamp.

const SIZE := 17.0
## The shapes are drawn on the mock-ups' 18 by 18 square.
const GRID := 18.0

const STAR := [Vector2(9, 1.2), Vector2(11.3, 6.4), Vector2(16.9, 6.9), Vector2(12.6, 10.6), Vector2(14, 16.2), Vector2(9, 13.2), Vector2(4, 16.2),
	Vector2(5.4, 10.6), Vector2(1.1, 6.9), Vector2(6.7, 6.4)]
const DIAMOND := [Vector2(7, 1), Vector2(11, 1), Vector2(11, 4), Vector2(14, 4), Vector2(14, 7), Vector2(17, 7), Vector2(17, 11), Vector2(14, 11), Vector2(14, 14),
	Vector2(11, 14), Vector2(11, 17), Vector2(7, 17), Vector2(7, 14), Vector2(4, 14), Vector2(4, 11), Vector2(1, 11), Vector2(1, 7), Vector2(4, 7), Vector2(4, 4), Vector2(7, 4)]

var lit := true:
	set(value):
		if lit != value:
			lit = value
			queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2.ONE * LevelBriefingStyles.len_px(SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var on := CityLook.colour("energy_on")
	var off := CityLook.colour("energy_off")
	match CityLook.text("shape", "energy"):
		"coin":
			_disc(on, off)
			if lit:
				draw_polyline(_scaled([Vector2(6, 12), Vector2(6, 7), Vector2(7.2, 5.6), Vector2(9, 5), Vector2(10.8, 5.6), Vector2(12, 7), Vector2(12, 12)]), off, _unit(1.6), true)
		"star": _shape(STAR, on, off, 1.4)
		"diamond": _shape(DIAMOND, on, off, 1.4)
		"lantern": _lantern(on, off)
		"tile": _tile(on, off)
		_: _lamp(on, off)


## Tokyo's lamp, with the light round it.
func _lamp(on: Color, off: Color) -> void:
	var middle := size / 2.0
	var radius := LevelBriefingStyles.len_px(5.4)
	var line := LevelBriefingStyles.len_px(1.6)
	if not lit:
		draw_arc(middle, radius, 0.0, TAU, 40, off, line, true)
		return
	# The light round the lamp: a few faint discs, widest first.
	for step: int in 4:
		draw_circle(middle, radius + LevelBriefingStyles.len_px(4.2 - step), Color(on.r, on.g, on.b, 0.13), true, -1.0, true)
	draw_circle(middle, radius - line, on.lightened(0.35), true, -1.0, true)
	draw_arc(middle, radius, 0.0, TAU, 40, on, line, true)


func _disc(on: Color, off: Color) -> void:
	if lit:
		draw_circle(size / 2.0, _unit(7.4), on, true, -1.0, true)
	draw_arc(size / 2.0, _unit(7.4), 0.0, TAU, 40, off, _unit(1.8), true)


func _shape(points: Array, on: Color, off: Color, line: float) -> void:
	var outline := _scaled(points)
	if lit:
		draw_colored_polygon(outline, on)
	outline.append(outline[0])
	draw_polyline(outline, off, _unit(line), true)


func _lantern(on: Color, off: Color) -> void:
	for top: float in [2.0, 14.0]:
		draw_rect(Rect2(_unit(5), _unit(top), _unit(8), _unit(2)), off)
	var outline := PackedVector2Array()
	for step: int in 37:
		outline.append(size / 2.0 + Vector2(cos(TAU * step / 36.0) * _unit(8), sin(TAU * step / 36.0) * _unit(5.6)))
	if lit:
		draw_colored_polygon(outline.slice(0, 36), on)
	draw_polyline(outline, off, _unit(1.6), true)


func _tile(on: Color, off: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = on
	box.draw_center = lit
	box.border_color = off
	box.set_border_width_all(int(_unit(1.6)))
	box.set_corner_radius_all(int(_unit(3)))
	draw_style_box(box, Rect2(Vector2.ONE * _unit(1.5), Vector2.ONE * _unit(15)))
	if lit:
		draw_circle(size / 2.0, _unit(3), CityLook.colour("energy_core"), true, -1.0, true)


func _scaled(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for point: Vector2 in points:
		out.append(point * _unit(1.0))
	return out


func _unit(length: float) -> float:
	return length * custom_minimum_size.x / GRID

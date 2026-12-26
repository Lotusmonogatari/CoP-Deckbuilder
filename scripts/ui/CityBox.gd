class_name CityBox
extends StyleBox
## The box of a city's look (2026-12-25): a flat panel with what the mock-ups add to it, each only where the city's rows give it:
##   a lip     a solid edge under the panel (Rome's stone, Singapore's shutters) or, with a negative height, over it (Beijing's snow)
##   an inner  a thin line just inside the edge (Washington's engraving, Beijing's lacquer)
##   a ring    a line round the outside (Singapore's white-edged doors)
##   a slab    a broken stone outline instead of a rectangle (Rome)
## It answers to the same names as a StyleBoxFlat (bg_color, set_border_width_all ...), so a screen can adjust either without asking which.

@export var flat := StyleBoxFlat.new()
@export var lip := Color(0, 0, 0, 0)
@export var lip_px := 0.0
@export var inner := Color(0, 0, 0, 0)
@export var inner_at := 0.0
@export var inner_px := 0.0
@export var ring := Color(0, 0, 0, 0)
@export var ring_px := 0.0
@export var slab := false
@export var dashed := false
## Drawn over a slab's fill: the grain of the stone.
@export var grain: Texture2D

var bg_color: Color:
	get: return flat.bg_color
	set(value):
		flat.bg_color = value
		emit_changed()
var border_color: Color:
	get: return flat.border_color
	set(value):
		flat.border_color = value
		emit_changed()
var shadow_color: Color:
	get: return flat.shadow_color
	set(value): flat.shadow_color = value
var shadow_size: int:
	get: return flat.shadow_size
	set(value): flat.shadow_size = value

## A slab's outline, from the mock-up's own (362 by 74): each point is a share of the width and height, then pixels of the mock-up.
const OUTLINE := [[0.0, 0.0, 2.0, 3.0], [0.2, 0.0, 0.0, 0.0], [0.5, 0.0, 0.0, 4.0], [0.78, 0.0, 0.0, 0.0], [1.0, 0.0, -3.0, 3.0], [1.0, 0.3, 0.0, 0.0],
	[1.0, 0.6, -4.0, 0.0], [1.0, 1.0, 0.0, -4.0], [0.72, 1.0, 0.0, 0.0], [0.45, 1.0, 0.0, -4.0], [0.18, 1.0, 0.0, 0.0], [0.0, 1.0, 3.0, -3.0],
	[0.0, 0.66, 0.0, 0.0], [0.0, 0.35, 4.0, 0.0]]
## The little crack at a slab's top right, in the mock-up's pixels from that corner.
const CRACK := [Vector2(-13, 2), Vector2(-9, 9), Vector2(-13, 15), Vector2(-8, 21)]
## A panel smaller than this (in the mock-up's pixels) is cut square: the broken outline needs room.
const SMALLEST_SLAB := 40.0


func set_border_width_all(width: int) -> void:
	flat.set_border_width_all(width)


func set_corner_radius_all(radius: int) -> void:
	flat.set_corner_radius_all(radius)


## A box of its own with the same look, to change one state of a button.
func copy() -> CityBox:
	return duplicate(true) as CityBox


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow(maxf(absf(lip_px) + ring_px + 2.0, float(flat.shadow_size)))


func _draw(item: RID, rect: Rect2) -> void:
	if slab and minf(rect.size.x, rect.size.y) >= _px(SMALLEST_SLAB):
		_draw_slab(item, rect)
		return
	if lip_px != 0.0 and lip.a > 0.0:
		_plain(lip, 0).draw(item, Rect2(rect.position + Vector2(0, lip_px), rect.size).grow(ring_px * 0.5))
	if ring_px > 0.0:
		_plain(ring, int(ring_px)).draw(item, rect.grow(ring_px))
	if dashed:
		_plain(flat.bg_color, 0).draw(item, rect)
		_dashes(item, rect.grow(-flat.border_width_top * 0.5))
	else:
		flat.draw(item, rect)
	if inner_px > 0.0:
		var line := StyleBoxFlat.new()
		line.draw_center = false
		line.border_color = inner
		line.set_border_width_all(maxi(int(inner_px), 1))
		line.set_corner_radius_all(maxi(flat.corner_radius_top_left - int(inner_at), 0))
		line.draw(item, rect.grow(-inner_at))


func _dashes(item: RID, rect: Rect2) -> void:
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	var dash := _px(6.0)
	for index: int in 4:
		var from: Vector2 = corners[index]
		var to: Vector2 = corners[(index + 1) % 4]
		var many := maxi(int(from.distance_to(to) / (dash * 1.7)), 1)
		for step: int in many:
			RenderingServer.canvas_item_add_line(item, from.lerp(to, float(step) / many), from.lerp(to, (step + 0.6) / many), flat.border_color, flat.border_width_top)


func _plain(fill: Color, grow_radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(flat.corner_radius_top_left + grow_radius)
	return box


func _draw_slab(item: RID, rect: Rect2) -> void:
	var outline := PackedVector2Array()
	for point: Array in OUTLINE:
		outline.append(rect.position + Vector2(rect.size.x * float(point[0]) + _px(float(point[2])), rect.size.y * float(point[1]) + _px(float(point[3]))))
	var under := PackedVector2Array()
	for point: Vector2 in outline:
		under.append(point + Vector2(0, lip_px))
	_fill(item, under, lip)
	_fill(item, outline, flat.bg_color)
	if grain != null:
		var places := PackedVector2Array()
		for point: Vector2 in outline:
			places.append((point - rect.position) / Vector2(maxf(grain.get_width(), rect.size.x), maxf(grain.get_height(), rect.size.y)))
		RenderingServer.canvas_item_add_polygon(item, outline, PackedColorArray([Color.WHITE]), places, grain.get_rid())
	if rect.size.x > _px(150.0):
		var crack := PackedVector2Array()
		for point: Vector2 in CRACK:
			crack.append(rect.position + Vector2(rect.size.x + _px(point.x), _px(point.y)))
		RenderingServer.canvas_item_add_polyline(item, crack, PackedColorArray([lip]), _px(1.6), true)


## A filled outline with a soft edge (a polygon alone is drawn with steps along its slopes).
func _fill(item: RID, outline: PackedVector2Array, fill: Color) -> void:
	RenderingServer.canvas_item_add_polygon(item, outline, PackedColorArray([fill]))
	var closed := outline.duplicate()
	closed.append(outline[0])
	RenderingServer.canvas_item_add_polyline(item, closed, PackedColorArray([fill]), 2.0, true)


static func _px(mockup: float) -> float:
	return LevelBriefingStyles.len_px(mockup)

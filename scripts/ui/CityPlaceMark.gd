class_name CityPlaceMark
extends Control
## The mark at the left of a place's card on a city map (2026-12-25): the UI Styles token shape/place names it. Rome numbers its places in
## Roman numerals, Washington in an engraved rosette, Lima weaves a band, Beijing sets the studs of a gate and Singapore a shutter in the
## place's own colour. (Tokyo's is CityUprightSign.) `turn` is the place's number down the map, from 0.

const NUMERALS := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
## One woven diamond, rows of [from the left, from the top, width] in the mock-up's 4 px stitches of an 11 wide band.
const STITCHES := [[5, 0, 1], [4, 1, 3], [3, 2, 5], [2, 3, 7], [3, 4, 5], [4, 5, 3], [5, 6, 1]]
const HEART := [[5, 2, 1], [4, 3, 3], [5, 4, 1]]
const STITCH := 4.0
const DIAMOND_ROWS := 7

var turn := 0


static func make(at: int) -> CityPlaceMark:
	var mark := CityPlaceMark.new()
	mark.turn = at
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kind := CityLook.text("shape", "place")
	mark.custom_minimum_size.x = _px({"numeral": 50.0, "rosette": 74.0, "woven": 44.0, "studs": 58.0, "shutter": 62.0}.get(kind, 20.0))
	return mark


func _draw() -> void:
	match CityLook.text("shape", "place"):
		"numeral": _words(NUMERALS[turn % NUMERALS.size()], "display", 26.0, CityLook.colour("label"), size / 2.0 + Vector2(_px(4.0), 0))
		"rosette": _rosette()
		"woven": _woven()
		"studs": _studs()
		"shutter": _shutter()


func _words(text: String, role: String, points: float, ink: Color, middle: Vector2) -> void:
	var font := CityLook.font(role)
	var height := LevelBriefingStyles.px(points)
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, height).x
	draw_string(font, middle + Vector2(-wide / 2.0, height * 0.34), text, HORIZONTAL_ALIGNMENT_LEFT, -1, height, ink)


## Two looping lines round a number, as on a banknote.
func _rosette() -> void:
	var middle := size / 2.0 + Vector2(_px(3.0), 0)
	var ink := CityLook.colour("line_a")
	for line: int in 2:
		var loop := PackedVector2Array()
		for step: int in 361:
			var angle := TAU * step / 360.0
			var reach := _px(21.5) + _px(8.0) * cos(angle * 12.0 * 5.0 / 5.0 + PI * line)
			loop.append(middle + Vector2.from_angle(angle) * reach)
		draw_polyline(loop, ink, _px(0.7), true)
		var wide := PackedVector2Array()
		for step: int in 721:
			var angle := TAU * 5.0 * step / 720.0
			wide.append(middle + Vector2.from_angle(angle) * (_px(21.5) + _px(8.0) * cos(angle * 12.0 / 5.0 + PI * line)))
		draw_polyline(wide, ink, _px(0.6), true)
	draw_circle(middle, _px(11.5), CityLook.colour("fill_a"), true, -1.0, true)
	draw_arc(middle, _px(11.5), 0.0, TAU, 48, ink, _px(1.2), true)
	_words(str(turn + 1), "display", 17.0, CityLook.colour("brief_ink"), middle)


func _woven() -> void:
	var band := CityLook.colour("mark_" + "abcd"[turn % 4])
	draw_rect(Rect2(Vector2.ZERO, size), band)
	var stitch := _px(STITCH)
	var each := DIAMOND_ROWS * stitch
	var many := maxi(int(size.y / each), 1)
	var top := (size.y - many * each) / 2.0
	var gold := CityLook.colour("line_a")
	for index: int in many:
		for row: Array in STITCHES:
			draw_rect(Rect2(float(row[0]) * stitch, top + (float(row[1])) * stitch, float(row[2]) * stitch, stitch), gold if band != gold else CityLook.colour("ground"))
		for row: Array in HEART:
			draw_rect(Rect2(float(row[0]) * stitch, top + (float(row[1])) * stitch, float(row[2]) * stitch, stitch), CityLook.colour("fill_a"))
		top += each
	draw_rect(Rect2(size.x - _px(4.0), 0, _px(4.0), size.y), gold)


func _studs() -> void:
	var gold := CityLook.colour("line_a")
	var rows := maxi(int((size.y - _px(16.0)) / _px(17.0)) + 1, 1)
	var first := (size.y - (rows - 1) * _px(17.0)) / 2.0
	for row: int in rows:
		for column: int in 3:
			var at := Vector2(_px(14.0 + 15.0 * column), first + row * _px(17.0))
			draw_circle(at, _px(5.0), gold, true, -1.0, true)
			draw_circle(at - Vector2.ONE * _px(1.5), _px(1.6), gold.lightened(0.7), true, -1.0, true)
	draw_line(Vector2(_px(56.0), _px(4.0)), Vector2(_px(56.0), size.y - _px(4.0)), gold, _px(1.5))


## A louvred window under an arch, in the place's own colour.
func _shutter() -> void:
	var white := CityLook.colour("quiet_fill")
	var paint := CityLook.colour("mark_" + "abcd"[turn % 4])
	var foot := size.y - _px(8.0)
	_arch(_px(10.0), _px(52.0), _px(9.0), foot, white)
	_arch(_px(13.0), _px(49.0), _px(12.0), foot - _px(2.0), paint)
	var slat := _px(24.0)
	while slat < foot - _px(8.0):
		for left: float in [17.0, 34.0]:
			draw_line(Vector2(_px(left), slat), Vector2(_px(left + 12.0), slat), Color(white.r, white.g, white.b, 0.85), _px(1.8))
		slat += _px(6.0)
	draw_line(Vector2(_px(31.0), _px(14.0)), Vector2(_px(31.0), foot - _px(2.0)), white, _px(2.5))
	draw_rect(Rect2(_px(6.0), foot, _px(50.0), _px(5.0)), white)


func _arch(left: float, right: float, top: float, bottom: float, paint: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = paint
	var round := int((right - left) / 2.0)
	box.corner_radius_top_left = round
	box.corner_radius_top_right = round
	box.corner_detail = 12
	draw_style_box(box, Rect2(left, top, right - left, bottom - top))


static func _px(mockup: float) -> float:
	return LevelBriefingStyles.len_px(mockup)

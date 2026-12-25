class_name CityUprightSign
extends Control
## A place's name in its own writing, read from the top down as a shop sign is (2026-12-25; signs in Japanese and Chinese are allowed for the
## cities only, Cameron). A name too long for one column takes two, the first on the right, and the letters shrink before anything is cut.

const LARGEST := 16.0
const SMALLEST := 10.0
const LEADING := 1.08
## Letters that turn on their side when a line runs downwards.
const TURNED := "ー〜（）「」"

var words := ""
var ink := Color.WHITE
var light := Color(0, 0, 0, 0)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var edge := LevelBriefingStyles.len_px(1.0)
	draw_rect(Rect2(size.x - edge, 0, edge, size.y), Color(light.r, light.g, light.b, 0.45))
	if words.is_empty():
		return
	var room := Vector2(size.x - edge, size.y - LevelBriefingStyles.len_px(12.0))
	var point := LARGEST
	var columns := 1
	while true:
		var step := LevelBriefingStyles.len_px(point) * LEADING
		columns = ceili(words.length() / maxf(floorf(room.y / step), 1.0))
		if columns * step <= room.x or point <= SMALLEST:
			break
		point -= 0.5
	var letter := LevelBriefingStyles.len_px(point)
	var step := letter * LEADING
	var each := ceili(float(words.length()) / columns)
	var font := CityLook.font("sign")
	for index in words.length():
		var column := index / each
		var in_column := mini(each, words.length() - column * each)
		var middle := Vector2(room.x / 2.0 + ((columns - 1) / 2.0 - column) * step, size.y / 2.0 + ((index % each) - (in_column - 1) / 2.0) * step)
		_letter(font, words[index], middle, int(letter))


func _letter(font: Font, letter: String, middle: Vector2, points: int) -> void:
	var wide := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
	var at := Vector2(-wide / 2.0, points * 0.36)
	draw_set_transform(middle, PI / 2.0 if letter in TURNED else 0.0)
	draw_string_outline(font, at, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, points, int(points * 0.45), Color(light.r, light.g, light.b, 0.16))
	draw_string_outline(font, at, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, points, int(points * 0.2), Color(light.r, light.g, light.b, 0.35))
	draw_string(font, at, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, points, ink)
	draw_set_transform(Vector2.ZERO)

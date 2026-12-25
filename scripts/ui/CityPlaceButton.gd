class_name CityPlaceButton
extends Button
## A button that holds a row of its own (a place on the city map, an answer with its letter) and is as tall as that row needs, so nothing is
## cut off when the text is large: a plain Button measures only its own words.

var _held: Control


func hold(content: Control) -> void:
	_held = content
	focus_mode = Control.FOCUS_NONE
	add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.minimum_size_changed.connect(_grow)
	resized.connect(_grow)
	_grow()


## The room kept free round the content, in pixels.
var padding := Vector2.ZERO


func _grow() -> void:
	if _held == null:
		return
	_held.offset_left = padding.x
	_held.offset_right = -padding.x
	_held.offset_top = padding.y
	_held.offset_bottom = -padding.y
	var needed := _held.get_combined_minimum_size().y + padding.y * 2.0
	if absf(custom_minimum_size.y - needed) > 0.5:
		custom_minimum_size.y = needed

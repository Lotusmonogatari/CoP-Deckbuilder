class_name EdgeFade
extends Control
## The sign that a scrolling text goes on (2026-12-28, Cameron): its foot fades into the card's own color with a small arrow, in place of a line
## cut in half. It shows only while there is more below, lets every touch through, and goes away at the end of the text.

## How much of the foot of the box fades, and the arrow's half width, in base pixels.
const HEIGHT := 100.0
const ARROW := 18.0

var _scroll: ScrollContainer
var _ground: Color
var _ink: Color


## Puts the sign over the foot of `scroll`, in the colors of a card in `look`. A scroll box lays out whatever is put in it, so the two are laid
## one over the other in a holder that takes the scroll box's place.
static func attach(scroll: ScrollContainer, look: Dictionary) -> EdgeFade:
	var fade := EdgeFade.new()
	fade.name = "EdgeFade"
	fade._scroll = scroll
	fade._ground = look["card"]
	fade._ink = look["ink"]
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var holder := MarginContainer.new()
	holder.name = "ScrollHolder"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size_flags_vertical = scroll.size_flags_vertical
	var parent := scroll.get_parent()
	var place := scroll.get_index()
	parent.remove_child(scroll)
	parent.add_child(holder)
	parent.move_child(holder, place)
	holder.add_child(scroll)
	holder.add_child(fade)
	scroll.get_v_scroll_bar().value_changed.connect(fade._on_scrolled)
	scroll.get_v_scroll_bar().changed.connect(fade.queue_redraw)
	return fade


## True while part of the text is below the box.
func has_more() -> bool:
	var bar := _scroll.get_v_scroll_bar()
	return bar.max_value - bar.page - bar.value > 4.0


func _on_scrolled(_value: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not has_more():
		return
	var top := maxf(size.y - HEIGHT, 0.0)
	var clear := Color(_ground, 0.0)
	draw_polygon(PackedVector2Array([Vector2(0.0, top), Vector2(size.x, top), size, Vector2(0.0, size.y)]), PackedColorArray([clear, clear, _ground, _ground]))
	var tip := Vector2(size.x * 0.5, size.y - 8.0)
	draw_polyline(PackedVector2Array([tip + Vector2(-ARROW, -ARROW * 0.7), tip, tip + Vector2(ARROW, -ARROW * 0.7)]), _ink, 5.0, true)

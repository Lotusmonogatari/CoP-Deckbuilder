class_name CityBarMeter
extends Control
## An alignment bar in a city's look (2026-12-25): a dark track, lit up to where the bar stands, with the range the player's party wants
## ringed in the second colour. `bar` is InternationalModel's. Draws only.

var bar: Dictionary = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = LevelBriefingStyles.len_px(18.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _draw() -> void:
	if bar.is_empty():
		return
	var low := int(bar["min"])
	var span := float(maxi(int(bar["max"]) - low, 1))
	var height := LevelBriefingStyles.len_px(10.0)
	var top := (size.y - height) / 2.0
	var painted := CityBarPaint.pattern() != CityBarPaint.PLAIN
	if painted:
		CityBarPaint.track(self, Rect2(0, top, size.x, height))
	else:
		_pill(Rect2(0, top, size.x, height), CityLook.colour("bar_undecided"))
	var inset := LevelBriefingStyles.len_px(2.0)
	var light := CityLook.colour("glow_a")
	var reach := size.x * (int(bar["value"]) - low) / span
	if painted:
		var room := Rect2(0, top, size.x, height).grow(-LevelBriefingStyles.len_px(1.0))
		CityBarPaint.fill(self, Rect2(room.position, Vector2(minf(reach, room.size.x), room.size.y)), room, "a")
	elif reach > height:
		var lit := Rect2(0, top + inset, reach, height - inset * 2.0)
		for step: int in 3:
			_pill(lit.grow(LevelBriefingStyles.len_px(1.5 * (step + 1))), Color(light.r, light.g, light.b, 0.13))
		_pill(lit, CityLook.colour("line_a"))
	var goal: Dictionary = bar["goal"]
	if not goal.is_empty():
		var left := size.x * (int(goal["min"]) - low) / span
		var right := size.x * (int(goal["max"]) - low) / span
		var ring := StyleBoxFlat.new()
		ring.draw_center = false
		ring.border_color = CityLook.colour("goal_ring")
		ring.set_border_width_all(int(inset))
		ring.set_corner_radius_all(int(LevelBriefingStyles.len_px(minf(UiStyle.number("radius_px", "pill", 8.0), 8.0))))
		draw_style_box(ring, Rect2(left, 0, right - left, size.y))


func _pill(rect: Rect2, fill: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(int(rect.size.y / 2.0))
	draw_style_box(box, rect)

class_name CityBarPaint
extends RefCounted
## Fills a length of a support or alignment bar with the city's own pattern (2026-12-25): the UI Styles token shape/bar names it (bricks,
## engraved lines, woven diamonds, gate studs, shophouse tiles, or plain neon). Side "a" is the player's, "b" the opponent's. Colours are the
## city's rows; the length drawn is the caller's, so a bar reads the same everywhere.

const PLAIN := "neon"


static func pattern() -> String:
	var name := CityLook.text("shape", "bar")
	return PLAIN if name.is_empty() else name


## Only the plain pattern and the tiles have round ends.
static func _round() -> bool:
	return pattern() in [PLAIN, "tiles"]


## The empty bar, with its edge.
static func track(canvas: Control, rect: Rect2) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = CityLook.colour("bar_undecided")
	box.border_color = CityLook.colour("bar_edge")
	box.set_border_width_all(int(_px(1.0)))
	if _round():
		box.set_corner_radius_all(int(rect.size.y / 2.0))
	canvas.draw_style_box(box, rect)


## Draws `rect` filled for `side`. `whole` is the bar it belongs to: the pattern counts from the bar's start, so it never slides as the bar grows.
static func fill(canvas: Control, rect: Rect2, whole: Rect2, side: String) -> void:
	if rect.size.x < 1.0:
		return
	var base := CityLook.colour("bar_player" if side == "a" else "bar_opponent")
	if _round():
		var box := StyleBoxFlat.new()
		box.bg_color = base
		box.set_corner_radius_all(int(rect.size.y / 2.0))
		canvas.draw_style_box(box, rect)
	else:
		canvas.draw_rect(rect, base)
	var step := _px({"bricks": 22.0, "engraved": 4.0 if side == "a" else 6.0, "woven": 20.0, "studs": 18.0, "tiles": 22.0}.get(pattern(), 0.0)) * minf(whole.size.y / _px(22.0), 1.0)
	if step <= 0.0:
		return
	var mark := CityLook.colour("bar_mark_" + side)
	var from := floorf((rect.position.x - whole.position.x) / step)
	var at := whole.position.x + from * step
	while at < rect.end.x:
		_cell(canvas, Rect2(at, rect.position.y, step, rect.size.y), rect, side, mark, step)
		at += step


static func _cell(canvas: Control, cell: Rect2, limits: Rect2, side: String, mark: Color, step: float) -> void:
	var middle := cell.get_center()
	var line := maxf(_px(1.4) * minf(cell.size.y / _px(22.0), 1.0), 1.0)
	match pattern():
		"bricks":
			_upright(canvas, cell.position.x + step * 0.5, cell.position.y, middle.y, limits, mark, line)
			_upright(canvas, cell.position.x, middle.y, cell.end.y, limits, mark, line)
			var left := maxf(cell.position.x, limits.position.x)
			canvas.draw_line(Vector2(left, middle.y), Vector2(minf(cell.end.x, limits.end.x), middle.y), mark, line)
		"engraved":
			if side == "a":
				_upright(canvas, cell.end.x, cell.position.y, cell.end.y, limits, mark, line * 0.7)
				return
			# Slanted lines, cut where the bar ends.
			var slope := cell.size.y
			var start := Vector2(cell.position.x - slope * 0.5, cell.end.y)
			var end := Vector2(cell.position.x + slope * 0.5, cell.position.y)
			_slanted(canvas, start, end, limits, mark, line)
		"woven":
			var unit := cell.size.y / 22.0
			if side == "a":
				for row: Array in [[8, 3, 4, 16], [4, 7, 12, 8]]:
					_patch(canvas, Rect2(middle.x + (float(row[0]) - 10.0) * unit, cell.position.y + float(row[1]) * unit, float(row[2]) * unit, float(row[3]) * unit), limits, mark)
			else:
				_patch(canvas, Rect2(middle.x - 2.0 * unit, cell.position.y + 7.0 * unit, 4.0 * unit, 8.0 * unit), limits, mark)
		"studs":
			_dot(canvas, middle, cell.size.y * 0.27, limits, mark)
		"tiles":
			if side == "a":
				var half := cell.size.y * 0.36
				if middle.x - half * 0.5 >= limits.position.x and middle.x + half * 0.5 <= limits.end.x:
					canvas.draw_colored_polygon(PackedVector2Array([middle + Vector2(0, -half), middle + Vector2(half * 0.42, -half * 0.3), middle + Vector2(half * 0.42, half * 0.3),
						middle + Vector2(0, half), middle + Vector2(-half * 0.42, half * 0.3), middle + Vector2(-half * 0.42, -half * 0.3)]), mark)
			else:
				_dot(canvas, middle, cell.size.y * 0.23, limits, mark)
			if cell.position.x > limits.position.x + cell.size.y * 0.5 and cell.position.x < limits.end.x - cell.size.y * 0.5:
				_upright(canvas, cell.position.x, cell.position.y, cell.end.y, limits, CityLook.colour("quiet_fill"), line)


static func _upright(canvas: Control, x: float, top: float, bottom: float, limits: Rect2, ink: Color, line: float) -> void:
	if x > limits.position.x and x < limits.end.x:
		canvas.draw_line(Vector2(x, top), Vector2(x, bottom), ink, line)


static func _slanted(canvas: Control, from: Vector2, to: Vector2, limits: Rect2, ink: Color, line: float) -> void:
	var a := clampf(inverse_lerp(from.x, to.x, limits.position.x), 0.0, 1.0)
	var b := clampf(inverse_lerp(from.x, to.x, limits.end.x), 0.0, 1.0)
	if b > a:
		canvas.draw_line(from.lerp(to, a), from.lerp(to, b), ink, line, true)


static func _patch(canvas: Control, patch: Rect2, limits: Rect2, ink: Color) -> void:
	var seen := patch.intersection(limits)
	if seen.has_area():
		canvas.draw_rect(seen, ink)


static func _dot(canvas: Control, middle: Vector2, radius: float, limits: Rect2, ink: Color) -> void:
	if middle.x - radius >= limits.position.x and middle.x + radius <= limits.end.x:
		canvas.draw_circle(middle, radius, ink, true, -1.0, true)


static func _px(mockup: float) -> float:
	return LevelBriefingStyles.len_px(mockup)

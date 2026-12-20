class_name LineFit
extends RefCounted
## Keeps a wrapping label to a number of lines by shrinking its font (2026-11-29). At Large text a long name and title such as
## "Kenta Aoshima, Chief Political Correspondent" took three lines instead of two on the battle screen and pushed End Turn 77 px past a
## 1920-tall screen (the flaky aspect_matrix_test: it only showed when that opponent was drawn). The size never goes below 70% of the themed
## size, and the full size comes back when the text is short again.

const FLOOR_RATIO := 0.7


## The largest font size from `base_size` down to `floor_size` at which `lines_at.call(size)` is at most `max_lines` (the floor when none is).
## Pure, so it can be tested without a label.
static func largest_size(base_size: int, floor_size: int, max_lines: int, lines_at: Callable) -> int:
	var size := base_size
	while size > floor_size and int(lines_at.call(size)) > max_lines:
		size -= 1
	return size


## Fits `label` to `max_lines`. Call it after the text is set (and, for a label whose width is not known yet, after layout: call_deferred).
## `target` has no class on purpose (a Variant): a deferred call whose label was freed before it ran (a screen closed or a test ended) is
## refused by the engine before this body starts if the parameter is typed Label or even Object ("Cannot convert argument 1 from Object to
## Object"), so the is_instance_valid guard below could never run. An untyped parameter lets the guard do its job (2026-12-20).
static func fit(target: Variant, max_lines: int) -> void:
	if not is_instance_valid(target) or not (target is Label):
		return
	var label := target as Label
	if label.has_theme_font_size_override("font_size"):
		label.remove_theme_font_size_override("font_size")
	var base := label.get_theme_font_size("font_size")
	var font := label.get_theme_font("font")
	var box := label.get_theme_stylebox("normal")
	var room := label.size.x if label.size.x > 1.0 else label.get_parent_area_size().x
	var width := maxf(room - box.get_margin(SIDE_LEFT) - box.get_margin(SIDE_RIGHT), 100.0)
	var text := label.text
	var lines_at := func(size: int) -> int:
		var wrapped := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, size, -1,
			TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)
		return int(ceilf(wrapped.y / maxf(font.get_height(size), 1.0) - 0.01))
	var size := largest_size(base, maxi(int(floorf(float(base) * FLOOR_RATIO)), 8), max_lines, lines_at)
	if size < base:
		label.add_theme_font_size_override("font_size", size)
	# Even the smallest size may not fit (a name and title far longer than any in the data): the line ends in an ellipsis rather than
	# taking a third line.
	if int(lines_at.call(size)) > max_lines:
		label.max_lines_visible = max_lines
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	else:
		label.max_lines_visible = -1
		label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING

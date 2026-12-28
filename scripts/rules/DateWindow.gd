class_name DateWindow
extends RefCounted
## An "Activation Duration" cell, "YYYY.MM.DD to YYYY.MM.DD" (first and last day both count). An event of any Trigger, a Decision! scene (through
## its event) or a level with one exists only on those days; a blank cell means always (2026-12-24: it used to work for Random events only).
## Pure and UI-free; `today` is a WeekCalendar day number.


static func open_on(cell: Variant, today: int) -> bool:
	if cell == null or today < 0:
		return true
	var parts := str(cell).split(" to ")
	if parts.size() != 2:
		return true
	var first := WeekCalendar.parse_date(parts[0].strip_edges())
	var last := WeekCalendar.parse_date(parts[1].strip_edges())
	return (first < 0 or today >= first) and (last < 0 or today <= last)

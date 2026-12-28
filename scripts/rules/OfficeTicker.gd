class_name OfficeTicker
extends RefCounted
## Which line the Office screen's news strip shows next.
##
## data/office_ticker.json uses the exact same condition schema
## OfficeNotices.gd already reads (a staff role hired, a meta variable
## against a threshold, or "always") — see OfficeNotices.condition_met().
## The difference is there is no "slot": a ticker can show every line that
## is currently true, one after another, rather than OfficeNotices picking
## one winner per subject.
##
## Pure and UI-free (CLAUDE.md §12): TickerPresenter.gd owns the actual
## scrolling and timing; this only decides which line is next. An instance
## keeps just enough state (the last line shown) to avoid repeating it back
## to back — everything else is passed in fresh each call, so eligibility
## can change (a meta variable crossing a threshold while the Office is
## open) without this going stale.
##
## "{player}" token (2026-10-03): a row's own text_en can include the
## literal token "{player}", filled in with the current protagonist's own
## name before the line is shown. Unlike OfficeNotices' own "{staff}"
## token (which only ever appears on a staff_role-conditioned row, so the
## staff lookup it needs always has an answer), "{player}" is safe on ANY
## row — always, meta, or staff_role alike — since the player's name is
## fixed for the whole run the moment one exists. Stays pure the same way
## every other input here does: the caller (TickerPresenter.gd) passes the
## name in; this file never reads DataDB itself.


var _last_line := ""


## Fills "{player}" in `text` with `player_name` — the one token the
## ticker supports today. A blank `player_name` (no run started, or a
## caller that doesn't care) leaves the token untouched rather than
## blanking it out, so a half-wired caller never ships a broken-looking
## line.
static func fill_tokens(text: String, player_name: String) -> String:
	if player_name.is_empty() or not text.contains("{player}"):
		return text
	return text.replace("{player}", player_name)


const DAY_CODES := ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]


## The optional calendar gates on a row (2026-10-27): "weekdays" (Mon, Tue, ...,
## semicolon list), "from_date" and "to_date" (YYYY.MM.DD, inclusive). Blank means
## no limit. `facts` carries "today" (a WeekCalendar day number) and "weekday"
## (0 = Sunday); a row with a gate and no calendar facts does not show.
static func calendar_met(row: Dictionary, facts: Dictionary) -> bool:
	var days: Variant = row.get("weekdays")
	var from_text := "" if row.get("from_date") == null else str(row.get("from_date")).strip_edges()
	var to_text := "" if row.get("to_date") == null else str(row.get("to_date")).strip_edges()
	var has_days := days is Array and not (days as Array).is_empty()
	if not has_days and from_text.is_empty() and to_text.is_empty():
		return true
	if not facts.has("today") or not facts.has("weekday"):
		return false
	if has_days:
		var code: String = DAY_CODES[int(facts["weekday"])]
		var listed := false
		for name: Variant in (days as Array):
			if str(name).strip_edges().substr(0, 3).to_lower() == code:
				listed = true
		if not listed:
			return false
	var today := int(facts["today"])
	var from_day := WeekCalendar.parse_date(from_text) if not from_text.is_empty() else -1
	var to_day := WeekCalendar.parse_date(to_text) if not to_text.is_empty() else -1
	# Yearly: only the month and day count, so a window may cross New Year.
	if str(row.get("yearly", "")).strip_edges().to_lower() == "yes" and from_day >= 0 and to_day >= 0:
		return _in_yearly_window(today, from_day, to_day)
	if not from_text.is_empty() and today < from_day:
		return false
	if not to_text.is_empty() and today > to_day:
		return false
	return true


## Month-and-day comparison for a yearly line; a window whose end falls before
## its start (24 December to 3 January) wraps over the new year.
static func _in_yearly_window(today: int, from_day: int, to_day: int) -> bool:
	var now := _month_day(today)
	var start := _month_day(from_day)
	var end := _month_day(to_day)
	if start <= end:
		return now >= start and now <= end
	return now >= start or now <= end


static func _month_day(day_number: int) -> int:
	var date := WeekCalendar.civil_from_days(day_number)
	return int(date[1]) * 100 + int(date[2])


## Every row whose condition currently holds, in workbook order, with any
## token already filled in.
static func eligible_lines(rows: Array, staff_hired: Dictionary, meta: Dictionary,
		player_name: String = "", laws: Dictionary = {}) -> Array[String]:
	var lines: Array[String] = []
	for row: Dictionary in rows:
		if laws.has("office") and row.get("location") != null and not Offices.is_told_at(row.get("location"), str(laws["office"])):
			continue
		if OfficeNotices.condition_met(row, staff_hired, meta, laws) and calendar_met(row, laws):   # the cheap question first
			lines.append(fill_tokens(str(row.get("text_en", "")), player_name))
	return lines


## A random eligible line — never the one just shown, unless it is the only
## one eligible. Empty when nothing is eligible. `rng` is injected so this
## stays deterministic under test rather than reading for real randomness.
func next_line(rows: Array, staff_hired: Dictionary, meta: Dictionary,
		rng: RandomNumberGenerator, player_name: String = "", laws: Dictionary = {}) -> String:
	var lines := eligible_lines(rows, staff_hired, meta, player_name, laws)
	if lines.is_empty():
		return ""

	var choices := lines
	if lines.size() > 1 and lines.has(_last_line):
		choices = lines.filter(func(line: String) -> bool: return line != _last_line)

	var picked: String = choices[rng.randi_range(0, choices.size() - 1)]
	_last_line = picked
	return picked

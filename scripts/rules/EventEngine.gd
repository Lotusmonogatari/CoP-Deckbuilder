class_name EventEngine
extends RefCounted
## Events (2026-10-23, Cameron): a screen of flavor text and a few fixed
## choices, each with variable rewards. An event is bought ("Buyable") or
## arrives on its own ("Random"). Data: the workbook's Events and Event Choices
## tabs. Pure and UI-free (CLAUDE.md section 12): the run's readings come in
## through `ctx`:
##   { weekend: bool, week_full: bool, hours_left: int, funds: int, xp: int,
##     now: int (the clock), last_at: { event_id: clock at last use },
##     default_cooldown: int, district: int, national: int, dues_owed: int }

const REFUSE_WEEK_OVER := "week_over"
const REFUSE_WEEKDAY := "weekday"
const REFUSE_WEEKEND := "weekend"
const REFUSE_HOURS := "hours"
const REFUSE_COOLDOWN := "cooldown"
const REFUSE_FUNDS := "funds"
const REFUSE_XP := "xp"


## An event's choices in letter order.
static func choices_for(choices: Array, event_id: String) -> Array:
	var found: Array = []
	for row: Dictionary in choices:
		# The reserved lapse letter (an Optional Decision! scene's penalty) is never a choice the player can make.
		if str(row.get("event_id", "")) == event_id and str(row.get("choice", "")) != LAPSE_LETTER:
			found.append(row)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("choice", "")) < str(b.get("choice", "")))
	return found


## The reserved choice letter an Optional scene's lapse penalty lives under (see DecisionScenes.LAPSE_LETTER).
const LAPSE_LETTER := "L"


## The lapse penalty row of an event ({} when it has none): its choice L.
static func lapse_choice(choices: Array, event_id: String) -> Dictionary:
	for row: Dictionary in choices:
		if str(row.get("event_id", "")) == event_id and str(row.get("choice", "")) == LAPSE_LETTER:
			return row
	return {}


static func hours_of(event: Dictionary) -> int:
	var raw: Variant = event.get("hours")
	return maxi(0, int(raw)) if raw != null else 0


## Whether the event's Available cell allows it in this phase of the week.
static func available_now(event: Dictionary, weekend: bool) -> bool:
	match str(event.get("available", "Both")):
		"Weekday":
			return not weekend
		"Weekend":
			return weekend
	return true


static func _cooldown_over(event: Dictionary, ctx: Dictionary) -> bool:
	var id := str(event.get("event_id", ""))
	var last: Dictionary = ctx.get("last_at", {})
	if not last.has(id):
		return true
	var own: Variant = event.get("cooldown_hours")
	var cooldown := int(own) if own != null else int(ctx.get("default_cooldown", 0))
	return int(ctx.get("now", 0)) - int(last[id]) >= cooldown


## Why a bought event cannot be arranged now, as a code, or "" when it can.
static func refusal(event: Dictionary, ctx: Dictionary) -> String:
	var weekend := bool(ctx.get("weekend", false))
	if bool(ctx.get("week_full", false)) and not weekend:
		return REFUSE_WEEK_OVER
	if not available_now(event, weekend):
		return REFUSE_WEEKEND if str(event.get("available", "")) == "Weekend" else REFUSE_WEEKDAY
	if weekend and hours_of(event) > int(ctx.get("hours_left", 0)):
		return REFUSE_HOURS
	if not _cooldown_over(event, ctx):
		return REFUSE_COOLDOWN
	var cost_funds: Variant = event.get("cost_funds")
	if cost_funds != null and int(ctx.get("funds", 0)) < int(cost_funds):
		return REFUSE_FUNDS
	var cost_xp: Variant = event.get("cost_xp")
	if cost_xp != null and int(ctx.get("xp", 0)) < int(cost_xp):
		return REFUSE_XP
	return ""


## The Random events that could arrive now: right time of the week, off
## cooldown, in season (a Seasons cell, 2026-10-30), and the player known
## enough (Min District/National Awareness).
static func eligible_random(events: Array, ctx: Dictionary) -> Array:
	var found: Array = []
	var weekend := bool(ctx.get("weekend", false))
	for event: Dictionary in events:
		if str(event.get("trigger", "")) != "Random":
			continue
		if int(event.get("weight", 0) if event.get("weight") != null else 0) <= 0:
			continue
		if not available_now(event, weekend) or not _cooldown_over(event, ctx):
			continue
		if ctx.has("month") and not Seasons.in_season(event, int(ctx["month"]), ctx.get("seasons", {})):
			continue
		# An event whose text asks for place types arrives only where the district has them (slice 5, 2026-11-20).
		if ctx.has("place_types") and not _has_places(event, ctx["place_types"]):
			continue
		# An event belongs to an office (two offices, 2026-11-20): it arrives only where the player stands, or anywhere
		# for an Either one.
		if ctx.has("office") and not Offices.is_here(event.get("location"), str(ctx["office"])):
			continue
		if str(event.get("needs_dues_owed", "")) == "Yes" and int(ctx.get("dues_owed", 0)) <= 0:
			continue
		# An event that waits on a law's result (After Law, 2026-12-15) arrives only once the statute book holds it.
		if not LawGate.met(event.get("after_law"), ctx.get("laws", {})):
			continue
		if event.get("min_district_awareness") != null \
				and int(ctx.get("district", 0)) < int(event["min_district_awareness"]):
			continue
		if event.get("min_national_awareness") != null \
				and int(ctx.get("national", 0)) < int(event["min_national_awareness"]):
			continue
		found.append(event)
	return found


## True when a district's place types cover the event's Needs Place (an event that needs none always does).
static func _has_places(event: Dictionary, place_types: Array) -> bool:
	var needed: Variant = event.get("needs_place")
	if not (needed is Array):
		return true
	for kind: Variant in needed as Array:
		if not place_types.has(str(kind)):
			return false
	return true


## The encounters that can happen on a trip (two offices, slice 4, 2026-11-20): the events whose Trigger is Train.
static func train_events(events: Array) -> Array:
	var found: Array = []
	for event: Dictionary in events:
		if str(event.get("trigger", "")) == "Train" and int(event.get("weight", 0) if event.get("weight") != null else 0) > 0:
			found.append(event)
	return found


## Dated events (2026-10-23): an event with Trigger "Dated" happens on its On
## Date. It is due once that day has come (or passed, if the player was busy in a
## level), and only once: `done` lists the Event IDs already played. The earliest
## date first. `today` is a WeekCalendar day number.
static func due_dated(events: Array, today: int, done: Array, laws: Dictionary = {}) -> Array:
	var found: Array = []
	for event: Dictionary in events:
		if str(event.get("trigger", "")) != "Dated" or done.has(str(event.get("event_id", ""))) or not LawGate.met(event.get("after_law"), laws):
			continue
		var when := WeekCalendar.parse_date(str(event.get("on_date", "")))
		if when >= 0 and when <= today:
			found.append(event)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return WeekCalendar.parse_date(str(a["on_date"])) < WeekCalendar.parse_date(str(b["on_date"])))
	return found


## The dated events coming up (P13, 2026-11-20): not yet played, dated after today and within `days_ahead` days, the
## earliest first. These are the Decision! banner and the Events screen's Coming up tab; an event that is due today or
## past is `due_dated`'s, not this one's.
static func upcoming_dated(events: Array, today: int, days_ahead: int, done: Array) -> Array:
	var found: Array = []
	for event: Dictionary in events:
		if str(event.get("trigger", "")) != "Dated" or done.has(str(event.get("event_id", ""))):
			continue
		var when := WeekCalendar.parse_date(str(event.get("on_date", "")))
		if when > today and when <= today + days_ahead:
			found.append(event)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return WeekCalendar.parse_date(str(a["on_date"])) < WeekCalendar.parse_date(str(b["on_date"])))
	return found


## The character an event is about: the first opponent whose Title (a
## "; "-separated list) names `speaker_title`. {} when none does or none is asked for.
static func speaker(opponents: Array, speaker_title: String) -> Dictionary:
	var wanted := speaker_title.strip_edges().to_lower()
	if wanted.is_empty():
		return {}
	for opponent: Dictionary in opponents:
		for part: String in str(opponent.get("title", "")).split(";"):
			if part.strip_edges().to_lower() == wanted:
				return opponent
	return {}


## One event by weight; `roll` is a number from 0 up to (not including) 1.
static func pick_weighted(events: Array, roll: float) -> Dictionary:
	var total := 0
	for event: Dictionary in events:
		total += int(event.get("weight", 0))
	if total <= 0:
		return {}
	var target := clampf(roll, 0.0, 0.999999) * float(total)
	var running := 0.0
	for event: Dictionary in events:
		running += float(int(event.get("weight", 0)))
		if target < running:
			return event
	return events[events.size() - 1]

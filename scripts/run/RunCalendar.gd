class_name RunCalendar
extends RefCounted
## The week calendar on the run (2026-10-23, Cameron): the date and hours the Office shows, who is on the weekend, which levels are on offer and why one is refused.
## Moved out of GameState.gd on 2026-12-23 (phase 4 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in WeekCalendar (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


static func calendar_config(gs: Node) -> Dictionary:
	return WeekCalendar.settings(DataDB.balance)


## The Office calendar's date row, in the equipped calendar style
## (CalendarStyles): plain "YY.MM.DD", Japanese era years, or the Ainu form.
static func calendar_date_text(gs: Node) -> String:
	var style := calendar_style(gs)
	if style == CalendarStyles.GREGORIAN:
		return WeekCalendar.date_text(gs.calendar, calendar_config(gs))
	var date := WeekCalendar.civil_from_days(WeekCalendar.today_number(gs.calendar, calendar_config(gs)))
	if style == CalendarStyles.AINU:
		return CalendarStyles.ainu_text(date, [
			Text.say("calendar.ainu_month_01"), Text.say("calendar.ainu_month_02"),
			Text.say("calendar.ainu_month_03"), Text.say("calendar.ainu_month_04"),
			Text.say("calendar.ainu_month_05"), Text.say("calendar.ainu_month_06"),
			Text.say("calendar.ainu_month_07"), Text.say("calendar.ainu_month_08"),
			Text.say("calendar.ainu_month_09"), Text.say("calendar.ainu_month_10"),
			Text.say("calendar.ainu_month_11"), Text.say("calendar.ainu_month_12")])
	var eras: Array = DataDB.rules.get("calendar_eras", {}).get("eras", [])
	var parts := CalendarStyles.era_parts(date, eras,
		str(DataDB.rules.get("calendar_eras", {}).get("first_year_word", "")))
	if parts.is_empty():
		return WeekCalendar.date_text(gs.calendar, calendar_config(gs))
	return Text.say("calendar.era_date", parts)


## Which calendar style is equipped: "" (plain), "era" or "ainu".
static func calendar_style(gs: Node) -> String:
	var package_id := str(gs.active_cosmetics.get(CosmeticPieces.CALENDAR, ""))
	if package_id.is_empty():
		return CalendarStyles.GREGORIAN
	return CosmeticPieces.field(DataDB.get_cosmetic_package(package_id), "calendar_style")


## The calendar square's third row: the day of the week in English and
## Japanese, from the Text tab ("Tuesday 火曜日").
static func calendar_weekday_text(gs: Node) -> String:
	var style := calendar_style(gs)
	if style == CalendarStyles.AINU:
		match WeekCalendar.weekday_index(gs.calendar, calendar_config(gs)):
			0: return Text.say("calendar.ainu_weekday_sun")
			1: return Text.say("calendar.ainu_weekday_mon")
			2: return Text.say("calendar.ainu_weekday_tue")
			3: return Text.say("calendar.ainu_weekday_wed")
			4: return Text.say("calendar.ainu_weekday_thu")
			5: return Text.say("calendar.ainu_weekday_fri")
			_: return Text.say("calendar.ainu_weekday_sat")
	if style == CalendarStyles.ERA:
		match WeekCalendar.weekday_index(gs.calendar, calendar_config(gs)):
			0: return Text.say("calendar.weekday_jp_sun")
			1: return Text.say("calendar.weekday_jp_mon")
			2: return Text.say("calendar.weekday_jp_tue")
			3: return Text.say("calendar.weekday_jp_wed")
			4: return Text.say("calendar.weekday_jp_thu")
			5: return Text.say("calendar.weekday_jp_fri")
			_: return Text.say("calendar.weekday_jp_sat")
	match WeekCalendar.weekday_index(gs.calendar, calendar_config(gs)):
		0: return Text.say("calendar.weekday_sun")
		1: return Text.say("calendar.weekday_mon")
		2: return Text.say("calendar.weekday_tue")
		3: return Text.say("calendar.weekday_wed")
		4: return Text.say("calendar.weekday_thu")
		5: return Text.say("calendar.weekday_fri")
		_: return Text.say("calendar.weekday_sat")


## The calendar square's second row: hours left today.
static func calendar_hours_text(gs: Node) -> String:
	var weekend := str(gs.calendar["phase"]) == WeekCalendar.WEEKEND
	return Text.say("calendar.hours_weekend" if weekend else "calendar.hours_work",
		{"hours": WeekCalendar.hours_left_today(gs.calendar, calendar_config(gs)), "count": WeekCalendar.hours_left_today(gs.calendar, calendar_config(gs))})


static func in_weekend(gs: Node) -> bool:
	return str(gs.calendar["phase"]) == WeekCalendar.WEEKEND


## The work week has run out of hours (finished, not ended early).
static func work_week_is_full(gs: Node) -> bool:
	return not in_weekend(gs) and WeekCalendar.is_full(gs.calendar, calendar_config(gs))


static func work_hours_left(gs: Node) -> int:
	return WeekCalendar.hours_left(gs.calendar, calendar_config(gs))


## "21 hours left this week" on a work week, "4 hours left this weekend" at the weekend, "1 hour left ..." for one. The one line every
## screen uses for the hours still ahead, so none of them says something the calendar square does not (a tester's report, 2026-11-28).
static func hours_left_line(gs: Node) -> String:
	return Text.say("office.docket_hours_weekend" if in_weekend(gs) else "office.docket_hours", {"count": work_hours_left(gs)})


static func can_end_work_week_early(gs: Node) -> bool:
	return WeekCalendar.can_end_work_week_early(gs.calendar, calendar_config(gs))


## How many hours a level takes: the Stages tab's hours for each room, with a
## bill vote counting as the Floor Vote room (ST23).
static func level_hours(gs: Node, level: Dictionary) -> int:
	var total := 0
	for slot_number in range(1, 11):
		var raw: Variant = level.get("stage_%d" % slot_number)
		if raw == null:
			continue
		var slot := str(raw)
		if slot.is_empty() or slot == "N/A":
			continue
		# A bill's vote counts as the Floor Vote room: a written bill ("BI..") or
		# a sponsored or drafted one (its runtime id).
		if BattleSetup._is_bill_id(slot):
			slot = str(DataDB.get_rule("bill_vote_stage", ""))
		total += TimeClock.units_for_stage(DataDB.get_stage(slot))
	return total


## The ordinary levels on offer at the office the player stands at, in the Levels tab's order (P16 moved the filters here from the
## Levels list so the rhetoric tips can read the same list): not special levels (listed above the rest, once due), not a One-Time level
## already completed, not an Act already voted on, not a level cooling down, not one an event has yet to reveal, not out of season,
## not Event Only, and only levels that start at this office and are for this protagonist.
## `any_office` true lists both offices' levels (the Last Call list).
static func levels_on_offer(gs: Node, any_office: bool = false) -> Array:
	var out: Array = []
	for level: Dictionary in DataDB.levels:
		if SpecialLevels.is_special(level):
			continue
		# A One-Time level already completed, win or loss, disappears outright.
		if Ledger.level_is_hidden(level, gs.level_last_completed_at):
			continue
		# A level the campaign set aside waits in its own place at the top of the list, not here (2026-12-26).
		if RunLastCall.aside(gs).has(str(level.get("level_id", ""))):
			continue
		# An Act that passed, or drew 51 or more Nays, never comes back (2026-12-07); one that failed with fewer returns once its
		# replay timer is over, like any cooling-down level.
		if RunParties.act_is_settled(gs, level):
			continue
		# A level still cooling down is off the list until its cooldown is over (Cameron, 2026-11-06).
		if DataDB.get_rule("level_gating_enabled", false) and Ledger.level_cooldown_remaining(level, gs.time_units, gs.level_cleared_units) > 0:
			continue
		# A level only an event can reveal ("Needs Discovery") stays out of sight until then.
		if not RunLevel.is_level_discovered(gs, level):
			continue
		# A seasonal level (its Seasons cell) only shows in its season (2026-10-30).
		if not gs.in_season(level):
			continue
		# An Event Only level is started from an event choice, never the list.
		if gs.is_event_only(level) or gs.is_retired(level):
			continue
		# A level starts only at its own office (Either levels from both; two offices, 2026-11-20), and a protagonist's own levels
		# (slice 6) are listed only for them.
		if not (any_office or RunOffices.level_at_this_office(gs, level)) or not RunLevel.level_is_for_player(gs, level) or not RunLevel.level_law_open(gs, level):
			continue
		out.append(level)
	return out


## Why this level cannot be started on the calendar right now, as a sentence;
## "" when it can.
static func level_calendar_refusal(gs: Node, level: Dictionary, mode: String = Travel.PASS) -> String:
	var frozen := RunLastCall.refusal(gs, level)   # the Assembly is closed while the player campaigns
	if not frozen.is_empty():
		return frozen
	var weekend_ok := str(level.get("weekend_ok", "")).strip_edges().to_lower() == "yes"
	match WeekCalendar.level_refusal(gs.calendar, calendar_config(gs), RunOffices.level_total_hours(gs, level, mode), weekend_ok):
		WeekCalendar.REFUSE_WEEK_OVER:
			return Text.say("calendar.refuse_week_over")
		WeekCalendar.REFUSE_NOT_WEEKEND:
			return Text.say("calendar.refuse_not_weekend")
		WeekCalendar.REFUSE_TOO_LONG:
			return Text.say("calendar.refuse_too_long")
	return decision_clash_refusal(gs, RunOffices.level_total_hours(gs, level, mode))


## A level that would still be running when a Mandatory Decision! opens is refused (P15, 2026-11-23, Cameron): the sentence saying
## which day it would run into; "" when it clears them all.
static func decision_clash_refusal(gs: Node, level_hours: int) -> String:
	var cfg := calendar_config(gs)
	var clash := DecisionClash.mandatory_clash(RunTrips.scenes_in_reach(gs), gs.decision_log, gs.calendar, cfg, level_hours)
	if clash.is_empty():
		return ""
	return Text.say("calendar.refuse_decision", {"day": EventsModel.weekday_name(int(clash["day"]))})


## An unanswered Optional Decision! whose window a level of this length would outlast, as {"title", "closes"}; {} when it fits
## them all. The Office asks the player before starting the level (they may still choose to).
static func optional_decision_clash(gs: Node, level_hours: int) -> Dictionary:
	var clash := DecisionClash.optional_clash(RunTrips.scenes_in_reach(gs), gs.decision_log, gs.calendar, calendar_config(gs), level_hours)
	if clash.is_empty():
		return {}
	var event: Dictionary = RunScenes.get_event(gs, str((clash["scene"] as Dictionary).get("event_id", "")))
	return {"title": str(event.get("title", "")), "closes": WeekCalendar.date_label(int(clash["closes"]))}


## Why a sponsored or drafted bill's level cannot start now: the work week is
## over, or the level would not end within it. "" when it can. (The weekend is
## not checked here; those levels have never asked for a weekend flag.)
static func work_week_level_refusal(gs: Node, level: Dictionary) -> String:
	var frozen := RunLastCall.refusal(gs, level)
	if not frozen.is_empty():
		return frozen
	var cfg := calendar_config(gs)
	if in_weekend(gs):
		return ""
	if WeekCalendar.is_full(gs.calendar, cfg):
		return Text.say("calendar.refuse_week_over")
	if RunOffices.level_total_hours(gs, level) > WeekCalendar.hours_left(gs.calendar, cfg):
		return Text.say("calendar.refuse_too_long")
	return ""

class_name RunVenues
extends RefCounted
## The Capitol venues on the run (P16, 2026-11-23, Cameron): stepping out, the day's visits and activities, stage shows, choices at a venue, tips and overheard lines.
## Moved out of GameState.gd on 2026-12-23 (phase 6 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in Venues, VenueChoices, VenueLines and friends (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## Whether the player may step out now: one of VenueRules's reason codes (VenueRules.OPEN when they may).
static func step_out_state(gs: Node) -> String:
	return VenueRules.step_out_state(RunLevel.is_in_level(gs), RunCalendar.work_hours_left(gs))


## Why Step out cannot be used now, as a sentence; "" when it can.
static func step_out_refusal(gs: Node) -> String:
	match step_out_state(gs):
		VenueRules.IN_LEVEL: return Text.say("venue.refuse_in_level")
		# No hours left: work hours on a weekday, weekend hours on a weekend (P16b, 2026-11-23).
		VenueRules.WEEK_FULL: return Text.say("venue.no_hours_weekend" if RunCalendar.in_weekend(gs) else "venue.refuse_week_full")
	return ""


## The Office's own activity (Kind office: Catch Up on Paperwork), or {}.
static func office_activity(gs: Node) -> Dictionary:
	if RunTrips.is_abroad(gs):   # the player's own desk is at home
		return {}
	for activity: Dictionary in DataDB.venue_activities:
		if str(activity.get("kind", "")) == "office":
			return activity
	return {}


## The held tips about a room (the stage's own tip, and the tip of each person who may be seated there), as
## [{"kind", "target", "suit", "where", "day"}].
static func tips_for_stage(gs: Node, stage_id: String) -> Array:
	var found: Array = []
	for tip: Dictionary in tips_held(gs):
		if str(tip.get("kind", "")) == RhetoricTips.STAGE:
			if str(tip.get("target", "")) == stage_id:
				found.append(tip)
		elif (DataDB.get_opponent(str(tip.get("target", ""))).get("stages", []) as Array).has(stage_id):
			found.append(tip)
	return found


## How many rooms of a level carry a held tip (the Levels list's badge).
static func tipped_rooms(gs: Node, level: Dictionary) -> int:
	var count := 0
	if gs.held_tips.is_empty():
		return 0
	for slot in range(1, 11):
		var raw: Variant = level.get("stage_%d" % slot)
		var stage_id := "" if raw == null else str(raw)
		if stage_id.is_empty() or stage_id == "N/A" or BattleSetup._is_bill_id(stage_id):
			continue
		if not tips_for_stage(gs, stage_id).is_empty():
			count += 1
	return count


## Today as a day number (the venue lines' day).
static func venue_today(gs: Node) -> int:
	return WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))


## The venue row, its activity row and the Rules rows' walking hours, for the screens.
static func venue_row(gs: Node, venue_id: String) -> Dictionary:
	for venue: Dictionary in DataDB.venues:
		if str(venue.get("venue_id", "")) == venue_id:
			return _venue_for_office(gs, venue)
	return {}


## The venues the map lists where the player stands (the Capitol's at the Capitol, the District's own places at the District
## office), in Order, with a District venue's town and picture filled in.
static func venues_here(gs: Node) -> Array:
	var found: Array = []
	for venue: Dictionary in VenueRules.venues_at(DataDB.venues, gs.office_location == Offices.CAPITOL, gs.venues_opened,
			gs.office_location if RunTrips.is_abroad(gs) else ""):
		found.append(_venue_for_office(gs, venue))
	return found


## A copy of the venue row with {office} and {OFFICE_ID} filled from the protagonist's District office and {PC_ID} from the
## protagonist (travel at the stations and the District places, 2026-11-24); a venue with none of the tokens comes back unchanged.
static func _venue_for_office(gs: Node, venue: Dictionary) -> Dictionary:
	var town: String = RunOffices.district_office_name(gs)
	var filled := venue.duplicate()
	for key: String in ["name", "background", "blurb"]:
		if venue.get(key) != null:
			filled[key] = VenueRules.fill_protagonist(VenueRules.fill_office(str(venue[key]), town), gs.protagonist_id)
	return filled


static func venue_walk_hours(gs: Node, venue_id: String) -> int:
	return VenueRules.walk_hours(str(venue_row(gs, venue_id).get("zone", "")), int(DataDB.get_rule("venue_walk_hours_building", 0)),
		int(DataDB.get_rule("venue_walk_hours_area", 0)))


static func venue_limit(gs: Node) -> int:
	return int(DataDB.get_rule("venue_daily_heard", 8))


## What the lines' conditions, dates and seasons read today.
static func venue_context(gs: Node) -> Dictionary:
	return {"today": venue_today(gs), "month": gs.current_month(), "seasons": DataDB.rules.get("seasons", {}),
		"meta": RunParties.effective_meta(gs), "laws": gs.ticker_facts(), "staff_hired": gs.staff_hired, "heard": gs.venue_heard_once}


## How many Text rows each hint kind and suit has, {"stage_suit.earnest": 3, ...}, counted from the Text tab.
static func hint_phrasings(gs: Node) -> Dictionary:
	var counts := {}
	for key: Variant in DataDB.strings.keys():
		var text := str(key)
		for kind: String in [RhetoricTips.STAGE, RhetoricTips.OPPONENT]:
			var prefix := "hint.%s." % kind
			if text.begins_with(prefix):
				var rest := text.substr(prefix.length())
				var suit := rest.substr(0, rest.rfind("_"))
				counts["%s.%s" % [kind, suit]] = int(counts.get("%s.%s" % [kind, suit], 0)) + 1
	return counts


## The stages and people a rhetoric tip may be about this week: the rooms of the levels on offer here and of the next Decision! scene.
static func tip_targets(gs: Node) -> Dictionary:
	var stage_ids: Array = []
	var by_stage := {}
	for level: Dictionary in RunCalendar.levels_on_offer(gs):
		for slot in range(1, 11):
			var raw: Variant = level.get("stage_%d" % slot)
			var stage_id := "" if raw == null else str(raw)
			if stage_id.is_empty() or stage_id == "N/A" or BattleSetup._is_bill_id(stage_id) or stage_ids.has(stage_id):
				continue
			stage_ids.append(stage_id)
			by_stage[stage_id] = BattleSetup.eligible_opponents(stage_id)
	var stage_rows := {}
	for stage_id: Variant in stage_ids:
		stage_rows[str(stage_id)] = DataDB.get_stage(str(stage_id))
	var extra: Array = []
	var today := venue_today(gs)
	for scene: Dictionary in RunScenes.scenes(gs):
		if gs.decision_log.has(str(scene.get("scene_id", ""))):
			continue
		for id: String in DecisionScenes.speaker_ids(scene):
			if DecisionScenes.person_kind(id) == "opponent":
				extra.append(DataDB.get_opponent(id))
		for entry: Dictionary in DecisionScenes.parse_activates(scene.get("activates")):
			if str(entry["kind"]) == DecisionScenes.KIND_STAGE and not stage_ids.has(str(entry["id"])):
				stage_ids.append(str(entry["id"]))
				stage_rows[str(entry["id"])] = DataDB.get_stage(str(entry["id"]))
		break   # only the next scene (the first unanswered one in the tab's order)
	if today < 0:
		extra = []
	return RhetoricTips.targets(stage_ids, stage_rows, by_stage, extra)


## Today's dealt set for a venue, dealt once and kept (so a reload never reshuffles): {"day", "dealt", "heard", "dry"}.
static func venue_day(gs: Node, venue_id: String) -> Dictionary:
	var today := venue_today(gs)
	var kept: Variant = gs.venue_days.get(venue_id)
	if kept is Dictionary and int((kept as Dictionary).get("day", -1)) == today:
		return kept as Dictionary
	var activity := VenueRules.activity_of(DataDB.venue_activities, venue_id)
	var dealt: Array = []
	if VenueRules.deals_lines(activity):
		dealt = VenueLines.deal(DataDB.venue_lines, str(activity.get("pool", "")), venue_context(gs),
			VenueLines.seed_for(gs.run_seed, today, venue_id), int(DataDB.get_rule("venue_daily_set", 12)),
			int(DataDB.get_rule("venue_hint_share", 8)), tip_targets(gs), hint_phrasings(gs))
	var entry := {"day": today, "dealt": dealt, "heard": 0, "dry": false}
	gs.venue_days[venue_id] = entry
	return entry


## Lines the player may still hear at a venue today before the dry line (0 when the set is used up).
static func venue_lines_left(gs: Node, venue_id: String) -> int:
	var entry := venue_day(gs, venue_id)
	return maxi(mini((entry["dealt"] as Array).size(), venue_limit(gs)) - int(entry["heard"]), 0)


## Today's set for a venue if it has been dealt, else {}. Never deals: a refused visit, or a look at a venue's screen, deals no line.
static func venue_day_peek(gs: Node, venue_id: String) -> Dictionary:
	var kept: Variant = gs.venue_days.get(venue_id)
	if kept is Dictionary and int((kept as Dictionary).get("day", -1)) == venue_today(gs):
		return kept as Dictionary
	return {}


## Why a venue's activity cannot be started: "" when it can, else a Text row's sentence. The hours it needs come from the pool the
## player is in: work hours on a weekday, weekend hours on a weekend (P16b, 2026-11-23). A refused visit takes no hour and deals no
## line; a visit with nothing left to hear today is refused ("Come back tomorrow") the same way.
static func venue_visit_refusal(gs: Node, venue_id: String) -> String:
	# A place at the other office cannot be reached from here (the map lists only this office's places).
	var here := venues_here(gs)
	if not here.any(func(venue: Dictionary) -> bool: return str(venue.get("venue_id", "")) == venue_id):
		return Text.say("venue.refuse_elsewhere")
	match step_out_state(gs):
		VenueRules.IN_LEVEL: return Text.say("venue.refuse_in_level")
		VenueRules.WEEK_FULL: return Text.say("venue.no_hours_weekend" if RunCalendar.in_weekend(gs) else "venue.refuse_week_full")
	var activity := VenueRules.activity_of(DataDB.venue_activities, venue_id)
	if activity.is_empty() or not VenueRules.is_built(activity):
		return Text.say("venue.coming_soon")
	match VenueRules.visit_refusal(activity, RunCalendar.work_hours_left(gs) - venue_walk_hours(gs, venue_id), int(gs.meta.get("Funds", 0)), gs.xp):
		"hours": return Text.say("venue.refuse_hours_weekend" if RunCalendar.in_weekend(gs) else "venue.refuse_hours")
		"funds": return Text.say("venue.refuse_funds")
		"xp": return Text.say("venue.refuse_xp")
	var limit := _limit_refusal(gs, str(activity.get("activity_id", "")))
	if not limit.is_empty():
		return limit
	var dealt := venue_day_peek(gs, venue_id)
	if VenueRules.deals_lines(activity) and not dealt.is_empty() and bool(dealt["dry"]):
		return Text.say("venue.come_back")
	return ""


## Starts a visit: takes the walking and the activity's hours (once) and its Funds and XP. {"ok": false, "reason"} when it cannot.
static func venue_visit(gs: Node, venue_id: String) -> Dictionary:
	var why := venue_visit_refusal(gs, venue_id)
	if not why.is_empty():
		return {"ok": false, "reason": why}
	var activity := VenueRules.activity_of(DataDB.venue_activities, venue_id)
	var cost := VenueRules.visit_cost(activity)
	gs.spend_hours(venue_walk_hours(gs, venue_id) + int(cost["hours"]))
	if int(cost["funds"]) > 0:
		RunMeta._apply_meta_reward(gs, "Funds", -int(cost["funds"]))
	if int(cost["xp"]) > 0:
		RunMeta._move_xp(gs, -int(cost["xp"]))
	venue_day(gs, venue_id)
	var gifts := _count_use(gs, activity)
	return {"ok": true, "reason": "", "gifts": gifts}


## Counts one use of an activity (today's and the run's) and hands out any milestone the count reaches: [{"text", "effects": [lines]}].
## Shared by every kind that has milestones (Cameron, 2026-11-29): a visit that deals lines used not to be counted, so the milestones
## of the Cafeteria and the Gardens never came (2026-12-24), and neither did the Library's two activities' (2026-12-25).
static func _count_use(gs: Node, activity: Dictionary) -> Array:
	var activity_id := str(activity.get("activity_id", ""))
	var before := activity_times_done(gs, activity_id)
	gs.venue_activity_log = VenueActivities.with_use(gs.venue_activity_log, activity_id, venue_today(gs))
	gs.venue_activity_totals[activity_id] = before + 1
	return _milestone_gifts(gs, activity, before)


static func _milestone_gifts(gs: Node, activity: Dictionary, before: int) -> Array:
	var gifts: Array = []
	for row: Dictionary in VenueActivities.milestones_crossed(DataDB.venue_milestones, str(activity.get("activity_id", "")), before, before + 1):
		var gift_effects: Array[String] = []
		var gift_funds: Variant = row.get("funds_delta")   # a blank cell is null
		var funds_amount := int(gift_funds) if gift_funds != null else 0
		RunMeta._under_cause(gs, Text.say("record.cause_venue", {"activity": str(activity.get("name", ""))}), func() -> void:
			gift_effects.append_array(_give_activity_effects(gs, row.get("rewards"), row.get("district_delta"), funds_amount)))
		gifts.append({"text": str(row.get("result_text", "")), "effects": gift_effects})
	return gifts


## The player's party ID ("" when the protagonist has none), for an own_party document.
static func _player_party_id(gs: Node) -> String:
	return str(DataDB.get_party(PartyDisplay.party_name(DataDB.player)).get("party_id", ""))


## The reference desk's activity row (Kind research), or {}.
static func desk_activity(gs: Node) -> Dictionary:
	for activity: Dictionary in venue_activities_of(gs, "VN02"):
		if str(activity.get("kind", "")) == "research":
			return activity
	return {}


## Why the desk cannot be used now, as a sentence; "" when it can (the hours, today's use, a level in progress, the office).
static func desk_refusal(gs: Node) -> String:
	var activity := desk_activity(gs)
	return Text.say("venue.coming_soon") if activity.is_empty() else activity_refusal(gs, str(activity["activity_id"]))


## The rooms the desk may look up: the stages with a Favored Suit in the levels on offer, as [{"stage_id", "stage", "level_id",
## "level", "number", "total"}] in the list's order.
static func desk_rooms(gs: Node) -> Array:
	var out: Array = []
	for level: Dictionary in RunCalendar.levels_on_offer(gs):
		var stage_ids: Array = []
		for slot in range(1, 11):
			var raw: Variant = level.get("stage_%d" % slot)
			var stage_id := "" if raw == null else str(raw)
			if stage_id.is_empty() or stage_id == "N/A" or BattleSetup._is_bill_id(stage_id):
				continue
			stage_ids.append(stage_id)
		for index in stage_ids.size():
			var stage := DataDB.get_stage(str(stage_ids[index]))
			var favored: Variant = stage.get("favored_suit")
			if stage.is_empty() or favored == null or str(favored).strip_edges().is_empty() or str(favored) == "—":
				continue
			out.append({"stage_id": str(stage_ids[index]), "stage": str(stage.get("name_en", stage_ids[index])),
				"level_id": str(level.get("level_id", "")), "level": str(level.get("description", "")), "number": index + 1, "total": stage_ids.size()})
	return out


## Looks a room up: spends the desk's hours, uses today's one visit, saves the stage's tip (certain, source "library") and a Room file.
## {"ok": false, "reason"} when refused (nothing changes); otherwise {"ok": true, "stage_id", "stage", "level_id", "level", "number",
## "total", "suit", "reading": [...], "days": the tip's days}.
static func do_research(gs: Node, stage_id: String, level_id: String, rush: bool = false) -> Dictionary:
	var why: String = RunCapital.rush_refusal(gs) if rush else desk_refusal(gs)
	if rush and why.is_empty() and desk_activity(gs).is_empty():
		why = Text.say("venue.coming_soon")
	if not why.is_empty():
		return {"ok": false, "reason": why}
	var room := {}
	for candidate: Dictionary in desk_rooms(gs):
		if str(candidate["stage_id"]) == stage_id and str(candidate["level_id"]) == level_id:
			room = candidate
			break
	if room.is_empty():
		return {"ok": false, "reason": Text.say("desk.pick_none")}
	var activity := desk_activity(gs)
	var activity_id := str(activity["activity_id"])
	var cost := VenueRules.visit_cost(activity)
	# A rush request (P21 phase E) pays Political Capital instead of the reading's hours; once a day.
	if rush:
		RunMeta._move_xp(gs, -RunCapital.rush_price(gs))
		gs.rush_day = venue_today(gs)
	gs.spend_hours(venue_walk_hours(gs, "VN02") + (0 if rush else int(cost["hours"])))
	var gifts := _count_use(gs, activity)
	var suit := str(DataDB.get_stage(stage_id).get("favored_suit", ""))
	var reading := Codex.reading(stage_id, DataDB.affinity)
	var today := venue_today(gs)
	gs.held_tips = RhetoricTips.add(gs.held_tips, RhetoricTips.make({"kind": RhetoricTips.STAGE, "target": stage_id, "suit": suit}, "library", today),
		int(DataDB.get_rule("tips_max_held", 10)))
	gs.room_files = Codex.with_room_file(gs.room_files, stage_id, today, level_id, reading)
	(gs.room_files[stage_id] as Dictionary)["number"] = int(room["number"])
	(gs.room_files[stage_id] as Dictionary)["total"] = int(room["total"])
	tips_held(gs)   # drops what the 10-tip limit pushed out, and its Room file
	SaveManager.autosave()
	var result := room.duplicate()
	result.merge({"ok": true, "suit": suit, "reading": reading, "days": int(DataDB.get_rule("tips_days", 14)), "gifts": gifts})
	return result


## Counts Browse the Shelves (the venue's Kind `read` activity) when the Codex is opened from its card, and returns the milestones that reached.
## It costs nothing and has no daily limit, so only the first time each day counts: its milestones reward days of reading, not taps (2026-12-25).
static func browse_shelves(gs: Node, activity_id: String) -> Array:
	var activity := venue_activity(gs, activity_id)
	if activity.is_empty() or VenueActivities.uses_today(gs.venue_activity_log, activity_id, venue_today(gs)) > 0:
		return []
	var gifts := _count_use(gs, activity)
	SaveManager.autosave()
	return gifts


## A venue activity row by ID, or {}.
static func venue_activity(gs: Node, activity_id: String) -> Dictionary:
	for activity: Dictionary in DataDB.venue_activities:
		if str(activity.get("activity_id", "")) == activity_id:
			return activity
	return {}


## Every activity of a venue, in the workbook's order.
static func venue_activities_of(gs: Node, venue_id: String) -> Array:
	return VenueActivities.activities_of(DataDB.venue_activities, venue_id)


static func activity_times_done(gs: Node, activity_id: String) -> int:
	return int(gs.venue_activity_totals.get(activity_id, 0))


## The Speech Coach's gaffe lessons (Kind learn, Cameron 2026-12-13): the highest lesson learned, 0 when none. Each lesson row's Condition Value is
## its tier: 1 lights a card red when it would reach the gaffe limit, 2 also lights one yellow when it would leave the player a point short.
static func gaffe_sense_tier(gs: Node) -> int:
	var tier := 0
	for activity: Variant in DataDB.venue_activities:
		var row: Dictionary = activity
		if str(row.get("kind", "")) == "learn" and activity_times_done(gs, str(row.get("activity_id", ""))) > 0 and row.get("condition_value") != null:
			tier = maxi(tier, int(row["condition_value"]))
	return tier


## The lesson that teaches Cool Off (Cameron, 2026-12-31): a learn row whose Condition Type is this. It stands apart from the gaffe lessons above, so
## it can be taken before, between, or after them.
const COOL_OFF_LESSON := "cool_off"


static func is_cool_off_lesson(activity: Dictionary) -> bool:
	return str(activity.get("condition_type", "")) == COOL_OFF_LESSON


## Whether a turn without a slip lowers the gaffe meter: only once the Speech Coach has taught it.
static func cool_off_learned(gs: Node) -> bool:
	return DataDB.venue_activities.any(func(row: Dictionary) -> bool:
		return str(row.get("kind", "")) == "learn" and is_cool_off_lesson(row) and activity_times_done(gs, str(row.get("activity_id", ""))) > 0)


## The person who runs a training place, who stands in its room: the Area Character whose Site is that place. {} anywhere else.
static func venue_host(venue_id: String) -> Dictionary:
	if str(VenueRules.activity_of(DataDB.venue_activities, venue_id).get("kind", "")) != "train":
		return {}
	for person: Dictionary in DataDB.area_characters:
		if AreaCharacters.sites(person) == ([venue_id] as Array[String]):
			return person
	return {}


## Times still allowed today; -1 when there is no daily limit.
static func activity_left_today(gs: Node, activity_id: String) -> int:
	return VenueActivities.left_today(venue_activity(gs, activity_id), gs.venue_activity_log, venue_today(gs))


## Times still allowed this week; -1 when there is no weekly limit.
static func activity_left_this_week(gs: Node, activity_id: String) -> int:
	return VenueActivities.left_this_week(venue_activity(gs, activity_id), gs.venue_activity_log, venue_today(gs))


## Why the activity's own limits stop it now (this week's, then today's); "" when they do not.
static func _limit_refusal(gs: Node, activity_id: String) -> String:
	if activity_left_this_week(gs, activity_id) == 0:
		return Text.say("venue.refuse_week_limit")
	return Text.say("venue.refuse_limit") if activity_left_today(gs, activity_id) == 0 else ""


## Why an activity cannot be done now, as a sentence; "" when it can.
static func activity_refusal(gs: Node, activity_id: String) -> String:
	var activity := venue_activity(gs, activity_id)
	if activity.is_empty() or not VenueRules.is_built(activity):
		return Text.say("venue.coming_soon")
	var venue_id := str(activity.get("venue_id", ""))
	# An office activity (Catch Up on Paperwork) is done at either office, so it belongs to no place on the map.
	if str(activity.get("kind", "")) != "office" \
			and not venues_here(gs).any(func(venue: Dictionary) -> bool: return str(venue.get("venue_id", "")) == venue_id):
		return Text.say("venue.refuse_elsewhere")
	match step_out_state(gs):
		VenueRules.IN_LEVEL: return Text.say("venue.refuse_in_level")
		VenueRules.WEEK_FULL: return Text.say("venue.no_hours_weekend" if RunCalendar.in_weekend(gs) else "venue.refuse_week_full")
	if str(activity.get("kind", "")) == "perform" and stage_performers(gs, venue_id).is_empty():
		return Text.say("stage.no_performer")
	var limit := _limit_refusal(gs, activity_id)
	if not limit.is_empty():
		return limit
	if str(activity.get("kind", "")) == "learn":
		var lesson := int(activity.get("condition_value", 1)) if activity.get("condition_value") != null else 1
		if activity_times_done(gs, activity_id) > 0:
			return Text.say("venue.refuse_learned")
		if not is_cool_off_lesson(activity) and lesson > gaffe_sense_tier(gs) + 1:
			return Text.say("venue.refuse_learn_first")
	match VenueRules.visit_refusal(activity, RunCalendar.work_hours_left(gs) - venue_walk_hours(gs, venue_id), int(gs.meta.get("Funds", 0)), gs.xp):
		"hours": return Text.say("venue.refuse_hours_weekend" if RunCalendar.in_weekend(gs) else "venue.refuse_hours")
		"funds": return Text.say("venue.refuse_funds")
		"xp": return Text.say("venue.refuse_xp")
	return ""


## Does the activity: takes its hours and Funds, gives its standing, awareness, next-stage energy and staff hours, counts the use,
## and hands out any gift the count reaches. {"ok": false, "reason"} when it is refused (nothing changes); otherwise
## {"ok": true, "text": the result sentence, "effects": [lines], "gifts": [{"text", "effects": [lines]}]}.
static func do_activity(gs: Node, activity_id: String) -> Dictionary:
	var why := activity_refusal(gs, activity_id)
	if not why.is_empty():
		return {"ok": false, "reason": why}
	var activity := venue_activity(gs, activity_id)
	var cost := VenueRules.visit_cost(activity)
	gs.spend_hours((0 if str(activity.get("kind", "")) == "office" else venue_walk_hours(gs, str(activity.get("venue_id", "")))) + int(cost["hours"]))
	if int(cost["funds"]) > 0:
		RunMeta._apply_meta_reward(gs, "Funds", -int(cost["funds"]))
	var before := activity_times_done(gs, activity_id)
	gs.venue_activity_log = VenueActivities.with_use(gs.venue_activity_log, activity_id, venue_today(gs))
	gs.venue_activity_totals[activity_id] = before + 1
	var effects: Array[String] = []
	var either := activity.get("or_xp") != null and activity.get("rewards") is Array and not (activity["rewards"] as Array).is_empty()
	RunMeta._under_cause(gs, Text.say("record.cause_venue", {"activity": str(activity.get("name", activity_id))}), func() -> void:
		if either:
			effects.append_array(_give_either(gs, activity, before))
		else:
			effects.append_array(_give_activity_effects(gs, activity.get("rewards"), activity.get("district_delta"), 0)))
	for bar_id: String in _bar_effects(gs, activity):
		var moved := RunBars.move(gs, bar_id, int(_bar_effects(gs, activity)[bar_id]), RunBars.WHY_VENUE, activity_id)
		if moved != 0:
			effects.append(RunBars.change_line(bar_id, moved))
	var heard := {}
	match str(activity.get("kind", "")):
		"listen": heard = _stage_listen(gs, str(activity.get("venue_id", "")), activity_id, before)
		"perform": heard = _stage_perform(gs, str(activity.get("venue_id", "")), activity_id, before)
	if not heard.is_empty():
		heard["music"] = RunMusic.hear(gs, str(heard.get("performer", "")), "%d|%d|song|%s|%d" % [gs.run_seed, venue_today(gs), activity_id, before])
	# A 1-in-N extra (Catch Up on Paperwork: a standing point with a party organization or Members of Parliament), from a seed of the run, the
	# day and how many times this has been done, so a reload does not change the luck.
	if VenueChoices.hits(activity.get("chance"), hash("%d|%d|activity|%s|%d" % [gs.run_seed, venue_today(gs), activity_id, before])):
		RunMeta._under_cause(gs, Text.say("record.cause_venue", {"activity": str(activity.get("name", activity_id))}), func() -> void:
			effects.append_array(_give_activity_effects(gs, VenueChoices.settle_pools(activity.get("extra_rewards"),
				hash("%d|%d|activity-pool|%s|%d" % [gs.run_seed, venue_today(gs), activity_id, before])), null, 0)))
	var hours_for_staff := VenueActivities.staff_hours(activity, before)
	if hours_for_staff > 0:
		gs.staff_activity_hours = {"day": venue_today(gs), "hours": RunStaffDay.staff_activity_hours_today(gs) + hours_for_staff}
		effects.append(Text.say("venue.effect_staff_hours", {"delta": "%+d" % hours_for_staff}))
	var gifts := _milestone_gifts(gs, activity, before)
	SaveManager.autosave()
	return {"ok": true, "text": str(activity.get("result_text", "")), "effects": effects, "gifts": gifts, "heard": heard}


static func weekday_today(gs: Node) -> int:
	return WeekCalendar.weekday_index(gs.calendar, RunCalendar.calendar_config(gs))


## The Stage's events on today (Stage Events rows inside their dates, not drafts).
static func stage_events_today(gs: Node) -> Array:
	return StageEvents.active(DataDB.stage_events, venue_today(gs))


## Who is on stage at a venue today: an event's Performer, and the scheduled people (VEN04, VEN05) on their own days and months.
static func stage_performers(gs: Node, venue_id: String) -> Array:
	return StageEvents.performers(DataDB.stage_events, venue_today(gs), DataDB.area_characters, venue_row(gs, venue_id), weekday_today(gs), gs.current_month())


## The person in charge of a venue, as a character ID: the VEN person sited there who keeps no days or months of their own (the Sapporo
## Stage's director); "" when there is none.
static func venue_director(venue_id: String) -> String:
	for person: Dictionary in DataDB.area_characters:
		if str(person.get("character_id", "")).begins_with("VEN") and not AreaCharacters.is_scheduled(person) and AreaCharacters.sites(person).has(venue_id):
			return str(person["character_id"])
	return ""


## Whether a line's speaker (a person, "area" or "VEN04|VEN05") is about today: a named person on their schedule, a list when one of them is.
static func _line_speaker_about(gs: Node, line: Dictionary) -> bool:
	var raw: Variant = line.get("speaker")
	var cell := "" if raw == null else str(raw)
	var ids := AreaCharacters.speakers_of(cell)
	if ids.is_empty() or cell == AreaCharacters.ANY:
		return true
	var listed := 0
	for id: String in ids:
		var person := DataDB.get_area_character(id)
		if person.is_empty():
			return true   # an opponent, a staff member, a visitor: not scheduled
		listed += 1
		if AreaCharacters.present_on(person, weekday_today(gs), gs.current_month()):
			return true
	return listed == 0


## The people of a Speaker cell who are about today (an alternatives list), for the draw.
static func _speakers_about(gs: Node, cell: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in AreaCharacters.speakers_of(cell):
		var person := DataDB.get_area_character(id)
		if person.is_empty() or AreaCharacters.present_on(person, weekday_today(gs), gs.current_month()):
			out.append(id)
	return out


## Who plays while the player sits and listens: one of the people on stage today, drawn from a seed; "" when nobody is.
static func _playing_now(gs: Node, venue_id: String, before: int) -> String:
	var performers := stage_performers(gs, venue_id)
	return "" if performers.is_empty() else str((performers[absi(hash("%d|%d|plays|%d" % [gs.run_seed, venue_today(gs), before])) % performers.size()] as Dictionary).get("character_id", ""))


## Sit and Listen: one eligible line from the Stage's pool (its own lines first, then the Capital Area's) and who says it, drawn from a seed.
static func _stage_listen(gs: Node, venue_id: String, activity_id: String, before: int) -> Dictionary:
	var seed_text := "%d|%d|listen|%s|%d" % [gs.run_seed, venue_today(gs), activity_id, before]
	var line := OverheardLines.pick(DataDB.venue_lines, venue_row(gs, venue_id), "", venue_context(gs), [], int(DataDB.get_balance("overheard_specific_boost", 5)),
		hash(seed_text), func(line: Dictionary) -> bool: return _line_speaker_about(gs, line))
	if line.is_empty():
		return {"speaker": "", "text": Text.say("stage.nobody_said"), "performer": _playing_now(gs, venue_id, before)}
	return {"speaker": _venue_speaker(gs, line.get("speaker"), venue_id, "listen|%d|%d" % [venue_today(gs), before]), "text": str(line.get("text", "")),
		"unlocked": _line_heard(gs, line), "performer": _playing_now(gs, venue_id, before)}


## Watch the Performance: who is on stage (drawn if several) and one of their lines; "" when they have none.
static func _stage_perform(gs: Node, venue_id: String, activity_id: String, before: int) -> Dictionary:
	var performers := stage_performers(gs, venue_id)
	if performers.is_empty():
		return {"speaker": "", "text": ""}
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(hash("%d|%d|perform|%s|%d" % [gs.run_seed, venue_today(gs), activity_id, before]))
	var performer: Dictionary = performers[rng.randi_range(0, performers.size() - 1)]
	var id := str(performer.get("character_id", ""))
	var own := func(line: Dictionary) -> bool:
		return AreaCharacters.speakers_of(str(line.get("speaker", "")) if line.get("speaker") != null else "").has(id)
	var line := OverheardLines.pick(DataDB.venue_lines, venue_row(gs, venue_id), "", venue_context(gs), [], int(DataDB.get_balance("overheard_specific_boost", 5)),
		hash("%d|%d|perform-line|%s|%d" % [gs.run_seed, venue_today(gs), activity_id, before]), own)
	# The Library adds what the line opens and what watching this person opens (2027-01-02).
	var added: Array = [_line_heard(gs, line), RunCodex.performance_watched(gs, id)].filter(func(title: String) -> bool: return not title.is_empty())
	return {"speaker": id, "text": str(line.get("text", "")) if not line.is_empty() else "", "unlocked": "\n".join(added), "performer": id}


## An activity with both Rewards and Or XP gives one of them, drawn from a seed: its rewards, or its XP.
static func _give_either(gs: Node, activity: Dictionary, before: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(hash("%d|%d|either|%s|%d" % [gs.run_seed, venue_today(gs), str(activity.get("activity_id", "")), before]))
	if rng.randi_range(0, 1) == 0:
		return _give_activity_effects(gs, activity.get("rewards"), activity.get("district_delta"), 0)
	RunMeta._move_xp(gs, int(activity["or_xp"]))
	return [Text.say("stage.or_xp", {"delta": "%+d" % int(activity["or_xp"])})]


## Gives a row's rewards (standing, next-stage energy, items), its District awareness and any Funds; the lines that say what was given.
static func _give_activity_effects(gs: Node, rewards: Variant, awareness_delta: Variant, funds_delta: int) -> Array[String]:
	var lines: Array[String] = []
	if funds_delta != 0:
		# Said as it landed: a gift that would pass the Funds limit is told as the part that fit.
		var given := RunMeta.give_funds(gs, funds_delta)
		if int(given["landed"]) > 0:
			lines.append(Text.say("venue.effect_funds", {"delta": int(given["landed"])}))
		if int(given["over"]) > 0:
			lines.append(RunMeta.funds_over_line(gs, int(given["over"])))
	if rewards is Array and not (rewards as Array).is_empty():
		RunMeta._apply_reward_entries(gs, rewards as Array)
	if awareness_delta != null and int(awareness_delta) != 0:
		RunAwareness.apply_delta(gs, "district", int(awareness_delta))
	lines.append_array(activity_reward_lines(gs, rewards, awareness_delta))
	return lines


## The lines that say what a row's rewards and District awareness give: "Shrine Association +2", "Energy in your next stage +1",
## "District awareness +1". Used before an activity is done (what it gives) and after (what it gave).
static func activity_reward_lines(gs: Node, rewards: Variant, awareness_delta: Variant) -> Array[String]:
	var lines: Array[String] = []
	if rewards is Array:
		for entry: Variant in rewards as Array:
			if not (entry is Dictionary):
				continue
			var target := str((entry as Dictionary).get("target", ""))
			var delta := int((entry as Dictionary).get("delta", 1)) if (entry as Dictionary).get("delta") != null else 1
			match RewardTargets.kind_of(target):
				RewardTargets.BOOSTER:
					lines.append(Text.say("venue.effect_standing", {"name": str(DataDB.get_booster(target).get("name_en", target)),
						"delta": "%+d" % delta}))
				RewardTargets.STAGE_EFFECT:
					# The one-stage effects: energy (the Nap), the gaffe limit and the turns (the Speech Coach).
					match target.to_upper():
						"ENERGY": lines.append(Text.say("venue.effect_energy", {"delta": "%+d" % delta}))
						"GAFFE_CAP": lines.append(Text.say("venue.effect_gaffe_limit", {"delta": "%+d" % delta}))
						"TURNS": lines.append(Text.say("venue.effect_turns", {"delta": "%+d" % delta}))
	if awareness_delta != null and int(awareness_delta) != 0:
		lines.append(Text.say("venue.effect_awareness", {"delta": "%+d" % int(awareness_delta)}))
	return lines


## What an activity does to the alignment bars (its Bar Effects cell, 2026-12-24): {bar_id: points}.
static func _bar_effects(gs: Node, activity: Dictionary) -> Dictionary:
	var out := {}
	if activity.get("bar_effects") is Array:
		for entry: Dictionary in activity["bar_effects"]:
			if RunBars.is_running(str(entry["target"])):
				out[str(entry["target"])] = int(entry["delta"])
	return out


## What an activity will give if done now, as lines (its rewards, awareness and staff hours, the bonus included once earned).
static func activity_gives_lines(gs: Node, activity: Dictionary) -> Array[String]:
	var lines := activity_reward_lines(gs, activity.get("rewards"), activity.get("district_delta"))
	if str(activity.get("kind", "")) == "learn" and is_cool_off_lesson(activity):
		lines.append(Text.say("venue.effect_cool_off", {"amount": Levers.whole("cool_off_per_clean_turn")}))
	elif str(activity.get("kind", "")) == "learn":
		lines.append(Text.say("venue.effect_sense_2" if int(activity.get("condition_value", 1)) >= 2 else "venue.effect_sense_1"))
	if activity.get("or_xp") != null and not lines.is_empty():
		# Rewards or XP, one drawn: told as one line before it is done ("Gives one of: A and B, or XP +50").
		var first := lines[0] if lines.size() == 1 else Text.say("stage.and_two", {"a": lines[0], "b": lines[1]})
		return [Text.say("stage.gives_one_of", {"first": first, "second": Text.say("stage.or_xp", {"delta": "%+d" % int(activity["or_xp"])})})]
	for bar_id: String in _bar_effects(gs, activity):
		lines.append(RunBars.change_line(bar_id, int(_bar_effects(gs, activity)[bar_id])))
	var staff := VenueActivities.staff_hours(activity, activity_times_done(gs, str(activity.get("activity_id", ""))))
	if staff > 0:
		lines.append(Text.say("venue.effect_staff_hours", {"delta": "%+d" % staff}))
	return lines


## The next line at a venue, free of hours: {"ok", "number", "limit", "kind": "gossip", "watch", "hint" or "dry", "speaker", "text",
## "hint": {...}, "last": true when no line is left}. After the limit (or the set) one dry line is shown, once; {"ok": false} after it.
static func venue_hear_next(gs: Node, venue_id: String) -> Dictionary:
	var entry := venue_day(gs, venue_id)
	var activity := VenueRules.activity_of(DataDB.venue_activities, venue_id)
	var heard := int(entry["heard"])
	var next := VenueLines.next_dealt(entry["dealt"] as Array, heard, venue_limit(gs))
	if next.is_empty():
		if bool(entry["dry"]):
			return {"ok": false}
		var dry := VenueLines.dry_line(DataDB.venue_lines, venue_context(gs), VenueLines.seed_for(gs.run_seed, venue_today(gs), venue_id + "|dry"))
		entry["dry"] = true
		return {"ok": true, "number": heard, "limit": venue_limit(gs), "kind": "dry", "speaker": _venue_speaker(gs, dry.get("speaker"), venue_id, "dry"),
			"text": str(dry.get("text", Text.say("venue.nothing_new"))), "hint": {}, "last": true, "where": str(activity.get("pool", ""))}
	var row := VenueLines.find(DataDB.venue_lines, str(next["line_id"]))
	entry["heard"] = heard + 1
	var hint: Dictionary = next.get("hint", {})
	var text := str(row.get("text", ""))
	if not hint.is_empty():
		text = _hint_text(gs, hint)
		gs.held_tips = RhetoricTips.add(gs.held_tips, RhetoricTips.make(hint, str(activity.get("pool", "")), venue_today(gs)),
			int(DataDB.get_rule("tips_max_held", 10)))
	var raw_speaker: Variant = row.get("speaker")
	var unlocked_title := _line_heard(gs, row)
	return {"ok": true, "number": heard + 1, "limit": venue_limit(gs), "kind": "hint" if not hint.is_empty() else str(row.get("topic", "")),
		"speaker": _venue_speaker(gs, raw_speaker, venue_id, str(row.get("line_id", ""))), "text": text, "hint": hint, "unlocked": unlocked_title,
		# After the last dealt line the dry line follows (Keep listening stays live for it); with no dry line, this one is the last.
		"last": VenueLines.next_dealt(entry["dealt"] as Array, heard + 1, venue_limit(gs)).is_empty() \
			and VenueLines.dry_line(DataDB.venue_lines, venue_context(gs), 0).is_empty(), "where": str(activity.get("pool", ""))}


## Every way of hearing a line comes here (a venue's own set, a line overheard on the way in, Sit and Listen, a performer's line). A line marked
## Once is kept from coming back, and a line may add a document to the Library (its Unlocks Doc, P18): returns that document's title, told
## once under the line, or "" when the line opens nothing or the page was found before. Until 2026-12-25 only a venue's own set opened pages.
static func _line_heard(gs: Node, line: Dictionary) -> String:
	if str(line.get("once", "")).strip_edges().to_upper() == "Y":
		gs.venue_heard_once[str(line.get("line_id", ""))] = true
	var unlocks: Variant = line.get("unlocks_doc")
	if unlocks == null or str(unlocks).strip_edges().is_empty() or not RunCodex.codex_find(gs, str(unlocks)):
		return ""
	return str(RunCodex._library_document(gs, str(unlocks)).get("title", ""))


## True when the venue's visit starts with a choice of seat and meal (it has Venue Choices seat rows).
static func venue_has_choices(gs: Node, venue_id: String) -> bool:
	return VenueChoices.has_choices(DataDB.venue_choices, venue_id)


## The three seats on offer this visit, from a seed of the run, the day, the venue and the lunches taken: the same three until one is taken.
static func seat_options(gs: Node, venue_id: String) -> Array:
	var pool := VenueChoices.rows_for(DataDB.venue_choices, venue_id, VenueChoices.SEAT)
	return VenueChoices.draw(pool, 3, hash("%d|%d|seats|%s|%d" % [gs.run_seed, venue_today(gs), venue_id, gs.venue_choice_rolls]))


static func meal_options(gs: Node, venue_id: String) -> Array:
	return VenueChoices.rows_for(DataDB.venue_choices, venue_id, VenueChoices.MEAL)


static func choice_row(gs: Node, choice_id: String) -> Dictionary:
	for row: Dictionary in DataDB.venue_choices:
		if str(row.get("choice_id", "")) == choice_id:
			return row
	return {}


static func _choice_party_name(gs: Node, row: Dictionary) -> String:
	var party_id: Variant = row.get("party")
	return "" if party_id == null else str(DataDB.get_party_by_id(str(party_id)).get("name", ""))


## A seat's or meal's name and blurb with its {party} filled in.
static func choice_name(gs: Node, row: Dictionary) -> String:
	return VenueChoices.display_name(str(row.get("name", "")), _choice_party_name(gs, row))


static func choice_blurb(gs: Node, row: Dictionary) -> String:
	return VenueChoices.display_name(str(row.get("blurb", "")), _choice_party_name(gs, row))


## What a choice gives for sure, as lines ("Frontier Party opinion of you +1", "XP +5", a standing change); [] for nothing.
static func choice_sure_lines(gs: Node, row: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	lines.append_array(activity_reward_lines(gs, row.get("rewards"), null))
	if row.get("party_opinion") != null and int(row["party_opinion"]) != 0:
		lines.append(Text.say("choice.opinion", {"party": _choice_party_name(gs, row), "delta": "%+d" % int(row["party_opinion"])}))
	if row.get("xp") != null and int(row["xp"]) != 0:
		lines.append(Text.say("choice.xp", {"delta": "%+d" % int(row["xp"])}))
	return lines


## "1 in 5: a rhetoric tip about one of their members" for a choice or activity that has an extra, "" otherwise. What it would give is
## told before it is chosen (the odds too), as the information standards ask.
static func chance_line(gs: Node, row: Dictionary) -> String:
	var items := _extra_lines(gs, row)
	if row.get("chance") == null or int(row["chance"]) < 1 or items.is_empty():
		return ""
	return Text.say("choice.chance", {"count": int(row["chance"]), "list": ", ".join(PackedStringArray(items))})


## The extra's parts as words. A pool of groups reads "A or B +1" because one of them gets it.
static func _extra_lines(gs: Node, row: Dictionary) -> Array[String]:
	var items: Array[String] = []
	var entries: Variant = row.get("extra_rewards")
	if entries is Array:
		for raw: Variant in entries as Array:
			var entry := raw as Dictionary
			var pool: Variant = entry.get("target_pool")
			if pool is Array and (pool as Array).size() > 1:
				var names: Array[String] = []
				for id: Variant in pool as Array:
					names.append(str(DataDB.get_booster(str(id)).get("name_en", id)))
				items.append(Text.say("venue.effect_standing", {"name": _names_or(gs, names), "delta": "%+d" % int(entry.get("delta", 1))}))
			else:
				var single := entry.duplicate()
				if pool is Array and not (pool as Array).is_empty():
					single["target"] = str((pool as Array)[0])
				items.append_array(activity_reward_lines(gs, [single], null))
	if row.get("extra_party_opinion") != null and int(row["extra_party_opinion"]) != 0:
		items.append(Text.say("choice.opinion", {"party": _choice_party_name(gs, row), "delta": "%+d" % int(row["extra_party_opinion"])}) \
			if not _choice_party_name(gs, row).is_empty() else Text.say("choice.opinion_random", {"delta": "%+d" % int(row["extra_party_opinion"])}))
	match str(row.get("extra_tip", "")) if row.get("extra_tip") != null else "":
		"stage": items.append(Text.say("choice.tip_stage"))
		"opponent": items.append(Text.say("choice.tip_opponent"))
	return items


## Sits at `seat_id`, eats `meal_id` and starts the visit (the hour is taken now, not before): each gives its sure reward and, on its chance, an
## extra. {"ok", "seat", "meal", "effects": [lines]}, or {"ok": false, "reason"} with nothing changed.
static func do_choice_visit(gs: Node, venue_id: String, seat_id: String, meal_id: String) -> Dictionary:
	var seat := choice_row(gs, seat_id)
	var meal := choice_row(gs, meal_id)
	var on_offer := seat_options(gs, venue_id).any(func(row: Dictionary) -> bool: return str(row.get("choice_id", "")) == seat_id)
	if seat.is_empty() or meal.is_empty() or not on_offer or str(meal.get("venue_id", "")) != venue_id or str(meal.get("step", "")) != VenueChoices.MEAL:
		return {"ok": false, "reason": Text.say("venue.coming_soon")}
	var visit := venue_visit(gs, venue_id)
	if not bool(visit["ok"]):
		return visit
	var effects: Array[String] = []
	var lunch: Variant = gs.venue_choice_rolls
	RunMeta._under_cause(gs, Text.say("record.cause_venue", {"activity": str(VenueRules.activity_of(DataDB.venue_activities, venue_id).get("name", venue_id))}),
		func() -> void:
			effects.append_array(_apply_choice(gs, seat, "%d|seat" % lunch))
			effects.append_array(_apply_choice(gs, meal, "%d|meal" % lunch)))
	gs.venue_choice_rolls += 1
	SaveManager.autosave()
	return {"ok": true, "seat": choice_name(gs, seat), "meal": choice_name(gs, meal), "effects": effects, "gifts": visit["gifts"]}


## One choice's sure reward and, if its chance comes up, its extra: the lines that say what landed.
static func _apply_choice(gs: Node, row: Dictionary, salt: String) -> Array[String]:
	var lines: Array[String] = []
	var seed_base := "%d|%d|choice|%s|%s" % [gs.run_seed, venue_today(gs), str(row.get("choice_id", "")), salt]
	lines.append_array(_give_activity_effects(gs, row.get("rewards"), null, 0))
	if row.get("party_opinion") != null and int(row["party_opinion"]) != 0:
		lines.append(_give_party_opinion(gs, _choice_party_name(gs, row), int(row["party_opinion"])))
	if row.get("xp") != null and int(row["xp"]) != 0:
		RunMeta._move_xp(gs, int(row["xp"]))
		lines.append(Text.say("choice.xp", {"delta": "%+d" % int(row["xp"])}))
	if VenueChoices.hits(row.get("chance"), hash(seed_base + "|roll")):
		lines.append_array(_give_activity_effects(gs, VenueChoices.settle_pools(row.get("extra_rewards"), hash(seed_base + "|pool")), null, 0))
		if row.get("extra_party_opinion") != null and int(row["extra_party_opinion"]) != 0:
			var party_name := _choice_party_name(gs, row)
			if party_name.is_empty():
				var parties := DataDB.parties
				var rng := RandomNumberGenerator.new()
				rng.seed = absi(hash(seed_base + "|party"))
				party_name = str((parties[rng.randi_range(0, parties.size() - 1)] as Dictionary).get("name", ""))
			lines.append(_give_party_opinion(gs, party_name, int(row["extra_party_opinion"])))
		match str(row.get("extra_tip", "")) if row.get("extra_tip") != null else "":
			"stage": lines.append_array(_give_choice_tip(gs, RhetoricTips.STAGE, "", hash(seed_base + "|tip")))
			"opponent": lines.append_array(_give_choice_tip(gs, RhetoricTips.OPPONENT, _choice_party_name(gs, row), hash(seed_base + "|tip")))
	return lines


## "A or B", "A, B, or C".
static func _names_or(gs: Node, names: Array[String]) -> String:
	if names.size() == 2:
		return Text.say("choice.or_two", {"first": names[0], "second": names[1]})
	return Text.say("choice.or_many", {"list": ", ".join(PackedStringArray(names.slice(0, names.size() - 1))), "last": names[names.size() - 1]})


## A party's opinion of the player moves by `delta` (the player's own party moves Party support); the line that says so.
static func _give_party_opinion(gs: Node, party_name: String, delta: int) -> String:
	RunParties.apply_floor_vote_favorability(gs, {party_name: delta}, gs._cause)
	return Text.say("choice.opinion", {"party": party_name, "delta": "%+d" % delta})


## A rhetoric tip held from the cafeteria: about a room on offer (with a Favored Suit) or about an opponent of `party_name`. [] when none fits.
static func _give_choice_tip(gs: Node, kind: String, party_name: String, seed_value: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(seed_value)
	var made := {}
	var line := ""
	if kind == RhetoricTips.STAGE:
		var seen := {}
		var rooms: Array = []
		for room: Dictionary in desk_rooms(gs):
			if not seen.has(str(room["stage_id"])):
				seen[str(room["stage_id"])] = true
				rooms.append(room)
		if rooms.is_empty():
			return []
		var room: Dictionary = rooms[rng.randi_range(0, rooms.size() - 1)]
		var suit := str(DataDB.get_stage(str(room["stage_id"])).get("favored_suit", ""))
		made = {"kind": RhetoricTips.STAGE, "target": str(room["stage_id"]), "suit": suit}
		line = Text.say("choice.tip_stage_line", {"stage": str(room["stage"]), "phrase": VenueViews.rhetoric_phrase(suit)})
	else:
		var people: Array = []
		for person: Dictionary in (tip_targets(gs).get(RhetoricTips.OPPONENT, []) as Array):
			if PartyDisplay.party_name(DataDB.get_opponent(str(person["id"]))) == party_name:
				people.append(person)
		if people.is_empty():
			return []
		var person: Dictionary = people[rng.randi_range(0, people.size() - 1)]
		made = {"kind": RhetoricTips.OPPONENT, "target": str(person["id"]), "suit": str(person["suit"])}
		line = Text.say("choice.tip_opponent_line", {"name": str(DataDB.get_opponent(str(person["id"])).get("name", "")),
			"phrase": VenueViews.rhetoric_phrase(str(person["suit"]))})
	gs.held_tips = RhetoricTips.add(gs.held_tips, RhetoricTips.make(made, "cafeteria", venue_today(gs)), int(DataDB.get_rule("tips_max_held", 10)))
	tips_held(gs)
	return [line]


## Counts a move to a place (`screen` is "" or "tracks") and, when a line is due, returns it: {"line": the row, "speaker": the speaker ID or "",
## "text", "unlocked": the title of a Library page it opened, or ""}; {} when no line comes up. The wait is the Balance pace (or the place's own) with its wobble, seeded by the run and the number of
## lines so far, so a reload never changes it. A place with no fitting line keeps counting until one fits.
static func overheard_on_move(gs: Node, venue_id: String, screen: String = "") -> Dictionary:
	var venue := venue_row(gs, venue_id)
	if venue.is_empty():
		return {}
	gs.overheard_moves += 1
	var every := OverheardLines.pace(venue, int(DataDB.get_balance("overheard_every", 6)))
	var wobble := int(DataDB.get_balance("overheard_wobble", 2))
	if not OverheardLines.due(gs.overheard_moves, every, wobble, hash("%d|overheard|%d" % [gs.run_seed, gs.overheard_fired])):
		return {}
	var line := OverheardLines.pick(DataDB.venue_lines, venue, screen, venue_context(gs), gs.overheard_recent, int(DataDB.get_balance("overheard_specific_boost", 5)),
		hash("%d|overheard-line|%d" % [gs.run_seed, gs.overheard_fired]), func(line: Dictionary) -> bool: return _line_speaker_about(gs, line))
	if line.is_empty():
		return {}
	gs.overheard_moves = 0
	gs.overheard_fired += 1
	gs.overheard_recent = OverheardLines.with_recent(gs.overheard_recent, str(line.get("line_id", "")), int(DataDB.get_balance("overheard_no_repeat", 4)))
	var raw_speaker: Variant = line.get("speaker")
	return {"line": line, "speaker": _venue_speaker(gs, raw_speaker, venue_id, "overheard|%d" % gs.overheard_fired), "text": str(line.get("text", "")),
		"unlocked": _line_heard(gs, line)}


## A venue line's speaker ID: the row's own, or, for the word `area`, someone from the venue's pool (its zone's people plus the VEN people
## whose Site names it), picked from a seed so a reload never reshuffles ("" when the pool is empty: the line is then narration).
static func _venue_speaker(gs: Node, raw: Variant, venue_id: String, salt: String) -> String:
	var id := "" if raw == null else str(raw)
	var seed_value := VenueLines.seed_for(gs.run_seed, venue_today(gs), "%s|speaker|%s" % [venue_id, salt])
	if id.contains("|"):
		# "VEN04|VEN05": whichever is about today (both when both are).
		var about := _speakers_about(gs, id)
		return "" if about.is_empty() else about[absi(seed_value) % about.size()]
	if id != AreaCharacters.ANY:
		return id
	# Someone from the place's pool who is about today (VEN04 and VEN05 only on their days and months).
	var pool := AreaCharacters.pool_present(DataDB.area_characters, venue_row(gs, venue_id), weekday_today(gs), gs.current_month())
	return AreaCharacters.pick(pool, seed_value)


## The sentence of a dealt hint: its Text row with the stage's or the person's name filled in.
static func _hint_text(gs: Node, hint: Dictionary) -> String:
	var target := str(hint.get("target", ""))
	if str(hint.get("kind", "")) == RhetoricTips.STAGE:
		return Text.say(str(hint.get("text_key", "")), {"stage": str(DataDB.get_stage(target).get("name_en", target))})
	return Text.say(str(hint.get("text_key", "")), {"name": str(DataDB.get_opponent(target).get("name", target))})


## The rhetoric tips still held today (expired ones are dropped).
static func tips_held(gs: Node) -> Array:
	gs.held_tips = RhetoricTips.unexpired(gs.held_tips, venue_today(gs), int(DataDB.get_rule("tips_days", 14)))
	gs.room_files = Codex.pruned(gs.room_files, gs.held_tips)   # a Room file goes the day its tip does
	return gs.held_tips


static func tip_days_left(gs: Node, tip: Dictionary) -> int:
	return RhetoricTips.days_left(tip, venue_today(gs), int(DataDB.get_rule("tips_days", 14)))

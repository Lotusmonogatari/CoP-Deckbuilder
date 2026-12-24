class_name InternationalModel
extends RefCounted
## What the International page shows (2026-12-24, from Cameron's mock-up): plain data from the run, no nodes. InternationalView draws it.


## The active bars, in the workbook's order. A country prepared for later is not shown.
static func bar_ids() -> Array[String]:
	var ids: Array[String] = []
	for bar: Dictionary in DataDB.bars:
		if AlignmentBars.is_active(bar):
			ids.append(str(bar["bar_id"]))
	return ids


## Everything about one bar: { bar_id, name, country, city, value, band, open, bands, goal, in_range, need, pay, drift, history, goals }.
## `goal` is the player's own party's row ({} when it wants nothing); `need` the points to its range (0 inside it, below 0 when the bar
## stands too high); `pay` what the bar pays each week inside the range.
static func bar(bar_id: String) -> Dictionary:
	var gs := GameState
	var row := AlignmentBars.find(DataDB.bars, bar_id)
	var value := RunBars.value_of(gs, bar_id)
	var goal := party_goal(bar_id)
	var history := RunBars.history_of(gs, bar_id)
	return {
		"bar_id": bar_id, "name": str(row.get("name", "")), "country": str(row.get("country", "")), "city": city_of(bar_id),
		"min": int(row.get("min", 0)), "max": int(row.get("max", 100)), "value": value, "band": RunBars.band_of(gs, bar_id), "open": RunBars.is_open(gs, bar_id),
		"bands": AlignmentBars.bands_of(DataDB.bar_bands, row), "goal": goal, "in_range": not goal.is_empty() and AlignmentBars.in_range(goal, value),
		"need": need(goal, value), "pay": goal_pay(goal), "history": history,
	}


## Points the bar must move to reach a goal's range: above 0 to rise, below 0 to fall, 0 inside it.
static func need(goal: Dictionary, value: int) -> int:
	if goal.is_empty():
		return 0
	return maxi(int(goal["min"]) - value, 0) + mini(int(goal["max"]) - value, 0)


static func party_goal(bar_id: String) -> Dictionary:
	var own := RunParties.own_party_id(GameState)
	for goal: Dictionary in DataDB.bar_goals:
		if str(goal["bar_id"]) == bar_id and str(goal["who"]) == own:
			return goal
	return {}


## What one goal pays each week: { party, funds, organizations: { id: points } }.
static func goal_pay(goal: Dictionary) -> Dictionary:
	var organizations := {}
	for reward: Variant in (goal["rewards"] if goal.get("rewards") is Array else []):
		organizations[str((reward as Dictionary)["target"])] = SafeNum.to_int((reward as Dictionary).get("delta"))
	return {"party": SafeNum.to_int(goal.get("party_support")), "funds": SafeNum.to_int(goal.get("funds")), "organizations": organizations}


## Who wants what of a bar, by kind (AlignmentBars.PARTY or ORGANIZATION): [ { id, name, min, max, in_range, own } ], lowest range first.
static func wishes(bar_id: String, kind: String) -> Array[Dictionary]:
	var value := RunBars.value_of(GameState, bar_id)
	var own := RunParties.own_party_id(GameState)
	var out: Array[Dictionary] = []
	for goal: Dictionary in DataDB.bar_goals:
		if str(goal["bar_id"]) != bar_id or str(goal["kind"]) != kind:
			continue
		var id := str(goal["who"])
		out.append({"id": id, "name": _name_of(id, kind), "min": int(goal["min"]), "max": int(goal["max"]), "in_range": AlignmentBars.in_range(goal, value), "own": id == own})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["min"] < b["min"] or (a["min"] == b["min"] and a["max"] < b["max"]))
	return out


static func _name_of(id: String, kind: String) -> String:
	if kind == AlignmentBars.ORGANIZATION:
		return str(DataDB.get_booster(id).get("name_en", id))
	for party: Dictionary in DataDB.parties:
		if str(party.get("party_id", "")) == id:
			return str(party.get("name", id))
	return id


## The region whose landing starts this bar ("" when none does).
static func region_of(bar_id: String) -> String:
	for row: Dictionary in DataDB.region_bars:
		if str(row.get("bar_id", "")) == bar_id:
			return str(row.get("region_id", ""))
	return ""


## One past change as a sentence's parts: { text, change }.
static func history_line(entry: Dictionary) -> Dictionary:
	var reason := Text.say("bars.why_drift")
	match str(entry["why"]):
		RunBars.WHY_MOMENT: reason = NewWeekReportView.moment_title(str(entry["id"]))
		RunBars.WHY_VENUE: reason = str(RunVenues.venue_activity(GameState, str(entry["id"])).get("name", ""))
		RunBars.WHY_EVENT: reason = str(RunScenes.get_event(GameState, str(entry["id"])).get("title", ""))
		RunBars.WHY_TOPIC: reason = Text.say("bars.why_topic", {"topic": str(DataDB.get_subject(str(entry["id"])).get("bill_name", ""))})
	return {"text": reason, "change": int(entry["change"]), "value": int(entry["value"])}


## The latest international news on a bar: { text, change }, or {} before the first.
static func latest_moment(bar_id: String) -> Dictionary:
	for entry: Dictionary in RunBars.history_of(GameState, bar_id):
		if str(entry["why"]) != RunBars.WHY_MOMENT:
			continue
		for line: Dictionary in DataDB.office_ticker:
			if str(line.get("condition_type", "")) == "news" and str(line.get("condition_target", "")) == str(entry["id"]):
				return {"text": str(line["text_en"]), "change": int(entry["change"])}
	return {}


## The city whose landing opens this bar.
static func city_of(bar_id: String) -> String:
	for link: Dictionary in DataDB.region_bars:
		if str(link["bar_id"]) == bar_id:
			for region: Dictionary in DataDB.regions:
				if str(region["region_id"]) == str(link["region_id"]):
					return str(region["city"])
	return ""


## The briefing's lines for a level about another country: how far winning every room moves its bar, for each side.
static func briefing_lines(level: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var for_it := RunBars.level_effects(GameState, level, "Support")
	var against := RunBars.level_effects(GameState, level, "Oppose")
	for bar_id: String in for_it:
		lines.append(Text.say("briefing.bar_effect", {"bar": str(AlignmentBars.find(DataDB.bars, bar_id).get("name", bar_id)),
			"support": "%+d" % int(for_it[bar_id]), "oppose": "%+d" % int(against.get(bar_id, 0))}))
	return lines

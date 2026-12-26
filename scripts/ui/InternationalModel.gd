class_name InternationalModel
extends RefCounted
## What the International page shows (2026-12-24, from Cameron's mock-up): plain data from the run, no nodes. InternationalView draws it.


## The active bars, in the workbook's order. A country prepared for later is not shown.
static func bar_ids() -> Array[String]:
	return RunBars.running_ids()


## Everything about one bar: { bar_id, name, country, city, value, band, visited, bands, goal, in_range, need, pay, drift, history, goals }.
## `goal` is the player's own party's row ({} when it wants nothing); `need` the points to its range (0 inside it, below 0 when the bar
## stands too high); `pay` what the bar pays each week inside the range.
static func bar(bar_id: String) -> Dictionary:
	var gs := GameState
	var row := AlignmentBars.find(DataDB.bars, bar_id)
	var value := RunBars.value_of(gs, bar_id)
	var goal := party_goal(bar_id)
	var history := RunBars.history_of(gs, bar_id)
	return {
		"bar_id": bar_id, "name": str(row.get("name", "")), "country": str(row.get("country", "")), "city": RunBars.city_of(bar_id),
		"min": int(row.get("min", 0)), "max": int(row.get("max", 100)), "value": value, "band": RunBars.band_of(gs, bar_id), "visited": RunBars.is_visited(gs, bar_id),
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


## The region whose first visit makes this bar pay ("" when none does).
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
		RunBars.WHY_LAW: reason = Text.say("bars.why_law", {"bill": str(DataDB.get_bill(str(entry["id"])).get("bill_name", ""))})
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


## What a level does to other countries' bars, for the briefing's card: [ { "id": bar, "values": [ [when, points], ... ] } ]. A topic
## moves them by the side argued (every room won); a bill by whether it passes.
static func briefing_countries(level: Dictionary) -> Array[Dictionary]:
	var bill_id := str(DataDB.get_floor_vote(str(level.get("level_id", ""))).get("bill_id", ""))
	var sides: Array = [["briefing.if_support", RunBars.level_effects(GameState, level, "Support")],
		["briefing.if_oppose", RunBars.level_effects(GameState, level, "Oppose")]]
	for passed: bool in ([] if bill_id.is_empty() else [true, false]):
		var moved := {}
		for chip: Dictionary in StatuteBook.bar_chips(DataDB.law_effects, bill_id, passed):
			moved[chip["id"]] = int(moved.get(chip["id"], 0)) + int(chip["delta"])
		sides.append(["extreme.if_passed" if passed else "extreme.if_failed", moved])
	var rows: Array[Dictionary] = []
	for bar_id: String in bar_ids():
		var values: Array = []
		for side: Array in sides:
			if int((side[1] as Dictionary).get(bar_id, 0)) != 0:
				values.append([Text.say(str(side[0])), int(side[1][bar_id])])
		if not values.is_empty():
			rows.append({"id": bar_id, "values": values})
	return rows


## What else the briefing says about them, in words: a home topic that has already counted, and a bill at a bar's extreme.
static func briefing_lines(level: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	for bar_id: String in RunBars.counted_bars(GameState, level):
		lines.append(Text.say("briefing.bar_counted", {"bar": str(AlignmentBars.find(DataDB.bars, bar_id).get("name", bar_id))}))
	var bill := DataDB.get_floor_vote(str(level.get("level_id", "")))
	if not bill.is_empty():
		lines.append_array(RunExtremes.stakes(str(bill["bill_id"])))
	return lines


## What waits at each end of a bar, lowest first: [ { "band", "min", "max", "lines": [sentences], "in_force" } ]. [] while its content is not in.
static func extremes(bar_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in RunExtremes.rows_of(bar_id):
		var band := RunExtremes.band_of(row)
		out.append({"band": str(row["band"]), "min": int(band["min"]), "max": int(band["max"]), "lines": _extreme_lines(row, band),
			"in_force": BarExtremes.in_force(row, GameState.statute_book)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["min"]) < int(b["min"]))
	return out


static func _extreme_lines(row: Dictionary, band: Dictionary) -> Array[String]:
	var words := {"topic": str(DataDB.get_subject(str(row["topic_id"])).get("bill_name", "")), "bill": RunExtremes.bill_name(row)}
	if BarExtremes.in_force(row, GameState.statute_book):
		var lines: Array[String] = [Text.say("bars.extreme_law", words)]
		if BarExtremes.donors_pay(row, GameState.statute_book):
			lines.append(Text.say("bars.extreme_donors", RunExtremes.donor_words(row)))
		lines.append(Text.say("bars.extreme_motion_waiting" if RunExtremes.is_waiting(GameState, row, BarExtremes.OVERTURN) else "bars.extreme_overturn",
			{"value": SafeNum.to_int(row.get("overturned_at"))}))
		return lines
	if RunExtremes.is_taken(GameState, row):
		return [Text.say("bars.extreme_open", words)]
	if RunExtremes.is_waiting(GameState, row, BarExtremes.FOLDER):
		return [Text.say("bars.extreme_waiting", words)]
	return [Text.say("bars.extreme_opens", words)]


## The extreme this bar is close to and has not dealt with yet: { "band", "points" }, or {} when none is within the warning distance.
static func near_extreme(bar_id: String) -> Dictionary:
	for row: Dictionary in RunExtremes.rows_of(bar_id):
		var points := BarExtremes.points_away(RunExtremes.band_of(row), RunBars.value_of(GameState, bar_id))
		if points > 0 and points <= Levers.whole("bar_extreme_warning_points") and not RunExtremes.is_taken(GameState, row) \
				and not BarExtremes.in_force(row, GameState.statute_book):
			return {"band": str(row["band"]), "points": points}
	return {}

class_name RunExtremes
extends RefCounted
## The run's side of the bars' extremes (2026-12-24, Cameron; the rules are in BarExtremes): notes when a bar enters one, holds the line of
## folders and emergency motions, does what the bills do once decided, and pays the donor groups.
## Every function takes `gs`, the GameState autoload, which owns the saved field:
##   bar_extremes: { "queue": [ { "key", "kind" } ], "last": { key: the week its folder was last answered }, "folder_week": the week the
##                   last folder of any country was answered }; {} until something happens
## Whether an offer was taken up is not kept twice: it was, when its bill level has been discovered.


static func rows() -> Array[Dictionary]:
	return BarExtremes.active(DataDB.bar_extremes)


static func rows_of(bar_id: String) -> Array[Dictionary]:
	return rows().filter(func(row: Dictionary) -> bool: return str(row["bar_id"]) == bar_id)


static func band_of(row: Dictionary) -> Dictionary:
	return BarExtremes.band_of(row, DataDB.bar_bands, AlignmentBars.find(DataDB.bars, str(row["bar_id"])))


## The row's topic level and bill level, in that order.
static func levels_of(row: Dictionary) -> Array[String]:
	var found: Array[String] = ["", ""]
	for level: Dictionary in DataDB.levels:
		if level.get("topic") != null and str(level["topic"]) == str(row.get("topic_id", "")):
			found[0] = str(level["level_id"])
		for n in range(1, 11):
			if str(level.get("stage_%d" % n, "")) == str(row.get("bill_id", "")):
				found[1] = str(level["level_id"])
	return found.filter(func(id: String) -> bool: return not id.is_empty())


## True once the player has taken up the question: its levels are open.
static func is_taken(gs: Node, row: Dictionary) -> bool:
	return levels_of(row).any(func(id: String) -> bool: return gs.discovered_levels.has(id))


static func is_waiting(gs: Node, row: Dictionary, kind: String) -> bool:
	return (_kept(gs)["queue"] as Array).any(func(entry: Dictionary) -> bool:
		return str(entry["key"]) == BarExtremes.key_of(row) and str(entry["kind"]) == kind)


## True while a law holds the bar: it no longer drifts from week to week. Rooms, answers, activities and news still move it.
static func drift_stopped(gs: Node, bar_id: String) -> bool:
	return rows_of(bar_id).any(func(row: Dictionary) -> bool: return BarExtremes.in_force(row, gs.statute_book))


# --- A bar moves ------------------------------------------------------------------------------------------------------------------

## Called by RunBars.move for every change: a bar that enters an extreme brings its folder; one that comes back to the middle brings the
## motion to overturn the law passed there.
static func on_moved(gs: Node, bar_id: String, before: int, after: int) -> void:
	for row: Dictionary in rows_of(bar_id):
		var band := band_of(row)
		if BarExtremes.entered(band, before, after):
			_offer_folder(gs, row)
		if BarExtremes.in_force(row, gs.statute_book) and BarExtremes.came_back(band, SafeNum.to_int(row.get("overturned_at")), before, after):
			_table_motion(gs, row)


## At a week's end: a bar standing in an extreme whose folder has never come gets it (an older save, or a country whose content was just added).
static func catch_up(gs: Node) -> void:
	for row: Dictionary in rows():
		var last: Dictionary = _kept(gs)["last"]
		if not last.has(BarExtremes.key_of(row)) and AlignmentBars.in_range(band_of(row), RunBars.value_of(gs, str(row["bar_id"]))):
			_offer_folder(gs, row)


static func _offer_folder(gs: Node, row: Dictionary) -> void:
	var kept := _kept(gs)
	var key := BarExtremes.key_of(row)
	if is_waiting(gs, row, BarExtremes.FOLDER) or is_taken(gs, row) or BarExtremes.in_force(row, gs.statute_book):
		return
	# A folder left closed does not come back at once when the bar hovers at the edge of the range.
	if (kept["last"] as Dictionary).has(key) and _week(gs) - int(kept["last"][key]) < Levers.whole("bar_folder_gap_weeks"):
		return
	_forget_scenes(gs, str(row["folder_event_id"]), str(row["bill_id"]))
	(kept["queue"] as Array).append({"key": key, "kind": BarExtremes.FOLDER})


static func _table_motion(gs: Node, row: Dictionary) -> void:
	var opening := RunScenes.decision_scene_of(gs, str(row["overturn_event_id"]))
	if is_waiting(gs, row, BarExtremes.OVERTURN) or gs.decision_log.has(str(opening.get("scene_id", ""))):
		return   # tabled already, and not voted on yet
	(_kept(gs)["queue"] as Array).append({"key": BarExtremes.key_of(row), "kind": BarExtremes.OVERTURN})


# --- The scenes -------------------------------------------------------------------------------------------------------------------

## The folder or the announcement that opens by itself now, as an Event ID; "" when none waits. On a trip they wait for the player.
static func due_event(gs: Node) -> String:
	var kept := _kept(gs)
	var entry := BarExtremes.next_in_line(kept["queue"], int(kept["folder_week"]), _week(gs))
	var row := BarExtremes.by_key(rows(), str(entry.get("key", "")))
	if row.is_empty():
		return ""
	var event_id := str(row["folder_event_id" if str(entry["kind"]) == BarExtremes.FOLDER else "overturn_event_id"])
	var event := RunScenes.get_event(gs, event_id)
	return event_id if not event.is_empty() and RunTrips.can_reach(gs, RunEvents.event_office(gs, event)) else ""


## A scene has been answered: if it was one of these, it leaves the line.
static func scene_answered(gs: Node, event_id: String) -> void:
	for column: String in ["folder_event_id", "overturn_event_id"]:
		var row := BarExtremes.by_cell(DataDB.bar_extremes, column, event_id)
		if row.is_empty():
			continue
		var kind := BarExtremes.FOLDER if column == "folder_event_id" else BarExtremes.OVERTURN
		var kept := _kept(gs)
		kept["queue"] = (kept["queue"] as Array).filter(func(entry: Dictionary) -> bool:
			return str(entry["key"]) != BarExtremes.key_of(row) or str(entry["kind"]) != kind)
		if kind == BarExtremes.FOLDER:
			kept["last"][BarExtremes.key_of(row)] = _week(gs)
			kept["folder_week"] = _week(gs)


## Lets a scene and everything that follows it happen again, with the scenes that wait on `bill_id`'s result and the bill's whip.
static func _forget_scenes(gs: Node, event_id: String, bill_id: String) -> void:
	var ids := DecisionScenes.family(DataDB.decision_scenes, str(RunScenes.decision_scene_of(gs, event_id).get("scene_id", "")))
	for scene: Dictionary in DataDB.decision_scenes:
		if str(LawGate.parse(scene.get("after_law")).get("bill", "")) == bill_id:
			ids.append(str(scene["scene_id"]))
	for id: String in ids:
		gs.decision_log.erase(id)
		gs.whip_picks.erase(id)
	gs.whip_locks.erase(bill_id)


# --- The votes --------------------------------------------------------------------------------------------------------------------

## A bill has been decided and written in the statute book. Returns the lines the vote's result shows.
static func on_law_decided(gs: Node, bill_id: String, passed: bool) -> Array[String]:
	var lines: Array[String] = []
	if not passed:
		return lines
	var row := BarExtremes.by_cell(DataDB.bar_extremes, "bill_id", bill_id)
	if not row.is_empty():
		# The motion that overturned this law's last passage may be needed again.
		_forget_scenes(gs, str(row["overturn_event_id"]), str(row["overturn_bill_id"]))
		StatuteBook.remove_bill(gs.statute_book, str(row["overturn_bill_id"]))
		lines.append(Text.say("extreme.drift_stopped", {"bar": bar_name(row)}))
		lines.append(Text.say("extreme.donors_start" if BarExtremes.donors_pay(row, gs.statute_book) else "extreme.donors_missed", donor_words(row)))
	var overturned := BarExtremes.by_cell(DataDB.bar_extremes, "overturn_bill_id", bill_id)
	if not overturned.is_empty() and BarExtremes.in_force(overturned, gs.statute_book):
		var paid := BarExtremes.donors_pay(overturned, gs.statute_book)
		_overturn(gs, overturned)
		lines.append(Text.say("extreme.overturned", {"bill": bill_name(overturned), "bar": bar_name(overturned)}))
		if paid:
			lines.append(Text.say("extreme.donors_stop", donor_words(overturned)))
	return lines


## The law ends: the bar drifts again and the donor group stops. The two extreme levels are held back until the bar reaches the extreme
## and a new folder is taken up; the country's other levels can be played again at once (Cameron, 2026-12-24).
static func _overturn(gs: Node, row: Dictionary) -> void:
	StatuteBook.overturn(gs.statute_book, str(row["bill_id"]), RunCampaign.campaign_today(gs))
	for level_id: String in levels_of(row):
		gs.discovered_levels.erase(level_id)
		gs.level_cleared_units.erase(level_id)
	(_kept(gs)["last"] as Dictionary).erase(BarExtremes.key_of(row))
	var city := RunBars.city_of(str(row["bar_id"]))
	for level: Dictionary in DataDB.levels:
		if str(level.get("location", "")) == city:
			gs.level_cleared_units.erase(str(level["level_id"]))


# --- The donor groups -------------------------------------------------------------------------------------------------------------

## A week ends: every donor group of this bar that has a law to thank the player for pays. Returns [ { "name", "funds", "campaign" } ].
static func pay_donors(gs: Node, bar_id: String) -> Array[Dictionary]:
	var paid: Array[Dictionary] = []
	for row: Dictionary in rows_of(bar_id):
		if not BarExtremes.donors_pay(row, gs.statute_book):
			continue
		var funds := SafeNum.to_int(row.get("weekly_funds"))
		var campaign := SafeNum.to_int(row.get("weekly_campaign_fund"))
		RunMeta._under_cause(gs, Text.say("record.cause_donor", {"group": str(row["donor_group"])}), func() -> void:
			RunMeta._apply_meta_reward(gs, "Funds", funds))
		gs.campaign_fund = int(CampaignOffice.fund_after_income(gs.campaign_fund, campaign)["fund"])
		paid.append({"name": str(row["donor_group"]), "funds": funds, "campaign": campaign})
	return paid


# --- Words ------------------------------------------------------------------------------------------------------------------------

static func bar_name(row: Dictionary) -> String:
	return str(AlignmentBars.find(DataDB.bars, str(row["bar_id"])).get("name", ""))


static func bill_name(row: Dictionary) -> String:
	return str(DataDB.get_bill(str(row["bill_id"])).get("bill_name", ""))


static func donor_words(row: Dictionary) -> Dictionary:
	return {"group": str(row["donor_group"]), "funds": SafeNum.to_int(row.get("weekly_funds")), "yen_campaign": SafeNum.to_int(row.get("weekly_campaign_fund"))}


## What the vote on `bill_id` does to the bars, said before it is held (the briefing and the vote screen); [] for a bill that moves none.
static func stakes(bill_id: String, amended: bool = false) -> Array[String]:
	var lines: Array[String] = []
	var row := BarExtremes.by_cell(DataDB.bar_extremes, "bill_id", bill_id)
	for passed: bool in [true, false]:
		var changes := PackedStringArray()
		for change: Dictionary in StatuteBook.bar_effects(DataDB.law_effects, bill_id, passed, RunAmendment.law_size(amended)):
			changes.append(RunBars.change_line(str(change["target"]), int(change["delta"])))
		if not changes.is_empty():
			lines.append(Text.say("extreme.if_passed" if passed else "extreme.if_failed", {"change": ", ".join(changes)}))
		if passed and not row.is_empty():
			lines.append(Text.say("extreme.stakes_drift", {"bar": bar_name(row)}))
			lines.append(Text.say("extreme.stakes_donors", donor_words(row)))
	var overturned := BarExtremes.by_cell(DataDB.bar_extremes, "overturn_bill_id", bill_id)
	if not overturned.is_empty():
		lines.append(Text.say("extreme.stakes_overturn", {"bill": bill_name(overturned), "bar": bar_name(overturned)}))
	return lines


## An emergency motion always carries (Cameron, 2026-12-24): nobody's standing with an organization can swing members on it.
static func is_motion(bill_id: String) -> bool:
	return not BarExtremes.by_cell(DataDB.bar_extremes, "overturn_bill_id", bill_id).is_empty()


static func _kept(gs: Node) -> Dictionary:
	if gs.bar_extremes.is_empty():
		gs.bar_extremes = {"queue": [], "last": {}, "folder_week": -1}
	return gs.bar_extremes


static func _week(gs: Node) -> int:
	return int(gs.calendar.get("week", 0))

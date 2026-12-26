class_name RunLastCall
extends RefCounted
## Last Call and the freeze (2026-12-26, Cameron). From the Banners date the player may push up to three bills; one that becomes law before the campaign
## opens counts double with the organizations that invite the player to their halls. While the player campaigns the Assembly is closed: no level built
## around a bill can begin, and one still running is set aside until after the election, keeping half its rooms.
## `gs.street` keeps {last_call: {cycle, picks, warned}, double: [bills], aside: {level_id: ...}, aside_told}.

const MOST_ROOMS := 10


# --- The list ---------------------------------------------------------------------------------------------------------------------------

## True from the Banners date to the day before the campaign opens, for a player who is standing.
static func season(gs: Node) -> bool:
	var info: Dictionary = gs.election_phase()
	return ElectionCycle.is_mustering(str(info["phase"])) and bool(info["player_runs"]) and RunCampaign.campaign_locked(gs).is_empty()


static func _call(gs: Node) -> Dictionary:
	var call := RunStreet._part(gs, "last_call")
	var cycle := str(gs.election_phase()["cycle_id"])
	if str(call.get("cycle", "")) != cycle:
		call.merge({"cycle": cycle, "picks": [], "warned": false}, true)
	return call


static func picks(gs: Node) -> Array:
	return _call(gs)["picks"]


## Why a bill cannot be pushed, or "".
static func pick_refusal(gs: Node, bill_id: String) -> String:
	if picks(gs).has(bill_id):
		return ""
	return Text.say("lastcall.refuse_full", {"count": Levers.whole("last_call_bills")}) if picks(gs).size() >= Levers.whole("last_call_bills") else ""


static func toggle(gs: Node, bill_id: String) -> void:
	var chosen := picks(gs)
	if chosen.has(bill_id):
		chosen.erase(bill_id)
	elif season(gs) and pick_refusal(gs, bill_id).is_empty():
		chosen.append(bill_id)


## The bills the player could still finish, the ones begun or promised first and then the shortest: [{bill_id, level, rooms, hours, begun, promised}].
static func bills(gs: Node) -> Array:
	var out: Array = []
	for level: Dictionary in RunCalendar.levels_on_offer(gs, true):
		var bill := DataDB.get_floor_vote(str(level.get("level_id", "")))
		if bill.is_empty():
			continue
		var id := str(bill["bill_id"])
		out.append({"bill_id": id, "level": level, "rooms": rooms_of(level), "hours": RunOffices.level_total_hours(gs, level),
			"begun": StatuteBook.has_bill(gs.statute_book, id), "promised": not RunPromises.vote_promises(gs, id).is_empty()})
	for id: String in aside(gs):
		var kept: Dictionary = aside(gs)[id]
		if not str(kept.get("bill_id", "")).is_empty():
			out.append({"bill_id": kept["bill_id"], "level": (kept["runner"] as Dictionary)["level"], "rooms": int(kept["of"]) - kept_rooms(kept), "hours": hours_left(gs, kept), "begun": true, "promised": false})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var one := int(a["begun"]) + int(a["promised"])
		var two := int(b["begun"]) + int(b["promised"])
		if one != two:
			return one > two
		return int(a["hours"]) < int(b["hours"]) if int(a["hours"]) != int(b["hours"]) else str(a["bill_id"]) < str(b["bill_id"]))
	return out


static func rooms_of(level: Dictionary) -> int:
	var count := 0
	for slot in range(1, MOST_ROOMS + 1):
		var raw: Variant = level.get("stage_%d" % slot)
		count += 0 if raw == null or str(raw) in ["", "N/A"] else 1
	return count


## The bills pushed that are not law yet: the ones that lapse when the campaign opens.
static func unfinished(gs: Node) -> Array:
	return picks(gs).filter(func(id: String) -> bool: return not (StatuteBook.has_bill(gs.statute_book, id) and _is_law(gs, id)))


static func _is_law(gs: Node, bill_id: String) -> bool:
	return StatuteBook.in_force(gs.statute_book).any(func(law: Dictionary) -> bool: return str(law["bill_id"]) == bill_id)


## True once, from two weeks before the campaign opens: the warning is due.
static func warning_due(gs: Node) -> bool:
	return season(gs) and not bool(_call(gs)["warned"]) and days_to_open(gs) <= Levers.whole("last_call_warning_days")


static func warned(gs: Node) -> void:
	_call(gs)["warned"] = true


static func open_day(gs: Node) -> int:
	return int(ElectionCycle.cycle_ahead(RunCampaign.campaign_today(gs), DataDB.election_cycles).get("open", 0))


static func days_to_open(gs: Node) -> int:
	return open_day(gs) - RunCampaign.campaign_today(gs)


## A vote is in the book: a pushed bill that passed in time counts double with every host from now on.
static func on_law(gs: Node, law: Dictionary) -> void:
	var id := str(law.get("bill_id", ""))
	if bool(law.get("passed", false)) and season(gs) and picks(gs).has(id) and not double_bills(gs).has(id):
		gs.street["double"] = double_bills(gs) + [id]


static func double_bills(gs: Node) -> Array:
	return gs.street.get("double", [])


# --- The freeze -------------------------------------------------------------------------------------------------------------------------

## True for a level that ends in a vote on a bill. A vote that a scene called is not one: it was already on the order paper.
static func is_bill_level(level: Dictionary) -> bool:
	if DecisionScenes.is_ad_hoc_level_id(str(level.get("level_id", ""))):
		return false
	for slot in range(1, MOST_ROOMS + 1):
		var raw: Variant = level.get("stage_%d" % slot)
		if raw != null and BattleSetup._is_bill_id(str(raw)):
			return true
	return false


## Why a bill's level cannot begin during the campaign, or "".
static func refusal(gs: Node, level: Dictionary) -> String:
	return Text.say("lastcall.refuse_frozen") if is_bill_level(level) and RunStreet.campaigning(gs) else ""


static func aside(gs: Node) -> Dictionary:
	return RunStreet._part(gs, "aside")


## Between two rooms of a bill's level: when the campaign has opened, the level is put away whole and the player goes back to the Office.
static func set_aside_if_due(gs: Node) -> bool:
	if gs.level_runner == null or gs.level_runner.is_finished() or refusal(gs, gs.level_runner.level).is_empty():
		return false
	var level_id := str(gs.level_runner.level.get("level_id", ""))
	var patron: Dictionary = gs.patron_runtime.duplicate(true)
	var asked := str(patron.get("patron_bill_id", ""))
	var request: Dictionary = (gs.patron_requests.get(asked, {}) as Dictionary).duplicate(true)
	aside(gs)[level_id] = {"runner": gs.level_runner.snapshot(), "done": gs.level_runner.index, "of": gs.level_runner.stages.size(), "patron": patron,
		"bill_id": str(RunStance.level_bill(gs).get("bill_id", "")), "stance": gs.bill_stance.duplicate(true), "assist": gs.bill_assist.duplicate(true),
		"amendment": gs.bill_amendment.duplicate(true), "visits": gs.level_visits.duplicate(true)}
	RunLevel.abandon_level(gs)
	if not request.is_empty():
		gs.patron_requests[asked] = request   # the sponsor waits for the election too
	gs.street["aside_told"] = level_id
	SaveManager.autosave(true)
	return true


## How many of the rooms already done still count when a level is taken up again: half, rounded up.
static func kept_rooms(kept: Dictionary) -> int:
	return ceili(float(kept["done"]) * Levers.num("last_call_kept_percent") / 100.0)


static func hours_left(gs: Node, kept: Dictionary) -> int:
	var total := 0
	var stages: Array = ((kept["runner"] as Dictionary)["level"] as Dictionary)["stages"]
	for i in range(kept_rooms(kept), stages.size()):
		total += TimeClock.units_for_stage(stages[i])
	return total


## Why a level that was set aside cannot be taken up now, or "".
static func resume_refusal(gs: Node, level_id: String) -> String:
	if RunStreet.campaigning(gs):
		return Text.say("lastcall.refuse_frozen")
	var kept: Dictionary = aside(gs)[level_id]
	var level: Dictionary = (kept["runner"] as Dictionary)["level"]
	var elsewhere := RunOffices.level_office_refusal(gs, level)
	if not elsewhere.is_empty():
		return elsewhere
	match WeekCalendar.level_refusal(gs.calendar, RunCalendar.calendar_config(gs), hours_left(gs, kept), false):
		WeekCalendar.REFUSE_WEEK_OVER: return Text.say("calendar.refuse_week_over")
		WeekCalendar.REFUSE_NOT_WEEKEND: return Text.say("calendar.refuse_not_weekend")
		WeekCalendar.REFUSE_TOO_LONG: return Text.say("calendar.refuse_too_long")
	return ""


## Takes the level up again where half its rooms leave it. False, changing nothing, when it cannot be.
static func resume(gs: Node, level_id: String) -> bool:
	if RunLevel.is_in_level(gs) or not aside(gs).has(level_id) or not resume_refusal(gs, level_id).is_empty():
		return false
	var kept: Dictionary = aside(gs)[level_id]
	var runner := LevelRunner.restored(kept["runner"])
	if runner == null:
		aside(gs).erase(level_id)
		return false
	runner.index = kept_rooms(kept)
	for seq: Variant in runner.results.keys():
		if int(seq) > runner.index:
			runner.results.erase(seq)
	RunLevel.begin_level(gs, runner)
	gs.bill_stance = kept["stance"]
	gs.bill_assist = kept["assist"]
	gs.bill_amendment = kept["amendment"]
	gs.level_visits = kept["visits"]
	gs.patron_runtime = kept["patron"]
	if (kept["patron"] as Dictionary).get("level") is Dictionary:
		DataDB.register_runtime_level(kept["patron"]["level"])
	aside(gs).erase(level_id)
	SaveManager.autosave(true)
	return true

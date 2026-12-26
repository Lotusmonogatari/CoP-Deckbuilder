class_name RunStreet
extends RefCounted
## The street campaign on the run (2026-12-26, Cameron): the six areas of the player's district, how warm each is, what warmed it, and the Momentum
## they give The Count. `gs.street` keeps, for the campaign in progress, {cycle, warmth: {area: {value, day}}, log: {area: {cause: times}}} and, all
## year, {saved: {area: warmth stored for the next campaign}}. The rules are AreaWarmth and ElectionOutcome; the areas are the Drive Areas tab.

## What warmed an area, as The Count tells it.
const CAUSE_DRIVE := "drive"
const CAUSE_STAND := "stand"
const CAUSE_ACTION := "action"
const CAUSE_HALL := "hall"
const CAUSE_PLEDGE := "pledge"


## The player's six areas, in the order of the tab.
static func areas(gs: Node) -> Array:
	return DataDB.drive_areas.filter(func(a: Dictionary) -> bool: return str(a.get("protagonist", "")) == str(gs.protagonist_id))


static func area(area_id: String) -> Dictionary:
	for entry: Dictionary in DataDB.drive_areas:
		if str(entry.get("area_id", "")) == area_id:
			return entry
	return {}


static func site(site_id: String) -> Dictionary:
	for entry: Dictionary in DataDB.drive_sites:
		if str(entry.get("site_id", "")) == site_id:
			return entry
	return {}


## True from Campaign Open to Election Day while the player is a candidate: the days the areas' warmth moves.
static func campaigning(gs: Node) -> bool:
	return ElectionCycle.is_campaign(str(gs.election_phase()["phase"])) and RunCampaign.campaign_locked(gs).is_empty()


static func _part(gs: Node, key: String) -> Dictionary:
	if not gs.street.has(key):
		gs.street[key] = {}
	return gs.street[key]


## Opens the areas for a cycle's campaign, once: each starts at its own warmth plus what was stored for it since the last election.
static func open_cycle(gs: Node, cycle: Dictionary) -> void:
	if str(gs.street.get("cycle", "")) == str(cycle["id"]):
		return
	gs.street["cycle"] = str(cycle["id"])
	gs.street["warmth"] = {}
	gs.street["log"] = {}
	var stored := _part(gs, "saved")
	for entry: Dictionary in areas(gs):
		var id := str(entry["area_id"])
		gs.street["warmth"][id] = {"value": clampf(float(entry.get("starting_warmth", 0)) + float(stored.get(id, 0)) + RunHall.head_start(gs, id), 0.0, 100.0), "day": int(cycle["open"])}
	for id: String in RunHall.spend_head_starts(gs):
		note(gs, id, CAUSE_HALL)
	gs.street["saved"] = {}
	gs.street["extra"] = RunPledges.open_cycle(gs, str(cycle["id"]))


static func _ready_for_today(gs: Node) -> bool:
	if not campaigning(gs):
		return false
	open_cycle(gs, ElectionCycle.cycle_ahead(RunCampaign.campaign_today(gs), DataDB.election_cycles))
	return true


## An area's warmth on a day (today by default): 0 to 100. Outside a campaign it is what the next one would start with.
static func warmth(gs: Node, area_id: String, on_day: int = -1) -> float:
	var kept: Dictionary = (_part(gs, "warmth") as Dictionary).get(area_id, {})
	if (on_day < 0 and not _ready_for_today(gs)) or (kept.is_empty() and not campaigning(gs)):
		return clampf(float(area(area_id).get("starting_warmth", 0)) + float(_part(gs, "saved").get(area_id, 0)) + RunHall.head_start(gs, area_id), 0.0, 100.0)
	kept = gs.street["warmth"].get(area_id, {"value": 0.0, "day": 0})
	return AreaWarmth.now(float(kept["value"]), int(kept["day"]), on_day if on_day >= 0 else RunCampaign.campaign_today(gs))


## Warms (or cools) an area and remembers why. During a campaign it moves the area itself; between campaigns a little is stored for the next one,
## up to a limit. Returns what really moved.
static func warm(gs: Node, area_id: String, amount: float, cause: String) -> float:
	if area(area_id).is_empty():
		return 0.0
	if not _ready_for_today(gs):
		var stored := _part(gs, "saved")
		var before := float(stored.get(area_id, 0))
		stored[area_id] = clampf(before + amount, 0.0, Levers.num("street_offseason_max"))
		return float(stored[area_id]) - before
	var was := warmth(gs, area_id)
	gs.street["warmth"][area_id] = {"value": clampf(was + amount, 0.0, 100.0), "day": RunCampaign.campaign_today(gs)}
	note(gs, area_id, cause)
	return float(gs.street["warmth"][area_id]["value"]) - was


## The area least warm today.
static func coldest(gs: Node) -> String:
	var found := ""
	for entry: Dictionary in areas(gs):
		if found.is_empty() or warmth(gs, str(entry["area_id"])) < warmth(gs, found):
			found = str(entry["area_id"])
	return found


static func note(gs: Node, area_id: String, cause: String) -> void:
	var log := _part(gs, "log")
	if not log.has(area_id):
		log[area_id] = {}
	log[area_id][cause] = int((log[area_id] as Dictionary).get(cause, 0)) + 1


## What an area's cause of most weight was, and how often: {cause ("" when nobody came), times}. A drive counts before a stand, a stand before an action.
static func main_cause(gs: Node, area_id: String) -> Dictionary:
	var log: Dictionary = _part(gs, "log").get(area_id, {})
	for cause: String in [CAUSE_DRIVE, CAUSE_STAND, CAUSE_ACTION, CAUSE_PLEDGE, CAUSE_HALL]:
		if int(log.get(cause, 0)) > 0:
			return {"cause": cause, "times": int(log[cause])}
	return {"cause": "", "times": 0}


## Momentum beside the areas': the debate's points (RunDebate) and what became of the last campaign's pledges (RunPledges).
static func extra_momentum(gs: Node) -> int:
	return int(gs.street.get("extra", 0))


static func momentum(gs: Node, on_day: int = -1, no_show: int = 0) -> int:
	return AreaWarmth.momentum(areas(gs).map(func(a: Dictionary) -> float: return warmth(gs, str(a["area_id"]), on_day)), extra_momentum(gs) + no_show)


## What Election Day would decide if it were today (or on `on_day`): the ElectionOutcome record, with the areas as they report on the night.
static func count(gs: Node, cycle: Dictionary, on_day: int = -1) -> Dictionary:
	open_cycle(gs, cycle)
	var no_show := RunDebate.no_show(gs, cycle, on_day)
	var record := ElectionOutcome.resolve(str(cycle["id"]), RunCampaign.selection_of(gs, str(cycle["id"])), gs.election_strength, momentum(gs, on_day, no_show), RunRivals.standing(gs))
	record["areas"] = areas(gs).map(func(a: Dictionary) -> Dictionary:
		var id := str(a["area_id"])
		var band := AreaWarmth.band(warmth(gs, id, on_day))
		var why := main_cause(gs, id)
		return {"id": id, "band": band, "points": AreaWarmth.points(band), "cause": str(why["cause"]), "times": int(why["times"])})
	record["extra"] = extra_momentum(gs)
	record["no_show"] = no_show
	return record

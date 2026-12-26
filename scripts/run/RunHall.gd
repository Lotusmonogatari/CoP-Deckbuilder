class_name RunHall
extends RefCounted
## The hosted halls on the run (The Host Remembers, 2026-12-26, Cameron). Every few months, and more often while the parties muster, one of the
## organizations outside the party invites the player to its own hall: a short Town Hall that opens according to the laws they backed (HostMemory).
## Winning warms the area where the host is strongest at the start of the next campaign. None is held during the campaign itself.
## `gs.street.hall` keeps {next: day, count, host, until, used: [hosts], answered: {host: [bills]}, areas: {area: true}, result, told}.

const STAGE := "ST05"
const LEVEL_ID := DecisionScenes.AD_HOC_PREFIX + "hall_" + STAGE


static func _part(gs: Node) -> Dictionary:
	return RunStreet._part(gs, "hall")


## Everyone who may invite: every organization that is not part of a party.
static func hosts() -> Array:
	return DataDB.boosters.filter(func(b: Dictionary) -> bool: return str(b.get("tier", "")) != "Party").map(func(b: Dictionary) -> String: return str(b["booster_id"]))


## Moves the invitations to today: an old one lapses, a new one comes when its day is here.
static func tick(gs: Node) -> void:
	var hall := _part(gs)
	var today := RunCampaign.campaign_today(gs)
	var phase := str(gs.election_phase()["phase"])
	if ElectionCycle.is_campaign(phase) or not RunCampaign.campaign_locked(gs).is_empty():
		hall["host"] = ""
		return
	if not invitation(gs).is_empty() and today > int(hall["until"]):
		hall["host"] = ""
	var every := Levers.whole("hall_mustering_every_days") if ElectionCycle.is_mustering(phase) else Levers.whole("hall_every_days")
	if not hall.has("next"):
		hall["next"] = today + Levers.whole("hall_first_after_days")
	hall["next"] = mini(int(hall["next"]), today + every)
	if invitation(gs).is_empty() and today >= int(hall["next"]):
		hall["host"] = _draw_host(gs, hall)
		hall["until"] = today + Levers.whole("hall_open_days")
		hall["next"] = today + every
		hall["told"] = false


## The next host, by the run's own dice: nobody comes round again until every host has had a turn.
static func _draw_host(gs: Node, hall: Dictionary) -> String:
	hall["count"] = int(hall.get("count", 0)) + 1
	var used: Array = hall.get("used", [])
	var waiting := hosts().filter(func(id: String) -> bool: return not used.has(id))
	if waiting.is_empty():
		used = []
		waiting = hosts()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([gs.run_seed, "hall", hall["count"]])
	var host: String = waiting[rng.randi_range(0, waiting.size() - 1)]
	used.append(host)
	hall["used"] = used
	return host


## The host whose invitation is open, or "".
static func invitation(gs: Node) -> String:
	return str(_part(gs).get("host", ""))


## How the hall will open and why: HostMemory.recall's record.
static func terms(gs: Node, host: String) -> Dictionary:
	return HostMemory.recall(host, gs.statute_book, DataDB.law_effects, RunLastCall.double_bills(gs), (_part(gs).get("answered", {}) as Dictionary).get(host, []))


## The area where the host is strongest: the most sites it frequents, then the most of its people about.
static func home_area(gs: Node, host: String) -> String:
	var best := ""
	var most := -1
	for area: Dictionary in RunStreet.areas(gs):
		var weight := 0
		for id: String in area["sites"]:
			weight += 100 if (RunStreet.site(id).get("regulars", []) as Array).has(host) else 0
		for person: Dictionary in DataDB.visitors:
			weight += 1 if (area["pool"] as Array).has(str(person["visitor_id"])) and RunOuting.org_of(person) == host else 0
		if weight > most:
			most = weight
			best = str(area["area_id"])
	return best


## The invitation as a one-room level (the Town Hall room, changed as `dress` says), registered so the briefing and the runner find it.
static func level(gs: Node) -> Dictionary:
	var host := invitation(gs)
	if host.is_empty():
		return {}
	var record := terms(gs, host)
	var org := str(DataDB.get_booster(host).get("name_en", host))
	var row := {"level_id": LEVEL_ID, "description": Text.say("hall.level_name", {"org": org}), "tier": 0, "stage_1": STAGE, "event_only": "Yes", "location": "District",
		"weekend_ok": "Yes", "purpose": Text.say("hall.purpose", {"org": org}), "purpose_speaker": "District Representative",
		"hall": {"host": host, "start": record["start"], "hostile": record["hostile"], "bills": (record["laws"] as Array).map(func(l: Dictionary) -> String: return str(l["bill_id"]))}}
	DataDB.register_runtime_level(row)
	return row


## The Town Hall room as a host holds it: shorter, opening where the record puts the player; a hostile one is harder and pays more.
static func dress(stage: Dictionary, hall: Dictionary) -> void:
	stage["name_en"] = Text.say("hall.level_name", {"org": str(DataDB.get_booster(str(hall["host"])).get("name_en", ""))})
	stage["name_jp"] = ""
	stage["turn_limit"] = Levers.whole("hall_turns")
	stage["player_start"] = Levers.whole("hall_player_start") + int(hall["start"])
	if not bool(hall["hostile"]):
		return
	for key: String in ["win_delta_jiban", "win_delta_yen", "win_delta_reputation", "win_delta_xp"]:
		stage[key] = roundi(SafeNum.to_int(stage.get(key)) * Levers.num("hall_hostile_pay_percent") / 100.0)
	stage["opponents"] = (stage["opponents"] as Array).map(func(person: Dictionary) -> Dictionary:
		var out := person.duplicate()
		if person.get("intent_pattern") is Array:
			out["intent_pattern"] = HostMemory.harder(person["intent_pattern"], Levers.whole("hall_hostile_moves"))
		return out)


## The hall has begun: a mid-level save must be able to find the level again.
static func on_begin(gs: Node, level_row: Dictionary) -> void:
	if level_row.has("hall"):
		gs.scene_runtime = {"level": DataDB.get_level(LEVEL_ID)}


## The hall is over: the invitation is spent; a win warms the host's area, and a hostile host has now had its laws out with the player.
static func on_end(gs: Node, level_row: Dictionary, won: bool) -> void:
	if not level_row.has("hall"):
		return
	var held: Dictionary = level_row["hall"]
	var hall := _part(gs)
	var host := str(held["host"])
	hall["host"] = ""
	hall["result"] = {"host": host, "won": won, "hostile": bool(held["hostile"]), "area": home_area(gs, host) if won else ""}
	if not won:
		return
	if not hall.has("areas"):
		hall["areas"] = {}
	hall["areas"][home_area(gs, host)] = true
	if bool(held["hostile"]):
		if not hall.has("answered"):
			hall["answered"] = {}
		hall["answered"][host] = (hall["answered"].get(host, []) as Array) + (held["bills"] as Array)


## The warmth the halls won there give an area at the start of the next campaign.
static func head_start(gs: Node, area_id: String) -> float:
	return Levers.num("hall_area_warmth") if (_part(gs).get("areas", {}) as Dictionary).has(area_id) else 0.0


## The campaign has begun: the halls' warmth is given (RunStreet.open_cycle), so the next ones count for the election after.
static func spend_head_starts(gs: Node) -> Array:
	var given: Array = (_part(gs).get("areas", {}) as Dictionary).keys()
	_part(gs)["areas"] = {}
	return given


## What happened at the last hall, once: {} when it has been told.
static func take_result(gs: Node) -> Dictionary:
	var result: Dictionary = _part(gs).get("result", {})
	_part(gs).erase("result")
	return result

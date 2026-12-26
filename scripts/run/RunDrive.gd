class_name RunDrive
extends RefCounted
## Senkyokā Drive on the run (2026-12-26): which areas the van may drive, the route, what the staff know about it, and carrying the game's gifts back
## (RunOuting shares it out). Drives happen only during the campaign, one a day, in the middle of the day.

## The hour a drive goes out at, for the weather: the mildest one.
const TIME := "lunch"


static func hours_of(area_id: String) -> int:
	return int(RunStreet.area(area_id).get("hours", 1))


## Why the van cannot drive an area today, or "".
static func refusal(gs: Node, area_id: String) -> String:
	if not RunStreet.campaigning(gs):
		return Text.say("drive.reason.not_campaign")
	if gs.campaign_van_tier < 0:
		return Text.say("campaign.reason.no_van")
	if hours_of(area_id) > Levers.whole("drive_first_van_hours") and gs.campaign_van_tier < 1:
		return Text.say("drive.reason.better_van")
	return RunOuting.refusal(gs, RunOuting.DRIVE, hours_of(area_id))


## The sites today's drive would stop at.
static func route(gs: Node, area_id: String) -> Array:
	return StreetDrive.route(RunStreet.area(area_id).get("sites", []), hours_of(area_id), gs.street.get("sites_seen", {}))


static func quiet(site: Dictionary) -> bool:
	return int(site.get("noise_limit", 0)) <= Levers.whole("drive_quiet_limit")


## What the Campaign Van Announcer can tell about the route's noise: "" (nobody hired), "count" how many sites are quiet, "which", or "limits".
static func noise_knowledge(gs: Node) -> String:
	match RunOuting.role_tier(gs, RunOuting.ROLE_ANNOUNCER):
		-1: return ""
		0: return "count"
		1: return "which"
	return "limits"


## Sets off: {outing, game}. `slower` is 2 with the setting for more time on the street.
static func begin(gs: Node, area_id: String, box: Dictionary, slower: float) -> Dictionary:
	var sites := route(gs, area_id)
	var staff: Array[String] = []
	for entry: Dictionary in RunOuting.team(gs):
		if not bool(entry["lent"]):
			staff.append(str(entry["member"]["staff_id"]))
	var outing := RunOuting.begin(gs, RunOuting.DRIVE, area_id, TIME, hours_of(area_id), staff, box)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(outing["seed"])
	var seen: Array = []
	var stops: Array = []
	for id: String in sites:
		var site := RunStreet.site(id)
		var people := RunOuting.people_for(gs, area_id, site, int(site["visitors"]), rng, seen)
		for person: Dictionary in people:
			seen.append(str(person["id"]))
		stops.append({"site": site, "people": people, "limit": int(site["noise_limit"])})
	var last_seen: Dictionary = gs.street.get("sites_seen", {})
	for id: String in sites:
		last_seen[id] = int(gs.street["last_" + RunOuting.DRIVE])
	gs.street["sites_seen"] = last_seen
	var game := StreetDrive.new()
	game.setup(stops, slower)
	return {"outing": outing, "game": game}


## Gives something from the box to a person at the stop: {} when it cannot be, else RunOuting.hand_over's result.
static func give(gs: Node, game: StreetDrive, outing: Dictionary, person: Dictionary, item_id: String) -> Dictionary:
	if int(outing["box"].get(item_id, 0)) <= 0 or not game.can_give(str(person["id"])):
		return {}
	var out := RunOuting.hand_over(gs, outing, person, item_id, RunOuting.sheltered(game.stop()["site"]))
	game.give(str(person["id"]), str(out["reaction"]), int(out["warmth"]))
	return out


static func finish(gs: Node, game: StreetDrive, outing: Dictionary) -> Dictionary:
	game.over = true
	outing["warmth"] = game.warmth
	outing["heard"] = game.heard_count()
	outing["stops"] = game.tallies
	var met: Array = []
	for i in game.tallies.size():
		for person: Dictionary in game.stops[i]["people"]:
			met.append(str(person["org"]))
	outing["met"] = met
	return RunOuting.settle(gs, outing, RunStreet.CAUSE_DRIVE)

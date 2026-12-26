class_name StreetDrive
extends RefCounted
## Senkyokā Drive (2026-12-26, from the content team's rules, Cameron's rulings): the van stops at a few sites, never goes back, and at each one the
## player hands things out against a countdown. When it runs out the cars behind start to honk, the noise climbs, and at the site's noise limit nobody
## will take anything more. The megaphone is heard by everyone at the stop and adds to the noise. Pure and UI-free; the numbers are Balance rows.
##
## A stop: {site (its row), people: [person], limit}.

var stops: Array = []
var index := -1
var seconds_left := 0.0
var warmth := 0
var over := false
## What happened at each stop: {site, people, liked, fine, disliked, warmth, heard, limit_reached}.
var tallies: Array = []
var _served: Dictionary = {}
var _heard: Dictionary = {}
var _megaphones := 0
var _honking := 0.0
var _slower := 1.0


## `slower`: 2 doubles every countdown (the setting for more time on the street).
func setup(route: Array, slower: float = 1.0) -> void:
	stops = route
	_slower = maxf(slower, 1.0)
	drive_on()


func stop() -> Dictionary:
	return stops[index] if index >= 0 and index < stops.size() else {}


func tally() -> Dictionary:
	return tallies[tallies.size() - 1] if not tallies.is_empty() else {}


func countdown() -> float:
	return (stop().get("people", []) as Array).size() * Levers.num("drive_seconds_per_visitor") * _slower


## Goes to the next stop; at the last one the drive is over. Nothing of the last stop comes along.
func drive_on() -> bool:
	if index + 1 >= stops.size():
		over = true
		return false
	index += 1
	_megaphones = 0
	_honking = 0.0
	seconds_left = countdown()
	tallies.append({"site": str((stop()["site"] as Dictionary)["site_id"]), "people": (stop()["people"] as Array).size(), "liked": 0, "fine": 0, "disliked": 0,
		"warmth": 0, "heard": 0, "limit_reached": false})
	return true


## The street's noise: the honking behind the van and the player's own megaphone.
func noise() -> int:
	var honks := 1 + floori(_honking / (Levers.num("drive_honk_seconds") * _slower)) if seconds_left <= 0.0 else 0
	return mini(limit(), honks + _megaphones * Levers.whole("drive_megaphone_noise"))


func limit() -> int:
	return int(stop().get("limit", 0))


func too_loud() -> bool:
	return noise() >= limit()


## Time passes at the stop. Returns true when the noise rose (another honk).
func tick(delta: float) -> bool:
	if over or too_loud():
		return false
	var before := noise()
	var spare := maxf(0.0, delta - seconds_left)
	seconds_left = maxf(0.0, seconds_left - delta)
	if seconds_left <= 0.0:
		_honking += spare
	tally()["limit_reached"] = too_loud()
	return noise() > before


## Everyone at the stop hears the megaphone; only the first time counts for them. Returns how many heard it for the first time.
func megaphone() -> int:
	if over or too_loud():
		return 0
	_megaphones += 1
	var fresh := 0
	for person: Dictionary in stop()["people"]:
		if not _heard.has(str(person["id"])):
			_heard[str(person["id"])] = true
			fresh += 1
	tally()["heard"] = int(tally()["heard"]) + fresh
	tally()["limit_reached"] = too_loud()
	return fresh


func heard_count() -> int:
	return _heard.size()


func can_give(person_id: String) -> bool:
	return not over and not too_loud() and not _served.has(person_id) and (stop()["people"] as Array).any(func(p: Dictionary) -> bool: return str(p["id"]) == person_id)


## Hands an item over (StreetGifts said what they make of it): one thing for each person.
func give(person_id: String, reaction: String, item_warmth: int) -> bool:
	if not can_give(person_id):
		return false
	_served[person_id] = true
	warmth += item_warmth
	tally()[reaction] = int(tally()[reaction]) + 1
	tally()["warmth"] = int(tally()["warmth"]) + item_warmth
	return true


func served(person_id: String) -> bool:
	return _served.has(person_id)


func everyone_served() -> bool:
	return (stop().get("people", []) as Array).all(func(p: Dictionary) -> bool: return _served.has(str(p["id"])))


# --- The route --------------------------------------------------------------------------------------------------------------------------

## The sites a drive of `hours` stops at: two for each hour, those not seen for longest, in the area's own order. `last_seen`: {site_id: day}.
static func route(site_ids: Array, hours: int, last_seen: Dictionary) -> Array:
	var wanted := mini(site_ids.size(), hours * Levers.whole("drive_sites_per_hour"))
	var by_age := site_ids.duplicate()
	by_age.sort_custom(func(a: String, b: String) -> bool:
		var seen_a := int(last_seen.get(a, -1))
		var seen_b := int(last_seen.get(b, -1))
		return site_ids.find(a) < site_ids.find(b) if seen_a == seen_b else seen_a < seen_b)
	var chosen := by_age.slice(0, wanted)
	return site_ids.filter(func(id: String) -> bool: return chosen.has(id))

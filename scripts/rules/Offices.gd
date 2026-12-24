class_name Offices
extends RefCounted
## Where the player stands: the Capitol, a District office (two offices, 2026-11-20, Cameron) or, on a trip, a city abroad (2026-12-24).
##
## A level, an event or a notice is tagged Capitol, District, Either or the city's name (a blank tag means Either: it can be
## reached from both offices and never costs a trip). "Either" is home: nothing tagged Either is met abroad. Pure and UI-free:
## callers pass in the tag and where the player is.

const CAPITOL := "Capitol"
const DISTRICT := "District"
const EITHER := "Either"

## The cities abroad, as the Regions tab's Zone column names them. DataDB fills this when the data loads.
static var abroad: Array[String] = []


## The tag as one of the known words; blank, null or anything unknown reads as Either.
static func normalize(tag: Variant) -> String:
	var text := str(tag).strip_edges() if tag != null else ""
	if text == CAPITOL or text == DISTRICT or abroad.has(text):
		return text
	return EITHER


## True for a city abroad (never for the Capitol, a District office or Either).
static func is_abroad(place: Variant) -> bool:
	return place != null and abroad.has(str(place).strip_edges())


## The other office. Either has no other: it stays Either. From abroad the way back is the Capitol.
static func other(office: String) -> String:
	match normalize(office):
		CAPITOL:
			return DISTRICT
		DISTRICT:
			return CAPITOL
	return CAPITOL if is_abroad(office) else EITHER


## True when something tagged `tag` can be started or met at `here`. Either is reachable from both offices, and never from abroad.
static func is_here(tag: Variant, here: String) -> bool:
	var office := normalize(tag)
	return office == normalize(here) or (office == EITHER and not is_abroad(here))


## True when news tagged `tag` is told at `here`: news with no place of its own is told everywhere, abroad too.
static func is_told_at(tag: Variant, here: String) -> bool:
	return normalize(tag) == EITHER or normalize(tag) == normalize(here)


## Where the player ends after `trips` trips that began at `start`: an odd number crosses over, an even one
## comes back. (Zero trips: where they started.)
static func end_office(start: String, trips: int) -> String:
	return other(start) if trips % 2 == 1 else normalize(start)

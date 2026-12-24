class_name Promises
extends RefCounted
## Promises (Cameron, 2026-10-31, commitments phase 2): a choice whose
## Commitment cell says `Promise Item SHxx within H for BOxx` or
## `Promise Hours N within H for BOxx` is taken now and owed later. The player
## keeps it from the Office's Promises panel (hands the item over, or spends
## the hours) before it falls due; one that falls due unkept is broken.
## Pure and UI-free; GameState holds the list and applies kept/broken effects.

const PROMISE_ITEM := "promise_item"
const PROMISE_HOURS := "promise_hours"
## Funds owed later (2026-11-07): `Promise Funds N within H for BOxx`.
const PROMISE_FUNDS := "promise_funds"

## A promise to vote a certain way on a bill (2026-12-24, Cameron), made at a dinner. The player's own vote keeps or breaks it; it runs out
## on the day the next campaign season opens (`expires_day`), never by the hour.
const PROMISE_VOTE := "promise_vote"

## How a promise was broken: what the scene that follows accuses the player of.
const LATE := "late"
const VOTED_AGAINST := "against"
const DID_NOT_VOTE := "abstained"
const EXPIRED := "expired"


static func make_vote(bill_id: String, vote: String, now: int, expires_day: int, org: String, source: String, serial: int) -> Dictionary:
	return {"id": "P%d" % serial, "kind": PROMISE_VOTE, "bill_id": bill_id, "vote": vote, "expires_day": expires_day, "made_at": now,
		"due_at": now, "for_org": org, "source": source, "location": Offices.EITHER}


## True for a promise about a vote, and for the commitment entry that makes one ({kind, vote, bill_id, for}: `Promise Vote Aye`).
static func is_vote(promise: Variant) -> bool:
	return promise is Dictionary and str(promise.get("kind", "")) == PROMISE_VOTE


## What a vote (or no vote at all: anything but "Yes" and "No") does to a promise about it: "" (kept), VOTED_AGAINST or DID_NOT_VOTE.
static func vote_breaks(promise: Dictionary, choice: String) -> String:
	if choice == str(promise.get("vote", "")):
		return ""
	return VOTED_AGAINST if choice in ["Yes", "No"] else DID_NOT_VOTE


## An amount between `low` and `high` in whole steps of `step`, picked by `roll` (0 up to but not including 1): what a donation costs.
static func donation(low: int, high: int, step: int, roll: float) -> int:
	return low + step * int(roll * (floori(float(high - low) / step) + 1))


## The vote promises that have run out by `today`.
static func expired(promises: Array, today: int) -> Array:
	return promises.filter(func(p: Variant) -> bool:
		return p is Dictionary and is_vote(p) and int(p.get("expires_day", -1)) >= 0 and today >= int(p["expires_day"]))


static func is_promise(entry: Variant) -> bool:
	return entry is Dictionary and str(entry.get("kind", "")) in [PROMISE_ITEM, PROMISE_HOURS, PROMISE_FUNDS]


## A promise record from a commitment entry: {id, kind, item_id, hours, due_at,
## for_org, source}. `now` is the game clock; the entry's own `within` wins
## over `default_hours`; its `for` organization wins over `fallback_org`.
static func make(entry: Dictionary, now: int, default_hours: int, fallback_org: String,
		source: String, serial: int, location: String = "") -> Dictionary:
	var within: Variant = entry.get("within")
	var org := str(entry.get("for", "")) if entry.get("for") != null else ""
	return {
		"id": "P%d" % serial,
		"kind": str(entry.get("kind", "")),
		"item_id": str(entry.get("item_id", "")),
		"hours": int(entry.get("amount", 0)) if str(entry.get("kind", "")) == PROMISE_HOURS else 0,
		"funds": int(entry.get("amount", 0)) if str(entry.get("kind", "")) == PROMISE_FUNDS else 0,
		"due_at": now + (int(within) if within != null else default_hours),
		"made_at": now,
		"for_org": org if not org.is_empty() else fallback_org,
		"source": source,
		# Where it can be kept (two offices, 2026-11-20): Capitol, District or Either. An older save's promise has
		# none and reads as Either.
		"location": Offices.normalize(location),
	}


## A choice row's own promise terms (Event Choices, 2026-10-31): { kept,
## broken, kept_text }, holding only what the row fills in.
static func terms_of(row: Dictionary) -> Dictionary:
	var terms := {}
	for pair: Array in [["promise_kept", "kept"], ["promise_broken", "broken"], ["promise_kept_text", "kept_text"]]:
		var value: Variant = row.get(pair[0])
		if value is Array and not (value as Array).is_empty():
			terms[pair[1]] = value
		elif value is String and not (value as String).strip_edges().is_empty():
			terms[pair[1]] = value
	return terms


## True when a promise carries its own `key` ("kept" or "broken") effects.
static func has_own(promise: Dictionary, key: String) -> bool:
	return promise.get(key) is Array and not (promise[key] as Array).is_empty()


## The promise clock around a level (Cameron, 2026-12-02, replacing the 2026-11-04 pause): a promise made DURING a level (it carries
## `in_level`, set when it is made) starts its clock when that level ends, so its due time moves on by the hours between the promise
## and the level's end. A promise made BEFORE the level keeps counting down through it (the level's hours are hours that pass), and so
## does every promise through the levels that follow the one it was made in; nothing is broken until the level is over, because the
## Office, where promises are kept, cannot be reached mid-level. Changes `promises` in place.
static func start_clocks_after_level(promises: Array, now: int) -> void:
	for promise: Variant in promises:
		if not (promise is Dictionary) or not bool((promise as Dictionary).get("in_level", false)):
			continue
		var started_late := now - int(promise.get("made_at", now))
		if started_late > 0:
			promise["due_at"] = int(promise.get("due_at", 0)) + started_late
		promise.erase("in_level")


## Game hours left before a promise falls due (never below zero).
static func hours_left(promise: Dictionary, now: int) -> int:
	return maxi(0, int(promise.get("due_at", 0)) - now)


## The promises that have fallen due unkept by `now`.
static func overdue(promises: Array, now: int) -> Array:
	return promises.filter(func(p: Variant) -> bool: return p is Dictionary and not is_vote(p) and now > int(p.get("due_at", 0)))


## Why a promise cannot be kept right now: "" (it can), "office" (it is kept at the other office), "item" (not held),
## "hours" (too few hours left) or "funds" (too little Funds on hand).
static func keep_refusal(promise: Dictionary, inventory: Dictionary, hours_available: int,
		funds_on_hand: int = 0, office: String = "") -> String:
	if not office.is_empty() and not Offices.is_here(promise.get("location"), office):
		return "office"
	if str(promise.get("kind", "")) == PROMISE_FUNDS and int(promise.get("funds", 0)) > funds_on_hand:
		return "funds"
	if str(promise.get("kind", "")) == PROMISE_ITEM and int(inventory.get(str(promise.get("item_id", "")), 0)) <= 0:
		return "item"
	if str(promise.get("kind", "")) == PROMISE_HOURS and int(promise.get("hours", 0)) > hours_available:
		return "hours"
	return ""

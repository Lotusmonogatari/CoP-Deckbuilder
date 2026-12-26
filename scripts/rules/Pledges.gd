class_name Pledges
extends RefCounted
## Campaign pledges (2026-12-26, Cameron): bills a candidate promises to pass. The party names one, the player up to two more; each warms one area, and
## a bill with more rooms left warms it more. At the next election each is kept (the law stands) or broken, for good. Pure: no UI, no files.

const OPEN := "open"
const KEPT := "kept"
const BROKEN := "broken"
const BY_PARTY := "party"
const BY_PLAYER := "player"


## The Area Warmth a pledge gives, for a bill with this many rooms left.
static func warmth(rooms: int) -> int:
	return rooms * Levers.whole("pledge_warmth_per_room")


## What the kept and the broken pledges do to the Momentum of the election that judges them.
static func momentum(kept: int, broken: int) -> int:
	return kept * Levers.whole("pledge_kept_momentum") - broken * Levers.whole("pledge_broken_momentum")


## The bill the party names, from `bills` ([{bill_id, ...}]) and the bills' own rows: one the party supports, its own bills first, then the one most of
## its members would vote for. "" when it supports none of them.
static func party_pick(bills: Array, rows: Dictionary, party_id: String) -> String:
	var best := ""
	var best_worth := -1.0
	for entry: Dictionary in bills:
		var id := str(entry["bill_id"])
		var bill: Dictionary = rows.get(id, {})
		var position := PartyAlignment._position_of(bill, party_id)
		if str(position.get("disposition", "")) != PartyAlignment.SUPPORTIVE:
			continue
		var yes := float(SafeNum.to_int(position.get("votes_yes")))
		var all := yes + SafeNum.to_int(position.get("votes_no")) + SafeNum.to_int(position.get("votes_abstain"))
		var worth := yes / maxf(all, 1.0) + (10.0 if str(bill.get("proponent_party", "")) == party_id else 0.0)
		if worth > best_worth or (is_equal_approx(worth, best_worth) and id < best):
			best = id
			best_worth = worth
	return best


## Judges every open pledge in `pledges` by the laws in force and returns {kept: [bill ids], broken: [bill ids]}. The pledges remember their verdict.
static func judge(pledges: Array, in_force: Array) -> Dictionary:
	var out := {KEPT: [], BROKEN: []}
	for pledge: Dictionary in pledges:
		if str(pledge.get("status", "")) != OPEN:
			continue
		pledge["status"] = KEPT if in_force.has(str(pledge["bill_id"])) else BROKEN
		(out[pledge["status"]] as Array).append(str(pledge["bill_id"]))
	return out

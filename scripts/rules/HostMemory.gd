class_name HostMemory
extends RefCounted
## The Host Remembers (2026-12-26, Cameron): what an organization recalls of the player's record when it invites them to its own hall. Up to three laws
## the player backed, those that mattered most to the host; each one it liked starts the player higher, each one it disliked lower. Pure: no UI, no files.


## `book` is the statute book, `effects` the Law Effects rows, `double` the bills passed as Last Call bills, `answered` the bills this host has already
## had out with the player. Returns {laws: [{bill_id, liked, points}], start, hostile}; hostile only when three laws are recalled and all were disliked.
static func recall(host: String, book: Array, effects: Array, double: Array, answered: Array) -> Dictionary:
	var found: Array = []
	for law: Dictionary in StatuteBook.in_force(book):
		var bill := str(law.get("bill_id", ""))
		if str(law.get("player_vote", "")) != "Yes" or answered.has(bill):
			continue
		var weight := weight_of(host, bill, effects)
		if weight != 0:
			found.append({"bill_id": bill, "weight": weight, "day": int(law.get("enacted_day", 0))})
	# The laws that moved them most come first; of two alike, the newer.
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if absi(int(a["weight"])) != absi(int(b["weight"])):
			return absi(int(a["weight"])) > absi(int(b["weight"]))
		return int(a["day"]) > int(b["day"]) if int(a["day"]) != int(b["day"]) else str(a["bill_id"]) < str(b["bill_id"]))
	var most := Levers.whole("hall_laws_recalled")
	var laws: Array = []
	var start := 0
	for entry: Dictionary in found.slice(0, most):
		var points := Levers.whole("hall_support_per_law") * signi(int(entry["weight"])) * (2 if double.has(entry["bill_id"]) else 1)
		laws.append({"bill_id": entry["bill_id"], "liked": points > 0, "points": points})
		start += points
	var limit := Levers.whole("hall_support_most")
	return {"laws": laws, "start": clampi(start, -limit, limit), "hostile": laws.size() >= most and laws.all(func(l: Dictionary) -> bool: return not bool(l["liked"]))}


## What a law that passed did to an organization's standing, from its Law Effects rows.
static func weight_of(org: String, bill_id: String, effects: Array) -> int:
	var total := 0
	for timing: String in [StatuteBook.ONCE, StatuteBook.EACH_LEVEL]:
		for row: Dictionary in StatuteBook.effects_for(effects, bill_id, true, timing):
			for entry: Variant in (row["effects"] if row.get("effects") is Array else []):
				if entry is Dictionary and str((entry as Dictionary).get("target", "")) == org:
					var delta: Variant = entry.get("delta")
					total += roundi((float(delta["min"]) + float(delta["max"])) / 2.0) if delta is Dictionary else SafeNum.to_int(delta)
	return total


## A hostile hall's opponents press harder: every attack and gain they make is `by` stronger.
static func harder(pattern: Array, by: int) -> Array:
	return pattern.map(func(move: Array) -> Array:
		var plain := str(move[0]) == "block" or int(move[-1]) <= 0
		return move.duplicate() if plain else [move[0], int(move[1]) + by, int(move[-1]) + by])

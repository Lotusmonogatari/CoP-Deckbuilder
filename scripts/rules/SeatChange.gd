class_name SeatChange
extends RefCounted
## What a new Assembly does to the bills (test version, 2026-12-27, Cameron): the workbook types every bill's votes for the seats of 2018.
## When a party holds another number of seats, it keeps its typed proportions: 20 Ayes of 25 become 24 of 30. Pure and UI-free.

## The two sets of typed votes a party position carries: the bill as written, and as amended (blank when the bill has no amendment).
const VOTES := [["votes_yes", "votes_no", "votes_abstain"], ["amended_yes", "amended_no", "amended_abstain"]]


## `counts` (whole votes) dealt out again over `seats`, each part keeping its share. Always adds up to `seats`: what rounding leaves over goes
## to the largest remainders, the earlier part first on a tie. Counts that are all 0 have no proportions to keep and stay as they are.
static func scaled(counts: Array, seats: int) -> Array:
	var total := 0
	for count: Variant in counts:
		total += int(count)
	if total <= 0 or total == seats:
		return counts.duplicate()
	var out: Array = []
	var order: Array = []
	var left := seats
	for index in counts.size():
		# Whole numbers all the way, so the same bill always splits the same way: the share, then what is left of it.
		var product := int(counts[index]) * seats
		out.append(product / total)
		order.append([product % total, index])
		left -= product / total
	order.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0] if a[0] != b[0] else a[1] < b[1])
	for step in left:
		out[order[step][1]] += 1
	return out


## A bill's typed positions with every party at its size in `seats` ({party_id: seats}); a party not named keeps its typed votes. The list
## given is not changed.
static func positions(typed: Array, seats: Dictionary) -> Array:
	var out := typed.duplicate(true)
	for position: Dictionary in out:
		var party_id := str(position.get("party_id", ""))
		if not seats.has(party_id):
			continue
		for keys: Array in VOTES:
			if position.get(keys[0]) == null or position.get(keys[1]) == null or position.get(keys[2]) == null:
				continue
			var votes := scaled([position[keys[0]], position[keys[1]], position[keys[2]]], int(seats[party_id]))
			for index in keys.size():
				position[keys[index]] = votes[index]
	return out


## Every party's seats once `changed` ({party_id: seats}) is laid over `typed`, or {} when that is no Assembly: a party nobody knows, a
## negative number, or a total that is not the same as before.
static func assembly(typed: Dictionary, changed: Dictionary) -> Dictionary:
	var out := typed.duplicate()
	var before := 0
	var after := 0
	for party_id: Variant in changed:
		if not typed.has(party_id) or int(changed[party_id]) < 0:
			return {}
		out[party_id] = int(changed[party_id])
	for party_id: Variant in typed:
		before += int(typed[party_id])
		after += int(out[party_id])
	return out if before == after else {}

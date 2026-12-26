class_name RivalStrength
extends RefCounted
## How a rival candidate's strength rises and falls (2026-12-26, Cameron: "a bank of rivals that ebb and flow in strength to give the player a
## measure against"). Each rival has a usual strength (the Rivals tab) and a slow tide around it, of a length of its own; every week the
## strength moves toward the tide with a little luck, by a capped amount, and a law their party won or lost pushes it once more. The luck is
## seeded by the run, the week and the rival, so a reload changes nothing. Pure and UI-free (CLAUDE.md section 12): numbers are Balance rows.


## A steady number from 0 to 1 for this run and rival: its tide's length and where in it the run begins.
static func _roll(run_seed: int, rival_id: String, what: String) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(("%d|%s|%s" % [run_seed, rival_id, what]).hash())
	return rng.randf()


## Where the rival's tide stands in a given week: the strength they drift toward.
static func tide(row: Dictionary, week: int, run_seed: int) -> float:
	var id := str(row.get("rival_id", ""))
	var length := lerpf(Levers.num("rival_tide_weeks_shortest"), Levers.num("rival_tide_weeks_longest"), _roll(run_seed, id, "length"))
	var turn := float(week) / maxf(1.0, length) + _roll(run_seed, id, "start")
	return clampf(float(row.get("usual", 0)) + Levers.num("rival_tide") * sin(TAU * turn), float(row.get("lowest", 0)), float(row.get("highest", 100)))


## The strength after one week. `push` is what the week's laws did to the rival (law_push()); `late` is true from the Banners date to Election Day,
## when everyone moves faster.
static func step(row: Dictionary, strength: float, week: int, run_seed: int, push: float, late: bool) -> float:
	var limit := Levers.num("rival_move_limit_late") if late else Levers.num("rival_move_limit")
	var noise := Levers.num("rival_noise")
	var luck := lerpf(-noise, noise, _roll(run_seed, str(row.get("rival_id", "")), "week%d" % week))
	var move := clampf((tide(row, week, run_seed) - strength) * Levers.num("rival_pull") + luck, -limit, limit)
	return clampf(strength + move + push, float(row.get("lowest", 0)), float(row.get("highest", 100)))


## What one decided law does to a rival whose party stood `disposition` on it: up when the vote went their party's way, down when it did not.
static func law_push(disposition: String, passed: bool) -> float:
	var amount := Levers.num("rival_law_push")
	if disposition == PartyAlignment.SUPPORTIVE:
		return amount if passed else -amount
	if disposition == PartyAlignment.OPPOSED:
		return -amount if passed else amount
	return 0.0


## The rivals and the player in order, strongest first: [{id ("" is the player), strength, last}]. A tie puts the player ahead.
static func order(rivals: Array, player_strength: float, player_last: float = 0.0) -> Array:
	var all: Array = rivals.duplicate(true)
	all.append({"id": "", "strength": player_strength, "last": player_last})
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if is_equal_approx(float(a["strength"]), float(b["strength"])):
			return str(a["id"]) < str(b["id"])
		return float(a["strength"]) > float(b["strength"]))
	return all


## The player's place, 1 for first.
static func place(ordered: Array) -> int:
	for i in ordered.size():
		if str((ordered[i] as Dictionary)["id"]).is_empty():
			return i + 1
	return ordered.size() + 1


## The rival nearest the player in strength, as an entry of `rivals`; {} with none.
static func closest(rivals: Array, player_strength: float) -> Dictionary:
	var found := {}
	for rival: Dictionary in rivals:
		if found.is_empty() or absf(float(rival["strength"]) - player_strength) < absf(float(found["strength"]) - player_strength):
			found = rival
	return found


## The strongest rival, as an entry of `rivals`; {} with none.
static func strongest(rivals: Array) -> Dictionary:
	var found := {}
	for rival: Dictionary in rivals:
		if found.is_empty() or float(rival["strength"]) > float(found["strength"]):
			found = rival
	return found

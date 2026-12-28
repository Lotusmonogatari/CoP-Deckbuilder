class_name PartyWeeklyTarget
extends RefCounted
## The party whip's weekly Directive (2026-11-29, Cameron). At each week's start the whip names one organization and a target change in
## how it feels about the player; by the week's end the change is met (a reward) or missed (a penalty).
##
## data/party_weekly_targets.json (the Party Weekly Targets tab) has one row per party and organization:
##   party_id, booster_id, directive_cue, range ("40-100": the organization's standing must be inside it for the row to apply),
##   target_change (+10: raise it by at least 10; -15: lower it by at least 15), reward and penalty (target/delta lists).
##
## A Directive is a plain Dictionary kept in the run: { week, party_id, booster_id, start, target, cue, reward, penalty, cue_seen, seen }.
## It reaches the player in two steps: the whip's picture and cue (cue_seen), then the information card (seen).
## Pure and UI-free (CLAUDE.md section 12): standing comes in as a Dictionary, and the random roll comes in as a number from 0 to 1.


## Whether the whip has begun giving Directives on `today`: the first comes at the first week's start at least `wait_days` after the vote it waits
## for (2026-12-28, Cameron). `vote_day` is the day of that vote, or -1 while it has not been held.
static func has_begun(vote_day: int, today: int, wait_days: int) -> bool:
	return vote_day >= 0 and today - vote_day >= wait_days


## The row's range as { ok, low, high }. A range that does not look like "low-high" is not ok.
static func parse_range(text: String) -> Dictionary:
	var parts := text.strip_edges().split("-")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return {"ok": false, "low": 0, "high": 0}
	return {"ok": true, "low": int(parts[0]), "high": int(parts[1])}


## The rows that could be this week's Directive for `party_id`: its own rows whose range holds the organization's current standing
## (`standing` is { booster_id: standing }; an organization it does not list counts as not matching).
static func eligible(rows: Array, party_id: String, standing: Dictionary) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for row: Variant in rows:
		if not (row is Dictionary) or str((row as Dictionary).get("party_id", "")) != party_id:
			continue
		var booster_id := str((row as Dictionary).get("booster_id", ""))
		if not standing.has(booster_id):
			continue
		var bounds := parse_range(str((row as Dictionary).get("range", "")))
		var now := int(standing[booster_id])
		if bool(bounds["ok"]) and now >= int(bounds["low"]) and now <= int(bounds["high"]) and int((row as Dictionary).get("target_change", 0)) != 0:
			found.append(row as Dictionary)
	return found


## One of `rows` chosen by `roll` (0 up to but not including 1). {} when there are none.
static func pick(rows: Array, roll: float) -> Dictionary:
	if rows.is_empty():
		return {}
	var index := clampi(int(floorf(clampf(roll, 0.0, 0.999999) * rows.size())), 0, rows.size() - 1)
	return rows[index] as Dictionary


## The Directive a row becomes for `week`, with the organization's standing at the start of the week.
static func make(row: Dictionary, week: int, start: int) -> Dictionary:
	return {
		"week": week, "party_id": str(row.get("party_id", "")), "booster_id": str(row.get("booster_id", "")),
		"start": start, "target": int(row.get("target_change", 0)), "cue": str(row.get("directive_cue", "")),
		"reward": (row.get("reward", []) as Array).duplicate(true), "penalty": (row.get("penalty", []) as Array).duplicate(true),
		"cue_seen": false, "seen": false,
	}


## How far the organization has moved since the week began (positive: warmer).
static func moved(directive: Dictionary, standing_now: int) -> int:
	return standing_now - int(directive.get("start", 0))


## Whether the week's movement reaches the target: a positive target needs at least that much rise, a negative one at least that much fall.
static func is_met(directive: Dictionary, standing_now: int) -> bool:
	var target := int(directive.get("target", 0))
	if target == 0:
		return false
	var change := moved(directive, standing_now)
	return change >= target if target > 0 else change <= target


## The cue with the organization's and the party leader's names filled in ({Booster Name}, {Party Leader}).
static func cue_text(directive: Dictionary, booster_name: String, leader_name: String) -> String:
	return str(directive.get("cue", "")).replace("{Booster Name}", booster_name).replace("{Party Leader}", leader_name)

class_name StaffWeek
extends RefCounted
## The staff's work, day by day, added up into one week (2026-12-24, Cameron: no daily report any more; the week's end shows the whole).
## Each settled day hands in StaffTasks.evaluate's result and its pool; the week keeps only totals:
##   { days, meta: {name: n}, xp, awareness: {meter: n}, standing: {organization: n},
##     undone: { "title|target": { title, target_name, count, effects: {name: n} } }, time_off_unused,
##     people: { staff_id: { what it changed: amount } } }   (see outcomes())
## Pure and UI-free. A saved week comes back from JSON with whole numbers as floats, so every read goes through int().


static func add_day(week: Dictionary, result: Dictionary, pool: Array) -> Dictionary:
	var out := {"days": int(week.get("days", 0)) + 1, "xp": int(week.get("xp", 0)) + int(result.get("xp", 0)),
		"time_off_unused": int(week.get("time_off_unused", 0)) + (1 if bool(result.get("time_off_unused", false)) else 0)}
	for group: String in ["meta", "awareness", "standing"]:
		out[group] = _summed(week.get(group, {}), result.get(group, {}))

	var undone: Dictionary = (week.get("undone", {}) as Dictionary).duplicate(true)
	for gone: Dictionary in result.get("undone", []):
		var entry := StaffTasks.entry_for(pool, str(gone["uid"]))
		var key := "%s|%s" % [entry.get("title", ""), entry.get("target_name", "")]
		var so_far: Dictionary = undone.get(key, {"title": str(entry.get("title", "")), "target_name": str(entry.get("target_name", "")), "count": 0, "effects": {}})
		so_far["count"] = int(so_far["count"]) + 1
		var cost := {}
		for effect: Dictionary in gone["effects"]:
			cost[str(effect["name"])] = int(cost.get(str(effect["name"]), 0)) + int(effect["amount"])
		so_far["effects"] = _summed(so_far["effects"], cost)
		undone[key] = so_far
	out["undone"] = undone

	var people: Dictionary = (week.get("people", {}) as Dictionary).duplicate(true)
	var today := outcomes(result, pool)
	for id: String in today.keys():
		people[id] = _summed(people.get(id, {}), today[id])
	out["people"] = people
	return out


## What each person's work brought today: { staff_id: { "Reputation": 1, "XP": 2, "District awareness": 2, "BO18": 1 } }. A day's gains are
## held under caps (StaffTasks._apply_caps), so what the caps took is taken off the last people who brought it, and the parts always add up to
## what really changed. Loyalty is not here: the week's end works it out and the profile explains it.
static func outcomes(result: Dictionary, pool: Array) -> Dictionary:
	var out := {}
	var sums := {}
	var order: Array = []   # [staff_id, key] in the order the work was done
	for line: Dictionary in result.get("lines", []):
		var id := str(line["staff_id"])
		var mine: Dictionary = out.get(id, {})
		for effect: Dictionary in line.get("effects", []):
			var key := _key(effect, str(StaffTasks.entry_for(pool, str(line["uid"])).get("target_id", "")))
			if key.is_empty():
				continue
			mine[key] = int(mine.get(key, 0)) + int(effect["amount"])
			sums[key] = int(sums.get(key, 0)) + int(effect["amount"])
			order.append([id, key])
		out[id] = mine
	for gone: Dictionary in result.get("undone", []):
		for effect: Dictionary in gone["effects"]:
			var key := _key(effect, str(StaffTasks.entry_for(pool, str(gone["uid"])).get("target_id", "")))
			sums[key] = int(sums.get(key, 0)) + int(effect["amount"])
	order.reverse()
	for step: Array in order:
		var over := int(sums[step[1]]) - _really(result, step[1])
		var had := int((out[step[0]] as Dictionary).get(step[1], 0))
		if over == 0 or signi(over) != signi(had):
			continue
		var cut := signi(over) * mini(absi(over), absi(had))
		out[step[0]][step[1]] = had - cut
		sums[step[1]] = int(sums[step[1]]) - cut
	return out


## The organization's ID for a standing effect, nothing for a Loyalty one, else the effect's own name.
static func _key(effect: Dictionary, target_id: String) -> String:
	var name := str(effect["name"])
	if name.begins_with("Loyalty"):
		return ""
	return target_id if name == "Standing" else name


## What the day changed for one key, after the caps.
static func _really(result: Dictionary, key: String) -> int:
	if key == "XP":
		return int(result.get("xp", 0))
	for meter: String in ["District", "National"]:
		if key == meter + " awareness":
			return int((result.get("awareness", {}) as Dictionary).get(meter, 0))
	var standing: Dictionary = result.get("standing", {})
	return int(standing.get(key, 0)) if standing.has(key) else int((result.get("meta", {}) as Dictionary).get(key, 0))


## { name: amount } as the [{ name, amount }] list the task screens read.
static func effect_list(amounts: Dictionary) -> Array:
	var out: Array = []
	for name: String in amounts.keys():
		if int(amounts[name]) != 0:
			out.append({"name": name, "amount": int(amounts[name])})
	return out


static func _summed(first: Dictionary, second: Dictionary) -> Dictionary:
	var out := {}
	for part: Dictionary in [first, second]:
		for name: String in part.keys():
			out[name] = int(out.get(name, 0)) + int(part[name])
	return out

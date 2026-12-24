class_name StaffWeek
extends RefCounted
## The staff's work, day by day, added up into one week (2026-12-24, Cameron: no daily report any more; the week's end shows the whole).
## Each settled day hands in StaffTasks.evaluate's result and its pool; the week keeps only totals:
##   { days, meta: {name: n}, xp, awareness: {meter: n}, standing: {organization: n},
##     undone: { "title|target": { title, target_name, count, effects: {name: n} } }, time_off_unused,
##     people: { staff_id: { tasks, strong, poor, time_off } } }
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
	for line: Dictionary in result.get("lines", []):
		var person: Dictionary = people.get(str(line["staff_id"]), {"tasks": 0, "strong": 0, "poor": 0, "time_off": 0})
		if str(line.get("kind", "")) == StaffTasks.KIND_TIME_OFF:
			person["time_off"] = int(person["time_off"]) + 1
		else:
			person["tasks"] = int(person["tasks"]) + 1
			var fit := str(line.get("fit", ""))
			if person.has(fit):
				person[fit] = int(person[fit]) + 1
		people[str(line["staff_id"])] = person
	out["people"] = people
	return out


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

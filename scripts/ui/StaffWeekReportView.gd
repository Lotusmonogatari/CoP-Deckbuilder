class_name StaffWeekReportView
extends RefCounted
## The staff's part of the new week's report (Cameron, 2026-12-24; it replaced the daily report of 2026-12-20). In this order:
##   1. What was left undone all week and what it cost, with a pointer to the cure (only when something was).
##   2. What the staff's work changed, in total.
##   3. What each person did, one line each.
##   4. How the week's bills moved their Loyalty, and why.
## Draws what StaffWeek and RunStaffBills kept; decides nothing.


## `week` is RunStaffDay.take_staff_report's answer, `bills` RunStaffBills.take_week's.
static func rows(week: Dictionary, bills: Array, look: Dictionary) -> Array[Control]:
	var out: Array[Control] = []
	if int(week.get("days", 0)) > 0:
		_add_undone(out, week, look)
		_add_changed(out, week, look)
		_add_people(out, week, look)
	_add_bills(out, bills, look)
	return out


static func _add_undone(out: Array[Control], week: Dictionary, look: Dictionary) -> void:
	var attention: Array[Control] = []
	for gone: Dictionary in (week["undone"] as Dictionary).values():
		var cost := StaffAssignmentsView.effects_text(StaffWeek.effect_list(gone["effects"]), str(gone["target_name"]))
		if int(gone["count"]) > 1:
			attention.append(UiKit.line(Text.say("staffweek.undone_times", {"title": str(gone["title"]), "count": int(gone["count"]), "penalty": cost})))
		else:
			attention.append(UiKit.line(Text.say("assign.proj_undone", {"title": str(gone["title"]), "penalty": cost})))
	if int(week["time_off_unused"]) > 0:
		attention.append(UiKit.line(Text.say("staffweek.time_off_unused",
			{"count": int(week["time_off_unused"]), "loss": int(week["time_off_unused"]) * Levers.whole("staff_tasks_time_off_unused_loyalty")})))
	if attention.is_empty():
		return
	attention.append(UiKit.line(Text.say("dayreport.attention_hint"), "SmallLabel"))
	out.append(DecisionBlock.make(look, Text.say("staffweek.undone_heading"), attention, PopupCardStyles.ALARM))


static func _add_changed(out: Array[Control], week: Dictionary, look: Dictionary) -> void:
	var changed := OfficeFrameStyles.card(look, Text.say("staffweek.changed_heading"))
	changed.name = "StaffWeekChanged"
	# Loyalty, the undone tasks and time off have lines of their own above and below.
	var totals := {"meta": _without_zeroes(week["meta"]), "xp": int(week["xp"]), "awareness": week["awareness"],
		"standing": _without_zeroes(week["standing"]), "undone": [], "time_off_unused": false}
	for line: String in StaffAssignmentsView.projection_lines(totals, []):
		changed.get_node("Column").add_child(UiKit.line(line))
	out.append(changed)


static func _add_people(out: Array[Control], week: Dictionary, look: Dictionary) -> void:
	if (week["people"] as Dictionary).is_empty():
		return
	var card := OfficeFrameStyles.card(look, Text.say("dayreport.tasks_heading"))
	card.name = "StaffWeekPeople"
	for id: String in (week["people"] as Dictionary).keys():
		var person: Dictionary = week["people"][id]
		var did: Array[String] = []   # only what happened: no "0 days off"
		if int(person["tasks"]) > 0:
			did.append(Text.say("staffweek.did_tasks", {"count": int(person["tasks"])}))
		if int(person["strong"]) > 0:
			did.append(Text.say("staffweek.did_strong", {"count": int(person["strong"])}))
		if int(person["poor"]) > 0:
			did.append(Text.say("staffweek.did_poor", {"count": int(person["poor"])}))
		if int(person["time_off"]) > 0:
			did.append(Text.say("staffweek.did_time_off", {"count": int(person["time_off"])}))
		card.get_node("Column").add_child(UiKit.line(Text.say("staffweek.person", {"name": str(DataDB.get_staff(id).get("name", id)),
			"did": ", ".join(PackedStringArray(did))})))
	out.append(card)


## One line a person: the total, and under it each bill moment that made it.
static func _add_bills(out: Array[Control], bills: Array, look: Dictionary) -> void:
	var by_person := {}
	for note: Dictionary in bills:
		var id := str(note["staff_id"])
		var entry: Dictionary = by_person.get(id, {"total": 0, "why": []})
		entry["total"] = int(entry["total"]) + int(note["amount"])
		(entry["why"] as Array).append(_why(note))
		by_person[id] = entry
	if by_person.is_empty():
		return
	var card := OfficeFrameStyles.card(look, Text.say("staffweek.bills_heading"))
	card.name = "StaffWeekBills"
	for id: String in by_person.keys():
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 0)
		box.add_child(UiKit.line(Text.say("event.link.staff_loyalty_one", {"name": str(DataDB.get_staff(id).get("name", id)), "change": "%+d" % int(by_person[id]["total"])})))
		for why: String in by_person[id]["why"]:
			box.add_child(UiKit.line(why, "SmallLabel"))
		card.get_node("Column").add_child(box)
	out.append(card)


static func _why(note: Dictionary) -> String:
	var bill_id := str(note["bill_id"])
	var words := {"bill": str(DataDB.get_subject(bill_id).get("bill_name", bill_id)), "count": "%+d" % int(note["amount"])}
	match str(note["kind"]):
		RunStaffBills.LEAN:
			return Text.say("staffweek.bill_lean", words)
		RunStaffBills.VOTE:
			return Text.say("staffweek.bill_vote", words)
	return Text.say("staffweek.bill_law", words)


static func _without_zeroes(amounts: Dictionary) -> Dictionary:
	var out := {}
	for name: String in amounts.keys():
		if int(amounts[name]) != 0:
			out[name] = int(amounts[name])
	return out

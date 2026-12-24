class_name StaffWeekReportView
extends RefCounted
## The staff's part of the new week's report (Cameron, 2026-12-24; it replaced the daily report of 2026-12-20). In this order:
##   1. Staff Assignment Outcomes: each person's picture with what their work brought, then the tasks left undone and their cost.
##   2. How the week's bills moved their Loyalty, and why.
## Draws what StaffWeek and RunStaffBills kept; decides nothing.


## `week` is RunStaffDay.take_staff_report's answer, `bills` RunStaffBills.take_week's.
static func rows(week: Dictionary, bills: Array, look: Dictionary) -> Array[Control]:
	var out: Array[Control] = []
	if int(week.get("days", 0)) > 0:
		_add_outcomes(out, week, look)
	_add_bills(out, bills, look)
	return out


const FIGURE := Vector2(250, 360)


## "Staff Assignment Outcomes": everyone who worked in a sideways strip, what their work brought under each, then the tasks nobody took.
static func _add_outcomes(out: Array[Control], week: Dictionary, look: Dictionary) -> void:
	var people: Dictionary = week["people"]
	var undone := 0
	var cost := {}
	for gone: Dictionary in (week["undone"] as Dictionary).values():
		undone += int(gone["count"])
		var penalty := StaffAssignmentsView.effects_text(StaffWeek.effect_list(gone["effects"]), str(gone["target_name"]))
		cost[str(gone["title"])] = penalty
	if people.is_empty() and undone == 0:
		return
	var card := OfficeFrameStyles.card(look, Text.say("staffweek.outcomes_heading"))
	card.name = "StaffWeekOutcomes"
	var column := card.get_node("Column") as VBoxContainer
	if not people.is_empty():
		var strip := HBoxContainer.new()
		strip.name = "StaffStrip"
		strip.add_theme_constant_override("separation", 20)
		for id: String in people.keys():
			strip.add_child(_person(id, people[id], look))
		var scroll := ScrollContainer.new()
		scroll.name = "StaffScroll"
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.add_child(strip)
		DragScroll.attach(scroll, false)
		column.add_child(scroll)
	if undone > 0:
		var note := UiKit.line(Text.say("staffweek.undone", {"count": undone}), "HeaderLabel")
		note.name = "TasksLeftUndone"
		column.add_child(note)
		for title: String in cost.keys():
			column.add_child(UiKit.line(Text.say("staffweek.undone_cost", {"title": title, "penalty": cost[title]}), "SmallLabel"))
	out.append(card)


static func _person(staff_id: String, outcome: Dictionary, look: Dictionary) -> Control:
	var tile := VBoxContainer.new()
	tile.name = "Outcome_" + staff_id
	tile.custom_minimum_size.x = FIGURE.x
	tile.add_theme_constant_override("separation", 6)
	var picture := PlaceholderArt.new()
	picture.kind = PlaceholderArt.Kind.CHARACTER
	picture.art_id = staff_id
	picture.custom_minimum_size = FIGURE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(picture)
	var lines: Array[String] = [str(DataDB.get_staff(staff_id).get("name", staff_id))]
	lines.append_array(outcome_lines(outcome))
	for i in lines.size():
		var label := Label.new()
		label.text = lines[i]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = FIGURE.x
		label.add_theme_color_override("font_color", look["ink"])
		if i > 0:
			label.theme_type_variation = "SmallLabel"
		tile.add_child(label)
	return tile


## "+2 District awareness", one line for each thing the week's work changed; one line saying so when it changed nothing.
static func outcome_lines(outcome: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for key: String in outcome.keys():
		var amount := int(outcome[key])
		if amount == 0:
			continue
		var organization := DataDB.get_booster(key) if key.begins_with("BO") else {}
		if not organization.is_empty():
			out.append(Text.say("staffweek.outcome_standing", {"amount": "%+d" % amount, "organization": str(organization["name_en"])}))
		else:
			out.append(Text.say("staffweek.outcome", {"amount": "%+d" % amount if key != "Funds" else Phrase.meta_amount(key, amount, true),
				"name": Text.say("assign.name_xp") if key == "XP" else key}))
	if out.is_empty():
		out.append(Text.say("staffweek.outcome_none"))
	return out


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

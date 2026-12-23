class_name StaffDayReportView
extends RefCounted
## The staff's Day report (Cameron, 2026-12-20), on the shared Office frame. Three blocks, in this order:
##   1. Needs your attention: what was left undone and what it cost (only when something was), with a pointer to the cure.
##   2. What changed: each number before and after, with the tasks that moved it.
##   3. What each person did: one line per task.
## Everything is said once. The numbers come from the report GameState keeps (the result StaffTasks.evaluate made, and the before and after
## it noted); this draws them and decides nothing.


## The whole screen for `report` (as RunStaffDay.take_staff_report gives it).
static func frame(report: Dictionary) -> OfficeScreenFrame:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	if not report.is_empty():
		rows.append_array(rows(report, look))
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("assign.report_title"), "subtitle": "", "chips": [], "rows": rows})
	return frame


## The blocks alone, for a screen that carries more above them (the new week's report).
static func rows(report: Dictionary, look: Dictionary) -> Array[Control]:
	var out: Array[Control] = []
	if report.is_empty():
		return out
	var result: Dictionary = report["result"]
	var pool: Array = report.get("pool", [])
	var date := UiKit.line(Text.say("assign.report_date", {"date": str(report.get("date", ""))}), "SmallLabel")
	date.custom_minimum_size.x = 0.0
	date.add_theme_color_override("font_color", look["on_ground_muted"])
	out.append(date)

	# 1. What was left undone.
	var attention: Array[Control] = []
	for gone: Dictionary in result["undone"]:
		var entry := StaffTasks.entry_for(pool, str(gone["uid"]))
		attention.append(UiKit.line(Text.say("assign.proj_undone", {"title": str(entry.get("title", "")),
			"penalty": StaffAssignmentsView.effects_text(gone["effects"], str(entry.get("target_name", "")))})))
	if bool(result["time_off_unused"]):
		attention.append(UiKit.line(Text.say("assign.proj_time_off_unused", {"count": Levers.whole("staff_tasks_time_off_unused_loyalty")})))
	if not attention.is_empty():
		attention.append(UiKit.line(Text.say("dayreport.attention_hint"), "SmallLabel"))
		out.append(DecisionBlock.make(look, Text.say("dayreport.attention_heading"), attention, PopupCardStyles.ALARM))

	# 2. What changed, before and after.
	var changed := OfficeFrameStyles.card(look, Text.say("dayreport.changed_heading"))
	changed.name = "DayChanged"
	var column := changed.get_node("Column") as VBoxContainer
	var any := false
	var causes := _causes(result, pool)
	var before: Dictionary = report.get("before_meta", {})
	var after: Dictionary = report.get("after_meta", {})
	for name: String in (result["meta"] as Dictionary).keys():
		var delta := int(result["meta"][name])
		if before.has(name) and after.has(name):
			column.add_child(_change(Text.say("dayreport.change_line", {"name": name, "before": int(before[name]), "after": int(after[name]),
				"delta": "%+d" % delta}), causes.get(name, [])))
		else:
			column.add_child(_change(Text.say("assign.effect_generic", {"name": name, "amount": "%+d" % delta}), causes.get(name, [])))
		any = true
	if int(result["xp"]) != 0:
		var xp_name := Text.say("assign.name_xp")
		if report.has("before_xp"):
			column.add_child(_change(Text.say("dayreport.change_line", {"name": xp_name, "before": int(report["before_xp"]),
				"after": int(report["after_xp"]), "delta": "%+d" % int(result["xp"])}), causes.get("XP", [])))
		else:
			column.add_child(_change(Text.say("assign.effect_generic", {"name": xp_name, "amount": "%+d" % int(result["xp"])}), causes.get("XP", [])))
		any = true
	var others: Array[String] = StaffAssignmentsView.projection_lines({"meta": {}, "xp": 0, "awareness": result["awareness"],
		"standing": result["standing"], "undone": [], "time_off_unused": false}, pool)
	for line: String in others:
		if line == Text.say("assign.projection_none"):
			continue
		column.add_child(_change(line, []))
		any = true
	if not any:
		column.add_child(UiKit.line(Text.say("assign.projection_none")))
	out.append(changed)

	# 3. What each person did.
	var did := OfficeFrameStyles.card(look, Text.say("dayreport.tasks_heading"))
	did.name = "DayTasks"
	var did_column := did.get_node("Column") as VBoxContainer
	var tasks := 0
	for line: Dictionary in result["lines"]:
		var entry := StaffTasks.entry_for(pool, str(line["uid"]))
		var person := str(DataDB.get_staff(str(line["staff_id"])).get("name", ""))
		var what := StaffAssignmentsView.effects_text(line["effects"], str(entry.get("target_name", "")))
		var result_text := what if not what.is_empty() else Text.say("assign.outcome_nothing")
		var text := ""
		if str(line.get("kind", "")) == StaffTasks.KIND_TIME_OFF:
			text = Text.say("assign.report_line_plain", {"name": person, "title": str(entry.get("title", "")), "result": result_text})
		else:
			text = Text.say("assign.report_line", {"name": person, "title": str(entry.get("title", "")),
				"fit": StaffAssignmentsView.fit_label(str(line["fit"])), "result": result_text})
			if str(line.get("base_fit", line["fit"])) != str(line["fit"]):
				text += " " + Text.say("assign.report_unsettled")
		did_column.add_child(UiKit.line(text))
		tasks += 1
	if tasks > 0:
		out.append(did)
	else:
		did.free()
	return out


## One change line with, under it, the tasks that moved it (when known).
static func _change(text: String, tasks: Array) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.add_child(UiKit.line(text))
	if not tasks.is_empty():
		var because := UiKit.line(Text.say("dayreport.cause", {"tasks": ", ".join(PackedStringArray(tasks))}), "SmallLabel")
		box.add_child(because)
	return box


## For each number (a meta's name, "XP"), the titles of the tasks that moved it, in order and without repeats.
static func _causes(result: Dictionary, pool: Array) -> Dictionary:
	var out := {}
	var groups: Array = []
	for line: Dictionary in result["lines"]:
		groups.append(line)
	for gone: Dictionary in result["undone"]:
		groups.append(gone)
	for item: Dictionary in groups:
		var entry := StaffTasks.entry_for(pool, str(item["uid"]))
		var title := str(entry.get("title", ""))
		for effect: Dictionary in item["effects"]:
			var name := str(effect["name"])
			if not out.has(name):
				out[name] = []
			if not (out[name] as Array).has(title):
				(out[name] as Array).append(title)
	return out

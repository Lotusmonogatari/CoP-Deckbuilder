class_name NewWeekReportView
extends RefCounted
## The report that opens a new week (Cameron, 2026-12-20), on the shared Office frame, in the same order as the other end-of-period
## screens: "Needs your attention" first (dues still owed, the penalty and withdrawn backings, unpaid or lost staff), then the whip's
## directive result, then what else changed, then the staff's last day. Draws what GameState.go_home reported; decides nothing.


## `result` is what GameState.go_home returned; `staff_report` the staff's day report (or {}); `go` the Button at the foot.
static func frame(result: Dictionary, staff_report: Dictionary, go: Button) -> OfficeScreenFrame:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	var date := UiKit.line(Text.say("office.new_week_body", {"date": str(result.get("date", ""))}), "SmallLabel")
	date.custom_minimum_size.x = 0.0
	date.add_theme_color_override("font_color", look["on_ground_muted"])
	rows.append(date)

	var dues: Dictionary = result.get("dues", {})
	var attention: Array[Control] = []
	if not dues.is_empty() and int(dues.get("total", 0)) > 0:
		if int(dues.get("owed", 0)) > 0:
			attention.append(UiKit.line(Text.say("dues.owed_line", {"yen_owed": int(dues["owed"])})))
		if bool(dues.get("penalized", false)):
			attention.append(UiKit.line(Text.say("dues.penalty_line")))
			var withdrawn: Array = dues.get("withdrawn", [])
			if not withdrawn.is_empty():
				attention.append(UiKit.line(Text.say("dues.cancelled_line", {"names": ", ".join(PackedStringArray(withdrawn))})))
	attention.append_array(StaffLoyaltyView.week_rows(result.get("staff", {})))
	if not attention.is_empty():
		rows.append(DecisionBlock.make(look, Text.say("dayreport.attention_heading"), attention, PopupCardStyles.ALARM))

	var directive_lines: Array = result.get("directive", [])
	if not directive_lines.is_empty():
		var directive := OfficeFrameStyles.card(look, Text.say("newweek.directive_heading"))
		directive.name = "WeekDirective"
		for line: String in directive_lines:
			directive.get_node("Column").add_child(UiKit.line(line))
		rows.append(directive)

	var changed := OfficeFrameStyles.card(look, Text.say("newweek.changed_heading"))
	changed.name = "WeekChanged"
	var column := changed.get_node("Column") as VBoxContainer
	if not dues.is_empty():
		if int(dues.get("total", 0)) <= 0:
			column.add_child(UiKit.line(Text.say("dues.none_line")))
		else:
			column.add_child(UiKit.line(Text.say("dues.paid_line", {"yen_paid": int(dues.get("paid", 0))})))
	var more: Array = []
	more.append_array(result.get("awareness", []))
	more.append_array(result.get("campaign", []))
	for line: String in more:
		column.add_child(UiKit.line(line))
	if column.get_child_count() > 0:
		rows.append(changed)
	else:
		changed.free()

	rows.append_array(StaffDayReportView.rows(staff_report, look))
	var screen := OfficeScreenFrame.new()
	screen.setup({"title": Text.say("office.new_week_title"), "subtitle": "", "chips": [], "rows": rows, "footer": go})
	return screen

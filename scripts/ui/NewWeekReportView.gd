class_name NewWeekReportView
extends RefCounted
## The report that opens a new week (Cameron, 2026-12-20), on the shared Office frame, in the same order as the other end-of-period
## screens: "Needs your attention" first (dues still owed, the penalty and withdrawn backings, unpaid or lost staff), then the whip's
## directive result, then what else changed, then the staff's week (their work, and how the week's bills moved their Loyalty). Draws what GameState.go_home reported; decides nothing.

## How large an icon with its change under it is drawn.
const CHIP := 132.0


## `result` is what GameState.go_home returned; `staff_week` the staff's week (or {}) and `staff_bills` how bills moved them; `go` the Button at the foot.
static func frame(result: Dictionary, staff_week: Dictionary, staff_bills: Array, go: Button) -> OfficeScreenFrame:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	var date := UiKit.line(Text.say("office.new_week_body", {"date": str(result.get("date", ""))}), "SmallLabel")
	date.custom_minimum_size.x = 0.0
	date.add_theme_color_override("font_color", look["on_ground_muted"])
	rows.append(date)

	if not (result.get("trip", []) as Array).is_empty():
		var trip := OfficeFrameStyles.card(look, Text.say("trip.report_heading"))
		trip.name = "WeekTrip"
		for line: String in result["trip"]:
			trip.get_node("Column").add_child(UiKit.line(line))
		rows.append(trip)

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
	if bool(result.get("exhausted", false)):
		attention.append(UiKit.line(Text.say("newweek.exhausted")))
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

	rows.append(_parties_card(result.get("parties", []), dues, look))
	# Name recognition's standing moves: each organization's icon with its change under it (Cameron, 2026-12-28).
	var standing: Array = result.get("awareness_standing", [])
	var standing_lines: Array = []
	for entry: Dictionary in standing:
		standing_lines.append(str(entry["line"]))
	if not standing.is_empty():
		var drift := OfficeFrameStyles.card(look, Text.say("newweek.drift_heading"))
		drift.name = "WeekDrift"
		_add_standing(drift.get_node("Column"), standing, Text.say("newweek.standing_block"), look)
		rows.append(drift)
	var changed := OfficeFrameStyles.card(look, Text.say("newweek.changed_heading"))
	changed.name = "WeekChanged"
	var column := changed.get_node("Column") as VBoxContainer
	var more: Array = []
	for line: Variant in result.get("awareness", []):
		if not standing_lines.has(str(line)):
			more.append(line)
	more.append_array(result.get("campaign", []))
	for line: String in more:
		column.add_child(UiKit.line(line))
	if not more.is_empty():
		rows.append(changed)
	else:
		changed.free()

	# A country the player has been to, or one in the news, has its own card; the others share one, a line each.
	var others: Array = []
	for report: Dictionary in result.get("bars", []):
		if bool(report["visited"]) or int(report["moment_change"]) != 0:
			rows.append(_bar_card(report, look))
		else:
			others.append(report)
	if not others.is_empty():
		rows.append(_other_bars_card(others, look))
	var donors := _donors_card(result.get("bars", []), look)
	if donors != null:
		rows.append(donors)
	rows.append_array(StaffWeekReportView.rows(staff_week, staff_bills, look))
	var screen := OfficeScreenFrame.new()
	screen.setup({"title": Text.say("office.new_week_title"), "subtitle": "", "chips": [], "rows": rows, "footer": go})
	return screen


## The parties whose opinion of the player moved over the week, each party's icon with the change under it, and what became of the dues.
static func _parties_card(changes: Array, dues: Dictionary, look: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("newweek.party_heading"))
	card.name = "WeekParties"
	var column := card.get_node("Column") as VBoxContainer
	if not dues.is_empty():
		column.add_child(UiKit.line(Text.say("dues.none_line") if int(dues.get("total", 0)) <= 0 else Text.say("dues.paid_line", {"yen_paid": int(dues.get("paid", 0))})))
	if changes.is_empty():
		column.add_child(UiKit.line(Text.say("newweek.party_none")))
		return card
	column.add_child(UiKit.line(Text.say("newweek.party_line")))
	var icons := _icon_row("PartyIcons")
	for change: Dictionary in changes:
		icons.add_child(OrgChip.clear(str(change["id"]), int(change["change"]), CHIP, look, int(change["now"])))
	column.add_child(icons)
	return card


static func _icon_row(node_name: String) -> HFlowContainer:
	var icons := HFlowContainer.new()
	icons.name = node_name
	icons.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(10.0)))
	icons.add_theme_constant_override("v_separation", int(OfficeFrameStyles.len_px(8.0)))
	return icons


## A line, then the icons of the organizations that moved, the change under each. One moved by two effects shows once, with the sum.
static func _add_standing(column: Node, entries: Array, words: String, look: Dictionary) -> void:
	var by_id := {}
	for entry: Dictionary in entries:
		for id: Variant in entry["ids"]:
			by_id[str(id)] = int(by_id.get(str(id), 0)) + int(entry["amount"])
	column.add_child(UiKit.line(words))
	var icons := _icon_row("StandingIcons")
	for id: String in by_id:
		if by_id[id] != 0:
			icons.add_child(OrgChip.clear(id, by_id[id], CHIP, look, int(GameState.booster_standing.get(id, 0))))
	column.add_child(icons)


## What the donor groups gave this week (RunExtremes.pay_donors), or null when none did.
static func _donors_card(reports: Array, look: Dictionary) -> Control:
	var lines: Array[String] = []
	for report: Dictionary in reports:
		for donor: Dictionary in report.get("donors", []):
			lines.append(Text.say("newweek.donor_line", {"group": str(donor["name"]), "funds": int(donor["funds"]), "yen_campaign": int(donor["campaign"])}))
	if lines.is_empty():
		return null
	var over := 0
	for report: Dictionary in reports:
		for donor: Dictionary in report.get("donors", []):
			over += int(donor.get("over", 0))
	if over > 0:
		lines.append(RunMeta.funds_over_line(GameState, over))
	var card := OfficeFrameStyles.card(look, Text.say("newweek.donor_heading"))
	card.name = "WeekDonors"
	for line: String in lines:
		card.get_node("Column").add_child(UiKit.line(line))
	return card


## The bars that only drifted, in countries the player has not been to: where each stands and by how much it moved.
static func _other_bars_card(reports: Array, look: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("newweek.bars_elsewhere"))
	card.name = "WeekBarsElsewhere"
	var icons := _icon_row("CountryIcons")
	for report: Dictionary in reports:
		icons.add_child(OrgChip.clear(str(report["bar_id"]), int(report["after"]) - int(report["before"]), CHIP, look, int(report["after"])))
	card.get_node("Column").add_child(icons)
	return card


## An alignment bar's week (RunBars.settle_week): where it stands now, what moved it, and what it paid.
static func _bar_card(report: Dictionary, look: Dictionary) -> Control:
	var bar := AlignmentBars.find(DataDB.bars, str(report["bar_id"]))
	var after := int(report["after"])
	var card := OfficeFrameStyles.card(look, Text.say("newweek.bar_heading", {"bar": str(bar.get("name", "")), "value": after,
		"band": AlignmentBars.band_at(DataDB.bar_bands, bar, after)}))
	card.name = "WeekBar_" + str(report["bar_id"])
	var column := card.get_node("Column") as VBoxContainer
	var drift := int(report["drift"])
	column.add_child(UiKit.line(Text.say("bars.no_drift") if bool(report.get("drift_stopped", false)) else Text.say("newweek.bar_still") if drift == 0 else Text.say("newweek.bar_drift", {"change": "%+d" % drift})))
	if int(report["moment_change"]) != 0:
		column.add_child(UiKit.line(Text.say("newweek.bar_moment", {"title": moment_title(str(report["moment"])), "change": "%+d" % int(report["moment_change"])})))
	if int(report["party"]) != 0 or int(report["funds"]) != 0:
		column.add_child(UiKit.line(Text.say("newweek.bar_paid", {"party": "%+d" % int(report["party"]), "funds": int(report["funds"])})))
	if int(report.get("funds_over", 0)) > 0:
		column.add_child(UiKit.line(RunMeta.funds_over_line(GameState, int(report["funds_over"]))))
	var paid: Array = []
	for id: String in report["organizations"]:
		paid.append({"amount": int(report["organizations"][id]), "ids": [id]})
	if not paid.is_empty():
		_add_standing(column, paid, Text.say("newweek.bar_standing"), look)
	return card


static func moment_title(moment_id: String) -> String:
	for moment: Dictionary in DataDB.bar_moments:
		if str(moment.get("moment_id", "")) == moment_id:
			return str(moment.get("title", ""))
	return ""

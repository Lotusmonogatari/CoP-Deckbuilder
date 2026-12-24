class_name NewWeekReportView
extends RefCounted
## The report that opens a new week (Cameron, 2026-12-20), on the shared Office frame, in the same order as the other end-of-period
## screens: "Needs your attention" first (dues still owed, the penalty and withdrawn backings, unpaid or lost staff), then the whip's
## directive result, then what else changed, then the staff's week (their work, and how the week's bills moved their Loyalty). Draws what GameState.go_home reported; decides nothing.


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

	var changed := OfficeFrameStyles.card(look, Text.say("newweek.changed_heading"))
	changed.name = "WeekChanged"
	var column := changed.get_node("Column") as VBoxContainer
	if not dues.is_empty():
		if int(dues.get("total", 0)) <= 0:
			column.add_child(UiKit.line(Text.say("dues.none_line")))
		else:
			column.add_child(UiKit.line(Text.say("dues.paid_line", {"yen_paid": int(dues.get("paid", 0))})))
	# Name recognition's standing moves are blocked by amount, each organization shown by its icon (Cameron, 2026-12-20), not listed by name.
	var standing: Array = result.get("awareness_standing", [])
	var standing_lines: Array = []
	for entry: Dictionary in standing:
		standing_lines.append(str(entry["line"]))
	for block: Control in _standing_blocks(standing):
		column.add_child(block)
	var more: Array = []
	for line: Variant in result.get("awareness", []):
		if not standing_lines.has(str(line)):
			more.append(line)
	more.append_array(result.get("campaign", []))
	for line: String in more:
		column.add_child(UiKit.line(line))
	if column.get_child_count() > 0:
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


## One block for each amount (largest drop first): the words "standing with these organizations changes by -5" and the organizations' icons
## in a wrapping row, the name on each icon's tooltip. An organization named by two effects of the same amount shows once.
static func _standing_blocks(entries: Array, wording: Callable = _by_name_recognition) -> Array[Control]:
	var by_amount := {}
	for entry: Dictionary in entries:
		var amount := int(entry["amount"])
		if not by_amount.has(amount):
			by_amount[amount] = []
		for id: Variant in entry["ids"]:
			if not (by_amount[amount] as Array).has(str(id)):
				(by_amount[amount] as Array).append(str(id))
	var amounts: Array = by_amount.keys()
	amounts.sort()
	var out: Array[Control] = []
	for amount: int in amounts:
		var block := VBoxContainer.new()
		block.name = "StandingBlock_%d" % amount
		block.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(6.0)))
		block.add_child(UiKit.line(wording.call("%+d" % amount)))
		var icons := HFlowContainer.new()
		icons.name = "StandingIcons"
		icons.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(8.0)))
		icons.add_theme_constant_override("v_separation", int(OfficeFrameStyles.len_px(8.0)))
		for id: String in by_amount[amount]:
			var icon := TextureRect.new()
			icon.name = "StandingIcon_" + id
			icon.texture = ArtLoader.icon(id)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(30.0), OfficeFrameStyles.len_px(30.0))
			icon.tooltip_text = str(DataDB.get_booster(id).get("name_en", id))
			icons.add_child(icon)
		block.add_child(icons)
		out.append(block)
	return out


## What the donor groups gave this week (RunExtremes.pay_donors), or null when none did.
static func _donors_card(reports: Array, look: Dictionary) -> Control:
	var lines: Array[String] = []
	for report: Dictionary in reports:
		for donor: Dictionary in report.get("donors", []):
			lines.append(Text.say("newweek.donor_line", {"group": str(donor["name"]), "funds": int(donor["funds"]), "yen_campaign": int(donor["campaign"])}))
	if lines.is_empty():
		return null
	var card := OfficeFrameStyles.card(look, Text.say("newweek.donor_heading"))
	card.name = "WeekDonors"
	for line: String in lines:
		card.get_node("Column").add_child(UiKit.line(line))
	return card


## The bars that only drifted, in countries the player has not been to: where each stands and by how much it moved.
static func _other_bars_card(reports: Array, look: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("newweek.bars_elsewhere"))
	card.name = "WeekBarsElsewhere"
	for report: Dictionary in reports:
		var change := int(report["after"]) - int(report["before"])
		card.get_node("Column").add_child(UiKit.line(Text.say("newweek.bar_line" if change != 0 else "newweek.bar_line_still", {
			"bar": str(AlignmentBars.find(DataDB.bars, str(report["bar_id"])).get("name", "")), "value": int(report["after"]), "change": "%+d" % change})))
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
	var paid: Array = []
	for id: String in report["organizations"]:
		paid.append({"amount": int(report["organizations"][id]), "ids": [id]})
	for block: Control in _standing_blocks(paid, func(count: String) -> String: return Text.say("newweek.bar_standing", {"count": count})):
		column.add_child(block)
	return card


static func _by_name_recognition(count: String) -> String:
	return Text.say("newweek.standing_block", {"count": count})


static func moment_title(moment_id: String) -> String:
	for moment: Dictionary in DataDB.bar_moments:
		if str(moment.get("moment_id", "")) == moment_id:
			return str(moment.get("title", ""))
	return ""

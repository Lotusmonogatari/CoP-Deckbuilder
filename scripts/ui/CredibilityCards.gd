class_name CredibilityCards
extends RefCounted
## The two cards at the top of the Upkeep tab (2026-12-28, Cameron, in place of a page of sentences): the slips and Blunders! on the record,
## then Credibility, which answers the Rumor! a Blunder! can start. Credibility is one bar with a mark where each answer can be paid for,
## and five group bars in the color of the suit each group listens to. Tapping a group opens what its number is made of: the cards played,
## and its organizations as icons with where each stands. Every sentence is a Text row; nothing here decides a rule.


static func cards(look: Dictionary) -> Array[Control]:
	return [slips_card(look), credibility_card(look)]


static func slips_card(look: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("blunder.card_title"))
	card.name = "BlunderCounterCard"
	var column := card.get_node("Column") as VBoxContainer
	var progress := RunAwareness.progress(GameState)
	column.add_child(_pair("SlipsTotal", Text.say("blunder.slips_label"), str(int(progress["total"]))))
	column.add_child(_pair("BlunderCount", Text.say("blunder.count_label"), str(int(progress["count"]))))
	column.add_child(_small(Text.say("blunder.leads_to")))
	return card


static func credibility_card(look: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("credibility.title"))
	card.name = "CredibilityCard"
	var column := card.get_node("Column") as VBoxContainer
	var value := RunCapital.credibility_now(GameState)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(10.0)))
	var number := _number(str(value), 2.0)
	number.name = "CredibilityValue"
	top.add_child(number)
	var costs := {"rumor": Accusations.answer_credibility("rumor"), "scandal": Accusations.answer_credibility("scandal")}
	var bar := _bar(look, value, look["accent"], 16.0)
	bar.name = "CredibilityBar"
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for kind: String in costs:
		bar.add_child(_mark(look, "Mark_" + kind, float(costs[kind]) / 100.0))
	top.add_child(bar)
	column.add_child(top)
	column.add_child(_small(Text.say("credibility.answers", costs)))
	for segment: Dictionary in RunCapital.segment_rows(GameState):
		_add_group(column, look, segment)
	return card


## One group: its name, its suit, its number, its bar, and the part a tap opens.
static func _add_group(column: VBoxContainer, look: Dictionary, segment: Dictionary) -> void:
	var id := str(segment["segment_id"])
	var suit := str(segment["suit"])
	var group := VBoxContainer.new()
	group.name = "Group_" + id
	group.add_theme_constant_override("separation", 0)
	column.add_child(group)
	var head := Button.new()
	head.name = "Segment_" + id
	head.focus_mode = Control.FOCUS_NONE
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		head.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	head.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	var title := Label.new()
	title.text = str(segment["name"])
	title.set_meta(UiKit.ONE_LINE_META, true)
	row.add_child(title)
	row.add_child(VenueViews.suit_chip(suit))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	row.add_child(_number(str(int(segment["favorability"])), 1.0))
	var sign_label := Label.new()
	sign_label.name = "OpenSign"
	sign_label.text = "+"
	sign_label.custom_minimum_size.x = OfficeFrameStyles.len_px(14.0)
	sign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_label.set_meta(UiKit.ONE_LINE_META, true)
	row.add_child(sign_label)
	for part: Node in row.get_children():
		(part as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(row)
	group.add_child(head)
	group.add_child(_bar(look, int(segment["favorability"]), VenueViews.suit_color(suit), 10.0))
	var inside := _detail(look, segment)
	inside.visible = false
	group.add_child(inside)
	head.pressed.connect(_toggle.bind(column, id))


## Opens one group and closes the others; a tap on the open one closes it.
static func _toggle(column: VBoxContainer, id: String) -> void:
	for group: Node in column.get_children():
		if not str(group.name).begins_with("Group_"):
			continue
		var inside := group.get_node("Detail") as Control
		inside.visible = group.name == "Group_" + id and not inside.visible
		(group.find_child("OpenSign", true, false) as Label).text = "-" if inside.visible else "+"


static func _detail(look: Dictionary, segment: Dictionary) -> Control:
	var margin := MarginContainer.new()
	margin.name = "Detail"
	margin.add_theme_constant_override("margin_top", int(OfficeFrameStyles.len_px(8.0)))
	margin.add_theme_constant_override("margin_bottom", int(OfficeFrameStyles.len_px(8.0)))
	var box := VBoxContainer.new()
	margin.add_child(box)
	var suit := str(segment["suit"])
	var target := Levers.whole("segment_suit_use_target")
	var played := mini(int(segment["plays"]), target)
	box.add_child(_pair("CardsPlayed", Text.say("segments.cards", {"suit": suit, "weeks": Levers.whole("segment_suit_use_weeks")}),
		Text.say("segments.count", {"count": played, "target": target})))
	box.add_child(_bar(look, roundi(100.0 * played / maxi(1, target)), VenueViews.suit_color(suit), 6.0))
	var icons := HFlowContainer.new()
	icons.name = "Organizations"
	icons.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(12.0)))
	for org: Variant in segment["org_ids"]:
		var standing := int(GameState.booster_standing.get(str(org), 0))
		var cell := OrgChip.clear(str(org), 0, OfficeFrameStyles.len_px(44.0), look, standing)
		(cell.get_node("Change") as Label).text = str(standing)
		icons.add_child(cell)
	box.add_child(icons)
	if int(segment["debit"]) > 0:
		box.add_child(_small(Text.say("segments.debit", {"debit": int(segment["debit"])})))
	return margin


static func _bar(look: Dictionary, value: int, color: Color, height: float) -> ProgressBar:
	var bar := ReputationView.bar(look, value)
	bar.custom_minimum_size.y = OfficeFrameStyles.len_px(height)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = color
	var track := bar.get_theme_stylebox("background") as StyleBoxFlat
	track.set_border_width_all(maxi(1, int(OfficeFrameStyles.len_px(1.0))))
	track.border_color = look["muted"]
	return bar


static func _mark(look: Dictionary, node_name: String, at: float) -> ColorRect:
	var mark := ColorRect.new()
	mark.name = node_name
	mark.color = look["down"]
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.anchor_left = at
	mark.anchor_right = at
	mark.anchor_bottom = 1.0
	mark.offset_right = OfficeFrameStyles.len_px(2.0)
	mark.offset_top = -OfficeFrameStyles.len_px(3.0)
	mark.offset_bottom = OfficeFrameStyles.len_px(3.0)
	return mark


static func _number(text: String, times: float) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = "HeaderLabel"
	label.add_theme_font_size_override("font_size", OfficeFrameStyles.px((LevelBriefingStyles.SIZE_HEADING + 2.0) * times))
	label.set_meta(UiKit.ONE_LINE_META, true)
	return label


static func _small(text: String) -> Label:
	var label := UiKit.line(text, "SmallLabel")
	label.custom_minimum_size.x = 0.0
	return label


## Words on the left, a number on the right.
static func _pair(node_name: String, words: String, number: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = node_name
	var label := UiKit.line(words)
	label.custom_minimum_size.x = 0.0
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	row.add_child(_number(number, 1.0))
	return row

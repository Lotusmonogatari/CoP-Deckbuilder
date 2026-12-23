class_name EventsView
extends RefCounted
## Draws the Events screen (P13, 2026-11-20) from EventsModel's data: the Decision! banner for a dated event coming up (never a
## buy row: it has no price and no button), and one card for every event that can be arranged here with its location badge,
## its cost and hours, the reason in red when it cannot be arranged now, and an "Arrange it" button (greyed then). Draws
## only: it reads no game state.


## The red banner for one dated event coming up: its kind tag, day, office and hours, the title and one line. It is set by
## the calendar, so it has no price and no button.
static func decision_banner(look: Dictionary, event: Dictionary) -> Control:
	var card := OfficeFrameStyles.danger_card(look, Text.say("event.decision_banner"))
	card.name = "Decision_" + str(event["event_id"])
	var column := card.get_node("Column") as VBoxContainer
	var meta := UiKit.line(str(event["meta"]), "SmallLabel")
	meta.custom_minimum_size.x = 0.0
	column.add_child(meta)
	var title := Label.new()
	title.name = "DecisionTitle"
	title.text = str(event["title"])
	title.theme_type_variation = "HeaderLabel"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	for text: String in [str(event["flavor"]), str(event["moves"])]:
		if not text.is_empty():
			var line := UiKit.line(text, "SmallLabel")
			line.custom_minimum_size.x = 0.0
			column.add_child(line)
	return card


## One Optional Decision! scene open now: the tag, how long is left, the title and a line about it, the office badge, the reason in
## red when it cannot be opened from here and an "Open it" button (greyed then). Never priced.
static func optional_card(look: Dictionary, entry: Dictionary, on_open: Callable) -> Control:
	var card := OfficeFrameStyles.danger_card(look, Text.say("popup.tag_decision"))
	card.name = "Optional_" + str(entry["event_id"])
	var column := card.get_node("Column") as VBoxContainer
	var meta := UiKit.line(str(entry["meta"]) + " · " + str(entry["badge"]), "SmallLabel")
	meta.name = "OptionalMeta"
	meta.custom_minimum_size.x = 0.0
	column.add_child(meta)
	var title := Label.new()
	title.text = str(entry["title"])
	title.theme_type_variation = "HeaderLabel"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	if not str(entry["flavor"]).is_empty():
		var line := UiKit.line(str(entry["flavor"]), "SmallLabel")
		line.custom_minimum_size.x = 0.0
		column.add_child(line)
	var refusal := str(entry["refusal"])
	if not refusal.is_empty():
		var why := UiKit.line(refusal)
		why.name = "OptionalRefusal"
		why.custom_minimum_size.x = 0.0
		why.add_theme_color_override("font_color", look["down"])
		column.add_child(why)
	var button := Button.new()
	button.name = str(entry["node"])
	button.text = Text.say("event.optional_open")
	button.disabled = not refusal.is_empty()
	button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	OfficeFrameStyles.dress_card_button(button, look, refusal.is_empty())
	if refusal.is_empty():
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(on_open.bind(str(entry["event_id"])))
	column.add_child(button)
	return card


## The Rumor! the player let stand and has not answered (P21 phase D): what it is, the days before it grows, and a button that puts it back on a card.
static func rumor_card(look: Dictionary, status: Dictionary, on_open: Callable) -> Control:
	var card := OfficeFrameStyles.danger_card(look, Text.say("rumor.title"))
	card.name = "OpenRumor"
	var column := card.get_node("Column") as VBoxContainer
	var line := UiKit.line(Text.say("rumor.open", {"days": int(status["days"])}), "SmallLabel")
	line.custom_minimum_size.x = 0.0
	column.add_child(line)
	var button := Button.new()
	button.name = "OpenRumorButton"
	button.text = Text.say("rumor.open_button", {"days": int(status["days"])})
	button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	OfficeFrameStyles.dress_card_button(button, look, true)
	button.pressed.connect(Haptics.confirm)
	button.pressed.connect(on_open)
	column.add_child(button)
	return card


## The party whip's Directive for the week (Cameron, 2026-11-30): the whip's picture, who speaks and what they say, the goal, and beside the
## goal the live change in that organization's standing, coloured by whether it moves the way the Directive asks. `view` is
## RunDirective.weekly_directive_view(). Draws only.
static func directive_card(look: Dictionary, view: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("directive.title"))
	card.name = "DirectiveCard"
	var column := card.get_node("Column") as VBoxContainer
	var top := HBoxContainer.new()
	top.name = "DirectiveTop"
	top.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(14.0)))
	column.add_child(top)
	var picture := PlaceholderArt.new()
	picture.name = "WhipPicture"
	picture.kind = PlaceholderArt.Kind.CHARACTER
	picture.art_id = str(view["whip_id"])
	picture.expression = "neutral"
	picture.show_label = false
	picture.trim_margins = true
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# A fixed frame, so the picture cannot stretch the card to its own height.
	var frame := Control.new()
	frame.name = "WhipFrame"
	frame.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(84.0), OfficeFrameStyles.len_px(140.0))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	frame.clip_contents = true
	frame.add_child(picture)
	top.add_child(frame)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(6.0)))
	top.add_child(words)
	var who := UiKit.line(Text.say("directive.from", {"whip": str(view["whip"]), "title": str(view["whip_title"])}), "SmallLabel")
	who.name = "WhipName"
	who.custom_minimum_size.x = 0.0
	words.add_child(who)
	var cue := UiKit.line(str(view["cue"]))
	cue.name = "WhipCue"
	cue.custom_minimum_size.x = 0.0
	words.add_child(cue)
	var target := int(view["target"])
	var goal_row := HBoxContainer.new()
	goal_row.name = "DirectiveGoalRow"
	goal_row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(10.0)))
	column.add_child(goal_row)
	var goal := UiKit.line(Text.say("directive.target_up" if target > 0 else "directive.target_down",
		{"booster": str(view["booster"]), "count": absi(target)}))
	goal.name = "DirectiveGoal"
	goal.custom_minimum_size.x = 0.0
	goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	goal_row.add_child(goal)
	var moved := int(view["moved"])
	var change_text := Text.say("directive.current_change", {"change": "%+d" % moved})
	# Good ink when the standing is moving the way the Directive asks (a fall for a negative target), the other ink when it moves against it.
	# (Nothing moved yet: a button in the muted ink. A chip here wrapped its words letter by letter in the narrow row: the text sweep caught it.)
	var change := OfficeFrameStyles.signed_button(look, "DirectiveChange", change_text, moved if target > 0 else -moved, moved == 0)
	change.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	goal_row.add_child(change)
	return card


## One event that can be arranged here. `on_arrange` is called with the event's id when Arrange it is pressed (never when
## it is greyed).
static func event_card(look: Dictionary, event: Dictionary, on_arrange: Callable) -> Control:
	var card := OfficeFrameStyles.card(look)
	card.name = "EventCard_" + str(event["event_id"])
	var column := card.get_node("Column") as VBoxContainer
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	column.add_child(top)
	var title := UiKit.line(str(event["line"]))
	title.name = "EventLine"
	title.custom_minimum_size.x = 0.0
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var badge_holder := MarginContainer.new()
	badge_holder.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var badge := Label.new()
	badge.name = "LocationBadge"
	badge.text = str(event["badge"])
	badge.set_meta(UiKit.ONE_LINE_META, true)
	badge.autowrap_mode = TextServer.AUTOWRAP_OFF
	badge.add_theme_font_size_override("font_size", OfficeFrameStyles.px(LevelBriefingStyles.SIZE_SMALL))
	badge.add_theme_stylebox_override("normal", LevelBriefingStyles.chip_box(look))
	badge_holder.add_child(badge)
	top.add_child(badge_holder)
	var refusal := str(event["refusal"])
	if not refusal.is_empty():
		var why := UiKit.line(refusal)
		why.name = "EventRefusal"
		why.custom_minimum_size.x = 0.0
		why.add_theme_color_override("font_color", look["down"])
		column.add_child(why)
	var button := Button.new()
	button.name = str(event["node"])
	button.text = Text.say("event.arrange")
	button.disabled = not refusal.is_empty()
	button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	OfficeFrameStyles.dress_card_button(button, look, refusal.is_empty())
	if refusal.is_empty():
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(on_arrange.bind(str(event["event_id"])))
	column.add_child(button)
	return card

class_name VenueActivityViews
extends RefCounted
## The card for one costed venue activity (2026-11-24): its name, what it costs and gives before it is done, how many times are left
## today, how often it was done (only where it has gifts, which stay a surprise), and a button that does it or says why it cannot.
## Draws what GameState tells it; nothing here decides a rule. Every sentence is a Text row or the workbook's own result text.


## One card. `on_do` is called with the activity ID when the button is pressed; `on_open` with the venue ID for an activity that opens a
## page instead (the Speech Coach's Rhetoric Training).
static func card(look: Dictionary, activity: Dictionary, on_do: Callable, on_open: Callable = Callable()) -> PanelContainer:
	var id := str(activity.get("activity_id", ""))
	var card := OfficeFrameStyles.card(look, str(activity.get("name", id)))
	card.name = "ActivityCard_" + id
	var column := card.get_node("Column") as VBoxContainer
	if str(activity.get("kind", "")) == "train":
		var open := Button.new()
		open.name = "Activity_" + str(activity.get("venue_id", ""))   # the name the Speech Coach's button has always had
		open.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
		open.text = Text.say("venue.act_open")
		OfficeFrameStyles.dress_card_button(open, look, true)
		open.pressed.connect(on_open.bind(str(activity.get("venue_id", ""))))
		column.add_child(open)
		return card
	var built := VenueRules.is_built(activity)
	if built:
		var cost := cost_text(activity)
		column.add_child(_line("ActCost", Text.say("venue.act_costs", {"list": cost}) if not cost.is_empty() else Text.say("venue.act_free")))
		var gives := RunVenues.activity_gives_lines(GameState, activity)
		if not gives.is_empty():
			column.add_child(_line("ActGives", Text.say("venue.act_gives", {"list": ", ".join(PackedStringArray(gives))})))
		elif VenueActivities.has_milestones(DataDB.venue_milestones, id):
			column.add_child(_line("ActGives", Text.say("venue.act_counted")))
		var left := RunVenues.activity_left_today(GameState, id)
		if left >= 0:
			column.add_child(_line("ActLeft", Text.say("venue.act_left", {"count": left, "limit": int(activity.get("per_day", 0))})))
		var left_week := RunVenues.activity_left_this_week(GameState, id)
		if left_week >= 0:
			column.add_child(_line("ActLeftWeek", Text.say("venue.act_left_week", {"count": left_week, "limit": int(activity.get("per_week", 0))})))
		if VenueActivities.has_milestones(DataDB.venue_milestones, id):
			column.add_child(_line("ActTimes", Text.say("venue.act_times", {"count": RunVenues.activity_times_done(GameState, id)})))
	var visit := VenueRules.deals_lines(activity)   # a chat or a watch beside other activities (the Tokyo sites): a visit, then its lines
	var why := RunVenues.venue_visit_refusal(GameState, str(activity.get("venue_id", ""))) if visit else RunVenues.activity_refusal(GameState, id)
	var button := Button.new()
	button.name = "Activity_" + id
	button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
	button.text = _do_words(activity, LevelBriefingStyles.in_city(look)) if why.is_empty() else why
	button.disabled = not why.is_empty()
	OfficeFrameStyles.dress_card_button(button, look, why.is_empty())
	if why.is_empty():
		button.pressed.connect(on_open.bind(str(activity.get("venue_id", ""))) if visit else on_do.bind(id))
	if LevelBriefingStyles.in_city(look) and why.is_empty():
		_beside(card, column, button, look)
	else:
		column.add_child(button)
	return card


## A city's card: its words on the left and a filled button on the right, in the colour of the card's frame.
static func _beside(card: PanelContainer, column: VBoxContainer, button: Button, look: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.name = "Row"
	row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(12.0)))
	card.remove_child(column)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(3.0)))
	row.add_child(column)
	row.add_child(button)
	card.add_child(row)
	CityLook.dress_filled(button, int(look["turn"]) - 1)
	button.autowrap_mode = TextServer.AUTOWRAP_OFF
	button.set_meta(UiKit.ONE_LINE_META, true)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER


## The button names the activity and its price; the narrow one beside a city's card, only the price.
static func _do_words(activity: Dictionary, narrow: bool) -> String:
	var cost := cost_text(activity)
	if not narrow and not cost.is_empty() and str(activity.get("name", "")).contains(cost):
		return str(activity["name"])   # "Place 1,000円 in the saisenbako" has said it
	var words := {"activity": str(activity.get("name", "")), "cost": cost if not cost.is_empty() else Text.say("venue.activity_free")}
	return Text.say("venue.act_do_short", words) if narrow else Text.say("venue.act_do", words)


## "2 hours · 15,000円", or "" for an activity that is free.
static func cost_text(activity: Dictionary) -> String:
	var cost := VenueRules.visit_cost(activity)
	var parts: Array[String] = []
	if int(cost["hours"]) > 0:
		parts.append(Text.say("venue.cost_hours", {"count": int(cost["hours"])}))
	if int(cost["funds"]) > 0:
		parts.append(Text.say("venue.cost_funds", {"count": int(cost["funds"])}))
	return " · ".join(PackedStringArray(parts))


static func _line(node_name: String, text: String) -> Label:
	var label := UiKit.line(text, "SmallLabel")
	label.name = node_name
	label.custom_minimum_size.x = 0.0
	return label

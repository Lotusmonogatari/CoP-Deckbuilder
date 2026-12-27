class_name CityViews
extends RefCounted
## The pages that only a city abroad has, drawn in its look (2026-12-25, from Cameron's mock-ups): the city map the player lands on, with the
## alignment bar, the places as signs and the two ways on; the Levels list under the city's skyline. They draw what they are given; every
## sentence is a Text row and every rule stays where it was.

const PLACE_HEIGHT := 92.0
const SIGN_WIDTH := 46.0
const PILL_ROOM := 236.0
## How far a place's sign is set in from the other edge, so the signs step from side to side down the street.
const PLACE_INSET := 24.0


## What the top of a city page says: the day, the hours left and the Funds.
static func status_chips() -> Array[String]:
	var day := RunCalendar.calendar_date_text(GameState)
	var weekday := RunCalendar.calendar_weekday_text(GameState).strip_edges()
	if not weekday.is_empty() and weekday.unicode_at(0) < 128:
		day = "%s %s" % [weekday.left(3), day]
	return [day, Text.say("city.hours_left", {"count": RunCalendar.work_hours_left(GameState)}), Phrase.meta_amount("Funds", int(GameState.meta.get("Funds", 0)), false)]


## Several facts in one quiet pill, each in its own colour.
static func status_pill(facts: Array) -> Control:
	var pill := PanelContainer.new()
	pill.name = "FrameChip"
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := CityLook.quiet_box(6.0)
	box.set_corner_radius_all(int(OfficeFrameStyles.len_px(UiStyle.number("radius_px", "pill", 18.0))))
	box.content_margin_left = OfficeFrameStyles.len_px(14.0)
	box.content_margin_right = OfficeFrameStyles.len_px(14.0)
	pill.add_theme_stylebox_override("panel", box)
	var row: Container = HFlowContainer.new() if TextScale.factor(Layout.text_size_setting, DataDB.balance) > 1.05 else HBoxContainer.new()
	row.name = "ChipFacts"
	row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(12.0)))
	pill.add_child(row)
	var inks := ["brief_ink", "label", "label_b"]
	# Beside the way back there is room for about this much: a longer line of facts is set a little smaller, so the page stays as wide as the phone.
	var wide := CityLook.font("strong").get_string_size("  ".join(facts), HORIZONTAL_ALIGNMENT_LEFT, -1, OfficeFrameStyles.px(13.0)).x
	var points := 13.0 * clampf(OfficeFrameStyles.len_px(PILL_ROOM) / maxf(wide, 1.0), 0.8, 1.0)
	for index in facts.size():
		var fact := _words(str(facts[index]), points, inks[index % inks.size()], true)
		fact.name = "ChipText" if index == 0 else "ChipText%d" % (index + 1)
		fact.autowrap_mode = TextServer.AUTOWRAP_OFF
		fact.set_meta(UiKit.ONE_LINE_META, true)
		row.add_child(fact)
	return pill


## The map's rows: the alignment bars this city opens, then its places. `go` is called with a place's id.
static func map_rows(region: Dictionary, venues: Array, go: Callable) -> Array[Control]:
	var rows: Array[Control] = []
	for link: Dictionary in DataDB.region_bars:
		if str(link.get("region_id", "")) == str(region.get("region_id", "")) and RunBars.is_running(str(link["bar_id"])):
			rows.append(bar_card(InternationalModel.bar(str(link["bar_id"]))))
	rows.append_array(places(venues, go))
	return rows


static func places(venues: Array, go: Callable) -> Array[Control]:
	var rows: Array[Control] = []
	for index in venues.size():
		rows.append(place(venues[index], index, go))
	return rows


## An alignment bar as one quiet panel: its name and where it stands, the bar with the party's range ringed, and that range in words.
static func bar_card(bar: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.name = "CityBar_" + str(bar["bar_id"])
	card.add_theme_stylebox_override("panel", CityLook.quiet_box(12.0))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(7.0)))
	card.add_child(column)
	var line := HBoxContainer.new()
	column.add_child(line)
	var name := _words(str(bar["name"]), 13.0, "brief_ink", true)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(name)
	var value := _words(Text.say("bars.value_band", {"value": int(bar["value"]), "band": str(bar["band"])}), 13.0, "label", true)
	value.autowrap_mode = TextServer.AUTOWRAP_OFF
	value.set_meta(UiKit.ONE_LINE_META, true)
	line.add_child(value)
	var meter := CityBarMeter.new()
	meter.bar = bar
	column.add_child(meter)
	var goal: Dictionary = bar["goal"]
	if not goal.is_empty():
		column.add_child(_words(Text.say("bars.party_wants", {"min": int(goal["min"]), "max": int(goal["max"])}), 12.0, "brief_muted", false))
	return card


## One place as a card: the city's own mark on the left (in Tokyo its name in its own writing, as a sign), then its name and a line about it. A
## place still to be built says so.
static func place(venue: Dictionary, turn: int, go: Callable) -> Control:
	var venue_id := str(venue.get("venue_id", ""))
	var built := VenueRules.venue_built(DataDB.venue_activities, venue_id)
	var holder := MarginContainer.new()
	holder.name = "VenueCard_" + venue_id
	var on_signs := CityLook.text("shape", "place") == "sign"
	if not on_signs:
		for edge: String in ["left", "right"]:
			holder.add_theme_constant_override("margin_" + edge, int(CityLook.px("place_inset_px", 0.0)))
	if on_signs:
		holder.add_theme_constant_override("margin_left" if turn % 2 == 1 else "margin_right", int(OfficeFrameStyles.len_px(PLACE_INSET)))
	var button := CityPlaceButton.new()
	button.name = "Venue_" + venue_id
	button.disabled = not built
	CityLook.dress_card(button, turn, 0.0)
	if built:
		button.pressed.connect(go.bind(venue_id, ""))
	holder.add_child(button)

	var row := HBoxContainer.new()
	row.name = "PlaceRow"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(12.0)))
	if TextScale.factor(Layout.text_size_setting, DataDB.balance) > 1.05:
		button.padding.y = OfficeFrameStyles.len_px(8.0)   # a name of three lines stays clear of the lit edge
	button.hold(row)
	var second := CityLook.side(turn) == "b"
	if on_signs:
		row.add_child(_sign(venue, second))
	else:
		var mark := CityPlaceMark.make(turn)
		mark.custom_minimum_size.y = CityLook.px("place_px", PLACE_HEIGHT)
		row.add_child(mark)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not on_signs:   # room over and under the words of a long name, inside the frame's edge
		words.add_child(_gap(6.0))
	words.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(2.0)))
	row.add_child(words)
	var name := _words(str(venue.get("name", venue_id)), UiStyle.number("shape", "place_name_px", 16.5), "brief_ink", true)
	name.add_theme_font_override("font", CityLook.font("heading"))
	words.add_child(name)
	words.add_child(_words(str(venue.get("blurb", "")) if built else Text.say("venue.coming_soon"), 12.5, "brief_muted", false))
	if not on_signs:
		words.add_child(_gap(6.0))
	var chevron := StyleMarks.make(StyleMarks.Kind.CHEVRON, CityLook.colour("label_b" if second else "label"),
		Vector2(OfficeFrameStyles.len_px(26.0), OfficeFrameStyles.len_px(26.0)))
	chevron.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chevron.visible = built
	row.add_child(chevron)
	return holder


static func _gap(mockup: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = OfficeFrameStyles.len_px(mockup)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


static func _sign(venue: Dictionary, second: bool) -> Control:
	var sign := CityUprightSign.new()
	sign.words = UiKit.jp(venue)
	sign.ink = CityLook.colour("intent_ink" if second else "sign")
	sign.light = CityLook.colour("glow_b" if second else "glow_a")
	sign.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(SIGN_WIDTH), OfficeFrameStyles.len_px(PLACE_HEIGHT))
	return sign


## The map's two ways on, side by side: the levels, and the flight home.
static func map_foot(on_levels: Callable, on_home: Callable) -> Control:
	var row := HBoxContainer.new()
	row.name = "CityMapFoot"
	row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(12.0)))
	for spec: Array in [["CityLevelsButton", Text.say("city.choose_level"), true, on_levels, 1.9], ["CityFlyHomeButton", Text.say("trip.home_title"), false, on_home, 1.0]]:
		var button := foot_button(str(spec[0]), str(spec[1]), bool(spec[2]))
		button.pressed.connect(spec[3] as Callable)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_stretch_ratio = float(spec[4])
		row.add_child(button)
	return row


## A button as tall as the mock-ups' foot buttons.
static func foot_button(node_name: String, words: String, primary: bool) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = words
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0, OfficeFrameStyles.len_px(50.0))
	CityLook.dress_button(button, primary, LevelBriefingStyles.SIZE_BUTTON)
	return button


# --- The Levels list ----------------------------------------------------------------------------------------------------------------

const PICTURE := Vector2(104.0, 128.0)


## A level as a lit frame: the room it opens in, then the row the list always shows (its name, its hours, its button or why it cannot start).
static func level_card(row: Control, level: Dictionary, picture: Texture2D) -> Control:
	var blocked := row.find_children("*", "Button", true, false).any(func(button: Node) -> bool: return (button as Button).disabled)
	var card := PanelContainer.new()
	card.name = "CityLevel_" + str(level.get("level_id", ""))
	card.set_meta(LEVEL_META, blocked)
	light_level(card, 0)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(14.0)))
	card.add_child(line)
	var frame := PanelContainer.new()
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var edge := StyleBoxFlat.new()
	edge.bg_color = CityLook.colour("ground")
	edge.border_color = CityLook.colour("blocked_edge" if blocked else "picture_edge")
	edge.set_border_width_all(int(CityLook.px("line_px", 2.0)))
	edge.set_content_margin_all(CityLook.px("line_px", 2.0))
	frame.add_theme_stylebox_override("panel", edge)
	var view := TextureRect.new()
	view.name = "LevelPicture"
	view.texture = picture
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	view.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(PICTURE.x), OfficeFrameStyles.len_px(PICTURE.y))
	view.modulate = Color(1, 1, 1, 0.45) if blocked else Color.WHITE
	frame.add_child(view)
	line.add_child(frame)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(row)
	var labels := row.find_children("*", "Label", true, false)
	for index in labels.size():
		var label := labels[index] as Label
		label.custom_minimum_size.x = 0.0
		label.add_theme_color_override("font_color", CityLook.colour("brief_ink" if index == 0 else ("label" if index == 1 else "brief_muted")))
		label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(16.0 if index == 0 else 12.5))
		if index == 0:
			label.add_theme_font_override("font", CityLook.font("heading"))
	for button: Node in row.find_children("*", "Button", true, false):
		CityLook.dress_button(button as Button, false, 14.0)
		(button as Button).custom_minimum_size.y = OfficeFrameStyles.touch_height()
	return card


const LEVEL_META := "city_level_blocked"


## Gives a level's card its frame: lit in turn down the list, or quiet when the level cannot start now.
static func light_level(card: Control, turn: int) -> void:
	card.add_theme_stylebox_override("panel", CityLook.blocked_box(12.0) if bool(card.get_meta(LEVEL_META, false)) else CityLook.frame_box(turn, 12.0))


static func light_levels(rows: Array) -> void:
	var turn := 0
	for row: Control in rows:
		if row.has_meta(LEVEL_META):
			light_level(row, turn)
			turn += 1


static func _words(text: String, mockup_px: float, ink: String, strong: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(mockup_px))
	label.add_theme_color_override("font_color", CityLook.colour(ink))
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	if strong:
		label.add_theme_font_override("font", CityLook.font("strong"))
	return label

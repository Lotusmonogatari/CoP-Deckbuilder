class_name StationViews
extends RefCounted
## The pieces of a station's screen (travel at the stations, 2026-11-24; two phases, 2026-12-04, Cameron). The screen has two phases:
## the Departures card lists the ways to go (the rail pass, a paid train ticket, the private car or a plane ticket); pressing one opens
## its list of areas right under it, and each area has the slider that takes the trip: the train, a car or a plane along the track.
## They draw what they are given from GameState's travel rules; nothing here decides a rule. The Office owns the trip itself (the
## confirm, the fade card, the arrival), so the pieces take a `hooks` dictionary of Callables:
##   "mode"     () -> String           the way the Office last pulled the train with (the rail pass or a paid train ticket)
##   "set_mode" (mode)                 pick the rail pass or the paid ticket
##   "confirm"  (mode)                 open the trip's confirm sheet (a tap on a slider)
##   "go"       (mode)                 take the trip (a slider's drag)
##   "open"     (mode)                 open this way's areas under it, or close them when they are open already
##   "refresh"  ()                     draw the screen again after a pick
## Every sentence is a Text row.

## The order the ways of going are listed in.
const MODE_ORDER: Array[String] = [Travel.PASS, Travel.TICKET, Travel.PLANE, Travel.CAR]


## Whether this protagonist has the way of going at all: the rail pass always, a paid ticket if one is sold to them, and the fast mode
## their Balance rows give them (a plane or a car), never the other one. Only these are listed on a station's Departures card.
static func is_yours(mode: String) -> bool:
	match mode:
		Travel.PASS: return true
		Travel.TICKET: return not RunOffices.travel_item_id(GameState, Travel.TICKET).is_empty()
	return mode == Travel.fast_mode(DataDB.balance, GameState.protagonist_id)


## One button for a way of going: its name and hours (and how many tickets are left), the mode's picture beside it, greyed when none are
## left. The way whose areas are open is drawn as the filled, chosen button. A way that is not the protagonist's is not listed at all.
static func mode_button(look: Dictionary, mode: String, hooks: Dictionary, open_mode: String) -> Button:
	if mode == Travel.PASS:
		return way_button(look, mode, Text.say("travel.mode_button", {"mode": TravelText.mode_name(mode), "count": RunOffices.trip_hours(GameState, mode)}),
			mode, true, hooks, open_mode)
	var held := RunOffices.travel_tickets(GameState, mode)
	return way_button(look, mode, Text.say("travel.mode_button_owned", {"mode": TravelText.mode_name(mode),
		"count": RunOffices.trip_hours(GameState, mode), "owned": held}), mode, held > 0, hooks, open_mode)


## The button itself, for a way of going or a flight abroad: `way` is what opens under it, `icon_mode` whose picture it wears.
static func way_button(look: Dictionary, way: String, words: String, icon_mode: String, usable: bool, hooks: Dictionary, open_way: String) -> Button:
	var button := Button.new()
	button.name = "TravelMode_" + way
	button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.clip_text = false
	button.text = words
	button.disabled = not usable
	if way == open_way and usable:
		OfficeFrameStyles.dress_tab(button, look, true)
	else:
		OfficeFrameStyles.dress_card_button(button, look, usable)
	TravelText.dress_mode_icon(button, icon_mode, 90.0)
	if usable:
		button.pressed.connect((hooks["open"] as Callable).bind(way))
	return button


## The Departures card: one button for each way of going, and under the open one its list of areas. The Capitol's concourse leaves the
## trains to the tracks screen (`with_trains` false): there only the car or the plane is listed.
static func departures_card(look: Dictionary, title: String, hooks: Dictionary, open_mode: String, with_trains := true) -> PanelContainer:
	var card := OfficeFrameStyles.card(look, title)
	card.name = "DeparturesCard"
	var column := card.get_node("Column") as VBoxContainer
	var open_usable := open_mode != "" and is_yours(open_mode) and (open_mode == Travel.PASS or RunOffices.travel_tickets(GameState, open_mode) > 0)
	if not open_usable:
		var hint := UiKit.line(Text.say("station.choose"), "SmallLabel")
		hint.name = "DeparturesChoose"
		hint.custom_minimum_size.x = 0.0
		column.add_child(hint)
	for mode: String in MODE_ORDER:
		# A plane for a protagonist who has none (or a car for one who has the plane) is never listed: only their own ways of going.
		if not is_yours(mode) or (not with_trains and (mode == Travel.PASS or mode == Travel.TICKET)):
			continue
		column.add_child(mode_button(look, mode, hooks, open_mode))
		if open_usable and mode == open_mode:
			column.add_child(areas_card(look, mode, hooks))
	return card


## The tracks screen's switch between the two ways a train is boarded: the rail pass and a paid ticket (greyed when none is left).
## Pressing one makes it the way the slider below is pulled with.
static func train_switch(look: Dictionary, hooks: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "TrainSwitch"
	row.add_theme_constant_override("separation", 12)
	var by: String = (hooks["mode"] as Callable).call()
	for mode: String in [Travel.PASS, Travel.TICKET]:
		if not is_yours(mode):
			continue
		var button := Button.new()
		button.name = "TrainMode_" + mode
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.clip_text = false
		var usable := true
		if mode == Travel.PASS:
			button.text = Text.say("travel.mode_button", {"mode": TravelText.mode_name(mode), "count": RunOffices.trip_hours(GameState, mode)})
		else:
			var held := RunOffices.travel_tickets(GameState, mode)
			button.text = Text.say("travel.mode_button_owned", {"mode": TravelText.mode_name(mode), "count": RunOffices.trip_hours(GameState, mode), "owned": held})
			usable = held > 0
		button.disabled = not usable
		if mode == by and usable:
			OfficeFrameStyles.dress_tab(button, look, true)
		else:
			OfficeFrameStyles.dress_card_button(button, look, usable)
		if usable and mode != by:
			button.pressed.connect(func() -> void:
				(hooks["set_mode"] as Callable).call(mode)
				(hooks["refresh"] as Callable).call())
		row.add_child(button)
	return row


## The tracks card: the switch between the rail pass and a paid ticket, and under it the areas a train goes to with its slider.
static func tracks_card(look: Dictionary, hooks: Dictionary) -> PanelContainer:
	var card := OfficeFrameStyles.card(look)
	card.name = "TracksCard"
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(train_switch(look, hooks))
	column.add_child(areas_card(look, (hooks["mode"] as Callable).call() as String, hooks))
	return card


## The areas one can go to by `mode`, each with the slider that takes the trip, and what is left of the week after it. For now the only
## area is the other office's town (the District office's town from the Capitol, the Capitol from the District).
static func areas_card(look: Dictionary, mode: String, hooks: Dictionary) -> PanelContainer:
	var destination := Offices.other(GameState.office_location)
	var card := OfficeFrameStyles.card(look, Text.say("station.where_title", {"mode": TravelText.mode_name(mode)}))
	card.name = "AreasCard"
	var column := card.get_node("Column") as VBoxContainer
	var area := UiKit.line(Text.say("travel.destination", {"place": TravelText.place_name(destination)}), "SmallLabel")
	area.name = "AreaName"
	area.custom_minimum_size.x = 0.0
	column.add_child(area)
	column.add_child(train_strip(hooks, mode))
	var why := RunOffices.travel_refusal(GameState, mode)
	var after := UiKit.line(why if not why.is_empty() else Text.say("travel.after_line", {"count": maxi(0, RunCalendar.work_hours_left(GameState) - RunOffices.trip_hours(GameState, mode))}), "SmallLabel")
	after.name = "DeparturesAfter"
	after.custom_minimum_size.x = 0.0
	column.add_child(after)
	return card


## The slider for `mode`, as it was on the Office (the same drag-or-tap component): a train for the rail pass and a paid ticket, a car or a
## plane for those; where, how long and by what on its face, greyed with the reason when the trip cannot be taken. A tap opens the confirm.
static func train_strip(hooks: Dictionary, mode: String = "") -> TravelStrip:
	var by := mode if not mode.is_empty() else (hooks["mode"] as Callable).call() as String
	var destination := Offices.other(GameState.office_location)
	var refusal := RunOffices.travel_refusal(GameState, by)
	var strip := TravelStrip.new()
	strip.name = "TravelButton"
	strip.vehicle = by
	strip.text = refusal if not refusal.is_empty() else Text.say("travel.button", {
		"place": TravelText.place_name(destination), "count": RunOffices.trip_hours(GameState, by), "mode": TravelText.mode_name(by)})
	strip.disabled = not refusal.is_empty()
	strip.direction = 1 if GameState.office_location == Offices.CAPITOL else -1
	strip.tapped.connect((hooks["confirm"] as Callable).bind(by))
	strip.committed.connect((hooks["go"] as Callable).bind(by))
	return strip

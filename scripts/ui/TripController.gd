class_name TripController
extends Node
## Trips abroad on the Office screen (2026-12-24, Cameron): the card that asks before a flight, there and home, and the flight itself.
## The Office owns one and hands it what it needs; the rules and the state are RunTrips'. Every sentence is a Text row.

## What the station screen calls a city's flights among its ways of going: this and the region's id.
const WAY := "fly_"

var _panel: Overlay
## The week's payments, as the End of Week card lists them: a Callable returning Array[Control].
var _payment_rows: Callable
## Covers the Office with a line of words and calls back behind it (TravelCard.play).
var _play: Callable
## Called with what the settled week reported, once the player has landed.
var _landed: Callable
## Called when the player chose to go on to a scene that waits in the city instead of flying home.
var _waited: Callable
## The region the card is about; "" for the flight home.
var _region_id := ""


func setup(office: Control, payment_rows: Callable, play: Callable, landed: Callable, waited: Callable) -> void:
	name = "TripController"
	_payment_rows = payment_rows
	_play = play
	_landed = landed
	_waited = waited
	office.add_child(self)
	_panel = Overlay.new()
	_panel.name = "TripPanel"
	office.add_child(_panel)
	_panel.confirmed.connect(_fly)


## The card before a flight out: what it uses, when the player lands and is home again, what they would miss, what the week costs, and,
## when they cannot go, why.
func ask_out(region_id: String) -> void:
	_region_id = region_id
	var row := RunTrips.region(region_id)
	var city := str(row.get("city", ""))
	var refusal := RunTrips.fly_refusal(GameState, region_id)
	var body: Array[Control] = []
	if not refusal.is_empty():
		body.append(_line("TripRefusal", refusal, true))
	body.append(_line("TripTicket", Text.say("trip.plan_ticket", {"ticket": str(RunTrips.ticket_item(row).get("name", "")), "count": RunTrips.tickets_held(GameState, row)})))
	body.append(_line("TripThere", _there_line(city)))
	body.append(_line("TripBack", Text.say("trip.plan_back", {"date": WeekCalendar.date_label(RunTrips.return_day(GameState))})))
	body.append(_line("TripHome", Text.say("trip.plan_home")))
	for warning: String in RunTrips.warnings(GameState):
		body.append(_line("TripWarning", warning, true))
	for note: String in RunTrips.notes(GameState):
		body.append(_line("TripNote", note))
	if refusal.is_empty():
		body.append_array(_payment_rows.call())
	_open(Text.say("trip.plan_title", {"city": city}), body, Text.say("trip.go"), refusal.is_empty())


## The card before the flight home. The flight leaves on the weekend, so hours still left in the week pass unused.
func ask_home() -> void:
	_region_id = ""
	var refusal := RunTrips.home_refusal(GameState)
	var body: Array[Control] = []
	if not refusal.is_empty():
		body.append(_line("TripRefusal", refusal, true))
	# Someone still expects the player here: the card leads there first, so a trip's story is never skipped by leaving early.
	var waiting := RunTrips.waiting_here(GameState)
	if refusal.is_empty() and not waiting.is_empty():
		var date := WeekCalendar.date_label(int(waiting["day"]))
		body.append(_line("TripWaiting", Text.say("trip.home_waiting", {"title": str(waiting["title"]), "date": date}), true))
		_open(Text.say("trip.home_title"), body, Text.say("trip.home_wait", {"date": date}), true)
		return
	var left := 0 if RunCalendar.in_weekend(GameState) else RunCalendar.work_hours_left(GameState)
	if left > 0:
		body.append(_line("TripUnused", Text.say("trip.home_unused", {"count": left}), true))
	body.append(_line("TripBack", Text.say("trip.home_line", {"date": WeekCalendar.date_label(RunTrips.landing_day(GameState))})))
	body.append_array(_payment_rows.call())
	_open(Text.say("trip.home_title"), body, Text.say("trip.home_go"), refusal.is_empty())


## A card about the flights to a region, for the International page: when they leave and from where, the ticket and its price.
func flights_card(look: Dictionary, region_id: String) -> Control:
	var row := RunTrips.region(region_id)
	var ticket := RunTrips.ticket_item(row)
	var card := OfficeFrameStyles.card(look, Text.say("trip.flights_heading", {"city": str(row.get("city", ""))}))
	card.name = "Flights_" + region_id
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(_line("FlightsRule", Text.say("trip.flights_rule"), false, "SmallLabel"))
	var on_sale := RunTrips.tickets_on_sale(GameState, row)
	column.add_child(_line("FlightsTicket", Text.say("trip.flights_ticket" if on_sale else "trip.flights_later", {
		"ticket": str(ticket.get("name", "")), "yen": int(ticket.get("cost_yen", 0)), "count": RunTrips.tickets_held(GameState, row),
		"date": WeekCalendar.date_label(RunTrips.sold_from(row))}), false, "SmallLabel"))
	return card


## The Flights card at Sapporo Super Station (Cameron, 2026-12-24): one button for each city, greyed without its ticket, and under the one
## pressed the plane that is pulled along the track, exactly as a car or a train is. `hooks` and `open_way` are the station screen's own.
func station_card(look: Dictionary, hooks: Dictionary, open_way: String) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("trip.station_heading"))
	card.name = "FlightsCard"
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(_line("FlightsRule", Text.say("trip.flights_rule"), false, "SmallLabel"))
	for row: Dictionary in RunTrips.active_regions():
		var held := RunTrips.tickets_held(GameState, row)
		var way := WAY + str(row["region_id"])
		column.add_child(StationViews.way_button(look, way, Text.say("travel.mode_button_owned", {"mode": str(row["city"]),
			"count": Levers.whole("trip_flight_hours"), "owned": held}), Travel.PLANE, held > 0, hooks, open_way))
		if held > 0 and way == open_way:
			column.add_child(_flight_area(look, row))
	return card


## What opens under a city's button: when the player lands and is back, what they would miss and what leaving costs, and the plane.
func _flight_area(look: Dictionary, row: Dictionary) -> Control:
	var region_id := str(row["region_id"])
	var city := str(row["city"])
	var refusal := RunTrips.fly_refusal(GameState, region_id)
	var card := OfficeFrameStyles.card(look, Text.say("travel.destination", {"place": city}))
	card.name = "FlightArea"
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(_line("TripThere", _there_line(city), false, "SmallLabel"))
	column.add_child(_line("TripBack", Text.say("trip.plan_back", {"date": WeekCalendar.date_label(RunTrips.return_day(GameState))}), false, "SmallLabel"))
	for warning: String in RunTrips.warnings(GameState):
		column.add_child(_line("TripWarning", warning, true, "SmallLabel"))
	for note: String in RunTrips.notes(GameState):
		column.add_child(_line("TripNote", note, false, "SmallLabel"))
	var preview := RunWeekEnd.week_end_preview(GameState)
	column.add_child(_line("TripPayments", Text.say("trip.area_payments", {
		"yen": int(preview["dues"]["total"]) + int(preview["staff"]["wages"])}), false, "SmallLabel"))
	var strip := TravelStrip.new()
	strip.name = "FlightStrip"
	strip.vehicle = Travel.PLANE
	strip.text = refusal if not refusal.is_empty() else Text.say("travel.button", {"place": city, "count": Levers.whole("trip_flight_hours"),
		"mode": TravelText.mode_name(Travel.PLANE)})
	strip.disabled = not refusal.is_empty()
	strip.tapped.connect(ask_out.bind(region_id))
	strip.committed.connect(func() -> void:
		_region_id = region_id
		_fly())
	column.add_child(strip)
	if not refusal.is_empty():
		column.add_child(_line("FlightRefusal", refusal, true, "SmallLabel"))
	return card


static func _there_line(city: String) -> String:
	return Text.say("trip.plan_there", {"city": city, "date": WeekCalendar.date_label(RunTrips.landing_day(GameState)), "count": Levers.whole("trip_flight_hours")})


## The End of Week card's extra way on, for a player who holds a plane ticket: start the weekend at the station, where the flights leave.
func week_buttons(to_station: Callable) -> Array[Control]:
	var buttons: Array[Control] = []
	if RunTrips.active_regions().any(func(row: Dictionary) -> bool: return RunTrips.tickets_held(GameState, row) > 0):
		var button := Button.new()
		button.name = "FlightsButton"
		button.custom_minimum_size = Vector2(0, 110)
		button.text = Text.say("trip.week_button")
		TravelText.dress_mode_icon(button, Travel.PLANE, 70.0)
		button.pressed.connect(to_station)
		buttons.append(button)
	return buttons


func _open(title: String, body: Array[Control], confirm: String, allowed: bool) -> void:
	_panel.open_card({"title": title, "body": body}, confirm, Text.say("trip.stay"), allowed)
	_panel.get_parent().move_child(_panel, _panel.get_parent().get_child_count() - 1)   # above the page it was opened from


func _fly() -> void:
	var out := not _region_id.is_empty()
	if not (RunTrips.fly_refusal(GameState, _region_id) if out else RunTrips.home_refusal(GameState)).is_empty():
		return
	if not out and not RunTrips.waiting_here(GameState).is_empty():
		RunTrips.go_on_to_waiting(GameState)
		_waited.call()
		return
	var words := Text.say("trip.flying", {"city": str(RunTrips.region(_region_id).get("city", ""))}) if out else Text.say("trip.flying_home")
	_play.call(words, func() -> void:
		var result := RunTrips.fly_out(GameState, _region_id) if out else RunTrips.fly_home(GameState)
		if not result.is_empty():
			_landed.call(result))


func _line(node_name: String, text: String, warn := false, kind := "") -> Label:
	var label := UiKit.line(text, kind) if not kind.is_empty() else UiKit.line(text)
	label.name = node_name
	label.custom_minimum_size.x = 0.0
	if warn:
		label.add_theme_color_override("font_color", OfficeFrameStyles.look()["down"])
	return label

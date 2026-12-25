class_name TripDriver
extends Node
## A whole trip abroad with real clicks (2026-12-24): the End of Week card's way to the station, the plane there, the week there (the map, a place, its shop) and the
## flight home from the week's own button. Flown to the first city and then to a city whose story opens on landing: its scene is answered
## there, and the flight home offers the wait for each part of the story still to come.

const OFFICE_SCENE := "res://scenes/office_hours/OfficeScreen.tscn"

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	await _trip(RunTrips.active_regions()[0], false)
	for region: Dictionary in RunTrips.active_regions():
		if not RunScenes.landing_scene(GameState, str(region["zone"])).is_empty():
			OS.unset_environment("COP_NO_RANDOM_EVENTS")   # it also holds back the scenes that open by themselves, and this trip is about one
			await _trip(region, true)
			break
	print("")
	if _failures.is_empty():
		print("TRIP TEST: PASS")
		get_tree().quit(0)
	else:
		for failure in _failures:
			print("  FAILED: " + failure)
		get_tree().quit(1)


## The plane pulled along its track and let go at the far end, as a finger does.
func _pull(strip: TravelStrip) -> void:
	if strip == null:
		_failures.append("could not find the plane to pull")
		return
	var from := Vector2(TravelStrip.MARGIN + 40.0, strip.size.y * 0.5)
	var to := from + Vector2(0.95 * strip.track_length(), 0.0)
	for step: Array in [[from, true], [to, null], [to, false]]:
		var event: InputEventMouse = InputEventMouseMotion.new() if step[1] == null else InputEventMouseButton.new()
		if event is InputEventMouseButton:
			(event as InputEventMouseButton).button_index = MOUSE_BUTTON_LEFT
			(event as InputEventMouseButton).pressed = step[1]
		event.position = step[0]
		strip._gui_input(event)
	await UiWait.pause(get_tree(), 1.2)


## One trip; `drag` pulls the plane, otherwise it is tapped and the card confirmed.
func _trip(region: Dictionary, drag: bool) -> void:
	GameState.meta["Funds"] = int(DataDB.rules["funds_starting_cap"])   # the second trip pays its own week's dues and a gift too
	var cfg := RunCalendar.calendar_config(GameState)
	# The last hour of the first week whose weekend a flight can be taken on.
	while RunTrips.landing_day(GameState) <= RunTrips.sold_from(region):
		GameState.calendar["week"] = int(GameState.calendar["week"]) + 1
	GameState.calendar["hours"] = WeekCalendar.pool_hours(WeekCalendar.WORK, cfg)
	for event: Dictionary in EventEngine.due_dated(DataDB.events, WeekCalendar.today_number(GameState.calendar, cfg), []):
		GameState.dated_events_done.append(str(event["event_id"]))
	RunInventory.add_item(GameState, str(region["ticket_item"]), 1)
	get_tree().change_scene_to_file(OFFICE_SCENE)
	await get_tree().process_frame
	await UiWait.pause(get_tree(), 0.8)
	var office := get_tree().current_scene
	await _click(_visible(office, "FlightsButton"), "the way to the station on the End of Week card")
	await _click(_visible(office, "TravelMode_" + TripController.WAY + str(region["region_id"])), "the city's flight at the station")
	if _visible(office, "TripThere") == null:
		_failures.append("the station does not say when the player lands")
	if drag:
		await _pull(_visible(office, "FlightStrip") as TravelStrip)
	else:
		await _click(_visible(office, "FlightStrip"), "the plane")
		await _confirm(office, "TripPanel")
	if GameState.office_location != str(region["zone"]):
		_failures.append("boarding did not take the player there")
	# A city with a look of its own builds the Office again as the plane lands (2026-12-25).
	await UiWait.pause(get_tree(), 0.8)
	office = get_tree().current_scene
	var has_look := not CityLooks.look_of(region).is_empty()
	if has_look != CityLook.active():
		_failures.append("the city's look is not what its Regions row says")
	await _click(_visible(office, "NewWeekGo"), "the new week report's button")
	var scene := RunScenes.landing_scene(GameState, str(region["zone"])) if drag else {}   # held back on the first trip
	if not scene.is_empty():
		await _click(_visible(office, "EventChoice_A"), "an answer to the city's story")
		await _click(_visible(office, "EventContinueButton"), "the story's Continue")
		if not GameState.decision_log.has(str(scene["scene_id"])):
			_failures.append("the story's answer was not taken")
	for child in office.get_children():   # a note such as "Party support has recovered" may come first
		if child is Overlay and (child as Overlay).visible and child.name != "VenueMapPanel":
			(child as Overlay).close()
			await UiWait.pause(get_tree(), 0.6)
	if has_look:
		if _visible(office, "CityLevelsButton") == null:
			_failures.append("the city map is not what the player lands on")
	else:
		await _click(_visible(office, "StepOutButton"), "Step out")
	var shop: Dictionary = {}
	for activity: Dictionary in DataDB.venue_activities:
		if str(activity.get("kind", "")) == "shop" and str(RunVenues.venue_row(GameState, str(activity["venue_id"])).get("zone", "")) == str(region["zone"]):
			shop = activity
	await _click(_visible(office, "Venue_" + str(shop["venue_id"])), "the place with a shop")
	await _click(_visible(office, "Activity_" + str(shop["activity_id"])), "the shop's button")
	(office.find_child("VenueResultPanel", true, false) as Overlay).close()
	await UiWait.pause(get_tree(), 0.6)
	var goods: Dictionary = RunTrips.goods_here(GameState)[0]
	var held := RunInventory.item_count(GameState, str(goods["item_id"]))   # the second trip may be to the same city
	var card := _visible(office, "Supply_" + str(goods["item_id"]))
	await _click(_visible(card, "Buy") if card != null else null, "a gift's Buy button")
	if RunInventory.item_count(GameState, str(goods["item_id"])) != held + 1:
		_failures.append("the gift was not bought")
	office.get_node("VenuesController").call("close_all")
	await UiWait.pause(get_tree(), 0.6)
	if has_look:   # closed to the Office page, the map opens again from there, with its own way home
		await _click(_visible(office, "StepOutButton"), "Step out, back to the city map")
	var way_home := "CityFlyHomeButton" if has_look else "WeekButton"
	await _click(_visible(office, way_home), "the way home")
	# Each part of the story that still waits comes before the flight.
	for part in 5:
		var goes_on := RunTrips.waiting_here(GameState)
		if goes_on.is_empty():
			break
		var days := GameState.calendar.duplicate()
		await _confirm(office, "TripPanel")   # its button is the wait for the story's next part
		if GameState.calendar == days or RunTrips.waiting_here(GameState) == goes_on:
			_failures.append("waiting did not bring the story's next part")
		await _click(_visible(office, "EventChoice_A"), "an answer to the next part")
		await _click(_visible(office, "EventContinueButton"), "the next part's Continue")
		await _click(_visible(office, way_home), "the way home, again")
	await _confirm(office, "TripPanel")
	await UiWait.pause(get_tree(), 0.8)
	if CityLook.active():
		_failures.append("the city's look did not come off at home")
	if GameState.office_location != Offices.CAPITOL:
		_failures.append("the flight home did not land at the Capitol")


func _confirm(office: Node, panel_name: String) -> void:
	var panel := office.find_child(panel_name, true, false) as Overlay
	var button: Button = null
	var words := [Text.say("trip.go"), Text.say("trip.home_go")]
	var waiting := RunTrips.waiting_here(GameState)
	if not waiting.is_empty():
		words.append(Text.say("trip.home_wait", {"date": WeekCalendar.date_label(int(waiting["day"]))}))
	for node: Node in panel.find_children("*", "Button", true, false):
		if (node as Button).is_visible_in_tree() and (node as Button).text in words:
			button = node
	await _click(button, "the confirm button of " + panel_name)
	await UiWait.pause(get_tree(), 0.6)


## The last visible control of this name: a page that replaced another may still be going away.
func _visible(root: Node, node_name: String) -> Control:
	var found: Control = null
	for node: Node in root.find_children(node_name, "Control", true, false):
		if (node as Control).is_visible_in_tree() and not node.is_queued_for_deletion():
			found = node
	return found


func _click(target: Control, what: String) -> void:
	if target == null:
		_failures.append("could not find " + what)
		return
	await UiWait.settled(get_tree(), target)
	var parent := target.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			(parent as ScrollContainer).ensure_control_visible(target)
			await get_tree().process_frame
			await get_tree().process_frame
		parent = parent.get_parent()
	var at: Vector2 = get_viewport().get_screen_transform() * target.get_global_rect().get_center()
	for down: bool in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		press.position = at
		press.global_position = at
		Input.parse_input_event(press)
		await get_tree().process_frame
	await UiWait.pause(get_tree(), 0.6)

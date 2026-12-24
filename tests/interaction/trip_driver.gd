class_name TripDriver
extends Node
## A whole trip abroad with real clicks (2026-12-24): the End of Week card's flight, the week there (the map, a place, its shop) and the
## flight home from the week's own button.

const OFFICE_SCENE := "res://scenes/office_hours/OfficeScreen.tscn"

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var region: Dictionary = RunTrips.active_regions()[0]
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
	await _click(_visible(office, "Fly_" + str(region["region_id"])), "the flight on the End of Week card")
	if _visible(office, "TripThere") == null:
		_failures.append("the card does not say when the player lands")
	await _confirm(office, "TripPanel")
	if GameState.office_location != str(region["zone"]):
		_failures.append("boarding did not take the player there")
	await _click(_visible(office, "NewWeekGo"), "the new week report's button")
	await _click(_visible(office, "StepOutButton"), "Step out")
	var shop: Dictionary = {}
	for activity: Dictionary in DataDB.venue_activities:
		if str(activity.get("kind", "")) == "shop":
			shop = activity
	await _click(_visible(office, "Venue_" + str(shop["venue_id"])), "the place with a shop")
	await _click(_visible(office, "Activity_" + str(shop["activity_id"])), "the shop's button")
	(office.find_child("VenueResultPanel", true, false) as Overlay).close()
	await UiWait.pause(get_tree(), 0.6)
	var goods: Dictionary = RunTrips.goods_here(GameState)[0]
	var card := _visible(office, "Supply_" + str(goods["item_id"]))
	await _click(_visible(card, "Buy") if card != null else null, "a gift's Buy button")
	if RunInventory.item_count(GameState, str(goods["item_id"])) != 1:
		_failures.append("the gift was not bought")
	office.get_node("VenuesController").call("close_all")
	await UiWait.pause(get_tree(), 0.6)
	await _click(_visible(office, "WeekButton"), "the way home")
	await _confirm(office, "TripPanel")
	if GameState.office_location != Offices.CAPITOL:
		_failures.append("the flight home did not land at the Capitol")
	print("")
	if _failures.is_empty():
		print("TRIP TEST: PASS")
		get_tree().quit(0)
	else:
		for failure in _failures:
			print("  FAILED: " + failure)
		get_tree().quit(1)


func _confirm(office: Node, panel_name: String) -> void:
	var panel := office.find_child(panel_name, true, false) as Overlay
	var button: Button = null
	for node: Node in panel.find_children("*", "Button", true, false):
		if (node as Button).is_visible_in_tree() and (node as Button).text in [Text.say("trip.go"), Text.say("trip.home_go")]:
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

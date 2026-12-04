extends GutTest
## The Sapporo Super Station in two phases (2026-12-04, Cameron): the ways to go, then under the one pressed its areas with the slider that
## takes the trip (a train, a car or a plane along the track).


func _office() -> Control:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.CAPITOL
	var office: Control = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
	add_child_autofree(office)
	await get_tree().process_frame
	return office


func test_the_station_opens_with_every_way_listed_and_none_open() -> void:
	var office := await _office()
	office._venues.show_venue("VN06")
	var panel := office.get_node("VenuePanel")
	for mode: String in StationViews.MODE_ORDER:
		assert_eq(panel.find_child("TravelMode_" + mode, true, false) != null, StationViews.is_yours(mode), "%s is listed only if it is theirs" % mode)
	assert_null(panel.find_child("AreasCard", true, false), "no areas show until a way of going is pressed")
	assert_null(panel.find_child("TravelButton", true, false), "and no slider")
	assert_not_null(panel.find_child("DeparturesChoose", true, false), "the line says to choose")
	assert_null(panel.find_child("ToTracksButton", true, false), "the tracks button is gone")


func test_pressing_a_way_opens_its_areas_with_its_own_vehicle_and_again_closes_them() -> void:
	var office := await _office()
	GameState.inventory[GameState.travel_item_id(Travel.fast_mode(DataDB.balance, GameState.protagonist_id))] = 2
	office._venues.show_venue("VN06")
	var panel := office.get_node("VenuePanel")
	for mode: String in [Travel.PASS, Travel.fast_mode(DataDB.balance, GameState.protagonist_id)]:
		(panel.find_child("TravelMode_" + mode, true, false) as Button).pressed.emit()
		await get_tree().process_frame
		var areas := panel.find_child("AreasCard", true, false)
		assert_not_null(areas, "%s opens its areas" % mode)
		var strip := areas.find_child("TravelButton", true, false) as TravelStrip
		assert_eq(strip.vehicle, mode, "the slider carries the way chosen")
		assert_eq(areas.find_children("TravelButton", "", true, false).size(), 1, "one area for now: the other office's town")
	(panel.find_child("TravelMode_" + Travel.fast_mode(DataDB.balance, GameState.protagonist_id), true, false) as Button).pressed.emit()
	await get_tree().process_frame
	assert_null(panel.find_child("AreasCard", true, false), "pressing the open way again closes it")


func test_a_way_with_no_tickets_left_cannot_be_opened() -> void:
	var office := await _office()
	GameState.inventory = {}
	office._venues.show_venue("VN06")
	var panel := office.get_node("VenuePanel")
	var ticket := panel.find_child("TravelMode_" + Travel.TICKET, true, false) as Button
	if ticket == null:
		pending("this protagonist has no paid ticket")
		return
	assert_true(ticket.disabled, "no ticket, greyed")
	ticket.pressed.emit()
	assert_null(panel.find_child("AreasCard", true, false))


func test_the_slider_draws_each_vehicle_and_keeps_its_track_inside_the_width() -> void:
	var widths := {}
	for mode: String in [Travel.PASS, Travel.CAR, Travel.PLANE]:
		var strip := TravelStrip.new()
		strip.vehicle = mode
		strip.size = Vector2(900, 120)
		add_child_autofree(strip)
		await get_tree().process_frame
		assert_gt(strip.track_length(), 200.0, "%s leaves a track to pull along" % mode)
		assert_lt(strip.track_length(), 900.0 - 2.0 * TravelStrip.MARGIN, "and it is shorter than the whole width")
		widths[mode] = strip.track_length()
	assert_gt(float(widths[Travel.CAR]), float(widths[Travel.PASS]), "the shorter car has a longer track than the train")

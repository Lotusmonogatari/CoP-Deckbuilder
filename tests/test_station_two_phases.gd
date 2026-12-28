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


func test_the_concourse_lists_the_car_or_plane_and_a_way_to_the_tracks() -> void:
	var office := await _office()
	office._venues.show_venue("VN06")
	var panel := office.get_node("VenuePanel")
	for mode: String in StationViews.MODE_ORDER:
		var wanted := StationViews.is_yours(mode) and mode != Travel.PASS and mode != Travel.TICKET
		assert_eq(panel.find_child("TravelMode_" + mode, true, false) != null, wanted, "%s is on the concourse only if it is a car or plane that is theirs" % mode)
	assert_null(panel.find_child("AreasCard", true, false), "no areas show until a way of going is pressed")
	assert_null(panel.find_child("TravelButton", true, false), "and no slider")
	assert_not_null(panel.find_child("DeparturesChoose", true, false), "the line says to choose")
	assert_not_null(panel.find_child("ToTracksButton", true, false), "the trains are reached from the tracks button")


func test_the_tracks_have_a_switch_for_the_rail_pass_and_a_ticket_and_one_slider() -> void:
	var office := await _office()
	GameState.inventory = {}
	office._venues.show_venue("VN06")
	(office.get_node("VenuePanel").find_child("ToTracksButton", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	var tracks := office.get_node("StationTracksPanel")
	assert_true(tracks.visible, "the tracks screen opens over the concourse")
	assert_not_null(tracks.find_child("TrainMode_" + Travel.PASS, true, false), "the rail pass is on the switch")
	var strip := tracks.find_child("TravelButton", true, false) as TravelStrip
	assert_not_null(strip, "there is one slider")
	assert_eq(strip.vehicle, Travel.PASS, "drawn as a train, pulled by the rail pass")
	assert_eq(tracks.find_children("TravelButton", "", true, false).size(), 1)
	var ticket := tracks.find_child("TrainMode_" + Travel.TICKET, true, false) as Button
	if ticket != null:
		assert_true(ticket.disabled, "with no ticket the paid ticket is greyed")
		GameState.inventory[RunOffices.travel_item_id(GameState, Travel.TICKET)] = 2
		office._venues._redraw_station()
		await get_tree().process_frame
		tracks = office.get_node("StationTracksPanel")
		(tracks.find_child("TrainMode_" + Travel.TICKET, true, false) as Button).pressed.emit()
		await get_tree().process_frame
		strip = office.get_node("StationTracksPanel").find_child("TravelButton", true, false) as TravelStrip
		assert_eq(strip.vehicle, Travel.TICKET, "choosing the ticket pulls the slider with it")
	office._venues.close_all()


func test_a_district_station_keeps_all_four_ways_on_one_screen() -> void:
	var office := await _office()
	GameState.office_location = Offices.DISTRICT
	office._venues.show_venue("VN07")
	var panel := office.get_node("VenuePanel")
	assert_null(panel.find_child("ToTracksButton", true, false), "no second screen at a District station")
	assert_not_null(panel.find_child("TravelMode_" + Travel.PASS, true, false), "the rail pass is listed on it")


func test_pressing_a_way_opens_its_areas_with_its_own_vehicle_and_again_closes_them() -> void:
	var office := await _office()
	var fast := Travel.fast_mode(DataDB.balance, GameState.protagonist_id)
	GameState.inventory[RunOffices.travel_item_id(GameState, fast)] = 2
	office._venues.show_venue("VN06")
	var panel := office.get_node("VenuePanel")
	(panel.find_child("TravelMode_" + fast, true, false) as Button).pressed.emit()
	await get_tree().process_frame
	var areas := panel.find_child("AreasCard", true, false)
	assert_not_null(areas, "%s opens its areas" % fast)
	var strip := areas.find_child("TravelButton", true, false) as TravelStrip
	assert_eq(strip.vehicle, fast, "the slider carries the way chosen")
	assert_eq(areas.find_children("TravelButton", "", true, false).size(), 1, "one area for now: the other office's town")
	(panel.find_child("TravelMode_" + fast, true, false) as Button).pressed.emit()
	await get_tree().process_frame
	assert_null(panel.find_child("AreasCard", true, false), "pressing the open way again closes it")


func test_a_way_with_no_tickets_left_cannot_be_opened() -> void:
	var office := await _office()
	GameState.inventory = {}
	office._venues.show_venue("VN06")
	var panel := office.get_node("VenuePanel")
	var fast := Travel.fast_mode(DataDB.balance, GameState.protagonist_id)
	var button := panel.find_child("TravelMode_" + fast, true, false) as Button
	if button == null:
		pending("this protagonist has no plane or car")
		return
	assert_true(button.disabled, "no ticket, greyed")
	button.pressed.emit()
	assert_null(panel.find_child("AreasCard", true, false))


func test_the_slider_draws_each_vehicle_and_keeps_its_track_inside_the_width() -> void:
	var widths := {}
	for mode: String in [Travel.PASS, Travel.CAR, Travel.PLANE]:
		var strip := TravelStrip.new()
		strip.vehicle = mode
		strip.size = Vector2(900, 120)
		add_child_autofree(strip)
		await get_tree().process_frame
		assert_eq(strip.find_children("*", "Label", true, false).size(), 0, "no words in the box with the %s (Cameron, 2026-12-28)" % mode)
		assert_gt(strip.track_length(), 200.0, "%s leaves a track to pull along" % mode)
		assert_lt(strip.track_length(), 900.0 - 2.0 * TravelStrip.MARGIN, "and it is shorter than the whole width")
		widths[mode] = strip.track_length()
	assert_gt(float(widths[Travel.CAR]), float(widths[Travel.PASS]), "the shorter car has a longer track than the train")


func test_the_destination_is_the_heading_and_an_idle_train_hops() -> void:
	var office := await _office()
	office._venues.show_venue("VN06")
	var card := StationViews.areas_card(OfficeFrameStyles.look(), Travel.PASS, {"mode": func() -> String: return Travel.PASS,
		"confirm": func(_m: String) -> void: pass, "go": func(_m: String) -> void: pass})
	add_child_autofree(card)
	card.size = Vector2(900, 400)
	await get_tree().process_frame
	var place := {"place": TravelText.place_name(Offices.other(GameState.office_location))}
	assert_eq((card.find_child("CardTitle", true, false) as Label).text, LevelBriefingStyles.title_text(OfficeFrameStyles.look(), Text.say("travel.destination", place)))
	var strip := card.find_child("TravelButton", true, false) as TravelStrip
	assert_eq(strip.progress(), 0.0)
	strip._process(Levers.num("travel_swipe_hint_seconds"))
	await get_tree().create_timer(TravelStrip.HOP_OUT).timeout
	assert_gt(strip.progress(), 0.0, "it hops the way it travels")
	assert_lt(strip.progress(), Levers.num("travel_swipe_commit_percent") / 100.0, "and never far enough to take the trip")
	strip._begin(40.0)
	assert_eq(strip.progress(), 0.0, "a finger on it stops the hop")
	strip._end()
	assert_eq(GameState.office_location, Offices.CAPITOL, "no trip was taken")

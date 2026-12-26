class_name CampaignDriver
extends Node
## Real clicks through the Campaign Office (P20 phase B, 2026-11-26): District office -> Step out -> Campaign Office -> Fundraising calls
## (hours, XP, fund and capital move; a result card) -> Outreach letters (pick an organization) -> the Staff tab (hire) -> Donate to your
## campaign under Step out. Then a week with a phase banner due: two pages, each shown once.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _go_to(phase: String) -> void:
	for week in range(1, 400):
		GameState.calendar = {"week": week, "phase": "work", "hours": 0}
		var info := GameState.election_phase()
		if str(info["phase"]) == phase and bool(info["player_runs"]):
			GameState.campaign_last_poll = RunCampaign.campaign_today(GameState)   # no poll card this morning (those have their own test)
			return


## Streetside Speech by real clicks: choose, pack, answer every question, pack up (2026-12-26).
func _take_a_stand(office: Node, area_id: String) -> void:
	var venue := office.get_node("VenuePanel") as Overlay
	await _click(venue.find_child("AreasTab", true, false))
	await _press(venue.find_child("Stand_" + area_id, true, false))
	var panel := office.get_node("StreetPanel") as Overlay
	_expect(panel.visible and panel.find_child("Sites", true, false) != null, "the stand's page shows the six sites")
	var hours := RunCalendar.work_hours_left(GameState)
	await _click(panel.find_child("StreetGo", true, false))
	_expect(panel.find_child("PackLimits", true, false) != null, "Pack leads to the box")
	await _click(panel.find_child("StreetGo", true, false))
	var screen := office.find_child("StreetSpeechScreen", true, false)
	_expect(screen != null, "the speech starts")
	_expect(RunCalendar.work_hours_left(GameState) < hours, "the hours are charged on leaving")
	for turn in 8:
		if office.find_child("StreetSpeechScreen", true, false) == null:
			break
		var action := screen.find_child("Action", true, false) as Button
		_expect(action.disabled, "nothing can be played before a card is picked")
		await _click(screen.find_child("StreetCard_0", true, false))
		_expect(not action.disabled, "a picked card can be played")
		await _click(action)
		await get_tree().create_timer(0.6).timeout
		await _click(action)
		await get_tree().create_timer(0.6).timeout
	_expect(panel.visible and panel.find_child("SumCard", true, false) != null, "the end page tells how it went")
	await _click(panel.find_child("Back", true, false))
	venue = office.get_node("VenuePanel") as Overlay
	var again := venue.find_child("Stand_" + area_id, true, false) as Button
	_expect(again != null and again.disabled, "one stand a day")


## The party's pledge, announced in an area by real clicks (2026-12-26).
func _make_a_pledge(office: Node, area_id: String) -> void:
	var venue := office.get_node("VenuePanel") as Overlay
	await _click(venue.find_child("ActionsTab", true, false))
	await _press(venue.find_child("PledgeButton", true, false))
	var panel := office.get_node("PledgePanel") as Overlay
	var bill := str(RunPledges.unplaced(GameState).get("bill_id", ""))
	_expect(panel.visible and not bill.is_empty(), "the pledges page shows the party's pledge")
	var before := RunStreet.warmth(GameState, area_id)
	await _click(panel.find_child("Place_" + bill, true, false))
	await _click(panel.find_child("AreaPick_" + area_id, true, false))
	_expect(RunStreet.warmth(GameState, area_id) > before, "the pledge warms the area")
	await _click(panel.find_child("Back", true, false))
	await _click(venue.find_child("AreasTab", true, false))


## Senkyokā Drive by real clicks: the route, the box, a tissue for someone, the megaphone, on to the end (2026-12-26).
func _take_a_drive(office: Node) -> void:
	GameState.campaign_van_tier = 0
	RunInventory.add_item(GameState, "SH84", 10)
	GameState.street.erase("box")
	var short := RunStreet.areas(GameState).filter(func(a: Dictionary) -> bool: return int(a["hours"]) == 1)
	var area := str(short[0]["area_id"])
	var venue := office.get_node("VenuePanel") as Overlay
	await _click(venue.find_child("ActionsTab", true, false))
	await _click(venue.find_child("AreasTab", true, false))
	await _press(venue.find_child("Drive_" + area, true, false))
	var panel := office.get_node("StreetPanel") as Overlay
	_expect(panel.visible and panel.find_child("RouteCard", true, false) != null, "the drive's page shows today's stops")
	await _click(panel.find_child("StreetGo", true, false))
	await _click(panel.find_child("StreetGo", true, false))
	var screen := office.find_child("StreetDriveScreen", true, false)
	_expect(screen != null, "the van sets off")
	var warmth := RunStreet.warmth(GameState, area)
	for stop in 6:
		if office.find_child("StreetDriveScreen", true, false) == null:
			break
		await _click(screen.find_child("Item_SH84", true, false))
		for view: StreetPersonView in (screen.get("_views") as Dictionary).values():
			await _click(view)
			break
		await _click(screen.find_child("Megaphone", true, false))
		await _click(screen.find_child("DriveOn", true, false))
		await get_tree().create_timer(1.1).timeout
	_expect(panel.visible and panel.find_child("StopsCard", true, false) != null, "the end page goes stop by stop")
	_expect(RunStreet.warmth(GameState, area) > warmth, "the area is warmer")
	await _click(panel.find_child("Back", true, false))
	_expect((venue.find_child("Drive_" + area, true, false) as Button).disabled, "one drive a day")


## Hitting the Pavement by real clicks: choose the other game, hand a tissue to whoever stops, pack up (2026-12-26).
func _hit_the_pavement(office: Node, area_id: String) -> void:
	GameState.street.erase("last_stand")
	var venue := office.get_node("VenuePanel") as Overlay
	await _click(venue.find_child("ActionsTab", true, false))
	await _click(venue.find_child("AreasTab", true, false))
	await _press(venue.find_child("Stand_" + area_id, true, false))
	var panel := office.get_node("StreetPanel") as Overlay
	await _click(panel.find_child("Game_pavement", true, false))
	await _click(panel.find_child("StreetGo", true, false))
	await _click(panel.find_child("StreetGo", true, false))
	var screen := office.find_child("StreetPavementScreen", true, false)
	_expect(screen != null, "the crate goes down")
	await get_tree().create_timer(1.0).timeout
	var game: StreetPavement = screen.get("_game")
	var views: Array = screen.get("_views")
	for at in 4:
		if views[at] == null:
			continue
		if game.has_question(at):
			await _click(views[at])
			await _click(screen.find_child("StreetCard_0", true, false))
			await _click(screen.find_child("Action", true, false))
			_expect(game.answers.size() == 1, "the question is answered")
		else:
			await _click(screen.find_child("Item_SH84", true, false))
			await _click(views[at])
			_expect(game.warmth > 0, "a tissue is always welcome")
		break
	await _click(screen.find_child("PackUp", true, false))
	_expect(panel.visible and panel.find_child("SumCard", true, false) != null, "the end page tells how it went")
	await _click(panel.find_child("Back", true, false))


func _run() -> void:
	DataDB.balance["overheard_every"] = 0
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.DISTRICT
	GameState.dated_events_done = ["EV47"]
	RunPurchases.open_venue(GameState, "VN10")
	GameState.campaign_howto_seen = true
	GameState.xp = 1000
	GameState.meta["Funds"] = 200000
	GameState.campaign_capital = 400
	GameState.campaign_fund = 900000
	# A mustering week, so the banner pages are not due yet (they were shown).
	_go_to("mustering")
	GameState.campaign_banners_shown = ["%s:announcement" % GameState.election_phase()["cycle_id"]]
	OS.set_environment("COP_NO_RANDOM_EVENTS", "1")
	await _open_office()
	var office := get_tree().current_scene
	_expect(office.find_child("DonateButton", true, false) == null, "Donate to your campaign is not on the Office home screen (Cameron, 2026-11-30)")
	await _click(office.find_child("StepOutButton", true, false))
	var map := office.get_node("VenueMapPanel") as Overlay
	var go := map.find_child("Venue_VN10", true, false) as Button
	_expect(go != null and not go.disabled, "the Campaign Office is on the District map and open")
	await _press(go)
	var venue := office.get_node("VenuePanel") as Overlay
	_expect(venue.find_child("CampaignStatusCard", true, false) != null, "the Campaign Office opens with its status card")
	_expect(venue.find_child("ActionsTab", true, false) != null and venue.find_child("StaffTab", true, false) != null and venue.find_child("VanTab", true, false) != null,
		"three tabs: Actions, Staff, Van")
	var hours := RunCalendar.work_hours_left(GameState)
	await _press(venue.find_child("Do_campaign_fundraise", true, false))
	var result := office.get_node("CampaignResultPanel") as Overlay
	_expect(result.visible, "a result card tells what the action did")
	_expect(RunCalendar.work_hours_left(GameState) == hours - 4 and GameState.xp == 900 and GameState.campaign_capital == 500,
		"four hours and 100 XP spent; the XP became campaign capital")
	_expect(GameState.campaign_fund == 900000 + 60000, "Mustering pays half again: the fund gained 60,000円")
	await _click(result.find_child("Back", true, false))
	venue = office.get_node("VenuePanel") as Overlay
	await _press(venue.find_child("Do_campaign_letters", true, false))
	var pick := venue.find_child("LettersTo_BO18", true, false) as Button
	_expect(pick != null, "letters ask which organization")
	var before := int(GameState.booster_standing.get("BO18", 0))
	await _press(pick)
	_expect(int(GameState.booster_standing.get("BO18", 0)) > before, "the chosen organization's standing rose")
	_expect(GameState.campaign_actions_week == 2, "two actions this week")
	await _click((office.get_node("CampaignResultPanel") as Overlay).find_child("Back", true, false))
	venue = office.get_node("VenuePanel") as Overlay
	var third := venue.find_child("Do_campaign_mailings", true, false) as Button
	_expect(third != null and third.disabled, "a third action is greyed: the weekly limit")
	await _click(venue.find_child("StaffTab", true, false))
	var hire := venue.find_child("Hire_CS01", true, false) as Button
	_expect(hire != null and not hire.disabled, "Hire is available")
	await _press(hire)
	_expect(not RunCampaign.campaign_member(GameState, "CS01").is_empty() and GameState.campaign_capital == 410, "the organizer is hired for 150 capital (400 + 100 + 60 - 150)")
	await _click(venue.find_child("ActionsTab", true, false))
	var funds := int(GameState.meta["Funds"])
	var donate := venue.find_child("DonateButton", true, false) as Button
	_expect(donate != null and not donate.disabled, "Donate to your campaign is on the Campaign Office's Actions tab")
	await _press(donate)   # the last card of the tab can be below the fold, so it is pressed, not tapped
	var card := office.get_node("CampaignDonatePanel") as Overlay
	await _click(card.find_child("Donate_10000", true, false))
	_expect(int(GameState.meta["Funds"]) == funds - 10000, "Funds left by the donated amount")
	await _click(card.find_child("Back", true, false))
	await _click(venue.find_child("Back", true, false))
	await _click(map.find_child("Back", true, false))
	# A banner week: the announcement's two pages, shown once.
	_go_to("announcement")
	GameState.campaign_banners_shown = []
	await _open_office()
	office = get_tree().current_scene
	var banner := office.get_node("CampaignBannerPanel") as Control
	_expect(banner.visible, "the announcement banner shows when the Office opens that week")
	await _click(banner.find_child("Confirm", true, false))
	_expect(banner.visible, "a second page follows: Mustering the War Campaign")
	await _click(banner.find_child("Confirm", true, false))
	_expect(not banner.visible and not GameState.campaign_banners_shown.is_empty(), "the banner is shown once and remembered")
	# Campaign Open: the Candidate Selection Committee decides before anything else that day.
	var cycle: Dictionary = ElectionCycle.normalized(DataDB.election_cycles)[0]
	_go_to_day(int(cycle["open"]))
	GameState.election_strength = 90.0
	GameState.meta["Party support"] = 100
	GameState.booster_standing["BO32"] = 100
	GameState.campaign_banners_shown = ["EC01:announcement", "EC01:campaign"]
	GameState.campaign_last_poll = RunCampaign.campaign_today(GameState)   # no poll this morning
	await _open_office()
	office = get_tree().current_scene
	var selection_card := office.get_node("CampaignCardPanel") as Overlay
	_expect(selection_card.visible and selection_card.find_child("SelectionOutcome", true, false) != null, "the selection card shows on the morning the campaign opens")
	_expect(not RunCampaign.selection_of(GameState, "EC01").is_empty(), "and the decision is kept")
	await _click(selection_card.find_child("Confirm", true, false))
	await get_tree().create_timer(0.5).timeout
	_expect(not selection_card.visible, "Continue closes it and the Office goes on")
	# The campaign has opened, so the party's pledge is told next (2026-12-26).
	var notice := office.get_node("CampaignNoticePanel") as Overlay
	_expect(notice.visible, "the party's pledge is told when the campaign opens")
	await _click(notice.find_child("Back", true, false))
	_expect(not notice.visible, "Not now closes it")
	# During the campaign an action asks which area it is for, and the area warms (2026-12-26).
	await _click(office.find_child("StepOutButton", true, false))
	map = office.get_node("VenueMapPanel") as Overlay
	await _press(map.find_child("Venue_VN10", true, false))
	venue = office.get_node("VenuePanel") as Overlay
	await _click(venue.find_child("AreasTab", true, false))
	_expect(venue.find_child("RaceCard", true, false) != null, "the race card shows the six candidates")
	_expect(venue.find_child("ForecastCard", true, false) != null, "the Areas tab opens with the forecast")
	var first_area := str(RunStreet.areas(GameState)[0]["area_id"])
	var warmth := RunStreet.warmth(GameState, first_area)
	await _click(venue.find_child("ActionsTab", true, false))
	GameState.xp = 1000
	await _press(venue.find_child("Do_campaign_mailings", true, false))
	await _press(venue.find_child("AreaPick_" + first_area, true, false))
	_expect(RunStreet.warmth(GameState, first_area) > warmth, "the chosen area is warmer")
	await _click((office.get_node("CampaignResultPanel") as Overlay).find_child("Back", true, false))
	await _make_a_pledge(office, first_area)
	await _take_a_stand(office, first_area)
	await _take_a_drive(office)
	await _hit_the_pavement(office, first_area)
	# Election night: the six areas report, then the result; a lost seat ends the run.
	GameState.selection_results = [{"cycle_id": "EC01", "score": 65, "outcome": "smd", "strength": 5.0, "alignment": 50.0, "influence": 10.0}]
	GameState.election_strength = 5.0
	_go_to_day(int(cycle["day"]))
	GameState.campaign_banners_shown.append("EC01:election_day")
	await _open_office()
	office = get_tree().current_scene
	var night := office.get_node("CampaignCardPanel") as Overlay
	_expect(night.visible and night.find_child("CountResult", true, false) != null, "The Count shows on Sengoku no Hi")
	await _click(night.find_child("Confirm", true, false))
	await get_tree().create_timer(0.5).timeout
	_expect((office.get_node("CampaignEndPanel") as Overlay).visible, "the seat is lost, so the run ends")
	GameState.election_results = []
	# Election Day with no ballot place: the end of the run.
	GameState.selection_results = [{"cycle_id": "EC01", "score": 10, "outcome": "not_selected", "strength": 5.0, "alignment": 50.0, "influence": 10.0}]
	_go_to_day(int(cycle["day"]))
	await _open_office()
	office = get_tree().current_scene
	var end_card := office.get_node("CampaignEndPanel") as Overlay
	_expect(end_card.visible, "Sengoku no Hi without a place on the ballot ends the run")
	await _click(end_card.find_child("Confirm", true, false))
	await get_tree().create_timer(0.5).timeout
	_expect(GameState.awaiting_new_game, "the run is over and the title screen is next")
	_finish()


func _go_to_day(day: int) -> void:
	for week in range(1, 700):
		for phase: String in ["work", "weekend"]:
			for hours in [0, 8, 16, 24, 32]:
				GameState.calendar = {"week": week, "phase": phase, "hours": hours}
				if RunCampaign.campaign_today(GameState) == day:
					return


func _open_office() -> void:
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout


## Presses a button that may sit below the fold of a scrolling screen (a tap there needs a scroll first, which other tests cover).
func _press(control: Variant) -> void:
	if not (control is Button):
		_failures.append("a button this test needed does not exist")
		return
	(control as Button).pressed.emit()
	await get_tree().create_timer(0.4).timeout


func _click(control: Variant) -> void:
	if not (control is Control):
		_failures.append("a control this test needed does not exist")
		return
	await get_tree().process_frame
	await UiWait.settled(get_tree(), control)   # let the target come to rest before pressing it (UiWait, 2026-12-06)
	var where: Vector2 = get_viewport().get_screen_transform() * (control as Control).get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = where
		event.global_position = where
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().create_timer(0.2).timeout


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)


func _finish() -> void:
	SaveManager.delete_save()
	print("")
	if _failures.is_empty():
		print("CAMPAIGN TEST: PASS")
		get_tree().quit(0)
	else:
		print("CAMPAIGN TEST: FAIL")
		for failure: String in _failures:
			print("  X " + failure)
		get_tree().quit(1)

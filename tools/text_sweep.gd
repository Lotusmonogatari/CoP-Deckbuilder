extends Node
## Text sweep (design review panel P3, 2026-11-17). Opens every screen of the game at both
## phone shapes (1080 x 2340 and 1080 x 1920) and at every text size the game offers
## (Small, Normal, Large), and records what a person could not read:
##
##   letter_stacking  a Label or Button that wraps into more lines than it has words
##                    (a word split across lines, one letter a line)
##   off_screen       a visible text control, not inside a scrolling or clipping box,
##                    partly outside the screen
##   overlap          two visible text controls on the same layer whose rectangles overlap
##   small_target     a Button whose smaller side is under 122 px (the iOS 44 pt line);
##                    report only, one row per screen
##   layout_outside_group  a Button outside the box of the container that holds it (the Promises tile
##                    that jumped over the payments box, 2026-11-18); LayoutWatch. Fails the sweep.
##   layout_off_screen, layout_overlapping  a Button off the screen, or over another Button (LayoutWatch);
##                    report only
##
##     xvfb-run -a -s "-screen 0 1080x2340x24" .tools/godot --path . tools/text_sweep.tscn
##
## Environment: SWEEP_OUT=path.csv (default res://audit/text_sweep.csv), SWEEP_TEXT=small,normal,large,
## SWEEP_SHAPES=2340,1920, SWEEP_SHOTS=dir (a picture of every screen that had a problem, plus the
## screens named in SWEEP_ALWAYS, comma separated).
## The exit code is 1 when there is any letter_stacking, off_screen or layout_outside_group row (overlap
## and small_target are report only). Each text size can run in its own process; tools/text_sweep.sh
## runs the three in parallel and joins the files. Read-only for the game.

const SHAPES := {"2340": Vector2i(1080, 2340), "1920": Vector2i(1080, 1920)}
const MIN_TARGET := 122.0
const OFFICE := "res://scenes/office_hours/OfficeScreen.tscn"

## Deliberate overlays, named. A control inside any of these is never reported for overlap
## or position: the banner slides in from off screen on purpose; a card face lays its text
## over its art; the hand and the ticker scroll sideways; the labelled stand-in for a picture that
## is not drawn yet (PlaceholderArt) is art, not interface text.
const DELIBERATE := ["CueBanner", "CardView", "CardBackView", "HandScroll", "Ticker", "ListeningStrip", "PlaceholderArt"]
## Boxes that scroll or clip: what hangs past them is reached by scrolling, not off screen.
const SCROLLS := ["ScrollContainer"]

var _rows: Array[Dictionary] = []
var _screens_checked := 0
var _vp: SubViewport
var _shape := ""
var _text := ""
var _shots := ""
var _targets_seen := {}


func _ready() -> void:
	_run.call_deferred()


## Made-up Library Documents rows (the shipped ones are hidden placeholders) so the sweep can draw a found and a sealed scroll.
func _sweep_documents() -> Array:
	var base := {"title_jp": "", "party": null, "unlock_value": null, "note": null, "order": 1}
	var docs: Array = []
	for row: Dictionary in [
		{"doc_id": "LD01", "category": "party_platform", "title": "A long fixture title that will need two lines at the large text size", "kicker": "PARTY PLATFORM", "unlock": "start", "hint": ""},
		{"doc_id": "LD02", "category": "ne3", "title": "Fixture", "kicker": "ね3", "unlock": "line", "hint": "A word in the Cafeteria may lead here, and a longer hint to wrap"}]:
		var merged := base.duplicate()
		merged.merge(row)
		merged["body"] = "A fixture paragraph for the sweep, long enough to wrap over several lines at every text size and screen shape.\n\nA second paragraph."
		docs.append(merged)
	return docs


## Moves the calendar to a Wednesday in October (VEN04 is about), for the Sapporo Stage screens.
func _wednesday_in_october() -> void:
	for week in range(0, 45):
		for day in range(0, 7):
			GameState.calendar = {"week": week, "phase": "work", "hours": day * 8}
			if RunVenues.weekday_today(GameState) == 3 and GameState.current_month() == 10:
				return


func _run() -> void:
	_shots = OS.get_environment("SWEEP_SHOTS")
	var texts: PackedStringArray = (OS.get_environment("SWEEP_TEXT") if OS.has_environment("SWEEP_TEXT") and not OS.get_environment("SWEEP_TEXT").is_empty() else "small,normal,large").split(",")
	var shapes: PackedStringArray = (OS.get_environment("SWEEP_SHAPES") if not OS.get_environment("SWEEP_SHAPES").is_empty() else "2340,1920").split(",")
	var started := Time.get_ticks_msec()
	for text_size: String in texts:
		Layout.text_size_setting = text_size
		Layout.apply_text_scale()
		for shape: String in shapes:
			_text = text_size
			_shape = shape
			await _sweep_shape(SHAPES[shape])
	Layout.text_size_setting = TextScale.NORMAL
	Layout.apply_text_scale()
	var out := OS.get_environment("SWEEP_OUT")
	if out.is_empty():
		out = "res://audit/text_sweep.csv"
	_write(out)
	var hard := _rows.filter(func(r: Dictionary) -> bool: return r["problem"] in ["letter_stacking", "off_screen", "layout_outside_group"])
	print("TEXT SWEEP: %d screens, %d rows (%d letter_stacking or off_screen), %.0f s -> %s" % [
		_screens_checked, _rows.size(), hard.size(), (Time.get_ticks_msec() - started) / 1000.0, out])
	get_tree().quit(1 if not hard.is_empty() else 0)


func _write(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_line("screen,shape,text_size,control,problem,detail")
	for r: Dictionary in _rows:
		file.store_line("%s,%s,%s,\"%s\",%s,\"%s\"" % [r["screen"], r["shape"], r["text"], str(r["control"]).replace("\"", "'"), r["problem"], str(r["detail"]).replace("\"", "'")])
	file.close()


# ---------------------------------------------------------------- the screens
func _fresh_run(awaiting: bool = false) -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC02")
	GameState.awaiting_new_game = awaiting
	GameState.meta["Funds"] = 400000
	GameState.xp = 500
	GameState.staff_recruitment_tier = 2
	GameState.calendar["week"] = 4
	GameState.calendar["hours"] = 5
	GameState.time_units = 4 * 40 * 6
	for id: String in ["SF04", "SF08"]:
		RunStaffHire.hire_staff(GameState, id)
	GameState.staff_loyalty["SF04"] = 62
	GameState.booster_standing["BO03"] = 50
	GameState.inventory = {"SH04": 2, "SH37": 1, "SH38": 1}
	# SWEEP_STYLE=broadcast|woodblock sweeps that UI style (P9, 2026-11-17); the default is Living Office.
	var style := OS.get_environment("SWEEP_STYLE")
	var package := UiStyles.package_for(style, DataDB.cosmetic_packages)
	if not package.is_empty():
		GameState.owned_cosmetic_packages.append(str(package["package_id"]))
		RunPurchases.equip_cosmetic(GameState, CosmeticPieces.UI_STYLE, str(package["package_id"]))
	# SWEEP_STYLE=city_tokyo puts the player in the city that wears that look, so every screen is swept in it (2026-12-25).
	for region: Dictionary in RunTrips.active_regions():
		if CityLooks.is_city(style) and CityLooks.look_of(region) == style:
			GameState.office_location = str(region["zone"])
	UiStyle.forget()
	Layout.apply_ui_style()
	GameState.promises.append({"id": "P1", "kind": Promises.PROMISE_ITEM, "item_id": "SH04", "for_org": "BO10",
		"due_at": GameState.time_units + 96})
	seed(4242)
	BattleSetup.seed_people_draws(4242)


func _new_viewport(size: Vector2i) -> SubViewport:
	if _vp != null:
		_vp.queue_free()
		await get_tree().process_frame
	_vp = SubViewport.new()
	_vp.size = size
	_vp.disable_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	return _vp


func _load(path: String, size: Vector2i) -> Control:
	var vp := await _new_viewport(size)
	var scene: Control = (load(path) as PackedScene).instantiate()
	vp.add_child(scene)
	await _settle()
	return scene


func _settle(seconds: float = 0.45) -> void:
	await get_tree().process_frame
	await get_tree().create_timer(seconds).timeout
	# A page fits its text and then its pictures over several frames; on a busy machine the time above is only two or three of them.
	# Nothing looks at the picture meanwhile, so it is not drawn: on a machine without a graphics card a drawn frame takes a fifth of a second
	# (2026-12-28: the sweep had grown from 2 to 13 minutes a style). The layout still runs every frame.
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for i in 16:
		await get_tree().process_frame
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS


func _close_all(root: Node) -> void:
	for child in root.get_children():
		if child is Overlay and (child as Overlay).visible:
			(child as Overlay).close()
		elif child is CampaignBannerLayer:
			(child as CampaignBannerLayer).hide()


## One campaign screen in a skin: the Rules switch is set, the Campaign Office opened (and the Banners date's calendar), then the screen shown.
func _campaign_screen(office: Node, skin: String, which: String) -> void:
	DataDB.rules["campaign_skin"] = skin
	RunPurchases.open_venue(GameState, "VN10")
	GameState.office_location = Offices.DISTRICT
	GameState.campaign_howto_seen = true
	GameState.campaign_fund = 1200000
	GameState.campaign_capital = 420
	for week in range(1, 400):
		GameState.calendar = {"week": week, "phase": "work", "hours": 0}
		if str(GameState.election_phase()["phase"]) == "mustering" and bool(GameState.election_phase()["player_runs"]):
			break
	match which:
		"office": office._venues.show_venue("VN10")
		"staff":
			office._venues.show_venue("VN10")
			office._venues._campaign._on_tab("staff")
		"van":
			office._venues.show_venue("VN10")
			office._venues._campaign._on_tab("van")
		"moment":
			var party := DataDB.get_party(str(DataDB.player.get("party", "")))
			GameState.scene_colleagues["DS22"] = CampaignMoments.pick_colleague(DataDB.opponents, party, 0.3)
			office._present_event("EV131", true)
		"poll":
			CampaignLook.begin()
			office._campaign_card_panel.open_card(CampaignCards.poll_config({"date": RunCampaign.campaign_today(GameState), "source": "poll.source.pr02", "low": 47, "high": 63,
				"likely": "smd", "could_be": "list", "selected": "", "previous_mid": 48.0, "up": "poll.up.capital", "down": "poll.down.district", "final": false}), "Continue")
			CampaignLook.end()
		"selection":
			CampaignLook.begin()
			office._campaign_card_panel.open_card(CampaignCards.selection_config({"cycle_id": "EC01", "strength": 55.0, "alignment": 50.0, "influence": 85.0,
				"score": 61, "outcome": "smd"}), "Continue")
			CampaignLook.end()
		"banner":
			office._venues._campaign._banner_pages = ["announcement"]
			office._venues._campaign._banner_cycle = str(GameState.election_phase()["cycle_id"])
			office._venues._campaign._show_banner_page()
	DataDB.rules["campaign_skin"] = "samurai"


func _sweep_shape(size: Vector2i) -> void:
	# --- the title and the front door
	_fresh_run()
	var scene := await _load("res://scenes/menus/IntroScreen.tscn", size)
	await _check("A01_title", scene)
	_fresh_run(true)
	scene = await _load(OFFICE, size)
	await _check("A02_new_game_picker", scene)
	# --- the Office and its panels (one Office, many panels)
	_fresh_run()
	var office := await _load(OFFICE, size)
	_close_all(office)
	await _settle(0.2)
	await _check("B01_office_main", office)
	var panels: Array = [
		["B02_levels_list", func() -> void: office._show_levels()],
		["B03_level_briefing", func() -> void:
			office._chosen_level = DataDB.get_level("LV04")
			office._show_briefing()],
		# P12 (2026-11-19): a level with one room (no timeline) and the longest level (ten rooms).
		["B03b_level_briefing_one_room", func() -> void:
			office._chosen_level = DataDB.get_level("LV85")
			office._show_briefing()],
		["B03c_level_briefing_longest", func() -> void:
			office._chosen_level = DataDB.get_level("LV19")
			office._show_briefing()],
		# Two offices (2026-11-20): a mixed level's briefing carries a travel line; and the trip popup.
		["B03d_level_briefing_mixed", func() -> void:
			office._chosen_level = DataDB.get_level("LV05")
			office._show_briefing()],
		["B03e_travel_popup", func() -> void: office._show_travel()],
		["B04_rhetoric_training_list", func() -> void: office._show_rhetoric_training()],
		["B04b_rhetoric_training_offer", func() -> void:
			GameState.card_draw = {"item_id": "SH09", "card_id": "C23", "look": 1, "seen": ["C23"]}
			office._show_card_offer()],
		["B06_deck", func() -> void: office._show_deck()],
		["B07_card_view", func() -> void: office._show_card_look("C09")],
		["B09_marketplace", func() -> void: office._show_marketplace()],
		["B10_item_popup", func() -> void: office.get("_inventory_panel").show_item("SH37")],
		["B11_backings", func() -> void: office._show_backing()],
		["B12_staff_list", func() -> void: office._show_staff()],
		["B13_staff_profile", func() -> void: office._show_staff_profile("SF04")],
		["B14_staff_assignments", func() -> void:
			RunStaffDay.staff_ensure_day(GameState)
			office._show_staff_assignments()],
		["B15_task_popup", func() -> void:
			RunStaffDay.staff_ensure_day(GameState)
			office._show_staff_assignments()
			if not GameState.staff_day_pool.is_empty():
				office._on_task_tapped(str(GameState.staff_day_pool[0]["uid"]))],
		["B17_events_list", func() -> void: office._show_events_list()],
		["B18_event", func() -> void: office._present_event("EV02", true)],
		["B19_who_goes", func() -> void: office._on_event_delegate("EV02", "B")],
		["B20_promises", func() -> void: office._show_promises()],
		["B21_organisations", func() -> void: office._show_organisations()],
		["B22_parties", func() -> void: office._show_parties()],
		["B23_election_strength", func() -> void: office._show_election()],
		["B24_your_record", func() -> void: office._show_record()],
		["B25_request", func() -> void:
			RunPatron.arm_patron_requests(GameState)
			for id: String in GameState.patron_armed.keys():
				GameState.patron_armed[id] = -100000
			var shown := RunPatron.patron_requests_shown(GameState)
			if not shown.is_empty():
				office._open_request(str(shown[0]), "", "")],
		["B26_draft_a_bill", func() -> void: office._open_draft(true)],
		["B27_administration", func() -> void: office._show_administration_menu()],
		["B27b_management_menu", func() -> void: office._show_management()],
		["B27c_reputation_menu", func() -> void: office._show_reputation_menu()],
		["B27d_appearance", func() -> void: office._show_cosmetics()],
		["B27e_venue_map", func() -> void: office._venues.show_map()],
		["B27f_venue_screen", func() -> void: office._venues.show_venue("VN01")],
		["B27f2_station_concourse", func() -> void: office._venues.show_venue("VN06")],
		["B27f3_station_areas_open", func() -> void:
			# The station with a way of going opened: its areas and the slider show under it (2026-12-04)
			office._venues.show_venue("VN06")
			office._venues._open_station_mode(Travel.fast_mode(DataDB.balance, GameState.protagonist_id))],
		["B27f3b_station_tracks", func() -> void:
			office._venues.show_venue("VN06")
			office._venues._show_tracks("VN06")],
		["B27f4_shrine", func() -> void:
			GameState.office_location = Offices.DISTRICT
			office._venues.show_venue("VN08")],
		["B27f5_shrine_result", func() -> void:
			GameState.office_location = Offices.DISTRICT
			GameState.meta["Funds"] = 5000
			office._venues.show_venue("VN08")
			office._venues._on_do_activity("VA10")],
		["B27f6_library", func() -> void:
			GameState.office_location = Offices.CAPITOL
			office._venues.show_venue("VN02")],
		["B27f7_library_desk_reading", func() -> void:
			GameState.office_location = Offices.CAPITOL
			GameState.calendar = {"week": 3, "phase": "work", "hours": 0}
			var rooms := RunVenues.desk_rooms(GameState)
			var done := RunVenues.do_research(GameState, str(rooms[0]["stage_id"]), str(rooms[0]["level_id"]))
			office._venues.show_venue("VN02")
			office._venues._library._result = done
			office._venues._library._mode = "result"
			office._venues._library._draw()],
		["B27f8_library_codex", func() -> void:
			GameState.office_location = Offices.CAPITOL
			DataDB.library_documents = _sweep_documents()
			GameState.codex_found = {"LD01": {"day": RunVenues.venue_today(GameState), "read": false}}
			office._venues.show_venue("VN02")
			office._venues._library._on_tab("codex")],
		["B27f9_library_scroll", func() -> void:
			GameState.office_location = Offices.CAPITOL
			DataDB.library_documents = _sweep_documents()
			GameState.codex_found = {"LD01": {"day": RunVenues.venue_today(GameState), "read": false}}
			office._venues.show_venue("VN02")
			office._venues._library._on_open_doc("LD01")],
		["B27g_venue_line", func() -> void:
			RunVenues.venue_visit(GameState, "VN01")
			office._venues._current_venue = "VN01"
			office._venues._hear("VN01")],
		["B27g2_area_line_scene", func() -> void:
			DataDB.area_characters = [{"character_id": "CB01", "name": "Passerby", "name_jp": null, "title": "Capitol staff", "site": null}]
			GameState.office_location = Offices.CAPITOL
			office._venues._show_heard("VN01", {"ok": true, "number": 1, "limit": 8, "kind": "gossip", "speaker": "CB01",
				"text": "The new interns and their \"ideas.\" Ugh.", "hint": {}, "unlocked": "", "last": false, "where": "cafeteria"})],
		["B27g3_opponent_line_scene", func() -> void:
			# An opponent with a picture stands in the scene with a name plate (2026-12-03).
			GameState.office_location = Offices.CAPITOL
			office._venues._show_heard("VN01", {"ok": true, "number": 1, "limit": 8, "kind": "gossip", "speaker": "OP67",
				"text": "My district grows the rice in this bowl. Nobody in this room has thanked a farmer today.", "hint": {}, "unlocked": "", "last": false, "where": "cafeteria"})],
		["B27h_statistics", func() -> void:
			RunStats.bump(GameState.run_stats, "suits", "Earnest", 14)
			RunStats.bump(GameState.run_stats, "items", "SH20", 2)
			RunStats.bump(GameState.run_stats, "venues", "VN01", 5)
			RunStats.note_win(GameState.run_stats, RunStats.KIND_ZERO)
			office._statistics.open()],
		["B27g2b_stage", func() -> void:
			GameState.office_location = Offices.CAPITOL
			_wednesday_in_october()
			office._venues.show_venue("VN05")],
		["B27g2c_stage_performance", func() -> void:
			GameState.office_location = Offices.CAPITOL
			_wednesday_in_october()
			office._venues.show_venue("VN05")
			office._venues._on_do_activity("VA20")],
		["B27g3_cafeteria_seats", func() -> void:
			GameState.office_location = Offices.CAPITOL
			office._venues._on_activity("VN01")],
		["B27g4_cafeteria_meals", func() -> void:
			GameState.office_location = Offices.CAPITOL
			office._venues._on_activity("VN01")
			office._venues._on_seat(str(RunVenues.seat_options(GameState, "VN01")[0]["choice_id"]), "VN01")],
		["B27g5_cafeteria_lunch", func() -> void:
			GameState.office_location = Offices.CAPITOL
			office._venues._on_activity("VN01")
			office._venues._on_meal("VC22", "VN01", str(RunVenues.seat_options(GameState, "VN01")[0]["choice_id"]))],
		["B27g6_paperwork_card", func() -> void:
			office._venues._do_paperwork()],
		["B27h_venue_tips", func() -> void:
			GameState.held_tips = [{"kind": "stage_suit", "target": "ST16", "suit": "Data Driven", "where": "cafeteria", "day": RunVenues.venue_today(GameState)},
				{"kind": "opponent_suit", "target": "OP29", "suit": "Emotional", "where": "gardens", "day": RunVenues.venue_today(GameState) - 13}]
			office._venues.show_tips()],
		["B27i_speech_coach", func() -> void: office._show_speech_coach_page()],
		["B28_how_to_play", func() -> void: HowToPlayPanel.open(HowToPlayPanel.attach(office))],
		# P20 and P22 (2026-11-26): the campaign screens, in the Samurai skin and in the Gladiator skin (the Rules switch changed for each).
		["B29a_campaign_office", func() -> void: _campaign_screen(office, "samurai", "office")],
		["B29b_campaign_staff", func() -> void: _campaign_screen(office, "samurai", "staff")],
		["B29c_campaign_van", func() -> void: _campaign_screen(office, "samurai", "van")],
		["B29d_campaign_moment", func() -> void: _campaign_screen(office, "samurai", "moment")],
		["B29e_campaign_poll", func() -> void: _campaign_screen(office, "samurai", "poll")],
		["B29f_campaign_selection", func() -> void: _campaign_screen(office, "samurai", "selection")],
		["B29g_campaign_banner", func() -> void: _campaign_screen(office, "samurai", "banner")],
		["B29h_campaign_office_gladiator", func() -> void: _campaign_screen(office, "gladiator", "office")],
		["B29i_campaign_staff_gladiator", func() -> void: _campaign_screen(office, "gladiator", "staff")],
		["B29j_campaign_van_gladiator", func() -> void: _campaign_screen(office, "gladiator", "van")],
		["B29k_campaign_moment_gladiator", func() -> void: _campaign_screen(office, "gladiator", "moment")],
		["B29l_campaign_poll_gladiator", func() -> void: _campaign_screen(office, "gladiator", "poll")],
		["B29m_campaign_selection_gladiator", func() -> void: _campaign_screen(office, "gladiator", "selection")],
		["B29n_campaign_banner_gladiator", func() -> void: _campaign_screen(office, "gladiator", "banner")],
		["B29o_upkeep", func() -> void: office._show_reputation("upkeep")],
	]
	for entry: Array in panels:
		_close_all(office)
		(entry[1] as Callable).call()
		await _settle(0.3)
		await _check(str(entry[0]), office)
	# --- the week: dues owed, week over, urgent matters
	_fresh_run()
	GameState.dues_balance = 120000
	scene = await _load(OFFICE, size)
	_close_all(scene)
	await _settle(0.2)
	await _check("F02_dues_owed", scene)
	_fresh_run()
	GameState.calendar["hours"] = 40
	scene = await _load(OFFICE, size)
	await _check("F01_week_end_popup", scene)
	_fresh_run()
	GameState.meta["Constituency support"] = 15
	RunCrisis.check_crisis_triggers(GameState)
	for id: String in GameState.special_levels.keys():
		GameState.special_levels[id] = {"armed_at": -100000}
	GameState.special_forced = true
	scene = await _load(OFFICE, size)
	await _check("F03_urgent_matters", scene)
	# --- entering a level
	_fresh_run()
	_begin("LV04")
	scene = await _load(StageRouting.LEVEL_INTRO_SCENE, size)
	await _settle(0.8)
	await _check("C01_level_intro_purpose", scene)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	scene = await _load(StageRouting.TRANSITION_SCENE, size)
	await _settle(1.0)
	await _check("C05_stage_transition", scene)
	RunLevel.end_level(GameState)
	_fresh_run()
	_begin("LV66")
	scene = await _load(StageRouting.LEVEL_INTRO_SCENE, size)
	await _intro_to_lean(scene)
	await _check("C02_level_intro_bill_card", scene)
	var read := scene.find_child("ReadBill", true, false) as Button
	if read != null:
		read.pressed.emit()
		await _settle(0.3)
		await _check("C03_read_the_bill", scene)
	RunLevel.end_level(GameState)
	# --- rooms
	_fresh_run()
	_begin("LV04")
	var battle := await _load(StageRouting.BATTLE_SCENE, size)
	await _settle(0.6)
	await _check("D01_combat_turn1", battle)
	var card := str(battle.engine.state.hand[0])
	battle._on_card_chosen(card)
	battle._on_card_chosen(card)
	await _settle(0.3)
	await _check("D02_card_zoom", battle)
	battle.get_node("%CardZoom").hide()
	battle._toggle_details()
	await _settle(0.3)
	await _check("D07_details_panel", battle)
	battle._toggle_details()
	battle.get("_inventory").show_inventory()
	await _settle(0.3)
	await _check("D08_inventory", battle)
	battle.get("_inventory").close()
	battle.engine.state.gaffe = battle.engine.state.gaffe_limit
	battle._play_card_now(str(battle.engine.state.hand[0]), [])
	await _settle(1.2)
	await _check("D10_loss_result", battle)
	RunLevel.end_level(GameState)
	for pair: Array in [["E01_press_conference", "LV05"], ["E03_tv_debate", "LV91"], ["E05_office_hours", "LV86"]]:
		_fresh_run()
		_begin(str(pair[1]))
		var scene_path := StageRouting.VISITOR_SCENE if pair[1] == "LV86" else StageRouting.BATTLE_SCENE
		scene = await _load(scene_path, size)
		await _settle(0.6)
		await _check(str(pair[0]), scene)
		RunLevel.end_level(GameState)
	_fresh_run()
	GameState.booster_standing["BO03"] = 70
	RunPatron.arm_patron_requests(GameState)
	for id: String in GameState.patron_armed.keys():
		GameState.patron_armed[id] = -100000
	if RunPatron.start_patron_level(GameState, "PB032"):
		var got_visit := false
		var got_trade := false
		var guard := 0
		while RunLevel.is_in_level(GameState) and guard < 14 and not (got_visit and got_trade):
			guard += 1
			var scene_path2 := StageRouting.scene_for(GameState.level_runner.current_stage())
			if scene_path2 == StageRouting.VISIT_SCENE and not got_visit:
				scene = await _load(scene_path2, size)
				await _check("E07_member_visit", scene)
				got_visit = true
			elif scene_path2 == StageRouting.TRADE_SCENE and not got_trade:
				scene = await _load(scene_path2, size)
				await _check("E08_lobbyist_trade", scene)
				got_trade = true
			RunLevel.finish_stage(GameState, LevelRunner.WON)
		RunLevel.end_level(GameState)
	_fresh_run()
	_begin("LV66")
	while str(GameState.level_runner.current_stage().get("mode", "")) != "Vote":
		RunLevel.finish_stage(GameState, LevelRunner.WON)
	var vote := await _load(StageRouting.FLOOR_VOTE_SCENE, size)
	await _settle(0.6)
	await _check("E09_floor_vote_before", vote)
	vote._on_vote("Yes")
	await _settle(1.0)
	await _check("E10_floor_vote_result", vote)
	RunLevel.end_level(GameState)


func _begin(level_id: String) -> void:
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level(level_id))))


func _intro_to_lean(screen: Node) -> void:
	for _i in 14:
		if screen.get("_lean_shown"):
			break
		screen.get_node("CueBanner").call("clear")
		screen.set("_lines_accounted_for", screen.get("_total_lines"))
		await get_tree().process_frame
	await _settle(0.5)


## True inside a strip built to be swiped sideways on purpose (a scroll box marked "swipe_strip", the New Game
## screen's difficulty and theme squares): its later squares sit past the edge until swiped to.
func _in_swipe_strip(c: Node) -> bool:
	var node := c.get_parent()
	while node != null:
		if node is ScrollContainer and node.has_meta("swipe_strip"):
			return true
		node = node.get_parent()
	return false


# ---------------------------------------------------------------- the checks
func _check(screen_id: String, root: Node) -> void:
	_screens_checked += 1
	var size := Vector2(_vp.size)
	var layer_root := _top_layer(root)
	var controls := _text_controls(layer_root)
	var found := 0
	# Layout faults (LayoutWatch, 2026-11-19): a button outside the group that holds it fails the sweep (the
	# Promises tile that jumped over the payments box); a button off the screen or on top of another
	# is only reported here.
	for fault: Dictionary in LayoutWatch.problems(ControlProbe.collect(layer_root), Rect2(Vector2.ZERO, size)):
		found += _add_fault(screen_id, fault)
	# letter stacking
	for c: Control in controls:
		var words := _words(c)
		var lines := _line_count(c)
		if lines > 1 and lines > words:
			found += _add(screen_id, c, "letter_stacking", "%d lines for %d word(s): '%s'" % [lines, words, _text_of(c).substr(0, 40)])
	# off screen
	for c: Control in controls:
		if _in_scroll(c, layer_root):
			var r := _rect(c)
			if (r.position.x < -1.0 or r.end.x > size.x + 1.0) and not _in_swipe_strip(c):
				found += _add(screen_id, c, "off_screen", "sideways inside a scroll box: x %d to %d of %d" % [r.position.x, r.end.x, size.x])
			continue
		var rect := _rect(c)
		if rect.position.x < -1.0 or rect.end.x > size.x + 1.0 or rect.position.y < -1.0 or rect.end.y > size.y + 1.0:
			found += _add(screen_id, c, "off_screen", "x %d to %d, y %d to %d of %dx%d" % [rect.position.x, rect.end.x, rect.position.y, rect.end.y, size.x, size.y])
	# overlap
	var texted := controls.filter(func(c: Control) -> bool: return not _text_of(c).strip_edges().is_empty() and not _in_scroll_clipped_out(c, layer_root))
	for i in texted.size():
		var a: Control = texted[i]
		var ra := _shown_rect(a, layer_root)
		for j in range(i + 1, texted.size()):
			var b: Control = texted[j]
			if a.is_ancestor_of(b) or b.is_ancestor_of(a):
				continue
			var rb := _shown_rect(b, layer_root)
			var inter := ra.intersection(rb)
			if inter.size.x > 6.0 and inter.size.y > 6.0:
				found += _add(screen_id, a, "overlap", "with %s (%d x %d px)" % [layer_root.get_path_to(b) if layer_root.is_ancestor_of(b) else b.name, inter.size.x, inter.size.y])
	# small targets: one row a screen
	var small := 0
	var smallest := 99999.0
	for c: Control in _all_visible(layer_root):
		if c is Button and c.is_visible_in_tree() and not _is_deliberate(c) and not _clipped_out(c, layer_root):
			var m := minf(c.size.x * c.get_global_transform().get_scale().x, c.size.y * c.get_global_transform().get_scale().y)
			if m < MIN_TARGET and c.size.x > 4.0 and c.size.y > 4.0:
				small += 1
				smallest = minf(smallest, m)
	if small > 0:
		_rows.append({"screen": screen_id, "shape": _shape, "text": _text, "control": "(%d buttons)" % small, "problem": "small_target", "detail": "smallest side %d px" % int(smallest)})
	var always := OS.get_environment("SWEEP_ALWAYS").split(",", false)
	if (found > 0 or screen_id in always) and not _shots.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots)
		for i in 2:
			await RenderingServer.frame_post_draw   # the settled page, drawn
		_vp.get_texture().get_image().save_png("%s/%s_%s_%s.png" % [_shots, screen_id, _shape, _text])


func _add(screen_id: String, c: Control, problem: String, detail: String) -> int:
	var key := "%s|%s|%s|%s|%s|%s" % [screen_id, _shape, _text, problem, c.name, detail]
	if _targets_seen.has(key):
		return 0
	_targets_seen[key] = true
	_rows.append({"screen": screen_id, "shape": _shape, "text": _text, "control": _path(c), "problem": problem, "detail": detail})
	return 1


func _add_fault(screen_id: String, fault: Dictionary) -> int:
	var key := "%s|%s|%s|%s|%s" % [screen_id, _shape, _text, fault["what"], fault["path"]]
	if _targets_seen.has(key):
		return 0
	_targets_seen[key] = true
	_rows.append({"screen": screen_id, "shape": _shape, "text": _text, "control": str(fault["path"]),
		"problem": "layout_" + str(fault["what"]), "detail": str(fault["detail"])})
	return 1


func _path(c: Control) -> String:
	var parts: PackedStringArray = []
	var n: Node = c
	while n != null and parts.size() < 4 and n != _vp:
		parts.append(str(n.name))
		n = n.get_parent()
	parts.reverse()
	return "/".join(parts)


## What the player sees on top: the last visible Overlay (or the zoom / outcome / inventory
## panels), else the whole scene. Everything under an opaque panel is hidden by it.
func _top_layer(root: Node) -> Node:
	var top: Node = root
	for child in root.get_children():
		if (child is Overlay and (child as Overlay).visible) or (child is CampaignBannerLayer and (child as CampaignBannerLayer).visible):
			top = child   # a skinned phase banner covers the whole screen (P22)
	if top == root:
		for name_ in ["OutcomePanel", "CardZoom", "DetailsPanel"]:
			var n := root.find_child(name_, true, false)
			if n is Control and (n as Control).visible:
				top = n
		var inv := root.get_node_or_null("InventoryPanel")
		if inv is Overlay and (inv as Overlay).visible:
			top = inv
	return top


func _all_visible(root: Node) -> Array[Control]:
	var out: Array[Control] = []
	for n in root.find_children("*", "Control", true, false):
		var c := n as Control
		if c.is_visible_in_tree() and c.size.x > 0.0 and c.size.y > 0.0 and c.modulate.a > 0.1 and not _is_deliberate(c):
			out.append(c)
	if root is Control and (root as Control).is_visible_in_tree():
		out.append(root as Control)
	return out


func _text_controls(root: Node) -> Array[Control]:
	var out: Array[Control] = []
	for c: Control in _all_visible(root):
		if c is Label or c is Button or c is RichTextLabel:
			if not _text_of(c).strip_edges().is_empty() and not _clipped_out(c, root):
				out.append(c)
	return out


func _text_of(c: Control) -> String:
	if c is Label:
		return (c as Label).text
	if c is Button:
		return (c as Button).text
	if c is RichTextLabel:
		return (c as RichTextLabel).get_parsed_text()
	return ""


func _words(c: Control) -> int:
	var count := 0
	for w in _text_of(c).replace("\n", " ").strip_edges().split(" ", false):
		if not w.strip_edges().is_empty():
			count += 1
	return maxi(count, 1)


func _line_count(c: Control) -> int:
	if c is Label:
		var l := c as Label
		return l.get_line_count() if l.autowrap_mode != TextServer.AUTOWRAP_OFF else 1
	if c is Button:
		var b := c as Button
		if b.autowrap_mode == TextServer.AUTOWRAP_OFF:
			return 1
		var para := TextParagraph.new()
		para.width = maxf(b.size.x - b.get_theme_stylebox("normal").get_minimum_size().x, 1.0)
		para.break_flags = TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | TextServer.BREAK_MANDATORY
		para.add_string(b.text, b.get_theme_font("font"), b.get_theme_font_size("font_size"))
		return para.get_line_count()
	return 1


func _rect(c: Control) -> Rect2:
	return c.get_global_transform() * Rect2(Vector2.ZERO, c.size)


## The part of a control that can actually be seen: its rectangle cut down to every
## clipping or scrolling box it sits in (text scrolled half out of view is not on screen).
func _shown_rect(c: Control, root: Node) -> Rect2:
	var r := _rect(c)
	var n: Node = c.get_parent()
	while n != null and n != root and n != _vp:
		if n is Control and ((n as Control).clip_contents or n is ScrollContainer):
			r = r.intersection(_rect(n as Control))
		n = n.get_parent()
	return r


func _is_deliberate(c: Node) -> bool:
	var n: Node = c
	while n != null and n != _vp:
		if str(n.name) in DELIBERATE or (n.get_script() != null and str(n.get_script().get_global_name()) in DELIBERATE):
			return true
		n = n.get_parent()
	return false


func _in_scroll(c: Control, root: Node) -> bool:
	var n: Node = c.get_parent()
	while n != null and n != root and n != _vp:
		if n is ScrollContainer:
			return true
		n = n.get_parent()
	return false


## True for a control that sits inside a clipping or scrolling box and lies wholly outside its
## visible area (scrolled away): never on screen, so never reported.
func _clipped_out(c: Control, root: Node) -> bool:
	var n: Node = c.get_parent()
	var r := _rect(c)
	while n != null and n != root and n != _vp:
		if n is Control and ((n as Control).clip_contents or n is ScrollContainer):
			if not _rect(n as Control).intersects(r):
				return true
		n = n.get_parent()
	return false


func _in_scroll_clipped_out(c: Control, root: Node) -> bool:
	return _clipped_out(c, root)

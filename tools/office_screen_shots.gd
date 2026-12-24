extends Node
## Screenshots of the Office screens on the shared frame (P13, 2026-11-20), for the review folder
## design/review/p13_office_screens_<date>/. Run under a real display:
##
##   xvfb-run -a -s "-screen 0 1080x2340x24" .tools/godot --path . --resolution 1080x2340 \
##       res://tools/office_screen_shots.tscn -- <screen> <style> <out.png> [text_size] [pressure] [bottom]
##
## screen: office (the Office with a paid ticket held, so the travel-mode row shows) | administration | music | events[:here|coming][:funds] | management[:staff|deck|rhetoric][:hire] | marketplace[:personal|office|styles] | reputation[:overview|stakeholders|backers|parties|election|laws][:resign][:factors] ·
## style: woodblock | living_office | broadcast · text_size: small | normal | large ·
## pressure: standard | harder (Political Pressure in force) · bottom: scroll the screen to its foot.
## Events are drawn at the Capitol; ":funds" empties Funds so priced events show their reason and a greyed button.
## Office Management is drawn with two places per role and a few people hired; ":hire" opens an open place's candidates.
## The Marketplace is drawn with some items held, one at its carrying limit and one sold out for the level.
## Reputation is drawn with demo changes and one law so the Overview has something to show; ":resign" lowers the three
## standings so the Resign box is available; ":factors" opens the reasons pop-up of the biggest move. Draws the real screen from a fresh run; changes no saved game.

func _ready() -> void:
	_run.call_deferred()


## Moves the calendar to the first Monday in `phase` of a cycle the player runs in.
func _go_to_phase(phase: String) -> void:
	for week in range(1, 400):
		GameState.calendar = {"week": week, "phase": "work", "hours": 0}
		var info := GameState.election_phase()
		if str(info["phase"]) == phase and bool(info["player_runs"]):
			return


## The Capitol venues screens (P16): each is drawn from a state set up here, with the day's set arranged to match the mockups.
func _venue(office: Node, which: String) -> Overlay:
	var today := RunVenues.venue_today(GameState)
	var stage_tip := {"kind": "stage_suit", "target": "ST16", "suit": "Data Driven", "where": "cafeteria", "day": today - 1}
	var tips := [stage_tip, {"kind": "opponent_suit", "target": "OP29", "suit": "Emotional", "where": "gardens", "day": today - 5},
		{"kind": "stage_suit", "target": "ST08", "suit": "Divisive", "where": "cafeteria", "day": today - 10},
		{"kind": "stage_suit", "target": "ST28", "suit": "Data Driven", "where": "gardens", "day": today - 13}]
	match which:
		"map":
			office._venues.show_map()
			return office.get_node("VenueMapPanel")
		"cafeteria":
			office._venues.show_venue("VN01")
			return office.get_node("VenuePanel")
		"gardens":
			office._venues.show_venue("VN03")
			return office.get_node("VenuePanel")
		"desk", "codex", "scroll":
			# The Library's reference desk reading, the Codex list and an unrolled document (P18, 2026-11-24). The shipped Library
			# Documents rows are hidden placeholders, so the tool draws these three from fixture documents it makes up here
			# (never saved, never in the data).
			GameState.office_location = Offices.CAPITOL
			office._apply_office_look()
			GameState.meta["Funds"] = 50000
			DataDB.library_documents = _fixture_documents()
			GameState.codex_found = {"LD01": {"day": today, "read": false}}
			RunCodex.codex_find(GameState, "LD01")
			if which == "desk" or which == "scroll":
				var rooms := RunVenues.desk_rooms(GameState)
				var done := RunVenues.do_research(GameState, str(rooms[0]["stage_id"]), str(rooms[0]["level_id"]))
				office._venues.show_venue("VN02")
				if which == "desk":
					var library: Node = office._venues._library
					library._result = done
					library._mode = "result"
					library._draw()
					return office.get_node("VenuePanel")
				office._venues._library._tab = "codex"
				office._venues._library._on_open_room_file(str(rooms[0]["stage_id"]))
				return office.get_node("CodexReaderPanel")
			GameState.codex_found["LD01"] = {"day": today, "read": true}
			office._venues.show_venue("VN02")
			office._venues._library._on_tab("codex")
			return office.get_node("VenuePanel")
		"lawrecord", "lawrecordfailed":   # a decided bill's page in the Library (2026-12-24)
			GameState.office_location = Offices.CAPITOL
			var bill := BattleSetup.enriched_floor_vote(DataDB.floor_votes["BI01"])
			var engine := FloorVoteEngine.new()
			engine.setup({"bill": bill, "player_party": str(DataDB.player.get("party", ""))})
			var result := engine.choose("Yes")
			if which == "lawrecordfailed":
				result["passed"] = false
			RunParties.record_floor_vote(GameState, bill, result, "Absent" if which == "lawrecordfailed" else "Yes", which == "lawrecordfailed")
			office._venues.show_venue("VN02")
			office._venues._library._on_tab("codex")
			for doc: Dictionary in RunCodex.codex_documents(GameState):
				if not LawRecord.entry_for(doc, GameState.statute_book).is_empty():
					office._venues._library._on_open_doc(str(doc["doc_id"]))
			return office.get_node("CodexReaderPanel")
		"shrine", "shotengai", "library", "shrinedone", "coachvenue":
			# Costed activities (2026-11-24): the shrine's, the shotengai's and the Library's screens, and a result card.
			GameState.office_location = Offices.CAPITOL if which in ["library", "coachvenue"] else Offices.DISTRICT
			office._apply_office_look()
			GameState.meta["Funds"] = 50000
			if which == "shrinedone":
				GameState.venue_activity_totals["VA11"] = 4
				office._venues.show_venue("VN08")
				office._venues._on_do_activity("VA11")
				return office.get_node("VenueResultPanel")
			office._venues.show_venue({"shrine": "VN08", "shotengai": "VN09", "library": "VN02", "coachvenue": "VN04"}[which])
			return office.get_node("VenuePanel")
		"station", "tracks", "districtmap", "districtstation":
			# Travel at the stations (2026-11-24): the Capitol's concourse and tracks, the District office's map and station.
			RunInventory.add_item(GameState, "SH42", 2)
			RunInventory.add_item(GameState, "SH44", 2)
			if which.begins_with("district"):
				GameState.office_location = Offices.DISTRICT
				office._apply_office_look()
			if which == "districtmap":
				office._venues.show_map()
				return office.get_node("VenueMapPanel")
			if which == "tracks":
				office._venues.show_venue("VN06")
				office._venues._show_tracks("VN06")
				return office.get_node("StationTracksPanel")
			office._venues.show_venue("VN07" if which == "districtstation" else "VN06")
			return office.get_node("VenuePanel")
		"scene_cb", "scene_ca", "scene_di", "scene_coach", "scene_opponent":
			# An overheard line spoken by an area person stands over the venue's background (2026-11-25). The sample people and lines are the
			# fixtures from Cameron's test list; none is in the data. scene_opponent is the plain card (an opponent speaks).
			DataDB.area_characters = [
				{"character_id": "CB01", "name": "Passerby", "name_jp": null, "title": "Capitol staff", "site": null},
				{"character_id": "CA01", "name": "Passerby", "name_jp": null, "title": "Capital Area resident", "site": null},
				{"character_id": "DI01", "name": "Passerby", "name_jp": null, "title": "District resident", "site": null},
				{"character_id": "VEN01", "name": "Masayuki Katō", "name_jp": "加藤正幸", "title": "Speech Coach", "site": "VN04"}]
			var cases := {
				"scene_cb": ["VN01", "CB01", "Too many new staff getting lost all day.", "cafeteria"],
				"scene_ca": ["VN06", "CA01", "Heading to the office again only to join remote calls.", ""],
				"scene_di": ["VN09", "DI01", "The wind is nice today.", ""],
				"scene_coach": ["VN04", "VEN01", "Breathe from the belly, not the throat.", ""],
				"scene_opponent": ["VN01", "OP47", "Budget tables are like choreography.", "cafeteria"]}
			var case: Array = cases[which]
			GameState.office_location = Offices.DISTRICT if case[0] == "VN09" else Offices.CAPITOL
			office._apply_office_look()
			office._venues._show_heard(case[0], {"ok": true, "number": 1, "limit": 8, "kind": "gossip", "speaker": case[1], "text": case[2],
				"hint": {}, "unlocked": "", "last": false, "where": case[3]})
			return office.get_node("VenueLinePanel")
		"campaign", "campaignstaff", "campaignvan", "campaignletters", "campaignresult", "donate", "banner_announcement", "banner_mustering", \
		"banner_campaign", "banner_election_day":
			# The Campaign Office (P20 phase B, 2026-11-26): its tabs, the letters picker, a result card, the Donate card and the four banners.
			GameState.office_location = Offices.DISTRICT
			office._apply_office_look()
			RunPurchases.open_venue(GameState, "VN10")
			GameState.meta["Funds"] = 600000
			GameState.xp = 2000
			GameState.campaign_fund = 1200000
			GameState.campaign_capital = 420
			GameState.campaign_howto_seen = true
			var phase := "mustering" if which.begins_with("campaign") or which == "donate" else which.trim_prefix("banner_")
			_go_to_phase("announcement" if phase == "announcement" else phase)
			if which == "campaignstaff":
				RunCampaign.campaign_hire(GameState, "CS01")
			if which == "campaignvan":
				RunCampaign.campaign_buy_van(GameState)
			office._venues.show_venue("VN10")
			match which:
				"campaignstaff":
					office._venues._campaign._on_tab("staff")
				"campaignvan":
					office._venues._campaign._on_tab("van")
				"campaignletters":
					office._venues._campaign._on_action("campaign_letters")
				"campaignresult":
					office._venues._campaign._do("campaign_fundraise", "")
					return office.get_node("CampaignResultPanel")
				"donate":
					office._venues._campaign.open_donate()
					return office.get_node("CampaignDonatePanel")
				"banner_announcement", "banner_mustering", "banner_campaign", "banner_election_day":
					GameState.campaign_banners_shown = []
					office._venues._campaign._banner_pages = [phase]
					office._venues._campaign._banner_cycle = str(GameState.election_phase()["cycle_id"])
					office._venues._campaign._show_banner_page()
					return office.get_node("CampaignBannerPanel")
			return office.get_node("VenuePanel")
		"stage", "listen", "perform":
			# The Sapporo Stage (2026-11-25): its screen on a Wednesday in October (VEN04 about), a Sit and Listen result and a Watch the Performance result.
			GameState.office_location = Offices.CAPITOL
			office._apply_office_look()
			_wednesday_in_october()
			office._venues.show_venue("VN05")
			if which == "listen":
				office._venues._on_do_activity("VA05")
				return office.get_node("VenueLinePanel")
			if which == "perform":
				office._venues._on_do_activity("VA20")
				return office.get_node("VenueLinePanel")
			return office.get_node("VenuePanel")
		"seats", "meals", "lunch", "paperwork":
			# The Cafeteria's seat and meal screens, the lunch result card and the paperwork confirm card (2026-11-25).
			GameState.office_location = Offices.CAPITOL
			office._apply_office_look()
			if which == "paperwork":
				office._venues._do_paperwork()
				return office.get_node("PaperworkPanel")
			office._venues._on_activity("VN01")
			var seat_id := str(RunVenues.seat_options(GameState, "VN01")[0]["choice_id"])
			if which == "meals":
				office._venues._on_seat(seat_id, "VN01")
			elif which == "lunch":
				for row: Dictionary in DataDB.venue_choices:
					if str(row["name"]) == "Sito dumplings":
						row["chance"] = 1
				office._venues._on_meal("VC22", "VN01", seat_id)
				return office.get_node("VenueResultPanel")
			return office.get_node("VenuePanel")
		"scene_go":
			# Going to a place on the move that brings an overheard line: the line first (Continue, no Back), then the place.
			DataDB.area_characters = [{"character_id": "CB01", "name": "Passerby", "name_jp": null, "title": "Capitol staff", "site": null}]
			DataDB.balance["overheard_every"] = 1
			DataDB.balance["overheard_wobble"] = 0
			GameState.office_location = Offices.CAPITOL
			office._venues._go_to("VN01", "")
			return office.get_node("VenueLinePanel")
		"gossip", "tip", "dry":
			var entry := RunVenues.venue_day(GameState, "VN01")
			var dealt: Array = entry["dealt"]
			dealt[0] = {"line_id": "VL001", "hint": {}}
			if which == "tip":
				dealt[0] = {"line_id": "VL081", "hint": {"kind": "stage_suit", "target": "ST16", "suit": "Data Driven", "text_key": "hint.stage_suit.data_driven_1"}}
			if which == "dry":
				entry["heard"] = dealt.size()
			RunVenues.venue_visit(GameState, "VN01")
			office._venues._current_venue = "VN01"
			office._venues._hear("VN01")
			return office.get_node("VenueLinePanel")
		"overheard":
			var entry := RunVenues.venue_day(GameState, "VN03")
			(entry["dealt"] as Array)[0] = {"line_id": "VL088", "hint": {"kind": "opponent_suit", "target": "OP29", "suit": "Emotional",
				"text_key": "hint.opponent_suit.emotional_1"}}
			RunVenues.venue_visit(GameState, "VN03")
			office._venues._current_venue = "VN03"
			office._venues._hear("VN03")
			return office.get_node("VenueLinePanel")
		"tips":
			GameState.held_tips = tips
			office._venues.show_tips()
			return office.get_node("TipsPanel")
		"levels":
			GameState.held_tips = tips
			office._show_levels()
			return office.get_node("LevelsPanel")
		"briefing":
			GameState.held_tips = tips
			for level: Dictionary in DataDB.levels:
				if str(level.get("description", "")) == "Backing the Local Artisans":
					office._on_level_chosen(level)
			await get_tree().create_timer(0.6).timeout
			for scroller in office.get_node("BriefingPanel").find_children("*", "ScrollContainer", true, false):
				(scroller as ScrollContainer).scroll_vertical = 100000
			return office.get_node("BriefingPanel")
		"coach":
			office._show_speech_coach_page()
			return office.get_node("ManagementPanel")
	return null


## Made-up Library Documents rows for the P18 screenshots: one found and read, one sealed in each of two other categories.
func _fixture_documents() -> Array:
	var base := {"title_jp": "", "party": null, "unlock_value": null, "note": null, "order": 1}
	var docs: Array = []
	for row: Dictionary in [
		{"doc_id": "LD01", "category": "party_platform", "title": "Frontier Party", "kicker": "PARTY PLATFORM", "unlock": "start", "hint": ""},
		{"doc_id": "LD02", "category": "party_platform", "title": "Heritage Party", "kicker": "PARTY PLATFORM", "unlock": "line", "hint": "Five more parties"},
		{"doc_id": "LD03", "category": "ne3", "title": "ね3 (fixture)", "kicker": "ね3", "unlock": "line", "hint": "A word in the Cafeteria may lead here"},
		{"doc_id": "LD04", "category": "history", "title": "History (fixture)", "kicker": "HISTORY", "unlock": "line", "hint": "Visits around the Capital Area may lead here"}]:
		var merged := base.duplicate()
		merged.merge(row)
		merged["body"] = "A fixture paragraph for the screenshot.\n\nA second paragraph."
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
	var args := OS.get_cmdline_user_args()
	var screen := args[0] if args.size() > 0 else "administration"
	var style := args[1] if args.size() > 1 else UiStyles.LIVING_OFFICE
	var out := args[2] if args.size() > 2 else "/tmp/office_screen.png"
	var size_setting := args[3] if args.size() > 3 else ""
	var pressure := args[4] if args.size() > 4 else ""
	var bottom := args.size() > 5 and args[5] == "bottom"
	GameState.start_new_run(OS.get_environment("COP_PC") if OS.has_environment("COP_PC") else "PC01")
	# P22: the campaign skin to draw (samurai or gladiator); anything else leaves the Rules default.
	if OS.has_environment("COP_SKIN"):
		DataDB.rules["campaign_skin"] = OS.get_environment("COP_SKIN")
	GameState.awaiting_new_game = false
	UiStyle.trying = style
	UiStyle.sync()
	if not size_setting.is_empty():
		Layout.text_size_setting = size_setting
	if pressure == "harder":
		GameState.difficulty = Difficulty.HARDER
	var office := (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
	add_child(office)
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	var menu: Overlay = null
	var parts := screen.split(":")
	match parts[0]:
		"administration":
			# Both save files written (as after two saves), so the two Load rows show; removed again below.
			SaveManager.save_game()
			SaveManager.save_game(SaveManager.second_path())
			office._show_administration_menu()
			SaveManager.delete_save()
			SaveManager.delete_save(SaveManager.second_path())
			menu = office.get_node("AdministrationMenuPanel")
		"district":
			# district:PC02 — the District office's picture for that protagonist
			GameState.protagonist_id = parts[1] if parts.size() > 1 else "PC01"
			GameState.office_location = Offices.DISTRICT
			office._apply_office_look()
			menu = null
		"office":
			RunInventory.add_item(GameState, "SH42", 2)
			if "nohours" in parts:
				# ":nohours" fills the week so Step out and Catch Up on Paperwork are greyed (2026-12-04).
				GameState.calendar = {"week": 3, "phase": "work", "hours": 40}
				office._venues.refresh_button()
			if "short" in parts:
				# ":short" hires a few people and empties Funds so the End of Week Payments box carries its red warning.
				_seed_staff()
				GameState.meta["Funds"] = 5000
				office._refresh_resources()
			menu = null
		"events":
			if "funds" in parts:
				GameState.meta["Funds"] = 0
			office._show_events(parts[1] if parts.size() > 1 and parts[1] != "funds" else "here")
			menu = office.get_node("EventsPanel")
		"management":
			_seed_staff()
			var tab := parts[1] if parts.size() > 1 and parts[1] != "hire" else "staff"
			office._show_management_tab(tab)
			menu = office.get_node("ManagementPanel")
			if "hire" in parts:
				office._show_staff_candidates(Ledger.staff_roles(DataDB.staff)[0])
				menu = office.get_node("StaffPanel")
		"newweek":
			# The report that opens a new week, drawn from a staffed run with the dues unpaid so the attention block shows.
			GameState.calendar = {"week": 9, "phase": "work", "hours": 40}
			RunStaffHire.hire_staff(GameState, "SF15")
			GameState.meta["Funds"] = 0
			office._go_home()
			menu = office._new_week_panel
		"weekend", "dayreport":
			# The two end-of-period screens (2026-12-20): the End of Week card, and the staff's day report. Both draw from a staffed run.
			GameState.calendar = {"week": 9, "phase": "work", "hours": 0}
			RunStaffHire.hire_staff(GameState, "SF15")
			RunStaffHire.hire_staff(GameState, "SF08")
			GameState.booster_standing["BO18"] = 50
			if parts[0] == "dayreport":
				_seed_staff()
			if parts[0] == "weekend":
				GameState.calendar["hours"] = 40
				office._show_week_over_if_due()
				menu = office._week_over_panel
			else:
				RunStaffDay.staff_ensure_day(GameState)
				for index in 3:
					RunStaffDay.staff_assign(GameState, str(GameState.staff_day_pool[index]["uid"]), "SF15" if index != 1 else "SF08")
				RunStaffDay.staff_confirm_day(GameState)
				GameState.spend_hours(8)
				# The staff's week, with how a bill moved them (2026-12-24): it opens with the new week's report.
				for bill: Dictionary in DataDB.floor_votes.values():
					if GameState.staff_week_bills.size() < 3:
						RunStance.set_bill_lean(GameState, str(bill["bill_id"]), BillStance.SUPPORT)
						RunStance.apply_stance_vote(GameState, "Yes")
				office._go_home()
				menu = office._new_week_panel
		"music":
			Layout.music_off = [MusicPlaylist.files(DataDB.playlist)[1]]
			office._music_tracks.open()
			menu = office.get_node("MusicTracksPanel")
		"marketplace":
			RunInventory.add_item(GameState, "SH15", 3)
			RunInventory.add_item(GameState, "SH16", 2)
			GameState.shop_bought_this_level["SH14"] = 2
			var tabs := {"personal": Items.PERSONAL, "office": Items.OFFICE_INVENTORY, "styles": "Styles"}
			office._market_tab = tabs.get(parts[1] if parts.size() > 1 else "personal", Items.PERSONAL)
			office._show_marketplace()
			menu = office.get_node("InventoryPanel")
		"reputation":
			_seed_demo("resign" in parts)
			office._show_reputation(parts[1] if parts.size() > 1 and parts[1] != "resign" else "overview")
			menu = office.get_node("ReputationMenuPanel")
			if "factors" in parts:
				var first: Dictionary = ReputationModel.moves()[0]
				office._show_standing_factors(first["booster"])
				menu = office.get_node("StandingFactorsPanel")
		"venue":
			# venue:map | cafeteria | gardens | station | tracks | districtmap | districtstation | gossip | tip | overheard | dry | tips | levels | briefing | coach (P16, 2026-11-23)
			menu = await _venue(office, parts[1] if parts.size() > 1 else "map")
		"popup":
			# The group-1 pop-ups (P14): popup:decision | scenario | moved | week | promises | broken | alert | resume | forced | hosted | result
			menu = _popup(office, parts[1] if parts.size() > 1 else "decision")
		_:
			push_error("unknown screen '%s'" % screen)
			get_tree().quit(1)
			return
	await get_tree().create_timer(0.5).timeout
	if bottom and menu != null:
		var scroll := menu.find_child("FrameScroll", true, false) as ScrollContainer
		if scroll == null:   # a plain pop-up (the Library's reader) has one unnamed scroll
			scroll = menu.find_children("*", "ScrollContainer", true, false)[0]
		scroll.scroll_vertical = 100000
		await get_tree().create_timer(0.3).timeout
	# FLASH_BUTTON=<node name> (or "first"): light that button with the gold press confirmation and capture it 0.2 s into the fade.
	var flash_name := OS.get_environment("FLASH_BUTTON")
	if not flash_name.is_empty() and menu != null:
		var target: BaseButton = null
		for found: Node in menu.find_children("*", "BaseButton", true, false):
			if (flash_name == "first" and not (found as BaseButton).disabled and (found as BaseButton).is_visible_in_tree() and found is Button and not (found as Button).text.is_empty()) \
					or str(found.name) == flash_name:
				target = found as BaseButton
				break
		if target != null:
			PressFlash.flash(target)
			await get_tree().create_timer(0.2).timeout
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()


## Opens one of the group-1 pop-up cards over the Office and returns its Overlay.
func _popup(office: Node, kind: String) -> Overlay:
	GameState.meta["Funds"] = 400000
	if kind.begins_with("event_"):
		# popup:event_EV58 (the id after the underscore): any event card
		office._present_event(kind.trim_prefix("event_"), true)
		return office.get_node("EventPanel")
	match kind:
		"lead":
			office._present_event("EV02", true)
			return office.get_node("EventPanel")
		"selection", "selectionno", "poll", "endrun", "endaside":
			# The campaign's system cards (P20 phase D): the committee's decision, a poll, and the end of the run.
			var result := {"cycle_id": "EC01", "strength": 55.0, "alignment": 50.0, "influence": 85.0, "score": 61, "outcome": "smd"}
			if kind == "selectionno":
				result = {"cycle_id": "EC01", "strength": 22.0, "alignment": 50.0, "influence": 30.0, "score": 31, "outcome": "not_selected"}
			if kind == "poll":
				CampaignLook.begin()
				office._campaign_card_panel.open_card(CampaignCards.poll_config({"date": RunCampaign.campaign_today(GameState), "source": "poll.source.pr02", "low": 47, "high": 63,
					"likely": "smd", "could_be": "list", "selected": "", "previous_mid": 48.0, "up": "poll.up.capital", "down": "poll.down.district", "final": false}), "Continue")
				CampaignLook.end()
				return office._campaign_card_panel
			if kind == "endrun" or kind == "endaside":
				office._campaign_end_panel.open_card(CampaignCards.end_config("not_selected" if kind == "endrun" else "stepped_aside"), "Goodbye")
				return office._campaign_end_panel
			CampaignLook.begin()
			office._campaign_card_panel.open_card(CampaignCards.selection_config(result), "Continue")
			CampaignLook.end()
			return office._campaign_card_panel
		"moment", "momentstaff":
			# A CAMPAIGN MOMENT! (P20 phase C): a colleague asks for money (EV131), or for a campaign staffer (EV132, with one hired).
			RunPurchases.open_venue(GameState, "VN10")
			GameState.campaign_fund = 400000
			var party := DataDB.get_party(str(DataDB.player.get("party", "")))
			GameState.scene_colleagues["DS22"] = CampaignMoments.pick_colleague(DataDB.opponents, party, 0.3)
			GameState.scene_colleagues["DS23"] = GameState.scene_colleagues["DS22"]
			if kind == "momentstaff":
				GameState.campaign_staff_hired = [CampaignStaff.hire(DataDB.campaign_staff[0])]
			office._present_event("EV132" if kind == "momentstaff" else "EV131", true)
			return office.get_node("EventPanel")
		"decision", "moved":
			var id := ""
			for event: Dictionary in DataDB.events:
				if str(event.get("trigger", "")) == "Dated" and not EventEngine.choices_for(DataDB.event_choices, str(event.get("event_id", ""))).is_empty():
					id = str(event.get("event_id", ""))
					break
			if kind == "moved":
				RunStaffHire.hire_staff(GameState, str(DataDB.staff[0].get("staff_id", "")))
				GameState.office_location = Offices.CAPITOL
				office._show_moved_card(id)
				return office._moved_panel
			office._present_event(id, false)
			return office.get_node("EventPanel")
		"scenario":
			for event: Dictionary in DataDB.events:
				if str(event.get("trigger", "")) == "Random" and not EventEngine.choices_for(DataDB.event_choices, str(event.get("event_id", ""))).is_empty():
					office._present_event(str(event.get("event_id", "")), true)
					break
			return office.get_node("EventPanel")
		"gift":
			# popup:gift: a gift handed to a staff member after Confirm (2026-11-25): the person beside the gift, the answer as narration
			var member: Dictionary = DataDB.staff[0]
			GameState.staff_hired = {str(member["role"]): {"staff_id": str(member["staff_id"]), "tier": 0}}
			GameState.staff_gift_notes = []
			GameState.staff_gift_scenes = []
			RunStaffDay._give_gift(GameState, str(member["staff_id"]), "SH04")
			office._staff_report_panel.open_card({"tag": Text.say("assign.gift_title"), "body": [StaffAssignmentsView.gift_scene(GameState.staff_gift_scenes[0])]}, "", Text.say("assign.close"))
			return office._staff_report_panel
		"assignments":
			var worker: Dictionary = DataDB.staff[0]
			GameState.staff_hired = {str(worker["role"]): {"staff_id": str(worker["staff_id"]), "tier": 0}}
			GameState.inventory["SH04"] = 1
			GameState.calendar["week"] = 9
			office._show_staff_assignments()
			return office._assignments_panel
		"overheard":
			# popup:overheard: an opponent's line in the Cafeteria, the speaker standing over the venue with a name plate (2026-12-03)
			GameState.office_location = Offices.CAPITOL
			office._venues._show_heard("VN01", {"ok": true, "number": 4, "limit": 8, "kind": "gossip", "speaker": "OP67",
				"text": "My district grows the rice in this bowl. Nobody in this room has thanked a farmer today.",
				"hint": {}, "unlocked": "", "last": false, "where": "cafeteria"})
			return office.get_node("VenueLinePanel")
		"overheard_codex", "overheard_nopicture":
			# popup:overheard_codex: the line that adds a Codex document (the card grows upward: the name plate must stay clear of it);
			# popup:overheard_nopicture: a speaker with no picture, which keeps the venue's background (2026-12-07)
			GameState.office_location = Offices.CAPITOL
			var with_document: bool = (kind == "overheard_codex")
			office._venues._show_heard("VN01", {"ok": true, "number": 4, "limit": 8, "kind": "gossip", "speaker": "OP83" if with_document else "OP999",
				"text": "Ask anyone who ran a shop in the eighties. Open markets paid for this building.",
				"hint": {}, "unlocked": "The Free-Market Years, 1973–1991" if with_document else "", "last": false, "where": "cafeteria"})
			return office.get_node("VenueLinePanel")
		"station":
			# popup:station: the Capitol's Sapporo Super Station concourse (2026-12-04)
			GameState.office_location = Offices.CAPITOL
			office._venues.show_venue("VN06")
			if OS.get_environment("STATION_OPEN") == "tracks":
				# STATION_OPEN=tracks shows the tracks screen (the rail pass and paid ticket switch)
				GameState.inventory[RunOffices.travel_item_id(GameState, Travel.TICKET)] = 2
				office._venues._show_tracks("VN06")
				return office._venues._tracks_panel
			if OS.get_environment("STATION_OPEN") != "":
				var ticket := RunOffices.travel_item_id(GameState, OS.get_environment("STATION_OPEN"))
				if not ticket.is_empty():
					GameState.inventory[ticket] = 2
				office._venues._open_station_mode(OS.get_environment("STATION_OPEN"))
			return office._venues._venue_panel
		"assigntask":
			# popup:assigntask: a task icon's popup with the row of staff pictures to give it to (2026-12-03)
			GameState.staff_recruitment_tier = 2
			for staff_id: String in ["SF04", "SF08", "SF01"]:
				RunStaffHire.hire_staff(GameState, staff_id)
			GameState.calendar["week"] = 9
			office._show_staff_assignments()
			office._on_task_tapped(str(GameState.staff_day_pool[0]["uid"]))
			return office._task_popup_panel
		"week":
			GameState.calendar = {"week": 3, "phase": "work", "hours": 40}
			office._show_week_over_if_due()
			return office.get_node("WeekOverPanel")
		"promises":
			GameState.promises = [{"id": "PR1", "who": "Visitor A", "what": "", "due": GameState.time_units + 12}]
			office._show_promises()
			return office.get_node("PromisesPanel")
		"broken":
			GameState.promises_broken_unseen = [{"id": "PR1", "who": "Visitor A"}]
			office._show_broken_promises_if_any()
			return office.get_node("PromisesPanel")
		"alert":
			GameState.pending_trigger_alerts = [{"kind": "funding_freeze", "edge": "entered", "count": 2, "amount": 1000, "name": ""}]
			office._show_trigger_alerts_if_any()
			return office.get_node("TriggerAlertPanel")
		"resume":
			RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.levels[0])))
			office._show_resume_choice_if_in_level()
			return office.get_node("ResumeChoicePanel")
		"cosmetics":
			GameState.owned_cosmetic_packages.append(str(DataDB.cosmetic_packages[0].get("package_id", "")))
			office._show_cosmetics()
			return office._cosmetics_panel
		"characters":
			office._characters.open()
			return office._characters_panel
		"statistics":
			# popup:statistics: Your Statistics with a few counts, and the Export report card (2026-11-25)
			RunStats.bump(GameState.run_stats, "suits", "Earnest", 14)
			RunStats.bump(GameState.run_stats, "suits", "Appeal", 9)
			RunStats.bump(GameState.run_stats, "items", "SH20", 2)
			RunStats.bump(GameState.run_stats, "met", "OP01", 3)
			RunStats.bump(GameState.run_stats, "venues", "VN01", 5)
			RunStats.note_promise(GameState.run_stats, true)
			RunStats.note_win(GameState.run_stats, RunStats.KIND_THRESHOLD)
			RunStats.note_win(GameState.run_stats, RunStats.KIND_ZERO)
			GameState.venue_activity_totals["VA01"] = 5
			office._statistics.open()
			return office._statistics_panel
		"characterdetail":
			# popup:characterdetail: one met visitor's page (name on top, big picture, facts low; 2026-11-24)
			office._characters._show({"met": true, "id": "VI19", "name": "Dog Man", "name_jp": "犬男", "title": "Constituent",
				"party": "", "organizations": ["Party Headquarters", "Party Faction"]})
			return office._character_detail_panel
		"howto":
			HowToPlayPanel.open(office._how_to_play_panel)
			return office._how_to_play_panel
		"newgame":
			office._show_new_game(false)
			return office._new_game_panel
		"travelpage":
			RunInventory.add_item(GameState, "SH42", 2)
			office._show_travel_page()
			return office._travel_page_panel
		"travelsheet":
			RunInventory.add_item(GameState, "SH42", 2)
			office._show_travel_page()
			office._show_travel()
			return office._travel_panel
		"party":
			office._show_party_detail("PT03")
			return office._party_detail_panel
		"draft":
			var ids: Array = []
			for component: Dictionary in DataDB.bill_components:
				if ids.size() < 2:
					ids.append(str(component.get("component_id", "")))
			office._draft_ids = ids
			office._open_draft()
			return office._draft_panel
		"law":
			office._show_law({"bill_id": "BI01", "passed": true, "yes": 58, "no": 40, "abstain": 3, "player_vote": "Yes",
				"requirement": "Majority", "yes_needed": 51})
			return office._law_panel
		"promises2":
			GameState.promises = [{"id": "PR1", "who": "Visitor A", "what": "", "due": GameState.time_units + 6, "location": "District"},
				{"id": "PR2", "who": "Visitor B", "what": "", "due": GameState.time_units + 40}]
			office._show_promises()
			return office._promises_panel
		"offer":
			for item: Dictionary in DataDB.shop:
				if item.get("card_tier") != null:
					GameState.meta["Funds"] = 1000000
					GameState.xp = 100000
					RunInventory.offer_random_card(GameState, str(item.get("item_id", "")))
					break
			office._show_card_offer()
			return office._card_reveal_panel
		"hosted":
			GameState.hosted_session = {"hosted_id": str(DataDB.hosted_events[0].get("hosted_id", ""))}
			office._hosted_panel.begin()
			return office._hosted_panel
	push_error("unknown popup '%s'" % kind)
	return null


## Demo numbers for the Reputation screens: three organizations that moved, the four meta changes, one law and a
## level cleared. With `resign` the three standings are lowered so the Resign box is available.
func _seed_demo(resign: bool) -> void:
	var ids: Array = []
	for booster: Dictionary in DataDB.boosters:
		ids.append(str(booster.get("booster_id", "")))
	var changes := [6, -3, 2]
	var standings := [58, 44, 51]
	for i in 3:
		GameState.booster_standing[ids[i]] = standings[i]
		GameState.last_booster_change[ids[i]] = changes[i]
		GameState.last_booster_cause[ids[i]] = [{"cause": "Won a debate", "amount": changes[i]}]
	GameState.last_meta_change = {"Constituency support": 4, "Reputation": -1, "Funds": 35000}
	GameState.last_meta_cause = {"Funds": [{"cause": "Stage pay", "amount": 35000}]}
	GameState.statute_book = [{"bill_id": "BI01", "passed": true, "yes": 58, "no": 40, "abstain": 3, "player_vote": "Yes",
		"requirement": "Majority", "yes_needed": 51}]
	GameState.levels_cleared = {"LV01": 2}
	if resign:
		GameState.meta["Reputation"] = 0
		GameState.meta["Party support"] = 0
		GameState.meta["Constituency support"] = 0


## Demo staff for Office Management: a second place in every role, two people in the first role and one in the next two.
func _seed_staff() -> void:
	GameState.meta["Funds"] = 1000000
	GameState.staff_recruitment_tier = 2
	GameState.staff_slot_buys = 1
	var roles := Ledger.staff_roles(DataDB.staff)
	for i in roles.size():
		var candidates := DataDB.get_staff_by_role(str(roles[i]))
		if i < 3 and candidates.size() > 0:
			RunStaffHire.hire_staff(GameState, str(candidates[0].get("staff_id", "")))
		if i == 0 and candidates.size() > 1:
			RunStaffHire.hire_staff(GameState, str(candidates[1].get("staff_id", "")))

class_name VenueDriver
extends Node
## Real clicks through the Capitol venues (P16, 2026-11-23): Capitol Office -> Step out -> Cafeteria -> Eat with Colleagues (one hour
## taken) -> Keep listening to the eighth line -> the dry line, greyed "Come back tomorrow". A forced rhetoric tip (a test seed puts it
## third in the day's set) then shows on the Levels list's Tips count, in the Tips you hold pop-up and on the briefing's room.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	# Overheard lines come up on a chance of moves; a click test must not meet one by luck (they have their own tests).
	DataDB.balance["overheard_every"] = 0
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.CAPITOL
	GameState.calendar = {"week": 1, "phase": "work", "hours": 0}
	GameState.dated_events_done = ["EV47"]
	GameState.held_tips = []
	# A level on offer here with a room that has a Favored Suit: the tip's target.
	var picked := {}
	for level: Dictionary in RunCalendar.levels_on_offer(GameState):
		# A level with at least two rooms lists them in its briefing's timeline, where the tip mark shows.
		var revealed: Array[String] = []
		for expanded_stage: Dictionary in BattleSetup.expand_level(level).get("stages", []):
			if LevelBriefing.is_revealed(expanded_stage):
				revealed.append(str(expanded_stage.get("stage_id", "")))
		if revealed.size() < 2:
			continue
		for slot in range(1, 11):
			var raw: Variant = level.get("stage_%d" % slot)
			var stage := DataDB.get_stage("" if raw == null else str(raw))
			if not stage.is_empty() and stage.get("favored_suit") != null and str(stage["favored_suit"]) != "—" \
					and str(stage.get("mode", "")) == "Combat" and picked.is_empty() and revealed.has(str(stage.get("stage_id", ""))):
				picked = {"level": level, "stage": stage}
	_expect(not picked.is_empty(), "a level on offer has a room with a Favored Suit")
	if picked.is_empty():
		_finish()
		return
	var stage_id := str((picked["stage"] as Dictionary)["stage_id"])
	var suit := str((picked["stage"] as Dictionary)["favored_suit"])
	var entry := RunVenues.venue_day(GameState, "VN01")
	var dealt: Array = entry["dealt"]
	dealt[2] = {"line_id": "VL081", "hint": {"kind": "stage_suit", "target": stage_id, "suit": suit,
		"text_key": "hint.stage_suit.%s_1" % VenueLines.suit_key_of(suit)}}
	OS.set_environment("COP_NO_RANDOM_EVENTS", "1")
	await _open_office()
	var office := get_tree().current_scene
	_expect(office.find_child("StepOutButton", true, false) != null and (office.find_child("StepOutButton", true, false) as Button).visible,
		"Step out shows at the Capitol")
	var hours := RunCalendar.work_hours_left(GameState)
	await _click(office.find_child("StepOutButton", true, false))
	var map := office.get_node("VenueMapPanel") as Overlay
	_expect(map.visible, "Step out opens the place map")
	_expect(not (map.find_child("Venue_VN05", true, false) as Button).disabled, "the Stage is open (Sit and Listen, Watch the Performance)")
	_expect(not (map.find_child("Venue_VN01", true, false) as Button).disabled, "the Cafeteria is open")
	await _click(map.find_child("Venue_VN01", true, false))
	var venue := office.get_node("VenuePanel") as Overlay
	_expect(venue.visible, "the Cafeteria's screen opens")
	await _click(venue.find_child("Activity_VN01", true, false))
	# Eat with Colleagues asks where to sit and what to eat first (2026-11-25); the hour is taken when the meal is ordered.
	_expect(RunCalendar.work_hours_left(GameState) == hours, "nothing is spent before the meal is ordered")
	_expect(venue.find_children("Choice_*", "PanelContainer", true, false).size() == 3, "three seats are offered")
	await _click(venue.find_children("Pick_*", "Button", true, false)[0])
	_expect(venue.find_children("Choice_*", "PanelContainer", true, false).size() == 10, "ten meals are offered")
	await _click(venue.find_children("Pick_*", "Button", true, false)[0])
	_expect(RunCalendar.work_hours_left(GameState) == hours - 1, "Eat with Colleagues takes one hour")
	var lunch := office.get_node("VenueResultPanel") as Overlay
	_expect(lunch.visible and _texts(lunch).contains("Seat: "), "the lunch result says where you sat")
	await _click(lunch.find_child("Back", true, false))
	var line := office.get_node("VenueLinePanel") as Overlay
	# The pop-up no longer prints "Line N of 8 today" (Cameron, 2026-12-03); the day's own count says which line is up.
	_expect(line.visible and _heard_today("VN01") == 1, "the first line is up")
	for number in range(2, 9):
		await _next_line(line, number)
		_expect(_heard_today("VN01") == number, "Keep listening shows line %d" % number)
		if number == 3:
			_expect(line.find_child("TipBox", true, false) != null, "the third line is the tip, in its tip box")
	_expect(RunCalendar.work_hours_left(GameState) == hours - 1, "Keep listening cost nothing")
	# The ninth press is polled for like the others (a click aimed while the pop-up is still fitting can miss: the flake of 2026-12-04).
	for attempt in 2:
		await _click(line.find_child("Confirm", true, false))
		for _poll in 20:
			if bool(GameState.venue_days["VN01"]["dry"]):
				break
			await get_tree().create_timer(0.1).timeout
		if bool(GameState.venue_days["VN01"]["dry"]):
			break
	var confirm := line.find_child("Confirm", true, false) as Button
	_expect(bool(GameState.venue_days["VN01"]["dry"]), "the ninth is the dry line")
	_expect(confirm != null and confirm.disabled and confirm.text == Text.say("venue.come_back"), "Keep listening is greyed: Come back tomorrow")
	# Out, and to the Levels list.
	await _click(line.find_child("Back", true, false))
	# Ordering the meal closed the Cafeteria's page, so the map is next; every page's Back is in the same place, so a hidden one is not pressed.
	for page: String in ["VenuePanel", "VenueMapPanel"]:
		if (office.get_node(page) as Overlay).visible:
			await _click((office.get_node(page) as Overlay).find_child("Back", true, false))
	var held := RunVenues.tips_held(GameState).size()
	_expect(held >= 1, "the tip is held (%d: the day's other hints are held too)" % held)
	await _click(office.get_node("%StartButton"))
	var levels := office.get_node("%LevelsPanel") as Overlay
	var tips_button := levels.find_child("TipsButton", true, false) as Button
	_expect(tips_button != null and tips_button.text.contains(str(held)), "the Levels list's Tips button counts %d" % held)
	_expect(levels.find_child("TipBadge", true, false) != null, "the level with the tipped room says so")
	await _click(tips_button)
	var tips := office.get_node("TipsPanel") as Overlay
	_expect(tips.visible and tips.find_child("TipRow_" + stage_id, true, false) != null, "the Tips you hold pop-up lists it")
	await _click(tips.find_child("Back", true, false))
	await get_tree().create_timer(0.6).timeout   # the list under the Tips pop-up settles before its button is looked up and pressed
	var level_box := levels.find_child("Level_" + str((picked["level"] as Dictionary)["level_id"]), true, false)
	var look := level_box.find_children("*", "Button", true, false) if level_box != null else []
	_expect(not look.is_empty(), "the tipped level is on the list")
	if not look.is_empty():
		await _click(look[look.size() - 1])
		var briefing := office.get_node("%BriefingPanel") as Overlay
		# The briefing draws a moment after the click; on a loaded machine it is polled for up to five seconds.
		for _poll in 50:
			await get_tree().create_timer(0.1).timeout
			if briefing.visible and briefing.find_child("TipMark_" + stage_id, true, false) != null:
				break
		_expect(briefing.visible and briefing.find_child("TipMark_" + stage_id, true, false) != null, "the briefing marks the tipped room")
	OS.set_environment("COP_NO_RANDOM_EVENTS", "1")
	await _activities(office)
	_finish()


## Costed activities (2026-11-24): the Library's Nap at the Capitol, then the Old Shrine's saisenbako at the District office. Each is
## chosen from the map, shows its cost and limit before it is done, and after it shows a result card; the screen then says it is
## done for today.
func _activities(office: Node) -> void:
	office.get("_venues").call("close_all")
	(office.get_node("%BriefingPanel") as Overlay).close()
	(office.get_node("%LevelsPanel") as Overlay).close()
	GameState.office_location = Offices.CAPITOL
	GameState.calendar = {"week": 3, "phase": "work", "hours": 0}
	GameState.pending_stage_bonuses = {}
	office.call("_refresh_calendar")
	office.get("_venues").call("show_map")
	await get_tree().create_timer(0.3).timeout
	var go := (office.get_node("VenueMapPanel") as Overlay).find_child("Venue_VN02", true, false) as Button
	_expect(go != null and not go.disabled, "the Library is open (it has a Nap and reading now)")
	var banner := (office.get_node("VenueMapPanel") as Overlay).find_child("VenueBanner", true, false) as PlaceholderArt
	_expect(banner != null and banner.fade_all_sides and banner.size.x > 600.0, "each place card shows its picture as a wide banner that fades on all four sides")
	await _click(go)
	var venue := office.get_node("VenuePanel") as Overlay
	_expect(venue.visible and venue.find_child("ActivityCard_VA14", true, false) != null, "the Library lists its activities")
	var shelves := venue.find_child("Activity_VA02", true, false) as Button
	_expect(shelves != null and not shelves.disabled, "Browse the Shelves is built now: it opens the Codex")
	_expect(venue.find_child("DeskTab", true, false) == null and venue.find_child("CodexTab", true, false) == null, "the Library has no separate Codex tab: Browse the Shelves is the way in")
	var card_text := _texts(venue.find_child("ActivityCard_VA14", true, false))
	_expect(card_text.contains(Text.say("venue.act_costs", {"list": Text.say("venue.cost_hours", {"count": 2})})) and card_text.contains(Text.say("venue.effect_energy", {"delta": "+1"})) and card_text.contains("1 of 1 left today"),
		"the Nap says its cost, its gift and its limit before it is done (%s)" % card_text.replace("\n", " | "))
	var hours := RunCalendar.work_hours_left(GameState)
	(venue.find_child("Activity_VA14", true, false) as Button).pressed.emit()
	await get_tree().create_timer(0.4).timeout
	var result := office.get_node("VenueResultPanel") as Overlay
	_expect(result.visible and _texts(result).contains("You wake rested"), "the result card tells what happened")
	_expect(RunCalendar.work_hours_left(GameState) == hours - 2 and int(GameState.pending_stage_bonuses.get("ENERGY", 0)) == 1, "two hours spent and +1 energy for the next stage")
	await _click(result.find_child("Back", true, false))
	await get_tree().create_timer(0.3).timeout
	var again := (office.get_node("VenuePanel") as Overlay).find_child("Activity_VA14", true, false) as Button
	_expect(again != null and again.disabled and again.text == Text.say("venue.refuse_limit"), "the Library is drawn again: Nap is done for today")
	# The reference desk (P18): pick a room, read it, find its Room file in the Codex and unroll it.
	var library := office.get_node("VenuePanel") as Overlay
	var hours_before_desk := RunCalendar.work_hours_left(GameState)
	await _click(library.find_child("Activity_VA18", true, false))
	var room_button: Button = null
	for button in library.find_children("Room_*", "Button", true, false):
		room_button = button
		break
	_expect(room_button != null, "the desk lists the rooms on offer")
	var room_id := String(room_button.name).split("_")[1]
	await _click(room_button)
	await get_tree().create_timer(0.3).timeout
	_expect(library.find_child("DeskResult", true, false) != null and library.find_child("DeskTipBox", true, false) != null, "the reading and the tip box show")
	_expect(library.find_children("Reading_*", "", true, false).size() == 6, "all six styles are read")
	_expect(RunCalendar.work_hours_left(GameState) == hours_before_desk - 2, "the desk took two hours")
	await _click(library.find_child("Back", true, false))   # the reading's way back to the desk
	await get_tree().create_timer(0.3).timeout
	var third: Dictionary = DataDB.venue_milestones.filter(func(m: Dictionary) -> bool: return str(m["activity_id"]) == "VA02")[0]
	GameState.venue_activity_totals["VA02"] = int(third["count"]) - 1
	await _click(library.find_child("Activity_VA02", true, false))   # Browse the Shelves opens the Codex
	await get_tree().create_timer(0.5).timeout
	var told := office.get_node("VenueResultPanel") as Overlay
	_expect(told.visible and _texts(told).contains(str(third["result_text"])), "the shelves' milestone is told on its own card")
	await _click(told.find_child("Back", true, false))
	await get_tree().create_timer(0.5).timeout
	_expect(not told.visible and library.visible, "and the Codex is still open under it")
	var file_button := library.find_child("RoomFile_" + room_id, true, false) as Button
	var listed_docs := library.find_children("Doc_*", "Button", true, false).size()
	var expected_docs := 0
	for doc: Variant in Codex.visible(DataDB.library_documents):
		if RunCodex.codex_state(GameState, str((doc as Dictionary).get("doc_id", ""))) != "sealed":
			expected_docs += 1
	_expect(listed_docs == expected_docs, "the Codex lists only found documents (%d listed, %d found)" % [listed_docs, expected_docs])
	# The Library's own documents (shown from 2026-12-07) carry NEW marks too, so count them: reading the Room file removes exactly one.
	var new_marks_before := library.find_children(CodexViews.NEW_NODE + "*", "", true, false).size()
	_expect(file_button != null and new_marks_before > 0, "the Room file is in the Codex, marked NEW")
	await _click(file_button)
	await get_tree().create_timer(0.3).timeout
	var reader := office.get_node("CodexReaderPanel") as Overlay
	_expect(reader.visible and reader.find_child("ScrollSeal", true, false) != null, "the scroll unrolls with its seal")
	# The arrows walk the whole Codex's found entries (Room files first), so a lone Room file has nothing before it; Next is live when
	# the player has found any document, and never leads to one that is still sealed.
	var found_docs := 0
	for doc: Variant in DataDB.library_documents:
		if not Codex.is_draft(doc as Dictionary) and RunCodex.codex_state(GameState, str((doc as Dictionary).get("doc_id", ""))) != "sealed":
			found_docs += 1
	_expect((reader.find_child("ReaderPrevious", true, false) as Button).disabled, "a Room file is first in the Codex, so Previous is greyed")
	_expect((reader.find_child("ReaderNext", true, false) as Button).disabled == (found_docs == 0), "Next leads to the next found entry, and is greyed only when there is none")
	await _click(reader.find_child("ReaderRollUp", true, false))
	await get_tree().create_timer(0.3).timeout
	_expect(not reader.visible and library.find_children(CodexViews.NEW_NODE + "*", "", true, false).size() == new_marks_before - 1, "Roll up closes it and the Room file's NEW mark is gone")
	# The District office's shrine.
	office.get("_venues").call("close_all")
	GameState.office_location = Offices.DISTRICT
	GameState.meta["Funds"] = 5000
	office.call("_refresh_calendar")
	office.get("_venues").call("show_map")
	await get_tree().create_timer(0.3).timeout
	var shrine_go := (office.get_node("VenueMapPanel") as Overlay).find_child("Venue_VN08", true, false) as Button
	_expect(shrine_go != null and not shrine_go.disabled, "the District office's map lists an open Old Shrine")
	await _click(shrine_go)
	(office.get_node("VenuePanel") as Overlay).find_child("Activity_VA10", true, false).emit_signal("pressed")
	await get_tree().create_timer(0.4).timeout
	_expect(int(GameState.meta["Funds"]) == 4000, "the saisenbako took 1,000円")
	_expect(RunVenues.activity_left_today(GameState, "VA10") == 0, "and it is once a day")


## Presses Keep listening and waits for the next line to show. On a busy machine (the full gate runs the click tests beside the unit tests and
## the sweeps) a press or its redraw can take longer than a fixed pause, so the text is waited for, and the press made once more if it never came
## (2026-12-02: this test failed twice in a row in the gate and passed every time on its own).
func _next_line(line: Overlay, expected_number: int) -> void:
	for attempt in 2:
		await _click(line.find_child("Confirm", true, false))
		for _poll in 20:
			if _heard_today("VN01") == expected_number:
				return
			await get_tree().create_timer(0.1).timeout


## How many lines the venue has dealt today.
func _heard_today(venue_id: String) -> int:
	return int((GameState.venue_days.get(venue_id, {}) as Dictionary).get("heard", 0))


func _texts(node: Node) -> String:
	var out := ""
	for child in node.find_children("*", "Label", true, false):
		out += (child as Label).text + "\n"
	return out


func _open_office() -> void:
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout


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
		print("VENUE TEST: PASS")
		get_tree().quit(0)
	else:
		print("VENUE TEST: FAIL")
		for failure: String in _failures:
			print("  X " + failure)
		get_tree().quit(1)

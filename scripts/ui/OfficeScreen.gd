extends Control
## The Office: the hub you return to between levels.
##
## Deliberately almost empty for now. The only thing it does is start the
## level. Visitors, correspondence, and everything else the Office will
## eventually hold come later; right now its job is to be the place the loop
## begins and ends, so the shape of a run is playable end to end.
##
## It also reports how the last level went, because going back to a hub that
## does not acknowledge what just happened feels like a bug.

@onready var _title: Label = %Title

## "· {party}", coloured with the party's own RGB (PartyDisplay.gd) —
## split out of what used to be one "{name} · {party}" string on _title
## itself so only the party portion can carry the colour. Built in code
## and inserted right after _title, the same reason _notices_label is.
var _title_party: Label
@onready var _subtitle: Label = %Subtitle
@onready var _report: Label = %Report
@onready var _start_button: Button = %StartButton
@onready var _reputation_button: Button = %ReputationButton
var _standing_panel: Overlay = null
@onready var _briefing_panel: LevelBriefingPanel = %BriefingPanel
@onready var _levels_panel: Overlay = %LevelsPanel

## The level the player is looking at, chosen on the levels screen.
var _chosen_level: Dictionary = {}
## Two offices (2026-11-20): the trip button under "Choose a level", and the popup that states a trip's cost first.
var _moved_panel: Overlay
var _travel_page_panel: Overlay
var _travel_panel: Overlay
var _travel_card: TravelCard
## The mode the strip is set to (the rail pass or a paid ticket: both are pulled), and the mode the popup is about.
var _strip_mode: String = Travel.PASS
var _popup_mode: String = Travel.PASS
## A mixed level waiting on an encounter on the train before it begins (the encounter is shown first).
var _start_after_encounter := false
var _encounter_cleared := false
## Capitol venues (P16, 2026-11-23): Step out, the place map, the venues and the Tips pop-up.
var _venues: VenuesController
## P15 (2026-11-23): the card that warns a level would outlast an Optional Decision!'s window, and whether the player said to go on.
var _clash_panel: Overlay
var _clash_accepted := false
## How each of a level's built-in trips is paid, in order (the rail pass where nothing is chosen yet).
var _travel_modes: Array[String] = []
@onready var _resources: Label = %Resources

## The Office's own dynamic flavor line(s) — data/office_notices.json,
## resolved fresh every _build() against the current staff and meta
## (OfficeNotices.gd). Built in code and inserted right after %Resources,
## the same reason _inventory_panel is: no scene-file edit needed for one
## more label in an existing column.
var _notices_label: Label
@onready var _management_button: Button = %ManagementButton
@onready var _management_panel: Overlay = %ManagementPanel
@onready var _staff_panel: Overlay = %StaffPanel

## The deck being built, while the deck screen is open. Kept here rather
## than read back off the buttons so the caption can count it as it changes.
var _draft_deck: Array[String] = []
@onready var _portrait: Control = %Portrait

## The Office's own picture, data/art.json's "OFFICE" background. Fixed —
## unlike the battle screen's, it never changes stage — so it is set once
## here rather than by whatever opens the screen.
@onready var _background: PlaceholderArt = %Background

## The Marketplace: the inventory grid and the Supplies shop together
## (design/proposals/inventory.md, folded together 2026-09-28). Built in
## code rather than placed in the scene, the same way the battle screen
## builds its card zoom: it is this script's to own.
var _inventory_panel: InventoryPanel

## "Your Record" (2026-09-28): lifetime stats — bills the influence swing
## has flipped, how many times each level has been cleared, and clears per
## tier. Built in code, the same reason _inventory_panel is.
var _record_panel: Overlay
var _law_panel: Overlay
var _parties_panel: Overlay
var _party_detail_panel: Overlay

## Cosmetic packages (2026-09-28): purely decorative outfit/background/music
## bundles, bought here and equipped per slot. Built in code, the same
## reason _record_panel is.
var _cosmetics_panel: Overlay
var _characters_panel: Overlay
var _character_detail_panel: Overlay
var _characters: CharacterCodexPanel
var _statistics_panel: Overlay
var _credits_panel: Overlay
var _credits: CreditsPanel
var _statistics: StatsPanel

## The How to Play guide (HowToPlayPanel.gd), opened from the row of buttons.
var _how_to_play_panel: Overlay

## The two intermediary menus (_build_menus()).
var _reputation_menu: Overlay
var _administration_menu: Overlay

## Rhetoric Training's card offer (SH09-11, the XP-cost card unlock tiers)
## — Cameron, 2026-09-25: showing the card itself, not just naming it in a
## sentence, is what makes drawing a random one feel like a pull rather
## than a database write; and 2026-09-27, it is shown BEFORE paying, with
## Learn it / Pass. Built in code, the same reason _inventory_panel is.
var _card_reveal_panel: Overlay
## Front and back of one card, opened from the deck screen's View button.
var _card_look_panel: Overlay

## The forced choice when the app is reopened with a level still in
## progress — Resume the Level or Abandon the Level (Cameron, 2026-10-04).
## Built in code, the same way _trigger_alert_panel is.
var _resume_choice_panel: Overlay
var _special_forced_panel: Overlay
## A patron bill's Request panel (Accept, Amend, Decline) and the Amend swap
## being previewed ("" when none).
var _request_panel: Overlay
var _draft_panel: Overlay

## The week calendar (2026-10-23): the gold square, the Friday / weekend button,
## and the three panels that carry the week's decisions.
var _calendar_square: PanelContainer
var _week_button: Button
## The Party Dues / Office Funds box beside the calendar (2026-10-28).
var _dues_box: PanelContainer
## Promises owed (2026-10-31): a button above the dues box, shown only while
## something is owed, that opens the Promises panel.
var _promises_button: Button
var _promises_panel: Overlay
## Set when the briefing's Go In button was pressed (see _on_briefing_closed).
var _briefing_went_in := false
## A beginner's Office: which buttons have arrived, and the card that tells of a new one (2026-12-30).
var _beginner: BeginnerOfficeView
## An event choice waiting on its level's briefing (2026-10-31): Go in takes
## the choice and starts the level; Back returns to the event, nothing taken.
## {event_id, letter, arrived}, or {} when the briefing came from the list.
var _event_launch := {}
## The picture chosen for each event as it was shown, reused on its result screen.
var _event_pictures: Dictionary = {}
## The biggest a staff picture is drawn on the profile.
## The speech coach's Area Characters row (his name, kanji and title come from it; his picture is its ID).
const COACH_ID := "VEN01"
const STAFF_PORTRAIT_MAX := Vector2(480, 860)
var _election_panel: Overlay
var _events_button: Button
var _events_panel: Overlay
var _event_panel: Overlay
## The Marketplace tab showing: Items.PERSONAL or Items.OFFICE_INVENTORY.
var _music_panel: Overlay
var _music_tracks: MusicTracksPanel
var _market_tab := Items.PERSONAL
## The tab the Marketplace was last drawn on: drawing it again on the same tab (after a purchase) keeps the scroll place, a new tab starts at the top.
var _market_drawn_tab := ""
var _gathering_panel: Overlay
var _hosted_panel: HostedEventPanel
var _week_confirm_panel: Overlay
var _trips: TripController   # trips abroad (2026-12-24)
var _week_over_panel: Overlay
## The End of Week Payments breakdown a tap on the Office box opens (P9, 2026-11-17).
var _payments_panel: Overlay
## Looks once a second for a work week that ran out of hours without the choice
## showing (2026-11-02), whichever way the hours were spent.
var _week_watch: Timer
## True while _build() runs, so the watch does not open a pop-up under its feet.
var _building := false
var _new_week_panel: Overlay
## The campaign's system cards (P20 phase D): selection, a poll, and the end of the run.
var _campaign_card_panel: Overlay
var _campaign_end_panel: Overlay
## The Blunder! card and its result (P21 phase B).
var _blunder_panel: Overlay
## The Rumor! or Scandal! card (P21 phase D, 2026-11-29): the accusation, what answering costs, and then what came of it.
var _accusation_panel: Overlay
## The party whip's Directive for the week (2026-11-29): a card at the start of each week, read once.
var _directive_panel: Overlay
var _draft_ids: Array = []
## The draft adds a second member visit (2026-11-05).
var _draft_extra_visit := false
var _draft_org := ""
var _request_replace := ""
var _request_with := ""

## New Game: the warning before a run is thrown away, and the choice of
## protagonist. Built in code, like the inventory.
var _new_game_panel: Overlay
var _backup_action := ""

## The warning before firing a hired Staff member — built in code, the same
## way, since firing is permanent and costs a severance (Ledger.
## staff_firing_cost()) — see design/proposals/staff_firing.md.
var _fire_staff_panel: Overlay

## One candidate's tier-by-tier profile, opened from the Staff list. Built in
## code like _fire_staff_panel (no .tscn edit, §13).
var _staff_profile_panel: Overlay

## The Staff Assignments screen (Cameron, 2026-11-16), the pop-up that explains
## one task icon, and the report of the day just ended. Built before the staff
## profile so the profile, opened from a card, draws on top of them.
var _assignments_panel: Overlay
var _task_popup_panel: Overlay
var _delegate_panel: Overlay
var _staff_report_panel: Overlay

## Which role's Fire button opened _fire_staff_panel, so the confirm handler
## (which the panel's `confirmed` signal carries no argument for) knows who.
var _firing_role := ""

## What a crisis trigger firing or resolving looks like, once the player is
## back at the Office to hear about it — same idea as the battle screen's
## own outcome panel, built in code the same way _fire_staff_panel is.
## GameState.pending_trigger_alerts is the news; this is just how it's read.
var _trigger_alert_panel: Overlay

## The scrolling news strip at the bottom of the screen — data/office_ticker.json
## via OfficeTicker.gd, driven every frame from _process(). See
## TickerPresenter.gd.
var _ticker: TickerPresenter
@onready var _ticker_strip: Control = %Ticker
@onready var _ticker_label: Label = %TickerLabel


func _ready() -> void:
	_apply_ui_style_veils()
	# The picture under everything: BASE_OFFICE.png, else BASE.png (2026-10-31).
	BaseImage.install(self, "OFFICE")
	_background.kind = PlaceholderArt.Kind.BACKGROUND
	_apply_office_look()
	_build_travel()

	_start_button.pressed.connect(_on_start_pressed)
	_briefing_panel.confirmed.connect(_on_start)
	_briefing_panel.closed.connect(_on_briefing_closed)
	_reputation_button.pressed.connect(_show_reputation_menu)
	_management_button.pressed.connect(_show_management)
	_build_inventory()
	_venues = VenuesController.new()
	# Trips leave from the stations (2026-11-24): the station screens draw the strip and the ways to go and call the trip back here.
	_venues.setup(self, find_child("InventoryButton", true, false) as Button, _show_rhetoric_training, _refresh_resources, {
		"mode": _travel_mode_for_strip, "set_mode": _set_strip_mode, "confirm": _show_travel, "go": _start_trip,
		"flights": func(look: Dictionary, hooks: Dictionary, open_way: String) -> Control: return _trips.station_card(look, hooks, open_way),
		"levels": _show_levels, "fly_home": func() -> void: _trips.ask_home()})
	_trips = TripController.new()
	_trips.setup(self, _week_cost_rows, _play_flight, _on_landed, _on_waited)
	_build_menus()
	_build_record()
	_build_cosmetics()
	_build_how_to_play()
	_build_staff_panels()
	_build_draw_and_bill_panels()
	_build_week_controls()

	_ticker = TickerPresenter.new(_ticker_strip, _ticker_label)

	_build_notices_and_party_labels()
	_beginner = BeginnerOfficeView.new()
	_beginner.setup(self, {BeginnerOffice.RESULTS: _reputation_button, BeginnerOffice.STAFF: _management_button,
		BeginnerOffice.MARKET: find_child("InventoryButton", true, false) as Button, BeginnerOffice.EVENTS: _events_button,
		BeginnerOffice.PROMISES: _promises_button, BeginnerOffice.STEP_OUT: find_child("StepOutButton", true, false) as Button,
		BeginnerOffice.PAPERWORK: find_child("PaperworkButton", true, false) as Button}, find_child("AdministrationButton", true, false) as Button)
	_venues.seat_map_under(_levels_panel)   # in a city the map is the ground every other page opens over

	# The Office's own bed. Silent until there is a file named against
	# music_office in sounds.json; this is here so that adding one is the
	# whole job, with nothing to wire up afterwards.
	Audio.play_music("music_office")

	var landed := _landed
	_landed = {}
	_week_report_open = not landed.is_empty()
	_build()
	_attach_portrait_fit()

	_open_on_arrival()
	if not landed.is_empty():
		move_child(_travel_card, get_child_count() - 1)
		_travel_card.arrive()
		_show_new_week(landed)


## The New Game pop-up, the staff pop-ups and the crisis alert. The order they are added is the order they draw in.
func _build_staff_panels() -> void:
	_new_game_panel = Overlay.new()
	_new_game_panel.name = "NewGamePanel"
	add_child(_new_game_panel)
	# Built before the fire confirmation so that one draws on top of it.
	_assignments_panel = Overlay.new()
	_assignments_panel.name = "AssignmentsPanel"
	add_child(_assignments_panel)
	_task_popup_panel = Overlay.new()
	_task_popup_panel.name = "TaskPopupPanel"
	add_child(_task_popup_panel)
	_staff_report_panel = Overlay.new()
	_staff_report_panel.name = "StaffReportPanel"
	add_child(_staff_report_panel)
	_staff_profile_panel = Overlay.new()
	_staff_profile_panel.name = "StaffProfilePanel"
	add_child(_staff_profile_panel)
	_fire_staff_panel = Overlay.new()
	_fire_staff_panel.name = "FireStaffPanel"
	add_child(_fire_staff_panel)
	_trigger_alert_panel = Overlay.new()
	_trigger_alert_panel.name = "TriggerAlertPanel"
	add_child(_trigger_alert_panel)


## The card draw, the resume and due-level choices, and the bill request and draft pop-ups, in drawing order.
func _build_draw_and_bill_panels() -> void:
	_card_reveal_panel = Overlay.new()
	_card_reveal_panel.name = "CardRevealPanel"
	# Learn it (or Pass, while passes remain) are the only ways on: a draw
	# must end in a learned card (Cameron, 2026-09-27).
	_card_reveal_panel.dismissable = false
	_card_reveal_panel.show_back = false
	add_child(_card_reveal_panel)
	_card_reveal_panel.confirmed.connect(_on_learn_confirmed)
	_card_look_panel = Overlay.new()
	_card_look_panel.name = "CardLookPanel"
	add_child(_card_look_panel)
	_resume_choice_panel = Overlay.new()
	_resume_choice_panel.name = "ResumeChoicePanel"
	# Resume or Abandon are the only ways on — a real decision, not chrome
	# to wave away (Cameron, 2026-10-04): tapping outside it, or Back, must
	# never silently pick either one for the player.
	_resume_choice_panel.dismissable = false
	_resume_choice_panel.show_back = false
	add_child(_resume_choice_panel)
	_special_forced_panel = Overlay.new()
	_special_forced_panel.name = "SpecialForcedPanel"
	# The only way on is the button: a level that has come due cannot be waved away.
	_special_forced_panel.dismissable = false
	_special_forced_panel.show_back = false
	add_child(_special_forced_panel)
	_request_panel = Overlay.new()
	_request_panel.name = "RequestPanel"
	add_child(_request_panel)
	_draft_panel = Overlay.new()
	_draft_panel.name = "DraftPanel"
	add_child(_draft_panel)


## The notices line under the resources and the party's name under the title.
func _build_notices_and_party_labels() -> void:
	_notices_label = Label.new()
	_notices_label.name = "NoticesLabel"
	_notices_label.theme_type_variation = &"SmallLabel"
	_notices_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var column := _resources.get_parent()
	column.add_child(_notices_label)
	column.move_child(_notices_label, _resources.get_index() + 1)

	_title_party = Label.new()
	_title_party.name = "TitleParty"
	_title_party.theme_type_variation = &"TitleLabel"
	var heading := _title.get_parent()
	heading.add_child(_title_party)
	heading.move_child(_title_party, _title.get_index() + 1)
	heading.sort_children.connect(_tidy_title)


## Lets the portrait give way to the text, and re-fits it whenever the page or its scroll box changes size.
func _attach_portrait_fit() -> void:
	# The portrait gives way when the screen is short or the text is big, so the calendar,
	# dues box and buttons never land on the text or off the bottom (panel P3, 2026-11-17).
	_portrait_behind = PortraitBehind.attach(self, _portrait, $Safe)
	var office_column := get_node_or_null("Safe/Scroll/Column") as Control
	var office_scroll := get_node_or_null("Safe/Scroll") as ScrollContainer
	if office_scroll != null:
		DragScroll.attach(office_scroll)
		office_scroll.resized.connect(_fit_portrait.call_deferred)
	if office_column != null:
		office_column.minimum_size_changed.connect(_fit_portrait.call_deferred)
		office_column.resized.connect(_fit_portrait.call_deferred)
		_fit_portrait.call_deferred()


## What the Office opens on: the New Game choice when there is no run yet, else a card draw left on screen.
func _open_on_arrival() -> void:
	# No save to come back to: a new player chooses who they are first.
	if GameState.awaiting_new_game:
		_resume_new_game = ""
		_show_new_game(true)
	elif not _resume_new_game.is_empty():
		var first := _resume_new_game == "first"
		_resume_new_game = ""
		_show_new_game.call_deferred(first)
	elif RunBeginner.story_due(GameState):   # the app was closed in the middle of the story
		SceneChange.to(get_tree(), StageRouting.STORY_SCENE)
	else:
		SaveManager.autosave()
		# A Rhetoric Training draw left on screen when the app closed comes
		# straight back, same card, same count — quitting is not a reroll.
		if not GameState.card_draw.is_empty():
			_show_rhetoric_training()
			_show_card_offer()


## The portrait keeps its drawn size (PortraitBehind): when the screen is short or the text is
## big the column squeezes the portrait's slot and the text lies over the lower part of the
## picture. The slot never goes below the floor (panel P3, 2026-11-17).
var _portrait_behind: PortraitBehind
const PORTRAIT_SLOT_FLOOR := 200.0
## What the compact calendar and dues boxes save on the bottom stack (170 px down to 100 px).
const COMPACT_SAVES := 70.0
var _compact := false


## The front page fits itself in three steps: the portrait's slot shrinks to its floor (the
## picture stays full size, behind the text); then the calendar and the dues box turn compact
## (the calendar drops its weekday row, both boxes are 100 px tall); then, only if it is still
## too tall, the page scrolls (the Scroll box in the scene). At 1080 x 2340 and Normal text
## nothing changes.
func _fit_portrait() -> void:
	OfficeLayouts.fit_tile_text(self)   # Large text: no tile cuts its longest word off
	var scroll := get_node_or_null("Safe/Scroll") as ScrollContainer
	var column := get_node_or_null("Safe/Scroll/Column") as Control
	if scroll == null or column == null or _portrait_behind == null:
		return
	var slot := _portrait_behind.slot
	var others := column.get_combined_minimum_size().y - slot.custom_minimum_size.y
	var room := scroll.size.y - others
	if not _compact and room < PORTRAIT_SLOT_FLOOR:
		_set_compact(true)
		others = column.get_combined_minimum_size().y - slot.custom_minimum_size.y
		room = scroll.size.y - others
	elif _compact and room >= PORTRAIT_SLOT_FLOOR + COMPACT_SAVES + 20.0:
		_set_compact(false)
		others = column.get_combined_minimum_size().y - slot.custom_minimum_size.y
		room = scroll.size.y - others
	var want := clampf(room, PORTRAIT_SLOT_FLOOR, _portrait_behind.full_height)
	if absf(want - slot.custom_minimum_size.y) > 1.0:
		slot.custom_minimum_size.y = want
	# The Promises button sits above whatever height the dues box really has at this text size.
	if _dues_box != null and _promises_button != null:
		var dues_height := maxf(_dues_box.custom_minimum_size.y, _dues_box.get_combined_minimum_size().y)
		_pin_promises_above_dues(dues_height)
		var spacer := get_node_or_null("Safe/Scroll/Column/VSpacer") as Control
		if spacer != null:
			spacer.custom_minimum_size.y = dues_height + 16.0 + 90.0 + 8.0
	# The page can be left taller than it needs: on the first launch its boxes were measured once while they were still narrow, and the
	# scroll box kept that height, so every button sat two screens down (2026-12-30). Laying it out again puts them back.
	if column.size.y > maxf(column.get_combined_minimum_size().y, scroll.size.y) + 1.0:
		scroll.queue_sort()


func _set_compact(on: bool) -> void:
	_compact = on
	CalendarSquare.set_compact(_calendar_square, on)
	DuesBox.set_compact(_dues_box, on)
	var spacer := get_node_or_null("Safe/Scroll/Column/VSpacer") as Control
	if spacer != null and _dues_box != null:
		spacer.custom_minimum_size.y = _dues_box.custom_minimum_size.y + 16.0 + 90.0 + 8.0
		_pin_promises_above_dues(_dues_box.custom_minimum_size.y)


## The Promises button's corner spot, just above the dues box. It belongs to the button only while it
## still sits in the spacer. Broadcast and Woodblock move it into a grid tile and Living Office onto a
## pin in the room; there the container places it, and writing its bottom offset here would push the
## tile up over the payments box (the 2026-11-18 playtest: fine on the first view, out of place after
## buying the Funds cap increase, because that return re-fits the page).
func _pin_promises_above_dues(dues_height: float) -> void:
	if _promises_button == null:
		return
	var spacer := get_node_or_null("Safe/Scroll/Column/VSpacer")
	if spacer == null or _promises_button.get_parent() != spacer:
		return
	_promises_button.offset_bottom = -(dues_height + 16.0)


func _process(delta: float) -> void:
	if _ticker != null:
		_ticker.advance(delta)


## Living Office: the menu's five destinations become pins in the room (RoomObjects). The Start
## button becomes the paper docket card. Does nothing in the other styles.
func _install_room_objects() -> void:
	if UiStyle.look_id() != UiStyles.LIVING_OFFICE:
		# Broadcast, Woodblock and a city abroad arrange the same buttons as tiles (OfficeLayouts).
		OfficeLayouts.install(self, {"start": _start_button, "events": _events_button, "promises": _promises_button,
			"staff": _management_button, "marketplace": find_child("InventoryButton", true, false) as Button,
			"results": _reputation_button, "admin": find_child("AdministrationButton", true, false) as Button,
			"week": _week_button, "step": find_child("StepOutButton", true, false) as Button, "paperwork": find_child("PaperworkButton", true, false) as Button})
		OfficeLayouts.dress_lower_buttons(self)
		_dress_docket()
		return
	RoomObjects.install(self, {
		"events": _events_button, "results": _reputation_button, "promises": _promises_button,
		"staff": _management_button, "marketplace": find_child("InventoryButton", true, false) as Button})
	var paper := UiStyle.colour("paper", Color(1, 0.97, 0.92))
	var ink := UiStyle.colour("ink_on_paper", Color(0.17, 0.11, 0.07))
	var card := StyleBoxFlat.new()
	card.bg_color = paper
	card.set_corner_radius_all(26)
	card.set_content_margin_all(18)
	for state: String in ["normal", "hover", "pressed", "focus"]:
		_start_button.add_theme_stylebox_override(state, card)
	var card_dim := card.duplicate() as StyleBoxFlat
	card_dim.bg_color = Color(paper.r, paper.g, paper.b, 0.6)
	_start_button.add_theme_stylebox_override("disabled", card_dim)
	_start_button.add_theme_color_override("font_disabled_color", Color(ink.r, ink.g, ink.b, 0.75))
	_dress_docket()
	for colour: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_start_button.add_theme_color_override(colour, ink)


## The Start button as a docket card (P9 review): its title, a second line saying how many hours are
## left this week, and a mark (a folder and a chevron in Living Office, a chevron in Broadcast, a red
## seal in Woodblock). The button, its name and its handler are the same in every style.
func _dress_docket() -> void:
	if _start_button.has_node("DocketHours"):
		(_start_button.get_node("DocketHours") as Label).text = RunCalendar.hours_left_line(GameState)
		return
	var style := UiStyle.look_id()
	_start_button.custom_minimum_size.y = 160.0
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box := _start_button.get_theme_stylebox(state)
		if box is StyleBoxFlat or box is CityBox:
			var padded := box.duplicate(true) as StyleBox
			padded.content_margin_top = 14.0
			padded.content_margin_bottom = 56.0
			padded.content_margin_left = 130.0 if style == UiStyles.LIVING_OFFICE else 40.0
			padded.content_margin_right = 130.0 if style != UiStyles.BROADCAST else 110.0
			_start_button.add_theme_stylebox_override(state, padded)
	var sub := Label.new()
	sub.name = "DocketHours"
	sub.theme_type_variation = &"SmallLabel"
	sub.text = RunCalendar.hours_left_line(GameState)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sub.offset_top = -58.0
	sub.offset_bottom = -12.0
	sub.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	var ink: Color
	match style:
		UiStyles.LIVING_OFFICE: ink = UiStyle.colour("ink_on_paper", Color(0.17, 0.11, 0.07))
		UiStyles.BROADCAST: ink = UiStyle.colour("ground", Color(0.04, 0.07, 0.12))
		_ when CityLooks.is_city(style): ink = CityLook.button_ink(true)
		_: ink = UiStyle.colour("paper", Color(0.97, 0.94, 0.88))
	sub.add_theme_color_override("font_color", ink)
	_start_button.add_child(sub)
	match style:
		UiStyles.LIVING_OFFICE:
			var icon := StyleMarks.make(StyleMarks.Kind.FOLDER, UiStyle.colour("paper", Color(1, 0.97, 0.92)), Vector2(84, 84),
				UiStyle.colour("ink_on_paper", Color(0.17, 0.11, 0.07)))
			icon.set_anchors_preset(Control.PRESET_CENTER_LEFT)
			icon.offset_left = 24.0
			icon.offset_right = 24.0 + 84.0
			icon.offset_top = -42.0
			icon.offset_bottom = 42.0
			_start_button.add_child(icon)
			_add_chevron(UiStyle.colour("ink_on_paper", Color(0.17, 0.11, 0.07)))
		_ when CityLooks.is_city(style):
			_add_chevron(CityLook.button_ink(true))
		UiStyles.BROADCAST:
			_add_chevron(UiStyle.colour("ground", Color(0.04, 0.07, 0.12)))
		UiStyles.WOODBLOCK:
			var seal := StyleMarks.make(StyleMarks.Kind.SEAL, UiStyle.colour("paper", Color(0.97, 0.94, 0.88)), Vector2(96, 96),
				UiStyle.colour("vermilion", Color(0.76, 0.23, 0.13)), "行")
			seal.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
			seal.offset_left = -120.0
			seal.offset_right = -24.0
			seal.offset_top = -56.0
			seal.offset_bottom = 40.0
			_start_button.add_child(seal)


func _add_chevron(colour: Color) -> void:
	var chevron := StyleMarks.make(StyleMarks.Kind.CHEVRON, colour, Vector2(70, 70))
	chevron.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	chevron.offset_left = -96.0
	chevron.offset_right = -26.0
	chevron.offset_top = -50.0
	chevron.offset_bottom = 20.0
	_start_button.add_child(chevron)


func _build() -> void:
	_building = true
	# Woodblock: a wave band along the foot of the Office, above the news ticker (P9 review).
	StyleMarks.add_wave_band(self, 64.0, 56.0)
	StyleMarks.add_print_frame(_portrait)
	RunStaffDay.staff_day_sync(GameState)   # a staff day that has ended is settled before the screen draws
	RunStaffDay.staff_ensure_day(GameState)  # and today's tasks are delivered, whether or not anyone is hired
	# Whose office it is. A placeholder name until the protagonist is cast,
	# but a named desk reads better than an anonymous one.
	var player := DataDB.player
	var name_en := str(player.get("name_en", ""))
	var party := PartyDisplay.party_name(player)

	if name_en.is_empty():
		_title.text = Text.say("office.title")
		_title_party.hide()
	elif party.is_empty():
		_title.text = Text.say("office.title_named", {"name": name_en})
		_title_party.hide()
	else:
		_title.text = name_en
		_title_party.text = "· %s" % party
		PartyLabel.apply(_title_party, DataDB.get_party(party))
		_title_party.show()
	_subtitle.text = Text.say("office.subtitle_jp")

	if _portrait is PlaceholderArt:
		var art := _portrait as PlaceholderArt
		art.kind = PlaceholderArt.Kind.CHARACTER
		art.art_id = str(player.get("player_id", ""))
		art.expression = "neutral"

	# A save taken between the stages of a level comes back here, and the
	# button goes straight back into that level rather than choosing another.
	# Two buttons carry their words in the scene file; the workbook's words win (the Text rows office.management and
	# office.reputation_and_results), so the names can be changed there ("Reputation", 2026-11-29).
	_management_button.text = Text.say("office.management")
	_reputation_button.text = Text.say("office.reputation_and_results")
	_start_button.text = Text.say(
		"office.resume_level" if RunLevel.is_in_level(GameState) else "office.choose_level")
	_report.text = _report_text()
	_refresh_resources()
	_refresh_calendar()
	# The campaign's own cards come before anything else that day (P20 phase D); each closes into a fresh build, which checks for the next.
	# Nothing owed to the run comes up while the New Game screen is about to open (a first launch, or the restyle that reloads the Office
	# when a theme is tried there): the whip's Directive appeared over "Choose your champion" before this check (tester report, 2026-11-30).
	var choosing_champion := GameState.awaiting_new_game or not _resume_new_game.is_empty()
	if not _week_report_open and not choosing_champion and (_show_campaign_card_if_due() or _show_blunder_if_any() or _show_accusation_if_any() or _show_directive_if_unseen()):
		_install_room_objects()   # the page behind the card is dressed too: it showed the plain list of buttons (playtest, 2026-12-28)
		_building = false
		return
	if not choosing_champion:
		_show_trigger_alerts_if_any()
		_show_broken_promises_if_any()
		_show_resume_choice_if_in_level()
		_day_seen = _today()
		if not _show_lapses_if_any() and not _show_followup_if_due() and not _show_dated_event_if_due() and not _show_activation_if_pending():
			_show_random_event_if_due()
		_show_week_over_if_due()
		_show_forced_special_if_due()
		if not _week_report_open and _venues != null:
			_venues.show_campaign_banner_if_due()
	_install_room_objects()
	_beginner.refresh()   # Broadcast's bar is laid out just above
	_beginner.tell_if_any.call_deferred()
	if _city_map_due and CityLook.abroad() and not RunLevel.is_in_level(GameState):
		_city_map_due = false
		_venues.show_map()
	_building = false


## In a city the player lands on the map, and comes back to it from every room (2026-12-25, Cameron): it opens once each time the Office is
## built from nothing, under whatever else is due. Its own way back leads to the Office page.
var _city_map_due := true


# ---------------------------------------------------------------------------
# The week (2026-10-23, Cameron): a gold calendar square in the unused lower
# space, a button on Friday to end the work week early, a weekend that is
# optional, and "Pay Party Dues and Go Home" to end the week.

func _build_week_controls() -> void:
	_build_calendar_corner()
	_build_week_buttons()
	_build_event_panels()
	_build_week_panels()
	_build_card_panels()
	_week_watch = Timer.new()
	_week_watch.name = "WeekWatch"
	_week_watch.wait_time = 1.0
	_week_watch.autostart = true
	_week_watch.timeout.connect(_watch_tick)
	add_child(_week_watch)


## The calendar square, the dues box and the Promises button, in the space at the foot of the page.
func _build_calendar_corner() -> void:
	var spacer := get_node_or_null("Safe/Scroll/Column/VSpacer")
	if spacer != null:
		_calendar_square = CalendarSquare.make()
		spacer.add_child(_calendar_square)
		_dues_box = DuesBox.make(_show_week_payments)
		spacer.add_child(_dues_box)
		# The calendar and the dues stack sit in this space: it never shrinks below them.
		spacer.custom_minimum_size.y = DuesBox.SIZE.y + 16.0 + 90.0 + 8.0
		_promises_button = Button.new()
		_promises_button.name = "PromisesButton"
		_promises_button.custom_minimum_size = Vector2(DuesBox.SIZE.x, 90)
		_promises_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		_promises_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_promises_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_promises_button.offset_bottom = -(DuesBox.SIZE.y + 16)
		_promises_button.pressed.connect(_show_promises)
		spacer.add_child(_promises_button)


## The week button and the Events button, placed just under Start.
func _build_week_buttons() -> void:
	_week_button = Button.new()
	_week_button.name = "WeekButton"
	_week_button.custom_minimum_size = Vector2(0, 100)
	_week_button.pressed.connect(_on_week_button_pressed)
	_start_button.get_parent().add_child(_week_button)
	_start_button.get_parent().move_child(_week_button, _start_button.get_index() + 1)

	_events_button = Button.new()
	_events_button.name = "EventsButton"
	_events_button.custom_minimum_size = Vector2(0, 100)
	_events_button.text = Text.say("event.menu_button")
	_events_button.pressed.connect(_show_events_list)
	_start_button.get_parent().add_child(_events_button)
	_start_button.get_parent().move_child(_events_button, _start_button.get_index() + 1)


## The pop-ups for events, hosted events, gatherings, promises and who goes, in drawing order.
func _build_event_panels() -> void:
	_events_panel = Overlay.new()
	_events_panel.name = "EventsPanel"
	add_child(_events_panel)
	_hosted_panel = HostedEventPanel.new()
	_hosted_panel.name = "HostedEventPanel"
	add_child(_hosted_panel)
	_hosted_panel.closed.connect(_on_hosted_closed)
	_gathering_panel = Overlay.new()
	_gathering_panel.name = "GatheringPanel"
	_gathering_panel.show_back = false
	add_child(_gathering_panel)
	_promises_panel = Overlay.new()
	_promises_panel.name = "PromisesPanel"
	add_child(_promises_panel)

	_event_panel = Overlay.new()
	_event_panel.name = "EventPanel"
	# Once an event is on screen the only way on is a choice.
	_event_panel.dismissable = false
	_event_panel.show_back = false
	add_child(_event_panel)
	# Who goes (Cameron, 2026-11-16) opens from an event choice, so it draws above the event.
	_delegate_panel = Overlay.new()
	_delegate_panel.name = "DelegatePanel"
	add_child(_delegate_panel)


## The pop-ups for ending the week early, the week's payments, the end of the week and the new week.
func _build_week_panels() -> void:
	_week_confirm_panel = Overlay.new()
	_week_confirm_panel.name = "WeekConfirmPanel"
	add_child(_week_confirm_panel)
	_payments_panel = Overlay.new()
	_payments_panel.name = "PaymentsPanel"
	_payments_panel.dismissable = true   # only read: a tap outside the card closes it
	add_child(_payments_panel)
	_week_over_panel = Overlay.new()
	_week_over_panel.name = "WeekOverPanel"
	# The work week has no hours left: weekend or home are the only ways on.
	_week_over_panel.dismissable = false
	_week_over_panel.show_back = false
	add_child(_week_over_panel)
	_new_week_panel = Overlay.new()
	_new_week_panel.name = "NewWeekPanel"
	_new_week_panel.dismissable = false
	_new_week_panel.show_back = false
	_new_week_panel.closed.connect(_on_new_week_closed)
	add_child(_new_week_panel)


## The cards that must be answered: campaign, party directive, blunder, accusation and campaign end.
func _build_card_panels() -> void:
	_campaign_card_panel = Overlay.new()
	_campaign_card_panel.name = "CampaignCardPanel"
	_campaign_card_panel.dismissable = false
	_campaign_card_panel.show_back = false
	_campaign_card_panel.confirmed.connect(_on_campaign_card_done)
	add_child(_campaign_card_panel)
	_directive_panel = Overlay.new()
	_directive_panel.name = "DirectivePanel"
	_directive_panel.dismissable = false
	_directive_panel.show_back = false
	_directive_panel.confirmed.connect(_on_directive_read)
	add_child(_directive_panel)
	_blunder_panel = Overlay.new()
	_blunder_panel.name = "BlunderPanel"
	_blunder_panel.dismissable = false
	_blunder_panel.show_back = false
	_blunder_panel.confirmed.connect(_on_blunder_card_done)
	add_child(_blunder_panel)
	_accusation_panel = Overlay.new()
	_accusation_panel.name = "AccusationPanel"
	_accusation_panel.dismissable = false
	_accusation_panel.show_back = false
	_accusation_panel.confirmed.connect(_on_accusation_card_done)
	add_child(_accusation_panel)
	_campaign_end_panel = Overlay.new()
	_campaign_end_panel.name = "CampaignEndPanel"
	_campaign_end_panel.dismissable = false
	_campaign_end_panel.show_back = false
	_campaign_end_panel.confirmed.connect(_on_campaign_end_confirmed)
	add_child(_campaign_end_panel)


## The square's two rows, and the one week button that fits today: "End the
## Work Week" on a Friday with hours left, "Pay Party Dues and Go Home" in
## the weekend, nothing otherwise (and nothing mid-level).
func _refresh_calendar() -> void:
	if _venues != null:
		_venues.refresh_button()
	CalendarSquare.refresh(_calendar_square)
	if _start_button != null and _start_button.has_node("DocketHours"):
		_dress_docket()   # the docket's "hours left" line follows the calendar
	DuesBox.refresh(_dues_box)
	if _promises_button != null:
		var owed := GameState.promises.size() + RunPledges.still_open(GameState).size()   # the campaign's pledges are listed there too
		var none_owed := owed == 0
		# In the "show all" layout the Promises button stays and is greyed with its reason (Cameron, 2026-11-30).
		_promises_button.visible = not none_owed or OfficeLayouts.shows_all()
		_promises_button.disabled = none_owed
		_promises_button.text = Text.say("office.promises_none" if none_owed else "office.promises", {"count": owed})
	if _beginner != null:
		_beginner.refresh()
	if _week_button == null:
		return
	var mid_level := RunLevel.is_in_level(GameState)
	if RunTrips.is_abroad(GameState):   # the way home is open all week, so nobody is ever stuck
		_week_button.text = Text.say("trip.home_button")
		_week_button.visible = not mid_level
	elif RunCalendar.in_weekend(GameState):
		_week_button.text = Text.say("office.go_home")
		_week_button.visible = not mid_level
	elif RunCalendar.work_week_is_full(GameState):
		# No hours left: the choice (weekend or home) stays one tap away even if
		# its pop-up was missed (2026-11-02).
		_week_button.text = Text.say("office.week_over_button")
		_week_button.visible = not mid_level
	elif RunCalendar.can_end_work_week_early(GameState):
		_week_button.text = Text.say("office.end_work_week")
		_week_button.visible = not mid_level
	else:
		_week_button.visible = false
	# The dues themselves are always on show in the Party Dues box beside the
	# calendar; the Friday line that repeated them is gone (2026-10-30).


func _on_week_button_pressed() -> void:
	if RunTrips.is_abroad(GameState):
		_trips.ask_home()
		return
	if RunCalendar.in_weekend(GameState):
		_go_home()
		return
	if RunCalendar.work_week_is_full(GameState):
		_show_week_over_if_due()
		return
	var rows: Array[Control] = [UiKit.line(Text.say("office.end_work_week_body",
		{"hours": RunCalendar.work_hours_left(GameState), "count": RunCalendar.work_hours_left(GameState)}))]
	_week_confirm_panel.ask(Text.say("office.end_work_week_title"), rows, Text.say("office.end_work_week_yes"), _on_end_work_week_confirmed)


func _on_end_work_week_confirmed() -> void:
	GameState.end_work_week()
	SaveManager.autosave()
	_build()


## The watch: a work week with no hours left and nothing showing the choice.
## Hours are spent in many places (a stage, a tour, an event, a promise kept) and
## only some of them rebuild the Office afterwards, so on one Friday the hours hit
## zero and neither the pop-up nor a button appeared until the game was reloaded
## (2026-11-02, Cameron). Waits while any other pop-up is open.
## The one-second watch: the week running out, and a new day arriving.
func _watch_tick() -> void:
	_check_week_over()
	_check_new_day()
	_beginner.tell_if_any()


## The day the Office last looked for something due. An action that spends hours (mailings, paperwork, a staff errand) can carry the
## calendar into the next day without the Office being rebuilt, and a Decision! follow-up due that day then waited for the next
## rebuild (tester report, 2026-12-19: Dan's farewell party came a day late). Here the same two checks the build makes run once
## the day has changed, and only when nothing else is open.
var _day_seen := -1


func _today() -> int:
	return WeekCalendar.today_number(GameState.calendar, RunCalendar.calendar_config(GameState))


func _check_new_day() -> void:
	if _building or _day_seen < 0 or _today() == _day_seen or RunLevel.is_in_level(GameState):
		return
	for child in get_children():
		if child is Overlay and (child as Overlay).visible and not _venues.is_standing_page(child):
			return
	_day_seen = _today()
	_refresh_calendar()
	if not _show_followup_if_due():
		_show_dated_event_if_due()


func _check_week_over() -> void:
	if _building or _week_over_panel.visible or RunLevel.is_in_level(GameState) or not RunCalendar.work_week_is_full(GameState):
		return
	for child in get_children():
		if child is Overlay and child != _week_over_panel and (child as Overlay).visible and not _venues.is_standing_page(child):
			return
	_refresh_calendar()
	_show_week_over_if_due()


## The work week ran out of hours: the player chooses the weekend or home.

## The news strip at the foot wears the city's quiet panel abroad, and its own dark band at home. In Woodblock, whose ink is dark, the
## strip itself is paper, so it stands still and only the words move (Cameron, 2026-12-26).
func _dress_ticker() -> void:
	var band := get_node("Ticker/TickerBackground") as ColorRect
	var line := get_node("Ticker/TickerLabel") as Label
	if not band.has_meta("home"):
		band.set_meta("home", band.color)
	if CityLook.active():
		band.color = CityLook.colour("quiet_fill")
		line.add_theme_color_override("font_color", CityLook.colour("brief_ink"))
	else:
		band.color = Color(UiStyle.plate_colour(), 0.94) if UiStyle.look_id() == UiStyles.WOODBLOCK else band.get_meta("home")
		line.remove_theme_color_override("font_color")
	line.add_theme_stylebox_override("normal", StyleBoxEmpty.new())


## The two translucent veils behind the title and the narration take the equipped UI style's
## plate colour (P9, 2026-11-17), so the text on them keeps its contrast in every style.
func _apply_ui_style_veils() -> void:
	var plate := UiStyle.plate_colour()
	var style := UiStyle.look_id()
	var heading: Control = $Safe/Scroll/Column/HeadingBackdropMargin/HeadingBackdrop
	var narration: Control = $Safe/Scroll/Column/TextBackdropMargin/TextBackdrop
	_dress_ticker()
	if CityLooks.is_city(style):
		heading.add_theme_stylebox_override("panel", CityLook.plate_box(12.0))
		narration.add_theme_stylebox_override("panel", CityLook.frame_box(0, 14.0))
		if UiStyle.number("shape", "glow_px", CityLook.GLOW) <= 0.0:
			(get_node("BackgroundScrim") as CanvasItem).hide()   # only the neon city's room is dimmed: the others are drawn by daylight
		narration.theme = CityLook.card_words()
		CityLook.glow(_title)
		return
	for node: Control in [heading, narration]:
		var veil := node.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		# A light (Woodblock) plate over a dark picture needs more body than a dark one.
		veil.bg_color = Color(plate.r, plate.g, plate.b, 0.9 if style == UiStyles.WOODBLOCK else 0.6)
		match style:
			UiStyles.BROADCAST:
				# The name is a slanted lower-third with a gold rule; the narration a red "office" strip.
				if node == heading:
					veil.skew = Vector2(SlantBar.SLANT * 0.5, 0.0)
					veil.border_width_bottom = 4
					veil.border_color = UiStyle.colour("gold", Color(0.89, 0.7, 0.25))
					veil.bg_color = Color(plate.r, plate.g, plate.b, 0.92)
				else:
					veil.border_width_left = 12
					veil.border_color = UiStyle.colour("live_red", Color(0.76, 0.23, 0.13))
					veil.bg_color = Color(plate.r, plate.g, plate.b, 0.85)
			UiStyles.LIVING_OFFICE:
				# The narration is a speech bubble from the protagonist (P9 review): paper, dark ink, rounded,
				# with a tail pointing up at the portrait. The name stays a rounded plate.
				if node == narration:
					veil.bg_color = UiStyle.colour("paper", Color(1, 0.97, 0.92))
					veil.set_corner_radius_all(34)
					veil.set_content_margin_all(18)
					veil.shadow_color = Color(0, 0, 0, 0.3)
					veil.shadow_size = 8
					var ink := UiStyle.colour("ink_on_paper", Color(0.17, 0.11, 0.07))
					# Dark ink for every line in the bubble, including lines added after this runs (a theme on the
					# bubble reaches them; per-label overrides did not, and left light ink on paper).
					var ink_theme := Theme.new()
					for type_name: String in ["Label", "SmallLabel", "HeaderLabel", "TitleLabel", "JapaneseAccent"]:
						ink_theme.set_color("font_color", type_name, ink)
						ink_theme.set_stylebox("normal", type_name, StyleBoxEmpty.new())
					narration.theme = ink_theme
					if not narration.has_node("BubbleTail"):
						var tail := StyleMarks.make(StyleMarks.Kind.TAIL, Color.TRANSPARENT, Vector2.ZERO, veil.bg_color)
						tail.name = "BubbleTail"
						tail.set_anchors_preset(Control.PRESET_FULL_RECT)
						narration.add_child(tail)
			UiStyles.WOODBLOCK:
				# The name is a bordered cartouche with a red offset shadow; the narration a ruled print.
				veil.border_color = UiStyle.colour("ink", Color(0.11, 0.1, 0.09))
				veil.set_border_width_all(2)
				if node == heading:
					veil.shadow_color = UiStyle.colour("vermilion", Color(0.76, 0.23, 0.13))
					veil.shadow_offset = Vector2(8, 8)
					veil.shadow_size = 1
				else:
					veil.border_width_bottom = 5
					veil.border_color = UiStyle.colour("vermilion", Color(0.76, 0.23, 0.13))
		node.add_theme_stylebox_override("panel", veil)


func _show_week_over_if_due() -> void:
	if RunLevel.is_in_level(GameState) or not RunCalendar.work_week_is_full(GameState):
		return
	if RunTrips.is_abroad(GameState):   # the only way on from a trip is the flight home
		_trips.ask_home()
		return
	# Cameron (2026-12-03): the pop-up opens straight on the End of Week Payments; the title, the "work week is over" line and the
	# "if you pay dues and go home" heading are gone (the tag says "Week's end" and the two buttons are the choice).
	# The bill first, then (Cameron, 2026-12-20) a block of its own for what is still open, then the two choices at the foot.
	var rows: Array[Control] = []
	rows.append_array(_week_cost_rows())
	var open_items := _week_decision_lines()
	if not open_items.is_empty():
		rows.append(DecisionBlock.make(OfficeFrameStyles.look(), Text.say("weekend.decisions_heading"), open_items,
			PopupCardStyles.ALARM if int(RunWeekEnd.week_end_preview(GameState)["short"]) > 0 else PopupCardStyles.ACCENT))
	var weekend := Button.new()
	weekend.name = "WorkWeekendButton"
	weekend.custom_minimum_size = Vector2(0, 110)
	weekend.text = Text.say("office.weekend_work")
	weekend.pressed.connect(_on_work_weekend)
	var home := Button.new()
	home.name = "GoHomeButton"
	home.custom_minimum_size = Vector2(0, 110)
	home.text = Text.say("office.go_home")
	home.pressed.connect(_go_home)
	# The pop-up card (P14, 2026-11-20): the payments scroll, the two ways on stay at the foot; going home is the filled one. A plane
	# ticket in hand adds the way to the station, where the flights leave (2026-12-24).
	var foot: Array[Control] = [weekend]
	foot.append_array(_trips.week_buttons(_on_weekend_flight))
	foot.append(home)
	_week_over_panel.open_card({"tag": Text.say("popup.tag_week_end"), "body": rows,
		"buttons": foot, "primary": foot.size() - 1})


## What "Pay Party Dues and Go Home" will cost and pay, before the player chooses (Information
## Standard 1; panel P4, 2026-11-17). Every number comes from RunWeekEnd.week_end_preview(),
## which uses the functions that settle the week, so the preview is the charge.
func _week_cost_rows() -> Array[Control]:
	var out: Array[Control] = []
	var preview := RunWeekEnd.week_end_preview(GameState)
	var dues: Dictionary = preview["dues"]
	var staff: Dictionary = preview["staff"]
	var funds: Dictionary = preview["funds"]
	# The money lines are the End of Week Payments breakdown (WeekPaymentsView); what follows
	# explains the dues' parts and what unpaid dues cost.
	out.append_array(WeekPaymentsView.rows(preview))
	if int(dues["week_dues"]) > 0:
		out.append(UiKit.line(Text.say("office.week_cost_dues_parts", {"base": Phrase.with_separators(int(dues["base"])),
			"share": Phrase.with_separators(int(dues["share"])), "earned": Phrase.with_separators(int(dues["earned"]))}), "SmallLabel"))
	if int(dues["limit"]) > 0:
		out.append(UiKit.line(Text.say("office.week_cost_limit", {"yen": Phrase.with_separators(int(dues["limit"]))}), "SmallLabel"))
	return out


## What is still open at the week's end, for the decision block: the party whip's directive and what missing the dues or a wage costs. Empty
## when nothing is. Numbers come from the same preview the bill uses.
func _week_decision_lines() -> Array[Control]:
	var out: Array[Control] = []
	var preview := RunWeekEnd.week_end_preview(GameState)
	var staff: Dictionary = preview["staff"]
	if RunDirective.weekly_directive_active(GameState):
		var directive := RunDirective.weekly_directive_view(GameState)
		out.append(UiKit.line(Text.say("directive.progress_on_track" if bool(directive["on_track"]) else "directive.progress",
			{"booster": str(directive["booster"]), "moved": "%+d" % int(directive["moved"]), "target": "%+d" % int(directive["target"])})))
	if int(preview["short"]) > 0:
		var penalties: Dictionary = preview["penalties"]
		var hq := str(DataDB.get_booster(str(DataDB.get_rule("party_dues_hq_organization", ""))).get("name_en", ""))
		var selection := str(DataDB.get_booster(str(DataDB.get_rule("party_dues_selection_organization", ""))).get("name_en", ""))
		out.append(UiKit.line(Text.say("office.week_cost_short", {"yen": Phrase.with_separators(int(preview["short"]))})))
		out.append(UiKit.line(Text.say("office.week_cost_penalty", {"support": int(penalties["party_support"]), "hq": hq,
			"hq_n": int(penalties["hq"]), "selection": selection, "selection_n": int(penalties["selection"])}), "SmallLabel"))
		var withdrawn: Array = preview["withdrawn"]
		if not withdrawn.is_empty():
			out.append(UiKit.line(Text.say("office.week_cost_backings", {"names": ", ".join(PackedStringArray(withdrawn))}), "SmallLabel"))
	if int(staff["wages_missed"]) > 0:
		out.append(UiKit.line(Text.say("staff.week_warning", {"yen": int(staff["wages"])}), "SmallLabel"))
	return out


## The breakdown behind the Office's End of Week Payments box.
func _show_week_payments() -> void:
	Haptics.confirm()
	var rows := WeekPaymentsView.rows(RunWeekEnd.week_end_preview(GameState), false)
	_payments_panel.open_card({"title": Text.say("office.week_payments_title"), "body": rows}, "", Text.say("item.close"))


func _on_work_weekend() -> void:
	_week_over_panel.close()
	GameState.end_work_week()
	SaveManager.autosave()
	_build()


## The weekend starts at the station, for a flight. Anything that comes up by itself first is answered first.
func _on_weekend_flight() -> void:
	_on_work_weekend()
	for child in get_children():
		if child is Overlay and (child as Overlay).visible and not _venues.is_standing_page(child):
			return
	_venues.open_flights()


## The next campaign card that is owed, if any: the Candidate Selection Committee's decision on the day Campaign Open comes, the end of the run
## on an Election Day the player was not selected for or does not stand in, and a poll when one is due. True when a card went up.
func _show_campaign_card_if_due() -> bool:
	if RunLevel.is_in_level(GameState) or _campaign_card_panel == null:
		return false
	var cycle := RunCampaign.selection_due(GameState)
	if not cycle.is_empty():
		var result := RunCampaign.take_selection(GameState, cycle)
		SaveManager.autosave()
		CampaignLook.begin()
		_campaign_card_panel.open_card(CampaignCards.selection_config(result), Text.say("event.continue"))
		CampaignLook.end()
		return true
	var due := RunCampaign.election_due(GameState)
	if not due.is_empty():
		if str(due["kind"]) == "candidate":
			var record := RunCampaign.settle_election(GameState, due)   # The Count: the six areas report, then the result (2026-12-26)
			SaveManager.autosave()
			CampaignLook.begin()
			var night := StreetViews.count_config(CampaignViews.look(), record)
			_campaign_card_panel.open_card(night, Text.say("event.continue"))
			CampaignLook.end()
			StreetViews.reveal(night, self)
			return true
		else:
			_campaign_end_panel.open_card(CampaignCards.end_config(str(due["kind"])), Text.say("resign.to_title"))
			return true
	if RunCampaign.poll_due(GameState):
		var poll := RunCampaign.take_poll(GameState)
		SaveManager.autosave()
		CampaignLook.begin()
		_campaign_card_panel.open_card(CampaignCards.poll_config(poll), Text.say("event.continue"))
		CampaignLook.end()
		return true
	return false


## The party whip's Directive for the week, in two steps. First the whip's picture and what the whip says (the cue card); then the information
## card: what is asked, and what meeting or missing it pays, all before the player acts. True when a card went up. Each is read once and
## closes into a fresh build, which checks for the next thing owed.
func _show_directive_if_unseen() -> bool:
	RunDirective.ensure_weekly_directive(GameState)
	# Real-click tests switch the card off with COP_NO_DIRECTIVE_CARD (some of them turn chance events on, and the card would stand in
	# front of the scene they are about); directive_card_test turns it on.
	if RunLevel.is_in_level(GameState) or _directive_panel == null or not RunDirective.weekly_directive_unseen(GameState) or OS.has_environment("COP_NO_DIRECTIVE_CARD"):
		return false
	var view := RunDirective.weekly_directive_view(GameState)
	if RunDirective.weekly_directive_cue_unseen(GameState):
		var picture := PlaceholderArt.new()
		picture.name = "WhipPicture"
		picture.kind = PlaceholderArt.Kind.CHARACTER
		picture.art_id = str(view["whip_id"])
		picture.expression = "neutral"
		picture.show_label = false
		picture.custom_minimum_size = Vector2(0, 560)
		picture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cue_body: Array[Control] = [
			picture,
			UiKit.line(str(view["whip_title"]), "SmallLabel"),
			UiKit.line(str(view["cue"])),
		]
		_directive_panel.open_card({"tag": Text.say("directive.cue_tag"), "tag_kind": PopupCardStyles.ACCENT, "title": str(view["whip"]),
			"body": cue_body}, Text.say("event.continue"))
		return true
	var target := int(view["target"])
	var body: Array[Control] = [
		UiKit.line(Text.say("directive.target_up" if target > 0 else "directive.target_down", {"booster": str(view["booster"]), "count": absi(target)})),
		UiKit.line(Text.say("directive.if_met", {"effects": RunDirective.weekly_directive_effects_text(GameState, view["reward"])}), "SmallLabel"),
		UiKit.line(Text.say("directive.if_missed", {"effects": RunDirective.weekly_directive_effects_text(GameState, view["penalty"])}), "SmallLabel"),
	]
	_directive_panel.open_card({"tag": Text.say("directive.tag"), "tag_kind": PopupCardStyles.ACCENT, "title": Text.say("directive.title"),
		"body": body}, Text.say("directive.understood"))
	return true


## A Directive card is read: the cue card leads to the information card, and that one is the end of it. The Office builds again to
## show the next card or to check for the next thing owed.
func _on_directive_read() -> void:
	if RunDirective.weekly_directive_cue_unseen(GameState):
		RunDirective.mark_weekly_directive_cue_seen(GameState)
	else:
		RunDirective.mark_weekly_directive_seen(GameState)
	SaveManager.autosave()
	_build.call_deferred()


## The first waiting Blunder! (P21 phase B), as a card: what it costs, and a button to have a Media Spokesperson handle it (with its price in PC and why not,
## when it cannot be asked), or to take it. True when a card went up.
func _show_blunder_if_any() -> bool:
	if RunLevel.is_in_level(GameState) or _blunder_panel == null or GameState.blunder_cards.is_empty():
		return false
	var loss := RunAwareness.loss_preview(GameState)
	var body: Array[Control] = [UiKit.line(Text.say("blunder.body", {"amount": maxi(int(loss["district"]), int(loss["national"]))}))]
	if int(loss["district"]) <= 0 and int(loss["national"]) <= 0:
		body.append(UiKit.line(Text.say("blunder.floor"), "SmallLabel"))
	var buttons: Array[Control] = []
	var spokesperson := RunAwareness.spokesperson(GameState)
	if spokesperson.is_empty():
		body.append(UiKit.line(Text.say("blunder.no_spokesperson"), "SmallLabel"))
	else:
		var why := RunAwareness.cancel_refusal(GameState)
		var cancel := UiKit.action_button(Text.say("blunder.cancel", {"spokesperson": str(spokesperson["name"]), "price": int(spokesperson["price"])}), why,
			_on_blunder_choice.bind(true), 100.0)
		cancel.name = "BlunderCancel"
		buttons.append(cancel)
	var take := UiKit.action_button(Text.say("blunder.take_it"), "", _on_blunder_choice.bind(false), 100.0)
	take.name = "BlunderTake"
	buttons.append(take)
	_blunder_panel.open_card({"tag": Text.say("blunder.title").to_upper(), "tag_kind": PopupCardStyles.ALARM, "title": Text.say("blunder.title"), "body": body,
		"buttons": buttons, "primary": buttons.size() - 1})
	return true


## The player's answer: settle it, then show what happened on the same card.
func _on_blunder_choice(cancel: bool) -> void:
	var done := RunAwareness.resolve_blunder(GameState, cancel)
	SaveManager.autosave()
	_refresh_resources()
	if not bool(done["ok"]):
		_build.call_deferred()
		return
	var body: Array[Control] = []
	if bool(done["cancelled"]):
		body.append(UiKit.line(Text.say("blunder.cancelled", {"spokesperson": str(done["spokesperson"])})))
	else:
		body.append(UiKit.line(Text.say("blunder.taken", {"district": int(done["lost_district"]), "national": int(done["lost_national"])})))
	_blunder_panel.open_card({"tag": Text.say("blunder.title").to_upper(), "title": Text.say("blunder.title"), "body": body}, Text.say("event.continue"))


## The result is read: the Office builds again and shows the next waiting Blunder!, if any.
func _on_blunder_card_done() -> void:
	_build.call_deferred()


## The first waiting Rumor! or Scandal! (P21 phase D) as a card: who says it, in which paper, what it costs if it stands, and every way to answer, each
## with its price (a grey button says why it cannot be pressed). True when a card went up.
func _show_accusation_if_any() -> bool:
	# Real-click tests switch the card off with COP_NO_ACCUSATION_CARD (a low Reputation queues one at every week's end); only accusation_card_test turns it on.
	if RunLevel.is_in_level(GameState) or _accusation_panel == null or OS.has_environment("COP_NO_ACCUSATION_CARD") or RunAccusations.accusation_next(GameState).is_empty():
		return false
	var view := RunAccusations.accusation_view(GameState)
	var is_rumor := str(view["kind"]) == Accusations.RUMOR
	var body: Array[Control] = []
	# The accuser's face tops the card (2026-12-13): the person is the hero of the scene, the words sit below.
	if not str(view.get("accuser_id", "")).is_empty():
		var face := TextureRect.new()
		face.name = "AccuserFace"
		face.texture = ArtLoader.character(str(view["accuser_id"]))
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(320, 480)
		face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		body.append(face)
	if bool(view["grew"]):
		body.append(UiKit.line(Text.say("rumor.grew"), "SmallLabel"))
	if str(view["target"]) == Accusations.TARGET_COLLEAGUE:
		body.append(UiKit.line(Text.say("colleague.accused", {"colleague": str(view["colleague"])}), "SmallLabel"))
	body.append(UiKit.line(Text.say("accusation.lodged", {"outlet": str(view["outlet"])}), "SmallLabel"))
	body.append(UiKit.line(str(view["text"])))
	# How the claim spread (the Claims tab's Story column, 2026-12-29).
	if not str(view.get("story", "")).is_empty():
		var story := UiKit.line(str(view["story"]))
		story.name = "AccusationStory"
		body.append(story)
	if str(view["target"]) == Accusations.TARGET_PLAYER and not bool(view["reopened"]):
		var penalty: Dictionary = view["penalty"]
		var slots := {"constituency": int(penalty["constituency"]), "reputation": int(penalty["reputation"]), "standing": int(penalty["standing"]),
			"organization": str(view["organization"])}
		body.append(UiKit.line(Text.say("accusation.if_stands_rumor" if is_rumor else "accusation.if_stands_scandal", slots), "SmallLabel"))
		if bool(view.get("staff_hired", false)) and int(penalty.get("staff_loyalty", 0)) > 0:
			body.append(UiKit.line(Text.say("accusation.if_stands_staff", {"staff": int(penalty["staff_loyalty"])}), "SmallLabel"))
	if is_rumor and int(view["days_left"]) >= 0 and str(view["target"]) == Accusations.TARGET_PLAYER:
		body.append(UiKit.line(Text.say("rumor.open", {"days": int(view["days_left"])}), "SmallLabel"))
	var buttons: Array[Control] = []
	for option: Dictionary in view["options"]:
		var button := UiKit.action_button(_accusation_option_text(option), str(option.get("refusal", "")), _on_accusation_choice.bind(str(option["id"])), 190.0 if not str(option.get("refusal", "")).is_empty() else 100.0)
		# Several answers sit together on this card, so a grey one keeps its own name and price and gives the reason beneath it (the shop's one-button rows say only the reason).
		if not str(option.get("refusal", "")).is_empty():
			button.text = "%s\n%s" % [_accusation_option_text(option), str(option["refusal"])]
		button.name = "Accusation_" + str(option["id"])
		buttons.append(button)
	_accusation_panel.open_card({"tag": str(view["tag"]).to_upper(), "tag_kind": PopupCardStyles.ALARM, "title": str(view["tag"]), "body": body, "buttons": buttons})
	return true


## What an answer's button says, with its price.
func _accusation_option_text(option: Dictionary) -> String:
	match str(option["id"]):
		"credibility": return Text.say("accusation.answer_credibility", {"cost": int(option["cost"])})
		"pc": return Text.say("accusation.answer_pc", {"spokesperson": str(option["spokesperson"]), "price": int(option["price"])})
		"half_credibility": return Text.say("accusation.half_credibility", {"cost": int(option["cost"])})
		"half_pc": return Text.say("accusation.half_pc", {"spokesperson": str(option["spokesperson"]), "price": int(option["price"])})
		"favor": return Text.say("accusation.favor", {"colleague": str(option["colleague"])})
		"lend": return Text.say("accusation.lend", {"cost": int(option["cost"])})
		"stay_out": return Text.say("accusation.stay_out")
	return Text.say("accusation.let_stand")


## The player's answer: settle it, then show what came of it on the same card.
func _on_accusation_choice(option: String) -> void:
	var done := RunAccusations.resolve_accusation(GameState, option)
	SaveManager.autosave()
	_refresh_resources()
	if not bool(done["ok"]):
		_show_accusation_if_any()
		return
	var body: Array[Control] = [UiKit.line(str(done["text"]))]
	for line: String in done["lines"]:
		body.append(UiKit.line(line, "SmallLabel"))
	var tag := Text.say("rumor.title") if str(done["kind"]) == Accusations.RUMOR else Text.say("scandal.title")
	_accusation_panel.open_card({"tag": tag.to_upper(), "title": tag, "body": body}, Text.say("event.continue"))


## The result is read: the Office builds again and shows the next waiting accusation, if any.
func _on_accusation_card_done() -> void:
	_build.call_deferred()


## An open Rumor! is put back on a card from the Events screen, to be answered before it grows.
func _on_open_rumor() -> void:
	if RunAccusations.reopen_rumor(GameState):
		_events_panel.close()
		_show_accusation_if_any()


## A selection or poll card is read: the Office builds again and checks for the next thing owed.
func _on_campaign_card_done() -> void:
	_build.call_deferred()


## The end of the run is confirmed: the run and its save are gone (the same close as Resign) and the title screen comes up.
func _on_campaign_end_confirmed() -> void:
	GameState.end_run()
	SceneChange.to(get_tree(), ResignScreen.TITLE_SCENE)


## True from the moment a week ends until its report is closed: a phase banner waits for the report instead of covering it.
var _week_report_open := false


## The week's report is closed: the phase banner the new date brings (P20) comes next.
func _on_new_week_closed() -> void:
	_week_report_open = false
	if _show_directive_if_unseen():
		return
	if not _show_campaign_card_if_due() and _venues != null:
		_venues.show_campaign_banner_if_due()


## Ends the week: a cue popup on this same screen says a new week begins.
func _go_home() -> void:
	Haptics.confirm()
	_week_over_panel.close()
	_week_confirm_panel.close()
	_open_new_week(GameState.go_home())


## A flight: the card covers the Office, and the player is there when it fades.
func _play_flight(words: String, on_midpoint: Callable) -> void:
	move_child(_travel_card, get_child_count() - 1)
	_travel_card.play(words, on_midpoint)


## The plane has landed, there or at home: every page it may have been booked from closes, and the new week's report opens on the place.
func _on_landed(result: Dictionary) -> void:
	_venues.close_all()
	_reputation_menu.close()
	if UiStyle.look_changed() or CityLook.active():   # the look worn at home may be this very city's: its map still has to open
		# A city's look goes on when the plane lands there and comes off when it lands at home (2026-12-25): like a style from the
		# Marketplace it is read as a screen builds, so the Office is built again and the report opens on it.
		SaveManager.autosave()
		_landed = result
		Layout.apply_ui_style()
		get_tree().reload_current_scene.call_deferred()
		return
	_apply_office_look()
	_open_new_week(result)


## The week's result a landing hands to the Office built again in the new look.
static var _landed: Dictionary = {}


## The hours passed up to a scene that was waiting in the city: the Office is drawn again, and the scene opens.
func _on_waited() -> void:
	SaveManager.autosave()
	_build()


## The new week's report, over the Office drawn again.
func _open_new_week(result: Dictionary) -> void:
	SaveManager.autosave()
	_week_report_open = true
	_build()
	_show_new_week(result)


func _show_new_week(result: Dictionary) -> void:
	# On the shared frame (Cameron, 2026-12-20): attention first, then the directive, what changed and the staff's day. The Go button
	# at the foot closes it the way the pop-up's own button did. The fade lines (Political Capital, Party support, the awareness
	# meters) are not shown (Cameron, 2026-12-03); result["decay"] still carries them.
	var go := Button.new()
	go.name = "NewWeekGo"
	go.text = Text.say("office.new_week_go")
	go.pressed.connect(_new_week_panel.close)
	_new_week_panel.open_frame(NewWeekReportView.frame(result, RunStaffDay.take_staff_report(GameState),
		RunStaffBills.take_week(GameState), go))


# ---------------------------------------------------------------------------
# Events (2026-10-23, Cameron): arranged from the Events list, or arriving on
# their own after a level or a week end. Flavor text, a few fixed choices,
# variable rewards (RunEvents.apply_event_choice).

func _show_events_list() -> void:
	_show_events("here")


var _events_tab := "here"


## Events on the shared frame (P13, 2026-11-20): chips for where you stand and the hours left, two tabs (Arrange here, Coming
## up), the hint, a red Decision! banner for a dated event coming up (never a buy row), and one card for every event that can
## be arranged at this office, with its location badge and, when it cannot be arranged now, the reason in red and a greyed
## button. Only what can be arranged at the office the player stands at is listed (the two-offices filtering, unchanged).
func _show_events(tab: String) -> void:
	_events_tab = tab if tab == "coming" else "here"
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	var coming := EventsModel.coming()
	if _events_tab == "coming":
		if coming.is_empty():
			rows.append(_ground_line(Text.say("event.coming_none"), look))
		for event: Dictionary in coming:
			rows.append(EventsView.decision_banner(look, event))
	else:
		rows.append(_ground_line(Text.say("event.list_hint"), look))
		# The whip's weekly Directive, with how far the standing has moved so far (Cameron, 2026-11-30).
		var directive := RunDirective.weekly_directive_view(GameState)
		if not directive.is_empty():
			rows.append(EventsView.directive_card(look, directive))
		if not coming.is_empty():
			rows.append(EventsView.decision_banner(look, coming[0]))
		# Optional Decision! scenes open now: opened from here, at their own office (phase 4).
		for entry: Dictionary in EventsModel.optional_rows():
			rows.append(EventsView.optional_card(look, entry, _on_open_optional))
		var open_rumor := RunAccusations.open_rumor_status(GameState)
		if not open_rumor.is_empty():
			rows.append(EventsView.rumor_card(look, open_rumor, _on_open_rumor))
		var arrangeable := EventsModel.rows()
		if arrangeable.is_empty():
			rows.append(_ground_line(Text.say("event.none"), look))
		for event: Dictionary in arrangeable:
			rows.append(EventsView.event_card(look, event, _on_arrange_event))
	if _sync_frame(_events_panel, Text.say("event.list_title"), _events_tab, EventsModel.chips(), rows, null):
		return
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("event.list_title"),
		"subtitle": Text.say("office.subtitle_jp_events"),
		"chips": EventsModel.chips(),
		"tabs": [{"id": "here", "text": Text.say("event.tab_here")}, {"id": "coming", "text": Text.say("event.tab_coming")}],
		"active_tab": _events_tab,
		"rows": rows,
	})
	frame.tab_chosen.connect(_show_events)
	_events_panel.open_frame(frame)


## An Optional Decision! scene is opened from the Events screen: nothing is charged to open it, and it shows like any scene.
func _on_open_optional(event_id: String) -> void:
	if not RunScenes.optional_scene_refusal(GameState, event_id).is_empty():
		_show_events_list()
		return
	_events_panel.close()
	_present_event(event_id, false)


## Optional scenes whose window closed unopened apply their penalty and are told here, once, as one card (phase 4). True when shown.
func _show_lapses_if_any() -> bool:
	if RunLevel.is_in_level(GameState) or OS.has_environment("COP_NO_RANDOM_EVENTS"):
		return false
	var told := RunScenes.apply_scene_lapses(GameState)
	if told.is_empty():
		return false
	var rows: Array[Control] = []
	for entry: Dictionary in told:
		rows.append(UiKit.heading(str(RunScenes.get_event(GameState, str(entry["event_id"])).get("title", ""))))
		rows.append(UiKit.line(Text.say("decision.lapsed_note"), "SmallLabel"))
		if not str(entry["result_text"]).is_empty():
			rows.append(UiKit.line(str(entry["result_text"])))
		for line: String in entry["lines"]:
			rows.append(UiKit.line(line, "SmallLabel"))
	var done := Button.new()
	done.name = "LapseContinueButton"
	done.custom_minimum_size = Vector2(0, 100)
	done.text = Text.say("event.continue")
	done.pressed.connect(_on_event_done)
	var foot: Array[Control] = [done]
	_event_panel.open_card({"tag": Text.say("popup.tag_decision"), "tag_kind": PopupCardStyles.ALARM,
		"title": Text.say("decision.lapsed_title"), "body": rows, "buttons": foot, "primary": 0})
	return true


func _on_arrange_event(event_id: String) -> void:
	if not RunEvents.start_event(GameState, event_id):
		_show_events_list()
		return
	_events_panel.close()
	SaveManager.autosave()
	_build()
	_present_event(event_id, false)


## The evening is over: refresh what it changed.
func _on_hosted_closed() -> void:
	_refresh_resources()
	SaveManager.autosave()
	_build()


## The picture behind a gathering you hosted, with what came of it (2026-10-23):
## DINING or TOUR, or the purchased alternative (CP03, CP04).
func _show_gathering(result: Dictionary) -> void:
	var rows: Array[Control] = [_picture_row(str(result.get("image", "")))]
	rows.append(UiKit.line(str(result.get("message", ""))))
	var done := Button.new()
	done.name = "GatheringContinueButton"
	done.custom_minimum_size = Vector2(0, 100)
	done.text = Text.say("event.continue")
	done.pressed.connect(_gathering_panel.close)
	var foot: Array[Control] = [done]
	_gathering_panel.open_card({"tag": Text.say("popup.tag_arranged_result"), "title": Text.say("event.gathering_title"),
		"body": rows, "buttons": foot, "primary": 0})


## A background picture as a row in a panel; a missing picture shows a
## placeholder labelled with its asset ID.
func _picture_row(art_id: String) -> Control:
	var art := PlaceholderArt.new()
	art.name = "Picture_" + art_id
	art.kind = PlaceholderArt.Kind.BACKGROUND
	art.art_id = art_id
	art.custom_minimum_size = Vector2(0, Levers.whole("event_picture_height"))
	return art


## A dated event whose day has come opens at once (2026-10-23), the first time
## the Office is open on or after its date. Real-click tests switch it off with
## the same switch as the random events. True when one was shown.
## A follow-up a choice scheduled (2026-10-31) arrives first, once its time has
## come. True when one was shown.
func _show_followup_if_due() -> bool:
	if RunLevel.is_in_level(GameState):
		return false
	var event_id := RunPromises.take_due_followup(GameState)
	if event_id.is_empty():
		return false
	_present_event(event_id, true)
	return true


## A level, stage or vote that an answered Decision! scene started (phase 3): its briefing opens, and Back leaves it waiting for
## the next time the Office opens. True when one was shown.
func _show_activation_if_pending() -> bool:
	if RunLevel.is_in_level(GameState) or OS.has_environment("COP_NO_RANDOM_EVENTS"):
		return false
	var next := RunScenes.next_activation(GameState)
	if next.is_empty():
		return false
	_chosen_level = next["level"] as Dictionary
	_show_briefing()
	return true


func _show_dated_event_if_due() -> bool:
	# A MOVED FOR YOU card is already waiting to open its event: a second build of the Office (the whip's card closing,
	# say) must not open it again underneath (tester report, 2026-12-02).
	if _moved_panel != null and _moved_panel.visible:
		return true
	if RunLevel.is_in_level(GameState) or OS.has_environment("COP_NO_RANDOM_EVENTS"):
		return false
	var event_id := RunScenes.due_dated_event(GameState)
	if event_id.is_empty():
		return false
	# A Dated event that belongs to one office opens the week there (two offices, 2026-11-20).
	if RunOffices.arrive_for_event(GameState, RunScenes.get_event(GameState, event_id)):
		_apply_office_look()
		_report.text = "%s\n%s" % [Text.say("travel.forced_move", {"place": TravelText.place_name(GameState.office_location)}), _report_text()]
		_refresh_resources()
		_refresh_calendar()
		# A card first (P14b, 2026-11-21): MOVED FOR YOU, who says so, what is not open here and that the trip was free.
		_show_moved_card(event_id)
		return true
	_present_event(event_id, false)
	return true


## A random event may arrive now (never while a choice about the week is pending).
func _show_random_event_if_due() -> void:
	if RunLevel.is_in_level(GameState) or RunCalendar.work_week_is_full(GameState):
		return
	var event_id := RunEvents.roll_random_event(GameState)
	if not event_id.is_empty():
		_present_event(event_id, true)


## The card that comes before a Dated event which has just taken the player to its office (P14b, 2026-11-21): MOVED FOR YOU in
## the alarm colour, a line from the primary staff member (one line per role to start, Cameron), why they are here, what is not
## open at this office (read from the data's Location tags, so it is true of whichever office this is), and that the trip cost
## no hours. Continue opens the event.
func _show_moved_card(event_id: String) -> void:
	var look := OfficeFrameStyles.look()
	var place := TravelText.place_name(GameState.office_location)
	var rows: Array[Control] = []
	var speaker := _moved_speaker()
	if not speaker.is_empty():
		var tile := PanelContainer.new()
		tile.name = "MovedSpeech"
		tile.add_theme_stylebox_override("panel", LevelBriefingStyles.tile_box(look))
		var inside := VBoxContainer.new()
		tile.add_child(inside)
		var who := UiKit.line(Text.say("travel.moved_speaker", {"name": str(speaker["name"]), "role": str(speaker["role"])}), "SmallLabel")
		who.custom_minimum_size.x = 0.0
		inside.add_child(who)
		var said := UiKit.line(str(speaker["line"]))
		said.custom_minimum_size.x = 0.0
		inside.add_child(said)
		rows.append(tile)
	if GameState.last_evening_trip.is_empty():
		rows.append(UiKit.line(Text.say("travel.forced_move", {"place": place})))
	else:
		# A Mandatory Decision!: the staff arranged the trip after hours the evening before (P15, 2026-11-23).
		rows.append(UiKit.line(Text.say("travel.evening_arranged", {"place": place})))
	var closed := ClosedHere.kinds(GameState.office_location, DataDB.levels, DataDB.events, DataDB.visitors)
	if not closed.is_empty():
		rows.append(UiKit.line(Text.say("travel.closed_here"), "HeaderLabel"))
		for kind: String in closed:
			var other := TravelText.place_name(Offices.other(GameState.office_location))
			var key := "travel.closed_levels"
			if kind == ClosedHere.EVENTS:
				key = "travel.closed_events"
			elif kind == ClosedHere.VISITORS:
				key = "travel.closed_visitors"
			rows.append(UiKit.line(Text.say(key, {"place": other}), "SmallLabel"))
	if GameState.last_evening_trip.is_empty():
		rows.append(UiKit.line(Text.say("travel.forced_free"), "SmallLabel"))
	else:
		var spent := int(GameState.last_evening_trip.get("xp", 0))
		rows.append(UiKit.line(Text.say("travel.evening_cost", {"xp": spent}) if spent > 0 else Text.say("travel.evening_free"), "SmallLabel"))
	var go := Button.new()
	go.name = "MovedContinueButton"
	go.custom_minimum_size = Vector2(0, 110)
	go.text = Text.say("event.continue")
	go.pressed.connect(_on_moved_continue.bind(event_id))
	var foot: Array[Control] = [go]
	var meta := EventsModel.coming_meta(EventsModel.weekday_name(WeekCalendar.today_number(GameState.calendar,
		RunCalendar.calendar_config(GameState))), GameState.office_location, "0")
	_moved_panel.open_card({"tag": Text.say("popup.tag_moved"), "tag_kind": PopupCardStyles.ALARM, "meta": meta,
		"title": TravelText.here_line(), "body": rows, "buttons": foot, "primary": 0})


## The warning before a level that would outlast an Optional Decision!'s window: what would be missed and when, and the choice to
## start anyway or go back to the list.
func _show_clash_card(clash: Dictionary) -> void:
	var rows: Array[Control] = [UiKit.line(Text.say("decision.clash_body", {"title": str(clash["title"]), "closes": str(clash["closes"])}))]
	var go := Button.new()
	go.name = "ClashStartAnywayButton"
	go.custom_minimum_size = Vector2(0, 110)
	go.text = Text.say("decision.clash_start")
	go.pressed.connect(_on_clash_start_anyway)
	var back := Button.new()
	back.name = "ClashBackButton"
	back.custom_minimum_size = Vector2(0, 110)
	back.text = Text.say("decision.clash_back")
	back.pressed.connect(_on_clash_back)
	var foot: Array[Control] = [go, back]
	_clash_panel.open_card({"tag": Text.say("popup.tag_decision"), "tag_kind": PopupCardStyles.ALARM,
		"title": Text.say("decision.clash_title"), "body": rows, "buttons": foot, "primary": 1})


func _on_clash_start_anyway() -> void:
	_clash_panel.close()
	_clash_accepted = true
	_on_start()


func _on_clash_back() -> void:
	_clash_panel.close()
	_clash_accepted = false
	_show_levels()


func _on_moved_continue(event_id: String) -> void:
	_moved_panel.close()
	# An event the player has already answered is not shown again: a MOVED FOR YOU card left open underneath another
	# showing of the same event used to bring it back after the answer (tester report, 2026-12-02).
	if RunScenes.event_is_answered(GameState, event_id):
		return
	_present_event(event_id, false)


## The first primary staff member and the line their role gives; {} when no one is hired.
func _moved_speaker() -> Dictionary:
	for member: Dictionary in RunStaffPay.staff_members(GameState):
		if not bool(member.get("primary", false)):
			continue
		var role := str(member.get("role", ""))
		var text := DataDB.staff_role_moved_line(role)
		if text.is_empty():
			continue
		var staff := DataDB.get_staff(str(member.get("staff_id", "")))
		return {"name": str(staff.get("name", "")), "role": role, "line": text}
	return {}


## The kind tag of an event's pop-up card: DECISION! for the calendar's own events, SOMETHING COMES UP for the rest.
func _event_tag(event: Dictionary) -> String:
	if RunBrokenPromises.is_scene(event):
		return Text.say("popup.tag_broken")
	if _is_campaign_moment(event):
		return Text.say("campaign.card_label")
	return Text.say("popup.tag_decision" if _is_decision(event) else "popup.tag_scenario")


## A CAMPAIGN MOMENT!: a Decision! scene whose Card is Campaign (P20 phase C).
func _is_campaign_moment(event: Dictionary) -> bool:
	return CampaignMoments.is_campaign_card(RunScenes.decision_scene_of(GameState, str(event.get("event_id", ""))))


## Red for a calendar event (the spec's alarm colour), the accent for the rest.
func _event_tag_kind(event: Dictionary) -> String:
	if RunBrokenPromises.is_scene(event):
		return PopupCardStyles.ALARM
	if _is_campaign_moment(event):
		return PopupCardStyles.GOOD
	return PopupCardStyles.ALARM if _is_decision(event) else PopupCardStyles.ACCENT


## A DECISION! event: a Dated one, or any Decision! scene (a follow-up is a scene whose event is not Dated).
func _is_decision(event: Dictionary) -> bool:
	return str(event.get("trigger", "")) == "Dated" or not RunScenes.decision_scene_of(GameState, str(event.get("event_id", ""))).is_empty()


## The event screen: its title, flavor text and one button per choice, on the pop-up card (P14, 2026-11-20): the choices are
## the card's foot, so they stay in view while the story scrolls.
func _present_event(event_id: String, arrived: bool, keep_picture: bool = false) -> void:
	var event := RunScenes.get_event(GameState, event_id)
	if event.is_empty():
		return
	var rows: Array[Control] = []
	var choices: Array[Control] = []
	var scene := RunScenes.decision_scene_of(GameState, event_id)
	var picture := _pick_event_picture(event_id, event, scene, keep_picture)
	_event_pictures[event_id] = picture
	var is_dated_or_scene := str(event.get("trigger", "")) == "Dated" or not scene.is_empty()
	var speakers := RunScenes.event_speakers(GameState, event_id) if is_dated_or_scene or RunBrokenPromises.is_scene(event) else []
	var stage_set := _add_event_picture(rows, picture, speakers)
	_add_event_heading(rows, event, speakers, stage_set, is_dated_or_scene)
	rows.append(UiKit.line(RunCampaign.fill_scene_text(GameState, event_id, str(event.get("flavor", "")))))
	_add_event_facts(rows, event_id, event, scene)
	for choice: Dictionary in EventEngine.choices_for(DataDB.event_choices, event_id):
		# A choice whose Needs do not hold (no free campaign staff, say) is not offered (P20).
		if not RunCampaign.choice_visible(GameState, choice):
			continue
		choices.append(_event_choice_button(event_id, event, choice, arrived))
	_add_event_note(rows, event, scene)
	_open_event_card(event, rows, choices)


## The picture an event shows: the one already on screen when it is kept, else one picked from its list.
func _pick_event_picture(event_id: String, event: Dictionary, scene: Dictionary, keep_picture: bool) -> String:
	# An Image cell may list several pictures; one is picked each time the event
	# comes up and kept for its result screen (and when Back returns to it from
	# a level's briefing).
	# A Decision! scene's own pictures come first; with none, the event's Image cell (the fallback chain in the scheme).
	var scene_pictures := DecisionScenes.pictures(scene)
	var picture_cell: Variant = "; ".join(scene_pictures) if not scene_pictures.is_empty() else event.get("image")
	# With neither, a scene wears one of its office's shared pictures (DEC_PLACE_CAPITOL_1, _2 ...) when any is drawn.
	if not scene.is_empty() and EventPicture.options(picture_cell).is_empty():
		# A scene in a city abroad wears that city's office (OFFICE_TOKYO), so one picture serves both.
		var office := DecisionScenes.office(scene)
		var place_picture := RunTrips.office_picture(office) if Offices.is_abroad(office) else "; ".join(ArtLoader.shared_office_pictures(office))
		if CityLook.abroad() and ArtLoader.background_path(place_picture).is_empty():
			place_picture = CityLook.art("window")   # the city through a window, until its office is drawn
		if place_picture.contains(";") or not ArtLoader.background_path(place_picture).is_empty():
			picture_cell = place_picture
	return str(_event_pictures.get(event_id, "")) if keep_picture else EventPicture.pick(picture_cell,
		"%s %s" % [event.get("title", ""), event.get("flavor", "")], DataDB.art.get("image_terms", {}))


## Puts the picture in the rows. With speakers it becomes the stage they stand on, which is returned; else null.
func _add_event_picture(rows: Array[Control], picture: String, speakers: Array) -> Control:
	# The speakers stand ON the picture, as they do on every other screen (Cameron, 2026-12-13); with no picture they stand alone.
	var stage_set: Control = null
	if not picture.is_empty():
		var backdrop := _picture_row(picture)
		if speakers.is_empty():
			rows.append(backdrop)
		else:
			stage_set = Control.new()
			stage_set.name = "SpeakerStage"
			stage_set.custom_minimum_size = backdrop.custom_minimum_size
			backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
			stage_set.add_child(backdrop)
			rows.append(stage_set)
	return stage_set


## The small line over the story: the date, a follow-up, a train or an arrival; and a scene's speakers.
func _add_event_heading(rows: Array[Control], event: Dictionary, speakers: Array, stage_set: Control,
		is_dated_or_scene: bool) -> void:
	if RunBrokenPromises.is_scene(event):
		_add_event_speakers(rows, speakers, stage_set)
	elif is_dated_or_scene:
		if str(event.get("trigger", "")) == "Dated":
			rows.append(UiKit.line(Text.say("event.heading_dated", {"date": _event_date_label(str(event.get("on_date", "")))}), "SmallLabel"))
		if not speakers.is_empty():
			_add_event_speakers(rows, speakers, stage_set)
	elif str(event.get("trigger", "")) == "Followup":
		rows.append(UiKit.line(Text.say("event.heading_followup"), "SmallLabel"))
	elif str(event.get("trigger", "")) == "Train":
		rows.append(UiKit.line(Text.say("event.heading_train"), "SmallLabel"))


## The speakers' figures, on the picture when there is one, and a line naming each.
func _add_event_speakers(rows: Array[Control], speakers: Array, stage_set: Control) -> void:
	# One speaker stands tall; two stand side by side (the Second Speaker column).
	var faces := HBoxContainer.new()
	faces.name = "Speakers"
	faces.add_theme_constant_override("separation", 12)
	for speaker: Dictionary in speakers:
		var face := PlaceholderArt.new()
		face.name = "Speaker_" + str(speaker.get("id", ""))
		face.kind = PlaceholderArt.Kind.CHARACTER
		face.art_id = str(speaker.get("id", ""))
		face.expression = str(speaker.get("face", "neutral"))
		face.custom_minimum_size = Vector2(0, Levers.whole("decision_speaker_height_one_speaker") if speakers.size() == 1 else Levers.whole("decision_speaker_height_two_speakers"))
		face.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		faces.add_child(face)
	if stage_set != null:
		faces.set_anchors_preset(Control.PRESET_FULL_RECT)
		stage_set.add_child(faces)
		stage_set.custom_minimum_size.y = maxf(stage_set.custom_minimum_size.y, faces.get_combined_minimum_size().y)
	else:
		rows.append(faces)
	for speaker: Dictionary in speakers:
		rows.append(UiKit.line(Text.say("event.speaker_line", {
			"name": str(speaker.get("name", "")), "title": str(speaker.get("title", ""))}), "SmallLabel"))


## The lines under the story: what the whip asks, and the organizations that lead the event. How long it takes is on the
## card's top line only (Cameron, 2026-12-24); a choice that costs hours of its own says so on its button.
func _add_event_facts(rows: Array[Control], event_id: String, event: Dictionary, scene: Dictionary) -> void:
	# A whip scene says what the whip asks, so a choice worded "with the party" is not a guess (P15, 2026-11-23).
	if DecisionScenes.is_whip(scene):
		var asked := RunScenes.whip_line(GameState, scene)
		if not asked.is_empty():
			rows.append(UiKit.line(Text.say("decision.whip_asks", {"name": str(RunScenes.event_speaker(GameState, event_id).get("name", "")),
				"vote": Text.say("whip.aye" if asked == WhipPick.YES else "whip.nay"),
				"bill": str(RunScenes.whip_bill_of(GameState, scene).get("bill_name", ""))}), "SmallLabel"))
	# The organizations that lead the event, with their icons (Lead Organizations column; at most two).
	for lead_id: String in ([str(GameState.promise_scene.get("org", ""))] if RunBrokenPromises.is_scene(event) else EventLeads.of(event)):
		var lead_name := str(DataDB.get_booster(lead_id).get("name_en", ""))
		if not lead_name.is_empty():
			# A story that names a local group says here whom it speaks for, so the standing that moves is no surprise (2026-12-29).
			var group := DataDB.event_group(event_id, lead_id)
			if not group.is_empty():
				lead_name = Text.say("event.lead_group", {"group": group, "organization": lead_name})
			var lead_row := _with_booster_icon(lead_id, UiKit.line(lead_name))
			lead_row.name = "EventLead_" + lead_id
			rows.append(lead_row)


## One choice as a button: what it costs, why it cannot be taken (if it cannot), and what a press does.
func _event_choice_button(event_id: String, event: Dictionary, choice: Dictionary, arrived: bool) -> Button:
	var price: Variant = choice.get("funds_cost")
	var label := RunCampaign.fill_scene_text(GameState, event_id, str(choice.get("choice_text", "")))
	var refusal := ""
	if price != null and int(price) > 0:
		label = Text.say("event.choice_cost", {"text": label, "cost": int(price)})
		if int(GameState.meta.get("Funds", 0)) < int(price):
			refusal = Text.say("event.refuse_funds")
	if refusal.is_empty() and StaffDelegation.blocked(str(choice.get("choice_text", "")),
			DataDB.rules.get("staff_delegation_phrases", []), GameState.staff_hired):
		refusal = Text.say("event.refuse_no_staff")
	var delegating := not GameState.event_delegate_role(choice).is_empty()
	if refusal.is_empty() and delegating:
		refusal = RunEvents.event_delegate_refusal(GameState, event, choice)
	if refusal.is_empty():
		refusal = RunEvents.event_choice_refusal(GameState, event, choice)
	# What the choice costs on the spot (hours, Funds, an item), 2026-10-31.
	var commitments := RunBrokenPromises.commitments(GameState, choice)
	label = RunInventory.commitment_label(GameState, label, commitments)
	if refusal.is_empty():
		refusal = RunInventory.commitment_refusal(GameState, commitments, RunEvents.own_hours(GameState, event, choice))
	var letter := str(choice.get("choice", ""))
	# A choice that starts a level opens that level's briefing first.
	var pressed := _on_event_level_choice.bind(event_id, letter, arrived) \
		if not GameState.event_choice_level(choice).is_empty() else _on_event_choice.bind(event_id, letter, "")
	# A choice that hands the job to staff asks who goes (Cameron, 2026-11-16).
	if delegating:
		pressed = _on_event_delegate.bind(event_id, letter)
		label = Text.say("event.delegate_label", {"text": label})
	var button := UiKit.action_button(label, refusal, pressed, 100.0, true)
	button.name = "EventChoice_" + letter
	button.set_meta(CityLook.LETTER_META, letter)
	return button


## The closing line of a Decision! card: Mandatory, Optional, or set by the calendar.
func _add_event_note(rows: Array[Control], event: Dictionary, scene: Dictionary) -> void:
	# A calendar event is not for sale: nothing on a Decision! card is priced or bought, and it says so.
	# A scene says whether it is Mandatory or Optional (the Decision Scenes tab's Kind); any other calendar event, that it is
	# set by the calendar.
	if not scene.is_empty():
		var scene_note := Text.say("event.scene_note_mandatory") if DecisionScenes.is_mandatory(scene) else Text.say("event.scene_note_optional")
		if Offices.is_abroad(DecisionScenes.office(scene)):
			scene_note = Text.say("event.scene_note_abroad", {"place": TravelText.place_name(DecisionScenes.office(scene))})   # it waits for a trip there
		if CampaignMoments.is_random(scene):
			scene_note = Text.say("campaign.moment_note")   # a Random Campaign Moment! comes on its own, not on a date
		rows.append(UiKit.line(scene_note, "SmallLabel"))
	elif str(event.get("trigger", "")) == "Dated":
		rows.append(UiKit.line(Text.say("event.decision_note"), "SmallLabel"))


## Opens the event card with its tag, title, story and choices.
func _open_event_card(event: Dictionary, rows: Array[Control], choices: Array[Control]) -> void:
	var moment_config := {"tag": _event_tag(event), "tag_kind": _event_tag_kind(event), "meta": EventsModel.pop_meta(event),
		"title": str(event.get("title", "")), "body": rows, "buttons": choices}
	# A CAMPAIGN MOMENT! wears the campaign skin, with its emblem before the label (P22).
	if _is_campaign_moment(event) and CampaignLook.begin():
		moment_config["tag"] = str(moment_config["tag"]).to_upper()
		moment_config["tag_kind"] = PopupCardStyles.ACCENT
		moment_config["tag_icon"] = CampaignLook.emblem(UiStyle.scope, 16.0)
		_event_panel.open_card(moment_config)
		CampaignLook.end()
	else:
		_event_panel.open_card(moment_config)


## A choice that starts a level (2026-10-31): show the level's usual briefing.
## Go in takes the choice and starts the level (_on_start); Back returns to the
## event with nothing taken (_back_to_levels_if_not_started).
func _on_event_level_choice(event_id: String, letter: String, arrived: bool) -> void:
	var level_id := ""
	for choice: Dictionary in EventEngine.choices_for(DataDB.event_choices, event_id):
		if str(choice.get("choice", "")) == letter:
			level_id = GameState.event_choice_level(choice)
	var level := DataDB.get_level(level_id)
	if level.is_empty():
		return
	_event_launch = {"event_id": event_id, "letter": letter, "arrived": arrived}
	_event_panel.close()
	_chosen_level = level
	_show_briefing()


## Who goes: every hired person with how well they suit it, how much of their
## day is left, and what it takes (Cameron, 2026-11-16).
func _on_event_delegate(event_id: String, letter: String) -> void:
	var event := RunScenes.get_event(GameState, event_id)
	var choice := {}
	for row: Dictionary in EventEngine.choices_for(DataDB.event_choices, event_id):
		if str(row.get("choice", "")) == letter:
			choice = row
	if event.is_empty() or choice.is_empty():
		return
	var rows: Array[Control] = []
	var look := OfficeFrameStyles.look()
	var candidates := RunEvents.event_delegates(GameState, event, choice)
	var blocks := RunEvents.event_delegate_blocks(GameState, event, choice)
	rows.append(UiKit.line(Text.say("event.delegate_intro_one" if blocks == 1 else "event.delegate_intro",
		{"role": GameState.event_delegate_role(choice), "count": blocks})))
	for candidate: Dictionary in candidates:
		var button := UiKit.action_button(Text.say("event.delegate_pick", {"name": str(candidate["name"]),
			"fit": StaffAssignmentsView.fit_label(str(candidate["fit"])), "left": int(candidate["left"])}),
			str(candidate["refusal"]), _on_delegate_picked.bind(event_id, letter, str(candidate["staff_id"])), 100.0, true)
		button.name = "Delegate_" + str(candidate["staff_id"])
		rows.append(StaffRosterView.who_goes_card(look, candidate, button))
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("event.delegate_title"), "rows": rows})
	_delegate_panel.open_frame(frame)


func _on_delegate_picked(event_id: String, letter: String, staff_id: String) -> void:
	_delegate_panel.close()
	_on_event_choice(event_id, letter, staff_id)


func _on_event_choice(event_id: String, letter: String, delegate_id: String = "") -> void:
	var result := RunEvents.apply_event_choice(GameState, event_id, letter, delegate_id)
	if not bool(result.get("ok", false)):
		return
	var rows: Array[Control] = []
	var event_picture := str(_event_pictures.get(event_id, ""))
	if not event_picture.is_empty():
		rows.append(_picture_row(event_picture))
	rows.append(UiKit.line(str(result.get("result_text", ""))))
	for line: String in result.get("lines", []):
		rows.append(UiKit.line(line, "SmallLabel"))
	var chips := OrgChip.merged(result.get("chips", []))
	if not chips.is_empty():
		rows.append(OrgChip.row(chips))
	var revealed := str(result.get("revealed", ""))
	if not revealed.is_empty():
		rows.append(UiKit.line(Text.say("event.level_revealed", {"name": revealed}), "SmallLabel"))
	if int(result.get("hours", 0)) > 0:
		rows.append(UiKit.line(Text.say("event.hours_line", {"hours": int(result["hours"]), "count": int(result["hours"])}), "SmallLabel"))
	var done := Button.new()
	done.name = "EventContinueButton"
	done.custom_minimum_size = Vector2(0, 100)
	done.text = Text.say("event.continue")
	done.pressed.connect(_on_event_done)
	var foot: Array[Control] = [done]
	var finished := RunScenes.get_event(GameState, event_id)
	_event_panel.open_card({"tag": _event_tag(finished), "tag_kind": _event_tag_kind(finished), "title": str(finished.get("title", "")),
		"body": rows, "buttons": foot, "primary": 0})


func _on_event_done() -> void:
	_event_panel.close()
	SaveManager.autosave()
	_build()


## What the party took at the week's end, as lines for the new-week popup.
func _dues_report_rows(report: Dictionary) -> Array[Control]:
	var rows: Array[Control] = []
	if report.is_empty():
		return rows
	if int(report.get("total", 0)) <= 0:
		rows.append(UiKit.line(Text.say("dues.none_line"), "SmallLabel"))
		return rows
	rows.append(UiKit.line(Text.say("dues.paid_line", {"yen_paid": int(report.get("paid", 0))}), "SmallLabel"))
	if int(report.get("owed", 0)) > 0:
		rows.append(UiKit.line(Text.say("dues.owed_line", {"yen_owed": int(report["owed"])}), "SmallLabel"))
	if bool(report.get("penalized", false)):
		rows.append(UiKit.line(Text.say("dues.penalty_line"), "SmallLabel"))
		var withdrawn: Array = report.get("withdrawn", [])
		if not withdrawn.is_empty():
			rows.append(UiKit.line(Text.say("dues.cancelled_line",
				{"names": ", ".join(PackedStringArray(withdrawn))}), "SmallLabel"))
	return rows


## A crisis trigger firing or resolving since the last time the player was
## here (RunLevel.finish_stage()'s own edge-checks) — one popup, one line
## per event, shown once and then forgotten so it can never appear twice.
## Promises owed (2026-10-31): each with who it is for, what it owes and when
## it falls due, and a Keep button (greyed with the reason when it cannot be
## kept yet: the item is not held, or the hours are not there).
func _show_promises() -> void:
	var rows: Array[Control] = []
	# The campaign's pledges stand beside the promises until an election judges them (2026-12-26).
	for line: String in CampaignPledges.open_lines():
		rows.append(UiKit.line(line))
	if GameState.promises.is_empty() and rows.is_empty():
		rows.append(UiKit.line(Text.say("promises.none")))
	var look := OfficeFrameStyles.look()
	for promise: Dictionary in GameState.promises:
		# One tile for each promise (P14b, 2026-11-20): what and for whom, the time left (in the fall colour when it is close),
		# the office it can be kept at, and Keep, greyed with its reason when it cannot be kept yet.
		var tile := PanelContainer.new()
		tile.name = "PromiseTile_" + str(promise.get("id", ""))
		tile.add_theme_stylebox_override("panel", LevelBriefingStyles.tile_box(look))
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var inside := VBoxContainer.new()
		inside.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(6.0)))
		tile.add_child(inside)
		if Promises.is_vote(promise):
			_fill_vote_promise(inside, promise)
			rows.append(tile)
			continue
		var hours_left := Promises.hours_left(promise, GameState.time_units)
		var due := UiKit.line(Text.say("promises.row", {"what": RunPromises.promise_what(GameState, promise),
			"who": RunPromises.promise_who(GameState, promise), "count": hours_left}))
		due.custom_minimum_size.x = 0.0
		inside.add_child(due)
		if hours_left <= Levers.whole("travel_promise_warning_hours"):
			due.add_theme_color_override("font_color", look["down"])
		# Where it can be kept (two offices, 2026-11-20): a badge for a promise tied to one office.
		var promise_office := Offices.normalize(promise.get("location"))
		if promise_office != Offices.EITHER:
			var badge := UiKit.line(Text.say("promises.badge", {"place": TravelText.place_name(promise_office)}), "SmallLabel")
			badge.custom_minimum_size.x = 0.0
			inside.add_child(badge)
		var keep := UiKit.action_button(Text.say("promises.keep"), RunPromises.promise_keep_refusal(GameState, promise),
			_on_keep_promise.bind(str(promise.get("id", ""))), 100.0)
		keep.name = "Keep_" + str(promise.get("id", ""))
		inside.add_child(keep)
		rows.append(tile)
	_promises_panel.open_card({"tag": Text.say("popup.tag_promises"), "title": Text.say("promises.title"), "body": rows})


## A promise about a vote (2026-12-24): nothing to press but the bill itself; the line says what keeps it, when it runs out and at what price.
func _fill_vote_promise(inside: VBoxContainer, promise: Dictionary) -> void:
	var bill: Dictionary = DataDB.floor_votes.get(str(promise.get("bill_id", "")), {})
	var lines: Array[String] = [Text.say("promises.row_vote", {"what": RunPromises.promise_what(GameState, promise), "who": RunPromises.promise_who(GameState, promise)}),
		HostedEventPanel.vote_terms(int(promise.get("expires_day", -1)))]
	for i in lines.size():
		var line := UiKit.line(lines[i], "" if i == 0 else "SmallLabel")
		line.custom_minimum_size.x = 0.0
		inside.add_child(line)
	inside.add_child(BillDossierView.card_button(self, bill))


func _on_keep_promise(promise_id: String) -> void:
	var who := ""
	var kept_text := ""
	for promise: Dictionary in GameState.promises:
		if str(promise.get("id", "")) == promise_id:
			who = RunPromises.promise_who(GameState, promise)
			kept_text = str(promise.get("kept_text", ""))
	if not RunPromises.keep_promise(GameState, promise_id).is_empty():
		return
	SaveManager.autosave()
	_refresh_resources()
	_refresh_calendar()
	# A promise with its own kept line (Event Choices, 2026-10-31) says it in a
	# pop-up; the rest just flash.
	if not kept_text.is_empty():
		var kept_rows: Array[Control] = [UiKit.line(kept_text)]
		_promises_panel.open_card({"tag": Text.say("popup.tag_promises"), "title": Text.say("promises.kept_title"), "body": kept_rows})
		return
	Layout.flash(Text.say("promises.kept", {"who": who}))
	if GameState.promises.is_empty():
		_promises_panel.close()
	else:
		_show_promises()


## Promises that fell due unkept since the Office last opened, said once.
func _show_broken_promises_if_any() -> void:
	if GameState.promises_broken_unseen.is_empty():
		return
	var rows: Array[Control] = []
	for promise: Dictionary in GameState.promises_broken_unseen:
		rows.append(UiKit.line(Text.say("promises.broken_row", {"who": RunPromises.promise_who(GameState, promise),
			"what": RunPromises.promise_what(GameState, promise)})))
	GameState.promises_broken_unseen = []
	_promises_panel.open_card({"tag": Text.say("popup.tag_broken"), "tag_kind": PopupCardStyles.ALARM,
		"title": Text.say("promises.broken_title"), "body": rows})


## Every crisis-trigger alert's Text row, written out so the exporter can check
## each one exists (QC audit 2026-11-03: the key used to be built at runtime).
const TRIGGER_ALERT_KEYS := {
	"backing_lapsed": {"entered": "office.trigger.backing_lapsed.entered"},
	"city_look": {"entered": "office.trigger.city_look.entered"},   # a country's bar reached the top (2026-12-27)
	"funding_freeze": {"entered": "office.trigger.funding_freeze.entered", "left": "office.trigger.funding_freeze.left"},
	"gaffe_penalty": {"entered": "office.trigger.gaffe_penalty.entered"},
	"steering_committee": {"entered": "office.trigger.steering_committee.entered", "left": "office.trigger.steering_committee.left"},
	"town_hall": {"entered": "office.trigger.town_hall.entered", "left": "office.trigger.town_hall.left"},
	# A whip fight lost (P15, 2026-11-23): the vote is locked to what the whip asked, or, after two losses, to Abstain.
	"whip_lost": {"entered": "office.trigger.whip_lost.entered", "abstain": "office.trigger.whip_lost.abstain"},
}


func _show_trigger_alerts_if_any() -> void:
	if GameState.pending_trigger_alerts.is_empty():
		return

	var rows: Array[Control] = []
	for alert: Dictionary in GameState.pending_trigger_alerts:
		var key := str((TRIGGER_ALERT_KEYS.get(str(alert.get("kind", "")), {}) as Dictionary).get(str(alert.get("edge", "")), ""))
		if key.is_empty():
			continue
		rows.append(UiKit.line(Text.say(key, {
			"count": int(alert.get("count", 0)),
			"amount": int(alert.get("amount", 0)),
			"name": str(alert.get("name", "")),
			"bill": str(alert.get("bill", "")),
			"vote": str(alert.get("vote", "")),
		})))
	GameState.pending_trigger_alerts = []

	_trigger_alert_panel.open_card({"tag": Text.say("office.trigger_alert_title"), "tag_kind": PopupCardStyles.ALARM, "body": rows})


## The app was closed and reopened while a level was still in progress —
## the only way the Office is ever reached with RunLevel.is_in_level()
## still true, since normal play never returns here until a level actually
## concludes (every intermediate stage of a multi-stage level routes
## straight to the next one, never back through here). A forced choice,
## not the old silent auto-resume (Cameron, 2026-10-04): Resume picks up
## exactly where the saved stage left off, the same scene change the Start
## button's own "Resume the level" label already led to; Abandon throws
## the attempt away (RunLevel.abandon_level()) without recording a win or
## a loss, and the level goes right back to being just another choice in
## the Levels panel. Called after _show_trigger_alerts_if_any() so, on the
## rare run where both apply, this one ends up the frontmost panel — the
## more urgent of the two decisions.
func _show_resume_choice_if_in_level() -> void:
	if not RunLevel.is_in_level(GameState):
		return

	var rows: Array[Control] = []
	rows.append(UiKit.line(Text.say("office.resume_choice_body")))

	var resume_button := Button.new()
	resume_button.custom_minimum_size = Vector2(0, 110)
	resume_button.text = Text.say("office.resume_level")
	resume_button.pressed.connect(_on_resume_level_chosen)

	var abandon_button := Button.new()
	abandon_button.custom_minimum_size = Vector2(0, 110)
	abandon_button.text = Text.say("office.abandon_level")
	abandon_button.pressed.connect(_on_abandon_level_chosen)
	# Resume is the filled button; Abandon sits beside it at the foot (P14, 2026-11-20).
	var foot: Array[Control] = [resume_button, abandon_button]
	_resume_choice_panel.open_card({"tag": Text.say("popup.tag_resume"), "title": Text.say("office.resume_choice_title"),
		"body": rows, "buttons": foot, "primary": 0})
	UiKit.hold_commit(abandon_button)   # there is no second question here, so the button itself waits (2026-12-30, Cameron)


## An ordinary level just ended with a special level due (GameState.special_forced):
## one panel, one button, and the special level begins. Called last, so it is
## the frontmost panel when alerts are showing too.
func _show_forced_special_if_due() -> void:
	if RunLevel.is_in_level(GameState):
		return
	var level := RunCrisis.take_forced_special(GameState)
	if level.is_empty():
		return
	var rows: Array[Control] = []
	rows.append(UiKit.line(Text.say("office.special_forced_body",
		{"level": str(level.get("description", ""))})))
	var go := Button.new()
	go.name = "SpecialForcedGoButton"
	go.custom_minimum_size = Vector2(0, 110)
	go.text = Text.say("office.special_forced_go")
	go.pressed.connect(_on_forced_special_go.bind(level))
	var foot: Array[Control] = [go]
	_special_forced_panel.open_card({"tag": Text.say("office.special_forced_title"), "body": rows, "buttons": foot, "primary": 0})


func _on_forced_special_go(level: Dictionary) -> void:
	_special_forced_panel.close()
	_chosen_level = level
	_on_start()


func _on_resume_level_chosen() -> void:
	_resume_choice_panel.close()
	SceneChange.to(get_tree(), StageRouting.resume_scene())


func _on_abandon_level_chosen() -> void:
	RunLevel.abandon_level(GameState)
	_resume_choice_panel.close()
	SaveManager.autosave()
	_build()


## The one line the front page keeps about money.
##
## Everything you can SPEND now lives behind Office Management: a playtest
## reported not being able to find the XP and Funds stores at all, because
## they sat as a quiet line of text above four buttons that looked alike and
## none of which said which currency it wanted.
##
## What stays out here is the warning. A deck that is not legal cannot start
## a level, and a player must not have to open a panel to discover that.
func _refresh_resources() -> void:
	# Everything that spends hours (a venue activity, the paperwork, an item, a purchase) calls this, so the calendar square and the
	# docket's hours line move with it; they used to keep the old number until the Office was rebuilt (tester reports, 2026-11-28).
	_refresh_calendar()
	# The funds box under the calendar shows Funds, which every purchase changes.
	DuesBox.refresh(_dues_box)
	# Step out follows where the player stands, whether a level is running and the hours left (P16).
	if _venues != null:
		_venues.refresh_button()
	var refusal := Ledger.deck_refusal(GameState.deck, GameState.owned_cards, RunInventory.deck_balance(GameState), Text.phrase())
	if refusal.is_empty():
		_resources.text = Text.say("office.in_order")
	else:
		_resources.text = Text.say("office.deck_warning", {"reason": refusal})
	# The Wednesday-on "Political Capital will fade at week's end" note was taken off the headline (Cameron, 2026-12-03).
	_refresh_notices()


## What the Office looks like right now — data/office_notices.json resolved
## against the current staff and meta (OfficeNotices.gd). Hidden entirely
## when nothing qualifies, rather than an empty line holding its place.
func _refresh_notices() -> void:
	var lines := OfficeNotices.resolve(
		DataDB.office_notices, GameState.staff_hired, GameState.meta, DataDB.staff,
		GameState.ticker_facts())
	_notices_label.visible = not lines.is_empty()
	_notices_label.text = "\n".join(lines)


## What happened last time, if anything has happened yet.
##
## The outcome of the last finished level (GameState.last_level_outcome). It is
## not saved: it only says what happened since the app was opened.
func _last_level_report() -> String:
	var outcome: Variant = GameState.last_level_outcome
	if outcome == null or str(outcome).is_empty():
		return "" if RunTrips.is_abroad(GameState) else Text.say("office.report.none")   # the line is about the Assembly's halls

	match str(outcome):
		LevelRunner.WON:
			return Text.say("office.report.won")
		LevelRunner.LOST:
			return Text.say("office.report.lost")
		_:
			return ""


## Everything there is to spend, and everything to spend it on.
##
## One door rather than three side by side, and it leads with the two
## currencies and what each of them buys. Cameron could not find the stores
## at all in the last playtest: knowing you have 30 Funds is no use if
## nothing says that Funds are what backing costs.
func _show_management() -> void:
	_show_management_tab("staff")


## Office Management on the shared frame (P13, 2026-11-20): one screen with three tabs (Staff, Your Deck, Rhetoric
## Training) in place of a menu of four buttons that each closed it and opened a panel. Funds, XP and the deck count are
## chips; Staff Assignments is the fixed button under the Staff tab.
var _management_tab := "staff"


func _on_management_tab(tab: String) -> void:
	if tab == "deck":
		_show_deck()
	else:
		_show_management_tab(tab)


func _show_management_tab(tab: String) -> void:
	# A refresh after a hire, upgrade or firing: the candidates pop-up of an open place is done with.
	_staff_panel.close()
	var look := OfficeFrameStyles.look()
	var rows: Array[Control]
	var footer: Button = null
	match tab:
		"deck":
			rows = _deck_cards(look)
			footer = _deck_confirm_button()
		_:
			tab = "staff"
			rows = StaffRosterView.cards(StaffRosterModel.build(), {"profile": _show_staff_profile, "hire": _show_staff_candidates})
			footer = UiKit.action_button(Text.say("office.staff_assignments"), "", _show_staff_assignments, OfficeFrameStyles.touch_height())
			footer.name = "StaffAssignmentsButton"
	_management_tab = tab
	var chips: Array = [Text.say("office.funds", {"count": int(GameState.meta.get("Funds", 0))}), Text.say("office.xp", {"count": GameState.xp}),
		Text.say("office.deck_count", {"count": GameState.deck.size(), "size": RunInventory.deck_size(GameState)})]
	if _sync_frame(_management_panel, Text.say("office.management"), tab, chips, rows, footer):
		return
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("office.management"),
		"subtitle": Text.say("office.subtitle_jp_management"),
		"chips": chips,
		"tabs": [
			{"id": "staff", "text": Text.say("office.staff")},
			{"id": "deck", "text": Text.say("office.your_deck")},
		],
		"active_tab": tab,
		"rows": rows,
		"footer": footer,
	})
	frame.tab_chosen.connect(_on_management_tab)
	_management_panel.open_frame(frame)


## The organizations, and where the player stands with each.
##
## Grouped by tier rather than listed flat, because the tiers are the real
## distinction: a Constituency group is worth something different from a
## National one, and seeing them mixed together hides that.
func _show_organisations() -> void:
	_show_reputation("stakeholders")


## The Stakeholders tab (P13, 2026-11-20): the blurb, then one card per scope (Party Bodies, Constituency, National),
## each row an organization with what moved it last level as a change button.
func _stakeholder_cards(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = [_ground_line(Text.say("office.orgs_blurb"), look)]
	for tier: String in ["Party", "Constituency", "National"]:
		var in_tier := DataDB.boosters.filter(
			func(b: Dictionary) -> bool: return str(b.get("tier", "")) == tier)
		if in_tier.is_empty():
			continue
		var card := OfficeFrameStyles.card(look, _scope_heading(tier))
		card.name = "StakeholderScope_" + tier
		for booster: Dictionary in in_tier:
			card.get_node("Column").add_child(_organisation_row(booster))
		rows.append(card)
	return rows


## A line of explanation on the frame's own ground (not inside a card), in the room's muted ink.
func _ground_line(text: String, look: Dictionary) -> Label:
	var line := UiKit.line(text, "SmallLabel")
	line.custom_minimum_size.x = 0.0
	line.add_theme_color_override("font_color", look["on_ground_muted"])
	return line


## The heading over each scope of organization. The data value stays "Party"
## (the rules read it); the player sees "Party Bodies" (2026-10-16, Cameron).
func _scope_heading(tier: String) -> String:
	match tier:
		"Party":
			return Text.say("office.scope_party")
		"Constituency":
			return Text.say("office.scope_constituency")
		"National":
			return Text.say("office.scope_national")
	return tier


func _organisation_row(booster: Dictionary) -> Control:
	var booster_id := str(booster.get("booster_id", ""))
	var standing := int(GameState.booster_standing.get(booster_id, 50))

	# The Japanese name follows the English one only when the workbook has it.
	var names := str(booster.get("name_en", booster_id))
	if not UiKit.jp(booster).is_empty():
		names += " " + UiKit.jp(booster)
	var line := "%s  —  %d" % [names, standing]

	# What moved last level is a button reading only the change (2026-11-09,
	# Cameron); pressing it lists the factors behind that number.
	var change := int(GameState.last_booster_change.get(booster_id, 0))
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	var name_line := UiKit.line(line)
	name_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_line)
	if change != 0:
		var button := OfficeFrameStyles.signed_button(OfficeFrameStyles.look(), "StandingChange_" + booster_id,
			"%+d" % change, change)
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(_show_standing_factors.bind(booster))
		top.add_child(button)
	var box := UiKit.tight_column()
	box.add_child(top)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return _with_booster_icon(booster_id, box)


## The reasons a stakeholder's standing moved last level, one per row.
func _show_standing_factors(booster: Dictionary) -> void:
	var booster_id := str(booster.get("booster_id", ""))
	var now := int(GameState.booster_standing.get(booster_id, 50))
	var change := int(GameState.last_booster_change.get(booster_id, 0))
	_open_factors(str(booster.get("name_en", booster_id)),
		GameState.last_booster_cause.get(booster_id, []), "",
		Text.say("record.factors_standing", {"old": now - change, "new": now}))


## The reasons one of the four meta numbers moved last level, one per row, with
## the same signed amounts the Your Record button shows (commas, 円).
func _show_meta_factors(meta_name: String) -> void:
	_open_factors(meta_name, GameState.last_meta_cause.get(meta_name, []), meta_name)


## The factors panel both buttons share. `meta_name` blank means a plain
## signed number; a meta name formats the amount the way that number is shown.
func _open_factors(title_name: String, causes: Array, meta_name: String, lead: String = "") -> void:
	if _standing_panel == null:
		_standing_panel = Overlay.new()
		_standing_panel.name = "StandingFactorsPanel"
		add_child(_standing_panel)
	var rows: Array[Control] = []
	# An organization's pop-up starts with where its standing went (P13, 2026-11-20).
	if not lead.is_empty():
		rows.append(UiKit.line(lead, "HeaderLabel"))
	if causes.is_empty():
		rows.append(UiKit.line(Text.say("office.stakeholder_no_cause")))
	for entry: Dictionary in causes:
		var amount := int(entry.get("amount", 0))
		var row := UiKit.line(Text.say("office.stakeholder_factor", {
			"cause": str(entry.get("cause", "")),
			"amount": "%+d" % amount if meta_name.is_empty() else Phrase.meta_amount(meta_name, amount, true)}))
		row.name = "StandingFactor"
		rows.append(row)
	_standing_panel.open_card({"tag": Text.say("popup.tag_reasons"), "title": Text.say("office.stakeholder_change_title", {"name": title_name}),
		"body": rows})


## A small organisation image to the left of whatever describes it.
func _with_booster_icon(booster_id: String, content: Control) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var icon := OrgChip.picture(booster_id, 84.0)
	icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(icon)
	content.custom_minimum_size.x = 0.0
	content.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(content)
	return row


# ---------------------------------------------------------------------------
# Spending what a run has earned
# ---------------------------------------------------------------------------
# Three screens, one shape: a list of things, each with its price and either
# a button to buy it or the reason you cannot. Every one of those answers
# comes from the Ledger, so a screen can never offer what the rules would
# refuse, and the refusal the player reads is the rules' own words.

## Rhetoric Training (Cameron, 2026-09-27): where new cards come from. One
## row per training session in shop.json — any item naming a "card_tier"
## (SH09-SH11, paid in XP). "See a card" draws one random card of
## that tier the player doesn't own yet and shows it; nothing is paid until
## the player chooses to learn it (RunInventory.offer_random_card() /
## learn_offered_card()). Replaced the old "New cards" list, which let any
## card be bought outright for its XP price with no draw at all.
func _show_rhetoric_training() -> void:
	_show_speech_coach_page()


## The Speech Coach's page (P16, 2026-11-23): the Rhetoric Training page, unchanged, now opened from the Speech Coach venue in the
## Capital Area and no longer a tab of Office Management.
func _show_speech_coach_page() -> void:
	var look := OfficeFrameStyles.look()
	var venue := RunVenues.venue_row(GameState, "VN04")
	# The studio's own picture (AREA_COACH_STUDIO) tops the page, as on the other venues' screens.
	var rows: Array[Control] = []
	var studio := PlaceholderArt.new()
	studio.name = "VenuePicture"
	studio.kind = PlaceholderArt.Kind.BACKGROUND
	studio.art_id = str(venue.get("background", ""))
	studio.custom_minimum_size = Vector2(0, 460)
	studio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.append(studio)
	rows.append_array(_rhetoric_cards(look))
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": str(venue.get("name", Text.say("office.rhetoric_training"))),
		"subtitle": UiKit.jp(venue),
		"chips": [Text.say("office.funds", {"count": int(GameState.meta.get("Funds", 0))}), Text.say("office.xp", {"count": GameState.xp}),
			Text.say("office.deck_count", {"count": GameState.deck.size(), "size": RunInventory.deck_size(GameState)})],
		"rows": rows,
	})
	_management_panel.open_frame(frame)


## The Rhetoric Training tab: the blurb, then one card for each training session. (XP and Funds are chips now.)
func _rhetoric_cards(look: Dictionary) -> Array[Control]:
	# The speech coach's picture (assets/characters/area/VEN01.png, an Area Characters row) beside the page's own introduction (2026-11-22).
	var coach_card := OfficeFrameStyles.card(look)
	coach_card.name = "SpeechCoachCard"
	var coach_row := HBoxContainer.new()
	coach_row.add_theme_constant_override("separation", 16)
	var coach := PlaceholderArt.new()
	coach.name = "SpeechCoach"
	coach.kind = PlaceholderArt.Kind.CHARACTER
	coach.art_id = COACH_ID
	coach.custom_minimum_size = Vector2(240, 270)
	coach.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	coach_row.add_child(coach)
	var coach_words := UiKit.tight_column()
	coach_words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# His name with the surname in kanji as a muted accent beside it, then his title, then the page's introduction.
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 12)
	var coach_name := UiKit.heading(str(DataDB.get_area_character(COACH_ID).get("name", "")))
	coach_name.name = "CoachName"
	coach_name.set_meta(UiKit.ONE_LINE_META, true)
	coach_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_row.add_child(coach_name)
	var coach_name_jp := UiKit.line(UiKit.jp(DataDB.get_area_character(COACH_ID)), "SmallLabel")
	coach_name_jp.name = "CoachNameJp"
	coach_name_jp.visible = not coach_name_jp.text.is_empty()
	coach_name_jp.custom_minimum_size.x = 0.0
	coach_name_jp.set_meta(UiKit.ONE_LINE_META, true)
	coach_name_jp.autowrap_mode = TextServer.AUTOWRAP_OFF
	coach_name_jp.size_flags_vertical = Control.SIZE_SHRINK_END
	name_row.add_child(coach_name_jp)
	coach_words.add_child(name_row)
	coach_words.add_child(UiKit.line(str(DataDB.get_area_character(COACH_ID).get("title", "")), "SmallLabel"))
	coach_words.add_child(UiKit.line(Text.say("rhetoric.blurb"), "SmallLabel"))
	coach_row.add_child(coach_words)
	coach_card.get_node("Column").add_child(coach_row)
	var rows: Array[Control] = [coach_card]
	# A coupon the player holds is named here (P14b, 2026-11-20): it is redeemed from the items, not taken off a price below.
	for coupon: Dictionary in DataDB.shop:
		var held := RunInventory.item_count(GameState, str(coupon.get("item_id", ""))) if coupon.get("free_card_tier") != null else 0
		if held > 0:
			var note := OfficeFrameStyles.card(look)
			note.name = "CouponNote_" + str(coupon.get("item_id", ""))
			note.get_node("Column").add_child(UiKit.line(Text.say("rhetoric.coupon_line",
				{"count": held, "tier": int(coupon.get("free_card_tier", 0))})))
			rows.append(note)
	for item: Dictionary in DataDB.shop:
		if item.get("card_tier") != null:
			var card := OfficeFrameStyles.card(look)
			card.name = "TrainingCard_" + str(item.get("item_id", ""))
			var row := _training_row(item)
			card.get_node("Column").add_child(row)
			var button := row.find_child("SeeCard", true, false) as Button
			if button != null:
				OfficeFrameStyles.dress_card_button(button, look, not button.disabled)
				button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
			rows.append(card)
	return rows


func _training_row(item: Dictionary) -> Control:
	var item_id := str(item.get("item_id", ""))
	var box := UiKit.tight_column()
	box.name = "Training_" + item_id
	var session_hours := RunInventory.training_hours(GameState, int(item.get("card_tier", 0)))
	box.add_child(UiKit.line(Text.say("rhetoric.session_one" if session_hours == 1 else "rhetoric.session",
		{"tier": int(item.get("card_tier", 0)), "price": _price_text(item), "hours": session_hours})))
	var button := UiKit.action_button(Text.say("rhetoric.see_card"),
		RunInventory.card_training_refusal(GameState, item_id), _on_see_card.bind(item_id))
	button.name = "SeeCard"
	box.add_child(button)
	return box


func _on_see_card(item_id: String) -> void:
	var offer := RunInventory.offer_random_card(GameState, item_id)
	if not offer.get("ok", false):
		_report.text = str(offer.get("message", ""))
		return
	# Only one draw can be in progress at a time (GameState.offer_random_
	# card()'s own doc comment; test_seeing_a_card_again_mid_draw_returns_
	# the_same_card_not_a_reroll() proves it, "even a different session").
	# Tapping a different row's "See a card" while one is already open
	# quietly reopens THAT draw rather than starting a new one — the price
	# shown is always honest, but nothing said why a different row's price
	# just appeared, until now.
	if str(offer.get("item_id", "")) != item_id:
		_report.text = Text.say("rhetoric.draw_in_progress")
	# On top of the training list, which stays open underneath.
	_show_card_offer()


func _on_pass_card() -> void:
	if RunInventory.pass_offered_card(GameState).get("ok", false):
		_show_card_offer()


func _on_learn_confirmed() -> void:
	# A coupon's draw came from the Marketplace, so go back there.
	var coupon := DataDB.get_shop_item(str(GameState.card_draw.get("item_id", "")))
	var reopen: Callable = (_show_marketplace if coupon.get("free_card_tier") != null
		else _show_rhetoric_training)
	var result := RunInventory.learn_offered_card(GameState)
	if result.get("ok", false):
		_report.text = str(result.get("message", ""))
		_after_spending("", reopen)
	else:
		_after_spending(str(result.get("message", "")), reopen)


## Every purchase ends the same way: the refusal on the front page if it was
## refused, otherwise the numbers redrawn and the shop rebuilt, so the prices
## and what is left are current.
func _after_spending(refusal: String, reopen: Callable) -> void:
	if not refusal.is_empty():
		_report.text = refusal
		return
	_refresh_resources()
	SaveManager.autosave()
	reopen.call()


# ---------------------------------------------------------------------------
# New game, and who you are
# ---------------------------------------------------------------------------

## Starting over throws the run away, so it asks first.
func _confirm_new_game() -> void:
	_new_game_panel.ask(Text.say("office.new_game"),
		[UiKit.line(Text.say("office.new_game_warning"))],
		Text.say("office.new_game_confirm"), _on_new_game_confirmed)


func _on_new_game_confirmed() -> void:
	_show_new_game.call_deferred(false)


## The tier chosen on the New Game screen, used when a protagonist is picked.
static var _pending_pressure := "standard"
## Set while the New Game screen is open across a restyle: the screen is rebuilt in the new style and
## reopened ("" = not resuming, "first" = the first-launch screen, "again" = started from Administration).
static var _resume_new_game := ""


func _pressure_name(tier: String) -> String:
	match tier:
		Difficulty.RELAXED: return Text.say("pressure.relaxed.name")
		Difficulty.HARDER: return Text.say("pressure.harder.name")
	return Text.say("pressure.standard.name")


func _pressure_blurb(tier: String) -> String:
	match tier:
		Difficulty.RELAXED: return Text.say("pressure.relaxed.blurb")
		Difficulty.HARDER: return Text.say("pressure.harder.blurb")
	return Text.say("pressure.standard.blurb")


func _on_pressure_picked(tier: String, first_run: bool) -> void:
	_pending_pressure = tier
	_show_new_game.call_deferred(first_run)


## The display name of a UI style: its package's name (Yezo Office, Broadcast, Woodblock).
func _style_name(style: String) -> String:
	var package := _style_package(style)
	return str(package.get("name_en", style))


## The cosmetic package that unlocks `style` ({} for an unknown style).
func _style_package(style: String) -> Dictionary:
	for package: Dictionary in DataDB.cosmetic_packages:
		if UiStyles.style_of(package) == style:
			return package
	return {}


## The style this New Game screen is showing (and the new run will start in): one being tried, else the
## one already equipped.
func _chosen_style() -> String:
	return _sold_style(UiStyle.chosen())


## A new run starts in one of the three styles: a city's look is earned in each game (2026-12-27, Cameron), so from one it is the default.
static func _sold_style(style: String) -> String:
	return style if style in UiStyles.ALL else UiStyle.default_style()




## A theme picked on the New Game screen: try it at once. The look is read as a screen builds, so the
## Office is rebuilt in the new style and this screen reopened where it was.
func _on_theme_picked(style: String, first_run: bool) -> void:
	if style == UiStyle.chosen():
		_show_new_game.call_deferred(first_run)
		return
	UiStyle.trying = style
	_resume_new_game = "first" if first_run else "again"
	Layout.apply_ui_style()
	get_tree().reload_current_scene.call_deferred()


## The new run starts in the style chosen on the New Game screen. The pick is free (Cameron, 2026-11-18 and 2026-11-21): a new run
## owns only the style picked, which is equipped; the other two are bought later for XP. A run given the default style at
## start (GameState.grant_default_ui_style) hands it back here when another is picked.
func _adopt_chosen_style() -> void:
	var style: String = UiStyle.trying
	UiStyle.trying = ""
	style = _sold_style(style if not style.is_empty() else UiStyle.chosen())
	var package_id := str(_style_package(style).get("package_id", ""))
	GameState.owned_cosmetic_packages.assign(GameState.owned_cosmetic_packages.filter(
		func(owned: String) -> bool: return UiStyles.style_of(DataDB.get_cosmetic_package(owned)).is_empty()))
	if not package_id.is_empty():
		GameState.owned_cosmetic_packages.append(package_id)
	RunPurchases.equip_cosmetic(GameState, CosmeticPieces.UI_STYLE, package_id)
	Layout.apply_ui_style()


## The four protagonists (data/player.json), each with a portrait and a
## button. `first_run` is the very first launch: backing out of it still
## leaves the player as the default protagonist, so there is a run to save.
## Who is picked on the New Game screen ("" = the first champion). Static, so it survives the restyle that reloads the Office
## when a theme is tried on this screen.
static var _new_game_pick := ""
## The test start picked on the New Game screen ("" = day one). Test builds only (RunTestStart).
static var _test_start_pick := ""
## The beginner start as tapped on the New Game screen ("on", "off", "" = not tapped), and what the screen showed last (2026-12-30).
static var _beginner_pick := ""
var _beginner_wanted := false


## The New Game screen as the mock-up has it (P14b, 2026-11-21, Cameron: "use the mock up version"): the four champions as a
## row of portraits, the picked one's card (party, district, blurb, starting numbers), Political Pressure and Theme as
## three-way switches, and Play as {name} fixed in the foot. Tapping a portrait picks; Play as starts the run.
func _show_new_game(first_run: bool) -> void:
	# The New Game screen's button outlines are the gold of the title screen, not the old run's party colour.
	Layout.set_outline_override(CueBanner.EDGE_COLOUR, true)
	var look := OfficeFrameStyles.look()
	var picked := _picked_protagonist()
	var picked_id := str(picked.get("player_id", ""))
	var rows: Array[Control] = [_ground_line(Text.say("new_game.blurb"), look)]
	rows.append(_champion_portraits(first_run, look, picked_id))

	var card := OfficeFrameStyles.card(look)
	card.name = "NewGameCard_" + picked_id
	card.get_node("Column").add_child(_champion_card(picked))
	rows.append(card)

	# Campaign Pressure (Difficulty.gd) and the display theme, each a three-way switch. Difficulty is raised later in
	# Administration; the theme is free here.
	var tiers: Array = []
	for tier: String in Difficulty.TIERS:
		tiers.append([tier, _pressure_name(tier)])
	var styles: Array = []
	for style: String in UiStyles.ALL:
		styles.append([style, _style_name(style)])
	var switches := OfficeFrameStyles.card(look)
	switches.name = "NewGameStripsCard"
	var column := switches.get_node("Column") as VBoxContainer
	column.add_child(_switch_row("PressureStrip", Text.say("new_game.pressure_heading"), tiers,
		_pending_pressure, _on_pressure_picked.bind(first_run), look))
	column.add_child(_switch_row("ThemeStrip", Text.say("new_game.theme_heading"), styles,
		_chosen_style(), _on_theme_picked.bind(first_run), look))
	column.add_child(_switch_row("BeginnerStrip", Text.say("beginner.heading"), [["on", Text.say("beginner.on")], ["off", Text.say("beginner.off")]],
		_beginner_choice(first_run), _on_beginner_picked.bind(first_run), look))
	column.add_child(LessonCard.words(Text.say("beginner.switch_hint"), "SmallLabel"))
	_beginner_wanted = _beginner_choice(first_run) == "on"
	if RunTestStart.offered():   # test builds only: begin at a later date (data/test_starts.json, 2026-12-26)
		var starts: Array = [["", Text.say("new_game.test_start_none")]]
		for start: Dictionary in RunTestStart.rows():
			starts.append([str(start.get("id", "")), str(start.get("label", ""))])
		column.add_child(_switch_row("TestStartStrip", Text.say("new_game.test_start_heading"), starts,
			_test_start_pick, _on_test_start_picked.bind(first_run), look))
	rows.append(switches)

	var play := UiKit.action_button(Text.say("new_game.choose", {"name": picked.get("name_en", picked_id)}), "",
		_on_protagonist_chosen.bind(picked_id), OfficeFrameStyles.touch_height())
	play.name = "PlayAsButton"
	ConversationStyles.dress_button(play, look, true)
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("new_game.title"), "subtitle": "", "chips": [], "rows": rows, "footer": play})
	_new_game_panel.open_frame(frame)
	if first_run and not _new_game_panel.closed.is_connected(_on_first_run_closed):
		_new_game_panel.closed.connect(_on_first_run_closed)
	if not first_run and not _new_game_panel.closed.is_connected(_on_new_game_dismissed):
		_new_game_panel.closed.connect(_on_new_game_dismissed)


func _on_beginner_picked(choice: String, first_run: bool) -> void:
	_beginner_pick = choice
	_show_new_game.call_deferred(first_run)


## The beginner start as the New Game screen shows it: what was tapped, else on for a first run and off for a player starting over.
## The test runs start plain unless a test taps it.
func _beginner_choice(first_run: bool) -> String:
	if not _beginner_pick.is_empty():
		return _beginner_pick
	return "on" if first_run and not SaveManager._is_test_run() else "off"


func _on_test_start_picked(start_id: String, first_run: bool) -> void:
	_test_start_pick = start_id
	_show_new_game.call_deferred(first_run)


## The champion on show: the one tapped, else the first in the data.
func _picked_protagonist() -> Dictionary:
	for protagonist: Dictionary in DataDB.protagonists:
		if str(protagonist.get("player_id", "")) == _new_game_pick:
			return protagonist
	return DataDB.protagonists[0] if not DataDB.protagonists.is_empty() else {}


## The four champions as a row of portraits; the picked one has the accent border.
func _champion_portraits(first_run: bool, look: Dictionary, picked_id: String) -> Control:
	var row := HBoxContainer.new()
	row.name = "ChampionRow"
	row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	for protagonist: Dictionary in DataDB.protagonists:
		var player_id := str(protagonist.get("player_id", ""))
		var button := Button.new()
		button.name = "Pick_" + player_id
		button.toggle_mode = true
		button.button_pressed = player_id == picked_id
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 360)
		button.tooltip_text = str(protagonist.get("name_en", player_id))
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			var selected := player_id == picked_id
			var box := StyleBoxFlat.new()
			box.bg_color = look["tile"]
			box.set_border_width_all(int(OfficeFrameStyles.len_px(6.0 if selected else 1.0)))
			box.border_color = look["accent"] if selected else look["muted"]
			box.set_content_margin_all(4)
			if look["living"]:
				box.set_corner_radius_all(int(OfficeFrameStyles.len_px(12.0)))
			button.add_theme_stylebox_override(state, box)
		var portrait := PlaceholderArt.new()
		portrait.name = "Portrait"
		portrait.trim_margins = true
		portrait.kind = PlaceholderArt.Kind.CHARACTER
		portrait.art_id = player_id
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		portrait.offset_left = 6.0
		portrait.offset_right = -6.0
		portrait.offset_top = 6.0
		portrait.offset_bottom = -6.0
		button.add_child(portrait)
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(_on_champion_picked.bind(player_id, first_run))
		row.add_child(button)
	return row


func _on_champion_picked(player_id: String, first_run: bool) -> void:
	_new_game_pick = player_id
	_show_new_game.call_deferred(first_run)


## The picked champion's card: name, party, district and office, what they are like, and the numbers they open with.
func _champion_card(protagonist: Dictionary) -> Control:
	var player_id := str(protagonist.get("player_id", ""))
	var box := UiKit.tight_column()
	box.name = "Protagonist_" + player_id
	box.add_child(UiKit.heading(str(protagonist.get("name_en", player_id))))
	var name_jp := UiKit.jp(protagonist)
	if not name_jp.is_empty():
		box.add_child(UiKit.line(name_jp, "JapaneseAccent"))
	var party := PartyDisplay.party_name(protagonist)
	var party_label := UiKit.line(party if not party.is_empty() else Text.say("new_game.no_party"), "SmallLabel")
	if not party.is_empty():
		PartyLabel.apply(party_label, DataDB.get_party(party))
	box.add_child(party_label)
	var district := str(protagonist.get("district_name", "")) if protagonist.get("district_name") != null else ""
	var office := str(protagonist.get("district_office", "")) if protagonist.get("district_office") != null else ""
	if not district.is_empty():
		box.add_child(UiKit.line(Text.say("new_game.district_line", {"district": district, "office": office}), "SmallLabel"))
	var blurb := str(protagonist.get("blurb", ""))
	if not blurb.is_empty():
		box.add_child(UiKit.line(blurb))
	box.add_child(UiKit.line(Text.say("new_game.starting_stats"), "SmallLabel"))
	var grid := GridContainer.new()
	grid.name = "StartingNumbers"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(16.0)))
	for line: String in _starting_stat_lines(protagonist):
		var cell := UiKit.line(line, "SmallLabel")
		cell.custom_minimum_size.x = 0.0
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(cell)
	box.add_child(grid)
	return box


## A heading over a row of toggle buttons, the chosen one filled: three ways to switch between. The buttons keep the names
## "<strip>_<id>" so a click finds them as it always did.
func _switch_row(strip_name: String, heading: String, entries: Array, selected: String, on_pick: Callable, look: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.name = strip_name
	column.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(6.0)))
	var title := UiKit.heading(heading)
	title.custom_minimum_size.x = 0.0
	column.add_child(title)
	var strip := HBoxContainer.new()
	strip.name = "Squares"
	strip.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	column.add_child(strip)
	for entry: Array in entries:
		var button := Button.new()
		button.name = "%s_%s" % [strip_name, str(entry[0])]
		button.text = str(entry[1])
		button.toggle_mode = true
		button.button_pressed = str(entry[0]) == selected
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(on_pick.bind(str(entry[0])))
		ConversationStyles.dress_button(button, look, str(entry[0]) == selected)
		button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
		strip.add_child(button)
	return column


## Constituency support, Reputation, Funds, Party support and XP this
## protagonist actually opens the run with — sanban.json's defaults, with
## any of their own starting_meta/starting_xp overrides (data/player.json)
## layered on. All four protagonists override nothing today, so every row
## reads the same set of numbers; the line exists so the choice stops being
## a guess the moment one of them does.
func _starting_stat_lines(protagonist: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var meta := BattleSetup.starting_meta_for(protagonist)
	for variable: Dictionary in DataDB.sanban:
		var name := str(variable.get("name_en", ""))
		lines.append(Text.say("new_game.stat_line", {"name": name, "value": Phrase.meta_amount(name, int(meta.get(name, 0)))}))
	lines.append(Text.say("new_game.stat_line",
		{"name": Text.say("pc.name"), "value": BattleSetup.starting_xp_for(protagonist)}))
	return lines


func _on_protagonist_chosen(player_id: String) -> void:
	Layout.set_outline_override(Color(0, 0, 0, 0), false)
	if _new_game_panel.closed.is_connected(_on_first_run_closed):
		_new_game_panel.closed.disconnect(_on_first_run_closed)
	if _new_game_panel.closed.is_connected(_on_new_game_dismissed):
		_new_game_panel.closed.disconnect(_on_new_game_dismissed)
	_new_game_panel.close()
	var pressure := _pending_pressure
	_pending_pressure = Difficulty.STANDARD
	var test_start := RunTestStart.row(_test_start_pick) if RunTestStart.offered() else {}
	_test_start_pick = ""
	var chosen_style := UiStyle.chosen()
	var from_city := CityLook.active()   # the new run opens at home: the city's look goes with the old one
	if not GameState.start_new_run(player_id, pressure):
		UiStyle.trying = ""
		return
	if not test_start.is_empty():
		RunTestStart.apply(GameState, test_start)
	else:
		_take_beginner_choice()
	UiStyle.trying = chosen_style
	_adopt_chosen_style()
	SaveManager.autosave()
	if RunBeginner.story_due(GameState):
		SceneChange.to(get_tree(), StageRouting.STORY_SCENE)
		return
	if from_city:
		get_tree().reload_current_scene.call_deferred()
		return
	_build()
	# The new run starts at the Capitol: the picture behind the Office must follow it (a tester's report, 2026-11-25: a new run
	# after one left at the District office still showed that District office, even for another protagonist).
	_apply_office_look()
	_report.text = Text.say("office.new_game_started",
		{"name": DataDB.player.get("name_en", player_id)})


## The new run takes the beginner start the New Game screen showed (a test start begins too late for it).
func _take_beginner_choice() -> void:
	if _beginner_wanted:
		RunBeginner.begin(GameState)
	_beginner_wanted = false
	_beginner_pick = ""


## Backed out of New Game from Administration: the run carries on as it was, in the style it had.
func _on_new_game_dismissed() -> void:
	_new_game_panel.closed.disconnect(_on_new_game_dismissed)
	Layout.set_outline_override(Color(0, 0, 0, 0), false)
	_pending_pressure = Difficulty.STANDARD
	if not UiStyle.trying.is_empty():
		UiStyle.trying = ""
		Layout.apply_ui_style()
		get_tree().reload_current_scene.call_deferred()


## Backed out of the first-run choice: play as the default, and save, so the
## next launch does not ask again from nothing.
func _on_first_run_closed() -> void:
	_new_game_panel.closed.disconnect(_on_first_run_closed)
	Layout.set_outline_override(Color(0, 0, 0, 0), false)
	if GameState.awaiting_new_game:
		var chosen_style := UiStyle.chosen()
		GameState.start_new_run(str(DataDB.player.get("player_id", "")))
		UiStyle.trying = chosen_style
		_adopt_chosen_style()
		_take_beginner_choice()
		SaveManager.autosave()
		if RunBeginner.story_due(GameState):
			SceneChange.to(get_tree(), StageRouting.STORY_SCENE)
			return
		_build()
		_apply_office_look()


## The Marketplace button beside Office Management, and the one panel it
## opens — the held-items grid and the Supplies shop together (2026-09-28,
## Cameron: Supplies moved out of Office Management into this same screen,
## and the button itself renamed from "Inventory"). Added last so it draws
## over everything else, the same reason every code-built panel here is.
func _build_inventory() -> void:
	_inventory_panel = InventoryPanel.new()
	_inventory_panel.name = "InventoryPanel"
	_inventory_panel.context = Items.OFFICE
	_inventory_panel.on_used = func(result: Dictionary) -> void:
		_refresh_resources()
		SaveManager.autosave()
		# A Training Session Coupon starts a free draw: show the card now.
		if bool(result.get("opens_draw", false)):
			_show_card_offer.call_deferred()
		# A dinner or a walking tour starts its own three-screen event.
		if bool(result.get("ok", false)) and not str(result.get("opens_hosted", "")).is_empty():
			_hosted_panel.begin.call_deferred()
		# Any other item with a picture shows it.
		elif bool(result.get("ok", false)) and not str(result.get("image", "")).is_empty():
			_show_gathering.call_deferred(result)
	# Using an item from the Marketplace must reopen the WHOLE Marketplace
	# (grid + Supplies), not narrow back to InventoryPanel's own plain grid
	# view — see reopen's own doc comment.
	_inventory_panel.reopen = _show_marketplace
	add_child(_inventory_panel)

	var button := Button.new()
	button.name = "InventoryButton"
	# The battle screen's Inventory button is white; this one is the Office's
	# Marketplace and takes the party colour (Layout.is_cancel_button()).
	button.set_meta("party_outline", true)
	button.text = Text.say("office.marketplace")
	button.custom_minimum_size = _management_button.custom_minimum_size
	button.size_flags_horizontal = _management_button.size_flags_horizontal
	button.pressed.connect(_open_marketplace)
	var parent := _management_button.get_parent()
	parent.add_child(button)
	parent.move_child(button, _management_button.get_index() + 1)


## The "Your Record" panel. Its button lives in the Reputation and Results
## menu now (_show_reputation_menu), no longer in the Office's own row.
func _build_record() -> void:
	_record_panel = Overlay.new()
	_record_panel.name = "RecordPanel"
	add_child(_record_panel)
	# Election strength and the two awareness meters (2026-10-23, Cameron).
	_election_panel = Overlay.new()
	_election_panel.name = "ElectionPanel"
	add_child(_election_panel)
	# One law's details, opened from the statute book on top of Your Record.
	_law_panel = Overlay.new()
	_law_panel.name = "LawPanel"
	add_child(_law_panel)
	_parties_panel = Overlay.new()
	_parties_panel.name = "PartiesPanel"
	add_child(_parties_panel)
	# Opened from a party's button; added after the list so it draws above it.
	_party_detail_panel = Overlay.new()
	_party_detail_panel.name = "PartyDetailPanel"
	add_child(_party_detail_panel)


## How each of the six parties sees the player (PartyOpinion.gd): the party's
## mood from votes and rewards blended with how its stakeholder organisations
## feel. Every name stands on a wash of its party's official colour (PartyLabel).
func _show_parties() -> void:
	_show_reputation("parties")


## The Parties tab (P13, 2026-11-20): the blurb, then one card per party with its opinion of you and the button that
## opens its allies and rivals.
func _party_cards(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = [_ground_line(Text.say("party_opinion.blurb"), look)]
	for party: Dictionary in DataDB.parties:
		var party_id := str(party.get("party_id", ""))
		var detail := RunParties.party_opinion_detail(GameState, party_id)
		var card := OfficeFrameStyles.card(look)
		card.name = "PartyCard_" + party_id
		var box := card.get_node("Column") as VBoxContainer
		var heading := UiKit.heading(str(party.get("name", party_id)))
		heading.custom_minimum_size.x = 0.0
		PartyLabel.apply(heading, party)
		box.add_child(_with_booster_icon(party_id, heading))
		var opinion := UiKit.line(Text.say("party_opinion.line", {
			"score": detail["opinion"],
			"band": _band_word(str(detail["band"])),
		}))
		opinion.custom_minimum_size.x = 0.0
		box.add_child(opinion)
		var held := int(detail["stakeholder"])
		var breakdown := UiKit.line(Text.say("party_opinion.detail", {
			"direct": detail["direct"],
			"stakeholder": "—" if held == PartyOpinion.NO_SCORE else str(held),
		}), "SmallLabel")
		breakdown.custom_minimum_size.x = 0.0
		box.add_child(breakdown)
		var view := Button.new()
		view.name = "AlliesButton_" + party_id
		view.text = Text.say("party_opinion.view_button")
		view.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
		OfficeFrameStyles.dress_card_button(view, look)
		view.pressed.connect(Haptics.confirm)
		view.pressed.connect(_show_party_detail.bind(party_id))
		box.add_child(view)
		rows.append(card)
	return rows


## The popup behind a party's "See allies and rivals" button: the
## organisations the party counts as friends and as opponents, each with a
## standing bar and a tag for what it is doing to the party's view of you now.
## An ally's bar is the party's own colour; a rival's is white.
func _show_party_detail(party_id: String) -> void:
	var party := {}
	for row: Dictionary in DataDB.parties:
		if str(row.get("party_id", "")) == party_id:
			party = row
	var colour := PartyDisplay.color_for(party)
	var detail := RunParties.party_opinion_detail(GameState, party_id)
	var groups := PartyAllies.groups(detail["contributions"])
	var names := BattleSetup.booster_names()
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []

	# --- the party card (P14b, 2026-11-20): a band in its colour, its seats and leader, and how it sees you
	var head := OfficeFrameStyles.card(look)
	head.name = "PartyHeadCard"
	var head_column := head.get_node("Column") as VBoxContainer
	var band := ColorRect.new()
	band.name = "PartyBand"
	band.color = colour
	band.custom_minimum_size = Vector2(0, 14)
	head_column.add_child(band)
	var leader_id := str(party.get("leader_opp_id", "")) if party.get("leader_opp_id") != null else ""
	var leader := str(DataDB.get_opponent(leader_id).get("name", "")) if not leader_id.is_empty() else ""
	var seats := int(party.get("seats", 0)) if party.get("seats") != null else 0
	head_column.add_child(_with_booster_icon(party_id, UiKit.line(Text.say("party_opinion.seats_line" if not leader.is_empty()
		else "party_opinion.seats_line_no_leader", {"count": seats, "leader": leader}), "HeaderLabel")))
	var opinion := UiKit.line(Text.say("party_opinion.line", {"score": detail["opinion"], "band": _band_word(str(detail["band"]))}))
	head_column.add_child(opinion)
	var held := int(detail["stakeholder"])
	head_column.add_child(UiKit.line(Text.say("party_opinion.detail", {"direct": detail["direct"],
		"stakeholder": "—" if held == PartyOpinion.NO_SCORE else str(held)}), "SmallLabel"))
	rows.append(head)
	rows.append(_ground_line(Text.say("party_opinion.popup_blurb"), look))

	# --- Allies, then Rivals, one card each
	for group in ["allies", "rivals"]:
		var is_ally: bool = group == "allies"
		var card := OfficeFrameStyles.card(look, Text.say(
			"party_opinion.allies_heading" if is_ally else "party_opinion.rivals_heading"))
		card.name = "PartyAllies" if is_ally else "PartyRivals"
		var column := card.get_node("Column") as VBoxContainer
		column.add_child(UiKit.line(Text.say(
			"party_opinion.allies_blurb" if is_ally else "party_opinion.rivals_blurb"), "SmallLabel"))
		if (groups[group] as Array).is_empty():
			column.add_child(UiKit.line(Text.say("party_opinion.none")))
		for entry: Dictionary in groups[group]:
			column.add_child(_ally_row(entry, names, colour if is_ally else look["ink"]))
		rows.append(card)

	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": str(party.get("name", party_id)),
		"subtitle": str(party.get("japanese_name", "")) if party.get("japanese_name") != null else "",
		"chips": [],
		"rows": rows,
	})
	_party_detail_panel.open_frame(frame)
	# Panels draw in the order they were added, and the Parties page was just moved to the front by its menu: put this above it.
	move_child(_party_detail_panel, get_child_count() - 1)


## One organisation in the popup: its name and standing, the favorability tag,
## and a 0-100 bar filled in `fill`.
func _ally_row(entry: Dictionary, names: Dictionary, fill: Color) -> Control:
	var box := UiKit.tight_column()
	box.add_child(UiKit.line(Text.say("party_opinion.standing_line", {
		"name": str(names.get(str(entry["booster_id"]), entry["booster_id"])),
		"standing": int(entry["standing"]),
	})))
	box.add_child(_colour_bar(int(entry["standing"]), fill))
	var tag_text := Text.say("party_opinion.tag_neutral")
	match str(entry["tag"]):
		PartyAllies.IMPROVING: tag_text = Text.say("party_opinion.tag_improving")
		PartyAllies.REDUCING: tag_text = Text.say("party_opinion.tag_reducing")
	var tag := UiKit.line(tag_text, "SmallLabel")
	box.add_child(tag)
	return box


## A 0-100 bar filled in one colour over a faint track, the look shared by the
## allies popup and the Election Strength page.
func _colour_bar(value: float, fill: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 22)
	var fill_box := StyleBoxFlat.new()
	fill_box.bg_color = fill
	bar.add_theme_stylebox_override("fill", fill_box)
	var back_box := StyleBoxFlat.new()
	back_box.bg_color = Color(1, 1, 1, 0.12)
	bar.add_theme_stylebox_override("background", back_box)
	return bar


## Election strength in the standard gold, then every value that feeds it as a
## bar in the colour of the player's own party: the two awareness meters (0-100)
## and each other input as its share of its own maximum. Names only, no numbers.
func _show_election() -> void:
	_show_reputation("election")


## The Election tab: one card with the strength bar and each value that feeds it.
func _election_cards(look: Dictionary) -> Array[Control]:
	var colour := PartyDisplay.color_for(DataDB.get_party(str(DataDB.player.get("party", ""))))
	var card := OfficeFrameStyles.card(look, Text.say("election.title"))
	card.name = "ElectionCard"
	var rows := card.get_node("Column") as VBoxContainer
	var bar_line := UiKit.line(Text.say("election.bar_line"))
	bar_line.custom_minimum_size.x = 0.0
	rows.add_child(bar_line)
	rows.add_child(_colour_bar(GameState.election_strength, CueBanner.EDGE_COLOUR))
	var phase_note := CampaignViews.phase_note()
	if not phase_note.is_empty():
		var note_line := UiKit.line(phase_note, "SmallLabel")
		note_line.name = "ElectionPhaseNote"
		note_line.custom_minimum_size.x = 0.0
		rows.add_child(note_line)

	var names := {
		"district": Text.say("awareness.district"), "national": Text.say("awareness.national"),
		"constituency": Text.say("election.c_constituency"), "organizations": Text.say("election.c_organizations"),
		"war_chest": Text.say("election.c_war_chest"), "capital": Text.say("election.c_capital"),
		"record": Text.say("election.c_record"), "party": Text.say("election.c_party")}
	for part: Dictionary in GameState.election_parts():
		var id := str(part["id"])
		var share := 100.0 * float(part["points"]) / maxf(1.0, float(part["max"]))
		var caption := str(names[id])
		if id == "district" or id == "national":
			share = float(GameState.awareness.get(id, 0))
		var line := UiKit.line(caption)
		line.custom_minimum_size.x = 0.0
		rows.add_child(line)
		rows.add_child(_colour_bar(share, colour))
	var cards: Array[Control] = [card]
	cards.append(StreetViews.race_card(look))   # the five rivals and the player in order (2026-12-26, Cameron), all term long
	if RunCampaign.campaign_office_open(GameState):
		cards.append(CampaignViews.status_card(look))
	return cards


## The word for an opinion band; each is its own Text row so it can be reworded.
func _band_word(band: String) -> String:
	match band:
		"hostile": return Text.say("party_opinion.band_hostile")
		"cold": return Text.say("party_opinion.band_cold")
		"warm": return Text.say("party_opinion.band_warm")
		"allied": return Text.say("party_opinion.band_allied")
	return Text.say("party_opinion.band_neutral")


## Lifetime stats: which bills the influence swing has flipped, clears per
## tier (derived from the level tally at display time rather than kept as a
## third counter), and how many times each level has been cleared.
func _show_record() -> void:
	_show_reputation("overview")


## The Overview tab (P13, 2026-11-20): the Resign box first while it is available, then the four numbers, the biggest
## moves, the parties, the latest law and the levels cleared. Everything the old Your Record page showed is on this
## tab or the Laws tab.
func _overview_cards(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = []
	# Resign sits at the very top, and only while all three standings are far down (Balance "Resign: ..." rows,
	# ResignRules). Cameron, 2026-11-20: it stays in Reputation and Results, as its own box.
	if ResignRules.available(GameState.meta, DataDB.balance):
		rows.append(ReputationView.resign_card(look, ResignScreen.button(_resign), Text.say("resign.hold_hint")))
	var handlers := {"meta_factors": _show_meta_factors, "standing_factors": _show_standing_factors,
		"open_law": _show_law, "tab": _show_reputation}
	var model := ReputationModel.overview({"vote_word": VoteWords.vote_word, "pressure_name": _pressure_name(GameState.difficulty)})
	rows.append_array(ReputationView.overview_cards(model, handlers))
	if not InternationalModel.bar_ids().is_empty():
		rows.insert(rows.size() - 2, InternationalView.link_card(look, _show_international))
	return rows


## The International page (2026-12-24, Cameron): one tab for every country together and one for each country. Opens from Reputation.
func _show_international(tab: String = "all") -> void:
	var look := OfficeFrameStyles.look()
	var tabs: Array = [{"id": "all", "text": Text.say("bars.tab_all")}]
	for bar_id: String in InternationalModel.bar_ids():
		tabs.append({"id": bar_id, "text": str(InternationalModel.bar(bar_id)["country"])})
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("bars.title"),
		"subtitle": Text.say("office.subtitle_jp_international"),
		"chips": [Text.say("office.funds", {"count": int(GameState.meta.get("Funds", 0))}), RunCalendar.calendar_date_text(GameState)],
		"tabs": tabs, "active_tab": tab,
		"rows": InternationalView.overview_cards(look, _show_international) if tab == "all" else InternationalView.detail_cards(look, tab, _trips.flights_card.bind(InternationalModel.region_of(tab))),
	})
	frame.tab_chosen.connect(_show_international)
	_reputation_menu.open_frame(frame)


## The Upkeep tab's buttons (P21 phase A): each buys, then draws the tab again.
func _on_upkeep_hold(key: String) -> void:
	RunCapital.buy_hold(GameState, key)
	_after_upkeep()


func _on_upkeep_bailout() -> void:
	RunCapital.buy_bailout(GameState)
	_after_upkeep()


func _on_upkeep_cap(kind: String) -> void:
	RunCapital.buy_cap_call(GameState, kind)
	_after_upkeep()


func _on_upkeep_trim(card_id: String) -> void:
	RunCapital.trim_deck(GameState, card_id)
	_after_upkeep()


func _after_upkeep() -> void:
	SaveManager.autosave()
	_refresh_resources()
	_refresh_calendar()
	_show_reputation("upkeep")


## The Laws tab: Legislative Work (every bill voted on, each opening its pop-up), then the bills your influence flipped.
func _law_cards(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = []
	var statute := OfficeFrameStyles.card(look, Text.say("office.record_statute_heading"))
	statute.name = "LawsCard"
	var column := statute.get_node("Column") as VBoxContainer
	if GameState.statute_book.is_empty():
		var empty := UiKit.line(Text.say("office.record_statute_empty"))
		empty.custom_minimum_size.x = 0.0
		column.add_child(empty)
	else:
		var hint := UiKit.line(Text.say("record.law_tap_hint"), "SmallLabel")
		hint.custom_minimum_size.x = 0.0
		column.add_child(hint)
		for law: Dictionary in GameState.statute_book:
			var law_id := str(law.get("bill_id", ""))
			var button := UiKit.action_button(Text.say(_law_row_key(law), {
					"name": DataDB.floor_votes.get(law_id, {}).get("bill_name", law_id),
					"yes": law.get("yes", 0), "no": law.get("no", 0), "abstain": law.get("abstain", 0),
					"vote": VoteWords.vote_word(str(law.get("player_vote", ""))),
				}), "", _show_law.bind(law), 100.0)
			button.name = "Law_" + law_id
			OfficeFrameStyles.dress_card_button(button, look)
			column.add_child(button)
	rows.append(statute)
	var flipped := OfficeFrameStyles.card(look, Text.say("office.record_bills_heading"))
	flipped.name = "FlippedCard"
	var flipped_column := flipped.get_node("Column") as VBoxContainer
	if GameState.bills_flipped_by_influence.is_empty():
		var none := UiKit.line(Text.say("office.record_bills_empty"))
		none.custom_minimum_size.x = 0.0
		flipped_column.add_child(none)
	else:
		for bill_id: String in GameState.bills_flipped_by_influence:
			var line := UiKit.line(str(DataDB.floor_votes.get(bill_id, {}).get("bill_name", bill_id)))
			line.custom_minimum_size.x = 0.0
			flipped_column.add_child(line)
	rows.append(flipped)
	return rows


## One law in the statute book as a pop-up (2026-10-15): PASSED or FAILED,
## what it needed (Majority or Supermajority Vote to Pass), the Aye / Nay /
## Abstain count, how the player voted, whether their influence turned it,
## and what it did when voted and at the end of every later level.
## The Legislative Work row text key for one law: a bill voted on in the
## player's absence (a lost or abandoned Act) has its own limited wording.
func _law_row_key(law: Dictionary) -> String:
	var passed := bool(law.get("passed", false))
	if bool(law.get("absent", false)):
		return "office.record_law_absent_passed" if passed else "office.record_law_absent_failed"
	return "office.record_law_passed" if passed else "office.record_law_failed"


func _show_law(law: Dictionary) -> void:
	var bill_id := str(law.get("bill_id", ""))
	var bill: Dictionary = DataDB.floor_votes.get(bill_id, {})
	var passed := bool(law.get("passed", false))
	var rows: Array[Control] = []

	# The PASSED or FAILED marker is the pop-up card's kind tag (P14b, 2026-11-20): green or red, and the word says it too.
	var marker_text := Text.say("record.law_marker_passed" if passed else "record.law_marker_failed")
	var marker_kind := PopupCardStyles.GOOD if passed else PopupCardStyles.ALARM

	# A limited entry (2026-11-12, Cameron): passed or failed, and a note that
	# stakeholders saw the player's absence. No tally and no "you voted" line.
	if bool(law.get("absent", false)):
		rows.append(UiKit.line(Text.say("record.law_absent_note")))
		_law_panel.open_card({"tag": marker_text, "tag_kind": marker_kind, "title": str(bill.get("bill_name", bill_id)), "body": rows})
		move_child(_law_panel, get_child_count() - 1)
		return

	# A bill an organization asked the player to carry (patron step 4): who
	# asked, and what that organization says about how it went (2026-11-05,
	# moved here from a "Bills you carried" section of Your Record).
	var patron_row := PatronLevel.patron_bill(bill_id)
	if not patron_row.is_empty() and str(patron_row.get("organization", "")) != "":
		var org_id := str(patron_row.get("organization", ""))
		var org_name := str(DataDB.get_booster(org_id).get("name_en", org_id))
		rows.append(UiKit.line(Text.say("record.law_carried", {"org": org_name})))
		var story := str(patron_row.get("pass_line" if passed else "fail_line", ""))
		if not story.is_empty():
			rows.append(UiKit.line(story.replace("{org}", org_name).replace("{bill}",
				str(bill.get("bill_name", bill_id))), "SmallLabel"))

	var requirement := str(law.get("requirement", FloorVoteEngine.requirement_of(bill)))
	var totals := {"Yes": int(law.get("yes", 0)), "No": int(law.get("no", 0)),
		"Abstain": int(law.get("abstain", 0))}
	var needed := int(law.get("yes_needed", 0))
	if needed <= 0:   # a law recorded before the requirement was saved
		needed = FloorVoteEngine.yes_needed(totals, requirement,
			Levers.whole("supermajority_percent_of_house"))
	var house: int = totals["Yes"] + totals["No"] + totals["Abstain"]
	rows.append(UiKit.line(Text.say("floor_vote.req_line", {
		"requirement": VoteWords.requirement_label(requirement),
		"needed": needed, "house": house})))
	rows.append(UiKit.line(Text.say("record.law_tally", {
		"yes": totals["Yes"], "no": totals["No"], "abstain": totals["Abstain"]})))
	rows.append(UiKit.line(Text.say("record.law_voted",
		{"vote": VoteWords.vote_word(str(law.get("player_vote", "")))})))
	if bool(law.get("flipped_by_influence", false)):
		rows.append(UiKit.line(Text.say("record.law_flipped")))

	var any_effect := false
	var vote_chips := StanceLines.chip_entries(law.get("vote_effects", {}))
	if not vote_chips.is_empty():
		any_effect = true
		rows.append(UiKit.heading(Text.say("record.law_your_vote")))
		rows.append(OrgChip.row(OrgChip.merged(vote_chips)))
	for timing: Array in [[StatuteBook.ONCE, "record.law_now_passed" if passed else "record.law_now_failed"],
			[StatuteBook.EACH_LEVEL, "record.law_each"]]:
		var lines := _law_effect_lines(bill_id, passed, str(timing[0]))
		var chips := OrgChip.merged(_law_effect_chips(bill_id, passed, str(timing[0]), bool(law.get("amended", false))))
		if lines.is_empty() and chips.is_empty():
			continue
		any_effect = true
		rows.append(UiKit.heading(Text.say(str(timing[1]))))
		if not chips.is_empty():
			rows.append(OrgChip.row(chips))
		for line: String in lines:
			rows.append(UiKit.line(line))
	if not any_effect:
		rows.append(UiKit.line(Text.say("record.law_no_effects")))

	_law_panel.open_card({"tag": marker_text, "tag_kind": marker_kind, "title": str(bill.get("bill_name", bill_id)), "body": rows})
	move_child(_law_panel, get_child_count() - 1)   # above Your Record


## The fixed effects a law's Law Effects rows carry for this outcome and
## timing, as "Reputation +2" style lines (organisations, audiences, meta, XP).
## Party Headquarters and Party Faction follow the player's own party, so they
## are not listed here.
func _law_effect_lines(bill_id: String, passed: bool, timing: String) -> Array[String]:
	var lines: Array[String] = []
	for row: Dictionary in StatuteBook.effects_for(DataDB.law_effects, bill_id, passed, timing):
		var deltas := StatuteBook.meta_deltas(row)
		for name: String in deltas:
			lines.append(_effect_line(name, int(deltas[name])))
		var xp := StatuteBook.xp_delta(row)
		if xp != 0:
			lines.append(_effect_line("XP", xp))
		var fund := StatuteBook.campaign_fund_delta(row)
		if fund != 0:
			lines.append(Text.say("record.effect_line", {"name": Text.say("campaign.office.fund"), "delta": Phrase.meta_amount("Funds", fund, true)}))
	return lines


## The organization and audience-group changes of the same rows, as chip
## entries ({ "id", "delta" }); everything else stays a line above.
func _law_effect_chips(bill_id: String, passed: bool, timing: String, amended: bool) -> Array:
	return StatuteBook.effect_chips(DataDB.law_effects, bill_id, passed, timing, RunAmendment.law_size(amended))


func _effect_line(name: String, delta: int) -> String:
	var shown := Phrase.meta_amount(name, delta, true)
	return Text.say("record.effect_line", {"name": Text.say("pc.name") if name == "XP" else name, "delta": shown})


## The How to Play panel (HowToPlayPanel.gd, shared with the title screen).
## Its button lives in the Administration menu (_show_administration_menu).
func _build_how_to_play() -> void:
	_how_to_play_panel = HowToPlayPanel.attach(self)


## The Appearance and Music panel. Its button lives in the Administration
## menu too.
func _build_cosmetics() -> void:
	_cosmetics_panel = Overlay.new()
	_cosmetics_panel.name = "CosmeticsPanel"
	add_child(_cosmetics_panel)
	# The Characters list and the detail panel for one character (Administration).
	_characters_panel = Overlay.new()
	_characters_panel.name = "CharactersPanel"
	add_child(_characters_panel)
	_character_detail_panel = Overlay.new()
	_character_detail_panel.name = "CharacterDetailPanel"
	add_child(_character_detail_panel)
	_characters = CharacterCodexPanel.new(_characters_panel, _character_detail_panel)
	# The Music tracks list (Administration, 2026-12-20): which background tracks play.
	_music_panel = Overlay.new()
	_music_panel.name = "MusicTracksPanel"
	add_child(_music_panel)
	_music_tracks = MusicTracksPanel.new(_music_panel)
	# Your Statistics (2026-11-25): the run's counts and the Export report button (Administration).
	_statistics_panel = Overlay.new()
	_statistics_panel.name = "StatisticsPanel"
	add_child(_statistics_panel)
	_statistics = StatsPanel.new(_statistics_panel)
	# Credits and Legal (2026-12-30): the page, and the list of the engine's components that opens from it (Administration).
	_credits_panel = Overlay.new()
	_credits_panel.name = "CreditsPanel"
	add_child(_credits_panel)
	var parts_panel := Overlay.new()
	parts_panel.name = "CreditsPartsPanel"
	add_child(parts_panel)
	_credits = CreditsPanel.new(_credits_panel, parts_panel)


## Two intermediary menus (2026-10-06, Cameron) so the Office's button row
## stays short: "Reputation and Results" holds Important Stakeholders and
## Your Record; "Administration" holds Appearance and Music and How to Play.
## Each menu is an ordinary Overlay whose rows are buttons that open the
## panel they always opened. The menu stays open underneath, so Back from
## the panel lands on the menu again. Built in code, no scene edit, except
## that ReputationButton is the scene's old OrganisationsButton, renamed.
func _build_menus() -> void:
	_reputation_menu = Overlay.new()
	_reputation_menu.name = "ReputationMenuPanel"
	add_child(_reputation_menu)

	_administration_menu = Overlay.new()
	_administration_menu.name = "AdministrationMenuPanel"
	add_child(_administration_menu)

	var button := Button.new()
	button.name = "AdministrationButton"
	button.text = Text.say("office.administration")
	button.custom_minimum_size = _reputation_button.custom_minimum_size
	button.size_flags_horizontal = _reputation_button.size_flags_horizontal
	button.pressed.connect(_show_administration_menu)
	var parent := _reputation_button.get_parent()
	parent.add_child(button)
	parent.move_child(button, _reputation_button.get_index() + 1)


func _resign() -> void:
	Haptics.confirm()
	RunLevel.resign_run(GameState)
	SceneChange.to(get_tree(), StageRouting.RESIGN_SCENE)


func _show_reputation_menu() -> void:
	_show_reputation("overview")


## Reputation and Results on the Office frame (P13, 2026-11-20): one screen with tabs (Overview, Stakeholders, Backers,
## Parties, Election, Laws) in place of the old menu of five buttons and the five panels they opened. The tab bodies
## are the old panels' own rows, in cards; Overview is the new summary.
func _show_reputation(tab: String) -> void:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control]
	match tab:
		"stakeholders": rows = _stakeholder_cards(look)
		"backers": rows = _backer_cards(look)
		"parties": rows = _party_cards(look)
		"election": rows = _election_cards(look)
		"laws": rows = _law_cards(look)
		"upkeep": rows = UpkeepViews.cards(look, _on_upkeep_hold, _on_upkeep_bailout, _on_upkeep_cap, _on_upkeep_trim)
		_:
			tab = "overview"
			rows = _overview_cards(look)
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("office.reputation_and_results"),
		"subtitle": Text.say("office.subtitle_jp_reputation"),
		"chips": [Text.say("office.funds", {"count": int(GameState.meta.get("Funds", 0))}),
			Text.say("office.xp", {"count": GameState.xp})],
		"tabs": [
			{"id": "overview", "text": Text.say("record.tab_overview")},
			{"id": "stakeholders", "text": Text.say("record.tab_stakeholders")},
			{"id": "backers", "text": Text.say("office.backing")},
			{"id": "parties", "text": Text.say("office.parties")},
			{"id": "election", "text": Text.say("record.tab_election")},
			{"id": "laws", "text": Text.say("record.tab_laws")},
			{"id": "upkeep", "text": Text.say("upkeep.tab")},
		],
		"active_tab": tab,
		"rows": rows,
	})
	frame.tab_chosen.connect(_show_reputation)
	_reputation_menu.open_frame(frame)


## Campaign Pressure can be raised during a run, never lowered.
func _raise_pressure_button() -> Button:
	var next_tier := _next_pressure_tier()
	var at_top := GameState.difficulty == Difficulty.HARDER
	var button := UiKit.action_button(
		Text.say("admin.raise_pressure", {"name": _pressure_name(next_tier)}),
		Text.say("admin.pressure_top", {"name": _pressure_name(GameState.difficulty)}) if at_top else "",
		func() -> void:
			if GameState.raise_difficulty(next_tier):
				SaveManager.autosave()
				_report.text = Text.say("office.pressure_raised", {"name": _pressure_name(next_tier)})
			_administration_menu.close())
	button.name = "RaisePressureButton"
	button.custom_minimum_size.x = UiKit.LINE_WIDTH
	return button


func _show_administration_menu() -> void:
	# The Office-screens frame (P13, 2026-11-20): the same controls, as grouped rows with their current value beside them.
	# The old row list is replaced by AdministrationModel (what to show) and AdministrationView (how it is drawn).
	var at_top := GameState.difficulty == Difficulty.HARDER
	var actions := {
		"redraw": _show_administration_menu,
		"open_cosmetics": _open_over.bind(_show_cosmetics, _cosmetics_panel),
		"open_how_to_play": _open_over.bind(HowToPlayPanel.open.bind(_how_to_play_panel), _how_to_play_panel),
		"open_characters": _open_over.bind(_characters.open, _characters_panel),
		"open_music_tracks": _open_over.bind(_music_tracks.open, _music_panel),
		"open_statistics": _open_over.bind(_statistics.open, _statistics_panel),
		"open_credits": _open_over.bind(_credits.open, _credits_panel),
		"load_main": _confirm_backup_action.bind("main"),
		"load_second": _confirm_backup_action.bind("second"),
		"backup_undo": _confirm_backup_action.bind("undo"),
		# Starting over lives here, not in Office Management (Cameron, 2026-10-11). The menu closes first so it is not
		# left open under the warning and the New Game screens.
		"new_game": func() -> void:
			_administration_menu.close()
			_confirm_new_game(),
		"pressure": {
			"title": Text.say("new_game.pressure_heading"),
			"now": Text.say("admin.pressure_now", {"name": _pressure_name(GameState.difficulty)}),
			"blurb": _pressure_blurb(GameState.difficulty if at_top else _next_pressure_tier()),
			"button": _raise_pressure_button(),
		},
	}
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("office.administration"),
		"subtitle": Text.say("office.subtitle_jp_administration"),
		# Cameron (2026-11-20): the mockup's "Saved" chip is always shown, as every button press saves.
		"chips": [Text.say("save.saved")],
		"rows": AdministrationView.cards(AdministrationModel.build(actions)),
	})
	_administration_menu.open_frame(frame)


## Runs `opener` (which opens `panel`) and then brings `panel` to the front. Panels are drawn in the order they were
## added, and the menus were added after some of them, so without this the menu would sit on top of the very panel it
## just opened (what _menu_button does for the other menus).
func _open_over(opener: Callable, panel: Overlay) -> void:
	opener.call()
	move_child(panel, get_child_count() - 1)


## The tier the Raise Political Pressure button would go to.
func _next_pressure_tier() -> String:
	return Difficulty.HARDER if GameState.difficulty == Difficulty.STANDARD else Difficulty.STANDARD


## "2026.10.15 14:32 · Last level cleared: ... · Inventory: 3 items · XP: 340 · Funds: 80,000".
func _summary_label(summary: Dictionary) -> String:
	if summary.is_empty():
		return Text.say("office.backup_none")
	var level_id := str(summary.get("level_id", ""))
	var level := (str(DataDB.get_level(level_id).get("description", level_id))
		if not level_id.is_empty() else Text.say("office.backup_no_level"))
	return Text.say("office.backup_label", {
		"when": AdministrationModel.stamp_text(str(summary.get("when", ""))) if not str(summary.get("when", "")).is_empty()
			else Text.say("office.backup_current_when"),
		"level": level,
		"items": Text.say("office.backup_items", {"count": int(summary.get("items", 0))}),
		"xp": int(summary.get("xp", 0)),
		"funds": Phrase.meta_amount("Funds", int(summary.get("funds", 0)))})


## The run being played right now, summarised the same way.
func _current_summary() -> Dictionary:
	var summary := SaveSummary.of(GameState.to_save())
	summary["when"] = ""
	return summary


## "main", "second" and "undo" each ask first, showing what would be lost; the answer comes back through _on_backup_confirmed().
func _confirm_backup_action(kind: String) -> void:
	_backup_action = kind
	match kind:
		"undo":
			_new_game_panel.ask(Text.say("office.backup_undo"),
				[UiKit.line(Text.say("office.backup_undo_warning", {
					"saved": _summary_label(SaveManager.summary_of(SaveManager.UNDO_PATH))}))],
				Text.say("office.backup_undo_confirm"), _on_backup_confirmed)
		_:
			var main := kind == "main"
			var saved := SaveManager.summary_of(SaveManager.save_path if main else SaveManager.second_path())
			_new_game_panel.ask(Text.say("office.slot_load_main" if main else "office.slot_load_second"),
				[UiKit.line(Text.say("office.backup_compare", {
					"backup": _summary_label(saved),
					"current": _summary_label(_current_summary())}))],
				Text.say("office.backup_restore_confirm"), _on_backup_confirmed)


func _on_backup_confirmed() -> void:
	var loaded := false
	match _backup_action:
		"main":
			loaded = SaveManager.restore_main()
		"second":
			loaded = SaveManager.restore_second()
		"undo":
			loaded = SaveManager.restore_undo()
	if loaded:
		get_tree().reload_current_scene.call_deferred()


## Purely decorative — an outfit, an Office background, and music. A
## package (data/cosmetic_packages.json) is the PURCHASE unit; each of its
## three slots (Outfit / Office Background / Music) is equipped
## independently from anything owned, per CosmeticPieces.gd.
func _show_cosmetics() -> void:
	# Appearance and Music on the shared frame (P14b, 2026-11-20): one card for each package still to buy, then one card for each
	# slot with its owned options, the equipped one filled.
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = [_ground_line(Text.say("office.cosmetics_blurb"), look)]

	for package: Dictionary in DataDB.cosmetic_packages:
		# An Office style is unlocked on the Marketplace's Office styles tab only; this panel switches
		# between the ones you own (review of P9, finding 6).
		if CosmeticPieces.has_piece(package, CosmeticPieces.UI_STYLE):
			continue
		if not GameState.owned_cosmetic_packages.has(str(package.get("package_id", ""))):
			var package_card := OfficeFrameStyles.card(look)
			package_card.name = "CosmeticCard_" + str(package.get("package_id", ""))
			var package_row := _cosmetic_package_row(package)
			package_card.get_node("Column").add_child(package_row)
			for button: Node in package_row.find_children("*", "Button", true, false):
				_dress_option_button(button as Button, look)
			rows.append(package_card)

	if not GameState.owned_cosmetic_packages.is_empty():
		for slot: String in CosmeticPieces.SLOTS:
			if not _owns_any_piece_for(slot):
				continue
			var slot_card := OfficeFrameStyles.card(look, _cosmetics_slot_label(slot))
			slot_card.name = "CosmeticSlotCard_" + slot
			var slot_row := _cosmetics_slot_row(slot)
			slot_card.get_node("Column").add_child(slot_row)
			for button: Node in slot_row.get_children():
				_dress_option_button(button as Button, look)
			rows.append(slot_card)

	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("office.cosmetics"),
		"subtitle": "",
		"chips": [Text.say("office.funds", {"count": int(GameState.meta.get("Funds", 0))}), Text.say("office.xp", {"count": GameState.xp})],
		"rows": rows,
	})
	_cosmetics_panel.open_frame(frame)


## An option button of a card: outlined in the card's ink; the equipped one (disabled, with its name and "Equipped") is filled.
func _dress_option_button(button: Button, look: Dictionary) -> void:
	if button == null:
		return
	if button.disabled and button.text.contains(Text.say("office.cosmetics_active")):
		ConversationStyles.dress_button(button, look, true)
		button.add_theme_stylebox_override("disabled", button.get_theme_stylebox("normal"))
		button.add_theme_color_override("font_disabled_color", look["on_accent"])
		button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
		return
	_dress_profile_button(button, look)


func _cosmetic_package_row(package: Dictionary) -> Control:
	var package_id := str(package.get("package_id", ""))
	var row := HBoxContainer.new()
	row.name = "Cosmetic_" + package_id
	row.add_theme_constant_override("separation", 16)

	var icon := TextureRect.new()
	icon.texture = ArtLoader.item_icon(CosmeticPieces.field(package, "icon"))
	icon.custom_minimum_size = Vector2(120, 120)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)

	var box := UiKit.tight_column()
	row.add_child(box)

	var name := CosmeticPieces.field(package, "name_en")
	if name.is_empty():
		name = package_id
	var title := UiKit.line(Text.say("shop.item_title", {"name": name, "price": _price_text(package)}))
	title.custom_minimum_size = Vector2(620, 0)
	box.add_child(title)
	var description := UiKit.line(CosmeticPieces.field(package, "description"), "SmallLabel")
	description.custom_minimum_size = Vector2(620, 0)
	box.add_child(description)

	var refusal := CosmeticPieces.buy_refusal(package, GameState.owned_cosmetic_packages,
		GameState.xp, int(GameState.meta.get("Funds", 0)), Text.phrase())
	box.add_child(UiKit.action_button(Text.say("shop.buy"), refusal, _on_buy_cosmetic_package.bind(package_id)))

	return row


func _on_buy_cosmetic_package(package_id: String) -> void:
	var refusal := RunPurchases.buy_cosmetic_package(GameState, package_id)
	if refusal.is_empty():
		SaveManager.autosave()
		_refresh_resources()
	_show_cosmetics()


## True when at least one owned package has a piece for this slot — a slot
## with nothing owned for it yet stays off the Equip list entirely.
func _owns_any_piece_for(slot: String) -> bool:
	for package_id: String in GameState.owned_cosmetic_packages:
		if CosmeticPieces.has_piece(DataDB.get_cosmetic_package(package_id), slot):
			return true
	return false


func _cosmetics_slot_label(slot: String) -> String:
	match slot:
		CosmeticPieces.OUTFIT: return Text.say("office.cosmetics_slot_outfit")
		CosmeticPieces.BACKGROUND: return Text.say("office.cosmetics_slot_background")
		CosmeticPieces.MUSIC: return Text.say("office.cosmetics_slot_music")
		CosmeticPieces.DINING: return Text.say("office.cosmetics_slot_dining")
		CosmeticPieces.TOUR: return Text.say("office.cosmetics_slot_tour")
		CosmeticPieces.CALENDAR: return Text.say("office.cosmetics_slot_calendar")
		CosmeticPieces.UI_STYLE: return Text.say("office.cosmetics_slot_ui_style")
	return slot


## One row of buttons for a slot: Default, then every owned package with a
## piece for it, in the order they were bought. The active one shows its
## own name with "— Equipped" and is disabled rather than losing its name
## to a generic refusal string (UiKit.action_button's usual "greyed-out
## reason" shape would otherwise replace "Neon Ambition" with "Equipped").
func _cosmetics_slot_row(slot: String) -> Control:
	# A column, not a row: with many owned packages (or long names) a row
	# squeezed every button to a sliver that wrapped one letter per line.
	var row := VBoxContainer.new()
	row.name = "CosmeticSlot_" + slot
	row.add_theme_constant_override("separation", 12)

	var active := str(GameState.active_cosmetics.get(slot, ""))
	row.add_child(_cosmetics_equip_button(
		Text.say("office.cosmetics_default"), active.is_empty(), slot, ""))

	for package_id: String in GameState.owned_cosmetic_packages:
		var package := DataDB.get_cosmetic_package(package_id)
		if not CosmeticPieces.has_piece(package, slot):
			continue
		var name := CosmeticPieces.field(package, "name_en")
		if name.is_empty():
			name = package_id
		row.add_child(_cosmetics_equip_button(name, active == package_id, slot, package_id))

	return row


func _cosmetics_equip_button(label: String, is_active: bool, slot: String, package_id: String) -> Button:
	if is_active:
		var active_button := Button.new()
		active_button.custom_minimum_size = Vector2(0, 90)
		active_button.text = "%s — %s" % [label, Text.say("office.cosmetics_active")]
		active_button.disabled = true
		return active_button
	return UiKit.action_button(label, "", _on_equip_cosmetic.bind(slot, package_id))


func _on_equip_cosmetic(slot: String, package_id: String) -> void:
	RunPurchases.equip_cosmetic(GameState, slot, package_id)
	SaveManager.autosave()
	# PlaceholderArt only re-reads its art on its OWN property setters, and
	# nothing else here ever re-sets _background's — without this, equipping
	# a new Office Background left the old picture showing behind the
	# Cosmetics panel until the player left and came back (2026-09-28,
	# caught by a throwaway driver, not by eye: the data path was already
	# correct, only the live node never got told to look again).
	if slot == CosmeticPieces.BACKGROUND:
		_background.art_id = _background.art_id
	# Same for the protagonist's own picture: an outfit only shows up once the
	# portrait is told to look again (2026-10-05, Cameron: "Workplace Casual"
	# only appeared after starting a level).
	if slot == CosmeticPieces.OUTFIT and _portrait is PlaceholderArt:
		var art := _portrait as PlaceholderArt
		art.art_id = art.art_id
	# The calendar square and the Office music read the equipped package only
	# when asked, so they are asked again now (2026-10-27, Cameron: a new
	# calendar only appeared after starting a level).
	if slot == CosmeticPieces.CALENDAR:
		_refresh_calendar()
	if slot == CosmeticPieces.MUSIC:
		Audio.play_music("music_office")
	if slot == CosmeticPieces.UI_STYLE:
		Layout.apply_ui_style()
		get_tree().reload_current_scene.call_deferred()
		return
	_show_cosmetics()


## The Marketplace (2026-09-28, Cameron: Supplies moved out of Office
## Management, folded in here, beside what you already own). Reordered
## 2026-09-29, Cameron, after seeing it on screen: the panel now opens on
## "Supplies" (its blurb, then what you currently hold — InventoryPanel.
## inventory_rows(), the same rows show_inventory() would open alone, whose
## own "appear here" wording is about Supplies purchases landing in your
## inventory, not about the Marketplace heading below it), THEN a
## "Marketplace" heading introduces your XP/Funds and the buyable Supplies
## rows — each row the item's icon, name and price, what it does, and Buy,
## or, once its Purchase Limit for this level is reached, a greyed-out
## "Out of Stock". One screen, one panel (_inventory_panel itself), so
## tapping a held item still drills into its own detail view exactly as it
## always has.
func _show_marketplace() -> void:
	# Drawn again on the same tab (after an item's detail view, a style bought): keep the place the player had scrolled to. A new tab, or the
	# Market opened from its button, starts at the top.
	var keep_scroll := 0
	if _market_tab == _market_drawn_tab:
		keep_scroll = _market_scroll_memory
		if _inventory_panel.visible and _inventory_panel.has_frame():
			var old_scroll := _inventory_panel.find_child("FrameScroll", true, false) as ScrollContainer
			if old_scroll != null:
				keep_scroll = old_scroll.scroll_vertical
	# The Office frame (P13, 2026-11-20): chips for Funds against the limit and XP, the same three tabs (Cameron,
	# 2026-10-31), a "You have" card, and one card of the same shape for every item on offer. The old row builder is
	# replaced by MarketModel (what to show) and MarketView (how it is drawn); buying is unchanged.
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	if _market_tab == STYLES_TAB:
		rows.append_array(_style_cards(look))
	else:
		# At the Funds limit (or above it), say what the limit does (panel P4, item 3; Cameron's wording).
		if _market_wants_limit_note():
			rows.append(_market_limit_card(look))
		_market_search = ListSearch.make(_market_query)
		_market_search.query_changed.connect(_on_market_query)
		rows.append(_market_search)
		rows.append(_ground_line(Text.say("shop.supplies_blurb" if _market_tab == Items.PERSONAL else "shop.office_blurb"), look))
		rows.append(MarketView.held_card(look, _inventory_panel.inventory_rows(_market_tab)))
		_market_sigs = {}
		for item: Dictionary in MarketModel.items(_market_tab, {"price_text": _price_text}):
			_market_sigs[str(item["item_id"])] = var_to_str(item)
			rows.append(_market_card(look, item))
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("office.marketplace"),
		"subtitle": Text.say("office.subtitle_jp_marketplace"),
		"chips": MarketModel.chips(),
		# The tabs keep their old node names, so a click test (and anything else) finds them as before.
		"tabs": [
			{"id": Items.PERSONAL, "node": "PersonalTab", "text": Text.say("shop.tab_personal")},
			{"id": Items.OFFICE_INVENTORY, "node": "OfficeTab", "text": Text.say("shop.tab_office")},
			{"id": STYLES_TAB, "node": "StylesTab", "text": Text.say("shop.tab_styles")},
		],
		"active_tab": _market_tab,
		"rows": rows,
	})
	frame.tab_chosen.connect(_on_market_tab)
	frame.scrolled.connect(_on_market_scrolled)
	if _market_tab != STYLES_TAB:
		_market_search.bind([frame.body()])
	_inventory_panel.open_frame(frame)
	_market_drawn_tab = _market_tab
	frame.restore_scroll(keep_scroll)


## Where the Market was last scrolled to, kept for when it is drawn again on the same tab (an item's detail view takes the screen).
var _market_scroll_memory := 0
## What each item card was drawn from (the item's data as text), so a purchase redraws only the cards that changed.
var _market_sigs: Dictionary = {}


func _on_market_scrolled(value: int) -> void:
	_market_scroll_memory = value


## What was typed in the Market's search box, kept while the Market is drawn again on the same tab (an item's detail view).
var _market_query := ""
var _market_search: ListSearch


func _on_market_query(text: String) -> void:
	_market_query = text


## One item's card, carrying the words the search box looks through (its name and what it does).
func _market_card(look: Dictionary, item: Dictionary) -> Control:
	var card := MarketView.item_card(look, item, _on_buy_item)
	card.set_meta(ListSearch.TEXT_META, "%s %s" % [item.get("name", ""), item.get("description", "")])
	return card


## The Market button: it opens at the top.
func _open_marketplace() -> void:
	_market_query = ""
	_market_drawn_tab = ""
	_market_scroll_memory = 0
	_show_marketplace()


## At the Funds limit (or above it) the Market says what the limit does (panel P4, item 3; Cameron's wording).
func _market_wants_limit_note() -> bool:
	return int(GameState.meta.get("Funds", 0)) >= RunMeta.funds_limit(GameState)


func _market_limit_card(look: Dictionary) -> Control:
	var note_card := OfficeFrameStyles.card(look)
	note_card.name = "MarketLimitCard"
	var limit_note := UiKit.line(Text.say("shop.funds_limit_note"), "SmallLabel")
	limit_note.name = "MarketLimitNote"
	limit_note.custom_minimum_size.x = 0.0
	note_card.get_node("Column").add_child(limit_note)
	return note_card


## What a purchase changes, changed where it stands: the Funds and XP chips, the Funds-limit note if it should now show or go, the "You have"
## card, and only the item cards whose data changed (a refusal appearing, Out of Stock). The screen, its scroll box and every other card
## stay as they are, so nothing is rebuilt and nothing jumps. False when the Market is not showing the same tab (or anything is missing):
## the caller draws it again.
func _update_marketplace_in_place() -> bool:
	if not _inventory_panel.visible or not _inventory_panel.has_frame() or _market_tab != _market_drawn_tab or _market_tab == STYLES_TAB:
		return false
	var frame := _inventory_panel.current_frame()
	if frame == null:
		return false
	var held := frame.row_named("MarketHeld")
	if held == null:
		return false
	var look := OfficeFrameStyles.look()
	var cards: Array[Control] = []
	var items := MarketModel.items(_market_tab, {"price_text": _price_text})
	for item: Dictionary in items:
		var card := frame.row_named("Supply_" + str(item["item_id"]))
		if card == null:
			return false
		cards.append(card)
	frame.set_chips(MarketModel.chips())
	var note := frame.row_named("MarketLimitCard")
	if _market_wants_limit_note() and note == null:
		frame.insert_row(_market_limit_card(look), 0)
	elif not _market_wants_limit_note() and note != null:
		frame.remove_row(note)
	frame.replace_row(held, MarketView.held_card(look, _inventory_panel.inventory_rows(_market_tab)))
	for index in items.size():
		var item: Dictionary = items[index]
		var item_id := str(item["item_id"])
		var sig := var_to_str(item)
		if str(_market_sigs.get(item_id, "")) != sig:
			frame.replace_row(cards[index], _market_card(look, item))
			_market_sigs[item_id] = sig
	if _market_search != null and is_instance_valid(_market_search):
		_market_search.apply()
	return true


## After a purchase: update the Market where it stands, or draw it again when that is not possible.
func _refresh_marketplace() -> void:
	if not _update_marketplace_in_place():
		_show_marketplace()


## The Marketplace's third tab (P9, 2026-11-17): one card per UI style with its state, and a
## button that unlocks (a refusal says why) or switches to it. Uses CosmeticPieces' own rules.
const STYLES_TAB := "Styles"


func _style_cards(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = []
	rows.append(_ground_line(Text.say("shop.styles_blurb"), look))
	if CityLook.abroad():
		var locked := _ground_line(Text.say("city.look_locked", {"city": str(RunTrips.region_here(GameState).get("city", ""))}), look)
		locked.name = "CityLookNote"
		rows.append(locked)
	for style: String in UiStyles.ALL:
		rows.append(_style_card(style, look))
	# The cities' looks (2026-12-27, Cameron): earned at the top of a country's bar, never sold. Earning one is a surprise: only the
	# looks the player has are listed, and nothing says that there are others.
	var earned := UiStyles.city_styles(RunPurchases.owned_packages(GameState))
	if not earned.is_empty():
		rows.append(_ground_line(Text.say("shop.styles_city_blurb"), look))
	for style: String in earned:
		rows.append(_style_card(style, look))
	var footer := _ground_line(Text.say("shop.style_footer"), look)
	rows.append(footer)
	return rows


## One style: its picture, its icon and name, what it is, and its state: in use, a button to use it, or its price.
func _style_card(style: String, look: Dictionary) -> Control:
	var package := UiStyles.package_for(style, DataDB.cosmetic_packages)
	var package_id := str(package.get("package_id", ""))
	var frame_card := OfficeFrameStyles.card(look)
	var card := VBoxContainer.new()
	card.name = "StyleCard_" + style
	card.add_theme_constant_override("separation", 8)
	frame_card.get_node("Column").add_child(card)
	card.add_child(_style_swatch(style))
	card.add_child(_style_title(style, package))
	var desc := UiKit.line(CosmeticPieces.field(package, "description"), "SmallLabel")
	desc.custom_minimum_size.x = 0.0
	card.add_child(desc)
	if style == UiStyle.equipped():
		var state := UiKit.line(Text.say("shop.style_in_use"))
		state.name = "StyleState_" + style
		state.custom_minimum_size.x = 0.0
		card.add_child(state)
		return frame_card
	var button: Button
	if GameState.owned_cosmetic_packages.has(package_id):
		button = UiKit.action_button(Text.say("shop.style_use"), "", _on_use_style.bind(package_id))
		button.name = "StyleUse_" + style
		OfficeFrameStyles.dress_card_button(button, look)
	else:
		var refusal := CosmeticPieces.buy_refusal(package, GameState.owned_cosmetic_packages, GameState.xp, int(GameState.meta.get("Funds", 0)), Text.phrase())
		button = UiKit.action_button(Text.say("shop.style_unlock", {"price": _price_text(package)}), refusal, _on_buy_style.bind(package_id))
		button.name = "StyleUnlock_" + style
		OfficeFrameStyles.dress_card_button(button, look, refusal.is_empty())
	button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	card.add_child(button)
	return frame_card


## The style's icon (assets/icons/, by its package) beside its name.
func _style_title(style: String, package: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var icon := TextureRect.new()
	icon.name = "StyleIcon_" + style
	icon.texture = ArtLoader.item_icon(CosmeticPieces.field(package, "icon"))
	icon.custom_minimum_size = Vector2(96, 96)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)
	var heading := UiKit.heading(CosmeticPieces.field(package, "name_en"))
	heading.custom_minimum_size.x = 0.0
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(heading)
	return row


## The style's preview: a screenshot of the Office in that style, or, when none is drawn, a strip of
## its own colours (ground, plate, accent, ink).
func _style_swatch(style: String) -> Control:
	var shot := UiStyle.preview(style)
	if shot != null:
		var picture := TextureRect.new()
		picture.name = "StylePreview_" + style
		picture.texture = shot
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(0, 560)
		return picture
	var strip := HBoxContainer.new()
	strip.name = "StyleSwatch_" + style
	strip.add_theme_constant_override("separation", 0)
	var idx := UiStyle.idx()
	for colour: Color in [UiStyles.ground_colour(idx, style), UiStyles.plate_colour(idx, style),
			UiStyles.colour(idx, style, "accent", UiStyles.colour(idx, style, "gold", UiStyles.colour(idx, style, "indigo"))),
			UiStyles.plate_ink(idx, style)]:
		var block := ColorRect.new()
		block.color = colour
		block.custom_minimum_size = Vector2(0, 70)
		block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		strip.add_child(block)
	return strip


func _on_buy_style(package_id: String) -> void:
	var refusal := RunPurchases.buy_cosmetic_package(GameState, package_id)
	if refusal.is_empty():
		SaveManager.autosave()
		_refresh_resources()
	_show_marketplace()


## Switches style ("" = Living Office). The look is read as a screen builds, so the Office is
## rebuilt from the saved run: nothing in the save changes but the equipped slot.
func _on_use_style(package_id: String) -> void:
	RunPurchases.equip_cosmetic(GameState, CosmeticPieces.UI_STYLE, package_id)
	SaveManager.autosave()
	Layout.apply_ui_style()
	get_tree().reload_current_scene.call_deferred()


## Two fingers held for two seconds (LookHoldWatcher): the next look the player owns, in the order Living Office, Broadcast, Woodblock and
## round again. The Office is rebuilt in it the way the Marketplace's Use button does. Returns the words to flash.
func cycle_look() -> String:
	if GameState.awaiting_new_game or not UiStyle.trying.is_empty():
		return Text.say("look.office_only")
	if CityLook.abroad():
		return Text.say("city.look_locked", {"city": str(RunTrips.region_here(GameState).get("city", ""))})
	var owned := UiStyles.owned_styles(GameState.owned_cosmetic_packages, DataDB.get_cosmetic_package)
	var next := UiStyles.next_style(UiStyle.equipped(), owned)
	if next.is_empty():
		return Text.say("look.only_one")
	var package := _style_package(next)
	_on_use_style(str(package.get("package_id", "")))
	return Text.say("look.changed", {"name": CosmeticPieces.field(package, "name_en")})


## A Marketplace tab button: rebuild the page for that tab.
func _on_market_tab(tab: String) -> void:
	_market_tab = tab
	_market_query = ""
	_show_marketplace()


## "40 XP", "10000 Yen", both joined, or "Free".
func _price_text(item: Dictionary) -> String:
	var price := Items.costs(item)
	var parts: Array[String] = []
	if int(price["XP"]) > 0:
		parts.append(Text.say("shop.item_price_xp", {"count": price["XP"]}))
	if int(price["Funds"]) > 0:
		parts.append(Text.say("shop.item_price_yen", {"count": price["Funds"]}))
	if RunStaffDay.is_staff_slot_item(GameState, item):
		parts.append(Text.say("shop.item_price_reputation",
			{"count": Levers.whole("staff_slots_reputation_cost")}))
	var text := Text.say("shop.item_free") if parts.is_empty() else " + ".join(parts)
	if ItemUses.full_uses(item) > 1:
		text += " · " + Text.say("shop.item_uses", {"count": ItemUses.full_uses(item)})
	return text


## Three kinds of Supplies item (level_tier/unlocks_recruitment_tier/
## funds_cap_increase; today SH09-SH11, SH12 and SH13) take effect the
## moment they are bought instead of going into the inventory to be Used
## later like every other item here — Cameron, 2026-09-26: they never had
## anywhere to apply their effect (Use In Office/Stage both blank), and
## their own Description already says as much ("takes effect immediately").
## Checked off the item's own data, never its ID, the same rule as every
## other branch in this screen.
func _on_buy_item(item_id: String) -> void:
	var item := DataDB.get_shop_item(item_id)
	if item.get("level_tier") != null:
		_report_purchase_result(RunInventory.buy_random_level(GameState, item_id))
		return
	if Items.is_yes(item.get("unlocks_recruitment_tier")):
		_report_purchase_result(RunInventory.buy_staff_recruitment_tier(GameState, item_id))
		return
	if item.get("funds_cap_increase") != null:
		_report_purchase_result(RunInventory.buy_funds_cap(GameState, item_id))
		return
	if item.get("deck_size_increase") != null:
		_report_purchase_result(RunInventory.buy_deck_expansion(GameState, item_id))
		return
	if RunStaffDay.is_staff_slot_item(GameState, item):
		_report_purchase_result(RunStaffDay.buy_staff_slots(GameState, item_id))
		return

	var refusal := RunInventory.buy_shop_item(GameState, item_id)
	if refusal.is_empty():
		_report.text = Text.say("shop.item_bought",
			{"name": DataDB.get_shop_item(item_id).get("name", item_id)})
	_after_spending(refusal, _refresh_marketplace)


## Shared by every "takes effect on purchase" branch above: { "ok", "message" }.
func _report_purchase_result(result: Dictionary) -> void:
	var message := str(result.get("message", ""))
	if result.get("ok", false):
		_report.text = message
		_after_spending("", _refresh_marketplace)
	else:
		_after_spending(message, _refresh_marketplace)


## A Rhetoric Training offer: the card itself, front then back, with Learn
## it (its price) and Pass — Cameron, 2026-09-25: the same two views a tap on
## a card in a battle shows (CardView for the front, CardBackView for the
## full printed text), stacked vertically here rather than a tap swapping
## one for the other, since the pop-up has nothing else competing for the
## screen. 2026-09-27: shown BEFORE paying rather than after — Pass closes
## it and nothing is spent. Both views read straight off the card's own ID,
## so real art and real text show the moment they exist.
func _show_card_offer() -> void:
	var draw := GameState.card_draw
	var card := DataDB.get_card(str(draw.get("card_id", "")))
	if card.is_empty():
		return

	# Both faces are stacked at the largest size that lets the whole pop-up
	# (heading, counter, two cards and two buttons) fit the screen with no
	# scrolling (Cameron, 2026-10-29; it was a fixed 2x and ran off the bottom).
	var faces := _card_faces(card, CARD_OFFER_CHROME)

	# "2/3": which look of the draw this is (rules.json card_training_looks).
	var counter := UiKit.line(Text.say("rhetoric.counter", {
		"number": int(draw.get("look", 1)), "total": RunInventory.card_training_looks(GameState)}), "HeaderLabel")
	counter.name = "LookCounter"
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# A pop-up card (P14b, 2026-11-20): "Your coach suggests" and the counter in the header, the card's two faces in the body,
	# and at the foot Pass (only while it is not the draw's last look) above Learn it, which the card always places last.
	var rows: Array[Control] = [counter]   # "2/3": which look of the draw this is
	rows.append_array(faces)
	var foot: Array[Control] = []
	if RunInventory.can_pass_offered_card(GameState):
		var pass_button := Button.new()
		pass_button.name = "Pass"
		pass_button.text = Text.say("rhetoric.pass")
		pass_button.custom_minimum_size = Vector2(0, 110)
		pass_button.pressed.connect(_on_pass_card)
		foot.append(pass_button)
	_card_reveal_panel.open_card({"tag": Text.say("rhetoric.offer_title"), "body": rows, "buttons": foot},
		Text.say("rhetoric.learn", {"price": _offer_price_text(
			DataDB.get_shop_item(str(draw.get("item_id", ""))))}))


## The price on Learn it: "Free" for a coupon's draw (it is never charged), else the item's price.
func _offer_price_text(item: Dictionary) -> String:
	if RunInventory.draw_is_free(GameState, item):
		return Text.say("shop.item_free")
	return _price_text(item)


## How much of the screen's height the card pop-ups spend on everything that
## is not a card: margins, heading, counter, buttons and the gaps between them.
const CARD_OFFER_CHROME := 700.0
const CARD_LOOK_CHROME := 470.0
const CARD_SCALE_MAX := 2.0
const CARD_SCALE_MIN := 1.0


## The card's front and back, one above the other, scaled so the pair fits the
## screen's height once `chrome` pixels are set aside for everything else.
## The front is a fixed-size card, so it is scaled inside a box of the scaled
## size; the back lays its text out from its own size. Both read straight off
## the card's own ID, so real art and real text show the moment they exist.
func _card_faces(card: Dictionary, chrome: float) -> Array[Control]:
	var available := get_viewport_rect().size.y - chrome
	var scale_up := clampf(available / (2.0 * CardView.HEIGHT), CARD_SCALE_MIN, CARD_SCALE_MAX)
	var front := CardView.new()
	front.show_card(card)
	front.disabled = true   # a preview, not a hand — tapping it does nothing
	front.scale = Vector2(scale_up, scale_up)
	var front_box := Control.new()
	front_box.custom_minimum_size = Vector2(CardView.WIDTH, CardView.HEIGHT) * scale_up
	front_box.add_child(front)
	var front_frame := CenterContainer.new()
	front_frame.add_child(front_box)

	# Sized to match the front's own height, so the pair reads as one card
	# shown both sides rather than a small card under a much bigger one.
	var back := CardBackView.new()
	back.custom_minimum_size = Vector2(CardView.HEIGHT * CardBackView.ASPECT, CardView.HEIGHT) * scale_up
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	# No battle room to describe an effect "here" or narrate — just the card
	# as printed, the same as looking at it in the deck screen.
	back.show_card(card, "")
	var back_frame := CenterContainer.new()
	back_frame.add_child(back)
	return [front_frame, back_frame]


## The deck screen's View button: the card's front and back in a pop-up that
## closes with Back, leaving the deck as it was.
func _show_card_look(card_id: String) -> void:
	var card := DataDB.get_card(card_id)
	if card.is_empty():
		return
	var rows: Array[Control] = []
	# The Japanese name sits beside the English one as a muted line (Standard 6).
	var japanese := UiKit.jp(card) if card.get("name_jp") != null else ""
	if not japanese.is_empty():
		rows.append(UiKit.line(japanese, "SmallLabel"))
	rows.append_array(_card_faces(card, CARD_LOOK_CHROME))
	_card_look_panel.open_card({"title": str(card.get("name_en", card_id)), "body": rows})


## The deck: which of the cards you own are going in.
##
## A fixed size, so unlocking a card means leaving another out. Without that
## constraint an unlock would be a free upgrade and the screen would have
## nothing to decide.
func _show_deck() -> void:
	_draft_deck = GameState.deck.duplicate()
	_show_management_tab("deck")


func _build_deck_screen() -> void:
	_show_management_tab("deck")


## Why the deck being built cannot be taken in, or "".
func _deck_refusal() -> String:
	return Ledger.deck_refusal(_draft_deck, GameState.owned_cards, RunInventory.deck_balance(GameState), Text.phrase())


## Which cards the Your Deck tab lists: "all" (the collection: every card you own, the ones left out dimmed) or "deck"
## (only the ones going in).
var _deck_view := "all"


## The Your Deck tab (P14b, 2026-11-20): how many are chosen, the hint, the suit counts of the deck being built, a switch
## between In your deck and the Collection, and the cards in two columns (tap to pick or drop, View to look).
func _deck_cards(look: Dictionary) -> Array[Control]:
	var size := RunInventory.deck_size(GameState)
	var refusal := _deck_refusal()
	var warning := ("" if refusal.is_empty()
		else Text.say("office.deck_warning_suffix", {"reason": refusal}))
	var chosen := UiKit.line(Text.say("office.deck_chosen",
		{"count": _draft_deck.size(), "size": size, "warning": warning}), "HeaderLabel")
	chosen.custom_minimum_size.x = 0.0
	chosen.add_theme_color_override("font_color", look["on_ground"])
	var rows: Array[Control] = [chosen, _ground_line(Text.say("office.deck_tap"), look)]
	rows.append(_deck_suit_chips(look))
	rows.append(_deck_view_switch(look))
	var card := OfficeFrameStyles.card(look)
	card.name = "DeckCard"
	var grid := GridContainer.new()
	grid.name = "DeckGrid"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(10.0)))
	grid.add_theme_constant_override("v_separation", int(OfficeFrameStyles.len_px(10.0)))
	for card_id: String in GameState.owned_cards:
		var data := DataDB.get_card(card_id)
		if data.is_empty():
			continue
		if _deck_view == "deck" and not _draft_deck.has(card_id):
			continue
		var tile := _deck_row(data, card_id)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(tile)
	card.get_node("Column").add_child(grid)
	rows.append(card)
	return rows


## One chip for each suit in the deck being built, with its count: the balance of the deck at a glance.
func _deck_suit_chips(look: Dictionary) -> Control:
	var counts := {}
	for card_id: String in _draft_deck:
		var suit := str(DataDB.get_card(card_id).get("suit", ""))
		if not suit.is_empty():
			counts[suit] = int(counts.get(suit, 0)) + 1
	var flow := HFlowContainer.new()
	flow.name = "DeckSuits"
	flow.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(8.0)))
	flow.add_theme_constant_override("v_separation", int(OfficeFrameStyles.len_px(8.0)))
	var suits: Array = counts.keys()
	suits.sort()
	for suit: String in suits:
		var chip := OfficeFrameStyles.chip(look, Text.say("deck.suit_chip", {"suit": suit, "count": int(counts[suit])}))
		# A chip stays on one line: the row builder would otherwise let its words wrap letter by letter.
		var words := chip.find_child("ChipText", true, false) as Label
		if words != null:
			words.set_meta(UiKit.ONE_LINE_META, true)
			words.autowrap_mode = TextServer.AUTOWRAP_OFF
		chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		flow.add_child(chip)
	return flow


## "In your deck" and "Collection": two buttons, the one showing filled. Redraws the tab.
func _deck_view_switch(look: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.name = "DeckViewSwitch"
	row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	for entry: Array in [["deck", "deck.filter_deck"], ["all", "deck.filter_all"]]:
		var button := Button.new()
		button.name = "DeckView_" + str(entry[0])
		button.text = Text.say(str(entry[1]))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
		button.pressed.connect(_on_deck_view.bind(str(entry[0])))
		ConversationStyles.dress_button(button, look, _deck_view == str(entry[0]))
		row.add_child(button)
	return row


func _on_deck_view(view: String) -> void:
	_deck_view = view
	_build_deck_screen()


## "Take these in", the fixed button under the Your Deck tab: only while the deck can be taken in. A half-built deck
## never becomes the deck you start a level with (confirmed rather than saved as you go).
func _deck_confirm_button() -> Button:
	if not _deck_refusal().is_empty():
		return null
	var button := UiKit.action_button(Text.say("office.deck_confirm"), "", func() -> void:
		_management_panel.close()
		_on_deck_confirmed(), OfficeFrameStyles.touch_height())
	button.name = "DeckConfirmButton"
	return button


func _deck_row(card: Dictionary, card_id: String) -> Control:
	var chosen := _draft_deck.has(card_id)

	var box := UiKit.tight_column()

	# A tile in the two-column grid: the pick-or-drop button with the cost first (what the choice turns on: a deck of twelve
	# threes cannot be played three energy at a time), the effect under it, and View below. The PRINTED cost, not what a
	# battle would charge: there is no battle here, so no discount to apply.
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 80)
	button.text = "%s  %d  %s" % [
		"✓" if chosen else "–", int(card.get("cost", 0)), card.get("name_en", card_id)]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(_on_toggle_card.bind(card_id))
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(button)

	var effect := UiKit.line(str(card.get("effect_text", "")), "SmallLabel")
	effect.custom_minimum_size.x = 0.0
	box.add_child(effect)

	# View shows both faces of the card.
	var view := Button.new()
	view.name = "ViewCard_" + card_id
	view.text = Text.say("office.deck_view")
	view.custom_minimum_size = Vector2(0, 80)
	view.pressed.connect(_show_card_look.bind(card_id))
	box.add_child(view)
	var look := OfficeFrameStyles.look()
	OfficeFrameStyles.dress_card_button(button, look, true)
	OfficeFrameStyles.dress_card_button(view, look, true)
	button.custom_minimum_size.y = 80.0
	view.custom_minimum_size.y = 80.0

	# Dimmed as a whole when it is being left out, so the deck reads at a glance rather than by hunting for ticks.
	if not chosen:
		box.modulate = Color(1, 1, 1, 0.5)
	return box


func _on_toggle_card(card_id: String) -> void:
	if _draft_deck.has(card_id):
		_draft_deck.erase(card_id)
	else:
		_draft_deck.append(card_id)
	_build_deck_screen()


func _on_deck_confirmed() -> void:
	var refusal := GameState.set_deck(_draft_deck)
	if not refusal.is_empty():
		_report.text = refusal
	_refresh_resources()
	SaveManager.autosave()


## The organisations' backing, bought with Funds.
##
## An organisation will not sell you its backing until you have given it
## reason to — Cameron's decision, and the first thing standing has ever
## done. Pleasing a group at a press conference is what raises it.
func _show_backing() -> void:
	_show_reputation("backers")


## The Backers tab (P13, 2026-11-20): the blurb, Funds, then one card per backing on offer.
func _backer_cards(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = [_ground_line(Text.say("office.backing_blurb"), look)]
	var funds := UiKit.line(Text.say("office.funds", {"count": int(GameState.meta.get("Funds", 0))}), "HeaderLabel")
	funds.custom_minimum_size.x = 0.0
	funds.add_theme_color_override("font_color", look["on_ground"])
	rows.append(funds)

	var names := BattleSetup.booster_names()
	var stage_names := BattleSetup.stage_names()
	var for_sale := DataDB.modifiers.filter(
		func(m: Dictionary) -> bool: return Ledger.is_for_sale(m))

	if for_sale.is_empty():
		rows.append(_ground_line(Text.say("office.nothing_for_sale"), look))
	for modifier: Dictionary in for_sale:
		var card := OfficeFrameStyles.card(look)
		card.name = "BackingCard_" + str(modifier.get("mod_id", ""))
		card.get_node("Column").add_child(_modifier_row(modifier, names, stage_names))
		rows.append(card)
	return rows


func _modifier_row(modifier: Dictionary, names: Dictionary, stage_names: Dictionary) -> Control:
	var mod_id := str(modifier.get("mod_id", ""))
	var box := UiKit.tight_column()

	# The price line names every currency this modifier charges — most cost
	# only Funds, but 2026-09-22 added separate Reputation and Constituency
	# support costs, and a modifier can ask for any mix of the three.
	box.add_child(UiKit.line("%s  —  %s" % [
		modifier.get("name_en", mod_id), _cost_line(modifier)]))

	var booster := Ledger.backing_booster(modifier, DataDB.boosters)
	if not booster.is_empty():
		var have := int(GameState.booster_standing.get(booster, 0))
		var needed := Ledger.standing_needed(modifier, DataDB.booster_standing)
		var standing := (Text.say("backing.standing", {
				"name": names.get(booster, booster), "have": have})
			if have >= needed
			else Text.say("backing.standing_needs", {
				"name": names.get(booster, booster), "have": have, "needed": needed}))
		box.add_child(UiKit.line(standing, "SmallLabel"))

	# What it does, in the workbook's own words (or, for the one case with a
	# Text tab line of its own, that line with the real number in it).
	box.add_child(UiKit.line(
		ModifierEffects.describe(modifier, Text.phrase(), stage_names), "SmallLabel"))

	# An effect nothing implements yet is said out loud. A shop that sells
	# something inert is the trap this project has walked into twice.
	if not ModifierEffects.is_implemented(modifier):
		box.add_child(UiKit.line(Text.say("office.not_active_yet"), "SmallLabel"))

	var refusal := RunPurchases.backing_refusal(GameState, modifier)
	box.add_child(UiKit.action_button(Text.say("office.take_backing"), refusal,
		_on_buy_modifier.bind(mod_id)))
	if not booster.is_empty():
		return _with_booster_icon(booster, box)
	# A backing tied to an audience group rather than an organisation (Local
	# Support, Shotengai, the press ones, Party Backing) shows that group's
	# own icon (assets/icons/SG01.png ...), a labelled placeholder until drawn.
	var audience := _audience_of(modifier)
	return _with_booster_icon(audience, box) if not audience.is_empty() else box


## The first audience group (SGxx) a modifier is triggered by, or "".
func _audience_of(modifier: Dictionary) -> String:
	var ids: Variant = modifier.get("trigger_segment_ids")
	if ids is Array and not (ids as Array).is_empty():
		return str((ids as Array)[0])
	return ""


## "10 Funds" or, where a modifier charges more than one currency,
## "10 Funds, 5 Reputation". The three currency names are sanban.json's own
## names, the same ones the rest of the screen already shows.
func _cost_line(modifier: Dictionary) -> String:
	var parts: Array[String] = []
	var costs := Ledger.modifier_costs(modifier)
	for name: String in costs.keys():
		var cost: int = costs[name]
		if cost > 0:
			parts.append("%s %s" % [name, Phrase.meta_amount(name, cost)] if name == "Funds"
				else "%s %s" % [Phrase.with_separators(cost), name])
	return ", ".join(parts) if not parts.is_empty() else Text.say("shop.item_free")


func _on_buy_modifier(mod_id: String) -> void:
	_after_spending(RunPurchases.buy_modifier(GameState, mod_id), _show_backing)


## The Recruitment shop: one hired staff member per role, paid from Funds.
##
## Three roles, always shown in the same order (Ledger.staff_roles(DataDB.staff)). A vacant
## role lists its seven candidates as hire choices — greyed out, with no Hire
## button, for anyone fired earlier this run (GameState.staff_fired); a
## filled role shows who is there, the upgrade to their next tier where one
## exists, and a Fire button that asks first (it costs a severance and can't
## be undone — see RunStaffHire.hire_staff()/upgrade_staff()/fire_staff() and
## design/proposals/staff_firing.md).
func _show_staff() -> void:
	_show_management_tab("staff")


## The candidates for one open place (P13, 2026-11-20): today's candidate rows for the role, in a pop-up over the Staff tab.
## Hiring, upgrading or firing refreshes the tab behind it and puts this pop-up away.
func _show_staff_candidates(role: String) -> void:
	var rows: Array[Control] = []
	rows.append(UiKit.line(Text.say("office.staff_blurb") if RunStaffHire.staff_slots(GameState) <= 1
		else Text.say("office.staff_blurb_places", {"places": RunStaffHire.staff_slots(GameState)})))
	rows.append(UiKit.line(Text.say("office.funds",
		{"count": int(GameState.meta.get("Funds", 0))}), "HeaderLabel"))
	for candidate: Dictionary in DataDB.get_staff_by_role(role):
		# Someone who resigned never comes back (Cameron, 2026-11-16).
		if RunStaffHire.hired_member(GameState, str(candidate.get("staff_id", ""))).is_empty() \
				and not bool(GameState.staff_quit.get(str(candidate.get("staff_id", "")), false)):
			rows.append(_staff_candidate_row(candidate))
	_staff_panel.open_card({"tag": Text.say("popup.tag_hire"), "title": role, "body": rows})
	move_child(_staff_panel, get_child_count() - 1)


## One candidate for a vacant role: a button that opens their profile (what
## each tier gives and costs, and the Hire button). Someone fired earlier this
## run shows greyed out with no button at all.
func _staff_candidate_row(candidate: Dictionary) -> Control:
	var staff_id := str(candidate.get("staff_id", ""))
	var fired := bool(GameState.staff_fired.get(staff_id, false))
	var box := UiKit.tight_column()
	var summary := Text.say("office.staff_candidate", {
		"name": candidate.get("name", staff_id),
		"cost": int(candidate.get("hiring_cost_yen", 0)),
	})

	if fired:
		box.add_child(UiKit.line(summary))
		box.add_child(UiKit.line(Text.say("office.staff_fired"), "SmallLabel"))
		box.modulate = Color(1, 1, 1, 0.5)
	else:
		box.add_child(_profile_button(summary, staff_id))
	return box


func _profile_button(text: String, staff_id: String) -> Button:
	var button := Button.new()
	button.name = "Profile_" + staff_id
	button.text = text
	button.custom_minimum_size = Vector2(0, 90)
	button.pressed.connect(_show_staff_profile.bind(staff_id))
	return button


## The Staff Profile: who this is, what each tier gives, what each step up
## costs, and the one action that applies (Hire for a candidate, Upgrade and
## Fire for the person already in the role). Nothing here decides anything —
## the tier rows come from StaffProfile, the refusals from Ledger.
func _show_staff_profile(staff_id: String) -> void:
	var candidate := DataDB.get_staff(staff_id)
	if candidate.is_empty():
		return
	var hired: Dictionary = RunStaffHire.hired_member(GameState, staff_id)
	var is_hired := not hired.is_empty()
	var current_tier := int(hired.get("tier", 0)) if is_hired else -1
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []

	rows.append(_staff_identity_card(staff_id, candidate, is_hired, look))
	if is_hired:
		rows.append(_staff_loyalty_card(staff_id, look))
	rows.append(_staff_tiers_card(candidate, current_tier, look))
	var funds := int(GameState.meta.get("Funds", 0))
	rows.append(_staff_actions_card(staff_id, candidate, hired, current_tier, funds, look))

	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": str(candidate.get("name", staff_id)),
		"subtitle": "",
		"chips": [Text.say("office.funds", {"count": funds})],
		"rows": rows,
	})
	_staff_profile_panel.open_frame(frame)
	# Above the candidates pop-up or the management screen it was opened from.
	move_child(_staff_profile_panel, get_child_count() - 1)


## The staff profile's first card: who this person is.
func _staff_identity_card(staff_id: String, candidate: Dictionary, is_hired: bool, look: Dictionary) -> Control:
	var role := str(candidate.get("role", ""))
	# --- the identity card: the full picture of the person at the left; name, role, flavor and the hiring cost at the right;
	# a biography line under both when the Staff tab has one (Cameron, 2026-10-28; on the shared frame since P14b).
	var identity := OfficeFrameStyles.card(look)
	identity.name = "StaffIdentityCard"
	var identity_column := identity.get_node("Column") as VBoxContainer
	var head := HBoxContainer.new()
	head.name = "StaffHead"
	head.add_theme_constant_override("separation", 24)
	var portrait := PlaceholderArt.new()
	portrait.name = "StaffPortrait"
	portrait.custom_minimum_size = _staff_portrait_size(staff_id)
	portrait.kind = PlaceholderArt.Kind.CHARACTER
	portrait.art_id = staff_id
	head.add_child(portrait)
	var who := UiKit.tight_column()
	who.name = "StaffHiring"
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	who.add_child(UiKit.line(role, "HeaderLabel"))
	# Flavor text about the role, from the Staff tab; no row when blank.
	var role_flavor := str(candidate.get("role_flavor", "")).strip_edges() if candidate.get("role_flavor") != null else ""
	if not role_flavor.is_empty():
		var flavor := UiKit.line(role_flavor)
		flavor.name = "StaffRoleFlavor"
		who.add_child(flavor)
	# The hiring cost is only a question before the hire (Cameron, 2026-12-23): a hired person's page leaves it out.
	if not is_hired:
		who.add_child(UiKit.line(Text.say("staff.profile_cost",
			{"cost": int(candidate.get("hiring_cost_yen", 0))})))
	# UiKit.line forces a full-column minimum width; in this narrower column that pushed the buttons off the right edge,
	# so let these wrap instead.
	for label: Node in who.get_children():
		(label as Control).custom_minimum_size.x = 0
	head.add_child(who)
	identity_column.add_child(head)
	var biography := str(candidate.get("biography", "")).strip_edges() if candidate.get("biography") != null else ""
	if not biography.is_empty():
		var bio := UiKit.line(biography)
		bio.name = "StaffBiography"
		identity_column.add_child(bio)
	var close_to := StaffLoyaltyView.close_to_line(staff_id)
	if not close_to.is_empty():
		var friends := UiKit.line(close_to)
		friends.name = "StaffCloseTo"
		identity_column.add_child(friends)
	return identity


## The staff profile's Loyalty card, for a hired person only.
func _staff_loyalty_card(staff_id: String, look: Dictionary) -> Control:
	# --- Loyalty and pay (a hired person only): the bar, why it moved, and the two things to do about it
	var loyalty := OfficeFrameStyles.card(look)
	loyalty.name = "StaffLoyaltyCard"
	var loyalty_column := loyalty.get_node("Column") as VBoxContainer
	for row: Control in StaffLoyaltyView.profile_rows(staff_id):
		loyalty_column.add_child(row)
	var raise := UiKit.effect_button(Text.say("staff.raise_pay_button"), Text.say("staff.raise_pay_effect",
		{"yen": StaffLoyalty.wage(RunStaffPay.staff_invested_in(GameState, staff_id), true), "count": Levers.whole("staff_raise_pay_loyalty")}),
		RunStaffPay.raise_pay_refusal(GameState, staff_id), _on_raise_pay.bind(staff_id))
	raise.name = "RaisePayButton"
	loyalty_column.add_child(_dress_profile_button(raise, look))
	var thank := UiKit.effect_button(Text.say("staff.thank_button"), Text.say("staff.thank_effect",
		{"hours": Levers.whole("staff_thank_in_public_hours"), "count": Levers.whole("staff_thank_in_public_loyalty")}),
		RunStaffPay.thank_refusal(GameState, staff_id), _on_thank_staff.bind(staff_id))
	thank.name = "ThankButton"
	loyalty_column.add_child(_dress_profile_button(thank, look))
	# Political Capital sinks (P21 phase E): Mentoring cancels this week's unpaid-wage Loyalty loss; a pep talk gives Loyalty.
	var mentor := UiKit.effect_button(Text.say("staff.mentoring"), Text.say("staff.mentoring_effect", {"price": RunStaffHire.mentoring_price(GameState)}),
		RunStaffHire.mentoring_refusal(GameState, staff_id), _on_mentor_staff.bind(staff_id))
	mentor.name = "MentoringButton"
	loyalty_column.add_child(_dress_profile_button(mentor, look))
	var pep := UiKit.effect_button(Text.say("staff.pep_talk"), Text.say("staff.pep_talk_effect",
		{"price": RunStaffHire.pep_talk_price(GameState), "count": Levers.whole("pep_talk_loyalty")}),
		RunStaffHire.pep_talk_refusal(GameState, staff_id), _on_pep_talk_staff.bind(staff_id))
	pep.name = "PepTalkButton"
	loyalty_column.add_child(_dress_profile_button(pep, look))
	return loyalty


## The staff profile's rank card: what each tier gives and costs.
func _staff_tiers_card(candidate: Dictionary, current_tier: int, look: Dictionary) -> Control:
	# --- the bonuses by rank
	var tiers := OfficeFrameStyles.card(look, Text.say("staff.tiers_heading"))
	tiers.name = "StaffTiersCard"
	var tiers_column := tiers.get_node("Column") as VBoxContainer
	for entry: Dictionary in StaffProfile.tiers(candidate, DataDB.boosters, DataDB.segments, Text.phrase(), DataDB.shop):
		var box := UiKit.tight_column()
		box.name = "Tier_%d" % int(entry["tier"])
		box.add_child(UiKit.line(_tier_label(entry, current_tier), "HeaderLabel"))
		for line: String in entry["lines"]:
			box.add_child(UiKit.line(line))
		tiers_column.add_child(box)
	if int(candidate.get("highest_tier", 0)) <= int(candidate.get("starting_tier", 0)):
		tiers_column.add_child(UiKit.line(Text.say("staff.no_upgrades"), "SmallLabel"))
	return tiers


## The staff profile's last card: the buttons that apply to this person.
func _staff_actions_card(staff_id: String, candidate: Dictionary, hired: Dictionary, current_tier: int,
		funds: int, look: Dictionary) -> Control:
	var is_hired := not hired.is_empty()
	# --- what can be done: Upgrade, Make primary, then Fire last as a red outline button (Hire for a candidate)
	var actions := OfficeFrameStyles.card(look)
	actions.name = "StaffActionsCard"
	var actions_column := actions.get_node("Column") as VBoxContainer
	if is_hired:
		var cost: Variant = Ledger.staff_upgrade_cost(candidate, current_tier)
		if cost == null:
			actions_column.add_child(_dress_profile_button(UiKit.action_button("", Text.say("office.staff_at_max"), Callable()), look))
		else:
			var upgrade := UiKit.action_button(Text.say("office.upgrade", {"cost": int(cost)}),
				Ledger.staff_upgrade_refusal(candidate, current_tier, funds, Text.phrase()),
				_on_profile_upgrade.bind(staff_id))
			upgrade.name = "ProfileUpgradeButton"
			actions_column.add_child(_dress_profile_button(upgrade, look))
		if not bool(hired.get("primary", true)):
			var primary_button := UiKit.action_button(Text.say("office.staff_make_primary"), "",
				_on_profile_make_primary.bind(staff_id))
			primary_button.name = "ProfilePrimaryButton"
			actions_column.add_child(_dress_profile_button(primary_button, look))
		var fire := UiKit.action_button(Text.say("office.fire_staff"),
			Ledger.staff_fire_refusal(candidate, funds, Text.phrase()),
			_confirm_fire_staff.bind(staff_id, candidate))
		fire.name = "ProfileFireButton"
		actions_column.add_child(_dress_profile_button(fire, look, true))
	else:
		var hire := UiKit.action_button(Text.say("office.hire"),
			_hire_refusal(candidate),
			_on_profile_hire.bind(staff_id))
		hire.name = "ProfileHireButton"
		actions_column.add_child(_dress_profile_button(hire, look))
	return actions


## A button of the staff profile, outlined in the card's ink and touch-sized; `danger` draws it in the fall colour (Fire).
func _dress_profile_button(button: Button, look: Dictionary, danger: bool = false) -> Button:
	OfficeFrameStyles.dress_card_button(button, look, not button.disabled)
	button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	if bool(button.get_meta("two_line", false)):
		# The two lines are labels over the button: they take the colour the button's own text would have.
		button.custom_minimum_size.y = maxf(button.custom_minimum_size.y, 130.0)
		var ink := button.get_theme_color("font_disabled_color" if button.disabled else "font_color")
		for label: Node in button.get_node("TwoLines").get_children():
			(label as Label).add_theme_color_override("font_color", ink)
	if danger and not button.disabled:
		var down: Color = look["down"]
		for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(state, down)
		for state: String in ["normal", "hover", "pressed", "focus"]:
			var box := button.get_theme_stylebox(state).duplicate(true) as StyleBox
			box.set("border_color", down)
			button.add_theme_stylebox_override(state, box)
	return button


## The picture's box: the drawing fitted into STAFF_PORTRAIT_MAX with no
## empty margin, so every drawing's top sits at the same height (Cameron,
## 2026-10-28). A missing picture gets the full box.
func _staff_portrait_size(staff_id: String) -> Vector2:
	var path := ArtLoader.character_path(staff_id)
	var texture := load(path) as Texture2D if not path.is_empty() else null
	if texture == null or texture.get_height() <= 0:
		return STAFF_PORTRAIT_MAX
	var aspect := float(texture.get_width()) / float(texture.get_height())
	var width := minf(STAFF_PORTRAIT_MAX.x, STAFF_PORTRAIT_MAX.y * aspect)
	return Vector2(width, width / aspect)


## "Tier 1 · upgrade cost 30000 Yen", "Tier 0 · given when hired", and so on.
func _tier_label(entry: Dictionary, current_tier: int) -> String:
	var tier := int(entry["tier"])
	if tier == current_tier:
		return Text.say("staff.tier_current", {"tier": tier})
	if bool(entry["on_hire"]) and current_tier < 0:
		return Text.say("staff.tier_on_hire", {"tier": tier})
	if not bool(entry["on_hire"]) and tier > current_tier:
		if entry["cost"] == null:
			return Text.say("staff.tier_upgrade_unpriced", {"tier": tier})
		return Text.say("staff.tier_upgrade", {"tier": tier, "cost": int(entry["cost"])})
	return Text.say("staff.tier_label", {"tier": tier})


# ---------------------------------------------------------------------------
# Staff Assignments (Cameron, 2026-11-16): the day's tasks, given to staff.

func _assignment_handlers() -> Dictionary:
	return {"popup": _on_task_tapped, "profile": _show_staff_profile,
		"confirm": _on_confirm_day, "assign": _on_task_given_from_popup, "unassign": _on_task_taken_back,
		"assign_item": _on_item_given_from_popup, "unassign_item": _on_item_taken_back}


func _show_staff_assignments() -> void:
	RunStaffDay.staff_ensure_day(GameState)
	var handlers := _assignment_handlers()
	var confirm := StaffAssignmentsView.confirm_button(handlers) if not RunStaffPay.staff_members(GameState).is_empty() \
		and not GameState.staff_day_pool.is_empty() else null
	var rows := StaffAssignmentsView.rows(handlers, false)
	# After a gift, a take-back or an assignment the screen is the same one: change only the cards that changed.
	if _sync_frame(_assignments_panel, Text.say("assign.title"), "", EventsModel.chips(), rows, confirm):
		return
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("assign.title"),
		"subtitle": "",
		"chips": EventsModel.chips(),
		"rows": rows,
		"footer": confirm,
	})
	_assignments_panel.open_frame(frame)


## A frame screen drawn again where it stands (Cameron, 2026-11-29: true in-place updates, as the Market does). When `panel` is
## showing this very screen (same title and tab), the chips are renewed, only the rows and the foot button that differ from what
## was drawn are replaced, and the scroll box, the place in it and every unchanged card stay as they are; true. False when the
## screen must be drawn afresh (it is not showing, or it is another screen or tab): nothing is touched and the caller draws it.
func _sync_frame(panel: Overlay, title: String, tab: String, chips: Array, rows: Array[Control], footer: Button) -> bool:
	if not panel.visible or not panel.has_frame():
		return false
	var frame := panel.current_frame()
	if frame == null or frame.identity() != OfficeScreenFrame.make_identity(title, tab):
		return false
	frame.set_chips(chips)
	frame.sync_rows(rows)
	frame.sync_footer(footer)
	return true


func _on_task_tapped(uid: String) -> void:
	_task_popup_panel.top_aligned = true
	var rows := StaffAssignmentsView.item_popup_rows(uid.trim_prefix(TaskChip.ITEM_PREFIX), _assignment_handlers()) \
		if uid.begins_with(TaskChip.ITEM_PREFIX) else StaffAssignmentsView.popup_rows(uid, _assignment_handlers())
	_task_popup_panel.open("", rows, "", Text.say("assign.close"))


func _on_item_given(item_id: String, staff_id: String) -> void:
	GameState.staff_use_notes = []
	RunStaffDay.staff_assign_item(GameState, item_id, staff_id)
	SaveManager.autosave()
	_show_staff_assignments()
	# An Office item that acts at once answers in words, once.
	if not GameState.staff_use_notes.is_empty():
		var rows: Array[Control] = []
		for note: Variant in GameState.staff_use_notes:
			rows.append(UiKit.line(str(note)))
		GameState.staff_use_notes = []
		_staff_report_panel.top_aligned = true
		_staff_report_panel.open(Text.say("assign.gift_title"), rows)


func _on_item_given_from_popup(item_id: String, staff_id: String) -> void:
	_task_popup_panel.close()
	_on_item_given(item_id, staff_id)


func _on_item_taken_back(staff_id: String, item_id: String = "") -> void:
	_task_popup_panel.close()
	RunStaffDay.staff_unassign_item(GameState, staff_id, item_id)
	SaveManager.autosave()
	_show_staff_assignments()


func _on_task_given(uid: String, staff_id: String) -> void:
	RunStaffDay.staff_assign(GameState, uid, staff_id)
	SaveManager.autosave()
	_show_staff_assignments()


func _on_task_given_from_popup(uid: String, staff_id: String) -> void:
	_task_popup_panel.close()
	_on_task_given(uid, staff_id)


func _on_task_taken_back(uid: String) -> void:
	_task_popup_panel.close()
	RunStaffDay.staff_unassign(GameState, uid)
	SaveManager.autosave()
	_show_staff_assignments()


func _on_confirm_day() -> void:
	RunStaffDay.staff_confirm_day(GameState)
	SaveManager.autosave()
	_show_staff_assignments()
	# Gifts handed over are answered once (Cameron, 2026-11-16): each as a scene, the person beside the gift and the answer as narration
	# beneath them (a tester's report, 2026-11-25: the plain note did not say what it was about).
	if not GameState.staff_gift_notes.is_empty():
		var body: Array[Control] = []
		var told: Array[String] = []
		for scene: Variant in GameState.staff_gift_scenes:
			body.append(StaffAssignmentsView.gift_scene(scene as Dictionary))
			told.append(str((scene as Dictionary)["text"]))
		for note: Variant in GameState.staff_gift_notes:
			if not told.has(str(note)):
				body.append(UiKit.line(str(note)))
		GameState.staff_gift_notes = []
		GameState.staff_gift_scenes = []
		_staff_report_panel.open_card({"tag": Text.say("assign.gift_title"), "body": body}, "", Text.say("assign.close"))


func _on_raise_pay(staff_id: String) -> void:
	_after_spending(RunStaffPay.raise_pay(GameState, staff_id), _show_staff_profile.bind(staff_id))


func _on_mentor_staff(staff_id: String) -> void:
	var at_risk := RunStaffHire.staff_wage_at_risk(GameState, staff_id)
	var why := RunStaffHire.mentor(GameState, staff_id)
	_after_spending(why, _show_staff_profile.bind(staff_id))
	if not why.is_empty():
		return
	# A pop-up says what the mentoring did (a tester's report, 2026-12-23: nothing seemed to happen).
	var name := str(DataDB.get_staff(staff_id).get("name", staff_id))
	var body: Array[Control] = [UiKit.line(Text.say("staff.mentoring_result", {"name": name}))]
	if not at_risk:
		body.append(UiKit.line(Text.say("staff.mentoring_idle")))
	_staff_report_panel.open_card({"tag": Text.say("staff.mentoring_tag"), "title": name, "body": body}, "", Text.say("assign.close"))
	move_child(_staff_report_panel, get_child_count() - 1)


func _on_pep_talk_staff(staff_id: String) -> void:
	_after_spending(RunStaffHire.pep_talk(GameState, staff_id), _show_staff_profile.bind(staff_id))


func _on_thank_staff(staff_id: String) -> void:
	_after_spending(RunStaffPay.thank_in_public(GameState, staff_id), _show_staff_profile.bind(staff_id))


func _on_profile_hire(staff_id: String) -> void:
	_staff_profile_panel.close()
	_after_spending(RunStaffHire.hire_staff(GameState, staff_id), _show_staff)


## Why this candidate cannot be hired now, in words, or "": the place and the
## price both count (the slot rule lives in RunStaffHire.hire_staff()).
func _hire_refusal(candidate: Dictionary) -> String:
	var staff_id := str(candidate.get("staff_id", ""))
	var members := RunStaffHire.staff_in_role(GameState, str(candidate.get("role", "")))
	if members.size() >= RunStaffHire.staff_slots(GameState):
		return Text.say("office.staff_slots_full") if RunStaffHire.staff_slots(GameState) > 1 else Text.say("shop.already_yours")
	return Ledger.staff_hire_refusal(candidate, {}, bool(GameState.staff_fired.get(staff_id, false)),
		int(GameState.meta.get("Funds", 0)), GameState.staff_recruitment_tier, Text.phrase())


func _on_profile_upgrade(staff_id: String) -> void:
	_staff_profile_panel.close()
	_after_spending(RunStaffHire.upgrade_staff_member(GameState, staff_id), _show_staff)


func _on_profile_make_primary(staff_id: String) -> void:
	_staff_profile_panel.close()
	_after_spending(RunStaffDay.make_primary(GameState, staff_id), _show_staff)


## Firing is permanent and costs a severance, so it asks first — same
## confirm-overlay pattern as _confirm_new_game().
func _confirm_fire_staff(staff_id: String, candidate: Dictionary) -> void:
	_staff_profile_panel.close()
	_firing_role = staff_id
	var fire_rows: Array[Control] = [UiKit.line(Text.say("office.fire_staff_warning", {
		"name": candidate.get("name", candidate.get("staff_id", "")),
		"cost": Ledger.staff_firing_cost(candidate),
	}))]
	var allies := StaffLoyalty.allies(candidate, int(RunStaffHire.hired_member(GameState, staff_id).get("tier", 0)))
	var ally_names: Array[String] = []
	for organization: String in allies.keys():
		ally_names.append(str(DataDB.get_booster(organization).get("name_en", organization)))
	if not ally_names.is_empty():
		fire_rows.append(UiKit.line(Text.say("staff.fire_ally_note", {"names": ", ".join(PackedStringArray(ally_names))})))
	_fire_staff_panel.ask(Text.say("office.fire_staff"), fire_rows, Text.say("office.fire_staff_confirm"), _on_fire_staff_confirmed)


func _on_fire_staff_confirmed() -> void:
	_after_spending(RunStaffHire.fire_staff_member(GameState, _firing_role), _show_staff)


## What the level ahead is worth, before committing to it.
##
## Cameron asked for the STATIC values: what a stage pays flat for being won.
## What a press conference or a caucus produces depends on the number it
## closes on, so those are named as variable rather than forecast — a
## predicted figure here would be a guess presented as a promise.
##
## Every reward in the playtest level is currently zero, and this screen says
## so in words. Four zeroes would read as "this level is worthless"; "not set
## yet" is the truth, and it is Cameron's to set.
## Which level to play. 30 of them now (LV01-30), grouped by tier.
##
## 2026-09-22 workbook: a level row (data/levels.json) is flat — a
## description and stage_1..stage_10, no embedded name_jp/opponents/blurb the
## way the old hand-written draft had. BattleSetup.expand_level() is what
## turns a chosen row into the ordered, opponent-filled stage list the
## briefing and the battle actually need; the list here works off the raw
## rows, which is all choosing one needs.
##
## Unlock cost and cooldown (levels.json's own unlock_cost_vacant/_tier_0/_1/_2
## and cooldown columns) are gated behind rules.json's "level_gating_enabled",
## default false — so every level stays open today, the same way
## rules.json's "open_card_collection" currently leaves every card open.
## Flip it true and a locked or on-cooldown level shows why, with an Unlock
## button where it can be bought (see _level_row(), Ledger.gd's "Levels"
## section, and GameState.levels_unlocked/levels_completed_count).
# ---------------------------------------------------------------------------
# Two offices (2026-11-20, Cameron): where the player stands and the trip between.

## A party that fell to a line of its own (a city's wide letters) starts with its name, not with the dot that joins it to the player's.
func _tidy_title() -> void:
	if CityLook.active() and _title_party.position.y > _title.position.y + _title.size.y * 0.5:
		_title_party.text = _title_party.text.trim_prefix("· ")


## The picture behind the Office: the Capitol's, or this protagonist's District office (a labelled placeholder
## until it is drawn). Called when the screen opens and after every trip.
func _apply_office_look() -> void:
	if GameState.office_location == Offices.DISTRICT:
		_background.art_id = "DISTRICT_OFFICE_%s" % GameState.protagonist_id
		_background.show_label = true
	elif RunTrips.is_abroad(GameState):
		var region := RunTrips.region_here(GameState)
		_background.art_id = RunTrips.office_picture(str(region.get("zone", "")))
		if CityLook.active() and ArtLoader.background_path(_background.art_id).is_empty():
			_background.art_id = CityLooks.office_picture(region)   # the room its callers are met in, until the office itself is drawn
		_background.show_label = true
	else:
		_background.art_id = "OFFICE"
		_background.show_label = false
	RoomObjects.refresh(self)


## The Office's own line about where you are, above the report of the last level.
func _report_text() -> String:
	var last := _last_level_report()
	var here := TravelText.here_line()
	var rumor := RunAccusations.open_rumor_status(GameState)
	if not rumor.is_empty():
		here = "%s\n%s" % [here, Text.say("rumor.open", {"days": int(rumor["days"])})]
	return here if last.is_empty() else "%s\n%s" % [here, last]


func _build_travel() -> void:
	_travel_page_panel = Overlay.new()
	_travel_page_panel.name = "TravelPagePanel"
	add_child(_travel_page_panel)
	# The card that comes before an event that moved the player (must be answered, so it cannot be dismissed).
	_moved_panel = Overlay.new()
	_moved_panel.name = "MovedPanel"
	_moved_panel.dismissable = false
	_moved_panel.show_back = false
	add_child(_moved_panel)
	_clash_panel = Overlay.new()
	_clash_panel.name = "ClashPanel"
	_clash_panel.dismissable = false
	_clash_panel.show_back = false
	add_child(_clash_panel)
	_travel_panel = Overlay.new()
	_travel_panel.name = "TravelPanel"
	add_child(_travel_panel)
	_travel_panel.confirmed.connect(_on_travel_confirmed)
	# The card that covers the Office while a trip happens: above every popup.
	_travel_card = TravelCard.new()
	add_child(_travel_card)
	# The strip and the ways to go are not on the Office any more (2026-11-24, Cameron): they are on the station screens.
	_briefing_panel.travel_mode_chosen.connect(_on_briefing_travel_mode)


func _travel_mode_for_strip() -> String:
	return _strip_mode if RunOffices.travel_modes(GameState).has(_strip_mode) and _strip_mode != Travel.CAR and _strip_mode != Travel.PLANE else Travel.PASS


## The station's rail pass and paid-ticket buttons choose how the train strip is pulled.
func _set_strip_mode(mode: String) -> void:
	_strip_mode = mode


## Picking another way to pay for one trip in a mixed level's briefing: the same briefing again, with the hours for that way.
func _on_briefing_travel_mode(trip: int, mode: String) -> void:
	_travel_modes = Travel.trip_modes(_chosen_level, _travel_modes)
	_travel_modes[trip] = mode
	_show_briefing()


## The popup that says what the trip costs before the player takes it (Information Standard 1).
func _show_travel(mode: String = "") -> void:
	_popup_mode = mode if not mode.is_empty() else _travel_mode_for_strip()
	var destination := Offices.other(GameState.office_location)
	var hours := RunOffices.trip_hours(GameState, _popup_mode)
	var rows: Array[Control] = []
	var cost := Text.say("travel.cost_free") if _popup_mode == Travel.PASS else Text.say("travel.cost_ticket", {"mode": TravelText.mode_name(_popup_mode).to_lower()})
	rows.append(UiKit.line(Text.say("travel.confirm_line", {
		"place": TravelText.place_name(destination), "count": hours,
		"mode": TravelText.mode_name(_popup_mode).to_lower(), "cost": cost})))
	var refusal := RunOffices.travel_refusal(GameState, _popup_mode)
	if not refusal.is_empty():
		rows.append(UiKit.line(refusal))
	rows.append(UiKit.line(Text.say("travel.after_line", {"count": maxi(0, RunCalendar.work_hours_left(GameState) - hours)})))
	# A promise due soon that can only be kept where the player stands is named before they leave.
	for promise: Dictionary in GameState.promises:
		if Offices.normalize(promise.get("location")) == GameState.office_location \
				and Promises.hours_left(promise, GameState.time_units) <= Levers.whole("travel_promise_warning_hours"):
			rows.append(UiKit.line(Text.say("travel.promise_warning", {"what": RunPromises.promise_what(GameState, promise),
				"place": TravelText.place_name(GameState.office_location), "count": Promises.hours_left(promise, GameState.time_units)})))
	# A crisis level waiting at the other office is named, so the trip is not a surprise.
	for trigger: String in RunCrisis.due_special_levels(GameState):
		var waiting := SpecialLevels.level_for(trigger, DataDB.levels)
		if not waiting.is_empty() and Offices.normalize(waiting.get("location")) == destination:
			rows.append(UiKit.line(Text.say("travel.level_waiting", {
				"place": TravelText.place_name(destination), "level": str(waiting.get("description", ""))})))
	# A bottom sheet over the room (P14b, 2026-11-20): the trip's cost and what is left, with the way to the Travel page
	# above Take the trip, and Stay here as the way out.
	var all_trips := Button.new()
	all_trips.name = "AllTripsButton"
	all_trips.text = Text.say("travel.all_trips")
	all_trips.custom_minimum_size = Vector2(0, 110)
	all_trips.pressed.connect(_show_travel_page)
	var foot: Array[Control] = [all_trips]
	_travel_panel.open_card({"title": Text.say("travel.confirm_title"), "body": rows, "buttons": foot, "bottom": true},
		Text.say("travel.confirm_go"), Text.say("travel.confirm_stay"), refusal.is_empty())
	move_child(_travel_panel, get_child_count() - 1)   # above the Travel page when it opened this


## The Travel page (P14b, 2026-11-20, Cameron: the full page): where you are and how many hours are left, then the
## other office with what waits there and one button for each way you can go (the rail pass, a paid ticket, a car, a plane).
## Pressing one opens the confirm sheet, which says the cost before anything is spent.
func _show_travel_page() -> void:
	var look := OfficeFrameStyles.look()
	var destination := Offices.other(GameState.office_location)
	var rows: Array[Control] = []

	var here := OfficeFrameStyles.card(look, Text.say("travel.where_title"))
	here.name = "TravelHereCard"
	here.get_node("Column").add_child(UiKit.line(TravelText.here_line()))
	here.get_node("Column").add_child(UiKit.line(RunCalendar.hours_left_line(GameState), "SmallLabel"))
	rows.append(here)

	var there := OfficeFrameStyles.card(look, Text.say("travel.destination", {"place": TravelText.place_name(destination)}))
	there.name = "TravelDestinationCard"
	var column := there.get_node("Column") as VBoxContainer
	# A crisis level waiting at the other office is named, so the trip is not a surprise.
	for trigger: String in RunCrisis.due_special_levels(GameState):
		var waiting := SpecialLevels.level_for(trigger, DataDB.levels)
		if not waiting.is_empty() and Offices.normalize(waiting.get("location")) == destination:
			column.add_child(UiKit.line(Text.say("travel.level_waiting", {
				"place": TravelText.place_name(destination), "level": str(waiting.get("description", ""))})))
	# A promise due soon that can only be kept where the player stands is named before they leave.
	for promise: Dictionary in GameState.promises:
		if Offices.normalize(promise.get("location")) == GameState.office_location \
				and Promises.hours_left(promise, GameState.time_units) <= Levers.whole("travel_promise_warning_hours"):
			var warning := UiKit.line(Text.say("travel.promise_warning", {"what": RunPromises.promise_what(GameState, promise),
				"place": TravelText.place_name(GameState.office_location), "count": Promises.hours_left(promise, GameState.time_units)}))
			warning.add_theme_color_override("font_color", look["down"])
			column.add_child(warning)
	for mode: String in RunOffices.travel_modes(GameState):
		var refusal := RunOffices.travel_refusal(GameState, mode)
		var held := RunOffices.travel_tickets(GameState, mode)
		var button := UiKit.action_button(Text.say("travel.mode_button", {"mode": TravelText.mode_name(mode), "count": RunOffices.trip_hours(GameState, mode)})
			if mode == Travel.PASS else Text.say("travel.mode_button_owned", {"mode": TravelText.mode_name(mode),
				"count": RunOffices.trip_hours(GameState, mode), "owned": held}), refusal, _show_travel.bind(mode), OfficeFrameStyles.touch_height())
		button.name = "TravelPageMode_" + mode
		TravelText.dress_mode_icon(button, mode, 90.0)
		column.add_child(_dress_profile_button(button, look))
	rows.append(there)

	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("travel.page_title"),
		"subtitle": "",
		"chips": EventsModel.chips(),
		"rows": rows,
	})
	_travel_page_panel.open_frame(frame)


func _on_travel_confirmed() -> void:
	_start_trip(_popup_mode)


## The trip, from the strip's drag or the popup's confirm: the card covers the Office, the trip is taken behind
## it, and the other office is there when the card fades.
func _start_trip(mode: String = "") -> void:
	var by := mode if not mode.is_empty() else _travel_mode_for_strip()
	if not RunOffices.travel_refusal(GameState, by).is_empty():
		return
	var words := Text.say("travel.card_line", {"mode": TravelText.mode_name(by),
		"place": TravelText.place_name(Offices.other(GameState.office_location)),
		"count": RunOffices.trip_hours(GameState, by)})
	move_child(_travel_card, get_child_count() - 1)   # above the station screens the trip may start from
	_travel_card.play(words, _arrive.bind(by))


func _arrive(by: String) -> void:
	if not RunOffices.travel(GameState, by):
		return
	_venues.close_all()   # the station the trip left from, behind the card
	_apply_office_look()
	_report.text = _report_text()
	_refresh_resources()
	_refresh_calendar()
	# A crisis level that was waiting here is forced in on arrival.
	_show_forced_special_if_due()
	_install_room_objects()
	# An encounter on the train: shown first when the trip brought one (a short dilemma, like an event).
	var encounter := RunOffices.take_travel_encounter(GameState)
	if not encounter.is_empty():
		_present_event(encounter, true)


## Why a level cannot be started now: not at its office first, then the calendar.
func _level_refusal(level: Dictionary) -> String:
	var elsewhere := RunOffices.level_office_refusal(GameState, level)
	if not elsewhere.is_empty():
		return elsewhere
	var tickets := RunOffices.level_travel_refusal(GameState, level, _travel_modes)
	if not tickets.is_empty():
		return tickets
	return RunCalendar.level_calendar_refusal(GameState, level, _travel_modes)


func _show_levels() -> void:
	var rows: Array[Control] = []
	rows.append(UiKit.line(Text.say("office.levels_blurb")))
	# The hours left, at the top of the list (all styles; P9 review). A city's page says them in its top bar.
	if not CityLook.active():
		rows.append(UiKit.line(RunCalendar.hours_left_line(GameState), "HeaderLabel"))
	# The rhetoric tips the player holds (P16, 2026-11-23): a button with their count opens the Tips you hold pop-up.
	var tips_button := Button.new()
	tips_button.name = "TipsButton"
	tips_button.custom_minimum_size = Vector2(0, 100)
	tips_button.text = "%s  %d" % [Text.say("tips.button"), RunVenues.tips_held(GameState).size()]
	tips_button.pressed.connect(_venues.show_tips)
	rows.append(tips_button)
	# A search box narrows the list below it by level name (2026-12-20).
	var level_search := ListSearch.make(_levels_query)
	level_search.query_changed.connect(_on_levels_query)
	level_search.add_filters([["fits", Text.say("levels.filter_fits")], ["bill", Text.say("levels.filter_bill")],
		["topic", Text.say("levels.filter_topic")], ["new", Text.say("levels.filter_new")]], Layout.level_filters)
	level_search.filters_changed.connect(Layout.set_level_filters)
	rows.append(level_search)

	# Sponsored and custom bills are carried at the Capitol only (Cameron, 2026-11-21): elsewhere the list says so instead.
	var bills_here := Offices.is_here(PatronLevel.office(), GameState.office_location)
	if not bills_here:
		var elsewhere := UiKit.line(Text.say("office.bills_capitol_only", {"place": TravelText.place_name(PatronLevel.office())}), "SmallLabel")
		elsewhere.name = "BillsElsewhere"
		rows.append(elsewhere)

	# Drafting your own bill (patron step 7).
	if bills_here:
		var draft_button := UiKit.action_button(Text.say("draft.button"), "", _open_draft.bind(true), 100.0)
		draft_button.name = "DraftBillButton"
		LevelFolder.style_draft_button(draft_button)
		rows.append(draft_button)

	# Last Call, a hall an organization holds, and what the campaign set aside (2026-12-26).
	rows.append_array(_venues.campaign_level_rows(func() -> void: SceneChange.to(get_tree(), StageRouting.resume_scene())))

	# Organizations asking the player to carry a bill sit first (patron step 4).
	var shown := RunPatron.patron_requests_shown(GameState) if bills_here else []
	if not shown.is_empty():
		rows.append(UiKit.heading(Text.say("office.requests_heading")))
		rows.append(UiKit.line(Text.say("office.requests_hint"), "SmallLabel"))
		for patron_id: String in shown:
			rows.append(_request_row(patron_id))

	# Special levels that have come due sit above everything else.
	var due_rows := RunCrisis.due_special_level_rows(GameState)
	if not due_rows.is_empty():
		rows.append(_search_heading(UiKit.heading(Text.say("office.special_levels_heading"))))
		for special: Dictionary in due_rows:
			rows.append(_level_row_found(special))

	var by_tier := {}
	# The levels the list shows: RunCalendar.levels_on_offer() holds the filters (the rhetoric tips read the same list, P16).
	for level: Dictionary in RunCalendar.levels_on_offer(GameState):
		var tier := int(level.get("tier", 0))
		if not by_tier.has(tier):
			by_tier[tier] = []
		by_tier[tier].append(level)

	if by_tier.is_empty() and RunTrips.is_abroad(GameState):
		rows.append(UiKit.line(Text.say("trip.no_levels", {"city": str(RunTrips.region_here(GameState).get("city", ""))})))
	var tiers: Array = by_tier.keys()
	tiers.sort()
	for tier: int in tiers:
		rows.append(_search_heading(LevelFolder.style_tier_heading(UiKit.heading(Text.say("office.tier_heading", {"tier": tier})))))
		# Within a tier the non-combat levels come first, then the battles
		# (2026-11-09, Cameron; the gold line between them was dropped).
		var stages_by_id := {}
		for stage: Dictionary in DataDB.stages:
			stages_by_id[str(stage.get("stage_id", ""))] = stage
		var calm: Array = []
		var battles: Array = []
		for level: Dictionary in by_tier[tier]:
			(calm if Ledger.level_is_non_combat(level, stages_by_id) else battles).append(level)
		for level: Dictionary in calm + battles:
			var found := _level_row_found(level)
			found.set_meta(ListSearch.FILTER_META, _level_filters(level))
			rows.append(found)

	if CityLook.active():
		CityViews.light_levels(rows)
		var frame := OfficeScreenFrame.new()
		frame.setup({"title": Text.say("city.levels_title", {"city": str(RunTrips.region_here(GameState).get("city", ""))}) if CityLook.abroad() else Text.say("office.levels_title"),
			"title_px": 32.0, "chips": CityViews.status_chips(), "rows": rows})
		_levels_panel.open_frame(frame)
	else:
		_levels_panel.open(Text.say("office.levels_title"), rows)
	if level_search.get_parent() != null:
		level_search.bind([level_search.get_parent()])


## What was typed in the level list's search box, kept while the list is drawn again.
var _levels_query := ""


func _on_levels_query(text: String) -> void:
	_levels_query = text


## Marks a heading so the search box hides it when none of its rows match.
func _search_heading(heading: Control) -> Control:
	heading.set_meta(ListSearch.HEADING_META, true)
	return heading


## A level's row carrying the words the search box looks through (its name).
func _level_row_found(level: Dictionary) -> Control:
	var row := _level_row(level)
	row.set_meta(ListSearch.TEXT_META, str(level.get("description", "")))
	return row


## Which of the list's filter buttons a level belongs to (2026-12-28, Cameron). What is due, and what an organization asks, carries none: a filter
## never hides it.
func _level_filters(level: Dictionary) -> Array:
	var level_id := str(level.get("level_id", ""))
	var out: Array = []
	if RunCalendar.level_calendar_refusal(GameState, level).is_empty():
		out.append("fits")
	if not DataDB.get_floor_vote(level_id).is_empty():
		out.append("bill")
	if level.get("topic") != null:
		out.append("topic")
	if int(GameState.levels_cleared.get(level_id, 0)) == 0:
		out.append("new")
	return out


## One request in the Requests block: the organization's icon and a button.
func _request_row(patron_bill_id: String) -> Control:
	var row := PatronLevel.patron_bill(patron_bill_id)
	var org := str(row.get("organization", ""))
	var composed := PatronLevel.compose(patron_bill_id, GameState.enacted_components)
	var button := UiKit.action_button(Text.say("request.row", {
			"org": str(DataDB.get_booster(org).get("name_en", org)),
			"bill": str((composed["bill"] as Dictionary).get("bill_name", ""))}), "",
			_open_request.bind(patron_bill_id, "", ""), 100.0)
	button.name = "Request_" + patron_bill_id
	return _with_booster_icon(org, button)


## The Request panel: what is asked, what the vote looks like, the rewards,
## and the three answers. `replace`/`with_id` is an Amend swap being previewed.
func _open_request(patron_bill_id: String, replace: String, with_id: String) -> void:
	_request_replace = replace
	_request_with = with_id
	var row := PatronLevel.patron_bill(patron_bill_id)
	var org := str(row.get("organization", ""))
	var org_name := str(DataDB.get_booster(org).get("name_en", org))
	var ally := str(row.get("ally", "")) if row.get("ally") != null else ""
	var composed := PatronLevel.compose(patron_bill_id, GameState.enacted_components, replace, with_id)
	if not bool(composed["ok"]):
		return
	var bill: Dictionary = composed["bill"]
	var rows: Array[Control] = []
	var asked := RequestLines.patron_line(row, "request_line", org_name, str(bill.get("bill_name", "")))
	if asked.is_empty():
		asked = Text.say("request.line", {"org": org_name, "bill": str(bill.get("bill_name", ""))})
	# The organization's icon beside what it asks (P14b, 2026-11-20).
	rows.append(_with_booster_icon(org, UiKit.line(asked)))
	rows.append(UiKit.line(RequestLines.default_vote_line(bill)))
	rows.append(UiKit.line(Text.say("request.influence_needed"), "SmallLabel"))
	rows.append(_readiness_line(bill))
	var own := RequestLines.own_party_line(bill, str(DataDB.player.get("party", "")))
	if not own.is_empty():
		rows.append(UiKit.line(own))
	var reward_chips := RequestLines.reward_entries(row, ally, bool(composed["amended"]))
	if not reward_chips.is_empty():
		rows.append(UiKit.line(Text.say("request.reward_heading")))
		rows.append(OrgChip.row(reward_chips, true))
	if bool(composed["amended"]):
		rows.append(UiKit.line(Text.say("request.amended", {"percent": Levers.whole("patron_amend_reward_percent")}), "SmallLabel"))

	var accept := UiKit.action_button(Text.say("request.accept"), "", _on_request_accept.bind(patron_bill_id), 110.0)
	accept.name = "RequestAcceptButton"

	var live := row.duplicate()
	live["components"] = PatronLevel.compose(patron_bill_id, GameState.enacted_components)["component_ids"]
	var options := PatronRequests.amend_options(live, ComposedBill.index(DataDB.bill_components), GameState.enacted_components)
	if not options.is_empty() and replace.is_empty():
		rows.append(UiKit.heading(Text.say("request.amend_title")))
		rows.append(UiKit.line(Text.say("request.amend_note", {"percent": Levers.whole("patron_amend_reward_percent")}), "SmallLabel"))
		var by_id := ComposedBill.index(DataDB.bill_components)
		for option: Dictionary in options:
			var swap := UiKit.action_button(Text.say("request.amend_option", {
				"old": str((by_id.get(option["replace"], {}) as Dictionary).get("short_label", option["replace"])),
				"new": str((by_id.get(option["with"], {}) as Dictionary).get("short_label", option["with"]))}), "",
				_open_request.bind(patron_bill_id, str(option["replace"]), str(option["with"])), 90.0)
			swap.name = "RequestAmend_" + str(option["with"])
			rows.append(swap)
	elif not replace.is_empty():
		var undo := UiKit.action_button(Text.say("request.amend_undo"), "", _open_request.bind(patron_bill_id, "", ""), 90.0)
		undo.name = "RequestAmendUndoButton"
		rows.append(undo)

	var decline := UiKit.action_button(Text.say("request.decline", {"count": PatronRequests.decline_cost(
		str(row.get("kind", PatronRequests.FAVOR)), DataDB.balance), "org": org_name}), "",
		_on_request_decline.bind(patron_bill_id), 90.0)
	decline.name = "RequestDeclineButton"
	# A pop-up card: Carry it is the filled button, Decline (with its cost) the last, and the amend options scroll in the body.
	var foot: Array[Control] = [accept, decline]
	_request_panel.open_card({"tag": Text.say("request.title"), "title": str(bill.get("bill_name", "")), "body": rows,
		"buttons": foot, "primary": 0})


## What the player's influence still lacks for this bill's vote, today
## (component plan 4.1, 2026-11-03): the same line the Floor Vote screen shows.
func _readiness_line(bill: Dictionary) -> Control:
	var line := UiKit.line(RequestLines.readiness_line(bill, DataDB.vote_influence_triggers,
		RunParties.effective_meta(GameState), GameState.booster_standing,
		Levers.whole("vote_influence_default_threshold")), "SmallLabel")
	line.name = "InfluenceReadiness"
	return line


## Draft a Bill: the chosen parts, a preview of the bill, the Draft button,
## then the organizations to take parts from (and one organization's parts
## when it is open). `fresh` starts over with nothing chosen.
func _open_draft(fresh: bool = false) -> void:
	if fresh:
		_draft_ids = []
		_draft_org = ""
		_draft_extra_visit = false
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	rows.append(_ground_line(Text.say("draft.intro", {
		"xp": Levers.whole("draft_bill_xp_cost"),
		"funds": Phrase.with_separators(Levers.whole("draft_bill_funds_cost"))}), look))

	rows.append(_draft_bill_card(look))
	if _draft_ids.size() >= DraftBill.MIN_PARTS:
		rows.append(_draft_preview_card(look))
	# Draft it: the button the frame fixes at the foot while the cards scroll (greyed with its reason).
	var go := UiKit.action_button(Text.say("draft.go"), RunPatron.draft_refusal(GameState, _draft_ids, _draft_extra_visit), _on_draft_go, OfficeFrameStyles.touch_height())
	go.name = "DraftGoButton"
	rows.append(_draft_parts_card(look))

	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": Text.say("draft.title"),
		"subtitle": "",
		"chips": [Text.say("office.funds", {"count": int(GameState.meta.get("Funds", 0))}), Text.say("office.xp", {"count": GameState.xp})],
		"rows": rows,
		"footer": go,
	})
	if not _draft_org.is_empty():
		frame.on_back = _draft_open_org.bind("")
	_draft_panel.open_frame(frame)


## The draft screen's first card: the parts chosen so far.
func _draft_bill_card(look: Dictionary) -> Control:
	var by_id := ComposedBill.index(DataDB.bill_components)
	# --- your bill: the parts chosen, each removable, and the committee the first one decides (P14b, 2026-11-20: cards on the frame)
	var mine_card := OfficeFrameStyles.card(look, Text.say("draft.parts_heading"))
	mine_card.name = "DraftBillCard"
	var mine := mine_card.get_node("Column") as VBoxContainer
	if _draft_ids.is_empty():
		mine.add_child(UiKit.line(Text.say("draft.no_parts"), "SmallLabel"))
	for id: Variant in _draft_ids:
		var part: Dictionary = by_id.get(str(id), {})
		var remove := UiKit.action_button(Text.say("draft.part_selected", {
			"label": str(part.get("short_label", id)), "phrase": str(part.get("phrase", ""))}), "",
			_draft_toggle.bind(str(id)), 90.0)
		remove.name = "DraftRemove_" + str(id)
		mine.add_child(_dress_profile_button(remove, look))
	if not _draft_ids.is_empty():
		# The first part decides the hearing committee (component plan 4.4, 2026-11-03).
		var first: Dictionary = by_id.get(str(_draft_ids[0]), {})
		var committee := str(DataDB.get_stage(str(first.get("hearing_stage", ""))).get("name_en", ""))
		if not committee.is_empty():
			var hearing := UiKit.line(Text.say("draft.hearing", {"committee": committee}), "SmallLabel")
			hearing.name = "DraftHearing"
			mine.add_child(hearing)
	return mine_card


## The draft screen's preview card. It also turns the extra visit off when the bill has no one left to win over.
func _draft_preview_card(look: Dictionary) -> Control:
	# --- if it passes: the vote, what influence it needs, what it does, and the extra visit
	var preview_card := OfficeFrameStyles.card(look, Text.say("draft.effects_heading"))
	preview_card.name = "DraftPreviewCard"
	var preview := preview_card.get_node("Column") as VBoxContainer
	var bill := DraftBill.bill_for(_draft_ids)
	preview.add_child(UiKit.line(RequestLines.default_vote_line(bill)))
	preview.add_child(UiKit.line(Text.say("request.influence_needed"), "SmallLabel"))
	preview.add_child(_readiness_line(bill))
	var own := RequestLines.own_party_line(bill, str(DataDB.player.get("party", "")))
	if not own.is_empty():
		preview.add_child(UiKit.line(own))
	var draft_chips: Array = []
	for effect: Dictionary in (bill.get("effects", []) as Array):
		var org_id := str(effect.get("target", ""))
		if DataDB.get_booster(org_id).is_empty():
			continue
		draft_chips.append({"id": org_id, "delta": int(effect.get("delta", 0))})
	if not draft_chips.is_empty():
		preview.add_child(OrgChip.row(OrgChip.merged(draft_chips), true))
	# An extra member visit, just before the vote: a second Member Visit and Win Over a Member pair (2026-11-05). Costs hours
	# and XP; refused, with a reason, when no member is left to win over.
	var extra_hours := TimeClock.units_for_stage(DataDB.get_stage(MpVisit.VISIT_STAGE)) \
		+ TimeClock.units_for_stage(DataDB.get_stage(MpVisit.FIGHT_STAGE))
	var extra_args := {"count": extra_hours, "xp": DraftBill.extra_visit_xp_cost()}
	var extra_refusal := DraftBill.extra_visit_refusal(_draft_ids)
	if not extra_refusal.is_empty():
		_draft_extra_visit = false   # parts changed to a bill with no one left to win over
	var extra := UiKit.action_button(
		Text.say("draft.extra_visit_on" if _draft_extra_visit else "draft.extra_visit_off", extra_args),
		extra_refusal, _draft_toggle_extra_visit, 90.0)
	extra.name = "DraftExtraVisit"
	preview.add_child(_dress_profile_button(extra, look))
	return preview_card


## The draft screen's last card: where to take parts from.
func _draft_parts_card(look: Dictionary) -> Control:
	# --- add a part from: the organizations with their standing, or one organization's parts
	var parts_card := OfficeFrameStyles.card(look, Text.say("draft.orgs_heading") if _draft_org.is_empty()
		else str(DataDB.get_booster(_draft_org).get("name_en", _draft_org)))
	parts_card.name = "DraftPartsCard"
	var parts := parts_card.get_node("Column") as VBoxContainer
	if _draft_org.is_empty():
		_add_draft_organizations(parts, look)
	else:
		_add_draft_components(parts, look)
	return parts_card


## Every organization that offers bill parts, best standing first.
func _add_draft_organizations(parts: VBoxContainer, look: Dictionary) -> void:
	var owners := {}
	for component: Dictionary in DataDB.bill_components:
		owners[str(component.get("owner", ""))] = true
	var org_ids: Array = owners.keys()
	org_ids.sort_custom(func(a: String, b: String) -> bool:
		return int(GameState.booster_standing.get(a, 0)) > int(GameState.booster_standing.get(b, 0)))
	for org_id: String in org_ids:
		var button := UiKit.action_button(Text.say("draft.org_row", {
			"org": str(DataDB.get_booster(org_id).get("name_en", org_id)),
			"standing": int(GameState.booster_standing.get(org_id, 0))}), "",
			_draft_open_org.bind(org_id), 90.0)
		button.name = "DraftOrg_" + org_id
		parts.add_child(_with_booster_icon(org_id, _dress_profile_button(button, look)))


## The open organization's parts; Back leads to the list of organizations.
func _add_draft_components(parts: VBoxContainer, look: Dictionary) -> void:
	for component: Dictionary in DataDB.bill_components:
		if str(component.get("owner", "")) != _draft_org:
			continue
		var id := str(component.get("component_id", ""))
		var chosen := _draft_ids.has(id)
		var part_button := UiKit.action_button(Text.say(
			"draft.part_chosen" if chosen else "draft.part_row", {
				"label": str(component.get("short_label", id)), "phrase": str(component.get("phrase", ""))}), "",
			_draft_toggle.bind(id), 90.0)
		part_button.name = "DraftPart_" + id
		parts.add_child(_dress_profile_button(part_button, look))


func _draft_open_org(org_id: String) -> void:
	_draft_org = org_id
	_open_draft()


## Takes a part in or out of the draft (three at most).
func _draft_toggle(component_id: String) -> void:
	if _draft_ids.has(component_id):
		_draft_ids.erase(component_id)
	elif _draft_ids.size() < DraftBill.MAX_PARTS:
		_draft_ids.append(component_id)
	_open_draft()


func _draft_toggle_extra_visit() -> void:
	_draft_extra_visit = not _draft_extra_visit
	_open_draft()


func _on_draft_go() -> void:
	if not RunPatron.start_draft(GameState, _draft_ids, _draft_extra_visit):
		_report.text = GameState.last_level_start_refusal if not GameState.last_level_start_refusal.is_empty() \
			else Text.say("draft.cannot_start")
		_draft_panel.close()
		return
	_draft_panel.close()
	_levels_panel.close()
	SceneChange.to(get_tree(), StageRouting.LEVEL_INTRO_SCENE)


func _on_request_accept(patron_bill_id: String) -> void:
	if not RunPatron.start_patron_level(GameState, patron_bill_id, _request_replace, _request_with):
		_request_panel.close()
		_report.text = GameState.last_level_start_refusal if not GameState.last_level_start_refusal.is_empty() \
			else Text.say("request.cannot_start")
		return
	_request_panel.close()
	_levels_panel.close()
	# The sponsor's own accepting line (W-7), as a brief notice over the next screen.
	var accepted := _patron_answer_line(patron_bill_id, "accept_line")
	if not accepted.is_empty():
		Layout.flash(accepted)
	SceneChange.to(get_tree(), StageRouting.LEVEL_INTRO_SCENE)


## A sponsor's accept or decline line with its organization and bill named.
func _patron_answer_line(patron_bill_id: String, field: String) -> String:
	var row := PatronLevel.patron_bill(patron_bill_id)
	var org := str(row.get("organization", ""))
	var composed := PatronLevel.compose(patron_bill_id, GameState.enacted_components)
	var bill_name := str((composed.get("bill", {}) as Dictionary).get("bill_name", ""))
	return RequestLines.patron_line(row, field, str(DataDB.get_booster(org).get("name_en", org)), bill_name)


func _on_request_decline(patron_bill_id: String) -> void:
	var declined_line := _patron_answer_line(patron_bill_id, "decline_line")
	RunPatron.decline_patron_bill(GameState, patron_bill_id)
	_request_panel.close()
	_show_levels()
	_refresh_resources()
	if not declined_line.is_empty():
		_report.text = declined_line


## One level in the list: its name, its hours, and its button; Living Office draws it as a folder
## (P9, 2026-11-17). The rules and the refusal text are the same in every style.
func _level_row(level: Dictionary) -> Control:
	return LevelFolder.wrap_for_style(_level_row_plain(level), level)


func _level_row_plain(level: Dictionary) -> Control:
	var box := UiKit.tight_column()
	box.name = "Level_" + str(level.get("level_id", ""))

	# Neither the level ID nor a stage count is shown — Cameron, 2026-09-26:
	# the count in particular read as wrong for almost every level (it named
	# 10 no matter how many stages a level actually had) because levels.json
	# writes an unused stage_N slot as an explicit JSON null rather than
	# leaving the key out, and str(null) is the literal text "<null>", never
	# empty — the count was silently always 10. Simplest fix and the one
	# asked for: just the name, which is what a player actually reads.
	box.add_child(UiKit.line(str(level.get("description", ""))))
	# How long it takes, so the list answers "can I fit it" before the button does (all styles).
	box.add_child(UiKit.line(Text.say("office.level_hours_line", {"count": RunOffices.level_total_hours(GameState, level)}), "SmallLabel"))
	# Where it starts, and that a mixed level's trips are in its hours (two offices, 2026-11-20).
	var place_line := TravelText.level_badge(level.get("location"))
	var trip_hours := RunOffices.level_trip_hours(GameState, level)
	if trip_hours > 0:
		place_line = "%s · %s" % [place_line, Text.say("office.level_travel_line", {"count": trip_hours})]
	if not CityLook.abroad() or trip_hours > 0:   # a city's list holds only its own levels, under its name
		box.add_child(UiKit.line(place_line, "SmallLabel"))
	var level_bill := str(DataDB.get_floor_vote(str(level.get("level_id", ""))).get("bill_id", ""))
	if not level_bill.is_empty() and RunPledges.is_pledged(GameState, level_bill):
		box.add_child(UiKit.line(Text.say("pledge.level_row"), "SmallLabel"))
	# A sponsored bill with a deadline says by when it must be moved (2026-12-17).
	var deadline_day := RunLevel.level_deadline_day(GameState, str(level.get("level_id", "")))
	if deadline_day >= 0:
		box.add_child(UiKit.line(Text.say("office.level_deadline", {"date": WeekCalendar.date_label(deadline_day)}), "SmallLabel"))
	# A level with a tipped room says so (P16).
	var tipped := RunVenues.tipped_rooms(GameState, level)
	if tipped > 0:
		var badge := UiKit.line(Text.say("tips.badge_one") if tipped == 1 else Text.say("tips.badge_many", {"count": tipped}), "SmallLabel")
		badge.name = "TipBadge"
		box.add_child(badge)

	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 90)

	# The calendar comes first: a weekend takes only weekend levels that fit,
	# and a finished work week takes none.
	var calendar_refusal := RunCalendar.level_calendar_refusal(GameState, level)
	if not calendar_refusal.is_empty():
		button.text = calendar_refusal
		button.disabled = true
		box.add_child(button)
		return box

	# A locked or cooling-down level is SHOWN, not hidden — the same choice
	# the card and Staff shops make: a player should see what is coming, not
	# have it quietly vanish. Nothing below runs while rules.json's
	# "level_gating_enabled" is off, which is today's default, so a plain
	# "Look it over" is what every existing playtest still sees.
	if DataDB.get_rule("level_gating_enabled", false):
		var level_id := str(level.get("level_id", ""))
		var cooldown := Ledger.level_cooldown_remaining(
			level, GameState.time_units, GameState.level_cleared_units)

		if cooldown > 0:
			button.text = Text.say("office.level_cooldown", {"count": cooldown})
			button.disabled = true
		elif not Ledger.is_level_unlocked(level, GameState.levels_unlocked, GameState.staff_hired):
			var cost := Ledger.level_unlock_cost(level, GameState.staff_hired)
			var refusal := Ledger.level_unlock_refusal(
				level, GameState.levels_unlocked, GameState.staff_hired, GameState.xp, Text.phrase())
			if refusal.is_empty():
				button.text = Text.say("office.level_unlock_cost", {"cost": cost})
				button.pressed.connect(_on_unlock_level.bind(level_id))
			else:
				button.text = refusal
				button.disabled = true
			box.add_child(button)
			return box

	button.text = Text.say("office.look_it_over")
	button.pressed.connect(_on_level_chosen.bind(level))
	box.add_child(button)
	return box


## Spends XP to unlock a level, then rebuilds the panel so the price and what
## is left are current — the same shape as every other purchase here.
func _on_unlock_level(level_id: String) -> void:
	_after_spending(RunPurchases.unlock_level(GameState, level_id), _show_levels)


## A level begun from somewhere other than the list (an organization's hall): straight to its briefing.
func open_level_briefing(level: Dictionary) -> void:
	_on_level_chosen(level)


func _on_level_chosen(level: Dictionary) -> void:
	_chosen_level = level
	_travel_modes = []
	_levels_panel.close()
	_show_briefing()


func _show_briefing() -> void:
	if _chosen_level.is_empty():
		_show_levels()
		return

	var expanded := BattleSetup.expand_level(_chosen_level)
	var runner := LevelRunner.new(expanded)
	if not runner.is_valid():
		_report.text = Text.say("office.level_cannot_start", {"problems": "\n• ".join(Array(runner.problems()))})
		return

	# What the level says before the player goes in (P12, 2026-11-19, Cameron). LevelBriefing gathers the numbers
	# from the same rules the briefing always read (a room marked "Reveal In Briefing: No" stays out, its hours
	# still counted), with the week's hours around the level and the reason the level cannot start; the panel draws
	# them in the active style. The reading stays here, the drawing is LevelBriefingPanel's.
	var cfg := RunCalendar.calendar_config(GameState)
	var phase := str(GameState.calendar["phase"])
	var context := {
		"hours_left": WeekCalendar.hours_left(GameState.calendar, cfg),
		"pool": WeekCalendar.pool_hours(phase, cfg),
		"phase": phase,
		"purpose": LevelPurpose.resolve(_chosen_level, GameState.staff_hired, DataDB.staff),
		"refusal": _level_refusal(_chosen_level),
		"location": TravelText.level_badge(_chosen_level.get("location")) if Offices.normalize(_chosen_level.get("location")) != Offices.EITHER else "",
		"travel_hours": RunOffices.level_trip_hours(GameState, _chosen_level, _travel_modes),
		"travel_trips": Travel.level_trips(_chosen_level),
		"travel_rows": RunOffices.level_travel_rows(GameState, _chosen_level, _travel_modes),
		"room_tips": _room_tips(expanded),
		"countries": InternationalModel.briefing_countries(expanded),
		"funds_limit": RunMeta.funds_limit(GameState),
		"funds_room": RunMeta.funds_limit(GameState) - int(GameState.meta.get("Funds", 0)),
		"bar_lines": InternationalModel.briefing_lines(expanded) + (CampaignNotices.terms_lines(RunHall.terms(GameState, str(_chosen_level["hall"]["host"]))) if _chosen_level.has("hall") else (CampaignNotices.debate_lines() if _chosen_level.has("debate") else [] as Array[String])),
	}
	_briefing_panel.open_brief(LevelBriefing.build(expanded, GameState.difficulty, DataDB.balance_base, context))


## The held rhetoric tips for each room of an expanded level, {stage_id: [tips]} (P16, 2026-11-23).
func _room_tips(expanded: Dictionary) -> Dictionary:
	var out := {}
	for stage: Dictionary in expanded.get("stages", []):
		var stage_id := str(stage.get("stage_id", ""))
		var tips := RunVenues.tips_for_stage(GameState, stage_id)
		if not tips.is_empty():
			out[stage_id] = tips
	return out


## Start: choose a level — or, when a saved run stopped between the stages
## of one, go straight back into it.
func _on_start_pressed() -> void:
	if RunLevel.is_in_level(GameState):
		SceneChange.to(get_tree(), StageRouting.resume_scene())
		return
	_show_levels()


## Back from a level's briefing returns to the list of levels, not the bare
## Office (2026-10-28, Cameron). Going in also closes the panel, and closed
## fires before confirmed, so the check waits a frame and reads the flag
## _on_start() sets.
func _on_briefing_closed() -> void:
	_briefing_went_in = false
	_back_to_levels_if_not_started.call_deferred()


func _back_to_levels_if_not_started() -> void:
	if _briefing_went_in:
		return
	if not _event_launch.is_empty():
		# Back from an event level's briefing: the event again, as it was.
		var launch := _event_launch
		_event_launch = {}
		_present_event(str(launch["event_id"]), bool(launch["arrived"]), true)
		return
	_show_levels()


## The encounter before a mixed level is dealt with: now the level begins.
func _after_encounter_closed() -> void:
	if not _start_after_encounter:
		return
	_start_after_encounter = false
	_encounter_cleared = true
	_on_start()


func _on_start() -> void:
	_briefing_went_in = true
	var elsewhere := RunOffices.level_office_refusal(GameState, _chosen_level)
	if not elsewhere.is_empty():
		_event_launch = {}
		_report.text = elsewhere
		return
	# A level that would still be running when an Optional Decision!'s window closes asks first (P15, 2026-11-23, Cameron): the
	# player may still go on. (A Mandatory Decision! refuses the level in the list before this point.)
	if not _clash_accepted:
		var clash := RunCalendar.optional_decision_clash(GameState, RunOffices.level_total_hours(GameState, _chosen_level, _travel_modes))
		if not clash.is_empty():
			_show_clash_card(clash)
			return
	_clash_accepted = false
	var expanded := BattleSetup.expand_level(_chosen_level)
	var runner := LevelRunner.new(expanded)
	if not runner.is_valid():
		_event_launch = {}
		_report.text = Text.say("office.level_cannot_start", {"problems": "\n• ".join(Array(runner.problems()))})
		return

	# A mixed level's trips may bring an encounter on the train (one roll, when any of them is by rail): it is
	# shown first, and the level begins when the player has dealt with it (two offices, slice 4, 2026-11-20).
	if Travel.level_trips(_chosen_level) > 0 and not _encounter_cleared:
		var encounter := RunOffices.roll_level_encounter(GameState, _chosen_level, _travel_modes)
		if not encounter.is_empty():
			_start_after_encounter = true
			_event_panel.closed.connect(_after_encounter_closed, CONNECT_ONE_SHOT)
			_present_event(encounter, true)
			return
	_encounter_cleared = false

	# Started from an event choice: the choice is taken now (its rewards and
	# the event's own hours), then its level begins (2026-10-31).
	if not _event_launch.is_empty():
		RunEvents.apply_event_choice(GameState, str(_event_launch["event_id"]), str(_event_launch["letter"]))
		_event_launch = {}

	# A mixed level's trips between the offices come off the week as it begins (two offices, 2026-11-20).
	RunOffices.pay_level_travel(GameState, _chosen_level, _travel_modes)
	# A level a Decision! scene started is no longer waiting (phase 3).
	RunScenes.finish_activation(GameState, str(_chosen_level.get("level_id", "")))

	# The runner is handed over rather than rebuilt, so the level keeps its
	# place and its carried buffs as the battle screen moves through it.
	RunLevel.begin_level(GameState, runner)

	# A hired staff member with a written line for this level gets one beat
	# to say it before the level begins (2026-09-27) — skipped entirely when
	# nobody has anything to say, so a level with no intro content plays
	# exactly as it always has. A level that names a Floor Vote bill always
	# gets this beat too (2026-10-01), even with nothing staff has to say,
	# since that's also where the bill-lean choice lives.
	var level_id := str(runner.level.get("level_id", ""))
	var cues := LevelIntroCues.resolve(DataDB.level_intros, level_id,
		GameState.staff_hired, DataDB.staff)
	var has_bill := not DataDB.get_level_subject(level_id).is_empty()   # a bill or a topic: the lean pick lives on the intro screen
	# Every level with a Level Purpose opens on it (2026-11-04, Cameron).
	var has_purpose := not LevelPurpose.text_for(DataDB.get_level(level_id)).is_empty()
	if cues.is_empty() and not has_bill and not has_purpose:
		SceneChange.to(get_tree(), StageRouting.scene_for(runner.current_stage()))
	else:
		SceneChange.to(get_tree(), StageRouting.LEVEL_INTRO_SCENE)


## An event's typed date (YYYY.MM.DD in the workbook) as the calendar square shows it.
func _event_date_label(typed: String) -> String:
	var number := WeekCalendar.parse_date(typed)
	return typed if number < 0 else WeekCalendar.date_label(number)

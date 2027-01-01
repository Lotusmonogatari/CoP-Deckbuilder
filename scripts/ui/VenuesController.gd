class_name VenuesController
extends Node
## Capitol venues on the Office screen (P16, 2026-11-23, Cameron): the Step out button, the place map, a venue's screen, the line
## pop-up and the Tips you hold pop-up. The Office owns one of these and hands it what it needs; the rules are VenueRules, VenueLines
## and RhetoricTips, the state is GameState's. Every sentence is a Text row.

## The Speech Coach's page is the existing Rhetoric Training page; the Office opens it (a Callable with no arguments).
var _open_coach_page: Callable
## A callback the Office gives to refresh its resources line after hours are spent.
var _on_spent: Callable
var _office: Control
var _step_button: Button
## Catch Up on Paperwork, beside Step out (2026-11-25): an hour at the desk with a small chance of a standing point.
var _paperwork_button: Button
## What to do when the lunch result card closes (listen in), instead of redrawing the venue.
var _after_result: Callable
var _paperwork_panel: Overlay
var _map_panel: Overlay
var _venue_panel: Overlay
var _line_panel: Overlay
var _tips_panel: Overlay
## The tracks screen of the Capitol's station, over the concourse (so its Back control returns to the concourse).
var _tracks_panel: Overlay
## What was just done at a venue (a costed activity's result card), over the venue's screen.
var _result_panel: Overlay
var _result_venue := ""
## What a shop abroad sells (the gift hall), over the venue's screen.
var _goods_panel: Overlay
## The Library's two tabs and the Codex reader (P18).
var _library: LibraryController
## The Campaign Office (P20): its screens, the Donate card and the phase banners.
var _campaign: CampaignController
## The scene behind an overheard line spoken by a person with a picture (VenueSceneViews), or null.
var _scene: Control
## Where Continue leads after an overheard line ({"venue", "screen"}), or {} when the pop-up is an ordinary line.
var _continue_to: Dictionary = {}
## What a station's screens call on the Office: the trip's mode, confirm and go (see StationViews).
var _trip_hooks: Dictionary = {}
## The venue whose line pop-up is up (Keep listening needs to know which).
var _current_venue := ""


## The venue the player is in (its page or a line heard there), and the offer of the CD of the song that played there.
var _at_venue := ""
var _stage_offer: StageOffer


## Builds the panels on the Office and the Step out button under `after_button`.
func setup(office: Control, after_button: Button, open_coach_page: Callable, on_spent: Callable, trip_hooks: Dictionary = {}) -> void:
	_office = office
	_open_coach_page = open_coach_page
	_on_spent = on_spent
	_trip_hooks = trip_hooks
	name = "VenuesController"
	office.add_child(self)
	_map_panel = _panel("VenueMapPanel")
	_venue_panel = _panel("VenuePanel")
	_venue_panel.closed.connect(_refresh_map_chips)
	_line_panel = _panel("VenueLinePanel")
	_line_panel.dismissable = true
	_line_panel.confirmed.connect(_on_keep_listening)
	_line_panel.closed.connect(_on_line_closed)
	_tips_panel = _panel("TipsPanel")
	_tracks_panel = _panel("StationTracksPanel")
	_paperwork_panel = _panel("PaperworkPanel")
	_paperwork_panel.confirmed.connect(_paperwork_confirmed)
	_result_panel = _panel("VenueResultPanel")
	_result_panel.closed.connect(_on_result_closed)
	_goods_panel = _panel("GoodsPanel")
	_stage_offer = StageOffer.new()
	_stage_offer.setup(_panel("StageOfferPanel"), func() -> void:
		_on_spent.call()
		if _venue_panel.visible and _in_venue(_stage_offer.venue_id):
			show_venue(_stage_offer.venue_id))   # the Funds on its page are today's
	Audio.song_finished.connect(func(file: String) -> void:
		if _in_venue(_stage_offer.venue_id):
			_stage_offer.song_ended(file))
	_library = LibraryController.new()
	_library.setup(office, self, _venue_panel, _chips)
	_campaign = CampaignController.new()
	_campaign.setup(office, self, _venue_panel, _chips, hours_spent)
	_step_button = Button.new()
	_step_button.name = "StepOutButton"
	_step_button.set_meta("party_outline", true)
	_step_button.text = Text.say("venue.step_out")
	_step_button.custom_minimum_size = after_button.custom_minimum_size
	_step_button.size_flags_horizontal = after_button.size_flags_horizontal
	_step_button.pressed.connect(show_map)
	_paperwork_button = Button.new()
	_paperwork_button.name = "PaperworkButton"
	_paperwork_button.set_meta("party_outline", true)
	_paperwork_button.custom_minimum_size = after_button.custom_minimum_size
	_paperwork_button.size_flags_horizontal = after_button.size_flags_horizontal
	_paperwork_button.pressed.connect(_do_paperwork)
	# Step out and Catch Up on Paperwork share one row under the Office's buttons (Cameron's idea: the paperwork button beside Step out).
	var row := HBoxContainer.new()
	row.name = "StepOutRow"
	row.add_theme_constant_override("separation", 16)
	after_button.get_parent().add_child(row)
	after_button.get_parent().move_child(row, after_button.get_index() + 1)
	for button: Button in [_step_button, _paperwork_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Each takes half the row and wraps its words, so the two never push the Office wider than the screen at the large text size.
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.x = 0.0
		row.add_child(button)
	refresh_button()


func _panel(panel_name: String) -> Overlay:
	var panel := Overlay.new()
	panel.name = panel_name
	_office.add_child(panel)
	return panel


## Step out shows at both offices; when it cannot be used (a level, a full week) it is only greyed (Cameron, 2026-12-04: a reason written on
## the button made it two lines taller and pushed the lower block into the Market button). The reason stays as the button's tooltip.
func refresh_button() -> void:
	if _step_button == null:
		return
	var why := RunVenues.step_out_refusal(GameState)
	_step_button.disabled = not why.is_empty()
	_step_button.visible = RunBeginner.has_button(GameState, BeginnerOffice.STEP_OUT)
	_step_button.text = Text.say("venue.step_out")
	_step_button.tooltip_text = why
	_refresh_paperwork()
	_refresh_map_chips()


## The Step out map stays drawn under every venue screen, so its chips (hours left, place) went stale once a venue spent hours (a
## tester's report, 2026-12-06: the map said 4 hours left while the concourse said 0). Every spend ends in refresh_button, and a
## venue panel closing lands here too, so the map's chips are always read fresh.
func _refresh_map_chips() -> void:
	if _map_panel == null:
		return
	var frame := _map_panel.current_frame()
	if frame == null:
		return
	if CityLook.abroad() and _map_panel.visible and str(frame.get_meta("bars", "")) != _bars_now():
		_show_city_map.call_deferred()   # an alignment bar on the map has moved
		return
	frame.set_chips(_chips())


func _bars_now() -> String:
	return ",".join(RunBars.running_ids().map(func(id: String) -> String: return str(RunBars.value_of(GameState, id))))


func _refresh_paperwork() -> void:
	if _paperwork_button == null:
		return
	var activity := RunVenues.office_activity(GameState)
	_paperwork_button.visible = not activity.is_empty() and RunBeginner.has_button(GameState, BeginnerOffice.PAPERWORK)
	if activity.is_empty():
		return
	var why := RunVenues.activity_refusal(GameState, str(activity["activity_id"]))
	_paperwork_button.disabled = not why.is_empty()
	_paperwork_button.text = Text.say("paperwork.button", {"count": int(VenueRules.visit_cost(activity)["hours"])})
	_paperwork_button.tooltip_text = why


# --- Seats and meals (2026-11-25) -----------------------------------------------------------------------------------------------------
# Eat with Colleagues asks where to sit (three seats drawn for the visit) and what to eat; ordering takes the hour, gives what the two choices
# give and shows a result card, and Listen in then opens the conversation as before.

func _show_seats(venue_id: String) -> void:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = [UiKit.heading(Text.say("choice.seat_heading"))]
	for row: Dictionary in RunVenues.seat_options(GameState, venue_id):
		rows.append(VenueChoiceViews.card(look, row, Text.say("choice.sit"), _on_seat.bind(venue_id)))
	_open_choice_frame(venue_id, rows)


func _on_seat(seat_id: String, venue_id: String) -> void:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = [UiKit.heading(Text.say("choice.meal_heading"))]
	for row: Dictionary in RunVenues.meal_options(GameState, venue_id):
		rows.append(VenueChoiceViews.card(look, row, Text.say("choice.order"), _on_meal.bind(venue_id, seat_id)))
	_open_choice_frame(venue_id, rows)


func _open_choice_frame(venue_id: String, rows: Array[Control]) -> void:
	var venue := RunVenues.venue_row(GameState, venue_id)
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": str(venue.get("name", venue_id)), "subtitle": UiKit.jp(venue), "chips": _chips(), "rows": rows})
	_venue_panel.open_frame(frame)


func _on_meal(meal_id: String, venue_id: String, seat_id: String) -> void:
	var done := RunVenues.do_choice_visit(GameState, venue_id, seat_id, meal_id)
	if not bool(done["ok"]):
		show_venue(venue_id)
		return
	_on_spent.call()
	refresh_button()
	_venue_panel.close()
	_current_venue = venue_id
	_result_venue = ""
	_after_result = _hear.bind(venue_id)
	if not (done["gifts"] as Array).is_empty():
		_after_result = _show_milestones.bind((done["gifts"] as Array).duplicate(), _hear.bind(venue_id))
	var body: Array[Control] = [UiKit.line(Text.say("choice.result_seat", {"seat": str(done["seat"])})), UiKit.line(Text.say("choice.result_meal", {"meal": str(done["meal"])}))]
	var effects: Array = done["effects"]
	if effects.is_empty():
		body.append(UiKit.line(Text.say("choice.result_nothing"), "SmallLabel"))
	for line: String in effects:
		body.append(UiKit.line(line, "SmallLabel"))
	body.append(UiKit.line(Text.say("choice.result_hour"), "SmallLabel"))
	_result_panel.open_card({"tag": Text.say("choice.result_tag"), "meta": str(RunVenues.venue_row(GameState, venue_id).get("name", "")), "body": body}, "",
		Text.say("choice.result_continue"))


## Catch Up on Paperwork asks first, saying what it costs and the odds of an extra (the information standards), then does it.
func _do_paperwork() -> void:
	var activity := RunVenues.office_activity(GameState)
	if activity.is_empty():
		return
	var odds := RunVenues.chance_line(GameState, activity)
	var body: Array[Control] = [UiKit.line(Text.say("paperwork.cost", {"hours": int(VenueRules.visit_cost(activity)["hours"])}))]
	if not odds.is_empty():
		body.append(UiKit.line(odds))
	_paperwork_panel.open_card({"tag": Text.say("paperwork.tag"), "meta": str(activity.get("name", "")), "body": body}, Text.say("paperwork.do"),
		Text.say("ui.back"))


func _paperwork_confirmed() -> void:
	var activity := RunVenues.office_activity(GameState)
	if activity.is_empty():
		return
	var done := RunVenues.do_activity(GameState, str(activity["activity_id"]))
	if not bool(done["ok"]):
		refresh_button()
		return
	_on_spent.call()
	refresh_button()
	_result_venue = ""
	_after_result = Callable()
	var body: Array[Control] = [UiKit.line(str(done["text"]))]
	for line: String in done["effects"]:
		body.append(UiKit.line(line, "SmallLabel"))
	# A milestone this use reached used to be given silently here: it is told on its own card after this one.
	if not (done["gifts"] as Array).is_empty():
		_after_result = _show_milestones.bind((done["gifts"] as Array).duplicate(), Callable())
	_result_panel.open_card({"tag": Text.say("paperwork.tag"), "meta": str(activity.get("name", "")), "body": body}, "", Text.say("paperwork.back"))


# --- The place map -----------------------------------------------------------------------------------------------------------------

func show_map() -> void:
	if CityLook.abroad():
		_show_city_map()
		return
	if not RunVenues.step_out_refusal(GameState).is_empty():
		return
	if CityLook.active():
		_show_home_map()
		return
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = [UiKit.line(Text.say("venue.map_blurb"))]
	var zone := ""
	# The Capitol's places at the Capitol office; the District office's own places (its station) at the District office.
	for venue: Dictionary in RunVenues.venues_here(GameState):
		var this_zone := str(venue.get("zone", ""))
		if this_zone != zone:
			zone = this_zone
			var heading := UiKit.heading(_zone_heading(zone))
			heading.name = "Zone_" + zone.replace(" ", "")
			rows.append(heading)
		rows.append(_venue_card(look, venue))
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("venue.map_title"), "subtitle": Text.say("venue.map_subtitle_jp"), "chips": _chips(), "rows": rows})
	_map_panel.open_frame(frame)


## The city map (2026-12-25): where a visit is lived from. It is there from landing to the flight home, whatever hours are left; its way back
## leads to the Office page, with all of today's buttons.
func _show_city_map() -> void:
	var region := RunTrips.region_here(GameState)
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": str(region.get("city", "")), "subtitle": CityLook.text("art", "sign"), "title_px": UiStyle.number("shape", "map_title_px", 58.0), "ground": "map", "chips": _chips(),
		"rows": CityViews.map_rows(region, RunVenues.venues_here(GameState), _go_to),
		"foot": CityViews.map_foot(func() -> void: (_trip_hooks["levels"] as Callable).call(), func() -> void: (_trip_hooks["fly_home"] as Callable).call())})
	frame.set_meta("bars", _bars_now())
	_map_panel.open_frame(frame)


## Step out at home in a city's look (2026-12-27, Cameron): that city's cards and signs under a skyline of Sapporo drawn its way. The places are
## in the workbook's order, those in one part of town together.
func _show_home_map() -> void:
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("venue.map_title"), "subtitle": Text.say("venue.map_subtitle_jp"), "title_px": UiStyle.number("shape", "map_title_px", 58.0),
		"ground": "map", "picture": "district" if GameState.office_location == Offices.DISTRICT else "home", "chips": _chips(), "rows": CityViews.places(RunVenues.venues_here(GameState), _go_to)})
	_map_panel.open_frame(frame)


## True for the city map: it is a page the player stands on, not a pop-up in the way of what is due.
func is_standing_page(panel: Node) -> bool:
	return panel == _map_panel and CityLook.abroad()


func map_is_open() -> bool:
	return _map_panel != null and _map_panel.visible


## Under the Levels list and everything that opens over it (the city map only: elsewhere Step out is opened from the Office itself).
func seat_map_under(panel: Node) -> void:
	if CityLook.abroad() and _map_panel.get_index() > panel.get_index():
		_office.move_child(_map_panel, panel.get_index())


## What a page in a city adds to its frame: the place's picture across the top.
func _city_page(config: Dictionary, picture: String) -> Dictionary:
	if not CityLook.active():
		return config
	config["banner"] = picture
	config["title_px"] = 34.0
	return config


func _zone_heading(zone: String) -> String:
	match zone:
		"Capital Area": return Text.say("venue.zone_capital_area")
		"District": return Text.say("venue.zone_district", {"office": RunOffices.district_office_name(GameState)})
	if Offices.is_abroad(zone):
		return Text.say("trip.zone", {"city": str(RunTrips.region_here(GameState).get("city", zone))})
	return Text.say("venue.zone_capitol_building")


func _chips() -> Array:
	if CityLook.active():
		return CityViews.status_chips()
	return [TravelText.level_badge(GameState.office_location), RunCalendar.hours_left_line(GameState)]


## A venue's card on the map: its name with the Japanese accent, its blurb, and Go (or Coming soon, greyed).
func _venue_card(look: Dictionary, venue: Dictionary) -> Control:
	var venue_id := str(venue.get("venue_id", ""))
	var built := VenueRules.venue_built(DataDB.venue_activities, venue_id)
	var card := OfficeFrameStyles.card(look)
	card.name = "VenueCard_" + venue_id
	var column := card.get_node("Column") as VBoxContainer
	# The place's picture as a wide banner across the top of the card (in the season it is now), then its name and blurb, then Go
	# (Cameron chose this card over the thumbnail one, 2026-11-24).
	var banner := _picture(_venue_picture_id(venue), 230.0)
	banner.name = "VenueBanner"
	banner.fade_all_sides = true   # all four sides blur out into the card, wherever the card is on the screen
	column.add_child(banner)
	var words := UiKit.tight_column()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(words)
	# The name on its own row (it may wrap), the Japanese accent under it.
	var title := UiKit.heading(str(venue.get("name", venue_id)))
	title.custom_minimum_size.x = 0.0
	words.add_child(title)
	var jp := UiKit.line(UiKit.jp(venue), "SmallLabel")
	jp.custom_minimum_size.x = 0.0
	jp.visible = not jp.text.is_empty()
	words.add_child(jp)
	var blurb := UiKit.line(str(venue.get("blurb", "")), "SmallLabel")
	blurb.custom_minimum_size.x = 0.0
	words.add_child(blurb)
	var go := Button.new()
	go.name = "Venue_" + venue_id
	go.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
	go.text = Text.say("venue.go") if built else Text.say("venue.coming_soon")
	go.disabled = not built
	OfficeFrameStyles.dress_card_button(go, look, built)
	if built:
		go.pressed.connect(_go_to.bind(venue_id, ""))
	column.add_child(go)
	return card


## The venue's background for the season it is now (CAPITOL_GARDENS_AUTUMN and _WINTER exist; a venue with no seasonal picture
## keeps its plain one). Seasons are rules.json's table, the same one the seasonal levels and events use.
static func venue_picture_id(venue: Dictionary, month: int, table: Dictionary) -> String:
	return VenueRules.seasonal_background(str(venue.get("background", "")), Seasons.season_of(month, table),
		func(id: String) -> bool: return ArtLoader.exists(ArtLoader.folder("background") + id + ".png"))


func _venue_picture_id(venue: Dictionary) -> String:
	return picture_of(venue)


## The venue's background picture this month.
static func picture_of(venue: Dictionary) -> String:
	return venue_picture_id(venue, GameState.current_month(), DataDB.rules.get("seasons", {}))


# --- A venue's screen ---------------------------------------------------------------------------------------------------------------

func show_venue(venue_id: String) -> void:
	_at_venue = venue_id
	var venue := RunVenues.venue_row(GameState, venue_id)
	var activity := VenueRules.activity_of(DataDB.venue_activities, venue_id)
	if venue.is_empty():
		return
	# The Campaign Office has its own screens (P20).
	if CampaignController.draws(venue_id):
		_campaign.open()
		return
	# The Library has a Codex and a reference desk: two tabs.
	if LibraryController.draws(venue_id):
		_library.open(venue_id, _library_tab)
		_library_tab = LibraryController.TAB_DESK
		return
	# A venue with costed activities (the shrine, the shotengai) lists them all.
	if RunVenues.venue_activities_of(GameState, venue_id).any(func(row: Dictionary) -> bool: return VenueActivities.is_act(row)):
		_show_activities(venue)
		return
	if not VenueRules.is_built(activity):
		return
	if str(activity.get("kind", "")) == "travel":
		_show_station(venue, activity)
		return
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	var picture := PlaceholderArt.new()
	picture.name = "VenuePicture"
	picture.kind = PlaceholderArt.Kind.BACKGROUND
	picture.art_id = _venue_picture_id(venue)
	picture.custom_minimum_size = Vector2(0, 460)
	picture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.append(RoomFill.mark(picture))
	rows.append(UiKit.line(str(venue.get("blurb", ""))))
	var card := OfficeFrameStyles.card(look)
	card.name = "ActivityCard"
	var column := card.get_node("Column") as VBoxContainer
	var cost := VenueRules.visit_cost(activity)
	var cost_text := Text.say("venue.activity_cost", {"count": int(cost["hours"])}) if int(cost["hours"]) > 0 else Text.say("venue.activity_free")
	var why := RunVenues.venue_visit_refusal(GameState, venue_id)
	var button := Button.new()
	button.name = "Activity_" + venue_id
	button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
	button.text = "%s · %s" % [str(activity.get("name", "")), cost_text] if why.is_empty() else why
	button.disabled = not why.is_empty()
	OfficeFrameStyles.dress_card_button(button, look, why.is_empty())
	if why.is_empty():
		button.pressed.connect(_on_activity.bind(venue_id))
	column.add_child(button)
	if VenueRules.deals_lines(activity):
		# A look at the venue deals nothing: the counter reads today's set only if it has been dealt (P16b).
		var heard := RunVenues.venue_day_peek(GameState, venue_id)
		var counter := UiKit.line(Text.say("venue.heard_today", {"count": int(heard.get("heard", 0)), "limit": RunVenues.venue_limit(GameState)}), "SmallLabel")
		counter.name = "HeardToday"
		counter.custom_minimum_size.x = 0.0
		column.add_child(counter)
	rows.append(card)
	if CityLook.active():
		rows.erase(picture)
		picture.free()
	var frame := OfficeScreenFrame.new()
	frame.setup(_city_page({"title": str(venue.get("name", venue_id)), "subtitle": UiKit.jp(venue), "chips": _chips(), "rows": rows}, _venue_picture_id(venue)))
	_venue_panel.open_frame(frame)


## The phase banner that is due, if any (the Office asks when it opens and after the new week's report). True when one went up.
func show_campaign_banner_if_due() -> bool:
	return _campaign != null and _campaign.show_banner_if_due()


## The campaign's rows for the top of the level list (2026-12-26): Last Call, an organization's invitation, and the levels set aside.
func campaign_level_rows(on_resumed: Callable) -> Array[Control]:
	var rows: Array[Control] = []
	if _campaign == null:
		return rows
	for button: Button in [_campaign.notices.last_call_button(), _campaign.notices.debate_button(), _campaign.notices.pledges.button(), _campaign.notices.hall_button()]:
		if button != null:
			rows.append(button)
	rows.append_array(_campaign.notices.aside_rows(on_resumed))
	return rows


## The tab the Library opens on when show_venue draws it next (the Codex after a document is read in the line pop-up).
var _library_tab := LibraryController.TAB_DESK


## Hours (or XP) were spent in a venue screen the Library controller draws: the Office's resources line and the Step out button follow.
func hours_spent() -> void:
	_on_spent.call()
	refresh_button()


## Does a costed activity (the Library's Nap and reading call this).
func do_activity(activity_id: String) -> void:
	_on_do_activity(activity_id)


## The venue's activity: a chat or watch starts a visit and shows the first line; the Speech Coach opens the Rhetoric Training page.
func _on_activity(venue_id: String) -> void:
	var activity := VenueRules.activity_of(DataDB.venue_activities, venue_id)
	if str(activity.get("kind", "")) == "train":
		_venue_panel.close()
		_map_panel.close()
		_open_coach_page.call()
		return
	# A venue with seats and meals (the Cafeteria) asks where to sit and what to eat first; the hour is taken when the meal is ordered.
	if RunVenues.venue_has_choices(GameState, venue_id):
		var why := RunVenues.venue_visit_refusal(GameState, venue_id)
		if not why.is_empty():
			show_venue(venue_id)
			return
		_show_seats(venue_id)
		return
	var visit := RunVenues.venue_visit(GameState, venue_id)
	if not bool(visit["ok"]):
		show_venue(venue_id)
		return
	_on_spent.call()
	refresh_button()
	_venue_panel.close()
	_current_venue = venue_id
	_pending_gifts = (visit["gifts"] as Array).duplicate()   # a milestone is told after the first line
	_hear(venue_id)


# --- Costed activities (2026-11-24) ------------------------------------------------------------------------------------------------
# The Old Shrine, the Local Shotengai and the Library: one card for each activity, with its cost, what it gives and how many times are
# left today before it is pressed. Doing one shows a result card over the venue, and the venue screen is drawn again after it.

func _show_activities(venue: Dictionary) -> void:
	var venue_id := str(venue.get("venue_id", ""))
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = [UiKit.line(str(venue.get("blurb", "")))]
	var host := RunVenues.venue_host(venue_id)
	if not host.is_empty():
		rows = [_host_picture(venue, host), _host_words(host), rows[0]]
	elif not CityLook.active():
		rows.push_front(RoomFill.mark(_picture(_venue_picture_id(venue), 460)))
	rows.append_array(_stage_rows(venue_id))
	for activity: Dictionary in RunVenues.venue_activities_of(GameState, venue_id):
		rows.append(VenueActivityViews.card(look, activity, _on_do_activity, _on_activity))
	var frame := OfficeScreenFrame.new()
	var page := _city_page({"title": str(venue.get("name", venue_id)), "subtitle": UiKit.jp(venue), "chips": _chips(), "rows": rows}, _venue_picture_id(venue))
	if not host.is_empty():
		page.erase("banner")   # the room is drawn with its person in it, so a city look does not draw it a second time above
	frame.setup(page)
	_venue_panel.open_frame(frame)


## The room with the person who runs it standing in it (the Speech Coach, Cameron 2026-12-31; he stood on the Rhetoric Training page before).
func _host_picture(venue: Dictionary, host: Dictionary) -> Control:
	var room := _picture(_venue_picture_id(venue), 640)
	room.clip_contents = true
	var person := PlaceholderArt.new()
	person.name = "VenueHost"
	person.kind = PlaceholderArt.Kind.CHARACTER
	person.art_id = str(host.get("character_id", ""))
	person.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	person.offset_top = 40.0
	person.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.add_child(person)
	return RoomFill.mark(room)


## Under the room: the person's name with the Japanese as a muted accent beside it, and their title.
func _host_words(host: Dictionary) -> Control:
	var words := UiKit.tight_column()
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 12)
	var name_label := UiKit.heading(str(host.get("name", "")))
	name_label.name = "HostName"
	name_label.set_meta(UiKit.ONE_LINE_META, true)
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_row.add_child(name_label)
	var japanese := UiKit.line(UiKit.jp(host), "SmallLabel")
	japanese.name = "HostNameJp"
	japanese.visible = not japanese.text.is_empty()
	japanese.custom_minimum_size.x = 0.0
	japanese.set_meta(UiKit.ONE_LINE_META, true)
	japanese.autowrap_mode = TextServer.AUTOWRAP_OFF
	japanese.size_flags_vertical = Control.SIZE_SHRINK_END
	name_row.add_child(japanese)
	words.add_child(name_row)
	words.add_child(UiKit.line(str(host.get("title", "")), "SmallLabel"))
	return words


## The Stage's header: the events on today (name and blurb) and who is on stage; "Nothing is on today" when neither. Other venues add nothing.
func _stage_rows(venue_id: String) -> Array[Control]:
	var rows: Array[Control] = []
	if not RunVenues.venue_activities_of(GameState, venue_id).any(func(row: Dictionary) -> bool: return str(row.get("kind", "")) in ["listen", "perform"]):
		return rows
	var events := RunVenues.stage_events_today(GameState)
	var performers := RunVenues.stage_performers(GameState, venue_id)
	for event: Dictionary in events:
		var title := UiKit.heading(Text.say("stage.event_today", {"name": str(event.get("name", ""))}))
		title.name = "StageEvent_" + str(event.get("event_id", ""))
		title.custom_minimum_size.x = 0.0
		rows.append(title)
		if event.get("blurb") != null:
			var blurb := UiKit.line(str(event["blurb"]), "SmallLabel")
			blurb.custom_minimum_size.x = 0.0
			rows.append(blurb)
	for person: Dictionary in performers:
		var on_stage := UiKit.line(Text.say("stage.performer_today", {"name": str(person.get("name", ""))}))
		on_stage.name = "StagePerformer_" + str(person.get("character_id", ""))
		on_stage.custom_minimum_size.x = 0.0
		rows.append(on_stage)
	if events.is_empty() and performers.is_empty():
		var quiet := UiKit.line(Text.say("stage.quiet"), "SmallLabel")
		quiet.name = "StageQuiet"
		quiet.custom_minimum_size.x = 0.0
		rows.append(quiet)
	return rows


func _on_do_activity(activity_id: String) -> void:
	_pending_gifts = []
	var activity := RunVenues.venue_activity(GameState, activity_id)
	var venue_id := str(activity.get("venue_id", ""))
	var done := RunVenues.do_activity(GameState, activity_id)
	if not bool(done["ok"]):
		show_venue(venue_id)
		return
	_on_spent.call()
	refresh_button()
	# Sit and Listen and Watch the Performance end on the person standing over the Stage with their line, then back to the Stage.
	if str(activity.get("kind", "")) in ["listen", "perform"]:
		_venue_panel.close()
		_continue_to = {"venue": venue_id, "screen": ""}
		var heard: Dictionary = done["heard"]
		var extra: Array = []
		if str(activity.get("kind", "")) == "perform":
			var person := DataDB.get_area_character(str(heard.get("speaker", "")))
			extra.append(Text.say("stage.watched", {"name": str(person.get("name", ""))}))
			extra.append_array(done["effects"])
		extra.append_array(_song_lines(heard.get("music", {}), venue_id))
		# A milestone this use reached (Cameron, 2026-11-29: milestones work on every kind of activity) is told on a card of its own once the
		# person's card is gone (a tester's note, 2026-11-30), not in the person's card.
		_pending_gifts = (done["gifts"] as Array).duplicate()
		_show_heard(venue_id, {"ok": true, "kind": "overheard", "speaker": str(heard.get("speaker", "")), "text": str(heard.get("text", "")), "hint": {},
			"unlocked": str(heard.get("unlocked", "")), "last": true, "where": ""}, true, Text.say("stage.back"), extra)
		return
	_result_venue = venue_id
	if str(activity.get("kind", "")) == "shop":   # the browsing is told first, then what is for sale
		_result_venue = ""
		_after_result = _show_goods.bind(venue_id)
	var body: Array[Control] = [UiKit.line(str(done["text"]))]
	for line: String in done["effects"]:
		body.append(UiKit.line(line, "SmallLabel"))
	# A milestone comes on its own card after this one, then the venue's screen.
	if not (done["gifts"] as Array).is_empty():
		_after_result = _show_milestones.bind((done["gifts"] as Array).duplicate(), show_venue.bind(venue_id))
	_result_panel.open_card({"tag": Text.say("venue.tag_done"), "meta": str(activity.get("name", "")), "body": body}, "",
		Text.say("venue.back_to", {"venue": str(RunVenues.venue_row(GameState, venue_id).get("name", ""))}))


## The song the performer plays while the player listens (2027-01-01, Cameron): it starts, and the card names it, and its CD when it comes out.
func _song_lines(music: Dictionary, venue_id: String) -> Array[String]:
	if music.is_empty():
		return []
	var song: Dictionary = music["song"]
	_stage_offer.venue_id = venue_id
	Audio.play_song(str(song["file"]))
	var lines: Array[String] = [Text.say("stage.song", {"title": str(song["title"])})]
	if not str(music["released"]).is_empty():
		lines.append(Text.say("stage.song_cd", {"price": _yen_price(DataDB.get_shop_item(str(music["released"])))}))
	return lines


## What a shop abroad sells (the gift hall, 2026-12-24): the Market's own item cards. Leaving it goes back to the place.
func _show_goods(venue_id: String) -> void:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = [UiKit.line(Text.say("trip.goods_hint"))]
	for item: Dictionary in RunTrips.goods_here(GameState):
		var held := RunInventory.item_count(GameState, str(item["item_id"]))
		var card := MarketView.item_card(look, MarketModel.row(item, {"price_text": _yen_price}), _on_buy_goods.bind(venue_id))
		if held > 0:
			card.get_node("Column").add_child(UiKit.line(Text.say("trip.goods_held", {"count": held}), "SmallLabel"))
		rows.append(card)
	var frame := OfficeScreenFrame.new()
	var venue := RunVenues.venue_row(GameState, venue_id)
	var config := {"title": str(venue.get("name", "")), "subtitle": "", "chips": MarketModel.chips(), "rows": rows}
	if CityLook.active():
		config["banner"] = _venue_picture_id(venue)
		config["title_px"] = 34.0
		config["subtitle"] = UiKit.jp(venue)
	frame.setup(config)
	_goods_panel.open_frame(frame)   # keeps its scroll place when drawn again


func _yen_price(item: Dictionary) -> String:
	return Text.say("shop.item_price_yen", {"count": int(Items.costs(item)["Funds"])})


func _on_buy_goods(item_id: String, venue_id: String) -> void:
	RunInventory.buy_shop_item(GameState, item_id)
	SaveManager.autosave()
	_on_spent.call()
	_show_goods(venue_id)


## Milestones reached by the last activity and not yet told (the Stage's listen and perform kinds, whose person's card comes first).
var _pending_gifts: Array = []


## A milestone's own card: its words and what it gave, one card for all the milestones a use reached. `then` runs when it is closed.
func _show_milestones(gifts: Array, then: Callable) -> void:
	_pending_gifts = []
	_result_venue = ""
	_after_result = then
	var body: Array[Control] = []
	for gift: Dictionary in gifts:
		body.append(UiKit.line(str(gift["text"])))
		for line: String in gift["effects"]:
			body.append(UiKit.line(line, "SmallLabel"))
	_result_panel.open_card({"tag": Text.say("venue.tag_milestone"), "body": body}, "", Text.say("event.continue"))


## The Library's milestones (its page stays open under the card, so nothing is drawn again when it closes).
func show_milestones_over(gifts: Array) -> void:
	_show_milestones(gifts, Callable())


## The person's card is closed: any milestone is told after it. Deferred, so a confirm (which closes first and then confirms) has had its say.
func _on_line_closed() -> void:
	_clear_scene()
	_flush_milestones.call_deferred()


func _flush_milestones() -> void:
	if not _pending_gifts.is_empty():
		_show_milestones(_pending_gifts, Callable())


## Closing the result card draws the venue's screen again, so the counts and limits are today's.
func _on_result_closed() -> void:
	if _after_result.is_valid():
		var next := _after_result
		_after_result = Callable()
		next.call()
		return
	if not _result_venue.is_empty():
		var venue_id := _result_venue
		_result_venue = ""
		show_venue(venue_id)


# --- Stations (travel at the stations, 2026-11-24) ----------------------------------------------------------------------------------
# Trips leave from the stations. In each, the ways to go are listed and under the one pressed its areas, with the slider that takes the
# trip (a train, a car or a plane). The Capitol's station (Sapporo Super Station) has two screens: the concourse, with the car or plane
# and a button to the tracks, and the tracks, with the rail pass or a paid ticket and the train slider (2026-12-06, Cameron). The
# District office's station is one screen with all four ways. The trip itself (the confirm sheet, the fade card, the
# arrival) is the Office's; this draws the screens and calls it through `_trip_hooks`.

func _hooks() -> Dictionary:
	var hooks := _trip_hooks.duplicate()
	hooks["refresh"] = _redraw_station
	hooks["open"] = _open_station_mode
	return hooks


## The way of going whose areas are open on the station screen ("" for none).
var _station_mode := ""


## Pressing a way of going opens its areas under it; pressing it again closes them. The rail pass and a paid ticket also become the way the
## Office pulls the train with.
func _open_station_mode(mode: String) -> void:
	_station_mode = "" if _station_mode == mode else mode
	if _station_mode == Travel.PASS or _station_mode == Travel.TICKET:
		(_trip_hooks["set_mode"] as Callable).call(_station_mode)
	_redraw_station()


## The station screen drawn last, so a pick of the rail pass or a paid ticket draws it again.
var _station_venue := ""
var _station_on_tracks := false


func _redraw_station() -> void:
	if _station_on_tracks:
		_show_tracks(_station_venue)
	else:
		show_venue(_station_venue)


## Opens Sapporo Super Station from the End of Week card, for a player with a plane ticket.
func open_flights() -> void:
	for venue: Dictionary in DataDB.venues:
		if str(venue.get("zone", "")) != VenueRules.ZONE_DISTRICT \
				and str(VenueRules.activity_of(DataDB.venue_activities, str(venue["venue_id"])).get("kind", "")) == "travel":
			_station_mode = ""
			show_venue(str(venue["venue_id"]))
			return


## Going to a place (the Go button, or To the tracks): counts a move, and on the N-th a line is overheard first (OverheardLines); Continue then
## opens the place. The place's screen is drawn only after the line, so the move is not lost if the player leaves.
func _go_to(venue_id: String, screen: String) -> void:
	GameState.record_venue_visit(venue_id)
	var heard := RunVenues.overheard_on_move(GameState, venue_id, screen)
	SaveManager.autosave()   # the move counter changed
	if heard.is_empty():
		_enter_place(venue_id, screen)
		return
	_continue_to = {"venue": venue_id, "screen": screen}
	_show_heard(venue_id, {"ok": true, "kind": "overheard", "speaker": str(heard["speaker"]), "text": str(heard["text"]), "hint": {},
		"unlocked": str(heard["unlocked"]), "last": true, "where": ""}, true)


func _enter_place(venue_id: String, screen: String) -> void:
	_continue_to = {}
	_station_mode = ""   # a station is entered with its ways of going closed
	if screen == "tracks":
		_show_tracks(venue_id)
	else:
		show_venue(venue_id)


func _picture(art_id: String, height: float) -> PlaceholderArt:
	var picture := PlaceholderArt.new()
	picture.name = "VenuePicture"
	picture.kind = PlaceholderArt.Kind.BACKGROUND
	picture.art_id = art_id
	picture.custom_minimum_size = Vector2(0, height)
	picture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return picture


func _show_station(venue: Dictionary, activity: Dictionary) -> void:
	var venue_id := str(venue.get("venue_id", ""))
	_station_venue = venue_id
	_station_on_tracks = false
	var look := OfficeFrameStyles.look()
	var hooks := _hooks()
	# Two phases (2026-12-04, Cameron): the ways to go, and under the one pressed its areas with the slider that takes the trip. The Capitol's
	# concourse leaves the trains to the tracks screen; a District station lists all four ways on its one screen.
	var at_district := str(venue.get("zone", "")) == VenueRules.ZONE_DISTRICT
	var rows: Array[Control] = [RoomFill.mark(_picture(str(venue.get("background", "")), 460)), UiKit.line(str(venue.get("blurb", "")))]
	if not at_district:
		var tracks := Button.new()
		tracks.name = "ToTracksButton"
		tracks.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
		tracks.text = Text.say("station.to_tracks")
		OfficeFrameStyles.dress_card_button(tracks, look, true)
		TravelText.dress_mode_icon(tracks, Travel.PASS, 90.0)
		tracks.pressed.connect(_go_to.bind(venue_id, "tracks"))
		# The button's dark ink is made for a light card: loose on the dark ground its words could not be seen (a tester's report,
		# 2026-12-07), so it sits in a card like the Departures list.
		var tracks_card := OfficeFrameStyles.card(look)
		tracks_card.name = "ToTracksCard"
		(tracks_card.get_node("Column") as VBoxContainer).add_child(tracks)
		rows.append(tracks_card)
	rows.append(StationViews.departures_card(look, str(activity.get("name", "")), hooks, _station_mode, at_district))
	if _trip_hooks.has("flights") and not at_district:   # flights leave from Sapporo only
		rows.append((_trip_hooks["flights"] as Callable).call(look, hooks, _station_mode))
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": str(venue.get("name", venue_id)), "subtitle": UiKit.jp(venue), "chips": _chips(), "rows": rows})
	_venue_panel.open_frame(frame)


## The tracks: the station's second picture, the rail pass or paid ticket switch and the train slider.
func _show_tracks(venue_id: String) -> void:
	var venue := RunVenues.venue_row(GameState, venue_id)
	_station_venue = venue_id
	_station_on_tracks = true
	var look := OfficeFrameStyles.look()
	var hooks := _hooks()
	var picture_id := VenueRules.tracks_background(str(venue.get("background", "")),
		func(id: String) -> bool: return ArtLoader.exists(ArtLoader.folder("background") + id + ".png"))
	var rows: Array[Control] = [RoomFill.mark(_picture(picture_id if not picture_id.is_empty() else str(venue.get("background", "")), 460)),
		UiKit.line(Text.say("station.tracks_blurb")), StationViews.tracks_card(look, hooks)]
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("station.tracks_title"), "subtitle": Text.say("station.tracks_title_jp"), "chips": _chips(), "rows": rows})
	_tracks_panel.open_frame(frame)


## Whether the player is still in this venue: its page, a line heard there or a result card is up.
func _in_venue(venue_id: String) -> bool:
	return venue_id == _at_venue and not venue_id.is_empty() and (_venue_panel.visible or _line_panel.visible or _result_panel.visible)


## Every venue screen closed: the Office calls this when a trip begins, so the other office is what shows when the card fades.
func close_all() -> void:
	_after_result = Callable()
	_result_venue = ""   # a trip leaves; the venue screen is not drawn again behind it
	_library.close_all()
	for panel: Overlay in [_stage_offer.panel, _result_panel, _goods_panel, _tracks_panel, _line_panel, _venue_panel, _map_panel, _tips_panel]:
		if panel != null and panel.visible:
			panel.close()


# --- The line pop-up ----------------------------------------------------------------------------------------------------------------

## Reveals the next line (free of hours) and shows it; with none left, the venue's screen shows again.
func _hear(venue_id: String) -> void:
	var heard := RunVenues.venue_hear_next(GameState, venue_id)
	if not bool(heard["ok"]):
		show_venue(venue_id)
		return
	SaveManager.autosave()
	_show_heard(venue_id, heard)


## Draws a heard line. An Area Characters speaker stands over the venue's background with the card at the foot; any other line is the plain
## card over the Office (Cameron, 2026-11-25). Split from `_hear` so a screen can be drawn from a line without dealing one.
func _show_heard(venue_id: String, heard: Dictionary, overheard: bool = false, confirm_text: String = "", extra_lines: Array = []) -> void:
	_clear_scene()
	_at_venue = venue_id
	var venue := RunVenues.venue_row(GameState, venue_id)
	var pool := str(heard.get("where", ""))
	var speaker := str(heard.get("speaker", ""))
	# Anyone with a picture stands over the venue's background with a name plate (Cameron, 2026-12-03). A line with no one to show (narration,
	# a colleague, a speaker with no picture) keeps the venue's background too, with no figure and the speaker named inside the card: a tester
	# found the plain card over the Step out map "reverts to the menu screen" and should stay in the venue (2026-12-06).
	var has_figure := not speaker.is_empty() and speaker != CampaignMoments.COLLEAGUE and not ArtLoader.character_path(speaker).is_empty()
	var body: Array[Control] = []
	# No automatic "You overhear ..." lead (Cameron, 2026-11-23): a line that wants it says so in its own words.
	# A performer with no line of their own stands there without an empty pair of quotation marks.
	if not str(heard["text"]).is_empty():
		body.append(VenueViews.speaker_row(str(heard["text"]), speaker, "", not has_figure, not has_figure))
	var hint: Dictionary = heard.get("hint", {})
	if not hint.is_empty():
		body.append(VenueViews.tip_box(hint, pool))
	for extra: Variant in extra_lines:
		var extra_label := UiKit.line(str(extra), "SmallLabel")
		extra_label.custom_minimum_size.x = 0.0
		body.append(extra_label)
	var unlocked := str(heard.get("unlocked", ""))
	if not unlocked.is_empty():
		# A line that finds a document says so under its words (P18); the title is the document's own.
		var added := UiKit.line(Text.say("codex.added"), "SmallLabel")
		added.name = "CodexAdded"
		added.custom_minimum_size.x = 0.0
		body.append(added)
		var added_title := UiKit.line(unlocked, "HeaderLabel")
		added_title.name = "CodexAddedTitle"
		added_title.custom_minimum_size.x = 0.0
		body.append(added_title)
	var done := bool(heard.get("last", false))
	# The Cafeteria and the Gardens have their own tags; any other place (a line an area person speaks there) is tagged with its name.
	var tag := str(venue.get("name", "")) if pool not in ["gardens", "cafeteria"] else Text.say("venue.tag_gardens" if pool == "gardens" else "venue.tag_cafeteria")
	# An overheard line has one way on, Continue into the place: no Back, and a tap outside does not close it.
	_line_panel.show_back = not overheard
	_line_panel.dismissable = not overheard
	_line_panel.open_card({"tag": tag, "bottom": true, "body": body},
		confirm_text if not confirm_text.is_empty() else (Text.say("venue.overheard_continue") if overheard else (Text.say("venue.come_back") if done else Text.say("venue.keep_listening"))),
		Text.say("venue.back_to", {"venue": str(venue.get("name", ""))}), overheard or not done)
	# The scene sits behind the card, over an opaque ground (the pop-up's usual scrim would show the Office through the picture).
	_scene = VenueSceneViews.stand_behind(_line_panel, _venue_picture_id(venue), speaker if has_figure else "")


## The scene of the last overheard line is taken down before another line or the pop-up closing.
func _clear_scene() -> void:
	if _scene != null:
		if _scene.get_parent() != null:
			_scene.get_parent().remove_child(_scene)   # out of the tree now, so a new scene is the only one in it
		_scene.queue_free()
		_scene = null


func _on_keep_listening() -> void:
	if not _pending_gifts.is_empty():
		_show_milestones(_pending_gifts, _on_keep_listening)
		return
	if not _continue_to.is_empty():
		_enter_place(str(_continue_to["venue"]), str(_continue_to["screen"]))
		return
	if not _current_venue.is_empty():
		_hear(_current_venue)


# --- Tips you hold --------------------------------------------------------------------------------------------------------------------

func show_tips() -> void:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = [UiKit.line(Text.say("tips.rule", {"days": int(DataDB.get_rule("tips_days", 14)),
		"max": int(DataDB.get_rule("tips_max_held", 10))}), "SmallLabel")]
	var held := RunVenues.tips_held(GameState)
	if held.is_empty():
		rows.append(UiKit.line(Text.say("tips.empty")))
	for tip: Dictionary in held:
		rows.append(VenueViews.tip_row(look, tip, RunVenues.tip_days_left(GameState, tip)))
	_tips_panel.open_card({"tag": Text.say("tips.title"), "meta": Text.say("tips.count", {"count": held.size(),
		"max": int(DataDB.get_rule("tips_max_held", 10))}), "body": rows}, "", Text.say("tips.close"))

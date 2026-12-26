class_name StreetController
extends Node
## The street games from the Campaign Office (2026-12-26): the page to choose where, when and who, the page to pack the box, the game over the whole
## screen, and the page that tells how it went. CampaignController opens it from an area's card; `closed` brings the Areas tab back.

signal closed

var _office: Control
var _panel: Overlay
var _chips: Callable
var _on_spent: Callable
var _screen: Control
var _area_id := ""
var _site_id := ""
var _time_id := ""
var _staff: Array[String] = []
var _box: Dictionary = {}
var _packing := false
var _ending := false


func setup(office: Control, chips: Callable, on_spent: Callable) -> void:
	name = "StreetController"
	_office = office
	_chips = chips
	_on_spent = on_spent
	_panel = Overlay.new()
	_panel.name = "StreetPanel"
	_panel.dismissable = true
	_panel.show_back = true
	office.add_child(_panel)
	_panel.closed.connect(_on_back)


func open_stand(area_id: String) -> void:
	_area_id = area_id
	_site_id = str((RunStreet.area(area_id)["sites"] as Array)[0])
	_time_id = ""
	_box = RunOuting.last_box(GameState)
	_packing = false
	_ending = false
	_pick_open_time()
	_draw()


## The first hour that can be chosen: the one picked already, else the site's best open one.
func _pick_open_time() -> void:
	var site := RunStreet.site(_site_id)
	var best := ""
	for row: Dictionary in DataDB.times_of_day:
		var id := str(row["time_id"])
		if RunOuting.crowd_percent(GameState, site, id) <= 0 or not RunOuting.refusal(GameState, RunOuting.STAND, int(row["hours"])).is_empty():
			continue
		if id == _time_id:
			return
		if best.is_empty() or RunOuting.crowd_percent(GameState, site, id) > RunOuting.crowd_percent(GameState, site, best):
			best = id
	_time_id = best
	_staff = RunOuting.staff_for(GameState, _time_id) if not best.is_empty() else [] as Array[String]


func _draw() -> void:
	CampaignLook.begin()
	var look := CampaignViews.look()
	var site := RunStreet.site(_site_id)
	var rows: Array[Control] = []
	if _packing:
		rows = StreetChoose.pack_rows(look, GameState, _area_id, _box, _on_box, _on_buy)
	else:
		rows = StreetChoose.where_rows(look, RunStreet.area(_area_id), _site_id, _on_site)
		rows.append(StreetParts.wrapped(StreetChoose.site_note(GameState, site), 11.5, look["on_ground"], "SiteNote"))
		rows.append_array(StreetChoose.when_rows(look, GameState, site, _time_id, _on_time))
		rows.append_array(StreetChoose.who_rows(look, GameState, _time_id, _staff, _on_staff))
	var why := RunOuting.refusal(GameState, RunOuting.STAND, int(RunOuting.time_row(_time_id).get("hours", 0))) if not _time_id.is_empty() else Text.say("street.reason.no_time")
	var go := StreetParts.button(look, "StreetGo", (Text.say("street.speech.start") if _packing else Text.say("street.choose.pack")) if why.is_empty() else why, _on_go)
	go.disabled = not why.is_empty()
	OfficeFrameStyles.dress_card_button(go, look, why.is_empty())
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("street.pack.title") if _packing else Text.say("street.choose.title"), "subtitle": "", "chips": _chips.call(), "rows": rows, "foot": go})
	_panel.open_frame(frame, Text.say("ui.back"))
	CampaignLook.end()


func _on_site(site_id: String) -> void:
	_site_id = site_id
	_pick_open_time()
	_draw()


func _on_time(time_id: String) -> void:
	_time_id = time_id
	_staff = RunOuting.staff_for(GameState, time_id)
	_draw()


## Leaves one behind, or brings them (in place of anyone with the same role).
func _on_staff(staff_id: String) -> void:
	if _staff.has(staff_id):
		_staff.erase(staff_id)
	else:
		var role := str(RunCampaign._campaign_row(GameState, staff_id).get("role", ""))
		for other: String in _staff.duplicate():
			if str(RunCampaign._campaign_row(GameState, other).get("role", "")) == role:
				_staff.erase(other)
		_staff.append(staff_id)
	_draw()


func _on_box(item_id: String, change: int) -> void:
	if change > 0 and RunOuting.room_for(GameState, item_id, _box) <= 0:
		return
	_box[item_id] = maxi(0, int(_box.get(item_id, 0)) + change)
	if int(_box[item_id]) == 0:
		_box.erase(item_id)
	_draw()


func _on_buy(item_id: String) -> void:
	if RunOuting.buy_supply(GameState, item_id).is_empty():
		_box[item_id] = int(_box.get(item_id, 0)) + RunOuting.room_for(GameState, item_id, _box)
		if int(_box[item_id]) == 0:
			_box.erase(item_id)
		_on_spent.call()
		SaveManager.autosave()
	_draw()


func _on_go() -> void:
	if not _packing:
		_packing = true
		_draw()
		return
	var set_off := RunStand.begin_speech(GameState, _site_id, _time_id, _staff, _box)
	CampaignLook.begin()
	var screen := StreetSpeechScreen.new()
	screen.z_index = 100
	_office.add_child(screen)
	screen.setup(set_off["game"], set_off["outing"])
	CampaignLook.end()
	screen.finished.connect(func(game: StreetSpeech) -> void: _on_finished(RunStand.finish_speech(GameState, game, set_off["outing"])))
	_screen = screen


func _on_finished(record: Dictionary) -> void:
	_screen.queue_free()
	_screen = null
	_ending = true
	_on_spent.call()
	SaveManager.autosave()
	CampaignLook.begin()
	var look := CampaignViews.look()
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": str(RunStreet.site(str(record["site"]))["name"]) if record.has("site") else StreetViews.area_name(str(record["area"])), "subtitle": "",
		"chips": _chips.call(), "rows": StreetEnd.rows(look, record)})
	_panel.open_frame(frame, Text.say("ui.back"))
	CampaignLook.end()


## Back: from the box to the choice, from the choice (or the end page) to the Areas tab.
func _on_back() -> void:
	if _packing and not _ending:
		_packing = false
		_draw()
		return
	closed.emit()

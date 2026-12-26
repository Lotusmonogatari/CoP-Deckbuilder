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
## RunOuting.STAND or RunOuting.DRIVE: which outing the pages are for.
var _mode := RunOuting.STAND
## Which game a stand plays: SPEECH or PAVEMENT.
const SPEECH := "speech"
const PAVEMENT := "pavement"
var _game_kind := SPEECH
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


func open_drive(area_id: String) -> void:
	_mode = RunOuting.DRIVE
	_area_id = area_id
	_box = RunOuting.last_box(GameState)
	_packing = false
	_ending = false
	_draw()


func open_stand(area_id: String) -> void:
	_mode = RunOuting.STAND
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
	var rows: Array[Control] = []
	if _packing:
		rows = StreetChoose.pack_rows(look, GameState, _area_id, _box, _on_box, _on_buy)
	elif _mode == RunOuting.DRIVE:
		rows = StreetDrivePage.rows(look, GameState, _area_id)
	else:
		rows = _stand_rows(look)
	var why := _refusal()
	var go := StreetParts.button(look, "StreetGo", (_go_word() if _packing else Text.say("street.choose.pack")) if why.is_empty() else why, _on_go)
	go.disabled = not why.is_empty()
	OfficeFrameStyles.dress_card_button(go, look, why.is_empty())
	var title := Text.say("street.choose.title") if _mode == RunOuting.STAND else StreetViews.area_name(_area_id)
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("street.pack.title") if _packing else title, "subtitle": "", "chips": _chips.call(), "rows": rows, "foot": go})
	_panel.open_frame(frame, Text.say("ui.back"))
	CampaignLook.end()


func _stand_rows(look: Dictionary) -> Array[Control]:
	var site := RunStreet.site(_site_id)
	var rows := StreetChoose.game_rows(look, _game_kind, _on_game)
	rows.append_array(StreetChoose.where_rows(look, RunStreet.area(_area_id), _site_id, _on_site))
	rows.append(StreetParts.wrapped(StreetChoose.site_note(GameState, site), 11.5, look["on_ground"], "SiteNote"))
	rows.append_array(StreetChoose.when_rows(look, GameState, site, _time_id, _on_time))
	rows.append_array(StreetChoose.who_rows(look, GameState, _time_id, _staff, _on_staff))
	return rows


func _refusal() -> String:
	if _mode == RunOuting.DRIVE:
		return RunDrive.refusal(GameState, _area_id)
	if _time_id.is_empty():
		return Text.say("street.reason.no_time")
	return RunOuting.refusal(GameState, RunOuting.STAND, int(RunOuting.time_row(_time_id).get("hours", 0)))


func _go_word() -> String:
	return Text.say("drive.start") if _mode == RunOuting.DRIVE else (Text.say("street.speech.start") if _game_kind == SPEECH else Text.say("pavement.start"))


func _on_game(kind: String) -> void:
	_game_kind = kind
	_draw()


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
	CampaignLook.begin()
	if _mode == RunOuting.DRIVE:
		_start_drive()
	elif _game_kind == SPEECH:
		_start_speech()
	else:
		_start_pavement()
	CampaignLook.end()


func _start_speech() -> void:
	var set_off := RunStand.begin_speech(GameState, _site_id, _time_id, _staff, _box)
	var screen := StreetSpeechScreen.new()
	_show_game(screen)
	screen.setup(set_off["game"], set_off["outing"])
	screen.finished.connect(func(game: StreetSpeech) -> void: _on_finished(RunStand.finish_speech(GameState, game, set_off["outing"])))


func _start_pavement() -> void:
	var set_off := RunStand.begin_pavement(GameState, _site_id, _time_id, _staff, _box, Layout.street_slower())
	var screen := StreetPavementScreen.new()
	_show_game(screen)
	screen.setup(set_off["game"], set_off["outing"])
	screen.finished.connect(func(game: StreetPavement) -> void: _on_finished(RunStand.finish_pavement(GameState, game, set_off["outing"])))


func _start_drive() -> void:
	var set_off := RunDrive.begin(GameState, _area_id, _box, Layout.street_slower())
	var screen := StreetDriveScreen.new()
	_show_game(screen)
	screen.setup(set_off["game"], set_off["outing"])
	screen.finished.connect(func(game: StreetDrive) -> void: _on_finished(RunDrive.finish(GameState, game, set_off["outing"])))


func _show_game(screen: Control) -> void:
	screen.z_index = 100
	_office.add_child(screen)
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

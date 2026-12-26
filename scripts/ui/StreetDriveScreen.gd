class_name StreetDriveScreen
extends Control
## Senkyokā Drive on screen (2026-12-26): the site's painting with its people, the player's own van at the curb, the countdown and the noise in the strip,
## the box and the megaphone below, and Drive on at the top. The clock stands still while the van moves and while the game is in the background.
## StreetDrive decides everything. Emits `finished` with the game.

signal finished(game: StreetDrive)

const HEADER := 170.0
const STRIP := 104.0
const SCENE_END := 1690.0
const TALL := 620.0

var _game: StreetDrive
var _outing: Dictionary
var _look: Dictionary
var _top := 0.0
var _stage: Control
var _scene: Control
var _van: TextureRect
var _title: Label
var _sub: Label
var _clock: Label
var _noise: Label
var _warmth: Label
var _bar: ColorRect
var _says: Label
var _tray: HFlowContainer
var _on: Button
var _honk: Label
var _views: Dictionary = {}
var _picked := ""
var _moving := false
var _away := false


func setup(game: StreetDrive, outing: Dictionary) -> void:
	_game = game
	_outing = outing
	_look = OfficeFrameStyles.look()
	name = "StreetDriveScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = OfficeFrameStyles.frame_theme()
	_top = float(Layout.insets.get("top", 0))
	var ground := ColorRect.new()
	ground.color = _look["ground"]
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	_stage = Control.new()
	_stage.name = "Stage"
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_stage.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_stage.offset_top = _top + HEADER + STRIP
	_stage.offset_bottom = SCENE_END
	_build_header()
	_build_foot()
	_build_van()
	_arrive(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_away = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		_away = false


func _build_header() -> void:
	var row := StreetParts.strip("Header", 0.0, _top + HEADER, _look["ground"])
	add_child(row.get_parent())
	(row.get_parent() as PanelContainer).get_theme_stylebox("panel").content_margin_top = _top
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(names)
	_title = StreetParts.wrapped("", 16.0, _look["on_ground"], "SiteName")
	if _look.get("display_font") != null:
		_title.add_theme_font_override("font", _look["display_font"])
	names.add_child(_title)
	_sub = StreetParts.label("", 11.0, _look["on_ground_muted"], "StopLine")
	names.add_child(_sub)
	_on = StreetParts.button(_look, "DriveOn", Text.say("drive.on"), _on_drive_on, 270.0)
	_on.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_on)
	var strip := StreetParts.strip("Strip", _top + HEADER, STRIP, _look["ink"] if not _look["broadcast"] else _look["card"])
	add_child(strip.get_parent())
	var gold := Color(0.97, 0.86, 0.58)
	_clock = StreetParts.label("", 12.5, gold, "Clock")
	_clock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_child(_clock)
	_noise = StreetParts.label("", 12.5, gold, "Noise")
	strip.add_child(_noise)
	_warmth = StreetParts.label("", 12.5, gold, "Warmth")
	strip.add_child(_warmth)
	_bar = ColorRect.new()
	_bar.name = "ClockBar"
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.position = Vector2(0, _top + HEADER + STRIP - 12.0)
	_bar.size = Vector2(1080, 12)
	add_child(_bar)


func _build_van() -> void:
	_van = TextureRect.new()
	_van.name = "Van"
	var file := "%s_VAN_%d" % [GameState.protagonist_id, clampi(GameState.campaign_van_tier, 0, 2) + 1]
	var path := "res://assets/campaign/%s.png" % file
	_van.texture = load(path) if ResourceLoader.exists(path) else null
	_van.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_van.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_van.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_van.size = Vector2(560, 450)
	_van.z_index = 3
	_stage.add_child(_van)
	_honk = StreetParts.label(Text.say("drive.honk"), 26.0, Color(1, 0.95, 0.8), "Honk")
	_honk.add_theme_color_override("font_outline_color", Color(0.62, 0.10, 0.08))
	_honk.add_theme_constant_override("outline_size", 22)
	_honk.z_index = 4
	_honk.modulate.a = 0.0
	_stage.add_child(_honk)


## True for a van painted driving to the right (data/art.json "van_facing"); its writing would read backward if it were turned round.
func _faces_right() -> bool:
	var file := "%s_VAN_%d" % [GameState.protagonist_id, clampi(GameState.campaign_van_tier, 0, 2) + 1]
	return str((DataDB.art.get("van_facing", {}) as Dictionary).get(file, "right")) == "right"


func _van_spot() -> Vector2:
	return Vector2(-40.0 if _faces_right() else 1080.0 - 520.0, SCENE_END - _top - HEADER - STRIP - 430.0)


func _build_foot() -> void:
	var foot := VBoxContainer.new()
	foot.name = "Foot"
	foot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	foot.offset_top = SCENE_END + 16.0
	foot.offset_left = 28.0
	foot.offset_right = -28.0
	foot.offset_bottom = -28.0 - float(Layout.insets.get("bottom", 0))
	foot.add_theme_constant_override("separation", 16)
	add_child(foot)
	var plate := PanelContainer.new()
	plate.name = "Says"
	plate.add_theme_stylebox_override("panel", StreetParts.flat_box(_look["card"], _look["ink"], 1.5, 5.0))
	_says = StreetParts.wrapped("", 11.5, _look["ink"], "SaysText")
	_says.custom_minimum_size.y = 110.0
	_says.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.add_child(_says)
	foot.add_child(plate)
	_tray = HFlowContainer.new()
	_tray.name = "Box"
	_tray.add_theme_constant_override("h_separation", 14)
	_tray.add_theme_constant_override("v_separation", 14)
	_tray.size_flags_vertical = Control.SIZE_EXPAND_FILL
	foot.add_child(_tray)


# --- Stops ------------------------------------------------------------------------------------------------------------------------------

## Draws the stop the van is at. `moving`: the new street slides in while the van drives.
func _arrive(moving: bool) -> void:
	var stop := _game.stop()
	var site: Dictionary = stop["site"]
	_title.text = str(site["name"])
	_sub.text = Text.say("drive.stop", {"n": _game.index + 1, "total": _game.stops.size(), "area": StreetViews.area_name(str(_outing["area"]))})
	_on.text = Text.say("drive.finish") if _game.index >= _game.stops.size() - 1 else Text.say("drive.on")
	_views.clear()
	var old := _scene
	var wide := get_viewport_rect().size.x
	_scene = StreetParts.backdrop(site, {} if RunOuting.sheltered(site) else _outing["weather"], false)
	_scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.add_child(_scene)
	_stage.move_child(_scene, 0)
	var people: Array = stop["people"]
	var tall := SCENE_END - _top - HEADER - STRIP
	var slot := wide / maxi(1, people.size())
	for i in people.size():
		var view := StreetPersonView.new()
		view.setup(people[i], _look)
		view.show_move(StreetPersonView.NONE)
		view.pressed.connect(_on_person.bind(view))
		_scene.add_child(view)
		_scene.move_child(view, 1)
		var height := TALL if people.size() <= 4 else TALL * 0.88
		view.stand(height, slot)
		# Every other person stands a step back, so six fit without hiding each other.
		view.position = Vector2(slot * i, tall * (0.60 if i % 2 == 0 else 0.67) - height)
		view.z_index = i % 2
		_views[str(people[i]["id"])] = view
	_picked = ""
	_draw_box()
	_refresh()
	_says.text = Text.say("drive.hint")
	_van.position = _van_spot()
	if not moving:
		if old != null:
			old.queue_free()
		return
	_moving = true
	var way := 1.0 if _faces_right() else -1.0
	_scene.position.x = way * wide
	var slide := create_tween().set_parallel()
	slide.tween_property(_scene, "position:x", 0.0, 0.8).set_trans(Tween.TRANS_SINE)
	if old != null:
		slide.tween_property(old, "position:x", -way * wide, 0.8).set_trans(Tween.TRANS_SINE)
	slide.chain().tween_callback(func() -> void:
		if old != null:
			old.queue_free()
		_moving = false)


func _on_drive_on() -> void:
	if _moving:
		return
	if not _game.drive_on():
		StreetParts.forget_figures()
		finished.emit(_game)
		return
	_arrive(true)


# --- The clock --------------------------------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if _game == null or _game.over or _moving or _away:
		return
	var was_loud := _game.too_loud()
	if _game.tick(delta):
		_sound_horn()
	if _game.too_loud() and not was_loud:
		_too_loud()
	_refresh()


func _sound_horn() -> void:
	Haptics.confirm()
	_honk.position = Vector2(60.0 if not _faces_right() else 640.0, SCENE_END - _top - HEADER - STRIP - 170.0)
	_honk.modulate.a = 1.0
	_honk.scale = Vector2(0.7, 0.7)
	var pop := create_tween()
	pop.tween_property(_honk, "scale", Vector2.ONE, 0.15)
	pop.tween_property(_honk, "modulate:a", 0.0, 0.8)


func _too_loud() -> void:
	_picked = ""
	_says.text = Text.say("drive.too_loud")
	for view: StreetPersonView in _views.values():
		if not _game.served(str(view.person["id"])):
			view.show_word(Text.say("drive.word_too_loud"), Color(0.35, 0.33, 0.30))
	_draw_box()


func _refresh() -> void:
	var left := _game.seconds_left
	_clock.text = Text.say("drive.clock", {"seconds": ceili(left)}) if left > 0.0 else Text.say("drive.clock_honking")
	_noise.text = Text.say("drive.noise", {"noise": _game.noise(), "limit": _game.limit()})
	_warmth.text = Text.say("street.warmth", {"n": StreetViews.signed(_game.warmth)})
	var share := left / maxf(0.1, _game.countdown())
	_bar.size.x = get_viewport_rect().size.x * (share if left > 0.0 else float(_game.noise()) / maxf(1.0, _game.limit()))
	_bar.color = Color(0.30, 0.62, 0.34) if share > 0.4 else (Color(0.90, 0.66, 0.20) if left > 0.0 else Color(0.80, 0.18, 0.13))


# --- Giving -----------------------------------------------------------------------------------------------------------------------------

func _draw_box() -> void:
	for child in _tray.get_children():
		_tray.remove_child(child)
		child.queue_free()
	var enabled := not _game.too_loud()
	var megaphone := StreetWords.tool_tile(_look, "Megaphone", "CAMPAIGN_MEGAPHONE", enabled)
	megaphone.pressed.connect(_on_megaphone)
	_tray.add_child(megaphone)
	for id: String in (_outing["box"] as Dictionary).keys():
		var tile := StreetWords.item_tile(_look, id, int(_outing["box"][id]), _picked == id, enabled)
		tile.pressed.connect(_on_item.bind(id))
		_tray.add_child(tile)
	for view: StreetPersonView in _views.values():
		var id := str(view.person["id"])
		if _game.served(id) or _game.too_loud():
			continue
		if _picked.is_empty():
			view.show_word("", Color.WHITE)
			continue
		var would := RunOuting.reaction(GameState, _outing, view.person, _picked, RunOuting.sheltered(_game.stop()["site"]))
		StreetWords.show_taste(view, str(would["reaction"]) if bool(view.person["known"]) else "")


func _on_item(item_id: String) -> void:
	_picked = "" if _picked == item_id else item_id
	if not _picked.is_empty():
		_says.text = Text.say("street.pavement.give", {"item": str(DataDB.get_shop_item(item_id)["name"])})
	_draw_box()


func _on_megaphone() -> void:
	if _moving or _game.too_loud():
		return
	var fresh := _game.megaphone()
	_says.text = Text.say("drive.heard", {"count": fresh}) if fresh > 0 else Text.say("drive.heard_already")
	if _game.too_loud():
		_too_loud()
	_refresh()


func _on_person(view: StreetPersonView) -> void:
	if _moving:
		return
	var id := str(view.person["id"])
	if _picked.is_empty() or not _game.can_give(id):
		_says.text = StreetWords.about(view.person)
		return
	view.person["known"] = true
	var done := RunDrive.give(GameState, _game, _outing, view.person, _picked)
	if done.is_empty():
		return
	Haptics.confirm()
	_says.text = StreetWords.gift_line(view.person, _picked, done)
	if not (_outing["box"] as Dictionary).has(_picked):
		_picked = ""
	view.mark_asker(false)
	StreetWords.show_verdict(view, str(done["reaction"]), int(done["warmth"]))
	view.modulate = Color(0.78, 0.78, 0.82)
	_draw_box()
	_refresh()
	if _game.everyone_served():
		_says.text += " " + Text.say("drive.all_served")

extends Node
## Device safe-area handling (plan step 1, design/DYNAMIC_SCREEN_PLAN.md).
##
## Every full-screen margin container in the game is named "Safe" (the
## screens) or "Margin" (the panels). When one enters the tree this keeps
## its designed margins and raises each side to the device's own inset if
## that is larger, so no scene file carries a device number and a new screen
## gets the behaviour just by using the same name. The maths is SafeArea.gd.

const NAMES := ["Safe", "Margin"]
const SIDES := ["left", "top", "right", "bottom"]
## Content never gets wider than the design width; a wider screen (tablet)
## keeps a centred column and shows the room's background down the sides.
const MAX_COLUMN := 1080.0

## The player's own settings, kept apart from the save so starting a new game
## never resets them.
const SETTINGS_PATH := "user://settings.json"

var text_size_setting := TextScale.NORMAL
## Event pictures (2026-10-30): drag one to see the rest of it (Image Scroll),
## and let it drift as the phone tilts (Image Pan). Starting values come from
## rules.json; PlaceholderArt reads these for every drawn background.
var image_scroll_enabled := true
## Haptic buzz on confirming buttons (2026-11-11). Saved with the other settings.
var haptics_enabled := true
## Whether End turn asks twice while energy could still be used (2026-12-28, Cameron).
var energy_warning_enabled := true
## How much of a move is shown in a fight: BattleImpact's "full", "short", or "off".
var impact_setting := "full"
## The filter buttons switched on in the Gauntlets list (2026-12-28, Cameron), kept between visits.
var level_filters: Array = []
## More time on the street (2026-12-26): doubles every countdown of the drive and the pavement, for slower hands.
var street_slow_enabled := false
var image_pan_enabled := true
## How fast lists scroll, 1 (the original speed) to 5 (2026-11-13). Saved with the other settings.
var scroll_speed_level := ScrollSpeed.SLOWEST
## The five sound sliders (2026-12-01), slider key -> level 0 to 100. A slider never moved is missing here and reads as
## the Balance default; saved with the other settings. See VolumeMath for the keys and Audio for what each one sets.
var volume_levels: Dictionary = {}
## The background-music files the player switched off (file names from sounds.json's playlist). Kept with the other settings.
var music_off: Array[String] = []
## The theme's own font sizes as authored, so scaling is never compounded.
var _original_sizes := {}   # "Type/name" -> int
var _original_default := 0

## Button outlines (Cameron, 2026-10-15): every button gets a 5 px outline in
## the player's party colour; a button that backs out of a screen gets a white
## one. Built into the project theme at run time, because the colour depends
## on which protagonist is playing; changing the colour later just edits the
## same style boxes, so buttons already on screen follow it.
const OUTLINE_WIDTH := 2
const CANCEL_VARIATION := "CancelButton"
## The battle's Inventory and Details buttons (meta "compact") are cancel buttons with slim top and bottom padding: Antaka Brush Text's
## capitals are taller, and on the shortest phone shape the character's picture must keep its height (Cameron, 2026-11-24).
const COMPACT_CANCEL_VARIATION := "CompactCancelButton"
const COMPACT_PADDING := 4.0
const BUTTON_STATES := ["normal", "hover", "pressed", "disabled", "hover_pressed"]
## Node names of buttons that get the white outline: the ones that go back or
## close rather than forward, plus the battle screen's own End Turn,
## Inventory and Details (Cameron, 2026-10-15).
const CANCEL_NAMES := ["Back", "DetailsClose", "ZoomClose", "LeaveButton",
	"EndTurnButton", "InventoryButton", "DetailsButton"]
## What an outline is before a run has a protagonist (the title screen).
const NO_PARTY_OUTLINE := Color(1, 1, 1, 0.55)

## While set, every party-coloured outline uses this colour instead (the title
## screen shows the cue-banner gold, 2026-10-16, Cameron). Set and cleared by
## IntroScreen through set_outline_override().
var _outline_override := Color(0, 0, 0, 0)
var _outline_override_on := false
var _outline_party := "<unset>"
var _outline_player := "?"
var _party_styles: Array[StyleBoxFlat] = []

var insets := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}


var _toast: Label
var _toast_tween: Tween


## A small line that fades in at the top of the screen and out again, over
## whatever screen is showing ("Saved").
func flash(text: String) -> void:
	if _toast == null:
		var layer := CanvasLayer.new()
		layer.layer = 100
		add_child(layer)
		_toast = Label.new()
		_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_toast.position.y = 60.0 + insets["top"]
		_toast.add_theme_font_size_override("font_size", 40)
		_toast.add_theme_color_override("font_outline_color", Color.BLACK)
		_toast.add_theme_constant_override("outline_size", 10)
		layer.add_child(_toast)
	_toast.text = text
	_toast.modulate.a = 1.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(0.8)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.6)


func _ready() -> void:
	image_scroll_enabled = bool(DataDB.rules.get("image_scroll_default", true))
	image_pan_enabled = bool(DataDB.rules.get("image_pan_default", true))
	_load_settings()
	Audio.apply_volumes()   # Audio started before the saved levels were read
	apply_text_scale()
	UiStyle.sync()
	_build_button_outlines()
	add_child(LookHoldWatcher.new())   # two fingers held for two seconds change the look (2026-12-04)
	refresh()
	set_process(false)   # nothing here needs a frame: the outline colour follows use_protagonist()
	refresh_outline_colour()
	get_tree().node_added.connect(_on_node_added)
	get_tree().root.size_changed.connect(_on_resized)


## Re-reads the display. Called at start and whenever the window changes
## (rotation locks and foldables can change the safe area).
func refresh() -> void:
	var window := Vector2(DisplayServer.window_get_size())
	var viewport := get_tree().root.get_visible_rect().size
	insets = SafeArea.insets(Rect2(DisplayServer.get_display_safe_area()), window, viewport)


func _on_resized() -> void:
	refresh()
	for node in get_tree().root.find_children("*", "MarginContainer", true, false):
		_apply(node as MarginContainer)


## The Android back button does nothing (2026-11-11, Cameron): every way out
## of a screen is a button inside the game. project.godot already stops the
## app quitting on back; this makes the intent explicit and swallows the key
## too, so no screen's own Escape handling reacts to it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		return


func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).keycode == KEY_BACK:
		get_viewport().set_input_as_handled()


## Follows the protagonist's party colour. Called by DataDB.use_protagonist()
## the moment a protagonist is chosen, instead of being checked every frame
## (audit F-25, 2026-11-16). Only when the protagonist changes is the party
## worked out again (audit C-09).
func refresh_outline_colour() -> void:
	var player_id := str(DataDB.player.get("player_id", ""))
	if player_id == _outline_player:
		return
	_outline_player = player_id
	var party := PartyDisplay.party_name(DataDB.player)
	if party != _outline_party:
		_outline_party = party
		_recolour_outlines()


## Puts the equipped UI style over the theme now (a style was just switched) and rebuilds the
## button boxes in its colours. Screens read the style as they build, so call this, then rebuild
## or reload the screen.
func apply_ui_style() -> void:
	UiStyle.sync()
	_build_button_outlines()
	_recolour_outlines()


func _on_node_added(node: Node) -> void:
	# A new screen at the top of the tree: put the equipped UI style over the theme first.
	if node.get_parent() == get_tree().root and node is Control and UiStyle.sync():
		_build_button_outlines()
		_recolour_outlines()
	if node is Label and UiStyle.current() == UiStyles.WOODBLOCK:
		TextHalo.watch(node as Label)
	if node is BaseButton:
		PressFlash.attach(node as BaseButton)   # a gold confirmation for every press (2026-12-06)
	if node is Button and node.get_class() == "Button":
		_mark_cancel(node as Button)
	if node is MarginContainer and node.name in NAMES:
		# Its theme overrides are set by the scene/script before it enters
		# the tree, so they can be read straight away.
		_apply(node as MarginContainer)


## Changes what a panel's margin was designed to be on one side (a panel whose foot takes room at the bottom), keeping the safe-area rule.
func set_designed_margin(margin: MarginContainer, side: String, value: int) -> void:
	margin.set_meta("designed_margin_" + side, value)
	_apply(margin)


func _apply(margin: MarginContainer) -> void:
	if margin.name not in NAMES:
		return
	var wide := 0
	if margin.is_inside_tree():
		wide = SafeArea.side_extra(margin.get_viewport().get_visible_rect().size.x, MAX_COLUMN)
	for side: String in SIDES:
		var key := "margin_" + side
		var meta := "designed_" + key
		if not margin.has_meta(meta):
			margin.set_meta(meta, margin.get_theme_constant(key))
		var sideways := side == "left" or side == "right"
		var designed := int(margin.get_meta(meta)) + (wide if sideways else 0)
		margin.add_theme_constant_override(
			key, SafeArea.margin_for(designed, float(insets[side])))


## Cycles Small -> Normal -> Large, applies it and remembers it.
func cycle_text_size() -> String:
	text_size_setting = TextScale.next(text_size_setting)
	apply_text_scale()
	_save_settings()
	return text_size_setting


## The battle view the player picked: CLOSE_UP or FULL (BattleFigures), or "" while they never have (each look then shows its own).
var battle_view := ""


## Flips battles between close up and full view, from whichever is showing now, and remembers it.
func flip_battle_view() -> String:
	battle_view = BattleFigures.FULL if BattleFigures.view() == BattleFigures.CLOSE_UP else BattleFigures.CLOSE_UP
	_save_settings()
	return battle_view


## Turns Image Scroll on or off and remembers it.
func toggle_image_scroll() -> bool:
	image_scroll_enabled = not image_scroll_enabled
	_save_settings()
	return image_scroll_enabled


## Turns Image Pan on or off and remembers it.
func toggle_image_pan() -> bool:
	image_pan_enabled = not image_pan_enabled
	_save_settings()
	return image_pan_enabled


## Turns Haptics on or off and remembers it.
func toggle_haptics() -> bool:
	haptics_enabled = not haptics_enabled
	_save_settings()
	return haptics_enabled


## Turns the warning before unused energy is lost on or off and remembers it.
func toggle_energy_warning() -> bool:
	energy_warning_enabled = not energy_warning_enabled
	_save_settings()
	return energy_warning_enabled


## Cycles Full -> Short -> Off and remembers it.
func cycle_impact() -> String:
	impact_setting = BattleImpact.SETTINGS[(BattleImpact.SETTINGS.find(impact_setting) + 1) % BattleImpact.SETTINGS.size()]
	_save_settings()
	return impact_setting


func set_level_filters(chosen: Array) -> void:
	level_filters = chosen
	_save_settings()


func toggle_street_slow() -> bool:
	street_slow_enabled = not street_slow_enabled
	_save_settings()
	return street_slow_enabled


## How much longer the street games' clocks run: 2 with the setting, else 1.
func street_slower() -> float:
	return 2.0 if street_slow_enabled else 1.0


## Moves Scroll speed to the next level (5 wraps to 1) and remembers it.
func cycle_scroll_speed() -> int:
	scroll_speed_level = ScrollSpeed.next(scroll_speed_level)
	_save_settings()
	return scroll_speed_level


## Where a sound slider starts: Balance "Audio: Default Volume" (full volume if the row is somehow missing).
func default_volume_level() -> int:
	return VolumeMath.clean(DataDB.balance.get("audio_default_volume"), VolumeMath.MAX_LEVEL)


## A sound slider's level, 0 to 100 (`key` is one of VolumeMath.KEYS).
func volume_level(key: String) -> int:
	return VolumeMath.clean(volume_levels.get(key), default_volume_level())


## Moves a sound slider, applies it to its bus at once and remembers it.
func set_volume_level(key: String, level: int) -> void:
	if not VolumeMath.KEYS.has(key):
		return
	volume_levels[key] = VolumeMath.clean(level, default_volume_level())
	_save_settings()
	Audio.apply_volumes()


## Is this playlist file switched on? (Every track starts on.)
func track_is_on(file: String) -> bool:
	return not music_off.has(file)


## Switches one track on or off, remembers it, and tells the music so a track playing now moves on.
func set_track_on(file: String, on: bool) -> void:
	music_off = MusicTracks.with_track(music_off, file, on)
	_save_settings()
	Audio.refresh_playlist()


## Switches a whole group's files on or off at once.
func set_tracks_on(files: Array, on: bool) -> void:
	music_off = MusicTracks.with_files(music_off, files, on)
	_save_settings()
	Audio.refresh_playlist()


## How far lists move per unit of finger or wheel travel, for the chosen level.
func scroll_speed_factor() -> float:
	return ScrollSpeed.factor(scroll_speed_level, DataDB.balance)


## Multiplies every font size in the project theme by the chosen factor, from
## the authored sizes (so Small then Large is not Small-of-Large).
func apply_text_scale() -> void:
	var theme := ThemeDB.get_project_theme()
	if theme == null:
		return
	if _original_sizes.is_empty():
		_original_default = theme.default_font_size
		for type_name: String in theme.get_font_size_type_list():
			for item: String in theme.get_font_size_list(type_name):
				_original_sizes["%s/%s" % [type_name, item]] = theme.get_font_size(item, type_name)
	var factor := TextScale.factor(text_size_setting, DataDB.balance)
	if _original_default > 0:
		theme.default_font_size = TextScale.scaled(_original_default, factor)
	for key: String in _original_sizes:
		var parts := key.split("/")
		# The Japanese accent beside an English name stays small; everything a player has to read has a least size (2026-12-28, Cameron).
		var accent := parts[0] == "JapaneseAccent"
		theme.set_font_size(parts[1], parts[0], TextScale.scaled(int(_original_sizes[key]), factor) if accent
			else TextScale.readable(int(_original_sizes[key]), factor, Levers.num("text_size_smallest")))


func _load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		return
	if str(parsed.get("text_size", "")) in TextScale.ORDER:
		text_size_setting = str(parsed["text_size"])
	if str(parsed.get("battle_view", "")) in [BattleFigures.CLOSE_UP, BattleFigures.FULL]:
		battle_view = str(parsed["battle_view"])
	if parsed.get("image_scroll") is bool:
		image_scroll_enabled = parsed["image_scroll"]
	if parsed.get("image_pan") is bool:
		image_pan_enabled = parsed["image_pan"]
	if parsed.get("haptics") is bool:
		haptics_enabled = parsed["haptics"]
	if BattleImpact.SETTINGS.has(str(parsed.get("impact", ""))):
		impact_setting = str(parsed["impact"])
	if parsed.get("energy_warning") is bool:
		energy_warning_enabled = parsed["energy_warning"]
	if parsed.get("level_filters") is Array:
		level_filters = parsed["level_filters"]
	if parsed.get("street_slow") is bool:
		street_slow_enabled = parsed["street_slow"]
	scroll_speed_level = ScrollSpeed.clean(parsed.get("scroll_speed"))
	var saved_volumes: Variant = parsed.get("volumes")
	if saved_volumes is Dictionary:
		for key: String in VolumeMath.KEYS:
			if (saved_volumes as Dictionary).has(key):
				volume_levels[key] = VolumeMath.clean((saved_volumes as Dictionary)[key], default_volume_level())
	var saved_off: Variant = parsed.get("music_off")
	if saved_off is Array:
		music_off.clear()
		for entry: Variant in saved_off:
			music_off.append(str(entry))


func _save_settings() -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"text_size": text_size_setting, "battle_view": battle_view,
			"image_scroll": image_scroll_enabled, "image_pan": image_pan_enabled,
			"haptics": haptics_enabled, "energy_warning": energy_warning_enabled, "impact": impact_setting, "level_filters": level_filters, "street_slow": street_slow_enabled, "scroll_speed": scroll_speed_level, "volumes": volume_levels,
			"music_off": music_off}))


## One set of outlined style boxes for ordinary buttons (party colour) and a
## copy for cancel buttons (white). Each starts from Godot's own button look
## for that state, so only the outline changes.
func _build_button_outlines() -> void:
	var theme := ThemeDB.get_project_theme()
	if theme == null:
		return
	var base := ThemeDB.get_default_theme()
	theme.add_type(CANCEL_VARIATION)
	theme.set_type_variation(CANCEL_VARIATION, "Button")
	theme.add_type(COMPACT_CANCEL_VARIATION)
	theme.set_type_variation(COMPACT_CANCEL_VARIATION, CANCEL_VARIATION)
	_party_styles.clear()
	var style := UiStyle.look_id()
	if CityLooks.is_city(style):
		# A city's buttons carry its own lit edge, never the party's outline (2026-12-25).
		for state: String in BUTTON_STATES:
			for kind: String in ["Button", CANCEL_VARIATION, COMPACT_CANCEL_VARIATION]:
				theme.set_stylebox(state, kind, UiStyleTheme.button_box(style, state, UiStyle.idx()))
		return
	for state: String in BUTTON_STATES:
		# The button's fill comes from the UI style; only the outline is the party's.
		var source: StyleBox = UiStyleTheme.button_box(style, state, UiStyle.idx())
		if not source is StyleBoxFlat:
			source = base.get_stylebox(state if state != "hover_pressed" else "pressed", "Button")
		if not source is StyleBoxFlat:
			continue
		var party_box := _outlined(source as StyleBoxFlat, NO_PARTY_OUTLINE)
		theme.set_stylebox(state, "Button", party_box)
		_party_styles.append(party_box)
		theme.set_stylebox(state, CANCEL_VARIATION, _outlined(source as StyleBoxFlat, Color.WHITE))
		var compact := _outlined(source as StyleBoxFlat, Color.WHITE)
		compact.content_margin_top = COMPACT_PADDING
		compact.content_margin_bottom = COMPACT_PADDING
		theme.set_stylebox(state, COMPACT_CANCEL_VARIATION, compact)


func _outlined(source: StyleBoxFlat, colour: Color) -> StyleBoxFlat:
	var box := source.duplicate() as StyleBoxFlat
	box.set_border_width_all(OUTLINE_WIDTH)
	box.border_color = colour
	box.set_corner_radius_all(maxi(box.corner_radius_top_left, 10))
	# Keep the label clear of the thicker edge.
	box.content_margin_left = maxf(box.content_margin_left, 12.0)
	box.content_margin_right = maxf(box.content_margin_right, 12.0)
	box.content_margin_top = maxf(box.content_margin_top, 8.0)
	box.content_margin_bottom = maxf(box.content_margin_bottom, 8.0)
	return box


## Show every party-coloured outline in one fixed colour (or, with `on` false,
## go back to the player's party colour).
func set_outline_override(colour: Color, on: bool) -> void:
	_outline_override = colour
	_outline_override_on = on
	_recolour_outlines()


func _recolour_outlines() -> void:
	var row := DataDB.get_party(PartyDisplay.party_name(DataDB.player))
	var colour := PartyDisplay.color_for(row) if not row.is_empty() else NO_PARTY_OUTLINE
	if _outline_override_on:
		colour = _outline_override
	for box in _party_styles:
		box.border_color = colour


## True for a button that backs out of a screen (white outline).
static func is_cancel_button(button: Button) -> bool:
	if bool(button.get_meta("party_outline", false)):
		return false   # a button that shares a cancel name but is not one (the Office's Marketplace)
	return str(button.name) in CANCEL_NAMES or bool(button.get_meta("cancel", false))


func _mark_cancel(button: Button) -> void:
	if is_cancel_button(button):
		button.theme_type_variation = COMPACT_CANCEL_VARIATION if bool(button.get_meta("compact", false)) else CANCEL_VARIATION

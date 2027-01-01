class_name MusicTracksPanel
extends RefCounted
## The Music tracks screen in Administration (2026-12-20, Cameron): every track of the background playlist, grouped by the code at the
## front of its file name (Y, MH, ...), each with its ID, its name and an On/Off switch. A group's card has its icon and a button that
## switches the whole group. Which tracks are listed is RunMusic's (sounds.json's playlist, and the CDs the player holds); the splitting of file names is MusicTracks; what is
## switched off is kept by Layout, and the music skips it (Audio). A new group in the playlist needs no code here.

const ICON_PATH := "res://assets/icons/%s.png"
const ICON_SIZE := 32.0

var _panel: Overlay
## The On/Off buttons by file name, and each group's summary and button, so a switch updates in place without redrawing the screen.
var _switches: Dictionary = {}
var _group_parts: Array = []
var _silent_note: Label
## The playlist entry of each track listed, by file name: its title and its Japanese title.
var _entries: Dictionary = {}


func _init(panel: Overlay) -> void:
	_panel = panel


## An icon from assets/icons by file stem (`music_ne`), or null when that file is not there.
static func icon(stem: String) -> Texture2D:
	var path := ICON_PATH % stem
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


## The icon for a music group code: its own disc, or the plain music icon for a code with no picture yet.
static func group_icon(code: String) -> Texture2D:
	var own := icon("music_" + code.to_lower())
	return own if own != null else icon("audio_music")


func open() -> void:
	_switches = {}
	_group_parts = []
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	var blurb := UiKit.line(Text.say("music.blurb"), "SmallLabel")
	blurb.custom_minimum_size.x = 0.0
	blurb.add_theme_color_override("font_color", look["on_ground_muted"])
	rows.append(blurb)
	_silent_note = UiKit.line(Text.say("music.all_off"), "SmallLabel")
	_silent_note.name = "MusicAllOff"
	_silent_note.custom_minimum_size.x = 0.0
	rows.append(_silent_note)
	var mine := RunMusic.mine(GameState)
	_entries = {}
	for entry: Dictionary in mine:
		_entries[str(entry["file"])] = entry
	for group: Dictionary in MusicTracks.groups(MusicPlaylist.files(mine)):
		rows.append(_group_card(look, group))
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("music.title"), "subtitle": "", "chips": [], "rows": rows})
	_panel.open_frame(frame)
	_refresh()


func _group_card(look: Dictionary, group: Dictionary) -> Control:
	var code := str(group["group"])
	var tracks: Array = group["tracks"]
	var card := OfficeFrameStyles.card(look)
	card.name = "MusicGroup_" + code
	var column := card.get_node("Column") as VBoxContainer
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(12.0)))
	var picture := group_icon(code)
	if picture != null:
		var art := TextureRect.new()
		art.name = "GroupIcon"
		art.texture = picture
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(ICON_SIZE), OfficeFrameStyles.len_px(ICON_SIZE))
		head.add_child(art)
	var summary := UiKit.line("", "HeaderLabel")
	summary.name = "GroupSummary"
	summary.custom_minimum_size.x = 0.0
	summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(summary)
	column.add_child(head)
	var files: Array = []
	for track: Dictionary in tracks:
		files.append(str(track["file"]))
	var group_button := Button.new()
	group_button.name = "GroupSwitch_" + code
	group_button.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(220.0), OfficeFrameStyles.touch_height())
	group_button.pressed.connect(_on_group_pressed.bind(files))
	group_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(group_button)
	for track: Dictionary in tracks:
		column.add_child(_track_row(look, track))
	_group_parts.append({"code": code, "files": files, "summary": summary, "button": group_button, "look": look})
	return card


func _track_row(look: Dictionary, track: Dictionary) -> Control:
	var line := HBoxContainer.new()
	line.name = "MusicTrack_" + str(track["id"])
	line.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(12.0)))
	var id_label := UiKit.line(str(track["id"]), "SmallLabel")
	id_label.name = "TrackId"
	id_label.custom_minimum_size.x = OfficeFrameStyles.len_px(44.0)
	id_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	id_label.set_meta(UiKit.ONE_LINE_META, true)   # one short word, only as wide as it is: the title has the rest of the row
	id_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(id_label)
	var entry: Dictionary = _entries.get(str(track["file"]), {})
	var names := UiKit.tight_column()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var name_label := UiKit.line(str(entry.get("title", track["name"])))
	name_label.name = "TrackName"
	name_label.custom_minimum_size.x = 0.0
	names.add_child(name_label)
	if not str(entry.get("title_jp", "")).is_empty():
		var jp := UiKit.line(str(entry["title_jp"]), "SmallLabel")
		jp.name = "TrackNameJp"
		jp.custom_minimum_size.x = 0.0
		names.add_child(jp)
	line.add_child(names)
	var switch_button := Button.new()
	switch_button.name = "TrackSwitch_" + str(track["id"])
	switch_button.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(76.0), OfficeFrameStyles.touch_height())
	switch_button.pressed.connect(_on_track_pressed.bind(str(track["file"])))
	line.add_child(switch_button)
	_switches[str(track["file"])] = {"button": switch_button, "look": look}
	return line


func _on_track_pressed(file: String) -> void:
	Layout.set_track_on(file, not Layout.track_is_on(file))
	_refresh()


## A group's button: if every track is on it switches them all off, otherwise it switches them all on.
func _on_group_pressed(files: Array) -> void:
	Layout.set_tracks_on(files, MusicTracks.count_on(files, Layout.music_off) < files.size())
	_refresh()


## Brings every label and button up to date with what is switched on, without drawing the screen again.
func _refresh() -> void:
	var any_on := false
	for file: String in _switches:
		var on := Layout.track_is_on(file)
		any_on = any_on or on
		var spec: Dictionary = _switches[file]
		var button := spec["button"] as Button
		button.text = Text.say("music.on" if on else "music.off")
		_dress(button, spec["look"], on)
	for part: Dictionary in _group_parts:
		var files: Array = part["files"]
		var on_count := MusicTracks.count_on(files, Layout.music_off)
		(part["summary"] as Label).text = Text.say("music.group_heading", {"code": part["code"], "on": on_count, "count": files.size()})
		var group_button := part["button"] as Button
		group_button.text = Text.say("music.group_off" if on_count == files.size() else "music.group_on")
		_dress(group_button, part["look"], false)
	if _silent_note != null:
		_silent_note.visible = not any_on and not _switches.is_empty()


## Dresses a switch once per state (not on every refresh, which would stack a Broadcast plate each time). A switch that is off is a plain
## button whose words sit in the card's own ink, so they read on the card.
func _dress(button: Button, look: Dictionary, primary: bool) -> void:
	if button.has_meta("dressed") and bool(button.get_meta("dressed")) == primary:
		return
	var plate := button.get_node_or_null("SlantPlate")
	if plate != null:
		button.remove_child(plate)
		plate.queue_free()
	LevelBriefingStyles.dress_button(button, look, primary, true)
	if not primary:
		for slot: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(slot, look["ink"])
	button.set_meta("dressed", primary)

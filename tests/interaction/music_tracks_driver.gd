class_name MusicTracksDriver
extends Node
## The Music tracks list (2026-12-20), with real clicks: Administration → Music tracks lists every playlist track under its group; tapping
## a track's switch turns it off (and back on); a group's button turns the whole group off; with every track off the silence note shows.

const OFFICE_SCENE := "res://scenes/office_hours/OfficeScreen.tscn"

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _first(tab: String) -> String:
	for item: Dictionary in DataDB.shop:
		if item.get("card_tier") == null and str(item.get("in_marketplace", "")).strip_edges().to_lower() != "no" \
				and Items.inventory_tab(item) == tab:
			return str(item["item_id"])
	return ""


func _run() -> void:
	var saved_off: Array[String] = Layout.music_off.duplicate()
	Layout.music_off = []
	get_tree().change_scene_to_file(OFFICE_SCENE)
	await get_tree().process_frame
	await _wait(0.6)
	var office := get_tree().current_scene
	office.call("_show_administration_menu")
	await _wait(0.4)
	var opener := office.find_child("MusicTracksButton", true, false) as Control
	await _click(opener)
	await _wait(0.4)
	var panel := office.get_node("MusicTracksPanel")
	var files := MusicPlaylist.files(RunMusic.mine(GameState))
	var groups := MusicTracks.groups(files)
	if groups.is_empty():
		_failures.append("the playlist is empty, so there is nothing to list")
	else:
		var first: Dictionary = groups[0]["tracks"][0]
		var row := panel.find_child("MusicTrack_" + str(first["id"]), true, false)
		if row == null:
			_failures.append("track %s is not listed" % first["id"])
		if panel.find_child("MusicGroup_" + str(groups[0]["group"]), true, false) == null:
			_failures.append("group %s has no card" % groups[0]["group"])
		var switch_button := panel.find_child("TrackSwitch_" + str(first["id"]), true, false) as Button
		await _click(switch_button)
		if Layout.track_is_on(str(first["file"])):
			_failures.append("tapping the switch left the track on")
		if switch_button != null and switch_button.text != Text.say("music.off"):
			_failures.append("the switch does not say Off")
		await _click(switch_button)
		if not Layout.track_is_on(str(first["file"])):
			_failures.append("tapping again did not switch it back on")
		for group: Dictionary in groups:
			await _click(panel.find_child("GroupSwitch_" + str(group["group"]), true, false) as Control)
		if Layout.music_off.size() != files.size():
			_failures.append("the group buttons switched off %d of %d tracks" % [Layout.music_off.size(), files.size()])
		var note := panel.find_child("MusicAllOff", true, false) as Control
		if note == null or not note.visible:
			_failures.append("every track is off but no note says the music is silent")
	Layout.music_off = saved_off
	Layout._save_settings()

	print("")
	if _failures.is_empty():
		print("MUSIC TRACKS TEST: PASS")
		get_tree().quit(0)
	else:
		print("MUSIC TRACKS TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _click(control: Control) -> void:
	if control == null:
		_failures.append("a button this test needed does not exist")
		return
	await get_tree().process_frame
	await UiWait.settled(get_tree(), control)   # let the target come to rest before pressing it (UiWait, 2026-12-06)
	# Overlay content scrolls; bring the target into view the way a player
	# would by scrolling, or a click aimed at it lands somewhere else.
	# Every scroller on the way up (the item strip scrolls sideways inside
	# the panel, which scrolls down), not just the nearest.
	var parent := control.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			(parent as ScrollContainer).ensure_control_visible(control)
			await get_tree().process_frame
			await get_tree().process_frame
		parent = parent.get_parent()

	var rect := control.get_global_rect()
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		_failures.append("%s has no size, so nothing could click it" % control.name)
		return
	var where: Vector2 = get_viewport().get_screen_transform() * rect.get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = where
		event.global_position = where
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().process_frame
	await _wait(0.1)

class_name ListSearchDriver
extends Node
## The search box on the Marketplace (2026-12-20), with real clicks on its buttons:
##
##   typing a word keeps the matching item card and hides the others; Clear brings them back; "nothing matches" shows for a word no
##   item has; the other tab starts with an empty box.
##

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
	GameState.xp = 10000
	GameState.meta["Funds"] = 900000
	get_tree().change_scene_to_file(OFFICE_SCENE)
	await get_tree().process_frame
	await _wait(0.6)

	var office := get_tree().current_scene
	await _click(office.find_child("InventoryButton", true, false) as Control)
	var panel := office.get_node("InventoryPanel") as InventoryPanel
	var cards: Array = []
	for node: Node in panel.find_children("Supply_*", "Control", true, false):
		cards.append(node)
	if cards.size() < 2:
		_failures.append("the Market needs two items for sale to test the search")
	else:
		var wanted := cards[0] as Control
		var word := str(wanted.get_meta(ListSearch.TEXT_META)).split(" ", false)[0]
		var others_share := 0
		for card: Control in cards:
			if card != wanted and ListFilter.matches(str(card.get_meta(ListSearch.TEXT_META)), word):
				others_share += 1
		var box := panel.find_child("SearchBox", true, false) as LineEdit
		if box == null:
			_failures.append("the Market has no search box")
		else:
			await _click(box)
			var box_y := box.global_position.y
			box.text = word
			box.text_changed.emit(word)
			await get_tree().process_frame
			await _wait(0.2)
			if absf(box.global_position.y - box_y) > 1.0:
				_failures.append("typing in the Market moved the search box from y %d to y %d" % [int(box_y), int(box.global_position.y)])
			if not wanted.visible:
				_failures.append("typing '%s' hid the item that has it" % word)
			var hidden := cards.filter(func(c: Control) -> bool: return not c.visible).size()
			if hidden != cards.size() - 1 - others_share:
				_failures.append("typing '%s' hid %d cards, expected %d" % [word, hidden, cards.size() - 1 - others_share])
			var clear := panel.find_child("SearchClear", true, false) as Button
			if clear == null or not clear.visible:
				_failures.append("a typed search shows no Clear button")
			box.text = "qqqzzz"
			box.text_changed.emit("qqqzzz")
			await get_tree().process_frame
			var empty := panel.find_child("SearchEmpty", true, false) as Label
			if empty == null or not empty.visible:
				_failures.append("a word nothing has does not say that nothing matches")
			await _click(clear)
			var still_hidden := cards.filter(func(c: Control) -> bool: return not c.visible).size()
			if still_hidden != 0 or box.text != "":
				_failures.append("Clear left %d cards hidden or the text in the box" % still_hidden)
			# The other tab starts with an empty box.
			box.text = word
			box.text_changed.emit(word)
			await _click(panel.find_child("OfficeTab", true, false) as Control)
			var box_again := panel.find_child("SearchBox", true, false) as LineEdit
			if box_again == null or box_again.text != "":
				_failures.append("the other tab did not start with an empty search box")

	# The level list: a level's name narrows the list to it; the box clears back to the whole list.
	office.call("_show_levels")
	await get_tree().process_frame
	var level_panel := office.get_node("%LevelsPanel")
	var level_rows: Array = level_panel.find_children("*", "Control", true, false).filter(func(n: Node) -> bool: return n.has_meta(ListSearch.TEXT_META))
	var level_box := level_panel.find_child("SearchBox", true, false) as LineEdit
	if level_box == null or level_rows.size() < 2:
		_failures.append("the level list has no search box or fewer than two levels")
	else:
		var level_text := str(level_rows[0].get_meta(ListSearch.TEXT_META))
		var heading_top := (level_panel.find_child("FrameTitle", true, false) as Control).get_global_rect().position.y
		level_box.text = level_text
		level_box.text_changed.emit(level_text)
		await get_tree().process_frame
		await get_tree().process_frame
		# A tester's report (2026-12-21): a search that shortens the list must not push the heading down the screen.
		var heading_after := (level_panel.find_child("FrameTitle", true, false) as Control).get_global_rect().position.y
		if absf(heading_after - heading_top) > 2.0:
			_failures.append("searching moved the Levels heading from %.0f to %.0f" % [heading_top, heading_after])
		if not (level_rows[0] as Control).visible:
			_failures.append("typing a level's whole name hid that level")
		level_box.text = ""
		level_box.text_changed.emit("")
		await get_tree().process_frame
		if not (level_rows[1] as Control).visible:
			_failures.append("clearing the level search left a level hidden")

	# The Characters list: a person not met yet cannot be found by name.
	var panel_node := office.get_node("CharactersPanel") if office.has_node("CharactersPanel") else office.find_child("CharactersPanel", true, false)
	office.get("_characters").call("open")
	await get_tree().process_frame
	var unmet_id := ""
	var unmet_name := ""
	for person: Dictionary in DataDB.opponents:
		var pid := str(person.get("opp_id", ""))
		if pid != "" and not GameState.met_characters.has(pid) and str(person.get("name", "")) != "":
			unmet_id = pid
			unmet_name = str(person["name"])
			break
	var character_box := panel_node.find_child("SearchBox", true, false) as LineEdit
	if character_box == null or unmet_id.is_empty():
		_failures.append("the Characters list has no search box, or every opponent has been met")
	else:
		character_box.text = unmet_name
		character_box.text_changed.emit(unmet_name)
		await get_tree().process_frame
		var unmet_button := panel_node.find_child("Character_" + unmet_id, true, false) as Control
		if unmet_button != null and unmet_button.visible:
			_failures.append("searching an unmet person's name found them")

	print("")
	if _failures.is_empty():
		print("LIST SEARCH TEST: PASS")
		get_tree().quit(0)
	else:
		print("LIST SEARCH TEST: FAIL")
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

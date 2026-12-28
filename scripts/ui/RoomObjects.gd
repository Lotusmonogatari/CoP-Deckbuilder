class_name RoomObjects
extends RefCounted
## Living Office's room objects (P9, 2026-11-17): the Office's menu is the room. Five of its
## buttons (Events, Reputation and Results, Promises, Office Management, Marketplace) are moved
## onto the picture as lamp pins, each at a place the hand-written `office_hotspots` key of
## data/art.json gives for the Office picture in use (OFFICE or OFFICE_UPGRADED), as fractions of
## the screen.
##
## THE BUTTONS ARE THE SAME BUTTONS. They keep their names, their text and their handlers; only their
## parent, position and look change, so every destination, count and refusal reads the same in
## every style and the click tests still find them. Each pin is at least 122 px (44 pt) tall and
## carries its label all the time: the room is never a hunt.

const PIN_SIZE := Vector2(380, 122)
const LAMP := 38.0
const CAPTION_TOP := 8.0
const LAYER_NAME := "RoomObjects"


## The hotspot set for the Office picture in use.
static func hotspots() -> Dictionary:
	var all: Variant = DataDB.art.get("office_hotspots", {})
	if not all is Dictionary:
		return {}
	var key := "OFFICE_UPGRADED" if _upgraded() else "OFFICE"
	# The District offices share one pin set (Cameron, 2026-11-20): the same positions in all four pictures.
	if GameState.office_location == Offices.DISTRICT and (all as Dictionary).has("DISTRICT_OFFICE"):
		key = "DISTRICT_OFFICE"
	var set: Variant = (all as Dictionary).get(key, {})
	return set if set is Dictionary else {}


static func _upgraded() -> bool:
	var package_id := str(GameState.active_cosmetics.get(CosmeticPieces.BACKGROUND, ""))
	if package_id.is_empty():
		return false
	return CosmeticPieces.field(DataDB.get_cosmetic_package(package_id), "background_variant") == "UPGRADED"


## Moves `pins` ({ key: Button }) onto a layer over the Office. Safe to call again: it does nothing
## once the layer exists. Returns the layer, or null when this is not the Living Office style.
static func install(office: Control, pins: Dictionary) -> Control:
	if UiStyle.look_id() != UiStyles.LIVING_OFFICE:
		return null
	if office.has_node(LAYER_NAME):
		return office.get_node(LAYER_NAME)
	var places := hotspots()
	var layer := Control.new()
	layer.name = LAYER_NAME
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	office.add_child(layer)
	# Over the screen's own column, under every panel that opens later.
	var safe := office.get_node_or_null("Safe")
	if safe != null:
		office.move_child(layer, safe.get_index() + 1)
	for key: String in pins:
		var button: Button = pins[key]
		var place: Variant = places.get(key)
		if button == null or not place is Array or (place as Array).size() < 2:
			continue
		var was_unique := button.unique_name_in_owner
		if button.get_parent() != null:
			button.get_parent().remove_child(button)
		layer.add_child(button)
		# Removing a node clears its owner; the screen finds some of these buttons as %Name.
		if was_unique:
			button.owner = office
			button.unique_name_in_owner = true
		button.set_meta("pin_key", key)
		_place(button, float((place as Array)[0]), float((place as Array)[1]))
		_add_object_word(button, key)
	return layer


## Moves the pins already on the layer to the places of the office the player is in now (after a trip). Does nothing
## when the layer does not exist (Broadcast and Woodblock arrange the same buttons as tiles).
static func refresh(office: Control) -> void:
	var layer := office.get_node_or_null(LAYER_NAME)
	if layer == null:
		return
	var places := hotspots()
	for child: Node in layer.get_children():
		if child is Button and child.has_meta("pin_key"):
			var place: Variant = places.get(str(child.get_meta("pin_key")))
			if place is Array and (place as Array).size() >= 2:
				_place(child as Button, float((place as Array)[0]), float((place as Array)[1]))
				_clear_caption(child as Button)


## The room object a pin sits on ("Phone", "Bookshelf"...) as a small word above the destination, as
## in the mockup ("Phone · Events"). It is its own label, not part of the button's text, so the button
## still reads the destination alone and nothing else about the pin changes.
static func _add_object_word(button: Button, key: String) -> void:
	if button.has_node("ObjectWord"):
		return
	var label := Label.new()
	label.name = "ObjectWord"
	label.theme_type_variation = &"SmallLabel"
	label.text = Text.say(_key_for(key))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	label.add_theme_color_override("font_color", UiStyle.colour("accent", Color(1.0, 0.84, 0.54)))
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_left = LAMP + 44.0
	label.offset_top = CAPTION_TOP
	label.offset_right = -24.0
	button.add_child(label)
	_clear_caption(button)


## The destination starts where the small caption ends, at whatever text size the player reads in.
static func _clear_caption(button: Button) -> void:
	var label := button.get_node_or_null("ObjectWord") as Label
	if label == null:
		return
	var caption_height := label.get_minimum_size().y
	label.offset_bottom = CAPTION_TOP + caption_height
	for state: String in ["normal", "hover", "pressed", "focus"]:
		var box := button.get_theme_stylebox(state) as StyleBoxFlat
		if box != null:
			box.content_margin_top = CAPTION_TOP + caption_height * 0.92


## The Text key for a pin's object word, one literal key each (the exporter checks them).
static func _key_for(key: String) -> String:
	match key:
		"events": return "living.object_events"
		"results": return "living.object_results"
		"promises": return "living.object_promises"
		"staff": return "living.object_staff"
	return "living.object_marketplace"


static func _place(button: Button, x: float, y: float) -> void:
	button.custom_minimum_size = PIN_SIZE
	button.size_flags_horizontal = 0
	button.anchor_left = x
	button.anchor_right = x
	button.anchor_top = y
	button.anchor_bottom = y
	button.offset_left = -PIN_SIZE.x * 0.5
	button.offset_right = PIN_SIZE.x * 0.5
	button.offset_top = -PIN_SIZE.y * 0.5
	button.offset_bottom = PIN_SIZE.y * 0.5
	# A long name keeps to one line and widens the pin toward the middle of the screen (2026-12-28): a second line used to land on the caption.
	button.grow_horizontal = Control.GROW_DIRECTION_BOTH
	if x < 0.4:
		button.grow_horizontal = Control.GROW_DIRECTION_END
	elif x > 0.6:
		button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	button.grow_vertical = Control.GROW_DIRECTION_BOTH
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_OFF
	var plate := UiStyle.plate_colour()
	var accent := UiStyle.colour("accent", Color(1.0, 0.84, 0.54))
	var box := StyleBoxFlat.new()
	box.bg_color = Color(plate.r, plate.g, plate.b, 0.9)
	box.border_color = accent
	box.set_border_width_all(2)
	box.set_corner_radius_all(int(PIN_SIZE.y * 0.5))
	box.content_margin_left = LAMP + 44.0
	box.content_margin_right = 24.0
	box.content_margin_top = 36.0
	box.content_margin_bottom = 8.0
	for state: String in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, box)
	if button.get_node_or_null("Lamp") == null:
		var lamp := Panel.new()
		lamp.name = "Lamp"
		lamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var glow := StyleBoxFlat.new()
		glow.bg_color = accent
		glow.set_corner_radius_all(int(LAMP * 0.5))
		glow.shadow_color = Color(accent.r, accent.g, accent.b, 0.55)
		glow.shadow_size = 10
		lamp.add_theme_stylebox_override("panel", glow)
		lamp.anchor_top = 0.5
		lamp.anchor_bottom = 0.5
		lamp.offset_left = 26.0
		lamp.offset_right = 26.0 + LAMP
		lamp.offset_top = -LAMP * 0.5
		lamp.offset_bottom = LAMP * 0.5
		button.add_child(lamp)

class_name StreetPersonView
extends Button
## One person on the street (2026-12-26): their picture standing on its feet, a plate with their organization's mark and their name, and a round badge
## (closer, stays, steps back) or a word (Likes, Fine, Dislikes). Used by the speech, the pavement and the drive. The caller moves it.

const CLOSER := 1
const STAY := 0
const AWAY := -1
const NONE := 99
## The widest a figure may be for its height, so someone crouching or a couple does not tower over the rest.
const WIDEST := 0.52

var person: Dictionary = {}
var _picture: TextureRect
var _plate: PanelContainer
var _badge: Control
var _word: Label
var _arrow := NONE
var _patience: ColorRect
var _asks := false
var _look: Dictionary


func setup(who: Dictionary, look: Dictionary) -> void:
	person = who
	_look = look
	name = "Person_" + str(who["id"])
	flat = true
	focus_mode = Control.FOCUS_NONE
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_picture = TextureRect.new()
	_picture.name = "Figure"
	_picture.texture = StreetParts.figure(str(who["id"]))
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_SCALE
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	_plate = PanelContainer.new()
	_plate.name = "Plate"
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_plate)
	_badge = Control.new()
	_badge.name = "Badge"
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.size = Vector2(64, 64)
	_badge.draw.connect(_draw_badge)
	add_child(_badge)
	_word = StreetParts.label("", 10.0, Color.WHITE, "Word")
	_word.hide()
	add_child(_word)
	mark_asker(false)


## The plate: the group's mark (a "?" until the player knows it) and the family name; red for whoever is asking.
func mark_asker(asking: bool) -> void:
	for child in _plate.get_children():
		_plate.remove_child(child)
		child.queue_free()
	_plate.add_theme_stylebox_override("panel", StreetParts.flat_box(_look["hot"] if asking else _look["card"], _look["ink"], 1.0, 2.0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_plate.add_child(row)
	var ink: Color = Color(1, 0.97, 0.9) if asking else _look["ink"]
	var org := str(person.get("org", ""))
	if not org.is_empty():
		if bool(person.get("known", false)):
			var mark := TextureRect.new()
			mark.name = "OrgMark"
			mark.texture = ArtLoader.icon(org)
			mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			mark.custom_minimum_size = Vector2(38, 38)
			row.add_child(mark)
		else:
			row.add_child(StreetParts.label("?", 10.0, ink, "OrgUnknown"))
	row.add_child(StreetParts.label(short_name(str(person.get("name", ""))), 9.0, ink, "PersonName"))
	_plate.reset_size()
	_place_parts()


## "Gen Tsukamoto" -> "Tsukamoto"; two people keep the whole of it short: "Tadao and Fumiko Nishida" -> "Nishida".
static func short_name(full: String) -> String:
	var parts := full.split(" ", false)
	return parts[parts.size() - 1] if not parts.is_empty() else full


## Stands the figure `height` tall in a slot `slot` wide; position is its top left.
func stand(height: float, slot: float) -> void:
	var texture := _picture.texture
	var ratio := texture.get_size().x / texture.get_size().y if texture != null else 0.4
	var tall := height * minf(1.0, WIDEST / ratio)
	_picture.size = Vector2(tall * ratio, tall)
	size = Vector2(slot, height)
	custom_minimum_size = size
	_place_parts()


func _place_parts() -> void:
	_picture.position = Vector2((size.x - _picture.size.x) / 2.0, size.y - _picture.size.y)
	_plate.position = Vector2((size.x - _plate.size.x) / 2.0, size.y - _picture.size.y * 0.66)
	_badge.position = Vector2(size.x - 68.0, size.y - _picture.size.y - 6.0)
	_word.position = Vector2((size.x - _word.size.x) / 2.0, maxf(-10.0, size.y - _picture.size.y - 44.0))


## The patience bar over the head, 0 to 1 (the pavement).
func show_patience(share: float) -> void:
	if _patience == null:
		_patience = ColorRect.new()
		_patience.name = "Patience"
		_patience.color = Color(0.10, 0.09, 0.08, 0.8)
		_patience.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill := ColorRect.new()
		fill.name = "Fill"
		fill.position = Vector2(3, 3)
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_patience.add_child(fill)
		add_child(_patience)
	var wide := minf(size.x - 60.0, 190.0)
	_patience.size = Vector2(wide, 20)
	_patience.position = Vector2((size.x - wide) / 2.0, size.y - _picture.size.y - 30.0)
	var bar := _patience.get_node("Fill") as ColorRect
	bar.size = Vector2((wide - 6.0) * clampf(share, 0.0, 1.0), 14)
	bar.color = Color(0.32, 0.66, 0.36) if share > 0.5 else (Color(0.90, 0.66, 0.20) if share > 0.25 else Color(0.80, 0.18, 0.13))


## A "?" badge for someone who came to ask.
func show_asks() -> void:
	_asks = true
	_badge.visible = true
	_badge.queue_redraw()


## Which way they would move: CLOSER, STAY, AWAY, or NONE to clear.
func show_move(step: int) -> void:
	_arrow = step
	_badge.visible = step != NONE
	_badge.queue_redraw()


## A word over their head ("" clears it).
func show_word(text: String, colour: Color) -> void:
	_word.visible = not text.is_empty()
	_word.text = text
	_word.add_theme_stylebox_override("normal", StreetParts.flat_box(colour, _look["ink"], 1.0, 3.0))
	_word.reset_size()
	_place_parts()


func _draw_badge() -> void:
	if _asks:
		var center := _badge.size / 2.0
		_badge.draw_circle(center, 32.0, Color(0.09, 0.08, 0.07))
		_badge.draw_circle(center, 28.0, Color(0.93, 0.72, 0.25))
		_badge.draw_string(get_theme_default_font(), center + Vector2(-12, 17), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Color(0.09, 0.08, 0.07))
		return
	if _arrow == NONE:
		return
	var middle := _badge.size / 2.0
	var fill := Color(0.16, 0.42, 0.20) if _arrow == CLOSER else (Color(0.64, 0.16, 0.12) if _arrow == AWAY else Color(0.96, 0.94, 0.88))
	_badge.draw_circle(middle, 30.0, Color(0.09, 0.08, 0.07))
	_badge.draw_circle(middle, 26.0, fill)
	if _arrow == STAY:
		_badge.draw_line(middle + Vector2(-11, -6), middle + Vector2(11, -6), Color(0.12, 0.10, 0.09), 5.0)
		_badge.draw_line(middle + Vector2(-11, 7), middle + Vector2(11, 7), Color(0.12, 0.10, 0.09), 5.0)
		return
	var way := -1.0 if _arrow == CLOSER else 1.0
	_badge.draw_colored_polygon(PackedVector2Array([middle + Vector2(0, 15 * way), middle + Vector2(-14, -10 * way), middle + Vector2(14, -10 * way)]), Color.WHITE)

class_name ImpactMarks
extends RefCounted
## The things BattleImpact draws over a fight for a moment: the big amount beside a figure, the stamp across the room, a wash of color.
## They only build and place; BattleImpact moves them. Sizes are Balance rows, colors are the look's own (UI Styles, "impact_...").

const DOWN := "down"
const WIN := "win"
const LOSS := "loss"
## The next opponent's name as they walk in.
const NEXT := "next"


## "+6%" or "-15%", in the look's own title letters. settle_amount places it.
static func amount(words: String, up: bool) -> Label:
	return _edged(_brush(words, Levers.whole("impact_amount_size"), UiStyle.colour("impact_gain" if up else "impact_loss", Color.WHITE)), 26)


## "Guard +3" when it goes up, "Guard -4" when it stops an attack: smaller than an amount, and never its color.
static func guard(words: String) -> Label:
	return _edged(_brush(words, Levers.whole("impact_guard_size"), UiStyle.colour("impact_guard", Color.WHITE)), 20)


static func _edged(label: Label, edge: int) -> Label:
	label.add_theme_color_override("font_outline_color", UiStyle.colour("impact_edge", Color.BLACK))
	label.add_theme_constant_override("outline_size", edge)
	return label


## Called once the amount is on the screen and knows its letters: over the lower body of `figure`, whole, and inside `room`.
static func settle_amount(label: Label, figure: Rect2, room: Rect2, lift: float) -> void:
	label.size = label.get_minimum_size()
	label.pivot_offset = label.size / 2.0
	var lowest := room.end.y - label.size.y * 0.8
	var middle := Vector2(clampf(figure.get_center().x, room.position.x + label.size.x / 2.0, room.end.x - label.size.x / 2.0),
		minf(figure.get_center().y + 90.0, lowest))
	label.position = middle - label.size / 2.0 + Vector2(0.0, lift)


## The stamp: a few words on a tilted plate, as wide as its words and never wider than the screen.
static func stamp(words: String, kind: String, middle: Vector2, widest: float) -> PanelContainer:
	var plate := PanelContainer.new()
	plate.name = "Stamp"
	var box := StyleBoxFlat.new()
	box.bg_color = UiStyle.colour("stamp_" + kind, Color(0.58, 0.16, 0.07))
	box.border_color = UiStyle.colour("stamp_ink", Color.WHITE)
	box.set_border_width_all(8)
	box.content_margin_left = 48.0
	box.content_margin_right = 48.0
	box.content_margin_top = 14.0
	box.content_margin_bottom = 22.0
	box.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	box.shadow_size = 22
	plate.add_theme_stylebox_override("panel", box)
	var label := _brush(words, Levers.whole("impact_stamp_size"), box.border_color)
	plate.add_child(label)
	plate.set_meta("widest", widest)
	plate.set_meta("middle", middle)
	return plate


## Called once the stamp is on the screen and knows its letters: shrinks words too long for the screen, then centers the plate.
static func settle_stamp(plate: PanelContainer) -> void:
	var label := plate.get_child(0) as Label
	var box := plate.get_theme_stylebox("panel")
	var font := label.get_theme_font("font")
	var letters := label.get_theme_font_size("font_size")
	# Measured from the letters themselves: a label only learns its new smallest size a frame later.
	var room := float(plate.get_meta("widest")) - box.get_minimum_size().x
	var wide := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x
	if wide > room:
		letters = floori(letters * room / wide)
		label.add_theme_font_size_override("font_size", letters)
	label.update_minimum_size()
	plate.size = font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters) + box.get_minimum_size()
	plate.pivot_offset = plate.size / 2.0
	plate.position = (plate.get_meta("middle") as Vector2) - plate.size / 2.0
	plate.rotation = deg_to_rad(-5.0)


static func wash(where: Rect2, colour: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = colour
	rect.position = where.position
	rect.size = where.size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


static func _brush(words: String, letters: int, ink: Color) -> Label:
	var label := Label.new()
	label.text = words
	label.theme_type_variation = &"TitleLabel"
	label.add_theme_font_size_override("font_size", letters)
	label.add_theme_color_override("font_color", ink)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

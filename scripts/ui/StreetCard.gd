class_name StreetCard
extends Button
## A card of the player's deck as the street sees it (2026-12-26): its suit's frame, its picture, its name and its suit. Only the suit (and a gaffe)
## matters out here, so that is what it says; what it would do in a debate stays in the debate.

const ASPECT := 1429.0 / 2000.0
## The room under the card for its suit and its gaffe.
const UNDER := 96.0
## The same where only the suit is said.
const UNDER_SUIT := 56.0

var card_id := ""
var _chosen_box: Panel
var _face: Control


## `with_gaffe` false hides the gaffe where it does not count (the pavement).
func setup(card: Dictionary, wide: float, with_gaffe: bool = true) -> void:
	card_id = str(card.get("card_id", ""))
	name = "StreetCard_" + card_id
	focus_mode = Control.FOCUS_NONE
	var tall := wide / ASPECT
	var below := UNDER if with_gaffe else UNDER_SUIT
	custom_minimum_size = Vector2(wide, tall + below)
	size = custom_minimum_size
	_face = Control.new()
	_face.name = "Face"
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.size = Vector2(wide, tall)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var suit := str(card.get("suit", ""))
	_chosen_box = Panel.new()
	_chosen_box.name = "Chosen"
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.set_border_width_all(9)
	ring.border_color = Color(0.93, 0.72, 0.25)
	ring.set_corner_radius_all(14)
	_chosen_box.add_theme_stylebox_override("panel", ring)
	_chosen_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chosen_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, -9)
	_chosen_box.hide()
	add_child(_face)
	var art := TextureRect.new()
	art.name = "Art"
	art.texture = load(ArtLoader.card_path(card_id)) if ResourceLoader.exists(ArtLoader.card_path(card_id)) else CardView.PLACEHOLDER_CARD_ART
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_face.add_child(art)
	CardView.place(art, CardView.ART_RECT)
	var frame := TextureRect.new()
	frame.name = "Frame"
	frame.texture = CardView.frame_for(suit)
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	_face.add_child(frame)
	CardView.place(frame, Rect2(0, 0, 1, 1))
	var words := StreetParts.wrapped(str(card.get("name_en", "")), 8.5 if str(card.get("name_en", "")).length() < 18 else 7.2, CardView.INK, "CardName")
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_face.add_child(words)
	CardView.place(words, Rect2(0.10, 0.665, 0.80, 0.245))
	_face.add_child(_chosen_box)
	var under := VBoxContainer.new()
	under.name = "Under"
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	under.position.y = tall + 6.0
	under.size = Vector2(wide, below)
	under.add_theme_constant_override("separation", 0)
	add_child(under)
	var ink: Color = OfficeFrameStyles.look()["on_ground"]
	under.add_child(_centered(StreetParts.label(suit, 10.5, ink, "CardSuit")))
	var gaffe := int(card.get("gaffe", 0) if card.get("gaffe") != null else 0)
	if gaffe > 0 and with_gaffe:
		under.add_child(_centered(StreetParts.label(Text.say("street.card.gaffe", {"count": gaffe}), 9.5, Color(0.70, 0.16, 0.12), "GaffeMark")))


static func _centered(label: Label) -> Label:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func choose(on: bool) -> void:
	_chosen_box.visible = on

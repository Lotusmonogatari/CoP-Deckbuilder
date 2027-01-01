class_name VenueSceneViews
extends RefCounted
## The scene behind an overheard line (2026-11-25, Cameron): when a person with a picture speaks (an Area Characters person, an opponent, a
## staff member or a visitor), the venue's own background fills the top of the screen and the speaker stands over it, full height, with the
## name and title on a plate beside them and the line's card at the foot (2026-12-03, Cameron: option B, in all three styles). A line spoken by
## no one, or by someone with no picture, keeps the venue's background with no figure (2026-12-07). Draws what it is given; nothing here decides a rule.


## The scene as a full-screen Control to sit behind a pop-up card: the picture, a fade into the style's ground, and the person.
static func build(background_id: String, speaker_id: String, facts: Dictionary = {}) -> Control:
	var look := OfficeFrameStyles.look()
	var root := Control.new()
	root.name = "VenueScene"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture := PlaceholderArt.new()
	picture.name = "SceneBackground"
	picture.kind = PlaceholderArt.Kind.BACKGROUND
	picture.art_id = background_id
	picture.fade_all_sides = false
	picture.anchor_right = 1.0
	picture.anchor_bottom = 0.66
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(picture)
	# The picture melts into the ground colour where the card begins.
	var gradient := Gradient.new()
	var ground: Color = look["ground"]
	gradient.colors = PackedColorArray([Color(ground, 0.0), Color(ground, 1.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.0, 0.0)
	texture.fill_to = Vector2(0.0, 1.0)
	var fade := TextureRect.new()
	fade.name = "SceneFade"
	fade.texture = texture
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade.stretch_mode = TextureRect.STRETCH_SCALE
	fade.anchor_right = 1.0
	fade.anchor_top = 0.50
	fade.anchor_bottom = 0.66
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)
	# No speaker ID: the venue alone, with the card at the foot (narration, a colleague, or someone with no picture).
	if not speaker_id.is_empty():
		var person := PlaceholderArt.new()
		person.name = "ScenePerson"
		person.kind = PlaceholderArt.Kind.CHARACTER
		person.art_id = speaker_id
		person.anchor_left = 0.04
		person.anchor_right = 0.96
		person.anchor_top = 0.14
		person.anchor_bottom = 0.76
		person.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(person)
	if not facts.is_empty():
		root.add_child(_name_plate(facts))
	return root


## Puts the scene behind the card an Overlay is showing, over an opaque ground, with the speaker ("" for the venue alone) and their name
## plate on the card's top edge. Returns the scene, which the caller takes down.
static func stand_behind(panel: Overlay, background_id: String, speaker_id: String) -> Control:
	var scene := build(background_id, speaker_id, VenueViews.speaker_facts(speaker_id) if not speaker_id.is_empty() else {})
	var card_host := panel.get_node("CardHost") as Control
	panel.add_child(scene)
	panel.move_child(scene, card_host.get_index())
	if not speaker_id.is_empty() and card_host.get_child_count() > 0:
		follow_card(scene, card_host.get_child(0) as Control)
	panel.set_ground(OfficeFrameStyles.look()["ground"])
	return scene


## Ties the name plate to the line's card (Cameron, 2026-12-07): the plate rests just above the card's top edge, on the right, and moves up
## when the card grows (a codex line, a tip, larger text) instead of being covered. `scene` is what `build` returned; `card` is the card
## that sits over it. Nothing happens when the scene has no plate.
static func follow_card(scene: Control, card: Control) -> void:
	var plate := scene.get_node_or_null("NamePlate") as Control
	if plate == null or card == null:
		return
	var place := func() -> void:
		if not is_instance_valid(plate) or not is_instance_valid(card) or not is_instance_valid(scene) or not scene.is_inside_tree():
			return
		var card_top := card.get_global_rect().position.y - scene.get_global_rect().position.y
		# The plate's own top edge, never above the top of the screen.
		# A plate measured while its text had no width yet is far taller than it needs: let it shrink back to its own contents.
		if plate.size.y > plate.get_combined_minimum_size().y + 0.5:
			plate.size.y = 0.0
		plate.position.y = maxf(0.0, card_top - plate.size.y - ScrollStyle.len_px(10.0))
	card.item_rect_changed.connect(place)
	plate.resized.connect(place)
	place.call_deferred()


## The speaker's name and title on a plate in the style's own card colours, to the right of the figure. It hangs down from a fixed height
## so a taller card at the foot (larger text) never has to move it.
static func _name_plate(facts: Dictionary) -> Control:
	var look := OfficeFrameStyles.look()
	var plate := OfficeFrameStyles.card(look)
	plate.name = "NamePlate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.anchor_left = 0.50
	plate.anchor_right = 0.96
	# Vertical place: set by `follow_card` so the plate always rests on the card's top edge (Cameron, 2026-12-07: it was hung at a fixed
	# height and a taller card covered it). Its top edge is placed in pixels, so the anchors are left at the top and it keeps its own height.
	plate.anchor_top = 0.0
	plate.anchor_bottom = 0.0
	plate.grow_vertical = Control.GROW_DIRECTION_END
	var column := plate.get_node("Column") as VBoxContainer
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	if facts.get("color") != null:
		var swatch := ColorRect.new()
		swatch.name = "PartySwatch"
		swatch.color = facts["color"]
		swatch.custom_minimum_size = Vector2(22, 22)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		name_row.add_child(swatch)
	var name_label := UiKit.line(str(facts.get("name", "")), "HeaderLabel")
	name_label.name = "SpeakerName"
	name_label.custom_minimum_size.x = 0.0
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(name_label)
	column.add_child(name_row)
	if not str(facts.get("detail", "")).is_empty():
		var detail := UiKit.line(str(facts["detail"]), "SmallLabel")
		detail.name = "SpeakerDetail"
		detail.custom_minimum_size.x = 0.0
		column.add_child(detail)
	return plate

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


## The speaker's name and title on a plate in the style's own card colours, to the right of the figure. It hangs down from a fixed height
## so a taller card at the foot (larger text) never has to move it.
static func _name_plate(facts: Dictionary) -> Control:
	var look := OfficeFrameStyles.look()
	var plate := OfficeFrameStyles.card(look)
	plate.name = "NamePlate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.anchor_left = 0.50
	plate.anchor_right = 0.96
	# Beside the figure's chest, well above where the card begins: with a codex line and a title the card grows upward and covered a plate
	# hung at 0.55 (a tester's screenshot, 2026-12-07).
	plate.anchor_top = 0.32
	plate.anchor_bottom = 0.32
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

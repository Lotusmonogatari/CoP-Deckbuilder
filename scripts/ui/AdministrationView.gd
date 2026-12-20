class_name AdministrationView
extends RefCounted
## Draws the Administration screen (P13, 2026-11-20) from AdministrationModel's data: one card per group, each row a
## label on the left and its current value as a chip on the right, then the Political Pressure box with its one button.
## Draws only. It reads no game state and says nothing the model did not hand it.


## The cards, in order: the four groups, then the Political Pressure box.
static func cards(model: Dictionary) -> Array[Control]:
	var look := OfficeFrameStyles.look()
	var out: Array[Control] = []
	for group: Dictionary in model["groups"]:
		var card := OfficeFrameStyles.card(look, str(group["title"]))
		card.name = "AdminGroup_" + str(group["id"])
		var column := card.get_node("Column") as VBoxContainer
		column.add_theme_constant_override("separation", 0)
		var first := true
		for row: Dictionary in group["rows"]:
			if not first:
				column.add_child(_hairline(look))
			first = false
			column.add_child(_row(look, row))
		out.append(card)
	out.append(_pressure_card(look, model["pressure"]))
	return out


## One row: a tappable Button (the old menu's own node name) holding the label and the value chip, or, for a row with
## `hints` and nothing to press (reporting a problem), a label with its lines under it.
static func _row(look: Dictionary, row: Dictionary) -> Control:
	if row.has("slider"):
		return _slider_row(look, row)
	var press: Callable = row["press"]
	var label := Label.new()
	label.name = "RowLabel"
	label.text = str(row["label"])
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(LevelBriefingStyles.SIZE_BODY + 1.0))
	if not press.is_valid():
		var box := VBoxContainer.new()
		box.name = str(row["node"])
		box.add_theme_constant_override("separation", 2)
		box.custom_minimum_size.y = OfficeFrameStyles.touch_height()
		box.add_child(label)
		for hint: Variant in row.get("hints", []):
			var line := UiKit.line(str(hint), "SmallLabel")
			line.custom_minimum_size.x = 0.0
			box.add_child(line)
		return box
	var button := Button.new()
	button.name = str(row["node"])
	button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var quiet := StyleBoxEmpty.new()
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color(look["tile"].r, look["tile"].g, look["tile"].b, 0.6)
	for state: String in ["normal", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, quiet)
	for state: String in ["hover", "pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(state, pressed)
	button.pressed.connect(Haptics.confirm)
	button.pressed.connect(press)
	var line := HBoxContainer.new()
	line.name = "RowLine"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(label)
	# The chip sits in a holder that is not a row: UiKit.wrap_all gives every label directly in a row the row's spare
	# width, which would stretch the chip across half the card.
	var holder := MarginContainer.new()
	holder.name = "RowValueHolder"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size_flags_horizontal = Control.SIZE_SHRINK_END
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.add_child(_value_chip(look, str(row["value"])))
	line.add_child(holder)
	button.add_child(line)
	return button


## A sound slider row (2026-12-01): the label, a touch-sized slider from 0 to 100, and the level beside it. Moving the
## slider sets its bus at once and saves it (Layout.set_volume_level); the row is not rebuilt, so the drag is not broken.
static func _slider_row(look: Dictionary, row: Dictionary) -> Control:
	var spec: Dictionary = row["slider"]
	var key := str(spec["key"])
	var line := HBoxContainer.new()
	line.name = str(row["node"])
	line.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	line.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(12.0)))
	var picture := MusicTracksPanel.icon(str(spec.get("icon", ""))) if not str(spec.get("icon", "")).is_empty() else null
	if picture != null:
		var art := TextureRect.new()
		art.name = "SliderIcon"
		art.texture = picture
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		art.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(56.0), OfficeFrameStyles.len_px(56.0))
		line.add_child(art)
	var label := Label.new()
	label.name = "RowLabel"
	label.text = str(row["label"])
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_stretch_ratio = 1.0
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(LevelBriefingStyles.SIZE_BODY + 1.0))
	line.add_child(label)
	var slider := HSlider.new()
	slider.name = "VolumeSlider_" + key
	slider.min_value = VolumeMath.MIN_LEVEL
	slider.max_value = VolumeMath.MAX_LEVEL
	slider.step = 1.0
	slider.value = float(spec["level"])
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_stretch_ratio = 2.0
	slider.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	_dress_slider(slider, look)
	line.add_child(slider)
	var holder := MarginContainer.new()
	holder.name = "RowValueHolder"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size_flags_horizontal = Control.SIZE_SHRINK_END
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var chip := _value_chip(look, str(spec["value_text"]))
	chip.custom_minimum_size.x = OfficeFrameStyles.len_px(72.0)
	(chip as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	holder.add_child(chip)
	line.add_child(holder)
	slider.value_changed.connect(func(level: float) -> void:
		Layout.set_volume_level(key, int(level))
		(chip as Label).text = Text.say("admin.sound_level", {"level": int(level)}))
	return line


## A slider a thumb can hit: a thick track in the look's colours and a round grabber about a finger wide.
static func _dress_slider(slider: HSlider, look: Dictionary) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color(look["muted"].r, look["muted"].g, look["muted"].b, 0.35)
	track.set_corner_radius_all(int(OfficeFrameStyles.len_px(8.0)))
	track.content_margin_top = OfficeFrameStyles.len_px(7.0)
	track.content_margin_bottom = OfficeFrameStyles.len_px(7.0)
	var filled := track.duplicate() as StyleBoxFlat
	filled.bg_color = look["ink"]
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", filled)
	slider.add_theme_stylebox_override("grabber_area_highlight", filled)
	var disc := _disc(look["ink"], int(OfficeFrameStyles.len_px(34.0)))
	slider.add_theme_icon_override("grabber", disc)
	slider.add_theme_icon_override("grabber_highlight", disc)
	slider.add_theme_icon_override("grabber_disabled", disc)


## A filled circle texture, soft at the very edge.
static func _disc(colour: Color, size_px: int) -> Texture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.9, 1.0])
	gradient.colors = PackedColorArray([colour, colour, Color(colour.r, colour.g, colour.b, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = size_px
	texture.height = size_px
	return texture


## The current value as a small tile on the right of the row.
static func _value_chip(look: Dictionary, value: String) -> Control:
	var chip := Label.new()
	chip.name = "RowValue"
	chip.text = value
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.autowrap_mode = TextServer.AUTOWRAP_OFF
	chip.set_meta(UiKit.ONE_LINE_META, true)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_theme_font_size_override("font_size", OfficeFrameStyles.px(LevelBriefingStyles.SIZE_BODY))
	chip.add_theme_color_override("font_color", look["ink"])
	chip.add_theme_stylebox_override("normal", LevelBriefingStyles.chip_box(look))
	return chip


static func _hairline(look: Dictionary) -> Control:
	var rule := ColorRect.new()
	rule.name = "RowRule"
	rule.color = Color(look["muted"].r, look["muted"].g, look["muted"].b, 0.35)
	rule.custom_minimum_size = Vector2(0.0, 2.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


## The Political Pressure box: its title, the tier in force, what the next tier does, and the one button.
static func _pressure_card(look: Dictionary, pressure: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, str(pressure["title"]))
	card.name = "AdminPressure"
	var column := card.get_node("Column") as VBoxContainer
	var now := Label.new()
	now.name = "PressureNow"
	now.text = str(pressure["now"])
	column.add_child(now)
	var blurb := UiKit.line(str(pressure["blurb"]), "SmallLabel")
	blurb.custom_minimum_size.x = 0.0
	column.add_child(blurb)
	var button: Button = pressure["button"]
	OfficeFrameStyles.dress_card_button(button, look, not button.disabled)
	button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	button.custom_minimum_size.x = 0.0
	column.add_child(button)
	return card

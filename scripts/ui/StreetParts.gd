class_name StreetParts
extends RefCounted
## The furniture the three street games share (2026-12-26): the header with Pack up, the dark strip under it, the site's painting with its weather, a
## box of words, and the crate at the bottom. They wear whatever look the campaign screens wear and decide nothing.


static func label(text: String, mockup_px: float, colour: Color, node_name: String = "") -> Label:
	var out := Label.new()
	if not node_name.is_empty():
		out.name = node_name
	out.text = text
	out.add_theme_font_size_override("font_size", OfficeFrameStyles.px(mockup_px))
	out.add_theme_color_override("font_color", colour)
	out.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.set_meta(UiKit.ONE_LINE_META, true)   # UiKit.wrap_all leaves it alone
	return out


static func wrapped(text: String, mockup_px: float, colour: Color, node_name: String = "") -> Label:
	var out := label(text, mockup_px, colour, node_name)
	out.remove_meta(UiKit.ONE_LINE_META)
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.custom_minimum_size.x = 0.0
	out.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return out


static func flat_box(fill: Color, border: Color, border_px: float = 2.0, margin_px: float = 6.0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(int(OfficeFrameStyles.len_px(border_px)))
	box.set_content_margin_all(OfficeFrameStyles.len_px(margin_px))
	return box


## A full-width strip pinned at `top`, `height` tall, holding a row.
static func strip(node_name: String, top: float, height: float, fill: Color) -> HBoxContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.content_margin_left = 32.0
	box.content_margin_right = 32.0
	panel.add_theme_stylebox_override("panel", box)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	panel.offset_top = top
	panel.offset_bottom = top + height
	var row := HBoxContainer.new()
	row.name = "Row"
	row.add_theme_constant_override("separation", 24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(row)
	return row


## The site's painting, filling `area`, with the day's weather over it.
static func backdrop(site: Dictionary, weather: Dictionary, dark: bool) -> Control:
	var holder := Control.new()
	holder.name = "SiteScene"
	holder.clip_contents = true
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture := TextureRect.new()
	picture.name = "SitePicture"
	var path := StreetScenes.path_for(site, GameState.protagonist_id, GameState.current_month())
	picture.texture = load(path) if ResourceLoader.exists(path) else null
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if dark:
		picture.modulate = Color(0.42, 0.46, 0.66)
	holder.add_child(picture)
	var sky := StreetWeatherLayer.new()
	sky.name = "Weather"
	sky.kind = str(weather.get("weather_id", ""))
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(sky)
	return holder


## A button in the campaign look, `width` 0 to fill.
static func button(look: Dictionary, node_name: String, text: String, on_press: Callable, width: float = 0.0) -> Button:
	var out := Button.new()
	out.name = node_name
	out.text = text
	out.custom_minimum_size = Vector2(width, OfficeFrameStyles.touch_height())
	OfficeFrameStyles.dress_card_button(out, look, true)
	out.pressed.connect(on_press)
	return out


## A figure's texture without its empty margins, so feet stand on the ground.
static var _trimmed: Dictionary = {}
static func figure(character_id: String) -> Texture2D:
	if _trimmed.has(character_id):
		return _trimmed[character_id]
	var texture := ArtLoader.character(character_id)
	if texture != null:
		var image := texture.get_image()
		var used := image.get_used_rect() if image != null else Rect2i()
		if used.size.x > 0 and used.size != Vector2i(texture.get_size()):
			var cut := AtlasTexture.new()
			cut.atlas = texture
			cut.region = Rect2(used)
			texture = cut
	_trimmed[character_id] = texture
	return texture


## Lets the pictures go when a game closes.
static func forget_figures() -> void:
	_trimmed.clear()

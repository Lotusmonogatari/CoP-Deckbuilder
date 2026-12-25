class_name CityLook
extends RefCounted
## Draws a city's look (2026-12-25, from Cameron's mock-ups "City looks abroad"): the lit frames, the quiet panels, the buttons, the glowing
## names, the ground behind every screen and the marks that show energy. Colours, fonts, pictures and sizes are the city's own rows in the UI
## Styles tab; which city and which room is CityLooks' and the Regions tab's. Everything here is only asked for while `active()`.
##
## Two line colours take turns down a screen (line_a and line_b, with their glows), which is what makes a list read as a row of signs.

## How far a glow reaches at full strength, in the mock-ups' pixels, when the city names none.
const GLOW := 9.0


static func active() -> bool:
	return not UiStyle.city().is_empty()


static func colour(token: String) -> Color:
	return UiStyle.colour(token)


## A row of the city's look that is not a colour: a picture's name, a shape, the city's sign.
static func text(group: String, token: String) -> String:
	return UiStyles.token(UiStyle.idx(), UiStyle.city(), group, token)


static func px(token: String, fallback: float) -> float:
	return LevelBriefingStyles.len_px(UiStyle.number("shape", token, fallback))


static func font(role: String) -> Font:
	return UiStyleTheme.face(UiStyleTheme.city_font(UiStyle.city(), role, UiStyle.idx()))


# --- Boxes -------------------------------------------------------------------------------------------------------------------------

## A lit frame. `turn` picks the colour: even is the first, odd the second.
static func frame_box(turn: int = 0, margin: float = 12.0, radius: float = -1.0) -> StyleBoxFlat:
	var side := "a" if turn % 2 == 0 else "b"
	var box := StyleBoxFlat.new()
	box.bg_color = colour("fill_" + side)
	box.border_color = colour("line_" + side)
	box.set_border_width_all(int(px("line_px", 2.0)))
	box.set_corner_radius_all(int(LevelBriefingStyles.len_px(radius if radius >= 0.0 else UiStyle.number("radius_px", "panel", 10.0))))
	_light(box, "glow_" + side, 1.0)
	_pad(box, margin)
	return box


## A quiet panel: facts to read, nothing to press.
static func quiet_box(margin: float = 12.0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	var fill := colour("quiet_fill")
	box.bg_color = Color(fill.r, fill.g, fill.b, 0.95)
	box.border_color = colour("quiet_edge")
	box.set_border_width_all(int(LevelBriefingStyles.len_px(1.0)))
	box.set_corner_radius_all(int(LevelBriefingStyles.len_px(UiStyle.number("radius_px", "chip", 10.0))))
	_pad(box, margin)
	return box


## A button. The way on is filled and lit; the others are dark with a lit edge. One that cannot be pressed has no light at all.
static func button_box(primary: bool, enabled: bool = true, pressed: bool = false) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = colour("button" if primary else "button_two")
	if not enabled:
		box.bg_color = colour("quiet_fill")
		box.border_color = colour("quiet_edge")
		box.set_border_width_all(int(LevelBriefingStyles.len_px(1.0)))
	elif primary:
		_light(box, "button_glow", 0.9)
	else:
		box.border_color = colour("line_a")
		box.set_border_width_all(int(px("line_px", 2.0)))
		_light(box, "glow_a", 0.8)
	if pressed and enabled:
		box.bg_color = box.bg_color.lightened(0.14)
	box.set_corner_radius_all(int(LevelBriefingStyles.len_px(UiStyle.number("radius_px", "button", 26.0))))
	box.content_margin_left = LevelBriefingStyles.len_px(14.0)
	box.content_margin_right = LevelBriefingStyles.len_px(14.0)
	box.content_margin_top = LevelBriefingStyles.len_px(4.0)
	box.content_margin_bottom = LevelBriefingStyles.len_px(4.0)
	return box


static func button_ink(primary: bool, enabled: bool = true) -> Color:
	if not enabled:
		return colour("ink_quiet")
	return colour("button_ink" if primary else "button_two_ink")


const _INKS: Array[String] = ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]


## Dresses a button from its own state, so one greyed later still looks it.
static func dress_button(button: Button, primary: bool, mockup_px: float = 0.0) -> void:
	_dress(button, button_box(primary), button_box(primary, true, true), button_box(primary, false), button_ink(primary), mockup_px)
	button.add_theme_font_override("font", font("strong"))


## A small filled button inside a lit frame, in that frame's colour.
static func dress_filled(button: Button, turn: int) -> void:
	var second := turn % 2 == 1
	var box := button_box(true)
	box.bg_color = colour("button" if second else "accent")
	var glow_token := "button_glow" if second else "glow_a"
	_light(box, glow_token, 0.9)
	var pressed := box.duplicate() as StyleBoxFlat
	pressed.bg_color = box.bg_color.lightened(0.2)
	_dress(button, box, pressed, button_box(true, false), colour("button_ink" if second else "brief_on_accent"), LevelBriefingStyles.SIZE_BUTTON)
	button.add_theme_font_override("font", font("strong"))


## Dresses a button that is a whole card of words (an answer, a place): a lit frame, its words in the page's ink.
static func dress_card(button: Button, turn: int, margin: float = 12.0) -> void:
	var lit := frame_box(turn, margin)
	var pressed := frame_box(turn, margin)
	pressed.bg_color = pressed.bg_color.lightened(0.12)
	_dress(button, lit, pressed, quiet_box(margin), colour("ink_on_dark"), 0.0)


const LETTER_META := "city_letter"
const LETTER := 30.0


## Dresses an answer: a lit frame with its letter in a disc on the left (the button carries the letter in LETTER_META).
static func dress_answer(button: Button, turn: int, mockup_px: float) -> void:
	dress_card(button, turn, 10.0)
	button.add_theme_font_size_override("font_size", LevelBriefingStyles.px(mockup_px))
	button.add_theme_font_override("font", font("strong"))
	var letter := str(button.get_meta(LETTER_META, ""))
	if letter.is_empty():
		return
	for state: String in ["normal", "hover", "focus", "pressed", "hover_pressed", "disabled"]:
		var box := button.get_theme_stylebox(state).duplicate() as StyleBoxFlat
		box.content_margin_left = LevelBriefingStyles.len_px(LETTER + 24.0)
		button.add_theme_stylebox_override(state, box)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var disc := button.get_node_or_null("LetterDisc") as Label
	if disc == null:
		disc = Label.new()
		disc.name = "LetterDisc"
		disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		disc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		disc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		button.add_child(disc)
	disc.text = letter
	var round := StyleBoxFlat.new()
	round.bg_color = colour("quiet_edge" if button.disabled else "accent")
	round.set_corner_radius_all(int(LevelBriefingStyles.len_px(LETTER / 2.0)))
	disc.add_theme_stylebox_override("normal", round)
	disc.add_theme_font_override("font", font("strong"))
	disc.add_theme_font_size_override("font_size", int(LevelBriefingStyles.len_px(15.0)))
	disc.add_theme_color_override("font_color", colour("brief_on_accent"))
	disc.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	var half := LevelBriefingStyles.len_px(LETTER / 2.0)
	disc.offset_left = LevelBriefingStyles.len_px(12.0)
	disc.offset_right = disc.offset_left + half * 2.0
	disc.offset_top = -half
	disc.offset_bottom = half


## Draws a quiet panel behind a row or column of words that stands on a picture, a little larger than it. Safe to call again.
const PLATE_ROOM := 20.0


static func back_plate(content: Control) -> void:
	if content.has_meta("city_plate"):
		return
	content.set_meta("city_plate", true)
	var box := quiet_box(0.0)
	var room := PLATE_ROOM
	for label: Node in content.find_children("*", "Label", true, false):
		(label as Label).add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	content.draw.connect(func() -> void: content.draw_style_box(box, Rect2(Vector2.ZERO, content.size).grow(room)))
	content.queue_redraw()


static func _dress(button: Button, normal: StyleBox, pressed: StyleBox, disabled: StyleBox, ink: Color, mockup_px: float) -> void:
	for state: String in ["normal", "hover", "focus"]:
		button.add_theme_stylebox_override(state, normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	for state: String in _INKS:
		button.add_theme_color_override(state, ink)
	button.add_theme_color_override("font_disabled_color", colour("ink_quiet"))
	if mockup_px > 0.0:
		button.add_theme_font_size_override("font_size", LevelBriefingStyles.px(mockup_px))


## The theme's own button, for every screen that dresses none of its own (the menu, settings, a loss).
static func plain_button_box(state: String) -> StyleBoxFlat:
	var box := button_box(false, state != "disabled", state.contains("pressed"))
	box.content_margin_top = 10.0
	box.content_margin_bottom = 10.0
	return box


static func _light(box: StyleBoxFlat, token: String, strength: float) -> void:
	var glow := colour(token)
	box.shadow_color = Color(glow.r, glow.g, glow.b, 0.42 * strength)
	box.shadow_size = int(px("glow_px", GLOW))


static func _pad(box: StyleBoxFlat, margin: float) -> void:
	box.set_content_margin_all(LevelBriefingStyles.len_px(margin))


# --- The ground and the rooms -------------------------------------------------------------------------------------------------------

## The city's ground behind a page: its picture, or its colour while none is drawn.
static func ground_box(token: String = "ground") -> StyleBox:
	var picture := ArtLoader.background_path(text("art", token))
	if picture.is_empty():
		var flat := StyleBoxFlat.new()
		flat.bg_color = UiStyle.ground_colour()
		return flat
	var box := StyleBoxTexture.new()
	box.texture = load(picture)
	return box


## The picture of the room a stage is held in here, or "" at home or when the region names none.
static func room_picture(stage_id: String) -> String:
	if not active():
		return ""
	var stage: Variant = DataDB._stages_by_id.get(stage_id)
	return CityLooks.room_picture(RunTrips.region_here(GameState), stage as Dictionary) if stage is Dictionary else ""


## How much of a talking screen the room takes, from the top (the mock-up's 520 of 844); the ground shows under it.
const ROOM_SHARE := 0.616


## Lays a room picture out the way the mock-ups do: across the top, no dimming over it, a lit line where it ends and the ground below.
static func fit_room(screen: Control, background: Control, share: float = ROOM_SHARE) -> void:
	background.anchor_bottom = share
	background.offset_bottom = 0.0
	dress_room(screen, background)


## The same without moving the picture's edge, for a screen that places it itself. Safe to call again.
static func dress_room(screen: Control, background: Control) -> void:
	for name: String in ["BackgroundScrim", "BackgroundPanel"]:
		var tint := screen.get_node_or_null(name) as CanvasItem
		if tint != null:
			tint.hide()
	if screen.has_node("CityGround"):
		return
	var ground := Panel.new()
	ground.name = "CityGround"
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ground.add_theme_stylebox_override("panel", ground_box())
	screen.add_child(ground)
	screen.move_child(ground, background.get_index())
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var edge := ColorRect.new()
	edge.name = "CityRoomEdge"
	edge.color = colour("line_b")
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.add_child(edge)
	edge.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	edge.offset_top = -px("line_px", 2.0)


# --- Glowing words ------------------------------------------------------------------------------------------------------------------

## Lights a label like a neon sign: soft outlines of the glow colour behind its letters. `role` is the font (display or sign).
static func glow(label: Label, role: String = "display", ink_token: String = "title", glow_token: String = "title_glow") -> void:
	label.add_theme_font_override("font", font(role))
	label.add_theme_color_override("font_color", colour(ink_token))
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	NeonGlow.attach(label, colour(glow_token))


## The city's own name for itself, in its own writing (東京), as a sign.
static func city_sign(mockup_px: float) -> Label:
	var label := Label.new()
	label.name = "CitySign"
	label.text = text("art", "sign")
	label.visible = not label.text.is_empty()
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.add_theme_font_size_override("font_size", LevelBriefingStyles.px(mockup_px))
	glow(label, "sign", "sign", "sign_glow")
	return label


# --- Energy -------------------------------------------------------------------------------------------------------------------------

## One mark of energy in the city's shape, lit while it can be spent.
static func energy_mark(lit: bool) -> CityEnergyMark:
	var mark := CityEnergyMark.new()
	mark.lit = lit
	return mark

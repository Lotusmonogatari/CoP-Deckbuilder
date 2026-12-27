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


## True while the player is in a city whose look is on: only then are its map, its rooms and its name what the pages are about. At home a
## city's look is a coat of paint.
static func abroad() -> bool:
	return active() and Offices.is_abroad(GameState.office_location)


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
# A frame is what can be chosen or pressed; a quiet panel holds facts; a plate stands on the ground and wears the ground's own ink. Beside
# its fill and edge a frame or button wears what the city's rows give: a glow (Tokyo), a lip under it (Rome, Singapore) or over it (Beijing's
# snow, only in the seasons that have it), a line inside it (Washington) or round it (Singapore), or a broken stone outline (Rome).

const SIDES := "abcd"


## Which of the city's frame colours the `turn`-th frame down a screen takes: shape/sides says how many take turns.
static func side(turn: int) -> String:
	return SIDES[posmod(turn, clampi(int(UiStyle.number("shape", "sides", 2.0)), 1, SIDES.length()))]


static func frame_box(turn: int = 0, margin: float = 12.0, radius: float = -1.0) -> CityBox:
	var now := side(turn)
	var box := CityBox.new()
	box.bg_color = colour("fill_" + now)
	box.border_color = colour("line_" + now)
	box.set_border_width_all(int(px("line_px", 2.0)))
	box.set_corner_radius_all(int(LevelBriefingStyles.len_px(radius if radius >= 0.0 else UiStyle.number("radius_px", "panel", 10.0))))
	_light(box.flat, "glow_" + now, 1.0)
	_extras(box, "")
	if UiStyle.number("shape", "slab") > 0.0:
		box.slab = true
		var grain := ArtLoader.background_path(text("art", "grain"))
		box.grain = load(grain) as Texture2D if not grain.is_empty() else null
		margin += 2.0
	box.set_content_margin_all(LevelBriefingStyles.len_px(margin))
	return box


## A frame that cannot be chosen now: no light, no lip, and a dashed edge in the cities whose mock-ups dash it.
static func blocked_box(margin: float = 12.0) -> CityBox:
	var box := CityBox.new()
	box.flat = _flat("blocked_fill", "blocked_edge", margin)
	box.dashed = UiStyle.number("shape", "blocked_dash") > 0.0
	box.set_content_margin_all(LevelBriefingStyles.len_px(margin))
	return box


## A quiet panel: facts to read, nothing to press.
static func quiet_box(margin: float = 12.0) -> StyleBoxFlat:
	return _flat("quiet_fill", "quiet_edge", margin)


## The same for words in the ground's own ink (a screen whose labels take the theme's colour). In most cities it is the quiet panel.
static func plate_box(margin: float = 12.0) -> StyleBoxFlat:
	return _flat("panel", "panel_edge", margin)


## A theme for words that stand in a frame or a quiet panel, in a card's ink, so a line of any kind written there reads.
static func card_words() -> Theme:
	var words := Theme.new()
	var ink := colour("brief_ink")
	for type_name: String in ["Label", "SmallLabel", "HeaderLabel", "TitleLabel"]:
		words.set_color("font_color", type_name, ink)
	words.set_color("font_color", "JapaneseAccent", Color(ink.r, ink.g, ink.b, UiStyleTheme.JP_ACCENT_ALPHA))
	return words


static func _flat(fill_token: String, edge_token: String, margin: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	var fill := colour(fill_token)
	box.bg_color = Color(fill.r, fill.g, fill.b, UiStyle.number("shape", "quiet_opacity", 0.95))
	box.border_color = colour(edge_token)
	box.set_border_width_all(int(px("quiet_line_px", 1.0)))
	box.set_corner_radius_all(int(LevelBriefingStyles.len_px(UiStyle.number("radius_px", "chip", 10.0))))
	_pad(box, margin)
	return box


## A button. The way on is filled; the others are the city's second button. One that cannot be pressed has no light, lip or line at all.
static func button_box(primary: bool, enabled: bool = true, pressed: bool = false) -> CityBox:
	var box := CityBox.new()
	var kind := "button" if primary else "button_two"
	box.bg_color = colour(kind)
	if not enabled:
		box.flat = _flat("blocked_fill", "blocked_edge", 0.0)
		box.dashed = UiStyle.number("shape", "blocked_dash") > 0.0
	elif primary:
		box.border_color = colour("button_edge")
		box.set_border_width_all(int(px("button_line_px", 0.0)))
		_light(box.flat, "button_glow", 0.9)
	else:
		box.border_color = colour("button_two_edge")
		box.set_border_width_all(int(px("line_px", 2.0) if UiStyle.number("shape", "button_two_line_px") <= 0.0 else px("button_two_line_px", 2.0)))
		_light(box.flat, "glow_a", 0.8)
	if enabled:
		_extras(box, kind + "_")
	if pressed and enabled:
		box.bg_color = box.bg_color.lightened(0.14)
	box.set_corner_radius_all(int(LevelBriefingStyles.len_px(UiStyle.number("radius_px", "button", 26.0))))
	box.content_margin_left = LevelBriefingStyles.len_px(14.0)
	box.content_margin_right = LevelBriefingStyles.len_px(14.0)
	box.content_margin_top = LevelBriefingStyles.len_px(4.0)
	box.content_margin_bottom = LevelBriefingStyles.len_px(4.0)
	return box


## Gives a frame ("") or a button ("button_", "button_two_") the lip, the inner line and the ring the city's rows name for it.
static func _extras(box: CityBox, prefix: String) -> void:
	box.lip_px = px(prefix + "lip_px", 0.0) if _lip_in_season() else 0.0
	box.lip = colour(prefix + "lip") if box.lip_px != 0.0 else Color(0, 0, 0, 0)
	if box.lip_px != 0.0:
		box.lip.a = UiStyle.number("shape", "lip_opacity", 1.0)
	box.inner_px = px(prefix + "inner_px", 0.0)
	box.inner_at = px("inner_at", 3.0)
	box.inner = colour(prefix + "inner") if box.inner_px > 0.0 else Color(0, 0, 0, 0)
	box.ring_px = px(prefix + "ring_px", 0.0)
	box.ring = colour(prefix + "ring") if box.ring_px > 0.0 else Color(0, 0, 0, 0)


## Beijing's snow lies on its frames only in the seasons its row lists; a city that lists none wears its lip all year.
static func _lip_in_season() -> bool:
	var seasons := text("shape", "lip_seasons")
	return seasons.is_empty() or season() in Array(seasons.split(",")).map(func(name: String) -> String: return name.strip_edges())


## How far a frame reaches outside its own rectangle, in pixels: the room a scrolling page must leave so nothing is cut off.
static func reach() -> float:
	return maxf(px("glow_px", GLOW) * 1.6, maxf(absf(px("lip_px", 0.0)), 0.0) + px("ring_px", 0.0) + (2.0 if UiStyle.number("shape", "glow_px", GLOW) <= 0.0 else 0.0))


static func button_ink(primary: bool, enabled: bool = true) -> Color:
	if not enabled:
		return colour("blocked_ink")
	return colour("button_ink" if primary else "button_two_ink")


const _INKS: Array[String] = ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]


## Dresses a button from its own state, so one greyed later still looks it.
static func dress_button(button: Button, primary: bool, mockup_px: float = 0.0) -> void:
	_dress(button, button_box(primary), button_box(primary, true, true), button_box(primary, false), button_ink(primary), mockup_px)
	button.add_theme_font_override("font", font("strong"))


## A small filled button inside a lit frame, in that frame's colour.
static func dress_filled(button: Button, turn: int) -> void:
	if UiStyle.number("shape", "glow_px", GLOW) <= 0.0:
		dress_button(button, true, LevelBriefingStyles.SIZE_BUTTON)   # only the neon city's small buttons take turns
		return
	var second := turn % 2 == 1
	var box := button_box(true)
	box.bg_color = colour("button" if second else "accent")
	var glow_token := "button_glow" if second else "glow_a"
	_light(box.flat, glow_token, 0.9)
	var pressed := box.copy()
	pressed.bg_color = box.bg_color.lightened(0.2)
	_dress(button, box, pressed, button_box(true, false), colour("button_ink" if second else "brief_on_accent"), LevelBriefingStyles.SIZE_BUTTON)
	button.add_theme_font_override("font", font("strong"))


## Dresses a button that is a whole card of words (an answer, a place): a lit frame, its words in the page's ink.
static func dress_card(button: Button, turn: int, margin: float = 12.0) -> void:
	var lit := frame_box(turn, margin)
	var pressed := frame_box(turn, margin)
	pressed.bg_color = pressed.bg_color.lightened(0.12)
	_dress(button, lit, pressed, blocked_box(margin), colour("brief_ink"), 0.0)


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
		var box := button.get_theme_stylebox(state).duplicate(true) as StyleBox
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
	round.bg_color = colour("blocked_edge" if button.disabled else "letter")
	round.set_corner_radius_all(int(px("letter_radius_px", LETTER / 2.0)))
	disc.add_theme_stylebox_override("normal", round)
	disc.add_theme_font_override("font", font("strong"))
	disc.add_theme_font_size_override("font_size", int(LevelBriefingStyles.len_px(15.0)))
	disc.add_theme_color_override("font_color", colour("letter_ink"))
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
	content.theme = card_words()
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
	button.add_theme_color_override("font_disabled_color", colour("blocked_ink"))
	if mockup_px > 0.0:
		button.add_theme_font_size_override("font_size", LevelBriefingStyles.px(mockup_px))


## The theme's own button, for every screen that dresses none of its own (the menu, settings, a loss).
## (A flat box: the party's outline and the narrow screens work on it.)
static func plain_button_box(state: String) -> StyleBoxFlat:
	var dressed := button_box(false, state != "disabled", state.contains("pressed"))
	var box := dressed.flat
	box.content_margin_left = dressed.content_margin_left
	box.content_margin_right = dressed.content_margin_right
	if dressed.lip_px > 0.0:
		box.shadow_color = dressed.lip
		box.shadow_size = 1
		box.shadow_offset = Vector2(0, dressed.lip_px)
	box.content_margin_top = 10.0
	box.content_margin_bottom = 10.0
	return box


static func _light(box: StyleBoxFlat, token: String, strength: float) -> void:
	if UiStyle.number("shape", "glow_px", GLOW) <= 0.0:
		return   # only a neon city glows
	var glow := colour(token)
	box.shadow_color = Color(glow.r, glow.g, glow.b, 0.42 * strength)
	box.shadow_size = int(px("glow_px", GLOW))


static func _pad(box: StyleBoxFlat, margin: float) -> void:
	box.set_content_margin_all(LevelBriefingStyles.len_px(margin))


# --- The ground and the rooms -------------------------------------------------------------------------------------------------------

## Today's season, by the Rules tab's own table.
static func season() -> String:
	return Seasons.season_of(GameState.current_month(), DataDB.rules.get("seasons", {}))


## The name of a picture as it looks now: CITY_BEIJING_MAP_SUMMER in summer when that file is there, else the plain one (the same rule the
## places at home follow), so Beijing's snow is only seen when it should be (Cameron, 2026-12-25).
static func in_season(picture_id: String) -> String:
	return VenueRules.seasonal_background(picture_id, season(), func(id: String) -> bool: return ArtLoader.exists(ArtLoader.folder("background") + id + ".png"))


## A picture the city's rows name (ground, map, window), as it looks this season.
static func art(token: String) -> String:
	return in_season(text("art", token))


## The city's ground behind a page: its picture, or its colour while none is drawn. The parts that must keep their shape on a shorter or
## longer phone (a painted roof at the top, snow or paving at the foot) are the rows top_px and bottom_px (map_top_px ... for the map).
## `picture_token` is another of the city's pictures laid out the same way (the skyline of home on the map's page).
static func ground_box(token: String = "ground", picture_token: String = "") -> StyleBox:
	var picture := ArtLoader.background_path(art(picture_token if not picture_token.is_empty() else token))
	if picture.is_empty():
		var flat := StyleBoxFlat.new()
		flat.bg_color = UiStyle.ground_colour()
		return flat
	var box := StyleBoxTexture.new()
	box.texture = load(picture)
	box.texture_margin_top = px(token + "_top_px", 0.0)
	box.texture_margin_bottom = px(token + "_bottom_px", 0.0)
	box.set_content_margin_all(0.0)
	return box


## The picture of the room a stage is held in here, or "" at home or when the region names none.
static func room_picture(stage_id: String) -> String:
	if not abroad():
		return ""
	var stage: Variant = DataDB._stages_by_id.get(stage_id)
	return in_season(CityLooks.room_picture(RunTrips.region_here(GameState), stage as Dictionary)) if stage is Dictionary else ""


## Where callers are met in this city.
static func office_picture() -> String:
	return in_season(CityLooks.office_picture(RunTrips.region_here(GameState))) if abroad() else "OFFICE"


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


# --- The city's big names -------------------------------------------------------------------------------------------------------------
# ---------------------------------------------------------------------------------------------------------------

## Dresses a label as one of the city's big names. A neon city lights it: soft outlines of the glow colour behind its letters. The others set
## it in paint, stone or tile: a hard shadow, as far as the rows title_shadow_x and _y say. `role` is the font (display or sign);
## `on_card` is for a name inside a frame, which takes the frame's own ink there.
static func glow(label: Label, role: String = "display", ink_token: String = "title", glow_token: String = "title_glow", on_card: bool = false) -> void:
	label.add_theme_font_override("font", font(role))
	label.add_theme_color_override("font_color", colour(ink_token))
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	if UiStyle.number("shape", "glow_px", GLOW) > 0.0:
		NeonGlow.attach(label, colour(glow_token))
		return
	if on_card:
		label.add_theme_color_override("font_color", colour("brief_ink"))
		return
	if role == "sign" and text("shape", "map_sign") != "beside":
		return   # a small line in its own writing under a name needs none
	var share := float(label.get_theme_font_size("font_size")) / maxf(px("map_title_px", 58.0), 1.0)   # a smaller name has a shorter shadow
	label.add_theme_color_override("font_shadow_color", colour("title_shadow"))
	label.add_theme_constant_override("shadow_offset_x", int(ceilf(px("title_shadow_x", 0.0) * share)))
	label.add_theme_constant_override("shadow_offset_y", int(ceilf(px("title_shadow_y", 0.0) * share)))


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

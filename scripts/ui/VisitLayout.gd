class_name VisitLayout
extends RefCounted

## Where the room window's own bottom edge is remembered (Office Hours shrinks it for a tall question, then grows it back).
const FULL_BOTTOM_META := "visit_layout_full_bottom"

## The layout shared by Office Hours, the member visit and the lobbyist trade
## (Cameron's sketches, 2026-11-07; shared with the visit and the trade
## 2026-11-13): the person's picture is big and centered, filling the office
## window, with the name box over its top left corner; the question and the
## choices sit below the window in the plain panel, and the spoken line pops
## up over them. The scene is the same for all three, so one function lays it
## out.

## The name box and the picture beside it.
## The box grows with the text-size setting (2026-11-20): at Large text a long name such as "Hyun-jae Hyeong" broke at its
## hyphen into three lines in the narrower box, which the text sweep found when that member happened to be drawn.
const NAME_BOX_WIDTH := 300.0
const PICTURE_WIDTH := 760.0


## Lays `screen` out. `name_label` is the person's name (its parent box is
## floated over the picture), `portrait` the picture, `background` the room
## window and `banner` the spoken-line layer (may be null).
##
## `fit_to_content` (the lobbyist trade, 2026-11-13) makes the picture take
## exactly the height the rest of the screen leaves it, and moves the room
## picture's lower edge up to meet it, so a screen with more lines (a leverage
## bar, a Walk away button) still shows everything. The picture may then be
## shorter than in Office Hours; the name box simply sits over its corner.
static func fit(screen: Control, name_label: Label, portrait: Control,
		background: Control, continue_button: Control, banner: CueBanner,
		fit_to_content: bool = false, shrink_only: bool = false) -> void:
	if not screen.is_inside_tree():
		return
	if CityLook.active():
		CityLook.dress_room(screen, background)
	var header := screen.get_node("Safe/Column/Header") as Control
	var column := screen.get_node("Safe/Column") as VBoxContainer
	var gap := float(column.get_theme_constant("separation"))
	var top := screen.get_global_rect().position.y
	var screen_height := screen.get_viewport_rect().size.y
	var row_top := header.get_global_rect().end.y - top + gap
	if CityLook.active():
		row_top += CityLook.PLATE_ROOM * 2.0   # both plates reach past their words
	# The window's bottom edge comes from its own anchor, not a measured
	# rectangle, so it is right even before the first layout pass has run.
	# The window's own anchor is remembered the first time, so a window shrunk for a tall question grows back when the room does.
	if not background.has_meta(FULL_BOTTOM_META):
		background.set_meta(FULL_BOTTOM_META, background.anchor_bottom)
	var window_bottom := float(background.get_meta(FULL_BOTTOM_META)) * screen_height if shrink_only else background.anchor_bottom * screen_height
	var picture_bottom := window_bottom - gap
	# shrink_only (Office Hours, 2026-11-22): the window keeps its usual height, but gives up room when the question and choices
	# below it would otherwise push Continue off a short screen (the text sweep's 1080 x 1920 shape).
	if shrink_only:
		var needed := row_top + _room_for_picture(screen, column, portrait, row_top, gap, screen_height)
		if needed < picture_bottom:
			picture_bottom = needed
		window_bottom = picture_bottom + gap
		_move_window_edge(screen, background, window_bottom / screen_height)
	if fit_to_content:
		picture_bottom = row_top + _room_for_picture(screen, column, portrait, row_top, gap, screen_height)
		window_bottom = picture_bottom + gap
		_move_window_edge(screen, background, window_bottom / screen_height)

	# The name box leaves the row and floats over the picture's top left corner.
	var details := name_label.get_parent() as Control
	if details.get_parent() != screen:
		details.reparent(screen, false)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if CityLook.active():
		CityLook.back_plate(header)
		CityLook.back_plate(details)
	# The plate sits under the spoken-line layer, not over it (tester report, 2026-12-19: "name plate appears through the screen layer").
	if banner != null and banner.get_parent() == screen and details.get_index() > banner.get_index():
		screen.move_child(details, banner.get_index())
	var box_width := NAME_BOX_WIDTH * maxf(1.0, TextScale.factor(Layout.text_size_setting, DataDB.balance))
	details.custom_minimum_size.x = box_width
	details.size = Vector2(box_width, 0.0)
	_fit_name_font(name_label, box_width)
	details.position = Vector2(column.get_global_rect().position.x - screen.get_global_rect().position.x, row_top)

	portrait.custom_minimum_size = Vector2(PICTURE_WIDTH, maxf(picture_bottom - row_top, 300.0))
	portrait.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
	_clear_the_plate(screen, portrait as PlaceholderArt, details, row_top)

	# The question starts right under the window; no spacer is needed.
	var band_gap := column.get_node_or_null("BandGap") as Control
	if band_gap != null:
		band_gap.custom_minimum_size.y = 0.0

	# The spoken line pops up over the choices: centered between the bottom of
	# the window and the top of Continue.
	var safe := screen.get_node("Safe") as MarginContainer
	var choices_bottom := screen_height - float(safe.get_theme_constant("margin_bottom")) \
		- continue_button.custom_minimum_size.y
	if banner != null and choices_bottom > window_bottom:
		banner.set_centre((window_bottom + choices_bottom) / 2.0 / screen_height)


## Moves the person out from under the name plate (FigureRoom). The neutral picture decides, so nobody jumps when their face changes.
static func _clear_the_plate(screen: Control, portrait: PlaceholderArt, details: Control, row_top: float) -> void:
	if portrait == null or portrait.art_id.is_empty():
		return
	var texture := ArtLoader.character(portrait.art_id, ArtLoader.NEUTRAL, portrait.stage_id)
	if texture == null:
		return
	var width := screen.get_viewport_rect().size.x
	var frame := portrait.custom_minimum_size
	var box := Rect2(Vector2((width - frame.x) / 2.0, row_top), frame)
	var plate := Rect2(details.position, Vector2(details.custom_minimum_size.x, details.get_combined_minimum_size().y))
	if CityLook.active():
		plate = plate.grow(CityLook.PLATE_ROOM)
	portrait.nudge = FigureRoom.nudge(box, plate, width - FigureRoom.EDGE, texture.get_size(), FigureRoom.outline_of(texture))


## A group's names one under the other, so a first name and a surname stay together ("Nozomi Wada," then "Sota Yoshida,").
static func plate_name(full: String) -> String:
	return full.replace(", ", ",\n")


## The smallest the name may shrink to, as a share of its usual size.
const NAME_SHRINK_FLOOR := 0.6


## A name too wide for its plate shrinks until its longest word fits (tester report, 2026-12-19: "Wakabayashi" ran past the plate;
## the label wraps at spaces, so a single long word cannot wrap). It never goes below NAME_SHRINK_FLOOR of the usual size.
static func _fit_name_font(label: Label, box_width: float) -> void:
	label.remove_theme_font_size_override("font_size")
	var font := label.get_theme_font("font")
	var usual := label.get_theme_font_size("font_size")
	var plate := label.get_theme_stylebox("normal")
	var room := box_width - (plate.get_margin(SIDE_LEFT) + plate.get_margin(SIDE_RIGHT) if plate != null else 0.0)
	var widest := 0.0
	# A group's names stand on a line each (plate_name), so there the whole line has to fit, not only its longest word.
	for word: String in label.text.split("\n" if label.text.contains("\n") else " ", false):
		widest = maxf(widest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1.0, usual).x)
	if widest <= room or widest <= 0.0 or usual <= 0:
		return
	label.add_theme_font_size_override("font_size", maxi(int(floor(usual * maxf(room / widest, NAME_SHRINK_FLOOR))), 1))


## The height the picture can have: everything under the header and the
## picture row (their own minimum heights and the gaps) comes off what is left
## of the screen, never below a small floor and never above the usual height.
static func _room_for_picture(screen: Control, column: Control, portrait: Control,
		row_top: float, gap: float, screen_height: float) -> float:
	var row := portrait.get_parent() as Control
	var below := 0.0
	var seen_row := false
	for child: Node in column.get_children():
		if child == row:
			seen_row = true
			continue
		if seen_row and child is Control and (child as Control).visible:
			below += (child as Control).get_combined_minimum_size().y + gap
	var safe := screen.get_node("Safe") as MarginContainer
	var bottom := screen_height - float(safe.get_theme_constant("margin_bottom"))
	return clampf(bottom - row_top - below, 260.0, screen_height)


## Moves the room picture's lower edge, its dimming layer and the plain panel's
## upper edge to the same place (a share of the screen's height).
static func _move_window_edge(screen: Control, background: Control, share: float) -> void:
	background.anchor_bottom = share
	var scrim := screen.get_node_or_null("BackgroundScrim") as Control
	if scrim != null:
		scrim.anchor_bottom = share
	var panel := screen.get_node_or_null("BackgroundPanel") as Control
	if panel != null:
		panel.anchor_top = share

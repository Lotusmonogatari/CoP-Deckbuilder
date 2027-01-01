class_name BaseImage
extends RefCounted
## The picture underneath a screen's room picture (Cameron, 2026-10-31). Each
## screen looks for its own `BASE_<SCREEN>.png` in the backgrounds folder,
## then the shared `BASE.png`; with neither drawn, the screen keeps its flat
## colour panel exactly as before (no labelled placeholder, on purpose).
## When a base picture is found, the screen's bottom panel turns translucent
## so the picture shows through while text over it stays readable.
##
## EACH LOOK HAS ITS OWN GROUND (2027-01-01, Cameron: the old default still showed under the looks). BASE.png and BASE_SCROLLING.png are
## cream paper, drawn before there were looks: they belong to Woodblock. Yezo Office and Broadcast stand on their own ground colour, the one
## their framed pages use, unless a picture is drawn for them (BASE_LIVING_OFFICE.png, BASE_BROADCAST.png); a city has its own ground picture.

## The dark tint that used to lie over every base picture is gone (Cameron,
## 2026-11-16): the picture shows exactly as drawn. Light text stays readable
## because every line of text over it gets its own dark, translucent plate
## (plate_theme()), so the picture shows between the lines and around them.
const PLATE_COLOUR := Color(0.07, 0.08, 0.11, 0.84)

static var _plate_theme: Theme
static var _faint_plate_theme: Theme
static var _ground_theme: Theme


## Drops the cached plate themes so the next screen builds them in the new UI style's colours.
static func reset_cache() -> void:
	_plate_theme = null
	_faint_plate_theme = null
	_ground_theme = null


## The plate colour of the UI style in use (Living Office and Broadcast: dark; Woodblock: paper).
static func _plate_colour() -> Color:
	var base := UiStyle.plate_colour()
	return Color(base.r, base.g, base.b, PLATE_COLOUR.a)
## The lighter plate for text that lies over a character picture (PortraitBehind): enough to
## read by, faint enough that the picture shows through.
const FAINT_PLATE_ALPHA := 0.5


## A theme that puts a dark translucent plate behind every Label. Set it on a
## screen or panel that sits over a base picture. Buttons already have their
## own dark boxes, and anything with its own panel keeps it.
static func plate_theme() -> Theme:
	if _plate_theme == null:
		_plate_theme = Theme.new()
		var plate := StyleBoxFlat.new()
		plate.bg_color = _plate_colour()
		plate.set_corner_radius_all(8)
		plate.content_margin_left = 12.0
		plate.content_margin_right = 12.0
		plate.content_margin_top = 4.0
		plate.content_margin_bottom = 4.0
		_plate_theme.set_stylebox("normal", "Label", plate)
		if UiStyle.current() == UiStyles.WOODBLOCK:
			TextHalo.dress(_plate_theme, "Label", UiStyle.plate_colour())   # paper on paper was a white block (2026-12-28, Cameron)
		_plate_theme.set_color("font_color", "Label", UiStyle.plate_ink())
	return _plate_theme


## plate_theme() with a fainter plate (FAINT_PLATE_ALPHA), for a column of text laid over a
## character picture.
static func faint_plate_theme() -> Theme:
	if _faint_plate_theme == null:
		_faint_plate_theme = Theme.new()
		var plate := StyleBoxFlat.new()
		var base := UiStyle.plate_colour()
		plate.bg_color = Color(base.r, base.g, base.b, FAINT_PLATE_ALPHA)
		plate.set_corner_radius_all(8)
		plate.content_margin_left = 12.0
		plate.content_margin_right = 12.0
		plate.content_margin_top = 4.0
		plate.content_margin_bottom = 4.0
		_faint_plate_theme.set_stylebox("normal", "Label", plate)
		if UiStyle.current() == UiStyles.WOODBLOCK:
			TextHalo.dress(_faint_plate_theme, "Label", UiStyle.plate_colour())
		_faint_plate_theme.set_color("font_color", "Label", UiStyle.plate_ink())
	return _faint_plate_theme


## The look's own ground, as its framed pages have it.
static func ground_colour() -> Color:
	return UiStyle.colour("brief_ground", Color(0.07, 0.08, 0.11))


## A theme for words that stand straight on that ground: its ink, and no plate behind each line.
static func ground_theme() -> Theme:
	if _ground_theme == null:
		_ground_theme = OfficeFrameStyles.frame_theme()
		for type_name: String in ["Label", "HeaderLabel", "SmallLabel"]:
			_ground_theme.set_color("font_color", type_name, UiStyle.colour("brief_on_ground_muted" if type_name == "SmallLabel" else "brief_on_ground", Color.WHITE))
	return _ground_theme


## The file a screen's base picture resolves to, or "" for none.
static func path_for(screen_id: String) -> String:
	# Abroad the city's own ground lies under every screen (2026-12-25).
	if CityLook.active():
		return ArtLoader.background_path(CityLook.art("ground"))
	var folder := ArtLoader.folder("background")
	var names: Array[String] = ["BASE_%s.png" % UiStyle.look_id().to_upper()]
	if UiStyle.current() == UiStyles.WOODBLOCK:
		names = ["BASE_%s.png" % screen_id, "BASE.png"]
	for name: String in names:
		if ArtLoader.exists(folder + name):
			return folder + name
	return ""


## Puts the base picture at the very back of `screen` (behind its room
## picture) and lightens the screen's BackgroundPanel. A look with no base picture
## gets its flat ground there instead. Returns the picture node, or null.
static func install(screen: Control, screen_id: String) -> TextureRect:
	var panel := screen.get_node_or_null("BackgroundPanel") as ColorRect
	var path := path_for(screen_id)
	if path.is_empty():
		var ground := ColorRect.new()
		ground.name = "BaseGround"
		ground.color = ground_colour()
		ground.set_anchors_preset(Control.PRESET_FULL_RECT)
		ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
		screen.add_child(ground)
		screen.move_child(ground, 0)
		if panel != null:
			panel.color = ground_colour()
		return null
	var picture := TextureRect.new()
	picture.name = "BaseImage"
	picture.texture = load(path)
	picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(picture)
	screen.move_child(picture, 0)
	# No tint: the flat panel gives way completely and the picture shows as
	# drawn. (These screens keep their own panels and boxes behind their text;
	# plates are only for the scrolling panels below.)
	if panel != null:
		panel.color.a = 0.0
	return picture


## The picture behind a full-screen panel that scrolls (events, information
## screens, the shops, the battle's Details and card zoom; Cameron,
## 2026-11-13): `BASE_SCROLLING.png`, else `BASE.png`. A look with no such picture
## gets its words straight on the panel, which the caller fills with ground_colour().
## The picture is the lowest child and ignores touches, so scrolling and
## taps behave exactly as before. Safe to call again: a panel dressed in one look is
## put right for the look in use. Returns a picture node it added, or null.
static func install_behind_panel(panel: Control) -> TextureRect:
	var path := path_for("SCROLLING")
	var here := panel.get_node_or_null("BaseImage") as TextureRect
	if path.is_empty():
		if here != null:
			here.hide()
		panel.theme = ground_theme()
		return null
	if here != null:
		here.texture = load(path)
		here.show()
		panel.theme = plate_theme()
		return null
	var picture := TextureRect.new()
	picture.name = "BaseImage"
	picture.texture = load(path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(picture)
	panel.move_child(picture, 0)
	# No tint over the picture; the panel's labels get plates instead.
	panel.theme = plate_theme()
	return picture

@tool
class_name PlaceholderArt
extends Control
## Shows a piece of artwork, or an obvious stand-in labelled with its asset ID
## when the artwork hasn't been drawn yet.
##
## Use this anywhere art goes, rather than a bare TextureRect. Then a missing
## PNG shows up as a labelled coloured box instead of an empty hole, and the
## label tells you exactly which file to draw.
##
## Set `kind` and `art_id` in the inspector, or from code:
##
##     var portrait := PlaceholderArt.new()
##     portrait.kind = PlaceholderArt.Kind.CHARACTER
##     portrait.art_id = "OP03"
##     portrait.expression = "neutral"
##
## A drawn BACKGROUND can be moved (Cameron, 2026-10-30): it fills its box
## (cover: nothing bare, the overflow cropped), and the player can drag it to
## see the cropped part (Image Scroll) and it drifts as the phone tilts
## (Image Pan); both switches live in Administration (Layout keeps them).
## That covers every room, the Office, visitors, votes, transitions and event
## pictures alike. A drag counts only when the press lands on nothing in front
## of the picture that takes the mouse (a button, a list, an open panel), so
## buttons, lists and the hand behave exactly as before. Characters, cards
## and icons never move. The arithmetic is PanMath (tested).

enum Kind { CHARACTER, CARD, BACKGROUND, ICON }

@export var kind: Kind = Kind.ICON:
	set(value):
		kind = value
		_refresh()

## The asset ID: "OP03", "C11", "ST02", "BO04".
@export var art_id: String = "":
	set(value):
		art_id = value
		# A stage listing several pictures draws a fresh one when its picture is set.
		ArtLoader.forget_pick(value)
		_refresh()

## Show a character cropped to its visible figure (see _trimmed). Set before the node enters the tree.
@export var trim_margins: bool = false

## Only used for characters: neutral, attacking, guarding, gaining, damaged
## (data/art.json), plus the optional defeated and victory. A face that is
## not drawn falls back, in the end to neutral.
## Draw the character's head shot ({ID}_head_{expression}.png) when one exists, else the full-body picture. Used by the floor vote's small
## square portraits (2026-12-01, Cameron).
@export var head: bool = false:
	set(value):
		head = value
		if is_node_ready():
			_refresh()


## With `head`, the colour of the round frame the game draws around a head shot (a party's colour): a soft backdrop, the picture fading out
## into it and a ring (assets/shaders/head_disc.gdshader). Transparent draws no frame. A full-body fallback is never framed.
var head_ring: Color = Color(0, 0, 0, 0):
	set(value):
		head_ring = value
		if is_node_ready():
			_refresh()


@export var expression: String = "neutral":
	set(value):
		expression = value
		_refresh()

## Only used for characters, and entirely optional: a stage ID tried before
## the plain expression, so a character can have a one-off outfit for one
## room (assets/.../OP03_ST04_attacking.png) without needing one everywhere
## else. Blank — the default — skips straight to the plain art.
@export var stage_id: String = "":
	set(value):
		stage_id = value
		_refresh()

## Whether to write the asset ID across a placeholder. Off for backgrounds,
## where the label would sit behind the whole battle screen.
@export var show_label: bool = true:
	set(value):
		show_label = value
		_refresh()

## Lists leave alone a press on a picture in this group (DragScroll), so a
## picture inside a scrolling panel can be dragged without scrolling it.
const DRAG_GROUP := "drag_claimers"
## How far a press must travel before it counts as dragging the picture, the
## same as a list's (DragScroll.DRAG_START), so a tap is still a tap.
const DRAG_START := 24.0
## Gravity in the units the sensors report (m/s²), so a reading becomes g.
const STANDARD_GRAVITY := 9.81
## A reading weaker than this is no sensor at all (a desktop reports zero).
const NO_SENSOR := 0.5

## True for a picture that sits inside a card or a list (the place map's banner): all four sides fade, whatever the picture's place on
## the screen is when it is laid out. Off for a picture that fills a screen, whose sides at the screen's edge stay sharp.
var fade_all_sides := false

## A character moved inside its frame: x pixels right, and y pixels given up at the top, so the figure is a little smaller with its
## feet where they were (FigureRoom, which keeps a person out from under their name plate).
var nudge := Vector2.ZERO:
	set(value):
		nudge = value
		_apply_nudge()

## True where the panels cut a figure off at the waist (a close-up): someone who crouches is moved up, so their face stays in view.
var keep_head := false:
	set(value):
		keep_head = value
		_apply_nudge()

var _texture_rect: TextureRect
var _label: Label
var _is_placeholder := false

## True while this is a drawn background that can be dragged and tilted.
var _pans := false
var _drag := Vector2.ZERO
var _tilt := Vector2.ZERO
var _baseline := Vector2.ZERO
var _has_baseline := false
var _tracking := false
var _dragging := false
var _press_at := Vector2.ZERO


func _ready() -> void:
	_build()
	_refresh()
	resized.connect(_place)
	resized.connect(_apply_nudge)
	resized.connect(_update_soft_edges)


func _build() -> void:
	if _texture_rect != null:
		return

	# Pushed to the very back (index 0, then 1) rather than left wherever
	# add_child() happens to put them. A plain PlaceholderArt has no other
	# children so this never used to matter — but a caller that adds a
	# child of its own IN THE SCENE FILE (the battle screen's own "you" chip
	# inset in the opponent portrait) has that child ready and in place
	# before this node's own _ready() runs, and add_child() always appends
	# at the end: without this, the texture just drawn would land on TOP of
	# that child and hide it completely.
	_texture_rect = TextureRect.new()
	_texture_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# The real mode is set per-kind in _refresh() (kind can change at runtime —
	# OpponentPresenter and PlayerPortraitPresenter swap it between CHARACTER
	# outfits). STRETCH_SCALE here is only ever seen for the one frame before
	# _refresh() runs first.
	_texture_rect.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(_texture_rect)
	move_child(_texture_rect, 0)

	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# A placeholder's filename sits straight on its colour: no paper plaque from a style's theme.
	_label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	# White on the mid-tone placeholder colour, with a dark outline so it
	# stays readable whichever hue the ID hashes to.
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	_label.add_theme_constant_override("outline_size", 4)
	add_child(_label)
	move_child(_label, 1)


func _refresh() -> void:
	if _texture_rect == null:
		return

	if art_id.is_empty():
		_texture_rect.texture = null
		_label.text = ""
		_set_panning(false)
		return

	_is_placeholder = not ArtLoader.exists(_found_path())
	if head and kind == Kind.CHARACTER and not ArtLoader.head_path(art_id, expression).is_empty():
		_is_placeholder = false

	match kind:
		Kind.CHARACTER:
			var head_file := ArtLoader.head_path(art_id, expression) if head else ""
			_texture_rect.texture = load(head_file) as Texture2D if not head_file.is_empty() else ArtLoader.character(art_id, expression, stage_id)
		Kind.CARD: _texture_rect.texture = ArtLoader.card(art_id)
		Kind.BACKGROUND: _texture_rect.texture = ArtLoader.background(art_id)
		Kind.ICON: _texture_rect.texture = ArtLoader.icon(art_id)

	# A line-up of characters (the New Game screen) is shown trimmed of empty margins, so figures drawn
	# with different amounts of blank canvas still stand the same height.
	if trim_margins and kind == Kind.CHARACTER and _texture_rect.texture != null and not _is_placeholder:
		_texture_rect.texture = _trimmed(_texture_rect.texture)

	# A character is a full-body cutout: shown whole, never cropped, so its
	# feet and head both stay on screen whatever the box's own proportions
	# are. A background instead FILLS its box with no letterboxing, cropping
	# whatever overflows — it is the room, not a figure standing in it. Cards
	# and icons keep the old fill-the-box behaviour; their own template
	# already draws to the box's exact edges.
	match kind:
		Kind.CHARACTER: _texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		Kind.BACKGROUND: _texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_: _texture_rect.stretch_mode = TextureRect.STRETCH_SCALE

	_texture_rect.material = _head_material() if kind == Kind.CHARACTER and head and head_ring.a > 0.0 \
		and not ArtLoader.head_path(art_id, expression).is_empty() else null
	_label.visible = _is_placeholder and show_label
	_label.text = _label_text() if _is_placeholder else ""
	_set_panning(kind == Kind.BACKGROUND and not _is_placeholder
		and _texture_rect.texture != null and not Engine.is_editor_hint())
	_update_soft_edges()


## The round frame for a head shot, in `head_ring`'s colour.
func _head_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://assets/shaders/head_disc.gdshader") as Shader
	material.set_shader_parameter("ring_colour", head_ring)
	return material


## The picture cropped to its visible figure (fully transparent margins removed). A picture with no
## margin, or one that cannot be read, comes back unchanged.
func _trimmed(texture: Texture2D) -> Texture2D:
	var image := texture.get_image()
	if image == null:
		return texture
	if image.is_compressed():
		image.decompress()
	var used := image.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0 or used.size == image.get_size():
		return texture
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(used)
	return atlas


## Soft edges (Cameron, 2026-10-31): a drawn background fades out over a few
## pixels (Balance "Image edge fade") where its box ends against something
## else. A side that meets the edge of the screen does not fade, since there
## is nothing beyond it to blend into. Characters, cards and icons are left
## alone: their own art already has edges.
const SOFT_EDGE_SHADER := preload("res://assets/shaders/soft_edge.gdshader")
const SCREEN_EDGE_TOLERANCE := 2.0


func _update_soft_edges() -> void:
	if _texture_rect == null:
		return
	if kind == Kind.CHARACTER:
		return   # a character is never soft-edged; a head shot's round frame (head_ring) is set in _refresh
	var width := Levers.num("image_edge_fade")
	if kind != Kind.BACKGROUND or _is_placeholder or _texture_rect.texture == null or width <= 0.0 \
			or not is_inside_tree():
		_texture_rect.material = null
		return
	var material := _texture_rect.material as ShaderMaterial
	if material == null:
		material = ShaderMaterial.new()
		material.shader = SOFT_EDGE_SHADER
		_texture_rect.material = material
	width = minf(width, minf(size.x, size.y) * 0.5)
	var box := get_global_rect()
	var screen := get_viewport_rect()
	var fade := Vector4(width, width, width, width)
	if not fade_all_sides:
		fade = Vector4(
			0.0 if box.position.x <= screen.position.x + SCREEN_EDGE_TOLERANCE else width,
			0.0 if box.position.y <= screen.position.y + SCREEN_EDGE_TOLERANCE else width,
			0.0 if box.end.x >= screen.end.x - SCREEN_EDGE_TOLERANCE else width,
			0.0 if box.end.y >= screen.end.y - SCREEN_EDGE_TOLERANCE else width)
	# The box in the picture's own pixels: the picture hangs past the box
	# while it is dragged or tilted, so the box starts at minus its position.
	material.set_shader_parameter("box_rect", Vector4(-_texture_rect.position.x, -_texture_rect.position.y, size.x, size.y))
	material.set_shader_parameter("fade", fade)


## Switches between a fixed picture and one that can be dragged and tilted.
## A new picture always starts centred.
func _set_panning(on: bool) -> void:
	_drag = Vector2.ZERO
	_tilt = Vector2.ZERO
	_has_baseline = false
	_tracking = false
	_dragging = false
	_pans = on
	# The picture hangs past the box on the side it can move towards; only
	# the box itself is ever drawn.
	clip_contents = on
	set_process(on)
	set_process_input(on)
	if on:
		_texture_rect.stretch_mode = TextureRect.STRETCH_SCALE
		_texture_rect.set_anchors_preset(Control.PRESET_TOP_LEFT)
		if not is_in_group(DRAG_GROUP):
			add_to_group(DRAG_GROUP)
		_place()
	else:
		if is_in_group(DRAG_GROUP):
			remove_from_group(DRAG_GROUP)
		_texture_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_apply_nudge()


func _apply_nudge() -> void:
	if _texture_rect == null or kind != Kind.CHARACTER:
		return
	var rise := FigureRoom.rise(size, _texture_rect.texture) if keep_head and not _is_placeholder else 0.0
	_texture_rect.offset_left = nudge.x
	_texture_rect.offset_right = nudge.x
	_texture_rect.offset_top = nudge.y - rise
	_texture_rect.offset_bottom = -rise


## How far the shown window has moved from the centre of the picture, drag
## and tilt together (PanMath's offset: +x shows more of the right).
func offset() -> Vector2:
	return PanMath.clamp_offset(_drag + _tilt, _room())


func _room() -> Vector2:
	if not _pans or _texture_rect.texture == null:
		return Vector2.ZERO
	return PanMath.spare(size, _texture_rect.texture.get_size())


func _place() -> void:
	if not _pans or _texture_rect == null or _texture_rect.texture == null:
		return
	var picture := _texture_rect.texture.get_size()
	var scaled := picture * PanMath.cover_scale(size, picture)
	_drag = PanMath.clamp_offset(_drag, _room())
	_texture_rect.size = scaled
	_texture_rect.position = PanMath.picture_position(size, scaled, offset())
	_update_soft_edges()


func _input(event: InputEvent) -> void:
	if not _pans or not Layout.image_scroll_enabled or not is_visible_in_tree():
		_tracking = false
		_dragging = false
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		# The press itself is never taken: a tap still reaches whatever it
		# landed on.
		_tracking = button.pressed and get_global_rect().has_point(button.position) \
			and not _covered_at(button.position)
		_dragging = false
		_press_at = button.position
		return
	if event is InputEventMouseMotion and _tracking:
		var motion := event as InputEventMouseMotion
		if not _dragging:
			if motion.position.distance_to(_press_at) < DRAG_START:
				return
			_dragging = true
		# Which way the picture slides under the finger is a Balance lever
		# (Image scroll: Drag direction; -1 since Cameron's 2026-10-31 playtest).
		_drag += motion.relative * signf(Levers.num("image_scroll_drag_direction"))
		_place()
		get_viewport().set_input_as_handled()


## True when something in front of this picture takes the mouse at `point`:
## a button, a list, a card, an open panel. Only a press on bare picture (or
## on a label or layout box, which let the mouse through) drags it.
func _covered_at(point: Vector2) -> bool:
	for node in get_tree().root.find_children("*", "Control", true, false):
		var control := node as Control
		if control == self or control.mouse_filter != Control.MOUSE_FILTER_STOP \
				or not control.is_visible_in_tree() or control.is_ancestor_of(self) \
				or not control.get_global_rect().has_point(point):
			continue
		if is_ancestor_of(control) or control.is_greater_than(self):
			return true
	return false


func _process(delta: float) -> void:
	var target := Vector2.ZERO
	if Layout.image_pan_enabled:
		var reading := Input.get_gravity()
		if reading.length() < NO_SENSOR:
			reading = Input.get_accelerometer()
		if reading.length() >= NO_SENSOR:
			if not _has_baseline:
				_baseline = Vector2(reading.x, reading.y)
				_has_baseline = true
			var tilt := (Vector2(reading.x, reading.y) - _baseline) / STANDARD_GRAVITY
			target = PanMath.tilt_offset(Vector2(tilt.x, -tilt.y),
				Levers.num("image_pan_tilt_strength"), _room())
	if _tilt.is_equal_approx(target):
		return
	_tilt = PanMath.follow(_tilt, target, Levers.num("image_pan_follow_speed"), delta)
	_place()


## The drawing actually shown, after fallbacks, or "" for none.
func _found_path() -> String:
	match kind:
		Kind.CHARACTER:
			var head_file := ArtLoader.head_path(art_id, expression) if head else ""
			return head_file if not head_file.is_empty() else ArtLoader.character_path(art_id, expression, stage_id)
		Kind.CARD: return ArtLoader.card_path(art_id)
		Kind.BACKGROUND: return ArtLoader.background_path(art_id)
		_: return ArtLoader.folder("icon") + art_id + ".png"


## Shown on the placeholder so whoever is drawing the art knows exactly what
## to name the file.
func _label_text() -> String:
	if kind == Kind.CHARACTER:
		var file := ArtLoader.expected_character_path(art_id, expression).get_file()
		if Engine.is_editor_hint():
			return file
		var person := StandInFigure.name_of(art_id)
		if person.is_empty():
			return file
		return person + "\n" + file if OS.is_debug_build() else person   # players see the name alone (2026-12-28, Cameron)
	return art_id


## True when this is showing a stand-in rather than real artwork.
## The picture being drawn now, or null for a placeholder square (the move
## flash traces its outline).
func shown_texture() -> Texture2D:
	return _texture_rect.texture if _texture_rect != null else null


func is_placeholder() -> bool:
	return _is_placeholder

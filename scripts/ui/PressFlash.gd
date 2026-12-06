class_name PressFlash
extends RefCounted
## A gold confirmation on every button the player presses (2026-12-06, Cameron).
##
## WHY: on screens that hardly change when a choice is made (the Market, a visitor's answers) the only
## feedback was the buzz of the phone, which not everyone feels or has on. A pressed button now lights up
## in the game's gold and fades away over one second, so the player always sees that the press registered.
##
## HOW: Layout (an autoload that sees every node the moment it enters the tree) calls attach() on each
## button. Pressing it lays a gold plate over the button (a child that ignores the mouse) and fades the
## plate out. A plate is used instead of tinting the button itself because tinting multiplies: gold times a
## dark button is still dark, so the dark Woodblock and Broadcast buttons would barely change. The plate
## costs nothing when nobody is pressing, is removed when it has faded, and goes with its button if the
## press changes the screen. The length and strength are Balance rows (Press Flash: Seconds and Strength).
##
## Hand cards (CardView) keep their own raise-and-zoom feedback and never flash. Any other control can opt
## out with set_meta("no_press_flash", true).

const PLATE_NAME := "PressFlash"
const TWEEN_META := "press_flash_tween"
## The same gold as the cue banner's edges and the gold rules.
const GOLD := CueBanner.EDGE_COLOUR
## How thick the plate's gold edge is.
const EDGE_PX := 4


## Makes a button flash when it is pressed. Safe to call twice for one button.
static func attach(button: BaseButton) -> void:
	if button is CardView or button.has_meta("press_flash_attached"):
		return
	button.set_meta("press_flash_attached", true)
	button.pressed.connect(flash.bind(button))


## Lights the button gold now and fades it over the Balance row's seconds. A second press restarts the fade.
static func flash(button: BaseButton) -> void:
	var seconds := Levers.num("press_flash_seconds")
	if seconds <= 0.0 or not is_instance_valid(button) or not button.is_inside_tree() or button.has_meta("no_press_flash"):
		return
	var plate := button.get_node_or_null(PLATE_NAME) as Panel
	if plate == null:
		plate = _make_plate(button)
		button.add_child(plate)
	if plate.has_meta(TWEEN_META):
		var old: Variant = plate.get_meta(TWEEN_META)
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	plate.modulate.a = 1.0
	var tween := plate.create_tween()
	plate.set_meta(TWEEN_META, tween)
	tween.tween_property(plate, "modulate:a", 0.0, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(plate.queue_free)


## The plate: a translucent gold fill with a solid gold edge, rounded like the button, over its whole face.
static func _make_plate(button: BaseButton) -> Panel:
	var plate := Panel.new()
	plate.name = PLATE_NAME
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(GOLD.r, GOLD.g, GOLD.b, clampf(Levers.num("press_flash_strength"), 0.0, 1.0))
	box.border_color = GOLD
	box.set_border_width_all(EDGE_PX)
	var own := button.get_theme_stylebox("normal")
	if own is StyleBoxFlat:
		box.corner_radius_top_left = (own as StyleBoxFlat).corner_radius_top_left
		box.corner_radius_top_right = (own as StyleBoxFlat).corner_radius_top_right
		box.corner_radius_bottom_left = (own as StyleBoxFlat).corner_radius_bottom_left
		box.corner_radius_bottom_right = (own as StyleBoxFlat).corner_radius_bottom_right
	plate.add_theme_stylebox_override("panel", box)
	return plate

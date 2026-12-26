class_name NeonGlow
extends Label
## The light around a neon word (2026-12-25): a copy of the label's words behind it, drawn only as a soft outline. Three of them, each wider
## and fainter, read as a glow. A copy follows its label (words, size, wrapping), so a title that is fitted or changed later stays lit.

## How far each layer reaches beyond the letters (a share of the letter's size) and how strong it is.
const LAYERS := [[0.10, 0.50], [0.24, 0.20], [0.44, 0.10]]

var _reach := 0.0


static func attach(label: Label, light: Color) -> void:
	for old: Node in label.get_children():
		if old is NeonGlow:
			label.remove_child(old)
			old.queue_free()
	for layer: Array in LAYERS:
		var glow := NeonGlow.new()
		glow._reach = float(layer[0])
		glow.show_behind_parent = true
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.set_anchors_preset(Control.PRESET_FULL_RECT)
		glow.add_theme_color_override("font_color", Color(0, 0, 0, 0))
		glow.add_theme_color_override("font_outline_color", Color(light.r, light.g, light.b, float(layer[1])))
		glow.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		label.add_child(glow)
		label.draw.connect(glow._follow)
		glow._follow()


func _follow() -> void:
	var source := get_parent() as Label
	if source == null:
		return
	var points := source.get_theme_font_size("font_size")
	var spacing := source.get_theme_constant("line_spacing")
	if text == source.text and get_theme_font_size("font_size") == points and get_theme_font("font") == source.get_theme_font("font") \
			and autowrap_mode == source.autowrap_mode and get_theme_constant("line_spacing") == spacing:
		return
	add_theme_constant_override("line_spacing", spacing)
	add_theme_font_override("font", source.get_theme_font("font"))
	add_theme_font_size_override("font_size", points)
	add_theme_constant_override("outline_size", int(points * _reach))
	horizontal_alignment = source.horizontal_alignment
	vertical_alignment = source.vertical_alignment
	autowrap_mode = source.autowrap_mode
	text = source.text

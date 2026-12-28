class_name TextHalo
extends RefCounted
## Woodblock's words without a block behind them (2026-12-28, Cameron). A label used to carry a paper plate. Now it is plain ink on paper, and
## where it lies straight on a room picture its letters are paper-colored with a thin dark edge, so they still read.

const EDGE := 10
## How opaque something must be to count as what a label lies on.
const SOLID := 0.5


## Clears the plate of a label type of `theme`. The edge starts in the paper's color, which cannot be seen on paper; settle() does the rest.
static func dress(theme: Theme, type_name: String, paper: Color) -> void:
	theme.set_stylebox("normal", type_name, StyleBoxEmpty.new())
	theme.set_color("font_outline_color", type_name, paper)
	theme.set_constant("outline_size", type_name, EDGE)


## Called for every label as it enters the tree: it is settled when it is first drawn, once its screen has dressed it and laid it out.
static func watch(label: Label) -> void:
	if not label.has_meta("halo"):
		label.set_meta("halo", true)
		label.draw.connect(func() -> void: settle.call_deferred(label.get_instance_id()), CONNECT_ONE_SHOT)


static func settle(id: int) -> void:
	var label := instance_from_id(id) as Label
	if label == null or not label.is_inside_tree() or label.has_theme_constant_override("outline_size"):
		return
	var ink := label.get_theme_color("font_color")
	if label.has_theme_stylebox_override("normal") or ink.get_luminance() > 0.5 or not on_picture(label):
		label.add_theme_constant_override("outline_size", 0)
		return
	label.add_theme_color_override("font_outline_color", UiStyle.plate_ink())
	if ink.s < 0.35:
		label.add_theme_color_override("font_color", UiStyle.plate_colour())   # ink turns to paper; a green or red keeps its meaning


## Whether the first solid thing behind the label is a picture or something dark (a room, a dark veil), not paper.
static func on_picture(label: Control) -> bool:
	var middle := label.get_global_rect().get_center()
	var node: Node = label
	while node.get_parent() != null:
		var parent := node.get_parent()
		for index: int in range(node.get_index() - 1, -1, -1):
			var behind := parent.get_child(index) as Control
			if behind == null or not behind.is_visible_in_tree():
				continue
			if behind.name == &"BaseImage":
				return false   # Woodblock's own paper, always as large as its screen
			if not behind.get_global_rect().has_point(middle):
				continue
			if behind is TextureRect and (behind as TextureRect).texture != null or behind is PlaceholderArt:
				return true
			if tone(behind) >= 0.0:
				return tone(behind) < 0.5
		if parent is Control and tone(parent as Control) >= 0.0:
			return tone(parent as Control) < 0.5
		node = parent
	return false


## How light a flat panel is, or -1 for something that is not a solid panel.
static func tone(node: Control) -> float:
	var fill := Color.TRANSPARENT
	if node is ColorRect:
		fill = (node as ColorRect).color
	elif node is PanelContainer or node is Panel:
		var box := node.get_theme_stylebox("panel") as StyleBoxFlat
		if box != null and box.draw_center:
			fill = box.bg_color
	return fill.get_luminance() if fill.a * node.modulate.a > SOLID else -1.0

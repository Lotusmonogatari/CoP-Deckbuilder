class_name ComfortFit
extends RefCounted
## Spare room goes to bigger text (Cameron, 2026-11-30: "many screens have excess space at the top and bottom which, if expanded into, would
## allow space for larger font"). A screen or pop-up that is built at the standard sizes and then finds it uses well under its room
## raises the size of its body text in steps (1.3, 1.2, 1.1 times), keeping the largest step that still fits without scrolling, and keeps
## the standard size when none does. Draws only; the caller measures what fits.
##
## Only Labels and RichTextLabels are scaled (never buttons, chips or badges, which are one-line and sized to their plates). A label
## carrying the meta `no_comfort` or `UiKit.ONE_LINE_META` is left alone. What a label had before (its own size override or none) is
## kept in meta, so `reset` puts it back exactly.

## The steps tried, largest first.
const FACTORS: Array[float] = [1.3, 1.2, 1.1]
## Content that already takes more than this share of the room is left at the standard size.
const SPARE_LIMIT := 0.75

const _BASE_META := "comfort_base"
const _HAD_META := "comfort_had"
const SKIP_META := "no_comfort"


## Calls `next` after `frames` frames, unless `node` has left the tree or been freed by then. (A function that awaits a frame and is
## then freed in the meantime logs an error; this does not.)
static func after_frames(node: Node, frames: int, next: Callable) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	if frames <= 0:
		next.call()
		return
	# The lambda keeps the node's id, not the node: a node freed before the next frame is simply not found then.
	var id := node.get_instance_id()
	node.get_tree().process_frame.connect(func() -> void: after_frames(instance_from_id(id) as Node, frames - 1, next), CONNECT_ONE_SHOT)


## Scales every eligible label under `root` to `factor` times its standard size.
static func boost(root: Node, factor: float) -> void:
	for node: Node in _labels(root):
		var control := node as Control
		if not control.has_meta(_BASE_META):
			control.set_meta(_HAD_META, control.has_theme_font_size_override("font_size"))
			control.set_meta(_BASE_META, control.get_theme_font_size("font_size"))
		control.add_theme_font_size_override("font_size", roundi(float(control.get_meta(_BASE_META)) * factor))


## Puts every scaled label under `root` back as it was.
static func reset(root: Node) -> void:
	for node: Node in _labels(root, true):
		var control := node as Control
		if not control.has_meta(_BASE_META):
			continue
		if bool(control.get_meta(_HAD_META, false)):
			control.add_theme_font_size_override("font_size", int(control.get_meta(_BASE_META)))
		else:
			control.remove_theme_font_size_override("font_size")
		control.remove_meta(_BASE_META)
		control.remove_meta(_HAD_META)


static func _labels(root: Node, include_skipped: bool = false) -> Array[Node]:
	var found: Array[Node] = []
	var all: Array[Node] = [root]
	all.append_array(root.find_children("*", "Control", true, false))
	for node: Node in all:
		if not (node is Label or node is RichTextLabel):
			continue
		if not include_skipped and (node.has_meta(SKIP_META) or node.has_meta(UiKit.ONE_LINE_META)):
			continue
		found.append(node)
	return found

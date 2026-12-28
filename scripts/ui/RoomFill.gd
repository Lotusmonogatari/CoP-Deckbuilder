class_name RoomFill
extends RefCounted
## A short page's blank space goes to its pictures (2026-12-28, Cameron: "bigger pictures and text"). Text grows first (ComfortFit); what is still
## empty after that is shared among the pictures marked here, each up to Balance `page_picture_tallest`. A page with enough on it never changes.
## Draws only; the caller measures how much is spare.

const _BASE_META := "fill_base_height"


## Marks `picture` as one that may grow, from the height it is built with. Returns it.
static func mark(picture: Control) -> Control:
	picture.set_meta(_BASE_META, picture.custom_minimum_size.y)
	return picture


## The marked pictures under `root`.
static func marked(root: Node) -> Array[Control]:
	var found: Array[Control] = []
	for node: Node in root.find_children("*", "Control", true, false):
		if node.has_meta(_BASE_META) and not node.is_queued_for_deletion():
			found.append(node as Control)
	return found


## Every marked picture back at the height it was built with.
static func reset(root: Node) -> void:
	for picture: Control in marked(root):
		picture.custom_minimum_size.y = float(picture.get_meta(_BASE_META))


## Shares `spare` pixels among the marked pictures, equally.
static func share(root: Node, spare: float) -> void:
	var pictures := marked(root)
	if pictures.is_empty() or spare <= 0.0:
		return
	for picture: Control in pictures:
		var base := float(picture.get_meta(_BASE_META))
		picture.custom_minimum_size.y = maxf(base, minf(base + floorf(spare / pictures.size()), Levers.num("page_picture_tallest")))

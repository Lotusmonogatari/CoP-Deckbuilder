class_name IconPlate
extends RefCounted
## A light plate under a row of small icons that would otherwise sit on dark rows (panel P4, item 4): the stage Details' Scrutiny,
## Pleased, and Annoyed organization icons. On a paper card the plate is the card's own paper, so nothing shows; on Broadcast's navy it is
## a light plate no wider than its icons (2027-01-01, Cameron: the grey strip was the old default).

const PLATE := Color(0.94, 0.93, 0.90)
## The widest a row of icons may be inside the Details card, in pixels.
const WIDEST := 860.0


## The plate's colour in the look in use: always light, because the icons are drawn dark.
static func fill() -> Color:
	return PLATE if UiStyle.current() == UiStyles.BROADCAST else OfficeFrameStyles.look()["card"]


## `inner` inside a light plate; returns the plate.
static func wrap(inner: Control) -> PanelContainer:
	var plate := PanelContainer.new()
	plate.name = "IconPlate"
	var box := StyleBoxFlat.new()
	box.bg_color = fill()
	box.set_corner_radius_all(4)
	box.set_content_margin_all(10)
	plate.add_theme_stylebox_override("panel", CityLook.quiet_box(8.0) if CityLook.active() else box)
	plate.add_child(inner)
	if inner is HFlowContainer and inner.custom_minimum_size.x <= 0.0:
		var gap := inner.get_theme_constant("h_separation")
		var wide := 0.0
		for icon: Node in inner.get_children():
			wide += (icon as Control).get_combined_minimum_size().x + gap
		inner.custom_minimum_size.x = minf(wide, WIDEST)
		plate.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return plate

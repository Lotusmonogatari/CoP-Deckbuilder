class_name PartyLabel
extends RefCounted
## A party's name on a wash of its own color with blurred edges (Cameron, 2026-12-27; before, the name itself was in the party's color on a
## near-white or near-black plate). The letters are in the page's ordinary ink: on a wash of the same color, orange and cyan letters could not
## be read on a light card, nor green and purple ones on a dark one. The color itself is canon and comes from the Parties tab.

## Marks a label dressed here, with the party's ID (tests and the pixel check look for it).
const META := "party_wash"


static func apply(label: Label, party: Dictionary) -> void:
	label.remove_theme_color_override("font_color")
	label.remove_theme_stylebox_override("normal")
	# Where the page gives every label a plate of its own (the battle's Details), the color is mixed into that plate: the page's letters
	# are chosen for the plate, not for what lies behind it.
	var plate := label.get_theme_stylebox("normal") as StyleBoxFlat if label.is_inside_tree() else null
	var under := plate.bg_color if plate != null else Color(0, 0, 0, 0)
	label.add_theme_stylebox_override("normal", wash(PartyDisplay.color_for(party), under))
	label.set_meta(META, str(party.get("party_id", "")))


## The wash: the color, see-through, fading to nothing over the blur's width at each end and half of it above and below. `under` is a plate
## to mix it into, if there is one.
static func wash(colour: Color, under: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var blur := Levers.whole("party_name_blur")
	var box := StyleBoxFlat.new()
	box.bg_color = under.blend(Color(colour, Levers.num("party_name_wash")))
	box.border_color = Color(box.bg_color, 0.0)
	box.border_blend = true
	box.border_width_left = blur
	box.border_width_right = blur
	box.border_width_top = blur / 2
	box.border_width_bottom = blur / 2
	box.set_corner_radius_all(blur / 2)
	# The fade reaches past the letters, so they stand on the full color.
	box.set_expand_margin_all(blur / 4.0)
	box.expand_margin_left = blur / 2.0
	box.expand_margin_right = blur / 2.0
	box.content_margin_left = blur / 2.0
	box.content_margin_right = blur / 2.0
	box.content_margin_top = 4.0
	box.content_margin_bottom = 4.0
	return box

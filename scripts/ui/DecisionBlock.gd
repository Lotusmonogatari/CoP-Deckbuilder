class_name DecisionBlock
extends RefCounted
## The "Needs your decision" block (Cameron, 2026-12-20): what is still open and the player's to act on, in a block of its own with a bright
## outline and a tag, so it is not lost among the numbers. Draws what it is given; it decides nothing.


## A block holding `lines` (Controls) under the tag `heading`. `kind` is a PopupCardStyles kind (ACCENT, or ALARM when something is lost).
static func make(look: Dictionary, heading: String, lines: Array[Control], kind: String = PopupCardStyles.ACCENT) -> Control:
	var block := PanelContainer.new()
	block.name = "DecisionBlock"
	block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := StyleBoxFlat.new()
	var colours := PopupCardStyles.tag_colours(look, kind)
	box.bg_color = Color(colours[0].r, colours[0].g, colours[0].b, 0.14)
	box.border_color = colours[0]
	box.set_border_width_all(int(OfficeFrameStyles.len_px(4.0)))
	box.set_corner_radius_all(int(OfficeFrameStyles.len_px(16.0)) if look["living"] else 0)
	box.set_content_margin_all(int(OfficeFrameStyles.len_px(16.0)))
	block.add_theme_stylebox_override("panel", box)
	var column := VBoxContainer.new()
	column.name = "Column"
	column.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	block.add_child(column)
	var tag := PopupCardStyles.tag(look, heading, kind)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(tag)
	for line: Control in lines:
		column.add_child(line)
	return block

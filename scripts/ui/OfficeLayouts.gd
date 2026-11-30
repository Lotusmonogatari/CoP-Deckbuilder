class_name OfficeLayouts
extends RefCounted
## The Office's arrangement in Broadcast and Woodblock (P9, 2026-11-17), the counterpart of
## RoomObjects for Living Office. The same buttons are moved into a grid and restyled; nothing is
## added or renamed, so every destination, count and refusal reads the same in every style.
##
##   Broadcast: the Start button is a gold slanted bar; Events, Promises, Office Management and
##   Marketplace are a 2 x 2 grid of navy tiles; Reputation and Results is a wide bar with
##   Administration beside it.
##   Woodblock: the Start button is an indigo plank; the six destinations are a 3 x 2 grid of
##   paper plaques with indigo tops.
##
## Draws and arranges only. Heights are at least 122 px (44 pt).

const TILE_HEIGHT := 122.0
const GRID_NAME := "StyleTiles"

## How the buttons under the tiles behave when some of them are not available (Cameron, 2026-11-30: the gaps looked bad). TEMPORARY: the four are
## built so Cameron can see them and choose; the environment variable COP_OFFICE_BUTTONS picks one until then.
##   gap   the hidden button takes no room; the stack sits flush under the tiles
##   pin   the action buttons sit in a block at the bottom edge; spare room is between the tiles and the block
##   grid  End the Work Week, Step out and Paperwork are tiles in the same grid as the others
##   all   the grid, with every unlocked button shown and greyed with its reason (Promises too)
const LAYOUT_GAP := "gap"
const LAYOUT_PIN := "pin"
const LAYOUT_GRID := "grid"
const LAYOUT_ALL := "all"


static func layout() -> String:
	var wanted := OS.get_environment("COP_OFFICE_BUTTONS")
	return wanted if wanted in [LAYOUT_PIN, LAYOUT_GRID, LAYOUT_ALL] else LAYOUT_GAP


## True when the layout shows every unlocked button, greyed with a reason when it cannot be used.
static func shows_all() -> bool:
	return layout() == LAYOUT_ALL


## `buttons`: events, promises, staff, marketplace, results, admin, start.
static func install(office: Control, buttons: Dictionary) -> void:
	var style := UiStyle.current()
	if style == UiStyles.LIVING_OFFICE or office.has_node(GRID_NAME):
		return
	var start: Button = buttons["start"]
	var column := start.get_parent()
	if column == null:
		return
	var grid := GridContainer.new()
	grid.name = GRID_NAME
	grid.columns = 2 if style == UiStyles.BROADCAST else 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(grid)
	column.move_child(grid, start.get_index() + 1)
	var order: Array = ["events", "promises", "staff", "marketplace"] if style == UiStyles.BROADCAST \
		else ["events", "promises", "staff", "marketplace", "results", "admin"]
	var joins_grid := layout() in [LAYOUT_GRID, LAYOUT_ALL]
	if joins_grid:
		order.append_array(["step", "paperwork", "week"])
	for key: String in order:
		var button: Button = buttons.get(key)
		if button != null:
			_into(button, grid, style)
	var step_row := office.find_child("StepOutRow", true, false) as Control
	if joins_grid and step_row != null:
		step_row.visible = false   # its two buttons are tiles now
	if style == UiStyles.BROADCAST:
		# Reputation and Results is a wide bar with Administration beside it.
		var bar := HBoxContainer.new()
		bar.name = "ResultsBar"
		bar.add_theme_constant_override("separation", 14)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_child(bar)
		column.move_child(bar, grid.get_index() + 1)
		for key: String in ["results", "admin"]:
			var button: Button = buttons.get(key)
			if button != null:
				_into(button, bar, style)
		var admin: Button = buttons.get("admin")
		if admin != null:
			admin.size_flags_horizontal = 0
			admin.custom_minimum_size.x = 300.0
	_style_start(start, style)
	if layout() == LAYOUT_PIN:
		_pin_actions(office, column)


## The block of action buttons at the bottom edge: End the Work Week and the Step out row, with the spare room above them.
static func _pin_actions(office: Node, column: Control) -> void:
	var spacer := Control.new()
	spacer.name = "PinSpacer"
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var block := VBoxContainer.new()
	block.name = "ActionBlock"
	block.add_theme_constant_override("separation", 14)
	column.add_child(spacer)
	column.add_child(block)
	for node_name: String in ["WeekButton", "StepOutRow"]:
		var node := office.find_child(node_name, true, false)
		if node != null and node.get_parent() != null:
			node.get_parent().remove_child(node)
			block.add_child(node)


## The font size at which the longest word of a tile's label fits the tile: the base size when it already fits, otherwise scaled down in
## proportion, never below 70% of the base. At Large text "Marketplace" and "Management" were wider than a third of the Office and were
## cut off at the letter (a tester's report, 2026-11-28). Pure, so the rule can be tested.
static func fit_font_size(base_size: int, longest_word_width: float, available_width: float) -> int:
	if longest_word_width <= available_width or longest_word_width <= 0.0 or available_width <= 0.0:
		return base_size
	return maxi(int(floorf(float(base_size) * 0.7)), int(floorf(float(base_size) * available_width / longest_word_width)))


## Sizes every tile's label so its longest word fits the tile. Run whenever the page is re-fitted: the text-size setting can change
## in Administration without the Office being rebuilt.
static func fit_tile_text(office: Node) -> void:
	var grid := office.get_node_or_null("Safe/Scroll/Column/" + GRID_NAME) as GridContainer
	if grid == null or grid.get_child_count() == 0:
		return
	var columns := maxi(1, grid.columns)
	var separation := float(grid.get_theme_constant("h_separation"))
	var tile_width := (grid.size.x - separation * float(columns - 1)) / float(columns)
	for child: Node in grid.get_children():
		var tile := child as Button
		if tile == null or not tile.visible:
			continue
		# Only when something it depends on changed, so a fit does not set off another fit.
		var stamp := "%s|%d|%s" % [Layout.text_size_setting, int(tile_width), tile.text]
		if str(tile.get_meta("fit_stamp", "")) == stamp:
			continue
		tile.set_meta("fit_stamp", stamp)
		if tile.has_theme_font_size_override("font_size"):
			tile.remove_theme_font_size_override("font_size")
		var base := tile.get_theme_font_size("font_size")
		var box := tile.get_theme_stylebox("normal")
		var inner := tile_width - (box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT)) - 6.0
		var font := tile.get_theme_font("font")
		var widest := 0.0
		for word: String in tile.text.split(" ", false):
			widest = maxf(widest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, base).x)
		var wanted := fit_font_size(base, widest, inner)
		if wanted < base:
			tile.add_theme_font_size_override("font_size", wanted)


static func _into(button: Button, parent: Control, style: String) -> void:
	var was_unique := button.unique_name_in_owner
	var office: Node = button.owner
	if button.get_parent() != null:
		button.get_parent().remove_child(button)
	parent.add_child(button)
	if was_unique and office != null:
		button.owner = office
		button.unique_name_in_owner = true
	# A button that was pinned to a corner (Promises) is an ordinary tile now.
	button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	button.offset_left = 0.0
	button.offset_top = 0.0
	button.offset_right = 0.0
	button.offset_bottom = 0.0
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, TILE_HEIGHT)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dress_as_tile(button, style)


## The style's own button plate: a gold-edged navy plate in Broadcast, an indigo-topped paper plaque in Woodblock.
static func _dress_as_tile(button: Button, style: String) -> void:
	var plate := UiStyle.plate_colour()
	var box := StyleBoxFlat.new()
	if style == UiStyles.BROADCAST:
		box.bg_color = Color(plate.r, plate.g, plate.b, 0.96)
		box.border_color = UiStyle.colour("gold", Color(0.89, 0.7, 0.25))
		box.border_width_left = 10
		box.set_corner_radius_all(3)
	else:
		box.bg_color = Color(plate.r, plate.g, plate.b, 0.97)
		box.border_color = UiStyle.colour("indigo", Color(0.13, 0.19, 0.35))
		box.set_border_width_all(3)
		box.border_width_top = 16
		box.set_corner_radius_all(2)
	box.set_content_margin_all(14)
	for state: String in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, box)
	# A button that cannot be pressed is the same plate, dimmed.
	var dim := box.duplicate() as StyleBoxFlat
	dim.bg_color = Color(box.bg_color.r, box.bg_color.g, box.bg_color.b, 0.6)
	dim.border_color = Color(box.border_color.r, box.border_color.g, box.border_color.b, 0.5)
	button.add_theme_stylebox_override("disabled", dim)


## The buttons under the tiles (Step out, Catch Up on Paperwork, Donate, End the Work Week) are drawn with the style's plate too. They kept the
## player's party-colour outline, which is the old button look (Cameron, 2026-11-30). Living Office keeps its own arrangement.
static func dress_lower_buttons(office: Node) -> void:
	var style := UiStyle.current()
	if style == UiStyles.LIVING_OFFICE:
		return
	for button_name: String in ["StepOutButton", "PaperworkButton", "DonateButton", "WeekButton"]:
		var button := office.find_child(button_name, true, false) as Button
		if button != null:
			_dress_as_tile(button, style)


static func _style_start(start: Button, style: String) -> void:
	var box := StyleBoxFlat.new()
	var ink: Color
	if style == UiStyles.BROADCAST:
		box.bg_color = UiStyle.colour("gold", Color(0.89, 0.7, 0.25))
		box.skew = Vector2(SlantBar.SLANT, 0.0)
		box.set_corner_radius_all(2)
		ink = UiStyle.colour("ground", Color(0.04, 0.07, 0.12))
	else:
		box.bg_color = UiStyle.colour("indigo", Color(0.13, 0.19, 0.35))
		box.border_color = UiStyle.colour("vermilion", Color(0.76, 0.23, 0.13))
		box.border_width_right = 22
		box.set_corner_radius_all(2)
		ink = UiStyle.colour("paper", Color(0.97, 0.94, 0.88))
	box.set_content_margin_all(18)
	for state: String in ["normal", "hover", "pressed", "focus"]:
		start.add_theme_stylebox_override(state, box)
	var dim := box.duplicate() as StyleBoxFlat
	dim.bg_color = Color(box.bg_color.r, box.bg_color.g, box.bg_color.b, 0.55)
	start.add_theme_stylebox_override("disabled", dim)
	for colour: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		start.add_theme_color_override(colour, ink)
	start.add_theme_color_override("font_disabled_color", Color(ink.r, ink.g, ink.b, 0.75))

class_name OfficeScreenFrame
extends PanelContainer
## The one frame the Office screens share (P13, 2026-11-20): a "‹ Office" control and status chips on top, the screen's
## title with its Japanese subtitle, an optional row of tabs, a scrolling column of cards, and an optional fixed button
## at the foot. The top bar, title, tabs and footer stay put; only the column scrolls.
##
## It lives inside an Overlay (Overlay.open_frame), never instead of one: the Overlay still owns the way out (the
## "‹ Office" control IS the Overlay's own Back button, moved into the top bar; the escape key still closes it), so no
## screen drawn on this frame can trap the player.
##
## It draws what it is given. A screen hands it plain data (a title, chips as text, tabs as ids and text, rows as
## nodes) and reacts to `tab_chosen`; nothing here reads GameState or knows a rule. How it looks in each of the three
## styles is OfficeFrameStyles.

## A tab was tapped (its id).
signal tab_chosen(tab_id: String)

## Fired as the column scrolls, so a screen can remember where the player was (the Market keeps the place across an item's detail view).
signal scrolled(value: int)

var _look: Dictionary
## Which screen this is: its title and chosen tab. A frame drawn again in place of one with the same identity keeps the player's scroll place.
var _identity := ""
var _back_slot: HBoxContainer
var _chips: HFlowContainer
var _tabs_row: HFlowContainer
var _scroll: ScrollContainer
var _body: VBoxContainer
var _footer_slot: VBoxContainer
var _title_label: Label
var _subtitle_label: Label


## Builds the frame. `config`:
##   title      String, the screen's name
##   subtitle   String, its Japanese subtitle ("" for none)
##   chips      Array of String, shown on the right of the top bar
##   tabs       Array of { "id": String, "text": String, "node": String (optional node name) }; empty for none
##   active_tab String, the id of the chosen tab
##   rows       Array of Control, the cards in the scrolling column
##   footer     a Button for the fixed footer, or null
## A city's pages (2026-12-25) may also give:
##   ground     String, the UI Styles picture behind the page instead of the plain ground ("map")
##   picture    String, with "ground": the UI Styles picture drawn in that one's place ("home")
##   banner     String, the id of a picture across the top of the page, under the top bar
##   title_px   float, the title's size in the mock-ups' pixels
##   foot       a Control for the fixed footer that is dressed already
func setup(config: Dictionary) -> void:
	_identity = make_identity(str(config.get("title", "")), str(config.get("active_tab", "")))
	_look = OfficeFrameStyles.look()
	name = "OfficeScreenFrame"
	theme = OfficeFrameStyles.frame_theme()
	var ground := str(config.get("ground", ""))
	add_theme_stylebox_override("panel", LevelBriefingStyles.ground_box(_look) if ground.is_empty() else CityLook.ground_box(ground, str(config.get("picture", ""))))
	var banner := str(config.get("banner", ""))
	if not banner.is_empty():
		_add_banner(banner)
	_title_px = float(config.get("title_px", OfficeFrameStyles.title_size(_look)))
	_on_map = ground == "map"

	var margin := MarginContainer.new()
	margin.name = "FrameMargin"
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	add_child(margin)

	var column := VBoxContainer.new()
	column.name = "FrameColumn"
	column.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	margin.add_child(column)

	column.add_child(_build_top_bar(config.get("chips", [])))
	if not banner.is_empty():
		# The page's words start where the picture ends.
		var gap := Control.new()
		gap.name = "BannerGap"
		gap.custom_minimum_size.y = _banner_height() - OfficeFrameStyles.touch_height() - 40.0
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(gap)
	if _on_map:
		# The city's name stands where its map paints a place for it (a stone slab, a roof beam).
		var drop := Control.new()
		drop.name = "TitleDrop"
		drop.custom_minimum_size.y = CityLook.px("map_title_drop_px", 0.0)
		drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		drop.visible = drop.custom_minimum_size.y > 0.0
		column.add_child(drop)
	column.add_child(_build_title(str(config.get("title", "")), str(config.get("subtitle", ""))))
	var tabs: Array = config.get("tabs", [])
	if not tabs.is_empty():
		column.add_child(_build_tabs(tabs, str(config.get("active_tab", ""))))

	_scroll = ScrollContainer.new()
	_scroll.name = "FrameScroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# Drags and wheels still scroll it; no bar is drawn beside the cards (the mockups have none).
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var glow := CityLook.reach() if LevelBriefingStyles.in_city(_look) else 0.0
	column.add_child(_scroll if glow <= 0.0 else _with_margin(_scroll, "GlowRoom", -glow, 0.0))
	DragScroll.attach(_scroll)
	_body = VBoxContainer.new()
	_body.name = "FrameBody"
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(10.0)))
	# A scroll box cuts off what leaves it, and a lit frame's glow does: the box reaches past the column and its cards stand in by as much.
	_scroll.add_child(_body if glow <= 0.0 else _with_margin(_body, "GlowInset", glow, glow))
	for row: Control in config.get("rows", []):
		_add_row(row)
	_scroll.get_v_scroll_bar().value_changed.connect(_on_scroll_value_changed)
	_comfort_fit.call_deferred()

	_footer_slot = VBoxContainer.new()
	_footer_slot.name = "FrameFooter"
	column.add_child(_footer_slot)
	var footer: Variant = config.get("footer")
	if config.get("foot") is Control:
		_footer_slot.add_child(config["foot"] as Control)
	if footer is Button:
		(footer as Button).set_meta(SIGNATURE_META, signature(footer as Node))
		LevelBriefingStyles.dress_button(footer as Button, _look, true, not (footer as Button).disabled)
		(footer as Button).custom_minimum_size.y = maxf((footer as Button).custom_minimum_size.y, OfficeFrameStyles.touch_height())
		_footer_slot.add_child(footer as Button)
		_fit_footer.call_deferred()


static func _with_margin(content: Control, node_name: String, sides: float, ends: float) -> MarginContainer:
	var holder := MarginContainer.new()
	holder.name = node_name
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = content.size_flags_vertical
	for side: String in ["left", "right"]:
		holder.add_theme_constant_override("margin_" + side, int(sides))
	for end: String in ["top", "bottom"]:
		holder.add_theme_constant_override("margin_" + end, int(ends))
	holder.add_child(content)
	return holder


## The old panels' rows ask for a fixed 760 px line (UiKit.LINE_WIDTH), which does not fit beside an icon and a button
## inside a card and would push the whole screen wider than the phone. On the frame the column's width decides, so every
## control under `root` that asks for that fixed width gives it up (a wrapping label then takes the room it is given).
static func release_fixed_widths(root: Node) -> void:
	var nodes: Array = [root]
	nodes.append_array(root.find_children("*", "Control", true, false))
	for node: Variant in nodes:
		var control := node as Control
		if control != null and absf(control.custom_minimum_size.x - UiKit.LINE_WIDTH) < 0.5:
			control.custom_minimum_size.x = 0.0


## Takes the Overlay's own Back button into the top bar as the "‹ Office" control. Its node, its name and its wiring
## (a tap closes the Overlay) stay as they were, so a test or a player that presses Back still does.
func attach_back(button: Button, text: String) -> void:
	if button.get_parent() != null:
		button.get_parent().remove_child(button)
	button.text = text
	OfficeFrameStyles.dress_back(button, _look)
	_back_slot.add_child(button)
	_fit_top_bar.call_deferred()


## The column the cards go in, for a screen that adds to it after setup.
func body() -> VBoxContainer:
	return _body


## How far the column is scrolled now.
func scroll_value() -> int:
	return _scroll.scroll_vertical if _scroll != null else 0


## The screen's identity (title and chosen tab).
func identity() -> String:
	return _identity


## The identity a screen with this title and tab has, so a caller can ask "is that screen the one showing?" before it draws.
static func make_identity(title: String, tab: String) -> String:
	return "%s|%s" % [title, tab]


## A row of the column by its node name, or null.
func row_named(row_name: String) -> Control:
	return _body.get_node_or_null(row_name) as Control if _body != null else null


## Puts `new_row` where `old` is, in one step: nothing is drawn between the two, and the scroll box (and so the player's place) is untouched.
func replace_row(old: Node, new_row: Control) -> void:
	var index := old.get_index()
	_body.remove_child(old)   # first, so the new row can take the old one's node name
	old.queue_free()
	_add_row(new_row)
	_body.move_child(new_row, index)


## Adds `new_row` to the column at `index` (a row that was not there before).
func insert_row(new_row: Control, index: int) -> void:
	_add_row(new_row)
	_body.move_child(new_row, mini(index, _body.get_child_count() - 1))


## Takes a row out of the column.
func remove_row(old: Node) -> void:
	_body.remove_child(old)
	old.queue_free()


## The chips again (Funds, XP) after something changed them, without drawing the screen again.
func set_chips(chips: Array) -> void:
	if _chips == null:
		return
	for child: Node in _chips.get_children():
		_chips.remove_child(child)
		child.queue_free()
	_fill_chips(chips)
	_fit_top_bar.call_deferred()


## Brings the column up to date with `new_rows` (the rows the screen would be drawn with now), changing only what differs
## (Cameron, 2026-11-29: true in-place updates). Each new row is compared with the row in the same place by its signature (what
## it was drawn from); a row that matches is dropped unused, so the old one, its scroll place and its look stay exactly as
## they were. A row that differs takes the old one's place in one step; rows beyond the old column are added, old rows beyond
## the new column are removed. Returns how many rows were replaced, added or removed.
func sync_rows(new_rows: Array[Control]) -> int:
	var changed := 0
	var old: Array[Node] = _body.get_children()
	for index in new_rows.size():
		var fresh := new_rows[index]
		if index < old.size() and str(old[index].get_meta(SIGNATURE_META, "")) == signature(fresh):
			fresh.free()
		elif index < old.size():
			replace_row(old[index], fresh)
			changed += 1
		else:
			_add_row(fresh)
			changed += 1
	for index in range(new_rows.size(), old.size()):
		remove_row(old[index])
		changed += 1
	if changed > 0:
		_comfort_fit.call_deferred()
	return changed


## The column takes the spare room as bigger text (ComfortFit): when its cards use well under the height they have, the body text is raised
## in steps and the largest step that still fits without scrolling is kept. Run again whenever rows change. A later call supersedes an earlier one.
var _comfort_pass := 0


func _comfort_fit() -> void:
	_comfort_pass += 1
	if _scroll == null or not is_inside_tree():
		return
	ComfortFit.reset(_body)
	RoomFill.reset(_body)
	ComfortFit.after_frames(self, 2, _comfort_start.bind(_comfort_pass))


func _comfort_start(pass_id: int) -> void:
	if pass_id != _comfort_pass or _scroll == null:
		return
	var room := _scroll.size.y
	if room <= 0.0 or _body.get_combined_minimum_size().y > room * ComfortFit.SPARE_LIMIT:
		_fill_room()
		return
	_comfort_try(0, pass_id)


func _comfort_try(index: int, pass_id: int) -> void:
	if pass_id != _comfort_pass:
		return
	if index >= ComfortFit.FACTORS.size():
		ComfortFit.reset(_body)
		ComfortFit.after_frames(self, 2, _fill_room)
		return
	ComfortFit.boost(_body, ComfortFit.FACTORS[index])
	ComfortFit.after_frames(self, 2, _comfort_check.bind(index, pass_id))


func _comfort_check(index: int, pass_id: int) -> void:
	if pass_id != _comfort_pass:
		return
	if _body.get_combined_minimum_size().y > _scroll.size.y:
		_comfort_try(index + 1, pass_id)
	else:
		_fill_room()


## What the text leaves empty goes to the page's pictures (RoomFill).
func _fill_room() -> void:
	if _scroll != null and is_inside_tree():
		RoomFill.share(_body, _scroll.size.y - _body.get_combined_minimum_size().y)


## The foot button the same way: the new one is used only when it reads or acts differently (text, greyed, the reason).
func sync_footer(footer: Button) -> void:
	if _footer_slot == null:
		if footer != null:
			footer.free()
		return
	var current: Node = _footer_slot.get_child(0) if _footer_slot.get_child_count() > 0 else null
	if footer == null:
		if current != null:
			_footer_slot.remove_child(current)
			current.queue_free()
		return
	if current != null and str(current.get_meta(SIGNATURE_META, "")) == signature(footer):
		footer.free()
		return
	var sign_now := signature(footer)
	LevelBriefingStyles.dress_button(footer, _look, true, not footer.disabled)
	footer.custom_minimum_size.y = maxf(footer.custom_minimum_size.y, OfficeFrameStyles.touch_height())
	footer.set_meta(SIGNATURE_META, sign_now)
	if current != null:
		_footer_slot.remove_child(current)
		current.queue_free()
	_footer_slot.add_child(footer)
	_fit_footer.call_deferred()


## What a row (or button) was drawn from, as one line of text: for every control in it, its kind, name, text, greyed state,
## colours and the plain values its script keeps (a chip's task, a bar's numbers). Two rows with the same signature look and behave
## the same. Functions and other objects are left out: they are the same every time the screen is drawn.
static func signature(root: Node) -> String:
	var parts: Array[String] = []
	_sign_into(root, parts)
	return "\n".join(parts)


const SIGNATURE_META := "row_signature"
const _SIGNED_PROPERTIES := ["text", "disabled", "tooltip_text", "visible", "custom_minimum_size", "modulate", "self_modulate",
	"value", "max_value", "button_pressed", "color", "alignment"]


static func _sign_into(node: Node, parts: Array[String]) -> void:
	var script := node.get_script() as Script
	# A name Godot made up ("@Label@20") changes every time the screen is built, so it says nothing about the data.
	var own_name := "" if str(node.name).begins_with("@") else str(node.name)
	var line := "%s|%s|%s" % [node.get_class(), own_name, script.resource_path if script != null else ""]
	for property: String in _SIGNED_PROPERTIES:
		if property in node:
			line += "|%s=%s" % [property, var_to_str(node.get(property))]
	if "texture" in node and node.get("texture") is Texture2D:
		var texture := node.get("texture") as Texture2D
		line += "|texture=%s" % (texture.resource_path if texture.resource_path != "" else str(texture.get_size()))
	if script != null:
		for entry: Dictionary in node.get_property_list():
			if int(entry["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE and _is_plain(node.get(str(entry["name"]))):
				line += "|%s=%s" % [entry["name"], var_to_str(node.get(str(entry["name"])))]
	if node is Control:
		var control := node as Control
		if control.has_theme_color_override("font_color"):
			line += "|ink=%s" % var_to_str(control.get_theme_color("font_color"))
		for box_name: String in ["panel", "normal"]:
			if control.has_theme_stylebox_override(box_name) and control.get_theme_stylebox(box_name) is StyleBoxFlat:
				var box := control.get_theme_stylebox(box_name) as StyleBoxFlat
				line += "|%s=%s,%s" % [box_name, var_to_str(box.bg_color), var_to_str(box.border_color)]
	parts.append(line)
	for child: Node in node.get_children():
		_sign_into(child, parts)


## Whether a value is plain data (numbers, text, colours, lists and dictionaries of those), safe to write down and compare.
static func _is_plain(value: Variant) -> bool:
	match typeof(value):
		TYPE_OBJECT, TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID:
			return false
		TYPE_ARRAY:
			for item: Variant in value:
				if not _is_plain(item):
					return false
		TYPE_DICTIONARY:
			for key: Variant in value:
				if not _is_plain(key) or not _is_plain(value[key]):
					return false
	return true


func _add_row(row: Control) -> void:
	row.set_meta(SIGNATURE_META, signature(row))   # before wrapping and width changes, so a fresh row compares like with like
	_body.add_child(row)
	UiKit.wrap_all(row)
	release_fixed_widths(row)


## Scrolls the column to `value` once it has been laid out (a screen drawn again keeps the player's place; a tester's idea, 2026-11-24).
## Waits two frames so the cards have their heights; never past the end. The frame is invisible until then: drawn at once it showed the
## top for two frames and jumped back (a tester's report, 2026-11-29).
func restore_scroll(value: int) -> void:
	if _scroll == null or value <= 0:
		return
	modulate.a = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(_scroll) and _scroll.is_inside_tree():
		_scroll.scroll_vertical = value
	if is_inside_tree():
		modulate.a = 1.0


func _on_scroll_value_changed(value: float) -> void:
	scrolled.emit(int(value))


## Scrolls the column back to the top (a tab change shows its list from the start).
func scroll_to_top() -> void:
	if _scroll != null:
		_scroll.scroll_vertical = 0


func _build_top_bar(chips: Array) -> Control:
	# The chips are a flow row, right-aligned: they wrap onto a second line when they do not fit. At the Large text
	# size a long chip (Funds against the limit) no longer fits beside the back control, so the chips take their own
	# row under it; anything wider than the column would otherwise widen the whole screen past the phone.
	_back_slot = HBoxContainer.new()
	_back_slot.name = "FrameBackSlot"
	_chips = HFlowContainer.new()
	_chips.name = "FrameChips"
	_chips.alignment = FlowContainer.ALIGNMENT_END
	_chips.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(6.0)))
	_chips.add_theme_constant_override("v_separation", int(OfficeFrameStyles.len_px(6.0)))
	_chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fill_chips(chips)
	var large := TextScale.factor(Layout.text_size_setting, DataDB.balance) > 1.05
	if large:
		var stacked := VBoxContainer.new()
		stacked.name = "FrameTopBar"
		stacked.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(4.0)))
		stacked.add_child(_back_slot)
		stacked.add_child(_chips)
		return stacked
	var bar := HBoxContainer.new()
	bar.name = "FrameTopBar"
	bar.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	bar.add_child(_back_slot)
	bar.add_child(_chips)
	return bar


func _fill_chips(chips: Array) -> void:
	if LevelBriefingStyles.in_city(_look) and chips.size() > 1:
		_chips.add_child(CityViews.status_pill(chips))   # one pill, as the mock-ups draw it
		return
	for text: Variant in chips:
		_chips.add_child(OfficeFrameStyles.chip(_look, str(text)))


## In a city's wide letters a long way back ("Back to the concourse") and the line of facts may not fit side by side: the facts then take
## the row under it, as they do at the Large text size, instead of pushing the page wider than the phone.
func _fit_top_bar() -> void:
	var bar := _chips.get_parent() as HBoxContainer if is_instance_valid(_chips) else null
	if bar == null or not LevelBriefingStyles.in_city(_look) or bar.get_combined_minimum_size().x <= _column_room():
		return
	var column := bar.get_parent()
	_chips.reparent(column, false)
	column.move_child(_chips, bar.get_index() + 1)


## How wide the page's column may be: the phone less the margin at each side.
func _column_room() -> float:
	return get_viewport_rect().size.x - 80.0 if is_inside_tree() else INF


## A city's wide letters again: a foot button's one line is set a little smaller when it would not fit the phone ("This level starts
## elsewhere: the Capitol." at the Large text size).
func _fit_footer() -> void:
	if not is_instance_valid(_footer_slot) or not LevelBriefingStyles.in_city(_look):
		return
	for child: Node in _footer_slot.get_children():
		var button := child as Button
		if button == null or button.autowrap_mode != TextServer.AUTOWRAP_OFF:
			continue
		var wide := button.get_combined_minimum_size().x
		if wide > _column_room():
			button.add_theme_font_size_override("font_size", int(floorf(button.get_theme_font_size("font_size") * _column_room() / wide * 0.98)))


## How tall a banner is: its share of the screen, less at the Large text size, where the words need the room.
func _banner_height() -> float:
	var tall := get_viewport_rect().size.y if is_inside_tree() else float(ProjectSettings.get_setting("display/window/size/viewport_height"))
	return tall * (0.27 if TextScale.factor(Layout.text_size_setting, DataDB.balance) > 1.05 else 0.36)


func _add_banner(picture_id: String) -> void:
	var holder := Control.new()
	holder.name = "FrameBanner"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	var picture := PlaceholderArt.new()
	picture.name = "VenuePicture"
	picture.kind = PlaceholderArt.Kind.BACKGROUND
	picture.art_id = picture_id
	picture.set_anchors_preset(Control.PRESET_TOP_WIDE)
	picture.offset_bottom = _banner_height()
	holder.add_child(picture)


var _title_px := 0.0
var _on_map := false


func _build_title(title: String, subtitle: String) -> Control:
	# A flow row: the Japanese subtitle sits beside the title when it fits and drops under it when it does not.
	var row: Container = HFlowContainer.new() if not LevelBriefingStyles.in_city(_look) else VBoxContainer.new()   # a city's sign hangs under its name
	row.name = "FrameTitleRow"
	row.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(10.0)))
	row.add_theme_constant_override("v_separation", 0)
	row.add_theme_constant_override("separation", 0)
	_title_label = Label.new()
	_title_label.name = "FrameTitle"
	_title_label.text = LevelBriefingStyles.title_text(_look, title)
	_title_label.theme_type_variation = "HeaderLabel"
	# One line (a title is short); a wrapping label in a flow row would shrink to a letter wide.
	_title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_title_label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(_title_px))
	_title_label.add_theme_color_override("font_color", _look["on_ground"])
	_title_label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	if _look.get("display_font") != null:
		_title_label.add_theme_font_override("font", _look["display_font"])   # a campaign skin's display face (P22)
	if LevelBriefingStyles.in_city(_look):
		CityLook.glow(_title_label)
	row.add_child(_title_label)
	_subtitle_label = Label.new()
	_subtitle_label.name = "FrameSubtitle"
	_subtitle_label.text = subtitle
	_subtitle_label.visible = not subtitle.is_empty()
	_subtitle_label.size_flags_vertical = Control.SIZE_SHRINK_END
	_subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_subtitle_label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(LevelBriefingStyles.SIZE_SMALL))
	_subtitle_label.add_theme_color_override("font_color", _look["on_ground_muted"])
	_subtitle_label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	row.add_child(_subtitle_label)
	if LevelBriefingStyles.in_city(_look):
		_subtitle_label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(15.0))
		CityLook.glow(_subtitle_label, "sign", "sign", "sign_glow")
	if _on_map:
		_place_map_title(row as VBoxContainer)
	_fit_title.call_deferred()
	return row


## The map's title as the city's rows ask: in the middle or at the left, on two lines when the name is long (Washington, D.C.), and with the
## city's name in its own writing beside it instead of under it (Beijing 北京).
func _place_map_title(row: VBoxContainer) -> void:
	var middle := CityLook.text("shape", "map_title_align") == "center"
	for label: Label in [_title_label, _subtitle_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if middle else HORIZONTAL_ALIGNMENT_LEFT
	var width := CityLook.px("map_title_width_px", 0.0)
	if width > 0.0:
		_title_label.custom_minimum_size.x = width
		_title_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_title_label.add_theme_constant_override("line_spacing", -int(OfficeFrameStyles.len_px(8.0)))
	if CityLook.text("shape", "map_sign") != "beside" or _subtitle_label.text.is_empty():
		return
	var line := HBoxContainer.new()
	line.name = "TitleLine"
	line.alignment = BoxContainer.ALIGNMENT_CENTER if middle else BoxContainer.ALIGNMENT_BEGIN
	line.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(10.0)))
	row.add_child(line)
	for label: Label in [_title_label, _subtitle_label]:
		label.reparent(line, false)
	_subtitle_label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(_title_px * 0.84))
	_subtitle_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER


## A long title ("National Assembly Library" at the large text size) steps down in size until it fits the screen's width, so it never
## pushes the whole screen wider than the phone (the text sweep, 2026-11-24). A short title is left at its size.
func _fit_title() -> void:
	if _title_label == null or not is_inside_tree():
		return
	var limit := get_viewport_rect().size.x - OfficeFrameStyles.len_px(100.0)
	var width := _title_label.get_combined_minimum_size().x
	if width <= limit or width <= 0.0:
		return
	if LevelBriefingStyles.in_city(_look) and width > limit * 1.12:
		# A long name in a city's wide letters takes two lines ("Levels in Washington, D.C.") instead of shrinking to a caption.
		_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_title_label.add_theme_constant_override("line_spacing", -int(OfficeFrameStyles.len_px(6.0)))
		return
	var base := OfficeFrameStyles.px(_title_px)
	_title_label.add_theme_font_size_override("font_size", maxi(int(float(base) * limit / width), int(base * 0.5)))


func _build_tabs(tabs: Array, active: String) -> Control:
	# A flow row: the tabs sit on one line when they fit and wrap onto a second when they do not (a large text size, or
	# six tabs), so every tab is always on the screen. The text sweep forbids text off the edge, even in a scroll box.
	_tabs_row = HFlowContainer.new()
	_tabs_row.name = "FrameTabs"
	_tabs_row.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(6.0)))
	_tabs_row.add_theme_constant_override("v_separation", int(OfficeFrameStyles.len_px(6.0)))
	for tab: Dictionary in tabs:
		var id := str(tab.get("id", ""))
		var button := Button.new()
		# A screen may keep its tabs' old node names (the Marketplace's PersonalTab, OfficeTab and StylesTab).
		button.name = str(tab.get("node", "FrameTab_" + id))
		button.text = str(tab.get("text", ""))
		OfficeFrameStyles.dress_tab(button, _look, id == active)
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(func() -> void: tab_chosen.emit(id))
		_tabs_row.add_child(button)
	return _tabs_row

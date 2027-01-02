class_name CityBattle
extends RefCounted
## The battle screen's arrangement while the player is in a city abroad (2026-12-25, from Cameron's mock-ups): the room across the top with
## the two people in it, the name and the move over the picture, the question, the support bar and the energy in quiet panels, the hand, and
## the buttons side by side at the foot. The nodes are the battle's own, moved and dressed: every number, name and button is the same one.
##
## The figures have two layouts (BattleFigures): "chest_up" (large, cut off by the panels as in the mock-up) and "full" (the whole figure
## stands in the picture). The player flips between them in Administration.

const CHEST_UP := BattleFigures.CLOSE_UP
const FULL := BattleFigures.FULL

## In the mock-ups' 390 px wide screen: where each figure's middle is, and how tall a chest-up figure would be from head to foot.
const PLAYER_MIDDLE := 78.0
const OPPONENT_MIDDLE := 288.0
const CHEST_UP_HEIGHT := 560.0
const CHEST_UP_TOP := 118.0
## The player stands this much lower in the chest-up layout, so the tallest pose stays clear of the opponent's move above it.
const PLAYER_DROP := 12.0
const FULL_TOP := 118.0
const FULL_HEAD_ROOM := 6.0
const FIGURE_WIDTH := 330.0
## The room over the hand: for a raised card, or for the organizations that listen in a room that asks questions.
const FULL_NAME_WIDTH := 212.0
const HAND_LIFT := 8.0
const LISTENERS := 44.0
## The picture's least height, at the Large text size, and while four buttons need two rows.
const ART_NORMAL := 130.0
const ART_LARGE := 108.0
const ART_TWO_ROWS := 90.0
## The side margin of the foot's buttons; End Turn's and Finish the meeting's words may take two lines.
const FOOT_MARGIN := 8.0

var _screen: Control
var _background: Control
var _art_box: Control
var _figures: Control
var _portraits: Array[Control] = []
var _question_box: PanelContainer
var _question: Label
var _energy_words: Label
var _deck_line: Label
var _table: Control


## Rearranges `screen` once its own pieces are built. `inventory_button` and `details_button` join End Turn at the foot.
func setup(screen: Control) -> void:
	_screen = screen
	_background = screen.get_node("Background")
	CityLook.dress_room(screen, _background)
	var safe := screen.get_node("Safe") as MarginContainer
	safe.add_theme_constant_override("margin_top", int(_px(12.0)))
	safe.add_theme_constant_override("margin_bottom", int(_px(14.0)))
	var column := safe.get_node("Column") as VBoxContainer
	column.add_theme_constant_override("separation", int(_px(6.0)))
	_dress_header(column)
	_dress_figures(column)
	_dress_question(column)
	var bar := column.get_node("SupportBar") as Control
	_in_panel(bar, "SupportPanel", 9.0)
	_dress_status(column)
	_dress_foot(column)
	_table = column.get_node("VSpacer") as Control   # the organizations listening stand here, between the energy and the hand
	_table.size_flags_vertical = Control.SIZE_FILL
	_art_box.resized.connect(place)
	_art_box.item_rect_changed.connect(place)
	place.call_deferred()


## Where a spoken line sits, as a share of the screen's height: over the foot of the picture, under both faces.
func banner_centre() -> float:
	var foot := _art_box.get_global_rect().end.y - _screen.get_global_rect().position.y
	return (foot - _px(49.0)) / _screen.get_viewport_rect().size.y


static func layout() -> String:
	return BattleFigures.view()


## Puts the picture's edge at the foot of the art box and the two figures in it.
func place() -> void:
	if not is_instance_valid(_art_box) or not _art_box.is_inside_tree():
		return
	var bottom := _art_box.get_global_rect().end.y - _screen.get_global_rect().position.y
	_background.anchor_bottom = 0.0
	_background.offset_bottom = bottom
	_figures.offset_bottom = bottom
	var banner := _screen.get_node_or_null("CueBanner") as CueBanner
	if banner != null:
		banner.set_centre(banner_centre())
	var full := layout() == FULL
	var top := _px(FULL_TOP) if full else minf(_px(CHEST_UP_TOP), bottom * 0.4)
	var height := maxf(bottom - top - _px(FULL_HEAD_ROOM), 100.0) if full else _px(CHEST_UP_HEIGHT)
	var middles := [PLAYER_MIDDLE, OPPONENT_MIDDLE]
	for index in _portraits.size():
		var portrait := _portraits[index]
		(portrait as PlaceholderArt).keep_head = not full
		portrait.set_anchors_preset(Control.PRESET_TOP_LEFT)
		portrait.position = Vector2(_px(float(middles[index]) - FIGURE_WIDTH / 2.0), top + (_px(PLAYER_DROP) if index == 0 and not full else 0.0))
		portrait.size = Vector2(_px(FIGURE_WIDTH), height)


## The question being asked, the energy in words and the count of the piles, after every change.
func refresh(engine: BattleEngine, asks: bool) -> void:
	var question := str(engine.turn_question().get("text", ""))
	_question.text = question
	_question_box.visible = not question.is_empty() and not engine.state.is_over()
	var state := engine.state
	_table.custom_minimum_size.y = _px(LISTENERS if asks or _question_box.visible else HAND_LIFT)
	_energy_words.text = Text.say("city.energy", {"current": state.energy, "limit": state.energy_max})
	_deck_line.text = Text.say("battle.deck_hand_discard", {"deck": state.deck.size(), "hand": state.hand.size(), "discard": state.discard.size()})


## Lamps for the energy row (in place of the pips).
static func fill_energy(row: Control, energy: int, most: int) -> void:
	while row.get_child_count() > maxi(most, 1):
		var last := row.get_child(row.get_child_count() - 1)
		row.remove_child(last)
		last.queue_free()
	while row.get_child_count() < maxi(most, 1):
		row.add_child(CityLook.energy_mark(true))
	# One line of lamps, or two for a pool of more than six. At the Large text size five or six are drawn smaller, so they keep to one line.
	var share := 4.0 / most if _large() and most > 4 and most <= 6 else 1.0
	for each: Control in row.get_children():
		each.custom_minimum_size = Vector2.ONE * floorf(_px(CityEnergyMark.SIZE) * share)
	var mark := row.get_child(0) as Control
	row.custom_minimum_size.x = mini(row.get_child_count(), 4 if _large() and most > 6 else 6) * (mark.custom_minimum_size.x + _px(3.0))
	for index in row.get_child_count():
		(row.get_child(index) as CityEnergyMark).lit = index < energy


# --- the pieces ---------------------------------------------------------------------------------------------------------------------

func _dress_header(column: Control) -> void:
	var header := column.get_node("Header") as VBoxContainer
	var name := header.get_node("StageName") as Label
	var japanese := header.get_node("InfoRow/StageNameJP") as Label
	var turn := header.get_node("InfoRow/TurnLabel") as Label
	var plate := PanelContainer.new()
	plate.name = "TitlePlate"
	plate.add_theme_stylebox_override("panel", CityLook.quiet_box(8.0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(_px(10.0)))
	plate.add_child(row)
	header.add_child(plate)
	header.move_child(plate, 0)
	_move(name, row)
	_move(turn, row)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name.add_theme_font_override("font", CityLook.font("strong"))   # a room's name is long: the narrower face
	turn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	turn.add_theme_color_override("font_color", CityLook.colour("label"))
	name.add_theme_color_override("font_color", CityLook.colour("brief_ink"))
	for label: Label in [name, turn]:
		label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	japanese.get_parent().hide()   # its one other word, the Japanese accent, is on the city's signs
	header.add_theme_constant_override("separation", 0)


func _dress_figures(column: Control) -> void:
	var row := column.get_node("OpponentRow") as VBoxContainer
	_art_box = row.get_node("ArtBox")
	_art_box.custom_minimum_size.y = _px(ART_LARGE if _large() else ART_NORMAL)   # it takes the spare height; a short phone needs the room for the hand and its buttons
	_figures = Control.new()
	_figures.name = "CityFigures"
	_figures.clip_contents = true
	_figures.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(_figures)
	_screen.move_child(_figures, _background.get_index() + 1)
	_figures.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	for name: String in ["PlayerPortrait", "Portrait"]:
		var portrait := _art_box.get_node(name) as Control
		portrait.reparent(_figures, false)
		_portraits.append(portrait)
	# Who is opposite and what they are about to do, over the picture's top left.
	var details := row.get_node("Details") as VBoxContainer
	details.reparent(_art_box, false)
	details.set_anchors_preset(Control.PRESET_TOP_LEFT)
	details.size_flags_horizontal = Control.SIZE_FILL
	details.add_theme_constant_override("separation", int(_px(6.0)))
	details.custom_minimum_size.x = _px(246.0)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var who := details.get_node("OpponentName") as Label
	who.add_theme_stylebox_override("normal", CityLook.quiet_box(10.0))
	who.add_theme_font_override("font", CityLook.font("strong"))
	who.add_theme_color_override("font_color", CityLook.colour("brief_ink"))
	if layout() == FULL and not _large():
		# The whole player stands under the name: the opponent's move goes to their own side, over their head.
		details.custom_minimum_size.x = _px(FULL_NAME_WIDTH)
		var move := details.get_node("IntentRow") as HBoxContainer
		move.reparent(_art_box, false)
		move.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		move.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var upcoming := details.get_node("UpcomingIntentLabel") as Label
	upcoming.add_theme_stylebox_override("normal", CityLook.quiet_box(6.0))
	upcoming.add_theme_color_override("font_color", CityLook.colour("brief_ink"))


func _dress_question(column: VBoxContainer) -> void:
	_question_box = PanelContainer.new()
	_question_box.name = "QuestionBox"
	_question_box.add_theme_stylebox_override("panel", CityLook.quiet_box(9.0))
	_question = _small("", "brief_ink")
	_question.name = "QuestionText"
	_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_question.add_theme_font_override("font", CityLook.font("strong"))
	_question_box.add_child(_question)
	column.add_child(_question_box)
	column.move_child(_question_box, column.get_node("OpponentRow").get_index() + 1)
	var notice := column.get_node("RoomNotice") as Label
	column.move_child(notice, _question_box.get_index() + 1)
	notice.add_theme_stylebox_override("normal", CityLook.quiet_box(8.0))
	notice.add_theme_color_override("font_color", CityLook.colour("brief_ink"))


func _dress_status(column: VBoxContainer) -> void:
	var status := column.get_node("StatusRow") as HBoxContainer
	var energy := status.get_node("EnergyRow") as HFlowContainer
	energy.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	energy.add_theme_constant_override("h_separation", int(_px(3.0)))
	_energy_words = _small("", "brief_ink")
	_energy_words.name = "EnergyWords"
	status.add_child(_energy_words)
	status.move_child(_energy_words, energy.get_index() + 1)
	status.add_theme_constant_override("separation", int(_px(6.0 if _large() else 10.0)))
	(status.get_node("Spacer") as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for name: String in ["GuardLabel", "GaffeLabel"]:
		(status.get_node(name) as Label).add_theme_font_size_override("font_size", OfficeFrameStyles.px(12.5))
	_in_panel(status, "StatusPanel", 7.0)


## Inventory, Details, and End Turn (and Finish the Meeting while it can be pressed) in one row, two when they do not fit, with the piles
## counted above them.
func _dress_foot(column: VBoxContainer) -> void:
	_deck_line = _small("", "ink_on_dark")
	_deck_line.name = "DeckLine"
	if UiStyle.number("shape", "foot_plate") > 0.0:   # a patterned ground: the count of the piles needs a plate of its own
		_deck_line.add_theme_stylebox_override("normal", CityLook.quiet_box(3.0))
		_deck_line.add_theme_color_override("font_color", CityLook.colour("brief_ink"))
	_deck_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_deck_line)
	var foot := HFlowContainer.new()
	foot.name = "CityFoot"
	foot.add_theme_constant_override("h_separation", int(_px(8.0)))
	foot.add_theme_constant_override("v_separation", int(_px(8.0)))
	column.add_child(foot)
	var end_turn := column.get_node("EndTurnButton") as Button
	var finish := column.get_node("FinishMeetingButton") as Button
	for button: Button in [_screen.find_child("InventoryButton", true, false), _screen.find_child("DetailsButton", true, false), finish, end_turn]:
		_move(button, foot)
		var primary := button == end_turn
		button.set_meta("compact", false)
		CityLook.dress_button(button, primary, 14.0)
		button.size_flags_vertical = Control.SIZE_FILL
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_stretch_ratio = 1.6 if primary else 1.0
		button.custom_minimum_size = Vector2(0.0, _px(48.0))
		_narrow_sides(button)
	finish.visibility_changed.connect(_make_room_for_four.bind(finish))
	_wrap_words(finish, Text.say("battle.finish_meeting"))
	_wrap_words(end_turn, Text.say("battle.end_turn_hold", {"count": 3}))
	column.move_child(foot, -1)
	column.move_child(_deck_line, foot.get_index() - 1)


func _narrow_sides(button: Button) -> void:
	for state: String in ["normal", "hover", "focus", "pressed", "hover_pressed", "disabled"]:
		var box := (button.get_theme_stylebox(state) as CityBox).copy()
		box.content_margin_left = _px(FOOT_MARGIN)
		box.content_margin_right = _px(FOOT_MARGIN)
		button.add_theme_stylebox_override(state, box)


## Where the four buttons do not fit beside each other they stand in two rows: on a short phone the count of the piles (it is in Details too) and a little of
## the picture give their height to them, so End Turn stays on the screen.
func _make_room_for_four(finish: Button) -> void:
	var foot := finish.get_parent() as HFlowContainer
	var wide := 0.0
	for button: Control in foot.get_children():
		if button.visible:
			wide += button.get_combined_minimum_size().x + foot.get_theme_constant("h_separation")
	var two_rows := finish.visible and wide > foot.size.x
	_deck_line.visible = not two_rows
	_art_box.custom_minimum_size.y = _px(ART_TWO_ROWS if two_rows else (ART_LARGE if _large() else ART_NORMAL))


## "End turn · 3 energy left" on one line made the row, and with it the whole arena, wider than the screen at the Large text size, and so did
## Finish the meeting at any size (2027-01-01). Their words may take two lines now, and the button keeps the width two lines of `longest` need;
## when the four buttons do not fit beside each other, End Turn goes on a row of its own.
func _wrap_words(button: Button, longest: String) -> void:
	button.autowrap_mode = TextServer.AUTOWRAP_WORD
	var font := button.get_theme_font("font")
	var size := button.get_theme_font_size("font_size")
	var wide := WordFit.longest_word_width(longest, font, size)
	var two_lines := font.get_height(size) * 2.5
	while font.get_multiline_string_size(longest, HORIZONTAL_ALIGNMENT_CENTER, wide, size, -1, TextServer.BREAK_WORD_BOUND | TextServer.BREAK_MANDATORY).y > two_lines:
		wide += 8.0
	button.custom_minimum_size.x = wide + 2.0 * _px(FOOT_MARGIN) + 8.0


## Wraps a row of the column in a quiet panel, in its place.
func _in_panel(content: Control, panel_name: String, margin: float) -> void:
	var parent := content.get_parent()
	var place_now := content.get_index()
	var panel := PanelContainer.new()
	panel.name = panel_name
	panel.theme = CityLook.card_words()
	panel.add_theme_stylebox_override("panel", CityLook.quiet_box(margin))
	parent.add_child(panel)
	parent.move_child(panel, place_now)
	_move(content, panel)


## Moves a node and keeps the unique name the screen finds it by.
func _move(node: Node, to: Node) -> void:
	node.reparent(to, false)
	if node.scene_file_path.is_empty() and node.owner == null:
		return
	node.owner = _screen
	node.unique_name_in_owner = true


func _small(words: String, ink: String) -> Label:
	var label := Label.new()
	label.text = words
	label.theme_type_variation = &"SmallLabel"
	label.add_theme_font_size_override("font_size", OfficeFrameStyles.px(12.5))
	label.add_theme_color_override("font_color", CityLook.colour(ink))
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	return label


## Is the player reading at the Large text size?
static func _large() -> bool:
	return TextScale.factor(Layout.text_size_setting, DataDB.balance) > 1.05


static func _px(mockup: float) -> float:
	return LevelBriefingStyles.len_px(mockup)

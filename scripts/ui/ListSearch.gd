class_name ListSearch
extends VBoxContainer
## The search box above a list (2026-12-20): a touch-sized text field with a clear button, and a line saying "nothing matches".
## It narrows what a list shows and never rebuilds it: every row that can be searched carries the meta `search_text` (the words
## the player can see on it), a heading carries `search_heading`, and a card to hide with its empty grid carries `search_card`.
## The matching itself is ListFilter. Typing only changes `visible`; the tabs and chips a list already has keep working.

## The query changed (text as typed).
signal query_changed(query: String)
## A filter button was switched: the ids of all that are on now.
signal filters_changed(chosen: Array)

const TEXT_META := "search_text"
## On a row: the ids of the filters it belongs to (an Array). A row without it is never hidden by a filter button.
const FILTER_META := "search_filters"
const HEADING_META := "search_heading"
## On a container: the card (or other Control) to hide together with it when none of its rows match.
const CARD_META := "search_card"

var _box: LineEdit
var _clear: Button
var _empty: Label
var _targets: Array[Node] = []
var _filters: Array[String] = []


## `initial` is the text already typed (a list drawn again keeps it).
static func make(initial: String = "") -> ListSearch:
	var search := ListSearch.new()
	search.name = "ListSearch"
	search._build(initial)
	return search


func _build(initial: String) -> void:
	add_theme_constant_override("separation", 6)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	add_child(line)
	_box = LineEdit.new()
	_box.name = "SearchBox"
	_box.placeholder_text = Text.say("search.hint")
	_box.clear_button_enabled = false
	_box.custom_minimum_size = Vector2(0, 90)
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.text = initial
	_box.text_changed.connect(_on_text_changed)
	if not CityLook.active():
		# Paper with dark words, in place of the plain gray bar (2026-12-28).
		var look := OfficeFrameStyles.look()
		for state: String in ["normal", "focus"]:
			var plate := LevelBriefingStyles.tile_box(look, 4.0).duplicate() as StyleBox
			plate.content_margin_left = OfficeFrameStyles.len_px(10.0)
			if plate is StyleBoxFlat:
				(plate as StyleBoxFlat).border_color = look["ink"]
				(plate as StyleBoxFlat).set_border_width_all(3 if state == "normal" else 5)
			_box.add_theme_stylebox_override(state, plate)
		_box.add_theme_color_override("font_color", look["ink"])
		_box.add_theme_color_override("caret_color", look["ink"])
		_box.add_theme_color_override("font_placeholder_color", look["muted"])
	else:
		var box := CityLook.quiet_box(8.0)
		box.content_margin_left = OfficeFrameStyles.len_px(14.0)
		for state: String in ["normal", "focus"]:
			_box.add_theme_stylebox_override(state, box)
		_box.add_theme_color_override("font_color", CityLook.colour("brief_ink"))
		_box.add_theme_color_override("font_placeholder_color", CityLook.colour("brief_muted"))
	line.add_child(_box)
	_clear = Button.new()
	_clear.name = "SearchClear"
	_clear.text = Text.say("search.clear")
	_clear.custom_minimum_size = Vector2(160, 90)
	_clear.pressed.connect(clear)
	_clear.visible = not initial.is_empty()
	line.add_child(_clear)
	_empty = Label.new()
	_empty.name = "SearchEmpty"
	_empty.text = Text.say("search.none")
	_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty.visible = false
	add_child(_empty)


## Adds a row of on and off buttons under the box (2026-12-28, Cameron): `options` is [[id, words], ...], `chosen` the ids switched on. With
## several on, a row must belong to all of them.
func add_filters(options: Array, chosen: Array) -> void:
	var look := OfficeFrameStyles.look()
	var row := HFlowContainer.new()
	row.name = "Filters"
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 12)
	add_child(row)
	move_child(row, _empty.get_index())
	for option: Array in options:
		var id := str(option[0])
		var button := Button.new()
		button.name = "Filter_" + id
		button.text = str(option[1])
		button.toggle_mode = true
		button.button_pressed = chosen.has(id)
		if button.button_pressed:
			_filters.append(id)
		ConversationStyles.dress_button(button, look, button.button_pressed)
		button.autowrap_mode = TextServer.AUTOWRAP_OFF
		button.set_meta(UiKit.ONE_LINE_META, true)
		button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
		button.pressed.connect(Haptics.confirm)
		button.toggled.connect(_on_filter.bind(id, button, look))
		row.add_child(button)


func _on_filter(on: bool, id: String, button: Button, look: Dictionary) -> void:
	_filters.erase(id)
	if on:
		_filters.append(id)
	ConversationStyles.dress_button(button, look, on)
	apply()
	filters_changed.emit(_filters.duplicate())


func _passes_filters(row: Control) -> bool:
	if not row.has_meta(FILTER_META):
		return true
	var belongs: Array = row.get_meta(FILTER_META)
	return _filters.all(func(id: String) -> bool: return belongs.has(id))


func _enter_tree() -> void:
	# A panel that centres its column would move the list down each time a search shortens it (a tester's report, 2026-12-21).
	var node: Node = get_parent()
	while node != null and not (node is Overlay):
		node = node.get_parent()
	if node != null:
		(node as Overlay).pin_to_top.call_deferred()


## The lists to narrow: each container's children carry the meta described above. Applies the current text at once.
func bind(targets: Array[Node]) -> void:
	_targets = targets
	apply()


func query() -> String:
	return _box.text if _box != null else ""


## Sets the text as if typed.
func set_query(text: String) -> void:
	_box.text = text
	_on_text_changed(text)


func clear() -> void:
	set_query("")
	_box.grab_focus()


func _on_text_changed(text: String) -> void:
	_clear.visible = not text.is_empty()
	apply()
	query_changed.emit(text)


## Shows the rows that match, hides the rest, hides a heading whose rows are all hidden, and shows "nothing matches" when no row is left.
## Safe to call again after rows were replaced.
func apply() -> void:
	var text := query()
	var whole := text.is_empty() and _filters.is_empty()
	var any_row := false
	var any_shown := false
	for target: Node in _targets:
		if not is_instance_valid(target):
			continue
		var shown_here := 0
		var heading: Control = null
		var heading_shown := 0
		for child: Node in target.get_children():
			var control := child as Control
			if control == null:
				continue
			if control.has_meta(HEADING_META):
				if heading != null:
					heading.visible = whole or heading_shown > 0
				heading = control
				heading_shown = 0
			elif control.has_meta(TEXT_META):
				any_row = true
				var hit := ListFilter.matches(str(control.get_meta(TEXT_META)), text) and _passes_filters(control)
				control.visible = hit
				if hit:
					shown_here += 1
					heading_shown += 1
					any_shown = true
		if heading != null:
			heading.visible = whole or heading_shown > 0
		if target.has_meta(CARD_META):
			var card := target.get_meta(CARD_META) as Control
			if is_instance_valid(card):
				card.visible = whole or shown_here > 0
	_empty.visible = not whole and any_row and not any_shown

class_name UiKit
extends RefCounted
## The small pieces every panel is built from, made one way.
##
## The Office's shops, the inventory and the new-game screens all build the
## same three things: a wrapped line of text, a heading, and a button that
## either does something or shows the rules' reason it cannot. Kept here so
## a change to how one looks (a bigger touch target, say) is one edit.

## Wide enough to wrap inside an Overlay's content column.
const LINE_WIDTH := 760.0

## Set on a Label (set_meta) that must stay on one line: wrap_all leaves it alone.
const ONE_LINE_META := "one_line"


## A line that wraps rather than running off the screen.
## A row's Japanese name, or "" when the workbook has none (a blank cell is JSON null, and str(null)
## is the word "<null>"): callers show the Japanese accent only when this is not empty.
static func jp(row: Dictionary, key: String = "name_jp") -> String:
	var value: Variant = row.get(key)
	return "" if value == null else str(value)


static func line(text: String, variation: String = "") -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(LINE_WIDTH, 0)
	if not variation.is_empty():
		label.theme_type_variation = variation
	return label


static func heading(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = "HeaderLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(LINE_WIDTH, 0)
	return label


## Makes every label and button under `root` wrap its text instead of
## running off the edge of the screen (2026-10-14). A label inside a row
## (HBoxContainer) is told to take the row's spare width so it wraps there
## rather than collapsing; one in a column already has the column's width.
## Safe to call on rows built by any screen; text that already fits is not
## changed in any way.
static func wrap_all(root: Node) -> void:
	for node in root.find_children("*", "Control", true, false):
		# A card draws its own text to fit its own boxes; wrapping those
		# labels pushed a card's name out of its one-line bar.
		if _inside_card(node, root):
			continue
		# A label that must stay on one line (a value chip) says so, and is left alone (P13, 2026-11-20).
		if node.has_meta(ONE_LINE_META):
			continue
		if node is Label:
			var label := node as Label
			if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
				label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if label.get_parent() is HBoxContainer:
				label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		elif node is Button:
			var button := node as Button
			if button.autowrap_mode == TextServer.AUTOWRAP_OFF:
				button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# The row itself, when it is a bare label or button (one that must stay on one line says so too).
	if root.has_meta(ONE_LINE_META):
		return
	if root is Label and (root as Label).autowrap_mode == TextServer.AUTOWRAP_OFF:
		(root as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elif root is Button and (root as Button).autowrap_mode == TextServer.AUTOWRAP_OFF:
		(root as Button).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## True when `node` is part of a CardView or CardBackView below `root`.
static func _inside_card(node: Node, root: Node) -> bool:
	var parent := node.get_parent()
	while parent != null and parent != root:
		if parent is CardView or parent is CardBackView:
			return true
		parent = parent.get_parent()
	return false


## A button that says `ok_text` and calls `on_press` — or, when `refusal` is
## not empty, shows that reason greyed out and does nothing. Every shop row
## has this shape, and the refusal is always the rules' own words.
## With `keep_words`, a refused button still says what it was, with the reason on a second line (an event choice or a
## person to hand a job to has nothing else on screen to say which it is: two refused choices both read "The campaign fund
## cannot cover it." in a tester's report, 2026-12-02).
static func action_button(ok_text: String, refusal: String, on_press: Callable,
		height: float = 90.0, keep_words: bool = false) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, height)
	button.text = ok_text if refusal.is_empty() else (ok_text + "\n" + refusal if keep_words else refusal)
	button.disabled = not refusal.is_empty()
	if refusal.is_empty():
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(on_press)
	return button


## Keeps a button that says yes to something the player cannot take back from being pressed for the Balance "Commit: Hold Seconds"
## (2026-12-30, Cameron: the same pause as Continue on an opening scene). `held` is what it says meanwhile, "One moment…" unless given;
## then it says what it said before, or `after`. Only the button is captured. A button given other words, disabled for a reason of its
## own, or held again in the meantime is left alone (its own `hold` number says so). Tests and bots skip it (COP_NO_CONTINUE_DELAY).
static func hold_commit(button: Button, held: String = "", after: String = "") -> void:
	var words := after if not after.is_empty() else button.text
	var mine := int(button.get_meta("hold", 0)) + 1
	button.set_meta("hold", mine)
	var seconds := Levers.num("commit_hold_seconds")
	if button.disabled or seconds <= 0.0 or OS.has_environment("COP_NO_CONTINUE_DELAY"):
		button.text = words
		return
	button.disabled = true
	button.text = held if not held.is_empty() else Text.say("outcome.hold_hint")
	# The id and not the button: a button gone before the wait is over is an error in Godot's eyes (a tester's report, 2027-01-02).
	var id := button.get_instance_id()
	button.get_tree().create_timer(seconds).timeout.connect(func() -> void:
		var held_button := instance_from_id(id) as Button
		if held_button != null and int(held_button.get_meta("hold", 0)) == mine:
			held_button.disabled = false
			held_button.text = words)


## Forgets a hold in progress: whatever the caller sets the button to next stands.
static func release_hold(button: Button) -> void:
	button.set_meta("hold", int(button.get_meta("hold", 0)) + 1)


## An action button in the staff page's one shape (Cameron, 2026-12-23, option B): the action's name on the first line and, under it
## in smaller muted type, what it costs and gives. A button that cannot be pressed keeps its name and says why on the second line.
## The dressing (OfficeScreen._dress_profile_button) colours both lines with the button's own colours.
static func effect_button(title: String, effect: String, refusal: String, on_press: Callable, height: float = 120.0) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, height)
	button.disabled = not refusal.is_empty()
	button.set_meta("two_line", true)
	var column := VBoxContainer.new()
	column.name = "TwoLines"
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 2)
	var first := Label.new()
	first.name = "Title"
	first.text = title
	first.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	first.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(first)
	var second := Label.new()
	second.name = "Effect"
	second.text = effect if refusal.is_empty() else refusal
	second.theme_type_variation = &"SmallLabel"
	second.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	second.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	second.modulate = Color(1, 1, 1, 0.8)
	second.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(second)
	button.add_child(column)
	if refusal.is_empty():
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(on_press)
	return button


## A column with no gap to speak of — a row's title, its details and its
## button, read as one thing.
static func tight_column() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10 if CityLook.active() else 2)   # a city's edges glow or stand out: words keep clear of them
	return box


## A thin gold line between two blocks of a list or panel; the same gold as
## the cue banner's edges.
static func gold_rule(thickness: float = 3.0) -> ColorRect:
	var rule := ColorRect.new()
	rule.name = "GoldRule"
	rule.color = CueBanner.EDGE_COLOUR
	rule.custom_minimum_size = Vector2(0.0, thickness)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return rule

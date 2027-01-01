class_name Overlay
extends PanelContainer
## A panel that covers the screen, with three ways out of it.
##
## Being stuck on a screen with no exit is the worst thing a UI can do, and
## it has happened here once already — the battle's details panel shipped
## without a close button and a playtest found it immediately. So the way out
## is built into the thing rather than remembered at each call site:
##
##   its own Back button
##   the escape key
##   tapping the dimmed area around the content
##
## The content scrolls, because a long card or a long list must never push
## the Back button off the bottom of the screen and recreate the trap.
##
## A panel that genuinely should not be dismissed by accident — the one that
## says a stage is over — sets `dismissable` to false and keeps only its own
## button.

## `closed` fires however the panel shuts — Back, escape, a tap outside, or
## confirm. Its listener is the Office's first-run New Game screen, which
## must still leave the player as somebody if they back out of choosing.
## Same rule as EventBus: a signal exists only while something listens.
signal closed

## Emitted when the player presses the confirm button, where one was asked
## for. A panel that leads somewhere — a briefing before a level — needs a
## way to say YES as well as a way to back out, and "Back" cannot be both.
signal confirmed

## False for a panel the player must acknowledge rather than wave away.
@export var dismissable := true

## Whether the Back button shows. Off for a panel whose only ways forward are
## its own buttons — Rhetoric Training's card offer, which must end in
## Learn it (or Pass, while passes remain), never in simply backing out.
@export var show_back := true

## True for a panel whose content starts at the top of the screen instead of
## being centred up and down (the staff profile, 2026-10-28).
@export var top_aligned := false

## The screen behind has to be covered, not tinted: this sits over a portrait
## and a heading, and a half-transparent panel makes both unreadable.
##
## Fully opaque. It was 0.94, which sounds like nothing — but six per cent of
## light text on a near-black panel is still perfectly readable, and a
## screenshot showed the Office's headings ghosting through every shop.
const BACKDROP := Color(0.07, 0.08, 0.11, 1.0)

## Where every popup draws: above the hand's raised and selected cards (z 2 to 4, and 20 while one is held),
## below the cue banner (z 50). A raised card used to show through a popup (Cameron's playtest, 2026-11-19).
const POPUP_Z := 10

var _body: VBoxContainer
## Width of the content column: the 1080 base width less 40 px margins.
const COLUMN_WIDTH := 1000.0
## The panel's margin on every side, in pixels.
const PANEL_MARGIN := 40

var _title: Label
var _back: Button
var _confirm: Button
## The foot: Back on the left and Confirm on the right (one way back, 2026-12-28, Cameron; Confirm used to sit above Back), pinned to the bottom of the panel and outside the scrolling column, so a long list can never carry the
## way out off the screen (a tester's report, 2026-11-28: the Levels list is thousands of pixels long and Back was at its end). The
## spacer at the end of the column keeps the last rows clear of the foot.
var _foot: PanelContainer
var _foot_column: HBoxContainer
var _foot_plate: StyleBoxFlat
## The panel's own box, kept so the Office frame can recolour it and give it back (P13, 2026-11-20).
var _backdrop: StyleBoxFlat
## The Office frame being shown (open_frame), or null. While it is up the plain column is hidden.
var _frame: OfficeScreenFrame
## The theme the panel carried before a frame took over (the plates behind labels), put back afterwards.
var _plain_theme: Theme
## The holder of the pop-up card being shown (open_card), or null.
var _card_host: Control
var _card: PopupCard

## Where a press outside the content began, or null. A tap outside closes
## the panel on the finger lifting, not landing, so a drag that starts in the
## margin scrolls instead of shutting it.
var _outside_press: Variant = null


func _ready() -> void:
	# Anchors AND offsets. Anchors alone keep whatever rectangle the node
	# already has, which is fine for a panel placed in a scene (it arrives
	# full-screen) but leaves one built in code at 0 x 0 — its content then
	# sits outside a zero-size scroll area, drawn but unclickable. Found by
	# the inventory click test, 2026-09-25.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = POPUP_Z
	hide()
	_build()
	get_viewport().size_changed.connect(_update_foot)


func _build() -> void:
	if _body != null:
		return

	var box := StyleBoxFlat.new()
	box.bg_color = BACKDROP
	_backdrop = box
	add_theme_stylebox_override("panel", box)
	# The scrolling-screen picture goes behind the content (Cameron, 2026-11-13).
	BaseImage.install_behind_panel(self)

	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, PANEL_MARGIN)
	add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	margin.add_child(scroll)

	# The foot sits over the bottom of the margin (a Container puts a SHRINK_END child at its own height against the bottom edge);
	# its plate is the panel's backdrop so rows scrolling beneath it do not show through.
	_foot = PanelContainer.new()
	_foot.name = "Foot"
	_foot.size_flags_vertical = Control.SIZE_SHRINK_END
	_foot.size_flags_horizontal = Control.SIZE_FILL
	_foot_plate = StyleBoxFlat.new()
	_foot_plate.bg_color = BACKDROP
	_foot_plate.content_margin_top = 14.0
	_foot.add_theme_stylebox_override("panel", _foot_plate)
	add_child(_foot)   # a child of the panel, not of the margin: the margin's own bottom edge is what keeps the list clear of it
	_foot_column = HBoxContainer.new()
	_foot_column.name = "FootColumn"
	_foot_column.add_theme_constant_override("separation", 14)
	_foot_column.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN   # _update_foot centres it on the screen
	_foot_column.custom_minimum_size = Vector2(COLUMN_WIDTH, 0)
	_foot.add_child(_foot_column)
	_foot_column.minimum_size_changed.connect(_update_foot.call_deferred)
	DragScroll.attach(scroll)
	# The panel's area changes while it is open (a phone's keyboard shrinks the window): a pinned column is pinned again, so it
	# never drifts to the middle (a tester's report, 2026-12-21: typing in the level search pushed the whole list down).
	scroll.resized.connect(_repin)
	# Text wraps; nothing in a panel should ever need a sideways scroll.
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.visibility_changed.connect(_update_foot)   # the foot follows the plain column: gone while a frame or a card is showing

	var centre := CenterContainer.new()
	centre.name = "Centre"
	centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centre.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(centre)

	_body = VBoxContainer.new()
	_body.name = "Column"
	_body.add_theme_constant_override("separation", 18)
	# A definite width, so wrapped text has something to wrap against. The
	# screen is never narrower than the 1080 base width, minus the 40 px
	# margins either side.
	_body.custom_minimum_size = Vector2(COLUMN_WIDTH, 0)
	centre.add_child(_body)

	_title = Label.new()
	_title.name = "Heading"
	_title.theme_type_variation = "HeaderLabel"
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(_title)

	_back = Button.new()
	_back.name = "Back"
	_back.text = Text.say("ui.back")
	_back.custom_minimum_size = Vector2(0, 110)
	_back.pressed.connect(Haptics.confirm)
	_back.pressed.connect(go_back)
	# Parented straight away. A panel that is built and never opened (most of
	# the Office's, most visits) used to leave these two buttons floating
	# outside the tree, and nothing ever freed them: about 6 objects and
	# 0.4 MB of text-layout memory per Office load (stress test, 2026-10-14).
	_foot_column.add_child(_back)

	# Hidden unless a caller asks for it. It takes the rest of the row, to the right of Back, as on every framed page.
	_confirm = Button.new()
	_confirm.name = "Confirm"
	_confirm.custom_minimum_size = Vector2(0, 110)
	_confirm.hide()
	_confirm.pressed.connect(Haptics.confirm)
	_confirm.pressed.connect(_on_confirmed)
	_foot_column.add_child(_confirm)
	_back.visibility_changed.connect(_update_foot)
	_confirm.visibility_changed.connect(_update_foot)


## Opens it with a heading and a list of nodes to show between the heading
## and the Back button. Anything shown before is cleared.
##
## `back_text` relabels the way out for a panel where "Back" reads wrongly —
## an item pop-up closes rather than goes back. Blank keeps "Back".
##
## `confirm_enabled` false shows the confirm button greyed out, its text saying
## why it cannot be pressed (an item that needs hours there are none of).
func open(heading: String, rows: Array[Control], confirm_text: String = "",
		back_text: String = "", confirm_enabled: bool = true) -> void:
	_build()
	_leave_frame()
	_title.text = heading
	# A panel with no heading (the staff profile) shows no empty bar.
	_title.visible = not heading.is_empty()
	_back.text = back_text if not back_text.is_empty() else Text.say("ui.back")

	for child in _body.get_children():
		if child != _title:
			_body.remove_child(child)
			child.queue_free()

	for row: Control in rows:
		_body.add_child(row)
		UiKit.wrap_all(row)

	UiKit.release_hold(_confirm)
	_confirm.text = confirm_text
	_confirm.disabled = not confirm_enabled
	_confirm.visible = not confirm_text.is_empty()
	_back.visible = show_back
	_dress_foot()
	_update_foot()

	show()
	# Filling the scroll area's height is what pins the content to the top: the
	# centring container has no room left to centre it in.
	_body.custom_minimum_size.y = 0.0
	if top_aligned:
		_pin_to_top.call_deferred()


## The same Back and main button as a framed page's bar (one way back, 2026-12-28): Back is narrow and outlined at the left, the main
## button takes the rest of the row and wraps a long label. Done at every opening, because a card or a frame dresses them its own way.
func _dress_foot() -> void:
	var look := OfficeFrameStyles.look()
	_foot_column.move_child(_back, 0)
	OfficeFrameStyles.dress_back(_back, look)
	PopupCardStyles.undress(_confirm)
	LevelBriefingStyles.dress_button(_confirm, look, true, not _confirm.disabled)
	_confirm.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	_confirm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Opens it as an Office screen on the shared frame (P13, 2026-11-20). The frame takes the whole panel, and this
## panel's own Back button moves into the bar at its foot, so Back, the escape key and the way
## out are exactly what they were. Opening anything else with `open` puts the plain column and Back back.
func open_frame(frame: OfficeScreenFrame) -> void:
	_build()
	# Drawn again while it is on screen, as the same screen (same title and tab): the player keeps their place instead of being thrown
	# to the top (a tester's report, 2026-11-29). A screen opened afresh, or on another tab, starts at the top.
	var keep_scroll := 0
	if visible and _frame != null and _frame.identity() == frame.identity():
		keep_scroll = _frame.scroll_value()
	_leave_frame()
	var margin := get_node("Margin") as Control
	margin.hide()
	_backdrop.bg_color = OfficeFrameStyles.look()["ground"]
	var picture := get_node_or_null("BaseImage") as Control
	if picture != null:
		picture.hide()
	# The plates that BaseImage puts behind every label would show as dark blocks on a card.
	_plain_theme = theme
	theme = null
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.attach_back(_back, show_back)
	_frame = frame
	show()
	if keep_scroll > 0:
		frame.restore_scroll(keep_scroll)


## Opens it as a pop-up card (P14, 2026-11-20): the room stays visible behind a scrim, and one card carries a kind tag, a title,
## a body and a foot. `config` is PopupCard.setup's. The Back and Confirm buttons of this panel are lent to the card's foot, so
## the way out (Back, the escape key, a tap outside while `dismissable`) and the `confirmed` signal are exactly what they were.
func open_card(config: Dictionary, confirm_text: String = "", back_text: String = "", confirm_enabled: bool = true) -> void:
	_build()
	_leave_frame()
	(get_node("Margin") as Control).hide()
	_backdrop.bg_color = PopupCardStyles.scrim()
	var picture := get_node_or_null("BaseImage") as Control
	if picture != null:
		picture.hide()
	_plain_theme = theme
	theme = null
	_card_host = MarginContainer.new()
	_card_host.name = "CardHost"
	_card_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		_card_host.add_theme_constant_override("margin_" + side, int(PopupCard.CARD_MARGIN))
	_card = PopupCard.new()
	_card.setup(config)
	_card.size_flags_vertical = Control.SIZE_SHRINK_END if bool(config.get("bottom", false)) else Control.SIZE_SHRINK_CENTER
	_card_host.add_child(_card)
	add_child(_card_host)
	UiKit.release_hold(_confirm)
	_confirm.text = confirm_text
	_confirm.disabled = not confirm_enabled
	_confirm.visible = not confirm_text.is_empty()
	if _confirm.visible:
		_card.lend(_confirm, true)
	_back.text = back_text if not back_text.is_empty() else Text.say("ui.back")
	_back.visible = show_back
	if show_back:
		_card.lend(_back, false)
	show()


## A short question as a card over the room (2026-12-28, Cameron: Fire, New game, Abandon, and the like were a few lines on an empty page).
## `yes` runs once if the player confirms. An earlier question the player backed out of is forgotten, so its answer can never run too.
func ask(title: String, lines: Array[Control], yes_text: String, yes: Callable) -> void:
	for connection: Dictionary in confirmed.get_connections():
		confirmed.disconnect(connection["callable"])
	confirmed.connect(yes, CONNECT_ONE_SHOT)
	open_card({"title": title, "body": lines}, yes_text)
	UiKit.hold_commit(_confirm)   # yes waits a moment, so a second tap in the same place cannot answer the question (2026-12-30, Cameron)


## The card's yes waits a moment before it can be pressed (UiKit.hold_commit): for a card that comes up by itself.
func hold_confirm() -> void:
	UiKit.hold_commit(_confirm)


## True while a pop-up card is showing.
func has_card() -> bool:
	return _card_host != null


## Takes the frame or the card down and gives the plain column its Back button, backdrop and theme again.
func _leave_frame() -> void:
	if _card_host != null:
		for lent: Button in [_confirm, _back]:
			if lent.get_parent() != null and lent.get_parent() != _foot_column:
				lent.get_parent().remove_child(lent)
				_foot_column.add_child(lent)
			PopupCardStyles.undress(lent)
		remove_child(_card_host)
		_card_host.queue_free()
		_card_host = null
		_card = null
		(get_node("Margin") as Control).show()
		_backdrop.bg_color = BACKDROP
		theme = _plain_theme
		var shown := get_node_or_null("BaseImage") as Control
		if shown != null:
			shown.show()
		return
	if _frame == null:
		return
	if _back.get_parent() != _foot_column:
		_back.get_parent().remove_child(_back)
		_foot_column.add_child(_back)
	OfficeFrameStyles.undress_back(_back)
	remove_child(_frame)
	_frame.queue_free()
	_frame = null
	(get_node("Margin") as Control).show()
	_backdrop.bg_color = BACKDROP
	theme = _plain_theme
	var picture := get_node_or_null("BaseImage") as Control
	if picture != null:
		picture.show()


## Paints the plain column's backdrop in `colour` with no scrolling-screen picture behind it (the Codex reader's dim ground, P18).
## Lasts until another panel kind is opened on this Overlay; call it after `open`.
func set_ground(colour: Color) -> void:
	_build()
	_backdrop.bg_color = colour
	var picture := get_node_or_null("BaseImage") as Control
	if picture != null:
		picture.hide()


## True while an Office frame is showing.
func has_frame() -> bool:
	return _frame != null


## The Office frame being shown, or null.
func current_frame() -> OfficeScreenFrame:
	return _frame


## Keeps the column at the top of the panel, whatever it holds (a list that shrinks as it is searched must not re-centre).
func pin_to_top() -> void:
	top_aligned = true
	_pin_to_top()


func _repin() -> void:
	if top_aligned:
		_pin_to_top()


func _pin_to_top() -> void:
	var scroll := _body.get_parent().get_parent() as ScrollContainer
	if scroll != null and visible:
		_body.custom_minimum_size.y = scroll.size.y


func _on_confirmed() -> void:
	# Out of the way first, so the screen it leads to is not built underneath
	# a panel that is still covering it.
	close()
	confirmed.emit()


## What Back does: a page with a step inside it goes back that step, any other closes.
func go_back() -> void:
	if visible and _frame != null and _frame.on_back.is_valid():
		_frame.on_back.call()
		return
	close()


func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()


## The content's own rectangle, so a caller can tell a tap on the dimmed
## surround from a tap on the panel itself.
func content_rect() -> Rect2:
	if _card != null:
		return _card.get_global_rect()
	if _frame != null:
		return _frame.get_global_rect()
	if _body == null:
		return Rect2()
	# The foot is part of the panel too: a tap on Confirm or Back is not a tap outside it.
	return _body.get_global_rect().merge(_foot.get_global_rect()) if _foot != null and _foot.visible else _body.get_global_rect()


## The plate behind the buttons at a panel's foot. It matches the plates behind the labels (paper in Woodblock, dark in the others), so the
## foot reads as part of the screen. The arena's Details page uses it too.
static func foot_plate() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	var plate := UiStyle.plate_colour()
	box.bg_color = Color(plate.r, plate.g, plate.b, 0.94)
	return box


## The foot shows only on the plain column and only while it holds a visible button. The list's own bottom margin is raised by the foot's
## height, so the scroll area ends where the foot begins: a row scrolled to the bottom edge is fully visible, not under the foot.
func _update_foot() -> void:
	if _foot == null:
		return
	var margin := get_node_or_null("Margin") as MarginContainer
	var plain := margin != null and margin.visible and _card_host == null and _frame == null
	var any := plain and ((_confirm != null and _confirm.visible) or (_back != null and _back.visible))
	_foot_plate.bg_color = foot_plate().bg_color
	# Centred on the screen, not on the panel: a list's scroll bar makes the panel wider than the screen, and Back stood 18 px too far right.
	if is_inside_tree():
		_foot_plate.content_margin_left = maxf(0.0, (get_viewport_rect().size.x - COLUMN_WIDTH) / 2.0)
	# As far from the bottom edge as a framed page's bar, and clear of a phone's own bar.
	_foot_plate.content_margin_bottom = float(SafeArea.margin_for(PANEL_MARGIN, float(Layout.insets["bottom"])))
	_foot.visible = any
	if margin != null:
		Layout.set_designed_margin(margin, "bottom", int(ceilf(_foot.get_combined_minimum_size().y)) + 14 if any else PANEL_MARGIN)


func _input(event: InputEvent) -> void:
	if not visible or not dismissable:
		return

	# An Overlay can open on top of another one that stays open underneath it
	# (Rhetoric Training's own card-offer popup, opened "on top of the
	# training list, which stays open underneath" — _on_see_card()'s own
	# comment). Without this check, the UNDERLYING panel's own _input() still
	# fires for a tap aimed at the one on top: Godot delivers _input() to
	# every node that overrides it, in sibling order, regardless of which one
	# is actually drawn on top, so a tap the top panel's own Confirm button
	# would have happily accepted could land outside the covered panel's own
	# (smaller, unrelated) content_rect() and silently close IT instead —
	# `get_viewport().set_input_as_handled()` then stops the event before the
	# top panel, or its Button, ever sees it. Found 2026-10-04: a real click
	# on Rhetoric Training's "Learn it" button did exactly this and silently
	# closed the training list behind it, with nothing paid or granted.
	var parent := get_parent()
	if parent != null:
		for i in range(get_index() + 1, parent.get_child_count()):
			var sibling := parent.get_child(i)
			if sibling is Overlay and (sibling as Overlay).visible:
				return

	if event.is_action_pressed("ui_cancel"):
		go_back()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var where := (event as InputEventMouseButton).position
		if (event as InputEventMouseButton).pressed:
			_outside_press = where if not content_rect().has_point(where) else null
		elif is_tap_outside(_outside_press, where, content_rect()):
			_outside_press = null
			close()
			get_viewport().set_input_as_handled()


## True when a press at `pressed_at` (null if it began inside) and a release
## at `released_at` make one tap outside `content`, rather than a drag.
static func is_tap_outside(pressed_at: Variant, released_at: Vector2, content: Rect2) -> bool:
	return pressed_at is Vector2 and not content.has_point(released_at) \
		and (pressed_at as Vector2).distance_to(released_at) < DragScroll.DRAG_START

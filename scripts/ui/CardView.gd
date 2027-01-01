class_name CardView
extends Button
## One card in the player's hand, using the front frame assigned to its suit.
##
## The frame is a single 1429x2000 PNG with the furniture already drawn on
## it: a cost disc top left, a name bar beside it, a window where the art
## will go, and a box across the lower third for the text. Nothing here
## draws any of that — it positions labels over the regions the artwork
## already has, as fractions of the card, so the layout holds at whatever
## size the hand row gives it.
##
## THE REGIONS were measured off the PNG rather than guessed, and they are
## the only numbers in this file that matter. 
##
## It is a Button so that tapping, keyboard focus and the disabled look all
## come for free. Tapping opens the card rather than playing it, so a
## mis-tap never costs a turn — the zoom carries the Play button.
##
## DRAG TO PLAY. Pulling a playable card upwards lifts it off the hand; let
## go once it has risen PLAY_LIFT pixels and it is played, with no zoom in
## between. Let go sooner and it drops back. A sideways drag is the hand
## scrolling (DragScroll), and never lifts a card.

## The player tapped this card.
signal chosen(card_id: String)

## The player dragged this card up far enough and let go: play it.
signal flung(card_id: String)

## Picked up (lifted off the hand) and put back down without playing.
signal lifted(card_id: String)
signal dropped(card_id: String)

## Tapped once and waiting for a second tap or Read (BattleScreen).
var selected := false:
	set(value):
		var changed := selected != value
		selected = value
		_update_tag()
		if changed and _name_label != null:
			_fit_name_label()
		if not _lifting:
			self_modulate = PICK_TINT if picked else (SELECT_TINT if value else Color.WHITE)

## Chosen as a card to discard for another card (BattleScreen's pick step).
var picked := false:
	set(value):
		picked = value
		_update_tag()
		if not _lifting:
			self_modulate = PICK_TINT if value else (SELECT_TINT if selected else Color.WHITE)

## The "Read" tag shown in the lower part of a selected card's text box:
## tap the card again to open it.
var _read_tag: Label = null

const SELECT_TINT := Color(1.0, 0.92, 0.6)
const PICK_TINT := Color(1.0, 0.62, 0.62)

## How far up a press must move before the card lifts. The card then follows the finger from that point
## (so it never jumps when the lift begins).
const LIFT_START := 30.0
## The least a card must travel before letting go plays it, whatever the line below says.
const PLAY_LIFT := 220.0
## Where a held card plays, when nothing says otherwise (a card shown outside a battle): letting go plays it
## once its bottom edge has risen to this fraction of the screen height from the top (0.5 = halfway up the
## screen, Cameron, 2026-11-18).
const PLAY_SCREEN_FRACTION := 0.5

## The tint a lifted card takes once letting go would play it.
const READY_TINT := Color(1.0, 0.93, 0.6)

## The party-colour halo (P9): it starts to show once the drag is this fraction of the way to PLAY_LIFT and
## is at full strength when letting go would play the card, as a nudge that the card is being activated.
const HALO_START := 0.5
const HALO_GLOW := 40
## The halo never starts fainter than this, so its first appearance is plain to see.
const HALO_MIN_ALPHA := 0.45

const CARD_FONT: FontFile = preload("res://assets/fonts/AntakaBrushDisplay-Regular.ttf")

## Every card without its own drawn art shows this ONE picture, rather than
## ArtLoader's usual per-ID coloured square — Cameron, 2026-09-24: a card
## game's hand should look like a set even before the art is finished, so
## undrawn cards share a single placeholder image instead of each getting
## its own colour. A card WITH real art still shows that real art; this is
## only the backup for the ones that don't have any yet.
const PLACEHOLDER_CARD_ART: Texture2D = preload("res://assets/cards/card_temporary_image.png")

## Canonical suit-to-front-template mapping from data/suits.json. Paths, not
## preloads (2026-10-11): preloading put all six full-size frames in memory
## the moment any card script was first seen, though a screen usually shows
## two or three suits. frame_for() loads a frame the first time a card of
## that suit is drawn; Godot keeps it cached from then on.
## The picture for each suit lives in data/art.json ("card_frames").
static func frame_path(side: String, suit: String) -> String:
	var frames: Dictionary = DataDB.art.get("card_frames", {})
	var table: Dictionary = frames.get(side, {})
	return str(table.get(suit, table.get(str(frames.get("fallback_suit", "")), "")))

## The title plate's top and height (fractions of the card height) for a suit:
## each frame paints its plate a little differently, so the title is centered in
## the plate the suit actually has (data/art.json "card_frames" -> "name_box").
static func name_box_for(suit: String) -> Vector2:
	var frames: Dictionary = DataDB.art.get("card_frames", {})
	var boxes: Dictionary = frames.get("name_box", {})
	var entry: Variant = boxes.get(suit, boxes.get(str(frames.get("fallback_suit", ""))))
	if entry is Array and (entry as Array).size() >= 2:
		return Vector2(float((entry as Array)[0]), float((entry as Array)[1]))
	return Vector2(NAME_RECT.position.y, NAME_RECT.size.y)


## The front frame for a suit, loaded the first time it is needed and then
## held, so a suit that leaves the hand is not reloaded when it comes back.
static var _frames: Dictionary = {}
static func frame_for(suit: String) -> Texture2D:
	var path := frame_path("front", suit)
	if not _frames.has(path):
		_frames[path] = load(path)
	return _frames[path]


## The frame's own proportions, so the card is never stretched.
const ASPECT := 1429.0 / 2000.0
const HEIGHT := 470.0
const WIDTH := HEIGHT * ASPECT

## Where things sit on the frame, as fractions of its width and height.
## The cost disc is a transparent HOLE in the frame, not a white circle:
## the artwork leaves it for the game to fill. Measured off the PNG.
const COST_RECT := Rect2(0.0588, 0.0330, 0.0980, 0.0705)
const COST_LABEL_LIFT := 0.008
const NAME_RECT := Rect2(0.215, 0.032, 0.655, 0.056)
const NAME_FONT_SIZE := 26
const NAME_FONT_SIZE_MIN := 14
## How far the title's letters sit above the centre of their line box, as a
## fraction of the font size (measured on rendered cards, 2026-10-31).
const TITLE_INK_BIAS := 0.09

## Where the art sits, measured from every front template's OWN transparent
## window (tools/measure at the time was a one-off script over each PNG's
## alpha channel, not kept) rather than one of them — the six frames do not
## all cut their window in quite the same place (front_sumo's top edge alone
## is 0.04 lower than front_ninja's). This is the UNION of all six, plus a
## small bleed past that: the art is drawn a little BIGGER than any single
## frame's own window, so it runs a few pixels under that frame's opaque
## border instead of stopping short of it. Layered under the frame (see
## _build()'s add_child order below), the overflow is invisible; falling
## short would show whatever is behind the card instead — which is how a
## visible dark gap between the art and the border was reported, 2026-09-27.
const ART_RECT := Rect2(0.106, 0.144, 0.787, 0.470)

const TEXT_RECT := Rect2(0.128, 0.700, 0.744, 0.175)
const EFFECT_FONT_SIZE := 23
const EFFECT_FONT_SIZE_MIN := 12



## A label on a card face keeps no plate behind it. A panel built on Overlay (or the
## battle's card zoom) carries BaseImage.plate_theme(), whose dark translucent "normal"
## box for every Label reaches every descendant; on a cream card that put dark ink on a
## dark plate (Rhetoric Training, the card View and the zoom; design review 2026-11-17).
## An override on the label itself beats the inherited theme.
static func no_plate(label: Label) -> void:
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())


## Ink on a cream box wants to be dark, not the theme's pale text.
const INK := Color(0.16, 0.13, 0.10)

## The frame's own cream, for the disc the artwork leaves hollow.
const CREAM := Color(0.965, 0.945, 0.898)

## The art window is transparent too, and Cameron said to ignore that until
## there is art to put in it. Left alone it shows the dark screen behind the
## card, so a cream card reads as having a hole punched through it. This is
## the cream again, knocked back, so an empty window reads as an unprinted
## plate. Art will cover it entirely.
const PLATE := Color(0.902, 0.874, 0.820)

var card: Dictionary = {}
var card_id: String = ""

var _frame: TextureRect
var _art_image: TextureRect
var _cost_label: Label
var _name_label: Label
var _effect_label: Label

var _press_at := Vector2.ZERO
var _pressing := false
var _lifting := false
## The glow behind a held card, in the player's party colour. Built on the first lift.
var _halo: Panel = null
var _gaffe_tint: Panel = null
## How far this held card must travel before letting go plays it (set when the lift begins).
var play_lift := PLAY_LIFT
## Returns the screen y a held card's middle must reach to be played (BattleScreen: the bottom of the battle bar).
## Unset outside a battle.
var play_line := Callable()
var _rest_y := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(WIDTH, HEIGHT)
	clip_contents = true
	clip_text = false
	text = ""
	# The frame is the whole look, so the button draws nothing of its own.
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())


func _ready() -> void:
	# Only if nothing has built it already. show_card() builds on demand so a
	# card can be filled in before it is put on screen, and building twice
	# lays a second set of empty labels over the filled ones — a card with no
	# name and no Japanese on it, which is exactly what happened.
	if _effect_label == null:
		_build()
	pressed.connect(func() -> void: chosen.emit(card_id))


## Anchors a control to a fraction of the card, so every region scales with
## it rather than being pinned to one size.
static func place(node: Control, where: Rect2) -> void:
	node.anchor_left = where.position.x
	node.anchor_top = where.position.y
	node.anchor_right = where.position.x + where.size.x
	node.anchor_bottom = where.position.y + where.size.y
	node.offset_left = 0.0
	node.offset_top = 0.0
	node.offset_right = 0.0
	node.offset_bottom = 0.0
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build() -> void:
	# The plate is a safety net, not the normal case: ArtLoader.card() always
	# returns SOME texture (real art, or a coloured placeholder square when
	# there is none yet), covering ART_RECT completely via
	# STRETCH_KEEP_ASPECT_COVERED below. It only shows if that were ever not
	# true. Sits behind the frame either way, same as the art itself.
	var plate := ColorRect.new()
	place(plate, ART_RECT)
	plate.color = PLATE
	add_child(plate)

	_art_image = TextureRect.new()
	place(_art_image, ART_RECT)
	_art_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(_art_image)

	_frame = TextureRect.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_frame.stretch_mode = TextureRect.STRETCH_SCALE
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)

	# The frame leaves the cost disc transparent, so it has to be filled or
	# the number floats on whatever is behind the card.
	var disc := Panel.new()
	place(disc, COST_RECT)
	var disc_box := StyleBoxFlat.new()
	disc_box.bg_color = CREAM
	disc_box.set_corner_radius_all(256)   # clamped to half the height: a circle
	disc.add_theme_stylebox_override("panel", disc_box)
	add_child(disc)

	_cost_label = Label.new()
	no_plate(_cost_label)
	# Use the full circle rectangle with no added margin. Its center is the
	# measured center of the printed cost circle on the card templates.
	place(_cost_label, Rect2(
		COST_RECT.position.x,
		COST_RECT.position.y - COST_LABEL_LIFT,
		COST_RECT.size.x,
		COST_RECT.size.y))
	_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cost_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_cost_label.add_theme_constant_override("line_spacing", 0)
	_cost_label.add_theme_color_override("font_color", INK)
	add_child(_cost_label)
	var cost_font := FontVariation.new()
	cost_font.base_font = CARD_FONT
	cost_font.variation_embolden = 0.15
	_cost_label.add_theme_font_override("font", cost_font)
	_cost_label.add_theme_font_size_override("font_size", 31)

	_name_label = Label.new()
	no_plate(_name_label)
	place(_name_label, NAME_RECT)
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.add_theme_color_override("font_color", INK)
	_name_label.add_theme_font_override("font", CARD_FONT)
	_name_label.add_theme_font_size_override("font_size", NAME_FONT_SIZE)
	_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(_name_label)

	_read_tag = Label.new()
	place(_read_tag, Rect2(TEXT_RECT.position.x + 0.2, TEXT_RECT.position.y + TEXT_RECT.size.y - 0.048,
		TEXT_RECT.size.x - 0.4, 0.048))
	_read_tag.text = Text.say("battle.read_card")
	_read_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_read_tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_read_tag.add_theme_color_override("font_color", CREAM)
	_read_tag.add_theme_font_override("font", CARD_FONT)
	_read_tag.add_theme_font_size_override("font_size", 22)
	var tag_box := StyleBoxFlat.new()
	tag_box.bg_color = INK
	tag_box.set_corner_radius_all(10)
	_read_tag.add_theme_stylebox_override("normal", tag_box)
	add_child(_read_tag)
	_update_tag()

	_effect_label = Label.new()
	no_plate(_effect_label)
	place(_effect_label, TEXT_RECT)
	_effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_effect_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_effect_label.add_theme_color_override("font_color", INK)
	_effect_label.add_theme_font_override("font", CARD_FONT)
	_effect_label.add_theme_font_size_override("font_size", EFFECT_FONT_SIZE)
	_effect_label.add_theme_constant_override("line_spacing", 0)
	_effect_label.clip_text = true
	add_child(_effect_label)
	# All of them are fitted to the card's own boxes: a pop-up with room to spare must not enlarge them past those (ComfortFit, 2027-01-01).
	for printed: Node in find_children("*", "Label", true, false):
		printed.set_meta(ComfortFit.SKIP_META, true)


## Fills the card in from a row of cards.json.
func show_card(card_row: Dictionary) -> void:
	card = card_row
	card_id = str(card_row.get("card_id", ""))

	if _effect_label == null:
		_build()

	# The printed cost. A battle overrides it with show_cost() when something
	# has made this card cheaper than the workbook says.
	show_cost(int(card_row.get("cost", 0)))
	_name_label.text = str(card_row.get("name_en", "Unnamed"))
	_effect_label.text = str(card_row.get("effect_text", ""))
	_frame.texture = frame_for(str(card_row.get("suit", "")))
	_fit_name_label()
	# By card ID (data/art.json's `card` folder) when it has been drawn;
	# PLACEHOLDER_CARD_ART otherwise, the one shared stand-in every undrawn
	# card uses (see its own comment above).
	var drawn_path := ArtLoader.card_path(card_id)
	var drawn: Texture2D = load(drawn_path) as Texture2D if not drawn_path.is_empty() else null
	if not drawn_path.is_empty() and drawn == null:
		# The file is listed but would not load (a stale or failed import, or
		# out of memory on a phone): say so once per card, and show the stand-in
		# rather than an empty box (2026-10-29).
		push_warning("Card art %s exists but failed to load: %s" % [card_id, drawn_path])
	_art_image.texture = drawn if drawn != null else PLACEHOLDER_CARD_ART
	_fit_effect_label.call_deferred()

	tooltip_text = "%s — %s" % [card_row.get("name_en", ""), card_row.get("effect_text", "")]


## Shrinks the name until it fits its one-line bar, so a long name such as
## "Drown Them in Detail" is read in full instead of ending in "...".
##
## A selected card's name is written at full size instead, and scrolls when it
## is longer than the bar (Cameron, 2026-12-31). The scroll starts again each
## time the card is selected.
func _fit_name_label() -> void:
	var available := (size.x if size.x > 0.0 else WIDTH) * NAME_RECT.size.x - 8.0
	var font_size := NAME_FONT_SIZE
	while not selected and font_size > NAME_FONT_SIZE_MIN and CARD_FONT.get_string_size(
			_name_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available:
		font_size -= 1
	# Only when it changes: writing it again on every redraw of the hand would start the scroll over.
	if _name_label.get_theme_font_size("font_size") != font_size:
		_name_label.add_theme_font_size_override("font_size", font_size)
	_place_name()
	var scroll := _name_label.get_node_or_null("TitleScroll") as TitleScroll
	if not selected:
		TitleScroll.stop(_name_label)
	elif scroll == null or not scroll.is_scrolling():
		TitleScroll.attach(_name_label, Levers.num("card_title_rest_seconds"))


## Stands the name in the middle of the plate its suit's frame has.
func _place_name() -> void:
	var name_box := name_box_for(str(card.get("suit", "")))
	# Centered ON the plate: a plate shorter than the title's own line height
	# (the Appeal frame's) used to make the label grow downward from its top
	# edge, so the title sat low. Equal anchors at the plate's middle and
	# offsets of half the label's real height keep it centered whatever the
	# plate's size (2026-10-31, Cameron's playtest).
	var plate_middle := name_box.x + name_box.y / 2.0
	var half_line := maxf(_name_label.get_minimum_size().y, name_box.y * HEIGHT) / 2.0
	# The letters (capitals and tall lower-case, no tails) sit a little above
	# the middle of the font's line box, so the box is nudged down by that
	# much to put the LETTERS in the middle of the plate.
	var nudge := TITLE_INK_BIAS * float(_name_label.get_theme_font_size("font_size"))
	_name_label.anchor_top = plate_middle
	_name_label.anchor_bottom = plate_middle
	_name_label.offset_top = -half_line + nudge
	_name_label.offset_bottom = half_line + nudge


## What this card costs RIGHT NOW, which is not always what is printed on it.
##
## C36 makes the next card of the turn cost one less, and the disc used to go
## on showing the workbook's number: the card read "2", cost 1, and lit up as
## playable on a single point of energy. The hand asks the engine for the
## real cost to decide whether a card is affordable, and now writes the same
## number here, so the two cannot disagree.
func show_cost(cost: int) -> void:
	if _cost_label != null:
		_cost_label.text = str(cost)


## The tag in the lower text box: "Read" for a selected card, "Discard" for a
## card picked to be thrown away.
func _update_tag() -> void:
	if _read_tag == null:
		return
	_read_tag.visible = selected or picked
	_read_tag.text = Text.say("battle.discard_tag" if picked else "battle.read_card")


## Replaces the printed text with what this card will actually do here.
##
## The workbook's effect_text is what the card says on paper. The room
## decides what it does: affinity moves the support numbers, and in some
## rooms a number does nothing at all. Showing the printed value and then
## quietly doing something else is how a player stops trusting the screen.
func show_effect_here(effect: Dictionary) -> void:
	if _effect_label == null:
		return
	_effect_label.text = describe_effect(effect, card)
	_fit_effect_label.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _effect_label != null:
		_fit_effect_label.call_deferred()


## Shrinks the front effect text only when its wrapped lines would exceed the
## text box, and recalculates when the card is shown or its size changes.
func _fit_effect_label() -> void:
	if _effect_label == null or _effect_label.text.is_empty():
		return
	if _effect_label.size.x <= 0.0 or _effect_label.size.y <= 0.0:
		return

	var font: Font = _effect_label.get_theme_font("font")
	if font == null:
		return
	var available_width := maxf(_effect_label.size.x - 4.0, 1.0)
	var available_height := maxf(_effect_label.size.y - 4.0, 1.0)
	for font_size: int in range(EFFECT_FONT_SIZE, EFFECT_FONT_SIZE_MIN - 1, -1):
		var measured := font.get_multiline_string_size(
			_effect_label.text,
			HORIZONTAL_ALIGNMENT_LEFT,
			available_width,
			font_size)
		if measured.y <= available_height:
			_effect_label.add_theme_font_size_override("font_size", font_size)
			return
	_effect_label.add_theme_font_size_override("font_size", EFFECT_FONT_SIZE_MIN)


## The same sentence, as a static so the zoom can print it too.
static func describe_effect(effect: Dictionary, card_row: Dictionary) -> String:
	var parts: Array[String] = []
	var self_plus := int(effect.get("self_plus", 0))
	var opp_minus := int(effect.get("opp_minus", 0))
	var guard := int(effect.get("guard", 0))
	var draw := int(effect.get("draw", 0))
	var gaffe := int(effect.get("gaffe", 0))

	# What this card makes you throw away, and whether you can right now.
	var to_play := _count(card_row.get("discard_to_play"))
	if to_play > 0:
		parts.append(Text.say("card.discard_play_one" if to_play == 1 else "card.discard_play_many",
			{"count": to_play}))
	elif _count(card_row.get("discard_for_draw")) > 0:
		var for_draw := _count(card_row.get("discard_for_draw"))
		parts.append(Text.say("card.discard_draw_one") if for_draw == 1 else Text.say("card.discard_play_many", {"count": for_draw}))
	match str(effect.get("play_block", "")):
		"few_cards":
			parts.append(Text.say("card.blocked_few", {"count": int(effect.get("needs_discard", 0))}))
		"no_refill":
			parts.append(Text.say("card.blocked_no_refill"))
		BattleEngine.ONCE_A_TURN:
			parts.append(Text.say("card.blocked_once_a_turn"))

	if self_plus != 0:
		parts.append(Text.say("card.gain", {"count": self_plus}))
	if opp_minus != 0 and bool(effect.get("opp_minus_counts", true)):
		parts.append(Text.say("card.opponent", {"count": opp_minus}))
	if guard != 0 and bool(effect.get("guard_counts", true)):
		parts.append(Text.say("card.guard", {"count": guard}))
	if draw != 0:
		parts.append(Text.say("card.draw", {"count": draw}))
	if gaffe != 0 and str(card_row.get("special", "")) != SpecialEffects.EMPTY_GAFFES:
		parts.append(Text.say("card.gaffe", {"amount": "%+d" % gaffe}))

	# What the card DOES to what comes next (a buff or discount for the next card,
	# a reveal, a pierce). Not the audience conditions or bonuses that move this
	# card's own value: those are on the back, and the numbers above already
	# include whatever applies right now (2026-11-02, Cameron).
	parts.append_array(_special_parts(effect, card_row))

	if bool(effect.get("does_nothing", false)):
		parts.append(Text.say("card.does_nothing"))

	if parts.is_empty():
		return str(card_row.get("effect_text", ""))
	return " ".join(parts)


## The sentences for a card's outcome effects, from its structured columns (never
## from effect_text): a buff or discount for the next card, a reveal of the
## opponent's move, a pierce of their guard. These are what the card DOES; the
## conditional bonuses that change its own number (an audience share, trailing,
## a clean gaffe meter, a doubling) are not said here, because the back of the
## card explains them and the "Gain N" above already includes them.
static func _special_parts(effect: Dictionary, card_row: Dictionary) -> Array[String]:
	var out := _key_parts(effect, card_row)
	if BattleEngine.is_once_a_turn(card_row):
		out.append(Text.say("card.special_once_a_turn"))
	if BattleEngine.is_one_use(card_row):
		out.append(Text.say("card.special_one_use"))
	return out


## The sentence of the card's own named effect (the Special column), when it has one to say on the front.
static func _key_parts(effect: Dictionary, card_row: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var key_raw: Variant = card_row.get("special")
	if key_raw == null or str(key_raw).is_empty():
		return out
	var amount := _count(card_row.get("special_value"))
	match str(key_raw):
		"buff_next_card_this_turn":
			out.append(Text.say("card.special_next_bonus", {"count": amount}))
		"discount_next_card_this_turn":
			out.append(Text.say("card.special_next_discount", {"count": amount}))
		"reveal_next_intent":
			out.append(Text.say("card.special_reveal"))
		"pierce_guard":
			if bool(effect.get("opp_minus_counts", true)):
				out.append(Text.say("card.special_pierce", {"count": amount}))
		SpecialEffects.WAITS:
			out.append(Text.say("card.special_waits", {"count": amount}))
		SpecialEffects.CANCEL_MOVE:
			out.append(Text.say("card.special_cancel_move"))
		SpecialEffects.BEST_SUIT:
			out.append(Text.say("card.special_best_suit"))
		SpecialEffects.EMPTY_GAFFES:
			out.append(Text.say("card.special_empty_gaffes"))
	return out


## A blank workbook cell is null: read it as 0.
static func _count(value: Variant) -> int:
	return 0 if value == null else int(value)


# ---------------------------------------------------------------------------
# Drag to play
# ---------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		if button.pressed:
			_press_at = button.global_position
			_pressing = not disabled
			_lifting = false
		else:
			if _lifting:
				_drop(maxf(_press_at.y - button.global_position.y - LIFT_START, 0.0))
			_pressing = false
		return

	if event is InputEventMouseMotion and _pressing:
		var where := (event as InputEventMouseMotion).global_position
		var up := _press_at.y - where.y
		if not _lifting and up > LIFT_START and up > absf(where.x - _press_at.x):
			_lift()
		if _lifting:
			# The card follows the finger from where the lift began, so it flows on from the press with no jump.
			var travel := maxf(up - LIFT_START, 0.0)
			position.y = _rest_y - travel
			self_modulate = READY_TINT if travel >= play_lift else Color.WHITE
			_show_halo(clampf((travel / play_lift - HALO_START) / (1.0 - HALO_START), 0.0, 1.0))
			accept_event()


## How far a card must travel up for letting go to play it, and never less than PLAY_LIFT. In a battle the
## card plays when its MIDDLE reaches the bottom of the battle bar (`play_line`, Cameron 2026-11-19: "roughly
## where the card crossed the bottom of the battle bar"). Without a play line, its bottom edge must reach
## halfway up the screen (PLAY_SCREEN_FRACTION).
func pull_to_play() -> float:
	var rect := get_global_rect()
	if play_line.is_valid():
		return maxf(PLAY_LIFT, rect.get_center().y - float(play_line.call()))
	var screen_height := get_viewport_rect().size.y if get_viewport() != null else 0.0
	return maxf(PLAY_LIFT, rect.end.y - screen_height * PLAY_SCREEN_FRACTION)


func _lift() -> void:
	play_lift = pull_to_play()
	_lifting = true
	clip_contents = false   # the halo glows outside the card's own edge
	lifted.emit(card_id)
	_rest_y = position.y
	z_index = 20
	# A lift is not a tap: forget the press, so letting go does not also open
	# the zoom (BaseButton.set_disabled drops a press in progress).
	disabled = true
	disabled = false
	# The hand is clipped to its own strip; a lifted card has to be seen
	# rising above it.
	var scroll := _hand_scroll()
	if scroll != null:
		scroll.clip_contents = false


## The hand's cards overlap, and a click goes to the last card in the row that covers the point, whatever is
## drawn above it. So with a card raised over its right-hand neighbour, pressing the raised card's Read
## button, which the neighbour overlaps, opened the neighbour (Cameron's playtest, 2026-11-19). A card is
## therefore hit only where no card drawn above it covers the point: higher z first, and among equals the
## one later in the row.
func _has_point(point: Vector2) -> bool:
	if not Rect2(Vector2.ZERO, size).has_point(point):
		return false
	var row := get_parent()
	if row == null:
		return true
	var on_screen := get_global_transform() * point
	for sibling in row.get_children():
		if sibling == self or not (sibling is CardView) or not (sibling as CardView).visible:
			continue
		var other := sibling as CardView
		var above := other.z_index > z_index or (other.z_index == z_index and other.get_index() > get_index())
		if above and Rect2(Vector2.ZERO, other.size).has_point(other.get_global_transform().affine_inverse() * on_screen):
			return false
	return true


## True while the card is held off the hand (being dragged).
func is_lifted() -> bool:
	return _lifting


## How strong the halo is, 0 to 1 (the tests read this).
func halo_strength() -> float:
	return _halo.modulate.a if _halo != null and _halo.visible else 0.0


## An outline and glow in the player's party colour behind the card, fading in over the second half of
## the pull. It sits behind the card (show_behind_parent), so only its edge and glow show.
func _show_halo(strength: float) -> void:
	if strength <= 0.0:
		if _halo != null:
			_halo.hide()
		return
	if _halo == null:
		_halo = Panel.new()
		_halo.name = "PartyHalo"
		_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_halo.show_behind_parent = true
		_halo.set_anchors_preset(Control.PRESET_FULL_RECT)
		var colour := CharacterCodex.party_color(str(DataDB.player.get("party", "")), DataDB.parties)
		var box := StyleBoxFlat.new()
		box.bg_color = colour
		box.set_corner_radius_all(10)
		box.shadow_color = Color(colour.r, colour.g, colour.b, 1.0)
		box.shadow_size = HALO_GLOW
		box.set_expand_margin_all(10.0)
		_halo.add_theme_stylebox_override("panel", box)
		add_child(_halo)
	_halo.show()
	_halo.modulate.a = lerpf(HALO_MIN_ALPHA, 1.0, strength)


func _drop(risen: float) -> void:
	_lifting = false
	clip_contents = true
	if _halo != null:
		_halo.hide()
	z_index = 0
	self_modulate = SELECT_TINT if selected else Color.WHITE
	dropped.emit(card_id)
	var scroll := _hand_scroll()
	if scroll != null:
		scroll.clip_contents = true
	var container := get_parent() as Container
	if container != null:
		container.queue_sort()   # back into its place in the hand
	else:
		position.y = _rest_y
	if risen >= play_lift:
		flung.emit(card_id)


func _hand_scroll() -> ScrollContainer:
	var node := get_parent()
	while node != null and not (node is ScrollContainer):
		node = node.get_parent()
	return node as ScrollContainer


## The Speech Coach's gaffe lessons: a red wash when the card would end the stage, a yellow one when it would leave one gaffe before that
## (BattleEngine.gaffe_warning). 0 clears it. A plain overlay that lets every touch through.
func set_gaffe_warning(level: int) -> void:
	if level == 0:
		if _gaffe_tint != null:
			_gaffe_tint.hide()
		return
	if _gaffe_tint == null:
		_gaffe_tint = Panel.new()
		_gaffe_tint.name = "GaffeTint"
		_gaffe_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gaffe_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_gaffe_tint)
	var colour := Color(0.85, 0.12, 0.1) if level == BattleEngine.WARN_LIMIT else Color(0.95, 0.8, 0.15)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(colour.r, colour.g, colour.b, 0.3)
	box.border_color = Color(colour.r, colour.g, colour.b, 0.95)
	box.set_border_width_all(6)
	box.set_corner_radius_all(10)
	_gaffe_tint.add_theme_stylebox_override("panel", box)
	_gaffe_tint.show()


## Greys the card out when there isn't enough energy left to play it.
func set_affordable(affordable: bool) -> void:
	disabled = not affordable
	modulate = Color(1, 1, 1, 1.0 if affordable else 0.45)


## Dims a card whose numbers do nothing here, so that playing it is a
## decision rather than a discovery.
func set_useless_here(useless: bool) -> void:
	if useless:
		modulate = Color(1, 1, 1, 0.5)

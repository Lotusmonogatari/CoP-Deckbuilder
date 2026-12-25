@tool
class_name SupportBar
extends Control
## The win-condition bar at the top of a battle.
##
## In a floor debate this is 101 seats, split three ways: yours, your
## opponent's, and the ones still undecided. The three always add up to the
## whole house, so the bar is always full — what changes is who holds what.
##
## A line marks the threshold, because "am I winning" should be answerable at
## a glance without reading a number.

## Redrawn whenever these change, so callers just set them.
@export var maximum: int = 101: set = _set_maximum
@export var player: int = 40: set = _set_player
@export var opponent: int = 40: set = _set_opponent
@export var threshold: int = 51: set = _set_threshold

## "Seats" or "Support" — whatever the stage measures in.
@export var unit: String = "Seats": set = _set_unit

## False in a stage with no threshold to reach, such as the caucus. Both the
## line and the "X to win" caption are hidden, because there is no number to
## reach and showing one would be a lie.
@export var has_threshold: bool = true: set = _set_has_threshold

## False when the bar measures one thing rather than a contest over a fixed
## house — press tone, for instance. There is no opposing share and nothing
## undecided, so neither is drawn or named.
@export var two_sided: bool = true: set = _set_two_sided

## Who holds the other share. The bar used to call them "Them" even when the
## stage data named them, which is exactly what Cameron asked to stop: a
## named character should be named. Falls back to "Them" when there is no
## name, and to a short form when the name is long enough to break the row.
@export var opponent_name: String = "": set = _set_opponent_name

## True where the bar should be read as a percentage rather than a headcount.
## The caucus is already a 0-100 scale, so this is a label rather than any
## kind of conversion: it stops the player counting heads in a body whose
## size changes from one party to the next.
@export var as_percent: bool = false: set = _set_as_percent

## False when beating this threshold finishes the person in front of you
## rather than the stage. On the floor five debaters rise one after another,
## and "55 seats to win" read as though the first one ended it.
@export var threshold_wins_stage: bool = true: set = _set_threshold_wins_stage

## How long a name can be before the readout falls back to "Them". The
## readout is three columns on a phone; a name of sentence length pushes the
## numbers off the row.
const NAME_LIMIT := 18

const HEIGHT := 56.0

## Living Office (P9, 2026-11-17) draws the count as seats, or as a continuous arc where the
## count is not a head count (SeatsMeter). This is the height of that drawing; the caption
## sits in the middle of it and the readout under it.
const LIVING_HEIGHT := 230.0
const LIVING_READOUT_TOP := 284.0
## On a short screen (the 9:16 shape) the seats are drawn smaller, so the hand and End Turn keep
## their room (the text sweep, P9).
const SHORT_SCREEN := 2200.0
const LIVING_HEIGHT_SHORT := 106.0
const LIVING_READOUT_TOP_SHORT := 160.0
## Who holds the other share, in colour: the opponent's party colour where the screen knows it.
## The opponent's colour in the bar and the seats: the same colour as the intent pill (the party's, or
## the default red), so each opponent is one colour (Cameron, 2026-11-17). BattleScreen sets it.
var opponent_colour := Color(0.55, 0.11, 0.18): set = _set_opponent_colour
var _living := false
## The caption's text size: small enough that the one-row caption fits the width in every style.
const CAPTION_FONT := 30
## The UI style the semicircle is dressed in.
var _look := UiStyles.LIVING_OFFICE
## Which kind of bar this is (a TV debate is a survival bar, a press conference a single score).
var model_kind := BarModel.Model.SHARED_POOL
var _living_height := LIVING_HEIGHT

## The gold border along the top and bottom, thin beside the cue band's 8.
const BORDER := 4.0

# Muted, and distinguishable without relying on colour alone: the player's
# share is always leftmost and the threshold line is a hard edge.
const PLAYER_COLOR := Color(0.36, 0.62, 0.85)
const UNDECIDED_COLOR := Color(0.28, 0.30, 0.36)
const OPPONENT_COLOR := Color(0.78, 0.42, 0.40)
const THRESHOLD_COLOR := Color(1, 1, 1, 0.85)

@onready var _caption: Label = $Caption
@onready var _readout: Label = $Readout


## The colour of the player's own side: their party's colour (Cameron, 2026-11-18), or transparent for none,
## in which case the style's usual blue is used.
var player_colour := Color(0, 0, 0, 0): set = _set_player_colour


func _set_player_colour(value: Color) -> void:
	player_colour = value
	queue_redraw()


## The party colour when there is one, else `fallback`.
static func player_fill(chosen: Color, fallback: Color) -> Color:
	return chosen if chosen.a > 0.0 else fallback


func _set_opponent_colour(value: Color) -> void:
	opponent_colour = value
	queue_redraw()


func _set_opponent_name(value: String) -> void:
	opponent_name = value
	_refresh()


func _set_as_percent(value: bool) -> void:
	as_percent = value
	_refresh()


func _set_threshold_wins_stage(value: bool) -> void:
	threshold_wins_stage = value
	_refresh()


func _set_maximum(value: int) -> void:
	maximum = maxi(value, 1)
	_refresh()


func _set_player(value: int) -> void:
	player = value
	_refresh()


func _set_opponent(value: int) -> void:
	opponent = value
	_refresh()


func _set_threshold(value: int) -> void:
	threshold = value
	_refresh()


func _set_unit(value: String) -> void:
	unit = value
	_refresh()


func _set_has_threshold(value: bool) -> void:
	has_threshold = value
	_refresh()


func _set_two_sided(value: bool) -> void:
	two_sided = value
	_refresh()


func _ready() -> void:
	# Every style draws the semicircle now (Cameron, 2026-11-18); each dresses it in its own look.
	_living = not Engine.is_editor_hint()
	_look = UiStyle.current() if _living else UiStyles.LIVING_OFFICE
	if _living and CityLook.active():
		_setup_city()
		return
	var short_screen := not Engine.is_editor_hint() and get_viewport() != null \
		and get_viewport().get_visible_rect().size.y < SHORT_SCREEN
	_living_height = LIVING_HEIGHT_SHORT if short_screen else LIVING_HEIGHT
	var readout_top := LIVING_READOUT_TOP_SHORT if short_screen else LIVING_READOUT_TOP
	custom_minimum_size.y = (readout_top + 48.0) if _living else HEIGHT + 84.0
	if _living:
		# Centred, each as wide as its own words: a style that puts a plate behind a label (Woodblock) then
		# draws a small plate, not one across the whole width over the arc's feet.
		for label: Label in [_caption, _readout]:
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.set_anchors_preset(Control.PRESET_CENTER_TOP)
			label.grow_horizontal = Control.GROW_DIRECTION_BOTH
			label.offset_left = 0.0
			label.offset_right = 0.0
			label.size = Vector2.ZERO
		# One row under the arc, so the arc is never covered: "[Number] [Metric] to Win".
		_caption.add_theme_font_size_override("font_size", CAPTION_FONT)
		_caption.offset_top = _living_height + 4.0
		_caption.offset_bottom = _living_height + 48.0
		_readout.offset_top = readout_top
		_readout.offset_bottom = readout_top + 44.0
	_refresh()


# --- A city abroad (2026-12-25, Cameron's mock-ups) -----------------------------------------------------------------------------------
# The same numbers on one straight bar: the shares and the figure to reach on a line above it, a flag where the threshold stands.

const CITY_BAR := 24.0
const CITY_FLAG := 9.0
var _city := false
var _city_top := 0.0


func _setup_city() -> void:
	_city = true
	for label: Label in [_caption, _readout]:
		label.set_anchors_preset(Control.PRESET_TOP_WIDE)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", LevelBriefingStyles.px(12.5))
		label.add_theme_font_override("font", CityLook.font("strong"))
		label.add_theme_color_override("font_color", CityLook.colour("ink_on_dark"))
		label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	resized.connect(_fit_city)
	_refresh()


## Both lines side by side when they fit, else the figure to reach under the shares.
func _fit_city() -> void:
	if not _city or size.x <= 0.0:
		return
	var line := _line_width(_readout) + _line_width(_caption) + LevelBriefingStyles.len_px(14.0)
	var row := _readout.get_line_height() + 2.0
	var beside := line <= size.x
	_readout.offset_top = 0.0
	_readout.offset_bottom = row
	_caption.offset_top = 0.0 if beside else row
	_caption.offset_bottom = _caption.offset_top + row
	_city_top = _caption.offset_bottom + LevelBriefingStyles.len_px(CITY_FLAG)
	custom_minimum_size.y = _city_top + LevelBriefingStyles.len_px(CITY_BAR + 3.0)
	queue_redraw()


static func _line_width(label: Label) -> float:
	return label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label.get_theme_font_size("font_size")).x


func _draw_city(width: float) -> void:
	var bar := Rect2(0.0, _city_top, width, LevelBriefingStyles.len_px(CITY_BAR))
	_city_pill(bar, UiStyle.colour("bar_undecided"), UiStyle.colour("quiet_edge"))
	var inner := bar.grow(-LevelBriefingStyles.len_px(1.0))
	var whole := float(maxi(maximum, 1))
	var mine := clampf(player / whole, 0.0, 1.0) * inner.size.x
	_city_pill(Rect2(inner.position, Vector2(mine, inner.size.y)), UiStyle.colour("bar_player"))
	if two_sided:
		var theirs := clampf(opponent / whole, 0.0, 1.0) * inner.size.x
		_city_pill(Rect2(Vector2(inner.end.x - theirs, inner.position.y), Vector2(theirs, inner.size.y)), UiStyle.colour("bar_opponent"))
	if not has_threshold:
		return
	var at := inner.position.x + inner.size.x * clampf(threshold / whole, 0.0, 1.0)
	var line := LevelBriefingStyles.len_px(3.0)
	var ink := UiStyle.colour("ink_on_dark")
	var top := bar.position.y - LevelBriefingStyles.len_px(CITY_FLAG)
	draw_rect(Rect2(at - line / 2.0, top, line, bar.end.y + LevelBriefingStyles.len_px(3.0) - top), ink)
	draw_colored_polygon(PackedVector2Array([Vector2(at, top), Vector2(at, top + LevelBriefingStyles.len_px(8.0)),
		Vector2(at - LevelBriefingStyles.len_px(9.0), top + LevelBriefingStyles.len_px(4.0))]), ink)


func _city_pill(rect: Rect2, fill: Color, edge: Color = Color(0, 0, 0, 0)) -> void:
	if rect.size.x < 1.0:
		return
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(int(rect.size.y / 2.0))
	box.anti_aliasing = true
	if edge.a > 0.0:
		box.border_color = edge
		box.set_border_width_all(int(LevelBriefingStyles.len_px(1.0)))
	draw_style_box(box, rect)


## Takes the numbers straight off a running battle.
## The screen y of the bottom of the drawn bar, the arc's feet (2026-11-19, Cameron). A card dragged up plays
## when its middle reaches this line (CardView.play_line).
func bottom_y() -> float:
	if _city:
		return get_global_rect().position.y + _city_top + LevelBriefingStyles.len_px(CITY_BAR)
	return get_global_rect().position.y + (_living_height if _living else HEIGHT)


func show_bar(bar: BarModel, threshold_applies: bool = true,
		who: String = "", percent: bool = false, wins_stage: bool = true) -> void:
	maximum = bar.maximum
	threshold = bar.threshold
	player = bar.player
	opponent = bar.opponent
	has_threshold = threshold_applies
	opponent_name = who
	as_percent = percent
	threshold_wins_stage = wins_stage
	# A room with people in it has two sides, and the TV debate is one again
	# (2026-11-12). Only a press tone is a single reading.
	two_sided = bar.counts_people()
	model_kind = bar.model
	_refresh()


func _refresh() -> void:
	queue_redraw()
	if _caption == null:
		return

	if has_threshold:
		# "To win" only where winning here wins the stage. On the floor the
		# threshold ends ONE debater and the next rises, so a player told
		# "55 seats to win" reasonably expects the stage to be over.
		var key := "bar.to_win" if threshold_wins_stage else "bar.to_advance"
		_caption.text = _amount(threshold) + " " + Text.say(key) if _city else caption_text(_amount(threshold), unit, Text.say(key),
			not as_percent and not BarModel.draws_as_seats(model_kind, as_percent))
	elif as_percent:
		_caption.text = Text.say("bar.take_the_room")
	else:
		_caption.text = Text.say("bar.raise_as_high", {"unit": unit.to_lower()})

	if _city:
		_fit_city.call_deferred()
	if not two_sided:
		_readout.text = Text.say("bar.one_sided",
			{"unit": unit, "count": player, "total": maximum})
		return

	var undecided := maxi(maximum - player - opponent, 0)
	_readout.text = Text.say("bar.two_sided", {
		"you": _amount(player),
		"undecided": _amount(undecided),
		"them": _other_side(),
		"theirs": _amount(opponent),
	})


## The caption, on one row: the figure with its metric, then "to Win" / "to Advance". How the figure reads
## depends on what the bar counts, so the grammar is right for each: a count or a share takes the metric as its
## noun ("51 Seats", "80% Favorability"); a score on a scale is "points of" it ("55 points of Press tone").
static func caption_text(figure: String, metric: String, to_line: String, scored: bool = false) -> String:
	var name := metric.strip_edges()
	var first := figure
	if not name.is_empty():
		first = Text.say("bar.amount_points" if scored else "bar.amount_metric", {"amount": figure, "metric": name})
	return first + " " + to_line


## A number with its unit, where the unit is worth showing. On a percentage
## bar every figure carries its sign, because "43" and "43%" are read as
## different sizes of thing.
func _amount(value: int) -> String:
	if as_percent:
		return "%d%%" % BarModel.share_of_room(value, maximum)
	return str(value)


## What to call whoever holds the other share.
func _other_side() -> String:
	var name := opponent_name.strip_edges()
	if name.is_empty():
		return Text.say("bar.them")
	# A name too long for the row falls back to "Them" rather than being
	# shortened. Taking the first word turned "The Caucus Panel" into "The",
	# which is worse than the generic word it was meant to improve on.
	return name if name.length() <= NAME_LIMIT else Text.say("bar.them")


func _draw() -> void:
	var width := size.x
	if width <= 0.0:
		return
	if _city:
		_draw_city(width)
		return
	if _living:
		_draw_living(width)
		return

	# Below the caption, which sits on the line above it.
	var top := 44.0
	# Three parts, left to right: yours, undecided, theirs, on the cue band's
	# slant with its thin gold top and bottom (SlantBar, 2026-11-05).
	var bar := Rect2(0, top, width, HEIGHT)
	var parts: Array = [[player, player_fill(player_colour, PLAYER_COLOR)]]
	if two_sided:
		parts.append([maxi(maximum - player - opponent, 0), UNDECIDED_COLOR])
		parts.append([opponent, opponent_colour])
	else:
		parts.append([maxi(maximum - player, 0), UNDECIDED_COLOR])
	SlantBar.draw_parts(self, bar, parts, BORDER, float(maximum))

	# The threshold. Drawn last so nothing covers it, and not at all when
	# there is nothing to reach.
	if has_threshold:
		SlantBar.draw_mark(self, bar, float(threshold) / float(maximum), THRESHOLD_COLOR, 3.0)


## Living Office: seats for a room of people, a continuous arc for anything else.
func _draw_living(width: float) -> void:
	var rect := Rect2(0, 0, width, _living_height)
	var living := _look == UiStyles.LIVING_OFFICE
	var colours := {
		"player": player_fill(player_colour, UiStyle.colour("seat_player" if living else "bar_player", PLAYER_COLOR)),
		"undecided": UiStyle.colour("seat_undecided" if living else "bar_undecided", UNDECIDED_COLOR),
		"opponent": opponent_colour,
	}
	var trim := {
		"gold": UiStyle.colour("gold", Color(0.89, 0.7, 0.25)),
		"ink": UiStyle.colour("ink", Color(0.11, 0.1, 0.09)),
		"shadow": UiStyle.colour("vermilion", Color(0.76, 0.23, 0.13)),
	}
	var seats := Levers.whole("ui_style_seat_count")
	if BarModel.draws_as_seats(model_kind, as_percent):
		SeatsMeter.draw_seats(self, rect, SeatsMeter.seat_split(maximum, player, opponent, seats), seats,
			Levers.whole("ui_style_seat_outer_row_percent"), colours,
			float(threshold) / float(maxi(maximum, 1)) if has_threshold else -1.0, _look, trim)
		return
	var parts: Array = [[player, colours["player"]]]
	if two_sided:
		parts.append([maxi(maximum - player - opponent, 0), colours["undecided"]])
		parts.append([opponent, colours["opponent"]])
	else:
		parts.append([maxi(maximum - player, 0), colours["undecided"]])
	SeatsMeter.draw_arc_band(self, rect, parts, float(maximum), colours,
		float(threshold) / float(maximum) if has_threshold else -1.0, _look, trim)

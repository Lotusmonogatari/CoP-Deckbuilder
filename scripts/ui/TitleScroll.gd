class_name TitleScroll
extends Control
## Lets a title that is too long for its plate scroll, like the Office news ticker, while the plate stays still (Cameron, 2026-12-26).
## A name that fits is left alone. A longer one rests so its beginning can be read, slides left until a second copy of it stands where the
## first began, and rests again.
##
## It is a child of the title's own Label. The Label keeps its text (the Details panel and the tests read it) and draws its plate; only its
## letters are hidden, and a second Label moves them inside a box that clips at the plate's edges.
## Speed: the ticker's own switch (Rules tab, ticker_speed_px_per_sec). Rest and gap: Balance tab, "Stage Title". A card's name, which
## scrolls only while the card is selected in the hand (2026-12-31), has a rest of its own, "Card Title".

## Room above and below the letters before they are clipped: the tails of g and y reach past the line in the cities' fonts.
const SPARE := 10.0

var _title: Label
var _words := Label.new()
var _distance := 0.0
var _elapsed := 0.0
var _rest := 0.0
var _stopped := false


## Gives `title` its scroller (once), and measures it again whenever its size, font or text size changes. `rest` is how many seconds the
## words stand still before they move; the stage title's own rest when it is left out.
static func attach(title: Label, rest := -1.0) -> TitleScroll:
	var found := title.get_node_or_null("TitleScroll") as TitleScroll
	if found == null:
		found = TitleScroll.new()
		found.name = "TitleScroll"
		found._title = title
		title.add_child(found)
		title.resized.connect(found.fit)
		title.theme_changed.connect(found.fit)
	found._rest = rest if rest >= 0.0 else Levers.num("stage_title_rest_seconds")
	found._stopped = false
	found.fit()
	return found


## Puts a title back as an ordinary label. Does nothing to one that never scrolled.
static func stop(title: Label) -> void:
	var found := title.get_node_or_null("TitleScroll") as TitleScroll
	if found != null:
		found._stopped = true
		found.fit()


## How far left the words stand after `elapsed` seconds: nothing while resting, then `speed` a second up to `distance`, then from the start.
static func offset_at(elapsed: float, distance: float, speed: float, rest: float) -> float:
	if distance <= 0.0 or speed <= 0.0:
		return 0.0
	return maxf(fmod(elapsed, rest + distance / speed) - rest, 0.0) * speed


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	add_child(_words)


func is_scrolling() -> bool:
	return _distance > 0.0


func fit() -> void:
	var box := _title.get_theme_stylebox("normal")
	position = Vector2(box.get_margin(SIDE_LEFT), -SPARE)
	size = Vector2(_title.size.x - box.get_margin(SIDE_LEFT) - box.get_margin(SIDE_RIGHT), _title.size.y + 2.0 * SPARE)
	var font := _title.get_theme_font("font")
	var font_size := _title.get_theme_font_size("font_size")
	var width := font.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var too_long := not _stopped and size.x > 1.0 and ceilf(width) > size.x
	visible = too_long
	set_process(too_long)
	_title.visible_characters = 0 if too_long else -1
	_distance = 0.0
	_elapsed = 0.0
	if not too_long:
		return
	# The two copies stand as many spaces apart as fill the gap.
	var space := maxf(font.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x, 1.0)
	var first := _title.text + " ".repeat(ceili(Levers.num("stage_title_gap") / space))
	_distance = font.get_string_size(first, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_words.theme_type_variation = _title.theme_type_variation
	_words.add_theme_font_override("font", font)
	_words.add_theme_font_size_override("font_size", font_size)
	_words.add_theme_color_override("font_color", _title.get_theme_color("font_color"))
	_words.text = first + _title.text
	_words.reset_size()
	# Where the title's own letters stood: a plate taller than its line keeps a centered title in its middle.
	var top := box.get_margin(SIDE_TOP)
	if _title.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		top = maxf(top, (_title.size.y - _words.size.y) / 2.0)
	_words.position = Vector2(0.0, SPARE + top)


func _process(delta: float) -> void:
	_elapsed += delta
	_words.position.x = -offset_at(_elapsed, _distance, float(DataDB.rules.get("ticker_speed_px_per_sec", 50)), _rest)

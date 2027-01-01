class_name CueBanner
extends Control
## The spoken line, slammed across the screen.
##
## When a card is played, what the player SAYS (the card's cue, from the
## workbook's Flavor Text tab) sweeps in on a slanted band across the middle
## of the screen, with their name on a tag and what the card did underneath —
## the way Ace Attorney throws an "Objection!" at you. The opponent's turn
## answers the same way from the other side.
##
##     banner.say(CueBanner.PLAYER, "Kenshin Sako", "The numbers do not lie.", "+4 seats")
##
## RULES IT KEEPS
##   - Lines queue. One never cuts short the one before it (the same promise
##     MessagePresenter makes, for the same reason: a turn is several things).
##   - It never blocks the game. Everything but the band lets touches through,
##     so the hand stays playable, and tapping the band skips to the next line.
##   - Nothing in it is a sentence of its own. It shows what it is handed.

## Which side a line comes from. The player's sweep in from the left in blue,
## the other side's from the right in red.
## PHASE (2026-11-02) is the room itself speaking: a gold, unslanted band that
## announces a change in how the stage plays ("Open Debate!").
enum Side { PLAYER, OPPONENT, PHASE }
const PLAYER := Side.PLAYER
const OPPONENT := Side.OPPONENT
const PHASE := Side.PHASE

const PLAYER_COLOUR := Color(0.16, 0.36, 0.78)
const OPPONENT_COLOUR := Color(0.72, 0.14, 0.14)
const PHASE_COLOUR := Color(0.70, 0.50, 0.08)
const BAND_COLOUR := Color(0.05, 0.05, 0.08, 0.94)
const EDGE_COLOUR := Color(0.95, 0.82, 0.38)
const DETAIL_COLOUR := Color(0.98, 0.88, 0.55)

## How long a line stays up: a floor, plus reading time per character, up
## to a ceiling. Scaled by `speed` (tests wind it right down).
const HOLD_MIN := 1.6
const HOLD_PER_CHAR := 0.035
const HOLD_MAX := 4.0
const SLIDE_IN := 0.16

## Where the band sits, as a share of the screen's height from the top:
## across the middle, clear of the hand.
const BAND_CENTRE := 0.42
## How far above and below its centre a band may reach (a name tag, three lines
## and a stage direction measure about 365 tall): screens that want to keep clear
## of it lay themselves out around this zone.
const BAND_ROOM := 190.0
const SLIDE_OUT := 0.14

## Kept clear of the true screen edges, the same margin the rest of the
## battle screen's own Safe area uses (BattleScreen.tscn's Safe margin) — Cameron, 2026-09-24: the band used to run edge to edge,
## which on a real phone runs it under the camera cutout and the rounded
## corners everything else is kept clear of.
const SIDE_MARGIN := 40.0

## Multiplies every duration. 1.0 in play.
var speed := 1.0

## Set on a screen whose buttons lie under the cue (the question screens): while a cue shows, and for
## Balance "Cue: Click Block Grace Seconds" after it goes, every tap is swallowed, so the tap that dismisses a
## cue never also presses a button behind it (Cameron, 2026-11-18). Off elsewhere: in a battle the hand and End
## Turn stay usable while a line is up.
var block_input := false
var _blocker: Control = null
var _grace_left := 0.0


## How many lines have finished showing. The tests read it.
var lines_shown := 0

var _queue: Array[Dictionary] = []
var _busy := false
## Bumped for every line and by skip(), so a wait that outlives its line
## knows to stop.
var _generation := 0

## One timer drives the hold and the slide-out (below). It replaces two
## `await`s: a node freed while one of those was pending left its suspended
## coroutine behind, with everything the frame held (a Tween, the battle's
## random generator and more, about 40 KB per battle screen; found by the
## late-game stress test, 2026-10-14). A Timer child dies with the node.
var _step_timer: Timer
var _step_generation := 0
var _step_from := 0.0
var _step_sliding_out := false

var _band: PanelContainer
var _band_box: StyleBoxFlat
var _tag: PanelContainer
var _tag_box: StyleBoxFlat
var _speaker: Label
var _line: Label
var _detail: Label
var _flash: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 50
	_build()
	_band.hide()
	_step_timer = Timer.new()
	_step_timer.one_shot = true
	add_child(_step_timer)
	_step_timer.timeout.connect(_on_step_timeout)
	set_process(true)


func _process(delta: float) -> void:
	if _blocker == null:
		return
	var showing := _band != null and _band.visible
	if showing:
		_grace_left = Levers.num("cue_click_block_grace_seconds")
	elif _grace_left > 0.0:
		_grace_left -= delta
	_blocker.visible = block_input and (showing or _grace_left > 0.0)


## Says `line` as `speaker`, after anything already queued. `detail` is the
## smaller line underneath — what the move did. An empty line says nothing.
## `edge` replaces the gold top and bottom lines for this one cue (Cameron,
## 2026-11-12: a lost Act shows the party colour or crimson); the default,
## fully transparent, means gold. `tag_right` puts the speaker's name block on the right-hand end of the cue
## while the cue keeps its side's colour, slide and slant (Cameron, 2026-12-07: a staff member speaking in a
## stage transition is blue like the player but names themselves on the right; the player's name stays left).
func say(side: int, speaker: String, line: String, detail: String = "",
		edge: Color = Color(0.0, 0.0, 0.0, 0.0), tag_right: bool = false) -> void:
	if line.strip_edges().is_empty():
		return
	_queue.append({"side": side, "speaker": speaker, "line": line, "detail": detail, "edge": edge, "tag_right": tag_right})
	if not _busy and not _suppressed:
		_show_next()


## Whether this line has been handed over and not yet read: on the band, or waiting for it.
func holds(line: String) -> bool:
	return _busy and (_line.text == line or _queue.any(func(entry: Dictionary) -> bool: return str(entry["line"]) == line))


## Drops everything waiting and takes the band away now.
func clear() -> void:
	_stop_motion()
	_queue.clear()
	_generation += 1
	_busy = false
	_grace_left = 0.0   # a cue the code takes away needs no grace (only a player's tap does)
	if _blocker != null:
		_blocker.hide()
	if _step_timer != null:
		_step_timer.stop()
	if _band != null:
		_band.hide()


## Set while a screen that must be read through the band (the card zoom) is open.
var _suppressed := false
## Whether the band was on screen when it was suppressed.
var _was_showing := false


## The motions that were still going when it was suppressed: only these go on again (one that had just ended cannot be played).
var _paused: Array[Tween] = []


## Steps the banner aside while `on`, and puts it back exactly as it was when released
## (design review P2, 2026-11-17). While suppressed the band and its flash are hidden,
## the hold timer is paused, and the slide, flash and jolt tweens are paused, so the line
## that was up keeps its remaining hold and nothing is counted as shown. Lines that arrive
## meanwhile wait in the queue. On release the band returns only if it was showing when it
## was suppressed and has not been cleared since; a band that was hidden for any other
## reason stays hidden.
func set_suppressed(on: bool) -> void:
	if on == _suppressed:
		return
	_suppressed = on
	if on:
		_was_showing = _band != null and _band.visible
		if _step_timer != null:
			_step_timer.paused = true
		_paused.clear()
		for t: Tween in [_slide_tween, _out_tween, _flash_tween, _shake_tween]:
			if t != null and t.is_valid() and t.is_running():
				t.pause()
				_paused.append(t)
		if _band != null:
			_band.hide()
		if _flash != null:
			_flash.hide()
		return
	if _flash != null:
		_flash.show()
	for t: Tween in _paused:
		if t.is_valid():
			t.play()
	_paused.clear()
	if _step_timer != null:
		_step_timer.paused = false
	if _busy and _was_showing and _band != null:
		_band.show()
	elif not _busy and not _queue.is_empty():
		_show_next()   # something was said while the banner was stepped aside


## Whether the banner is stepped aside (the tests read it).
func is_suppressed() -> bool:
	return _suppressed


var _slide_tween: Tween
var _out_tween: Tween
var _flash_tween: Tween
var _shake_tween: Tween


## Fires when the last queued line has gone and nothing is left to say.
signal drained


func is_showing() -> bool:
	return _band != null and _band.visible


## The text on the band now, or "" — for the tests.
func current_line() -> String:
	return _line.text if is_showing() else ""


## The line on screen goes; the next one comes in.
func skip() -> void:
	if not _busy:
		return
	_generation += 1
	_stop_motion()
	_band.hide()
	lines_shown += 1
	_show_next()


## Kills the slide and the jolt still running, so a skipped line cannot
## leave the next one mis-positioned (review U7, 2026-10-14). The white flash
## is put back to clear as well: killing its fade part-way used to leave a
## haze over the screen (and over the Details panel) until the next card's
## cue, after a quick run of taps through several cues (2026-11-13).
func _stop_motion() -> void:
	for t: Tween in [_slide_tween, _out_tween, _flash_tween, _shake_tween]:
		if t != null and t.is_valid():
			t.kill()
	position.y = 0.0
	if _flash != null:
		_flash.color.a = 0.0


func _show_next() -> void:
	if _queue.is_empty():
		_busy = false
		_band.hide()
		drained.emit()
		return
	_busy = true
	_generation += 1
	var mine := _generation
	var entry: Dictionary = _queue.pop_front()
	_present(entry)

	var width := get_viewport_rect().size.x
	_fit_band(width)
	var from := -width if entry["side"] != OPPONENT else width
	_band.position.x = from
	_band.show()
	_slide_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(_band, "position:x", SIDE_MARGIN, SLIDE_IN * speed)
	_impact()

	var text_length := str(entry["line"]).length() + str(entry["detail"]).length()
	# A phase change is read, not skimmed: it stays up a little longer.
	if entry["side"] == PHASE:
		text_length += 30
	_step_generation = mine
	_step_from = from
	_step_sliding_out = false
	# Reading time, plus a fixed extra hold while the line sits centered
	# (Balance "Cue: Extra Hold Seconds", Cameron 2026-11-08); the slides in
	# and out are untouched.
	# A whole reply (a visitor's answer, 2026-12-29) gets the reading time it needs; only shorter cues have the ceiling.
	var ceiling := HOLD_MAX if text_length <= Levers.whole("cue_long_line_characters") else INF
	var hold := (clampf(HOLD_MIN + HOLD_PER_CHAR * text_length, HOLD_MIN, ceiling) \
		+ Levers.num("cue_extra_hold_seconds")) * Levers.num("cue_hold_multiplier")
	_step_timer.start(maxf(hold * speed, 0.001))


## The hold is over (slide the band out), or the slide-out is (next line).
func _on_step_timeout() -> void:
	if _step_generation != _generation:
		return
	if not _step_sliding_out:
		_out_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_out_tween.tween_property(_band, "position:x", -_step_from, SLIDE_OUT * speed)
		_step_sliding_out = true
		_step_timer.start(maxf(SLIDE_OUT * speed, 0.001))
		return
	_band.hide()
	lines_shown += 1
	_show_next()


## Living Office draws the cue as a speech bubble (P9, 2026-11-17): a rounded paper bubble in dark
## ink, upright, with no gold lines; the speaker's tag sits on it as its header. Every other style
## keeps the dark slanted band with its gold top and bottom lines (Broadcast's decision D2). Only the
## look changes: the same timing, the same words, tap to skip. Called for every line, so a switch of
## style never leaves the other look behind.
func _skin_for_style(side: int) -> void:
	if CityLook.active():
		# A city's cue is a lit frame on its dark ground, blue for the player's side and pink for the other.
		var lit := CityLook.frame_box(1 if side == Side.OPPONENT else 0)
		for edge: String in ["left", "right", "top", "bottom"]:
			lit.set("content_margin_" + edge, _band_box.get("content_margin_" + edge))
		_band.add_theme_stylebox_override("panel", lit)
		_line.add_theme_color_override("font_color", CityLook.colour("brief_ink"))
		_line.add_theme_font_size_override("font_size", LevelBriefingStyles.px(17.0))   # the mock-ups' spoken line, so both faces stay clear
		_detail.add_theme_font_size_override("font_size", LevelBriefingStyles.px(13.5))
		_speaker.add_theme_font_size_override("font_size", LevelBriefingStyles.px(13.5))
		_line.add_theme_constant_override("outline_size", 0)
		_detail.add_theme_color_override("font_color", CityLook.colour("brief_muted"))
		return
	_band.add_theme_stylebox_override("panel", _band_box)
	if UiStyle.look_id() == UiStyles.LIVING_OFFICE:
		_band_box.bg_color = UiStyle.colour("paper", Color(1, 0.97, 0.92))
		_band_box.border_width_top = 0
		_band_box.border_width_bottom = 0
		_band_box.set_corner_radius_all(40)
		_band_box.skew = Vector2.ZERO
		_band_box.shadow_size = 12
		var ink := UiStyle.colour("ink_on_paper", Color(0.17, 0.11, 0.07))
		_line.add_theme_color_override("font_color", ink)
		_line.add_theme_constant_override("outline_size", 0)
		_detail.add_theme_color_override("font_color", ink)
		return
	if UiStyle.current() == UiStyles.WOODBLOCK:
		# A hanging scroll: paper between two rods, in dark ink.
		_band_box.bg_color = UiStyle.colour("paper", Color(0.97, 0.94, 0.88))
		_band_box.border_color = UiStyle.colour("scroll_rod", Color(0.42, 0.29, 0.17))
		_band_box.border_width_top = 14
		_band_box.border_width_bottom = 14
		_band_box.set_corner_radius_all(0)
		_band_box.skew = Vector2.ZERO
		_band_box.shadow_size = 10
		var ink := UiStyle.colour("ink", Color(0.11, 0.1, 0.09))
		_line.add_theme_color_override("font_color", ink)
		_line.add_theme_constant_override("outline_size", 0)
		_detail.add_theme_color_override("font_color", UiStyle.colour("ink_quiet", ink))
		return
	_band_box.bg_color = BAND_COLOUR
	_band_box.border_width_top = 8
	_band_box.border_width_bottom = 8
	_band_box.set_corner_radius_all(0)
	_band_box.shadow_size = 18
	_line.remove_theme_color_override("font_color")
	_line.add_theme_constant_override("outline_size", 10)
	_detail.add_theme_color_override("font_color", DETAIL_COLOUR)


func _present(entry: Dictionary) -> void:
	var colour := OPPONENT_COLOUR
	match int(entry["side"]):
		PLAYER: colour = PLAYER_COLOUR
		PHASE: colour = PHASE_COLOUR
	_tag_box.bg_color = colour
	var edge: Color = entry.get("edge", Color(0.0, 0.0, 0.0, 0.0))
	_band_box.border_color = edge if edge.a > 0.0 else EDGE_COLOUR
	# Slanted the way the speaker is facing: forward for the player, back
	# for the other side.
	# SlantBar.SLANT is the same angle, so the score bars always match.
	_band_box.skew = Vector2(0.0 if entry["side"] == PHASE
		else (SlantBar.SLANT if entry["side"] == PLAYER else -SlantBar.SLANT), 0.0)
	_line.remove_theme_font_size_override("font_size")   # a long line before this one may have been set smaller
	_skin_for_style(int(entry["side"]))
	_speaker.text = str(entry["speaker"])
	_limit_tag_width()
	_tag.visible = not _speaker.text.is_empty()
	_tag.size_flags_horizontal = (Control.SIZE_SHRINK_CENTER if entry["side"] == PHASE
		else (Control.SIZE_SHRINK_END if entry["side"] == OPPONENT or bool(entry.get("tag_right", false)) else Control.SIZE_SHRINK_BEGIN))
	_line.text = str(entry["line"])
	_detail.text = str(entry["detail"])
	_detail.visible = not _detail.text.is_empty()


## The band is exactly as wide as the screen minus SIDE_MARGIN on each edge,
## and exactly as tall as its text, centred a little above the middle. Sized
## by hand every time: a wrapping label measured before it knows its width
## reports itself as thousands of pixels tall, and the band would fill the
## screen.
func _fit_band(width: float) -> void:
	var band_width := width - SIDE_MARGIN * 2.0
	var text_width := band_width - _band_box.content_margin_left - _band_box.content_margin_right
	_text_width = text_width
	_limit_tag_width()
	for label: Label in [_line, _detail]:
		label.custom_minimum_size.x = text_width
		label.size = Vector2(text_width, 0.0)   # a wrap is measured at its current width
	_shrink_long_line(text_width)
	_fit_height()


## A long line is set smaller, down to the size of ordinary text, until its words take no more than their share of the screen's height
## (Balance "Cue: Largest Text Height Share", 2026-12-29: a visitor's 45-word answer ran off the bottom). Measured with the font, because
## a wrapped label only knows its own height a frame later.
func _shrink_long_line(text_width: float) -> void:
	var tallest := get_viewport_rect().size.y * Levers.num("cue_largest_text_height_share")
	var smallest := get_theme_font_size("font_size", "Label")   # asked of the banner: the line itself would answer with its own size
	var font := _line.get_theme_font("font")
	var normal := _line.get_theme_font_size("font_size")
	var gap := _line.get_theme_constant("line_spacing")
	var font_size := normal
	while font_size > smallest:
		var words := font.get_multiline_string_size(_line.text, HORIZONTAL_ALIGNMENT_CENTER, text_width, font_size).y
		var lines := roundf(words / font.get_string_size("A", HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).y)
		if lines * (font.get_height(font_size) + gap) <= tallest:   # a label sets every line at the font's full height
			break
		font_size = maxi(font_size - 2, smallest)
	if font_size < normal:
		_line.add_theme_font_size_override("font_size", font_size)
		_line.size = Vector2(text_width, 0.0)


## The width the band's text may take, set by _fit_band().
var _text_width := 0.0


## A speaker's name never makes the band wider than the screen (2026-11-12,
## Cameron's phone screenshot: "Ainu Language and Culture Foundation
## Representative" pushed the whole band off the right edge). A name that fits
## keeps its own width; a longer one is given the band's text width and wraps
## onto a second line inside its tag.
func _limit_tag_width() -> void:
	_speaker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _text_width <= 0.0 or _speaker.text.is_empty():
		_speaker.custom_minimum_size.x = 0.0
		return
	var font := _speaker.get_theme_font("font")
	var font_size := _speaker.get_theme_font_size("font_size")
	var natural := font.get_string_size(_speaker.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
	var room := _text_width - _tag_box.content_margin_left - _tag_box.content_margin_right
	_speaker.custom_minimum_size.x = minf(natural + 4.0, maxf(room, 1.0))


## The top and bottom of the zone the band may occupy on a screen of this height.
static func zone(screen_height: float, centre: float = BAND_CENTRE) -> Vector2:
	return Vector2(screen_height * centre - BAND_ROOM, screen_height * centre + BAND_ROOM)


## Where this banner sits, as a share of the screen's height (default
## BAND_CENTRE). A screen with its own arrangement moves it (the Office Hours
## screen drops it over the choices, 2026-11-07).
var centre := BAND_CENTRE


func set_centre(share: float) -> void:
	centre = share
	_fit_height()


## Shrinks or grows the band to what its text needs now. Also called
## whenever that changes, because a label re-wraps a frame later and a
## control never gets smaller on its own.
func _fit_height() -> void:
	var height := _band.get_combined_minimum_size().y
	_band.size = Vector2(get_viewport_rect().size.x - SIDE_MARGIN * 2.0, height)
	_band.position.y = get_viewport_rect().size.y * centre - height / 2.0


## The flash and the jolt that make a line land rather than appear.
func _impact() -> void:
	_flash.color = Color(1, 1, 1, 0.35)
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", 0.0, 0.25 * speed)

	# The whole layer jolts, not the band, so the band's own place (which
	# _fit_height() may still be settling) is never overwritten.
	_shake_tween = create_tween()
	for offset: float in [14.0, -10.0, 6.0, 0.0]:
		_shake_tween.tween_property(self, "position:y", offset, 0.035 * speed)


func _on_band_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		skip()
		accept_event()


# ---------------------------------------------------------------------------
# Building
# ---------------------------------------------------------------------------

func _build() -> void:
	_flash = ColorRect.new()
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The click block lies under the band: invisible, swallows every tap while it is up (see block_input).
	_blocker = Control.new()
	_blocker.name = "ClickBlock"
	_blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_blocker.hide()
	add_child(_blocker)

	_flash.color = Color(1, 1, 1, 0)
	add_child(_flash)

	_band = PanelContainer.new()
	_band.name = "Band"
	# Placed and sized by _fit_band(), not by anchors.
	_band.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_band.minimum_size_changed.connect(_fit_height)
	_band.mouse_filter = Control.MOUSE_FILTER_STOP
	_band.gui_input.connect(_on_band_input)
	_band_box = StyleBoxFlat.new()
	_band_box.bg_color = BAND_COLOUR
	_band_box.border_width_top = 8
	_band_box.border_width_bottom = 8
	_band_box.content_margin_left = 70
	_band_box.content_margin_right = 70
	_band_box.content_margin_top = 26
	_band_box.content_margin_bottom = 30
	_band_box.shadow_color = Color(0, 0, 0, 0.5)
	_band_box.shadow_size = 18
	_band.add_theme_stylebox_override("panel", _band_box)
	add_child(_band)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band.add_child(column)

	_tag = PanelContainer.new()
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag_box = StyleBoxFlat.new()
	_tag_box.set_corner_radius_all(8)
	_tag_box.content_margin_left = 24
	_tag_box.content_margin_right = 24
	_tag_box.content_margin_top = 4
	_tag_box.content_margin_bottom = 6
	_tag.add_theme_stylebox_override("panel", _tag_box)
	column.add_child(_tag)

	_speaker = Label.new()
	_speaker.theme_type_variation = "CueSpeaker"
	_speaker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.add_child(_speaker)

	_line = Label.new()
	_line.name = "Line"
	_line.theme_type_variation = "CueBanner"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_line.add_theme_constant_override("outline_size", 10)
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_line)

	_detail = Label.new()
	_detail.theme_type_variation = "HeaderLabel"
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail.add_theme_color_override("font_color", DETAIL_COLOUR)
	_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_detail)

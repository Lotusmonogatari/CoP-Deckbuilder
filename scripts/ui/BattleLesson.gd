class_name BattleLesson
extends Control
## The guided lesson over a beginner's first arena, and the small cards that follow it (2026-12-30, Cameron: only what is true in
## nearly every arena). The arena is a real one: the lesson dims the screen round one thing at a time, and on two steps the player
## plays the card in the light, which is what moves the lesson on.
##
##   1 the bar   2 a Gain card   3 when the two sides meet (an example bar)   4 an Opponent card   5 the opponent's plan
##
## It waits whenever anything else has the screen: a move landing, a spoken line, a card held up or opened. It never touches the
## rules, except that the two cards it asks for change places with others in the opening hand (LessonCards).

const BAR := "bar"
const GAIN := "gain"
const MEET := "meet"
const HIT := "hit"
const TURN := "turn"

var _screen: Control
var _engine: BattleEngine
var _hand: HandPresenter
var _parts := {}
## The steps still to come, the first of them on screen; and how many there are in all, for the tag.
var _steps: Array[String] = []
var _count := 0
var _cards := {}
## The small cards waiting (RunBeginner.GAFFE, RunBeginner.PRESS).
var _notes: Array[String] = []
var _card: LessonCard = null
var _shown := ""
var _quiet := 0.0
var _veils: Array[ColorRect] = []
var _edge: Panel


func _init() -> void:
	name = "BattleLesson"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 45   # over the raised cards, under the spoken line (50) and a landing move (60)


## `parts`: bar, gaffe, plan (Controls to light), quiet (a Callable: nothing else has the screen), choose (a Callable that raises a card).
func setup(screen: Control, engine: BattleEngine, hand: HandPresenter, parts: Dictionary) -> void:
	_screen = screen
	_engine = engine
	_hand = hand
	_parts = parts
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in 4:
		var veil := ColorRect.new()
		var shade := PopupCardStyles.scrim()
		veil.color = Color(shade.r, shade.g, shade.b, maxf(shade.a, 0.7))
		veil.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(veil)
		_veils.append(veil)
	_edge = Panel.new()
	_edge.name = "LessonLight"
	_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = CueBanner.EDGE_COLOUR
	box.set_border_width_all(8)
	box.set_corner_radius_all(10)
	_edge.add_theme_stylebox_override("panel", box)
	add_child(_edge)
	hide()
	EventBus.card_played.connect(_on_card_played)


## Looks at the arena that has just opened: starts the lesson when it is due and this room has two sides, and queues the press card.
func begin() -> void:
	if RunBeginner.lesson_due(GameState) and teaches(_engine):
		_cards = LessonCards.find(_engine)
		LessonCards.bring(_engine.state, [str(_cards["gain"]), str(_cards["hit"])] as Array[String])
		_steps = [BAR]
		if not str(_cards["gain"]).is_empty():
			_steps.append_array([GAIN, MEET] as Array[String])
		if not str(_cards["hit"]).is_empty():
			_steps.append(HIT)
		_steps.append(TURN)
		_count = _steps.size()
	elif _engine.is_press_conference() and RunBeginner.note_due(GameState, RunBeginner.PRESS):
		_notes.append(RunBeginner.PRESS)


## A room for the lesson: the player's side, an opponent's side, and people between them, at the very start.
static func teaches(engine: BattleEngine) -> bool:
	return engine.state.bar != null and engine.state.bar.model == BarModel.Model.SHARED_POOL and not engine.state.bar.reduce_does_nothing() \
		and engine.state.turn == 1 and engine.state.opponent_index == 0 and engine.state.cards_played_this_turn == 0


func is_teaching() -> bool:
	return not _steps.is_empty()


## The step or small card that is up now, "" when there is none.
func current() -> String:
	if is_teaching():
		return _steps[0]
	return _notes[0] if not _notes.is_empty() else ""


func _process(delta: float) -> void:
	var want := current()
	if want.is_empty() or _engine.state.is_over():
		hide()
		return
	if not (_parts["quiet"] as Callable).call():
		_quiet = 0.0
		hide()
		return
	_quiet += delta
	if _quiet < Levers.num("beginner_lesson_pause_seconds"):
		return
	if _shown != want:
		_build(want)
	if want == GAIN or want == HIT:
		(_parts["choose"] as Callable).call(str(_cards[want]))
	show()
	_lay_out()


func _lay_out() -> void:
	var hole := _light_on(_shown)
	if hole.has_area():
		hole = Rect2(hole.position - global_position, hole.size).grow(14.0)
	_card.place(size, hole)
	# At a large text size a long card can need the light's own place: then the whole screen is dimmed, and nothing half covered is lit.
	if _card.get_rect().intersects(hole):
		hole = Rect2()
	_edge.visible = hole.has_area()
	var far := size
	var rects: Array[Rect2] = [Rect2(0, 0, far.x, hole.position.y), Rect2(0, hole.end.y, far.x, far.y - hole.end.y),
		Rect2(0, hole.position.y, hole.position.x, hole.size.y), Rect2(hole.end.x, hole.position.y, far.x - hole.end.x, hole.size.y)]
	for i in 4:
		_veils[i].position = rects[i].position
		_veils[i].size = rects[i].size.max(Vector2.ZERO)
	_edge.position = hole.position
	_edge.size = hole.size


## What the step is about, in screen coordinates.
func _light_on(step: String) -> Rect2:
	match step:
		GAIN, HIT:
			var view := _hand.view_for(str(_cards[step]))
			return view.get_global_rect() if view != null else Rect2()
		TURN: return (_parts["plan"] as Control).get_global_rect()
		RunBeginner.GAFFE: return (_parts["gaffe"] as Control).get_global_rect()
	return (_parts["bar"] as Control).get_global_rect()


# --- The cards ---------------------------------------------------------------------------------------------------------------------

func _build(step: String) -> void:
	if _card != null:
		_card.queue_free()
	_shown = step
	var words := words_of(step, {"limit": _engine.state.gaffe_limit})
	var rows: Array[Control] = [LessonCard.words(words[1])]
	if step == MEET:
		rows.append(_example_bar())
	var tag := Text.say("beginner.lesson_count", {"n": _count - _steps.size() + 1, "count": _count}) if is_teaching() else Text.say("beginner.note_tag")
	_card = LessonCard.make(tag, words[0], rows)
	if is_teaching():
		_card.add_button("SkipLesson", Text.say("beginner.lesson_skip"), _skip, false)
	if step != GAIN and step != HIT:
		_card.add_button("ContinueLesson", Text.say("beginner.continue"), _next, true)
	add_child(_card)


## [heading, body] of a step or a small card; How to Play lists the steps with the same words.
static func words_of(step: String, tokens: Dictionary = {}) -> Array[String]:
	match step:
		BAR: return [Text.say("beginner.lesson_bar_title"), Text.say("beginner.lesson_bar_body")]
		GAIN: return [Text.say("beginner.lesson_gain_title"), Text.say("beginner.lesson_gain_body")]
		MEET: return [Text.say("beginner.lesson_meet_title"), Text.say("beginner.lesson_meet_body")]
		HIT: return [Text.say("beginner.lesson_hit_title"), Text.say("beginner.lesson_hit_body")]
		TURN: return [Text.say("beginner.lesson_turn_title"), Text.say("beginner.lesson_turn_body")]
		RunBeginner.GAFFE: return [Text.say("beginner.note_gaffe_title"), Text.say("beginner.note_gaffe_body", tokens)]
	return [Text.say("beginner.note_press_title"), Text.say("beginner.note_press_body")]


## A small copy of this arena's own bar with nobody left undecided.
func _example_bar() -> Control:
	var real := _parts["bar"] as SupportBar
	var bar := real.duplicate() as SupportBar
	bar.unique_name_in_owner = false
	bar.name = "ExampleBar"
	bar.custom_minimum_size.y = real.size.y
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mine := Levers.whole("beginner_lesson_example_support")
	var model := BarModel.create(BarModel.Model.SHARED_POOL, 100, 49, mine, 100 - mine)
	bar.ready.connect(func() -> void:
		bar.player_colour = real.player_colour
		bar.opponent_colour = real.opponent_colour
		bar.show_bar(model, true, real.opponent_name, true, true), CONNECT_ONE_SHOT)
	return bar


# --- Moving on ---------------------------------------------------------------------------------------------------------------------

func _next() -> void:
	if is_teaching():
		_steps.pop_front()
		if _steps.is_empty():
			RunBeginner.lesson_done(GameState)
	elif not _notes.is_empty():
		RunBeginner.note_read(GameState, _notes.pop_front())
	_shown = ""
	_quiet = 0.0
	hide()


func _skip() -> void:
	_steps.clear()
	_shown = ""
	RunBeginner.lesson_done(GameState)
	hide()


func _on_card_played(card_id: String, result: Dictionary) -> void:
	if is_teaching():
		if _steps[0] in [GAIN, HIT] and card_id == str(_cards[_steps[0]]):
			_next()
	# A gaffe made during the lesson is explained after it.
	if int((result.get("applied", {}) as Dictionary).get("gaffe", 0)) > 0 and RunBeginner.note_due(GameState, RunBeginner.GAFFE) and not _notes.has(RunBeginner.GAFFE):
		_notes.append(RunBeginner.GAFFE)

extends Control
## Office Hours (ST07): a multiple-choice visitor room.
##
## The screen half of design/proposals/office_hours.md — everything else it
## describes (drawing a visitor pool, drawing each one's question, the rules
## engine, resolving a Reward/Penalty into a real effect) was already built
## and tested; this is what was missing. Deliberately much simpler than
## BattleScreen: no cards, no energy, no hand, no guard, no gaffe meter — one
## visitor at a time asks one already-drawn question, the player picks one of
## its four choices, and the next visitor is next.
##
## Layout, top to bottom:
##   header     "Office Hours 陳情" and "Visitor 2 of 3"
##   portrait   who is in the room (VisitorPresenter)
##   question   what they are asking
##   choices    the four answers
##   footer     Continue, disabled until this visitor has been answered
##
## What they say back lands on the same CueBanner every other spoken line in
## the game uses, from their own (red) side.

const OFFICE_SCENE := StageRouting.OFFICE_SCENE

## Which level/stage to open when no level is in progress — running this
## scene on its own from the editor. LV11 is the first real level whose
## queue includes an Office Hours stage.
@export var level_id: String = "LV11"
@export var stage_id: String = "ST07"

var engine: OfficeHoursEngine = null

var _stage: Dictionary = {}
var _ready_to_play := false

var _visitor_presenter: VisitorPresenter = null
var _messages: MessagePresenter = null
var _banner: CueBanner = null

## True once the current visitor has answered — the footer button reads
## "Continue" and unlocks, and the four choices lock so a second tap cannot
## re-answer someone already spoken to.
var _answered := false

## The largest an organization chip grows.
const CHIP_MAX := 200.0

@onready var _stage_name: Label = %StageName
@onready var _stage_name_jp: Label = %StageNameJP
@onready var _visitor_caption: Label = %VisitorCaption
@onready var _portrait: PlaceholderArt = %Portrait
@onready var _visitor_name: Label = %VisitorName
@onready var _visitor_name_jp: Label = %VisitorNameJP
@onready var _visitor_title: Label = %VisitorTitle
@onready var _question_label: Label = %QuestionLabel
@onready var _choice_a: Button = %ChoiceA
@onready var _choice_b: Button = %ChoiceB
@onready var _choice_c: Button = %ChoiceC
@onready var _choice_d: Button = %ChoiceD
@onready var _continue_button: Button = %ContinueButton
@onready var _background: PlaceholderArt = %Background

@onready var _outcome_panel: PanelContainer = %OutcomePanel
@onready var _outcome_title: Label = %OutcomeTitle
@onready var _outcome_body: Label = %OutcomeBody
@onready var _outcome_close: Button = %OutcomeClose


func _ready() -> void:
	# The picture under everything: BASE_VISITOR.png, else BASE.png (2026-10-31).
	BaseImage.install(self, "VISITOR")
	_background.kind = PlaceholderArt.Kind.BACKGROUND
	_background.show_label = false

	_visitor_presenter = VisitorPresenter.new(_portrait, _visitor_name, _visitor_title, _visitor_name_jp)
	_messages = MessagePresenter.new(%Notice, get_tree())

	_banner = CueBanner.new()
	_banner.name = "CueBanner"
	_banner.block_input = true   # a tap that dismisses a cue must not press a choice behind it
	add_child(_banner)
	QuestionPlate.apply(_question_label)

	_choice_a.pressed.connect(_on_choice.bind("A"))
	_choice_b.pressed.connect(_on_choice.bind("B"))
	_choice_c.pressed.connect(_on_choice.bind("C"))
	_choice_d.pressed.connect(_on_choice.bind("D"))
	_continue_button.pressed.connect(_on_continue)
	_outcome_close.pressed.connect(_on_outcome_closed)
	ConversationStyles.dress(_visitor_name, [_choice_a, _choice_b, _choice_c, _choice_d], _continue_button)

	var outcome_scroll := _outcome_panel.get_node_or_null("Margin/Scroll") as ScrollContainer
	if outcome_scroll != null:
		DragScroll.attach(outcome_scroll)
	_outcome_panel.hide()

	start_visiting()
	_fit_layout.call_deferred()
	if not get_tree().process_frame.is_connected(_fit_layout):   # a tester's report logged this connected twice (2026-11-30)
		get_tree().process_frame.connect(_fit_layout, CONNECT_ONE_SHOT)
	if not get_tree().root.size_changed.is_connected(_fit_layout):
		get_tree().root.size_changed.connect(_fit_layout)


## Lays the screen out (Cameron's sketches, 2026-11-07): the visitor's picture
## is big and centered above the line, filling the office window, with the name
## box over its top left corner; the organization chips sit where the spoken
## line's band normally is; and the question and the choices sit below the
## window, in the plain panel, with the spoken line popping up over them.
## Lays the screen out now and again once the labels have their final line counts (a wrapped label only knows its height after a layout pass).
func _refit() -> void:
	_fit_layout.call_deferred()
	if not get_tree().process_frame.is_connected(_fit_layout):
		get_tree().process_frame.connect(_fit_layout, CONNECT_ONE_SHOT)


func _fit_layout() -> void:
	if not is_inside_tree():
		return
	VisitLayout.fit(self, _visitor_name, _portrait, _background, _continue_button, _banner, false, true)
	_place_effect_chips(get_node_or_null("EffectChips") as Control)


## Builds the room from the level in progress, or the exported level/stage
## when run on its own — the same two routes BattleScreen.start_battle()
## offers.
func start_visiting() -> void:
	if RunLevel.is_in_level(GameState):
		_stage = GameState.level_runner.current_stage()
	else:
		var expanded := BattleSetup.expand_level(DataDB.get_level(level_id))
		_stage = {}
		for stage: Dictionary in expanded.get("stages", []):
			if str(stage.get("stage_id", "")) == stage_id:
				_stage = stage
				break

	if _stage.is_empty():
		_ready_to_play = false
		_messages.say(Text.say("battle.no_stage"))
		StageStartFailure.show_on(self, Text.say("battle.no_stage"))
		return

	_stage_name.text = str(_stage.get("name_en", "Office Hours"))
	_stage_name_jp.text = UiKit.jp(_stage)
	_stage_name_jp.visible = not _stage_name_jp.text.is_empty()   # no Japanese name, nothing shown
	_background.art_id = str(_stage.get("stage_id", ""))
	_fit_stage_name.call_deferred()

	engine = OfficeHoursEngine.new()
	if not engine.setup({"visitors": _stage.get("visitors", [])}):
		_ready_to_play = false
		_choice_a.disabled = true
		_choice_b.disabled = true
		_choice_c.disabled = true
		_choice_d.disabled = true
		var why := Text.say("office_hours.cannot_start",
			{"problems": "\n• ".join(Array(engine.setup_problems))})
		_messages.say(why)
		StageStartFailure.show_on(self, why)
		return

	_ready_to_play = true
	GameState.mid_stage = RunLevel.is_in_level(GameState)
	Audio.play_music("music_office")
	_show_visitor()


## A stage name that fits on one line stays on one line, with its Japanese
## accent right beside it; only a name too long for the header wraps, the
## same rule and reasoning as BattleScreen._fit_stage_name() (2026-09-27
## playtest fix #1) — this screen's own header never got the same fix, so
## a long title (e.g. "Party Steering Committee Check-In") pushed the
## visitor counter off the right edge of the screen (2026-09-28 UI review).
func _fit_stage_name() -> void:
	var header := _stage_name.get_parent().get_parent() as Control
	var font := _stage_name.get_theme_font("font")
	var font_size := _stage_name.get_theme_font_size("font_size")
	var needed := font.get_string_size(_stage_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var room := header.size.x - _visitor_caption.get_combined_minimum_size().x \
		- _stage_name_jp.get_combined_minimum_size().x - 48.0
	var wrap := needed > room
	_stage_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	_stage_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL if wrap else Control.SIZE_FILL


func _show_visitor() -> void:
	_answered = false
	var visitor := engine.current_visitor()
	var question := engine.current_question()

	_visitor_presenter.show_visitor(visitor)
	_visitor_caption.text = Text.say("caption.opponent",
		{"number": engine.visitor_index() + 1, "total": engine.visitor_count()})
	_question_label.text = str(question.get("question_text", ""))

	_choice_a.text = str(question.get("choice_a", ""))
	_choice_b.text = str(question.get("choice_b", ""))
	_choice_c.text = str(question.get("choice_c", ""))
	_choice_d.text = str(question.get("choice_d", ""))
	for choice: Button in [_choice_a, _choice_b, _choice_c, _choice_d]:
		# "Send a staff member" cannot be picked with no staff hired.
		choice.disabled = StaffDelegation.blocked(choice.text,
			DataDB.rules.get("staff_delegation_phrases", []), GameState.staff_hired)
	# What a choice costs on the spot (hours, Funds, an item), 2026-10-31: shown
	# on the button, and the button greyed out with the reason when it cannot
	# be paid.
	for pair: Array in [[_choice_a, "a"], [_choice_b, "b"], [_choice_c, "c"], [_choice_d, "d"]]:
		var button: Button = pair[0]
		var commitments := Commitments.of(question, "commitment_" + str(pair[1]))
		if commitments.is_empty():
			continue
		button.text = RunInventory.commitment_label(GameState, button.text, commitments)
		var why := RunInventory.commitment_refusal(GameState, commitments)
		if not why.is_empty():
			button.text += "\n" + why
			button.disabled = true

	_continue_button.disabled = true
	_continue_button.text = Text.say("office_hours.continue")
	# Each question has its own length: the window gives up (or takes back) room so Continue stays on the screen at Large text.
	_refit()
	_speak_question.call_deferred()


## The visitor says their question aloud as a cue, as every other spoken line is (the question also stays
## printed on its plate for reading).
func _speak_question() -> void:
	if _banner == null or engine == null or _answered:
		return
	_banner.say(CueBanner.OPPONENT, str(engine.current_visitor().get("name_en", "")),
		str(engine.current_question().get("question_text", "")))


func _on_choice(letter: String) -> void:
	if not _ready_to_play or _answered or engine == null:
		return
	_answered = true
	for choice: Button in [_choice_a, _choice_b, _choice_c, _choice_d]:
		choice.disabled = true
	_continue_button.disabled = false

	var question := engine.current_question()
	var kept_text: Variant = question.get("promise_kept_text_" + letter.to_lower())
	var commitments := Commitments.of(question, "commitment_" + letter.to_lower())
	var visitor_here := engine.current_visitor()
	var paid := RunInventory.pay_commitments(GameState, commitments,
		str(engine.current_visitor().get("name_en", "")),
		GameState._first_pleased_org(question.get("effects_" + letter.to_lower())),
		{"person": {"id": str(visitor_here.get("visitor_id", "")), "name": str(visitor_here.get("name_en", "")), "title": str(visitor_here.get("title", ""))}}.merged(
			{"kept_text": str(kept_text)} if kept_text != null and not str(kept_text).is_empty() else {}))
	_show_commit_note(RunInventory.commitment_note(GameState, commitments, paid))
	var result := engine.answer(letter)
	var correct := bool(result.get("correct", false))
	_visitor_presenter.react(correct)

	var visitor := engine.current_visitor()
	_banner.clear()   # the question's band gives way to the reply
	_banner.say(CueBanner.OPPONENT, str(visitor.get("name_en", "")),
		str(result.get("response_text", "")), RunAccusations.fill_visitor_pronouns(GameState, str(result.get("reaction", "")), visitor))

	# Applied the moment it is actually worth something to the player, not
	# batched up for the end of the room — the same reason a card's own
	# effect lands the instant it is played rather than at end of turn.
	var entries: Array = result.get("reward", []) if correct else result.get("penalty", [])
	if not entries.is_empty():
		RunMeta.apply_visitor_reward_entries(GameState, entries)
		_show_effect_chips(GameState.last_visitor_effects)


## What the choice cost or promised, said under the choices once it is made
## (hours that passed, the promise recorded, Funds spent). Built on first use.
func _show_commit_note(text: String) -> void:
	var column := _choice_a.get_parent().get_parent()
	var note := column.get_node_or_null("CommitNote") as Label
	if note == null:
		note = Label.new()
		note.name = "CommitNote"
		note.theme_type_variation = &"SmallLabel"
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(note)
		column.move_child(note, _choice_a.get_parent().get_index() + 1)
	note.text = text
	note.visible = not text.is_empty()
	# The note adds lines under the choices (a promise at Large text is two or three): the picture gives up the room they take
	# rather than pushing Continue off the bottom of the screen (a tester's report, 2026-11-28).
	_refit()


func _on_continue() -> void:
	Haptics.confirm()
	var note := _choice_a.get_parent().get_parent().get_node_or_null("CommitNote") as Label
	if note != null:
		note.hide()
	_clear_effect_chips()
	if not _ready_to_play or not _answered or engine == null:
		return
	# The last reply's band comes down with Continue: it sits over the middle
	# of the screen, where the next visitor's choices now are (2026-11-05).
	_banner.clear()
	engine.advance()
	if engine.is_finished():
		_show_outcome()
	else:
		_show_visitor()


func _show_outcome() -> void:
	var outcome := engine.outcome()
	_outcome_title.text = Text.say("office_hours.done")
	_outcome_body.text = Text.say("office_hours.summary", {"visited": outcome.get("visited", 0)})
	StageWorth.add_to(_outcome_body, _stage)

	# Same three-way label OutcomePresenter's own button uses — reused
	# directly rather than re-worked out here, since "which stage is last"
	# is its logic to own, not this screen's to duplicate.
	_outcome_close.text = (Text.say("outcome.close") if not RunLevel.is_in_level(GameState)
		else (Text.say("outcome.back_to_office") if OutcomePresenter.is_last_stage_of_level()
			else OutcomePresenter.next_stop_label()))

	ResultCard.dress(_outcome_panel, _outcome_title, _outcome_close)
	_outcome_panel.show()


## The organizations an answer moved, as chips under the visitor's reply. They
## stay until the next answer or the end of the room.
func _show_effect_chips(effects: Array) -> void:
	_clear_effect_chips()
	var merged := OrgChip.merged(effects)
	if merged.is_empty():
		return
	# Sized to the row they have to fill: as large as fits, up to a third of the
	# width, never smaller than the usual chip.
	var width := ($Safe/Column as Control).size.x
	var gap := 12.0
	var size := clampf((width - gap * float(merged.size() - 1)) / float(merged.size()),
		OrgChip.CHIP_SIZE, CHIP_MAX)
	var chips := OrgChip.row(merged, false, size)
	chips.name = "EffectChips"
	chips.alignment = FlowContainer.ALIGNMENT_CENTER
	add_child(chips)
	_place_effect_chips.call_deferred(chips)


## Centers the chip row across the screen where the spoken line's band
## normally sits (Cameron, 2026-11-07).
func _place_effect_chips(chips: Control) -> void:
	if chips == null or not is_instance_valid(chips):
		return
	var column := ($Safe/Column as Control).get_global_rect()
	var here := get_global_rect()
	var middle := get_viewport_rect().size.y * CueBanner.BAND_CENTRE
	var chip_height := 0.0
	if chips.get_child_count() > 0:
		chip_height = (chips.get_child(0) as Control).custom_minimum_size.y
	chips.anchor_left = 0.0
	chips.anchor_right = 0.0
	chips.anchor_top = 0.0
	chips.anchor_bottom = 0.0
	chips.offset_left = column.position.x - here.position.x
	chips.offset_right = column.end.x - here.position.x
	chips.offset_top = middle - here.position.y - chip_height / 2.0
	chips.offset_bottom = chips.offset_top + 10.0


func _clear_effect_chips() -> void:
	var old := get_node_or_null("EffectChips")
	if old != null:
		old.free()


func _on_outcome_closed() -> void:
	_clear_effect_chips()
	_messages.clear()
	_banner.clear()

	if not RunLevel.is_in_level(GameState):
		get_tree().quit()
		return

	if not _ready_to_play:
		RunLevel.end_level(GameState)
		SceneChange.to(get_tree(), OFFICE_SCENE)
		return

	# Office Hours cannot be lost (design/proposals/office_hours.md §4 point
	# 6) — finishing it is always a win, worth whatever the stage's own
	# win_delta_* fields say, same as any other stage.
	var level_over := RunLevel.finish_stage(GameState, LevelRunner.WON)

	if level_over:
		RunLevel.end_level(GameState)
		SceneChange.to(get_tree(), OFFICE_SCENE)
	else:
		StageRouting.go_to_next_stage(get_tree(), StageRouting.VISITOR_SCENE)

extends Control
## The member visit (influence building, 2026-10-19). Laid out like Office
## Hours (VisitorScreen) but with its own flow: an offer the player may skip,
## a researcher's briefing when one is senior enough, a few questions answered
## in rhetorical styles, then the rapport that sets how the one-on-one fight
## opens. The next stage is that fight (ST261).
##
## Everything it shows was drawn when the patron level was built
## (PatronLevel.build_visit) and lives in stage["visit"].

const OFFICE_SCENE := StageRouting.OFFICE_SCENE

## Text-tab keys, written out so the exporter can check each one exists.
const STYLE_KEYS := {
	"Earnest": "visit.style.earnest", "Emotional": "visit.style.emotional", "Appeal": "visit.style.appeal",
	"Data Driven": "visit.style.data_driven", "Divisive": "visit.style.divisive", "Duplicitous": "visit.style.duplicitous",
}
const BRIEF_KEYS := ["visit.brief_1", "visit.brief_2", "visit.brief_3"]
const REACT_KEYS := {
	"strong": ["visit.react_strong_1", "visit.react_strong_2", "visit.react_strong_3"],
	"medium": ["visit.react_medium_1", "visit.react_medium_2", "visit.react_medium_3"],
	"weak": ["visit.react_weak_1", "visit.react_weak_2", "visit.react_weak_3"],
}

var _stage: Dictionary = {}
var _visit: Dictionary = {}
var _member: Dictionary = {}
var _index := 0
var _answered := false
var _phase := "offer"          ## "offer", "questions" or "done"
var _ready_to_play := false

var _messages: MessagePresenter = null
var _banner: CueBanner = null

@onready var _stage_name: Label = %StageName
@onready var _stage_name_jp: Label = %StageNameJP
@onready var _visitor_caption: Label = %VisitorCaption
@onready var _portrait: PlaceholderArt = %Portrait
@onready var _visitor_name: Label = %VisitorName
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
	# The picture under everything: BASE_VISIT.png, else BASE.png (2026-10-31).
	BaseImage.install(self, "VISIT")
	_background.kind = PlaceholderArt.Kind.BACKGROUND
	_background.show_label = false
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
	_start()
	_fit_layout.call_deferred()
	get_tree().process_frame.connect(_fit_layout, CONNECT_ONE_SHOT)
	get_tree().root.size_changed.connect(_fit_layout)


## The same layout as Office Hours: a big picture on top, the question and the
## choices below it (2026-11-13). See VisitLayout.
func _fit_layout() -> void:
	VisitLayout.fit(self, _visitor_name, _portrait, _background, _continue_button, _banner)


func _start() -> void:
	if not RunLevel.is_in_level(GameState):
		_fail()
		return
	_stage = GameState.level_runner.current_stage()
	_visit = RunLevel.current_visit(GameState)
	if _stage.is_empty() or _visit.is_empty():
		_fail()
		return
	_member = DataDB.get_opponent(str(_visit.get("opp_id", "")))
	GameState.meet_character(str(_visit.get("opp_id", "")))   # Characters list
	_stage_name.text = str(_stage.get("name_en", ""))
	_stage_name_jp.text = UiKit.jp(_stage)
	_stage_name_jp.visible = not _stage_name_jp.text.is_empty()   # no Japanese name, nothing shown
	_background.art_id = str(_stage.get("stage_id", ""))
	_portrait.kind = PlaceholderArt.Kind.CHARACTER
	_portrait.art_id = str(_visit.get("opp_id", ""))
	_portrait.expression = ArtLoader.NEUTRAL
	_visitor_name.text = str(_visit.get("member_name", ""))
	_visitor_title.text = str(_visit.get("party_name", ""))
	_ready_to_play = true
	GameState.mid_stage = true
	Audio.play_music("music_office")
	_show_offer()


func _fail() -> void:
	_ready_to_play = false
	var why := Text.say("battle.no_stage")
	_messages.say(why)
	StageStartFailure.show_on(self, why)


# ---------------------------------------------------------------------------
# The offer (and the researcher's briefing)
# ---------------------------------------------------------------------------

func _show_offer() -> void:
	_phase = "offer"
	_visitor_caption.text = ""
	_question_label.text = Text.say("visit.offer_text", {
		"name": str(_visit.get("member_name", "")), "party": str(_visit.get("party_name", ""))})
	_choice_a.text = Text.say("visit.take")
	_choice_b.text = Text.say("visit.skip")
	_choice_c.visible = false
	_choice_d.visible = false
	_choice_a.disabled = false
	_choice_b.disabled = false
	_continue_button.disabled = true
	_continue_button.text = Text.say("visit.continue")
	var briefing := briefing_text()
	if not briefing.is_empty():
		_banner.say(CueBanner.PLAYER, _researcher_name(), briefing)


## The Policy Research Assistant's briefing on the member's preferred styles,
## in natural speech. Empty when no researcher is hired or the one hired is
## below the staff rank the lever asks for.
func briefing_text() -> String:
	if not MpVisit.briefing_available(GameState.staff_hired, Levers.whole("mp_visit_briefing_staff_rank"), DataDB.staff_role_for(DataDB.JOB_BRIEFS)):
		return ""
	var styles := MpVisit.favored_styles(_member)
	if styles.is_empty():
		return ""
	var phrases: Array[String] = []
	for style: String in styles:
		phrases.append(Text.say(STYLE_KEYS[style]))
	var args := {"staff": _researcher_name(), "name": str(_visit.get("member_name", ""))}
	for position in range(phrases.size()):
		args[["first", "second", "third"][position]] = phrases[position]
	return Text.say(BRIEF_KEYS[phrases.size() - 1], args)


func _researcher_name() -> String:
	var hired: Dictionary = GameState.staff_hired.get(DataDB.staff_role_for(DataDB.JOB_BRIEFS), {})
	return str(DataDB.get_staff(str(hired.get("staff_id", ""))).get("name", ""))


# ---------------------------------------------------------------------------
# The questions
# ---------------------------------------------------------------------------

func _show_question() -> void:
	_phase = "questions"
	_answered = false
	var questions: Array = _visit.get("questions", [])
	var question: Dictionary = questions[_index]
	_visitor_caption.text = Text.say("visit.caption", {"number": _index + 1, "total": questions.size()})
	_question_label.text = str(question.get("text", ""))
	# The member asks it aloud as a cue, too (it stays printed on its plate).
	_banner.clear()
	_banner.say(CueBanner.OPPONENT, str(_visit.get("member_name", "")), str(question.get("text", "")))
	var buttons: Array[Button] = [_choice_a, _choice_b, _choice_c, _choice_d]
	var choices: Array = question.get("choices", [])
	for slot in range(buttons.size()):
		buttons[slot].visible = slot < choices.size()
		buttons[slot].disabled = false
		if slot < choices.size():
			buttons[slot].text = str((choices[slot] as Dictionary).get("text", ""))
	_continue_button.disabled = true
	_portrait.expression = ArtLoader.NEUTRAL


func _on_choice(letter: String) -> void:
	if not _ready_to_play:
		return
	if _phase == "offer":
		if letter == "A":
			_visit["taken"] = true
			_index = 0
			_show_question()
		else:
			RunLevel.skip_member_visit(GameState)
			_leave_to_next_stage()
		return
	if _phase != "questions" or _answered:
		return
	_answered = true
	for button: Button in [_choice_a, _choice_b, _choice_c, _choice_d]:
		button.disabled = true
	_continue_button.disabled = false
	var question: Dictionary = (_visit.get("questions", []) as Array)[_index]
	var picked: Dictionary = {}
	for choice: Dictionary in question.get("choices", []):
		if str(choice.get("letter", "")) == letter:
			picked = choice
	var grade := str(picked.get("grade", MpVisit.WEAK))
	_visit["rapport"] = int(_visit.get("rapport", 0)) + MpVisit.points(grade,
		Levers.whole("mp_visit_strong_points"),
		Levers.whole("mp_visit_medium_points"),
		Levers.whole("mp_visit_weak_points"))
	_portrait.expression = ArtLoader.GAINING if grade == MpVisit.STRONG else (ArtLoader.NEUTRAL if grade == MpVisit.MEDIUM else ArtLoader.DAMAGED)
	var tone := "strong" if grade == MpVisit.STRONG else ("medium" if grade == MpVisit.MEDIUM else "weak")
	_banner.clear()   # the question's band gives way to the reply
	_banner.say(CueBanner.OPPONENT, str(_visit.get("member_name", "")),
		Text.say((REACT_KEYS[tone] as Array)[randi_range(0, 2)], {"name": str(_visit.get("member_name", ""))}))


func _on_continue() -> void:
	Haptics.confirm()
	if not _ready_to_play or _phase != "questions" or not _answered:
		return
	_banner.clear()   # the reply band would cover the next question's choices
	_index += 1
	if _index >= (_visit.get("questions", []) as Array).size():
		_show_done()
	else:
		_show_question()


func _show_done() -> void:
	_phase = "done"
	var rapport := int(_visit.get("rapport", 0))
	var bonus := MpVisit.start_bonus(rapport, Levers.whole("mp_visit_rapport_start_per_point"))
	_outcome_title.text = Text.say("visit.done_title")
	_outcome_body.text = Text.say("visit.done_body", {
		"name": str(_visit.get("member_name", "")),
		"rapport": ("%+d" % rapport), "bonus": ("%+d" % bonus)})
	_outcome_close.text = OutcomePresenter.next_stop_label()
	ResultCard.dress(_outcome_panel, _outcome_title, _outcome_close)
	_outcome_panel.show()


func _on_outcome_closed() -> void:
	_banner.clear()
	_messages.clear()
	# The visit itself cannot be lost; the fight that follows can.
	var level_over := RunLevel.finish_stage(GameState, LevelRunner.WON)
	if level_over:
		RunLevel.end_level(GameState)
		SceneChange.to(get_tree(), OFFICE_SCENE)
	else:
		StageRouting.go_to_next_stage(get_tree(), StageRouting.VISIT_SCENE)


func _leave_to_next_stage() -> void:
	_banner.clear()
	_messages.clear()
	StageRouting.go_to_next_stage(get_tree(), StageRouting.VISIT_SCENE)

extends Control
## The Stage Transition screen (2026-10-01, §7.9): a short beat between two
## stages of the same level — a character drawn from data/transition_cast.
## json speaks, the player replies, in front of a data/transition_
## backgrounds.json pick. Opt-in per stage (stages.json's own
## `show_transition`) and silent when nothing is eligible; see
## StageTransition.gd for the pure pick logic this screen is built on.
##
## StageRouting.go_to_next_stage() only checks the cheap `show_transition`
## flag before routing here — the real pool picks (which speakers, which
## background, which lines) happen once, in this screen's own _ready(), so
## there is exactly one random draw per transition, never two that could
## disagree with each other.
##
## All art is existing art, `neutral` expression, by ID — no new art-loading
## path. Every speaker swap reuses the same portrait slot (ArtBox's own
## SpeakerPortrait), sliding in fresh each time, the same "every qualifying
## speaker, one after another" shape LevelIntroScreen.gd already uses for
## multiple staff cues, extended with a slide.

## How far above the screen's foot the briefing card ends: the Continue button's height, its margin and a gap.
const BRIEFING_CARD_ABOVE_BOTTOM := 190.0
## The gap between the offer's two buttons (the Column's own spacing).
const BUTTON_GAP := 20.0
## Where the cue band sits on this screen (the briefing and the ordinary transitions), as a share of the screen's height: in the lower third, clear
## of the characters (Cameron, 2026-12-07: the character art is the hero; 2026-12-08: ordinary transitions follow).
const BRIEFING_BAND_CENTRE := 0.82
const SLIDE_OFFSET := 500.0
const SLIDE_SECONDS := 0.35
const SLIDE_OUT_SECONDS := 0.2

@export var stage_id: String = "ST02"

@onready var _background: PlaceholderArt = %Background
@onready var _player_portrait: PlaceholderArt = %PlayerPortrait
@onready var _speaker_portrait: PlaceholderArt = %SpeakerPortrait
@onready var _speaker_name: Label = %SpeakerName
@onready var _continue_button: Button = %ContinueButton

var _banner: CueBanner = null
var _stage: Dictionary = {}
var _speakers: Array[Dictionary] = []
var _lines_accounted_for := 0
var _current_speaker_index := -1
var _speaker_rest_x := 0.0


func _ready() -> void:
	_stage = GameState.level_runner.current_stage() if RunLevel.is_in_level(GameState) else DataDB.get_stage(stage_id)

	_offering = not RunVoteRead.vote_briefing_due(GameState) and RunAmendment.offer_due(GameState)
	_continue_button.text = Text.say("amendment.decline" if _offering else "stage_transition.continue")
	_continue_button.pressed.connect(_on_continue)
	ConversationStyles.dress(null, [], _continue_button)
	_hold_continue()

	_player_portrait.kind = PlaceholderArt.Kind.CHARACTER
	_player_portrait.art_id = str(DataDB.player.get("player_id", ""))
	_player_portrait.expression = "neutral"

	_speaker_portrait.kind = PlaceholderArt.Kind.CHARACTER
	_speaker_portrait.expression = "neutral"
	_speaker_portrait.visible = false
	_speaker_name.visible = false

	var rng := RandomNumberGenerator.new()
	# After a won Committee or Caucus in a bill level, the hired Policy Research Assistant (or a party whip) first shows where the vote stands.
	if RunVoteRead.vote_briefing_due(GameState):
		var given := RunVoteRead.take_vote_briefing(GameState)
		var exchange := {} if given.is_empty() else StageTransition.briefing_exchange(DataDB.transition_dialogue,
			str(given["kind"]), str((given["bill"] as Dictionary).get("bill_id", "")), _lean(), rng,
			GameState.transition_memory.get("lines", {}))
		if not exchange.is_empty():
			_start_briefing(given, exchange, rng)
			return
	if _offering:
		_start_offer(rng)
		return
	var hired_ids: Array = []
	# Primaries and extras alike may speak (Cameron, 2026-11-08).
	for staff_id: String in RunStaffHire.all_hired_staff_ids(GameState):
		hired_ids.append(staff_id)
	# A level about a bill opens with the player's thought more often than the
	# flat chance (2026-11-02, Balance "Transition: Bill Level Thought Chance").
	var bill_id := str(_stage.get("bill_id", ""))
	var thought_chance := Levers.whole("transition_player_thought_chance")
	if not bill_id.is_empty():
		thought_chance = Levers.whole("transition_bill_level_thought_chance")
	var result := StageTransition.resolve(
		_stage, StageTransition.without_character(DataDB.transition_cast, _own_opponent_id()), DataDB.transition_backgrounds, DataDB.transition_dialogue, rng, hired_ids,
		thought_chance, bill_id, _lean(), DataDB.component_ids_of(bill_id),
		Levers.whole("transition_staff_speaker_chance"), GameState.transition_memory,
		_opponent_lock())

	if result.is_empty():
		_on_continue()
		return
	_remember(result)
	_lock_opponents(result)

	_background.kind = PlaceholderArt.Kind.BACKGROUND
	_background.art_id = str(result.get("background_id", "")) if not str(result.get("background_id", "")).is_empty() \
		else str(_stage.get("stage_id", ""))
	_background.show_label = false
	_dress_city()

	_speakers = result["speakers"]
	# On the way to a small room, nobody talks of its crowd (PrivateWording; 2026-12-26, Cameron).
	if PrivateWording.is_private(_stage, str(DataDB.get_rule("private_room_types", ""))):
		for speaker: Dictionary in _speakers:
			for part: String in ["character_line", "player_reply"]:
				speaker[part] = PrivateWording.fit(str(speaker.get(part, "")), DataDB.private_wordings)
	_banner = CueBanner.new()
	_banner.name = "CueBanner"
	add_child(_banner)
	_banner.set_centre(BRIEFING_BAND_CENTRE)

	# No one to speak: the player's own passing thought, blue side, no speaker.
	if _speakers.is_empty():
		_banner.say(CueBanner.PLAYER, str(DataDB.player.get("name_en", "")), str(result.get("thought", "")))
		return

	# One layout pass first, so SpeakerPortrait's own anchor-computed rest
	# position is known before anything tries to slide relative to it.
	await get_tree().process_frame
	_speaker_rest_x = _speaker_portrait.position.x
	# The name sits under the speaker's own portrait, on the right, not centred
	# across the whole screen where it read as the player's (2026-11-02).
	_speaker_name.custom_minimum_size.x = _speaker_portrait.size.x
	_speaker_name.size_flags_horizontal = Control.SIZE_SHRINK_END

	_show_speaker(0)
	# A private thought first, when this transition drew one.
	var thought := str(result.get("thought", ""))
	_lead_lines = 0
	if not thought.is_empty():
		_banner.say(CueBanner.PLAYER, str(DataDB.player.get("name_en", "")), thought)
		_lead_lines = 1
	for speaker: Dictionary in _speakers:
		var name := _display_name(str(speaker["character_id"]))
		var side := _banner_side(str(speaker["character_id"]))
		# Hired staff keep the player's blue but name themselves on the right of the cue; the player's own name stays on the left
		# (Cameron, 2026-12-07).
		var staff_speaks := StageTransition.character_kind(str(speaker["character_id"])) != "opponent"
		_banner.say(side, name, str(speaker["character_line"]), "", Color(0.0, 0.0, 0.0, 0.0), staff_speaks)
		if not str(speaker["player_reply"]).is_empty():
			_banner.say(CueBanner.PLAYER, str(DataDB.player.get("name_en", "")), str(speaker["player_reply"]))


## The briefing on where the vote stands (2026-12-07, Cameron): the presenter says their line in front of the room, the player replies, and a card shows
## the vote as it can be read now (the black band of doubt is what the player's rooms and research have not yet cleared).
func _start_briefing(given: Dictionary, exchange: Dictionary, rng: RandomNumberGenerator) -> void:
	_briefing = true
	_set_the_room(rng)
	_add_briefing_card(given["bill"] as Dictionary)
	_present(str(given["presenter"]), exchange)


## Whoever briefs or offers speaks in front of a picture of the coming room.
func _set_the_room(rng: RandomNumberGenerator) -> void:
	var background := PoolPicker.pick(DataDB.transition_backgrounds, "stage_id", str(_stage.get("stage_id", "")), rng)
	_background.kind = PlaceholderArt.Kind.BACKGROUND
	_background.art_id = str(background.get("background_id", "")) if not str(background.get("background_id", "")).is_empty() \
		else str(_stage.get("stage_id", ""))
	_background.show_label = false
	_dress_city()


## Abroad the coming room itself is the picture, across the top, with the city's ground under it (2026-12-25).
func _dress_city() -> void:
	if not CityLook.active():
		return
	if CityLook.abroad():   # at home the corridor on the way stays, dressed in the look the player wears (2026-12-27)
		_background.art_id = str(_stage.get("stage_id", ""))
	CityLook.fit_room(self, _background)


## One person on the player's side says their line and the player answers, in the lower third.
func _present(presenter: String, exchange: Dictionary) -> void:
	var speaker := {"character_id": presenter, "character_line": str(exchange["character_line"]),
		"player_reply": str(exchange["player_reply"]), "line_key": str(exchange["line_key"])}
	_speakers = [speaker]
	_remember({"speakers": _speakers})
	_banner = CueBanner.new()
	_banner.name = "CueBanner"
	add_child(_banner)
	_banner.set_centre(BRIEFING_BAND_CENTRE)
	await get_tree().process_frame
	_speaker_rest_x = _speaker_portrait.position.x
	_speaker_name.custom_minimum_size.x = _speaker_portrait.size.x
	_speaker_name.size_flags_horizontal = Control.SIZE_SHRINK_END
	_show_speaker(0)
	_lead_lines = 0
	# The presenter is on the player's side (staff, or the party's own whip): blue, named on the right.
	_banner.say(CueBanner.PLAYER, _display_name(str(speaker["character_id"])), str(speaker["character_line"]), "",
		Color(0.0, 0.0, 0.0, 0.0), true)
	if not str(speaker["player_reply"]).is_empty():
		_banner.say(CueBanner.PLAYER, str(DataDB.player.get("name_en", "")), str(speaker["player_reply"]))


## The offer to amend the bill before its floor debate (2026-12-23, Cameron): staff put it to the player, and a card says what the amendment
## does, what it takes and what losing it costs. Two buttons answer it; the one that cannot be pressed says why on the card.
func _start_offer(rng: RandomNumberGenerator) -> void:
	_set_the_room(rng)
	var offer := RunAmendment.offer(GameState)
	var presenter := RunAmendment.presenter(GameState)
	var exchange := StageTransition.briefing_exchange(DataDB.transition_dialogue, StageTransition.AMENDMENT,
		str((offer["bill"] as Dictionary).get("bill_id", "")), _lean(), rng, GameState.transition_memory.get("lines", {}))
	var accept := Button.new()
	accept.name = "TableAmendment"
	accept.custom_minimum_size = _continue_button.custom_minimum_size
	accept.text = Text.say("amendment.accept", {"hours": int(offer["hours"])})
	accept.disabled = not str(offer["refusal"]).is_empty()
	accept.pressed.connect(_on_table)
	_continue_button.add_sibling(accept)
	_continue_button.get_parent().move_child(accept, _continue_button.get_index())
	ConversationStyles.dress(null, [_continue_button], accept)
	_place_card(AmendmentOfferCard.make(offer), BRIEFING_CARD_ABOVE_BOTTOM + accept.custom_minimum_size.y + BUTTON_GAP)
	if not exchange.is_empty() and not presenter.is_empty():
		_present(presenter, exchange)


## The player tables the amendment: its debate is next.
func _on_table() -> void:
	if RunAmendment.table(GameState):
		Haptics.confirm()
		_go_on()


## The card at the top: the house as the parties stand, a best guess, and the black band of doubt.
func _add_briefing_card(bill: Dictionary) -> void:
	var rows := VoteProjectionBars.house_rows(bill, false)
	if rows.is_empty():
		return
	var card := OfficeFrameStyles.card(OfficeFrameStyles.look(), Text.say("dossier.vote_heading"))
	card.name = "BriefingCard"
	var column := card.get_node("Column") as VBoxContainer
	for row: Control in rows:
		column.add_child(row)
	_place_card(card, BRIEFING_CARD_ABOVE_BOTTOM)


## Puts a card just above the buttons.
func _place_card(card: Control, above_bottom: float) -> void:
	# The characters are the hero of the scene (Cameron, 2026-12-07): the card rests in the lower third, just above Continue, and grows
	# upward only as far as its words need. The cue band drops to the lower third too (below) and may cover the card for as long as it speaks.
	card.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	card.offset_left = 40.0
	card.offset_right = -40.0
	card.offset_bottom = -above_bottom
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card)


## What ties an opponent who speaks to the stage that follows: who is already
## seated in it, who may be, and how many seats it has. Empty outside a level
## and for a stage with nobody seated (an opponent then cannot speak).
func _opponent_lock() -> Dictionary:
	if not RunLevel.is_in_level(GameState):
		return {}
	var drawn: Array = []
	for person: Variant in (_stage.get("opponents", []) as Array):
		drawn.append(str((person as Dictionary).get("opp_id", "")))
	var eligible: Array = []
	for person: Variant in BattleSetup.eligible_opponents(str(_stage.get("stage_id", ""))):
		eligible.append(str((person as Dictionary).get("opp_id", "")))
	# Whoever is already seated counts as eligible, even if the workbook has
	# since taken them off the stage's list (a pinned opponent, say).
	for id: String in drawn:
		if not eligible.has(id):
			eligible.append(id)
	return {"drawn": drawn, "eligible": eligible, "seats": drawn.size(), "lead": str(_stage.get("lead_id", ""))}


## An opponent who spoke is the opponent in the stage that follows: seat the
## speakers first, in the order they spoke (StageTransition.lock_opponents()).
func _lock_opponents(result: Dictionary) -> void:
	if _briefing:
		return
	var spoke := StageTransition.opponent_speakers(result.get("speakers", []))
	if spoke.is_empty() or not RunLevel.is_in_level(GameState):
		return
	var table := {}
	for person: Variant in DataDB.opponents:
		table[str((person as Dictionary).get("opp_id", ""))] = person
	RunLevel.reseat_current_stage(GameState,
		StageTransition.lock_opponents(_stage.get("opponents", []) as Array, spoke, table))


## Keeps who spoke and what was heard, so the next transition of this level
## does not repeat them (StageTransition.pick_speakers()'s `avoid`).
func _remember(result: Dictionary) -> void:
	var memory: Dictionary = GameState.transition_memory
	var heard: Dictionary = memory.get("lines", {})
	for speaker: Dictionary in result.get("speakers", []):
		heard[str(speaker.get("line_key", ""))] = true
		memory["speaker"] = str(speaker.get("character_id", ""))
	var thought := str(result.get("thought", ""))
	if not thought.is_empty():
		heard[StageTransition.line_key("PLAYER", thought)] = true
	memory["lines"] = heard
	GameState.transition_memory = memory


func _process(_delta: float) -> void:
	if _banner == null or _speakers.is_empty():
		return
	if _banner.lines_shown <= _lines_accounted_for:
		return
	_lines_accounted_for = _banner.lines_shown
	var spoken := _lines_accounted_for - _lead_lines
	if spoken < 0:
		return
	var next_index := StageTransition.speaker_at_line(_speakers, spoken)
	if next_index >= 0 and next_index != _current_speaker_index:
		_show_speaker(next_index)


var _slide_tween: Tween
var _lead_lines := 0
## True while this screen is giving the briefing on where the vote stands (2026-12-07) instead of an ordinary transition.
var _briefing := false
## True while this screen is putting the offer to amend the bill to the player (2026-12-23).
var _offering := false


func _show_speaker(index: int) -> void:
	_current_speaker_index = index
	var first_to_speak := not _speaker_portrait.visible
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	# The speaker before leaves the way the next one arrives: out to the right,
	# then the picture and name change and the new one slides in (2026-11-02).
	if not first_to_speak:
		_slide_tween.tween_property(_speaker_portrait, "position:x", _speaker_rest_x + SLIDE_OFFSET,
			SLIDE_OUT_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_slide_tween.tween_callback(_seat_speaker.bind(index))
	_slide_tween.tween_property(_speaker_portrait, "position:x", _speaker_rest_x,
		SLIDE_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Puts speaker `index`'s picture and name in place, just off screen, ready to slide in.
func _seat_speaker(index: int) -> void:
	var character_id := str((_speakers[index] as Dictionary)["character_id"])
	GameState.meet_character(character_id)   # Characters list: spoke in a transition
	_speaker_portrait.art_id = character_id
	_speaker_portrait.visible = true
	_speaker_name.text = _label_for(character_id)
	_speaker_name.visible = true
	_speaker_portrait.position.x = _speaker_rest_x + SLIDE_OFFSET


## An opponent speaks from the red/right side (the room's own voice);
## hired staff speak from the blue/left side alongside the player, since
## staff are the player's own team — the same convention LevelIntroScreen
## already uses for every staff cue.
func _banner_side(character_id: String) -> int:
	return CueBanner.OPPONENT if StageTransition.character_kind(character_id) == "opponent" else CueBanner.PLAYER


## The name under the speaker's portrait: a party leader carries their party
## title, since the first-title rule would otherwise hide it behind a ministry
## or the Speakership (OpponentDisplay.party_leader_title()).
func _label_for(character_id: String) -> String:
	var name := _display_name(character_id)
	if StageTransition.character_kind(character_id) != "opponent":
		return name
	if _briefing:   # a party whip carries their own post
		var post := str(DataDB.get_opponent(character_id).get("title", ""))
		return name if post.is_empty() else Text.say("battle.name_and_title", {"name": name, "title": post})
	var leader_title := OpponentDisplay.party_leader_title(DataDB.get_opponent(character_id))
	var chair := Text.say("transition.floor_chair_post")
	if str(_stage.get("mode", "")) == "Vote" and OpponentDisplay.holds_post(DataDB.get_opponent(character_id), chair):
		leader_title = chair   # before a floor vote the one who presides is the Speaker (Cameron, 2026-12-28)
	return name if leader_title.is_empty() else Text.say("battle.name_and_title", {"name": name, "title": leader_title})


func _display_name(character_id: String) -> String:
	match StageTransition.character_kind(character_id):
		"opponent": return str(DataDB.get_opponent(character_id).get("name", character_id))
		"staff": return str(DataDB.get_staff(character_id).get("name", character_id))
	return character_id


## Keeps Continue inactive for the Balance delay when the scene first appears,
## so the opening is seen before it can be tapped past. The timer captures the
## button alone, not the screen. Tests and bots skip it (COP_NO_CONTINUE_DELAY).
func _hold_continue() -> void:
	var delay := Levers.num("stage_continue_delay_seconds")
	if delay <= 0.0 or OS.has_environment("COP_NO_CONTINUE_DELAY"):
		return
	var button := _continue_button
	var label := button.text
	button.disabled = true
	# A button that cannot be pressed says why (Information Standard 2): the hold is named while it lasts.
	button.text = Text.say("outcome.hold_hint")
	# The id and not the button: the screen may be left before the wait is over (a tester's report, 2027-01-02).
	var id := button.get_instance_id()
	get_tree().create_timer(delay).timeout.connect(func() -> void:
		var held := instance_from_id(id) as Button
		if held != null:
			held.disabled = false
			held.text = label)


func _on_continue() -> void:
	Haptics.confirm()
	if not RunLevel.is_in_level(GameState):
		get_tree().quit()
		return
	if _offering:
		RunAmendment.decline(GameState)
	_go_on()


## On to the coming stage. After a briefing or an offer, the stage's own transition still plays, if it has one, and an offer to amend
## the bill that is still to be made comes before the debate.
func _go_on() -> void:
	var stage := GameState.level_runner.current_stage()
	if RunAmendment.offer_due(GameState) or ((_briefing or _offering) and StageTransition.should_show(stage)):
		SceneChange.to(get_tree(), StageRouting.TRANSITION_SCENE)
		return
	SceneChange.to(get_tree(), StageRouting.scene_for(stage))


## The lean taken on the level's bill ("" when this level has none).
func _lean() -> String:
	var bill_id := str(_stage.get("bill_id", ""))
	if bill_id.is_empty() or str(GameState.bill_stance.get("bill_id", "")) != bill_id:
		return ""
	return RunStance.stance_lean(GameState)


## The Opponents row that shares the chosen protagonist's name ("" when there is none): that person never speaks here.
func _own_opponent_id() -> String:
	var player_name := str(DataDB.player.get("name_en", "")).strip_edges()
	for opponent: Dictionary in DataDB.opponents:
		if not player_name.is_empty() and str(opponent.get("name", "")).strip_edges() == player_name:
			return str(opponent.get("opp_id", ""))
	return ""

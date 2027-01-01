class_name OpponentPresenter
extends RefCounted
## Who is opposite, what they are about to do, and how they are taking it.
##
## Owns the speaker row: the portrait, the name, the intent line and both
## guard readouts. Takes the battle state in and draws it. Makes no rules
## decisions — every number here has already been decided by BattleEngine.
##
## WHY IT IS ITS OWN FILE
## Because this is where a face reacts. An opponent who has just attacked,
## guarded or gained should look like it, and one who has just taken a hit
## flinches. Deciding which face to wear is a job with its own rules, and it
## does not belong tangled in a screen that is also dealing cards.
##
## THE ART DOES NOT HAVE TO EXIST. ArtLoader falls back to a labelled
## placeholder for any portrait that has not been drawn, and the placeholder
## is coloured from the ID, so an expression that has no PNG still visibly
## changes. That means the wiring can be finished and tested now and simply
## becomes a face when Cameron draws one.

## Faces (data/art.json). A portrait file is {ID}_{expression}.png, so
## these are the words that reach the filename; ArtLoader falls back to
## neutral for any face not drawn yet.
const NEUTRAL := ArtLoader.NEUTRAL
const ATTACKING := ArtLoader.ATTACKING
const GUARDING := ArtLoader.GUARDING
const GAINING := ArtLoader.GAINING
const DAMAGED := ArtLoader.DAMAGED
const DEFEATED := ArtLoader.DEFEATED

## How long an opponent shows the damaged face after a card lands on them.
## Doubled 2026-09-28 (Cameron, mobile playtest: too quick to register on a
## phone).
const FLINCH_SECONDS := 1.8

## How long the face of the move they just made stays on (attacking, guarding,
## gaining) before they settle back to neutral. Same length as the flinch and
## as the player's own reactions (PlayerPortraitPresenter).
const MOVE_SECONDS := 1.8

var _portrait: Control
var _flash: MoveFlashLayer
var _name_label: Label
var _intent_label: Label
var _guard_label: Label
var _opponent_guard_label: Label
var _upcoming_intent_label: Label

## The last reporter to ask a question in a press conference, kept so the end screen still shows them.
var _last_asker: Dictionary = {}

## The face of the move the opponent has just made, while it is still showing
## ("" otherwise). show_state() leaves it on rather than redrawing neutral over
## it (a card played inside the window would otherwise cut it short).
var _posing := ""
## Whose face that is: the next opponent never wears it.
var _posing_id := ""
## Counts poses, so an older one's timer cannot end a newer one.
var _pose_count := 0

## The stage in play, for a stage-specific outfit (ArtLoader, entirely
## optional). Set each show_state() from whoever calls this.
var stage_id := ""


func _init(portrait: Control, name_label: Label, intent_label: Label,
		guard_label: Label, opponent_guard_label: Label,
		upcoming_intent_label: Label = null) -> void:
	_portrait = portrait
	_name_label = name_label
	_intent_label = intent_label
	_guard_label = guard_label
	_opponent_guard_label = opponent_guard_label
	_upcoming_intent_label = upcoming_intent_label

	# A reporter's question is a sentence rather than "Attacking · −6", so
	# the line it sits on has to be able to wrap.
	if _intent_label != null:
		_intent_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Draws the whole row for this moment of the battle. `stage_id` is only
## for a stage-specific outfit (ArtLoader) — entirely optional.
func show_state(engine: BattleEngine, stage: String = "") -> void:
	stage_id = stage
	var state := engine.state

	if engine.is_press_conference():
		# The question itself is spoken on the CueBanner under the asker's
		# name (BattleScreen._announce_question()), not printed here
		# (2026-10-16, Cameron: no name-plate text; questions are cues).
		# What the reporter is about to do to the tone IS shown, the same
		# "Attacking · −3" line every other room has: reporters press the
		# tone each turn, and a hidden move read as damage from nowhere
		# (2026-11-04, Cameron).
		var question := engine.turn_question()
		_intent_label.text = "" if question.is_empty() \
			else IntentRunner.describe(engine.current_intent(), Text.phrase())
		_show_journalist(question, resting_face(engine))
		_show_upcoming_intent(engine.upcoming_intent())
	else:
		_intent_label.text = IntentRunner.describe(engine.current_intent(), Text.phrase())
		_show_opponent(engine)
		_show_upcoming_intent(engine.upcoming_intent())

	_show_guards(state)


## The move after next, once a card (C12 Head Count) has revealed it — blank
## otherwise. A press conference's reporters have a move pattern like any
## opponent, so it can be revealed there too.
func _show_upcoming_intent(intent: Dictionary) -> void:
	if _upcoming_intent_label == null:
		return
	if intent.is_empty():
		_upcoming_intent_label.hide()
		return
	_upcoming_intent_label.text = Text.say("battle.upcoming_intent",
		{"intent": IntentRunner.describe(intent, Text.phrase())})
	_upcoming_intent_label.show()


## The name of whoever is opposite, for a sentence to use.
##
## Empty in a press conference: the journalist asking is named in the speaker
## row, but nobody there is an opponent whose support can be taken.
static func display_name(engine: BattleEngine) -> String:
	if engine.is_press_conference():
		return ""
	return str(engine.current_opponent().get("name", ""))


## Who to put on the CueBanner's own name tag for the drawn question
## (BattleScreen._announce_question()) — the journalist asking it in a press
## conference (the same "asked_by" row _show_journalist() puts in the
## opponent's place), the ordinary opponent everywhere else. display_name()
## itself returns "" for a press conference on purpose (there is no opponent
## whose support can be taken) — that blank speaker name is what left the
## question's own banner both unnamed and, with no name, no visible red tag
## to mark whose voice it was (2026-09-28 playtest).
static func question_speaker_name(engine: BattleEngine) -> String:
	if not engine.is_press_conference():
		return display_name(engine)
	var asker := DataDB.get_opponent(str(engine.turn_question().get("asked_by", "")))
	# Name only: the banner's tag does not need a title or affiliation
	# (2026-10-16, Cameron).
	return str(asker.get("name", "")) if not asker.is_empty() else ""


func _show_opponent(engine: BattleEngine) -> void:
	var opponent := engine.current_opponent()

	_portrait.show()
	_name_label.show()

	# Written out every refresh rather than only when the opponent changes.
	# It used to skip the first one — the screen's idea of who was opposite
	# was set from the same config the engine got, so they matched before the
	# name had ever been written and the player was left looking at the word
	# "Opponent". Redrawing a label is not worth guarding against.
	var caption := engine.opponent_caption()
	var who := _named_with_title(opponent)
	# "Opponent B  ·  2 of 3", so the player knows how far through a
	# committee they are without counting.
	_name_label.text = who if caption.is_empty() else Text.say("battle.who_and_caption",
		{"who": who, "caption": caption})
	# A long name and title may take two lines, never three (Large text pushed End Turn off a 1920-tall screen): the font gives way.
	LineFit.fit.call_deferred(_name_label, 2)

	var face := resting_face(engine)
	# The move they just made stays on for its moment, unless the bout is over.
	if not _posing.is_empty() and face != DEFEATED and _posing_id == str(opponent.get("opp_id", "")):
		face = _posing
	_wear(str(opponent.get("opp_id", "")), face)


## Puts the opponent who asked this question in the opponent's place.
##
## They are not an opponent — they never take a turn — but they are who is
## speaking, and a question with a name on it is easier to answer than one
## that arrives from an empty chair. "Asked by" is a real opp_id now
## (2026-09-26, Cameron: "the databook is the governing data" — an actual
## Opponents-tab row, not a hand-written placeholder roster), so this reads
## the same table every other opponent does.
func _show_journalist(question: Dictionary, resting := NEUTRAL) -> void:
	if question.is_empty():
		# Between the last answer and the outcome panel the last one to ask stays on the end screen, wearing the defeated face
		# when the conference was won (Cameron, from a tester's report, 2026-12-19). Nobody has asked yet: nobody to show.
		if _last_asker.is_empty():
			_portrait.hide()
			_name_label.hide()
			return
		_portrait.show()
		_name_label.show()
		_name_label.text = _named_with_title(_last_asker)
		LineFit.fit.call_deferred(_name_label, 2)
		_wear(str(_last_asker.get("opp_id", "")), resting)
		return

	var asker := DataDB.get_opponent(str(question.get("asked_by", "")))
	if asker.is_empty():
		_portrait.hide()
		_name_label.hide()
		return

	_last_asker = asker
	_portrait.show()
	_name_label.show()
	_name_label.text = _named_with_title(asker)   # the title says who they speak for, so the organization is not repeated (Cameron, 2026-12-28)
	LineFit.fit.call_deferred(_name_label, 2)   # two lines at most, as for an opponent (a long title shrinks the font)
	# Asking a question is doing their job, not emoting at you.
	_wear(str(asker.get("opp_id", "")), NEUTRAL)


## "{name}, {title}" — the real Title where there is one, the Role
## otherwise, nothing extra when neither resolves to anything (see
## OpponentDisplay.title_for()). Static: touches no instance state, so
## question_speaker_name() below can call it without a presenter of its own.
static func _named_with_title(opponent: Dictionary) -> String:
	var name := str(opponent.get("name", Text.say("opponent.fallback_name")))
	var title := OpponentDisplay.title_for(opponent)
	return name if title.is_empty() else Text.say("battle.name_and_title",
		{"name": name, "title": title})


## The face an opponent wears while nothing is happening to them: neutral, and
## defeated once the stage is won. Their move's face is NOT worn ahead of time
## (Cameron, 2026-12-03): it shows when they make the move (act() below). It
## used to read the move they were about to make, and a "rattled" face, worn once
## they had lost a quarter of their opening seats, beat it for the rest of the
## bout; in a TV Debate (opening seats 25) that was one or two cards, so the
## picture stuck on one face until the defeated one (a tester's report, 2026-12-03).
static func resting_face(engine: BattleEngine) -> String:
	if engine.state.outcome == "win":
		return DEFEATED
	return NEUTRAL


## Pure: the face of a move the opponent has just made, from the engine's own
## result for the turn ({"verb": "attack" | "block" | "gain" | "none"}).
static func face_for_move(opponent_result: Dictionary) -> String:
	match str(opponent_result.get("verb", "none")):
		"attack": return ATTACKING
		"block": return GUARDING
		"gain": return GAINING
		_: return NEUTRAL


## The opponent is about to move: they put on the face of it first, so an attack steps forward already attacking (Cameron, 2027-01-01).
## act() takes over when the move has landed. A reporter asks; they do not emote.
func ready_to(engine: BattleEngine, verb: String) -> void:
	var face := face_for_move({"verb": verb})
	if engine.is_press_conference() or engine.state.is_over() or face == NEUTRAL:
		return
	_pose(str(engine.current_opponent().get("opp_id", "")), face)


func _pose(opp_id: String, face: String) -> void:
	_pose_count += 1
	_posing = face
	_posing_id = opp_id
	_wear(opp_id, face)


## The opponent has just made their move: show its face for MOVE_SECONDS, then
## settle back to neutral. Does nothing in a press conference (a reporter asks,
## they do not emote), once the stage is over, or when the one who acted has
## already been replaced by the next debater.
func act(engine: BattleEngine, acting_id: String, opponent_result: Dictionary) -> void:
	var face := face_for_move(opponent_result)
	if engine.is_press_conference() or engine.state.is_over() or face == NEUTRAL or not (_portrait is PlaceholderArt) \
			or str(engine.current_opponent().get("opp_id", "")) != acting_id:
		_posing = ""
		return
	_pose(acting_id, face)
	if not _portrait.is_inside_tree():
		return
	var mine := _pose_count
	await _portrait.get_tree().create_timer(MOVE_SECONDS).timeout
	if mine != _pose_count:
		return   # another move has taken over
	_posing = ""
	var art := _portrait as PlaceholderArt
	if is_instance_valid(art) and art.expression == face:
		art.expression = NEUTRAL


## Whether a played card hurts them, from the engine's result (Cameron, 2026-12-07): arguing them down, a gain that wins people off their
## side of the bar, and, in a press conference where an attack changes no bar, any attack at all. Pure.
static func is_hit(result: Dictionary, press_conference: bool) -> bool:
	var applied: Dictionary = result.get("applied", {})
	if int(applied.get("opponent_lost", 0)) > 0:
		return true
	if int((applied.get("gain_split", {}) as Dictionary).get("from_other_side", 0)) > 0:
		return true
	return press_conference and int((result.get("effect", {}) as Dictionary).get("opp_minus", 0)) > 0


## A card just landed on them: the damaged face for a moment (or the guarding one, when their guard stopped all of it), then back to
## whatever show_state() last decided. Shown only when the card actually
## cost them something.
func flinch(face: String = DAMAGED) -> void:
	if not (_portrait is PlaceholderArt) or not _portrait.is_inside_tree():
		return
	var art := _portrait as PlaceholderArt
	if art.expression == DEFEATED:
		return
	art.expression = face
	_flash_move(art.art_id, face)
	await _portrait.get_tree().create_timer(FLINCH_SECONDS).timeout
	# Back to the move they are still showing, or to neutral; unless something else changed the face meanwhile.
	if is_instance_valid(art) and art.expression == face:
		art.expression = _posing if not _posing.is_empty() else NEUTRAL


func _wear(art_id: String, expression: String) -> void:
	if not (_portrait is PlaceholderArt):
		return
	var art := _portrait as PlaceholderArt
	GameState.meet_character(art_id)   # Characters list: seen in a bout
	var changed := art.art_id != art_id or art.expression != expression
	art.kind = PlaceholderArt.Kind.CHARACTER
	art.art_id = art_id
	art.stage_id = stage_id
	art.expression = expression
	if changed:
		_flash_move(art_id, expression)


## The move flash behind the opponent's picture, in their Characters-list
## colour (2026-11-13). Whatever the Move Flashes tab says for this face.
func _flash_move(art_id: String, expression: String) -> void:
	if not (_portrait is PlaceholderArt) or not _portrait.is_inside_tree():
		return
	if _flash == null:
		_flash = MoveFlashLayer.attach(_portrait, "opponent")
	if _flash == null:
		return
	var person := DataDB.get_opponent(art_id)
	if person.is_empty():
		return
	_flash.play(expression, CharacterCodex.opponent_color(person, DataDB.boosters,
		DataDB.parties, str(DataDB.player.get("party", "")), DataDB.balance))


func _show_guards(state: BattleState) -> void:
	# How much of the next attack the player has already covered, and how
	# much more would fit. Guard is a bank with a ceiling, and a playtest
	# asked for the ceiling: without it there is no way to know whether
	# another Guard card is worth playing or would be thrown away.
	#
	# Always shown, including at zero. It used to hide itself when empty,
	# which made an empty bank look like no bank at all — and it reads as a
	# pair with "Gaffes 0 / 6" beside it.
	_guard_label.text = Text.say("battle.your_guard",
		{"count": state.block, "cap": state.guard_cap})
	_guard_label.visible = true

	# And theirs, on the same ceiling.
	_opponent_guard_label.text = Text.say("battle.their_guard",
		{"count": state.opponent_block, "cap": state.guard_cap})
	_opponent_guard_label.visible = state.opponent_block > 0

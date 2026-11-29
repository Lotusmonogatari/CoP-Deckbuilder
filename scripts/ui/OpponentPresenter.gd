class_name OpponentPresenter
extends RefCounted
## Who is opposite, what they are about to do, and how they are taking it.
##
## Owns the speaker row: the portrait, the name, the intent line and both
## guard readouts. Takes the battle state in and draws it. Makes no rules
## decisions — every number here has already been decided by BattleEngine.
##
## WHY IT IS ITS OWN FILE
## Because this is where a face reacts. An opponent about to attack should
## look like it, and one who has just lost half the room should look like
## that too. Deciding which face to wear is a job with its own rules, and it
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

## How far an opponent's support has to fall, as a share of where they
## started, before they look hurt rather than composed.
const DAMAGED_BELOW := 0.75

var _portrait: Control
var _flash: MoveFlashLayer
var _name_label: Label
var _intent_label: Label
var _guard_label: Label
var _opponent_guard_label: Label
var _upcoming_intent_label: Label

## Where the opponent stood when this bout began, so "losing badly" can mean
## something. Reset whenever the opponent changes.
##
## `_watched_anyone` rather than comparing `_watching` against "": an opponent
## whose ID happened to be blank would match the starting value, the opening
## support would never be recorded, and they could never look rattled. Every
## opponent in the data has an ID today, so this cannot happen — but it would
## fail silently if one ever lost it.
var _opened_on := 0
var _watching := ""
var _watched_anyone := false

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
		_show_journalist(question)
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

	_wear(str(opponent.get("opp_id", "")), _face_for(engine))


## Puts the opponent who asked this question in the opponent's place.
##
## They are not an opponent — they never take a turn — but they are who is
## speaking, and a question with a name on it is easier to answer than one
## that arrives from an empty chair. "Asked by" is a real opp_id now
## (2026-09-26, Cameron: "the databook is the governing data" — an actual
## Opponents-tab row, not a hand-written placeholder roster), so this reads
## the same table every other opponent does.
func _show_journalist(question: Dictionary) -> void:
	if question.is_empty():
		# Between the last answer and the outcome panel there is nobody left
		# to show.
		_portrait.hide()
		_name_label.hide()
		return

	var asker := DataDB.get_opponent(str(question.get("asked_by", "")))
	if asker.is_empty():
		_portrait.hide()
		_name_label.hide()
		return

	_portrait.show()
	_name_label.show()
	var who := _named_with_title(asker)
	var org := OpponentDisplay.affiliation_name_for(asker, DataDB.boosters)
	_name_label.text = who if org.is_empty() else Text.say("battle.speaker_and_org",
		{"who": who, "org": org})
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


## Which face this opponent is wearing, from what is happening to them.
##
## Read in order of how much it matters: being finished beats being rattled,
## and being rattled beats whatever they intend to do next.
func _face_for(engine: BattleEngine) -> String:
	var state := engine.state
	var opponent := engine.current_opponent()

	# A new opponent: remember where they started, so a fall can be measured.
	var opp_id := str(opponent.get("opp_id", ""))
	if not _watched_anyone or opp_id != _watching:
		_watched_anyone = true
		_watching = opp_id
		_opened_on = state.bar.opponent if state.bar != null else 0

	if state.outcome == "win":
		return DEFEATED

	if state.bar != null and _opened_on > 0:
		var share := float(state.bar.opponent) / float(_opened_on)
		if share <= DAMAGED_BELOW:
			return DAMAGED

	# Otherwise, what they are about to do. An intent is known a turn ahead,
	# so this is the face of somebody winding up rather than reacting.
	match str(engine.current_intent().get("verb", "none")):
		"attack": return ATTACKING
		"block": return GUARDING
		"gain": return GAINING
		_: return NEUTRAL


## A card just landed on them: the damaged face for a moment, then back to
## whatever show_state() last decided. Shown only when the card actually
## cost them something.
func flinch() -> void:
	if not (_portrait is PlaceholderArt) or not _portrait.is_inside_tree():
		return
	var art := _portrait as PlaceholderArt
	var settled := art.expression
	if settled == DEFEATED:
		return
	art.expression = DAMAGED
	_flash_move(art.art_id, DAMAGED)
	await _portrait.get_tree().create_timer(FLINCH_SECONDS).timeout
	# Unless something else changed the face meanwhile.
	if is_instance_valid(art) and art.expression == DAMAGED:
		art.expression = settled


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

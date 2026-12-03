class_name PlayerPortraitPresenter
extends RefCounted
## The player's own face, in the corner inset beside the opponent.
##
## Unlike OpponentPresenter, nothing here is inferred ahead of time from an
## "intent" — the player controls their own turn, so their face reacts to
## what they just did. BattleScreen calls react_to_card() the moment a card
## resolves and react_to_opponent() once the opponent's turn is read; both
## flash an expression for FLINCH_SECONDS and settle back to neutral, the
## same bargain OpponentPresenter.flinch() makes for a hit landing.
##
## THE ART DOES NOT HAVE TO EXIST. See ArtLoader; a placeholder square with
## no label reacts exactly the way a drawn face would.

const NEUTRAL := ArtLoader.NEUTRAL
const ATTACKING := ArtLoader.ATTACKING
const GUARDING := ArtLoader.GUARDING
const GAINING := ArtLoader.GAINING
const DAMAGED := ArtLoader.DAMAGED
const VICTORY := ArtLoader.VICTORY
const DEFEATED := ArtLoader.DEFEATED

## How long a reaction shows before settling back to neutral. Doubled
## 2026-09-28 (Cameron, mobile playtest: too quick to register on a phone).
const FLINCH_SECONDS := 1.8
## How long EACH face shows when one card earns more than one (attacking, then
## gaining, then guarding). A draft number for Cameron (2026-12-03).
const COMBO_SECONDS := 1.4

var _portrait: Control
var _move_flash: MoveFlashLayer
var _stage_id := ""
## True once the stage has ended on victory or defeat: that pose stays, and
## the winning card's own reaction (which arrives just after) cannot replace
## it and fade back to neutral (Cameron's playtest, 2026-10-31).
var settled := false
## Counts reactions: a new reaction (or a new stage) bumps it, so an older
## sequence still waiting on its timer sees it is no longer current and stops.
var _reaction_id := 0


func _init(portrait: Control) -> void:
	_portrait = portrait


## Called when a stage opens (or reopens on the next one): settles on the
## resting neutral face for whoever the protagonist is and this stage.
func show_state(stage_id: String = "") -> void:
	_stage_id = stage_id
	settled = false
	_reaction_id += 1
	_wear(NEUTRAL)


## The card just resolved. A card that does one thing shows that face for
## FLINCH_SECONDS; a card that does several shows each in turn (see
## faces_for_card() for the order), COMBO_SECONDS apiece.
func react_to_card(applied: Dictionary) -> void:
	var faces := faces_for_card(applied)
	if faces.is_empty():
		return
	_play(faces, FLINCH_SECONDS if faces.size() == 1 else COMBO_SECONDS)


## The opponent's turn just resolved.
func react_to_opponent(opponent_result: Dictionary) -> void:
	var face := face_for_opponent_move(opponent_result)
	if face != NEUTRAL:
		_play([face], FLINCH_SECONDS)


## The stage just ended in a win: settle on VICTORY rather than fading back
## to neutral, the same way OpponentPresenter settles a beaten opponent on
## DEFEATED.
func show_victory() -> void:
	settled = true
	_wear(VICTORY)
	_flash_move(VICTORY)


## The stage just ended in a loss: settle on DEFEATED (a face that is not
## drawn falls back to damaged, then neutral, like every other expression).
func show_defeat() -> void:
	settled = true
	_wear(DEFEATED)
	_flash_move(DEFEATED)


## Pure: every face a just-played card earns, in the order they show, from
## BattleEngine.play_card()'s own "applied" dictionary: arguing the room away
## from the opponent, then winning it over, then banking guard. A card that
## does none of these returns an empty list (the face stays at rest).
static func faces_for_card(applied: Dictionary) -> Array:
	var faces: Array = []
	if int(applied.get("opponent_lost", 0)) > 0:
		faces.append(ATTACKING)
	if int(applied.get("gained", 0)) > 0:
		faces.append(GAINING)
	if int(applied.get("guard", 0)) > 0:
		faces.append(GUARDING)
	return faces


## Pure: the first face of faces_for_card(), or NEUTRAL for a card with none.
static func face_for_card(applied: Dictionary) -> String:
	var faces := faces_for_card(applied)
	return NEUTRAL if faces.is_empty() else str(faces[0])


## Pure: which face the opponent's own resolved move earns the PLAYER. Only
## a hit that actually got through guard counts — an attack fully absorbed
## already has its own line in the narration (GuardLabel says so too), and
## does not need a face on top of it.
static func face_for_opponent_move(opponent_result: Dictionary) -> String:
	if str(opponent_result.get("verb", "none")) == "attack" \
			and int(opponent_result.get("damage", 0)) > 0:
		return DAMAGED
	return NEUTRAL


## Shows each face in turn for `seconds` apiece, then settles back to neutral.
## Stops quietly if a newer reaction, a new stage or the stage-end pose has
## taken over meanwhile.
func _play(faces: Array, seconds: float) -> void:
	if settled:
		return
	_reaction_id += 1
	var mine := _reaction_id
	for face in faces:
		_wear(str(face))
		_flash_move(str(face))
		if not (_portrait is PlaceholderArt) or not _portrait.is_inside_tree():
			return
		await _portrait.get_tree().create_timer(seconds).timeout
		if not is_instance_valid(_portrait) or settled or mine != _reaction_id:
			return
	_wear(NEUTRAL)


## The move flash behind the player's picture## The move flash behind the player's picture, in the player's party colour
## (2026-11-13). Whatever the Move Flashes tab says for this face.
func _flash_move(expression: String) -> void:
	if not (_portrait is PlaceholderArt) or not _portrait.is_inside_tree():
		return
	if _move_flash == null:
		_move_flash = MoveFlashLayer.attach(_portrait, "player")
	if _move_flash != null:
		_move_flash.play(expression, CharacterCodex.party_color(
			str(DataDB.player.get("party", "")), DataDB.parties))


func _wear(expression: String) -> void:
	if not (_portrait is PlaceholderArt):
		return
	var art := _portrait as PlaceholderArt
	art.kind = PlaceholderArt.Kind.CHARACTER
	art.art_id = str(DataDB.player.get("player_id", ""))
	art.stage_id = _stage_id
	art.expression = expression

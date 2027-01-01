class_name SpecialEffects
extends RefCounted
## The named effects behind cards whose text says "if".
##
## A card's effect_text is for the player to read — the game never tries to
## parse it. Instead, a card names an effect here in its `special` column, and
## the size of the effect lives in `special_value` so it stays a number in the
## workbook rather than a number buried in code.
##
## A condition's bonus goes to the card's Gain. The same key with `attack_` in front puts it on the Opponent number instead (2026-12-31).
##
## ADDING A NEW ONE
## Add a case to `_apply_named()` below, then tell Cameron the key to put in the
## workbook. Keys read as sentences on purpose: a threshold that never varies
## (60, 50%) lives in the key, and the part he may want to tune lives in
## `special_value`.

## Every key this registry understands. The exporter and the tests check
## against this list, so a typo in the workbook is caught rather than
## silently doing nothing.
## The family bonus_if_target_segment_ge_10 .. _100 (see apply()) is spelled
## out here too, one string per ten-point threshold, rather than generated —
## KNOWN_KEYS is a const and this is what the exporter and the tests check a
## workbook value against, so every value it can actually be needs to appear
## literally.
const TARGET_SEGMENT_BONUS_PREFIX := "bonus_if_target_segment_ge_"

## In front of a condition's key: its bonus takes more support from the opponent instead of adding to the player's own gain.
const ATTACK_PREFIX := "attack_"

const KNOWN_KEYS := [
	"bonus_if_kanban_ge_60",
	"double_if_target_segment_ge_50",
	"bonus_if_target_segment_ge_10",
	"bonus_if_target_segment_ge_20",
	"bonus_if_target_segment_ge_30",
	"bonus_if_target_segment_ge_40",
	"bonus_if_target_segment_ge_50",
	"bonus_if_target_segment_ge_60",
	"bonus_if_target_segment_ge_70",
	"bonus_if_target_segment_ge_80",
	"bonus_if_target_segment_ge_90",
	"bonus_if_target_segment_ge_100",
	"buff_next_card_this_turn",
	"reveal_next_intent",
	"bonus_opp_minus_if_opp_gaffe",
	"pierce_guard",
	"bonus_if_self_gaffe_0",
	"bonus_if_behind",
	"discount_next_card_this_turn",
	"scale_per_20_target_segment",
	"bonus_if_opponent_will_attack",
	"bonus_if_opponent_will_gain",
	"attack_bonus_if_self_gaffe_0",
	"attack_bonus_if_opponent_will_attack",
	"attack_bonus_if_opponent_will_gain",
	ONE_USE,
	WAITS,
	CANCEL_MOVE,
	CLOSE_GAP,
	BEST_SUIT,
	EMPTY_GAFFES,
]

# The party cards' own effects (2027-01-01, Cameron; the Cards tab's Party column).
## Stays in the hand until it is played, and gains `special_value` more for each turn it has waited.
const WAITS := "waits_in_hand"
## The move the opponent has announced does not happen.
const CANCEL_MOVE := "cancel_announced_move"
## Gains half the distance between the two sides, within two Balance limits.
const CLOSE_GAP := "close_half_the_distance"
## Played at the multiplier of the suit this room favors most (BattleEngine.affinity_for).
const BEST_SUIT := "best_suit_multiplier"
## Takes the player's whole gaffe meter away.
const EMPTY_GAFFES := "empty_gaffe_meter"

## A card that is gone once it is played, and that no deck, collection or shop holds: an item puts it into the hand (Word Kept, 2026-12-24,
## Cameron). DataDB keeps these apart from the other cards (`one_use_cards`).
const ONE_USE := "one_use"

## The most the audience scale can add or take away (2026-10-21) is the
## Balance lever "Audience scale: Largest bonus": at 20% a step, a room that
## is wholly the card's audience is five steps.


## Applies a card's special effect to the numbers already worked out for it.
##
## `effect` is the card's resolved amounts so far: self_plus, opp_minus,
## guard, draw, gaffe. This returns a modified copy plus any side effects the
## battle needs to act on, under "flags".
##
## `context` describes the situation:
##   affinity            the suit multiplier for this stage
##   segment_share       0..1, how much of this audience is the card's target
##   kanban              the player's reputation
##   opponent_gaffe      the opponent's gaffe meter
##   self_gaffe          the player's own gaffe meter
##   player_support      where the player stands on the bar
##   opponent_support    where the opponent stands on it
##   opponent_will       the move the opponent has announced: attack, gain, block or none
##   turns_waited        how many turns this card has waited in the hand (WAITS only)
static func apply(key: Variant, value: Variant, effect: Dictionary, context: Dictionary) -> Dictionary:
	var result := effect.duplicate()
	result["flags"] = effect.get("flags", {}).duplicate()

	if key == null or str(key).is_empty():
		return result

	var special_key := str(key)
	if not KNOWN_KEYS.has(special_key):
		push_warning("SpecialEffects: no effect called '%s'. The card will play as its plain numbers." % special_key)
		return result

	# `special_value` is how much, when the effect needs a number.
	var amount := 0 if value == null else int(value)
	var share := float(context.get("segment_share", 0.0))

	# Which of the card's two support numbers a bonus is added to.
	var number := "self_plus"
	if special_key.begins_with(ATTACK_PREFIX):
		number = "opp_minus"
		special_key = special_key.trim_prefix(ATTACK_PREFIX)

	if special_key.begins_with(TARGET_SEGMENT_BONUS_PREFIX):
		_add_target_segment_bonus(special_key, amount, share, result, number)
	else:
		_apply_named(special_key, amount, share, result, context, number)
	return result


## True for an effect that only makes the card's attack stronger. Where the opponent's support cannot be lowered, such an effect does nothing.
static func only_helps_the_attack(key: Variant) -> bool:
	var special_key := "" if key == null else str(key)
	return special_key.begins_with(ATTACK_PREFIX) or special_key in ["pierce_guard", "bonus_opp_minus_if_opp_gaffe"]


## Adds a condition's bonus to one of the two support numbers. Changes `result` in place.
static func _add_bonus(result: Dictionary, number: String, amount: int) -> void:
	result[number] = int(result.get(number, 0)) + amount
	result["flags"]["special_triggered"] = true


## The whole ge_10 .. ge_100 family in one place: the threshold is the
## number on the end of the key, not a value column, so C04 (>= 30%) and
## C09 (>= 50%) are the same effect at two different marks rather than
## two effects to maintain.
## Changes `result` in place.
static func _add_target_segment_bonus(special_key: String, amount: int, share: float, result: Dictionary, number: String) -> void:
	var threshold := int(special_key.substr(TARGET_SEGMENT_BONUS_PREFIX.length()))
	if share >= threshold / 100.0:
		_add_bonus(result, number, amount)


## Every other effect, one case per key. Changes `result` in place.
static func _apply_named(special_key: String, amount: int, share: float, result: Dictionary,
		context: Dictionary, number: String) -> void:
	match special_key:
		ONE_USE:
			# Plays as its plain numbers; the battle engine drops it instead of discarding it.
			result["flags"]["special_triggered"] = true

		"bonus_if_kanban_ge_60":
			# "Gain N; +M more if Kanban (Reputation) >= 60." Not used by any
			# card today (C04 moved to the target-segment family above), kept
			# for the next card that wants a Reputation threshold instead of
			# an audience one.
			if int(context.get("kanban", 0)) >= Levers.whole("special_effects_reputation_threshold"):
				_add_bonus(result, number, amount)

		"double_if_target_segment_ge_50":
			# C06: "Gain 4; doubled if Constituents >= 50%."
			if share >= Levers.num("special_effects_audience_majority_share"):
				result["self_plus"] = int(result.get("self_plus", 0)) * 2
				result["flags"]["special_triggered"] = true

		"buff_next_card_this_turn":
			# C11 Groundwork: "Your next card this turn gets +2."
			# The battle picks this up and adds it to the next card played.
			result["flags"]["next_card_bonus"] = amount
			result["flags"]["special_triggered"] = true

		"reveal_next_intent":
			# C12 Head Count: "Reveal opponent's next intent."
			result["flags"]["reveal_next_intent"] = true
			result["flags"]["special_triggered"] = true

		"bonus_opp_minus_if_opp_gaffe":
			# C15: "Opponent -6; -2 more if opponent gaffe > 0."
			if int(context.get("opponent_gaffe", 0)) > 0:
				result["opp_minus"] = int(result.get("opp_minus", 0)) + amount
				result["flags"]["special_triggered"] = true

		"pierce_guard":
			# C16, C42, C49: "Ignores N of the opponent's Guard."
			#
			# A flag rather than a number change: the guard is not spent by
			# being ignored, so the battle has to take it off the opponent's
			# bank BEFORE the attack lands rather than afterwards. Doing it
			# here would either double-count or leave the bank wrong.
			result["flags"]["pierce_guard"] = amount
			result["flags"]["special_triggered"] = true

		"bonus_if_self_gaffe_0":
			# C25, C29: "+N more if YOUR gaffe meter is 0."
			# The reward for a clean record, and the reason to keep one.
			if int(context.get("self_gaffe", 0)) == 0:
				_add_bonus(result, number, amount)

		"bonus_if_opponent_will_attack":
			# "+N more if the opponent is about to attack." The move is the one on the screen since the turn began, so the player can plan
			# around it (Cameron, 2026-12-31). A room with nobody to announce a move never pays this.
			if str(context.get("opponent_will", "")) == "attack":
				_add_bonus(result, number, amount)

		"bonus_if_opponent_will_gain":
			if str(context.get("opponent_will", "")) == "gain":
				_add_bonus(result, number, amount)

		"bonus_if_behind":
			# C33, C53: "+N more if you trail the opponent in support."
			#
			# Strictly behind: level pegging is not behind. A comeback card
			# that also fires when you are even would be a card that fires
			# most of the time.
			if int(context.get("player_support", 0)) < int(context.get("opponent_support", 0)):
				_add_bonus(result, number, amount)

		"scale_per_20_target_segment":
			# "+N more to gain for every 20% of the audience (up to +5)."
			# `special_value` is N per step and may be negative, so a card can
			# also be a gamble on a small audience; the total never goes past
			# plus or minus the largest-bonus lever.
			var steps := int(floor(share / Levers.num("special_effects_audience_step_share") + 0.000001))
			var bonus := clampi(steps * amount, -Levers.whole("audience_scale_largest_bonus"), Levers.whole("audience_scale_largest_bonus"))
			if bonus != 0:
				result["self_plus"] = int(result.get("self_plus", 0)) + bonus
				result["flags"]["special_triggered"] = true

		"discount_next_card_this_turn":
			# C36: "Your next card this turn costs 1 less."
			# The mirror of buff_next_card_this_turn: the battle spends it
			# on the next card played and it does not survive the turn.
			result["flags"]["next_card_discount"] = amount
			result["flags"]["special_triggered"] = true

		WAITS:
			var waited := mini(int(context.get("turns_waited", 0)) * amount, Levers.whole("party_card_waiting_most"))
			if waited > 0:
				_add_bonus(result, number, waited)

		CANCEL_MOVE:
			result["flags"]["cancel_move"] = true
			result["flags"]["special_triggered"] = true

		CLOSE_GAP:
			var distance := int(context.get("opponent_support", 0)) - int(context.get("player_support", 0))
			_add_bonus(result, number, clampi(floori(distance / 2.0),
				Levers.whole("party_card_close_gap_least"), Levers.whole("party_card_close_gap_most")))

		BEST_SUIT:
			# The multiplier itself is the battle's business (affinity_for); nothing is left to add here.
			result["flags"]["special_triggered"] = true

		EMPTY_GAFFES:
			result["gaffe"] = -int(context.get("self_gaffe", 0))
			result["flags"]["special_triggered"] = true

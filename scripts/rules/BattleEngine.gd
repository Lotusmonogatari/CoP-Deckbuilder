class_name BattleEngine
extends RefCounted
## Runs a single battle, start to finish.
##
## This is the referee. It knows the rules and nothing else — no screens, no
## animation, no sound, no autoloads. You hand it the stage data and a deck,
## call play_card() and end_turn(), and it tells you what happened. That's
## what makes it testable: the whole battle runs in memory in a fraction of a
## second, with no game window open.
##
## TYPICAL USE
##     var engine := BattleEngine.new()
##     engine.setup({ "stage": stage, "opponent": opponent, ... })
##     engine.play_card("C01")
##     engine.end_turn()
##     if engine.state.is_over(): ...
##
## THE TURN, in the order the brief sets out:
##   1. The opponent's intent for this turn is known and can be shown.
##   2. Energy refills. Anything unspent last turn is gone.
##   3. The player plays cards, paying their cost.
##   4. End of turn: the rest of the hand is discarded (a rules.json switch).
##   5. The opponent acts on its intent.
##   6. Win and loss are checked, the turn counter moves on, a new hand is
##      drawn.

var state := BattleState.new()

## An optional stages.json column, read past the <null> trap (see
## BarModel.for_stage()'s own comment for what that is). Unlike for_stage(),
## an EMPTY (non-null) string here is kept as-is rather than treated as
## absent — a workbook cell cleared to "" still overrides `fallback`.
## Lowercased so a workbook cell can read naturally ("Pool", "Continuous")
## while every comparison against it (state.energy_mode == "pool",
## _sequence_mode == "reset", etc.) can stay a plain lowercase literal.
static func _string_field(stage: Dictionary, key: String, fallback: String) -> String:
	var value: Variant = stage.get(key)
	return str(value).to_lower() if value != null else fallback

# --- Everything the engine was given at setup ------------------------------
var _stage: Dictionary = {}
var _opponent: Dictionary = {}
var _cards: Dictionary = {}        ## card_id -> card row
var _affinity: Dictionary = {}     ## element -> { stage_id -> multiplier }
var _rules: Dictionary = {}
var _meta: Dictionary = {}         ## Jiban, Kanban, Kaban, Party support

## Every sentence this engine says to the player, from the workbook.
var _words: Phrase = Phrase.new()
var _intents: IntentRunner = null
var _rng := RandomNumberGenerator.new()

## Everyone to be argued with in this stage, in order, and how they follow
## one another.
##
##   "single"      one opponent, the ordinary case
##   "reset"       the committee: separate arguments, everything starts
##                 fresh against each new opponent
##   "continuous"  the floor debate: one room, one clock, and the next
##                 opponent inherits whatever the last one left behind
var _opponents: Array = []

## The organization (Affiliation) of the lobbyist across the table in a
## Lobbyist Meeting, else blank. Every question in that room names it (2026-11-12,
## Cameron), so it is always among the organizations applying scrutiny.
var _room_organization := ""
var _sequence_mode := "single"

## An "Extra Guard" item's own guard bonus for THIS stage — from its
## setup-time config (a Level-duration item already running) and/or used
## mid-battle (`_apply_item_bonus`, `now: true`) — kept so
## _reset_for_new_bout() can re-grant it for every opponent in a
## committee's sequence, not just the first. Guard is a stacking bank
## (CLAUDE.md §7.2), so an item bonus has to start every fresh bout with
## it banked, the same way it already starts with the item's extra
## energy and hand size (both live in a state field _reset_for_new_bout()
## never zeroes; block is the one field it does zero, unconditionally,
## for every new opponent — bug found 2026-09-30, Cameron: "the bonus
## applies only to the first stage used in").
var _config_intent_pattern: Variant = null
var _item_guard_bonus := 0

## The reporters' questions, in a press conference. Empty everywhere else.
var _questions: Array = []
## Every question this room could ask (its pool, its own and its bill's), and how many were dealt at setup: a turn an item adds is given the
## questions it needs from here (2026-11-30, Cameron), unasked ones first, then asked ones again.
var _question_source: Array = []
var _questions_base_count := 0

## How a question's own S/M/W grade of a card's suit scales that card's
## self_plus/opp_minus this round (2026-09-28, Cameron): a Strong answer is
## boosted, a Weak one is penalized, on top of the stage's own affinity —
## and, on Strong, still pleases the asking booster exactly as before, this
## is purely additional. Both default to 1.0 (no change, today's exact
## behaviour outside a question-asking room) so a config that never heard
## of this stays deterministic; BattleSetup.gd passes the real balance.json
## numbers for an actual game.
var _question_strong_multiplier := 1.0
var _question_weak_multiplier := 1.0

## Anything that stopped setup from working, in plain words.
var setup_problems := PackedStringArray()

## True when this opponent had no pattern of their own and is using the
## shared default from rules.json. Worth surfacing: it means the opponent is
## behaving generically rather than in character.
var used_default_intent_pattern := false


# ---------------------------------------------------------------------------
# Setup
# ---------------------------------------------------------------------------

## Starts a battle.
##
## `config` holds:
##   stage             a row from stages.json                       (required)
##   deck              card IDs the player starts with              (required)
##   cards             card_id -> card row, for every card in the deck
##   opponent          a row from opponents.json
##   affinity          element -> { stage_id -> multiplier }
##   rules             the switches from rules.json
##   meta              current Jiban / Kanban / Kaban / Party support
##   start_adjustment  reputation's effect in a press stage, plus any
##                      STAGE_START_BONUS modifier active for this stage
##   hand_size_bonus   +N cards from an active HAND_SIZE_BONUS modifier
##   gaffe_limit_bonus +N to the gaffe limit from an active GAFFE_LIMIT_BONUS
##   seed              fixes the shuffle, so a test always deals the same hand
##
## Returns true when the battle is ready to play. When it returns false,
## `setup_problems` says why, in words worth showing on screen.
func setup(config: Dictionary) -> bool:
	setup_problems.clear()
	used_default_intent_pattern = false

	_stage = config.get("stage", {})
	_opponent = config.get("opponent", {})
	_cards = config.get("cards", {})
	_affinity = config.get("affinity", {})
	_rules = config.get("rules", {})
	_meta = config.get("meta", {})

	# The wording, handed in like everything else. Left out — as the headless
	# fixtures leave it out — every sentence below comes back as its key,
	# which is harmless and is what those tests assert against.
	_words = Phrase.new(config.get("strings", {}))

	if _stage.is_empty():
		setup_problems.append("no stage was given")
		return false

	_check_ending_fields()
	if not setup_problems.is_empty():
		return false

	_rng.seed = int(config.get("seed", 0)) if config.has("seed") else randi()

	state = BattleState.new()
	state.energy_per_turn = SafeNum.to_int(_stage.get("energy_per_turn"), 3)
	state.energy_mode = _string_field(_stage, "energy_mode", "per_turn")
	state.win_mode = str(_stage.get("win_mode", "threshold"))
	state.flip_pct = SafeNum.to_int(_stage.get("flip_vote_pct"), 0)
	state.draw_mode = str(_stage.get("draw_mode", "refill"))
	_setup_questions(config)
	_setup_limits(config)

	# Items used before this stage began — a Coffee from the Office, or a
	# level buff still running (RunInventory.take_item_bonuses_for_stage()).
	# { "ENERGY": 1, "DRAW": 2, ... }; applied before energy is handed out
	# and the opening hand is dealt, so both already include them.
	var item_bonuses: Dictionary = config.get("item_bonuses", {})
	for token: String in item_bonuses.keys():
		_apply_item_bonus(token, int(item_bonuses[token]), false)

	_setup_opponent(config)
	_setup_board(config)
	_setup_deck(config)

	if not setup_problems.is_empty():
		return false

	_deal_opening_energy(int(item_bonuses.get("ENERGY", 0)))
	_draw_up_to_hand_size()
	return true


## Notes a problem for each number that ends a fight (the win threshold, the
## bar's size) which the stage row leaves blank.
func _check_ending_fields() -> void:
	# A fight must be able to end (audit E-01, 2026-11-16): a blank win
	# threshold or bar size used to leave a room that could neither be won nor
	# lost by the turn limit. The exporter now refuses such a row too; this
	# keeps a hand-edited or stale data file from starting one.
	for ending_field: String in ["win_threshold", "bar_max"]:
		# Only a key that is PRESENT and blank (that is what an empty workbook
		# cell exports as); a stage dictionary that leaves the key out, as the
		# small test fixtures do, keeps the engine's own defaults.
		if _stage.has(ending_field) and _stage[ending_field] == null:
			setup_problems.append("the stage has no %s" % ending_field)


## Lines up the questions this room will ask, and how much a strong or weak
## answer to one is worth.
func _setup_questions(config: Dictionary) -> void:
	_questions = _stage.get("questions", [])
	if _questions.is_empty():
		_questions = _draw_questions(config.get("question_pool", []),
			config.get("question_pool_first", []),
			config.get("question_pool_bill", []),
			int(config.get("bill_question_share_percent", 50)),
			int(config.get("own_question_share_percent", 100)))
	_room_organization = _lobbyist_organization(config)
	_question_source = _questions.duplicate() if _stage.get("questions", []).size() > 0 else _question_candidates(config)
	_questions = _naming_the_room_organization(_questions).duplicate()   # its own list: an item's extra questions never reach the stage's data
	_questions_base_count = _questions.size()
	_question_strong_multiplier = float(config.get("question_strong_multiplier", 1.0))
	_question_weak_multiplier = float(config.get("question_weak_multiplier", 1.0))


## Sets the hand size, the gaffe limit, where the gaffe meter starts and how
## much guard can be banked.
func _setup_limits(config: Dictionary) -> void:
	# A press conference deals a bigger opening hand and then nothing more,
	# so "opening_hand" wins over the ordinary hand size where both exist.
	#
	# hand_size_bonus / gaffe_limit_bonus come from an organisation's backing
	# — modifiers.json's HAND_SIZE_BONUS and GAFFE_LIMIT_BONUS effect types,
	# added up by BattleSetup for whichever modifiers are active in this room
	# and aimed at this stage. Zero when nothing applies.
	state.hand_size = (SafeNum.to_int(_stage.get("opening_hand", _stage.get("hand_size")), 5)
		+ int(config.get("hand_size_bonus", 0)))
	state.gaffe_limit = SafeNum.to_int(_stage.get("gaffe_limit"), 5) + int(config.get("gaffe_limit_bonus", 0))

	# A friendly reporter takes some of the heat before a word is said. Never
	# below zero: backing cannot put the meter into credit.
	state.gaffe = maxi(int(config.get("starting_gaffe", 0)), 0)
	state.gaffe_sense = int(config.get("gaffe_sense", 0))
	state.cool_off_learned = bool(config.get("cool_off", false))
	state.guard_cap = int(_rules.get("guard_cap", 5))


## Hands out the energy turn 1 begins with. `item_energy` is what an item used
## before the stage adds to it.
func _deal_opening_energy(item_energy: int) -> void:
	# Turn 1 begins: energy in, cards out.
	#
	# A pool stage hands out its whole allowance now and never tops it up,
	# so the player is budgeting across the stage rather than spending a
	# fresh allowance each turn.
	if state.energy_mode == "pool":
		var pool: Variant = _stage.get("energy_pool")
		# An item's ENERGY already raised energy_per_turn above; a stage with
		# its own pool size needs the same bonus added to the pool instead.
		state.energy = maxi(int(pool) + item_energy, 1) if pool != null \
			else state.energy_per_turn
	else:
		state.energy = state.energy_per_turn
	state.energy_max = state.energy


func _setup_opponent(config: Dictionary) -> void:
	# Deck-playing opponents are not built (rules.json only accepts
	# 'intent_patterns'). Saying so here beats a battle that starts and then
	# does nothing.
	var engine_kind := str(_rules.get("opponent_engine", "intent_patterns"))
	if engine_kind == "deck_ai":
		setup_problems.append(
			"rules.json is set to 'deck_ai', but opponents that play their own "
			+ "cards are not built yet. Set it back to 'intent_patterns'."
		)
		return

	# A stage may line up several opponents. One is just a list of one.
	_opponents = config.get("opponents", [])
	if _opponents.is_empty():
		_opponents = [_opponent] if not _opponent.is_empty() else []
	_sequence_mode = _string_field(_stage, "sequence_mode", "single")

	if _opponents.is_empty():
		# A press conference has no opponent: the reporters' questions are
		# what pushes back, so there is nobody to take a turn. Any other
		# stage with nobody in it is a mistake worth refusing to start.
		if _questions.is_empty():
			setup_problems.append("there is nobody to argue with")
		state.opponent_count = 0
		return

	state.opponent_index = 0
	state.opponent_count = _opponents.size()
	_opponent = _opponents[0]

	_config_intent_pattern = config.get("intent_pattern")
	_arm_intents(config)


## Points the intent runner at whoever is being argued with now.
##
## An opponent with a pattern of their own always uses it. When nobody has
## written one for them yet, they fall back to the shared default in
## rules.json, so a missing pattern makes an opponent generic rather than
## unplayable. The default lives in data, never in this file.
func _arm_intents(config: Dictionary = {}) -> void:
	var pattern: Variant = _opponent.get("intent_pattern")
	if pattern == null:
		# The config's own pattern is kept from setup() so a later committee
		# member with none of their own gets it too, not the generic default.
		pattern = config.get("intent_pattern", _config_intent_pattern)
	if pattern == null:
		pattern = _rules.get("default_intent_pattern")
		if pattern != null:
			used_default_intent_pattern = true

	# The opponent rolls its ranges off the battle's own generator, so a
	# seeded battle plays out the same way twice — the same arrangement the
	# bar uses for what a stubborn vote costs. The generator is captured by
	# itself, not through `self`: a lambda that reached `_rng` through the
	# engine made the engine and its runner hold each other, so no battle
	# was ever freed (stress test, 2026-10-14).
	var rng := _rng
	_intents = IntentRunner.new(
		pattern,
		func(low: int, high: int) -> int: return rng.randi_range(low, high))
	if not _intents.is_valid():
		for problem: String in _intents.problems():
			setup_problems.append("%s: %s" % [_opponent.get("name", "the opponent"), problem])


func _setup_board(config: Dictionary) -> void:
	# The player starts ahead or behind on reputation in a press stage.
	var player_start := SafeNum.to_int(_stage.get("player_start"), 0) + int(config.get("start_adjustment", 0))
	var opponent_start := SafeNum.to_int(_stage.get("opp_start"), 0)

	state.bar = _build_bar(player_start, opponent_start)


## The seat count, from the stage's own numbers.
##
## One place rather than two, because a continuous stage rebuilds it every
## time a new debater rises and the two must not drift apart.
func _build_bar(player_start: int, opponent_start: int) -> BarModel:
	var rng := _rng   # captured alone, not via self (see _arm_intents)
	var bar := BarModel.create(
		BarModel.for_stage(_stage),
		SafeNum.to_int(_stage.get("bar_max"), 100),
		SafeNum.to_int(_stage.get("win_threshold"), 51),
		player_start,
		opponent_start,
		# The bar rolls what a stubborn vote costs off the battle's own
		# generator, so a seeded battle plays out the same way twice.
		func() -> int: return rng.randi_range(0, 99),
	)

	# In a caucus only the player's own total is scored, so there is nothing
	# to be gained by arguing the other side down.
	bar.scored_only = str(_stage.get("win_mode", "threshold")) == "score"
	return bar


func _setup_deck(config: Dictionary) -> void:
	var deck: Array = config.get("deck", [])
	if deck.is_empty():
		setup_problems.append("the player has no deck")
		return

	for card_id: String in deck:
		if not _cards.has(card_id):
			setup_problems.append("card '%s' is in the deck but not in the card data" % card_id)
		else:
			state.deck.append(card_id)

	_shuffle(state.deck)


# ---------------------------------------------------------------------------
# Playing a card
# ---------------------------------------------------------------------------

## Plays a card from hand.
##
## Returns what happened: `ok` is false with a `reason` when the card cannot
## be played, and the battle is left untouched.
func play_card(card_id: String, discard_ids: Array = []) -> Dictionary:
	if state.is_over():
		return _refused("the battle is already over")
	if not state.hand.has(card_id):
		return _refused("that card is not in hand")

	var card: Dictionary = _cards.get(card_id, {})
	if card.is_empty():
		return _refused("there is no card with the ID '%s'" % card_id)

	var refusal := _discard_refusal(card_id, card, discard_ids)
	if refusal.is_empty() and play_block(card) == ONCE_A_TURN:
		refusal = "this card can be played once a turn"
	if not refusal.is_empty():
		return _refused(refusal)

	# A discount left behind by an earlier card this turn. Never below zero:
	# a card cannot pay you to play it.
	var cost := card_cost(card)
	if cost > state.energy:
		return _refused("not enough time left this turn")

	var effect := CardResolver.resolve(card, _card_context(card))

	# Paying for it, and taking it out of hand.
	state.energy -= cost
	state.hand.erase(card_id)
	for chosen: Variant in discard_ids:
		state.hand.erase(chosen)
		state.turns_waited.erase(str(chosen))
		state.discard.append(str(chosen))
	state.cards_played_this_turn += 1
	state.next_card_bonus = 0     # a carried bonus is spent by the card using it
	state.next_card_discount = 0  # and so is a carried discount
	state.turns_waited.erase(card_id)
	if is_once_a_turn(card):
		state.once_played.append(card_id)

	var named := _answers_moderator(card)
	if named:
		effect["self_plus"] = int(effect.get("self_plus", 0)) + _moderator_bonus()
		_moderator_answered = state.turn
	var applied := _apply_effect(effect)

	# Into the discard pile only AFTER its effects have resolved. Otherwise a
	# card that draws could empty the deck, reshuffle, and deal the player
	# back the very card they just played.
	# A one-use card goes nowhere: it is gone.
	if not is_one_use(card):
		state.discard.append(card_id)

	_keep_card_flags(effect.get("flags", {}))

	var question_answer := {}
	if not _questions.is_empty() and not active_question().is_empty():
		var opens_question := question_open()
		question_answer = _answer_question(card, opens_question)
		if opens_question:
			state.questions_answered_this_turn += 1

	# Who was in front of us before the outcome was checked. If a card
	# finishes a debater the whole room changes underneath the player, and
	# that is the first thing the screen has to say — Cameron watched a card
	# beat opponent four and was told only that a point had been wasted.
	var was_facing := state.opponent_index
	var beaten := current_opponent()

	_check_outcome()

	var result := {
		"ok": true,
		"card_id": card_id,
		"effect": effect,
		"applied": applied,
		"energy_left": state.energy,
	}
	if named:
		result["moderator_bonus"] = _moderator_bonus()
	if not discard_ids.is_empty():
		result["discarded"] = discard_ids.duplicate()
	if not question_answer.is_empty():
		result["question_answer"] = question_answer
	var bout_won := _bout_won_since(was_facing, beaten)
	if not bout_won.is_empty():
		result["bout_won"] = bout_won
	return result


## Why the chosen discards do not fit this card, or "" when they do.
func _discard_refusal(card_id: String, card: Dictionary, discard_ids: Array) -> String:
	# A card that makes you discard (2026-10-21): the discards are chosen by the
	# player and must come from the rest of the hand.
	var needed := discard_required(card)
	if needed > 0:
		var block := play_block(card)
		if not block.is_empty():
			return "this card cannot be played now (%s)" % block
		var rest: Array = state.hand.duplicate()
		rest.erase(card_id)
		if discard_ids.size() != needed:
			return "this card needs %d other cards to discard" % needed
		for chosen: Variant in discard_ids:
			var at := rest.find(chosen)
			if at < 0:
				return "a card to discard is not in hand"
			rest.remove_at(at)
	elif not discard_ids.is_empty():
		return "this card does not discard anything"
	return ""


## The situation a card is resolved in: the room, the audience, the meters and
## any bonus carried over from the card before it.
func _card_context(card: Dictionary) -> Dictionary:
	var context := {
		"affinity": affinity_for(card) * question_multiplier_for(card),
		"segment_share": CardResolver.segment_share(card, _stage),
		"kanban": int(_meta.get("Reputation", 50)),
		"opponent_gaffe": state.opponent_gaffe,
		"next_card_bonus": state.next_card_bonus,
	}
	context.merge(_standing_context(card), true)
	return context


## Side effects the card leaves behind for later in the turn.
func _keep_card_flags(flags: Dictionary) -> void:
	if flags.has("next_card_bonus"):
		state.next_card_bonus = int(flags["next_card_bonus"])
	if flags.has("next_card_discount"):
		state.next_card_discount = int(flags["next_card_discount"])
	if flags.get("reveal_next_intent", false):
		state.next_intent_revealed = true
	if flags.get("cancel_move", false) and _intents != null:
		state.move_cancelled = true


## The news that a debater was finished: who, who is next and how many remain.
## Empty when the player still faces the same opponent (`was_facing`).
func _bout_won_since(was_facing: int, beaten: Dictionary) -> Dictionary:
	if state.opponent_index == was_facing:
		return {}
	return {
		"finished": str(beaten.get("name", "")),
		"next": str(current_opponent().get("name", "")),
		"remaining": state.opponent_count - state.opponent_index,
	}


# The campaign's debate (2026-12-26): a moderator names a suit each turn (the stage's `moderator_suits`). The first card of that suit played in the turn
# is worth a little more; a turn that ignores it raises the line.
var _moderator_answered := 0


## The suit the moderator names this turn, or "".
func moderator_suit() -> String:
	var suits: Variant = _stage.get("moderator_suits")
	return str(suits[state.turn - 1]) if suits is Array and state.turn <= (suits as Array).size() else ""


## True while the suit named this turn has not been played yet.
func moderator_waits() -> bool:
	return not moderator_suit().is_empty() and _moderator_answered != state.turn


func _answers_moderator(card: Dictionary) -> bool:
	return moderator_waits() and str(card.get("suit", "")) == moderator_suit()


func _moderator_bonus() -> int:
	return Levers.whole("debate_suit_bonus")


## Applies a resolved card's numbers, in the order the brief sets out:
## support, then guard, then gaffe, then draw.
func _apply_effect(effect: Dictionary) -> Dictionary:
	var applied := {"gained": 0, "opponent_lost": 0, "guard": 0, "gaffe": 0, "drawn": 0}

	var self_plus := int(effect.get("self_plus", 0))
	var opp_minus := int(effect.get("opp_minus", 0))

	# Piercing IGNORES guard rather than spending it, so the pierced
	# amount is lifted off the bank before the card lands and put back
	# afterwards. Subtracting it for real would let one pierce card
	# strip a guard that the card never claimed to remove.
	var pierced := mini(
		int(effect.get("flags", {}).get("pierce_guard", 0)), state.opponent_block)
	state.opponent_block -= pierced

	# A gain that runs out of undecided people turns to the opponent's own, and
	# their guard is the first thing it meets there (2027-01-02, Cameron's report:
	# cards that do not pierce went past a guard).
	applied["gained"] = state.bar.player_gains(self_plus, state.opponent_block)
	# Who those people were: undecided, or argued off the other side.
	applied["gain_split"] = state.bar.last_gain.duplicate()
	var met_by_gain := int(state.bar.last_gain["guard_stopped"])
	state.opponent_block -= met_by_gain

	# Arguing the opposition down is an attack, so their guard is the
	# first thing it meets and what it absorbs is spent. Until now this
	# went straight through and their "Guarding" intent did nothing at
	# all, which a playtest caught.
	#
	# Where arguing the opposition down does nothing at all (a press
	# conference, a scored caucus) there is no attack for their guard to meet:
	# it is not spent and nothing is reported as stopped (2026-10-23, Cameron's
	# press playtest: the screen said their guard stopped part of an attack
	# that never counted).
	var stopped := 0 if state.bar.reduce_does_nothing() else mini(state.opponent_block, opp_minus)
	state.opponent_block -= stopped
	applied["guard_pierced"] = pierced
	applied["guard_stopped"] = stopped + met_by_gain
	applied["opponent_lost"] = state.bar.opponent_loses(opp_minus - stopped)

	state.opponent_block += pierced

	# Guard is not multiplied by affinity — see CardResolver. It goes into a
	# bank that stays until something attacks, so what is reported is what
	# actually fitted: guarding 5 when you already hold 4 adds 1, not 5.
	var before_guard := state.block
	state.block = mini(state.block + int(effect.get("guard", 0)), state.guard_cap)
	applied["guard"] = state.block - before_guard

	# The gaffe meter never goes below zero, so an apology on a clean record
	# is wasted rather than banked.
	var gaffe := int(effect.get("gaffe", 0))
	var before_gaffe := state.gaffe
	# A stage can make a slip cost double — the media ambush does. Only a
	# gaffe GAINED is multiplied: an apology should not be worth less in a
	# hard room than an easy one.
	if gaffe > 0:
		gaffe *= _gaffe_multiplier()
	state.gaffe = maxi(state.gaffe + gaffe, 0)
	applied["gaffe"] = state.gaffe - before_gaffe
	if gaffe > 0:
		state.gaffe_added_this_turn = true

	applied["drawn"] = _draw(int(effect.get("draw", 0)))

	return applied


## How many OTHER cards from hand this card makes you discard: to pay for it
## (Discard To Play) or as part of its effect before it draws (Discard For Draw).
func discard_required(card: Dictionary) -> int:
	var to_play: Variant = card.get("discard_to_play")
	var for_draw: Variant = card.get("discard_for_draw")
	return (0 if to_play == null else int(to_play)) + (0 if for_draw == null else int(for_draw))


## "" when the card can be played as far as discarding goes, else why not:
## "no_refill" in a room whose hand is never refilled, "few_cards" when the
## rest of the hand is too small. The screen words these; the rules only name them.
##
## ONCE_A_TURN for a card that may be played once a turn and has been.
func play_block(card: Dictionary) -> String:
	if state.once_played.has(str(card.get("card_id", ""))):
		return ONCE_A_TURN
	var needed := discard_required(card)
	if needed <= 0:
		return ""
	if state.draw_mode == "none":
		return "no_refill"
	if state.hand.size() - 1 < needed:
		return "few_cards"
	return ""


## True when ending the turn now would waste energy: energy is left that does not carry over, and a card in hand could still be played with it
## (2026-12-28, Cameron). A room with one pool of energy for the whole fight wastes nothing.
func would_waste_energy() -> bool:
	if state.is_over() or state.energy <= 0 or state.energy_mode == "pool":
		return false
	for card_id: Variant in state.hand:
		var card: Dictionary = _cards.get(str(card_id), {})
		if not card.is_empty() and card_cost(card) <= state.energy and play_block(card).is_empty():
			return true
	return false


## What play_block() says of a card that has already been played this turn and may be played only once in it.
const ONCE_A_TURN := "once_a_turn"


## Whether the Cards tab limits a card to one play a turn. A card that costs nothing and draws could otherwise find itself again without end.
static func is_once_a_turn(card: Dictionary) -> bool:
	return str(card.get("once_a_turn", "")) == "Yes"


## Whether a card is gone once it is played: Word Kept, and the cards a party gives for one use.
static func is_one_use(card: Dictionary) -> bool:
	return str(card.get("special", "")) == SpecialEffects.ONE_USE or str(card.get("one_use", "")) == "Yes"


func _refused(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}


## The suit multiplier for this card in this stage.
##
## A stage may borrow another stage's affinities with "affinity_stage_id".
## The playtest level uses this: its stages have their own IDs so they do not
## pick up the canon stages' rules, but a press conference should still
## favour the same suits wherever it is played.
func affinity_for(card: Dictionary) -> float:
	var element := str(card.get("suit", ""))
	var stage_id := str(_stage.get("affinity_stage_id", _stage.get("stage_id", "")))
	if str(card.get("special", "")) == SpecialEffects.BEST_SUIT:
		var best := 0.0
		for suit: Variant in _affinity:
			if _affinity[suit] is Dictionary:
				best = maxf(best, float((_affinity[suit] as Dictionary).get(stage_id, 1.0)))
		return best if best > 0.0 else 1.0
	var row: Variant = _affinity.get(element)
	if row is Dictionary and (row as Dictionary).has(stage_id):
		return float((row as Dictionary)[stage_id])
	return 1.0


# ---------------------------------------------------------------------------
# Ending the turn
# ---------------------------------------------------------------------------

## Ends the player's turn and runs the opponent's.
##
## Ending a turn without having played anything is how you pass, and passing
## costs you: see _pass_penalty() for what it costs and why.
##
## Returns what the opponent did and how the battle stands afterwards.
func end_turn() -> Dictionary:
	if state.is_over():
		return {"ok": false, "reason": "the battle is already over"}

	var passed := state.cards_played_this_turn == 0
	if passed:
		_pass_penalty()

	# A clean turn cools the gaffe meter, before the opponent answers.
	var cooled := cool_off_due()
	state.gaffe -= cooled

	_discard_rest_of_hand()

	# Step 5: the opponent acts — if there is one. In a press conference the
	# reporters' questions are the opposition and nobody takes a turn, so
	# ending the turn only refills energy and moves the clock on.
	var intent := {"verb": "none", "value": 0}
	var opponent_result := {"verb": "none"}
	if _intents != null:
		intent = _intents.advance()
		if state.move_cancelled:
			intent = {"verb": "none", "value": 0}
			opponent_result = {"verb": "none", "cancelled": true}
		else:
			opponent_result = _resolve_intent(intent)

	# Guard is NOT cleared here. It is a bank now: it stays until something
	# takes it, so a quiet turn spent guarding is still worth something when
	# the attack finally comes.
	if not passed:
		_decline_unanswered_questions()

	# A lobbyist's interest cools while you talk, whatever you said.
	if _affinity_decay() > 0 and state.bar != null and not state.is_over():
		state.bar.player_loses(_affinity_decay())

	_clear_turn_counters()
	var ignored := moderator_waits()

	# Step 6: check, advance, redraw.
	var was_facing := state.opponent_index
	var beaten := current_opponent()
	_check_outcome(true)
	# The TV debate's line may rise once a turn has been survived, so the
	# player sees next turn's number before spending any energy.
	var threshold_rise := 0
	if not state.is_over():
		threshold_rise = _raise_threshold(Levers.whole("debate_ignored_rise") if ignored else 0)
	var bout_won := _bout_won_since(was_facing, beaten)

	# A committee bout won at the end of a turn has already been reset to
	# turn 1 with a full energy and a fresh hand: counting on from there
	# would start the next opponent on turn 2 (and a pass would dock them).
	var fresh_bout := state.opponent_index != was_facing and _sequence_mode == "reset"
	if not state.is_over() and not fresh_bout:
		_start_next_turn(passed)

	return {
		"ok": true,
		"passed": passed,
		"cooled_off": cooled,
		"intent": intent,
		"opponent": opponent_result,
		"bout_won": bout_won,
		"turn": state.turn,
		"outcome": state.outcome,
		"threshold_rise": threshold_rise,
		"moderator_ignored": ignored,
		"threshold": state.bar.threshold if state.bar != null else 0,
	}


## How far the gaffe meter drops if the turn ended now (Cool Off, Cameron). A clean turn is one with at least one card played and none that
## added a gaffe; passing does not cool. Never more than is on the meter. The amount is a Balance row, and 0 turns the rule off. Nothing until the
## Speech Coach has taught it (Cameron, 2026-12-31).
func cool_off_due() -> int:
	if not state.cool_off_learned or state.is_over() or state.cards_played_this_turn == 0 or state.gaffe_added_this_turn:
		return 0
	return clampi(Levers.whole("cool_off_per_clean_turn"), 0, state.gaffe)


## Step 4: the rest of the hand goes, unless the switch says otherwise.
##
## A hand you cannot replace is the exception. In a press conference you
## are dealt six cards and draw no more, so throwing the rest away at the
## end of a turn would end the conference with questions still coming.
##
## A card that waits (SpecialEffects.WAITS) is the other: it stays where it is, and one more turn is counted for it.
func _discard_rest_of_hand() -> void:
	var waiting: Array[String] = []
	for card_id: String in state.hand:
		if str((_cards.get(card_id, {}) as Dictionary).get("special", "")) == SpecialEffects.WAITS:
			waiting.append(card_id)
			state.turns_waited[card_id] = int(state.turns_waited.get(card_id, 0)) + 1
	if bool(_rules.get("discard_hand_end_of_turn", true)) and state.draw_mode != "none":
		for card_id: String in state.hand:
			if not waiting.has(card_id):
				state.discard.append(card_id)
		state.hand.assign(waiting)


## A question left unanswered when the turn ends is a question declined.
## Passing is not the only way to duck one now that a turn can hold more
## cards than it holds questions.
func _decline_unanswered_questions() -> void:
	if _questions.is_empty():
		return
	var unanswered := _questions_per_turn() - state.questions_answered_this_turn
	for _i in maxi(unanswered, 0):
		if current_question().is_empty():
			break
		_decline_question()


## Forgets what only lasted this turn: carried bonuses, the peek at the next
## move, and the counts of cards, items and answers.
func _clear_turn_counters() -> void:
	state.next_card_bonus = 0
	state.next_card_discount = 0
	state.next_intent_revealed = false
	state.cards_played_this_turn = 0
	state.gaffe_added_this_turn = false
	state.items_used_this_turn = {}
	state.questions_answered_this_turn = 0
	state.once_played.clear()
	state.move_cancelled = false


## Moves the clock on, hands out the new turn's energy (less the cost of a
## pass) and refills the hand.
func _start_next_turn(passed: bool) -> void:
	state.turn += 1
	# A pool stage is never topped up: what is left is what is left, and
	# running out means the turns you have left are empty ones.
	if state.energy_mode != "pool":
		var allowance := state.energy_per_turn
		if state.energy_surge_turns > 0:
			allowance += 1
			state.energy_surge_turns -= 1
		if passed:
			allowance -= _pass_cost()
		state.energy = maxi(allowance, 0)
		# The pips (BattleScreen._refresh_energy) are drawn from energy_max,
		# so an Extra Energy item has to raise it too, or the new energy
		# fills a row still three wide (2026-10-17 playtest).
		state.energy_max = maxi(state.energy_per_turn, state.energy)
	# In a press conference what you were dealt is what you have. A card
	# that says "draw" still works; the turn itself gives you nothing.
	if state.draw_mode != "none":
		_draw_up_to_hand_size()


## Raises a survival stage's line by a whole number from its Threshold Rise
## Min to Max (Stages tab, inclusive, rolled off the battle's own seeded
## generator), never past its Threshold Cap (blank = Bar max). Blank Min and
## Max, or any other kind of bar, leave the line alone. Returns how far it
## actually moved, which is less than the roll when the cap got in the way.
func _raise_threshold(more: int = 0) -> int:
	if state.bar == null or state.bar.model != BarModel.Model.SURVIVAL:
		return 0
	var low = _stage.get("threshold_rise_min")
	var high = _stage.get("threshold_rise_max")
	if low == null or high == null:
		return 0
	var lo := maxi(int(low), 0)
	var hi := maxi(int(high), lo)
	var roll := _rng.randi_range(lo, hi) + more
	var cap_value = _stage.get("threshold_cap")
	var cap := state.bar.maximum if cap_value == null else mini(int(cap_value), state.bar.maximum)
	var raised := clampi(state.bar.threshold + roll, state.bar.threshold, maxi(cap, state.bar.threshold))
	var moved := raised - state.bar.threshold
	state.bar.threshold = raised
	return moved


## Deals this stage's questions out of its type's pool.
##
## A room that asks questions no longer names its own: it draws from the
## pool for its kind, so a new question is one row in the workbook rather
## than an edit to every level that has a press conference in it.
##
## Dealt from the battle's own seeded generator, so the same seed asks the
## same questions, and without repeats — being asked the same thing twice in
## one sitting reads as a bug whatever the dice say. A pool smaller than the
## stage needs is used whole rather than padded.
##
## `first` (2026-10-12) is the questions written for this stage itself
## (Stage Questions tab): they are dealt before any from the room's pool, and
## the dealt set is then shuffled so they don't always come first in play.
## `own_share` caps them when the room also has a pool (2026-11-09).
func _draw_questions(pool: Array, first: Array = [], bill: Array = [], bill_share: int = 50,
		own_share: int = 100) -> Array:
	if pool.is_empty() and first.is_empty() and bill.is_empty():
		return []

	# How many this room asks. A stage that says so outright wins: these
	# rooms have no turn limit, so the number of questions IS the length of
	# the stage and it is the level's to set. Otherwise it works out from
	# the clock.
	var wanted := SafeNum.to_int(_stage.get("questions_count"), 0)
	if wanted <= 0:
		wanted = maxi(_questions_per_turn(), 1) * maxi(SafeNum.to_int(_stage.get("turn_limit"), 0), 1)
	# Questions about the level's bill come first, up to their share of the
	# room, so the stage is about the bill without losing its own variety.
	var about_bill: Array = []
	if not bill.is_empty():
		var cap := int(ceil(float(wanted) * float(bill_share) / 100.0))
		about_bill = _shuffled(bill).slice(0, mini(maxi(cap, 1), bill.size()))
	var own := _shuffled(first)
	var rest: Array = []
	for question: Variant in pool:
		if not own.has(question) and not about_bill.has(question):
			rest.append(question)
	own = own.filter(func(question: Variant) -> bool: return not about_bill.has(question))
	# A room with a general pool as well deals its own questions for at most
	# `own_share` percent of what it asks (Cameron, 2026-11-09: the generic
	# Town Hall had 110 of its own and asked little else). A room with only
	# its own questions, or a pool too small to fill the rest, keeps them all.
	if not rest.is_empty() and own_share < 100:
		var own_cap := maxi(int(ceil(float(wanted) * float(own_share) / 100.0)), wanted - rest.size())
		own = own.slice(0, mini(maxi(own_cap, 0), own.size()))
	var bag := about_bill + own + _shuffled(rest)
	var dealt := bag.slice(0, mini(wanted, bag.size()))
	# Only worth a second shuffle when both kinds were dealt; a plain room
	# pool keeps exactly the order (and so the seeded result) it always had.
	if (not own.is_empty() or not about_bill.is_empty()) and dealt.size() > own.size():
		dealt = _shuffled(dealt)
	return dealt


## Fisher-Yates on the battle's generator, the same shuffle the deck gets.
func _shuffled(items: Array) -> Array:
	var bag := items.duplicate()
	for index in range(bag.size() - 1, 0, -1):
		var swap := _rng.randi_range(0, index)
		var held: Variant = bag[index]
		bag[index] = bag[swap]
		bag[swap] = held
	return bag




## How many questions a turn presents.
##
## Cameron's design scheme: a press conference asks one a turn, a policy
## study session two. Before this every CARD answered a question, so three
## energy could burn through three reporters in one turn.
func _questions_per_turn() -> int:
	return maxi(SafeNum.to_int(_stage.get("questions_per_turn"), 1), 1)


## What a slip costs here. Doubled in a media ambush.
func _gaffe_multiplier() -> int:
	var base := maxi(SafeNum.to_int(_stage.get("gaffe_multiplier"), 1), 1)
	return base * 2 if state.item_gaffe_double else base


## How much of a lobbyist's interest cools each turn, whatever you say.
func _affinity_decay() -> int:
	return maxi(SafeNum.to_int(_stage.get("affinity_decay"), 0), 0)


## What saying nothing costs. One energy, from rules.json.
func _pass_cost() -> int:
	return int(_rules.get("pass_energy_penalty", 1))


## The price of a turn spent saying nothing.
##
## Standing up and declining to argue is a real choice — sometimes the right
## one — but it should never be the free one, or the best play in a tight
## spot would be to keep quiet and let the clock run.
##
## Two parts, depending on the stage:
##
## THE ENERGY. Normally it comes off next turn's allowance, which is applied
## where the turn refills. A pool stage is never refilled, so there is
## nothing there to dock and it has to come off what is left of the pool
## straight away. That makes it a permanent cut rather than a lost turn,
## which is the only version that means anything in a caucus.
##
## THE QUESTION. In a press conference the round IS the question in front of
## you, so passing is how you decline it: the next reporter speaks and
## nobody is pleased. There is no other way to duck one, because every card
## you could play would answer it.
func _pass_penalty() -> void:
	if state.energy_mode == "pool":
		state.energy = maxi(state.energy - _pass_cost(), 0)

	if not _questions.is_empty() and not current_question().is_empty():
		_decline_question()


## Ducking the question in front of you.
##
## Energy is close to worthless in a press conference — you are dealt six
## cards for five questions — so the ordinary pass cost meant a player could
## decline every awkward question and finish with the tone untouched and a
## clean record. A playtest found exactly that.
##
## So silence has its own price here: the room cools, and the organisation
## that asked is not pleased, which is felt later because standing carries
## between levels. Both numbers live in the stage's data.
func _decline_question() -> void:
	var cost := SafeNum.to_int(_stage.get("decline_tone_cost"), 3)
	if cost > 0 and state.bar != null:
		state.bar.player_loses(cost)

	state.declined_questions += 1
	state.question_index += 1

	# In an ambush there is nowhere to go. Ducking one question ends it,
	# which is the whole character of the stage.
	if bool(_stage.get("decline_ends_stage", false)):
		_finish("loss", _words.say("outcome.reason.walked_away"))


func _resolve_intent(intent: Dictionary) -> Dictionary:
	# Never negative: a bad data row must not turn an attack into free guard.
	var value := maxi(SafeNum.to_int(intent.get("value")), 0)

	match str(intent.get("verb", "none")):
		"attack":
			# The player's guard is the first thing taken, and what it
			# absorbs is spent — this is the bank being drawn down rather
			# than a shield that happened to be up at the right moment.
			var absorbed := mini(state.block, value)
			var through := maxi(value - state.block, 0)
			state.block -= absorbed
			var lost := state.bar.player_loses(through)
			return {"verb": "attack", "absorbed": absorbed, "damage": lost}

		"gain":
			# The player's guard stands in front of their people here too. A
			# bar with no people on it moves nothing and spends nothing.
			var gained := state.bar.opponent_gains(value, state.block)
			var split := state.bar.last_gain.duplicate() if state.bar.counts_people() else {}
			var met := int(split.get("guard_stopped", 0))
			state.block -= met
			return {
				"verb": "gain",
				"gained": gained,
				"gain_split": split,
				"absorbed": met,
			}

		"block":
			var before := state.opponent_block
			state.opponent_block = mini(state.opponent_block + value, state.guard_cap)
			return {"verb": "block", "guard": state.opponent_block - before}

	return {"verb": "none"}


# ---------------------------------------------------------------------------
# Winning and losing
# ---------------------------------------------------------------------------

## Works out whether the battle has finished.
##
## `end_of_turn` matters for two rules: the turn limit, and the TV debate's
## survival check, which only looks at where things stand once a turn is done.
func _check_outcome(end_of_turn: bool = false) -> void:
	if state.is_over():
		return

	# Losing on gaffes happens the moment it happens, mid-turn.
	if state.gaffe >= state.gaffe_limit:
		_finish("loss", _words.say("outcome.reason.gaffe_limit"))
		return

	if is_press_conference() and _press_conference_closed(end_of_turn):
		return

	# Each of these says whether it settled the battle or this bout.
	if _has_threshold() and _threshold_settled():
		return
	if _scored_bar_settled():
		return
	if bool(_rules.get("opponent_can_win_by_threshold", false)) and state.bar.opponent_has_won():
		_finish("loss", _words.say("outcome.reason.opponent_first"))
		return

	# The TV debate is survived, not won: the player has to be at or above
	# the line at the end of every turn.
	if end_of_turn and state.bar.model == BarModel.Model.SURVIVAL and state.bar.player_below_threshold():
		_finish("loss", _words.say("outcome.reason.fell_below"))
		return

	if end_of_turn:
		_check_turn_limit()


## Closes a press conference when it has run its course, and says whether it did.
##
## A press conference ends when the reporters run out of questions, or
## when the player runs out of anything to answer with. Either way it is
## over rather than lost: what it produces is the organisations pleased
## along the way.
##
## This is bar_model "Single" specifically (is_press_conference()), not
## "any room with a question pool" — 2026-09-25 fix. ST19/ST20/ST21
## (Media Ambush, Lobbyist Meeting, Policy Study) also draw from a
## question pool, but they are real Shared_pool-bar rooms with a real
## support threshold; treating "ran out of questions" as an automatic win
## for them let a room end the moment its questions were used up, at
## whatever the bar happened to read — reported as ST21 "ending at 8"
## instead of its actual win_threshold. Only a stage whose own bar_model
## is genuinely tone-only (no threshold to race toward) ends this way.
func _press_conference_closed(end_of_turn: bool) -> bool:
	# The last question is answered by the first card of its turn, but the
	# turn itself is still the player's: the rest of the hand and energy
	# can keep raising the tone until they end it (2026-10-16, Cameron: it
	# closed on the first card of turn 6 of 6 with energy left). The close
	# therefore waits for the end of the turn, unless nothing is left to
	# play, in which case there is nothing to wait for.
	var no_questions_left := questions_remaining() <= 0
	if no_questions_left and end_of_turn:
		_close_conference()
		return true
	# An empty hand is the end of it. In a conference that never draws, a
	# card once played is gone for good, so the discard is not counted.
	# In one that refills each turn (the real ST04), the discard is
	# reshuffled into the deck when the next hand is drawn, so it counts
	# (2026-10-10: it ended at question 4 of 6 with a full discard pile).
	var can_still_answer := not state.hand.is_empty()
	if state.draw_mode != "none":
		can_still_answer = (can_still_answer or not state.deck.is_empty()
			or not state.discard.is_empty())
	if not can_still_answer:
		# Everything was answered and nothing is left to say: an ordinary
		# close, not "ran out of cards" with questions unanswered.
		_close_conference(not no_questions_left)
		return true
	return false


## Whether this stage has a threshold to race toward.
##
## Three stages have no threshold to cross.
##
## A survival stage is staying alive rather than winning: the win
## comes from lasting the full distance.
##
## A scored stage has no threshold at all. Ending it the moment some
## total was passed would cut short the very thing the player is
## trying to do, which is get as high as they can in the turns they
## have. Both are settled in _check_turn_limit below.
##
## A press conference runs until the reporters are done. Walking out
## early because the tone happened to be good would skip the questions
## still to come, and the answers are the whole point of the stage.
##
## 2026-09-25: this used to read "and _questions.is_empty()", which
## denied a threshold to ANY room with a question pool — including
## ST19/20/21, whose bar is an ordinary Shared_pool with a real
## win_threshold and whose questions are flavor on top of it, not the
## win condition. Only the true press-tone room (bar_model Single, see
## is_press_conference() above) should run out the question pool
## instead of checking a threshold.
func _has_threshold() -> bool:
	return (state.bar.model != BarModel.Model.SURVIVAL
		and state.win_mode != "score"
		and state.bar.model != BarModel.Model.SINGLE)


## Settles a threshold room whose bar has been won, or emptied on either side.
## Returns true when it did, so nothing further is checked.
func _threshold_settled() -> bool:
	if state.bar.player_has_won():
		# A lobbyist room that plays on (Flip Vote At, 2026-12-19): the threshold is won, but the meeting is not over. It ends at the
		# clock or when the player finishes it, and what counts is how high the bar stands then. A gaffe-out above still loses.
		if state.flip_pct > 0:
			state.flip_threshold_met = true
			return true
		# Where a stage lines several people up, the threshold is what it
		# takes to finish THE PERSON IN FRONT OF YOU, not the stage. In a
		# committee the next member of the panel is waiting; on the floor
		# the next debater rises and the house divides again.
		if _sequence_mode != "single" and has_more_opponents():
			_advance_to_next_opponent()
			return true
		_finish("win", _victory_reason())
		state.win_kind = RunStats.KIND_THRESHOLD
		return true

	# Arguing an opponent's own support down to nothing ends them too, even
	# short of the threshold — there is nobody left across the table to be
	# won further over. Checked for every room with a real threshold to
	# race toward (_has_threshold()), not just sequence_mode
	# "continuous" as this used to read: that mode was built for the floor
	# debate but no real stage ever actually uses it (stages.json's own
	# sequence_mode column is "single" or "reset" everywhere), so the rule
	# was a dead seam until 2026-09-29 (Cameron) generalized it. The
	# threshold check above runs first, so a turn that both crosses the
	# threshold AND empties the opponent is still an ordinary win, never
	# this one. has_more_opponents()/_advance_to_next_opponent() already
	# generalize correctly across every sequence_mode: a single-opponent
	# room has no "more", so this becomes an outright win the same as any
	# other one-opponent room; a committee's own bouts advance the same
	# way a threshold win already does.
	if state.bar.opponent <= 0:
		_register_crushed_opponent()
		if has_more_opponents():
			_advance_to_next_opponent()
			return true
		_finish("win", _words.say("outcome.reason.all_argued_out"))
		state.win_kind = RunStats.KIND_ZERO
		return true
	# The mirror image of the rule above: the player's own support argued
	# down to nothing ends the whole stage in a loss outright, not just the
	# current bout — unlike an opponent reaching 0, there's no "next
	# opponent" for the player to recover with (2026-10-01, Cameron).
	# Checked after the player's own threshold win and the opponent's own
	# empty-out above, so a turn that also wins outright is still a win.
	if state.bar.player <= 0:
		_finish("loss", _words.say("outcome.reason.player_argued_out"))
		return true
	return false


## A scored room has no threshold, but the two ends of its bar still count
## (2026-10-10, Cameron): filling it to the maximum ends this opponent as a
## win (the whole stage if they are the last), and emptying it ends the
## stage as a loss. No real stage is scored today; the draft types are.
## Returns true when either end settled it.
func _scored_bar_settled() -> bool:
	if (state.win_mode == "score" and state.bar != null
			and state.bar.model != BarModel.Model.SINGLE):
		if state.bar.player >= state.bar.maximum:
			if has_more_opponents():
				_advance_to_next_opponent()
				return true
			_finish("win", _victory_reason())
			return true
		if state.bar.player <= 0:
			_finish("loss", _words.say("outcome.reason.player_argued_out"))
			return true
	return false


func _check_turn_limit() -> void:
	var limit := turn_limit()
	if limit <= 0 or state.turn < limit:
		return

	# A lobbyist room that was won and played on: the clock running out finishes it as the win it already was.
	if state.flip_threshold_met:
		_finish_flip_room()
		return

	# A press conference's clock and its questions are dealt to match (one
	# question a turn), so the clock running out IS the conference closing —
	# judged on the tone reached, never a plain "time ran out" loss.
	if is_press_conference():
		_close_conference()
		return

	# Surviving to the end IS the win in a TV debate, whatever the general
	# turn-limit switch says.
	if state.bar != null and state.bar.model == BarModel.Model.SURVIVAL:
		_finish("win", _words.say("outcome.reason.survived"))
		return

	# A scored stage is not won or lost on the clock — running out of turns
	# is simply how it ends. Whatever support was reached is the result, and
	# later stages of the level draw on it.
	if state.win_mode == "score":
		# In the units the stage is read in: a caucus counted as a share of
		# the room should not close on a headcount, and a TV debate should
		# close on press tone rather than on "support".
		var closing := (_words.say("outcome.reason.percent_of_room",
				{"count": BarModel.stage_share(_stage, state.player_score())})
			if BarModel.stage_is_percent(_stage)
			else _words.say("outcome.reason.amount_of_unit", {
				"count": state.player_score(),
				"unit": str(_stage.get("bar_unit", "support")).to_lower()}))

		# NAMED FROM THE STAGE. Three kinds of stage are scored — the caucus,
		# the town hall and the TV debate — and this said "the caucus closed"
		# for all three until a playtest screenshot caught a TV debate
		# claiming to be one.
		var what := str(_stage.get("name_en", "")).strip_edges()
		_finish("win", (_words.say("outcome.reason.closed_on",
		{"stage": what, "closing": closing}) if not what.is_empty()
		else _words.say("outcome.reason.closed_on_unnamed", {"closing": closing})))
		return

	match str(_rules.get("turn_limit_outcome", "loss")):
		"highest_support_wins":
			if state.bar.player > state.bar.opponent:
				_finish("win", _words.say("outcome.reason.time_ahead"))
			else:
				_finish("loss", _words.say("outcome.reason.time_behind"))

		"tie_retry":
			_finish("retry", _words.say("outcome.reason.time_no_decision"))

		_:
			_finish("loss", _words.say("outcome.reason.time_short"))


# ---------------------------------------------------------------------------
# The press conference
# ---------------------------------------------------------------------------

## Ends a press conference, judged against its win threshold.
##
## It runs every question it was dealt (one a turn, so "Question 5 of 5" is
## the last turn), then the tone it closed on decides it: at or above the
## stage's win_threshold is a win, below is a loss (Cameron, 2026-09-27).
## Which one only decides whether the win or the loss columns pay out —
## ST04's own Loss Ends Level is "No", so the level carries on either way.
## A conference with no threshold set can only close as a win, as before.
func _close_conference(ran_out_of_cards: bool = false) -> void:
	var threshold := state.bar.threshold if state.bar != null else 0
	var reached := threshold <= 0 or state.bar.player >= threshold
	_finish("win" if reached else "loss", _conference_closing(ran_out_of_cards, reached))


## What the outcome panel says about how a press conference closed.
##
## The count of unanswered questions is recorded rather than judged: what it
## should cost beyond the tone is Cameron's, and this is the line those
## endings will hang off.
func _conference_closing(ran_out_of_cards: bool = false, reached: bool = true) -> String:
	# Named from the stage, because a policy study session and a lobbyist
	# meeting both run on questions and neither of them is a press
	# conference. It said so anyway until a playtest read it.
	var what := str(_stage.get("name_en", "")).strip_edges()
	var threshold := state.bar.threshold if state.bar != null else 0
	var lines: Array[String] = []
	if threshold > 0 and not what.is_empty():
		lines.append(_words.say(
			"outcome.reason.conference_reached" if reached else "outcome.reason.conference_short", {
				"stage": what,
				"count": state.bar.player,
				"unit": str(_stage.get("bar_unit", "press tone")).to_lower(),
				"threshold": threshold}))
	else:
		lines.append(_words.say("outcome.reason.concludes", {"stage": what}) if not what.is_empty()
			else _words.say("outcome.reason.concludes_unnamed"))

	if ran_out_of_cards:
		lines.append(_words.say("outcome.reason.nothing_left"))

	var declined := state.declined_questions
	if declined > 0:
		lines.append(_words.say("outcome.reason.unanswered", {"count": declined}))

	return " ".join(lines)


## The row of a card in this fight, {} for one it does not know.
func card_row(card_id: String) -> Dictionary:
	return _cards.get(card_id, {})


## What this card costs right now, after any discount a card left behind.
##
## Public because the hand has to show it: a card whose face says 2 and
## which then charges 1 is a screen the player stops trusting, and so is the
## reverse. Floors at zero — a card cannot pay you to play it.
func card_cost(card: Dictionary) -> int:
	return maxi(SafeNum.to_int(card.get("cost"), 0) - state.next_card_discount, 0)


## Where the player stands, for the effects that care.
##
## Read fresh each time rather than cached: "if you trail the opponent" has
## to mean the moment the card is played, not the moment the hand was dealt.
func _standing_context(card: Dictionary = {}) -> Dictionary:
	return {
		"turns_waited": int(state.turns_waited.get(str(card.get("card_id", "")), 0)),
		"self_gaffe": state.gaffe,
		"opponent_will": str(current_intent().get("verb", "none")),
		"player_support": state.bar.player if state.bar != null else 0,
		"opponent_support": state.bar.opponent if state.bar != null else 0,
	}


## What a card will actually do in this room, before it is played.
##
## The printed number on a card is not what happens: affinity multiplies the
## two support numbers, so a Divisive "+3" is a 2 in a committee. A playtest
## reported this as the card not working, which is what happens when a screen
## shows a promise the rules do not keep.
##
## Returns the resolved amounts plus `does_nothing`, which is true when every
## number on the card is inert here — an attack in a press conference, or a
## guard card in a room where nobody attacks you.
func preview(card: Dictionary) -> Dictionary:
	var effect := CardResolver.resolve(card, {
		"affinity": affinity_for(card) * question_multiplier_for(card),
		"segment_share": CardResolver.segment_share(card, _stage),
		"kanban": int(_meta.get("Reputation", 50)),
		"opponent_gaffe": state.opponent_gaffe,
		"next_card_bonus": state.next_card_bonus,
	}.merged(_standing_context(card)))

	if _answers_moderator(card):
		effect["self_plus"] = int(effect.get("self_plus", 0)) + _moderator_bonus()

	# A number the rules will refuse to use is worse than no number: it
	# invites the player to count on it.
	var reduce_counts := state.bar == null or not state.bar.reduce_does_nothing()
	var guard_counts := _intents != null

	effect["opp_minus_counts"] = reduce_counts
	effect["guard_counts"] = guard_counts

	# A gaffe counts. It was left out of this test, which produced a card
	# reading "Gaffe +1. Nothing this card does counts in this room." — a
	# sentence that contradicts itself. Doing something bad is still doing
	# something, and the player should be told which.
	#
	# A fired special effect counts too. A card like C11 "Work the Room
	# First" prints all five plain numbers as 0 by design — its whole effect
	# is SpecialEffects.gd's own "flags" side channel (next_card_bonus,
	# reveal_next_intent, a discount, ...), which this check used to ignore
	# entirely. That made a buff-only card read as useless in EVERY room,
	# not just the one a playtest happened to find it in — the five-number
	# check was blind to anything that isn't one of those five numbers.
	effect["does_nothing"] = (
		int(effect.get("self_plus", 0)) == 0
		and int(effect.get("draw", 0)) == 0
		and int(effect.get("gaffe", 0)) == 0
		and (int(effect.get("opp_minus", 0)) == 0 or not reduce_counts)
		and (int(effect.get("guard", 0)) == 0 or not guard_counts)
		and not (bool(effect.get("flags", {}).get("special_triggered", false))
			and (reduce_counts or not SpecialEffects.only_helps_the_attack(card.get("special")))))

	# Every card answers the question in front of you, whatever else it does
	# — so a card whose numbers are all inert here still spends a question.
	# The card face has to say so, or spending one is an accident.
	effect["answers_question"] = not active_question().is_empty()

	# Cards that make you discard: how many, and whether that is possible now.
	effect["needs_discard"] = discard_required(card)
	effect["play_block"] = play_block(card)

	return effect


## True when this stage is driven by reporters' questions rather than by
## somebody taking turns opposite the player.
##
## It stays true once the last question is answered, so the screen does not
## change its shape at the moment the conference ends.
##
## 2026-09-25: a question pool alone is not enough. ST19/20/21 (Media Ambush,
## Lobbyist Meeting, Policy Study Session) also draw from a question pool but
## are real Shared_pool rooms with a named opponent and a genuine win
## threshold — treating them as a press conference made the opponent row show
## "Reporter" instead of the real person (playtest #4) and made the room end
## the moment the pool ran dry instead of at its threshold (playtest #7).
## Only a stage whose declared bar_model is Single is the true press-tone
## room; everything else with a question pool asks questions on top of an
## ordinary bar.
func is_press_conference() -> bool:
	return not _questions.is_empty() and state.bar != null and state.bar.model == BarModel.Model.SINGLE


## The question waiting to be answered, or empty when there are none left.
func current_question() -> Dictionary:
	if state.question_index < 0 or state.question_index >= _questions.size():
		return {}
	return _questions[state.question_index]


## The question this turn is about. Playing a card moves the queue on at once,
## but the turn's question stays the same until the turn ends, so anything that
## shows who is listening reads this instead of current_question().
func turn_question() -> Dictionary:
	if _questions.is_empty():
		return {}
	var per_turn := _questions_per_turn()
	if state.questions_answered_this_turn >= per_turn:
		var idx := state.question_index - state.questions_answered_this_turn
		if idx >= 0 and idx < _questions.size():
			return _questions[idx]
	return current_question()


## How the currently drawn question treats this card's suit, as a second
## multiplier composed alongside stage affinity — 1.0 outside a
## question-asking room, or on a Medium grade.
func question_multiplier_for(card: Dictionary) -> float:
	var question := active_question()
	if question.is_empty():
		return 1.0
	match _grade_of(card, question):
		"S": return _question_strong_multiplier
		"W": return _question_weak_multiplier
	return 1.0


## The question a card played now is answered against: the one in front of
## you while it is open, otherwise the one already answered this turn, since
## every card played in a turn counts toward that turn's question
## (Cameron, 2026-10-19). Empty when the room asks nothing.
func active_question() -> Dictionary:
	if question_open():
		return current_question()
	if state.questions_answered_this_turn > 0:
		var idx := state.question_index - 1
		if idx >= 0 and idx < _questions.size():
			return _questions[idx]
	return {}


## True while a card played now would still answer this turn's question.
## Once the turn's question is answered, further cards answer nothing and
## nothing about the next question is shown or applied until the turn ends.
func question_open() -> bool:
	if _questions.is_empty() or current_question().is_empty():
		return false
	return state.questions_answered_this_turn < _questions_per_turn()


## True when this room dealt questions, has asked every one, and the stage
## carries on regardless (2026-11-02). Only a committee does this: its
## questions are dealt once for the whole stage while each new opponent
## restarts the clock, so the later bouts outlast the questions. From then on
## nothing is asked, no organization is listening, and the argument is open.
## Never true before the first question, in a room that asks none, or once
## the stage is over; false mid-turn after the last question was just answered.
func in_open_debate() -> bool:
	return not _questions.is_empty() and current_question().is_empty() \
		and state.questions_answered_this_turn == 0 and not state.is_over()


func questions_remaining() -> int:
	return maxi(_questions.size() - state.question_index, 0)


## The organisations pleased so far. The floor debate draws on these.
func pleased_boosters() -> Array[String]:
	return state.pleased_boosters


## The organisations a weak-graded answer has annoyed so far this stage.
func displeased_boosters() -> Array[String]:
	return state.displeased_boosters


## The organisations a strong answer has set back so far this stage
## (a question's optional `displeases_boosters`).
func opposed_boosters() -> Array[String]:
	return state.opposed_boosters


## The organisations whose own member was argued down to zero support this
## stage (§7.2's instant-win rule, 2026-09-29). GameState applies a flat
## standing penalty to each.
func crushed_opponent_boosters() -> Array[String]:
	return state.crushed_opponent_boosters


## "Question 2 of 5", for the header.
func question_caption() -> String:
	if _questions.is_empty():
		return ""
	return _words.say("caption.question", {
		"number": mini(state.question_index - (state.questions_answered_this_turn
			if state.questions_answered_this_turn >= _questions_per_turn() else 0) + 1,
			_questions.size()),
		"total": _questions.size()})


## Uses a card as the answer to the question on the floor.
##
## Every card answers. Answering in the suit the question invites also
## pleases the organisation behind it — a data-driven answer to a question
## about costs satisfies the people who asked it. Answering weak annoys that
## same organisation instead (2026-09-28, Cameron). The grade's own effect
## on the card's numbers happens earlier, in play_card()'s context, via
## question_multiplier_for() — this function only handles the booster and
## the standing weak-answer counter.
##
## Returns { "grade": "S"/"M"/"W" }.
func _answer_question(card: Dictionary, advance := true) -> Dictionary:
	var question := active_question()
	if question.is_empty():
		return {}

	var grade := _grade_of(card, question)

	match grade:
		"S":
			# A strong answer pleases whoever asked, as it always has — and
			# a theme can now name more than one organisation at once
			# ("BO01; BO02"), so it can please several with a single answer.
			# 2026-09-28, Cameron: on top of this, still, the card's own
			# numbers are also boosted this round — see
			# question_multiplier_for().
			for booster: String in (question.get("pleases_boosters", []) as Array):
				_tally_answer(booster, "pleased")
				if not state.pleased_boosters.has(booster):
					state.pleased_boosters.append(booster)
			# 2026-10-10, Cameron: some themes also work AGAINST other
			# organisations when answered well (the Question Themes tab's
			# optional "Annoys" column).
			for booster: String in (question.get("displeases_boosters", []) as Array):
				_tally_answer(booster, "opposed")
				if not state.opposed_boosters.has(booster):
					state.opposed_boosters.append(booster)
		"W":
			# 2026-09-28, Cameron: a weak answer no longer costs tone at
			# all — it penalizes the card's own effect this round
			# (question_multiplier_for()) AND annoys the same organisation
			# a strong answer would have pleased. state.weak_answers still
			# counts every weak answer given, as a standing lifetime tally.
			for booster: String in (question.get("pleases_boosters", []) as Array):
				_tally_answer(booster, "displeased")
				if not state.displeased_boosters.has(booster):
					state.displeased_boosters.append(booster)
			state.weak_answers += 1
		_:
			# A Middle answer does nothing by itself, but a suit whose kin
			# suit is Strong (or Weak) here earns a mild please (or annoy)
			# for the organizations the question names.
			var mild := kin_effect(card, question)
			if not mild.is_empty():
				for booster: String in (question.get("pleases_boosters", []) as Array):
					_tally_answer(booster, mild)

	if advance:
		state.question_index += 1
	return {"grade": grade}


## What answering the current question with this card WOULD tally, without
## changing anything: {grade, pleased, displeased, opposed} (lists of
## organisation ids). Empty when no question is open.
func answer_effect(card: Dictionary) -> Dictionary:
	var question := active_question()
	if question.is_empty():
		return {}
	var grade := _grade_of(card, question)
	var pleases: Array = question.get("pleases_boosters", [])
	var out := {"grade": grade, "pleased": [], "displeased": [], "opposed": [],
		"mild_pleased": [], "mild_displeased": []}
	if grade == "S":
		out["pleased"] = pleases.duplicate()
		out["opposed"] = (question.get("displeases_boosters", []) as Array).duplicate()
	elif grade == "W":
		out["displeased"] = pleases.duplicate()
	else:
		var mild := kin_effect(card, question)
		if not mild.is_empty():
			out[mild] = pleases.duplicate()
	return out


## For a Middle answer: "mild_pleased" when the card suit's kin suit is Strong on
## this question, "mild_displeased" when it is Weak, otherwise "" (Kin Suit column
## of the Suits tab; a card of any other grade, or a suit with no kin, gives "").
func kin_effect(card: Dictionary, question: Dictionary) -> String:
	if _grade_of(card, question) != "M":
		return ""
	var kin := str(Levers.kin_of.get(str(card.get("suit", "")), ""))
	if kin.is_empty():
		return ""
	var grades: Dictionary = question.get("grades", {})
	match str(grades.get(kin, "M")):
		"S":
			return "mild_pleased"
		"W":
			return "mild_displeased"
	return ""


## Counts one answer toward an organisation's standing change this stage.
func _tally_answer(booster_id: String, kind: String) -> void:
	var row: Dictionary = state.booster_tally.get(booster_id,
		{"pleased": 0, "displeased": 0, "opposed": 0})
	row[kind] = int(row.get(kind, 0)) + 1
	state.booster_tally[booster_id] = row


## Every answer counted per organisation (BoosterStanding reads this).
func booster_tally() -> Dictionary:
	return state.booster_tally


## How well this card's suit answers this question: "S", "M" or "W".
##
## Two shapes of question are understood. The questions Cameron wrote in the
## workbook grade all six suits; the earlier hand-written ones name a single
## suit they prefer, which reads as S for that suit and M for the rest.
func _grade_of(card: Dictionary, question: Dictionary) -> String:
	var suit := str(card.get("suit", ""))

	var grades: Dictionary = question.get("grades", {})
	if not grades.is_empty():
		return str(grades.get(suit, "M"))

	return "S" if suit == str(question.get("prefers_suit", "")) else "M"


# ---------------------------------------------------------------------------
# Working through several opponents
# ---------------------------------------------------------------------------

## The fields a mid-stage save keeps: everything that carries from one
## opponent to the next, or that the stage's result is built from. The bar is
## left out on purpose: a new opponent always starts a fresh one.
const CHECKPOINT_FIELDS := [
	"deck", "hand", "discard", "turn", "energy", "energy_max", "block",
	"opponent_block", "next_card_bonus", "next_card_discount",
	"cards_played_this_turn", "gaffe_added_this_turn", "questions_answered_this_turn",
	"items_used_this_turn", "turn_limit_bonus", "gaffe", "opponent_gaffe", "once_played", "turns_waited", "move_cancelled",
	"next_intent_revealed", "question_index", "declined_questions",
	"weak_answers", "pleased_boosters", "displeased_boosters",
	"opposed_boosters", "booster_tally", "crushed_opponent_boosters", "win_margins",
]


## A save point taken the moment an opponent is defeated, so a stage with
## several opponents can be picked up at the next one. {} when there is
## nothing worth saving (one opponent, or the stage is over).
func checkpoint() -> Dictionary:
	if state.opponent_count <= 1 or state.opponent_index <= 0 or state.is_over():
		return {}
	var saved := {"opponent_index": state.opponent_index, "fields": {}}
	for field: String in CHECKPOINT_FIELDS:
		var value: Variant = state.get(field)
		saved["fields"][field] = value.duplicate(true) if (value is Array or value is Dictionary) else value
	return saved


## Puts a checkpoint() back into a freshly set-up engine: brings on each
## opponent the same way play does, then restores what was carried.
func restore_checkpoint(saved: Dictionary) -> void:
	var target := int(saved.get("opponent_index", 0))
	if target <= 0 or target >= _opponents.size():
		return
	while state.opponent_index < target:
		_advance_to_next_opponent()
	var fields: Dictionary = saved.get("fields", {})
	for field: String in CHECKPOINT_FIELDS:
		if not fields.has(field):
			continue
		var value: Variant = fields[field]
		var current: Variant = state.get(field)
		if current is Array:
			(current as Array).assign(value as Array)
		elif current is Dictionary:
			state.set(field, (value as Dictionary).duplicate(true))
		else:
			state.set(field, value)
	# An item's extra turns were part of what was saved: the questions those turns need are dealt again.
	_sync_questions_to_clock()


## The rooms that ask from this question pool put a lobbyist across the
## table, and the lobbyist's organization is always watching (Cameron,
## 2026-11-12). It is a pool name rather than a Balance number: it only says
## which of the five pools is the lobbyist's.
const LOBBYIST_POOL := "lobbyist_meeting"


## The lobbyist's organization for a Lobbyist Meeting, from the first opponent
## the room was given; blank for every other room or an opponent with none.
func _lobbyist_organization(config: Dictionary) -> String:
	if str(_stage.get("question_pool", "")) != LOBBYIST_POOL:
		return ""
	var opponents: Array = config.get("opponents", [])
	var first: Dictionary = opponents[0] if not opponents.is_empty() else _opponent
	var org: Variant = first.get("affiliation")
	return "" if org == null else str(org).strip_edges()


## Each question, with the lobbyist's organization added to the organizations it
## pleases when the question names it on neither side (a strong answer then
## pleases it). A question that already pleases or displeases it is left alone.
func _naming_the_room_organization(questions: Array) -> Array:
	if _room_organization.is_empty():
		return questions
	var named: Array = []
	for question: Variant in questions:
		var copy: Dictionary = (question as Dictionary).duplicate(true)
		var pleases: Array = copy.get("pleases_boosters", [])
		var displeases: Array = copy.get("displeases_boosters", [])
		if not pleases.has(_room_organization) and not displeases.has(_room_organization):
			pleases = [_room_organization] + pleases
			copy["pleases_boosters"] = pleases
		named.append(copy)
	return named


## Every question the room's pools could ask, once each (a question in two lists counts once).
func _question_candidates(config: Dictionary) -> Array:
	var seen := {}
	var all: Array = []
	for list_name: String in ["question_pool_first", "question_pool_bill", "question_pool"]:
		for question: Variant in config.get(list_name, []):
			var key := _question_key(question as Dictionary)
			if not seen.has(key):
				seen[key] = true
				all.append(question)
	return all


func _question_key(question: Dictionary) -> String:
	return str(question.get("id", question.get("text", var_to_str(question))))


## A turn an item adds (TURNS, used in the Office or mid-stage) is a turn with a question in a room that asks one a turn (a press conference, a policy
## study, a lobbyist meeting): without one the room ran out of questions and closed on its old turn (a tester's report, 2026-11-29: a Wristwatch
## on the last turn of a press conference did nothing). The room is given the questions those turns need: ones not yet asked first, then ones already
## asked again, never the same twice running while another is left (Cameron, 2026-11-30: the pool reuses questions). The draw has its own generator,
## so it never moves the battle's own random stream, and the same item on the same seed asks the same questions. Idempotent: it only adds
## what is missing, so it is safe to call after a restore. A room with no clock gains nothing: an item cannot put a clock on it.
func _sync_questions_to_clock() -> void:
	if _questions.is_empty() or turn_limit() <= 0 or state.turn_limit_bonus <= 0:
		return
	var target := _questions_base_count + state.turn_limit_bonus * _questions_per_turn()
	if _questions.size() >= target:
		return
	var source := _question_source if not _question_source.is_empty() else _questions
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(("%d|more_questions" % int(_rng.seed)).hash())
	var asked := {}
	for question: Variant in _questions:
		asked[_question_key(question as Dictionary)] = true
	var fresh: Array = source.filter(func(question: Variant) -> bool: return not asked.has(_question_key(question as Dictionary)))
	var added: Array = []
	while _questions.size() + added.size() < target:
		var queue := _shuffled_by(rng, fresh if not fresh.is_empty() else source)
		if fresh.is_empty() and queue.size() > 1:
			# Asked again: not the one just asked, while another is left.
			var last := _question_key((added[-1] if not added.is_empty() else _questions[-1]) as Dictionary)
			var first_key := _question_key(queue[0] as Dictionary)
			if first_key == last:
				queue.push_back(queue.pop_front())
		var picked: Dictionary = (queue[0] as Dictionary).duplicate(true)
		if not fresh.is_empty():
			fresh = fresh.filter(func(question: Variant) -> bool: return _question_key(question as Dictionary) != _question_key(picked))
		added.append(picked)
	_questions.append_array(_naming_the_room_organization(added))


func _shuffled_by(rng: RandomNumberGenerator, items: Array) -> Array:
	var bag := items.duplicate()
	for index in range(bag.size() - 1, 0, -1):
		var swap := rng.randi_range(0, index)
		var held: Variant = bag[index]
		bag[index] = bag[swap]
		bag[swap] = held
	return bag


## The lobbyist's organization in a Lobbyist Meeting, else blank: the one the
## stage screen always lists first among those applying scrutiny.
func room_organization() -> String:
	return _room_organization


## Whoever is being argued with at the moment.
func current_opponent() -> Dictionary:
	if state.opponent_index < 0 or state.opponent_index >= _opponents.size():
		return _opponent
	return _opponents[state.opponent_index]


func has_more_opponents() -> bool:
	return state.opponent_index + 1 < _opponents.size()


## Records whoever's own support was just argued down to zero, by their
## organisation (Affiliation, opponents.json) — deduplicated, since a
## committee sequence could crush more than one member of the same
## organisation. An opponent with no Affiliation named costs nobody.
func _register_crushed_opponent() -> void:
	var booster_id := str(current_opponent().get("affiliation", ""))
	if booster_id.is_empty():
		return
	if not state.crushed_opponent_boosters.has(booster_id):
		state.crushed_opponent_boosters.append(booster_id)


## "Opponent 2 of 5", for the header. Empty when there is only one.
func opponent_caption() -> String:
	if state.opponent_count <= 1:
		return ""
	return _words.say("caption.opponent", {
		"number": state.opponent_index + 1, "total": state.opponent_count})


## Brings on the next opponent.
##
## In a committee this is a fresh argument: support, gaffes, guard, energy,
## the clock and the cards all start again, because beating someone should
## not leave you worn down for the next person.
##
## On the floor it is a fresh vote but not a fresh start: the house divides
## again on the new debater, so the seat count goes back to where the stage
## opened — but your gaffes, your hand, your deck and the clock all follow
## you in. Beating five debaters means winning five divisions on one set of
## nerves and one afternoon.
func _advance_to_next_opponent() -> void:
	_note_bout_won()
	state.opponent_index += 1
	_opponent = _opponents[state.opponent_index]
	state.move_cancelled = false   # it was the last one's move that was stopped
	state.opponent_block = 0   # and the last one's guard (2027-01-01: it stood up for the next one in a caucus, a floor debate, and a town hall)
	_arm_intents()

	if _sequence_mode == "reset":
		_reset_for_new_bout()
	elif _sequence_mode == "stream":
		# A town hall: the clock and your record carry across the queue, but
		# each new face is a fresh three energy. Neither of the other two
		# modes does that — "reset" would wipe the gaffes you have earned
		# and "continuous" would leave you empty-handed in front of somebody
		# who has not heard you speak yet.
		state.energy = state.energy_per_turn
		state.energy_max = state.energy_per_turn
		if state.bar != null:
			state.bar = _build_bar(
				SafeNum.to_int(_stage.get("player_start"), 0),
				SafeNum.to_int(_stage.get("opp_start"), 0))
	elif state.bar != null:
		state.bar = _build_bar(
			SafeNum.to_int(_stage.get("player_start"), 0),
			SafeNum.to_int(_stage.get("opp_start"), 0))


## Writes down how many turns were left when the opponent in front of the player was beaten, as a share of the stage's own turn limit (never the
## turns an item added): what the vote reading counts (VoteRead, 2026-12-07). Called just before the next opponent steps up and when the stage is won.
func _note_bout_won() -> void:
	state.win_margins.append(VoteRead.margin(state.turn, SafeNum.to_int(_stage.get("turn_limit"), 0)))


## Everything a new bout starts fresh with.
func _reset_for_new_bout() -> void:
	state.gaffe = 0
	# Not a flat 0: an Extra Guard item's own bonus (§7.2's bank, above)
	# has to start every fresh opponent banked, the same way an Extra
	# Energy or Extra Draw item's own bonus already carries into every
	# bout via state.energy_per_turn/hand_size, neither of which this
	# function resets.
	state.block = clampi(_item_guard_bonus, 0, state.guard_cap)
	state.opponent_block = 0
	state.next_card_bonus = 0
	state.next_card_discount = 0
	state.next_intent_revealed = false
	state.turn = 1
	# A fresh bout is a fresh turn: what was played against the last opponent
	# must not hide a pass against this one.
	state.cards_played_this_turn = 0
	state.gaffe_added_this_turn = false
	state.items_used_this_turn = {}
	state.questions_answered_this_turn = 0
	state.once_played.clear()
	state.turns_waited = {}
	state.move_cancelled = false

	state.energy = state.energy_max
	if state.energy_mode != "pool":
		state.energy = state.energy_per_turn
		state.energy_max = state.energy_per_turn

	if state.bar != null:
		state.bar = _build_bar(
			SafeNum.to_int(_stage.get("player_start"), 0),
			SafeNum.to_int(_stage.get("opp_start"), 0))

	# A clean deck, so the last argument's spent cards are not a handicap.
	state.deck.assign(state.deck + state.hand + state.discard)
	state.hand.clear()
	state.discard.clear()
	_shuffle(state.deck)
	_draw_up_to_hand_size()


## What to say when the player wins, which depends on what they just did.
func _victory_reason() -> String:
	if _sequence_mode != "single" and state.opponent_count > 1:
		return _words.say("outcome.reason.all_argued_down", {"count": state.opponent_count})
	return _words.say("outcome.reason.threshold")


## The player gives the stage up (Abandon Level, 2026-11-10): an immediate
## loss, with the stage's ordinary loss penalties. Nothing happens once the
## stage is already over.
func forfeit() -> void:
	if not state.is_over():
		_finish("loss", _words.say("outcome.reason.abandoned"))


## True while a won lobbyist room waits for the player to finish it (the Finish the meeting button).
func can_finish_meeting() -> bool:
	return state.flip_threshold_met and not state.is_over()


## The player ends a won lobbyist room early; the bar as it stands is what counts.
func finish_meeting() -> void:
	if can_finish_meeting():
		_finish_flip_room()


func _finish_flip_room() -> void:
	_finish("win", _victory_reason())
	state.win_kind = RunStats.KIND_THRESHOLD


func _finish(outcome: String, reason: String) -> void:
	if outcome == "win":
		_note_bout_won()
		if state.flip_pct > 0 and state.bar != null:
			state.flip_earned = LobbyistFlip.reached(state.bar.player, state.bar.maximum, state.flip_pct)
	state.outcome = outcome
	state.outcome_reason = reason
	state.win_kind = RunStats.KIND_OTHER if outcome == "win" else ""   # the two paths that know better set it right after


# ---------------------------------------------------------------------------
# The deck
# ---------------------------------------------------------------------------

## Draws cards, reshuffling the discard pile back in when the deck runs dry.
## Returns how many were actually drawn.
func _draw(count: int) -> int:
	var drawn := 0
	for _index in count:
		if state.deck.is_empty():
			if state.discard.is_empty():
				break   # every card is already in hand; nothing left to draw
			state.deck.assign(state.discard)
			state.discard.clear()
			_shuffle(state.deck)
		state.hand.append(state.deck.pop_front())
		drawn += 1
	return drawn


func _draw_up_to_hand_size() -> int:
	return _draw(maxi(state.hand_size - state.hand.size(), 0))


## Shuffles in place, using the engine's own random number generator so a
## test that sets a seed deals the same cards every run.
func _shuffle(cards: Array) -> void:
	for index in range(cards.size() - 1, 0, -1):
		var swap_with := _rng.randi_range(0, index)
		var held: Variant = cards[index]
		cards[index] = cards[swap_with]
		cards[swap_with] = held


# ---------------------------------------------------------------------------
# For the UI
# ---------------------------------------------------------------------------

## What the opponent is about to do, for the line at the top of the screen.
func current_intent() -> Dictionary:
	if state != null and state.move_cancelled:
		return {"verb": "none", "value": 0, "cancelled": true}
	return _intents.peek() if _intents != null else {"verb": "none", "value": 0}


## The move after that — only known once a card has revealed it.
func upcoming_intent() -> Dictionary:
	if _intents == null or not state.next_intent_revealed:
		return {}
	return _intents.peek_ahead()


## What the Speech Coach's gaffe lessons let the player see about a card: WARN_NONE; WARN_SHORT (yellow, lesson 2) when playing it would leave
## one gaffe before the limit; WARN_LIMIT (red, lesson 1) when playing it would reach the limit and end the stage.
const WARN_NONE := 0
const WARN_SHORT := 1
const WARN_LIMIT := 2


func gaffe_warning(card: Dictionary) -> int:
	if state.gaffe_sense <= 0 or state.is_over():
		return WARN_NONE
	var added := int(preview(card).get("gaffe", 0))
	if added <= 0:
		return WARN_NONE
	added *= _gaffe_multiplier()
	var after := state.gaffe + added
	if after >= state.gaffe_limit:
		return WARN_LIMIT
	if state.gaffe_sense >= 2 and after == state.gaffe_limit - 1:
		return WARN_SHORT
	return WARN_NONE


## True only when one more gaffe would end the stage. The UI turns the gaffe
## counter red on this and nothing else.
func gaffe_is_critical() -> bool:
	return state.gaffe >= state.gaffe_limit - 1


## The stage's turn limit including any turns an item added. 0 still means
## "no limit" — an item cannot put a clock on a stage that has none.
func turn_limit() -> int:
	var base := SafeNum.to_int(_stage.get("turn_limit"), 0)
	return base + state.turn_limit_bonus if base > 0 else 0


# ---------------------------------------------------------------------------
# Items (design/proposals/inventory.md)
# ---------------------------------------------------------------------------

## Uses an item mid-stage. `effects` is the item's stage effects, already
## resolved to real numbers by the caller: [ { "token": "ENERGY", "amount": 1 } ].
## Free, and not a card play — it does not touch cards_played_this_turn, so
## it neither costs energy nor saves the player from the pass penalty.
##
## Refused, with the reason's Text key, when the stage is over or the item
## has already been used `uses_per_turn` times this turn. The engine cannot
## see the inventory; whether the player HAS one is the caller's question.
func use_item(item_id: String, effects: Array, uses_per_turn: int) -> Dictionary:
	if state.is_over():
		return {"ok": false, "reason": _words.say("item.refused.battle_over")}
	var used := int(state.items_used_this_turn.get(item_id, 0))
	if used >= uses_per_turn:
		return {"ok": false, "reason": _words.say("item.refused.turn_limit")}

	for effect: Dictionary in effects:
		_apply_item_bonus(str(effect.get("token", "")), int(effect.get("amount", 0)), true)
	state.items_used_this_turn[item_id] = used + 1
	return {"ok": true}


## One stage effect. The same five words mean the same thing whether the item
## was used in the Office (applied at setup, `now` false) or mid-stage (`now`
## true): "+1 energy for the stage" is +1 energy every turn of it, so a
## mid-stage ENERGY also tops up the turn in progress, and a mid-stage DRAW
## raises the hand size and deals the card straight away.
func _apply_item_bonus(token: String, amount: int, now: bool) -> void:
	if amount == 0:
		return
	match token.to_upper():
		"ENERGY":
			# Never below one energy a turn, so a penalty (Exhaustion) cannot lock a stage.
			state.energy_per_turn = maxi(state.energy_per_turn + amount, 1) if amount < 0 else state.energy_per_turn + amount
			if now:
				state.energy = maxi(state.energy + amount, 0)
				state.energy_max = maxi(state.energy_max, state.energy)
				# A per-turn stage's row is energy_per_turn wide, so the pip
				# row grows the moment the item is used, not a turn later.
				if state.energy_mode != "pool":
					state.energy_max = maxi(state.energy_max, state.energy_per_turn)
		"GUARD":
			state.block = clampi(state.block + amount, 0, state.guard_cap)
			# Remembered so _reset_for_new_bout() can re-grant it, whether this
			# came from a Level-duration item's own setup-time bonus or a
			# Stage-duration one used mid-battle — either way, "this stage"
			# covers every opponent a committee's sequence_mode: "reset" fights.
			_item_guard_bonus += amount
		"DRAW":
			state.hand_size = maxi(state.hand_size + amount, 0)
			if now and amount > 0:
				_draw(amount)
		"TURNS":
			state.turn_limit_bonus += amount
			_sync_questions_to_clock()
		"GAFFE_CAP":
			state.gaffe_limit = maxi(state.gaffe_limit + amount, 1)
		"GAFFE_DOUBLE":
			state.item_gaffe_double = true
		"ENERGY_TURNS":
			# `amount` turns of one extra energy, this one included: the turn in progress gets it now.
			if now:
				state.energy += 1
				state.energy_max = maxi(state.energy_max, state.energy)
				state.energy_surge_turns += amount - 1
			else:
				state.energy_surge_turns += amount
		_:
			# A Card ID: that card goes straight into the hand (Word Kept).
			if now and _cards.has(token):
				for _copy in amount:
					state.hand.append(token)


## "Turn 3 of 8" for the header.
func turn_caption() -> String:
	if not moderator_suit().is_empty():
		return _words.say("caption.moderator" if moderator_waits() else "caption.moderator_done", {
			"turn": state.turn, "total": turn_limit(), "suit": moderator_suit()})
	return _words.say("caption.turn", {
		"turn": state.turn, "total": turn_limit()})

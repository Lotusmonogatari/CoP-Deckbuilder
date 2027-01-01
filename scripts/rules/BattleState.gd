class_name BattleState
extends RefCounted
## Everything that is true about a battle right now.
##
## Just the numbers and the piles of cards — no rules, no decisions. The
## battle engine reads and writes this; the UI reads it to know what to draw;
## the save system writes it out whole.
##
## Keeping it separate from the engine means a battle can be saved and
## restored mid-turn by copying this one object.

# --- Cards -----------------------------------------------------------------
var deck: Array[String] = []       ## card IDs, top of the deck first
var hand: Array[String] = []
var discard: Array[String] = []

# --- This turn -------------------------------------------------------------
var turn := 1
var energy := 0                    ## spendable now
var energy_per_turn := 3

## How energy is handed out.
##
##   "per_turn"  refills to energy_per_turn every turn. The normal case.
##   "pool"      handed out once for the whole stage and never refilled, so
##               spending it is a budget rather than a rhythm. The caucus.
var energy_mode := "per_turn"

## How many pips to draw: a turn's worth normally, the whole pool otherwise.
var energy_max := 3

## How the stage is decided.
##
##   "threshold"  reach the win threshold. The normal case.
##   "score"      there is no threshold. The stage runs its full length and
##                however high the support got is the result, which later
##                stages draw on.
var win_mode := "threshold"
var hand_size := 5

## Guard the player is holding, as a bank.
##
## It is not spent at the end of a turn: it stacks up to `guard_cap` and stays
## there until something attacks, at which point it is the first thing taken.
## That makes guarding an investment you make when you expect trouble, rather
## than a reaction you have to time exactly right.
var block := 0

## The same bank on the opponent's side. It absorbs the player's attempts to
## argue their supporters away, which is what makes their "Guarding" intent
## mean something.
var opponent_block := 0

## The most guard either side can be holding at once. Read from balance.json
## at setup; the cap is what stops a player turtling indefinitely.
var guard_cap := 5

## A bonus left behind for the next card played this turn (C11 Groundwork).
var next_card_bonus := 0

## A discount a card left for the next one played this turn (C36 Offer a
## Private Word). Spent by the card that uses it and cleared at end of turn,
## exactly like next_card_bonus.
var next_card_discount := 0

## The cards played this turn that may be played only once a turn (the Cards tab's Once A Turn).
var once_played: Array[String] = []

## How many turns each card that waits in the hand has waited, by card ID.
var turns_waited: Dictionary = {}

## Set when a card has stopped the move the opponent announced. Cleared when the turn ends.
var move_cancelled := false

## How many cards have been played this turn. Ending a turn on zero is how a
## player passes, and passing costs something — see BattleEngine.end_turn().
##
## Counted rather than inferred from the energy spent, because a card can
## cost nothing and a pool stage can leave energy unspent quite legitimately.
var cards_played_this_turn := 0

## Whether any card played this turn added a gaffe. A turn with a card played and no gaffe added cools the meter (BattleEngine.cool_off_due()).
var gaffe_added_this_turn := false

## How many of this turn's questions have been answered. A press conference
## presents one a turn and a study session two; cards beyond that play
## normally without consuming a reporter.
var questions_answered_this_turn := 0

## How many times each item (SHxx) has been used this turn, e.g.
## { "SH04": 1 }. Using an item is free and is not a card play, so it does
## not count towards cards_played_this_turn — but each item has its own
## Uses Per Turn cap, and this is what that cap is checked against.
var items_used_this_turn: Dictionary = {}

## Turns added to the stage's own turn limit by an item (TURNS). Kept apart
## from the stage row so the stage data itself is never changed.
var turn_limit_bonus := 0

## Set by the Bottle of District Sake (GAFFE_DOUBLE): every gaffe gained in this stage counts double.
var item_gaffe_double := false

## The Speech Coach's gaffe lessons learned (0 to 2): what tint a card that would add gaffes may wear.
var gaffe_sense := 0

## Whether the player has learned to keep their composure at the Speech Coach, so that a clean turn lowers the gaffe meter.
var cool_off_learned := false

## Set by the same item (ENERGY_TURNS): how many more turn starts hand out one extra energy.
var energy_surge_turns := 0

# --- Standing --------------------------------------------------------------
var gaffe := 0
var gaffe_limit := 5
var opponent_gaffe := 0

# --- The stage --------------------------------------------------------------
var bar: BarModel = null

## Set when a card reveals what the opponent will do after this turn.
var next_intent_revealed := false

# --- The press conference ---------------------------------------------------
## How cards arrive.
##
##   "refill"  top the hand back up every turn. The normal case.
##   "none"    you are dealt a hand at the start and that is all you get,
##             unless a card itself says otherwise.
var draw_mode := "refill"

## Which reporter's question is waiting, counting from zero.
var question_index := 0

## How many reporters were left without an answer. Nobody is pleased by
## silence, and the closing text says how many times it happened.
var declined_questions := 0

## How many were answered in a suit the question grades weak. Counted rather
## than only felt, so the closing text can tell a stage lost to bad answers
## from one lost to silence.
var weak_answers := 0

## The organisations pleased by answering in the suit they invited. These
## carry out of the stage and into the floor debate.
var pleased_boosters: Array[String] = []

## The organisations annoyed by a weak-graded answer to their own question
## (2026-09-28, Cameron: "link weak answers to a penalty"). Unlike
## pleased_boosters, this never carries a buff into a later stage — it only
## feeds the standing penalty GameState applies once the stage ends.
var displeased_boosters: Array[String] = []

## The organisations a STRONG answer works against (2026-10-10, Cameron): a
## theme can name organisations that lose standing when the player answers it
## well, e.g. a strong answer on Ainu preferential rights pleases the Ainu
## groups and sets back the groups opposed. Feeds only the standing penalty
## GameState applies at the end of the stage, never a carried buff.
var opposed_boosters: Array[String] = []

## Every answer counted per organisation (2026-10-16, Cameron): {booster_id:
## {pleased, displeased, opposed}}. The three lists above stay deduplicated
## (icons, carried buffs); this is what the standing arithmetic reads.
var booster_tally: Dictionary = {}

## The organisations whose own member was argued all the way down to zero
## support this stage — an instant win short of the threshold (2026-09-29,
## Cameron). Deduplicated the same way displeased_boosters is (a committee
## sequence could crush more than one of the same organisation's members);
## GameState applies a flat standing penalty to each once the stage ends.
var crushed_opponent_boosters: Array[String] = []

# --- Several opponents in one stage ----------------------------------------
## Which opponent is being argued with, counting from zero, and how many
## there are in total. Both are 0 and 1 in an ordinary one-opponent stage.
var opponent_index := 0
var opponent_count := 1

## How the battle finished: "ongoing", "win", "loss", or "retry".
var outcome := "ongoing"
var outcome_reason := ""
## How a win came about (RunStats.KIND_*): the threshold was reached, the opponent was argued down to nothing, or neither (a survival, a
## vote, a scored room). Blank until the battle is won.
var win_kind := ""
## One number from 0 to 1 for each opponent beaten so far: the turns left when they fell over the stage's own turn limit (VoteRead, 2026-12-07).
var win_margins: Array = []

## A lobbyist room that plays on after it is won (LobbyistFlip, 2026-12-19). `flip_pct` is the stage's Flip Vote At number (0 = an
## ordinary room); `flip_threshold_met` is set when the threshold is first reached, and the room then waits for the clock or for the
## player to finish it; `flip_earned` says the bar ended at or above `flip_pct` of its maximum, so one vote flips.
var flip_pct := 0
var flip_threshold_met := false
var flip_earned := false


func is_over() -> bool:
	return outcome != "ongoing"


## The player's current standing, whichever shape the stage uses.
func player_score() -> int:
	return bar.player if bar != null else 0


func to_dictionary() -> Dictionary:
	return {
		"deck": deck.duplicate(),
		"hand": hand.duplicate(),
		"discard": discard.duplicate(),
		"turn": turn,
		"energy": energy,
		"block": block,
		"gaffe": gaffe,
		"gaffe_limit": gaffe_limit,
		"opponent_gaffe": opponent_gaffe,
		"opponent_block": opponent_block,
		"bar": bar.to_dictionary() if bar != null else null,
		"outcome": outcome,
		"outcome_reason": outcome_reason,
		"win_kind": win_kind,
		"win_margins": win_margins.duplicate(),
	}

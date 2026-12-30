class_name LessonCards
extends RefCounted
## The two cards the guided lesson asks the player to play: one that only gains, and one that lowers the opponent (2026-12-30).
## An opening hand is drawn at random, so the lesson looks for them in the hand first and then in the draw pile, and changes places
## with a card in the hand. About three decks in a hundred have no plain Opponent card: one that also adds a gaffe or two stands in, and
## in fewer than one in a hundred no pair can be paid for in one turn, so the lesson leaves that step out. No card is added or lost. Pure: it reads and moves the engine's own piles.


## The most gaffes a stand-in Opponent card may add; the fewest are taken first.
const MOST_GAFFES := 2


## {gain, hit}: card IDs the player can afford together this turn, "" for one the deck does not hold.
static func find(engine: BattleEngine) -> Dictionary:
	var gains: Array[Dictionary] = []
	var hits: Array[Dictionary] = []
	var seen := {}
	for id: String in engine.state.hand + engine.state.deck:
		if seen.has(id):
			continue
		seen[id] = true
		var card := engine.card_row(id)
		if card.is_empty() or engine.discard_required(card) > 0:
			continue
		var effect := engine.preview(card)
		var gaffe := int(effect.get("gaffe", 0))
		if gaffe < 0 or gaffe > MOST_GAFFES:
			continue
		var entry := {"id": id, "cost": engine.card_cost(card), "rank": _rank(effect, engine.state.hand.has(id))}
		if int(effect.get("self_plus", 0)) > 0 and int(effect.get("opp_minus", 0)) == 0 and gaffe == 0:
			gains.append(entry)
		elif int(effect.get("opp_minus", 0)) > 0:
			entry["rank"] = int(entry["rank"]) + (20 if int(effect.get("self_plus", 0)) > 0 else 0) + 100 * gaffe
			hits.append(entry)
	var best := {"gain": "", "hit": ""}
	var best_rank := 1 << 30
	for gain: Dictionary in gains:
		if int(gain["cost"]) > engine.state.energy:
			continue
		# A gain card with nothing to follow it is still a lesson, but any pair comes before it.
		if int(gain["rank"]) + 1000 < best_rank:
			best_rank = int(gain["rank"]) + 1000
			best = {"gain": gain["id"], "hit": ""}
		for hit: Dictionary in hits:
			var rank := int(gain["rank"]) + int(hit["rank"])
			if int(gain["cost"]) + int(hit["cost"]) <= engine.state.energy and rank < best_rank:
				best_rank = rank
				best = {"gain": gain["id"], "hit": hit["id"]}
	return best


## Lower is better: a card that does one thing, and one already in the hand.
static func _rank(effect: Dictionary, in_hand: bool) -> int:
	return int(effect.get("guard", 0)) * 4 + int(effect.get("draw", 0)) * 4 + (0 if in_hand else 3)


## Puts `wanted` in the hand: each one still in the draw pile changes places with a card in the hand that is not wanted.
static func bring(state: BattleState, wanted: Array[String]) -> void:
	for id: String in wanted:
		if id.is_empty() or state.hand.has(id):
			continue
		var from := state.deck.find(id)
		if from < 0:
			continue
		for place in range(state.hand.size() - 1, -1, -1):
			if not wanted.has(state.hand[place]):
				state.deck[from] = state.hand[place]
				state.hand[place] = id
				break

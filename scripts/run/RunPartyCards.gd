class_name RunPartyCards
extends RefCounted
## The cards the parties give (2027-01-01, Cameron's ladder; design/proposals/party_cards_2027-01-01/PARTY_CARDS_LADDER.md).
##
## Each party has one suit and one rare effect. Its cards are Cards-tab rows with a Party and a Party Step:
##   Directive  the player's own party, one use: for every so many of the whip's weekly Directives met
##   Votes      any party, one use: for every so many bill votes cast on that party's side
##   Opinion    any party, for good: when its opinion of the player is high enough
## The one-use cards come as inventory items (Shop rows whose Grants names the card), like Word Kept. A card given for good joins the
## collection. It rests, out of every deck, while that party's opinion is low, and a deck holds only so many.
## Every function takes `gs`, the GameState autoload. The numbers are Balance rows ("Party Card: ...").

const STEP_DIRECTIVE := "Directive"
const STEP_VOTES := "Votes"
const STEP_OPINION := "Opinion"


## The card a party gives at a step, or {}.
static func card_of(party_id: String, step: String) -> Dictionary:
	for card: Dictionary in DataDB.party_cards + DataDB.one_use_cards:
		if str(card.get("party", "")) == party_id and str(card.get("party_step", "")) == step:
			return card
	return {}


## The inventory item that holds a one-use card, or {}.
static func item_of(card_id: String) -> Dictionary:
	for item: Dictionary in DataDB.shop:
		for grant: Dictionary in Items.split_grants(item)["stage"]:
			if str(grant.get("target", "")) == card_id:
				return item
	return {}


# ---------------------------------------------------------------------------
# One use: Directives met, and votes on a party's side
# ---------------------------------------------------------------------------

## Whether voting `choice` stands on the side this position takes. A neutral party has no side, and abstaining takes none.
static func on_their_side(position: Dictionary, choice: String) -> bool:
	match str(position.get("disposition", "")):
		"Supportive": return choice == WhipPick.YES
		"Opposed": return choice == WhipPick.NO
	return false


static func votes_with(gs: Node, party_id: String) -> int:
	return int(gs.party_votes.get(party_id, 0))


## How far the count toward the next card has come, 0 to one less than needed.
static func votes_toward_next(gs: Node, party_id: String) -> int:
	return votes_with(gs, party_id) % Levers.whole("party_card_votes_needed")


static func directives_toward_next(gs: Node) -> int:
	return int(gs.directives_met) % Levers.whole("party_card_directives_needed")


## What voting `choice` on this bill would bring from the parties whose card it earns, a line for each, for the vote screen; "" when none.
## `label` is the vote's name on the screen ("Vote Aye").
static func vote_preview(gs: Node, bill: Dictionary, choice: String, label: String = "") -> String:
	var lines: Array[String] = []
	for position: Dictionary in _sides_shared(bill, choice):
		var party_id := str(position.get("party_id", ""))
		if votes_toward_next(gs, party_id) + 1 == Levers.whole("party_card_votes_needed"):
			var item := item_of(str(card_of(party_id, STEP_VOTES).get("card_id", "")))
			if not item.is_empty() and has_room(gs, item):
				lines.append(Text.say("party_card.vote_preview", {"choice": label, "party": party_name(party_id), "count": Levers.whole("party_card_votes_needed"),
					"item": str(item.get("name", ""))}))
	return "\n".join(lines)


## A vote was cast and recorded: counts it for every party on the same side, gives the card at each full count, and returns a line for each.
static func vote_recorded(gs: Node, bill: Dictionary, choice: String) -> Array[String]:
	var lines: Array[String] = []
	for position: Dictionary in _sides_shared(bill, choice):
		var party_id := str(position.get("party_id", ""))
		gs.party_votes[party_id] = votes_with(gs, party_id) + 1
		if votes_toward_next(gs, party_id) == 0:
			lines.append_array(_give_item(gs, party_id, STEP_VOTES))
	return lines


## A weekly Directive was met: counts it, and gives the own party's card at each full count. Returns what the week's report says.
static func directive_met(gs: Node) -> Array[String]:
	gs.directives_met += 1
	if directives_toward_next(gs) != 0:
		return []
	return _give_item(gs, RunParties.own_party_id(gs), STEP_DIRECTIVE)


static func _sides_shared(bill: Dictionary, choice: String) -> Array:
	return (bill.get("positions", []) as Array).filter(func(position: Dictionary) -> bool: return on_their_side(position, choice))


static func has_room(gs: Node, item: Dictionary) -> bool:
	var cap := Items.stack_cap(item)
	return cap <= 0 or RunInventory.item_count(gs, str(item.get("item_id", ""))) < cap


## Puts the item in the inventory and says so; with no room left it says that instead. Nothing when the party has no such card.
static func _give_item(gs: Node, party_id: String, step: String) -> Array[String]:
	var item := item_of(str(card_of(party_id, step).get("card_id", "")))
	if item.is_empty():
		return []
	var words := {"party": party_name(party_id), "item": str(item.get("name", "")), "count": Items.stack_cap(item)}
	if RunInventory.add_item(gs, str(item["item_id"])) <= 0:
		return [Text.say("party_card.no_room", words)]
	return [Text.say("party_card.item_given", words)]


static func party_name(party_id: String) -> String:
	for party: Dictionary in DataDB.parties:
		if str(party.get("party_id", "")) == party_id:
			return str(party.get("name", party_id))
	return party_id


# ---------------------------------------------------------------------------
# For good: a very high opinion
# ---------------------------------------------------------------------------

## Gives every card a party's opinion has now earned, and takes a resting card out of the deck. The Office tells both.
## Safe to call often: each card is given once in a run, so one that was trimmed away does not come back.
static func check_opinions(gs: Node) -> void:
	for card: Dictionary in DataDB.party_cards:
		var id := str(card.get("card_id", ""))
		var party_id := str(card.get("party", ""))
		if not gs.party_cards_given.has(id) and RunParties.party_opinion(gs, party_id) >= Levers.whole("party_card_opinion_needed"):
			gs.party_cards_given.append(id)
			if not gs.owned_cards.has(id):
				gs.owned_cards.append(id)
			_tell(gs, "entered", card)
		elif gs.deck.has(id) and rests(gs, id):
			gs.deck.erase(id)
			fill_deck(gs)
			_tell(gs, "left", card)


static func _tell(gs: Node, edge: String, card: Dictionary) -> void:
	gs.pending_trigger_alerts.append({"kind": "party_card", "edge": edge, "name": str(card.get("name_en", "")),
		"party": party_name(str(card.get("party", "")))})


static func is_party_card(card_id: String) -> bool:
	return DataDB.party_cards.has(DataDB.get_card(card_id))


## A party's card rests while that party thinks too little of the player: it stays in the collection, and no deck can hold it.
static func rests(gs: Node, card_id: String) -> bool:
	return is_party_card(card_id) \
		and RunParties.party_opinion(gs, str(DataDB.get_card(card_id).get("party", ""))) < Levers.whole("party_card_rests_below")


## Why a deck cannot hold these cards as far as the party cards go, or "".
static func deck_refusal(gs: Node, chosen: Array) -> String:
	var held := 0
	for card_id: String in chosen:
		if not is_party_card(card_id):
			continue
		held += 1
		if rests(gs, card_id):
			return Text.say("party_card.rests", {"card": str(DataDB.get_card(card_id).get("name_en", "")),
				"party": party_name(str(DataDB.get_card(card_id).get("party", ""))), "count": Levers.whole("party_card_rests_below")})
	if held > Levers.whole("party_card_most_in_deck"):
		return Text.say("party_card.too_many", {"count": Levers.whole("party_card_most_in_deck")})
	return ""


## The owned cards that could join this deck one after another, party cards only while they are awake and there is a place for them.
static func spare_cards(gs: Node, chosen: Array, wanted: int) -> Array[String]:
	var spare: Array[String] = []
	for card_id: String in gs.owned_cards:
		if spare.size() >= wanted:
			break
		if not chosen.has(card_id) and not spare.has(card_id) and (not is_party_card(card_id) or deck_refusal(gs, chosen + spare + [card_id]).is_empty()):
			spare.append(card_id)
	return spare


## Fills the deck's empty places from the cards owned.
static func fill_deck(gs: Node) -> void:
	gs.deck.append_array(spare_cards(gs, gs.deck, maxi(RunInventory.deck_size(gs) - gs.deck.size(), 0)))

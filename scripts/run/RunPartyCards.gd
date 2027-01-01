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
## The player is never told beforehand that a card is coming (Cameron, 2027-01-01): the whip or the party's leader hands it over in a pop-up.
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


## A vote was cast and recorded: counts it for every party on the same side, and each full count earns that party's card.
static func vote_recorded(gs: Node, bill: Dictionary, choice: String) -> void:
	for position: Dictionary in bill.get("positions", []):
		if on_their_side(position, choice):
			var party_id := str(position.get("party_id", ""))
			gs.party_votes[party_id] = votes_with(gs, party_id) + 1
			if votes_toward_next(gs, party_id) == 0:
				_earn(gs, card_of(party_id, STEP_VOTES))


## A weekly Directive was met: counts it, and each full count earns the own party's card.
static func directive_met(gs: Node) -> void:
	gs.directives_met += 1
	if directives_toward_next(gs) == 0:
		_earn(gs, card_of(RunParties.own_party_id(gs), STEP_DIRECTIVE))


# ---------------------------------------------------------------------------
# Handing them over: the whip or the party's leader, in the Office
# ---------------------------------------------------------------------------

static func _earn(gs: Node, card: Dictionary) -> void:
	if not card.is_empty():
		gs.party_gifts.append(str(card["card_id"]))


## The next card somebody has for the player, or {}: { card, giver (opponent ID), item }. One the inventory has no room for waits until it has.
static func next_gift(gs: Node) -> Dictionary:
	for card_id: String in gs.party_gifts:
		var card := DataDB.get_card(card_id)
		var item := item_of(card_id)
		if card.is_empty() or (BattleEngine.is_one_use(card) and (item.is_empty() or not has_room(gs, item))):
			continue
		var party := DataDB.get_party_by_id(str(card.get("party", "")))
		return {"card": card, "item": item,
			"giver": str(party.get("chief_whip_opp_id" if str(card.get("party_step", "")) == STEP_DIRECTIVE else "leader_opp_id", ""))}
	return {}


## The player takes the card next_gift() named: a one-use card into the inventory, one for good into the collection.
static func take_gift(gs: Node) -> void:
	var gift := next_gift(gs)
	if gift.is_empty():
		return
	var card_id := str(gift["card"]["card_id"])
	gs.party_gifts.erase(card_id)
	if BattleEngine.is_one_use(gift["card"]):
		RunInventory.add_item(gs, str(gift["item"]["item_id"]))
	elif not gs.owned_cards.has(card_id):
		gs.owned_cards.append(card_id)


static func has_room(gs: Node, item: Dictionary) -> bool:
	var cap := Items.stack_cap(item)
	return cap <= 0 or RunInventory.item_count(gs, str(item.get("item_id", ""))) < cap


static func party_name(party_id: String) -> String:
	for party: Dictionary in DataDB.parties:
		if str(party.get("party_id", "")) == party_id:
			return str(party.get("name", party_id))
	return party_id


# ---------------------------------------------------------------------------
# For good: a very high opinion
# ---------------------------------------------------------------------------

## Every card a party's opinion has now earned waits for its leader to hand it over, and a resting card leaves the deck (the Office tells that).
## Safe to call often: each card is given once in a run, so one that was trimmed away does not come back.
static func check_opinions(gs: Node) -> void:
	for card: Dictionary in DataDB.party_cards:
		var id := str(card.get("card_id", ""))
		var party_id := str(card.get("party", ""))
		if not gs.party_cards_given.has(id) and RunParties.party_opinion(gs, party_id) >= Levers.whole("party_card_opinion_needed"):
			gs.party_cards_given.append(id)
			_earn(gs, card)
		elif gs.deck.has(id) and rests(gs, id):
			gs.deck.erase(id)
			fill_deck(gs)
			gs.pending_trigger_alerts.append({"kind": "party_card", "edge": "left", "name": str(card.get("name_en", "")), "party": party_name(party_id)})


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

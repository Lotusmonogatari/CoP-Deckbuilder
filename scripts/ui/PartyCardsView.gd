class_name PartyCardsView
extends RefCounted
## The "Party cards" block on a party's page (2027-01-01, Cameron): the cards this party gives, what each does, and how far along the
## player is. Draws what RunPartyCards says; decides nothing.


static func card(party_id: String, look: Dictionary) -> Control:
	var block := OfficeFrameStyles.card(look, Text.say("party_card.heading"))
	block.name = "PartyCards"
	var column := block.get_node("Column") as VBoxContainer
	column.add_child(UiKit.line(Text.say("party_card.blurb", {"count": Levers.whole("party_card_most_in_deck")}), "SmallLabel"))
	if party_id == RunParties.own_party_id(GameState):
		_add(column, RunPartyCards.card_of(party_id, RunPartyCards.STEP_DIRECTIVE), Text.say("party_card.step_directive",
			{"met": RunPartyCards.directives_toward_next(GameState), "count": Levers.whole("party_card_directives_needed")}))
	_add(column, RunPartyCards.card_of(party_id, RunPartyCards.STEP_VOTES), Text.say("party_card.step_votes",
		{"met": RunPartyCards.votes_toward_next(GameState, party_id), "count": Levers.whole("party_card_votes_needed")}))
	var keeper := RunPartyCards.card_of(party_id, RunPartyCards.STEP_OPINION)
	_add(column, keeper, _opinion_line(party_id, str(keeper.get("card_id", ""))))
	return block


## Where the card given for good stands: still to earn, in the collection, or at rest.
static func _opinion_line(party_id: String, card_id: String) -> String:
	if not GameState.party_cards_given.has(card_id):
		return Text.say("party_card.step_opinion", {"count": Levers.whole("party_card_opinion_needed"), "score": RunParties.party_opinion(GameState, party_id)})
	if RunPartyCards.rests(GameState, card_id):
		return Text.say("party_card.deck_rests", {"party": RunPartyCards.party_name(party_id), "count": Levers.whole("party_card_rests_below")})
	return Text.say("party_card.step_owned")


## One card: its name with its suit and cost, what it does, and how it is earned.
static func _add(column: VBoxContainer, card: Dictionary, earned: String) -> void:
	if card.is_empty():
		return
	var box := UiKit.tight_column()
	box.name = "PartyCard_" + str(card["card_id"])
	box.add_child(UiKit.line(str(card.get("name_en", "")), "HeaderLabel"))
	box.add_child(UiKit.line(Text.say("party_card.facts", {"suit": str(card.get("suit", "")), "cost": int(card.get("cost", 0)),
		"effect": str(card.get("effect_text", ""))})))
	box.add_child(UiKit.line(earned, "SmallLabel"))
	column.add_child(box)

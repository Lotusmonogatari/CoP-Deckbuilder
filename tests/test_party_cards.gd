extends GutTest
## The cards the parties give (2027-01-01, Cameron): how they are earned, the two limits on a deck, and what each new effect does in a fight.

const OWN := "PT03"     # the party of PC01
const OTHER := "PT06"

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")


func after_each() -> void:
	GameState.load_save(_saved)


func _keeper(party_id: String) -> String:
	return str(RunPartyCards.card_of(party_id, RunPartyCards.STEP_OPINION).get("card_id", ""))


func _item(party_id: String, step: String) -> String:
	return str(RunPartyCards.item_of(str(RunPartyCards.card_of(party_id, step).get("card_id", ""))).get("item_id", ""))


## Sets the opinion another party has of the player, whatever its friends think.
func _opinion(party_id: String, wanted: int) -> void:
	for _i: int in 12:
		var name := RunPartyCards.party_name(party_id)
		var direct := RunParties.party_favorability(GameState, name) + 2 * (wanted - RunParties.party_opinion(GameState, party_id))
		if party_id == RunParties.own_party_id(GameState):
			GameState.meta["Party support"] = direct
		else:
			GameState.party_standing[name] = direct


# --- the data ---------------------------------------------------------------

func test_every_party_gives_a_card_for_votes_and_one_for_good_in_one_suit() -> void:
	for party: Dictionary in DataDB.parties:
		var id := str(party["party_id"])
		var votes := RunPartyCards.card_of(id, RunPartyCards.STEP_VOTES)
		var keeper := RunPartyCards.card_of(id, RunPartyCards.STEP_OPINION)
		assert_false(votes.is_empty() or keeper.is_empty(), id)
		assert_eq(str(votes["suit"]), str(keeper["suit"]), id)
		assert_true(BattleEngine.is_one_use(votes))
		assert_false(BattleEngine.is_one_use(keeper))
		assert_false(RunPartyCards.item_of(str(votes["card_id"])).is_empty(), "%s comes as an item" % votes["card_id"])
	for protagonist: String in ["PC01", "PC02", "PC03", "PC04"]:
		GameState.start_new_run(protagonist)
		assert_false(RunPartyCards.card_of(RunParties.own_party_id(GameState), RunPartyCards.STEP_DIRECTIVE).is_empty(), protagonist)


func test_no_opening_deck_training_or_word_kept_item_holds_one() -> void:
	for card: Dictionary in DataDB.cards:
		assert_null(card.get("party"), str(card["card_id"]))
	for card_id: String in GameState.owned_cards:
		assert_false(RunPartyCards.is_party_card(card_id), card_id)
	for item_id: String in RunWordKept.items_by_suit().values():
		for grant: Dictionary in Items.split_grants(DataDB.get_shop_item(item_id))["stage"]:
			assert_null(DataDB.get_card(str(grant["target"])).get("party"), item_id)


# --- earning them -----------------------------------------------------------

## Votes until the next one fills the count.
func _one_vote_short(party_id: String) -> void:
	GameState.party_votes[party_id] = Levers.whole("party_card_votes_needed") - 1


func test_votes_on_a_partys_side_count_and_its_leader_has_a_card_at_every_full_count() -> void:
	var bill := {"bill_id": "BI01", "positions": [{"party_id": OWN, "disposition": "Supportive"}, {"party_id": OTHER, "disposition": "Opposed"},
		{"party_id": "PT01", "disposition": "Neutral"}]}
	for turn: int in Levers.whole("party_card_votes_needed") - 1:
		RunPartyCards.vote_recorded(GameState, bill, "Yes")
	RunPartyCards.vote_recorded(GameState, bill, "Abstain")
	assert_eq(RunPartyCards.next_gift(GameState), {}, "abstaining is nobody's side")
	RunPartyCards.vote_recorded(GameState, bill, "Yes")
	var gift := RunPartyCards.next_gift(GameState)
	assert_eq(str(gift["giver"]), str(DataDB.get_party_by_id(OWN)["leader_opp_id"]))
	assert_eq(RunPartyCards.votes_toward_next(GameState, OWN), 0)
	assert_eq(RunPartyCards.votes_with(GameState, OTHER), 0)
	assert_eq(RunPartyCards.votes_with(GameState, "PT01"), 0, "a neutral party has no side")
	# It is the player's once the pop-up is read.
	var item := _item(OWN, RunPartyCards.STEP_VOTES)
	assert_eq(RunInventory.item_count(GameState, item), 0)
	RunPartyCards.take_gift(GameState)
	assert_eq(RunInventory.item_count(GameState, item), 1)
	assert_eq(RunPartyCards.next_gift(GameState), {})


func test_a_card_waits_while_the_inventory_has_no_room_for_it() -> void:
	var item := _item(OTHER, RunPartyCards.STEP_VOTES)
	var cap := Items.stack_cap(DataDB.get_shop_item(item))
	GameState.inventory[item] = cap
	_one_vote_short(OTHER)
	RunPartyCards.vote_recorded(GameState, {"positions": [{"party_id": OTHER, "disposition": "Opposed"}]}, "No")
	assert_eq(RunPartyCards.next_gift(GameState), {}, "nobody offers what cannot be taken")
	GameState.inventory[item] = cap - 1
	assert_eq(str(RunPartyCards.next_gift(GameState)["item"]["item_id"]), item, "and it is not lost")


func test_a_recorded_floor_vote_counts_and_an_absence_does_not() -> void:
	var bill := (DataDB.floor_votes.values() as Array).filter(func(row: Dictionary) -> bool: return str(row.get("bill_id", "")) == "BI01")[0] as Dictionary
	var side: Dictionary = (bill["positions"] as Array).filter(func(p: Dictionary) -> bool: return str(p["disposition"]) == "Supportive")[0]
	var party := str(side["party_id"])
	var result := {"passed": true, "totals": {"Yes": 60, "No": 41, "Abstain": 0}}
	RunParties.record_floor_vote(GameState, bill, result, "Yes", true)
	assert_eq(RunPartyCards.votes_with(GameState, party), 0)
	GameState.statute_book.clear()
	_one_vote_short(party)
	RunParties.record_floor_vote(GameState, bill, result, "Yes")
	assert_eq(str(RunPartyCards.next_gift(GameState)["card"]["party"]), party)


func test_met_directives_bring_the_whip_with_the_own_partys_card() -> void:
	for turn: int in Levers.whole("party_card_directives_needed") - 1:
		RunPartyCards.directive_met(GameState)
	assert_eq(RunPartyCards.next_gift(GameState), {})
	RunPartyCards.directive_met(GameState)
	var gift := RunPartyCards.next_gift(GameState)
	assert_eq(str(gift["giver"]), str(DataDB.get_party_by_id(OWN)["chief_whip_opp_id"]))
	assert_eq(str(gift["item"]["item_id"]), _item(OWN, RunPartyCards.STEP_DIRECTIVE))


func test_everyone_who_gives_a_card_is_a_real_person_with_something_to_say() -> void:
	for card: Dictionary in DataDB.party_cards + DataDB.one_use_cards:
		if card.get("party") == null:
			continue
		GameState.party_gifts.assign([str(card["card_id"])])
		var gift := RunPartyCards.next_gift(GameState)
		assert_false(DataDB.get_opponent(str(gift["giver"])).is_empty(), str(card["card_id"]))
		assert_ne(str(card.get("giver_line", "")), "", str(card["card_id"]))
		var page := PartyGiftView.config(gift)
		assert_eq(str(page["title"]), str(DataDB.get_opponent(str(gift["giver"]))["name"]))
		for part: Control in page["body"]:
			part.free()


func test_a_high_opinion_gives_the_card_once_and_a_low_one_rests_it() -> void:
	var id := _keeper(OTHER)
	_opinion(OTHER, Levers.whole("party_card_opinion_needed") - 2)
	RunPartyCards.check_opinions(GameState)
	assert_false(GameState.party_gifts.has(id), "not yet")
	_opinion(OTHER, Levers.whole("party_card_opinion_needed") + 1)
	RunPartyCards.check_opinions(GameState)
	RunPartyCards.check_opinions(GameState)
	assert_eq(GameState.party_gifts.count(id), 1)
	RunPartyCards.take_gift(GameState)
	RunPartyCards.check_opinions(GameState)
	assert_eq(GameState.owned_cards.count(id), 1)
	assert_eq(GameState.party_gifts.size(), 0, "given once")
	# Into the deck, then the party cools: the card steps out and another takes its place.
	GameState.deck[0] = id
	assert_eq(RunInventory.deck_refusal(GameState, GameState.deck), "")
	_opinion(OTHER, Levers.whole("party_card_rests_below") - 2)
	RunPartyCards.check_opinions(GameState)
	assert_false(GameState.deck.has(id))
	assert_eq(GameState.deck.size(), RunInventory.deck_size(GameState), "the deck is still whole")
	assert_true(GameState.owned_cards.has(id), "the card is kept")
	var wanted := GameState.deck.duplicate()
	wanted[0] = id
	assert_ne(GameState.set_deck(wanted), "", "a resting card cannot be chosen")
	_opinion(OTHER, Levers.whole("party_card_rests_below") + 1)
	assert_eq(GameState.set_deck(wanted), "", "and can again when the opinion is back")


func test_a_deck_holds_only_so_many_party_cards() -> void:
	var most := Levers.whole("party_card_most_in_deck")
	var wanted := GameState.deck.duplicate()
	for index: int in DataDB.party_cards.size():
		var card: Dictionary = DataDB.party_cards[index]
		_opinion(str(card["party"]), 85)
		GameState.owned_cards.append(str(card["card_id"]))
	for index: int in most:
		wanted[index] = str(DataDB.party_cards[index]["card_id"])
	assert_eq(RunPartyCards.deck_refusal(GameState, wanted), "")
	wanted[most] = str(DataDB.party_cards[most]["card_id"])
	assert_eq(RunPartyCards.deck_refusal(GameState, wanted), Text.say("party_card.too_many", {"count": most}))
	assert_eq(RunPartyCards.spare_cards(GameState, [], 99).filter(RunPartyCards.is_party_card).size(), most, "nothing fills a deck past the limit")


func test_the_counts_and_the_cards_come_back_from_a_save() -> void:
	GameState.party_votes = {OWN: 3}
	GameState.directives_met = 4
	GameState.party_cards_given.assign([_keeper(OTHER)])
	GameState.party_gifts.assign([_keeper(OTHER)])
	var save: Dictionary = str_to_var(var_to_str(GameState.to_save()))   # as SaveManager writes it
	GameState.start_new_run("PC02")
	assert_eq(RunPartyCards.votes_with(GameState, OWN), 0, "a new game starts from nothing")
	GameState.load_save(save)
	assert_eq(RunPartyCards.votes_with(GameState, OWN), 3)
	assert_eq(RunPartyCards.directives_toward_next(GameState), 4)
	assert_true(GameState.party_cards_given.has(_keeper(OTHER)) and GameState.party_gifts.has(_keeper(OTHER)))


# --- the fight --------------------------------------------------------------

## A fight holding these Cards-tab rows, played at an even multiplier with room to spare.
func _engine(hand: Array, overrides: Dictionary = {}) -> BattleEngine:
	var config := TestFixtures.battle_config(overrides)
	var cards: Dictionary = config["cards"]
	for id: String in hand:
		if not cards.has(id):
			cards[id] = DataDB.get_card(id).duplicate(true)
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	engine.state.energy = 9
	engine.state.hand.assign(hand)
	return engine


func test_cancel_stops_the_announced_move_and_only_that_one() -> void:
	var id := str(RunPartyCards.card_of("PT01", RunPartyCards.STEP_VOTES)["card_id"])
	var engine := _engine([id])
	assert_eq(str(engine.current_intent()["verb"]), "attack")
	assert_true(engine.play_card(id)["ok"])
	assert_eq(IntentRunner.describe(engine.current_intent(), Text.phrase()), Text.say("intent.cancelled"), "the screen says so at once")
	var support: int = engine.state.bar.player
	var ended := engine.end_turn()
	assert_true(bool((ended["opponent"] as Dictionary).get("cancelled", false)))
	assert_eq(engine.state.bar.player, support)
	assert_eq(str(engine.current_intent()["verb"]), "attack", "the next move stands")
	engine.end_turn()
	assert_lt(engine.state.bar.player, support)
	assert_false(engine.state.discard.has(id) or engine.state.deck.has(id), "one use")


func test_closing_the_distance_stays_within_its_limits() -> void:
	var card := RunPartyCards.card_of("PT02", RunPartyCards.STEP_VOTES)
	var least := Levers.whole("party_card_close_gap_least")
	var most := Levers.whole("party_card_close_gap_most")
	for row: Array in [[-10, least], [0, least], [2 * least + 2, least + 1], [200, most]]:
		var effect := CardResolver.resolve(card, {"player_support": 50, "opponent_support": 50 + int(row[0]), "hand": [], "cards": {}})
		assert_eq(int(effect["self_plus"]), int(row[1]), "distance %d" % row[0])


func test_a_waiting_card_stays_and_grows_until_it_is_played() -> void:
	var card := RunPartyCards.card_of("PT02", RunPartyCards.STEP_OPINION)
	var id := str(card["card_id"])
	var engine := _engine([id, "GAIN3"], {"stage": TestFixtures.stage({"turn_limit": 20}), "opponent": TestFixtures.opponent([["block", 1]])})
	var first := int(engine.preview(card)["self_plus"])
	engine.end_turn()
	assert_true(engine.state.hand.has(id), "it waits")
	assert_eq(int(engine.preview(card)["self_plus"]), first + int(card["special_value"]))
	for _i: int in 5:
		engine.end_turn()
	assert_eq(engine.state.hand.count(id), 1)
	assert_eq(int(engine.preview(card)["self_plus"]), first + Levers.whole("party_card_waiting_most"))
	engine.state.energy = 9
	assert_true(engine.play_card(id)["ok"])
	engine.state.hand.append(id)
	assert_eq(int(engine.preview(card)["self_plus"]), first, "played, it starts again")


func test_once_a_turn_and_the_whole_meter() -> void:
	var card := RunPartyCards.card_of("PT03", RunPartyCards.STEP_OPINION)
	var id := str(card["card_id"])
	var clean := str(RunPartyCards.card_of("PT01", RunPartyCards.STEP_OPINION)["card_id"])
	var engine := _engine([id, "GAIN3", "ATTACK3", "GUARD5", clean])
	assert_true(engine.play_card(id, ["GAIN3", "ATTACK3"])["ok"])
	engine.state.hand.assign([id, "GAIN3", "ATTACK3"])
	assert_eq(engine.play_block(card), BattleEngine.ONCE_A_TURN)
	assert_false(engine.play_card(id, ["GAIN3", "ATTACK3"])["ok"])
	engine.end_turn()
	engine.state.hand.assign([id, "GAIN3", "ATTACK3"])
	assert_eq(engine.play_block(card), "", "a new turn")
	engine.state.gaffe = 3
	engine.state.energy = 9
	engine.state.hand.append(clean)
	assert_eq(int(engine.preview(DataDB.get_card(clean))["gaffe"]), -3, "the face shows what it takes away")
	assert_true(engine.play_card(clean)["ok"])
	assert_eq(engine.state.gaffe, 0)


func test_the_independents_card_counts_as_the_suit_the_arena_favors_most() -> void:
	var card := RunPartyCards.card_of("PT04", RunPartyCards.STEP_OPINION)
	var engine := _engine([str(card["card_id"])])
	var stage_id := str(TestFixtures.stage()["stage_id"])
	var best := 0.0
	for suit: Dictionary in TestFixtures.affinity().values():
		best = maxf(best, float(suit.get(stage_id, 1.0)))
	assert_eq(engine.affinity_for(card), best)


func test_every_party_card_says_what_it_does() -> void:
	var engine := _engine([])
	for card: Dictionary in DataDB.cards + DataDB.party_cards + DataDB.one_use_cards:
		if card.get("party") == null:
			continue
		var face := CardView.describe_effect(engine.preview(card), card)
		assert_ne(face, "", str(card["card_id"]))
		assert_eq(face.contains(Text.say("card.special_one_use")), BattleEngine.is_one_use(card), str(card["card_id"]))
		assert_eq(face.contains(Text.say("card.special_once_a_turn")), BattleEngine.is_once_a_turn(card), str(card["card_id"]))


func test_a_pop_up_never_enlarges_the_words_printed_on_a_card() -> void:
	var face: CardView = autofree(CardView.new())
	face.show_card(RunPartyCards.card_of("PT01", RunPartyCards.STEP_VOTES))
	add_child(face)
	await wait_process_frames(2)
	var before := face.find_children("*", "Label", true, false).map(func(label: Label) -> int: return label.get_theme_font_size("font_size"))
	ComfortFit.boost(face, ComfortFit.FACTORS[0])
	assert_eq(face.find_children("*", "Label", true, false).map(func(label: Label) -> int: return label.get_theme_font_size("font_size")), before)

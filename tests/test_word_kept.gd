extends GutTest
## The Word Kept card (2026-12-24, Cameron): a kept vote promise gives one as an item, in the organization's favorite style; used in a
## debate it goes straight into the hand; played, it is gone; no deck, collection or shop ever holds one.

const BILL := "BI01"
const ORG := "BO12"

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")


func after_each() -> void:
	GameState.load_save(_saved)


func test_there_is_one_for_every_style_and_every_organization_has_a_favorite() -> void:
	var items := RunWordKept.items_by_suit()
	for suit: Dictionary in DataDB.suits:
		assert_true(items.has(str(suit["element"])), str(suit["element"]))
	for org: Dictionary in DataDB.boosters:
		assert_true(items.has(RunWordKept.favorite_suit(str(org["booster_id"]))), str(org["booster_id"]))


func test_a_kept_vote_gives_the_card_and_says_so() -> void:
	var item := str(RunWordKept.items_by_suit()[RunWordKept.favorite_suit(ORG)])
	RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner")
	assert_true(RunPromises.vote_preview(GameState, BILL, "Yes").contains(str(DataDB.get_shop_item(item)["name"])), "said before the vote")
	RunPromises.vote_cast(GameState, BILL, "Yes")
	assert_eq(RunInventory.item_count(GameState, item), 1)
	assert_true(GameState.last_promise_line.contains(str(DataDB.get_shop_item(item)["name"])))


func test_a_broken_vote_a_full_shelf_and_other_promises_give_none() -> void:
	var item := str(RunWordKept.items_by_suit()[RunWordKept.favorite_suit(ORG)])
	RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner")
	RunPromises.vote_cast(GameState, BILL, "No")
	assert_eq(RunInventory.item_count(GameState, item), 0)
	var cap := Items.stack_cap(DataDB.get_shop_item(item))
	GameState.inventory[item] = cap
	RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner")
	assert_false(RunPromises.vote_preview(GameState, BILL, "Yes").contains(str(DataDB.get_shop_item(item)["name"])), "not promised when it cannot be given")
	RunPromises.vote_cast(GameState, BILL, "Yes")
	assert_eq(RunInventory.item_count(GameState, item), cap)


func test_used_in_a_debate_it_is_in_the_hand_and_once_played_it_is_gone() -> void:
	var item := str(RunWordKept.items_by_suit().values()[0])
	var card := str(Items.split_grants(DataDB.get_shop_item(item))["stage"][0]["target"])
	GameState.inventory[item] = 1
	var config := TestFixtures.battle_config()
	config["cards"] = (config["cards"] as Dictionary).merged(BattleSetup.card_table())
	var engine := BattleEngine.new()
	assert_true(engine.setup(config))
	var hand := engine.state.hand.size()
	assert_true(bool(RunInventory.use_item_in_stage(GameState, item, engine)["ok"]))
	assert_eq(RunInventory.item_count(GameState, item), 0)
	assert_eq(engine.state.hand.size(), hand + 1)
	assert_true(engine.state.hand.has(card))
	var energy := engine.state.energy
	assert_true(bool(engine.play_card(card)["ok"]))
	assert_eq(engine.state.energy, energy, "it costs nothing")
	assert_false(engine.state.hand.has(card) or engine.state.discard.has(card) or engine.state.deck.has(card))


func test_no_deck_collection_or_shop_holds_one() -> void:
	assert_false(DataDB.one_use_cards.is_empty())
	for card: Dictionary in DataDB.one_use_cards:
		var id := str(card["card_id"])
		assert_false(GameState.owned_cards.has(id) or GameState.deck.has(id) or DataDB.cards.has(card), id)
	for tier in 4:
		for id: String in RunInventory._unowned_cards_at_tier(GameState, tier):
			assert_ne(str(DataDB.get_card(id).get("special", "")), SpecialEffects.ONE_USE)
	for item: String in RunWordKept.items_by_suit().values():
		assert_eq(str(DataDB.get_shop_item(item).get("in_marketplace", "")), "No", item)

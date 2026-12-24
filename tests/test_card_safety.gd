extends GutTest
## No card is ever lost, doubled or invented, and the same dice always give the same fight (2026-12-24).
##
## Thousands of random plays with the real cards in the real rooms: one room of every SHAPE in the workbook (rooms that share their bar,
## starts, turns, energy and opponents are the same fight with other words), each with several random decks, so every card gets dealt. The
## player here is reckless on purpose: it plays anything the rules allow, passes now and then, and throws away what a card asks for.

const DECKS_PER_ROOM := 25
const MOST_TURNS := 40   # no room runs this long; a fight still going then is stuck
const SHAPE := ["bar_model", "bar_max", "win_threshold", "turn_limit", "energy_per_turn", "hand_size", "gaffe_limit", "player_start", "opp_start",
	"energy_mode", "energy_pool", "sequence_mode", "opponent_count", "threshold_rise_max"]

var _dice := RandomNumberGenerator.new()


func before_all() -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


func after_all() -> void:
	GameState.level_runner = null
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


## One Combat room of each shape.
func _rooms() -> Array[String]:
	var seen := {}
	for stage: Dictionary in DataDB.stages:
		if str(stage.get("mode", "")) == "Combat":
			var shape := str(SHAPE.map(func(key: String) -> Variant: return stage.get(key)))
			if not seen.has(shape):
				seen[shape] = str(stage["stage_id"])
	var out: Array[String] = []
	out.assign(seen.values())
	return out


## A room's battle settings with a random deck, all of it decided by `number`.
func _config(stage_id: String, number: int) -> Dictionary:
	seed(number)
	BattleSetup.seed_people_draws(number)
	var level := BattleSetup.expand_level({"level_id": "LVSAFETY", "stage_1": stage_id})
	var stage: Dictionary = (level["stages"] as Array)[0]
	if (stage.get("opponents", []) as Array).is_empty():   # a one-on-one after a visit: the visit seats the member, so anyone will do here
		stage["opponents"] = [DataDB.opponents[number % DataDB.opponents.size()]]
	var config := BattleSetup.for_playtest_stage(stage, {}, GameState.meta)
	_dice.seed = number
	var ids: Array = DataDB.cards.map(func(card: Dictionary) -> String: return str(card["card_id"]))
	var deck: Array[String] = []
	for i in (config["deck"] as Array).size():
		deck.append(str(ids[_dice.randi_range(0, ids.size() - 1)]))
	config["deck"] = deck
	config["seed"] = number
	return config


## Every card in the fight, wherever it lies, in a fixed order.
func _all_cards(engine: BattleEngine) -> Array:
	var cards: Array = []
	cards.append_array(engine.state.deck)
	cards.append_array(engine.state.hand)
	cards.append_array(engine.state.discard)
	cards.sort()
	return cards


## Plays one reckless fight. Returns { "wrong": the first broken rule ("" when none), "log": every position, "played": card ids }.
func _fight(config: Dictionary) -> Dictionary:
	var engine := BattleEngine.new()
	if not engine.setup(config):
		return {"wrong": "it did not start: %s" % [engine.setup_problems], "log": [], "played": []}
	var owned := _all_cards(engine)
	var moves: Array = []
	var played: Array = []
	var wrong := ""
	if owned.size() != (config["deck"] as Array).size():
		wrong = "%d cards dealt from a deck of %d" % [owned.size(), (config["deck"] as Array).size()]
	for turn in MOST_TURNS:
		while wrong.is_empty() and not engine.state.is_over() and _dice.randf() > 0.12:
			var move := _random_play(engine)
			if move.is_empty():
				break
			var result := engine.play_card(move["card"], move["discards"])
			if not bool(result.get("ok", false)):
				wrong = "%s was refused: %s" % [move["card"], result.get("reason")]
			played.append(move["card"])
			wrong = wrong if not wrong.is_empty() else _broken_rule(engine, owned, "after playing %s" % move["card"])
			moves.append(_position(engine))
		if not wrong.is_empty() or engine.state.is_over():
			break
		engine.end_turn()
		wrong = _broken_rule(engine, owned, "after turn %d" % (turn + 1))
		moves.append(_position(engine))
	if wrong.is_empty() and not engine.state.is_over():
		wrong = "still going after %d turns" % MOST_TURNS
	return {"wrong": wrong, "log": moves, "played": played}


## Any card the hand can pay for, with what it asks to be thrown away. {} when there is none.
func _random_play(engine: BattleEngine) -> Dictionary:
	var open: Array[int] = []
	for i in engine.state.hand.size():
		var card := DataDB.get_card(engine.state.hand[i])
		if engine.card_cost(card) <= engine.state.energy and engine.play_block(card).is_empty():
			open.append(i)
	if open.is_empty():
		return {}
	var at := open[_dice.randi_range(0, open.size() - 1)]
	var card_id := engine.state.hand[at]
	var others: Array = engine.state.hand.duplicate()
	others.remove_at(at)
	return {"card": card_id, "discards": others.slice(0, engine.discard_required(DataDB.get_card(card_id)))}


func _broken_rule(engine: BattleEngine, owned: Array, moment: String) -> String:
	var state := engine.state
	if _all_cards(engine) != owned:
		return "the cards changed %s: %d now, %d at the start" % [moment, _all_cards(engine).size(), owned.size()]
	if state.energy < 0:
		return "energy fell below zero %s" % moment
	if state.block < 0 or state.block > state.guard_cap or state.opponent_block < 0:
		return "guard went out of bounds %s" % moment
	if state.gaffe >= state.gaffe_limit and state.outcome != "loss":
		return "the gaffe meter is full and the fight is not lost %s" % moment
	if state.bar.model == BarModel.Model.SHARED_POOL and not state.bar.totals_balance():
		return "the room's people do not add up %s" % moment
	return ""


## Everything that would show two fights drifting apart.
func _position(engine: BattleEngine) -> Array:
	var state := engine.state
	return [state.deck.duplicate(), state.hand.duplicate(), state.discard.duplicate(), state.turn, state.energy, state.block, state.gaffe,
		state.player_score(), state.outcome]


func test_no_card_is_ever_lost_or_doubled() -> void:
	var played := {}
	var plays := 0
	var rooms := _rooms()
	for r in rooms.size():
		for d in DECKS_PER_ROOM:
			var number := 1000 * r + d
			var fight := _fight(_config(rooms[r], number))
			assert_eq(str(fight["wrong"]), "", "%s, fight %d" % [rooms[r], number])
			plays += (fight["played"] as Array).size()
			for card_id: String in fight["played"]:
				played[card_id] = true
	gut.p("%d plays in %d rooms" % [plays, rooms.size()])
	var never: Array = DataDB.cards.map(func(card: Dictionary) -> String: return str(card["card_id"])).filter(
		func(id: String) -> bool: return not played.has(id))
	assert_eq(never, [], "every card was tried")


func test_the_same_dice_give_the_same_fight() -> void:
	var rooms := _rooms()
	for r in rooms.size():
		var first := _fight(_config(rooms[r], 5000 + r))
		var second := _fight(_config(rooms[r], 5000 + r))
		assert_gt((first["log"] as Array).size(), 0)
		assert_true(first["log"] == second["log"], "%s plays the same twice" % rooms[r])

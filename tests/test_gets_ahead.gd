extends GutTest
## Cards that get ahead of the opponent (Cameron, 2026-12-31): a bonus when the move the opponent has announced is an attack, or a gain. The
## same key with `attack_` in front puts the bonus on the Opponent number.

const EFFECT := {"self_plus": 2, "opp_minus": 3, "guard": 0, "draw": 0, "gaffe": 0, "flags": {}}


func test_the_bonus_is_paid_only_for_the_announced_move() -> void:
	for wanted: String in ["attack", "gain"]:
		for said: String in ["attack", "gain", "block", "none"]:
			var paid := 4 if wanted == said else 0
			var gain := SpecialEffects.apply("bonus_if_opponent_will_" + wanted, 4, EFFECT, {"opponent_will": said})
			assert_eq([gain["self_plus"], gain["opp_minus"]], [2 + paid, 3], "%s, opponent will %s" % [wanted, said])
			var hit := SpecialEffects.apply("attack_bonus_if_opponent_will_" + wanted, 4, EFFECT, {"opponent_will": said})
			assert_eq([hit["self_plus"], hit["opp_minus"]], [2, 3 + paid], "%s on the attack, opponent will %s" % [wanted, said])


func test_a_clean_record_can_make_the_attack_stronger() -> void:
	assert_eq(SpecialEffects.apply("attack_bonus_if_self_gaffe_0", 4, EFFECT, {"self_gaffe": 0})["opp_minus"], 7)
	assert_eq(SpecialEffects.apply("attack_bonus_if_self_gaffe_0", 4, EFFECT, {"self_gaffe": 1})["opp_minus"], 3)


## Every card in the game that gets ahead of a move: the card shows the bonus while that move is announced, and playing it does the same.
func test_the_card_shows_what_it_will_do_against_the_announced_move() -> void:
	var seen := 0
	for card: Dictionary in DataDB.cards:
		var key := str(card.get("special"))
		if not key.contains("_if_opponent_will_"):
			continue
		seen += 1
		var number := "opp_minus" if key.begins_with(SpecialEffects.ATTACK_PREFIX) else "self_plus"
		var values := {}
		for verb: String in ["attack", "gain", "block"]:
			var engine := _engine(verb, str(card["card_id"]))
			assert_eq(str(engine.current_intent()["verb"]), verb)
			var shown := engine.preview(card)
			values[verb] = int(shown[number])
			var played := engine.play_card(str(card["card_id"]), [])
			assert_true(played["ok"], str(played))
			assert_eq(int(played["effect"][number]), values[verb], "%s: what it did is what it showed" % card["card_id"])
		var wanted := key.get_slice("_if_opponent_will_", 1)
		assert_eq(int(values[wanted]) - int(values["block"]), int(card["special_value"]), "%s against %s" % [card["card_id"], wanted])
	assert_gt(seen, 0, "some card gets ahead of a move")


func _engine(verb: String, card_id: String) -> BattleEngine:
	var stage := DataDB.get_stage("ST02").duplicate(true)
	var rival: Dictionary = DataDB.get_opponents_for_stage("ST02")[0].duplicate(true)
	rival["intent_pattern"] = [[verb, 3, 3]]
	stage["opponents"] = [rival]
	var config := BattleSetup.for_playtest_stage(stage)
	config["seed"] = 7
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	engine.state.hand.assign([card_id])
	engine.state.energy = 9
	return engine


func test_an_attack_that_cannot_land_says_it_does_nothing() -> void:
	# In a press conference nobody's support can be taken, so a card that only attacks does nothing there, its bonus and its pierce included.
	var config := BattleSetup.for_playtest_stage(DataDB.get_stage("ST04").duplicate(true))
	config["seed"] = 7
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	for key: String in ["attack_bonus_if_self_gaffe_0", "pierce_guard"]:
		var card := TestFixtures.card({"card_id": "HIT", "self_plus": 0, "opp_minus": 6, "special": key, "special_value": 3})
		assert_true(bool(engine.preview(card)["does_nothing"]), key)

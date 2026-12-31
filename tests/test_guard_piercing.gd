extends GutTest
## Every card in the game that says "Ignores N of the opponent's Guard" does so (Cameron asked for proof, 2026-12-31). Each is played by the
## real rules against each amount of Guard an opponent can hold, beside the same card without the effect.


func _engine(card: Dictionary, guard: int) -> BattleEngine:
	var stage := DataDB.get_stage("ST02").duplicate(true)
	stage["opponents"] = [DataDB.get_opponents_for_stage("ST02")[0]]
	var config := BattleSetup.for_playtest_stage(stage)
	config["seed"] = 7
	var cards: Dictionary = (config["cards"] as Dictionary).duplicate()
	cards[str(card["card_id"])] = card
	config["cards"] = cards
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	# Room for the whole attack to land, a hand to discard from, and energy to spare.
	engine.state.bar.opponent = 60
	engine.state.bar.undecided = engine.state.bar.maximum - engine.state.bar.player - 60
	engine.state.energy = 9
	engine.state.opponent_block = guard
	engine.state.hand.assign([str(card["card_id"]), "C02", "C05", "C14"])
	return engine


func _play(card: Dictionary, guard: int) -> Dictionary:
	var engine := _engine(card, guard)
	var discards: Array = ["C02", "C05", "C14"].slice(0, engine.discard_required(card))
	var result := engine.play_card(str(card["card_id"]), discards)
	assert_true(result.get("ok", false), str(result))
	return {"applied": result["applied"], "effect": result["effect"], "left": engine.state.opponent_block}


func test_every_piercing_card_gets_past_guard_by_the_number_it_prints() -> void:
	var seen := 0
	for card: Dictionary in DataDB.cards:
		if str(card.get("special")) != "pierce_guard":
			continue
		seen += 1
		var pierce := int(card["special_value"])
		assert_string_contains(str(card["effect_text"]), Text.say("card.special_pierce", {"count": pierce}))
		var plain := card.duplicate(true)
		plain["special"] = null
		plain["special_value"] = null
		for guard: int in [0, 1, 3, 5]:
			var with := _play(card, guard)
			var without := _play(plain, guard)
			var ignored := mini(pierce, guard)
			var where := "%s %s, Guard %d" % [card["card_id"], card["name_en"], guard]
			assert_eq(int(with["applied"]["guard_pierced"]), ignored, where)
			assert_eq(int(with["applied"]["guard_stopped"]), mini(guard - ignored, int(with["effect"]["opp_minus"])), where + ": what is left of the Guard stops its share")
			var attack := int(with["effect"]["opp_minus"])
			assert_eq(int(with["applied"]["opponent_lost"]), maxi(attack - (guard - ignored), 0), where + ": it lands as if that Guard were not there")
			assert_eq(int(without["applied"]["opponent_lost"]), maxi(attack - guard, 0), where + ": the same card without the effect")
	assert_gt(seen, 0, "some card pierces Guard")


func test_the_player_is_told_what_was_ignored_and_what_was_stopped() -> void:
	var card := DataDB.get_card("C16")
	var stage := DataDB.get_stage("ST02")
	var engine := _engine(card, 5)
	var told := BattleNarration.player_move(engine.play_card("C16"), stage, engine.state, "Ito")
	assert_string_contains(told, "3")
	for key: String in ["narration.guard_pierced", "narration.guard_stopped"]:
		var amount := int(card["special_value"]) if key.ends_with("pierced") else 5 - int(card["special_value"])
		assert_string_contains(told.to_lower(), Text.say(key, {"who": Text.say("narration.their_named", {"name": "Ito"}), "count": amount}).to_lower())

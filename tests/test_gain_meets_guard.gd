extends GutTest
## A gain that turns to the opponent's own people meets their guard first (2027-01-02, Cameron's report: cards that do not pierce went
## past a guard). The undecided come across past it. The same holds for the opponent's gain and the player's guard.


func _bar(mine: int, theirs: int) -> BarModel:
	# The roller always answers 0: every person of the opponent's costs one point.
	return BarModel.create(BarModel.Model.SHARED_POOL, 100, 78, mine, theirs, func() -> int: return 0)


func _engine(mine: int, theirs: int, guard: int, card: Dictionary) -> BattleEngine:
	var stage := DataDB.get_stage("ST02").duplicate(true)
	stage["opponents"] = [DataDB.get_opponents_for_stage("ST02")[0]]
	var config := BattleSetup.for_playtest_stage(stage)
	config["seed"] = 7
	var cards: Dictionary = (config["cards"] as Dictionary).duplicate()
	cards[str(card["card_id"])] = card
	config["cards"] = cards
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	engine.state.bar.player = mine
	engine.state.bar.opponent = theirs
	engine.state.bar.undecided = engine.state.bar.maximum - mine - theirs
	engine.state.bar.threshold = engine.state.bar.maximum
	engine.state.energy = 9
	engine.state.opponent_block = guard
	engine.state.hand.assign([str(card["card_id"])])
	return engine


## A card with these numbers and no condition.
func _card(gain: int, against: int, pierce: int = 0) -> Dictionary:
	var card := DataDB.get_card("C02").duplicate(true)
	for field: String in ["guard", "gaffe", "draw", "discard_to_play", "discard_for_draw", "special", "special_value"]:
		card[field] = null
	card["self_plus"] = gain
	card["opp_minus"] = against
	if pierce > 0:
		card["special"] = "pierce_guard"
		card["special_value"] = pierce
	return card


func test_guard_stands_between_a_gain_and_the_opponents_people() -> void:
	var bar := _bar(60, 40)
	assert_eq(bar.player_gains(8, 3), 5, "three points meet the guard")
	assert_eq(int(bar.last_gain["guard_stopped"]), 3)
	assert_eq(int(bar.last_gain["from_other_side"]), 5)
	assert_eq(int(bar.last_gain["wasted"]), 0, "stopped by guard is not wasted")
	assert_true(bar.totals_balance())


func test_guard_does_not_protect_the_undecided() -> void:
	var bar := _bar(40, 40)
	assert_eq(bar.player_gains(8, 5), 8)
	assert_eq(int(bar.last_gain["guard_stopped"]), 0, "the guard was never reached")
	assert_eq(bar.undecided, 12)


func test_a_gain_that_crosses_over_meets_guard_only_with_what_is_left() -> void:
	var bar := _bar(58, 40)   # two undecided
	assert_eq(bar.player_gains(8, 4), 4, "two undecided, four stopped, two taken")
	assert_eq(bar.last_gain, {"from_undecided": 2, "from_other_side": 2, "wasted": 0, "guard_stopped": 4})


func test_a_gain_smaller_than_the_guard_takes_nobody() -> void:
	var bar := _bar(60, 40)
	assert_eq(bar.player_gains(3, 5), 0)
	assert_eq(int(bar.last_gain["guard_stopped"]), 3, "and only what it stopped is spent")


func test_guard_means_nothing_when_the_opponent_has_nobody_left() -> void:
	var bar := _bar(100, 0)
	bar.player_gains(4, 5)
	assert_eq(int(bar.last_gain["guard_stopped"]), 0)


func test_a_played_gain_spends_the_guard_it_met() -> void:
	var card := _card(20, 0)
	var engine := _engine(50, 50, 3, card)
	var result := engine.play_card(str(card["card_id"]))
	assert_true(result.get("ok", false), str(result))
	assert_eq(int(result["applied"]["guard_stopped"]), 3)
	assert_eq(engine.state.opponent_block, 0, "spent")


func test_guard_is_not_spent_twice_by_a_card_that_gains_and_attacks() -> void:
	var card := _card(20, 4)
	var engine := _engine(50, 50, 5, card)
	var result := engine.play_card(str(card["card_id"]))
	assert_eq(int(result["applied"]["guard_stopped"]), 5, "the gain met all of it")
	assert_eq(int(result["applied"]["opponent_lost"]), int(result["effect"]["opp_minus"]), "so the attack landed whole")


func test_a_piercing_card_gets_its_gain_past_guard_too() -> void:
	var card := _card(20, 4, 3)
	var engine := _engine(50, 50, 3, card)
	var result := engine.play_card(str(card["card_id"]))
	assert_eq(int(result["applied"]["guard_pierced"]), 3)
	assert_eq(int(result["applied"]["guard_stopped"]), 0)
	assert_eq(engine.state.opponent_block, 3, "ignored, not spent")


func test_the_player_is_told_and_the_shortfall_does_not_count_it_again() -> void:
	var stage := DataDB.get_stage("ST02")
	var result := {"effect": {"self_plus": 8},
		"applied": {"gained": 5, "guard_stopped": 3, "gain_split": {"from_undecided": 0, "from_other_side": 5, "wasted": 0, "guard_stopped": 3}}}
	var engine := _engine(50, 50, 0, _card(1, 0))
	var said := BattleNarration.player_move(result, stage, engine.state, "Ito")
	assert_string_contains(said, Text.say("narration.guard_stopped", {"who": Text.say("narration.their_named", {"name": "Ito"}), "count": 3}))
	assert_false(said.contains(Text.say("narration.short", {"count": 3})), said)


func test_a_gain_stopped_by_guard_shows_the_gaining_face() -> void:
	var gain := {"gained": 0, "guard_stopped": 3, "gain_split": {"guard_stopped": 3}}
	assert_eq(PlayerPortraitPresenter.faces_for_card(gain), [PlayerPortraitPresenter.GAINING])
	var attack := {"gained": 0, "guard_stopped": 3, "gain_split": {"guard_stopped": 0}}
	assert_eq(PlayerPortraitPresenter.faces_for_card(attack), [PlayerPortraitPresenter.ATTACKING])


func test_the_opponents_gain_meets_the_players_guard() -> void:
	var bar := _bar(60, 38)   # two undecided
	assert_eq(bar.opponent_gains(8, 4), 4, "two undecided, four stopped, two taken")
	assert_eq(bar.last_gain, {"from_undecided": 2, "from_other_side": 2, "wasted": 0, "guard_stopped": 4})
	assert_true(bar.totals_balance())


func test_the_opponents_gain_spends_the_players_guard_and_no_more_than_it_met() -> void:
	var engine := _engine(50, 50, 0, _card(1, 0))
	engine.state.bar.player += engine.state.bar.undecided   # nobody is undecided
	engine.state.bar.undecided = 0
	engine.state.block = 5
	var move := engine._resolve_intent({"verb": "gain", "value": 3})
	assert_eq([int(move["gained"]), int(move["absorbed"]), engine.state.block], [0, 3, 2])
	move = engine._resolve_intent({"verb": "gain", "value": 6})
	assert_eq([int(move["gained"]), int(move["absorbed"]), engine.state.block], [4, 2, 0])


func test_undecided_people_cost_the_player_no_guard() -> void:
	var engine := _engine(40, 40, 0, _card(1, 0))
	engine.state.block = 5
	var move := engine._resolve_intent({"verb": "gain", "value": 6})
	assert_eq([int(move["gained"]), int(move["absorbed"]), engine.state.block], [6, 0, 5])


func test_a_bar_without_people_spends_no_guard_on_a_gain() -> void:
	var engine := _engine(40, 40, 0, _card(1, 0))
	engine.state.bar = BarModel.create(BarModel.Model.SINGLE, 100, 60, 40, 0)
	engine.state.block = 5
	var move := engine._resolve_intent({"verb": "gain", "value": 6})
	assert_eq([int(move["gained"]), int(move["absorbed"]), engine.state.block], [0, 0, 5])


func test_the_player_is_told_what_their_guard_kept() -> void:
	var stage := DataDB.get_stage("ST02")
	var state := _engine(50, 50, 0, _card(1, 0)).state
	var kept := Text.say("narration.absorbed", {"count": 3})
	var all_of_it := {"verb": "gain", "gained": 0, "absorbed": 3, "gain_split": {"from_undecided": 0, "from_other_side": 0}}
	var said := BattleNarration.opponent_move(all_of_it, stage, state, "Ito")
	assert_string_contains(said, kept)
	assert_string_contains(said, Text.say("narration.nothing_through"))
	assert_eq(PlayerPortraitPresenter.face_for_opponent_move(all_of_it), PlayerPortraitPresenter.GUARDING)
	var some := {"verb": "gain", "gained": 2, "absorbed": 3, "gain_split": {"from_undecided": 0, "from_other_side": 2}}
	said = BattleNarration.opponent_move(some, stage, state, "Ito")
	assert_string_contains(said, kept)
	assert_false(said.contains(Text.say("narration.nothing_through")), said)

extends GutTest
## Cool Off (Cameron, 2026-12-27): a turn with at least one card played, and none that adds a gaffe, lowers the gaffe meter when it ends.

const CLEAN := {"card_id": "CLEAN", "self_plus": 1, "cost": 0}
const DIRTY := {"card_id": "DIRTY", "self_plus": 1, "gaffe": 1, "cost": 0}
const SORRY := {"card_id": "SORRY", "self_plus": 1, "gaffe": -1, "cost": 0}

var _was := 0


func before_each() -> void:
	_was = Levers.whole("cool_off_per_clean_turn")
	Levers.balance["cool_off_per_clean_turn"] = 1


func after_each() -> void:
	Levers.balance["cool_off_per_clean_turn"] = _was


## A long, roomy fight holding the three cards, with three gaffes on the meter.
func _engine() -> BattleEngine:
	var stage := DataDB.get_stage("ST02").duplicate(true)
	stage["opponents"] = [DataDB.get_opponents_for_stage("ST02")[0]]
	stage["turn_limit"] = 20
	var config := BattleSetup.for_playtest_stage(stage)
	config["seed"] = 7
	var cards: Dictionary = (config["cards"] as Dictionary).duplicate()
	for row: Dictionary in [CLEAN, DIRTY, SORRY]:
		cards[row["card_id"]] = TestFixtures.card(row)
	config["cards"] = cards
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	engine.state.gaffe_limit = 9
	engine.state.gaffe = 3
	engine.state.hand.assign(["CLEAN", "DIRTY", "SORRY"])
	return engine


func test_a_clean_turn_lowers_the_meter_and_says_so() -> void:
	var engine := _engine()
	assert_eq(engine.cool_off_due(), 0, "nothing played yet")
	assert_true(engine.play_card("CLEAN")["ok"])
	assert_eq(engine.cool_off_due(), 1, "the screen can say it before the turn ends")
	assert_eq(int(engine.end_turn()["cooled_off"]), 1)
	assert_eq(engine.state.gaffe, 2)
	assert_eq(engine.cool_off_due(), 0, "the new turn starts from nothing played")


func test_passing_does_not_cool() -> void:
	var engine := _engine()
	assert_eq(int(engine.end_turn()["cooled_off"]), 0)
	assert_eq(engine.state.gaffe, 3)


func test_one_gaffe_card_spoils_the_turn_whatever_else_is_played() -> void:
	var engine := _engine()
	engine.play_card("DIRTY")
	engine.play_card("SORRY")
	engine.play_card("CLEAN")
	assert_eq(int(engine.end_turn()["cooled_off"]), 0)
	assert_eq(engine.state.gaffe, 3, "one added, one taken back, none cooled")


func test_the_turn_after_a_gaffe_can_be_clean() -> void:
	var engine := _engine()
	engine.play_card("DIRTY")
	engine.end_turn()
	engine.state.hand.assign(["CLEAN"])
	engine.play_card("CLEAN")
	assert_eq(int(engine.end_turn()["cooled_off"]), 1)
	assert_eq(engine.state.gaffe, 3)


func test_it_never_goes_below_zero_and_zero_turns_it_off() -> void:
	var engine := _engine()
	engine.state.gaffe = 0
	engine.play_card("CLEAN")
	assert_eq(int(engine.end_turn()["cooled_off"]), 0)
	assert_eq(engine.state.gaffe, 0)
	Levers.balance["cool_off_per_clean_turn"] = 0
	engine = _engine()
	engine.play_card("CLEAN")
	assert_eq(int(engine.end_turn()["cooled_off"]), 0)
	assert_eq(engine.state.gaffe, 3)


func test_a_card_only_carries_an_audience_when_it_reads_it() -> void:
	# The idle labels were removed on 2026-12-27: a card that names an audience must have an effect that uses it.
	for card: Dictionary in DataDB.cards:
		if card.get("target_segment_id") != null:
			assert_string_contains(str(card.get("special")), "target_segment", "%s names an audience it never reads" % card["card_id"])

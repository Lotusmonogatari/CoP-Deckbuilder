extends GutTest
## 2026-12-20, Cameron: a Middle answer is no longer always a zero. Each suit has a
## kin suit (Suits tab, Kin Suit column); when the kin suit is Strong on the
## question a Middle answer in this suit mildly pleases the organizations that
## asked, and when the kin suit is Weak it mildly annoys them. The two amounts are
## the Standing Rules rows per_mild_please and per_mild_displease.

const CFG := {
	"per_please": 5, "per_displease": 3, "per_opposed": 3, "question_swing_cap": 10,
	"per_mild_please": 2, "per_mild_displease": 1, "instant_win_penalty": 2, "start": 30,
}


## A room that asks one question graded the way the test says, for BO08.
func _engine(grades: Dictionary) -> BattleEngine:
	var config := TestFixtures.battle_config({"stage": TestFixtures.stage({
		"stage_id": "PT_KIN", "draw_mode": "none", "opening_hand": 6,
		"bar_max": 100, "win_threshold": 90, "player_start": 45, "opp_start": 45,
		"gaffe_limit": 4, "questions_per_turn": 2,
		"questions": [{"id": "Q1", "text": "1", "grades": grades, "pleases_boosters": ["BO08"]}]}),
		"opponent": TestFixtures.opponent([["block", 1]])})
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "setup failed")
	return engine


func _card(suit: String) -> Dictionary:
	return TestFixtures.card({"card_id": "K1", "suit": suit, "cost": 0})


func _grades(_unused: String, kin: String, mine: String = "M") -> Dictionary:
	# Earnest answers, Data Driven is its kin; the other four suits are Middle.
	var out := {}
	for suit: String in Levers.suit_names:
		out[suit] = "M"
	out["Earnest"] = mine
	out["Data Driven"] = kin
	return out


func test_every_suit_has_a_kin_that_names_it_back() -> void:
	assert_eq(Levers.kin_of.size(), Levers.suit_names.size(), "every suit has a kin")
	for suit: String in Levers.suit_names:
		var kin := str(Levers.kin_of[suit])
		assert_ne(kin, suit)
		assert_eq(str(Levers.kin_of.get(kin, "")), suit, "%s is kin of %s both ways" % [suit, kin])


func test_a_middle_answer_beside_a_strong_kin_is_a_mild_please() -> void:
	var engine := _engine(_grades("Earnest", "S"))
	var kin := str(Levers.kin_of["Earnest"])
	assert_eq(kin, "Data Driven", "the test grades Earnest's kin")
	assert_eq(engine.kin_effect(_card("Earnest"), engine.active_question()), "mild_pleased")
	engine._answer_question(_card("Earnest"))
	var row: Dictionary = engine.booster_tally()["BO08"]
	assert_eq(int(row.get("mild_pleased", 0)), 1)
	assert_eq(int(row.get("pleased", 0)), 0, "it is not a full please")
	assert_eq(engine.pleased_boosters().size(), 0, "no full-please icon is shown")


func test_a_middle_answer_beside_a_weak_kin_is_a_mild_annoy() -> void:
	var engine := _engine(_grades("Earnest", "W"))
	engine._answer_question(_card("Earnest"))
	assert_eq(int(engine.booster_tally()["BO08"].get("mild_displeased", 0)), 1)
	assert_eq(engine.displeased_boosters().size(), 0)


func test_a_middle_answer_beside_a_middle_kin_still_does_nothing() -> void:
	var engine := _engine(_grades("Earnest", "M"))
	assert_eq(engine.kin_effect(_card("Earnest"), engine.active_question()), "")
	engine._answer_question(_card("Earnest"))
	assert_true(engine.booster_tally().is_empty())


func test_strong_and_weak_answers_are_unchanged_by_the_kin_rule() -> void:
	var strong := _engine(_grades("Earnest", "W", "S"))
	assert_eq(strong.kin_effect(_card("Earnest"), strong.active_question()), "", "only Middle answers look at kin")
	strong._answer_question(_card("Earnest"))
	assert_eq(int(strong.booster_tally()["BO08"]["pleased"]), 1)
	assert_false(strong.booster_tally()["BO08"].has("mild_displeased"))


func test_the_preview_names_the_mild_effect_without_changing_the_tally() -> void:
	var engine := _engine(_grades("Earnest", "S"))
	var effect := engine.answer_effect(_card("Earnest"))
	assert_eq(effect["mild_pleased"], ["BO08"])
	assert_true(engine.booster_tally().is_empty(), "asking changes nothing")


func test_mild_answers_count_for_less_than_full_ones() -> void:
	assert_eq(BoosterStanding.net_for({"mild_pleased": 1}, 30, CFG), 2)
	assert_eq(BoosterStanding.net_for({"mild_displeased": 1}, 30, CFG), -1)
	assert_eq(BoosterStanding.net_for({"pleased": 1, "mild_pleased": 1}, 30, CFG), 7)
	assert_eq(BoosterStanding.net_for({"mild_pleased": 20}, 30, CFG), 10, "still capped")


func test_the_far_side_of_a_bill_stance_takes_mild_pleases_down_too() -> void:
	var tally := {"BO08": {"pleased": 4, "mild_pleased": 4, "displeased": 0, "opposed": 0}}
	var out := BillStance.adjust_tally(tally, ["BO08"], 50)
	assert_eq(int(out["BO08"]["pleased"]), 2)
	assert_eq(int(out["BO08"]["mild_pleased"]), 2)

extends GutTest
## BattleEngine's side of items (design/proposals/inventory.md): the five
## stage effects applied at setup (an item used in the Office for "the next
## stage") and mid-stage (use_item()), and the per-turn cap on using one.


func _engine(bonuses: Dictionary = {}) -> BattleEngine:
	var stage := DataDB.get_stage("ST02").duplicate(true)
	stage["opponents"] = [DataDB.get_opponents_for_stage("ST02")[0]]
	var config := BattleSetup.for_playtest_stage(stage)
	config["item_bonuses"] = bonuses
	config["seed"] = 7
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	return engine


# ---------------------------------------------------------------------------
# At setup — used in the Office, landing on the next stage
# ---------------------------------------------------------------------------

func test_energy_at_setup_raises_every_turns_allowance() -> void:
	var plain := _engine()
	var boosted := _engine({"ENERGY": 1})
	assert_eq(boosted.state.energy_per_turn, plain.state.energy_per_turn + 1)
	assert_eq(boosted.state.energy, plain.state.energy + 1, "the first turn too")


func test_guard_at_setup_starts_banked_and_capped() -> void:
	assert_eq(_engine({"GUARD": 2}).state.block, 2)
	var capped := _engine({"GUARD": 99})
	assert_eq(capped.state.block, capped.state.guard_cap)


func test_draw_at_setup_raises_the_hand() -> void:
	var plain := _engine()
	var boosted := _engine({"DRAW": 1})
	assert_eq(boosted.state.hand_size, plain.state.hand_size + 1)
	assert_eq(boosted.state.hand.size(), plain.state.hand.size() + 1)


func test_turns_at_setup_extend_the_clock_and_its_caption() -> void:
	var plain := _engine()
	var boosted := _engine({"TURNS": 2})
	assert_eq(boosted.turn_limit(), plain.turn_limit() + 2)
	assert_string_contains(boosted.turn_caption(), str(plain.turn_limit() + 2))


func test_gaffe_cap_at_setup_raises_the_limit() -> void:
	assert_eq(_engine({"GAFFE_CAP": 1}).state.gaffe_limit, _engine().state.gaffe_limit + 1)


# ---------------------------------------------------------------------------
# Mid-stage — use_item()
# ---------------------------------------------------------------------------

func test_using_energy_mid_stage_tops_up_now_and_every_turn_after() -> void:
	var engine := _engine()
	var before := engine.state.energy
	var per_turn := engine.state.energy_per_turn
	assert_true(engine.use_item("SH04", [{"token": "ENERGY", "amount": 1}], 1)["ok"])
	assert_eq(engine.state.energy, before + 1)
	assert_eq(engine.state.energy_per_turn, per_turn + 1)


func test_using_draw_mid_stage_deals_the_card_now() -> void:
	var engine := _engine()
	var held := engine.state.hand.size()
	engine.use_item("SH06", [{"token": "DRAW", "amount": 1}], 1)
	assert_eq(engine.state.hand.size(), held + 1)


func test_using_guard_turns_and_gaffe_cap_mid_stage() -> void:
	var engine := _engine()
	var limit := engine.turn_limit()
	var gaffe_limit := engine.state.gaffe_limit
	engine.use_item("SHX", [
		{"token": "GUARD", "amount": 1},
		{"token": "TURNS", "amount": 1},
		{"token": "GAFFE_CAP", "amount": 1},
	], 1)
	assert_eq(engine.state.block, 1)
	assert_eq(engine.turn_limit(), limit + 1)
	assert_eq(engine.state.gaffe_limit, gaffe_limit + 1)


func test_an_item_is_used_at_most_its_per_turn_cap() -> void:
	var engine := _engine()
	var effect := [{"token": "GUARD", "amount": 1}]
	assert_true(engine.use_item("SH08", effect, 1)["ok"])
	var second := engine.use_item("SH08", effect, 1)
	assert_false(second["ok"])
	assert_eq(second["reason"], Text.say("item.refused.turn_limit"))


func test_a_raised_per_turn_cap_allows_more_uses() -> void:
	var engine := _engine()
	var effect := [{"token": "GUARD", "amount": 1}]
	assert_true(engine.use_item("SH08", effect, 2)["ok"])
	assert_true(engine.use_item("SH08", effect, 2)["ok"])
	assert_false(engine.use_item("SH08", effect, 2)["ok"])


func test_the_per_turn_cap_resets_when_the_turn_ends() -> void:
	var engine := _engine()
	var effect := [{"token": "GUARD", "amount": 1}]
	engine.use_item("SH08", effect, 1)
	engine.end_turn()
	if engine.state.is_over():
		return   # the opponent's reply ended it; nothing left to check
	assert_true(engine.use_item("SH08", effect, 1)["ok"], "a new turn, a new use")


func test_using_an_item_is_not_a_card_play() -> void:
	# Free, and not a play — so it neither costs energy nor saves the
	# player from the pass penalty (Cameron, 2026-09-25).
	var engine := _engine()
	var energy := engine.state.energy
	engine.use_item("SH08", [{"token": "GUARD", "amount": 1}], 1)
	assert_eq(engine.state.cards_played_this_turn, 0)
	assert_eq(engine.state.energy, energy)


func test_an_item_cannot_be_used_once_the_stage_is_over() -> void:
	var engine := _engine()
	engine.state.outcome = "win"
	var result := engine.use_item("SH08", [{"token": "GUARD", "amount": 1}], 1)
	assert_false(result["ok"])
	assert_eq(result["reason"], Text.say("item.refused.battle_over"))


# ---------------------------------------------------------------------------
# A turn an item adds is a turn with a question (a tester's report, 2026-11-29; Cameron, 2026-11-30: the pool reuses questions)
# ---------------------------------------------------------------------------

func _press_with(turn_limit: int, bonuses: Dictionary = {}, question_count: int = 3) -> BattleEngine:
	var questions: Array = []
	for index in question_count:
		questions.append({"id": "Q%d" % (index + 1), "text": "Question %d." % (index + 1), "prefers_suit": "Earnest"})
	var stage := TestFixtures.stage({"stage_id": "PT_S2", "draw_mode": "none", "opening_hand": 6, "bar_max": 100, "win_threshold": 55,
		"player_start": 45, "opp_start": 45, "gaffe_limit": 4, "turn_limit": turn_limit, "questions": questions})
	var config := TestFixtures.battle_config({"stage": stage, "opponent": TestFixtures.opponent([["block", 1]]),
		"deck": ["GAIN3", "GAIN3", "GAIN3", "GAIN3", "GAIN3", "GAIN3", "GAIN3", "GAIN3"]})
	config["item_bonuses"] = bonuses
	config["seed"] = 11
	var engine := BattleEngine.new()
	assert_true(engine.setup(config), "%s" % [engine.setup_problems])
	return engine


func test_a_turns_item_used_mid_stage_deals_the_extra_turn_its_question() -> void:
	var engine := _press_with(3)
	assert_eq(engine.questions_remaining(), 3)
	assert_true(bool(engine.use_item("SH07", [{"token": "TURNS", "amount": 1}], 1)["ok"]))
	assert_eq(engine.turn_limit(), 4)
	assert_eq(engine.questions_remaining(), 4, "one more turn, one more question")
	assert_eq(engine._questions.size(), 4, "the header's total counts it")


func test_the_conference_goes_on_to_the_extra_turn_instead_of_closing_on_the_old_last_one() -> void:
	var engine := _press_with(3)
	for turn in 2:
		engine.state.hand.assign(["GAIN3", "GAIN3", "GAIN3"])
		engine.play_card("GAIN3")
		engine.end_turn()
	assert_eq(engine.state.turn, 3)
	assert_true(bool(engine.use_item("SH07", [{"token": "TURNS", "amount": 1}], 1)["ok"]))
	engine.state.hand.assign(["GAIN3", "GAIN3", "GAIN3"])
	engine.play_card("GAIN3")
	engine.end_turn()
	assert_false(engine.state.is_over(), "the old last turn did not close the room")
	assert_eq(engine.state.turn, 4)
	assert_false(engine.turn_question().is_empty(), "the extra turn has a question")


func test_a_turns_item_at_setup_deals_the_questions_too() -> void:
	var plain := _press_with(3)
	var boosted := _press_with(3, {"TURNS": 2})
	assert_eq(boosted.questions_remaining(), plain.questions_remaining() + 2)


func test_a_small_pool_reuses_its_questions_and_not_the_same_one_twice_running() -> void:
	var engine := _press_with(3, {"TURNS": 4}, 2)
	var seen: Array[String] = []
	for index in 6:
		engine.state.question_index = index
		seen.append(str(engine.current_question().get("id", "")))
	assert_eq(seen.size(), 6)
	for index in range(1, seen.size()):
		assert_ne(seen[index], seen[index - 1], "no question twice running while another is left: %s" % [seen])
	assert_eq(engine._questions.size(), 6, "the two questions of a pool of two fill six turns")


func test_the_stages_own_data_is_never_changed_by_extra_questions() -> void:
	var engine := _press_with(3)
	var stage_questions_before: int = engine._stage.get("questions", []).size()
	engine.use_item("SH07", [{"token": "TURNS", "amount": 2}], 2)
	assert_eq(engine._stage.get("questions", []).size(), stage_questions_before)


func test_the_same_item_on_the_same_seed_asks_the_same_extra_questions() -> void:
	var first := _press_with(3, {}, 5)
	var second := _press_with(3, {}, 5)
	first.use_item("SH07", [{"token": "TURNS", "amount": 1}], 1)
	second.use_item("SH07", [{"token": "TURNS", "amount": 1}], 1)
	assert_eq(first._questions.map(func(q: Dictionary) -> String: return str(q["id"])), second._questions.map(func(q: Dictionary) -> String: return str(q["id"])))


func test_a_room_with_no_clock_gets_no_extra_questions() -> void:
	var engine := _press_with(0)
	var before := engine.questions_remaining()
	engine.use_item("SH07", [{"token": "TURNS", "amount": 1}], 1)
	assert_eq(engine.questions_remaining(), before)


# ---------------------------------------------------------------------------
# The Bottle of District Sake (2026-12-13): three turns of extra energy, doubled gaffes
# ---------------------------------------------------------------------------

func test_sake_energy_lasts_three_turns_and_gaffes_double() -> void:
	var engine := _engine()
	var before := engine.state.energy
	var result := engine.use_item("SH32", [
		{"token": "ENERGY_TURNS", "amount": 3},
		{"token": "GAFFE_DOUBLE", "amount": 1},
		{"token": "RUMOR", "amount": 50}], 1)
	assert_true(result["ok"])
	assert_eq(engine.state.energy, before + 1, "this turn gets the extra energy now")
	assert_eq(engine.state.energy_surge_turns, 2, "two more turn starts")
	assert_true(engine.state.item_gaffe_double)
	engine.state.energy_surge_turns = 2
	engine.end_turn()
	var plain := _engine()
	plain.end_turn()
	assert_eq(engine.state.energy, plain.state.energy + 1, "next turn is one energy richer")
	assert_eq(engine.state.energy_surge_turns, 1)

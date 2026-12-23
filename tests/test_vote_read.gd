extends GutTest
## The vote reading (2026-12-07, Cameron): how a Floor Vote projection narrows as the player wins Committee, Caucus and Floor Debate stages and
## commissions the research. The arithmetic is tested with a fixed set of numbers so a Balance change cannot hide a rule that stopped holding.

const CFG := {
	"half_unread": 16, "half_full": 3,
	"max_committee": 10, "max_caucus": 15, "max_floor_debate": 20, "bare_percent": 25,
	"research": [20, 25, 30], "fair_from": 25, "good_from": 50, "confirm_tier": 2, "confirm_whips": 1,
}


# --- what a won stage adds -----------------------------------------------------------------

func test_a_bare_win_earns_a_quarter_of_the_stages_maximum() -> void:
	assert_eq(VoteRead.stage_points(VoteRead.FLOOR_DEBATE, [0.0], CFG), 5)
	assert_eq(VoteRead.stage_points(VoteRead.CAUCUS, [0.0], CFG), 4)      # 3.75
	assert_eq(VoteRead.stage_points(VoteRead.COMMITTEE, [0.0], CFG), 3)   # 2.5 rounds up


func test_a_decisive_win_earns_the_whole_maximum() -> void:
	assert_eq(VoteRead.stage_points(VoteRead.FLOOR_DEBATE, [1.0], CFG), 20)
	assert_eq(VoteRead.stage_points(VoteRead.CAUCUS, [1.0], CFG), 15)
	assert_eq(VoteRead.stage_points(VoteRead.COMMITTEE, [1.0], CFG), 10)


func test_a_floor_debate_counts_for_more_than_a_caucus_and_a_caucus_for_more_than_a_committee() -> void:
	for margin in [0.0, 0.3, 0.7, 1.0]:
		var debate := VoteRead.stage_points(VoteRead.FLOOR_DEBATE, [margin], CFG)
		var caucus := VoteRead.stage_points(VoteRead.CAUCUS, [margin], CFG)
		var committee := VoteRead.stage_points(VoteRead.COMMITTEE, [margin], CFG)
		assert_gt(debate, caucus)
		assert_gt(caucus, committee)


func test_more_turns_left_earns_more() -> void:
	var slow := VoteRead.stage_points(VoteRead.FLOOR_DEBATE, [0.1], CFG)
	var quick := VoteRead.stage_points(VoteRead.FLOOR_DEBATE, [0.8], CFG)
	assert_gt(quick, slow)


func test_a_stage_that_was_not_won_adds_nothing() -> void:
	assert_eq(VoteRead.stage_points(VoteRead.FLOOR_DEBATE, [], CFG), 0)


func test_a_stage_with_no_kind_adds_nothing() -> void:
	assert_eq(VoteRead.stage_points("", [1.0], CFG), 0)
	assert_eq(VoteRead.stage_points("Visit", [1.0], CFG), 0)


func test_several_opponents_are_averaged() -> void:
	# Beaten with nothing to spare and with everything to spare: halfway between, 25% + 75% of one half.
	assert_eq(VoteRead.stage_points(VoteRead.COMMITTEE, [0.0, 1.0], CFG), roundi(10 * (0.25 + 0.75 * 0.5)))


func test_the_margin_is_the_turns_left_over_the_stages_own_limit() -> void:
	assert_eq(VoteRead.margin(10, 10), 0.0, "won on the last turn")
	assert_almost_eq(VoteRead.margin(2, 10), 0.8, 0.0001)
	assert_eq(VoteRead.margin(5, 0), 0.0, "a stage with no limit is a bare win")
	assert_eq(VoteRead.margin(12, 10), 0.0, "never below nothing")


# --- the Read -------------------------------------------------------------------------------

func test_the_read_adds_up_and_stops_at_a_hundred() -> void:
	assert_eq(VoteRead.read({}, 0), 0)
	assert_eq(VoteRead.read({"ST1": 12, "ST2": 8}, 25), 45)
	assert_eq(VoteRead.read({"ST1": 90}, 30), 100)


func test_research_pays_by_the_assistants_tier_and_nothing_with_no_assistant() -> void:
	assert_eq(VoteRead.research_points(-1, CFG), 0)
	assert_eq(VoteRead.research_points(0, CFG), 20)
	assert_eq(VoteRead.research_points(1, CFG), 25)
	assert_eq(VoteRead.research_points(2, CFG), 30)


func test_the_words_follow_the_read() -> void:
	assert_eq(VoteRead.word(0, false, CFG), VoteRead.WEAK)
	assert_eq(VoteRead.word(24, false, CFG), VoteRead.WEAK)
	assert_eq(VoteRead.word(25, false, CFG), VoteRead.FAIR)
	assert_eq(VoteRead.word(49, false, CFG), VoteRead.FAIR)
	assert_eq(VoteRead.word(50, false, CFG), VoteRead.GOOD)
	assert_eq(VoteRead.word(100, false, CFG), VoteRead.GOOD, "a full Read is still not Confirmed")
	assert_eq(VoteRead.word(0, true, CFG), VoteRead.CONFIRMED)


# --- the band ------------------------------------------------------------------------------

func test_the_band_narrows_with_the_read_but_never_closes_by_itself() -> void:
	assert_eq(VoteRead.half_width(0, false, CFG), 16)
	assert_eq(VoteRead.half_width(100, false, CFG), 3)
	var last := 99
	for points in range(0, 101, 10):
		var half := VoteRead.half_width(points, false, CFG)
		assert_lte(half, last)
		assert_gt(half, 0, "some doubt stays at Read %d" % points)
		last = half


func test_confirmed_needs_research_the_top_tier_and_a_whipped_vote() -> void:
	assert_true(VoteRead.is_confirmed(true, 2, 1, CFG))
	assert_false(VoteRead.is_confirmed(false, 2, 1, CFG), "no research")
	assert_false(VoteRead.is_confirmed(true, 1, 1, CFG), "not the top tier")
	assert_false(VoteRead.is_confirmed(true, 2, 0, CFG), "no whipped vote")
	assert_false(VoteRead.is_confirmed(true, -1, 1, CFG), "no assistant")
	assert_eq(VoteRead.half_width(40, true, CFG), 0)


# --- what is drawn -------------------------------------------------------------------------

func _seats(shown: Dictionary) -> int:
	return int(shown["Yes"]) + int(shown["No"]) + int(shown["Abstain"]) + int(shown["Unknown"]) + int(shown["Whipped"])


func test_the_drawing_always_adds_up_to_the_house() -> void:
	for draw in [-100, -40, 0, 70, 100]:
		for half in [0, 3, 9, 16]:
			var shown := VoteRead.display({"Yes": 48, "No": 45, "Abstain": 8}, "Yes", 2, half, draw)
			assert_eq(_seats(shown), 101, "half %d, draw %d" % [half, draw])


func test_the_unknown_slice_is_twice_the_half_width() -> void:
	var shown := VoteRead.display({"Yes": 48, "No": 45, "Abstain": 8}, "Yes", 0, 9, 0)
	assert_eq(shown["Unknown"], 18)


func test_with_no_doubt_the_drawing_is_the_true_tally() -> void:
	var shown := VoteRead.display({"Yes": 52, "No": 40, "Abstain": 9}, "No", 0, 0, 95)
	assert_eq(shown["Unknown"], 0)
	assert_eq(shown["Yes"], 52)
	assert_eq(shown["No"], 40)
	assert_eq(shown["Abstain"], 9)


func test_whipped_seats_are_certain_and_stay_out_of_the_doubt() -> void:
	var shown := VoteRead.display({"Yes": 48, "No": 45, "Abstain": 8}, "Yes", 3, 8, 0)
	assert_eq(shown["Whipped"], 3)
	assert_eq(shown["WhippedChoice"], "Yes")
	assert_eq(int(shown["estimate"]["Yes"]), 48, "the best guess counts them")
	assert_lte(int(shown["Yes"]), 45, "the seats shown as Aye leave out the three whipped")


func test_the_true_aye_count_is_always_inside_the_band() -> void:
	# The best guess is off by at most the half-width, so the truth is never outside the band around it.
	for draw in range(-100, 101, 25):
		for half in [3, 8, 16]:
			var shown := VoteRead.display({"Yes": 48, "No": 45, "Abstain": 8}, "Yes", 0, half, draw)
			var guess_yes := int(shown["estimate"]["Yes"])
			assert_lte(absi(48 - guess_yes), half, "half %d, draw %d" % [half, draw])


func test_the_draw_moves_the_guess_between_aye_and_nay_only() -> void:
	var up := VoteRead.display({"Yes": 48, "No": 45, "Abstain": 8}, "Yes", 0, 10, 100)
	var down := VoteRead.display({"Yes": 48, "No": 45, "Abstain": 8}, "Yes", 0, 10, -100)
	assert_eq(int(up["estimate"]["Yes"]), 58)
	assert_eq(int(down["estimate"]["Yes"]), 38)
	assert_eq(int(up["estimate"]["Abstain"]), 8)
	assert_eq(int(down["estimate"]["Abstain"]), 8)


# --- the words about passing -------------------------------------------------------------------

func test_the_verdict_is_close_when_the_mark_is_inside_the_band() -> void:
	assert_eq(VoteRead.verdict(60, 5, 51), VoteRead.PASSES)
	assert_eq(VoteRead.verdict(40, 5, 51), VoteRead.FAILS)
	assert_eq(VoteRead.verdict(53, 5, 51), VoteRead.CLOSE)
	assert_eq(VoteRead.verdict(49, 5, 51), VoteRead.CLOSE)


func test_with_no_doubt_the_verdict_is_plain() -> void:
	assert_eq(VoteRead.verdict(51, 0, 51), VoteRead.PASSES)
	assert_eq(VoteRead.verdict(50, 0, 51), VoteRead.FAILS)


# --- the seats-for-percent split used underneath --------------------------------------------------

func test_split_seats_hides_that_many_seats() -> void:
	var out := VoteProjection.split_seats({"Yes": 50, "No": 40, "Abstain": 10}, 20)
	assert_eq(out["Unknown"], 20)
	assert_eq(int(out["Yes"]) + int(out["No"]) + int(out["Abstain"]), 80)


# --- the engine writes the margins down ----------------------------------------------------------------

func _stage_config(opponents: int) -> Dictionary:
	var list: Array = []
	for index in opponents:
		list.append({"opp_id": "O%d" % index, "name": "Opp %d" % index, "intent_pattern": [["block", 1]]})
	return TestFixtures.battle_config({
		"stage": TestFixtures.stage({
			"stage_id": "PT_VR", "sequence_mode": "reset", "bar_max": 100, "win_threshold": 60,
			"player_start": 40, "opp_start": 40, "turn_limit": 10, "gaffe_limit": 5,
		}),
		"opponents": list,
	})


func test_the_engine_writes_down_the_turns_left_when_a_bout_is_won() -> void:
	var engine := BattleEngine.new()
	assert_true(engine.setup(_stage_config(2)), "setup failed: %s" % [engine.setup_problems])
	engine.state.turn = 3
	engine.state.bar.player_gains(20)
	engine._check_outcome()
	assert_eq(engine.state.win_margins.size(), 1)
	assert_almost_eq(float(engine.state.win_margins[0]), 0.7, 0.0001)
	engine.state.turn = 8
	engine.state.bar.player_gains(20)
	engine._check_outcome()
	assert_true(engine.state.is_over())
	assert_eq(engine.state.win_margins.size(), 2)
	assert_almost_eq(float(engine.state.win_margins[1]), 0.2, 0.0001)


func test_items_that_add_turns_do_not_change_the_margin() -> void:
	var engine := BattleEngine.new()
	assert_true(engine.setup(_stage_config(1)))
	engine.state.turn_limit_bonus = 3
	engine.state.turn = 4
	engine.state.bar.player_gains(20)
	engine._check_outcome()
	assert_almost_eq(float(engine.state.win_margins[0]), 0.6, 0.0001, "the stage's own limit of 10, not 13")


func test_a_lost_stage_writes_down_nothing() -> void:
	var engine := BattleEngine.new()
	assert_true(engine.setup(_stage_config(1)))
	engine.state.turn = 10
	engine._finish("loss", "test")
	assert_eq(engine.state.win_margins.size(), 0)


func test_the_margins_survive_a_mid_stage_save() -> void:
	var first := BattleEngine.new()
	assert_true(first.setup(_stage_config(3)))
	first.state.turn = 4
	first.state.bar.player_gains(20)
	first._check_outcome()
	var saved := first.checkpoint()
	var second := BattleEngine.new()
	assert_true(second.setup(_stage_config(3)))
	second.restore_checkpoint(saved)
	assert_eq(second.state.win_margins.size(), 1)
	assert_almost_eq(float(second.state.win_margins[0]), 0.6, 0.0001)


# --- the run keeps it --------------------------------------------------------------------------------

func test_a_won_stage_adds_to_the_runs_read_and_a_lost_one_does_not() -> void:
	RunVoteRead.reset_vote_read(GameState)
	RunVoteRead._note_vote_read(GameState, "ST292", [1.0])
	var after_one := RunVoteRead.vote_read_points(GameState)
	assert_eq(after_one, 20, "a decisive Floor Debate")
	RunVoteRead._note_vote_read(GameState, "ST124", [])
	assert_eq(RunVoteRead.vote_read_points(GameState), after_one, "no margins, no points")


func test_a_new_level_starts_with_nothing_read_and_a_new_draw() -> void:
	RunVoteRead._note_vote_read(GameState, "ST292", [1.0])
	RunVoteRead.reset_vote_read(GameState)
	assert_eq(RunVoteRead.vote_read_points(GameState), 0)
	assert_false(RunVoteRead.vote_research_done(GameState))
	assert_true(GameState.vote_read.has("draw"))


func test_the_draw_does_not_change_when_asked_again() -> void:
	RunVoteRead.reset_vote_read(GameState)
	var first := RunVoteRead.vote_read_draw(GameState)
	for _i in 5:
		assert_eq(RunVoteRead.vote_read_draw(GameState), first)
	GameState.vote_read = {}
	var made := RunVoteRead.vote_read_draw(GameState)
	assert_eq(RunVoteRead.vote_read_draw(GameState), made, "an old save without one makes it once")

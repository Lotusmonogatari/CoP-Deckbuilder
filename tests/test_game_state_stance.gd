extends GutTest
## A bill level's stance in GameState (BillStance wired to the run), on the real
## LV31 / BI01 (Ainu Heritage and Language Act) played as PC04, a Country
## Initiative member whose party is Opposed to it: the example this feature
## was designed around.

var _saved: Dictionary = {}


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC04")
	GameState.meta["Party support"] = 50
	for id: String in GameState.booster_standing:
		GameState.booster_standing[id] = 50


func after_each() -> void:
	GameState.load_save(_saved)


func _begin_lv31() -> void:
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV31"))))


func _win_next_stage() -> void:
	RunLevel.finish_stage(GameState, LevelRunner.WON)


func test_the_ainu_bill_has_ainu_groups_for_it_and_the_chamber_and_traditional_society_against() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	var sides := RunStance.stance_sides(GameState)
	assert_true("BO28" in sides["supporters"] and "BO29" in sides["supporters"])
	assert_true("BO05" in sides["opponents"] and "BO15" in sides["opponents"])
	assert_false("BO01" in sides["supporters"] or "BO01" in sides["opponents"], "party bodies follow the party")


func test_winning_combat_stages_with_an_oppose_lean_pushes_the_sides_apart() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	_win_next_stage()   # ST07 Office Hours: not Combat, no drift
	assert_eq(GameState.booster_standing["BO28"], 50)
	_win_next_stage()   # ST05 Town Hall
	assert_eq(GameState.booster_standing["BO28"], 48)
	assert_eq(GameState.booster_standing["BO05"], 52)
	assert_eq(int(GameState.bill_stance["cost"]["BO28"]), 2)


func test_a_lost_stage_moves_nobody() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	_win_next_stage()
	# The lost Town Hall ends the Act, which now comes to a vote in the player's
	# absence (2026-11-12) and takes its own Law Effects; this test is about the
	# stance drift only, so the bill's Law Effects are set aside for it.
	var law_effects_before := DataDB.law_effects
	DataDB.law_effects = []
	RunLevel.finish_stage(GameState, LevelRunner.LOST)
	DataDB.law_effects = law_effects_before
	# Only a won Combat stage drifts the sides; the lost Town Hall moved
	# nobody (decay runs on the game clock, and two units have not reached it).
	assert_eq(GameState.booster_standing["BO28"], 50)
	assert_eq(GameState.booster_standing["BO05"], 50)


func test_the_whole_ainu_example_with_a_switch_at_the_vote() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	for i in 4:
		_win_next_stage()   # Office Hours, Town Hall, committee, caucus
	assert_eq(GameState.booster_standing["BO28"], 44, "three Combat wins cost 6")
	assert_eq(GameState.booster_standing["BO05"], 56)
	var party_before: int = GameState.meta["Party support"]
	var result := RunStance.apply_stance_vote(GameState, "Yes")
	assert_true(result["flip"])
	assert_eq(GameState.booster_standing["BO28"], 47, "+2 for the vote, +1 recovered (25% of 6)")
	assert_eq(GameState.booster_standing["BO05"], 51, "-5 for the side you leave")
	assert_eq(GameState.booster_standing["BO15"], 51)
	assert_eq(GameState.meta["Party support"], party_before - 3, "Country Initiative opposes it")


func test_switching_toward_your_party_earns_one_party_support() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Support")   # against the party's Opposed
	var party_before: int = GameState.meta["Party support"]
	RunStance.apply_stance_vote(GameState, "No")            # back with the party
	assert_eq(GameState.meta["Party support"], party_before + 1)


func test_a_vote_that_matches_the_lean_is_no_flip() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	var party_before: int = GameState.meta["Party support"]
	var result := RunStance.apply_stance_vote(GameState, "No")
	assert_false(result["flip"])
	assert_eq(GameState.booster_standing["BO05"], 52)
	assert_eq(GameState.booster_standing["BO28"], 48)
	assert_eq(GameState.meta["Party support"], party_before)


func test_abstaining_moves_nobody_and_a_second_vote_is_ignored() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	RunStance.apply_stance_vote(GameState, "Abstain")
	assert_eq(GameState.booster_standing["BO28"], 50)
	assert_eq(RunStance.apply_stance_vote(GameState, "Yes"), {}, "the vote was already counted")


func test_without_a_lean_nothing_happens() -> void:
	_begin_lv31()
	_win_next_stage()
	_win_next_stage()
	assert_eq(GameState.booster_standing["BO28"], 50)
	assert_eq(RunStance.apply_stance_vote(GameState, "Yes"), {})


func test_rhetoric_pleasing_the_far_side_counts_less() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	var tally := {"BO28": {"pleased": 2, "displeased": 0, "opposed": 0},
		"BO05": {"pleased": 2, "displeased": 0, "opposed": 0}}
	var adjusted := RunStance.stance_adjust_tally(GameState, tally)
	assert_eq(adjusted["BO28"]["pleased"], 1)
	assert_eq(adjusted["BO05"]["pleased"], 2)


func test_the_stance_survives_a_save_and_clears_when_the_level_ends() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	_win_next_stage()
	_win_next_stage()
	var saved := GameState.to_save()
	RunLevel.end_level(GameState)
	assert_eq(GameState.bill_stance, {})
	GameState.load_save(saved)
	assert_eq(RunStance.stance_lean(GameState), "Oppose")
	assert_eq(int(GameState.bill_stance["cost"]["BO28"]), 2)
	RunLevel.abandon_level(GameState)
	assert_eq(GameState.bill_stance, {})


func test_a_new_level_starts_without_a_stance() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	_begin_lv31()
	assert_eq(GameState.bill_stance, {})


func test_an_old_save_with_no_stance_loads_with_none() -> void:
	_begin_lv31()
	var saved := GameState.to_save()
	saved.erase("bill_stance")
	GameState.load_save(saved)
	assert_eq(GameState.bill_stance, {})
	assert_eq(RunStance.stance_lean(GameState), "")


func test_abandoning_a_level_forgets_the_stance_and_costs_nobody_anything() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	_win_next_stage()
	var standing := GameState.booster_standing.duplicate()
	RunLevel.abandon_level(GameState)
	assert_eq(GameState.bill_stance, {})
	assert_eq(GameState.booster_standing, standing, "abandoning moves no standing")


func test_a_vote_after_abandoning_does_nothing() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	RunLevel.abandon_level(GameState)
	var result := RunStance.apply_stance_vote(GameState, "Yes")
	assert_true((result.get("deltas", {}) as Dictionary).is_empty())


# ---------------------------------------------------------------------------
# What the vote moved is kept with the law (2026-11-04, Cameron)
# ---------------------------------------------------------------------------

func test_the_statute_entry_remembers_what_the_vote_moved() -> void:
	_begin_lv31()
	RunStance.set_bill_lean(GameState, "BI01", "Oppose")
	var bill: Dictionary = DataDB.floor_votes["BI01"]
	RunParties.record_floor_vote(GameState, bill, {"passed": false, "totals": {"Yes": 45, "No": 48, "Abstain": 8}}, "No")
	var result := RunStance.apply_stance_vote(GameState, "No")
	var law: Dictionary = GameState.statute_book[-1]
	assert_eq(law.get("vote_effects"), result["deltas"], "the law keeps the vote's own moves")
	assert_false((law["vote_effects"] as Dictionary).is_empty())

extends GutTest
## Plays If (2026-12-15, Cameron): a stage that plays only when the player's lean on the level's bill opposes their party's
## line on it (a whip fight inside a bill level), skipped otherwise; the briefing's "up to" hours; and the Follow If word
## `law_passed` for a scene that comes only once the vote it started has passed.

const WHIP_STAGE := {"stage_id": "STW", "seq": 2, "plays_if": "lean_against_party", "mode": "Combat"}


func before_each() -> void:
	GameState.whip_locks = {}


func after_each() -> void:
	GameState.whip_locks = {}


func _runner() -> LevelRunner:
	return LevelRunner.new({"level_id": "LVX", "stages": [
		{"stage_id": "ST01", "seq": 1, "mode": "Combat"},
		WHIP_STAGE.duplicate(),
		{"stage_id": "ST23", "seq": 3, "mode": "Vote"}]})


# --- the comparison ------------------------------------------------------------------------------------------------------

func test_a_lean_against_the_partys_line_plays() -> void:
	assert_true(PlaysIf.lean_is_against_party("Support", WhipPick.NO), "supporting a bill an Opposed party backs Nay on")
	assert_true(PlaysIf.lean_is_against_party("Oppose", WhipPick.YES), "opposing a bill a Supportive party backs Aye on")


func test_a_lean_with_the_party_is_skipped() -> void:
	assert_false(PlaysIf.lean_is_against_party("Support", WhipPick.YES))
	assert_false(PlaysIf.lean_is_against_party("Oppose", WhipPick.NO))


func test_a_neutral_party_or_no_lean_is_skipped() -> void:
	assert_false(PlaysIf.lean_is_against_party("Support", ""), "Neutral has no position to go against")
	assert_false(PlaysIf.lean_is_against_party("Oppose", ""))
	assert_false(PlaysIf.lean_is_against_party("", WhipPick.NO), "no lean taken")
	assert_false(PlaysIf.lean_is_against_party("", WhipPick.YES))


func test_a_blank_condition_always_plays() -> void:
	assert_true(PlaysIf.holds({"stage_id": "ST01"}, "", ""))
	assert_true(PlaysIf.holds({"stage_id": "ST01", "plays_if": null}, "Support", WhipPick.YES))
	assert_false(PlaysIf.is_conditional({"plays_if": null}))
	assert_true(PlaysIf.is_conditional(WHIP_STAGE))


func test_every_plays_if_in_the_data_is_a_known_word() -> void:
	for stage: Dictionary in DataDB.stages:
		if PlaysIf.is_conditional(stage):
			assert_true(PlaysIf.WORDS.has(PlaysIf.condition(stage)), "%s" % stage.get("stage_id"))
			assert_eq(str(stage.get("mode", "")), "Combat", "%s is a fight" % stage.get("stage_id"))


# --- the level runner ----------------------------------------------------------------------------------------------------

func test_a_skipped_stage_leaves_the_rest_of_the_level_running() -> void:
	var runner := _runner()
	runner.finish_stage(LevelRunner.WON)
	assert_eq(runner.skip_unplayed("Support", WhipPick.YES), 1, "going with the party: no fight")
	assert_eq(str(runner.current_stage()["stage_id"]), "ST23", "the Floor Vote is next")
	assert_eq(str((runner.results[2] as Dictionary)["outcome"]), LevelRunner.SKIPPED)
	assert_false(runner.is_finished())
	runner.finish_stage(LevelRunner.WON)
	assert_eq(runner.outcome(), LevelRunner.WON, "the level still ends normally")


func test_a_stage_that_holds_is_not_skipped() -> void:
	var runner := _runner()
	runner.finish_stage(LevelRunner.WON)
	assert_eq(runner.skip_unplayed("Support", WhipPick.NO), 0)
	assert_eq(str(runner.current_stage()["stage_id"]), "STW")


func test_a_skipped_last_stage_wins_the_level() -> void:
	var runner := LevelRunner.new({"level_id": "LVX", "stages": [{"stage_id": "STW", "seq": 1, "plays_if": "lean_against_party", "mode": "Combat"}]})
	runner.skip_unplayed("", "")
	assert_eq(runner.outcome(), LevelRunner.WON)


# --- the whip fight inside a level ---------------------------------------------------------------------------------------

func test_losing_the_fight_in_a_level_locks_the_vote_and_winning_does_not() -> void:
	var whip := {"opp_id": "OP133", "bill": "BI51", "line": WhipPick.NO, "scene_id": "LV1"}
	var stage := {"stage_id": "STW", "whip": whip}
	assert_true(RunScenes._record_whip_result(GameState, {}, LevelRunner.WON, stage).is_empty())
	var state := RunScenes._record_whip_result(GameState, {}, LevelRunner.LOST, stage)
	assert_eq(str(state["state"]), "locked")
	assert_eq((state["allowed"] as Array), [WhipPick.NO], "the vote is held to what the party asked")


func test_a_level_whip_is_the_party_whip_for_the_levels_bill() -> void:
	var bill_levels := DataDB.levels.filter(func(level: Dictionary) -> bool: return not DataDB.get_floor_vote(str(level["level_id"])).is_empty())
	assert_gt(bill_levels.size(), 0)
	var level_id := str(bill_levels[0]["level_id"])
	var whip := RunScenes.level_whip(GameState, level_id)
	assert_eq(str(whip["bill"]), str(DataDB.get_floor_vote(level_id)["bill_id"]))
	assert_false(str(whip["opp_id"]).is_empty(), "somebody whips")
	assert_eq(RunScenes.level_whip(GameState, level_id), whip, "fixed once asked")
	GameState.whip_picks.erase("level:%s" % level_id)


# --- the briefing --------------------------------------------------------------------------------------------------------

func test_a_level_with_a_conditional_room_says_up_to() -> void:
	var level := {"level_id": "LVX", "description": "x", "stages": [
		{"stage_id": "ST01", "seq": 1, "mode": "Combat", "time_units": 1},
		{"stage_id": "STW", "seq": 2, "mode": "Combat", "time_units": 1, "plays_if": "lean_against_party", "reveal_in_briefing": "No"}]}
	var view := LevelBriefing.build(level, Difficulty.STANDARD, DataDB.balance_base, {"hours_left": 28, "pool": 40, "phase": "work", "purpose": {}})
	assert_true(bool(view["hours_up_to"]))
	assert_eq(int(view["hours"]), 2, "the hidden whip fight's hour counts")
	assert_eq(int(view["room_count"]), 1, "and it is not listed")
	level["stages"][1].erase("plays_if")
	assert_false(bool(LevelBriefing.build(level, Difficulty.STANDARD, DataDB.balance_base, {"hours_left": 28, "pool": 40, "phase": "work", "purpose": {}})["hours_up_to"]))


# --- law_passed ----------------------------------------------------------------------------------------------------------

func test_a_law_passed_follow_up_comes_only_after_the_law_passed() -> void:
	var follow := {"scene_id": "DS99", "follows": "DS98", "follow_if": ["LAW_PASSED"], "delay": 0}
	var log := {"DS98": {"day": 10, "choice": "A"}}
	assert_eq(DecisionScenes.due_day(follow, log, {}), -1, "no pass yet, no scene")
	assert_eq(DecisionScenes.due_day(follow, log, {"DS98": "law_passed"}), 10)


func test_a_scene_names_the_vote_it_started() -> void:
	assert_eq(DecisionScenes.vote_started_by({"vote_bill": "BI58"}), "BI58")
	assert_eq(DecisionScenes.vote_started_by({"activates": "vote:BI57"}), "BI57")
	assert_eq(DecisionScenes.vote_started_by({"activates": "stage:ST290@B"}), "")


func test_a_passed_law_marks_its_scene_for_follow_ups() -> void:
	var scenes := DataDB.decision_scenes.filter(func(scene: Dictionary) -> bool: return not DecisionScenes.vote_started_by(scene).is_empty())
	if scenes.is_empty():
		pending("no scene starts a vote")
		return
	var bill_id := DecisionScenes.vote_started_by(scenes[0])
	var before := GameState.statute_book.duplicate(true)
	GameState.statute_book = [{"bill_id": bill_id, "passed": true}]
	assert_eq(RunCampaign.challenge_outcomes(GameState).get(str(scenes[0]["scene_id"])), DecisionScenes.LAW_PASSED)
	GameState.statute_book = [{"bill_id": bill_id, "passed": false}]
	assert_false(RunCampaign.challenge_outcomes(GameState).has(str(scenes[0]["scene_id"])), "a failed vote is not a pass")
	GameState.statute_book = before


# --- the whole thing on a real bill level ---------------------------------------------------------------------------------

func test_a_real_bill_level_with_the_whip_stage_runs_end_to_end() -> void:
	var level := {}
	for candidate: Dictionary in DataDB.levels:
		var bill := DataDB.get_floor_vote(str(candidate["level_id"]))
		if not bill.is_empty() and not WhipPick.party_line(bill, RunParties.own_party_id(GameState)).is_empty():
			level = candidate.duplicate(true)
			break
	assert_false(level.is_empty(), "a bill level where the player's party has a line")
	var level_id := str(level["level_id"])
	var line := WhipPick.party_line(DataDB.get_floor_vote(level_id), RunParties.own_party_id(GameState))
	# The level's first stage is replaced by the whip fight, the rest follow; the stage row gets the condition for this test.
	var row := DataDB.get_stage("ST290")
	var had: Variant = row.get("plays_if")
	row["plays_if"] = "lean_against_party"
	level["stage_1"] = "ST290"
	for slot in range(2, 11):
		level["stage_%d" % slot] = null
	level["stage_2"] = DataDB.get_floor_vote(level_id)["bill_id"]
	var runner := LevelRunner.new(BattleSetup.expand_level(level))
	var fight := runner.current_stage()
	assert_eq(str(fight["stage_id"]), "ST290")
	assert_eq(str((fight["opponents"] as Array)[0]["opp_id"]), str((fight["whip"] as Dictionary)["opp_id"]), "the whip is who you fight")
	assert_eq(str((fight["whip"] as Dictionary)["line"]), line)
	# Going with the party: the fight never happens.
	var with_party := LevelRunner.new(BattleSetup.expand_level(level))
	var lean_with := BillStance.SUPPORT if line == WhipPick.YES else BillStance.OPPOSE
	assert_eq(with_party.skip_unplayed(lean_with, line), 1)
	assert_eq(str(with_party.current_stage()["stage_id"]), "ST23")
	# Going against it: the fight plays.
	var lean_against := BillStance.OPPOSE if line == WhipPick.YES else BillStance.SUPPORT
	assert_eq(runner.skip_unplayed(lean_against, line), 0)
	row["plays_if"] = had
	GameState.whip_picks.erase("level:%s" % level_id)

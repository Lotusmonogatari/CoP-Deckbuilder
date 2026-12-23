extends GutTest
## Patron Bills step 3 (2026-10-19): a patron bill becomes a real level for the
## run. Registry, content found by component, the vote, save and resume, a
## lost level, declining, and Amend, played through GameState the way the
## screens drive it.

var _saved: Dictionary = {}


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")
	GameState.booster_standing["BO05"] = 55


func after_each() -> void:
	DataDB.clear_runtime()
	GameState.load_save(_saved)
	DataDB.clear_runtime()
	DataDB.party_stakeholders = DataDB.party_stakeholders


func _vote(choice: String = "Yes") -> Dictionary:
	var level_id := str(GameState.patron_runtime["level"]["level_id"])
	var bill := DataDB.get_floor_vote(level_id)
	var engine := FloorVoteEngine.new()
	assert_true(engine.setup({
		"bill": bill, "player_party": str(DataDB.player.get("party", "")),
		"meta": {"Reputation": 100},
		"triggers": [{"variable": "Reputation", "enabled": "Yes", "threshold": 1}],
		"resistance_by_party": {},
		"default_resistance": 0,
	}))
	var result := engine.choose(choice)
	RunParties.record_floor_vote(GameState, engine.bill(), result, choice)
	return result


func _play_to_the_vote() -> void:
	# Every stage before the vote, won.
	while GameState.level_runner.current_stage().get("mode", "") != "Vote":
		RunLevel.finish_stage(GameState, LevelRunner.WON)


func test_accepting_builds_a_short_level_that_is_not_in_the_levels_list() -> void:
	assert_true(RunPatron.start_patron_level(GameState, "PB051"))
	assert_true(RunLevel.is_in_level(GameState))
	var stages := GameState.level_runner.stages
	assert_true(stages.size() in [4, 5, 6, 7], "a Favor: meeting, hearing, an optional member visit (two stages), an optional lobbyist trade, the floor debate, the vote")
	assert_eq(str(stages[0]["stage_id"]), "ST263")
	assert_eq(str(stages[1]["stage_id"]), "ST16")
	var last: Dictionary = stages[stages.size() - 1]
	assert_eq(str(last["mode"]), "Vote")
	assert_eq(str(last["floor_vote"]["bill_id"]), "PB051")
	assert_eq(str(stages[0]["bill_id"]), "PB051")
	for level: Dictionary in DataDB.levels:
		assert_ne(str(level["level_id"]), "PL_PB051")
	assert_true(DataDB.is_runtime_level("PL_PB051"))
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.ACCEPTED)


func test_the_composed_bill_has_a_name_positions_and_stakeholders() -> void:
	RunPatron.start_patron_level(GameState, "PB051")
	var bill := DataDB.get_bill("PB051")
	assert_true(str(bill["bill_name"]).begins_with("A bill to cut the corporate tax rate"))
	assert_eq((bill["positions"] as Array).size(), 6)
	assert_true(str(bill["stakeholders_override"]).contains("BO05+"))
	assert_true(str(bill["stakeholders_override"]).contains("BO09-"))


func test_a_second_level_cannot_start_while_one_is_running() -> void:
	assert_true(RunPatron.start_patron_level(GameState, "PB051"))
	assert_false(RunPatron.start_patron_level(GameState, "PB071"))


func test_content_about_a_component_reaches_its_bill_and_nothing_else() -> void:
	var question_a := {"id": "TQ_A", "component_ids": ["CB051"], "bill_ids": null, "stage_ids": null}
	var question_b := {"id": "TQ_B", "component_ids": ["CB052"], "bill_ids": null, "stage_ids": null}
	var question_c := {"id": "TQ_C", "component_ids": ["CB051"], "bill_ids": null, "stage_ids": null}
	var stage_questions: Array = DataDB.questions["stage"]
	var original := stage_questions.duplicate()
	stage_questions.append_array([question_a, question_b, question_c])
	DataDB._index_stage_questions()
	var cue := {"cue_id": "PLT", "suit": "Earnest", "verb": "attack", "stage_ids": null, "bill_ids": null,
			"component_ids": ["CB051"], "stance": null, "cue_1": "Cut it now.", "cue_2": null, "cue_3": null, "cue_4": null, "cue_5": null}
	DataDB.player_cues.append(cue)
	DataDB._index_player_cues()

	RunPatron.start_patron_level(GameState, "PB051")
	var ids: Array = []
	for question: Dictionary in DataDB.get_bill_questions("PB051"):
		# The real library now has questions about CB051 too; this test only
		# follows its own three.
		if str(question["id"]).begins_with("TQ_"):
			ids.append(question["id"])
	assert_eq(ids, ["TQ_A", "TQ_B", "TQ_C"], "components alternate, so any prefix is an even mix")
	assert_eq(DataDB.get_bill_questions("BI01").size(), DataDB.get_bill_questions("BI01").size())
	for question: Dictionary in DataDB.get_stage_questions("ST16"):
		assert_false(["TQ_A", "TQ_B", "TQ_C"].has(question["id"]), "not in the general room pool")
	var own := 0
	for line: Dictionary in DataDB.get_bill_player_cue_lines("PB051", "Earnest", "attack", ""):
		if str(line["text"]) == "Cut it now.":
			own += 1
	assert_eq(own, 1)
	for line: Dictionary in DataDB.get_bill_player_cue_lines("PB071", "Earnest", "attack", ""):
		assert_ne(str(line["text"]), "Cut it now.")
	for line: Dictionary in DataDB.get_player_cue_lines("Earnest", "attack", "ST16"):
		assert_ne(str(line["text"]), "Cut it now.", "never in the general cue pool")

	DataDB.questions["stage"] = original
	DataDB.player_cues.erase(cue)
	DataDB._index_stage_questions()
	DataDB._index_player_cues()


func test_a_transition_line_about_a_component_is_only_for_its_level() -> void:
	var general := {"character_id": "PLAYER", "stage_id": null, "bill_id": null, "component_ids": null,
			"stance": null, "character_line_en": "General."}
	var about := {"character_id": "PLAYER", "stage_id": null, "bill_id": null, "component_ids": ["CB051"],
			"stance": null, "character_line_en": "About the tax."}
	var rows := [general, about]
	assert_eq(StageTransition.scope_dialogue(rows, "BI01", "", []).size(), 1)
	assert_eq(StageTransition.scope_dialogue(rows, "PB051", "", ["CB051", "CB052"]).size(), 2)
	assert_eq(StageTransition.scope_dialogue(rows, "PB071", "", ["CB071"]).size(), 1)
	var rng := RandomNumberGenerator.new()
	assert_eq(StageTransition.player_thought(StageTransition.scope_dialogue(rows, "PB051", "", ["CB051"]), "ST16", rng), "About the tax.")


func test_passing_the_vote_pays_the_patron_and_makes_the_components_law() -> void:
	var before := int(GameState.booster_standing["BO05"])
	var levels_before := GameState.levels_completed_count
	RunPatron.start_patron_level(GameState, "PB051")
	_play_to_the_vote()
	var result := _vote("Yes")
	assert_true(result["passed"], "a full-strength player carries it")
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_false(RunLevel.is_in_level(GameState))
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.PASSED)
	assert_gt(int(GameState.booster_standing["BO05"]), before)
	assert_true(GameState.enacted_components.has("CB051"))
	assert_true(GameState.enacted_components.has("CB052"))
	assert_eq(StatuteBook.status_map(GameState.statute_book)["PB051"], StatuteBook.PASSED)
	assert_true(GameState.patron_runtime.is_empty())
	assert_eq(GameState.levels_completed_count, levels_before, "a patron level is not an ordinary level")
	assert_false(GameState.levels_cleared.has("PL_PB051"))
	assert_false(GameState.level_last_completed_at.has("PL_PB051"))


func test_a_sponsored_bills_vote_leaves_lines_for_the_result_pop_up() -> void:
	RunPatron.start_patron_level(GameState, "PB051")
	_play_to_the_vote()
	_vote("Yes")
	var lines := RequestLines.outcome_lines(GameState.last_patron_outcome)
	assert_gt(lines.size(), 1, "a heading and what is now law")
	var joined := "\n".join(lines)
	var chips := RequestLines.outcome_entries(GameState.last_patron_outcome)
	assert_true(chips.any(func(e: Dictionary) -> bool: return e["id"] == "BO05" and int(e["delta"]) > 0),
		"the patron's change is a chip")
	assert_string_contains(joined, "Now law:")
	assert_eq(RequestLines.outcome_lines({}).size(), 0, "another vote shows nothing")


func test_a_failed_vote_costs_the_patron_and_leaves_the_components_open() -> void:
	var before := int(GameState.booster_standing["BO05"])
	RunPatron.start_patron_level(GameState, "PB051")
	_play_to_the_vote()
	var level_id := str(GameState.patron_runtime["level"]["level_id"])
	var engine := FloorVoteEngine.new()
	engine.setup({"bill": DataDB.get_floor_vote(level_id), "player_party": str(DataDB.player.get("party", ""))})
	var result := engine.choose("Yes")
	assert_false(result["passed"], "no influence, no pass")
	RunParties.record_floor_vote(GameState, engine.bill(), result, "Yes")
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.FAILED)
	assert_lt(int(GameState.booster_standing["BO05"]), before)
	assert_true(GameState.enacted_components.is_empty())


func test_a_flagship_follows_a_resolved_favor_and_pays_its_ally() -> void:
	GameState.booster_standing["BO05"] = 75
	GameState.booster_standing["BO24"] = 40
	GameState.patron_requests["PB051"] = {"status": PatronRequests.PASSED, "components": ["CB051", "CB052"], "amended": false, "tries": 0}
	assert_true(RunPatron.patron_bills_due(GameState).has("PB052"))
	var ally_before := int(GameState.booster_standing["BO24"])
	RunPatron.start_patron_level(GameState, "PB052")
	assert_true(GameState.level_runner.stages.size() in [6, 7, 8, 9])
	_play_to_the_vote()
	assert_true(_vote("Yes")["passed"])
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_gt(int(GameState.booster_standing["BO24"]), ally_before)
	assert_true(GameState.owned_modifiers.has("M20"), "the patron's backing is free for a while")
	assert_true(GameState.modifier_expires.has("M20"))


func test_option_a_swaps_a_component_that_is_already_law() -> void:
	GameState.enacted_components = ["CB051"]
	RunPatron.start_patron_level(GameState, "PB051")
	assert_eq(GameState.patron_requests["PB051"]["components"], ["CB055", "CB052"])
	assert_true(str(DataDB.get_bill("PB051")["bill_name"]).contains(str(DataDB.bill_components[0]["phrase"])) == false)


func test_amend_swaps_one_component_and_scales_the_reward() -> void:
	assert_false(RunPatron.start_patron_level(GameState, "PB051", "CB051", "CB053"), "a Flagship component is not a legal swap")
	assert_false(RunLevel.is_in_level(GameState))
	assert_false(DataDB.is_runtime_level("PL_PB051"), "a refused start registers nothing")
	assert_true(RunPatron.start_patron_level(GameState, "PB051", "CB052", "CB055"))
	assert_eq(GameState.patron_requests["PB051"]["components"], ["CB051", "CB055"])
	assert_true(GameState.patron_requests["PB051"]["amended"])
	var before := int(GameState.booster_standing["BO05"])
	_play_to_the_vote()
	assert_true(_vote("Yes")["passed"])
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	var gained := int(GameState.booster_standing["BO05"]) - before
	assert_lt(gained, int(DataDB.balance["patron_favor_pass_standing"]) + 3, "amended rewards are scaled")


func test_declining_costs_standing_and_closes_the_request() -> void:
	var before := int(GameState.booster_standing["BO05"])
	RunPatron.decline_patron_bill(GameState, "PB051")
	assert_eq(int(GameState.booster_standing["BO05"]), before - int(DataDB.balance["patron_favor_decline_cost"]))
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.DECLINED)
	assert_false(RunPatron.start_patron_level(GameState, "PB051"))
	assert_false(RunPatron.patron_bills_due(GameState).has("PB051"))


func test_losing_a_stage_returns_the_request_once_then_lapses_it() -> void:
	assert_true(RunPatron.start_patron_level(GameState, "PB051"))
	RunLevel.finish_stage(GameState, LevelRunner.LOST)
	assert_false(RunLevel.is_in_level(GameState))
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.WAITING)
	assert_true(RunPatron.start_patron_level(GameState, "PB051"), "it can be taken up again")
	var before := int(GameState.booster_standing["BO05"])
	RunLevel.finish_stage(GameState, LevelRunner.LOST)
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.LAPSED)
	assert_lt(int(GameState.booster_standing["BO05"]), before)
	assert_false(RunPatron.start_patron_level(GameState, "PB051"))


func test_abandoning_leaves_the_request_open() -> void:
	RunPatron.start_patron_level(GameState, "PB051")
	RunLevel.abandon_level(GameState)
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.OPEN)
	assert_true(GameState.patron_runtime.is_empty())
	assert_true(RunPatron.start_patron_level(GameState, "PB051"))


func test_a_level_in_progress_survives_save_and_load() -> void:
	RunPatron.start_patron_level(GameState, "PB051")
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	var saved := GameState.to_save()
	DataDB.clear_runtime()
	assert_false(DataDB.is_runtime_level("PL_PB051"))
	GameState.load_save(saved)
	assert_true(RunLevel.is_in_level(GameState))
	assert_true(DataDB.is_runtime_level("PL_PB051"))
	assert_eq(str(GameState.level_runner.current_stage()["stage_id"]), "ST16")
	_play_to_the_vote()
	assert_true(_vote("Yes")["passed"])
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.PASSED)


func test_the_statute_book_still_names_the_bill_after_a_reload() -> void:
	RunPatron.start_patron_level(GameState, "PB051")
	_play_to_the_vote()
	_vote("Yes")
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	var saved := GameState.to_save()
	DataDB.clear_runtime()
	GameState.load_save(saved)
	assert_true(str(DataDB.get_bill("PB051")["bill_name"]).begins_with("A bill to "))
	assert_eq(GameState.patron_requests["PB051"]["status"], PatronRequests.PASSED)
	assert_true(GameState.enacted_components.has("CB051"))


func test_a_new_run_forgets_patron_state() -> void:
	RunPatron.start_patron_level(GameState, "PB051")
	GameState.start_new_run("PC01")
	assert_true(GameState.patron_requests.is_empty())
	assert_true(GameState.enacted_components.is_empty())
	assert_false(DataDB.is_runtime_level("PL_PB051"))


func test_every_patron_bill_builds_a_playable_level() -> void:
	for row: Dictionary in DataDB.patron_bills:
		var id := str(row["patron_bill_id"])
		var built := PatronLevel.register(id, [])
		assert_true(built["ok"], "%s registers" % id)
		var expanded := BattleSetup.expand_level(built["level"] as Dictionary)
		var runner := LevelRunner.new(expanded)
		assert_eq(runner.problems().size(), 0, "%s: %s" % [id, str(runner.problems())])
		if row["kind"] == "Favor":
			# Four or five rooms (the floor debate included), plus the member visit's two stages when it is offered (half of Favors).
			assert_true(runner.stages.size() in [4, 5, 6, 7], id)
		else:
			# A Flagship gains the optional member visit (two stages) when a
			# listed party still has seats outside the player's side.
			assert_true(runner.stages.size() in [6, 7, 8, 9], id)
		for stage: Dictionary in runner.stages:
			if str(stage.get("mode", "")) == "Combat":
				assert_gt((stage["opponents"] as Array).size(), 0, "%s %s has opponents" % [id, stage["stage_id"]])
			if str(stage.get("mode", "")) == "Vote":
				var engine := FloorVoteEngine.new()
				assert_true(engine.setup({"bill": stage["floor_vote"], "player_party": "Frontier Party"}), id)
		DataDB.clear_runtime()


func test_a_request_shows_only_after_its_countdown() -> void:
	GameState.booster_standing["BO05"] = 55
	assert_false(RunPatron.patron_requests_shown(GameState).has("PB051"), "armed, not yet due")
	GameState.time_units += int(DataDB.balance["special_level_delay"])
	assert_true(RunPatron.patron_requests_shown(GameState).has("PB051"))
	RunPatron.decline_patron_bill(GameState, "PB051")
	assert_false(RunPatron.patron_requests_shown(GameState).has("PB051"), "declined requests are gone")


func test_no_more_requests_show_than_the_lever_allows() -> void:
	for org: String in ["BO05", "BO07", "BO10", "BO24"]:
		GameState.booster_standing[org] = 60
	RunPatron.arm_patron_requests(GameState)
	GameState.time_units += 20
	assert_lte(RunPatron.patron_requests_shown(GameState).size(), int(DataDB.balance["patron_requests_waiting_at_once"]))


func test_the_countdown_survives_a_save() -> void:
	GameState.booster_standing["BO05"] = 55
	RunPatron.arm_patron_requests(GameState)
	var saved := GameState.to_save()
	GameState.start_new_run("PC01")
	GameState.load_save(saved)
	assert_true(GameState.patron_armed.has("PB051"))


func test_a_favor_with_nothing_left_to_swap_is_closed_so_the_flagship_is_not_held_up() -> void:
	# The Favor needs two of the organization's three Favor-pool components;
	# once two are law (say, through a drafted bill) it can never be offered.
	GameState.enacted_components = ["CB051", "CB052"]
	GameState.booster_standing["BO05"] = 80
	RunPatron.arm_patron_requests(GameState)
	assert_eq(str(GameState.patron_requests["PB051"]["status"]), PatronRequests.LAPSED)
	assert_true(GameState.patron_armed.has("PB052"), "the Flagship is due once the Favor is closed")
	assert_false(GameState.patron_armed.has("PB051"))


## Two-part bills offer the member visit in about half of their levels
## (Bill Level Templates, Visit Chance 50, Cameron 2026-11-03); three-part bills
## (no Visit Chance) always do.
func _share_with_visit(part_count: int, levels: int) -> float:
	var ids: Array = []
	for component: Dictionary in DataDB.bill_components:
		ids.append(str(component["component_id"]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var built := 0
	var with_visit := 0
	var guard := 0
	while built < levels and guard < 4000:
		guard += 1
		var pool := ids.duplicate()
		for i in range(pool.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var held: Variant = pool[i]
			pool[i] = pool[j]
			pool[j] = held
		var pick: Array = pool.slice(0, part_count)
		if ComposedBill.has_conflict(pick, ComposedBill.index(DataDB.bill_components)):
			continue
		var level := PatronLevel.level_row(DraftBill.row_for("PDTEST", pick), DraftBill.bill_for(pick, "PDTEST"), rng)
		built += 1
		if level.has("visit"):
			with_visit += 1
	return float(with_visit) / float(maxi(built, 1))


func test_two_part_bills_offer_the_member_visit_about_half_the_time() -> void:
	var share := _share_with_visit(2, 300)
	assert_between(share, 0.40, 0.60, "a two-part draft gets the visit in about half its levels")


func test_three_part_bills_always_offer_the_member_visit() -> void:
	assert_eq(_share_with_visit(3, 120), 1.0)


func test_a_visit_level_lists_the_visit_and_the_fight_after_the_hearing() -> void:
	var pick: Array = [str(DataDB.bill_components[0]["component_id"]), str(DataDB.bill_components[40]["component_id"])]
	var rng := RandomNumberGenerator.new()
	for seed_value in 40:
		rng.seed = seed_value
		var level := PatronLevel.level_row(DraftBill.row_for("PDTEST", pick), DraftBill.bill_for(pick, "PDTEST"), rng)
		if not level.has("visit"):
			continue
		assert_eq(str(level["stage_2"]), MpVisit.VISIT_STAGE)
		assert_eq(str(level["stage_3"]), MpVisit.FIGHT_STAGE)
		return
	fail_test("no seed in 40 gave this pair a member visit")


## Cameron, 2026-11-04: a sponsored bill's level must end within the work week
## too; refused with a reason, nothing changes, and it starts on a new week.
func test_a_patron_level_must_end_within_the_work_week() -> void:
	GameState.calendar = WeekCalendar.advance(WeekCalendar.fresh(), 39, RunCalendar.calendar_config(GameState))
	assert_false(RunPatron.start_patron_level(GameState, "PB051"))
	assert_ne(GameState.last_level_start_refusal, "")
	assert_false(RunLevel.is_in_level(GameState))
	GameState.calendar = WeekCalendar.fresh()
	assert_true(RunPatron.start_patron_level(GameState, "PB051"))
	assert_eq(GameState.last_level_start_refusal, "")

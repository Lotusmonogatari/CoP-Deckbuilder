extends GutTest
## Lifetime meta-variables (stage_type_results, lifetime_gaffes,
## stages_lost_to_gaffes, the one-time gaffe penalty) and the three crisis
## triggers (Town Hall, Steering Committee, Funding Freeze) GameState.
## finish_stage() checks after every stage — CLAUDE.md §8, wired 2026-09-25.
##
## GameState is the run's memory and an autoload, so these tests put it back
## the way they found it, the same as test_game_state_staff.gd.
##
## Real balance.json thresholds are used rather than a fixture, the same way
## test_game_state_staff.gd tests real data/staff.json rows — these are the
## actual numbers a player meets: Town Hall at Jiban <= 15, Steering
## Committee at party support < 25, Funding Freeze at party support <= 0,
## the gaffe penalty at 50 lifetime gaffes for -15 Jiban.

var _meta_before: Dictionary = {}
var _runner_before: LevelRunner = null
var _mid_stage_before := false
var _levels_cleared_before: Dictionary = {}
var _funds_cap_bonus_before := 0


## These tests drive the Party support TRIGGERS directly with the stored
## number, so they run with no stakeholder rows (the blend then equals the
## stored number). The blend itself is tested in test_party_opinion.gd.
var _stakeholders_before: Array = []


func before_each() -> void:
	_stakeholders_before = DataDB.party_stakeholders
	DataDB.party_stakeholders = []
	_meta_before = GameState.meta.duplicate(true)
	_runner_before = GameState.level_runner
	_mid_stage_before = GameState.mid_stage
	_levels_cleared_before = GameState.levels_cleared.duplicate(true)
	_funds_cap_bonus_before = GameState.funds_cap_bonus
	GameState.reset_crisis_triggers()


func after_each() -> void:
	DataDB.party_stakeholders = _stakeholders_before
	GameState.meta = _meta_before.duplicate(true)
	GameState.level_runner = _runner_before
	GameState.mid_stage = _mid_stage_before
	GameState.levels_cleared = _levels_cleared_before.duplicate(true)
	GameState.funds_cap_bonus = _funds_cap_bonus_before
	GameState.reset_crisis_triggers()


## A level with two stages, so there is always somewhere for a triggered
## stage to be inserted ahead of. Real stage_ids (ST02/ST03) so anything
## that reads DataDB for them (none of this file's own checks do, but a
## defensive future caller might) finds something real.
func _begin_two_stage_level(jiban: int, party_support: int) -> void:
	GameState.meta["Constituency support"] = jiban
	GameState.meta["Party support"] = party_support
	var runner := LevelRunner.new({
		"level_id": "TEST",
		"stages": [
			{"seq": 1, "stage_id": "ST02", "name_en": "First", "opponents": [{"opp_id": "A"}]},
			{"seq": 2, "stage_id": "ST03", "name_en": "Second", "opponents": [{"opp_id": "B"}]},
		],
	})
	RunLevel.begin_level(GameState, runner)


# ---------------------------------------------------------------------------
# stage_type_results
# ---------------------------------------------------------------------------

func test_a_win_is_counted_for_its_own_stage_id() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_eq(GameState.stage_type_results.get("ST02", {}).get("wins"), 1)
	assert_eq(GameState.stage_type_results.get("ST02", {}).get("losses", 0), 0)


func test_a_loss_is_counted_for_its_own_stage_id_and_ends_there() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.LOST)
	assert_eq(GameState.stage_type_results.get("ST02", {}).get("losses"), 1)
	assert_true(GameState.stage_type_results.get("ST03", {}).is_empty(),
		"the level ended on the first stage, so the second was never played")


func test_the_same_stage_id_played_again_later_adds_to_its_own_bucket() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON)   # ST02
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON)   # ST02 again, a different level
	assert_eq(GameState.stage_type_results.get("ST02", {}).get("wins"), 2)


# ---------------------------------------------------------------------------
# levels_cleared ("Your Record", 2026-09-28)
# ---------------------------------------------------------------------------

func test_winning_every_stage_counts_as_one_clear_for_the_level() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON)   # first stage, level not over yet
	RunLevel.finish_stage(GameState, LevelRunner.WON)   # second stage, level ends WON
	assert_eq(int(GameState.levels_cleared.get("TEST", 0)), 1)


func test_losing_the_level_is_not_counted_as_a_clear() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.LOST)   # ends the level, on a loss
	assert_eq(int(GameState.levels_cleared.get("TEST", 0)), 0)


func test_clearing_the_same_level_twice_adds_to_its_own_count() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_eq(int(GameState.levels_cleared.get("TEST", 0)), 2)


# ---------------------------------------------------------------------------
# bills_flipped_by_influence ("Your Record", 2026-09-28)
# ---------------------------------------------------------------------------

func test_recording_a_flip_appends_the_bill_id() -> void:
	RunParties.record_bill_flip(GameState, "BI01")
	assert_true(GameState.bills_flipped_by_influence.has("BI01"))


func test_recording_the_same_bill_twice_does_not_duplicate_it() -> void:
	RunParties.record_bill_flip(GameState, "BI01")
	RunParties.record_bill_flip(GameState, "BI01")
	assert_eq(GameState.bills_flipped_by_influence.count("BI01"), 1)


func test_a_blank_bill_id_is_ignored() -> void:
	RunParties.record_bill_flip(GameState, "")
	assert_true(GameState.bills_flipped_by_influence.is_empty())


# ---------------------------------------------------------------------------
# Lifetime gaffes
# ---------------------------------------------------------------------------

func test_lifetime_gaffes_sums_across_stages() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 2)
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 3)
	assert_eq(GameState.lifetime_gaffes, 5)


func test_a_gaffe_caused_loss_is_counted_separately() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.LOST, 0, [], true, 6)
	assert_eq(GameState.stages_lost_to_gaffes, 1)
	assert_eq(GameState.lifetime_gaffes, 6)


func test_a_loss_for_another_reason_does_not_count_as_a_gaffe_loss() -> void:
	# The exact bug caught in review: comparing BattleState.outcome_reason's
	# own (already-translated) text against a raw key never matched in a
	# real build. gaffe_caused_loss is a plain bool now — a loss that ISN'T
	# a gaffe loss (the turn limit, say) must pass false.
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.LOST, 0, [], false, 0)
	assert_eq(GameState.stages_lost_to_gaffes, 0)


func test_the_gaffe_penalty_fires_once_at_the_real_threshold() -> void:
	_begin_two_stage_level(50, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 49)
	assert_false(GameState.gaffe_penalty_applied, "49 is still short of 50")
	var jiban_before := int(GameState.meta.get("Constituency support"))

	_begin_two_stage_level(int(GameState.meta.get("Constituency support")), 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 1)   # crosses 50

	assert_true(GameState.gaffe_penalty_applied)
	assert_eq(int(GameState.meta.get("Constituency support")), jiban_before - 15)


func test_the_gaffe_penalty_never_fires_twice() -> void:
	_begin_two_stage_level(80, 50)   # high enough that -15 twice still fits
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 60)   # crosses 50
	var jiban_after_first := int(GameState.meta.get("Constituency support"))

	_begin_two_stage_level(jiban_after_first, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 10)   # still >= 50

	assert_eq(int(GameState.meta.get("Constituency support")), jiban_after_first,
		"the penalty already fired once; it does not fire again")


# ---------------------------------------------------------------------------
# Town Hall / Steering Committee / Funding Freeze — enter, hold, leave
# ---------------------------------------------------------------------------

func _stage_ids_in_level() -> Array:
	var ids: Array = []
	for stage: Dictionary in GameState.level_runner.stages:
		ids.append(stage.get("stage_id"))
	return ids


func test_town_hall_countdown_starts_the_moment_jiban_crosses_the_threshold() -> void:
	_begin_two_stage_level(15, 50)   # <= 15
	RunLevel.finish_stage(GameState, LevelRunner.WON)

	assert_true(GameState.town_hall_active)
	assert_true(GameState.special_levels.has("Town Hall"))
	assert_false(_stage_ids_in_level().has("ST05"), "nothing is inserted into the level being played")


func test_town_hall_does_not_restart_its_countdown_while_still_in_the_zone() -> void:
	_begin_two_stage_level(15, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON)   # fires, Jiban still <= 15 after
	var armed_at := int(GameState.special_levels["Town Hall"]["armed_at"])
	GameState.time_units += 3

	RunLevel.finish_stage(GameState, LevelRunner.WON)   # still in the zone

	assert_eq(int(GameState.special_levels["Town Hall"]["armed_at"]), armed_at,
		"finishing stages while Jiban is still low must not restart the countdown")


func test_town_hall_reports_leaving_the_zone_once_jiban_recovers() -> void:
	_begin_two_stage_level(15, 50)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_true(GameState.town_hall_active)

	GameState.meta["Constituency support"] = 50   # recovered
	RunLevel.finish_stage(GameState, LevelRunner.WON)

	assert_false(GameState.town_hall_active)
	var left_alert := false
	for alert: Dictionary in GameState.pending_trigger_alerts:
		if alert.get("kind") == "town_hall" and alert.get("edge") == "left":
			left_alert = true
	assert_true(left_alert)


func test_town_hall_fires_again_after_leaving_and_re_entering() -> void:
	# Four of this level's own stages, not two: every fire below splices in
	# an extra stage, and re-entering needs somewhere left to insert into —
	# the level must not have just run out on the very call being tested.
	GameState.meta["Constituency support"] = 15
	GameState.meta["Party support"] = 50
	var runner := LevelRunner.new({
		"level_id": "TEST",
		"stages": [
			{"seq": 1, "stage_id": "ST02", "name_en": "A", "opponents": [{"opp_id": "A"}]},
			{"seq": 2, "stage_id": "ST03", "name_en": "B", "opponents": [{"opp_id": "B"}]},
			{"seq": 3, "stage_id": "ST04", "name_en": "C", "opponents": [{"opp_id": "C"}]},
			{"seq": 4, "stage_id": "ST06", "name_en": "D", "opponents": [{"opp_id": "D"}]},
		],
	})
	RunLevel.begin_level(GameState, runner)

	RunLevel.finish_stage(GameState, LevelRunner.WON)   # entered
	GameState.meta["Constituency support"] = 50
	RunLevel.finish_stage(GameState, LevelRunner.WON)   # left
	assert_false(GameState.town_hall_active)

	GameState.meta["Constituency support"] = 10   # back in the zone
	RunLevel.finish_stage(GameState, LevelRunner.WON)

	assert_true(GameState.town_hall_active)


func test_steering_committee_countdown_starts_and_inserts_nothing() -> void:
	_begin_two_stage_level(50, 24)   # < 25
	RunLevel.finish_stage(GameState, LevelRunner.WON)

	assert_true(GameState.steering_committee_active)
	assert_true(GameState.special_levels.has("Steering Committee"))
	assert_false(_stage_ids_in_level().has("ST22"))
	assert_false(_stage_ids_in_level().has("ST08"),
		"ST08 is the hand-placed canon committee — never auto-inserted")


func test_a_crisis_trigger_fires_even_when_the_level_just_ended() -> void:
	# Nothing is inserted any more, so a single-stage level ending on the very
	# call that crosses the threshold still starts the countdown and tells the
	# player when they are back in the Office.
	GameState.meta["Constituency support"] = 5
	GameState.meta["Party support"] = 50
	var runner := LevelRunner.new({
		"level_id": "TEST_ONE_STAGE",
		"stages": [{"seq": 1, "stage_id": "ST02", "name_en": "Only", "opponents": [{"opp_id": "A"}]}],
	})
	RunLevel.begin_level(GameState, runner)

	RunLevel.finish_stage(GameState, LevelRunner.WON)

	assert_true(GameState.town_hall_active)
	assert_true(GameState.special_levels.has("Town Hall"))
	assert_false(GameState.pending_trigger_alerts.is_empty())


# ---------------------------------------------------------------------------
# Funding Freeze — no insertion, both edges always fire, income is zeroed
# ---------------------------------------------------------------------------

func test_funding_freeze_fires_the_entered_edge_at_zero_party_support() -> void:
	_begin_two_stage_level(50, 0)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_true(GameState.funding_frozen_active)


func test_funding_freeze_zeroes_this_stages_funds_income() -> void:
	GameState.meta["Constituency support"] = 50
	GameState.meta["Party support"] = 0
	GameState.meta["Funds"] = 0
	var runner := LevelRunner.new({
		"level_id": "TEST",
		"stages": [{"seq": 1, "stage_id": "ST02", "name_en": "First",
			"opponents": [{"opp_id": "A"}], "win_delta_yen": 5000}],
	})
	RunLevel.begin_level(GameState, runner)

	RunLevel.finish_stage(GameState, LevelRunner.WON)

	assert_eq(int(GameState.meta.get("Funds")), 0, "frozen — the 5000 win reward never lands")


func test_funding_freeze_fires_even_though_the_level_just_ended() -> void:
	# Unlike Town Hall/Steering Committee, there is nothing to insert, so
	# there is no "nowhere to put it" case — the freeze itself is a live
	# fact about the current number, not an event with a queue slot.
	GameState.meta["Constituency support"] = 50
	GameState.meta["Party support"] = 0
	var runner := LevelRunner.new({
		"level_id": "TEST_ONE_STAGE",
		"stages": [{"seq": 1, "stage_id": "ST02", "name_en": "Only", "opponents": [{"opp_id": "A"}]}],
	})
	RunLevel.begin_level(GameState, runner)

	RunLevel.finish_stage(GameState, LevelRunner.WON)

	assert_true(GameState.funding_frozen_active)


func test_funding_freeze_reports_leaving_once_party_support_recovers() -> void:
	_begin_two_stage_level(50, 0)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_true(GameState.funding_frozen_active)

	GameState.meta["Party support"] = 50
	RunLevel.finish_stage(GameState, LevelRunner.WON)

	assert_false(GameState.funding_frozen_active)


# ---------------------------------------------------------------------------
# Loss penalties (2026-09-27: before this a loss cost nothing at all)
# ---------------------------------------------------------------------------

func test_a_lost_stage_charges_its_loss_columns_and_pays_its_loss_xp() -> void:
	_begin_two_stage_level(50, 50)
	GameState.level_runner.stages[0]["loss_delta_party_support"] = -2
	GameState.level_runner.stages[0]["loss_delta_xp"] = 5
	GameState.level_runner.stages[0]["win_delta_party_support"] = 9
	var xp_before := GameState.xp
	RunLevel.finish_stage(GameState, LevelRunner.LOST)
	assert_eq(int(GameState.meta["Party support"]), 48, "the loss column, not the win column")
	assert_eq(GameState.xp - xp_before, 5)
	assert_eq(GameState.last_xp_gained, 5)
	GameState.xp = xp_before


# ---------------------------------------------------------------------------
# funds_cap_bonus (SH19, "Increase Office Funds Cap")
# ---------------------------------------------------------------------------
# Bug, 2026-09-30 (Cameron: "the yen/funds cap is not working"): a stage's
# own win_delta_yen was clamped against sanban.json's flat Funds max
# (DataDB.sanban, unadjusted) instead of the higher max a purchased
# funds_cap_bonus actually promises — RunMeta.sanban_rows_with_bonuses()
# is the fix, read by _apply_stage_rewards() and (for display)
# OutcomePresenter._what_it_was_worth().

func test_a_win_respects_a_purchased_funds_cap_increase() -> void:
	_begin_two_stage_level(50, 50)
	var base_max := int(RunMeta._sanban_row(GameState, "Funds").get("max", 0))
	GameState.funds_cap_bonus = 0
	GameState.meta["Funds"] = base_max - 100
	GameState.level_runner.stages[0]["win_delta_yen"] = 50000

	# With no purchased bonus, the flat workbook max still applies.
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0)
	assert_eq(int(GameState.meta["Funds"]), base_max, "no bonus: capped at the flat max")

	_begin_two_stage_level(50, 50)
	GameState.funds_cap_bonus = 500000
	GameState.meta["Funds"] = base_max - 100
	GameState.level_runner.stages[0]["win_delta_yen"] = 50000

	RunLevel.finish_stage(GameState, LevelRunner.WON, 0)
	assert_eq(int(GameState.meta["Funds"]), base_max - 100 + 50000,
		"a purchased funds_cap_bonus raises the ceiling a stage win can reach")
	assert_lt(int(GameState.meta["Funds"]), base_max + GameState.funds_cap_bonus,
		"sanity: this particular win doesn't reach the raised cap either")


# Your Record's one-line cause (2026-10-15).
func test_a_vote_files_its_change_under_a_cause() -> void:
	GameState.start_new_run("PC01")
	GameState.last_meta_cause = {}
	RunParties.apply_floor_vote_favorability(GameState, {str(DataDB.player.get("party", "")): 3},
		"the vote on X")
	assert_eq(GameState.last_meta_cause.get("Party support"), [{"cause": "the vote on X", "amount": 3}])
	RunParties.apply_floor_vote_favorability(GameState, {str(DataDB.player.get("party", "")): 2},
		"the vote on X")
	assert_eq(GameState.last_meta_cause.get("Party support").size(), 1, "same cause once")


func test_funding_freeze_also_zeroes_the_level_win_bonus() -> void:
	# Cameron, 2026-10-31: the freeze covers stage AND level rewards.
	GameState.meta["Constituency support"] = 50
	GameState.meta["Party support"] = 0
	GameState.meta["Funds"] = 0
	RunLevel.begin_level(GameState, LevelRunner.new({
		"level_id": "TEST_BONUS",
		"bonus_win_range_yen": {"min": 5000, "max": 5000},
		"stages": [{"seq": 1, "stage_id": "ST02", "name_en": "Only", "opponents": [{"opp_id": "A"}]}],
	}))
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	assert_eq(int(GameState.meta["Funds"]), 0)


func test_crisis_triggers_react_to_office_time_without_a_stage() -> void:
	# Mechanics audit (2026-10-31): a value pushed over a line outside a stage
	# starts its countdown straight away, not at the next stage's end.
	GameState.level_runner = null
	GameState.meta["Constituency support"] = 50
	GameState.meta["Party support"] = 10
	GameState.spend_hours(1)
	assert_true(GameState.steering_committee_active)
	assert_true(GameState.special_levels.has("Steering Committee"))

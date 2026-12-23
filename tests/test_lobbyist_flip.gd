extends GutTest
## A lobbyist room that keeps playing after it is won (Cameron, 2026-12-19): the Stages tab's "Flip Vote At (% of bar)" number.
## Finish it with the bar at or above that share of its maximum and one vote comes round to the player. A gaffe-out still loses.
## The rules (LobbyistFlip), the battle engine, the stage result in GameState, the briefing flag and the level that uses it.
## Numbers come from the stage the test builds or from the workbook's own rows, never typed to match a particular stage.

var _saved: Dictionary = {}


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")


func after_each() -> void:
	DataDB.clear_runtime()
	GameState.load_save(_saved)
	DataDB.clear_runtime()


## A one-opponent room: threshold 25 of a 100 bar, so "75%" is easy to read.
func _flip_stage(flip_at: int = 75) -> Dictionary:
	var stage := TestFixtures.stage({"bar_max": 100, "win_threshold": 25, "player_start": 20, "opp_start": 10, "turn_limit": 3})
	if flip_at > 0:
		stage["flip_vote_pct"] = flip_at
	return stage


func _engine(flip_at: int = 75) -> BattleEngine:
	var engine := BattleEngine.new()
	assert_true(engine.setup(TestFixtures.battle_config({"stage": _flip_stage(flip_at)})), "setup: %s" % [engine.setup_problems])
	return engine


func _play_gain(engine: BattleEngine) -> void:
	if not engine.state.hand.has("GAIN3"):
		engine.state.hand.append("GAIN3")
	engine.play_card("GAIN3")


# --- the rules ---------------------------------------------------------------------------

func test_reached_compares_with_whole_numbers() -> void:
	assert_true(LobbyistFlip.reached(75, 100, 75))
	assert_false(LobbyistFlip.reached(74, 100, 75))
	assert_true(LobbyistFlip.reached(38, 50, 75), "a bar of 50 needs 37.5, so 38")
	assert_false(LobbyistFlip.reached(37, 50, 75))
	assert_false(LobbyistFlip.reached(100, 100, 0), "no percentage, no flip")
	assert_false(LobbyistFlip.reached(10, 0, 50), "no bar, no flip")


func test_the_largest_opposing_party_gives_up_the_vote() -> void:
	var positions := [
		{"party_id": "A", "votes_yes": 20, "votes_no": 2, "votes_abstain": 1},
		{"party_id": "B", "votes_yes": 3, "votes_no": 9, "votes_abstain": 2},
		{"party_id": "C", "votes_yes": 1, "votes_no": 4, "votes_abstain": 0},
	]
	assert_eq(LobbyistFlip.party_for_flip(positions, "Yes"), "B", "11 seats outside Yes, more than A's 3 or C's 4")
	assert_eq(LobbyistFlip.party_for_flip(positions, "No"), "A", "21 seats outside No")


func test_no_party_when_everyone_is_already_with_the_player() -> void:
	var positions := [{"party_id": "A", "votes_yes": 10, "votes_no": 0, "votes_abstain": 0}]
	assert_eq(LobbyistFlip.party_for_flip(positions, "Yes"), "")
	assert_eq(LobbyistFlip.party_for_flip([], "Yes"), "")


func test_the_lean_picks_the_bucket() -> void:
	assert_eq(LobbyistFlip.pick_for_lean(BillStance.OPPOSE), "No")
	assert_eq(LobbyistFlip.pick_for_lean(BillStance.SUPPORT), "Yes")
	assert_eq(LobbyistFlip.pick_for_lean(""), "Yes")


func test_a_stage_with_a_number_is_a_flip_stage() -> void:
	assert_true(LobbyistFlip.is_flip_stage({"flip_vote_pct": 75}))
	assert_false(LobbyistFlip.is_flip_stage({"flip_vote_pct": null}))
	assert_false(LobbyistFlip.is_flip_stage({}))


# --- the battle --------------------------------------------------------------------------

func test_reaching_the_threshold_does_not_end_a_flip_room() -> void:
	var engine := _engine()
	_play_gain(engine)
	_play_gain(engine)
	assert_gte(engine.state.bar.player, engine.state.bar.threshold, "the threshold is passed")
	assert_false(engine.state.is_over(), "but the meeting carries on")
	assert_true(engine.state.flip_threshold_met)
	assert_true(engine.can_finish_meeting())


func test_an_ordinary_room_still_ends_at_the_threshold() -> void:
	var engine := _engine(0)
	_play_gain(engine)
	_play_gain(engine)
	assert_true(engine.state.is_over())
	assert_eq(engine.state.outcome, "win")
	assert_false(engine.state.flip_earned)


func test_finishing_below_the_percentage_wins_without_a_flip() -> void:
	var engine := _engine()
	_play_gain(engine)
	_play_gain(engine)
	engine.finish_meeting()
	assert_eq(engine.state.outcome, "win")
	assert_lt(engine.state.bar.player * 100, 75 * engine.state.bar.maximum, "the bar is under 75%")
	assert_false(engine.state.flip_earned)


func test_finishing_at_the_percentage_flips_a_vote() -> void:
	var engine := _engine()
	_play_gain(engine)
	_play_gain(engine)
	engine.state.bar.player = int(ceil(0.75 * engine.state.bar.maximum))
	engine.finish_meeting()
	assert_eq(engine.state.outcome, "win")
	assert_true(engine.state.flip_earned)


func test_one_short_of_the_percentage_does_not_flip() -> void:
	var engine := _engine()
	_play_gain(engine)
	_play_gain(engine)
	engine.state.bar.player = int(ceil(0.75 * engine.state.bar.maximum)) - 1
	engine.finish_meeting()
	assert_eq(engine.state.outcome, "win")
	assert_false(engine.state.flip_earned)


func test_the_clock_running_out_finishes_a_won_room_as_a_win() -> void:
	var engine := _engine()
	_play_gain(engine)
	_play_gain(engine)
	for _turn in 6:
		if engine.state.is_over():
			break
		engine.end_turn()
	assert_true(engine.state.is_over())
	assert_eq(engine.state.outcome, "win", "the room was won, so the clock does not turn it into a loss")


func test_a_gaffe_out_loses_even_above_the_threshold() -> void:
	var engine := _engine()
	_play_gain(engine)
	_play_gain(engine)
	assert_true(engine.state.flip_threshold_met)
	engine.state.gaffe = engine.state.gaffe_limit - 1
	if not engine.state.hand.has("GAFFE2"):
		engine.state.hand.append("GAFFE2")
	engine.play_card("GAFFE2")
	assert_eq(engine.state.outcome, "loss")
	assert_false(engine.state.flip_earned)


func test_the_clock_without_the_threshold_is_still_the_usual_loss() -> void:
	var engine := _engine()
	for _turn in 6:
		if engine.state.is_over():
			break
		engine.end_turn()
	assert_eq(engine.state.outcome, "loss", "turn_limit_outcome is loss in the fixture rules")


func test_finish_meeting_does_nothing_before_the_room_is_won() -> void:
	var engine := _engine()
	assert_false(engine.can_finish_meeting())
	engine.finish_meeting()
	assert_false(engine.state.is_over())


# --- the data ----------------------------------------------------------------------------

func test_the_balance_lever_for_seats_exists() -> void:
	assert_gt(Levers.whole("lobbyist_flip_seats"), 0)


func _stage_row(stage_id: String) -> Dictionary:
	for row: Dictionary in DataDB.stages:
		if str(row.get("stage_id", "")) == stage_id:
			return row
	return {}


func test_every_flip_stage_is_a_combat_room_with_a_sane_percentage() -> void:
	var seen := 0
	for row: Dictionary in DataDB.stages:
		if not LobbyistFlip.is_flip_stage(row):
			continue
		seen += 1
		assert_eq(str(row.get("mode", "")), "Combat", "%s is a card battle" % row.get("stage_id"))
		var percent := int(row.get("flip_vote_pct"))
		assert_between(percent, 1, 100, "%s's percentage" % row.get("stage_id"))
	assert_gt(seen, 0, "at least one lobbyist room carries the number")


func test_a_level_that_uses_a_flip_room_says_so_in_its_briefing() -> void:
	var level_id := ""
	for level: Dictionary in DataDB.levels:
		for slot in range(1, 11):
			var stage_id := str(level.get("stage_%d" % slot, ""))
			if not stage_id.is_empty() and LobbyistFlip.is_flip_stage(_stage_row(stage_id)):
				level_id = str(level.get("level_id", ""))
	assert_ne(level_id, "", "some level carries a flip room")
	var expanded := BattleSetup.expand_level(DataDB.get_level(level_id))
	var view := LevelBriefing.build(expanded, "", DataDB.balance, {})
	var flagged := 0
	for room: Dictionary in view["rooms"]:
		if bool(room.get("flips_vote", false)):
			flagged += 1
	assert_gt(flagged, 0, "the briefing marks the room")


# --- the stage result --------------------------------------------------------------------

func _start_flip_level() -> String:
	for level: Dictionary in DataDB.levels:
		for slot in range(1, 11):
			var stage_id := str(level.get("stage_%d" % slot, ""))
			if not stage_id.is_empty() and LobbyistFlip.is_flip_stage(_stage_row(stage_id)):
				RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(level)))
				return str(level.get("level_id", ""))
	return ""


func test_the_flip_party_comes_from_the_levels_own_bill() -> void:
	var level_id := _start_flip_level()
	assert_ne(level_id, "")
	var party_id := RunParties.lobbyist_flip_party(GameState)
	assert_ne(party_id, "", "a bill with seats outside the player's pick has a party to take a vote from")
	var bill := RunStance.level_bill(GameState)
	var ids: Array = []
	for position: Dictionary in bill.get("positions", []):
		ids.append(str(position.get("party_id", "")))
	assert_true(ids.has(party_id))


func test_a_flip_adds_one_won_over_seat() -> void:
	_start_flip_level()
	var before := BillAssist.total(GameState.bill_assist, "won_over")
	RunParties._apply_lobbyist_flip(GameState)
	assert_eq(BillAssist.total(GameState.bill_assist, "won_over"), before + Levers.whole("lobbyist_flip_seats"))

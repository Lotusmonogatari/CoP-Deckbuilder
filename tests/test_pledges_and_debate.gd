extends GutTest
## Pledges and the campaign's debate (2026-12-26).


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false


func _on_day(date: String, cycle: String = "EC01") -> void:
	var from := RunCampaign.campaign_today(GameState)
	GameState.calendar["week"] = int(GameState.calendar["week"]) + ceili((WeekCalendar.parse_date(date) - from) / 7.0)
	GameState.selection_results = [{"cycle_id": cycle, "score": 65, "outcome": Selection.SMD, "strength": 5.0, "alignment": 50.0, "influence": 10.0}]


func test_the_party_names_a_bill_it_supports() -> void:
	_on_day("21.12.01")
	assert_eq(RunPledges.left(GameState), Levers.whole("pledges_by_player"))
	var named := RunPledges.unplaced(GameState)
	var bill := str(named["bill_id"])
	assert_eq(str(PartyAlignment._position_of(DataDB.floor_votes[bill], RunParties.own_party_id(GameState))["disposition"]), PartyAlignment.SUPPORTIVE)
	assert_eq(RunPledges.now(GameState).size(), 1, "one party pledge however often the page is opened")


func test_a_longer_bill_warms_more_and_two_is_the_most() -> void:
	assert_gt(Pledges.warmth(9), Pledges.warmth(4))
	_on_day("21.12.01")
	var area := str(RunStreet.areas(GameState)[2]["area_id"])
	var before := RunStreet.warmth(GameState, area)
	RunPledges.left(GameState)
	var party := str(RunPledges.unplaced(GameState)["bill_id"])
	var given := RunPledges.announce(GameState, party, area)
	assert_gt(given, 0)
	assert_eq(RunStreet.warmth(GameState, area), before + given)
	assert_eq(RunPledges.left(GameState), Levers.whole("pledges_by_player"), "the party's pledge does not use one of the player's")
	for bill: Dictionary in RunPledges.choices(GameState).slice(0, Levers.whole("pledges_by_player") + 1):
		RunPledges.announce(GameState, bill["bill_id"], area)
	assert_eq(RunPledges.now(GameState).size(), Levers.whole("pledges_by_player") + 1)
	assert_eq(RunPledges.announce(GameState, party, area), 0, "a pledge is made once")
	assert_eq(str(RunStreet.main_cause(GameState, area)["cause"]), RunStreet.CAUSE_PLEDGE)


func test_pledges_are_judged_when_the_next_campaign_opens() -> void:
	GameState.street["pledges"] = [{"bill_id": "BI01", "by": "party", "cycle": "EC01", "area": "", "warmth": 0, "status": "open"},
		{"bill_id": "BI02", "by": "player", "cycle": "EC01", "area": "", "warmth": 8, "status": "open"}]
	GameState.street["cycle"] = "EC01"
	GameState.statute_book.append({"bill_id": "BI01", "passed": true, "player_vote": "Yes", "yes": 60, "no": 41, "abstain": 0})
	_on_day("24.11.28", "EC02")
	assert_true(RunStreet.campaigning(GameState))
	RunStreet.momentum(GameState)
	RunPledges.left(GameState)
	assert_eq(RunStreet.extra_momentum(GameState), Levers.whole("pledge_kept_momentum") - Levers.whole("pledge_broken_momentum"))
	var news := RunPledges.take_news(GameState)
	assert_eq(news["kept"], ["BI01"])
	assert_eq(news["broken"], ["BI02"])
	assert_true(RunPledges.take_news(GameState).is_empty(), "told once")
	assert_eq(str(RunDebate.material(GameState)["kind"]), "pledge", "and the rival remembers it")


func test_the_debate_waits_for_the_middle_of_the_campaign() -> void:
	var cycle := ElectionCycle.normalized(DataDB.election_cycles)[0] as Dictionary
	assert_gt(RunDebate.first_day(cycle), int(cycle["open"]))
	assert_lt(RunDebate.first_day(cycle), int(cycle["day"]) - 1)
	_on_day("21.11.30")
	GameState.calendar["day"] = GameState.calendar.get("day", 0)
	if RunCampaign.campaign_today(GameState) < RunDebate.first_day(cycle):
		assert_false(RunDebate.is_on(GameState))
	_on_day("21.12.06")
	assert_eq(RunDebate.is_on(GameState), RunCampaign.campaign_today(GameState) >= RunDebate.first_day(cycle) and RunCampaign.campaign_today(GameState) < int(cycle["day"]))


func _open_debate() -> Dictionary:
	_on_day("21.12.06")
	assert_true(RunDebate.is_on(GameState))
	return RunDebate.level(GameState)


func test_the_strongest_rival_sits_across_the_table() -> void:
	var level := _open_debate()
	var runner := LevelRunner.new(BattleSetup.expand_level(level))
	assert_true(runner.is_valid(), str(runner.problems()))
	var rival := runner.current_stage()["opponents"][0] as Dictionary
	assert_eq(str(rival["opp_id"]), RunDebate.strongest(GameState))
	assert_eq(DataDB.get_opponent(rival["opp_id"])["name"], rival["name"])
	assert_ne(rival["opening_line"], "")
	assert_ne(str(OpponentCues.for_move(rival, "attack", "ST06", 2)["text"]), "", "and has something to say after that")


func test_the_moderators_suit_pays_and_ignoring_it_raises_the_line() -> void:
	var level := _open_debate()
	var stage := LevelRunner.new(BattleSetup.expand_level(level)).current_stage()
	stage["threshold_rise_min"] = 0
	stage["threshold_rise_max"] = 0
	var config := BattleSetup.for_playtest_stage(stage)
	config["seed"] = 5
	var engine := BattleEngine.new()
	assert_true(engine.setup(config))
	var suit := engine.moderator_suit()
	assert_ne(suit, "")
	assert_string_contains(engine.turn_caption(), suit)
	# The moderator only names a suit the deck holds, but its only card may ask for a discard (which one depends on the run's seed).
	var id := ""
	for card: String in GameState.deck:
		if str(DataDB.get_card(card)["suit"]) == suit and (id.is_empty() or engine.discard_required(DataDB.get_card(card)) == 0):
			id = card
	var spare: Array = GameState.deck.filter(func(card: String) -> bool: return card != id).slice(0, engine.discard_required(DataDB.get_card(id)))
	var hand: Array[String] = [id, id]
	hand.append_array(spare)
	engine.state.hand = hand
	engine.state.energy = 20
	var first := int(engine.preview(DataDB.get_card(id))["self_plus"])
	assert_eq(int(engine.play_card(id, spare)["moderator_bonus"]), Levers.whole("debate_suit_bonus"))
	assert_eq(int(engine.preview(DataDB.get_card(id))["self_plus"]), first - Levers.whole("debate_suit_bonus"), "once a turn")
	engine.state.bar.player = 95
	var line := engine.state.bar.threshold
	assert_false(bool(engine.end_turn()["moderator_ignored"]))
	assert_eq(engine.state.bar.threshold, line)
	engine.state.bar.player = 95
	assert_true(bool(engine.end_turn()["moderator_ignored"]))
	assert_eq(engine.state.bar.threshold, line + Levers.whole("debate_ignored_rise"))


func test_the_result_moves_momentum_and_a_big_win_costs_the_rival() -> void:
	assert_eq(DebateScore.momentum(true, Levers.whole("debate_big_margin"), 0), 3)
	assert_eq(DebateScore.momentum(true, 0, 0), 1)
	assert_eq(DebateScore.momentum(false, -1, 0), -1, "a loss at the very end costs least")
	assert_eq(DebateScore.momentum(false, -1, Levers.whole("debate_turns") - 1), -3)
	var level := _open_debate()
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(level)))
	var rival := str(GameState.street["debate"]["rival"])
	RunRivals.ensure(GameState)
	GameState.rivals["strength"][rival] = float(RunRivals.row(rival)["usual"])
	var before := RunStreet.momentum(GameState)
	RunDebate.note_close(GameState, Levers.whole("debate_big_margin"), 0)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	RunLevel.end_level(GameState)
	assert_eq(RunStreet.momentum(GameState), before + 3)
	assert_almost_eq(float(GameState.rivals["strength"][rival]), float(RunRivals.row(rival)["usual"]) - Levers.num("debate_rival_loss"), 0.01)
	assert_false(RunDebate.is_on(GameState), "one debate a campaign")
	assert_true(bool(RunDebate.take_result(GameState)["big"]))


func test_an_empty_chair_costs_momentum_only_when_the_player_was_invited() -> void:
	_open_debate()
	var cycle := ElectionCycle.normalized(DataDB.election_cycles)[0] as Dictionary
	var night := int(cycle["day"])
	assert_eq(int(RunStreet.count(GameState, cycle, night)["no_show"]), 0, "nobody told the player")
	GameState.street["debate"]["told"] = true
	assert_eq(int(RunStreet.count(GameState, cycle)["no_show"]), 0, "there is still time to go")
	assert_eq(int(RunStreet.count(GameState, cycle, night)["no_show"]), -Levers.whole("debate_no_show_momentum"))
	GameState.street["debate"]["held"] = true
	assert_eq(int(RunStreet.count(GameState, cycle, night)["no_show"]), 0, "and somebody who went pays nothing for it")

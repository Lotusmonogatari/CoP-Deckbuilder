extends GutTest
## Last Call, the freeze and The Host Remembers (2026-12-26).


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false


func _on_day(date: String) -> void:
	GameState.calendar["week"] = 0
	var from := RunCampaign.campaign_today(GameState)
	GameState.calendar["week"] = floori((WeekCalendar.parse_date(date) - from) / 7.0) + 1
	GameState.selection_results = [{"cycle_id": "EC01", "score": 65, "outcome": Selection.SMD, "strength": 5.0, "alignment": 50.0, "influence": 10.0}]


func _law(bill: String, vote: String = "Yes", day: int = 10) -> Dictionary:
	return {"bill_id": bill, "passed": true, "yes": 60, "no": 41, "abstain": 0, "player_vote": vote, "enacted_day": day, "enacted_at": 0}


func _effect(bill: String, org: String, delta: int) -> Dictionary:
	return {"bill_id": bill, "outcome": "Passed", "timing": "Once", "effects": [{"target": org, "delta": delta}]}


func test_a_host_recalls_the_three_laws_that_mattered_most() -> void:
	var effects := [_effect("A", "X", 1), _effect("B", "X", -4), _effect("C", "X", 3), _effect("D", "X", 2), _effect("E", "Y", 9)]
	var book := [_law("A"), _law("B"), _law("C"), _law("D"), _law("E")]
	var record := HostMemory.recall("X", book, effects, [], [])
	assert_eq(record["laws"].map(func(l: Dictionary) -> String: return l["bill_id"]), ["B", "C", "D"])
	assert_eq(int(record["start"]), Levers.whole("hall_support_per_law"))
	assert_false(record["hostile"])
	book[2]["player_vote"] = "No"
	assert_eq(HostMemory.recall("X", book, effects, [], [])["laws"].map(func(l: Dictionary) -> String: return l["bill_id"]), ["B", "D", "A"], "only laws the player backed")
	assert_eq(HostMemory.recall("X", book, effects, [], ["B"])["laws"].size(), 2, "a law already had out is not raised again")


func test_a_last_call_law_counts_double_and_the_most_holds() -> void:
	var effects := [_effect("A", "X", 1), _effect("B", "X", 4), _effect("C", "X", 3)]
	assert_eq(int(HostMemory.recall("X", [_law("A")], effects, ["A"], [])["start"]), Levers.whole("hall_support_per_law") * 2)
	assert_eq(int(HostMemory.recall("X", [_law("A"), _law("B"), _law("C")], effects, ["A", "B"], [])["start"]), Levers.whole("hall_support_most"))


func test_only_three_disliked_laws_make_a_hall_hostile() -> void:
	var effects := [_effect("A", "X", -1), _effect("B", "X", -4), _effect("C", "X", -3)]
	assert_false(HostMemory.recall("X", [_law("A"), _law("B")], effects, [], [])["hostile"])
	assert_true(HostMemory.recall("X", [_law("A"), _law("B"), _law("C")], effects, [], [])["hostile"])
	assert_eq(HostMemory.harder([["attack", 1, 6], ["block", 0, 2], ["gain", 0, 0]], 1), [["attack", 2, 7], ["block", 0, 2], ["gain", 0, 0]])


func test_invitations_come_lapse_and_stop_for_the_campaign() -> void:
	RunHall.tick(GameState)
	assert_eq(RunHall.invitation(GameState), "")
	GameState.calendar["week"] = int(GameState.calendar["week"]) + ceili(Levers.whole("hall_first_after_days") / 7.0)
	RunHall.tick(GameState)
	var host := RunHall.invitation(GameState)
	assert_true(RunHall.hosts().has(host))
	GameState.calendar["week"] = int(GameState.calendar["week"]) + ceili(Levers.whole("hall_open_days") / 7.0) + 1
	RunHall.tick(GameState)
	assert_eq(RunHall.invitation(GameState), "", "an invitation lapses")
	_on_day("21.12.01")
	RunHall.tick(GameState)
	assert_eq(RunHall.invitation(GameState), "", "none during the campaign")


func test_a_hall_is_a_short_town_hall_that_warms_an_area() -> void:
	GameState.street["hall"] = {"host": "BO09", "until": 99999, "next": 99999}
	var level := RunHall.level(GameState)
	var runner := LevelRunner.new(BattleSetup.expand_level(level))
	assert_true(runner.is_valid(), str(runner.problems()))
	var stage := runner.current_stage()
	assert_eq(int(stage["turn_limit"]), Levers.whole("hall_turns"))
	assert_eq(int(stage["player_start"]), Levers.whole("hall_player_start"))
	RunLevel.begin_level(GameState, runner)
	var area := RunHall.home_area(GameState, "BO09")
	var before := RunStreet.warmth(GameState, area)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	RunLevel.end_level(GameState)
	assert_eq(RunStreet.warmth(GameState, area), before + Levers.num("hall_area_warmth"))
	assert_eq(RunHall.invitation(GameState), "")
	assert_true(bool(RunHall.take_result(GameState)["won"]))
	_on_day("21.12.01")
	RunStreet.count(GameState, ElectionCycle.cycle_ahead(RunCampaign.campaign_today(GameState), DataDB.election_cycles))
	assert_eq(str(RunStreet.main_cause(GameState, area)["cause"]), RunStreet.CAUSE_HALL)


func test_a_hostile_hall_pays_more_and_is_answered_by_a_win() -> void:
	var host := {"host": "BO09", "start": -9, "hostile": true, "bills": ["BI01"]}
	var plain := BattleSetup.build_stage_for_slot("LV61", RunHall.STAGE, 1)
	var hard := plain.duplicate(true)
	RunHall.dress(hard, host)
	assert_eq(int(hard["win_delta_yen"]), roundi(int(plain["win_delta_yen"]) * Levers.num("hall_hostile_pay_percent") / 100.0))
	assert_eq(int(hard["player_start"]), Levers.whole("hall_player_start") - 9)
	RunHall.on_end(GameState, {"hall": host}, true)
	assert_eq(GameState.street["hall"]["answered"]["BO09"], ["BI01"])


func test_last_call_lists_bills_and_takes_three() -> void:
	assert_false(RunLastCall.season(GameState))
	_on_day("21.10.20")
	assert_true(RunLastCall.season(GameState))
	var bills := RunLastCall.bills(GameState)
	assert_gt(bills.size(), Levers.whole("last_call_bills"))
	for bill: Dictionary in bills.slice(0, Levers.whole("last_call_bills") + 1):
		RunLastCall.toggle(GameState, bill["bill_id"])
	assert_eq(RunLastCall.picks(GameState).size(), Levers.whole("last_call_bills"))
	assert_ne(RunLastCall.pick_refusal(GameState, bills[-1]["bill_id"]), "")
	RunLastCall.on_law(GameState, {"bill_id": bills[0]["bill_id"], "passed": true})
	RunLastCall.on_law(GameState, {"bill_id": bills[-1]["bill_id"], "passed": true})
	assert_eq(RunLastCall.double_bills(GameState), [bills[0]["bill_id"]], "only a pushed bill")
	assert_false(RunLastCall.warning_due(GameState))
	_on_day("21.11.20")
	assert_true(RunLastCall.warning_due(GameState))
	RunLastCall.warned(GameState)
	assert_false(RunLastCall.warning_due(GameState))


func _bill_level() -> Dictionary:
	for level: Dictionary in DataDB.levels:
		if RunLastCall.is_bill_level(level) and RunLastCall.rooms_of(level) >= 5 and Offices.normalize(level.get("location")) == Offices.CAPITOL and not RunTrips.is_abroad(GameState):
			return level
	return {}


func test_the_campaign_closes_the_assembly_to_bills_only() -> void:
	_on_day("21.12.01")
	assert_true(RunStreet.campaigning(GameState))
	assert_eq(RunCalendar.level_calendar_refusal(GameState, _bill_level()), Text.say("lastcall.refuse_frozen"))
	for level: Dictionary in DataDB.levels:
		if not RunLastCall.is_bill_level(level):
			assert_ne(RunCalendar.level_calendar_refusal(GameState, level), Text.say("lastcall.refuse_frozen"))
			break


func test_a_level_caught_by_the_campaign_waits_and_keeps_half_its_rooms() -> void:
	_on_day("21.11.20")
	var level := _bill_level()
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(level)))
	for i in 3:
		GameState.level_runner.finish_stage(LevelRunner.WON)
	assert_false(RunLastCall.set_aside_if_due(GameState), "the campaign has not opened yet")
	_on_day("21.12.01")
	assert_true(RunLastCall.set_aside_if_due(GameState))
	assert_false(RunLevel.is_in_level(GameState))
	assert_false(StatuteBook.has_bill(GameState.statute_book, str(DataDB.get_floor_vote(level["level_id"])["bill_id"])), "no vote was held")
	assert_eq(RunLastCall.resume_refusal(GameState, level["level_id"]), Text.say("lastcall.refuse_frozen"))
	# Through a save and back, then after the election.
	GameState.street = JSON.parse_string(JSON.stringify(GameState.street))
	_on_day("21.12.20")
	GameState.office_location = Offices.CAPITOL
	GameState.calendar["phase"] = "work"
	GameState.calendar["hours"] = 0
	assert_eq(RunLastCall.resume_refusal(GameState, level["level_id"]), "")
	assert_false(RunCalendar.levels_on_offer(GameState).any(func(l: Dictionary) -> bool: return l["level_id"] == level["level_id"]), "it is not offered twice")
	assert_true(RunLastCall.resume(GameState, level["level_id"]))
	assert_eq(GameState.level_runner.index, 2)
	assert_eq(GameState.level_runner.results.size(), 2)
	assert_true(RunLastCall.aside(GameState).is_empty())
	RunLevel.abandon_level(GameState)

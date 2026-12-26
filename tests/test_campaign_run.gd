extends GutTest
## P20 phase D (2026-11-26, Cameron): selection, polls, Election Day and the end of the run, and a scripted run from the opening of Parliament to
## Sengoku no Hi of the first cycle (21.12.12) that plays the campaign the way a player would and prints how it ended.


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.DISTRICT
	GameState.meta["Funds"] = 5000000


func after_each() -> void:
	GameState.office_location = Offices.CAPITOL


func _cycles() -> Array:
	return ElectionCycle.normalized(DataDB.election_cycles)


func _go_to_day(day: int) -> void:
	for week in range(1, 700):
		for phase: String in ["work", "weekend"]:
			for hours in [0, 8, 16, 24, 32]:
				GameState.calendar = {"week": week, "phase": phase, "hours": hours}
				if RunCampaign.campaign_today(GameState) == day:
					return
	fail_test("no calendar state reaches day %d" % day)


func test_the_selection_card_is_owed_from_campaign_open_for_a_cycle_the_player_runs() -> void:
	var first: Dictionary = _cycles()[0]
	assert_eq(ElectionCycle.selection_owed(int(first["open"]) - 1, DataDB.election_cycles, []), {})
	assert_eq(str(ElectionCycle.selection_owed(int(first["open"]), DataDB.election_cycles, [])["id"]), "EC01")
	assert_eq(str(ElectionCycle.selection_owed(int(first["day"]), DataDB.election_cycles, [])["id"]), "EC01", "still owed on Election Day")
	assert_eq(str(ElectionCycle.selection_owed(int(first["open"]), DataDB.election_cycles, ["EC01"]).get("id", "")), "", "once given it is not owed again")
	var third: Dictionary = _cycles()[2]
	assert_eq(ElectionCycle.selection_owed(int(third["open"]), DataDB.election_cycles, ["EC01", "EC02"]), {}, "no card in the cycle the player does not run in")


func test_election_owed_lists_each_election_day_once() -> void:
	var first: Dictionary = _cycles()[0]
	assert_eq(ElectionCycle.election_owed(int(first["day"]) - 1, DataDB.election_cycles, []), {})
	assert_eq(str(ElectionCycle.election_owed(int(first["day"]), DataDB.election_cycles, [])["id"]), "EC01")
	assert_eq(str(ElectionCycle.election_owed(int(first["day"]) + 1100, DataDB.election_cycles, ["EC01"])["id"]), "EC02")


func test_the_election_outcome_seats_a_player_ahead_and_records_the_cycle() -> void:
	var rivals: Array = [{"id": "RV01", "strength": 60.0, "last": 0.0}]
	var record := ElectionOutcome.resolve("EC01", {"outcome": Selection.SMD}, 61.0, 0, rivals)
	assert_true(bool(record["seated"]))
	assert_eq(str(record["cycle_id"]), "EC01")
	assert_false(bool(ElectionOutcome.resolve("EC01", {"outcome": Selection.NOT_SELECTED}, 5.0, 0, rivals)["seated"]))


func test_not_selected_closes_the_office_sends_the_staff_home_and_ends_the_run_on_election_day() -> void:
	var cycle: Dictionary = _cycles()[0]
	RunPurchases.open_venue(GameState, "VN10")
	GameState.campaign_staff_hired = [CampaignStaff.hire(DataDB.campaign_staff[0])]
	_go_to_day(int(cycle["open"]))
	GameState.election_strength = 0.0
	GameState.meta["Party support"] = 0
	GameState.booster_standing["BO32"] = 0
	var due := RunCampaign.selection_due(GameState)
	assert_eq(str(due["id"]), "EC01")
	var result := RunCampaign.take_selection(GameState, due)
	assert_eq(str(result["outcome"]), Selection.NOT_SELECTED)
	assert_eq(RunCampaign.campaign_locked(GameState), "not_selected")
	assert_eq(GameState.campaign_staff_hired.size(), 0, "the staff have gone home")
	assert_ne(RunCampaign.campaign_refusal(GameState, CampaignOffice.FUNDRAISE), "")
	assert_eq(RunCampaign.selection_due(GameState), {}, "the card is shown once")
	_go_to_day(int(cycle["day"]))
	var election := RunCampaign.election_due(GameState)
	assert_eq(str(election["kind"]), "not_selected")
	GameState.end_run()
	assert_true(GameState.awaiting_new_game, "the run is over")


func test_a_selected_player_is_seated_and_the_election_is_settled_once() -> void:
	var cycle: Dictionary = _cycles()[0]
	RunPurchases.open_venue(GameState, "VN10")
	_go_to_day(int(cycle["open"]))
	GameState.election_strength = 100.0
	GameState.meta["Party support"] = 100
	GameState.booster_standing["BO32"] = 100
	var result := RunCampaign.take_selection(GameState, RunCampaign.selection_due(GameState))
	assert_ne(str(result["outcome"]), Selection.NOT_SELECTED)
	_go_to_day(int(cycle["day"]))
	var due := RunCampaign.election_due(GameState)
	assert_eq(str(due["kind"]), "candidate")
	var record := RunCampaign.settle_election(GameState, due)
	assert_true(bool(record["seated"]))
	assert_eq(RunCampaign.election_due(GameState), {}, "settled once")


func test_the_cycle_the_player_does_not_run_in_ends_the_run_on_its_election_day() -> void:
	var third: Dictionary = _cycles()[2]
	GameState.election_results = [{"cycle_id": "EC01"}, {"cycle_id": "EC02"}]
	GameState.selection_results = [{"cycle_id": "EC01", "outcome": "smd"}, {"cycle_id": "EC02", "outcome": "smd"}]
	_go_to_day(int(third["day"]))
	assert_eq(str(RunCampaign.election_due(GameState)["kind"]), "stepped_aside")
	assert_eq(RunCampaign.selection_due(GameState), {}, "no selection card")
	assert_false(RunCampaign.poll_due(GameState), "no polls")
	assert_eq(RunCampaign.campaign_banner_due(GameState), {}, "no banners; the scene DS25 stands in for them")


func test_the_office_is_open_to_build_until_the_banners_of_a_cycle_the_player_does_not_run_in() -> void:
	var third: Dictionary = _cycles()[2]
	_go_to_day(int(third["banners"]) - 7)
	assert_eq(RunCampaign.campaign_locked(GameState), "", "the building phase before it is not locked")
	_go_to_day(int(third["banners"]) + 1)
	assert_eq(RunCampaign.campaign_locked(GameState), "stepped_aside")


func test_ds25_stepping_aside_is_a_mandatory_scene_on_the_banners_date() -> void:
	var scene := RunScenes.decision_scene_of(GameState, "EV134")
	assert_eq(str(scene["scene_id"]), "DS25")
	assert_eq(str(scene["opens"]), "27.10.11")
	assert_eq(int(_cycles()[2]["banners"]), WeekCalendar.parse_date("27.10.11"))


func test_polls_come_every_four_weeks_while_building_then_every_two_and_a_final_one() -> void:
	var cycle: Dictionary = _cycles()[0]
	RunPurchases.open_venue(GameState, "VN10")
	var opened := RunCampaign.campaign_office_day(GameState)
	assert_gte(opened, 0)
	var seen: Array[int] = []
	for day in range(opened, int(cycle["day"]) + 1):
		if CampaignPolls.due(day, seen[seen.size() - 1] if not seen.is_empty() else -1, opened, DataDB.election_cycles):
			seen.append(day)
	assert_gt(seen.size(), 10, "a poll about every month and then every fortnight")
	assert_eq(seen[seen.size() - 1], CampaignPolls.final_poll_day(int(cycle["day"])), "the last is the final poll")
	for i in range(1, seen.size() - 1):
		var gap := seen[i] - seen[i - 1]
		assert_true(gap == 14 or gap == 28, "gaps are two or four weeks (%d)" % gap)


func test_a_poll_is_kept_and_says_where_the_strength_moved() -> void:
	RunPurchases.open_venue(GameState, "VN10")
	var cycle: Dictionary = _cycles()[0]
	_go_to_day(int(cycle["banners"]) - 30)
	GameState.election_strength = 40.0
	var first := RunCampaign.take_poll(GameState)
	assert_eq(first["previous_mid"], -1.0)
	assert_true(float(first["low"]) <= 40.0 and float(first["high"]) >= 40.0, "the true strength is inside the range")
	GameState.campaign_capital = 800
	var second := RunCampaign.take_poll(GameState)
	assert_eq(GameState.campaign_polls.size(), 2)
	assert_ne(str(second["up"]), "", "the capital that was added is named as what rose")


func test_the_new_state_survives_a_save() -> void:
	GameState.selection_results = [{"cycle_id": "EC01", "score": 61, "outcome": "smd"}]
	GameState.campaign_polls = [{"date": 5, "low": 40, "high": 52}]
	GameState.campaign_last_poll = 5
	GameState.campaign_office_opened_on = 3
	GameState.election_results = [{"cycle_id": "EC01", "kind": "seated", "seated": true}]
	var data := GameState.to_save()
	GameState.start_new_run("PC01")
	assert_eq(GameState.selection_results, [])
	GameState.load_save(data)
	assert_eq(str(RunCampaign.selection_of(GameState, "EC01")["outcome"]), "smd")
	assert_eq(GameState.campaign_last_poll, 5)
	assert_eq(GameState.campaign_office_opened_on, 3)
	assert_eq(GameState.election_results.size(), 1)


## The scripted run: from Monday 18.10.15 to the day after Sengoku no Hi 21.12.12, a player who opens the office on 18.11.01, hires the three
## office staff, takes campaign actions every week and plays the cards the way the Office would. `strong` also holds Party support, standing with
## the committee, awareness and Constituency support high each week (what a player who wins rooms would have). Returns what happened.
func _scripted_run(strong: bool) -> Dictionary:
	var cycle: Dictionary = _cycles()[0]
	var polls := 0
	var selection := {}
	var election := {}
	GameState.dated_events_done = ["EV47"]
	var guard := 0
	while RunCampaign.campaign_today(GameState) <= int(cycle["day"]) + 1 and guard < 400:
		guard += 1
		var today := RunCampaign.campaign_today(GameState)
		if today >= WeekCalendar.parse_date("18.11.01"):
			RunPurchases.open_venue(GameState, "VN10")
		if strong:
			GameState.meta["Party support"] = 90
			GameState.meta["Constituency support"] = 75
			GameState.booster_standing["BO32"] = 80
			GameState.awareness["district"] = 70
			GameState.awareness["national"] = 60
		else:
			GameState.meta["Party support"] = 70
		var owed := RunCampaign.selection_due(GameState)
		if not owed.is_empty():
			selection = RunCampaign.take_selection(GameState, owed)
		var election_due := RunCampaign.election_due(GameState)
		if not election_due.is_empty() and str(election_due["kind"]) == "candidate":
			election = RunCampaign.settle_election(GameState, election_due)
		if RunCampaign.poll_due(GameState):
			RunCampaign.take_poll(GameState)
			polls += 1
		if RunCampaign.campaign_office_open(GameState) and RunCampaign.campaign_locked(GameState).is_empty() and not RunLevel.is_in_level(GameState):
			GameState.xp = 3000
			GameState.meta["Funds"] = 5000000
			for id: String in ["CS01", "CS03", "CS05"]:
				if RunCampaign.campaign_member(GameState, id).is_empty() and RunCampaign.campaign_hire_refusal(GameState, id).is_empty():
					RunCampaign.campaign_hire(GameState, id)
				elif RunCampaign.campaign_member(GameState, id).is_empty() and GameState.campaign_fund < 300000:
					RunCampaign.campaign_donate(GameState, 100000)
			for step in 4:
				if GameState.campaign_fund < 600000:
					RunCampaign.campaign_donate(GameState, 100000)
				var done := RunCampaign.campaign_act(GameState, CampaignOffice.FUNDRAISE)
				if not bool(done["ok"]):
					done = RunCampaign.campaign_act(GameState, CampaignOffice.MAILINGS)
				if not bool(done["ok"]):
					break
		GameState.go_home()
	return {"guard": guard, "polls": polls, "selection": selection, "election": election, "strength": GameState.election_strength}


func _describe(label: String, run: Dictionary) -> void:
	var selection: Dictionary = run["selection"]
	print("SCRIPTED RUN (%s): polls %d, strength %d, alignment %d, score %d, outcome %s, seated %s" % [label, int(run["polls"]), roundi(float(run["strength"])),
		roundi(float(selection.get("alignment", 0))), int(selection.get("score", 0)), str(selection.get("outcome", "")), str((run["election"] as Dictionary).get("seated", false))])


func test_a_steady_scripted_run_reaches_sengoku_no_hi() -> void:
	var run := _scripted_run(false)
	assert_lt(int(run["guard"]), 400, "the run reached the end of the first cycle")
	assert_gt(int(run["polls"]), 10, "polls came all through")
	assert_false((run["selection"] as Dictionary).is_empty(), "the selection card came on or after Campaign Open")
	_describe("steady", run)


func test_a_strong_scripted_run_is_selected_and_counted() -> void:
	var run := _scripted_run(true)
	_describe("strong", run)
	assert_ne(str((run["selection"] as Dictionary).get("outcome", "")), Selection.NOT_SELECTED, "a player with strong standing is selected")
	# The seat is no longer given (The Count, 2026-12-26): it follows the player's place among the six.
	var election: Dictionary = run["election"]
	assert_eq(str(election["seat"]) == ElectionOutcome.DISTRICT, int(election["place"]) == 1, "the district goes to first place only")

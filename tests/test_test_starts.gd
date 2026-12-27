extends GutTest
## Test starts (Cameron, 2026-12-26): every row of data/test_starts.json opens a run on its date, with its numbers, for every protagonist.

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()


func after_each() -> void:
	GameState.load_save(_saved)


func test_every_start_opens_on_its_date_with_its_numbers() -> void:
	assert_false(RunTestStart.rows().is_empty(), "there are test starts")
	for start: Dictionary in RunTestStart.rows():
		for protagonist: Dictionary in DataDB.protagonists:
			var who := "%s as %s" % [start["id"], protagonist["player_id"]]
			GameState.start_new_run(str(protagonist["player_id"]))
			assert_true(RunTestStart.apply(GameState, start), who)
			assert_eq(RunCampaign.campaign_today(GameState), WeekCalendar.parse_date(str(start["date"])), who + ": the date")
			assert_eq(GameState.election_strength, float(start["strength"]), who + ": strength")
			assert_eq(GameState.statute_book.size(), int(start["votes"]), who + ": votes")
			for name: String in (start["meta"] as Dictionary).keys():
				assert_eq(int(GameState.meta[name]), int(start["meta"][name]), "%s: %s" % [who, name])
			for staff_id: String in (start["campaign_staff"] as Dictionary).keys():
				assert_eq(int(RunCampaign.campaign_member(GameState, staff_id).get("tier", -1)), int(start["campaign_staff"][staff_id]), "%s: %s's tier" % [who, staff_id])
			for item_id: String in (start["items"] as Dictionary).keys():
				assert_false(DataDB.get_shop_item(item_id).is_empty(), item_id + " is in the Shop tab")


## The committee is waiting, nothing from the skipped years is, and each start leads where its name says.
func test_the_morning_of_campaign_open_waits_for_the_player() -> void:
	var outcomes := {"behind": Selection.LIST, "close": Selection.SMD, "ahead": Selection.SMD_SAFETY_NET}
	for start: Dictionary in RunTestStart.rows():
		if str(ElectionCycle.phase_on(WeekCalendar.parse_date(str(start["date"])), DataDB.election_cycles)["phase"]) != ElectionCycle.CAMPAIGN:
			continue   # a start after the election (the next test)
		for protagonist: Dictionary in DataDB.protagonists:
			GameState.start_new_run(str(protagonist["player_id"]))
			RunTestStart.apply(GameState, start)
			var who := "%s as %s" % [start["id"], protagonist["player_id"]]
			assert_eq(str(GameState.election_phase()["phase"]), ElectionCycle.CAMPAIGN, who)
			assert_true(RunCampaign.campaign_office_open(GameState), who + ": the Campaign Office is open")
			var due := RunScenes.due_dated_event(GameState)
			var on := str(RunScenes.get_event(GameState, due).get("on_date", "")) if not due.is_empty() else ""
			assert_true(due.is_empty() or on == str(start["date"]) or due == RunCampaign.campaign_moment_due(GameState), "%s: %s (%s) is left over from the skipped years" % [who, due, on])
			assert_true(DecisionScenes.lapsed(RunScenes.scenes(GameState), GameState.decision_log, RunCampaign.campaign_today(GameState)).is_empty(), who + ": no missed decisions")
			var cycle := RunCampaign.selection_due(GameState)
			assert_false(cycle.is_empty(), who + ": the committee is due")
			var result := RunCampaign.take_selection(GameState, cycle)
			if outcomes.has(str(start["id"])):
				assert_eq(str(result["outcome"]), str(outcomes[str(start["id"])]), "%s: %s" % [who, result])


## The election behind the start is over: no committee, no count, and the player still has the seat.
func test_a_start_after_an_election_does_not_hold_it_again() -> void:
	for protagonist: Dictionary in DataDB.protagonists:
		var who := str(protagonist["player_id"])
		GameState.start_new_run(who)
		assert_true(RunTestStart.apply(GameState, RunTestStart.row("new_seats")), who)
		assert_true(RunCampaign.election_due(GameState).is_empty(), who + ": no Election Day is owed")
		assert_true(RunCampaign.selection_due(GameState).is_empty(), who + ": no committee is owed")


func test_a_start_that_is_no_workday_changes_nothing() -> void:
	GameState.start_new_run("PC01")
	var before := GameState.calendar.duplicate()
	assert_false(RunTestStart.apply(GameState, {"date": "18.10.01"}), "day one is not a later date")
	assert_false(RunTestStart.apply(GameState, {"date": "21.12.04"}), "a Saturday")
	assert_eq(GameState.calendar, before)

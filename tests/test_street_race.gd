extends GutTest
## The race and The Count (2026-12-26, Cameron): rivals who rise and fall inside their own range, areas that warm and cool, and an Election Day the
## player can lose. Every number comes from the workbook, so the tests compare with the loaded rows.


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false


func _go_to_day(day: int) -> void:
	for week in range(1, 700):
		for phase: String in ["work", "weekend"]:
			for hours in [0, 4, 8, 16, 24, 32]:
				GameState.calendar = {"week": week, "phase": phase, "hours": hours}
				if RunCampaign.campaign_today(GameState) == day:
					return
	fail_test("no calendar state reaches day %d" % day)


func _cycle() -> Dictionary:
	return ElectionCycle.normalized(DataDB.election_cycles)[0]


func _stand(outcome: String, strength: float) -> void:
	RunPurchases.open_venue(GameState, GameState.CAMPAIGN_VENUE)
	GameState.election_strength = strength
	GameState.selection_results = [{"cycle_id": str(_cycle()["id"]), "outcome": outcome}]


func test_every_protagonist_has_five_rivals_and_six_areas_of_three_lengths() -> void:
	for id: String in ["PC01", "PC02", "PC03", "PC04"]:
		GameState.start_new_run(id)
		assert_eq(RunRivals.rows(GameState).size(), 5, id)
		assert_eq(RunStreet.areas(GameState).size(), 6, id)
		for area: Dictionary in RunStreet.areas(GameState):
			for site_id: String in area["sites"]:
				assert_false(RunStreet.site(site_id).is_empty(), site_id)


func test_a_rival_stays_inside_their_range_and_moves_by_no_more_than_the_limit() -> void:
	for rival: Dictionary in DataDB.rivals:
		var strength := RivalStrength.tide(rival, 0, 7)
		var least := strength
		var most := strength
		for week in range(1, 200):
			var next := RivalStrength.step(rival, strength, week, 7, 0.0, false)
			assert_true(absf(next - strength) <= Levers.num("rival_move_limit") + 0.001)
			strength = next
			least = minf(least, strength)
			most = maxf(most, strength)
		assert_true(least >= float(rival["lowest"]) and most <= float(rival["highest"]), str(rival["name"]))
		assert_true(most - least > 4.0, "%s ebbs and flows (%.1f to %.1f)" % [rival["name"], least, most])


func test_the_same_run_gives_the_same_rivals() -> void:
	var rival: Dictionary = DataDB.rivals[0]
	var at := RivalStrength.tide(rival, 12, 99)
	assert_eq(RivalStrength.step(rival, at, 12, 99, 0.0, false), RivalStrength.step(rival, at, 12, 99, 0.0, false))
	assert_ne(RivalStrength.step(rival, at, 12, 99, 0.0, false), RivalStrength.step(rival, at, 13, 99, 0.0, false))


func test_a_law_moves_the_rivals_whose_party_took_a_side() -> void:
	var push := Levers.num("rival_law_push")
	assert_eq(RivalStrength.law_push(PartyAlignment.OPPOSED, true), -push, "their party fought it and lost")
	assert_eq(RivalStrength.law_push(PartyAlignment.SUPPORTIVE, true), push)
	assert_eq(RivalStrength.law_push(PartyAlignment.SUPPORTIVE, false), -push)
	assert_eq(RivalStrength.law_push(PartyAlignment.NEUTRAL, true), 0.0)


func test_a_week_moves_the_rivals_of_the_run_once_and_a_save_keeps_them() -> void:
	RunRivals.ensure(GameState)
	var before := RunRivals.standing(GameState)
	GameState.go_home()
	var after := RunRivals.standing(GameState)
	assert_ne(before, after)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.start_new_run("PC01")
	GameState.load_save(saved)
	for i in after.size():
		assert_almost_eq(float(RunRivals.standing(GameState)[i]["strength"]), float(after[i]["strength"]), 0.001)


func test_an_area_cools_each_day_and_its_band_gives_momentum() -> void:
	assert_eq(AreaWarmth.now(40.0, 100, 105), 40.0 - 5.0 * Levers.num("area_warmth_cooling"))
	assert_eq(AreaWarmth.band(Levers.num("area_warmth_hot")), AreaWarmth.HOT)
	assert_eq(AreaWarmth.band(Levers.num("area_warmth_cool") - 1.0), AreaWarmth.COLD)
	assert_eq(AreaWarmth.momentum([100.0, 100.0, 100.0, 100.0, 100.0, 100.0]), 6 * Levers.whole("momentum_hot"))
	assert_eq(AreaWarmth.momentum([0.0], -99), -Levers.whole("momentum_limit"))


func test_a_campaign_action_warms_the_area_chosen_only_during_the_campaign() -> void:
	_stand(Selection.SMD, 60.0)
	GameState.xp = 2000
	var area := str(RunStreet.areas(GameState)[2]["area_id"])
	_go_to_day(int(_cycle()["banners"]) + 3)
	var quiet := RunStreet.warmth(GameState, area)
	RunCampaign.campaign_act(GameState, CampaignOffice.MAILINGS, "", area)
	assert_eq(RunStreet.warmth(GameState, area), quiet, "before Campaign Open the office warms nobody's street")
	_go_to_day(int(_cycle()["open"]))
	var before := RunStreet.warmth(GameState, area)
	var done := RunCampaign.campaign_act(GameState, CampaignOffice.MAILINGS, "", area)
	assert_true(bool(done["ok"]), str(done["reason"]))
	assert_almost_eq(RunStreet.warmth(GameState, area), before + Levers.num("campaign_area_warmth_mailings"), 0.001)
	assert_eq(str(RunStreet.main_cause(GameState, area)["cause"]), RunStreet.CAUSE_ACTION)


func test_warmth_stored_between_elections_opens_the_next_campaign_warmer() -> void:
	var area := str(RunStreet.areas(GameState)[0]["area_id"])
	RunStreet.warm(GameState, area, 500.0, RunStreet.CAUSE_STAND)
	_stand(Selection.SMD, 60.0)
	_go_to_day(int(_cycle()["open"]))
	assert_eq(RunStreet.warmth(GameState, area), float(RunStreet.area(area)["starting_warmth"]) + Levers.num("street_offseason_max"))


func test_the_district_goes_to_first_place_and_a_lost_one_without_the_net_ends_the_run() -> void:
	RunRivals.ensure(GameState)
	var best := float(RivalStrength.strongest(RunRivals.standing(GameState))["strength"])
	_go_to_day(int(_cycle()["day"]))
	_stand(Selection.SMD, minf(100.0, best + 20.0))
	assert_eq(str(RunCampaign.settle_election(GameState, RunCampaign.election_due(GameState))["seat"]), ElectionOutcome.DISTRICT)
	assert_eq(RunCampaign.election_due(GameState), {}, "settled once")
	GameState.election_results = []
	_stand(Selection.SMD, best - 20.0)
	assert_eq(str(RunCampaign.settle_election(GameState, RunCampaign.election_due(GameState))["kind"]), "lost")
	assert_eq(str(RunCampaign.election_due(GameState)["kind"]), "lost", "the run stays over")


func test_the_safety_net_and_the_list_take_the_top_places() -> void:
	var rivals: Array = [70.0, 60.0, 50.0, 40.0, 30.0].map(func(v: float) -> Dictionary: return {"id": "R%d" % int(v), "strength": v, "last": 0.0})
	assert_eq(str(ElectionOutcome.resolve("EC01", {"outcome": Selection.SMD_SAFETY_NET}, 60.0, 1, rivals)["seat"]), ElectionOutcome.LIST)
	assert_true(bool(ElectionOutcome.resolve("EC01", {"outcome": Selection.SMD_SAFETY_NET}, 60.0, 1, rivals)["fell_back"]))
	assert_eq(str(ElectionOutcome.resolve("EC01", {"outcome": Selection.LIST}, 50.0, 0, rivals)["seat"]), ElectionOutcome.LIST, "a tie goes to the player")
	assert_false(bool(ElectionOutcome.resolve("EC01", {"outcome": Selection.LIST}, 49.0, 0, rivals)["seated"]))
	assert_false(bool(ElectionOutcome.resolve("EC01", {"outcome": Selection.SMD_SAFETY_NET}, 30.0, 5, rivals)["seated"]))


func test_election_night_shows_six_areas_a_result_and_a_rivals_words() -> void:
	_go_to_day(int(_cycle()["day"]))
	_stand(Selection.LIST, 65.0)
	var record := RunCampaign.settle_election(GameState, RunCampaign.election_due(GameState))
	var config := StreetViews.count_config(CampaignViews.look(), record)
	var steps := 0
	for row: Control in config["body"]:
		if row.has_meta("count_step"):
			steps += 1
		autofree(row)
	assert_eq(steps, 6 + 3, "six areas, the sum, the result and the rival")
	assert_eq((record["areas"] as Array).size(), 6)

extends GutTest
## The lobbyist's trade (influence building step C, 2026-10-19): the leverage
## rules, who the lobbyist is, the level it adds, and what a deal, a refusal
## or a failed meeting does to the bill and the vote.

var _saved: Dictionary = {}


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")
	GameState.booster_standing["BO05"] = 75
	GameState.booster_standing["BO24"] = 40


func after_each() -> void:
	DataDB.clear_runtime()
	GameState.load_save(_saved)
	DataDB.clear_runtime()


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	return rng


func _levers() -> Dictionary:
	return DataDB.balance


func test_leverage_starts_from_standing_and_moves_with_answers() -> void:
	assert_eq(LobbyistTrade.starting_leverage(60, true, _levers()), 35)    # 15 + 20
	assert_eq(LobbyistTrade.starting_leverage(60, false, _levers()), 20)   # 15 + 5
	assert_eq(LobbyistTrade.starting_leverage(0, false, _levers()), 5)
	assert_eq(LobbyistTrade.after_answer(50, MpVisit.STRONG, _levers()), 65)
	assert_eq(LobbyistTrade.after_answer(50, MpVisit.MEDIUM, _levers()), 55)
	assert_eq(LobbyistTrade.after_answer(50, MpVisit.WEAK, _levers()), 40)
	assert_eq(LobbyistTrade.after_answer(95, MpVisit.STRONG, _levers()), 100, "capped")
	assert_eq(LobbyistTrade.after_answer(5, MpVisit.WEAK, _levers()), 0, "floored")


func test_leverage_is_a_budget() -> void:
	assert_eq(LobbyistTrade.total_cost(["donation", "help"], _levers()), 70)
	assert_false(LobbyistTrade.can_close([], 100, _levers()), "a deal needs a reward")
	assert_true(LobbyistTrade.can_close(["donation"], 20, _levers()))
	assert_false(LobbyistTrade.can_close(["donation", "help"], 69, _levers()))
	assert_true(LobbyistTrade.can_close(["donation", "help"], 70, _levers()))


func test_a_bill_can_never_be_traded_down_to_nothing() -> void:
	assert_eq(LobbyistTrade.drop_options(["A", "B"]), ["A", "B"])
	assert_eq(LobbyistTrade.drop_options(["A"]), [])


func test_refusal_costs_follow_the_kind_of_bill() -> void:
	assert_eq(LobbyistTrade.seats_lost("Favor", true, _levers()), 0)
	assert_eq(LobbyistTrade.seats_lost("Favor", false, _levers()), 0)
	assert_eq(LobbyistTrade.seats_lost("Flagship", true, _levers()), 2)
	assert_eq(LobbyistTrade.seats_lost("Flagship", false, _levers()), 1)


func test_the_lobbyist_speaks_for_an_organization_the_bill_hurts() -> void:
	var effects := [{"target": "BO05", "delta": 3}, {"target": "BO09", "delta": -2}, {"target": "BO15", "delta": -1}]
	var lobbyists := [
		{"opp_id": "L9", "affiliation": "BO09", "name": "Labor"},
		{"opp_id": "L15", "affiliation": "BO15", "name": "Tradition"},
		{"opp_id": "L5", "affiliation": "BO05", "name": "Chamber"},
	]
	var picked := LobbyistTrade.pick_lobbyist(effects, "BO05", "", lobbyists, {}, _rng())
	assert_eq(picked["org"], "BO09", "the most hurt organization with a representative")
	assert_eq(LobbyistTrade.pick_lobbyist(effects, "BO05", "BO09", lobbyists, {}, _rng())["org"], "BO15", "never the ally")
	assert_true(LobbyistTrade.pick_lobbyist([{"target": "BO30", "delta": -2}], "BO05", "", lobbyists, {}, _rng()).is_empty())


func test_the_component_they_ask_for_is_the_one_that_hurts_them_most() -> void:
	var by_id := {
		"A": {"loses": [{"target": "BO09", "delta": -1}]},
		"B": {"loses": [{"target": "BO09", "delta": -3}]},
		"C": {"loses": null},
	}
	assert_eq(LobbyistTrade.asked_component(["A", "B", "C"], by_id, "BO09"), "B")
	assert_eq(LobbyistTrade.asked_component(["A", "B", "C"], by_id, "BO99"), "")


func test_the_right_party_gets_the_help_and_the_hindrance() -> void:
	var ties := [
		{"party_id": "PT05", "booster_id": "BO05", "weight": 5.0},
		{"party_id": "PT03", "booster_id": "BO05", "weight": -2.0},
		{"party_id": "PT04", "booster_id": "BO05", "weight": 1.0},
	]
	var positions := [
		{"party_id": "PT05", "votes_yes": 20, "votes_no": 5, "votes_abstain": 0},
		{"party_id": "PT03", "votes_yes": 0, "votes_no": 27, "votes_abstain": 0},
		{"party_id": "PT04", "votes_yes": 5, "votes_no": 0, "votes_abstain": 0},
	]
	assert_eq(LobbyistTrade.party_for_org("BO05", ties, positions), "PT05", "best tied, with Yes seats to lose")
	assert_eq(LobbyistTrade.party_for_help("BO05", ties, positions), "PT05", "best tied, with seats outside Yes")
	positions[0]["votes_no"] = 0
	assert_eq(LobbyistTrade.party_for_help("BO05", ties, positions), "PT03", "PT05 is all Yes; PT03 has the seats")
	assert_eq(LobbyistTrade.party_for_org("BO99", [], positions), "PT05", "fallback: the party with the most Yes seats")
	assert_eq(LobbyistTrade.drop_costs("BO05", "BO05", "BO24", _levers()), [{"target": "BO05", "delta": -3}])
	assert_eq(LobbyistTrade.drop_costs("BO24", "BO05", "BO24", _levers()), [{"target": "BO24", "delta": -1}])
	assert_eq(LobbyistTrade.drop_costs("BO30", "BO05", "BO24", _levers()), [])


func test_the_template_adds_the_trade_stage_only_when_offered() -> void:
	var favor: Dictionary = {}
	for template: Dictionary in DataDB.bill_level_templates:
		if template["template_id"] == "BT01":
			favor = template
	assert_eq(LevelTemplate.stages(favor, "ST16", "National", false, true), ["ST263", "ST16", "ST262", "ST291", "ST23"])
	assert_eq(LevelTemplate.stages(favor, "ST16", "National", false, false), ["ST263", "ST16", "ST291", "ST23"])


func _level_with_trade() -> String:
	# The first patron bill whose level has a lobbyist trade.
	for row: Dictionary in DataDB.patron_bills:
		var built := PatronLevel.register(str(row["patron_bill_id"]), [])
		if (built["level"] as Dictionary).has("trade"):
			return str(row["patron_bill_id"])
		DataDB.clear_runtime()
	return ""


func test_some_patron_bills_carry_a_trade_and_it_is_well_formed() -> void:
	var with_trade := 0
	for row: Dictionary in DataDB.patron_bills:
		var built := PatronLevel.register(str(row["patron_bill_id"]), [])
		var level: Dictionary = built["level"]
		if level.has("trade"):
			with_trade += 1
			var trade: Dictionary = level["trade"]
			var lobbyist := DataDB.get_opponent(str(trade["opp_id"]))
			assert_eq(lobbyist["affiliation"], trade["org"])
			assert_ne(trade["org"], row["organization"])
			assert_eq((trade["questions"] as Array).size(), 3)
			var runner := LevelRunner.new(BattleSetup.expand_level(level))
			assert_eq(runner.problems().size(), 0, str(runner.problems()))
			var ids: Array = []
			for stage: Dictionary in runner.stages:
				ids.append(stage["stage_id"])
			assert_true(ids.has("ST262"))
			assert_eq(ids.find("ST262"), ids.size() - 3, "just before the floor debate and the vote")
		DataDB.clear_runtime()
	assert_gt(with_trade, 10, "a good share of the patron bills have a lobbyist")


func _start_trade_level() -> String:
	var id := _level_with_trade()
	assert_ne(id, "")
	GameState.booster_standing[str(PatronLevel.patron_bill(id)["organization"])] = 80
	var row := PatronLevel.patron_bill(id)
	if row["kind"] == "Flagship":
		GameState.patron_requests[str(row["organization"]) .replace("BO", "PB") + "1"] = {}
	DataDB.clear_runtime()
	assert_true(RunPatron.start_patron_level(GameState, id))
	while str(GameState.level_runner.current_stage().get("stage_id", "")) != "ST262":
		# A level may now carry the member visit (half of two-part levels): decline it,
		# which passes its two stages with nothing earned, so these tests see the trade alone.
		if str(GameState.level_runner.current_stage().get("stage_id", "")) == MpVisit.VISIT_STAGE:
			RunLevel.skip_member_visit(GameState)
		else:
			RunLevel.finish_stage(GameState, LevelRunner.WON)
	return id


func test_a_deal_drops_the_component_and_pays_what_was_chosen() -> void:
	var id := _start_trade_level()
	var trade := RunTrade.current_trade(GameState)
	var ids: Array = (GameState.patron_requests[id]["components"] as Array).duplicate()
	var dropped := str(ids[0])
	GameState.meta["Funds"] = 20000   # below the starting Funds cap, so the gift lands in full
	var funds := int(GameState.meta["Funds"])
	var xp := GameState.xp
	var old_name := str(DataDB.get_bill(id)["bill_name"])
	var result := RunTrade.conclude_deal(GameState, dropped, ["donation"], 50)
	assert_true(result["ok"])
	assert_eq(GameState.meta["Funds"], funds + int(DataDB.balance["trade_donation_funds"]))
	assert_eq(GameState.xp, xp + int(DataDB.balance["trade_donation_xp"]))
	var after: Array = GameState.patron_requests[id]["components"]
	assert_eq(after.size(), ids.size() - 1)
	assert_false(after.has(dropped))
	assert_eq(DataDB.component_ids_of(id), after, "the registry follows the bill")
	assert_ne(DataDB.get_bill(id)["bill_name"], old_name)
	var vote_stage: Dictionary = {}
	for stage: Dictionary in GameState.level_runner.stages:
		if stage["mode"] == "Vote":
			vote_stage = stage
	assert_eq(vote_stage["floor_vote"]["bill_name"], DataDB.get_bill(id)["bill_name"], "the vote stage carries the new bill")
	assert_true(bool(trade["done"]))
	assert_true(BillAssist.is_empty(GameState.bill_assist))


func test_a_deal_is_refused_when_it_costs_more_than_the_leverage() -> void:
	var id := _start_trade_level()
	var ids: Array = GameState.patron_requests[id]["components"]
	assert_false(RunTrade.conclude_deal(GameState, str(ids[0]), ["donation", "help"], 69)["ok"])
	assert_false(RunTrade.conclude_deal(GameState, str(ids[0]), [], 100)["ok"])
	assert_false(RunTrade.conclude_deal(GameState, "NOT_A_COMPONENT", ["donation"], 100)["ok"])
	assert_eq((GameState.patron_requests[id]["components"] as Array).size(), ids.size(), "nothing changed")
	assert_false(bool(RunTrade.current_trade(GameState)["done"]))


func test_help_adds_a_seat_to_the_bill_assist() -> void:
	var id := _start_trade_level()
	var ids: Array = GameState.patron_requests[id]["components"]
	# The level may include a member visit (50% of two-part levels), and fast-forwarding past
	# it counts as winning it, so measure what the trade itself adds.
	var before := BillAssist.total(GameState.bill_assist, "won_over")
	var result := RunTrade.conclude_deal(GameState, str(ids[0]), ["help"], 60)
	assert_true(result["ok"])
	assert_eq(BillAssist.total(GameState.bill_assist, "won_over"), before + 1)


func test_sentiment_and_favor_move_standing() -> void:
	var id := _start_trade_level()
	var org := str(RunTrade.current_trade(GameState)["org"])
	var before := int(GameState.booster_standing[org])
	var ids: Array = GameState.patron_requests[id]["components"]
	var result := RunTrade.conclude_deal(GameState, str(ids[0]), ["sentiment", "party_favor"], 100)
	assert_true(result["ok"])
	assert_eq(int(GameState.booster_standing[org]), before + int(DataDB.balance["trade_sentiment_standing"]))
	var types: Array = []
	for gain: Dictionary in result["gains"]:
		types.append(gain["type"])
	assert_true(types.has("sentiment"))


func test_losing_a_patron_component_costs_the_patron() -> void:
	var id := _start_trade_level()
	var row := PatronLevel.patron_bill(id)
	var patron := str(row["organization"])
	var by_id := ComposedBill.index(DataDB.bill_components)
	var own: String = ""
	for component_id: Variant in GameState.patron_requests[id]["components"]:
		if by_id[str(component_id)]["owner"] == patron:
			own = str(component_id)
	assert_ne(own, "")
	var before := int(GameState.booster_standing[patron])
	assert_true(RunTrade.conclude_deal(GameState, own, ["donation"], 100)["ok"])
	assert_eq(int(GameState.booster_standing[patron]), before - int(DataDB.balance["trade_patron_cost"]))


func test_meeting_without_a_deal_and_refusing_cost_seats_only_on_a_flagship() -> void:
	var id := _start_trade_level()
	var kind := str(PatronLevel.patron_bill(id)["kind"])
	var result := RunTrade.conclude_without_deal(GameState, true)
	if kind == "Flagship":
		assert_eq(result["seats"], 2)
		assert_eq(BillAssist.total(GameState.bill_assist, "worked_against"), 2)
	else:
		assert_eq(result["seats"], 0)
		assert_true(BillAssist.is_empty(GameState.bill_assist))
	assert_true(bool(RunTrade.current_trade(GameState)["done"]))
	assert_eq(RunTrade.conclude_without_deal(GameState, false)["seats"], 0, "settled once")


func test_a_flagship_trade_costs_one_seat_without_agreement() -> void:
	DataDB.balance["trade_favor_no_deal_seats"] = 0
	GameState.booster_standing["BO05"] = 75
	GameState.patron_requests["PB051"] = {"status": PatronRequests.PASSED, "components": ["CB051", "CB052"], "amended": false, "tries": 0}
	var built := PatronLevel.register("PB052", [])
	if not (built["level"] as Dictionary).has("trade"):
		pending("PB052 has no lobbyist in this data")
		return
	DataDB.clear_runtime()
	assert_true(RunPatron.start_patron_level(GameState, "PB052"))
	assert_eq(RunTrade.conclude_without_deal(GameState, false)["seats"], 1)
	assert_eq(BillAssist.total(GameState.bill_assist, "worked_against"), 1)


func test_a_lobbyist_story_runs_after_the_vote_when_they_worked_against_you() -> void:
	var id := _start_trade_level()
	RunLevel.add_worked_against(GameState, "PT05", 1)
	while GameState.level_runner.current_stage().get("mode", "") != "Vote":
		RunLevel.finish_stage(GameState, LevelRunner.WON)
	var level_id := str(GameState.patron_runtime["level"]["level_id"])
	var engine := FloorVoteEngine.new()
	engine.setup({"bill": DataDB.get_floor_vote(level_id), "player_party": str(DataDB.player.get("party", "")), "assist": GameState.bill_assist})
	RunParties.record_floor_vote(GameState, engine.bill(), engine.choose("Yes"), "Yes")
	assert_true(GameState.active_news().has("lobbyist_work"))
	assert_true(id != "")


func test_the_trade_survives_save_and_load() -> void:
	_start_trade_level()
	var before := RunTrade.current_trade(GameState).duplicate(true)
	var saved := GameState.to_save()
	DataDB.clear_runtime()
	GameState.load_save(saved)
	assert_eq(RunTrade.current_trade(GameState)["opp_id"], before["opp_id"])
	assert_eq(str(GameState.level_runner.current_stage()["stage_id"]), "ST262")


func test_every_trade_on_offer_leaves_the_bill_carryable_and_never_passes_alone() -> void:
	var offered := 0
	for row: Dictionary in DataDB.patron_bills:
		var id := str(row["patron_bill_id"])
		var built := PatronLevel.register(id, [])
		var level: Dictionary = built["level"]
		if level.has("trade"):
			var trade: Dictionary = level["trade"]
			assert_gt((trade["drops"] as Array).size(), 0, id)
			for dropped: Variant in trade["drops"]:
				var rest: Array = (built["component_ids"] as Array).duplicate()
				rest.erase(dropped)
				assert_true(PatronLevel.carryable(PatronLevel.compose_ids(id, rest)), "%s without %s" % [id, dropped])
				offered += 1
		DataDB.clear_runtime()
	assert_gt(offered, 10)


func test_organizations_hurt_equally_take_turns_to_send_a_lobbyist() -> void:
	var effects := [{"target": "BO05", "delta": -2}, {"target": "BO09", "delta": -2}, {"target": "BO11", "delta": -1}]
	var lobbyists := [{"opp_id": "L1", "affiliation": "BO05"}, {"opp_id": "L2", "affiliation": "BO09"}, {"opp_id": "L3", "affiliation": "BO11"}]
	var seen := {}
	for trial in range(40):
		var rng := RandomNumberGenerator.new()
		rng.seed = trial
		seen[str(LobbyistTrade.pick_lobbyist(effects, "BO01", "", lobbyists, {}, rng)["org"])] = true
	assert_true(seen.has("BO05") and seen.has("BO09"), "both equally hurt organizations get a turn")
	assert_false(seen.has("BO11"), "a less hurt organization is not chosen while a more hurt one can send someone")


## Component plan 4.8 (2026-11-03): among equally hurt organizations, the one
## whose lobbyists the player has met least speaks first.
func test_tied_orgs_prefer_least_faced() -> void:
	var effects := [{"target": "BO05", "delta": -2}, {"target": "BO09", "delta": -2}, {"target": "BO11", "delta": -1}]
	var lobbyists := [{"opp_id": "L1", "affiliation": "BO05"}, {"opp_id": "L2", "affiliation": "BO09"}, {"opp_id": "L3", "affiliation": "BO11"}]
	for trial in range(20):
		var rng := RandomNumberGenerator.new()
		rng.seed = trial
		assert_eq(str(LobbyistTrade.pick_lobbyist(effects, "BO01", "", lobbyists, {"L1": 3}, rng)["org"]), "BO09")
	# Meeting counts never lift a less hurt organization over a more hurt one.
	var rng2 := RandomNumberGenerator.new()
	assert_ne(str(LobbyistTrade.pick_lobbyist(effects, "BO01", "", lobbyists, {"L1": 3, "L2": 3}, rng2)["org"]), "BO11")


## Lobbyist Lines (2026-11-03): each lobbyist organization speaks in its own voice.
func test_flavor_line_picks_the_organizations_own_kind() -> void:
	var lines := [
		{"organization": "BO07", "kind": "Protect", "line_en": "P7"},
		{"organization": "BO07", "kind": "Deal", "line_en": "D7"},
		{"organization": "BO05", "kind": "Protect", "line_en": "P5"},
	]
	var rng := RandomNumberGenerator.new()
	assert_eq(LobbyistTrade.flavor_line(lines, "BO07", "Protect", rng), "P7")
	assert_eq(LobbyistTrade.flavor_line(lines, "BO07", "Deal", rng), "D7")
	assert_eq(LobbyistTrade.flavor_line(lines, "BO05", "Deal", rng), "", "no Deal line: silent")


func test_every_organization_with_a_lobbyist_has_both_kinds() -> void:
	var orgs := {}
	for row: Dictionary in DataDB.lobbyist_lines:
		orgs[str(row["organization"]) + "|" + str(row["kind"])] = true
	for org in ["BO03", "BO04", "BO05", "BO06", "BO07", "BO09", "BO10", "BO11", "BO12", "BO15"]:
		assert_true(orgs.has(org + "|Protect") and orgs.has(org + "|Deal"), org)

extends GutTest
## Promises about a vote (2026-12-24, Cameron): made at the dinner on a bill on offer, kept or broken by the player's own vote, broken by an
## abstention or a vote never reached, and three times the price when the campaign season opens first. The tour promises answers to topics.

const BILL := "BI01"
const ORG := "BO12"

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")
	GameState.booster_standing[ORG] = 50
	GameState.meta["Reputation"] = 50


func after_each() -> void:
	GameState.hosted_session = {}
	GameState.load_save(_saved)


func test_voting_as_promised_keeps_it() -> void:
	RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner")
	RunPromises.vote_cast(GameState, BILL, "Yes")
	assert_true(GameState.promises.is_empty())
	assert_eq(int(GameState.booster_standing[ORG]), 50 + Levers.whole("promise_kept_standing"))
	assert_false(GameState.last_promise_line.is_empty())


func test_the_other_vote_an_abstention_and_a_missed_vote_cost_the_same() -> void:
	for choice: String in ["No", "Abstain", "Absent"]:
		GameState.booster_standing[ORG] = 50
		GameState.meta["Reputation"] = 50
		RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner")
		RunPromises.vote_cast(GameState, BILL, choice, choice == "Absent")
		assert_true(GameState.promises.is_empty(), choice)
		assert_eq(int(GameState.booster_standing[ORG]), 50 + Levers.whole("promise_broken_standing"), choice)
		assert_eq(int(GameState.meta["Reputation"]), 50 + Levers.whole("promise_broken_reputation"), choice)
	assert_eq(GameState.promises_broken_unseen.size(), 1, "only the missed vote is told at the Office; the others are told by the vote's result")


func test_the_floor_vote_itself_settles_the_promise() -> void:
	RunPromises.promise_vote(GameState, BILL, "No", ORG, "Dinner")
	var bill := BattleSetup.enriched_floor_vote(DataDB.floor_votes[BILL])
	var engine := FloorVoteEngine.new()
	engine.setup({"bill": bill, "player_party": str(DataDB.player.get("party", ""))})
	RunParties.record_floor_vote(GameState, bill, engine.choose("No"), "No")
	assert_true(GameState.promises.is_empty())
	assert_false(GameState.last_promise_line.is_empty())


func test_it_never_falls_due_by_the_hour_and_runs_out_when_the_campaign_opens() -> void:
	var promise := RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner")
	var opens := int(promise["expires_day"])
	assert_eq(opens, ElectionCycle.next_open(RunCampaign.campaign_today(GameState), DataDB.election_cycles))
	assert_eq(Promises.overdue(GameState.promises, 100000000).size(), 0)
	assert_eq(Promises.expired(GameState.promises, opens - 1).size(), 0)
	assert_eq(Promises.expired(GameState.promises, opens).size(), 1)
	promise["expires_day"] = RunCampaign.campaign_today(GameState)
	RunPromises._break_overdue_promises(GameState)
	assert_true(GameState.promises.is_empty())
	assert_eq(int(GameState.booster_standing[ORG]), 50 + Levers.whole("promise_broken_standing") * Levers.whole("promise_expired_multiplier"))


func test_a_new_game_forgets_an_unfinished_evening() -> void:
	RunHosted.begin(GameState, "HE02", "BO05", 4)
	GameState.last_promise_line = "x"
	GameState.start_new_run("PC01")
	assert_true(GameState.hosted_session.is_empty() and GameState.last_promise_line.is_empty())


func test_it_survives_a_save() -> void:
	RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner")
	GameState.load_save(JSON.parse_string(JSON.stringify(GameState.to_save())))
	assert_eq(str(RunPromises.vote_promise(GameState, BILL).get("vote", "")), "Yes")


func test_a_dinner_offers_bills_on_offer_and_the_promise_goes_to_a_guest_on_that_side() -> void:
	RunHosted.begin(GameState, "HE02", "BO05", 4)
	var subjects := RunHosted.subjects(GameState)
	assert_between(subjects.size(), 1, Levers.whole("hosted_event_promise_subjects_shown"))
	assert_eq(RunHosted.subjects(GameState), subjects, "the same bills all evening")
	var bill: Dictionary = subjects[0]
	var sides := BillStance.sides(bill, DataDB.law_effects, RunStance._party_tier_booster_ids(GameState))
	var friend := str((sides["supporters"] as Array + sides["opponents"] as Array)[0])
	var vote := "Yes" if (sides["supporters"] as Array).has(friend) else "No"
	GameState.hosted_session["roster"] = [{"id": "X", "name": "Guest", "title": "", "org": friend}]
	for step in [1, 2]:
		RunHosted.record_step(GameState, step, [])
	var shown := RunHosted.record_vote_promise(GameState, 3, str(bill["bill_id"]), vote)
	assert_gt(int(shown[0]["reaction"]), 0)
	RunHosted.finish(GameState)
	assert_eq(str(RunPromises.vote_promise(GameState, str(bill["bill_id"]))["for_org"]), friend)


func test_the_first_bill_offered_is_one_a_guest_has_a_stake_in() -> void:
	for organization: String in ["BO05", "BO09", "BO10"]:
		RunHosted.begin(GameState, "HE02", organization, 4)
		assert_true(RunHosted._a_guest_cares(GameState, str(RunHosted.subjects(GameState)[0]["bill_id"])), organization)


func test_a_bill_already_promised_is_not_offered_again() -> void:
	RunHosted.begin(GameState, "HE02", "BO05", 4)
	var pool := RunHosted._subject_pool(GameState)
	RunPromises.promise_vote(GameState, str(pool[0]), "Yes", ORG, "Dinner")
	assert_false(RunHosted._subject_pool(GameState).has(pool[0]))


func test_the_tour_offers_local_topics_each_with_answers_that_promise_something() -> void:
	RunHosted.begin(GameState, "HE01", "BO10", 4)
	assert_eq(RunHosted.subjects(GameState).size(), Levers.whole("hosted_event_promise_subjects_shown"))
	for topic_id: String in RunHosted._subject_pool(GameState):
		var answers := RunHosted.solutions(GameState, topic_id)
		assert_gt(answers.size(), 1, topic_id)
		for row: Dictionary in answers:
			assert_false(Commitments.of(row).is_empty(), str(row["option_id"]))
			assert_false(str(row.get("promise_kept_text", "")).is_empty(), str(row["option_id"]))


# --- a visitor's or an event's choice that promises a vote (`Promise Vote Aye`, 2026-12-24) ---

func _word(vote: String, org: String = ORG) -> Dictionary:
	return {"kind": Promises.PROMISE_VOTE, "vote": vote, "bill_id": BILL, "for": org}


func test_a_choice_can_promise_a_vote_and_says_so_first() -> void:
	var label := RunInventory.commitment_label(GameState, "You have my word.", [_word("Yes")])
	assert_string_contains(label, VoteWords.vote_word("Yes"))
	assert_eq(RunInventory.commitment_refusal(GameState, [_word("Yes")]), "", "giving one's word costs nothing now")
	var lines := RunInventory.pay_commitments(GameState, [_word("Yes")], "A visitor", "", {"person": {"id": "VI01", "name": "A visitor", "title": ""}})
	var promise := RunPromises.vote_promise(GameState, BILL)
	assert_eq([promise["vote"], promise["for_org"], promise["person"]["name"]], ["Yes", ORG, "A visitor"])
	assert_string_contains(lines[0], "%+d" % Levers.whole("promise_broken_standing"), "the line says what breaking it costs")


func test_two_promises_on_one_bill_are_each_kept_or_broken_by_the_same_vote() -> void:
	var other := "BO05"
	RunInventory.pay_commitments(GameState, [_word("Yes"), _word("No", other)], "A visitor")
	assert_eq(RunPromises.vote_preview(GameState, BILL, "Yes").split("\n").size(), 2)
	var before := [int(GameState.booster_standing[ORG]), int(GameState.booster_standing[other])]
	RunPromises.vote_cast(GameState, BILL, "Yes")
	assert_true(GameState.promises.is_empty())
	assert_gt(int(GameState.booster_standing[ORG]), before[0])
	assert_lt(int(GameState.booster_standing[other]), before[1])
	assert_eq(GameState.last_promise_line.split("\n").size(), 2)


func test_every_promised_vote_in_the_workbook_is_about_a_real_bill_and_owed_to_somebody() -> void:
	var found := 0
	for question: Dictionary in DataDB.visitor_questions:
		for letter in ["a", "b", "c", "d"]:
			for entry: Dictionary in Commitments.of(question, "commitment_" + letter):
				if Promises.is_vote(entry):
					found += 1
					var where := "%s %s" % [question["question_id"], letter]
					assert_true(DataDB.floor_votes.has(str(entry.get("bill_id", ""))), where)
					assert_true(entry.has("for") or not GameState._first_pleased_org(question.get("effects_" + letter)).is_empty(), where)
	assert_gt(found, 0)


func test_whoever_came_about_the_bill_takes_the_first_seat() -> void:
	var tried := 0
	for level: Dictionary in DataDB.levels:
		var bill_id := str(DataDB.get_floor_vote(str(level["level_id"])).get("bill_id", ""))
		if bill_id.is_empty() or level.get("retired") == "Yes":
			continue
		for slot in range(1, 11):
			var stage := DataDB.get_stage(str(level["stage_%d" % slot])) if str(level.get("stage_%d" % slot)).begins_with("ST") else {}
			if stage.get("mode") != "Non-combat" or BattleSetup._visitor_with_a_question_on(bill_id, BattleSetup.eligible_visitors(str(stage["stage_id"]))).is_empty():
				continue
			tried += 1
			var first: Dictionary = BattleSetup._visitors_for(str(level["level_id"]), str(stage["stage_id"]), slot, 2)[0]
			assert_true(DataDB.get_questions_for_visitor(str(first["visitor_id"]), bill_id).any(func(question: Dictionary) -> bool:
				return question.get("bill_ids") is Array and (question["bill_ids"] as Array).has(bill_id)), "%s, %s" % [level["level_id"], stage["stage_id"]])
	assert_gt(tried, 0)

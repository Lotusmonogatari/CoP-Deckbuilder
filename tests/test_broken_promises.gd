extends GutTest
## What follows a broken promise (2026-12-24, Cameron): a visit to the Office, or a press conference and an accusation for a broken vote.

const BILL := "BI01"
const ORG := "BO12"

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")


func after_each() -> void:
	GameState.load_save(_saved)


## The scene for the promise just broken, taken as the Office takes it.
func _scene() -> String:
	GameState.time_units += 200
	return RunPromises.take_due_followup(GameState)


func _trigger(event_id: String) -> String:
	return str(RunScenes.get_event(GameState, event_id).get("trigger", ""))


func test_every_way_of_breaking_a_promise_has_a_scene_whose_words_all_fill() -> void:
	for how: String in RunBrokenPromises.TRIGGERS:
		RunBrokenPromises.schedule(GameState, RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner"), how)
		var event_id := _scene()
		assert_eq(_trigger(event_id), RunBrokenPromises.TRIGGERS[how])
		assert_eq(RunScenes.event_speakers(GameState, event_id).size(), 1)
		var texts: Array = [RunScenes.get_event(GameState, event_id)["flavor"]]
		for choice: Dictionary in EventEngine.choices_for(DataDB.event_choices, event_id):
			texts.append_array([choice["choice_text"], choice["result_text"]])
		for text: String in texts:
			var filled := RunCampaign.fill_scene_text(GameState, event_id, text)
			assert_false(filled.contains("{") or filled.is_empty(), filled)


func test_an_overdue_promise_brings_the_guest_it_was_made_to() -> void:
	var guest := {"id": "VI001", "name": "The guest", "title": "Farmer"}
	RunInventory.pay_commitments(GameState, [{"kind": "promise_hours", "amount": 1, "within": 1}], "A tour", ORG, {"person": guest, "hosted_id": "HE01"})
	GameState.spend_hours(5)
	assert_true(GameState.promises.is_empty())
	assert_eq(_trigger(_scene()), RunBrokenPromises.TRIGGERS[Promises.LATE])
	assert_eq(str(GameState.promise_scene["person"]["name"]), "The guest")
	assert_eq(str(GameState.promise_scene["occasion"]), Text.say("broken.at_tour"))


func test_a_promise_to_nobody_in_particular_brings_nobody() -> void:
	RunBrokenPromises.schedule(GameState, RunPromises.promise_vote(GameState, BILL, "Yes", "", "Dinner"), Promises.LATE)
	assert_true(GameState.scheduled_events.is_empty())


func test_a_broken_vote_goes_to_the_press_and_the_same_person_lodges_the_accusation() -> void:
	for choice: String in ["No", "Abstain"]:
		GameState.accusations_pending = []
		GameState.accusation_card = {}
		RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner")
		RunPromises.vote_cast(GameState, BILL, choice)
		var event_id := _scene()
		assert_eq(_trigger(event_id), RunBrokenPromises.TRIGGERS[Promises.VOTED_AGAINST if choice == "No" else Promises.DID_NOT_VOTE])
		for row: Dictionary in EventEngine.choices_for(DataDB.event_choices, event_id):
			assert_false(EventLinks.accusation_of(row).is_empty(), "every way out of the press conference leads to the accusation")
		assert_true(bool(RunEvents.apply_event_choice(GameState, event_id, "A")["ok"]))
		var card := RunAccusations.accusation_next(GameState)
		assert_eq(str(card.get("accuser_id", "")), str(GameState.promise_scene["accuser_id"]))
		assert_eq(str(card.get("org_id", "")), ORG)


func test_a_promise_renewed_in_the_scene_is_owed_to_the_same_organization() -> void:
	RunBrokenPromises.schedule(GameState, RunPromises.promise_vote(GameState, BILL, "Yes", ORG, "Dinner"), Promises.LATE)
	GameState.promises = []
	var event_id := _scene()
	RunEvents.apply_event_choice(GameState, event_id, "A")
	assert_eq(GameState.promises.size(), 1)
	assert_eq(str(GameState.promises[0]["for_org"]), ORG)


func test_the_scene_never_arrives_at_random_or_for_sale() -> void:
	for event: Dictionary in EventEngine.eligible_random(DataDB.events, GameState.event_context()) + RunEvents.buyable_events(GameState):
		assert_false(RunBrokenPromises.is_scene(event), str(event["event_id"]))

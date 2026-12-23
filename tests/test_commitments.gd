extends GutTest
## Commitments, phase 1 (2026-10-31): a choice costs hours, Funds or an item on
## the spot; it is refused when that cannot be paid, and paying takes it.

const LIST := [{"kind": "hours", "amount": 2}, {"kind": "funds", "amount": 30000}, {"kind": "item", "item_id": "SH25"}]


func before_each() -> void:
	GameState.start_new_run("PC01")
	GameState.calendar = WeekCalendar.fresh()


func test_the_totals_are_read_from_the_list() -> void:
	assert_eq(Commitments.hours(LIST), 2)
	assert_eq(Commitments.funds(LIST), 30000)
	assert_eq(Commitments.items(LIST), ["SH25"] as Array[String])
	assert_eq(Commitments.of({}), [])


func test_each_shortfall_has_its_own_reason() -> void:
	assert_eq(Commitments.refusal(LIST, 1, 99999, {"SH25": 1}), Commitments.HOURS)
	assert_eq(Commitments.refusal(LIST, 8, 100, {"SH25": 1}), Commitments.FUNDS)
	assert_eq(Commitments.refusal(LIST, 8, 99999, {}), "SH25")
	assert_eq(Commitments.refusal(LIST, 8, 99999, {"SH25": 1}), "")


func test_a_missing_item_is_named_in_words() -> void:
	GameState.meta["Funds"] = 99999
	GameState.inventory.erase("SH25")
	var why := RunInventory.commitment_refusal(GameState, LIST)
	assert_eq(why, Text.say("commit.refuse_item", {"item": str(DataDB.get_shop_item("SH25")["name"])}))


func test_paying_spends_the_hours_the_funds_and_the_item() -> void:
	GameState.meta["Funds"] = 100000
	GameState.inventory.erase("SH25")   # PC01 now starts with the Aomori apples (the districts swapped, 2026-11-20)
	RunInventory.add_item(GameState, "SH25")
	var hours_before := WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState))
	RunInventory.pay_commitments(GameState, LIST)
	assert_eq(int(GameState.meta["Funds"]), 70000)
	assert_eq(RunInventory.item_count(GameState, "SH25"), 0)
	assert_eq(WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState)), hours_before - 2)


func test_the_label_says_what_the_choice_costs() -> void:
	var label := RunInventory.commitment_label(GameState, "Commission a study", [{"kind": "funds", "amount": 30000}])
	assert_true(label.contains("Commission a study") and label.contains("30,000"), label)
	assert_eq(RunInventory.commitment_label(GameState, "Plain", []), "Plain")


func test_what_is_paid_now_is_headed_act_now_and_what_comes_later_is_not() -> void:
	# (2026-11-02, Cameron) so an hour spent on the spot is not mistaken for a promise.
	assert_eq(RunInventory.commitment_label(GameState, "Ride along", [{"kind": "hours", "amount": 1}]),
		"Ride along (Act Now: 1 hour)")
	assert_eq(RunInventory.commitment_label(GameState, "Ride along", [{"kind": "hours", "amount": 2}]),
		"Ride along (Act Now: 2 hours)")
	var both := RunInventory.commitment_label(GameState, "Study", [{"kind": "hours", "amount": 2}, {"kind": "funds", "amount": 30000}])
	assert_true(both.contains("Act Now: 2 hours, 30,000"), both)
	var promised := RunInventory.commitment_label(GameState, "Train once", [{"kind": "promise_hours", "amount": 1, "within": 168}])
	assert_true(promised.contains("Promise:") and not promised.contains("Act Now"), promised)


func test_an_event_choice_with_a_commitment_is_refused_until_it_can_be_paid() -> void:
	for choice: Dictionary in DataDB.event_choices:
		var list := Commitments.of(choice)
		if Commitments.funds(list) <= 0:
			continue
		# A choice that hands the job to staff needs a named person (test_staff_delegation.gd).
		if not GameState.event_delegate_role(choice).is_empty():
			continue
		GameState.meta["Funds"] = 0
		var refused := RunEvents.apply_event_choice(GameState, str(choice["event_id"]), str(choice["choice"]))
		assert_false(refused["ok"], "no Funds, no choice")
		var before := Commitments.funds(list) + 5000
		GameState.meta["Funds"] = before
		var taken := RunEvents.apply_event_choice(GameState, str(choice["event_id"]), str(choice["choice"]))
		assert_true(taken["ok"])
		assert_lt(int(GameState.meta["Funds"]), before, "the Funds were paid")
		return
	fail_test("the workbook has no event choice that costs Funds")


func test_the_note_after_a_choice_says_the_hours_and_the_promise() -> void:
	# Office Hours dropped these lines, so time passed and promises were made in silence (2026-11-02).
	GameState.start_new_run("PC01")
	var list := [{"kind": "hours", "amount": 2}, {"kind": "promise_hours", "amount": 1, "within": 168}]
	var paid := RunInventory.pay_commitments(GameState, list, "Emi Takasugi")
	var note := RunInventory.commitment_note(GameState, list, paid)
	assert_true(note.begins_with("2 hours pass."), note)
	assert_true(note.contains("You promised Emi Takasugi"), note)
	assert_eq(RunInventory.commitment_note(GameState, [{"kind": "hours", "amount": 1}], []), Text.say("commit.hours_passed.one"))
	assert_eq(RunInventory.commitment_note(GameState, [], []), "")

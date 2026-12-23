extends GutTest
## Promises (2026-10-31): a choice's "Promise ..." commitment is owed later,
## kept from the Office (item handed over, or hours spent), or broken when it
## falls due unkept. Numbers come from the Balance tab.

const ITEM := {"kind": "promise_item", "item_id": "SH25", "within": 10, "for": "BO06"}
const HOURS := {"kind": "promise_hours", "amount": 2, "within": 10}
## Funds owed later (2026-11-07).
const FUNDS := {"kind": "promise_funds", "amount": 5000, "within": 10, "for": "BO06"}


func before_each() -> void:
	GameState.start_new_run("PC01")
	GameState.calendar = WeekCalendar.fresh()
	GameState.booster_standing["BO06"] = 50
	GameState.inventory.erase("SH25")


func test_a_promise_is_made_not_paid() -> void:
	var funds := int(GameState.meta["Funds"])
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	assert_eq(GameState.promises.size(), 1)
	assert_eq(str(GameState.promises[0]["for_org"]), "BO06")
	assert_eq(int(GameState.promises[0]["due_at"]), GameState.time_units + 10)
	assert_eq(int(GameState.meta["Funds"]), funds, "nothing is paid yet")
	assert_true(RunPromises.item_is_promised(GameState, "SH25"))


func test_a_promise_without_an_organization_goes_to_the_choice_s_own() -> void:
	RunInventory.pay_commitments(GameState, [HOURS], "A test", "BO12")
	assert_eq(str(GameState.promises[0]["for_org"]), "BO12")


func test_an_item_promise_is_kept_once_the_item_is_held() -> void:
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	var id := str(GameState.promises[0]["id"])
	assert_ne(RunPromises.keep_promise(GameState, id), "", "not held yet")
	RunInventory.add_item(GameState, "SH25")
	assert_eq(RunPromises.keep_promise(GameState, id), "")
	assert_eq(GameState.promises.size(), 0)
	assert_eq(RunInventory.item_count(GameState, "SH25"), 0, "the item was handed over")
	assert_eq(int(GameState.booster_standing["BO06"]), 50 + int(DataDB.balance.get("promise_kept_standing", 1)))


func test_an_hours_promise_spends_the_hours_when_kept() -> void:
	RunInventory.pay_commitments(GameState, [HOURS], "A test", "")
	var before := WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState))
	assert_eq(RunPromises.keep_promise(GameState, str(GameState.promises[0]["id"])), "")
	assert_eq(WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState)), before - 2)


func test_a_promise_falling_due_unkept_is_broken() -> void:
	var reputation := int(GameState.meta.get("Reputation", 0))
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	GameState.spend_hours(11)
	assert_eq(GameState.promises.size(), 0)
	assert_eq(GameState.promises_broken_unseen.size(), 1)
	assert_eq(int(GameState.booster_standing["BO06"]), 50 + int(DataDB.balance.get("promise_broken_standing", -3)))
	assert_lte(int(GameState.meta.get("Reputation", 0)), reputation)


## Cameron, 2026-12-02: a promise made before a level keeps counting down through it (and through every later level): the level's
## hours pass. A promise due in 10 hours, before a 4-hour level, has 6 left afterwards.
func test_a_promise_made_before_a_level_keeps_counting_through_it() -> void:
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	RunLevel.begin_level(GameState, LevelRunner.new({"level_id": "LV_PR", "stages": [
		{"seq": 1, "stage_id": "ST05", "mode": "Combat", "time_units": 4}]}))
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 0)
	assert_eq(GameState.promises.size(), 1, "not broken during the level")
	RunLevel.end_level(GameState)
	assert_eq(GameState.promises.size(), 1, "still owed when it ends")
	assert_eq(Promises.hours_left(GameState.promises[0], GameState.time_units), 6, "the level's four hours came off")
	GameState.spend_hours(7)
	assert_eq(GameState.promises.size(), 0, "and it breaks in the Office when the rest runs out")
	assert_eq(GameState.promises_broken_unseen.size(), 1)


## A level longer than the promise has left breaks it the moment the level is over (nothing breaks while the level is played).
func test_a_promise_that_falls_due_during_a_level_breaks_when_it_ends() -> void:
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	RunLevel.begin_level(GameState, LevelRunner.new({"level_id": "LV_PR", "stages": [
		{"seq": 1, "stage_id": "ST05", "mode": "Combat", "time_units": 11}]}))
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 0)
	assert_eq(GameState.promises.size(), 1, "not broken during the level")
	RunLevel.end_level(GameState)
	assert_eq(GameState.promises.size(), 0, "broken when it ends")
	assert_eq(GameState.promises_broken_unseen.size(), 1)


## A promise made during a level starts its clock when the level ends (Cameron, 2026-12-02).
func test_a_promise_made_during_a_level_counts_from_its_end() -> void:
	RunLevel.begin_level(GameState, LevelRunner.new({"level_id": "LV_PR", "stages": [
		{"seq": 1, "stage_id": "ST05", "mode": "Combat", "time_units": 6},
		{"seq": 2, "stage_id": "ST05", "mode": "Combat", "time_units": 20}]}))
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 0)
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 0)
	RunLevel.end_level(GameState)
	assert_eq(GameState.promises.size(), 1)
	assert_eq(Promises.hours_left(GameState.promises[0], GameState.time_units), 10)


## A promise made in one level keeps counting through the next: it started its clock when the first level ended.
func test_a_promise_made_in_one_level_counts_down_through_the_next() -> void:
	RunLevel.begin_level(GameState, LevelRunner.new({"level_id": "LV_PR", "stages": [
		{"seq": 1, "stage_id": "ST05", "mode": "Combat", "time_units": 3}]}))
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 0)
	RunLevel.end_level(GameState)
	assert_eq(Promises.hours_left(GameState.promises[0], GameState.time_units), 10)
	RunLevel.begin_level(GameState, LevelRunner.new({"level_id": "LV_PR2", "stages": [
		{"seq": 1, "stage_id": "ST05", "mode": "Combat", "time_units": 5}]}))
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 0)
	RunLevel.end_level(GameState)
	assert_eq(Promises.hours_left(GameState.promises[0], GameState.time_units), 5, "the second level's five hours came off")


## An abandoned level lets the deadlines run too, and the level clock is saved.
func test_abandoning_a_level_clears_its_clock_and_the_hours_count() -> void:
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	RunLevel.begin_level(GameState, LevelRunner.new({"level_id": "LV_PR", "stages": [
		{"seq": 1, "stage_id": "ST05", "mode": "Combat", "time_units": 4},
		{"seq": 2, "stage_id": "ST05", "mode": "Combat", "time_units": 4}]}))
	assert_true(GameState.to_save().has("level_clock_started"))
	RunLevel.finish_stage(GameState, LevelRunner.WON, 0, [], false, 0)
	RunLevel.abandon_level(GameState)
	assert_eq(GameState.level_clock_started, -1)
	assert_eq(Promises.hours_left(GameState.promises[0], GameState.time_units), 6, "the four hours played came off")


func test_promises_are_saved_with_the_run() -> void:
	RunInventory.pay_commitments(GameState, [ITEM], "A test", "")
	var saved := GameState.to_save()
	assert_true(saved.has("promises"))
	assert_eq((saved["promises"] as Array).size(), 1)


func test_the_hours_left_never_go_below_zero() -> void:
	assert_eq(Promises.hours_left({"due_at": 5}, 9), 0)
	assert_eq(Promises.hours_left({"due_at": 9}, 5), 4)


## Follow-ups (2026-10-31): a "Followup EVxx after H" commitment schedules the
## event for the first Office visit H game hours later.
func test_a_followup_waits_for_its_time_then_arrives_once() -> void:
	var followup := ""
	for event: Dictionary in DataDB.events:
		if str(event.get("trigger", "")) == "Followup":
			followup = str(event["event_id"])
			break
	assert_ne(followup, "", "the workbook has a Followup event")
	# A follow-up arrives at its own office (two offices, 2026-11-20): stand there.
	var here := Offices.normalize(RunScenes.get_event(GameState, followup).get("location"))
	GameState.office_location = Offices.CAPITOL if here == Offices.EITHER else here
	RunInventory.pay_commitments(GameState, [{"kind": "followup", "event_id": followup, "after": 5}])
	assert_eq(RunPromises.take_due_followup(GameState), "", "not yet")
	GameState.spend_hours(5)
	assert_eq(RunPromises.take_due_followup(GameState), followup)
	assert_eq(RunPromises.take_due_followup(GameState), "", "only once")


func test_followup_events_never_arrive_at_random_or_for_sale() -> void:
	var ctx := GameState.event_context()
	for event: Dictionary in EventEngine.eligible_random(DataDB.events, ctx):
		assert_ne(str(event.get("trigger", "")), "Followup")
	for event: Dictionary in RunEvents.buyable_events(GameState):
		assert_ne(str(event.get("trigger", "")), "Followup")


func test_a_promise_s_deadline_counts_from_after_the_choice_s_own_hours() -> void:
	# 2026-10-31: hours a choice costs on the spot pass before the promise is dated.
	var start := GameState.time_units
	RunInventory.pay_commitments(GameState, [{"kind": "hours", "amount": 2}, ITEM], "A test", "")
	assert_eq(int(GameState.promises[0]["due_at"]), start + 2 + 10)


func test_a_free_backing_extends_a_running_timer_never_shortens_it() -> void:
	# 2026-10-31: a backing granted while already held on a timer keeps the later expiry.
	var mod_id := str(DataDB.modifiers[0]["mod_id"])
	GameState.owned_modifiers = [mod_id]
	GameState.modifier_expires = {mod_id: GameState.time_units + 5}
	RunPatron._grant_backing_for(GameState, mod_id, 20)
	assert_eq(int(GameState.modifier_expires[mod_id]), GameState.time_units + 20)
	RunPatron._grant_backing_for(GameState, mod_id, 3)
	assert_eq(int(GameState.modifier_expires[mod_id]), GameState.time_units + 20)


func test_a_promise_with_its_own_kept_effects_pays_them_instead_of_the_default() -> void:
	# Event Choices' Promise Kept / Broken (2026-10-31, EV65).
	GameState.booster_standing["BO28"] = 50
	GameState.booster_standing["BO15"] = 50
	var national := int(GameState.awareness.get("national", 0))
	var terms := {"kept": [{"target": "BO28", "delta": 1}, {"target": "BO15", "delta": 2}, {"target": "National", "delta": 1}],
		"broken": [{"target": "BO28", "delta": -5}], "kept_text": "Delivered."}
	RunInventory.pay_commitments(GameState, [{"kind": "promise_item", "item_id": "SH25", "within": 10, "for": "BO15"}], "A test", "", terms)
	assert_eq(str(GameState.promises[0]["kept_text"]), "Delivered.")
	RunInventory.add_item(GameState, "SH25")
	assert_eq(RunPromises.keep_promise(GameState, str(GameState.promises[0]["id"])), "")
	assert_eq(int(GameState.booster_standing["BO28"]), 51)
	assert_eq(int(GameState.booster_standing["BO15"]), 52, "its own +2, not the default as well")
	assert_eq(int(GameState.awareness.get("national", 0)), national + 1)


func test_a_promise_with_its_own_broken_effects_charges_only_those() -> void:
	GameState.booster_standing["BO28"] = 50
	var reputation := int(GameState.meta.get("Reputation", 0))
	RunInventory.pay_commitments(GameState, [{"kind": "promise_item", "item_id": "SH25", "within": 10, "for": "BO06"}], "A test", "",
		{"broken": [{"target": "BO28", "delta": -5}, {"target": "Reputation", "delta": -1}]})
	GameState.spend_hours(11)
	assert_eq(int(GameState.booster_standing["BO28"]), 45)
	assert_eq(int(GameState.booster_standing["BO06"]), 50, "the default standing loss does not also apply")
	assert_eq(int(GameState.meta.get("Reputation", 0)), maxi(0, reputation - 1))
	assert_eq(GameState.promises_broken_unseen.size(), 1)


func test_ev65_s_promises_carry_their_own_terms() -> void:
	for row: Dictionary in DataDB.event_choices:
		if str(row.get("event_id")) == "EV65" and str(row.get("choice")) in ["A", "B"]:
			assert_true(Promises.has_own(Promises.terms_of(row), "kept"), "EV65 %s has its own kept effects" % row["choice"])
			assert_true(Promises.has_own(Promises.terms_of(row), "broken"))


func test_every_promise_in_the_workbook_says_what_keeping_it_looks_like() -> void:
	# Cameron, 2026-10-31: every promise has a Promise Kept Text.
	var missing: Array[String] = []
	for row: Dictionary in DataDB.event_choices:
		if _promises_something(row.get("commitment")) and str(row.get("promise_kept_text", "")).strip_edges() in ["", "<null>"]:
			missing.append("%s %s" % [row["event_id"], row["choice"]])
	for row: Dictionary in DataDB.visitor_questions:
		for c in ["a", "b", "c", "d"]:
			var text: Variant = row.get("promise_kept_text_" + c)
			if _promises_something(row.get("commitment_" + c)) and (text == null or str(text).is_empty()):
				missing.append("%s %s" % [row["question_id"], c])
	for row: Dictionary in DataDB.event_options:
		var text: Variant = row.get("promise_kept_text")
		if _promises_something(row.get("commitment")) and (text == null or str(text).is_empty()):
			missing.append(str(row["option_id"]))
	assert_eq(missing, [] as Array[String], "promises with no kept text")


func test_a_visitor_or_hosted_promise_keeps_its_kept_text() -> void:
	RunInventory.pay_commitments(GameState, [HOURS], "A visitor", "BO12", {"kept_text": "You followed through."})
	assert_eq(str(GameState.promises[0]["kept_text"]), "You followed through.")


# ---------------------------------------------------------------------------
# Promises to pay Funds later (Cameron, 2026-11-07)
# ---------------------------------------------------------------------------

func test_a_funds_promise_is_made_not_paid() -> void:
	var funds := int(GameState.meta["Funds"])
	RunInventory.pay_commitments(GameState, [FUNDS], "A test", "")
	assert_eq(GameState.promises.size(), 1)
	assert_eq(int(GameState.promises[0]["funds"]), 5000)
	assert_eq(int(GameState.meta["Funds"]), funds, "nothing is paid yet")


func test_a_funds_promise_is_paid_from_the_funds_on_hand_when_kept() -> void:
	GameState.meta["Funds"] = 20000
	RunInventory.pay_commitments(GameState, [FUNDS], "A test", "")
	assert_eq(RunPromises.keep_promise(GameState, str(GameState.promises[0]["id"])), "")
	assert_eq(int(GameState.meta["Funds"]), 15000)
	assert_eq(GameState.promises.size(), 0)
	assert_eq(int(GameState.booster_standing["BO06"]), 50 + int(DataDB.balance.get("promise_kept_standing", 1)))


func test_a_funds_promise_cannot_be_kept_while_short_and_says_why() -> void:
	GameState.meta["Funds"] = 100
	RunInventory.pay_commitments(GameState, [FUNDS], "A test", "")
	var promise: Dictionary = GameState.promises[0]
	assert_eq(RunPromises.promise_keep_refusal(GameState, promise), Text.say("event.refuse_funds"))
	assert_ne(RunPromises.keep_promise(GameState, str(promise["id"])), "")
	assert_eq(int(GameState.meta["Funds"]), 100, "nothing was taken")
	assert_eq(GameState.promises.size(), 1)


func test_a_funds_promise_falling_due_unpaid_is_broken() -> void:
	GameState.meta["Funds"] = 100
	RunInventory.pay_commitments(GameState, [FUNDS], "A test", "")
	GameState.spend_hours(11)
	assert_eq(GameState.promises.size(), 0)
	assert_eq(GameState.promises_broken_unseen.size(), 1)
	assert_eq(int(GameState.booster_standing["BO06"]), 50 + int(DataDB.balance.get("promise_broken_standing", -3)))


func test_a_funds_promise_reads_in_yen_in_the_choice_label_and_the_panel() -> void:
	var label := RunInventory.commitment_label(GameState, "Back it", [FUNDS])
	assert_string_contains(label, "5,000円")
	RunInventory.pay_commitments(GameState, [FUNDS], "A test", "")
	assert_string_contains(RunPromises.promise_what(GameState, GameState.promises[0]), "5,000円")


func test_a_choice_owing_hours_and_funds_gives_its_own_terms_to_the_first_only() -> void:
	var terms := {"kept": [{"target": "BO06", "delta": 4}], "broken": [{"target": "BO06", "delta": -4}]}
	RunInventory.pay_commitments(GameState, [HOURS, FUNDS], "A test", "", terms)
	assert_eq(GameState.promises.size(), 2)
	assert_true(Promises.has_own(GameState.promises[0], "kept"))
	assert_false(Promises.has_own(GameState.promises[1], "kept"), "no doubled bonus")
	assert_false(Promises.has_own(GameState.promises[1], "broken"))


func test_ev01_option_b_owes_both_its_hours_and_its_funds() -> void:
	for row: Dictionary in DataDB.event_choices:
		if str(row.get("event_id")) == "EV01" and str(row.get("choice")) == "B":
			var kinds: Array[String] = []
			for entry: Variant in Commitments.of(row):
				kinds.append(str((entry as Dictionary).get("kind")))
			assert_eq(kinds, ["promise_hours", "promise_funds"] as Array[String])
			return
	fail_test("EV01 B not found")


func _promises_something(list: Variant) -> bool:
	if not (list is Array):
		return false
	for entry: Variant in list:
		if Promises.is_promise(entry):
			return true
	return false


## Cameron, 2026-11-09: a follow-up made with a promise fires only once that
## promise is kept. It waits while the promise is open and is dropped when the
## promise breaks. A follow-up with no promise behind it fires on time.
func _a_followup_event() -> String:
	for event: Dictionary in DataDB.events:
		if str(event.get("trigger", "")) == "Followup":
			# A follow-up arrives at its own office (two offices, 2026-11-20): stand there.
			var here := Offices.normalize(event.get("location"))
			GameState.office_location = Offices.CAPITOL if here == Offices.EITHER else here
			return str(event["event_id"])
	return ""


func test_a_followup_with_a_broken_promise_never_fires() -> void:
	var followup := _a_followup_event()
	RunInventory.pay_commitments(GameState, [HOURS, {"kind": "followup", "event_id": followup, "after": 5}], "A test", "BO06")
	GameState.spend_hours(5)
	assert_eq(RunPromises.take_due_followup(GameState), "", "waits while the promise is open")
	GameState.spend_hours(6)
	assert_eq(GameState.promises.size(), 0, "the promise broke")
	assert_eq(RunPromises.take_due_followup(GameState), "", "and the follow-up was dropped")


func test_a_followup_with_a_kept_promise_fires() -> void:
	var followup := _a_followup_event()
	RunInventory.pay_commitments(GameState, [HOURS, {"kind": "followup", "event_id": followup, "after": 5}], "A test", "BO06")
	assert_eq(RunPromises.keep_promise(GameState, str(GameState.promises[0]["id"])), "")
	GameState.spend_hours(5)
	assert_eq(RunPromises.take_due_followup(GameState), followup)


func test_a_followup_with_no_promise_still_fires_on_time() -> void:
	var followup := _a_followup_event()
	RunInventory.pay_commitments(GameState, [{"kind": "followup", "event_id": followup, "after": 3}], "A test", "")
	GameState.spend_hours(3)
	assert_eq(RunPromises.take_due_followup(GameState), followup)

extends GutTest
## After Law (Version C, 2026-12-15): a law's result as a condition on a Decision! scene, an event and a level, and the statute book's
## record of the day a law was decided. Pure rules only (LawGate, DecisionScenes, EventEngine, StatuteBook).

const PASSED_DAY := 120


func _facts(result: String = "passed", day: int = PASSED_DAY) -> Dictionary:
	return {"BI58": {"result": result, "day": day}}


func test_the_cell_names_a_bill_and_a_result() -> void:
	assert_eq(LawGate.parse("BI58 passed"), {"bill": "BI58", "result": "passed"})
	assert_eq(LawGate.parse(" BI58  FAILED "), {"bill": "BI58", "result": "failed"})
	assert_true(LawGate.parse(null).is_empty())
	assert_true(LawGate.parse("").is_empty())
	assert_true(LawGate.parse("BI58 maybe").is_empty())
	assert_true(LawGate.parse("passed").is_empty())


func test_a_blank_cell_asks_for_nothing_and_a_named_law_must_have_that_result() -> void:
	assert_true(LawGate.met(null, {}))
	assert_false(LawGate.met("BI58 passed", {}), "not decided yet")
	assert_true(LawGate.met("BI58 passed", _facts("passed")))
	assert_false(LawGate.met("BI58 passed", _facts("failed")))
	assert_true(LawGate.met("BI58 failed", _facts("failed")))
	assert_eq(LawGate.day("BI58 passed", _facts()), PASSED_DAY)
	assert_eq(LawGate.day("BI57 passed", _facts()), -1)


func test_the_statute_book_notes_the_day_a_law_was_decided() -> void:
	var law := StatuteBook.entry({"bill_id": "BI58"}, {"passed": true, "totals": {}}, "aye", "LV130", 3, false, PASSED_DAY)
	var facts := StatuteBook.law_facts([law])
	assert_eq(str(facts["BI58"]["result"]), "passed")
	assert_eq(int(facts["BI58"]["day"]), PASSED_DAY)
	var older := law.duplicate()
	older.erase("enacted_day")
	assert_eq(int(StatuteBook.law_facts([older])["BI58"]["day"]), -1, "a save from before the day was noted")


func test_a_scene_after_a_law_comes_delay_days_after_it_was_decided() -> void:
	var scene := {"scene_id": "DS28", "kind": "Mandatory", "after_law": "BI58 passed", "delay": 2}
	assert_true(DecisionScenes.has_after_law(scene))
	assert_eq(DecisionScenes.due_day(scene, {}, {}, _facts()), PASSED_DAY + 2)
	assert_eq(DecisionScenes.due_day(scene, {}, {}, _facts("failed")), -1, "never when the law went the other way")
	assert_eq(DecisionScenes.due_day(scene, {}, {}, {}), -1, "not before the vote")
	var due := DecisionScenes.due_follow_ups([scene], {}, PASSED_DAY + 2, {}, _facts())
	assert_eq(due.size(), 1)
	assert_true(DecisionScenes.due_follow_ups([scene], {}, PASSED_DAY + 1, {}, _facts()).is_empty(), "the delay has not run out")
	assert_true(DecisionScenes.due_follow_ups([scene], {"DS28": {"day": PASSED_DAY, "choice": "A"}}, PASSED_DAY + 5, {}, _facts()).is_empty(), "it fires once")


func test_an_older_save_with_no_day_makes_the_scene_due_at_once() -> void:
	var scene := {"scene_id": "DS28", "kind": "Mandatory", "after_law": "BI58 passed"}
	assert_eq(DecisionScenes.due_day(scene, {}, {}, _facts("passed", -1)), 0)


func test_a_scene_without_the_cell_behaves_as_before() -> void:
	assert_false(DecisionScenes.has_after_law({"scene_id": "DS01"}))
	assert_eq(DecisionScenes.due_day({"scene_id": "DS01"}, {}), -1, "not a follow-up")


func test_an_event_waits_for_its_law() -> void:
	var random_event := {"event_id": "EV900", "trigger": "Random", "weight": 5, "available": "Both", "after_law": "BI58 passed"}
	assert_true(EventEngine.eligible_random([random_event], {"laws": {}}).is_empty())
	assert_eq(EventEngine.eligible_random([random_event], {"laws": _facts()}).size(), 1)
	assert_true(EventEngine.eligible_random([random_event], {"laws": _facts("failed")}).is_empty())
	var dated := {"event_id": "EV901", "trigger": "Dated", "on_date": "19.01.01", "after_law": "BI58 failed"}
	var today := WeekCalendar.parse_date("19.02.01")
	assert_true(EventEngine.due_dated([dated], today, []).is_empty())
	assert_eq(EventEngine.due_dated([dated], today, [], _facts("failed")).size(), 1)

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


func test_a_law_can_be_asked_for_with_its_amendment_or_without() -> void:
	var amended := {"BI58": {"result": "passed", "amended": true, "day": PASSED_DAY}}
	assert_true(LawGate.met("BI58 amended", amended) and LawGate.met("BI58 passed", amended))
	assert_false(LawGate.met("BI58 unamended", amended) or LawGate.met("BI58 failed", amended))
	assert_true(LawGate.met("BI58 unamended", _facts()) and LawGate.met("BI58 passed", _facts()))
	assert_false(LawGate.met("BI58 amended", _facts()))
	var law := {"bill_id": "BI58", "passed": true, "amended": true}
	assert_eq(StatuteBook.status_map([law]), {"BI58": LawGate.AMENDED})
	assert_eq(StatuteBook.status_map([{"bill_id": "BI58", "passed": false, "amended": true}]), {"BI58": LawGate.FAILED})


## Every article, ticker line and overheard line written for one version of a law has its counterpart, so neither version is silent.
func test_every_text_for_an_amended_law_has_one_for_the_law_as_written() -> void:
	for table: Array in [DataDB.office_ticker.filter(func(r: Dictionary) -> bool: return str(r.get("condition_type", "")) == "law") \
				.map(func(r: Dictionary) -> String: return "%s %s" % [r["condition_target"], r["condition_op"]]),
			DataDB.venue_lines.filter(func(r: Dictionary) -> bool: return r.get("after_law") != null) \
				.map(func(r: Dictionary) -> String: return str(r["after_law"]))]:
		for cell: String in table:
			if cell.ends_with(" " + LawGate.AMENDED):
				assert_true(table.has(cell.replace(LawGate.AMENDED, LawGate.UNAMENDED)), cell)
			if cell.ends_with(" " + LawGate.UNAMENDED):
				assert_true(table.has(cell.replace(LawGate.UNAMENDED, LawGate.AMENDED)), cell)


func test_the_library_has_one_article_for_a_law_the_one_for_how_it_passed() -> void:
	var docs := [{"doc_id": "A", "unlock": "law", "unlock_value": "BI58 passed"}, {"doc_id": "B", "unlock": "law", "unlock_value": "BI58 amended"},
		{"doc_id": "C", "unlock": "law", "unlock_value": "BI57 passed"}, {"doc_id": "D", "unlock": "start", "unlock_value": null}]
	var ids := func(statuses: Dictionary) -> Array: return Codex.as_voted(docs, statuses).map(func(d: Dictionary) -> String: return d["doc_id"])
	assert_eq(ids.call({}), ["A", "C", "D"], "undecided: the article to come, once")
	assert_eq(ids.call({"BI58": LawGate.PASSED}), ["A", "C", "D"])
	assert_eq(ids.call({"BI58": LawGate.AMENDED}), ["B", "C", "D"])
	assert_eq(Codex.found_by_laws(Codex.as_voted(docs, {"BI58": LawGate.AMENDED}), {"BI58": LawGate.AMENDED}), ["B"] as Array[String])
	assert_false(LawRecord.entry_for(docs[1], [{"bill_id": "BI58", "passed": true, "amended": true}]).is_empty(), "with the record under it")


## The Labor Federation's scandals (2026-12-24, Cameron): "you voted for repeal" is said only to a player who did.
func test_a_law_can_be_asked_for_with_the_players_own_vote() -> void:
	assert_eq(LawGate.parse("BI58 unamended aye"), {"bill": "BI58", "result": "unamended", "vote": "Yes"})
	assert_true(LawGate.parse("BI58 passed maybe").is_empty())
	assert_true(LawGate.parse("BI58 passed aye nay").is_empty())
	for vote: String in ["Yes", "No", "Abstain", ""]:
		var facts := {"BI58": {"result": "passed", "vote": vote, "day": PASSED_DAY}}
		assert_eq(LawGate.met("BI58 passed aye", facts), vote == "Yes", vote)
		assert_eq(LawGate.met("BI58 passed nay", facts), vote == "No", vote)
		assert_true(LawGate.met("BI58 passed", facts), vote)
	assert_eq(str(StatuteBook.law_facts([{"bill_id": "BI58", "passed": true, "player_vote": "Yes"}])["BI58"]["vote"]), "Yes")


## Every scene that lodges an accusation about "the others who voted" with the player waits for the player's own Aye, and for the law as written.
func test_a_scandal_over_a_vote_comes_only_after_that_vote() -> void:
	var checked := 0
	for scene: Dictionary in DataDB.decision_scenes:
		if not DecisionScenes.has_after_law(scene) or not str(scene.get("activates", "")).begins_with("accusation:"):
			continue
		checked += 1
		var bill := str(LawGate.parse(scene["after_law"])["bill"])
		for vote: String in ["Yes", "No", "Abstain"]:
			for amended: bool in [false, true]:
				var law := {"bill_id": bill, "passed": true, "player_vote": vote, "amended": amended, "enacted_day": PASSED_DAY}
				var due := DecisionScenes.due_day(scene, {}, {}, StatuteBook.law_facts([law]))
				assert_eq(due >= 0, vote == "Yes" and not amended, "%s %s amended=%s" % [scene["scene_id"], vote, amended])
	assert_gt(checked, 0)

extends GutTest
## The talk of the day (2026-12-25, Cameron): a few open topics and a few undecided bills have lines on the ticker and in the hallways, and
## the rest wait their turn (DailyTalk, RunTalk).


func before_each() -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


func _talk(facts: Dictionary) -> Dictionary:
	var topics: Array = facts.keys().filter(func(key: Variant) -> bool: return str(key).begins_with("topic:"))
	var bills: Array = facts.keys().filter(func(key: Variant) -> bool: return str(facts[key]) == LawGate.PENDING)
	return {"topics": topics, "bills": bills}


func test_the_same_few_all_day_and_others_later() -> void:
	var ids := range(40).map(func(n: int) -> String: return "TP%02d" % n)
	var first := DailyTalk.pick(ids, 5, 7, 100)
	assert_eq(first.size(), 5)
	assert_eq(DailyTalk.pick(ids, 5, 7, 100), first, "a reload tells the same")
	var seen := {}
	for day in range(100, 160):
		for id: String in DailyTalk.pick(ids, 5, 7, day):
			seen[id] = true
	assert_eq(seen.size(), ids.size(), "everything has its day")
	assert_eq(DailyTalk.pick(["TP01"], 5, 7, 100).size(), 1, "fewer when fewer are open")
	assert_eq(DailyTalk.pick(ids, 0, 7, 100), [] as Array[String])


func test_a_level_that_opens_at_noon_changes_at_most_one() -> void:
	var ids := range(20).map(func(n: int) -> String: return "TP%02d" % n)
	var before := DailyTalk.pick(ids, 5, 3, 50)
	var after := DailyTalk.pick(ids + ["TP99"], 5, 3, 50)
	assert_lt(before.filter(func(id: String) -> bool: return not after.has(id)).size(), 2)


func test_the_run_talks_about_open_topics_and_undecided_bills() -> void:
	var talk := _talk(GameState.ticker_facts())
	assert_eq(talk["topics"].size(), Levers.whole("talk_topics_per_day"))
	assert_eq(talk["bills"].size(), Levers.whole("talk_bills_per_day"))
	var open: Array[String] = RunTalk.open_topics(GameState)
	for key: String in talk["topics"]:
		assert_has(open, key.trim_prefix("topic:"))


func test_a_hidden_level_is_not_talked_about() -> void:
	var hidden: Array = DataDB.levels.filter(func(l: Dictionary) -> bool:
		return l.get("topic") != null and not GameState.is_event_only(l) and not RunLevel.is_level_discovered(GameState, l))
	assert_gt(hidden.size(), 0)
	var level: Dictionary = hidden[0]
	assert_does_not_have(RunTalk.open_topics(GameState), str(level["topic"]))
	GameState.discovered_levels.append(str(level["level_id"]))
	if RunLevel.level_is_for_player(GameState, level) and GameState.in_season(level) and RunLevel.level_law_open(GameState, level):
		assert_has(RunTalk.open_topics(GameState), str(level["topic"]))


func test_an_event_only_topic_is_talked_about_once_its_event_has_come() -> void:
	var checked := 0
	for level: Dictionary in DataDB.levels:
		if level.get("topic") == null or not GameState.is_event_only(level) or GameState.is_retired(level):
			continue
		var topic := str(level["topic"])
		var starts: Array = DataDB.event_choices.filter(func(c: Dictionary) -> bool: return GameState.event_choice_level(c) == str(level["level_id"]))
		assert_gt(starts.size(), 0, "%s has an event" % level["level_id"])
		assert_does_not_have(RunTalk.open_topics(GameState), topic, "nobody knows yet")
		var event_id := str(starts[0]["event_id"])
		var answers: Array = EventEngine.choices_for(DataDB.event_choices, event_id)
		var quiet: Array = answers.filter(func(c: Dictionary) -> bool: return GameState.event_choice_level(c).is_empty())
		GameState.meta["Funds"] = 500000
		RunEvents.apply_event_choice(GameState, event_id, str((quiet if not quiet.is_empty() else answers)[0]["choice"]))
		assert_has(RunTalk.open_topics(GameState), topic, "out, even when the player said nothing")
		var heard := false
		for day in 120:
			GameState.calendar["week"] = day
			heard = heard or GameState.ticker_facts().has("topic:" + topic)
		assert_true(heard, "%s has its day" % topic)
		checked += 1
	assert_gt(checked, 0)


func test_a_bill_is_pending_only_until_its_vote() -> void:
	var bill_id: String = RunTalk.open_bills(GameState)[0]
	GameState.statute_book.append(StatuteBook.entry(DataDB.get_bill(bill_id), {"passed": true, "totals": {}}, "Yes", "", 0))
	assert_does_not_have(RunTalk.open_bills(GameState), bill_id)
	assert_ne(str(GameState.ticker_facts().get(bill_id, "")), LawGate.PENDING)


func test_the_lines_follow_the_day() -> void:
	var topic := {"condition_type": "topic", "condition_target": "TP01"}
	var bill := {"condition_type": "law", "condition_target": "BI01", "condition_op": LawGate.PENDING}
	var hall := {"line_id": "x", "after_law": "BI01 pending"}
	assert_true(OfficeNotices.condition_met(topic, {}, {}, {"topic:TP01": "open"}))
	assert_false(OfficeNotices.condition_met(topic, {}, {}, {"topic:TP02": "open"}))
	assert_true(OfficeNotices.condition_met(bill, {}, {}, {"BI01": LawGate.PENDING}))
	assert_true(VenueLines.line_ok(hall, {"laws": {"BI01": LawGate.PENDING}}))
	for status: String in ["", LawGate.PASSED, LawGate.FAILED, LawGate.AMENDED]:
		assert_false(OfficeNotices.condition_met(bill, {}, {}, {"BI01": status}))
		assert_false(VenueLines.line_ok(hall, {"laws": {"BI01": status}}))
	for word: String in LawGate.WORDS:
		assert_false(LawGate.fits(word, LawGate.PENDING), "an undecided bill is no result")


func test_every_topic_and_open_bill_has_its_lines() -> void:
	assert_gt(DataDB.topics.size(), 0)
	for id: String in DataDB.topics:
		var fits := func(row: Dictionary) -> bool: return row.get("condition_type") == "topic" and str(row.get("condition_target")) == id
		assert_true(DataDB.office_ticker.any(fits), "%s has a ticker line" % id)
		assert_true(DataDB.venue_lines.any(fits), "%s has a hallway line" % id)

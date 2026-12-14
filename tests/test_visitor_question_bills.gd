extends GutTest
## A Visitor Questions row with a Bill ID is asked only in that bill's level (Cameron, 2026-12-14).
## Reads the workbook's own rows; no typed question text.


func _scoped_rows() -> Array:
	return DataDB.visitor_questions.filter(func(q: Dictionary) -> bool:
		return q.get("bill_ids") is Array and not (q["bill_ids"] as Array).is_empty())


func test_some_questions_are_scoped_to_a_bill() -> void:
	assert_gt(_scoped_rows().size(), 0, "BI53's visitor questions carry a Bill ID")


func test_a_scoped_question_is_hidden_outside_its_bill() -> void:
	for row: Dictionary in _scoped_rows():
		for vid: String in (row["visitor_ids"] as Array):
			var general_ids: Array = DataDB.get_questions_for_visitor(vid).map(func(q: Dictionary) -> String: return str(q["question_id"]))
			assert_false(general_ids.has(row["question_id"]), "%s is not general for %s" % [row["question_id"], vid])
			var other: Array = DataDB.get_questions_for_visitor(vid, "BI_NOT_THIS_ONE").map(func(q: Dictionary) -> String: return str(q["question_id"]))
			assert_false(other.has(row["question_id"]), "%s is not asked in another bill's level" % row["question_id"])


func test_a_scoped_question_is_offered_in_its_bill() -> void:
	for row: Dictionary in _scoped_rows():
		var bill: String = (row["bill_ids"] as Array)[0]
		for vid: String in (row["visitor_ids"] as Array):
			var ids: Array = DataDB.get_questions_for_visitor(vid, bill).map(func(q: Dictionary) -> String: return str(q["question_id"]))
			assert_true(ids.has(row["question_id"]), "%s is asked in %s's level" % [row["question_id"], bill])


func test_the_draw_prefers_the_bills_own_question() -> void:
	for row: Dictionary in _scoped_rows():
		var bill: String = (row["bill_ids"] as Array)[0]
		var level_id := ""
		for level: Dictionary in DataDB.levels:
			if str(DataDB.get_floor_vote(str(level["level_id"])).get("bill_id", "")) == bill:
				level_id = str(level["level_id"])
				break
		if level_id.is_empty():
			continue
		for vid: String in (row["visitor_ids"] as Array):
			for _i in range(10):
				var drawn := BattleSetup._question_for_visitor(vid, level_id)
				assert_true((drawn.get("bill_ids", []) as Array).has(bill), "%s draws a %s question in its level" % [vid, bill])

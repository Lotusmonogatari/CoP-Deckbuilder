extends GutTest
## Each new bill level opens with its own Office Hours, and its own visitor
## (2026-10-14) is always one of the people who come.


func test_every_new_bill_level_seats_its_own_visitor_first() -> void:
	var seen := 0
	for n in range(63, 83):
		var level_id := "LV%d" % n
		var level := BattleSetup.expand_level(DataDB.get_level(level_id))
		var stage: Dictionary = level["stages"][0]
		assert_eq(stage["mode"], "Non-combat", "%s opens with Office Hours" % level_id)
		var ids: Array = []
		for visitor: Dictionary in stage["visitors"]:
			ids.append(visitor["visitor_id"])
			assert_false((visitor.get("question", {}) as Dictionary).is_empty(), "%s has a question" % visitor["visitor_id"])
		var pinned := ""
		for row: Dictionary in DataDB.level_visitor_overrides:
			if row["level_id"] == level_id:
				pinned = row["visitor_id"]
		assert_ne(pinned, "", "%s has a pin" % level_id)
		assert_true(ids.has(pinned), "%s's own visitor appears" % level_id)
		seen += 1
	assert_eq(seen, 20)


func test_a_bills_own_visitor_only_comes_to_that_bills_office_hours() -> void:
	var own := DataDB.get_visitor("VI40")
	var asks_about: Array = []      # another bill may send for them, when they have a question about it (2026-12-25)
	for question: Dictionary in DataDB.visitor_questions:
		if (question["visitor_ids"] as Array).has("VI40"):
			asks_about.append_array(question["bill_ids"] if question["bill_ids"] is Array else [""])
	for stage_id: String in own["stages"]:
		for level: Dictionary in DataDB.levels:
			var parts := range(1, 11).map(func(n: int) -> String: return str(level.get("stage_%d" % n, "")))
			if parts.has(stage_id):
				assert_true(parts.any(func(part: String) -> bool: return asks_about.has(part)), "%s, where they have a question" % level["level_id"])
	assert_true(DataDB.get_visitor("VI01")["stages"].has("ST101"), "general visitors also come")

extends GutTest
## VI175 to VI194 (2026-11-29, Cameron's "6 questions each"): the two party whips and the 18 area characters promoted to visitors
## each ask six draft questions; VI177 to VI194 also carry rooms, a reward and a penalty.

const WHIPS := ["VI175", "VI176"]


func _new_people() -> Array[String]:
	var ids: Array[String] = []
	for n in range(177, 195):
		ids.append("VI%d" % n)
	return ids


func test_every_new_visitor_asks_six_questions() -> void:
	var ids: Array[String] = _new_people()
	ids.append_array(WHIPS)
	for id: String in ids:
		assert_false(DataDB.get_visitor(id).is_empty(), id)
		assert_eq(DataDB.get_questions_for_visitor(id).filter(func(q: Dictionary) -> bool: return int(str(q["question_id"]).substr(2)) <= 581).size(), DataDB.get_questions_for_visitor("VI170").filter(func(q: Dictionary) -> bool: return int(str(q["question_id"]).substr(2)) <= 581).size(), "%s asks as many questions as VI170 does" % id)


func test_the_eighteen_people_have_rooms_a_reward_and_a_penalty() -> void:
	for id: String in _new_people():
		var visitor := DataDB.get_visitor(id)
		assert_false((visitor.get("stages", []) as Array).is_empty(), "%s has rooms" % id)
		assert_false((visitor.get("reward", []) as Array).is_empty(), "%s has a reward" % id)
		assert_false((visitor.get("penalty", []) as Array).is_empty(), "%s has a penalty" % id)


func test_the_friendly_choice_is_the_marked_right_one_and_positions_vary() -> void:
	var letters: Dictionary = {}
	var ids: Array[String] = _new_people()
	ids.append_array(WHIPS)
	for id: String in ids:
		for question: Dictionary in DataDB.get_questions_for_visitor(id):
			if int(str(question["question_id"]).substr(2)) < 468 or int(str(question["question_id"]).substr(2)) > 581:
				continue   # the whips' three earlier questions are not part of this batch
			letters[str(question["correct_choice"])] = true
			var effects: Array = question.get("effects_%s" % str(question["correct_choice"]).to_lower(), [])
			assert_true(OfficeHoursEngine.net_delta(effects) >= 2.0, "%s: the right choice pleases" % question["question_id"])
	assert_eq(letters.size(), 4, "the right answer sits in every position")

extends GutTest
## The staff's week in the new week's report (2026-12-24): no daily report; the week's days are added up and told once.

const POOL := [{"uid": "T0", "task_id": "TKx", "title": "Return a reporter's call", "target_name": ""}]


func _result(undone: bool, reputation: int) -> Dictionary:
	return {"lines": [{"staff_id": "SF15", "uid": "T0", "fit": "strong", "effects": []}] if not undone else [],
		"undone": [{"uid": "T0", "effects": [{"name": "Reputation", "amount": -1}]}] if undone else [],
		"meta": {"Reputation": reputation}, "xp": 2, "awareness": {"District": 1, "National": 0}, "standing": {}, "loyalty": {}, "full_days": {}, "time_off_unused": undone}


func _texts(rows: Array[Control]) -> String:
	var out: Array[String] = []
	for row: Control in rows:
		add_child_autofree(row)
		for label: Node in ([row] if row is Label else []) + row.find_children("*", "Label", true, false):
			out.append((label as Label).text)
	return "\n".join(out)


func test_days_add_up_and_the_same_undone_task_is_counted_not_repeated() -> void:
	var week := StaffWeek.add_day(StaffWeek.add_day(StaffWeek.add_day({}, _result(true, -1), POOL), _result(true, -1), POOL), _result(false, 3), POOL)
	assert_eq(week["days"], 3)
	assert_eq(week["meta"], {"Reputation": 1})
	assert_eq(week["xp"], 6)
	assert_eq(week["time_off_unused"], 2)
	assert_eq((week["undone"] as Dictionary).size(), 1)
	var gone: Dictionary = (week["undone"] as Dictionary).values()[0]
	assert_eq([gone["count"], gone["effects"]], [2, {"Reputation": -2}])
	assert_eq(week["people"], {"SF15": {"tasks": 1, "strong": 1, "poor": 0, "time_off": 0}})


func test_a_week_that_was_saved_adds_up_the_same() -> void:
	var one := StaffWeek.add_day({}, _result(true, -1), POOL)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(one))
	var look := OfficeFrameStyles.look()
	assert_eq(_texts(StaffWeekReportView.rows(StaffWeek.add_day(saved, _result(false, 3), POOL), [], look)),
		_texts(StaffWeekReportView.rows(StaffWeek.add_day(one, _result(false, 3), POOL), [], look)))


func test_what_was_left_undone_comes_first_and_says_how_often() -> void:
	var week := StaffWeek.add_day(StaffWeek.add_day({}, _result(true, -1), POOL), _result(true, -1), POOL)
	var rows := StaffWeekReportView.rows(week, [], OfficeFrameStyles.look())
	assert_eq(str(rows[0].name), "DecisionBlock")
	assert_eq(str(rows[1].name), "StaffWeekChanged")
	assert_string_contains(_texts(rows), Text.say("staffweek.undone_times", {"title": "Return a reporter's call", "count": 2,
		"penalty": StaffAssignmentsView.effects_text([{"name": "Reputation", "amount": -2}])}))


func test_a_week_with_nothing_to_tell_adds_no_rows() -> void:
	assert_eq(StaffWeekReportView.rows({}, [], OfficeFrameStyles.look()).size(), 0)


func test_the_bills_card_gives_one_total_a_person_and_each_reason() -> void:
	var bill: Dictionary = DataDB.floor_votes.values()[0]
	var id := str(bill["bill_id"])
	var rows := StaffWeekReportView.rows({}, [{"staff_id": "SF15", "amount": 1, "kind": RunStaffBills.LEAN, "bill_id": id},
		{"staff_id": "SF15", "amount": -2, "kind": RunStaffBills.VOTE, "bill_id": id}], OfficeFrameStyles.look())
	var shown := _texts(rows)
	assert_string_contains(shown, Text.say("event.link.staff_loyalty_one", {"name": str(DataDB.get_staff("SF15")["name"]), "change": "-1"}))
	assert_string_contains(shown, Text.say("staffweek.bill_lean", {"bill": str(bill["bill_name"]), "count": "+1"}))
	assert_string_contains(shown, Text.say("staffweek.bill_vote", {"bill": str(bill["bill_name"]), "count": "-2"}))

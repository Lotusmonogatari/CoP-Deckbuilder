extends GutTest
## The staff's Day report (2026-12-20): what was left undone comes first, what changed shows before and after with its cause.


func _report() -> Dictionary:
	var pool := [{"uid": "u1", "task_id": "T", "title": "Return a reporter's call", "target_name": ""}]
	return {"date": "18.12.03", "pool": pool,
		"result": {"lines": [], "undone": [{"uid": "u1", "effects": [{"name": "Reputation", "amount": -1}]}], "meta": {"Reputation": -1},
			"xp": 0, "awareness": {}, "standing": {}, "loyalty": {}, "full_days": {}, "time_off_unused": false},
		"before_meta": {"Reputation": 25}, "after_meta": {"Reputation": 24}, "before_xp": 0, "after_xp": 0}


func test_the_attention_block_comes_before_what_changed() -> void:
	var frame := StaffDayReportView.frame(_report())
	add_child_autofree(frame)
	var body := frame.body()
	var block := body.find_child("DecisionBlock", true, false)
	var changed := body.find_child("DayChanged", true, false)
	assert_not_null(block, "undone tasks have a block")
	assert_not_null(changed)
	assert_lt(block.get_index(), changed.get_index(), "attention first")


func test_a_change_shows_before_after_and_its_cause() -> void:
	var frame := StaffDayReportView.frame(_report())
	add_child_autofree(frame)
	var texts: Array[String] = []
	for label: Node in frame.body().find_children("*", "Label", true, false):
		texts.append((label as Label).text)
	var joined := "\n".join(texts)
	assert_true(joined.contains(Text.say("dayreport.change_line", {"name": "Reputation", "before": 25, "after": 24, "delta": "-1"})))
	assert_true(joined.contains(Text.say("dayreport.cause", {"tasks": "Return a reporter's call"})))


func test_a_day_with_nothing_undone_has_no_attention_block() -> void:
	var report := _report()
	report["result"]["undone"] = []
	var frame := StaffDayReportView.frame(report)
	add_child_autofree(frame)
	assert_null(frame.body().find_child("DecisionBlock", true, false))

extends GutTest
## Buttons that say yes to something that cannot be taken back wait a moment (Balance "Commit: Hold Seconds", 2026-12-30, Cameron).

var _was := ""


func before_each() -> void:
	_was = OS.get_environment("COP_NO_CONTINUE_DELAY")
	OS.unset_environment("COP_NO_CONTINUE_DELAY")


func after_each() -> void:
	if not _was.is_empty():
		OS.set_environment("COP_NO_CONTINUE_DELAY", _was)


func test_a_question_card_holds_its_yes_and_leaves_back_alone() -> void:
	var panel := Overlay.new()
	add_child_autofree(panel)
	panel.ask("Title", [] as Array[Control], "Yes", func() -> void: pass)
	assert_true(panel._confirm.disabled, "yes waits")
	assert_eq(panel._confirm.text, Text.say("outcome.hold_hint"), "and says so")
	assert_false(panel._back.disabled, "the way out never waits")
	await wait_seconds(Levers.num("commit_hold_seconds") + 0.2)
	assert_false(panel._confirm.disabled, "then it can be pressed")
	assert_eq(panel._confirm.text, "Yes")


func test_an_old_wait_never_touches_the_next_card() -> void:
	var panel := Overlay.new()
	add_child_autofree(panel)
	panel.ask("Title", [] as Array[Control], "Yes", func() -> void: pass)
	panel.close()
	panel.open_card({"title": "Another", "body": [] as Array[Control]}, "Not enough hours", "", false)
	await wait_seconds(Levers.num("commit_hold_seconds") + 0.2)
	assert_true(panel._confirm.disabled, "a button that is refused stays refused")
	assert_eq(panel._confirm.text, "Not enough hours")

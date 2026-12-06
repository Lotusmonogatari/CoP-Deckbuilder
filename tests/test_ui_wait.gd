extends GutTest
## UiWait (tests/interaction/ui_wait.gd, 2026-12-06): the click tests wait for the screen instead of sleeping.
## These checks prove the helper itself: it returns the moment its fact is true, gives up on time, and tells a control
## that has come to rest from one that keeps moving, a hidden one or a missing one.


func test_until_returns_at_once_when_the_fact_is_already_true() -> void:
	var started := Time.get_ticks_msec()
	var ok: bool = await UiWait.until(get_tree(), func() -> bool: return true)
	assert_true(ok)
	assert_lt(Time.get_ticks_msec() - started, 500, "no waiting when there is nothing to wait for")


func test_until_waits_for_a_fact_that_becomes_true_later() -> void:
	var state := {"frames": 0}
	var ok: bool = await UiWait.until(get_tree(), func() -> bool:
		state["frames"] += 1
		return state["frames"] >= 5)
	assert_true(ok)
	assert_gte(state["frames"], 5)


func test_until_gives_up_at_the_timeout() -> void:
	var started := Time.get_ticks_msec()
	var ok: bool = await UiWait.until(get_tree(), func() -> bool: return false, 0.2)
	assert_false(ok)
	assert_lt(Time.get_ticks_msec() - started, 2000)


func test_a_still_control_settles() -> void:
	var button := Button.new()
	button.size = Vector2(100, 50)
	add_child_autofree(button)
	var ok: bool = await UiWait.settled(get_tree(), button)
	assert_true(ok, "a control that never moves comes to rest")


func test_a_moving_control_does_not_settle_until_it_stops() -> void:
	var button := Button.new()
	button.size = Vector2(100, 50)
	add_child_autofree(button)
	var state := {"left": 12}
	# Move the control every frame for 12 frames, then leave it.
	var mover := Timer.new()
	add_child_autofree(mover)
	var step := func() -> void:
		if state["left"] > 0:
			state["left"] -= 1
			button.position.x += 5.0
	get_tree().process_frame.connect(step)
	var ok: bool = await UiWait.settled(get_tree(), button, 3.0)
	get_tree().process_frame.disconnect(step)
	assert_true(ok)
	assert_eq(state["left"], 0, "it waited until the control had stopped moving")


func test_a_control_that_never_stops_is_reported_not_waited_on_forever() -> void:
	var button := Button.new()
	button.size = Vector2(100, 50)
	add_child_autofree(button)
	var step := func() -> void:
		button.position.x += 3.0
	get_tree().process_frame.connect(step)
	var ok: bool = await UiWait.settled(get_tree(), button, 0.3)
	get_tree().process_frame.disconnect(step)
	assert_false(ok)


func test_a_hidden_or_missing_control_returns_false_at_once() -> void:
	var hidden := Button.new()
	add_child_autofree(hidden)
	hidden.visible = false
	var hidden_ok: bool = await UiWait.settled(get_tree(), hidden)
	assert_false(hidden_ok)
	var missing_ok: bool = await UiWait.settled(get_tree(), null)
	assert_false(missing_ok)

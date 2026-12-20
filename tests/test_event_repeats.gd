extends GutTest
## Is Repeatable, Activation Duration and Repeat Duration Gap on the Events tab (Cameron, 2026-12-20).

func _event(extra: Dictionary = {}) -> Dictionary:
	var event := {"event_id": "EVX", "trigger": "Random", "available": "Both", "weight": 5, "hours": 1}
	event.merge(extra, true)
	return event


func _ctx(fired: int = 0, last_day: int = -1, today: int = 100) -> Dictionary:
	var ctx := {"weekend": false, "now": 0, "last_at": {}, "default_cooldown": 0, "today": today, "fired": {}}
	if fired > 0:
		ctx["fired"] = {"EVX": {"count": fired, "last_day": last_day}}
		ctx["last_at"] = {"EVX": 0}
	return ctx


func test_a_random_event_with_a_blank_cell_arrives_once() -> void:
	assert_eq(EventEngine.repeats_allowed(_event()), 0)
	assert_eq(EventEngine.eligible_random([_event()], _ctx()).size(), 1)
	assert_eq(EventEngine.eligible_random([_event()], _ctx(1)).size(), 0)


func test_no_means_once_a_run() -> void:
	var event := _event({"is_repeatable": "No"})
	assert_eq(EventEngine.eligible_random([event], _ctx(1)).size(), 0)


func test_a_number_is_how_many_repeats_follow_the_first_showing() -> void:
	var event := _event({"is_repeatable": "2"})
	assert_eq(EventEngine.eligible_random([event], _ctx(1)).size(), 1)
	assert_eq(EventEngine.eligible_random([event], _ctx(2)).size(), 1)
	assert_eq(EventEngine.eligible_random([event], _ctx(3)).size(), 0)


func test_the_gap_in_weeks_holds_a_repeat_back() -> void:
	var event := _event({"is_repeatable": "3", "repeat_gap_weeks": 2})
	assert_eq(EventEngine.eligible_random([event], _ctx(1, 100, 110)).size(), 0)
	assert_eq(EventEngine.eligible_random([event], _ctx(1, 100, 114)).size(), 1)


func test_activation_duration_bounds_the_dates() -> void:
	var event := _event({"activation_duration": "18.11.01 to 18.11.30"})
	var inside := WeekCalendar.parse_date("18.11.15")
	var before := WeekCalendar.parse_date("18.10.31")
	var after := WeekCalendar.parse_date("18.12.01")
	assert_eq(EventEngine.eligible_random([event], _ctx(0, -1, inside)).size(), 1)
	assert_eq(EventEngine.eligible_random([event], _ctx(0, -1, before)).size(), 0)
	assert_eq(EventEngine.eligible_random([event], _ctx(0, -1, after)).size(), 0)


func test_a_non_random_event_with_a_blank_cell_is_unlimited() -> void:
	var event := _event({"trigger": "Buyable"})
	assert_eq(EventEngine.repeats_allowed(event), -1)


func test_an_event_shown_before_the_log_existed_counts_once() -> void:
	var ctx := _ctx()
	ctx["last_at"] = {"EVX": 0}
	assert_eq(EventEngine.times_fired(_event(), ctx), 1)

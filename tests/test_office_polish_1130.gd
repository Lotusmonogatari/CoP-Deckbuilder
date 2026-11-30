extends GutTest
## Cameron's 2026-11-30 Office notes: the payments box stacks dues over wages and no longer names who goes unpaid; the Events screen carries the
## whip's Directive with the live change beside its goal.

const PAY := {"short_by": 18000, "unpaid_dues": false, "unpaid": ["Isela Kobayashi", "Hiroki Shitamachi"]}


func test_the_box_says_how_short_but_not_who() -> void:
	var box_line := WeekPaymentsView.short_line(PAY, false)
	assert_false(box_line.is_empty(), "it still says Funds are short")
	assert_false(box_line.contains("Isela"), "and no longer lists who goes unpaid: %s" % box_line)


func test_the_breakdown_still_names_who_goes_unpaid() -> void:
	assert_true(WeekPaymentsView.short_line(PAY).contains("Isela Kobayashi"))


func test_no_shortfall_is_an_empty_line_either_way() -> void:
	assert_eq(WeekPaymentsView.short_line({"short_by": 0, "unpaid_dues": false, "unpaid": []}, false), "")


func test_the_two_parts_are_on_separate_lines() -> void:
	var parts := Text.say("office.week_payments_parts", {"dues": "None", "wages": "18,000円"})
	assert_eq(parts.split("\n").size(), 2, "dues over wages: %s" % parts)


func _view(moved: int, target: int) -> Dictionary:
	return {"whip": "Whip Name", "whip_title": "Chief Party Whip", "whip_id": "OP00", "cue": "A cue.", "booster": "Some Group", "target": target,
		"moved": moved, "on_track": false, "reward": [], "penalty": []}


func test_the_events_directive_card_shows_goal_and_live_change() -> void:
	var card := EventsView.directive_card(OfficeFrameStyles.look(), _view(4, 10))
	add_child_autofree(card)
	assert_not_null(card.find_child("WhipPicture", true, false), "the whip's picture")
	assert_not_null(card.find_child("WhipCue", true, false), "the direction's flavor text")
	assert_string_contains((card.find_child("DirectiveGoal", true, false) as Label).text, "Some Group")
	var change := card.find_child("DirectiveChange", true, false)
	var shown: String = change.text if change is Button else (change.find_child("*", true, false) as Label).text if change != null else ""
	assert_string_contains(shown, "+4")


func test_a_fall_is_shown_with_its_sign() -> void:
	var card := EventsView.directive_card(OfficeFrameStyles.look(), _view(-3, -5))
	add_child_autofree(card)
	var change := card.find_child("DirectiveChange", true, false) as Button
	assert_not_null(change)
	assert_string_contains(change.text, "-3")

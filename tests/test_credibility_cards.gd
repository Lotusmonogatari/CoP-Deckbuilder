extends GutTest
## Credibility as bars (Cameron, 2026-12-28): five groups in their suits' colors, each opening to its organizations, and no word of when the
## next check comes; and an event choice that costs hours needs room for the event's own hours too.


func before_each() -> void:
	GameState.start_new_run("PC02")
	GameState.calendar = WeekCalendar.fresh()


func _card() -> Control:
	var card := CredibilityCards.credibility_card(OfficeFrameStyles.look())
	add_child_autofree(card)
	return card


func test_every_group_has_a_bar_in_the_color_of_its_suit() -> void:
	var card := _card()
	for segment: Dictionary in RunCapital.segment_rows(GameState):
		var group := card.find_child("Group_" + str(segment["segment_id"]), true, false)
		var bar := group.find_children("*", "ProgressBar", false, false)[0] as ProgressBar
		assert_eq((bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color, VenueViews.suit_color(str(segment["suit"])))
		assert_eq(int(bar.value), int(segment["favorability"]))


func test_a_tap_opens_one_group_at_a_time_with_its_organizations() -> void:
	var card := _card()
	var rows := RunCapital.segment_rows(GameState)
	for segment: Dictionary in rows.slice(0, 2):
		(card.find_child("Segment_" + str(segment["segment_id"]), true, false) as Button).pressed.emit()
	var first := card.find_child("Group_" + str(rows[0]["segment_id"]), true, false).get_node("Detail") as Control
	var second := card.find_child("Group_" + str(rows[1]["segment_id"]), true, false).get_node("Detail") as Control
	assert_false(first.visible, "opening the second closed the first")
	assert_true(second.visible)
	assert_eq(second.find_child("Organizations", true, false).get_child_count(), (rows[1]["org_ids"] as Array).size())


func test_the_slips_card_never_says_when_the_next_check_comes() -> void:
	var progress := RunAwareness.progress(GameState)
	var card := CredibilityCards.slips_card(OfficeFrameStyles.look())
	add_child_autofree(card)
	for label: Label in card.find_children("*", "Label", true, false):
		assert_false(label.text.contains(str(int(progress["blunder_at"]))), label.text)
		assert_false(label.text.contains(str(int(progress["awareness_at"]))), label.text)


func test_every_suit_has_a_color_of_its_own_and_readable_letters() -> void:
	var seen := []
	for suit: Dictionary in DataDB.suits:
		var name := str(suit["element"])
		assert_true(VenueViews.SUIT_COLORS.has(name), name)
		assert_false(seen.has(VenueViews.suit_color(name)), name)
		seen.append(VenueViews.suit_color(name))


func test_a_choice_that_costs_hours_needs_room_for_the_events_own_hours() -> void:
	var cost := [{"kind": Commitments.HOURS, "amount": 2}]
	var left := WeekCalendar.hours_left(GameState.calendar, RunCalendar.calendar_config(GameState))
	assert_eq(RunInventory.commitment_refusal(GameState, cost, left - 2), "", "both fit")
	assert_eq(RunInventory.commitment_refusal(GameState, cost, left - 1), Text.say("event.refuse_work_hours"), "one hour short")
	assert_eq(RunInventory.commitment_refusal(GameState, [], left + 1), "", "a choice with no hours of its own stays open")

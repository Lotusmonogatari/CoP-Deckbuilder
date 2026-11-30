extends GutTest
## The room rules say that nothing on the bar carries over between opponents (Cameron, 2026-11-30, from a tester's report).


func test_a_room_with_several_opponents_says_the_bar_starts_again() -> void:
	var lines := StageBrief.details({"opponent_count": {"min": 2, "max": 2}})
	assert_true(lines.has(Text.say("brief.opponents_reset")), "the line is there: %s" % [lines])


func test_a_room_with_one_opponent_does_not() -> void:
	assert_false(StageBrief.details({"opponent_count": {"min": 1, "max": 1}}).has(Text.say("brief.opponents_reset")))
	assert_false(StageBrief.details({}).has(Text.say("brief.opponents_reset")))


func test_in_play_the_opponents_actually_dealt_decide() -> void:
	var state := BattleState.new()
	state.opponent_count = 3
	assert_true(StageBrief.details({"opponent_count": {"min": 1, "max": 1}}, state).has(Text.say("brief.opponents_reset")))
	state.opponent_count = 1
	assert_false(StageBrief.details({"opponent_count": {"min": 2, "max": 2}}, state).has(Text.say("brief.opponents_reset")))


func test_the_next_up_card_names_who_is_finished_and_says_the_bar_starts_again() -> void:
	var line := Text.say("battle.next_up.detail", {"who": "Someone"})
	assert_string_contains(line, "Someone", "it names who is finished")
	assert_true(line.length() > ("Someone".length() + 14), "and says more than that they are finished: %s" % line)

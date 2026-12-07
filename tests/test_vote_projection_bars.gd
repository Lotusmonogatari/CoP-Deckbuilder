extends GutTest
## The projection bars and their words (2026-12-07): the parts add up to the house, a whipped block sits beside its own bucket, the black
## band is last, and a close call says so.


func _shown(choice: String, whipped: int, half: int) -> Dictionary:
	return VoteRead.display({"Yes": 48, "No": 45, "Abstain": 8}, choice, whipped, half, 0)


func _votes(parts: Array[Dictionary]) -> int:
	var total := 0
	for part: Dictionary in parts:
		total += int(part["votes"])
	return total


func test_the_parts_add_up_to_the_house() -> void:
	for half in [0, 5, 16]:
		assert_eq(_votes(VoteProjectionBars.segments(_shown("Yes", 2, half))), 101)


func test_the_black_doubt_is_the_last_part_and_a_whipped_block_comes_before_its_bucket() -> void:
	var parts := VoteProjectionBars.segments(_shown("No", 3, 6))
	assert_eq(parts.size(), 5, "Aye, a whipped block, Nay, Abstain, and the doubt")
	assert_eq(parts[parts.size() - 1]["color"], VoteProjectionBars.UNKNOWN)
	assert_eq(int(parts[1]["votes"]), 3)
	assert_eq(parts[1]["color"], VoteProjectionBars.NAY.lightened(VoteProjectionBars.WHIPPED_LIGHTEN))
	assert_eq(parts[2]["color"], VoteProjectionBars.NAY)


func test_a_bar_draws_the_white_line_where_the_needed_votes_end() -> void:
	var bar := VoteProjectionBars.bar(_shown("Yes", 0, 5), 51)
	assert_almost_eq(bar._marker, 51.0 / 101.0, 0.0001)
	bar.free()


func test_the_words_say_close_passes_fails_or_settled() -> void:
	var shown := _shown("Yes", 0, 10)
	assert_eq(VoteProjectionBars.verdict_text(shown, 10, 48), Text.say("floor_vote.projection_close"))
	var settled := _shown("Yes", 0, 0)
	assert_eq(VoteProjectionBars.verdict_text(settled, 0, 51), Text.say("floor_vote.projection_settled_fails"))
	assert_eq(VoteProjectionBars.verdict_text(settled, 0, 40), Text.say("floor_vote.projection_settled_passes"))


func test_the_read_line_names_the_word() -> void:
	assert_string_contains(VoteProjectionBars.read_line(0, false), Text.say("floor_vote.read_weak"))
	assert_string_contains(VoteProjectionBars.read_line(30, false), Text.say("floor_vote.read_fair"))
	assert_string_contains(VoteProjectionBars.read_line(60, false), Text.say("floor_vote.read_good"))
	assert_string_contains(VoteProjectionBars.read_line(60, true), Text.say("floor_vote.read_confirmed"))

extends GutTest
## The banner that throws a spoken line across the screen (CueBanner.gd).

var _banner: CueBanner


func before_each() -> void:
	_banner = CueBanner.new()
	_banner.speed = 0.01
	add_child_autofree(_banner)


func test_a_line_is_shown_straight_away() -> void:
	_banner.say(CueBanner.PLAYER, "Kenshin Sako", "The numbers do not lie.", "+4 seats")
	assert_true(_banner.is_showing())
	assert_eq(_banner.current_line(), "The numbers do not lie.")


func test_an_empty_line_says_nothing() -> void:
	_banner.say(CueBanner.PLAYER, "Kenshin Sako", "   ")
	assert_false(_banner.is_showing())


func test_lines_wait_their_turn_and_all_get_shown() -> void:
	_banner.say(CueBanner.PLAYER, "Kenshin Sako", "First.")
	_banner.say(CueBanner.OPPONENT, "Opponent", "Second.")
	assert_eq(_banner.current_line(), "First.", "the second does not cut the first short")
	await wait_until(func() -> bool: return _banner.lines_shown >= 2, 3.0)
	assert_eq(_banner.lines_shown, 2)
	assert_false(_banner.is_showing())


func test_skip_moves_on_to_the_next_line() -> void:
	_banner.say(CueBanner.PLAYER, "Kenshin Sako", "First.")
	_banner.say(CueBanner.PLAYER, "Kenshin Sako", "Second.")
	_banner.skip()
	assert_eq(_banner.current_line(), "Second.")


func test_clear_drops_everything() -> void:
	_banner.say(CueBanner.PLAYER, "Kenshin Sako", "First.")
	_banner.say(CueBanner.PLAYER, "Kenshin Sako", "Second.")
	_banner.clear()
	assert_false(_banner.is_showing())
	await wait_seconds(0.2)
	assert_false(_banner.is_showing(), "nothing comes back after a clear")


func test_a_phase_line_is_shown_unslanted_in_gold() -> void:
	_banner.say(CueBanner.PHASE, "New phase", "Open Debate!", "No more questions.")
	assert_true(_banner.is_showing())
	assert_eq(_banner.current_line(), "Open Debate!")


func test_a_name_block_sits_left_for_the_player_and_right_when_asked() -> void:
	# Cameron, 2026-12-07: staff in a stage transition are blue like the player but name themselves on the right.
	_banner.say(CueBanner.PLAYER, "Kenshin Sako", "A thought.")
	assert_eq(_banner._tag.size_flags_horizontal, Control.SIZE_SHRINK_BEGIN, "the player's name stays on the left")
	_banner.skip()
	_banner.say(CueBanner.PLAYER, "Sheen Donald", "A staff line.", "", Color(0, 0, 0, 0), true)
	assert_eq(_banner._tag.size_flags_horizontal, Control.SIZE_SHRINK_END, "a staff name sits on the right")
	assert_eq(_banner._tag_box.bg_color, CueBanner.PLAYER_COLOUR, "and stays blue")
	_banner.skip()
	_banner.say(CueBanner.OPPONENT, "Someone", "An opponent line.")
	assert_eq(_banner._tag.size_flags_horizontal, Control.SIZE_SHRINK_END, "an opponent's stays on the right")

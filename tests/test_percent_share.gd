extends GutTest
## A "%" is only shown with a share of the room (Cameron, 2026-11-30: "the unit symbol needs to match the measurement"). A 50-point
## Consensus room shows 43 points as 86%; a 100-point room reads the same as its points.
## Every percentage room in the data is now 100 points, so the conversion is the identity there; it stays so a room of another size can never print a wrong percent.

const ROOM_50 := {"bar_value_kind": "Percentage", "bar_max": 50, "bar_unit": "Consensus", "win_threshold": 35, "sequence_mode": "single"}
const ROOM_100 := {"bar_value_kind": "Percentage", "bar_max": 100, "bar_unit": "Favorability", "win_threshold": 78, "sequence_mode": "single"}


func test_a_share_is_the_value_over_the_room() -> void:
	assert_eq(BarModel.share_of_room(43, 50), 86)
	assert_eq(BarModel.share_of_room(43, 100), 43, "a 100-point room reads as its points")
	assert_eq(BarModel.share_of_room(1, 50), 2)
	assert_eq(BarModel.share_of_room(7, 0), 7, "no room size leaves the value alone")


func test_the_stage_row_gives_its_own_room_size() -> void:
	assert_eq(BarModel.stage_share(ROOM_50, 35), 70)
	assert_eq(BarModel.stage_share(ROOM_100, 78), 78)
	assert_eq(BarModel.stage_share({}, 40), 40, "a row with no size is read as 100")


func test_the_bar_shows_shares() -> void:
	var bar := SupportBar.new()
	bar.as_percent = true
	bar.maximum = 50
	assert_eq(bar._amount(43), "86%")
	bar.maximum = 100
	assert_eq(bar._amount(43), "43%")
	bar.as_percent = false
	bar.maximum = 50
	assert_eq(bar._amount(43), "43", "a count stays a count")
	bar.free()


func test_the_narration_says_shares() -> void:
	assert_eq(BattleNarration.quantity(ROOM_50, 4), "8%")
	assert_eq(BattleNarration.quantity(ROOM_100, 4), "4%")
	assert_eq(BattleNarration.quantity({"bar_value_kind": "Numerical", "bar_max": 101, "bar_unit": "Seats"}, 4), "4 seats")


func test_the_room_rules_name_the_line_as_a_share() -> void:
	var lines := StageBrief.headline(ROOM_50)
	assert_true(" ".join(lines).contains("70%"), "the 35-point line of a 50-point room is 70%%: %s" % [lines])


func test_every_percent_room_in_the_data_is_100_points() -> void:
	# A card's points are the bar's points, so a room read as a percentage is 100 points and "35%" is 35 points (Cameron, 2026-11-30).
	var seen := 0
	for stage: Dictionary in DataDB.stages:
		if BarModel.stage_is_percent(stage):
			seen += 1
			assert_eq(int(stage.get("bar_max", 0)), 100, "%s is a 100-point room" % stage.get("stage_id", "?"))
			assert_true(int(stage.get("win_threshold", 0)) <= 100, "%s: the line fits the room" % stage.get("stage_id", "?"))
	assert_true(seen > 0, "there are percentage rooms to check")

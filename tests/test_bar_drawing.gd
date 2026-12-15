extends GutTest
## Which battles draw their Living Office bar as seats and which as a continuous arc (2026-11-18).


func test_a_percentage_stage_is_read_as_a_share() -> void:
	assert_true(BarModel.stage_is_percent({"bar_value_kind": "Percentage"}))
	assert_false(BarModel.stage_is_percent({"bar_value_kind": "Numerical"}))
	assert_false(BarModel.stage_is_percent({}))


func test_only_a_counted_room_draws_seats() -> void:
	assert_true(BarModel.draws_as_seats(BarModel.Model.SHARED_POOL, false))
	assert_false(BarModel.draws_as_seats(BarModel.Model.SHARED_POOL, true), "a share is an arc")
	assert_false(BarModel.draws_as_seats(BarModel.Model.SURVIVAL, false), "viewer interest is an arc")
	assert_false(BarModel.draws_as_seats(BarModel.Model.SINGLE, false), "a single score is an arc")


## In the data, exactly the battles measured in people get seats: every Floor Debate (ST02 and each Act's own, 2026-12-07) and four special committees.
func test_the_seat_battles_are_the_people_battles() -> void:
	var seat_units := {}
	var floor_debates := 0
	for stage: Dictionary in DataDB.stages:
		if str(stage.get("mode", "")) != "Combat":
			continue
		if BarModel.draws_as_seats(BarModel.for_stage(stage), BarModel.stage_is_percent(stage)):
			seat_units[str(stage.get("bar_unit", ""))] = int(seat_units.get(str(stage.get("bar_unit", "")), 0)) + 1
		if str(stage.get("stage_type", "")) == "Floor Debate":
			floor_debates += 1
	assert_gt(floor_debates, 1)
	# Floor debates draw as seats and special committees as members; new bills add committees, so no fixed count (2026-12-15).
	assert_eq(seat_units.keys().size(), 2, "only the two people-units draw as seats")
	assert_eq(int(seat_units.get("Seats", 0)), floor_debates, "every Floor Debate draws as seats")
	assert_gte(int(seat_units.get("Members", 0)), 4, "the special committees draw as members")

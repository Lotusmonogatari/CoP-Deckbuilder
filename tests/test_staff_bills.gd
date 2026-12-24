extends GutTest
## Bills move the staff's Loyalty at the lean and at the vote (2026-12-24, Cameron), by each person's own Staff-tab numbers.

var _saved: Dictionary = {}
var _bill := ""
var _friend := ""    # a staff member close to a supporter of the bill and to nobody else who cares about it


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")
	_find_a_bill_with_a_friend()


func after_each() -> void:
	GameState.load_save(_saved)


## The first bill whose supporters include the only organization of some hireable person.
func _find_a_bill_with_a_friend() -> void:
	for bill: Dictionary in DataDB.floor_votes.values():
		var sides := BillStance.sides(bill, DataDB.law_effects, RunStance._party_tier_booster_ids(GameState))
		for person: Dictionary in DataDB.staff:
			var id := str(person["staff_id"])
			var close := RunStaffBills.organizations_of(GameState, id)
			if close.size() == 1 and (sides["supporters"] as Array).has(close[0]) and int(person["starting_tier"]) == 0:
				_bill = str(bill["bill_id"])
				_friend = id
				return


func _hire() -> int:
	GameState.staff_hired[str(DataDB.get_staff(_friend)["role"])] = {"staff_id": _friend, "tier": 0}
	GameState.staff_loyalty[_friend] = 50
	return int(DataDB.get_staff(_friend)["bill_loyalty_tier_0"])


func _loyalty() -> int:
	return RunStaffPay.staff_loyalty_of(GameState, _friend)


func test_the_lean_and_the_vote_each_move_them_once() -> void:
	var size := _hire()
	assert_gt(size, 0)
	RunStance.set_bill_lean(GameState, _bill, BillStance.SUPPORT)
	assert_eq(_loyalty(), 50 + size, "the lean")
	RunStance.apply_stance_vote(GameState, "Yes")
	assert_eq(_loyalty(), 50 + size * 2, "and the vote")
	RunStance.apply_stance_vote(GameState, "Yes")
	assert_eq(_loyalty(), 50 + size * 2, "once")


func test_the_other_side_costs_as_much_and_a_switch_takes_it_back() -> void:
	var size := _hire()
	RunStance.set_bill_lean(GameState, _bill, BillStance.OPPOSE)
	assert_eq(_loyalty(), 50 - size)
	RunStance.apply_stance_vote(GameState, "Yes")
	assert_eq(_loyalty(), 50)


func test_an_abstention_moves_nobody() -> void:
	var size := _hire()
	RunStance.set_bill_lean(GameState, _bill, BillStance.SUPPORT)
	RunStance.apply_stance_vote(GameState, "Abstain")
	assert_eq(_loyalty(), 50 + size)


func test_picking_a_lean_again_replaces_the_first_pick() -> void:
	var size := _hire()
	for again in 3:
		RunStance.set_bill_lean(GameState, _bill, BillStance.SUPPORT)
	assert_eq(_loyalty(), 50 + size, "no Loyalty from opening the same level over and over")
	RunStance.set_bill_lean(GameState, _bill, BillStance.OPPOSE)
	assert_eq(_loyalty(), 50 - size)


func test_somebody_not_hired_is_not_moved() -> void:
	RunStance.set_bill_lean(GameState, _bill, BillStance.SUPPORT)
	assert_eq(GameState.staff_week_bills, [])


func test_a_higher_rank_uses_its_own_column() -> void:
	var person := {"staff_id": "X", "tier_0_reward": [{"target": "BO01", "delta": 2}], "tier_1_reward": [{"target": "BO02", "delta": 2}]}
	assert_eq(StaffLoyalty.allies(person, 0).keys(), ["BO01"])
	assert_eq(StaffLoyalty.bill_shift(["BO01", "BO02"] as Array[String], ["BO01"], ["BO02"], 2), 0, "friends on both sides cancel out")
	assert_eq(StaffLoyalty.bill_shift(["BO01", "BO02"] as Array[String], ["BO01", "BO02"], [], 2), 4)
	for row: Dictionary in DataDB.staff:
		for tier in 3:
			assert_not_null(row.get("bill_loyalty_tier_%d" % tier), "%s has a number for Tier %d" % [row["staff_id"], tier])


func test_the_week_notes_are_saved_told_once_and_gone_in_a_new_run() -> void:
	_hire()
	RunStance.set_bill_lean(GameState, _bill, BillStance.SUPPORT)
	assert_eq(RunStaffBills.take_week(GameState).size(), 1)
	assert_eq(RunStaffBills.take_week(GameState), [])
	RunStance.set_bill_lean(GameState, _bill, BillStance.OPPOSE)
	var again := GameState.to_save()
	GameState.start_new_run("PC01")
	assert_eq(GameState.staff_week_bills, [])
	GameState.load_save(again)
	assert_eq(GameState.staff_week_bills.size(), 1)
	GameState.start_new_run("PC01")
	assert_eq(GameState.staff_bill_leans, {})


func test_the_profile_line_names_every_organization_and_is_blank_for_nobody() -> void:
	for person: Dictionary in DataDB.staff:
		var line := StaffLoyaltyView.close_to_line(str(person["staff_id"]))
		var close := RunStaffBills.organizations_of(GameState, str(person["staff_id"]))
		assert_eq(line.is_empty(), close.is_empty(), str(person["staff_id"]))
		for id: String in close:
			assert_string_contains(line, str(DataDB.get_booster(id)["name_en"]))

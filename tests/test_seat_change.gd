extends GutTest
## A new Assembly (test version, 2026-12-27, Cameron): the parties' seats change and every bill's votes follow.

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()


func after_each() -> void:
	GameState.load_save(_saved)


func _start() -> Dictionary:
	return RunTestStart.row("new_seats")


## Every bill's votes and every party's seats, to compare.
func _numbers() -> Array:
	var bills := {}
	for bill_id: String in DataDB.floor_votes:
		bills[bill_id] = (DataDB.floor_votes[bill_id]["positions"] as Array).duplicate(true)
	return [DataDB.parties.map(func(party: Dictionary) -> int: return int(party["seats"])), bills]


func test_votes_keep_their_shares_and_add_up() -> void:
	assert_eq(SeatChange.scaled([20, 5, 0], 30), [24, 6, 0])
	assert_eq(SeatChange.scaled([14, 0, 0], 9), [9, 0, 0], "a party of one mind stays so")
	assert_eq(SeatChange.scaled([1, 1, 1], 5), [2, 2, 1], "on a tie the earlier part takes the seat")
	assert_eq(SeatChange.scaled([3, 2, 0], 0), [0, 0, 0], "a party with no seats has no votes")
	assert_eq(SeatChange.scaled([0, 0, 0], 4), [0, 0, 0], "no votes, no proportions")
	for seats in range(0, 41):
		var sum := 0
		for part: int in SeatChange.scaled([11, 13, 3], seats):
			sum += part
		assert_eq(sum, seats)


func test_new_members_take_a_side_and_never_abstain() -> void:
	assert_eq(SeatChange.dealt([3, 9, 13], 28, "Supportive"), [6, 9, 13], "the party's side comes first, whatever its members say")
	assert_eq(SeatChange.dealt([9, 3, 13], 28, "Opposed"), [9, 6, 13])
	assert_eq(SeatChange.dealt([9, 8, 8], 28, "Neutral"), [12, 8, 8], "no side: more Ayes than Nays")
	assert_eq(SeatChange.dealt([8, 9, 8], 28, "Neutral"), [8, 12, 8], "no side: more Nays than Ayes")
	assert_eq(SeatChange.dealt([6, 6, 13], 28, "Neutral"), [8, 7, 13], "level: Aye, Nay, Aye")
	assert_eq(SeatChange.dealt([0, 0, 25], 27, "Neutral"), [1, 1, 25])
	assert_eq(SeatChange.dealt([10, 5, 10], 25, "Supportive"), [10, 5, 10], "no change of seats, no change of votes")
	assert_eq(SeatChange.dealt([9, 9, 9], 22, "Neutral"), [8, 7, 7], "lost seats come off in proportion")


func test_no_party_that_grew_abstains_more_in_the_game() -> void:
	GameState.start_new_run("PC01")
	var before := {}
	for bill_id: String in DataDB.floor_votes:
		before[bill_id] = DataDB.floor_votes[bill_id]["positions"]
	RunTestStart.apply(GameState, _start())
	var grew: Array = _start()["seats"].keys().filter(func(id: String) -> bool: return int(_start()["seats"][id]) > int(DataDB._typed_seats[id]))
	assert_gt(grew.size(), 0)
	var bad: Array[String] = []
	for bill_id: String in before:
		for index in (before[bill_id] as Array).size():
			var old: Dictionary = before[bill_id][index]
			var now: Dictionary = DataDB.floor_votes[bill_id]["positions"][index]
			if not str(old["party_id"]) in grew:
				continue
			for keys: Array in SeatChange.VOTES:
				if old.get(keys[0]) != null and (int(now[keys[2]]) != int(old[keys[2]]) or int(now[keys[0]]) < int(old[keys[0]]) or int(now[keys[1]]) < int(old[keys[1]])):
					bad.append("%s %s %s" % [bill_id, old["party_id"], keys[0]])
	assert_eq(bad, [] as Array[String])


func test_only_a_whole_assembly_is_seated() -> void:
	var typed := {"PT01": 60, "PT02": 41}
	assert_eq(SeatChange.assembly(typed, {"PT01": 55, "PT02": 46}), {"PT01": 55, "PT02": 46})
	assert_eq(SeatChange.assembly(typed, {}), typed)
	assert_eq(SeatChange.assembly(typed, {"PT01": 55}), {}, "five seats went nowhere")
	assert_eq(SeatChange.assembly(typed, {"PT01": -1, "PT02": 102}), {}, "a negative number")
	assert_eq(SeatChange.assembly(typed, {"PT99": 0}), {}, "a party nobody knows")


func test_every_bill_adds_up_in_the_new_assembly_amended_or_not() -> void:
	GameState.start_new_run("PC01")
	RunTestStart.apply(GameState, _start())
	var seats := {}
	for party: Dictionary in DataDB.parties:
		seats[str(party["party_id"])] = int(party["seats"])
	for party_id: String in _start()["seats"]:
		assert_eq(seats[party_id], int(_start()["seats"][party_id]), party_id)
	var bad: Array[String] = []
	for bill_id: String in DataDB.floor_votes:
		for position: Dictionary in DataDB.get_bill(bill_id)["positions"]:
			for keys: Array in SeatChange.VOTES:
				if position.get(keys[0]) != null and int(position[keys[0]]) + int(position[keys[1]]) + int(position[keys[2]]) != int(seats[position["party_id"]]):
					bad.append("%s %s %s" % [bill_id, position["party_id"], keys[0]])
	assert_eq(bad, [] as Array[String])


func test_a_law_passed_before_the_election_keeps_its_count() -> void:
	GameState.start_new_run("PC01")
	RunTestStart.apply(GameState, _start())
	var law: Dictionary = GameState.statute_book[0]
	for party_id: String in _start()["seats"]:
		var votes: Array = law["parties"][party_id]
		assert_eq(int(votes[0]) + int(votes[1]) + int(votes[2]), int(DataDB._typed_seats[party_id]), party_id)


func test_a_save_brings_its_assembly_back_and_a_new_game_starts_from_the_workbook() -> void:
	GameState.start_new_run("PC01")
	var workbook := _numbers()
	RunTestStart.apply(GameState, _start())
	var elected := _numbers()
	assert_ne(elected, workbook)
	var save: Variant = JSON.parse_string(JSON.stringify(GameState.to_save()))   # numbers come back from a file as decimals
	GameState.start_new_run("PC03")
	assert_eq(_numbers(), workbook, "a new game")
	GameState.load_save(save as Dictionary)
	assert_eq(_numbers(), elected, "the save")
	assert_true(DataDB.seat_the_assembly(_start()["seats"]))
	assert_eq(_numbers(), elected, "seating the same Assembly twice changes nothing more")


func test_seats_that_do_not_add_up_leave_the_workbook_in_place() -> void:
	GameState.start_new_run("PC01")
	var workbook := _numbers()
	assert_false(DataDB.seat_the_assembly({"PT03": 1}))
	assert_eq(_numbers(), workbook)

extends GutTest
## Undecided lines and room-tied bill lines (2026-12-08, Cameron). A member whose party is Neutral on a bill, or whose own roll comes out Abstain,
## says the bill's Undecided lines (MemberStance.is_undecided). A bill line with a Stage ID beside its Bill ID is heard only in that room.

const PARTIES := [
	{"party_id": "PT01", "name": "Red", "leader_opp_id": "OP01"},
	{"party_id": "PT02", "name": "Blue", "leader_opp_id": "OP02"},
]


func _bill(red: String, blue: String, blue_votes := [10, 10, 0]) -> Dictionary:
	return {"bill_id": "BI99", "positions": [
		{"party_id": "PT01", "disposition": red, "votes_yes": 20, "votes_no": 0, "votes_abstain": 0},
		{"party_id": "PT02", "disposition": blue, "votes_yes": blue_votes[0], "votes_no": blue_votes[1], "votes_abstain": blue_votes[2]}]}


func _row(id: String, extra: Dictionary) -> Dictionary:
	var row := {"cue_id": id, "suit": "Earnest", "verb": "attack", "opponent_ids": null, "stage_ids": null, "bill_ids": ["BI99"],
		"component_ids": null, "cue_1": "line %s" % id, "cue_2": null, "cue_3": null, "cue_4": null, "cue_5": null,
		"cue_1_side": null, "cue_2_side": null, "cue_3_side": null, "cue_4_side": null, "cue_5_side": null, "stance": null}
	row.merge(extra, true)
	return row


var _saved := {}


func before_each() -> void:
	_saved = {"opponent_cues": DataDB.opponent_cues, "player_cues": DataDB.player_cues, "parties": DataDB.parties,
		"floor_votes": DataDB.floor_votes}


## Puts back everything a test here replaced, so the tests that run after it see the real data.
func after_each() -> void:
	DataDB.opponent_cues = _saved["opponent_cues"]
	DataDB.player_cues = _saved["player_cues"]
	DataDB.parties = _saved["parties"]
	DataDB.floor_votes = _saved["floor_votes"]
	DataDB._index_opponent_cues()
	DataDB._index_player_cues()


func test_a_neutral_partys_members_and_leader_are_undecided() -> void:
	var bill := _bill("Supportive", "Neutral")
	assert_true(MemberStance.is_undecided({"opp_id": "OP06", "party": "Blue"}, bill, PARTIES, 30))
	assert_true(MemberStance.is_undecided({"opp_id": "OP02", "party": "Blue"}, bill, PARTIES, 30), "a Neutral party's leader too")
	assert_false(MemberStance.is_undecided({"opp_id": "OP05", "party": "Red"}, bill, PARTIES, 30), "a Supportive party is not")


func test_a_positioned_party_is_undecided_only_where_the_members_own_roll_is_abstain() -> void:
	var bill := _bill("Supportive", "Opposed", [0, 10, 10])
	var seen := {}
	for i in 60:
		seen[MemberStance.is_undecided({"opp_id": "OPX%d" % i, "party": "Blue"}, bill, PARTIES, 30)] = true
	assert_true(seen.has(true) and seen.has(false), "half the party abstains, so some members are undecided and some are not")
	assert_false(MemberStance.is_undecided({"opp_id": "OP02", "party": "Blue"}, bill, PARTIES, 30), "the leader speaks for the party")
	assert_false(MemberStance.is_undecided({"opp_id": "OP06", "party": "Blue"}, _bill("Supportive", "Opposed", [0, 10, 1]), PARTIES, 30),
		"too few abstainers to split the party")


func test_someone_without_a_party_position_is_not_undecided() -> void:
	assert_false(MemberStance.is_undecided({"opp_id": "OPJ1", "party": null}, _bill("Neutral", "Neutral"), PARTIES, 30))


func test_an_undecided_member_has_neutral_and_undecided_lines_only_and_only_when_the_bill_has_them() -> void:
	var from: Array[String] = ["Neutral", "For"]
	assert_eq(MemberStance.with_undecided(from, true, true), ["Neutral", "Undecided"])
	assert_eq(MemberStance.with_undecided(from, true, false), from, "no Undecided line written: the sides they had")
	assert_eq(MemberStance.with_undecided(from, false, true), from, "not undecided: unchanged")


func test_the_undecided_side_is_read_not_taken_for_neutral() -> void:
	DataDB.opponent_cues = [_row("OC01", {"cue_1_side": "Undecided", "cue_2": "second", "cue_2_side": "For", "cue_3": "third"})]
	DataDB._index_opponent_cues()
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", ["Neutral", "Undecided"], false),
		["line OC01", "third"] as Array[String])
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", ["Neutral", "For"], false),
		["second", "third"] as Array[String], "an ordinary For speaker never hears the Undecided line")
	assert_true(DataDB.has_bill_opponent_side_lines("BI99", "OP1", "Earnest", "attack", "Undecided"))
	assert_false(DataDB.has_bill_opponent_side_lines("BI99", "OP1", "Earnest", "attack", "Ally"))


func test_an_opponent_bill_line_with_a_room_is_heard_only_there() -> void:
	DataDB.opponent_cues = [_row("OC01", {"stage_ids": ["ST292"]}), _row("OC02", {"cue_1": "anywhere"})]
	DataDB._index_opponent_cues()
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", [], false, "ST292"),
		["line OC01", "anywhere"] as Array[String])
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", [], false, "ST05"),
		["anywhere"] as Array[String], "another room of the bill: only the line with no room")
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", [], false).size(), 2, "no room given: every line")


func test_a_player_bill_line_with_a_room_is_heard_only_there() -> void:
	DataDB.player_cues = [_row("PL01", {"stage_ids": ["ST292"], "stance": "Support"}), _row("PL02", {"stance": "Support", "cue_1": "anywhere"})]
	DataDB._index_player_cues()
	var here: Array = DataDB.get_bill_player_cue_lines("BI99", "Earnest", "attack", "Support", "ST292")
	var elsewhere: Array = DataDB.get_bill_player_cue_lines("BI99", "Earnest", "attack", "Support", "ST05")
	assert_eq(here.size(), 2)
	assert_eq(elsewhere.size(), 1)
	assert_eq(elsewhere[0]["text"], "anywhere")


## Through for_move itself: a Neutral party's member says the bill's Undecided line; an ordinary supporter does not.
func test_for_move_gives_undecided_lines_to_the_undecided() -> void:
	DataDB.parties = PARTIES
	DataDB.floor_votes = {"BI99": _bill("Supportive", "Neutral")}
	DataDB.opponent_cues = [_row("OC01", {"cue_1": "Undecided line.", "cue_1_side": "Undecided"}),
		_row("OC02", {"cue_1": "For line.", "cue_1_side": "For"})]
	DataDB._index_opponent_cues()
	var blue := OpponentCues.for_move({"opp_id": "OP06", "party": "Blue", "suit_1": "Earnest"}, "attack", "ST05", 1, 0.0, 0.0, "BI99", 1.0)
	var red := OpponentCues.for_move({"opp_id": "OP05", "party": "Red", "suit_1": "Earnest"}, "attack", "ST05", 1, 0.0, 0.0, "BI99", 1.0)
	assert_eq(blue["text"], "Undecided line.")
	assert_eq(red["text"], "For line.")

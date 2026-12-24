extends GutTest
## A party's own words on a topic (2026-12-24, Cameron): its members say them first, each once a level, on the party's side of the topic; an
## attack only to a player on the other side.

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")
	GameState.opponent_lines_said = {}


func after_each() -> void:
	GameState.load_save(_saved)


## A member (not the leader) of a party with this position on some topic they have lines for: [opponent, topic, party ID].
func _member(disposition: String) -> Array:
	for topic_id: String in DataDB.topics:
		for position: Dictionary in DataDB.topics[topic_id].get("positions", []):
			if str(position["disposition"]) != disposition or _lines(topic_id, position, "gain").is_empty():
				continue
			var party := DataDB.get_party_by_id(str(position["party_id"]))
			for opponent: Dictionary in DataDB.opponents:
				if str(opponent.get("party", "")) == str(party["name"]) and str(opponent["opp_id"]) != str(party["leader_opp_id"]):
					return [opponent, topic_id, position]
	return []


func _lines(topic_id: String, position: Dictionary, verb: String) -> Array:
	var side := {"Supportive": MemberStance.FOR, "Opposed": MemberStance.AGAINST, "Neutral": MemberStance.UNDECIDED}
	return DataDB.get_party_cue_lines(topic_id, str(position["party_id"]), verb, str(side[str(position["disposition"])]))


func test_members_say_their_partys_line_first_and_only_once() -> void:
	for disposition: String in ["Supportive", "Opposed", "Neutral"]:
		GameState.opponent_lines_said = {}
		var found := _member(disposition)
		assert_false(found.is_empty(), disposition)
		for verb: String in ["attack", "gain", "block"]:
			var own := _lines(found[1], found[2], verb)
			var first := str(OpponentCues.for_move(found[0], verb, "", 1, 0.0, 0.0, found[1])["text"])
			assert_true(own.has(first), "%s %s" % [disposition, verb])
			assert_false(own.has(str(OpponentCues.for_move(found[0], verb, "", 2, 0.0, 0.0, found[1])["text"])), "then the topic's other lines")


func test_a_player_on_the_same_side_hears_the_position_but_no_attack_on_it() -> void:
	var found := _member("Supportive")
	GameState.bill_stance = {"bill_id": found[1], "lean": "Support"}
	assert_eq(MemberStance.player_side_for(RunStance.stance_lean(GameState)), MemberStance.FOR)
	assert_false(_lines(found[1], found[2], "attack").has(str(OpponentCues.for_move(found[0], "attack", "", 1, 0.0, 0.0, found[1])["text"])))
	assert_true(_lines(found[1], found[2], "gain").has(str(OpponentCues.for_move(found[0], "gain", "", 1, 0.0, 0.0, found[1])["text"])))


## Every party that sits in a topic's rooms has a line for each move, on the side of its position, and none on another side.
func test_every_line_is_on_its_partys_side() -> void:
	for row: Dictionary in DataDB.opponent_cues:
		var who: Array = row["opponent_ids"] if row.get("opponent_ids") is Array else []
		if who.is_empty() or DataDB.get_party_by_id(str(who[0])).is_empty() or not str((row["bill_ids"] as Array)[0]).begins_with("TP"):
			continue
		var topic: Dictionary = DataDB.topics[str(row["bill_ids"][0])]
		for position: Dictionary in topic["positions"]:
			if str(position["party_id"]) == str(who[0]):
				assert_true(_lines(str(row["bill_ids"][0]), position, str(row["verb"])).has(str(row["cue_1"])), str(row["cue_id"]))

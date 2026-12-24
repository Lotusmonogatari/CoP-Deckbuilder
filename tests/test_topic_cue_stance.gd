extends GutTest
## Topic cues honor the side the player picked (2026-12-20). A player cue row tied to a topic (TPxx in the Bill ID column) and to a
## stance (Support or Oppose) is heard only by a player on that side; a row with no stance is heard by both. Written after the content
## team was asked to write the topic cues per side.

var _saved_rows: Array
const TOPIC := "TP_TEST"   # never a real topic, so only the rows added here answer


func before_each() -> void:
	_saved_rows = DataDB.player_cues.duplicate()


func after_each() -> void:
	DataDB.player_cues = _saved_rows
	DataDB._index_player_cues()


func _row(id: String, stance: Variant, text: String) -> Dictionary:
	return {"cue_id": id, "suit": "Earnest", "verb": "attack", "stage_ids": null, "cue_1": text, "cue_2": null, "cue_3": null,
		"cue_4": null, "cue_5": null, "bill_ids": [TOPIC], "stance": stance, "component_ids": null, "reply_kinds": null, "theme_ids": null}


func _texts(lean: String) -> Array:
	return DataDB.get_bill_player_cue_lines(TOPIC, "Earnest", "attack", lean).map(func(l: Dictionary) -> String: return str(l["text"]))


func test_a_topic_line_for_one_side_is_heard_only_by_that_side() -> void:
	DataDB.player_cues = _saved_rows + [_row("PLX1", "Support", "for it"), _row("PLX2", "Oppose", "against it")]
	DataDB._index_player_cues()
	assert_eq(_texts("Support"), ["for it"])
	assert_eq(_texts("Oppose"), ["against it"])


func test_a_topic_line_with_no_stance_is_heard_by_both_sides() -> void:
	DataDB.player_cues = _saved_rows + [_row("PLX3", null, "either side")]
	DataDB._index_player_cues()
	assert_eq(_texts("Support"), ["either side"])
	assert_eq(_texts("Oppose"), ["either side"])


func test_a_side_line_wins_over_the_shared_line_for_that_side() -> void:
	DataDB.player_cues = _saved_rows + [_row("PLX3", null, "either side"), _row("PLX2", "Oppose", "against it")]
	DataDB._index_player_cues()
	assert_eq(_texts("Oppose"), ["against it"], "the line written for the side comes first")
	assert_eq(_texts("Support"), ["either side"])


## The opponents' side of a topic follows their organization: a backer's person argues FOR, an opposing organization's person AGAINST
## (OpponentCues used to look the topic up among the Floor Vote bills, found nothing, and gave every opponent only neutral lines).
func test_an_opponents_side_in_a_topic_follows_their_organization() -> void:
	var topic: Dictionary = {}
	for id: Variant in DataDB.topics:
		var sides := BillStance.sides(DataDB.get_subject(str(id)), DataDB.law_effects)
		if not (sides["supporters"] as Array).is_empty() and not (sides["opponents"] as Array).is_empty():
			topic = DataDB.get_subject(str(id))
			break
	assert_false(topic.is_empty(), "a topic with both sides is on file")
	var sides := BillStance.sides(topic, DataDB.law_effects)
	var backer := {"opp_id": "X1", "affiliation": (sides["supporters"] as Array)[0]}
	var critic := {"opp_id": "X2", "affiliation": (sides["opponents"] as Array)[0]}
	assert_eq(MemberStance.argued_side(backer, topic, DataDB.parties, sides, 50), MemberStance.FOR)
	assert_eq(MemberStance.argued_side(critic, topic, DataDB.parties, sides, 50), MemberStance.AGAINST)
	assert_true(MemberStance.sides(critic, topic, DataDB.parties, sides, 50, MemberStance.FOR).has(MemberStance.AGAINST),
		"facing a player who supports, the critic argues the against lines")

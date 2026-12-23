extends GutTest
## The Amendment Debate's rules (scripts/rules/Amendment.gd, 2026-12-23): made-up bills, no run and no screen.


func _bill(changes: Dictionary = {}) -> Dictionary:
	var bill := {"bill_id": "BI901", "amendment_text": "It narrows section one.", "amendment_stage": "ST901", "positions": [
		{"party_id": "PT01", "votes_yes": 3, "votes_no": 5, "votes_abstain": 2, "disposition": "Opposed", "cue_text": "No.", "salience": 40,
			"amended_yes": 6, "amended_no": 1, "amended_abstain": 3, "amended_disposition": "Supportive", "amended_cue_text": "Now, yes."},
		{"party_id": "PT02", "votes_yes": 4, "votes_no": 0, "votes_abstain": 0, "disposition": "Neutral", "cue_text": "Perhaps.",
			"amended_yes": 0, "amended_no": 4, "amended_abstain": 0, "amended_disposition": "Opposed", "amended_cue_text": "Worse."}]}
	bill.merge(changes, true)
	return bill


func test_an_amendment_needs_its_sentence_and_its_room() -> void:
	assert_true(Amendment.is_written(_bill()))
	assert_false(Amendment.is_written(_bill({"amendment_text": null})))
	assert_false(Amendment.is_written(_bill({"amendment_stage": null})))
	assert_false(Amendment.is_written({}))


func test_the_amended_bill_votes_the_amended_positions_and_keeps_the_rest() -> void:
	var bill := _bill()
	var before := bill.duplicate(true)
	var out := Amendment.amended(bill)
	assert_eq(bill, before, "the bill given is left alone")
	assert_true(out["amended"])
	var first: Dictionary = out["positions"][0]
	assert_eq([first["votes_yes"], first["votes_no"], first["votes_abstain"]], [6, 1, 3])
	assert_eq(first["disposition"], "Supportive")
	assert_eq(first["cue_text"], "Now, yes.")
	assert_eq(first["salience"], 40, "how much the party cares does not change")
	assert_eq(out["positions"][1]["votes_yes"], 0, "a zero is a number, not a blank")


func test_a_bill_with_no_amendment_is_not_amended() -> void:
	assert_false(Amendment.amended(_bill({"amendment_text": null})).has("amended"))


func test_only_a_floor_debate_other_than_its_own_room_counts() -> void:
	assert_true(Amendment.is_floor_debate({"stage_id": "ST5", "stage_type": "Floor Debate"}, _bill()))
	assert_false(Amendment.is_floor_debate({"stage_id": "ST901", "stage_type": "Floor Debate"}, _bill()))
	assert_false(Amendment.is_floor_debate({"stage_id": "ST5", "stage_type": null}, _bill()))


func test_why_it_cannot_be_tabled() -> void:
	assert_eq(Amendment.refusal(false, 2, 2), "")
	assert_eq(Amendment.refusal(false, 2, 1), Amendment.NO_HOURS)
	assert_eq(Amendment.refusal(true, 2, 0), Amendment.LOCKED, "the whip's hold is the reason that matters")


func test_a_loss_falls_on_everyone_who_took_a_side() -> void:
	var loss := Amendment.loss(_bill(), {"supporters": ["BO1"], "opponents": ["BO2", "BO3"]}, 3)
	assert_eq(loss["orgs"], {"BO1": -3, "BO2": -3, "BO3": -3})
	assert_eq(loss["parties"], {"PT01": -3}, "a Neutral party has taken no side")

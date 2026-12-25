extends GutTest
## The Library's record of decided bills (2026-12-24, Cameron): a page for every result, the vote kept by party, and the two reactions.

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run("PC01")


func after_each() -> void:
	GameState.load_save(_saved)


## Votes on a bill the way the Floor Vote screen does.
func _vote(bill_id: String, choice: String, absent: bool = false) -> Dictionary:
	var bill := BattleSetup.enriched_floor_vote(DataDB.floor_votes[bill_id])
	var engine := FloorVoteEngine.new()
	engine.setup({"bill": bill, "player_party": str(DataDB.player.get("party", ""))})
	RunParties.record_floor_vote(GameState, bill, engine.choose(choice), "Absent" if absent else choice, absent)
	return GameState.statute_book.back()


func test_every_decided_bill_has_exactly_one_page_with_its_record() -> void:
	for bill_id: String in DataDB.floor_votes.keys():
		_vote(bill_id, "Yes")
	for law: Dictionary in GameState.statute_book:
		var pages := RunCodex.codex_documents(GameState).filter(func(doc: Dictionary) -> bool:
			return LawRecord.record_for(doc, RunCodex.documents(GameState), GameState.statute_book).get("bill_id", "") == law["bill_id"])
		assert_eq(pages.size(), 1, str(law["bill_id"]))
		assert_ne(RunCodex.codex_state(GameState, str(pages[0]["doc_id"])), "sealed", str(law["bill_id"]))


func test_the_saved_party_split_adds_up_to_the_totals_and_survives_a_save() -> void:
	_vote("BI01", "No")
	GameState.load_save(JSON.parse_string(JSON.stringify(GameState.to_save())))
	var law: Dictionary = GameState.statute_book.back()
	var sums := [0, 0, 0]
	for votes: Array in (law["parties"] as Dictionary).values():
		for bucket in 3:
			sums[bucket] += int(votes[bucket])
	assert_eq(sums, [int(law["yes"]), int(law["no"]), int(law["abstain"])])


func test_a_missed_vote_says_so_and_still_shows_the_bars() -> void:
	var law := _vote("BI01", "Abstain", true)
	var view: Control = autofree(LawRecordView.build(law, DataDB.floor_votes["BI01"]))
	assert_eq((view.get_node("PlayerVote") as Label).text, Text.say("law_record.absent"))
	for bucket in 3:
		assert_not_null(view.get_node_or_null("Bar%d" % bucket))


func test_a_result_saved_before_the_split_was_kept_still_draws() -> void:
	var law := _vote("BI01", "Yes")
	law.erase("parties")
	var view: Control = autofree(LawRecordView.build(law, DataDB.floor_votes["BI01"]))
	assert_not_null(view.get_node_or_null("Bar0"))
	assert_null(view.get_node_or_null("BarParties0"))


func test_both_sides_react_to_every_bill_whichever_way_it_goes() -> void:
	for bill: Dictionary in DataDB.floor_votes.values():
		for passed: bool in [true, false]:
			var lines := LawRecordView.reaction_lines({"bill_id": bill["bill_id"], "passed": passed}, bill)
			var voices := LawRecord.voices(bill, BillStance.sides(bill, DataDB.law_effects, RunStance._party_tier_booster_ids(GameState)))
			var speaking := voices.values().filter(func(who: Dictionary) -> bool: return not (str(who["party"]) + str(who["organization"])).is_empty())
			assert_eq(lines.size(), speaking.size(), "%s %s" % [bill["bill_id"], passed])
			assert_gt(lines.size(), 0, str(bill["bill_id"]))
			for line: String in lines:
				assert_false(line.contains("{"), line)


func test_reading_a_made_page_pays_once() -> void:
	for bill_id: String in DataDB.floor_votes.keys():
		_vote(bill_id, "No")
	var made := RunCodex.documents(GameState).filter(func(doc: Dictionary) -> bool: return bool(doc.get("made", false)))
	assert_gt(made.size(), 0)
	assert_gt(RunCodex.codex_read(GameState, str(made[0]["doc_id"])), 0)
	assert_eq(RunCodex.codex_read(GameState, str(made[0]["doc_id"])), 0)

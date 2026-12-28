extends GutTest
## Two faults a player reported (2026-12-28): a blank reply was spoken as "<null>", and "{staff}" was never filled in.


func after_each() -> void:
	GameState.start_new_run("PC01")


func test_a_line_with_no_reply_is_answered_by_nobody() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var spoken := StageTransition.pick_speakers([{"character_id": "OP01", "stage_id": null}],
		[{"character_id": "OP01", "stage_id": null, "character_line_en": "Hello.", "player_reply_en": null}], "ST02", 1, rng)
	assert_eq(str(spoken[0]["player_reply"]), "")


func test_every_written_transition_line_has_words_or_nothing() -> void:
	for row: Dictionary in DataDB.transition_dialogue:
		assert_ne(row.get("character_line_en"), null, "%s has no line" % row.get("transition_dialogue_id"))
		if str(StageTransition._reply(row)).contains("null"):
			fail_test("%s says null" % row.get("transition_dialogue_id"))


func test_the_portrait_changes_when_the_next_person_speaks() -> void:
	var speakers := [{"player_reply": ""}, {"player_reply": "Yes."}]
	assert_eq([0, 1, 2, 3].map(func(line: int) -> int: return StageTransition.speaker_at_line(speakers, line)), [0, 1, 1, -1])


func test_no_event_shows_an_empty_staff_slot_with_or_without_staff() -> void:
	for hired: bool in [false, true]:
		GameState.start_new_run("PC02")
		if hired:
			var person: Dictionary = DataDB.staff[0]
			GameState.staff_hired[str(person["role"])] = {"staff_id": str(person["staff_id"]), "tier": 0}
		var seen := 0
		for row: Dictionary in DataDB.events + DataDB.event_choices:
			for part: String in ["flavor", "choice_text", "result_text"]:
				var words := str(row.get(part)) if row.get(part) != null else ""
				if words.contains("{staff}"):
					seen += 1
					var filled := RunCampaign.fill_scene_text(GameState, str(row["event_id"]), words)
					assert_false(filled.contains("{staff}"), filled)
					if hired:
						assert_true(filled.contains(str(DataDB.staff[0]["name"])), filled)
		assert_gt(seen, 0)


func test_a_stand_in_opens_a_sentence_with_a_capital() -> void:
	GameState.start_new_run("PC02")
	var who := Text.say("event.staff_nobody_capitol")
	var event_id := ""
	for event: Dictionary in DataDB.events:
		if str(event.get("location")) == Offices.CAPITOL:
			event_id = str(event["event_id"])
			break
	assert_eq(RunCampaign.fill_scene_text(GameState, event_id, "{staff} waits. Ask {staff}."),
		"%s waits. Ask %s." % [who.left(1).to_upper() + who.substr(1), who])

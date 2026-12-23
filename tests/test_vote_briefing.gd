extends GutTest
## The briefing on where the vote stands (2026-12-07, Cameron): after a won Committee or Caucus in a bill level, the hired Policy Research Assistant,
## or else a party whip, shows the projection. A Floor Debate, a lost stage and a level with no vote never earn one.

var _level_before: Variant


func before_each() -> void:
	_level_before = GameState.level_runner
	GameState.staff_hired = {}
	GameState.staff_extra = {}
	RunVoteRead.reset_vote_read(GameState)


func after_each() -> void:
	GameState.level_runner = _level_before
	GameState.staff_hired = {}
	GameState.staff_extra = {}


func _bill_level() -> void:
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV31"))))


func test_a_won_committee_in_a_bill_level_earns_a_briefing() -> void:
	_bill_level()
	assert_false(RunVoteRead.vote_briefing_due(GameState))
	RunVoteRead._note_vote_read(GameState, "ST124", [0.5])   # LV31's own caucus
	assert_true(RunVoteRead.vote_briefing_due(GameState))


func test_a_won_floor_debate_does_not_earn_one_for_the_vote_comes_next() -> void:
	_bill_level()
	RunVoteRead._note_vote_read(GameState, "ST292", [0.5])
	assert_false(RunVoteRead.vote_briefing_due(GameState))


func test_a_stage_that_was_not_won_does_not_earn_one() -> void:
	_bill_level()
	RunVoteRead._note_vote_read(GameState, "ST124", [])
	assert_false(RunVoteRead.vote_briefing_due(GameState))


func test_a_level_with_no_vote_never_earns_one() -> void:
	GameState.level_runner = null
	RunVoteRead._note_vote_read(GameState, "ST124", [0.5])
	assert_false(RunVoteRead.vote_briefing_due(GameState))


func test_the_hired_research_assistant_gives_it() -> void:
	_bill_level()
	GameState.staff_hired["Policy Research Assistant"] = {"staff_id": "SF01", "tier": 0}
	RunVoteRead._note_vote_read(GameState, "ST124", [0.5])
	var given := RunVoteRead.take_vote_briefing(GameState)
	assert_eq(given["presenter"], "SF01")
	assert_eq(given["kind"], StageTransition.BRIEFING_STAFF)
	assert_false(RunVoteRead.vote_briefing_due(GameState), "taking it clears it")


func test_with_no_assistant_a_party_whip_gives_it() -> void:
	_bill_level()
	RunVoteRead._note_vote_read(GameState, "ST124", [0.5])
	var given := RunVoteRead.take_vote_briefing(GameState)
	assert_eq(given["kind"], StageTransition.BRIEFING_WHIP)
	assert_eq(str(DataDB.get_opponent(str(given["presenter"])).get("role", "")), "Party Whip's Office")


func test_the_waiting_briefing_is_saved_with_the_reading() -> void:
	_bill_level()
	RunVoteRead._note_vote_read(GameState, "ST124", [0.5])
	var copy := GameState.vote_read.duplicate(true)
	GameState.vote_read = {}
	GameState.vote_read = copy
	assert_true(RunVoteRead.vote_briefing_due(GameState))


# --- the words ------------------------------------------------------------------------------------

func test_the_default_staff_line_is_written_and_the_whips_have_several_that_name_no_side() -> void:
	var rng := RandomNumberGenerator.new()
	var staff := StageTransition.briefing_exchange(DataDB.transition_dialogue, StageTransition.BRIEFING_STAFF, "BI01", "", rng)
	var written := ""
	for row: Dictionary in DataDB.transition_dialogue:
		if str(row.get("character_id")) == StageTransition.BRIEFING_STAFF:
			written = str(row.get("character_line_en"))
	assert_eq(staff["character_line"], written, "the research assistant says the line the workbook holds")
	var whip_lines := {}
	for _i in 60:
		whip_lines[str(StageTransition.briefing_exchange(DataDB.transition_dialogue, StageTransition.BRIEFING_WHIP,
			"BI01", "", rng)["character_line"])] = true
	assert_gte(whip_lines.size(), 3)
	for line: String in whip_lines:
		for word in ["Aye", "Nay", "Yes", "No ", "against", "support", "oppose"]:
			assert_false(line.contains(word), "'%s' leans a side with '%s'" % [line, word])


func test_a_heard_line_is_not_repeated_while_another_is_unheard() -> void:
	var rng := RandomNumberGenerator.new()
	var first := StageTransition.briefing_exchange(DataDB.transition_dialogue, StageTransition.BRIEFING_WHIP, "BI01", "", rng)
	var heard := {str(first["line_key"]): true}
	for _i in 30:
		var next := StageTransition.briefing_exchange(DataDB.transition_dialogue, StageTransition.BRIEFING_WHIP, "BI01", "", rng, heard)
		assert_ne(next["line_key"], first["line_key"])


func test_no_ordinary_transition_ever_draws_a_briefing_line() -> void:
	var rng := RandomNumberGenerator.new()
	for _i in 40:
		var speakers := StageTransition.pick_speakers(DataDB.transition_cast, DataDB.transition_dialogue, "ST124", 2, rng)
		for speaker: Dictionary in speakers:
			assert_false(str(speaker["character_id"]).begins_with("BRIEFING"))

extends GutTest
## The four big files (questions, visitor questions, opponent cues, player
## cues) load in the background. These tests prove a room sees the same
## data whether or not the background load has finished.


func test_ensure_heavy_is_idempotent_and_fills_everything() -> void:
	DataDB.ensure_heavy()
	DataDB.ensure_heavy()
	assert_true(DataDB.is_heavy_ready(), "heavy data is ready after ensure_heavy")
	assert_false(DataDB.questions.is_empty(), "questions loaded")
	assert_false(DataDB.visitor_questions.is_empty(), "visitor questions loaded")
	assert_false(DataDB.opponent_cues.is_empty(), "opponent cues loaded")
	assert_false(DataDB.player_cues.is_empty(), "player cues loaded")


func test_accessors_match_after_a_fresh_background_reload() -> void:
	DataDB.ensure_heavy()
	var vid: String = str(DataDB.visitors.keys()[0]) if DataDB.visitors is Dictionary else ""
	var before_visitor := DataDB.get_questions_for_visitor(vid) if vid != "" else []
	var stage_id: String = str(DataDB.stages.keys()[0]) if DataDB.stages is Dictionary else ""
	var before_stage := DataDB.get_stage_questions(stage_id) if stage_id != "" else []
	DataDB.load_all(true)  # starts the thread; an accessor must wait for it
	var after_visitor := DataDB.get_questions_for_visitor(vid) if vid != "" else []
	var after_stage := DataDB.get_stage_questions(stage_id) if stage_id != "" else []
	assert_eq(after_visitor, before_visitor, "visitor questions identical after reload")
	assert_eq(after_stage, before_stage, "stage questions identical after reload")
	assert_true(DataDB.is_heavy_ready(), "an accessor finished the load")

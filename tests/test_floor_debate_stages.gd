extends GutTest
## Every bill level ends in a Floor Debate just before the vote (2026-12-07, Cameron), and a Stage Type column says
## which rooms are committees, caucuses and floor debates. The vote reading that builds on it comes later.

const KINDS := ["Committee", "Caucus", "Floor Debate"]


## A level's stage in a slot (1-10), "" for an empty slot (JSON null).
func _slot(level: Dictionary, slot: int) -> String:
	var value: Variant = level.get("stage_%d" % slot)
	return "" if value == null else str(value)


## The stage just before the vote in every level that ends in a bill's vote.
func _debate_before_the_vote() -> Dictionary:
	var out := {}
	for level: Dictionary in DataDB.levels:
		for slot in range(2, 11):
			if _slot(level, slot).begins_with("BI"):
				# A whip room (Plays If set) can sit right before the vote; it is not a debate, so look past it (2026-12-15).
				var before := slot - 1
				while before > 1 and DataDB.get_stage(_slot(level, before)).get("plays_if") != null:
					before -= 1
				out[str(level["level_id"])] = _slot(level, before)
				break
	return out


func test_only_the_three_reading_rooms_add_to_the_read() -> void:
	# Every battle room has a Stage Type since 2026-12-24; the vote reading still counts only these three.
	for stage: Dictionary in DataDB.stages:
		var kind := str(stage.get("stage_type") if stage.get("stage_type") != null else "")
		assert_eq(VoteRead.stage_points(kind, [1.0], VoteRead.config()) > 0, KINDS.has(kind), "%s, a '%s'" % [stage["stage_id"], kind])


func test_every_bill_level_ends_in_a_floor_debate_before_the_vote() -> void:
	var found := _debate_before_the_vote()
	assert_gt(found.size(), 0)
	for level_id: String in found:
		var stage := DataDB.get_stage(str(found[level_id]))
		assert_eq(str(stage.get("stage_type")), "Floor Debate", "%s's last room before the vote" % level_id)


func test_a_bill_floor_debate_is_short_and_a_loss_does_not_end_the_level() -> void:
	var generic_time := int(DataDB.get_stage("ST02").get("time_units", 0))
	for level_id: String in _debate_before_the_vote():
		var stage := DataDB.get_stage(str(_debate_before_the_vote()[level_id]))
		assert_lt(int(stage.get("time_units", 0)), generic_time, "%s takes less than the generic floor debate" % stage["stage_id"])
		assert_false(LevelRunner.loss_ends_level(stage), "%s: a loss lets the level go on" % stage["stage_id"])


func test_every_bill_floor_debate_has_the_generic_debates_members_and_questions() -> void:
	var sample := DataDB.get_stage_questions("ST02")
	assert_gt(sample.size(), 0)
	for level_id: String in _debate_before_the_vote():
		var stage_id := str(_debate_before_the_vote()[level_id])
		assert_gte(DataDB.get_stage_questions(stage_id).size(), sample.size(), "%s asks the shared questions" % stage_id)


func test_every_bill_floor_debate_has_its_own_two_questions_and_six_lines() -> void:
	for level_id: String in _debate_before_the_vote():
		var stage_id := str(_debate_before_the_vote()[level_id])
		var own := 0
		for question: Dictionary in DataDB.get_stage_questions(stage_id):
			if (question.get("stage_ids", []) as Array).size() == 1:
				own += 1
		# The party whips (OP132 to OP134) also speak in these rooms, with lines of their own (Cameron, 2026-12-08); count the others.
		var lines := 0
		for row: Dictionary in DataDB.transition_dialogue:
			if str(row.get("stage_id")) == stage_id and not ["OP132", "OP133", "OP134"].has(str(row.get("character_id"))):
				lines += 1
		# Two own questions and six lines are the floor, not the exact figure: a bill may write more (2026-12-15).
		assert_gte(own, 2, "%s: questions written for it alone" % stage_id)
		assert_gte(lines, 6, "%s: transition lines written for it, whips aside" % stage_id)


func test_every_bill_template_ends_in_a_floor_debate_then_the_vote() -> void:
	for template: Dictionary in DataDB.bill_level_templates:
		var slots := LevelTemplate.slot_numbers(template)
		var tokens: Array = []
		for slot in slots:
			if template.get("stage_%d" % slot) != null:
				tokens.append(str(template.get("stage_%d" % slot)))
		assert_eq(tokens.slice(-2), ["FLOOR_DEBATE", "VOTE"], str(template["template_id"]))
	var generic := DataDB.get_stage(str(LevelTemplate.FIXED["FLOOR_DEBATE"]))
	assert_eq(str(generic.get("stage_type")), "Floor Debate")

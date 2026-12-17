extends GutTest
## Follow If `level_not_played` (2026-12-17): a deadline scene that comes Delay days after the earlier scene was answered, and only
## while the level that scene unlocked has not been played. Pure rules: no autoloads are touched.

func _scenes() -> Array:
	return [
		{"scene_id": "DS90", "event_id": "EV90", "activates": "unlock:LV99@A", "follows": null},
		{"scene_id": "DS91", "event_id": "EV91", "follows": "DS90", "delay": 90, "follow_if": ["A", "level_not_played"]},
		{"scene_id": "DS92", "event_id": "EV92", "follows": "DS90", "delay": 90, "follow_if": ["level_not_played"]},
	]


func _log(letter: String) -> Dictionary:
	return {"DS90": {"day": 100, "choice": letter}}


func test_finds_the_unlocked_level() -> void:
	assert_eq(DecisionScenes.level_unlocked_by(_scenes()[0]), "LV99")
	assert_eq(DecisionScenes.level_unlocked_by(_scenes()[1]), "", "a scene that unlocks nothing")


func test_comes_after_the_delay_while_the_level_is_unplayed() -> void:
	assert_eq(DecisionScenes.due_day(_scenes()[1], _log("A"), {}), 190)
	assert_eq(DecisionScenes.due_day(_scenes()[2], _log("B"), {}), 190, "no letter is named in the second scene")


func test_never_comes_once_the_level_has_been_played() -> void:
	var outcomes := {"DS90": DecisionScenes.LEVEL_PLAYED}
	assert_eq(DecisionScenes.due_day(_scenes()[1], _log("A"), outcomes), -1)
	assert_eq(DecisionScenes.due_day(_scenes()[2], _log("A"), outcomes), -1)


func test_a_listed_letter_still_has_to_match() -> void:
	assert_eq(DecisionScenes.due_day(_scenes()[1], _log("B"), {}), -1, "choice B did not sponsor the bill")


func test_the_level_shows_a_deadline_until_it_is_played() -> void:
	var scenes := _scenes()
	var log := _log("A")
	assert_eq(DecisionScenes.level_deadline(scenes, log, "LV99", {}), 190, "the deadline is the follow-up's day")
	assert_eq(DecisionScenes.level_deadline(scenes, log, "LV77", {}), -1, "a level no scene unlocked")
	assert_eq(DecisionScenes.level_deadline(scenes, {}, "LV99", {}), -1, "nothing answered yet")
	assert_eq(DecisionScenes.level_deadline(scenes, _log("B"), "LV99", {}), -1, "choice B did not open the level")
	assert_eq(DecisionScenes.level_deadline(scenes, log, "LV99", {"DS90": DecisionScenes.LEVEL_PLAYED}), -1, "played")
	log["DS91"] = {"day": 190, "choice": "A"}
	log["DS92"] = {"day": 190, "choice": "A"}
	assert_eq(DecisionScenes.level_deadline(scenes, log, "LV99", {}), -1, "the deadline scenes have come")

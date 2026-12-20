extends GutTest
## A returning visitor is never asked a question twice until all applicable ones
## have been asked (QuestionRotation, Cameron 2026-12-20).

func _pool(count: int) -> Array:
	var pool: Array = []
	for i in count:
		pool.append({"question_id": "Q%d" % i})
	return pool


func test_every_question_is_asked_once_before_any_repeats() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var pool := _pool(5)
	var asked: Array = []
	var seen: Array = []
	for round in 5:
		var result := QuestionRotation.pick(pool, asked, rng)
		asked = result["asked"]
		seen.append((result["question"] as Dictionary)["question_id"])
	assert_eq(seen.size(), 5)
	var unique: Dictionary = {}
	for id in seen:
		unique[id] = true
	assert_eq(unique.size(), pool.size(), "all five asked before any repeat")


func test_a_new_round_starts_after_all_are_asked() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var pool := _pool(3)
	var asked: Array = []
	for round in 3:
		asked = QuestionRotation.pick(pool, asked, rng)["asked"]
	var result := QuestionRotation.pick(pool, asked, rng)
	assert_eq((result["asked"] as Array).size(), 1, "history restarts with the new round")


func test_questions_asked_elsewhere_are_kept() -> void:
	var rng := RandomNumberGenerator.new()
	var result := QuestionRotation.pick(_pool(1), ["OTHER"], rng)
	assert_true((result["asked"] as Array).has("OTHER"))
	var again := QuestionRotation.pick(_pool(1), result["asked"], rng)
	assert_true((again["asked"] as Array).has("OTHER"))


func test_empty_pool_gives_nothing() -> void:
	var result := QuestionRotation.pick([], ["Q1"], RandomNumberGenerator.new())
	assert_eq(result["question"], {})
	assert_eq(result["asked"], ["Q1"])


func test_setup_remembers_what_a_visitor_asked() -> void:
	GameState.visitor_questions_asked = {}
	var first := BattleSetup._question_for_visitor("VI01")
	var recorded := GameState.visitor_questions_asked.get("VI01", []) as Array
	assert_true(recorded.has(first.get("question_id")))
	GameState.visitor_questions_asked = {}

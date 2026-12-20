extends GutTest
## Topic levels (Cameron, 2026-12-20): a level about a topic instead of a bill.
## The topic works like a bill for the lean pick, the opponent draw leans
## toward the side against the player, and a Retired level leaves the Office.


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _pool() -> Array:
	var pool: Array = []
	for id in ["A", "B", "C", "D", "E", "F"]:
		pool.append({"opp_id": id})
	return pool


func _ids(people: Array) -> Array:
	var ids: Array = []
	for person: Dictionary in people:
		ids.append(str(person["opp_id"]))
	return ids


func test_topics_load_and_have_both_sides() -> void:
	assert_false(DataDB.topics.is_empty(), "the Topics tab loads")
	for tid: String in DataDB.topics:
		var topic: Dictionary = DataDB.topics[tid]
		assert_true(bool(topic.get("is_topic", false)))
		assert_eq(DataDB.get_subject(tid).get("bill_id"), tid)


func test_pilot_level_subject_is_its_topic() -> void:
	var found := false
	for level: Dictionary in DataDB.levels:
		var lid := str(level.get("level_id", ""))
		var topic := DataDB.get_level_topic(lid)
		if topic.is_empty():
			continue
		found = true
		assert_eq(DataDB.get_level_subject(lid).get("bill_id"), topic.get("bill_id"))
		assert_true(DataDB.get_floor_vote(lid).is_empty(), "a topic level has no bill")
	assert_true(found, "at least the pilot topic level exists")


func test_is_retired() -> void:
	assert_true(GameState.is_retired({"retired": "Yes"}))
	assert_true(GameState.is_retired({"retired": " yes "}))
	assert_false(GameState.is_retired({"retired": "No"}))
	assert_false(GameState.is_retired({}))


func test_preference_full_chance_seats_preferred_first() -> void:
	for seed_value in range(10):
		var got := PeopleDraw.pick(_pool(), "opp_id", {}, 2, [], _rng(seed_value), ["E", "F"], 100)
		assert_eq(_ids(got).size(), 2)
		for id in _ids(got):
			assert_true(["E", "F"].has(id), "100 percent always seats the preferred people")


func test_preference_zero_chance_changes_nothing() -> void:
	for seed_value in range(5):
		var plain := PeopleDraw.pick(_pool(), "opp_id", {}, 3, [], _rng(seed_value))
		var zero := PeopleDraw.pick(_pool(), "opp_id", {}, 3, [], _rng(seed_value), ["E", "F"], 0)
		assert_eq(_ids(plain), _ids(zero))


func test_preference_never_beats_fewer_faced() -> void:
	var faced := {"E": 3, "F": 3}
	var got := PeopleDraw.pick(_pool(), "opp_id", faced, 2, [], _rng(1), ["E", "F"], 100)
	for id in _ids(got):
		assert_false(["E", "F"].has(id), "the least-faced rule still comes first")


func test_opposing_people_empty_outside_a_topic() -> void:
	GameState.bill_stance = {}
	assert_eq(BattleSetup._opposing_people([{"opp_id": "A", "affiliation": "BO01"}]), [])

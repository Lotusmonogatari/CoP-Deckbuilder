extends GutTest
## Opponents push harder in Tier 1 and Tier 2 levels (LateMoves, 2026-12-24): the Opponents tab's bonuses and move rates.

const USUAL := [["attack", 1, 3], ["gain", 2, 4], ["block", 0, 2]]


func _person(over: Dictionary = {}) -> Dictionary:
	var person := {"tier_1_attack_bonus": {"min": 1, "max": 3}, "tier_2_attack_bonus": {"min": 3, "max": 5}, "tier_2_gain_bonus": {"min": 2, "max": 2},
		"tier_2_guard_bonus": null, "tier_1_attack_rate": null}
	person.merge(over, true)
	return person


func _count(cycle: Array, verb: String) -> int:
	return cycle.filter(func(move: Array) -> bool: return move[0] == verb).size()


func _balance(press: int, caucus: int, survival: int) -> Dictionary:
	return {"late_level_moves_press_room_percent": press, "late_level_moves_caucus_percent": caucus, "late_level_moves_survival_room_percent": survival}


func test_a_tier_0_level_changes_nothing() -> void:
	assert_eq(LateMoves.pattern(USUAL, _person({"tier_1_attack_rate": 3.0, "tier_2_attack_rate": 3.0}), 0, 100), USUAL)


func test_each_tier_adds_its_own_range() -> void:
	assert_eq(LateMoves.pattern(USUAL, _person(), 1, 100), [["attack", 2, 6], ["gain", 2, 4], ["block", 0, 2]])
	assert_eq(LateMoves.pattern(USUAL, _person(), 2, 100), [["attack", 4, 8], ["gain", 4, 6], ["block", 0, 2]])


func test_a_room_may_take_half_or_none() -> void:
	assert_eq(LateMoves.pattern(USUAL, _person(), 2, 50)[0], ["attack", 2, 6], "half of 3 to 5 is 1 to 3")
	assert_eq(LateMoves.pattern(USUAL, _person({"tier_2_attack_rate": 3.0}), 2, 0), USUAL, "none leaves the rates alone too")


func test_the_rates_say_how_often_each_move_comes() -> void:
	var cycle := LateMoves.pattern(USUAL, _person({"tier_2_attack_rate": 3.0, "tier_2_gain_rate": 2.0, "tier_2_guard_rate": 1.5}), 2, 100)
	assert_eq([_count(cycle, "attack"), _count(cycle, "gain"), _count(cycle, "block")], [6, 4, 3])
	for i in cycle.size():
		var three: Array = [cycle[i], cycle[(i + 1) % cycle.size()], cycle[(i + 2) % cycle.size()]]
		assert_lt(_count(three, "attack"), 3, "attacks are spread out, never three in a row")


func test_each_tier_has_its_own_rates() -> void:
	var person := _person({"tier_1_attack_rate": 1.0, "tier_1_gain_rate": 3.0, "tier_1_guard_rate": 2.0, "tier_2_attack_rate": 2.0})
	var first := LateMoves.pattern(USUAL, person, 1, 100)
	assert_eq([_count(first, "attack"), _count(first, "gain"), _count(first, "block")], [1, 3, 2])
	var second := LateMoves.pattern(USUAL, person, 2, 100)
	assert_eq([_count(second, "attack"), _count(second, "gain"), _count(second, "block")], [2, 1, 1])


func test_a_move_they_never_make_stays_never() -> void:
	var cycle := LateMoves.pattern([["attack", 1, 2]], _person({"tier_2_attack_rate": 3.0, "tier_2_gain_rate": 2.0}), 2, 100)
	assert_eq(cycle, [["attack", 4, 7]])
	assert_eq(_count(LateMoves.pattern(USUAL, _person({"tier_1_guard_rate": 0.0}), 1, 100), "block"), 0, "a rate of 0 is never")


func test_which_rooms_take_a_share() -> void:
	var balance := _balance(40, 60, 10)
	assert_eq(LateMoves.share_of({"bar_model": "Single"}, balance), 40)
	assert_eq(LateMoves.share_of({"bar_model": "Shared_pool", "stage_type": "Caucus"}, balance), 60)
	assert_eq(LateMoves.share_of({"bar_model": "Survival"}, balance), 10)
	assert_eq(LateMoves.share_of({"bar_model": "Shared_pool", "stage_type": null}, balance), 100)


# --- the real levels ---------------------------------------------------------------------

func _levels(want: Callable) -> Array:
	return DataDB.levels.filter(func(level: Dictionary) -> bool: return want.call(level))


func test_every_room_carries_its_levels_tier() -> void:
	for level: Dictionary in DataDB.levels:
		for stage: Dictionary in BattleSetup.expand_level(level)["stages"]:
			if str(stage["mode"]) != "Combat":
				continue
			var own_way := SpecialLevels.is_special(level) or bool(stage["member_fight"]) or PlaysIf.condition(stage) == PlaysIf.LEAN_AGAINST_PARTY
			assert_eq(int(stage["moves_tier"]), 0 if own_way else int(level["tier"]), "%s %s" % [level["level_id"], stage["stage_id"]])


func test_the_fight_uses_the_stronger_moves_and_the_data_is_left_alone() -> void:
	var stage := BattleSetup.build_inserted_stage(str(_levels(func(l: Dictionary) -> bool: return int(l["tier"]) == 0)[0]["level_id"]), "ST02")
	var usual: Array = BattleSetup.for_playtest_stage(stage, {}, GameState.meta)["opponents"]
	assert_eq(usual, stage["opponents"], "Tier 0")
	stage["moves_tier"] = 2
	var late: Array = BattleSetup.for_playtest_stage(stage, {}, GameState.meta)["opponents"]
	for i in late.size():
		assert_eq(late[i]["intent_pattern"], LateMoves.pattern(usual[i]["intent_pattern"], usual[i], 2, 100))
		assert_eq(DataDB.get_opponent(str(usual[i]["opp_id"]))["intent_pattern"], usual[i]["intent_pattern"], "the loaded person is unchanged")


func test_the_briefing_warns_only_where_it_is_true() -> void:
	var warned := 0
	for level: Dictionary in DataDB.levels:
		var view := LevelBriefing.build(BattleSetup.expand_level(level), Difficulty.STANDARD, DataDB.balance_base, {"purpose": {}})
		if int(level["tier"]) == 0:
			assert_false(view["late_moves"], str(level["level_id"]))
		elif view["late_moves"]:
			warned += 1
	assert_gt(warned, 0, "some higher-tier level warns the player")


func test_each_tier_has_its_own_warning() -> void:
	assert_eq(LevelBriefingView.late_moves_text(1), Text.say("briefing.late_moves_tier_1"))
	assert_eq(LevelBriefingView.late_moves_text(2), Text.say("briefing.late_moves_tier_2"))
	assert_ne(LevelBriefingView.late_moves_text(1), LevelBriefingView.late_moves_text(2))


func test_the_warning_follows_the_columns() -> void:
	var room := {"moves_tier": 2, "bar_model": "Shared_pool", "stage_type": null, "opponents": [_person()]}
	assert_true(LateMoves.any_stronger([room], _balance(50, 50, 0)))
	room["opponents"] = [{}]
	assert_false(LateMoves.any_stronger([room], _balance(50, 50, 0)), "blank columns: their usual moves")
	room["opponents"] = [_person()]
	room["bar_model"] = "Survival"
	assert_false(LateMoves.any_stronger([room], _balance(50, 50, 0)), "a room that takes none of the bonus")

extends GutTest
## The party leaders on a bill's lean screen (2026-12-24, Cameron): every party once, drawn by its position, the player's own first.


func test_every_party_is_shown_once_and_the_players_own_is_first() -> void:
	for bill: Dictionary in DataDB.floor_votes.values():
		var order := PartyLeaderStrip.order(bill, "PT03")
		assert_eq(order.size(), (bill["positions"] as Array).size(), str(bill["bill_id"]))
		assert_true(bool(order[0]["own"]))
		assert_eq(order.filter(func(entry: Dictionary) -> bool: return bool(entry["own"])).size(), 1)


func test_the_picture_follows_the_position() -> void:
	assert_eq(PartyLeaderStrip.expression_for("sponsor"), ArtLoader.GAINING)
	assert_eq(PartyLeaderStrip.expression_for("supports"), ArtLoader.GAINING)
	assert_eq(PartyLeaderStrip.expression_for("opposes"), ArtLoader.ATTACKING)
	assert_eq(PartyLeaderStrip.expression_for("undecided"), ArtLoader.NEUTRAL)


func test_a_subject_nobody_has_a_position_on_has_no_strip() -> void:
	assert_null(PartyLeaderStrip.build({"bill_id": "TP900", "is_topic": true, "positions": []}, "PT03"))


func test_two_backings_changed_on_cameron_s_word() -> void:
	assert_gt(ModifierEffects.level_win_resource_bonus([DataDB.get_modifier("M30")], "XP"), 0)
	assert_gt(ModifierEffects.level_win_resource_bonus([DataDB.get_modifier("M30")], "Funds"), 0)
	var whip: Dictionary = DataDB.stages.filter(func(s: Dictionary) -> bool: return s.get("stage_type") == "Whip Meeting")[0]
	assert_gt(ModifierEffects.battle_start_bonus([DataDB.get_modifier("M16")], whip)["start_support"], 0)

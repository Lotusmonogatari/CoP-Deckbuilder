extends GutTest
## BriefingSummary: the level briefing's rewards, totals and order.

func _stage(name: String, rep: int, jiban: int, yen: int, party: int, xp: int) -> Dictionary:
	return {"name_en": name, "win_delta_reputation": rep, "win_delta_jiban": jiban,
		"win_delta_yen": yen, "win_delta_party_support": party, "win_delta_xp": xp}


func test_rewards_are_listed_reputation_first_then_xp_then_funds() -> void:
	var rewards := BriefingSummary.stage_rewards(_stage("A", 1, 2, 30000, 3, 60))
	assert_eq(BriefingSummary.ordered(rewards),
		["Reputation", "Constituency support", "Party support", "XP", "Funds"] as Array[String])


func test_a_zero_reward_is_left_out() -> void:
	var rewards := BriefingSummary.stage_rewards(_stage("A", 0, 2, 0, 0, 10))
	assert_eq(BriefingSummary.ordered(rewards), ["Constituency support", "XP"] as Array[String])


func test_totals_add_every_stage_together() -> void:
	var total := BriefingSummary.total_rewards([_stage("A", 1, 2, 30000, 0, 60), _stage("B", 2, -2, 40000, 1, 55)])
	assert_eq(int(total["Reputation"]), 3)
	assert_false(total.has("Constituency support"), "+2 and -2 cancel out")
	assert_eq(int(total["Funds"]), 70000)
	assert_eq(int(total[BriefingSummary.XP]), 115)


func test_a_level_with_one_shown_stage_lists_no_stage_section() -> void:
	assert_false(BriefingSummary.lists_stages([]))
	assert_false(BriefingSummary.lists_stages([{"name_en": "Town Hall"}]))
	assert_true(BriefingSummary.lists_stages([{"name_en": "A"}, {"name_en": "B"}]))


## The Funds limit is said before the player commits (2026-12-30, Cameron).
func test_the_funds_note_says_what_fits() -> void:
	var bonus := {"meta": {"Funds": {"min": 0, "max": 20000}}}
	assert_eq(BriefingSummary.funds_note({"Funds": 80000}, bonus, {"funds_limit": 200000, "funds_room": 100000}), {}, "all of it fits")
	assert_eq(BriefingSummary.funds_note({"Funds": 80001}, bonus, {"funds_limit": 200000, "funds_room": 100000}),
		{"limit": 200000, "room": 100000}, "the top of the bonus counts")
	assert_eq(BriefingSummary.funds_note({"Funds": 1}, {}, {"funds_limit": 100000, "funds_room": 0}), {"limit": 100000, "room": 0}, "at the limit")
	assert_eq(BriefingSummary.funds_note({"Funds": 1}, {}, {"funds_limit": 100000, "funds_room": -5}), {"limit": 100000, "room": 0}, "above it")
	assert_eq(BriefingSummary.funds_note({"Reputation": 3}, {}, {"funds_limit": 100000, "funds_room": 0}), {}, "a level that pays no Funds says nothing")
	assert_eq(BriefingSummary.funds_note({"Funds": 5}, {}, {}), {}, "nothing is claimed without the player's numbers")

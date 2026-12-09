extends GutTest
## Card sounds by strength (2026-12-09, Cameron): a played card makes the low, mid or high sound by what it actually did in
## the room (support gained plus opposition lost). The two limits are Balance rows; nothing here types a number.

var _saved_sounds: Dictionary = {}


func before_each() -> void:
	_saved_sounds = DataDB.sounds.duplicate(true)
	# Start every test from "no card sound has a file", whatever files the game ships with,
	# so each test says exactly which sounds it has.
	for sound_name: Variant in DataDB.sounds.keys():
		if str(sound_name).begins_with("card_"):
			DataDB.sounds[sound_name]["file"] = ""


func after_each() -> void:
	DataDB.sounds = _saved_sounds


func _low() -> int:
	return int(DataDB.balance.get("card_sound_low_max"))


func _mid() -> int:
	return int(DataDB.balance.get("card_sound_mid_max"))


func _tier_of(total: int) -> String:
	return CardSoundTier.tier({"gained": total, "opponent_lost": 0}, _low(), _mid())


func test_the_limits_are_workbook_numbers_in_order() -> void:
	assert_true(DataDB.balance.has("card_sound_low_max"))
	assert_true(DataDB.balance.has("card_sound_mid_max"))
	assert_lt(_low(), _mid(), "the low limit sits below the mid limit")


func test_nothing_moved_is_low_and_each_limit_belongs_to_the_lower_tier() -> void:
	assert_eq(_tier_of(0), CardSoundTier.LOW)
	assert_eq(_tier_of(_low()), CardSoundTier.LOW)
	assert_eq(_tier_of(_low() + 1), CardSoundTier.MID)
	assert_eq(_tier_of(_mid()), CardSoundTier.MID)
	assert_eq(_tier_of(_mid() + 1), CardSoundTier.HIGH)


func test_gain_and_attack_are_summed_and_guard_gaffe_and_draw_are_ignored() -> void:
	var applied := {"gained": _low(), "opponent_lost": 1, "guard": 99, "gaffe": 99, "drawn": 99}
	assert_eq(CardSoundTier.value(applied), _low() + 1)
	assert_eq(CardSoundTier.tier(applied, _low(), _mid()), CardSoundTier.MID, "gain plus attack crosses the limit")


func test_values_count_as_absolute_numbers() -> void:
	assert_eq(CardSoundTier.value({"gained": -3, "opponent_lost": 2}), 5)


func test_a_missing_applied_dictionary_is_low() -> void:
	assert_eq(CardSoundTier.tier({}, _low(), _mid()), CardSoundTier.LOW)


func test_a_card_the_room_ignores_is_the_useless_sound_whatever_it_did() -> void:
	var result := {"does_nothing": true, "applied": {"gained": _mid() + 5, "opponent_lost": 0}}
	assert_eq(Audio.card_sound_name(result), "card_useless")


func test_a_tier_with_no_file_falls_back_to_the_plain_card_sound() -> void:
	for tier in ["low", "mid", "high"]:
		DataDB.sounds["card_played_" + tier + "_1"]["file"] = ""
	var result := {"applied": {"gained": _mid() + 1, "opponent_lost": 0}}
	assert_eq(Audio.card_sound_name(result), "card_played")


func test_a_tier_with_a_file_plays_its_own_sound() -> void:
	DataDB.sounds["card_played_high_1"]["file"] = "effects/high.ogg"
	DataDB.sounds["card_played_mid_1"]["file"] = ""
	assert_eq(Audio.card_sound_name({"applied": {"gained": _mid() + 1, "opponent_lost": 0}}), "card_played_high_1")
	assert_eq(Audio.card_sound_name({"applied": {"gained": _low() + 1, "opponent_lost": 0}}), "card_played",
		"the mid tier has no file, so it falls back")


func test_numbered_variants_are_listed_in_number_order_and_blank_ones_skipped() -> void:
	DataDB.sounds["card_played_low_1"]["file"] = "effects/a.ogg"
	DataDB.sounds["card_played_low_10"] = {"file": "effects/c.ogg", "bus": "effects"}
	DataDB.sounds["card_played_low_2"] = {"file": "effects/b.ogg", "bus": "effects"}
	DataDB.sounds["card_played_low_3"] = {"file": "", "bus": "effects"}
	assert_eq(Audio.sound_variants("card_played_low"),
		["card_played_low_1", "card_played_low_2", "card_played_low_10"] as Array[String])


func test_a_stem_does_not_pick_up_another_stems_variants() -> void:
	DataDB.sounds["card_played_low_1"]["file"] = "effects/a.ogg"
	DataDB.sounds["card_played"]["file"] = "effects/plain.ogg"
	assert_eq(Audio.sound_variants("card_played"), ["card_played"] as Array[String],
		"card_played_low_1 belongs to the low stem, not the plain one")


func test_the_bare_stem_counts_as_a_variant_too() -> void:
	DataDB.sounds["card_played_low"] = {"file": "effects/bare.ogg", "bus": "effects"}
	DataDB.sounds["card_played_low_1"]["file"] = "effects/a.ogg"
	assert_eq(Audio.sound_variants("card_played_low"), ["card_played_low", "card_played_low_1"] as Array[String])


func test_a_card_picks_among_its_tiers_variants_and_never_repeats_one_twice_running() -> void:
	DataDB.sounds["card_played_low_1"]["file"] = "effects/a.ogg"
	DataDB.sounds["card_played_low_2"] = {"file": "effects/b.ogg", "bus": "effects"}
	DataDB.sounds["card_played_low_3"] = {"file": "effects/c.ogg", "bus": "effects"}
	var result := {"applied": {"gained": _low(), "opponent_lost": 0}}
	var allowed := Audio.card_sound_candidates(result)
	assert_eq(allowed.size(), 3)
	var previous := ""
	for _i in 40:
		var picked := Audio.card_sound_name(result)
		assert_true(picked in allowed, "%s is one of the low variants" % picked)
		assert_ne(picked, previous, "the same variant did not play twice running")
		previous = picked


func test_a_tier_with_variants_in_another_tier_falls_back_only_when_it_has_none() -> void:
	DataDB.sounds["card_played_low_2"] = {"file": "effects/b.ogg", "bus": "effects"}
	assert_eq(Audio.card_sound_candidates({"applied": {"gained": _mid() + 1, "opponent_lost": 0}}),
		["card_played"] as Array[String], "the high tier has no file and the plain stem is blank, so the silent plain stem")


func test_the_useless_sound_can_have_variants_too() -> void:
	DataDB.sounds["card_useless_1"] = {"file": "effects/u1.ogg", "bus": "effects"}
	DataDB.sounds["card_useless_2"] = {"file": "effects/u2.ogg", "bus": "effects"}
	DataDB.sounds["card_useless"]["file"] = ""
	assert_eq(Audio.card_sound_candidates({"does_nothing": true}),
		["card_useless_1", "card_useless_2"] as Array[String])


func test_all_three_tier_entries_exist_on_the_effects_bus() -> void:
	for tier in ["low", "mid", "high"]:
		var entry: Variant = DataDB.sounds.get("card_played_%s_1" % tier)
		assert_true(entry is Dictionary, "sounds.json has card_played_%s_1" % tier)
		assert_eq(str((entry as Dictionary).get("bus")), "effects")

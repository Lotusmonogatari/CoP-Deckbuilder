extends GutTest
## Card sounds by strength (2026-12-09, Cameron): a played card makes the low, mid or high sound by what it actually did in
## the room (support gained plus opposition lost). The two limits are Balance rows; nothing here types a number.

var _saved_sounds: Dictionary = {}


func before_each() -> void:
	_saved_sounds = DataDB.sounds.duplicate(true)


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
		DataDB.sounds["card_played_" + tier]["file"] = ""
	var result := {"applied": {"gained": _mid() + 1, "opponent_lost": 0}}
	assert_eq(Audio.card_sound_name(result), "card_played")


func test_a_tier_with_a_file_plays_its_own_sound() -> void:
	DataDB.sounds["card_played_high"]["file"] = "effects/high.ogg"
	DataDB.sounds["card_played_mid"]["file"] = ""
	assert_eq(Audio.card_sound_name({"applied": {"gained": _mid() + 1, "opponent_lost": 0}}), "card_played_high")
	assert_eq(Audio.card_sound_name({"applied": {"gained": _low() + 1, "opponent_lost": 0}}), "card_played",
		"the mid tier has no file, so it falls back")


func test_all_three_tier_entries_exist_on_the_effects_bus() -> void:
	for tier in ["low", "mid", "high"]:
		var entry: Variant = DataDB.sounds.get("card_played_" + tier)
		assert_true(entry is Dictionary, "sounds.json has card_played_%s" % tier)
		assert_eq(str((entry as Dictionary).get("bus")), "effects")

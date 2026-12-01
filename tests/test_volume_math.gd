extends GutTest
## The five sound sliders as numbers (VolumeMath), and the music order (MusicPlaylist). Pure code: no audio server.


func test_full_volume_is_zero_decibels_and_half_is_about_minus_six() -> void:
	assert_almost_eq(VolumeMath.to_db(100), 0.0, 0.001)
	assert_almost_eq(VolumeMath.to_db(50), -6.02, 0.05)


func test_a_slider_at_zero_is_silent() -> void:
	assert_true(VolumeMath.is_silent(0))
	assert_eq(VolumeMath.to_db(0), VolumeMath.SILENT_DB)
	assert_false(VolumeMath.is_silent(1))


func test_every_step_up_is_louder() -> void:
	var last := VolumeMath.to_db(0)
	for level in range(1, 101):
		var now := VolumeMath.to_db(level)
		assert_gt(now, last, "level %d is louder than %d" % [level, level - 1])
		last = now


func test_levels_outside_the_range_are_held_inside_it() -> void:
	assert_eq(VolumeMath.to_db(250), VolumeMath.to_db(100))
	assert_eq(VolumeMath.to_db(-5), VolumeMath.SILENT_DB)


func test_clean_keeps_numbers_and_replaces_anything_else() -> void:
	assert_eq(VolumeMath.clean(70, 50), 70)
	assert_eq(VolumeMath.clean(70.4, 50), 70)
	assert_eq(VolumeMath.clean(400, 50), 100)
	assert_eq(VolumeMath.clean(-3, 50), 0)
	assert_eq(VolumeMath.clean("loud", 50), 50)
	assert_eq(VolumeMath.clean(null, 50), 50)


func test_the_five_sliders_are_master_music_cues_effects_interface() -> void:
	assert_eq(VolumeMath.KEYS, ["master", "music", "cues", "effects", "interface"] as Array[String])


# ---- the playlist order ---------------------------------------------------------------------------------------------

func test_files_keep_the_order_written_and_drop_blanks() -> void:
	var entries := [{"file": "a.ogg"}, {"file": ""}, "b.ogg", {"title": "no file"}, {"file": " c.ogg "}]
	assert_eq(MusicPlaylist.files(entries), ["a.ogg", "b.ogg", "c.ogg"] as Array[String])
	assert_eq(MusicPlaylist.files(null), [] as Array[String])


func test_the_list_wraps_from_the_last_back_to_the_first() -> void:
	assert_eq(MusicPlaylist.next_index(0, 3), 1)
	assert_eq(MusicPlaylist.next_index(2, 3), 0)
	assert_eq(MusicPlaylist.next_index(0, 1), 0)
	assert_eq(MusicPlaylist.next_index(0, 0), -1)


func test_a_missing_track_is_skipped() -> void:
	var names: Array[String] = ["a.ogg", "b.ogg", "c.ogg"]
	var only_c := func(file: String) -> bool: return file == "c.ogg"
	assert_eq(MusicPlaylist.first_playable(names, 0, only_c), 2)
	assert_eq(MusicPlaylist.first_playable(names, 2, only_c), 2)
	var none := func(_file: String) -> bool: return false
	assert_eq(MusicPlaylist.first_playable(names, 0, none), -1, "nothing to play ends the search")
	assert_eq(MusicPlaylist.first_playable([] as Array[String], 0, only_c), -1)


func test_the_search_wraps_past_the_end() -> void:
	var names: Array[String] = ["a.ogg", "b.ogg", "c.ogg"]
	var only_a := func(file: String) -> bool: return file == "a.ogg"
	assert_eq(MusicPlaylist.first_playable(names, 1, only_a), 0)

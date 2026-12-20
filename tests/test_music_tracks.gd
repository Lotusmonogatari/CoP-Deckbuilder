extends GutTest
## The music track list (2026-12-20): file names split into ID, group and name; switching tracks off; the music skipping them.


func test_a_file_name_splits_into_id_group_and_name() -> void:
	var track := MusicTracks.parse("music/y01_the_northern_chamber.ogg")
	assert_eq(track["id"], "Y01")
	assert_eq(track["group"], "Y")
	assert_eq(track["number"], 1)
	assert_eq(track["name"], "The Northern Chamber")


func test_codes_can_be_any_letters_or_digits() -> void:
	assert_eq(MusicTracks.parse("mh02_to_the_northern_sky_haibi_2000.ogg")["group"], "MH")
	assert_eq(MusicTracks.parse("mh02_to_the_northern_sky_haibi_2000.ogg")["name"], "To the Northern Sky Haibi 2000")
	assert_eq(MusicTracks.parse("80s03_night_drive.ogg")["group"], "80S")
	assert_eq(MusicTracks.parse("80s03_night_drive.ogg")["id"], "80S03")
	assert_eq(MusicTracks.parse("ne10_big_wave.ogg")["number"], 10)


func test_a_file_with_no_code_is_not_refused() -> void:
	var track := MusicTracks.parse("lullaby.ogg")
	assert_eq(track["name"], "Lullaby")
	assert_eq(track["group"], "")


func test_groups_are_sorted_with_tracks_in_number_order() -> void:
	var files: Array[String] = ["y02_b.ogg", "mh01_a.ogg", "y01_c.ogg", "y10_d.ogg"]
	var groups := MusicTracks.groups(files)
	assert_eq([groups[0]["group"], groups[1]["group"]], ["MH", "Y"])
	var order: Array = []
	for track: Dictionary in groups[1]["tracks"]:
		order.append(track["id"])
	assert_eq(order, ["Y01", "Y02", "Y10"])


func test_switching_tracks_off_and_on() -> void:
	var off := MusicTracks.with_track([], "a.ogg", false)
	assert_eq(off, ["a.ogg"] as Array[String])
	assert_eq(MusicTracks.with_track(off, "a.ogg", true).size(), 0)
	assert_eq(MusicTracks.with_track(off, "a.ogg", false).size(), 1, "off twice is still one entry")
	var group := MusicTracks.with_files(off, ["a.ogg", "b.ogg"], false)
	assert_eq(group.size(), 2)
	assert_eq(MusicTracks.count_on(["a.ogg", "b.ogg", "c.ogg"], group), 1)


func test_the_playlist_skips_a_track_switched_off() -> void:
	var before: Array[String] = Layout.music_off.duplicate()
	var names := MusicPlaylist.files(DataDB.playlist)
	assert_gt(names.size(), 1, "the playlist has tracks")
	Layout.music_off = [names[0]]
	var at := MusicPlaylist.first_playable(names, 0, func(file: String) -> bool: return Layout.track_is_on(file))
	assert_eq(at, 1, "the first track is off, so the second plays")
	Layout.music_off = names.duplicate()
	assert_eq(MusicPlaylist.first_playable(names, 0, func(file: String) -> bool: return Layout.track_is_on(file)), -1, "all off is silence")
	Layout.music_off = before

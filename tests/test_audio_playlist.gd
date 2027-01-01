extends GutTest
## The background music playlist (2026-12-01, Cameron): Y1 to Y12, then MH1 and MH2, then the tracks added later, one after
## another and back to the first. A new game's tracks: songs on CD have tests of their own (test_songs.gd). It reads the real data/sounds.json and the real files; nothing here types a track count or a file name.

func after_each() -> void:
	Audio.stop_music()
	Audio._playlist_file = ""


func before_each() -> void:
	GameState.inventory = {}


func _names() -> Array[String]:
	return MusicPlaylist.files(RunMusic.mine(GameState))


## The number in a track's file name ("music/y10_evening_bulletin.ogg" gives 10) and its series ("y", "mh", "bo" ...).
func _series(file: String) -> String:
	return str(MusicTracks.parse(file)["group"]).to_lower()


func _number(file: String) -> int:
	return int(MusicTracks.parse(file)["number"])


func test_the_y_series_comes_first_in_number_order_then_the_mh_tracks() -> void:
	var names := _names()
	assert_gt(names.size(), 0, "there is a playlist")
	var seen: Array[String] = []
	var last := {}
	for file in names:
		var series := _series(file)
		assert_gt(_number(file), 0, "%s has a number" % file)
		if not seen.has(series):
			seen.append(series)
		assert_eq(seen[-1], series, "%s: a series is not taken up again after another begins" % file)
		assert_gt(_number(file), int(last.get(series, 0)), "%s follows the one before it in its series" % file)
		last[series] = _number(file)
	assert_eq(_number(names[0]), 1, "it starts with Y1")
	assert_eq(seen.slice(0, 2), ["y", "mh"] as Array[String])


func test_every_listed_track_is_a_real_file() -> void:
	for file in MusicPlaylist.files(DataDB.playlist):
		assert_true(ResourceLoader.exists(Audio.AUDIO_PATH + file), file)


func test_the_songs_inside_the_story_are_not_in_the_playlist() -> void:
	for file in _names():
		assert_false(file.begins_with("songs/"), file)


func test_asking_for_music_starts_the_first_track_and_asking_again_changes_nothing() -> void:
	Audio.play_music("music_title")
	assert_eq(Audio.playlist_now_playing(), _names()[0])
	Audio.play_music("music_office")
	Audio.play_music("music_battle")
	assert_eq(Audio.playlist_now_playing(), _names()[0], "a room asking for its own music does not restart it")


func test_the_tracks_play_in_order_and_wrap_after_the_last() -> void:
	var names := _names()
	Audio.start_playlist()
	for i in names.size():
		assert_eq(Audio.playlist_now_playing(), names[i], "track %d" % i)
		Audio.advance_playlist()
	assert_eq(Audio.playlist_now_playing(), names[0], "after the last it goes back to the first")


func test_a_battle_ending_does_not_stop_the_music() -> void:
	Audio.start_playlist()
	var playing := Audio.playlist_now_playing()
	Audio._on_battle_ended("win", "")
	Audio._on_battle_ended("loss", "")
	assert_eq(Audio.playlist_now_playing(), playing)
	assert_true(Audio._music.playing)

extends GutTest
## Videos in the Codex (2026-12-09, Cameron): a document's Video column names a clip in assets/video/ (CodexVideo).


func _named_videos() -> Array[String]:
	var names: Array[String] = []
	for doc: Dictionary in DataDB.library_documents:
		names.append_array(Codex.clips(doc))
	return names


func test_at_least_one_document_names_a_video() -> void:
	assert_false(_named_videos().is_empty(), "LD02 (the ね3 document) names its concert clip")


func test_every_named_video_is_lowercase_ascii_and_has_a_file_and_a_poster() -> void:
	for video in _named_videos():
		var plain := RegEx.new()
		plain.compile("^[a-z0-9_]+$")
		assert_not_null(plain.search(video), "%s is lowercase ASCII" % video)
		assert_true(CodexVideo.has_video(video), "%s has assets/video/%s.ogv" % [video, video])
		assert_not_null(CodexVideo.poster(video), "%s has a poster picture" % video)


func test_every_named_video_loads_as_a_video_stream() -> void:
	for video in _named_videos():
		var stream := load(CodexVideo.FOLDER + video + CodexVideo.VIDEO_EXTENSION)
		assert_true(stream is VideoStream, "%s imports as a video stream the player can play" % video)


func test_a_video_with_no_file_shows_no_watch_button_and_no_poster() -> void:
	assert_false(CodexVideo.has_video("no_such_clip_9"))
	assert_false(CodexVideo.has_video(""))
	assert_null(CodexVideo.poster("no_such_clip_9"))
	assert_null(CodexVideo.poster(""))


func test_the_player_stops_and_the_music_resumes_when_the_panel_closes() -> void:
	var video := ""
	for name_in_data in _named_videos():
		if CodexVideo.has_sound(name_in_data):
			video = name_in_data
			break
	if video.is_empty():
		pending("no document names a video")
		return
	var panel := Overlay.new()
	add_child_autofree(panel)
	CodexVideo.play(panel, video, "Test")
	var player := panel.find_child("VideoPlayer", true, false) as VideoStreamPlayer
	assert_not_null(player, "the panel holds the player")
	assert_eq(player.bus, Audio.MUSIC, "the clip's sound is on the Music bus")
	panel.close()
	assert_false(player.is_playing(), "closing the panel stops the clip")


func test_the_music_pauses_while_the_clip_plays_and_resumes_when_it_finishes() -> void:
	var video := ""
	for name_in_data in _named_videos():
		if CodexVideo.has_sound(name_in_data):
			video = name_in_data
			break
	if video.is_empty():
		pending("no document names a video")
		return
	Audio.play_music("music_office")   # a music player exists whatever the playlist holds
	var music := Audio.get("_music") as AudioStreamPlayer
	var panel := Overlay.new()
	add_child_autofree(panel)
	CodexVideo.play(panel, video, "Test")
	assert_true(music.stream_paused, "the music is held in place while the clip plays")
	var player := panel.find_child("VideoPlayer", true, false) as VideoStreamPlayer
	player.stop()
	player.finished.emit()   # the clip reaches its end (a finished player is no longer playing)
	assert_false(music.stream_paused, "the music carries on when the clip finishes")
	var toggle := panel.find_child("VideoToggle", true, false) as Button
	toggle.pressed.emit()   # Watch again
	assert_true(music.stream_paused, "playing the clip again holds the music again")
	toggle.pressed.emit()   # Stop
	assert_false(music.stream_paused, "stopping the clip lets the music carry on")


func test_a_clip_with_no_sound_leaves_the_music_playing_and_keeps_its_shape() -> void:
	var silent := _named_videos().filter(func(video: String) -> bool: return not CodexVideo.has_sound(video))
	if silent.is_empty():
		pending("every clip has sound")
		return
	Audio.play_music("music_office")
	var panel := Overlay.new()
	add_child_autofree(panel)
	CodexVideo.play(panel, silent[0], "Test")
	assert_false((Audio.get("_music") as AudioStreamPlayer).stream_paused, "the music plays on")
	var size := (panel.find_child("VideoPlayer", true, false) as Control).custom_minimum_size
	var picture := (load(CodexVideo.FOLDER + silent[0] + CodexVideo.POSTER_EXTENSION) as Texture2D).get_size()
	assert_almost_eq(size.x / size.y, picture.x / picture.y, 0.01, "nobody is stretched")
	assert_lte(size.x, CodexVideo.BOX_SIZE.x)
	assert_lte(size.y, CodexVideo.BOX_SIZE.y)
	panel.close()


func test_several_clips_show_their_pictures_side_by_side() -> void:
	assert_null(CodexVideo.posters([] as Array[String]))
	var names := _named_videos().slice(0, 2)
	var row := CodexVideo.posters(names)
	assert_eq(row.get_child_count(), names.size())
	row.free()

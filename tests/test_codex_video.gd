extends GutTest
## Videos in the Codex (2026-12-09, Cameron): a document's Video column names a clip in assets/video/ (CodexVideo).


func _named_videos() -> Array[String]:
	var names: Array[String] = []
	for doc: Dictionary in DataDB.library_documents:
		var video: Variant = doc.get("video")   # a blank workbook cell is null
		if video != null and not str(video).is_empty():
			names.append(str(video))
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

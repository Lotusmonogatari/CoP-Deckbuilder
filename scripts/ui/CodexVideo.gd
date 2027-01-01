class_name CodexVideo
extends RefCounted
## Videos in the Codex (2026-12-09, Cameron): a Library document names a clip in its Video column, the clip lives in assets/video/,
## and the reader shows its poster picture and a Watch button that opens the clip full screen.
##
## FILES: assets/video/<name>.ogv (Ogg Theora with Vorbis sound, the one format Godot plays on every platform) and
## assets/video/<name>.png (a poster frame, because a stopped video draws nothing). tools/make_video.sh makes both from an mp4.
## <name> is lowercase ASCII (subject_slug_number, e.g. ne3_concert_1); the exporter refuses a Video column that names a missing file.
##
## SOUND: the clip plays on the Music bus (so the Music slider is its volume). The background playlist pauses in place when the clip starts
## and carries on from the same spot when the clip finishes, is stopped, or the screen is closed.

const FOLDER := "res://assets/video/"
const VIDEO_EXTENSION := ".ogv"
const POSTER_EXTENSION := ".png"

## The playing box, a 9:16 portrait clip sized to leave room for the heading, the Stop button and the Close button on a 1080x2340 screen.
const BOX_SIZE := Vector2(900.0, 1600.0)
const POSTER_HEIGHT := 220.0


static func has_video(video_name: String) -> bool:
	return not video_name.is_empty() and ResourceLoader.exists(FOLDER + video_name + VIDEO_EXTENSION)


## The document's picture for the clip, or null when the poster file is not there (the Watch button still works without it).
static func poster(video_name: String) -> Control:
	var path := FOLDER + video_name + POSTER_EXTENSION
	if video_name.is_empty() or not ResourceLoader.exists(path):
		return null
	var texture := load(path) as Texture2D
	if texture == null:
		return null
	var picture := TextureRect.new()
	picture.name = "VideoPoster"
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(0, ScrollStyle.len_px(POSTER_HEIGHT))
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture


## Opens `panel` as the player for the clip and starts it. Closing the panel in any way stops the clip and puts the music back.
static func play(panel: Overlay, video_name: String, title: String) -> void:
	var stream := load(FOLDER + video_name + VIDEO_EXTENSION) as VideoStream
	if stream == null:
		return
	var player := VideoStreamPlayer.new()
	player.name = "VideoPlayer"
	player.stream = stream
	player.bus = Audio.MUSIC
	player.expand = true
	player.custom_minimum_size = BOX_SIZE
	player.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var button := Button.new()
	button.name = "VideoToggle"
	button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
	LevelBriefingStyles.dress_button(button, OfficeFrameStyles.look(), false)
	button.text = Text.say("codex.stop")
	# The music is held in place while the clip's own sound plays, and carries on from the same spot the moment the clip
	# ends, is stopped, or the screen is closed (Cameron, 2026-12-09).
	button.pressed.connect(func() -> void:
		if player.is_playing():
			player.stop()
			Audio.resume_music()
			button.text = Text.say("codex.watch")
		else:
			Audio.pause_music()
			player.play()
			button.text = Text.say("codex.stop"))
	player.finished.connect(func() -> void:
		Audio.resume_music()
		button.text = Text.say("codex.watch"))
	panel.closed.connect(func() -> void:
		player.stop()
		Audio.resume_music(), CONNECT_ONE_SHOT)
	Audio.pause_music()
	panel.open(title, [player, button] as Array[Control], "", Text.say("codex.video_close"))
	player.play()

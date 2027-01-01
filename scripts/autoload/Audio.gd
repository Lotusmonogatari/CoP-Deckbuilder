extends Node
## Everything the game is heard to do.
##
## It listens to EventBus and plays whatever data/sounds.json names against
## the moment that just happened. No screen calls this to make a noise, and no
## filename appears in any script — a sound is a row in a data file, like
## everything else in this project.
##
## THE BACKGROUND MUSIC (2026-12-01, Cameron) is the "playlist" in sounds.json:
## one track after another in the order written, and back to the first after
## the last. It starts the first time any screen asks for music (the title
## screen does) and plays on through every screen and battle. While the
## playlist has tracks, the per-room names (music_office, music_battle,
## music_title) start nothing of their own, and a battle ending does not stop
## the music; a cosmetic music package whose own track is a real file still
## takes over. Every other entry in sounds.json still has an empty filename,
## which is a no-op, and a filename that points at something missing logs one
## quiet line the first time and is then never mentioned again.
##
## FOUR BUSES, on purpose. Music, Effects, Speech (the Cues slider) and
## Interface are mixed and muted separately, because spoken lines need to be
## turnable-off without losing the score, and the score needs to duck under
## them when they arrive. Master sits over all of them. The player's five
## sliders (Layout.volume_level, VolumeMath) set these buses.
##
## RULES CODE DOES NOT USE THIS. Same rule as EventBus: scripts/rules/ takes
## values in and hands results back, and is tested with none of this running.

const MUSIC := "Music"
const EFFECTS := "Effects"
const SPEECH := "Speech"
const INTERFACE := "Interface"

## Which bus each sound slider (VolumeMath.KEYS) sets. "Cues" is the speech bus: the banner sound and any voice lines.
const BUS_FOR_SLIDER := {"master": "Master", "music": MUSIC, "cues": SPEECH, "effects": EFFECTS, "interface": INTERFACE}

const AUDIO_PATH := "res://assets/audio/"

## How many effects can overlap. A card, a gaffe warning and a turn ending
## can all land within a second of each other, and cutting one off to start
## the next sounds like a bug.
const EFFECT_VOICES := 6

var _effect_players: Array[AudioStreamPlayer] = []
var _next_effect := 0
## The card sound picked last, so a card with several variants does not repeat one.
var _last_card_sound := ""
var _music: AudioStreamPlayer = null
var _speech: AudioStreamPlayer = null

## The playlist: the track that is playing (or last played), and whether the music player is playing one of its tracks (a cosmetic
## package's track, a song on the Sapporo Stage or a one-off music sound sets this false).
var _playlist_file := ""
var _music_is_playlist := false
## A song asked for by itself (play_song) has played to its end; the Sapporo Stage listens for it.
signal song_finished(file: String)
## True while a song asked for by itself plays (play_song); the playlist goes on after it.
var _music_is_song := false
var _song_file := ""

## Filenames already reported missing, so a sound that is not there is
## mentioned once rather than on every card played.
var _already_warned: Dictionary = {}


func _ready() -> void:
	_build_players()
	_listen()
	# The buses are set from the saved sliders by Layout, which loads after this and reads the settings file.


# ---------------------------------------------------------------------------
# Asking for a sound
# ---------------------------------------------------------------------------

## Plays a named sound from sounds.json. Unknown names, blank filenames and
## missing files are all quietly nothing.
func play(sound_name: String) -> void:
	var entry := _entry(sound_name)
	if entry.is_empty():
		return

	var stream := _stream(str(entry.get("file", "")))
	if stream == null:
		return

	match str(entry.get("bus", EFFECTS)).to_lower():
		"music": _play_music_stream(stream, bool(entry.get("loop", false)))
		"speech": _play_on(_speech, stream)
		_: _play_effect(stream)


## Starts a piece of music by its name in sounds.json.
##
## A name with no file behind it leaves whatever is playing alone rather than
## stopping it — call stop_music() for that. Silence and "carry on" are the
## same thing while there are no sound files, and will not be later.
##
## A cosmetic music package (2026-09-28), when equipped, can substitute its
## own sounds.json key for "music_office"/"music_battle" — see
## _cosmetic_music_override(). Every call site (OfficeScreen, BattleScreen,
## ...) still asks for the same plain name it always has; the swap happens
## here, once, so no screen needs to know cosmetics exist.
func play_music(sound_name: String) -> void:
	var override := _cosmetic_music_override(sound_name)
	if has_playlist() and (override.is_empty() or _stream(str(_entry(override).get("file", ""))) == null):
		start_playlist()
		return
	play(override if not override.is_empty() else sound_name)


## The equipped music package's own track for this moment, or "" — "" means
## "play sound_name as asked", which covers no package equipped, a package
## that has no piece for this particular moment (an outfit-only pack, say),
## and any sound_name this system doesn't know how to override.
func _cosmetic_music_override(sound_name: String) -> String:
	var package_id := str(GameState.active_cosmetics.get(CosmeticPieces.MUSIC, ""))
	if package_id.is_empty():
		return ""
	var package := DataDB.get_cosmetic_package(package_id)
	match sound_name:
		"music_office": return CosmeticPieces.field(package, "music_office_sound")
		"music_battle": return CosmeticPieces.field(package, "music_battle_sound")
	return ""


func stop_music() -> void:
	_music_is_playlist = false
	_music_is_song = false
	if _music != null:
		_music.stop()


## Holds the background music where it is (a video with its own sound is playing) and lets it carry on from there.
func pause_music() -> void:
	if _music != null:
		_music.stream_paused = true


func resume_music() -> void:
	if _music != null:
		_music.stream_paused = false


# ---------------------------------------------------------------------------
# The background music playlist
# ---------------------------------------------------------------------------

## True when sounds.json lists at least one track.
func has_playlist() -> bool:
	return not MusicPlaylist.files(DataDB.playlist).is_empty()


## The tracks that take turns now: a visited city's own songs while the player is there (2027-01-01), otherwise the player's music. A city
## whose songs are all switched off leaves the player's own.
func tracks() -> Array[String]:
	var city := MusicPlaylist.files(RunMusic.of_the_city(GameState))
	return city if MusicPlaylist.first_playable(city, 0, _can_play) >= 0 else MusicPlaylist.files(RunMusic.mine(GameState))


## Starts the playlist if it is not already playing. Idempotent, so every screen can ask for music without restarting it. A track that no
## longer belongs (the player has landed in a city, or is home again) gives way.
func start_playlist() -> void:
	var at := tracks().find(_playlist_file)
	if _music_is_playlist and _music != null and _music.playing and at >= 0:
		return
	_play_playlist_from(maxi(at, 0))


## Moves on to the next track (wrapping after the last). The player calls this when a track ends.
func advance_playlist() -> void:
	var names := tracks()
	_play_playlist_from(MusicPlaylist.next_index(names.find(_playlist_file), names.size()))


## The file name now playing from the playlist, or "" when it is not.
func playlist_now_playing() -> String:
	return _playlist_file if _music_is_playlist else ""


## Plays one song by its file name (a performer on the Sapporo Stage), even one the player does not own or has switched off. The playlist
## goes on when it ends, or when the next screen asks for its music.
func play_song(file: String) -> void:
	var stream := _stream(file)
	if stream == null:
		return
	_play_music_stream(stream, false)
	_music_is_song = true   # after _play_music_stream, which clears it
	_song_file = file


## Plays the first track from `start` on whose file exists; a track that is not there is skipped.
func _play_playlist_from(start: int) -> void:
	var names := tracks()
	var at := MusicPlaylist.first_playable(names, start, _can_play)
	if at < 0:
		# Nothing is left to play (every track switched off, or no file there): silence.
		stop_music()
		return
	var stream := _stream(names[at])
	if stream == null:
		return
	_playlist_file = names[at]
	_play_music_stream(stream, false)
	_music_is_playlist = true   # after _play_music_stream, which clears it for any other music


func _on_music_finished() -> void:
	var was_song := _music_is_song
	if _music_is_playlist or was_song:
		advance_playlist()
	if was_song:
		song_finished.emit(_song_file)


## A playlist track plays when its file is there and the player has not switched it off.
func _can_play(file: String) -> bool:
	return _file_exists(file) and Layout.track_is_on(file)


## The player switched tracks on or off: the track playing now moves on if it was switched off; with none playing, the music starts
## again if a track was switched on.
func refresh_playlist() -> void:
	if not has_playlist():
		return
	var playing := playlist_now_playing()
	if _music_is_playlist and not playing.is_empty() and not Layout.track_is_on(playing):
		advance_playlist()
	elif _music == null or not _music.playing:
		start_playlist()


func _file_exists(file: String) -> bool:
	return ResourceLoader.exists(AUDIO_PATH + file)


# ---------------------------------------------------------------------------
# Volume (the five sliders)
# ---------------------------------------------------------------------------

## Sets every bus from the player's slider levels (Layout.volume_level). A slider at 0 mutes its bus.
func apply_volumes() -> void:
	for key: String in VolumeMath.KEYS:
		var bus_index := AudioServer.get_bus_index(str(BUS_FOR_SLIDER[key]))
		if bus_index < 0:
			continue
		var level := Layout.volume_level(key)
		AudioServer.set_bus_volume_db(bus_index, VolumeMath.to_db(level))
		AudioServer.set_bus_mute(bus_index, VolumeMath.is_silent(level))


## Speaks one of a character's lines. Nothing is recorded yet, so this is
## currently always silent — it exists so that the call site can be written
## and reviewed now rather than retrofitted later.
func say(speaker_id: String, line_id: String) -> void:
	# Asked for rather than assumed: a speaker's entry is hand-written, and a
	# malformed one should be silent rather than bring the game down.
	var lines: Variant = DataDB.speech.get(speaker_id)
	if not (lines is Dictionary):
		return
	var stream := _stream(str((lines as Dictionary).get(line_id, "")))
	if stream != null:
		_play_on(_speech, stream)


# ---------------------------------------------------------------------------
# Listening
# ---------------------------------------------------------------------------
# One place where a thing that happened becomes a thing that is heard. Adding
# a sound to a moment means a row in sounds.json; adding a moment means a
# signal here and an emitter beside it.

func _listen() -> void:
	EventBus.card_played.connect(_on_card_played)
	EventBus.turn_started.connect(func(_turn: int) -> void: play("turn_started"))
	EventBus.turn_ended.connect(func(_turn: int) -> void: play("turn_ended"))
	EventBus.intent_revealed.connect(
		func(_intent: Dictionary) -> void: play("intent_revealed"))
	EventBus.gaffe_changed.connect(_on_gaffe_changed)
	EventBus.battle_ended.connect(_on_battle_ended)
	EventBus.meta_changed.connect(_on_meta_changed)
	EventBus.xp_changed.connect(_on_xp_changed)


func _on_card_played(_card_id: String, result: Dictionary) -> void:
	# A card the room ignores should not sound like one that landed. The
	# battle screen puts this flag in, because whether a card is worth
	# anything HERE is a presentation question the engine's play_card()
	# result does not answer.
	play(card_sound_name(result))


## Which sounds.json entry a played card makes (2026-12-09, Cameron). A card the
## room ignores sounds from "card_useless". Any other card is sorted by what it
## actually did in this room (CardSoundTier: support gained plus opposition
## lost) into the stem "card_played_low", "card_played_mid" or "card_played_high".
## Each stem can have numbered variants (card_played_low_1, _2, _3 ...): one is
## picked at random, never the same one twice running when there is a choice. A
## tier with no file at all falls back to the stem "card_played" (and its
## numbered variants), so a game with one card sound recorded plays it for every card.
func card_sound_name(result: Dictionary) -> String:
	var candidates := card_sound_candidates(result)
	if candidates.size() > 1:
		candidates.erase(_last_card_sound)
	_last_card_sound = candidates[randi() % candidates.size()]
	return _last_card_sound


## Every sounds.json entry that could play for this card, in numeric order. Never
## empty: with no file anywhere it holds the plain stem, which plays nothing.
func card_sound_candidates(result: Dictionary) -> Array[String]:
	var found: Array[String] = []
	if bool(result.get("does_nothing", false)):
		found = sound_variants("card_useless")
		if found.is_empty():
			found.append("card_useless")
		return found
	var tier := CardSoundTier.tier(result.get("applied", {}),
		Levers.whole("card_sound_low_max"), Levers.whole("card_sound_mid_max"))
	found = sound_variants("card_played_" + tier)
	if found.is_empty():
		found = sound_variants("card_played")
	if found.is_empty():
		found.append("card_played")
	return found


## The sounds.json entries for one stem that have a file: the bare stem itself,
## then stem_1, stem_2 ... in number order. "card_played" does not pick up
## "card_played_low_1", because "low_1" is not a number.
func sound_variants(stem: String) -> Array[String]:
	var numbered: Dictionary = {}
	var found: Array[String] = []
	if _has_file(stem):
		found.append(stem)
	for key: Variant in DataDB.sounds.keys():
		var sound_name := str(key)
		if not sound_name.begins_with(stem + "_"):
			continue
		var tail := sound_name.substr(stem.length() + 1)
		if tail.is_valid_int() and int(tail) >= 0 and _has_file(sound_name):
			numbered[int(tail)] = sound_name
	var numbers := numbered.keys()
	numbers.sort()
	for number: Variant in numbers:
		found.append(str(numbered[number]))
	return found


func _has_file(sound_name: String) -> bool:
	return not str(_entry(sound_name).get("file", "")).strip_edges().is_empty()


func _on_gaffe_changed(_value: int, delta: int, _limit: int, is_final_warning: bool) -> void:
	# Only when it ROSE. A card that clears a gaffe is good news and should
	# not sound alarmed — this used to test the meter's value instead of its
	# direction, so clearing a gaffe from three to one still set off the
	# alarm, which is the opposite of what the line above it promised.
	if delta <= 0:
		return
	play("gaffe_final" if is_final_warning else "gaffe")


func _on_battle_ended(outcome: String, _reason: String) -> void:
	if not has_playlist():
		stop_music()   # the playlist plays on through a battle's end
	play("battle_won" if outcome == "win" else "battle_lost")


func _on_meta_changed(_name: String, _value: int, delta: int) -> void:
	play("meta_up" if delta > 0 else "meta_down")


func _on_xp_changed(_total: int, delta: int) -> void:
	play("xp_gained" if delta > 0 else "xp_spent")


# ---------------------------------------------------------------------------
# Plumbing
# ---------------------------------------------------------------------------

func _build_players() -> void:
	_music = _make_player(MUSIC)
	_music.finished.connect(_on_music_finished)
	_speech = _make_player(SPEECH)
	for i in EFFECT_VOICES:
		_effect_players.append(_make_player(EFFECTS))


## A player on a named bus, or on Master if the layout has no such bus.
##
## Falling back rather than failing matters: a project opened without the bus
## layout should still be audible, not silently broken.
func _make_player(bus: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus if AudioServer.get_bus_index(bus) >= 0 else "Master"
	add_child(player)
	return player


func _entry(sound_name: String) -> Dictionary:
	var entry: Variant = DataDB.sounds.get(sound_name)
	return entry if entry is Dictionary else {}


## The stream behind a filename, or null for "there isn't one".
func _stream(file: String) -> AudioStream:
	if file.strip_edges().is_empty():
		return null

	var path := AUDIO_PATH + file
	if not ResourceLoader.exists(path):
		if not _already_warned.has(path):
			_already_warned[path] = true
			if OS.is_debug_build():
				print("Audio: no sound file at %s yet — staying quiet." % path)
		return null

	return load(path) as AudioStream


## Round-robin, so overlapping effects do not cut each other off.
func _play_effect(stream: AudioStream) -> void:
	if _effect_players.is_empty():
		return
	var player := _effect_players[_next_effect % _effect_players.size()]
	_next_effect += 1
	_play_on(player, stream)


## Sets the loop flag on a COPY, never on the loaded resource.
##
## load() hands back one shared, cached instance, so setting .loop on it
## would change it for everybody: the same file used once as a looping bed
## and once as a one-shot sting would take whichever setting played last.
func _play_music_stream(stream: AudioStream, should_loop: bool) -> void:
	_music_is_playlist = false
	_music_is_song = false
	var mine := stream.duplicate() as AudioStream
	if mine is AudioStreamOggVorbis:
		(mine as AudioStreamOggVorbis).loop = should_loop
	elif mine is AudioStreamWAV:
		(mine as AudioStreamWAV).loop_mode = (
			AudioStreamWAV.LOOP_FORWARD if should_loop else AudioStreamWAV.LOOP_DISABLED)
	_play_on(_music, mine)


func _play_on(player: AudioStreamPlayer, stream: AudioStream) -> void:
	if player == null:
		return
	player.stream = stream
	player.play()

extends Node
## Entry point for the music track list click test (2026-12-20):
##     xvfb-run .tools/godot --path . tests/interaction/music_tracks_test.tscn

func _ready() -> void:
	var driver := MusicTracksDriver.new()
	driver.name = "MusicTracksDriver"
	get_tree().root.add_child.call_deferred(driver)

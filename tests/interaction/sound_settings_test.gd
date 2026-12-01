extends Node
## Entry point for the Sound card click test (2026-12-01).
##
## Run it with:
##     xvfb-run .tools/godot --path . tests/interaction/sound_settings_test.tscn

func _ready() -> void:
	var driver := SoundSettingsDriver.new()
	driver.name = "SoundSettingsDriver"
	get_tree().root.add_child.call_deferred(driver)

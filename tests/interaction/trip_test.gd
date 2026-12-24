extends Node
## Entry point for the whole-trip click test (2026-12-24):
##     xvfb-run .tools/godot --path . tests/interaction/international_test.tscn

func _ready() -> void:
	var driver := TripDriver.new()
	driver.name = "TripDriver"
	get_tree().root.add_child.call_deferred(driver)

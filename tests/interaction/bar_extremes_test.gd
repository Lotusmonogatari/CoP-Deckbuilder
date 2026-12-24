extends Node
## Entry point for the click test of a bar at its extreme (2026-12-24):
##     xvfb-run .tools/godot --path . tests/interaction/bar_extremes_test.tscn

func _ready() -> void:
	var driver := BarExtremesDriver.new()
	driver.name = "BarExtremesDriver"
	get_tree().root.add_child.call_deferred(driver)

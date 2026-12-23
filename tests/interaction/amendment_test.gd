extends Node
## Entry point for the Amendment Debate interaction test:
##     xvfb-run .tools/godot --path . tests/interaction/amendment_test.tscn
## The driver sits outside the current scene, because the scene changes under it (see loop_driver.gd).

func _ready() -> void:
	var driver := AmendmentDriver.new()
	driver.name = "AmendmentDriver"
	get_tree().root.add_child.call_deferred(driver)

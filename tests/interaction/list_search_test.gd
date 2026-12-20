extends Node
## Entry point for the search box click test (2026-12-20):
##     xvfb-run .tools/godot --path . tests/interaction/list_search_test.tscn

func _ready() -> void:
	var driver := ListSearchDriver.new()
	driver.name = "ListSearchDriver"
	get_tree().root.add_child.call_deferred(driver)

extends Node
## Entry point for the Staff Assignments in-place click test.
##
## Run it with:
##     tools/click_test.sh assign_in_place

func _ready() -> void:
	var driver := AssignInPlaceDriver.new()
	driver.name = "AssignInPlaceDriver"
	get_tree().root.add_child.call_deferred(driver)

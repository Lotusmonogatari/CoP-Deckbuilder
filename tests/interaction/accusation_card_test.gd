extends Node
## Entry point for the Staff Assignments in-place click test.
##
## Run it with:
##     tools/click_test.sh accusation_card

func _ready() -> void:
	var driver := AccusationCardDriver.new()
	driver.name = "AccusationCardDriver"
	get_tree().root.add_child.call_deferred(driver)

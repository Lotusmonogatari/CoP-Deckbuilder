extends Node
## Entry point for the Office Management and Events in-place click test.
##
## Run it with:
##     tools/click_test.sh panels_in_place

func _ready() -> void:
	var driver := PanelsInPlaceDriver.new()
	driver.name = "PanelsInPlaceDriver"
	get_tree().root.add_child.call_deferred(driver)

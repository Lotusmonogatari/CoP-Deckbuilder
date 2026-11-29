extends Node
## Entry point for the hour-counters click test.
##
## Run it with:
##     tools/click_test.sh hours_counters

func _ready() -> void:
	var driver := HoursCountersDriver.new()
	driver.name = "HoursCountersDriver"
	get_tree().root.add_child.call_deferred(driver)

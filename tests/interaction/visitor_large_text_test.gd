extends Node
## Entry point for the Large-text Office Hours click test.
##
## Run it with:
##     tools/click_test.sh visitor_large_text

func _ready() -> void:
	var driver := VisitorLargeTextDriver.new()
	driver.name = "VisitorLargeTextDriver"
	get_tree().root.add_child.call_deferred(driver)

extends Node
## Entry point for the venue gift click test.
##
## Run it with:
##     tools/click_test.sh venue_gift

func _ready() -> void:
	var driver := VenueGiftDriver.new()
	driver.name = "VenueGiftDriver"
	get_tree().root.add_child.call_deferred(driver)

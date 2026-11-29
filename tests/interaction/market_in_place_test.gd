extends Node
## Entry point for the Market in-place click test.
##
## Run it with:
##     tools/click_test.sh market_in_place

func _ready() -> void:
	var driver := MarketInPlaceDriver.new()
	driver.name = "MarketInPlaceDriver"
	get_tree().root.add_child.call_deferred(driver)

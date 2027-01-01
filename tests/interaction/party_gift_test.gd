extends Node
## Entry point for the card a party gives click test.
##
## Run it with:
##     tools/click_test.sh party_gift

func _ready() -> void:
	var driver := PartyGiftDriver.new()
	driver.name = "PartyGiftDriver"
	get_tree().root.add_child.call_deferred(driver)

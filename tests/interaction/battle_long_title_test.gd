extends Node
## Entry point for the long-title battle click test.
##
## Run it with:
##     tools/click_test.sh battle_long_title

func _ready() -> void:
	var driver := BattleLongTitleDriver.new()
	driver.name = "BattleLongTitleDriver"
	get_tree().root.add_child.call_deferred(driver)

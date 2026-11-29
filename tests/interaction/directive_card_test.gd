extends Node
## Entry point for the party whip's Directive click test.
##
## Run it with:
##     tools/click_test.sh directive_card

func _ready() -> void:
	var driver := DirectiveCardDriver.new()
	driver.name = "DirectiveCardDriver"
	get_tree().root.add_child.call_deferred(driver)

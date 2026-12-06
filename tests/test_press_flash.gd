extends GutTest
## PressFlash (scripts/ui/PressFlash.gd, 2026-12-06): every pressed button lights gold and fades away, so a press is
## always seen even on a screen that hardly changes. The length is the Balance row "Press Flash: Seconds".

var _saved: Variant


func before_each() -> void:
	_saved = Levers.balance.get("press_flash_seconds")
	Levers.balance["press_flash_seconds"] = 0.2


func after_each() -> void:
	Levers.balance["press_flash_seconds"] = _saved


func _button() -> Button:
	var button := Button.new()
	button.size = Vector2(300, 100)
	add_child_autofree(button)
	return button


func test_the_layout_hook_gives_every_new_button_the_flash() -> void:
	var button := _button()
	assert_true(button.has_meta("press_flash_attached"), "Layout attaches it as the button enters the tree")


func test_a_press_lays_a_gold_plate_that_fades_and_goes() -> void:
	var button := _button()
	button.pressed.emit()
	var plate := button.get_node_or_null(PressFlash.PLATE_NAME) as Panel
	assert_not_null(plate, "a plate appears at once")
	assert_eq(plate.mouse_filter, Control.MOUSE_FILTER_IGNORE, "and never takes a click")
	assert_almost_eq(plate.modulate.a, 1.0, 0.05)
	await get_tree().create_timer(0.6).timeout
	assert_false(is_instance_valid(plate) and plate.is_inside_tree(), "it is gone once it has faded")


func test_pressing_twice_keeps_one_plate_and_restarts_the_fade() -> void:
	var button := _button()
	button.pressed.emit()
	await get_tree().create_timer(0.1).timeout
	button.pressed.emit()
	var plates := 0
	for child: Node in button.get_children():
		if child.name == PressFlash.PLATE_NAME:
			plates += 1
	assert_eq(plates, 1, "one plate, not two")
	assert_gt((button.get_node(PressFlash.PLATE_NAME) as Panel).modulate.a, 0.9, "back to full gold on the second press")


func test_zero_seconds_turns_it_off() -> void:
	Levers.balance["press_flash_seconds"] = 0.0
	var button := _button()
	button.pressed.emit()
	assert_null(button.get_node_or_null(PressFlash.PLATE_NAME))


func test_a_button_can_opt_out() -> void:
	var button := _button()
	button.set_meta("no_press_flash", true)
	button.pressed.emit()
	assert_null(button.get_node_or_null(PressFlash.PLATE_NAME))


func test_hand_cards_never_flash() -> void:
	var card := CardView.new()
	add_child_autofree(card)
	assert_false(card.has_meta("press_flash_attached"), "a hand card keeps its own raise-and-zoom feedback")

extends GutTest
## A tester's report (2026-11-25): a new run started while the last run stood at the PC01 District office drew that District office
## again, and so did a run as PC02. A new run starts at the Capitol, so the picture behind the Office must be the Capitol's.


func _office() -> Control:
	var office := (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate() as Control
	add_child_autofree(office)
	return office


func test_a_new_run_after_one_at_the_district_office_shows_the_capitol() -> void:
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.DISTRICT
	var office := _office()
	await get_tree().process_frame
	assert_eq(office._background.art_id, "DISTRICT_OFFICE_PC01", "the District office, as the run left it")
	office._on_protagonist_chosen("PC02")
	assert_eq(GameState.office_location, Offices.CAPITOL, "a new run starts at the Capitol")
	assert_eq(office._background.art_id, "OFFICE", "and the picture follows")
	assert_false(office._background.show_label)


## A first launch, New Game and straight to Play as: the page kept a height measured while its boxes were still narrow, and every button
## sat two screens below the picture (2026-12-30).
func test_the_first_office_has_its_buttons_on_the_screen() -> void:
	GameState.awaiting_new_game = true
	var office := _office()
	for i in 3:
		await get_tree().process_frame
	office._on_protagonist_chosen("PC01")
	for i in 10:
		await get_tree().process_frame
	var scroll := office.get_node("Safe/Scroll") as ScrollContainer
	var column := office.get_node("Safe/Scroll/Column") as Control
	assert_lte(column.size.y, maxf(column.get_combined_minimum_size().y, scroll.size.y) + 1.0, "the page is no taller than it needs to be")
	GameState.awaiting_new_game = false


## Whatever left the page too tall, fitting it lays it out again.
func test_a_page_left_too_tall_is_put_right() -> void:
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	var office := _office()
	for i in 3:
		await get_tree().process_frame
	var scroll := office.get_node("Safe/Scroll") as ScrollContainer
	var column := office.get_node("Safe/Scroll/Column") as Control
	column.size.y = 4800.0
	for i in 5:
		await get_tree().process_frame
	assert_lte(column.size.y, maxf(column.get_combined_minimum_size().y, scroll.size.y) + 1.0)

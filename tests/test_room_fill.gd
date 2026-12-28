extends GutTest
## A short page's blank space goes to its marked pictures (2026-12-28, Cameron).


func _page(heights: Array) -> VBoxContainer:
	var page := VBoxContainer.new()
	add_child_autofree(page)
	for height: float in heights:
		var picture := Control.new()
		picture.custom_minimum_size.y = height
		page.add_child(RoomFill.mark(picture))
	return page


func test_the_spare_room_is_shared_and_given_back() -> void:
	var page := _page([200.0, 300.0])
	RoomFill.share(page, 100.0)
	assert_eq((page.get_child(0) as Control).custom_minimum_size.y, 250.0)
	assert_eq((page.get_child(1) as Control).custom_minimum_size.y, 350.0)
	RoomFill.reset(page)
	assert_eq((page.get_child(0) as Control).custom_minimum_size.y, 200.0)


func test_a_picture_stops_at_the_limit_and_a_full_page_never_changes() -> void:
	var page := _page([200.0])
	RoomFill.share(page, 100000.0)
	assert_eq((page.get_child(0) as Control).custom_minimum_size.y, Levers.num("page_picture_tallest"))
	RoomFill.reset(page)
	RoomFill.share(page, -50.0)
	assert_eq((page.get_child(0) as Control).custom_minimum_size.y, 200.0)

extends GutTest
## What lies behind every Overlay (events, information screens, shops). BASE_SCROLLING.png is cream paper drawn before there were looks: it is
## Woodblock's ground (Cameron, 2026-11-13), with a plate behind each line. Yezo Office and Broadcast stand on their own ground colour
## (2027-01-01, Cameron: the old default still showed under the looks). Neither ever swallows a touch.

func after_each() -> void:
	UiStyle.trying = ""
	BaseImage.reset_cache()


func _overlay_in(look: String) -> Overlay:
	UiStyle.trying = look
	BaseImage.reset_cache()
	var overlay := Overlay.new()
	add_child_autofree(overlay)
	return overlay


func test_woodblock_has_the_picture_at_the_back_and_no_tint() -> void:
	var overlay := _overlay_in(UiStyles.WOODBLOCK)
	var picture := overlay.get_node_or_null("BaseImage") as TextureRect
	assert_not_null(picture, "the scrolling picture is installed")
	assert_eq(overlay.get_child(0), picture, "it is the lowest child")
	assert_null(overlay.get_node_or_null("BaseTint"), "the picture is not darkened")
	assert_eq(picture.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(overlay.theme, BaseImage.plate_theme(), "text gets its own plates instead")
	assert_not_null(overlay.get_node_or_null("Margin/Scroll"), "the content still scrolls")


func test_the_other_looks_stand_on_their_own_ground() -> void:
	for look: String in [UiStyles.LIVING_OFFICE, UiStyles.BROADCAST]:
		var overlay := _overlay_in(look)
		assert_null(overlay.get_node_or_null("BaseImage"), look + ": no paper picture")
		assert_eq((overlay.get_theme_stylebox("panel") as StyleBoxFlat).bg_color, UiStyle.colour("brief_ground", Color.MAGENTA),
			look + ": the ground its framed pages have")
		assert_true(overlay.theme.get_stylebox("normal", "Label") is StyleBoxEmpty, look + ": no plate strips behind the words")


func test_a_change_of_look_changes_an_overlay_already_made() -> void:
	var overlay := _overlay_in(UiStyles.WOODBLOCK)
	UiStyle.trying = UiStyles.BROADCAST
	BaseImage.reset_cache()
	overlay.open("A page", [] as Array[Control])
	await get_tree().process_frame
	assert_false((overlay.get_node("BaseImage") as TextureRect).visible, "the paper is put away")
	assert_eq((overlay.get_theme_stylebox("panel") as StyleBoxFlat).bg_color, UiStyle.colour("brief_ground", Color.MAGENTA))


func test_installing_twice_adds_one_picture() -> void:
	UiStyle.trying = UiStyles.WOODBLOCK
	var panel := PanelContainer.new()
	add_child_autofree(panel)
	BaseImage.install_behind_panel(panel)
	assert_null(BaseImage.install_behind_panel(panel))
	assert_eq(panel.get_child_count(), 1)

extends GutTest
## No block behind words in Woodblock (Cameron, 2026-12-28): plain ink on paper, light letters with a dark edge on a picture.


func test_no_label_type_carries_a_block() -> void:
	var theme := UiStyleTheme.build(UiStyles.WOODBLOCK, UiStyle.idx())
	var saved := load("res://theme/cop_theme_woodblock.tres") as Theme
	for type_name: String in UiStyleTheme.PLAIN_TYPES:
		assert_true(theme.get_stylebox("normal", type_name) is StyleBoxEmpty, type_name)
		assert_true(saved.get_stylebox("normal", type_name) is StyleBoxEmpty, "the saved theme too: %s" % type_name)


func _room(behind: Control) -> Label:
	var room := Control.new()
	room.size = Vector2(400, 400)
	add_child_autofree(room)
	behind.size = Vector2(400, 400)
	room.add_child(behind)
	var label := Label.new()
	label.text = "Words"
	label.position = Vector2(100, 100)
	room.add_child(label)
	return label


func test_what_lies_behind_a_label_decides() -> void:
	var picture := TextureRect.new()
	picture.texture = PlaceholderTexture2D.new()
	assert_true(TextHalo.on_picture(_room(picture)), "a room picture")
	var paper := ColorRect.new()
	paper.color = UiStyle.plate_colour().lerp(Color.WHITE, 0.9)
	assert_false(TextHalo.on_picture(_room(paper)), "a light panel")
	var veil := ColorRect.new()
	veil.color = Color(0.05, 0.05, 0.1, 0.8)
	assert_true(TextHalo.on_picture(_room(veil)), "a dark veil")

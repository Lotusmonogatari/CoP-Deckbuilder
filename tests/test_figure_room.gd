extends GutTest
## Cameron, 2027-01-02: the protesters' three names made a plate that covered a sign and a face. The picture now makes room (FigureRoom).

const BOX := Rect2(160.0, 150.0, 760.0, 1230.0)   # the picture's frame in Office Hours, on a 1080 wide screen
const RIGHT := 1072.0
const PLATE := Rect2(40.0, 166.0, 360.0, 420.0)   # a tall plate at the Large text size


func _solid(start: float) -> PackedFloat32Array:
	var outline := PackedFloat32Array()
	outline.resize(10)
	outline.fill(start)
	return outline


func test_a_figure_clear_of_the_plate_stays_where_it_is() -> void:
	assert_eq(FigureRoom.nudge(BOX, PLATE, RIGHT, Vector2(200.0, 1230.0), _solid(0.0)), Vector2.ZERO)


func test_a_figure_under_the_plate_moves_right_at_full_size() -> void:
	var nudge := FigureRoom.nudge(BOX, PLATE, RIGHT, Vector2(500.0, 1230.0), _solid(0.0))
	assert_almost_eq(nudge.x, PLATE.end.x + FigureRoom.GAP - (540.0 - 250.0), 0.5)
	assert_eq(nudge.y, 0.0, "it does not shrink when moving is enough")


func test_a_figure_that_only_passes_below_the_plate_stays() -> void:
	var outline := _solid(0.0)
	for row: int in 5:
		outline[row] = 1.0   # nothing drawn in the top half
	assert_eq(FigureRoom.nudge(BOX, PLATE, RIGHT, Vector2(700.0, 1230.0), outline), Vector2.ZERO)


func test_a_picture_that_cannot_be_read_is_left_alone() -> void:
	assert_eq(FigureRoom.nudge(BOX, PLATE, RIGHT, Vector2(500.0, 1230.0), PackedFloat32Array()), Vector2.ZERO)


func test_every_drawn_visitor_clears_a_tall_plate() -> void:
	var checked := 0
	for visitor: Dictionary in DataDB.visitors:
		var id := str(visitor.get("visitor_id", ""))
		if ArtLoader.character_path(id, ArtLoader.NEUTRAL, "").is_empty():
			continue
		var texture := ArtLoader.character(id)
		var outline := FigureRoom.outline_of(texture)
		assert_eq(outline.size(), FigureRoom.ROWS, id + ": the outline is read")
		var nudge := FigureRoom.nudge(BOX, PLATE, RIGHT, texture.get_size(), outline)
		var frame := Rect2(BOX.position + Vector2(0.0, nudge.y), BOX.size - Vector2(0.0, nudge.y))
		var drawn := texture.get_size() * minf(frame.size.x / texture.get_size().x, frame.size.y / texture.get_size().y)
		var at := frame.position + (frame.size - drawn) / 2.0 + Vector2(nudge.x, 0.0)
		assert_gte(FigureRoom._figure_left(at, drawn, PLATE, outline), PLATE.end.x + FigureRoom.GAP - 1.0, id + " is clear of the plate")
		assert_lte(at.x + drawn.x, RIGHT + 1.0, id + " stays on the screen")
		checked += 1
	assert_gt(checked, 0)


func test_a_groups_names_stand_one_under_the_other() -> void:
	assert_eq(VisitLayout.plate_name("A B, C D, and E F"), "A B,\nC D,\nand E F")
	assert_eq(VisitLayout.plate_name("A B"), "A B")


# --- Close-ups (2027-01-02, Cameron: everybody the same size, crouching or standing) -------------------------------------------------

## A picture 100 wide and 200 tall whose figure starts `empty` of the way down.
func _picture(empty: float) -> Texture2D:
	var image := Image.create(100, 200, false, Image.FORMAT_RGBA8)
	var top := int(200.0 * empty)
	image.fill_rect(Rect2i(0, top, 100, 200 - top), Color.WHITE)
	return ImageTexture.create_from_image(image)


func test_a_close_up_raises_a_crouching_figure_and_nobody_else() -> void:
	var frame := Vector2(500.0, 800.0)
	assert_eq(FigureRoom.rise(frame, _picture(0.0)), 0.0, "someone standing stays")
	assert_almost_eq(FigureRoom.rise(frame, _picture(0.4)), 800.0 * (0.4 - FigureRoom.CLOSE_UP_DROP), 12.0, "the head ends up just under the others'")
	assert_eq(FigureRoom.rise(Vector2.ZERO, _picture(0.4)), 0.0)
	assert_eq(FigureRoom.rise(frame, null), 0.0)


func test_only_a_picture_told_to_keep_its_head_is_raised() -> void:
	var low := ""
	for opponent: Dictionary in DataDB.opponents:
		var id := str(opponent["opp_id"])
		var path := ArtLoader.character_path(id, ArtLoader.DEFEATED, "")
		if path.ends_with("%s_%s.png" % [id, ArtLoader.DEFEATED]) and FigureRoom.rise(Vector2(900.0, 900.0), ArtLoader.character(id, ArtLoader.DEFEATED)) > 100.0:
			low = id
			break
	assert_ne(low, "", "somebody kneels or crouches when argued down")
	var art := PlaceholderArt.new()
	art.kind = PlaceholderArt.Kind.CHARACTER
	art.art_id = low
	art.expression = ArtLoader.DEFEATED
	art.size = Vector2(900.0, 900.0)
	add_child_autofree(art)
	assert_eq(art._texture_rect.offset_bottom, 0.0, "a full figure keeps its feet on the floor")
	art.keep_head = true
	assert_lt(art._texture_rect.offset_bottom, -100.0)
	art.expression = ArtLoader.NEUTRAL
	assert_gt(art._texture_rect.offset_bottom, -60.0, "and comes down again with the next pose")

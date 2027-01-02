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

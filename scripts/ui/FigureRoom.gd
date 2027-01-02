class_name FigureRoom
extends RefCounted
## Keeps a person's picture out from under their name plate (Cameron, 2027-01-02: the protesters' three names covered a face).
## The plate sits over the picture's top left corner. Where the drawn figure would be under it, the picture moves right, only as far
## as it must; a group too wide for that also gets a little smaller, with its feet where they were. A figure already clear of the
## plate is left alone. Used by VisitLayout (Office Hours, the member visit, and the lobbyist trade).

## The space kept between the plate and the figure, and between the figure and the screen's right edge.
const GAP := 16.0
const EDGE := 8.0
## The smallest the picture may get, as a share of its usual height.
const SHRINK_FLOOR := 0.8
const SHRINK_STEP := 0.02
## The figure's outline is read from a small copy of its picture, this many rows high.
const ROWS := 96
const SEEN_ALPHA := 0.1

## Each picture's outline, by its file: for each row, where the figure starts, as a share of the picture's width (1.0 = an empty row).
static var _outlines: Dictionary = {}


## How far right (x) the picture moves and how much height it gives up at the top (y). `box` is the picture's frame, `plate` the name
## plate, `right` the last place the figure may reach, all in the same coordinates; `figure` is the picture's own size.
static func nudge(box: Rect2, plate: Rect2, right: float, figure: Vector2, outline: PackedFloat32Array) -> Vector2:
	if figure.x <= 0.0 or figure.y <= 0.0 or outline.is_empty() or box.size.x <= 0.0 or box.size.y <= 0.0:
		return Vector2.ZERO
	var best := Vector2.ZERO
	var given_up := 0.0
	while given_up <= 1.0 - SHRINK_FLOOR + 0.001:
		var lift := box.size.y * given_up
		var frame := Rect2(box.position + Vector2(0.0, lift), box.size - Vector2(0.0, lift))
		var drawn := figure * minf(frame.size.x / figure.x, frame.size.y / figure.y)
		var at := frame.position + (frame.size - drawn) / 2.0
		var needed := maxf(plate.end.x + GAP - _figure_left(at, drawn, plate, outline), 0.0)
		var allowed := maxf(right - (at.x + drawn.x), 0.0)
		best = Vector2(minf(needed, allowed), lift)
		if needed <= allowed:
			return best
		given_up += SHRINK_STEP
	return best


## The lowest a head may sit in a close-up, as a share of the picture's frame.
const CLOSE_UP_DROP := 0.08


## How far a close-up moves a picture up (2027-01-02, Cameron). Someone who crouches or kneels keeps empty space above them, so they stay
## the size they are when they stand; where the panels cut everybody off at the waist, that would leave only the top of their head.
static func rise(frame: Vector2, texture: Texture2D) -> float:
	if texture == null or frame.x <= 0.0 or frame.y <= 0.0:
		return 0.0
	var outline := outline_of(texture)
	var first := 0
	while first < outline.size() and outline[first] >= 1.0:
		first += 1
	if outline.is_empty() or first >= outline.size():
		return 0.0
	var figure := texture.get_size()
	var tall := figure.y * minf(frame.x / figure.x, frame.y / figure.y)
	return maxf((frame.y - tall) / 2.0 + tall * float(first) / outline.size() - frame.y * CLOSE_UP_DROP, 0.0)


## The leftmost point of the figure in the rows that stand beside the plate (far right when none of it does).
static func _figure_left(at: Vector2, drawn: Vector2, plate: Rect2, outline: PackedFloat32Array) -> float:
	var left := INF
	for row: int in outline.size():
		var top := at.y + drawn.y * float(row) / outline.size()
		var bottom := at.y + drawn.y * float(row + 1) / outline.size()
		if outline[row] < 1.0 and bottom >= plate.position.y and top <= plate.end.y + GAP:
			left = minf(left, at.x + drawn.x * outline[row])
	return left


## Where the figure starts in each row of a picture. Read once for each picture; empty when it cannot be read.
static func outline_of(texture: Texture2D) -> PackedFloat32Array:
	var key := texture.resource_path
	if not key.is_empty() and _outlines.has(key):
		return _outlines[key]
	var outline := PackedFloat32Array()
	var image := texture.get_image()
	if image != null and not image.is_empty() and (not image.is_compressed() or image.decompress() == OK):
		image.resize(maxi(int(float(ROWS) * image.get_width() / image.get_height()), 1), ROWS, Image.INTERPOLATE_BILINEAR)
		for y: int in ROWS:
			var start := 1.0
			for x: int in image.get_width():
				if image.get_pixel(x, y).a > SEEN_ALPHA:
					start = float(x) / image.get_width()
					break
			outline.append(start)
	if not key.is_empty():
		_outlines[key] = outline
	return outline

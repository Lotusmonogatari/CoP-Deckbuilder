class_name AlignmentMeter
extends Control
## An alignment bar drawn (2026-12-24, from Cameron's mock-up): the bands as shaded blocks with the current one in the accent, a mark
## where the bar stands, and under it a line across the range the player's party wants. Draws what it is given; decides nothing.

## { min, max, value, bands: [ { min, max } ], goal: { min, max } or {}, open }
var data: Dictionary = {}
var look: Dictionary = {}


static func make(style: Dictionary, bar: Dictionary) -> AlignmentMeter:
	var meter := AlignmentMeter.new()
	meter.name = "AlignmentMeter"
	meter.look = style
	meter.data = bar
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meter.custom_minimum_size.y = OfficeFrameStyles.len_px(32.0)
	return meter


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	var top := OfficeFrameStyles.len_px(6.0)
	var height := OfficeFrameStyles.len_px(15.0)
	var ink: Color = look["ink"]
	var strong: Color = look["hot"] if look["wood"] else look["accent"]
	var is_open := bool(data["open"])
	for i in (data["bands"] as Array).size():
		var band: Dictionary = data["bands"][i]
		var here := is_open and AlignmentBars.in_range(band, int(data["value"]))
		var block := Rect2(_x(int(band["min"])), top, _x(int(band["max"]) + 1) - _x(int(band["min"])), height)
		draw_rect(block, strong if here else Color(ink, 0.12 if i % 2 == 0 else 0.22))
		draw_rect(block, Color(ink, 0.55), false, 2.0)
	var goal: Dictionary = data["goal"]
	if not goal.is_empty():
		var under := top + height + OfficeFrameStyles.len_px(4.0)
		draw_rect(Rect2(_x(int(goal["min"])), under, _x(int(goal["max"]) + 1) - _x(int(goal["min"])), OfficeFrameStyles.len_px(4.0)), Color(ink, 0.75))
	# The mark stands proud of the bar and has a rim in the card's own colour, so it reads on the accent and on a pale band.
	var width := OfficeFrameStyles.len_px(4.0)
	var centre := (_x(int(data["value"])) + _x(int(data["value"]) + 1)) / 2.0
	var mark := Rect2(clampf(centre - width / 2.0, 0.0, size.x - width), 0.0, width, height + top * 2.0)
	draw_rect(mark.grow(3.0), look["card"])
	draw_rect(mark, ink if is_open else look["muted"])


## Where a value starts along the bar, in pixels.
func _x(value: int) -> float:
	var low := int(data["min"])
	return size.x * float(value - low) / float(int(data["max"]) + 1 - low)

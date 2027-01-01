class_name VoteMeter
extends Control
## The whole house on a Floor Vote result (2026-10-15): Aye, Abstain and Nay
## blocks side by side, sized by seats (Aye green, Abstain white, Nay red --
## always, whatever the outcome), with each block's count printed over its
## own block and a mark where the Aye votes needed end.

const BAR_HEIGHT := 36.0
const BORDER := 3.0   ## the gold edge along the top and bottom
const LABEL_HEIGHT := 150.0
const HEIGHT := LABEL_HEIGHT + BAR_HEIGHT
const PASS_COLOUR := Color(0.25, 0.65, 0.35)
const FAIL_COLOUR := Color(0.78, 0.28, 0.25)
const AYE_COLOUR := Color(0.25, 0.65, 0.35)
const ABSTAIN_COLOUR := Color(1.0, 1.0, 1.0)
const NAY_COLOUR := Color(0.85, 0.25, 0.22)
const NUMBER_SIZE := 72
const CAPTION_SIZE := 28
const LIGHT_PAPER := 0.5   ## above this luminance the card under the words is paper
const MIN_GAP := 150.0   ## keeps neighbouring counts from overlapping

var _aye := 0
var _nay := 0
var _abstain := 0
var _needed := 0


func _ready() -> void:
	custom_minimum_size.y = HEIGHT


func show_totals(aye: int, nay: int, abstain: int, needed: int) -> void:
	_aye = aye
	_nay = nay
	_abstain = abstain
	_needed = needed
	queue_redraw()


## Where each count is centred: over its own block, but MIN_GAP from its neighbours and inside `width`, so the counts of two small blocks at
## the bar's end stand side by side instead of on top of each other (2026-12-24).
static func spread(centres: Array[float], width: float) -> Array[float]:
	var out := centres.duplicate()
	for i in out.size():
		out[i] = maxf(out[i], MIN_GAP / 2.0 if i == 0 else out[i - 1] + MIN_GAP)
	for i in range(out.size() - 1, -1, -1):
		out[i] = minf(out[i], width - MIN_GAP / 2.0 if i == out.size() - 1 else out[i + 1] - MIN_GAP)
	return out


func _draw() -> void:
	var house := _aye + _nay + _abstain
	if house <= 0 or size.x <= 0.0:
		return
	var per_seat := size.x / float(house)
	var bar_top := LABEL_HEIGHT
	var x := 0.0
	var centres: Array[float] = []
	var blocks := [
		[_aye, AYE_COLOUR, Text.say("floor_vote.tile_aye")],
		[_abstain, ABSTAIN_COLOUR, Text.say("floor_vote.tile_abstain")],
		[_nay, NAY_COLOUR, Text.say("floor_vote.tile_nay")],
	]
	var parts: Array = []
	for block: Array in blocks:
		var width: float = float(block[0]) * per_seat
		parts.append([block[0], block[1]])
		centres.append(x + width / 2.0)
		x += width
	# The cue band's slant and thin gold top and bottom (SlantBar, 2026-11-05).
	var bar := Rect2(0, bar_top, size.x, BAR_HEIGHT)
	SlantBar.draw_parts(self, bar, parts, BORDER)
	# Counts sit over their own block, nudged apart only if they would collide.
	centres = spread(centres, size.x)
	var font := get_theme_default_font()
	# The words in the card's own inks; on a paper card the white of Abstain and the two vote colours are darkened until they read.
	var look := OfficeFrameStyles.look()
	var on_paper := (look["card"] as Color).get_luminance() > LIGHT_PAPER
	for i in blocks.size():
		var left: float = clampf(centres[i] - MIN_GAP / 2.0, 0.0, size.x - MIN_GAP)
		var colour: Color = blocks[i][1]
		if on_paper:
			colour = look["ink"] if colour == ABSTAIN_COLOUR else colour.darkened(0.3)
		draw_string(font, Vector2(left, 80.0), str(blocks[i][0]),
			HORIZONTAL_ALIGNMENT_CENTER, MIN_GAP, NUMBER_SIZE, colour)
		draw_string(font, Vector2(left, 125.0), str(blocks[i][2]),
			HORIZONTAL_ALIGNMENT_CENTER, MIN_GAP, CAPTION_SIZE, look["muted"])
	# Where the Aye votes needed end: a dark line with a gold one on it, at the
	# bar's own slant.
	var needed_at := float(_needed) / float(house)
	SlantBar.draw_mark(self, bar, needed_at, Color(0.1, 0.1, 0.12), 8.0, 8.0)
	SlantBar.draw_mark(self, bar, needed_at, Color(1.0, 0.85, 0.2), 4.0, 6.0)

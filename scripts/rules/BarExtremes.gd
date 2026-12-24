class_name BarExtremes
extends RefCounted
## The two ends of an alignment bar (2026-12-24, Cameron): what waits at Friction and at Conformity, one row each in the Bar Extremes tab.
##
## A bar that enters an extreme brings a folder: a topic and a bill. Only the bill changes anything: once it is law the bar no longer drifts
## from week to week, and a donor group pays a player who voted Aye. When the bar comes back to the row's Overturned At, the government
## tables an emergency motion that overturns the law.
##
## Pure and UI-free: rows, bands and the statute book come in as plain data (scripts/run/RunExtremes.gd keeps the run's side).

## The two kinds of scene that wait in line for the player.
const FOLDER := "folder"
const OVERTURN := "overturn"


## "BR01 Friction": what the run calls one row.
static func key_of(row: Dictionary) -> String:
	return "%s %s" % [str(row.get("bar_id", "")), str(row.get("band", ""))]


## The rows in the game. A country whose content is not in yet says No.
static func active(rows: Array) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for row: Dictionary in rows:
		if AlignmentBars.is_active(row):
			found.append(row)
	return found


static func by_key(rows: Array, key: String) -> Dictionary:
	for row: Dictionary in rows:
		if key_of(row) == key:
			return row
	return {}


## The active row whose `column` holds `id` ("bill_id", "overturn_bill_id", "folder_event_id", "overturn_event_id"), or {}.
static func by_cell(rows: Array, column: String, id: String) -> Dictionary:
	if id.is_empty():
		return {}
	for row: Dictionary in active(rows):
		if row.get(column) != null and str(row[column]) == id:
			return row
	return {}


## The Bar Bands row this extreme stands for, or {}.
static func band_of(row: Dictionary, bands: Array, bar: Dictionary) -> Dictionary:
	for band: Dictionary in AlignmentBars.bands_of(bands, bar):
		if str(band.get("band", "")) == str(row.get("band", "")):
			return band
	return {}


## True when a move from `before` to `after` takes the bar into the band.
static func entered(band: Dictionary, before: int, after: int) -> bool:
	return not band.is_empty() and AlignmentBars.in_range(band, after) and not AlignmentBars.in_range(band, before)


## True when a move from `before` to `after` brings the bar back to `at` from the extreme's own side. A bar already past it does not count:
## it has to go below (or above) and return.
static func came_back(band: Dictionary, at: int, before: int, after: int) -> bool:
	if band.is_empty():
		return false
	if SafeNum.to_int(band.get("max")) < at:
		return before < at and after >= at
	return before > at and after <= at


## How many points the bar is from the band (0 inside it).
static func points_away(band: Dictionary, value: int) -> int:
	return maxi(SafeNum.to_int(band.get("min")) - value, 0) + maxi(value - SafeNum.to_int(band.get("max")), 0)


## True while the row's bill is law: it passed, however the player voted, and has not been overturned since.
static func in_force(row: Dictionary, book: Array) -> bool:
	return not _law(row, book).is_empty()


## True while the row's donor group pays: the bill is law and the player voted Aye. A Nay, an abstention or a missed vote earns nothing
## (Cameron, 2026-12-24).
static func donors_pay(row: Dictionary, book: Array) -> bool:
	var law := _law(row, book)
	return str(law.get("player_vote", "")) == "Yes" and not bool(law.get("absent", false))


static func _law(row: Dictionary, book: Array) -> Dictionary:
	for law: Dictionary in StatuteBook.in_force(book):
		if str(law.get("bill_id", "")) == str(row.get("bill_id", "")):
			return law
	return {}


## Which of `queue` ([{ "key", "kind" }], oldest first) opens now: an emergency motion before any folder, and one folder a week
## (`folder_week` is the week the last one was answered). {} when none may.
static func next_in_line(queue: Array, folder_week: int, week: int) -> Dictionary:
	for kind: String in [OVERTURN, FOLDER]:
		if kind == FOLDER and folder_week == week:
			continue
		for entry: Dictionary in queue:
			if str(entry.get("kind", "")) == kind:
				return entry
	return {}

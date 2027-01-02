class_name RunCodex
extends RefCounted
## The Library and room files on the run (Capitol venues, P16): which documents the player holds, reads and gets sent, and the room file for each stage.
## Moved out of GameState.gd on 2026-12-23 (phase 6 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in Codex and RoomFiles (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## A fresh run: the `start` documents and the player's own party's are found; no Room files.
static func _codex_start(gs: Node) -> void:
	gs.codex_found = {}
	gs.room_files = {}
	for doc_id: String in Codex.found_at_start(DataDB.library_documents, RunVenues._player_party_id(gs)):
		gs.codex_found = Codex.with_found(gs.codex_found, doc_id, RunVenues.venue_today(gs))


## Every document there is in this run: the Library Documents tab's, then a page for each decided bill the tab says nothing about (LawRecord).
static func documents(gs: Node) -> Array:
	return Codex.as_voted(DataDB.library_documents, StatuteBook.status_map(gs.statute_book)) + LawRecord.documents(gs.statute_book, DataDB.library_documents, DataDB.floor_votes)


static func _library_document(gs: Node, doc_id: String) -> Dictionary:
	for doc: Dictionary in documents(gs):
		if str(doc.get("doc_id", "")) == doc_id:
			return doc
	return {}


## The documents players can see (no placeholders), in the tab's order.
static func codex_documents(gs: Node) -> Array:
	return Codex.visible(documents(gs))


## Adds a document to the Codex (found today, unread). True only when it was newly found.
static func codex_find(gs: Node, doc_id: String) -> bool:
	if _library_document(gs, doc_id).is_empty() or Codex.is_draft(_library_document(gs, doc_id)) or gs.codex_found.has(doc_id):
		return false
	gs.codex_found = Codex.with_found(gs.codex_found, doc_id, RunVenues.venue_today(gs))
	SaveManager.autosave()
	return true


## Finds the `law` documents whose bill has the result they name (called when a law is recorded and when the Library opens).
static func codex_sync_laws(gs: Node) -> void:
	for doc_id: String in Codex.found_by_laws(documents(gs), StatuteBook.status_map(gs.statute_book)):
		codex_find(gs, doc_id)


## The player has watched `performer` on the Stage today: their page is found, or its next clip is added. Returns what was added, one line for
## each, or "" when nothing was.
static func performance_watched(gs: Node, performer: String) -> String:
	var before: Dictionary = gs.performances_watched
	gs.performances_watched = Codex.with_watched(before, performer, RunVenues.venue_today(gs))
	var added: Array[String] = []
	for doc: Dictionary in documents(gs):
		if str(doc.get("unlock", "")) != Codex.PERFORMANCE or str(doc.get("unlock_value", "")) != performer:
			continue
		var clips := Codex.open_clips(doc, gs.performances_watched)
		if codex_find(gs, str(doc["doc_id"])):
			added.append(str(doc["title"]))
		elif clips.size() > Codex.open_clips(doc, before).size():
			added.append(Text.say("codex.added_dance", {"title": str(doc["title"]), "number": clips.size()}))
	return "\n".join(added)


static func codex_state(gs: Node, doc_id: String) -> String:
	return Codex.state_of(gs.codex_found, doc_id)


## The Room files shown, newest first, and how many of everything is unread (the Codex tab's count).
static func room_file_ids(gs: Node) -> Array[String]:
	return Codex.room_file_ids(gs.room_files, RunVenues.tips_held(gs))


static func codex_unread_count(gs: Node) -> int:
	return Codex.unread_count(documents(gs), gs.codex_found, Codex.room_files_unread(gs.room_files, RunVenues.tips_held(gs)))


## Reads a document: clears NEW and pays Balance-free Rules `codex_first_read_xp` once. Returns the XP paid (0 when it was read before).
static func codex_read(gs: Node, doc_id: String) -> int:
	var result := Codex.with_read(gs.codex_found, doc_id)
	if not bool(result["first"]):
		return 0
	gs.codex_found = result["found"]
	var xp_paid := int(DataDB.get_rule("codex_first_read_xp", 5))
	RunMeta._move_xp(gs, xp_paid)
	SaveManager.autosave()
	return xp_paid


## A Library Documents row by ID, or {}.
static func codex_find_row(gs: Node, doc_id: String) -> Dictionary:
	return _library_document(gs, doc_id)


## A Room file's stored record ({day, level_id, reading, number, total, read}), or {}.
static func room_file(gs: Node, stage_id: String) -> Dictionary:
	return (gs.room_files.get(stage_id, {}) as Dictionary).duplicate(true) if gs.room_files.has(stage_id) else {}


## Days a Room file stays (its tip's days left), 0 when it has none.
static func room_file_days_left(gs: Node, stage_id: String) -> int:
	for tip: Variant in RunVenues.tips_held(gs):
		var held := tip as Dictionary
		if str(held.get("kind", "")) == RhetoricTips.STAGE and str(held.get("target", "")) == stage_id:
			return RunVenues.tip_days_left(gs, held)
	return 0


## A day number as the plain date, "YYYY.MM.DD".
static func day_date_text(_gs: Node, day: int) -> String:
	return WeekCalendar.date_label(day)


## Reading a Room file clears its NEW mark (it never pays XP: it is a receipt for the reference desk's hours).
static func room_file_read(gs: Node, stage_id: String) -> void:
	gs.room_files = Codex.room_file_read(gs.room_files, stage_id)

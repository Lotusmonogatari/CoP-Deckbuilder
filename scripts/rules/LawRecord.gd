class_name LawRecord
extends RefCounted
## The Library's record of every bill the Assembly has decided (2026-12-24, Cameron): what the bill does, the points for and against, how it
## went, the final vote by party, and how both sides took it. A bill whose result has a written article in the Library Documents tab keeps
## that article, with the record under it; any other result gets a page of its own, made here from the bill's own columns.
##
## Pure: the statute book, the documents and the bills come in as plain data. LawRecordView draws it.

const PREFIX := "LAW_"
const CATEGORY_PASSED := "law"
const CATEGORY_FAILED := "failed_bill"
## Made pages come after the written ones in their category.
const ORDER_AFTER := 1000
## How many wordings each reaction has (law_record.passed_for_1 to _3 and so on).
const WORDINGS := 3


## The pages the Library makes itself: one for each decided bill whose result no written document tells. `bills` is DataDB.floor_votes.
static func documents(book: Array, written: Array, bills: Dictionary) -> Array:
	var told := {}
	for doc: Variant in Codex.visible(written):
		if str((doc as Dictionary).get("unlock", "")) == "law":
			told[str((doc as Dictionary).get("unlock_value", "")).strip_edges()] = true
	var out: Array = []
	for law: Dictionary in book:
		var bill_id := str(law.get("bill_id", ""))
		var result := StatuteBook.PASSED if bool(law.get("passed", false)) else StatuteBook.FAILED
		var unlock := "%s %s" % [bill_id, result]
		var bill: Dictionary = bills.get(bill_id, {})
		if bill.is_empty() or told.has(unlock):
			continue
		out.append({"doc_id": PREFIX + bill_id, "category": CATEGORY_PASSED if result == StatuteBook.PASSED else CATEGORY_FAILED,
			"order": ORDER_AFTER + out.size(), "title": str(bill.get("bill_name", bill_id)), "title_jp": null, "kicker": "",
			"body": str(bill.get("bill_description", "")), "party": null, "unlock": "law", "unlock_value": unlock, "hint": null,
			"note": null, "video": null, "made": true})
	return out


## The statute book's entry a `law` document tells of, or {} when the bill has no such result (it may have been voted on again since).
static func entry_for(doc: Dictionary, book: Array) -> Dictionary:
	if str(doc.get("unlock", "")) != "law":
		return {}
	for law: Dictionary in book:
		if LawGate.met(doc.get("unlock_value"), StatuteBook.law_facts([law])) and not LawGate.parse(doc.get("unlock_value")).is_empty():
			return law
	return {}


## The entry whose record a page shows. A result can have a law page and a history page (the CPTPP motion, 2026-12-25): the record then goes
## under the law page only, so the same vote is not told twice. `docs` is the whole Library.
static func record_for(doc: Dictionary, docs: Array, book: Array) -> Dictionary:
	if str(doc.get("category", "")) != CATEGORY_PASSED:
		for other: Variant in Codex.visible(docs):
			var page := other as Dictionary
			if str(page.get("category", "")) == CATEGORY_PASSED and str(page.get("unlock", "")) == "law" \
					and str(page.get("unlock_value", "")).strip_edges() == str(doc.get("unlock_value", "")).strip_edges():
				return {}
	return entry_for(doc, book)


## The vote by party as it stood, small enough to save: { party_id: [Aye, Nay, Abstain] }.
static func party_votes(positions: Array) -> Dictionary:
	var out := {}
	for position: Dictionary in positions:
		out[str(position.get("party_id", ""))] = [int(position.get("votes_yes", 0)), int(position.get("votes_no", 0)),
			int(position.get("votes_abstain", 0))]
	return out


## Who speaks for each side of the bill: { "for": {"party", "organization"}, "against": {...} }, each an ID or "". The party is the sponsor on
## the one side and the largest party opposed on the other; the organization is the first the bill names. `sides` is BillStance.sides().
static func voices(bill: Dictionary, sides: Dictionary) -> Dictionary:
	var against := ""
	var most := -1
	for position: Dictionary in bill.get("positions", []):
		var seats := int(position.get("votes_yes", 0)) + int(position.get("votes_no", 0)) + int(position.get("votes_abstain", 0))
		if str(position.get("disposition", "")) == "Opposed" and seats > most:
			against = str(position.get("party_id", ""))
			most = seats
	var sponsor: Variant = bill.get("proponent_party")
	return {"for": {"party": str(sponsor) if sponsor != null else "", "organization": _first(sides.get("supporters", []))},
		"against": {"party": against, "organization": _first(sides.get("opponents", []))}}


static func _first(ids: Array) -> String:
	return str(ids[0]) if not ids.is_empty() else ""


## Which of a reaction's wordings a bill gets: always the same one for the same bill.
static func wording(bill_id: String) -> int:
	return absi(bill_id.hash()) % WORDINGS + 1

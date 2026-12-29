class_name LocalGroups
extends RefCounted
## Local groups in text (2026-12-29, Cameron). "{group:BO06}" in an event asks for a group that speaks for the Neighborhood Associations,
## and the Local Groups tab gives one from the protagonist's own district, or one that may appear anywhere.
##
## An event and its follow-ups always name the same group: the choice among several is made from the FIRST event of the chain. Where an
## organization has no group for this protagonist, its national name stands in. Pure: callers pass the rows in.

const PATTERN := "\\{group:([A-Z]+[0-9]+)\\}"
const OPENS := "{group:"


## The names that may speak for `org_id` where `protagonist_id` sits: the district's own, and the ones with no Protagonist.
static func names_for(rows: Array, org_id: String, protagonist_id: String) -> Array[String]:
	var found: Array[String] = []
	for row: Dictionary in rows:
		var home: Variant = row.get("protagonist")
		if str(row.get("organization", "")) == org_id and (home == null or str(home).is_empty() or str(home) == protagonist_id):
			found.append(str(row.get("name", "")))
	return found


## The one group a line names: always the same for the same `pick_key`; "" when the organization has none here.
static func pick(rows: Array, org_id: String, protagonist_id: String, pick_key: String) -> String:
	var names := names_for(rows, org_id, protagonist_id)
	return "" if names.is_empty() else names[absi(hash("%s|%s" % [pick_key, org_id])) % names.size()]


## The text with its group chips filled. `org_names` is {organization id: national name}, for an organization with no group here.
static func fill(text: String, rows: Array, org_names: Dictionary, protagonist_id: String, pick_key: String) -> String:
	if not text.contains(OPENS):
		return text
	var result := text
	for found: RegExMatch in RegEx.create_from_string(PATTERN).search_all(text):
		var org_id := found.get_string(1)
		var name := pick(rows, org_id, protagonist_id, pick_key)
		result = result.replace(found.get_string(0), name if not name.is_empty() else str(org_names.get(org_id, org_id)))
	return result


## {event id: the first event of its chain}, for every event that another one leads to.
static func chain_starts(choices: Array) -> Dictionary:
	var parents := {}
	for choice: Dictionary in choices:
		for owed: Variant in (choice.get("commitment") if choice.get("commitment") is Array else []):
			if str((owed as Dictionary).get("kind", "")) == "followup" and not parents.has(str(owed.get("event_id", ""))):
				parents[str(owed["event_id"])] = str(choice.get("event_id", ""))
	var starts := {}
	for event_id: String in parents:
		var first := event_id
		var seen := {}
		while parents.has(first) and not seen.has(first):
			seen[first] = true
			first = str(parents[first])
		starts[event_id] = first
	return starts

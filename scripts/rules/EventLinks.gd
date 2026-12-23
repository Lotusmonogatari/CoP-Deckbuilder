class_name EventLinks
extends RefCounted
## The links an Event Choices row can have to other mechanics (2026-12-17, Cameron): a hand-made Rumor! or Scandal! and a change to
## every hired person's Loyalty (the price of asking staff to work extra: the wording is flavor, the Loyalty is the cost). Pure rules: nothing here touches a file, an autoload or the UI.
## GameState applies what these functions read from the row.

## The hand-made claim (a Claims row such as H09) the choice lodges, or "".
static func accusation_of(choice: Dictionary) -> String:
	var raw: Variant = choice.get("accusation")
	return "" if raw == null else str(raw).strip_edges()


## The change to every hired person's Loyalty (a cost is negative); 0 when the cell is blank.
static func staff_loyalty_of(choice: Dictionary) -> int:
	var raw: Variant = choice.get("staff_loyalty")
	return 0 if raw == null else int(raw)


## True when a choice carries either link.
static func has_links(choice: Dictionary) -> bool:
	return not accusation_of(choice).is_empty() or staff_loyalty_of(choice) != 0


## The word for "the person this choice sent" in a Staff Loyalty Who cell.
const DELEGATE := "delegate"


## Who a Staff Loyalty change is for: blank (every hired person), a staff ID (SF03), a role name (everyone hired in that role) or
## `delegate` (the person the choice sent; Event Choices only). 2026-12-17.
static func staff_loyalty_who_of(row: Dictionary) -> String:
	var raw: Variant = row.get("staff_loyalty_who")
	return "" if raw == null else str(raw).strip_edges()


## The hired people a Staff Loyalty change reaches. `members` is RunStaffPay.staff_members() ({staff_id, role, ...}); `delegate_id` is the
## person the choice sent ("" when nobody was sent). A person who is not hired is not reached.
static func loyalty_targets(who: String, members: Array, delegate_id: String = "") -> Array[String]:
	var out: Array[String] = []
	for member: Variant in members:
		var id := str((member as Dictionary).get("staff_id", ""))
		var role := str((member as Dictionary).get("role", ""))
		if who.is_empty() or who == id or who == role or (who.to_lower() == DELEGATE and not delegate_id.is_empty() and id == delegate_id):
			out.append(id)
	return out

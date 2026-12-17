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


class_name EventLinks
extends RefCounted
## The links an Event Choices row can have to other mechanics (2026-12-17, Cameron): a hand-made Rumor! or Scandal!, a change to
## every hired person's Loyalty, and a hold on the staff's wages. Pure rules: nothing here touches a file, an autoload or the UI.
## GameState applies what these functions read from the row.

## The hand-made claim (a Claims row such as H09) the choice lodges, or "".
static func accusation_of(choice: Dictionary) -> String:
	var raw: Variant = choice.get("accusation")
	return "" if raw == null else str(raw).strip_edges()


## The change to every hired person's Loyalty (a cost is negative); 0 when the cell is blank.
static func staff_loyalty_of(choice: Dictionary) -> int:
	var raw: Variant = choice.get("staff_loyalty")
	return 0 if raw == null else int(raw)


## How many week-ends the staff's wages are held (nobody is paid); 0 when the cell is blank.
static func wage_hold_weeks_of(choice: Dictionary) -> int:
	var raw: Variant = choice.get("wage_hold_weeks")
	return 0 if raw == null else maxi(0, int(raw))


## True when a choice carries any of the three links.
static func has_links(choice: Dictionary) -> bool:
	return not accusation_of(choice).is_empty() or staff_loyalty_of(choice) != 0 or wage_hold_weeks_of(choice) > 0


## The week's wages when a hold is on: nobody is paid and every person counts as unpaid (the same result as Funds that fall short),
## in the shape StaffLoyalty.settle_wages returns.
static func held_settlement(members: Array) -> Dictionary:
	var missed: Array[String] = []
	for member: Variant in members:
		missed.append(str((member as Dictionary).get("staff_id", "")))
	var paid: Array[String] = []
	return {"paid": paid, "missed": missed, "spent": 0}

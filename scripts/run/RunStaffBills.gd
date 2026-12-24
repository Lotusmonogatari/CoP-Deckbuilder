class_name RunStaffBills
extends RefCounted
## Bills move the staff (2026-12-24, Cameron). Each hired person is close to the organizations on their profile (the ones the ranks they hold
## reward). Taking a side on a bill moves their Loyalty twice: when the player picks a lean, and when the player casts the final vote.
## Every organization of theirs on the player's side adds the person's Bill Loyalty number for the rank they hold (Staff tab, one column a
## rank); every one on the other side takes it away. An abstention takes no side, so it moves nobody.
## What happened waits in `gs.staff_week_bills` for the week's end report.

const LEAN := "lean"
const VOTE := "vote"
const LAW := "law"


## The organizations this person is close to at the rank they hold (a candidate: at the rank they start at).
static func organizations_of(gs: Node, staff_id: String) -> Array[String]:
	var candidate := DataDB.get_staff(staff_id)
	var held: Dictionary = RunStaffHire.hired_member(gs, staff_id)
	var tier := int((held if not held.is_empty() else {"tier": candidate.get("starting_tier", 0)}).get("tier", 0))
	var out: Array[String] = []
	for id: String in StaffLoyalty.allies(candidate, tier).keys():
		out.append(id)
	return out


## What siding with `lean` would do to every hired person: { staff_id: change }, the ones it leaves alone not listed.
static func shifts(gs: Node, sides: Dictionary, lean: String) -> Dictionary:
	var out := {}
	for member: Dictionary in RunStaffPay.staff_members(gs):
		var id := str(member["staff_id"])
		var size: Variant = DataDB.get_staff(id).get("bill_loyalty_tier_%d" % int(member["tier"]))
		var change := StaffLoyalty.bill_shift(organizations_of(gs, id), BillStance.my_side(sides, lean), BillStance.other_side(sides, lean),
			int(size) if size != null else 0)
		if change != 0:
			out[id] = change
	return out


## The lean was picked. Opening the same level again and picking again replaces the first answer; it never adds to it.
static func on_lean(gs: Node, bill_id: String, lean: String) -> void:
	if not DataDB.floor_votes.has(bill_id):
		return   # a topic level has no bill
	var now := shifts(gs, RunStance.stance_sides(gs), lean)
	var before: Dictionary = gs.staff_bill_leans.get(bill_id, {})
	gs.staff_bill_leans[bill_id] = now
	var change := now.duplicate()
	for id: String in before.keys():
		change[id] = int(change.get(id, 0)) - int(before[id])
	_move(gs, change, LEAN, bill_id)


## The final vote was cast, whatever the lean had been.
static func on_vote(gs: Node, bill_id: String, choice: String) -> void:
	gs.staff_bill_leans.erase(bill_id)   # a bill that comes back later starts fresh
	var side := BillStance.side_of_vote(choice)
	if not side.is_empty():
		_move(gs, shifts(gs, RunStance.stance_sides(gs), side), VOTE, bill_id)


## A Law Effects row's own Staff Loyalty cell, told at the week's end like the rest.
static func on_law(gs: Node, bill_id: String, who: String, change: int) -> void:
	var reached := {}
	for id: String in EventLinks.loyalty_targets(who, RunStaffPay.staff_members(gs), ""):
		reached[id] = change
	_move(gs, reached, LAW, bill_id)


## Moves each person and notes what really moved (Loyalty stops at 0 and 100).
static func _move(gs: Node, changes: Dictionary, kind: String, bill_id: String) -> void:
	for id: String in changes.keys():
		var before := RunStaffPay.staff_loyalty_of(gs, id)
		RunStaffPay.staff_loyalty_add(gs, id, int(changes[id]))
		var moved := RunStaffPay.staff_loyalty_of(gs, id) - before
		if moved != 0:
			gs.staff_week_bills.append({"staff_id": id, "amount": moved, "kind": kind, "bill_id": bill_id})


## The week's notes, once.
static func take_week(gs: Node) -> Array:
	var notes: Array = gs.staff_week_bills
	gs.staff_week_bills = []
	return notes

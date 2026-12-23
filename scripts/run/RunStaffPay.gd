class_name RunStaffPay
extends RefCounted
## Staff wages and Loyalty on the run (Cameron, 2026-11-16): who is hired, what they are paid, raises, thanks, and what happens when one leaves or loses rank.
## Moved out of GameState.gd on 2026-12-23 (phase 5 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in StaffLoyalty (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## A person's Loyalty (the starting value for someone with no record yet).
static func staff_loyalty_of(gs: Node, staff_id: String) -> int:
	return int(gs.staff_loyalty.get(staff_id, Levers.whole("staff_loyalty_start")))


## Everything paid for a person so far: what the run recorded, or (an older
## save) the hire and the upgrades up to the rank they hold.
static func staff_invested_in(gs: Node, staff_id: String) -> int:
	if gs.staff_invested.has(staff_id):
		return int(gs.staff_invested[staff_id])
	var found: Dictionary = RunStaffHire.hired_member(gs, staff_id)
	return StaffLoyalty.invested_for(DataDB.get_staff(staff_id), int(found.get("tier", 0)))


## This week's wage for a person (more when their pay was raised).
static func staff_wage_of(gs: Node, staff_id: String) -> int:
	return StaffLoyalty.wage(staff_invested_in(gs, staff_id), bool(gs.staff_raise_pay.get(staff_id, false)))


## Everyone hired, each { staff_id, role, primary, tier }, role by role.
static func staff_members(gs: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for role: String in Ledger.staff_roles(DataDB.staff):
		var members: Array[Dictionary] = RunStaffHire.staff_in_role(gs, role)
		for i in members.size():
			out.append({"staff_id": str(members[i].get("staff_id", "")), "role": role,
				"primary": i == 0, "tier": int(members[i].get("tier", 0))})
	return out


## What all staff cost this week, and whether Funds after the party dues would
## cover it (the warning before the week ends).
static func staff_wage_preview(gs: Node) -> Dictionary:
	var total := 0
	for member: Dictionary in staff_members(gs):
		total += staff_wage_of(gs, str(member["staff_id"]))
	var after_dues := int(gs.meta.get("Funds", 0)) - int(RunWeekEnd.dues_preview(gs)["total"])
	return {"total": total, "funds_after_dues": after_dues, "short": total > maxi(0, after_dues)}


static func staff_loyalty_add(gs: Node, staff_id: String, amount: int) -> void:
	if not gs.staff_loyalty.has(staff_id) and RunStaffHire.hired_member(gs, staff_id).is_empty():
		return
	gs.staff_loyalty[staff_id] = clampi(staff_loyalty_of(gs, staff_id) + amount, 0, 100)


## Why this person cannot have their pay raised this week, or "".
static func raise_pay_refusal(gs: Node, staff_id: String) -> String:
	if RunStaffHire.hired_member(gs, staff_id).is_empty():
		return Text.say("staff.nobody_hired")
	if bool(gs.staff_raise_pay.get(staff_id, false)):
		return Text.say("staff.raise_pay_done")
	return ""


## Pays one person half as much again this week for a one-time Loyalty gain.
static func raise_pay(gs: Node, staff_id: String) -> String:
	var refusal := raise_pay_refusal(gs, staff_id)
	if not refusal.is_empty():
		return refusal
	gs.staff_raise_pay[staff_id] = true
	staff_loyalty_add(gs, staff_id, Levers.whole("staff_raise_pay_loyalty"))
	return ""


## Why the public thank-you is not open now, or "".
static func thank_refusal(gs: Node, staff_id: String) -> String:
	if RunStaffHire.hired_member(gs, staff_id).is_empty():
		return Text.say("staff.nobody_hired")
	if bool(gs.staff_thanked.get(staff_id, false)):
		return Text.say("staff.thank_done")
	var need := Levers.whole("staff_thank_in_public_minimum_reputation")
	if int(gs.meta.get("Reputation", 0)) < need:
		return Text.say("staff.thank_reputation", {"count": need})
	var hours := Levers.whole("staff_thank_in_public_hours")
	if hours > WeekCalendar.hours_left(gs.calendar, RunCalendar.calendar_config(gs)) or RunLevel.is_in_level(gs):
		return Text.say("staff.thank_hours", {"count": hours})
	return ""


## Thanks a person in public: takes a few hours, once a week each, for a
## one-time Loyalty gain.
static func thank_in_public(gs: Node, staff_id: String) -> String:
	var refusal := thank_refusal(gs, staff_id)
	if not refusal.is_empty():
		return refusal
	gs.spend_hours(Levers.whole("staff_thank_in_public_hours"))
	gs.staff_thanked[staff_id] = true
	staff_loyalty_add(gs, staff_id, Levers.whole("staff_thank_in_public_loyalty"))
	return ""


## Quit or fire penalty: standing with every ally (times its weight), and for a
## resignation Reputation. Returns StaffLoyalty.leaving_penalty()'s result.
static func _apply_leaving_penalty(gs: Node, candidate: Dictionary, tier: int, quit: bool) -> Dictionary:
	var penalty := StaffLoyalty.leaving_penalty(StaffLoyalty.allies(candidate, tier), quit)
	var standing: Dictionary = penalty["standing"]
	RunMeta._under_cause(gs, Text.say("record.cause_staff"), func() -> void:
		for organization: String in standing.keys():
			RunMeta._apply_booster_delta(gs, organization, int(standing[organization])))
	if int(penalty["reputation"]) != 0:
		RunMeta._under_cause(gs, Text.say("record.cause_staff"),
			func() -> void: RunMeta._move_meta(gs, "Reputation", int(penalty["reputation"])))
	return penalty


## The person resigns for good: off the list, never hireable again, with the
## penalty. Returns what the report shows { name, reputation, allies }.
static func _staff_leave(gs: Node, staff_id: String) -> Dictionary:
	var found: Dictionary = RunStaffHire.hired_member(gs, staff_id)
	var candidate := DataDB.get_staff(staff_id)
	if found.is_empty() or candidate.is_empty():
		return {}
	var penalty := _apply_leaving_penalty(gs, candidate, int(found.get("tier", 0)), true)
	var names: Array[String] = []
	for organization: String in (penalty["standing"] as Dictionary).keys():
		names.append(str(DataDB.get_booster(organization).get("name_en", organization)))
	RunStaffHire._remove_staff_record(gs, found)
	gs.staff_quit[staff_id] = true
	return {"name": str(candidate.get("name", staff_id)), "reputation": int(penalty["reputation"]), "allies": names}


## One rank lost: the rank's rewards are taken back (the standing they gave),
## and it can be bought again at the normal price.
static func _staff_lose_rank(gs: Node, staff_id: String) -> void:
	var found: Dictionary = RunStaffHire.hired_member(gs, staff_id)
	var candidate := DataDB.get_staff(staff_id)
	if found.is_empty() or candidate.is_empty():
		return
	var tier := int(found.get("tier", 0))
	RunStaffDay._apply_staff_reward(gs, candidate, tier, -1)
	RunStaffHire._set_member_tier(gs, str(found["role"]), staff_id, tier - 1)

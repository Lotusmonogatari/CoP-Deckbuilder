class_name RunStaffHire
extends RefCounted
## Hiring, upgrading, mentoring and letting go of staff on the run.
## Moved out of GameState.gd on 2026-12-23 (core step of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Every function takes `gs`, the GameState autoload, which still owns the run's fields and the saved-field list.


## Everyone hired in a role, the primary first, then the extras.
static func staff_in_role(gs: Node, role: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var primary: Dictionary = gs.staff_hired.get(role, {})
	if not primary.is_empty():
		out.append(primary)
	for entry: Variant in (gs.staff_extra.get(role, []) as Array):
		out.append(entry as Dictionary)
	return out


## How many people each role holds now: one, plus a place per slot item bought.
static func staff_slots(gs: Node) -> int:
	return 1 + gs.staff_slot_buys


## The ids of every hired person, primaries and extras (who may speak in a
## stage transition).
static func all_hired_staff_ids(gs: Node) -> Array[String]:
	var ids: Array[String] = []
	for role: String in gs.staff_hired.keys():
		for member: Dictionary in staff_in_role(gs, role):
			ids.append(str(member.get("staff_id", "")))
	for role: String in gs.staff_extra.keys():
		if not gs.staff_hired.has(role):
			for member: Dictionary in staff_in_role(gs, role):
				ids.append(str(member.get("staff_id", "")))
	return ids


## The hired record for this person (primary or extra), {} when not hired, with
## "role" and "primary" added for the caller.
static func hired_member(gs: Node, staff_id: String) -> Dictionary:
	for role: String in DataDB.staff.map(func(row: Dictionary) -> String: return str(row.get("role", ""))):
		var members := staff_in_role(gs, role)
		for i in members.size():
			if str(members[i].get("staff_id", "")) == staff_id:
				var found := (members[i] as Dictionary).duplicate()
				found["role"] = role
				found["primary"] = i == 0
				return found
	return {}


## Hires a candidate into their role, spending Funds, if the role has a free
## place and the price is affordable. The first hire in a role is its primary;
## later ones (once the slot item is bought) are extras. Immediately applies
## whichever tier_N_reward matches the tier they START at (candidates do not
## all start at tier 0, SF05 and SF07 start at tier 1).
static func hire_staff(gs: Node, staff_id: String) -> String:
	var candidate := DataDB.get_staff(staff_id)
	if candidate.is_empty():
		return Text.say("staff.unknown_candidate")

	var role := str(candidate.get("role", ""))
	if not hired_member(gs, staff_id).is_empty():
		return Text.say("shop.already_yours")
	if bool(gs.staff_quit.get(staff_id, false)):
		return Text.say("staff.quit_never_returns")
	var members := staff_in_role(gs, role)
	if members.size() >= staff_slots(gs):
		return Text.say("office.staff_slots_full") if staff_slots(gs) > 1 else Text.say("shop.already_yours")
	var funds := int(gs.meta.get("Funds", 0))
	# The role has a free place, so the Ledger sees it as vacant.
	var refusal := Ledger.staff_hire_refusal(candidate, {},
		bool(gs.staff_fired.get(staff_id, false)), funds, gs.staff_recruitment_tier, Text.phrase())
	if not refusal.is_empty():
		return refusal

	RunMeta._move_meta(gs, "Funds", -int(candidate.get("hiring_cost_yen", 0)))
	var starting_tier := int(candidate.get("starting_tier", 0))
	var record := {"staff_id": staff_id, "tier": starting_tier}
	if members.is_empty():
		gs.staff_hired[role] = record
	else:
		if not gs.staff_extra.has(role):
			gs.staff_extra[role] = []
		(gs.staff_extra[role] as Array).append(record)
	gs.staff_loyalty[staff_id] = Levers.whole("staff_loyalty_start")
	gs.staff_invested[staff_id] = int(candidate.get("hiring_cost_yen", 0))
	gs.staff_weeks[staff_id] = 0
	RunStaffDay._apply_staff_reward(gs, candidate, starting_tier)
	return ""


## Upgrades a role's primary to the next tier (see upgrade_staff_member()).
static func upgrade_staff(gs: Node, role: String) -> String:
	var hired: Dictionary = gs.staff_hired.get(role, {})
	if hired.is_empty():
		return Text.say("staff.nobody_hired")
	return upgrade_staff_member(gs, str(hired.get("staff_id", "")))


## Upgrades a hired person (primary or extra) to the next tier, spending Funds,
## if that step exists for them and is affordable. Applies the new tier's
## reward on top of whatever hiring (and any earlier upgrade) already gave:
## these are one-time bonuses per tier reached, not a repeating income, the
## same way a modifier's RESOURCE_BONUS_ON_WIN tier is a flat payment rather
## than a rate (see ModifierEffects.gd).
static func upgrade_staff_member(gs: Node, staff_id: String) -> String:
	var found := hired_member(gs, staff_id)
	if found.is_empty():
		return Text.say("staff.nobody_hired")
	var candidate := DataDB.get_staff(staff_id)
	if candidate.is_empty():
		return Text.say("staff.unknown_candidate")

	var tier := int(found.get("tier", 0))
	var funds := int(gs.meta.get("Funds", 0))
	var refusal := Ledger.staff_upgrade_refusal(candidate, tier, funds, Text.phrase())
	if not refusal.is_empty():
		return refusal
	if StaffLoyalty.band(RunStaffPay.staff_loyalty_of(gs, staff_id)) != StaffLoyalty.BAND_NORMAL:
		return Text.say("staff.upgrade_refused_restless", {"name": str(candidate.get("name", staff_id))})

	var cost := int(Ledger.staff_upgrade_cost(candidate, tier))
	RunMeta._move_meta(gs, "Funds", -cost)
	gs.staff_invested[staff_id] = RunStaffPay.staff_invested_in(gs, staff_id) + cost

	var new_tier := tier + 1
	_set_member_tier(gs, str(found["role"]), staff_id, new_tier)
	RunStaffDay._apply_staff_reward(gs, candidate, new_tier)
	return ""


static func _set_member_tier(gs: Node, role: String, staff_id: String, tier: int) -> void:
	var primary: Dictionary = gs.staff_hired.get(role, {})
	if str(primary.get("staff_id", "")) == staff_id:
		primary["tier"] = tier
		gs.staff_hired[role] = primary
		return
	for entry: Variant in (gs.staff_extra.get(role, []) as Array):
		if str((entry as Dictionary).get("staff_id", "")) == staff_id:
			(entry as Dictionary)["tier"] = tier


## Fires a role's primary (see fire_staff_member()).
static func fire_staff(gs: Node, role: String) -> String:
	var hired: Dictionary = gs.staff_hired.get(role, {})
	if hired.is_empty():
		return Text.say("staff.nobody_hired")
	return fire_staff_member(gs, str(hired.get("staff_id", "")))


## Fires a hired person, spending a severance (Ledger.staff_firing_cost())
## from Funds. Their place goes vacant and can be filled with a different
## candidate right away, but not with this one: whatever the hire and every
## upgrade already paid out (Funds spent, standing and favourability gained)
## stands; nothing is refunded or clawed back, and the fired candidate is
## marked in staff_fired so they never appear hireable again this run.
## Cameron's decision, 2026-09-25 (design/proposals/staff_firing.md). When the
## primary is fired and extras remain, the first extra becomes the primary.
static func fire_staff_member(gs: Node, staff_id: String) -> String:
	var found := hired_member(gs, staff_id)
	if found.is_empty():
		return Text.say("staff.nobody_hired")
	var candidate := DataDB.get_staff(staff_id)
	if candidate.is_empty():
		return Text.say("staff.unknown_candidate")

	var funds := int(gs.meta.get("Funds", 0))
	var refusal := Ledger.staff_fire_refusal(candidate, funds, Text.phrase())
	if not refusal.is_empty():
		return refusal

	RunMeta._move_meta(gs, "Funds", -Ledger.staff_firing_cost(candidate))
	# Firing costs standing with the people's allies, but no Reputation
	# (Cameron, 2026-11-16); quitting costs more (_staff_leave).
	RunStaffPay._apply_leaving_penalty(gs, candidate, int(found.get("tier", 0)), false)
	_remove_staff_record(gs, found)
	gs.staff_fired[staff_id] = true
	return ""


## Takes a person off the staff list (promoting the first extra when they were
## the primary) and forgets their wage and Loyalty. Used by firing and quitting.
static func _remove_staff_record(gs: Node, found: Dictionary) -> void:
	var staff_id := str(found.get("staff_id", ""))
	var role := str(found["role"])
	if bool(found.get("primary", false)):
		gs.staff_hired.erase(role)
		var extras: Array = gs.staff_extra.get(role, [])
		if not extras.is_empty():
			gs.staff_hired[role] = extras.pop_front()
	else:
		var extras: Array = gs.staff_extra.get(role, [])
		for i in extras.size():
			if str((extras[i] as Dictionary).get("staff_id", "")) == staff_id:
				extras.remove_at(i)
				break
	for table: Dictionary in [gs.staff_loyalty, gs.staff_invested, gs.staff_weeks, gs.staff_raise_pay, gs.staff_thanked, gs.staff_week_tasks, gs.staff_last_week]:
		table.erase(staff_id)


static func mentoring_price(gs: Node) -> int:
	return RunCapital.pc_price(gs, Levers.whole("mentoring_xp") * int(pow(maxf(1.0, Levers.num("mentoring_cost_multiplier")), gs.mentoring_uses)))


static func pep_talk_price(gs: Node) -> int:
	return RunCapital.pc_price(gs, Levers.whole("pep_talk_xp") * int(pow(maxf(1.0, Levers.num("pep_talk_cost_multiplier")), gs.pep_talk_uses)))


static func mentoring_refusal(gs: Node, staff_id: String) -> String:
	if hired_member(gs, staff_id).is_empty():
		return Text.say("staff.nobody_hired")
	if bool(gs.staff_mentored.get(staff_id, false)):
		return Text.say("staff.mentoring_done")
	return Text.say("staff.refuse_pc") if gs.xp < mentoring_price(gs) else ""


## True when, as things stand, this person's wage will not be paid at the week's end (Funds fall short after dues).
static func staff_wage_at_risk(gs: Node, staff_id: String) -> bool:
	var name := str(DataDB.get_staff(staff_id).get("name", staff_id))
	return ((RunWeekEnd.week_end_preview(gs)["payments"] as Dictionary)["unpaid"] as Array).has(name)


## Cancels the Loyalty loss from this week's unpaid or late wage for one person (once a week each).
static func mentor(gs: Node, staff_id: String) -> String:
	var why := mentoring_refusal(gs, staff_id)
	if not why.is_empty():
		return why
	RunMeta._move_xp(gs, -mentoring_price(gs))
	gs.mentoring_uses += 1
	gs.staff_mentored[staff_id] = true
	return ""


static func pep_talk_refusal(gs: Node, staff_id: String) -> String:
	if hired_member(gs, staff_id).is_empty():
		return Text.say("staff.nobody_hired")
	if bool(gs.staff_pepped.get(staff_id, false)):
		return Text.say("staff.pep_talk_done")
	return Text.say("staff.refuse_pc") if gs.xp < pep_talk_price(gs) else ""


## A pep talk: Balance pep_talk_loyalty Loyalty for Political Capital, once a week each.
static func pep_talk(gs: Node, staff_id: String) -> String:
	var why := pep_talk_refusal(gs, staff_id)
	if not why.is_empty():
		return why
	RunMeta._move_xp(gs, -pep_talk_price(gs))
	gs.pep_talk_uses += 1
	gs.staff_pepped[staff_id] = true
	RunStaffPay.staff_loyalty_add(gs, staff_id, Levers.whole("pep_talk_loyalty"))
	return ""


## Blocks of a person's day not yet used by tasks or delegated work.
static func staff_blocks_left(gs: Node, staff_id: String) -> int:
	return maxi(0, RunStaffDay.staff_day_hours(gs, staff_id) - RunStaffDay.staff_blocks_used(gs, staff_id))

class_name RunStaffDay
extends RefCounted
## The staff's day on the run (Daily staff tasks, Cameron, 2026-11-16): the day's pool and blocks, assigning a member or an item to a task, gifts, the day report,
## and the staff slots the player buys. Moved out of GameState.gd on 2026-12-23 (phase 5 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game
## plays changed. The rules are in StaffTasks, StaffPoolModifiers and friends (scripts/rules/); every function here takes `gs`, the GameState autoload, which still
## owns the run's fields.


## The game state the drivers read, as plain numbers (StaffPoolModifiers).
static func staff_driver_state(gs: Node) -> Dictionary:
	var members: Array[Dictionary] = RunStaffPay.staff_members(gs)
	var loyalty_sum := 0
	for member: Dictionary in members:
		loyalty_sum += RunStaffPay.staff_loyalty_of(gs, str(member["staff_id"]))
	return {
		"dues_owed": gs.dues_balance,
		"open_promises": gs.promises.size(),
		"district_awareness": int(gs.awareness.get("district", 0)),
		"national_awareness": int(gs.awareness.get("national", 0)),
		"reputation": int(gs.meta.get("Reputation", 0)),
		"constituency_support": int(gs.meta.get("Constituency support", 0)),
		"party_support": int(gs.meta.get("Party support", 0)),
		"level_in_progress": 1 if RunLevel.is_in_level(gs) else 0,
		"avg_staff_loyalty": -1 if members.is_empty() else int(float(loyalty_sum) / float(members.size())),
		"weekday": WeekCalendar.weekday_index(gs.calendar, RunCalendar.calendar_config(gs)),
	}


## Leaves a change for the next `days` task pools: extra (or fewer) tasks of a
## family, or `MAX` to change the day's maximum. `label` is what the screen
## says caused it.
static func staff_add_pool_change(gs: Node, family: String, amount: int, days: int, label: String) -> void:
	if amount == 0 or family.is_empty():
		return
	gs.staff_pool_mods.append({"family": family, "amount": amount, "draws_left": maxi(1, days), "label": label})


## Blocks in one person's day: one per hour of the calendar day (8 on a
## weekday, 4 on a weekend day).
static func staff_day_blocks(gs: Node) -> int:
	return WeekCalendar.day_limit(str(gs.calendar["phase"]), RunCalendar.calendar_config(gs))


static func _staff_today_key(gs: Node) -> int:
	return WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))


static func _staff_clear_day(gs: Node) -> void:
	gs.staff_day_key = -1
	gs.staff_day_pool = []
	gs.staff_day_plan = {}
	gs.staff_day_confirmed = false
	gs.staff_day_delegated = {}
	gs.staff_day_items = {}
	gs.staff_day_reasons = []
	gs.staff_day_adds = {}
	gs.staff_day_shuffles = 0


## Brings the staff day up to the calendar. A confirmed plan whose day has just
## ended (the next day, or the week was ended) is applied; a day that was
## skipped over by a long level goes out of effect, no rewards or penalties.
## `force_resolve` is the week's end, which always settles the day it leaves.
static func staff_day_sync(gs: Node, force_resolve: bool = false) -> void:
	if gs.staff_day_key < 0:
		return
	var today := _staff_today_key(gs)
	if gs.staff_day_key == today and not force_resolve:
		return
	# A delivered day settles when it ends, confirmed or not, with staff or not
	# (Cameron, 2026-11-16): at least the Due tasks nobody took cost their penalty.
	if not gs.staff_day_pool.is_empty() and (force_resolve or today - gs.staff_day_key == 1):
		_staff_resolve_day(gs)
	_staff_clear_day(gs)


## Makes sure today has a pool of tasks (drawn once, seeded by the date and
## the protagonist so it is the same however often the screen opens).
static func staff_ensure_day(gs: Node) -> void:
	staff_day_sync(gs)
	if gs.staff_day_key >= 0 or DataDB.staff_tasks.is_empty():
		return
	var today := _staff_today_key(gs)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%d" % [gs.protagonist_id, today])
	var weekend: bool = RunCalendar.in_weekend(gs)
	# What changes today's pool: the drivers (game state) and the items and
	# events that left a change for it, then the day's maximum from the ramp.
	var driver_rng := RandomNumberGenerator.new()
	driver_rng.seed = hash("drivers:%s:%d" % [gs.protagonist_id, today])
	var changes := StaffPoolModifiers.merged(
		StaffPoolModifiers.from_drivers(DataDB.staff_task_drivers, staff_driver_state(gs), driver_rng),
		StaffPoolModifiers.from_mods(gs.staff_pool_mods))
	gs.staff_pool_mods = StaffPoolModifiers.after_draw(gs.staff_pool_mods)
	var maximum := StaffTasks.day_maximum(DataDB.staff_task_ramp, int(gs.calendar.get("week", 0)), weekend,
		int(changes["max_delta"]))
	gs.staff_day_pool = StaffTasks.draw_pool(DataDB.staff_tasks, DataDB.staff_task_families, _staff_task_targets(gs),
		maximum, weekend, changes["adds"], rng)
	gs.staff_day_reasons = changes["reasons"]
	gs.staff_day_max = maximum
	gs.staff_day_adds = changes["adds"]
	gs.staff_day_shuffles = 0
	gs.staff_day_key = today
	gs.staff_day_blocks_total = staff_day_blocks(gs)
	gs.staff_day_plan = {}
	gs.staff_day_confirmed = false
	gs.staff_day_delegated = {}
	gs.staff_day_items = {}


## The named things the tasks need, all from the data: organizations (Boosters
## tab), committees and ministers' posts (the opponents' Title column).
static func _staff_task_targets(gs: Node) -> Dictionary:
	var organizations: Array[Dictionary] = []
	for booster: Dictionary in DataDB.boosters:
		organizations.append({"id": str(booster.get("booster_id", "")), "name": str(booster.get("name_en", ""))})
	var committees: Array[Dictionary] = []
	var officials: Array[Dictionary] = []
	var seen := {}
	var prefixes: Array = DataDB.rules.get("staff_task_official_prefixes", [])
	var marker := str(DataDB.rules.get("staff_task_committee_marker", ""))
	for opponent: Dictionary in DataDB.opponents:
		var committee := StaffTasks.committee_in(opponent.get("title"), marker)
		if not committee.is_empty() and not seen.has(committee):
			seen[committee] = true
			committees.append({"id": committee, "name": committee})
		for post: String in StaffTasks.official_posts(opponent.get("title"), prefixes):
			if not seen.has(post):
				seen[post] = true
				officials.append({"id": str(opponent.get("opp_id", "")), "name": post})
	return {"organization": organizations, "committee": committees, "official": officials}


## The people the evaluation reads: { staff_id, role, tier, loyalty }.
static func _staff_eval_members(gs: Node) -> Array:
	var out: Array = []
	for member: Dictionary in RunStaffPay.staff_members(gs):
		var id := str(member["staff_id"])
		out.append({"staff_id": id, "role": str(member["role"]), "tier": int(member["tier"]),
			"loyalty": RunStaffPay.staff_loyalty_of(gs, id)})
	return out


static func _staff_day_info(gs: Node) -> Dictionary:
	var bonus := {}
	for member: Dictionary in RunStaffPay.staff_members(gs):
		var rank_hours := staff_rank_hours(gs, str(member["staff_id"])) + staff_office_hours(gs)
		if rank_hours > 0:
			bonus[str(member["staff_id"])] = rank_hours
	var strong := {}
	var percent := {}
	var quiet := {}
	var no_penalty := {}
	var double_best := {}
	for id: String in gs.staff_day_items.keys():
		var info := staff_item_info(gs, str(gs.staff_day_items[id]))
		match str(info["effect"]):
			"HOURS":
				bonus[id] = int(bonus.get(id, 0)) + int(info["value"])
			"STRONG_FAMILY":
				strong[id] = str(info["target"])
			"REWARD_MULT":
				percent[id] = int(info["value"])
			"QUIET":
				quiet[id] = true
			"NO_PENALTY":
				no_penalty[id] = true
			"DOUBLE_BEST":
				double_best[id] = int(info["value"])
	return {"blocks": gs.staff_day_blocks_total, "delegated": gs.staff_day_delegated, "full_days": gs.staff_full_days,
		"bonus": bonus, "strong_family": strong, "reward_percent": percent, "quiet": quiet,
		"no_penalty": no_penalty, "double_best": double_best}


## What the plan, as it stands, would do: the same numbers the day's end applies.
static func staff_projection(gs: Node) -> Dictionary:
	return StaffTasks.evaluate(gs.staff_day_pool, DataDB.staff_tasks, gs.staff_day_plan, _staff_eval_members(gs), _staff_day_info(gs))


## Hours in one person's day today: the day's hours plus any item given to them.
static func staff_day_hours(gs: Node, staff_id: String) -> int:
	return gs.staff_day_blocks_total + staff_rank_hours(gs, staff_id) + staff_office_hours(gs) \
		+ staff_item_hours(gs, str(gs.staff_day_items.get(staff_id, "")))


## Hours an item in the Office box adds to EVERY staff member's day today
## (the Kaiju-sized coffee and tea), 0 when the box holds something else.
static func staff_office_hours(gs: Node) -> int:
	var from_items := 0
	for item_id: String in gs.staff_office_items:
		var info := staff_item_info(gs, item_id)
		if str(info["effect"]) == "HOURS_ALL":
			from_items += maxi(0, int(info.get("value", 0)))
	return from_items + staff_activity_hours_today(gs)


## How many items the Office box holds at once (Balance "Staff: Office Box Slots").
static func staff_office_slots(gs: Node) -> int:
	return maxi(1, Levers.whole("staff_office_box_slots"))


## The hours the Library's Read about management practices gave every staff member today (0 on another day).
static func staff_activity_hours_today(gs: Node) -> int:
	if int(gs.staff_activity_hours.get("day", -1)) != RunVenues.venue_today(gs):
		return 0
	return maxi(0, int(gs.staff_activity_hours.get("hours", 0)))


## The extra hours a person's rank gives them on a weekday (Cameron,
## 2026-11-16): one per rank (Balance `Staff Tasks: Hours Per Tier`), so Tier 0
## works 8 hours, Tier 1 works 9 and Tier 2 works 10. It is the rank they hold
## now, whatever they were hired at or the player has bought, and a weekend day
## (shorter than a workday) has no bonus.
static func staff_rank_hours(gs: Node, staff_id: String) -> int:
	if gs.staff_day_blocks_total < int(RunCalendar.calendar_config(gs)["workday_hours"]):
		return 0
	return maxi(0, int(RunStaffHire.hired_member(gs, staff_id).get("tier", 0))) * Levers.whole("staff_tasks_hours_per_tier")


## What a staff item does (the Shop's Staff Effect columns): { effect, value,
## target, slot, days }, effect "" for any other item. An item with only the
## older Staff Hours cell counts as an HOURS item.
static func staff_item_info(gs: Node, item_id: String) -> Dictionary:
	if item_id.is_empty():
		return {"effect": ""}
	var item := DataDB.get_shop_item(item_id)
	var effect := str(item.get("staff_effect", "")) if item.get("staff_effect") != null else ""
	if effect.is_empty() and item.get("staff_hours") != null and int(item["staff_hours"]) > 0:
		return {"effect": "HOURS", "value": int(item["staff_hours"]), "target": "", "slot": "Person", "days": 1,
			"uses": ItemUses.full_uses(item)}
	if effect.is_empty():
		return {"effect": ""}
	return {"effect": effect, "value": int(item.get("staff_value", 0)) if item.get("staff_value") != null else 0,
		"target": str(item.get("staff_target", "")) if item.get("staff_target") != null else "",
		"slot": str(item.get("staff_slot", "Person")) if item.get("staff_slot") != null else "Person",
		"days": maxi(1, int(item.get("staff_days", 1)) if item.get("staff_days") != null else 1),
		"uses": ItemUses.full_uses(item)}


## The hours an item adds to a staff member's day; 0 for any other item.
static func staff_item_hours(gs: Node, item_id: String) -> int:
	var info := staff_item_info(gs, item_id)
	return maxi(0, int(info.get("value", 0))) if str(info["effect"]) == "HOURS" else 0


## The items that can be used on the Staff Assignments screen, each { item_id,
## name, effect, slot, value, target, hours, held, free, icon }: how many you
## hold and how many are not yet promised. Only items you hold are listed.
static func staff_usable_items(gs: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item: Dictionary in DataDB.shop:
		var id := str(item.get("item_id", ""))
		var info := staff_item_info(gs, id)
		var held: int = RunInventory.item_count(gs, id)
		if str(info["effect"]).is_empty() or held <= 0:
			continue
		var planned := 0
		for value: Variant in gs.staff_day_items.values():
			if str(value) == id:
				planned += 1
		planned += gs.staff_office_items.count(id)
		out.append({"item_id": id, "name": str(item.get("name", id)), "effect": str(info["effect"]),
			"slot": str(info["slot"]), "value": int(info["value"]), "target": str(info["target"]),
			"hours": staff_item_hours(gs, id), "held": held, "free": maxi(0, held - planned),
			"uses": int(info.get("uses", 1)), "uses_left": RunInventory.item_uses_left(gs, id),
			"icon": str(item.get("icon", "")) if item.get("icon") != null else ""})
	return out


static func staff_item_is_instant(gs: Node, item_id: String) -> bool:
	return str(staff_item_info(gs, item_id)["effect"]) in gs.INSTANT_EFFECTS


## Why an item cannot go to a person (or the Office box) now: one of
## StaffTasks.REFUSE_*, or "".
static func staff_item_refusal(gs: Node, item_id: String, target: String) -> String:
	if gs.staff_day_confirmed:
		return StaffTasks.REFUSE_LOCKED
	var info := staff_item_info(gs, item_id)
	if str(info["effect"]).is_empty():
		return StaffTasks.REFUSE_UNKNOWN
	var to_office: bool = target == gs.OFFICE_BOX
	if to_office != (str(info["slot"]) == "Office"):
		return StaffTasks.REFUSE_ITEM_SLOT
	if not to_office and RunStaffHire.hired_member(gs, target).is_empty():
		return StaffTasks.REFUSE_UNKNOWN
	if staff_item_is_instant(gs, item_id):
		if gs.staff_day_pool.is_empty():
			return StaffTasks.REFUSE_UNKNOWN
		if str(info["effect"]) == "CLEAR_TASKS" and StaffTasks.clearable(gs.staff_day_pool, DataDB.staff_tasks, gs.staff_day_plan).is_empty():
			return StaffTasks.REFUSE_NOTHING
	elif to_office and gs.staff_office_items.size() >= staff_office_slots(gs):
		return StaffTasks.REFUSE_OFFICE_FULL
	elif not to_office and str(gs.staff_day_items.get(target, "")) == item_id:
		return StaffTasks.REFUSE_ITEM_HAVE
	for entry: Dictionary in staff_usable_items(gs):
		if str(entry["item_id"]) == item_id and int(entry["free"]) > 0:
			return ""
	return StaffTasks.REFUSE_ITEM_NONE


## Gives a person an item for the day (one each; a second replaces the first),
## or puts an Office item in the Office box.
static func staff_assign_item(gs: Node, item_id: String, target: String) -> String:
	var refusal := staff_item_refusal(gs, item_id, target)
	if not refusal.is_empty():
		return refusal
	if staff_item_is_instant(gs, item_id):
		_staff_use_instant(gs, item_id)
	elif target == gs.OFFICE_BOX:
		gs.staff_office_items.append(item_id)
	else:
		gs.staff_day_items[target] = item_id
	return ""


## Uses an Office item that acts at once, spending one use, and leaves a line
## in `staff_use_notes` for the screen to show.
static func _staff_use_instant(gs: Node, item_id: String) -> void:
	gs.staff_use_notes = []
	var info := staff_item_info(gs, item_id)
	var label := str(DataDB.get_shop_item(item_id).get("name", item_id))
	var rng := RandomNumberGenerator.new()
	gs.staff_day_shuffles += 1
	rng.seed = hash("use:%s:%d:%d:%s" % [gs.protagonist_id, gs.staff_day_key, gs.staff_day_shuffles, item_id])
	match str(info["effect"]):
		"ADD_TASKS":
			var extra := StaffTasks.draw_extra(DataDB.staff_tasks, _staff_task_targets(gs), gs.staff_day_pool, int(info["value"]), rng)
			for entry: Dictionary in extra:
				gs.staff_day_pool.append(entry)
			gs.staff_day_max += extra.size()
			gs.staff_use_notes.append(Text.say("assign.use_added", {"item": label, "count": extra.size()}))
		"CLEAR_TASKS":
			var gone := StaffTasks.pick_to_clear(gs.staff_day_pool, DataDB.staff_tasks, gs.staff_day_plan, int(info["value"]), rng)
			var kept: Array[Dictionary] = []
			for entry: Dictionary in gs.staff_day_pool:
				if not gone.has(str(entry.get("uid", ""))):
					kept.append(entry)
			gs.staff_day_pool = kept
			gs.staff_use_notes.append(Text.say("assign.use_cleared", {"item": label, "count": gone.size()}))
		"RESHUFFLE":
			gs.staff_day_pool = StaffTasks.draw_pool(DataDB.staff_tasks, DataDB.staff_task_families, _staff_task_targets(gs),
				gs.staff_day_max, RunCalendar.in_weekend(gs), gs.staff_day_adds, rng)
			gs.staff_day_plan = {}
			gs.staff_use_notes.append(Text.say("assign.use_reshuffled", {"item": label}))
	RunInventory._spend_use(gs, item_id)


## Takes a person's item back, or one `item_id` out of the Office box (the last one placed when none is named); nothing
## once the day is confirmed.
static func staff_unassign_item(gs: Node, target: String, item_id: String = "") -> void:
	if gs.staff_day_confirmed:
		return
	if target == gs.OFFICE_BOX:
		var at: Variant = gs.staff_office_items.rfind(item_id) if not item_id.is_empty() else gs.staff_office_items.size() - 1
		if at >= 0:
			gs.staff_office_items.remove_at(at)
	else:
		gs.staff_day_items.erase(target)


## The person's taste in gifts: { likes, dislikes } (item ids), and the Loyalty each gives.
static func staff_gift_taste(gs: Node, staff_id: String) -> Dictionary:
	var row := DataDB.get_staff(staff_id)
	var likes: Array = row.get("gift_likes", []) if row.get("gift_likes") != null else []
	var dislikes: Array = row.get("gift_dislikes", []) if row.get("gift_dislikes") != null else []
	return {"likes": likes, "dislikes": dislikes,
		"like_loyalty": int(row["gift_like_loyalty"]) if row.get("gift_like_loyalty") != null else Levers.whole("staff_gift_like_loyalty"),
		"neutral_loyalty": int(row["gift_neutral_loyalty"]) if row.get("gift_neutral_loyalty") != null else Levers.whole("staff_gift_neutral_loyalty"),
		"dislike_loyalty": int(row["gift_dislike_loyalty"]) if row.get("gift_dislike_loyalty") != null else Levers.whole("staff_gift_dislike_loyalty")}


## What a gift does to this person's Loyalty (no change made).
static func staff_gift_loyalty(gs: Node, staff_id: String, item_id: String) -> int:
	var taste := staff_gift_taste(gs, staff_id)
	if (taste["likes"] as Array).has(item_id):
		return int(taste["like_loyalty"])
	if (taste["dislikes"] as Array).has(item_id):
		return int(taste["dislike_loyalty"])
	return int(taste["neutral_loyalty"])


## Hands a gift over: Loyalty by taste, and their taste becomes known.
static func _give_gift(gs: Node, staff_id: String, item_id: String) -> void:
	var change := staff_gift_loyalty(gs, staff_id, item_id)
	RunStaffPay.staff_loyalty_add(gs, staff_id, change)
	gs.staff_taste_known[staff_id] = true
	var taste := staff_gift_taste(gs, staff_id)
	var key := "assign.gift_loved" if (taste["likes"] as Array).has(item_id) \
		else ("assign.gift_disliked" if (taste["dislikes"] as Array).has(item_id) else "assign.gift_fine")
	var name := str(DataDB.get_staff(staff_id).get("name", staff_id))
	var item := str(DataDB.get_shop_item(item_id).get("name", item_id))
	var said := ""
	match key:
		"assign.gift_loved":
			said = Text.say("assign.gift_loved", {"name": name, "item": item, "count": "%+d" % change})
		"assign.gift_disliked":
			said = Text.say("assign.gift_disliked", {"name": name, "item": item, "count": "%+d" % change})
		_:
			said = Text.say("assign.gift_fine", {"name": name, "item": item, "count": "%+d" % change})
	gs.staff_gift_notes.append(said)
	gs.staff_gift_scenes.append({"staff_id": staff_id, "item_id": item_id, "text": said})


## Blocks of a person's day already taken (tasks and delegated work).
static func staff_blocks_used(gs: Node, staff_id: String) -> int:
	return StaffTasks.blocks_used(staff_id, gs.staff_day_pool, DataDB.staff_tasks, gs.staff_day_plan, gs.staff_day_delegated)


## Why a task cannot go to a person now: one of StaffTasks.REFUSE_*, or "".
static func staff_assign_refusal(gs: Node, uid: String, staff_id: String) -> String:
	return StaffTasks.assign_refusal(uid, staff_id, gs.staff_day_pool, DataDB.staff_tasks, gs.staff_day_plan,
		gs.staff_day_delegated, staff_day_hours(gs, staff_id), gs.staff_day_confirmed)


## Gives a task to a person (taking it off whoever had it). Returns a refusal code or "".
static func staff_assign(gs: Node, uid: String, staff_id: String) -> String:
	if gs.staff_day_confirmed:
		return StaffTasks.REFUSE_LOCKED
	if RunStaffHire.hired_member(gs, staff_id).is_empty():
		return StaffTasks.REFUSE_UNKNOWN
	var holder := ""
	for id: String in gs.staff_day_plan.keys():
		if (gs.staff_day_plan[id] as Array).has(uid):
			holder = id
	staff_unassign(gs, uid)
	var refusal := staff_assign_refusal(gs, uid, staff_id)
	if not refusal.is_empty():
		# Nothing moved: it goes back to whoever had it.
		if not holder.is_empty():
			if not gs.staff_day_plan.has(holder):
				gs.staff_day_plan[holder] = []
			(gs.staff_day_plan[holder] as Array).append(uid)
		return refusal
	if not gs.staff_day_plan.has(staff_id):
		gs.staff_day_plan[staff_id] = []
	(gs.staff_day_plan[staff_id] as Array).append(uid)
	return ""


## Takes a task back off whoever holds it (nothing once the day is confirmed).
static func staff_unassign(gs: Node, uid: String) -> void:
	if gs.staff_day_confirmed:
		return
	for id: String in gs.staff_day_plan.keys():
		(gs.staff_day_plan[id] as Array).erase(uid)
	for id: String in gs.staff_day_plan.keys():
		if (gs.staff_day_plan[id] as Array).is_empty():
			gs.staff_day_plan.erase(id)


## Why the day cannot be confirmed yet, or "".
static func staff_confirm_refusal(gs: Node) -> String:
	if gs.staff_day_confirmed:
		return Text.say("assign.confirmed_already")
	if gs.staff_day_pool.is_empty():
		return Text.say("assign.no_tasks")
	if gs.staff_day_plan.is_empty():
		return Text.say("assign.nothing_assigned")
	return ""


## Locks the day's plan; it is applied when the day ends.
static func staff_confirm_day(gs: Node) -> String:
	var refusal := staff_confirm_refusal(gs)
	if not refusal.is_empty():
		return refusal
	gs.staff_day_confirmed = true
	# The items given out are used up now: gifts are handed over, and an item in
	# the Office box leaves a change for the next pool.
	gs.staff_gift_notes = []
	gs.staff_gift_scenes = []
	gs.staff_use_notes = []
	for id: String in gs.staff_day_items.keys():
		var item_id := str(gs.staff_day_items[id])
		if str(staff_item_info(gs, item_id)["effect"]) == "GIFT":
			_give_gift(gs, id, item_id)
			RunInventory._take_item(gs, item_id)   # a gift is handed over whole
		else:
			RunInventory._spend_use(gs, item_id)
	for placed: String in gs.staff_office_items:
		var office := staff_item_info(gs, placed)
		var label := str(DataDB.get_shop_item(placed).get("name", placed))
		match str(office["effect"]):
			"POOL_FAMILY":
				staff_add_pool_change(gs, str(office["target"]), int(office["value"]), int(office["days"]), label)
			"POOL_MAX":
				staff_add_pool_change(gs, StaffPoolModifiers.MAX, int(office["value"]), int(office["days"]), label)
		RunInventory._spend_use(gs, placed)
	gs.staff_office_items = Array([], TYPE_STRING, &"", null)
	for note: Variant in gs.staff_use_notes:
		gs.staff_gift_notes.append(note)
	gs.staff_use_notes = []
	return ""


## Applies a confirmed day: meta, XP, awareness and standing from the tasks,
## and Loyalty into the week's task bucket. Leaves a report for the screen.
static func _staff_resolve_day(gs: Node) -> void:
	# A day that was not confirmed (or has no staff) is judged as if nothing was
	# given out: only the Due tasks nobody took cost anything.
	var confirmed: Variant = gs.staff_day_confirmed and not RunStaffPay.staff_members(gs).is_empty()
	var before_meta: Variant = gs.meta.duplicate()
	var before_xp: Variant = gs.xp
	var result := StaffTasks.evaluate(gs.staff_day_pool, DataDB.staff_tasks, gs.staff_day_plan if confirmed else {},
		_staff_eval_members(gs) if confirmed else [], _staff_day_info(gs) if confirmed else {"blocks": gs.staff_day_blocks_total})
	if (result["lines"] as Array).is_empty() and (result["undone"] as Array).is_empty():
		return
	RunMeta._under_cause(gs, Text.say("record.cause_staff"), func() -> void:
		for name: String in (result["meta"] as Dictionary).keys():
			RunMeta._move_meta(gs, name, int(result["meta"][name]))
		for organization: String in (result["standing"] as Dictionary).keys():
			RunMeta._apply_booster_delta(gs, organization, int(result["standing"][organization])))
	RunMeta._move_xp(gs, int(result["xp"]))
	for meter: String in (result["awareness"] as Dictionary).keys():
		RunAwareness.apply_delta(gs, meter.to_lower(), int(result["awareness"][meter]))
	var cap := Levers.whole("staff_tasks_week_loyalty_cap")
	for id: String in (result["loyalty"] as Dictionary).keys():
		gs.staff_week_tasks[id] = clampi(int(gs.staff_week_tasks.get(id, 0)) + int(result["loyalty"][id]), -cap, cap)
	for id: String in (result["full_days"] as Dictionary).keys():
		gs.staff_full_days[id] = int(result["full_days"][id])
	gs.staff_report_pending = {"date": WeekCalendar.date_label(gs.staff_day_key), "result": result,
		"pool": gs.staff_day_pool.duplicate(true), "before_meta": before_meta, "before_xp": before_xp,
		"after_meta": gs.meta.duplicate(), "after_xp": gs.xp}


## The last day's result, once: the Office shows it and it is forgotten.
static func take_staff_report(gs: Node) -> Dictionary:
	var report: Dictionary = gs.staff_report_pending
	gs.staff_report_pending = {}
	return report


## The week's end for the staff: wages are paid (in order, in full, while Funds
## last), every person's Loyalty moves, ranks are lost, and people resign.
## Called by go_home() after the party dues. Returns what the new-week popup
## lists: { paid_total, paid [names], missed [names], rank_lost [names],
## quit [{name, reputation, allies}] }.
static func _settle_staff_week(gs: Node) -> Dictionary:
	var report := {"paid_total": 0, "paid": [], "missed": [], "rank_lost": [], "quit": []}
	var members: Array[Dictionary] = RunStaffPay.staff_members(gs)
	if members.is_empty():
		return report

	var entries: Array = []
	for member: Dictionary in members:
		var id := str(member["staff_id"])
		entries.append({"staff_id": id, "primary": member["primary"], "loyalty": RunStaffPay.staff_loyalty_of(gs, id),
			"wage": RunStaffPay.staff_wage_of(gs, id)})
	var settled := StaffLoyalty.settle_wages(StaffLoyalty.pay_order(entries), int(gs.meta.get("Funds", 0)))
	if int(settled["spent"]) > 0:
		gs._links_suspended = true
		RunMeta._under_cause(gs, Text.say("record.cause_staff_wages"),
			func() -> void: RunMeta._move_meta(gs, "Funds", -int(settled["spent"])))
		gs._links_suspended = false
	report["paid_total"] = int(settled["spent"])

	var leaving: Array[String] = []
	for member: Dictionary in members:
		var id := str(member["staff_id"])
		var candidate := DataDB.get_staff(id)
		var name := str(candidate.get("name", id))
		var paid := (settled["paid"] as Array).has(id)
		var tier := int(member["tier"])
		var starting := int(candidate.get("starting_tier", 0))
		var weeks := int(gs.staff_weeks.get(id, 0)) + 1
		gs.staff_weeks[id] = weeks
		# Mentoring (P21 phase E): the Loyalty loss of an unpaid week is cancelled for the one mentored; the wage itself is still unpaid.
		var counts_as_paid := paid or bool(gs.staff_mentored.get(id, false))
		var parts := {
			"paid": counts_as_paid,
			"affinity": StaffLoyalty.affinity(StaffLoyalty.allies(candidate, tier), gs.booster_standing),
			"tenure": StaffLoyalty.tenure_gain(weeks),
			"pride": StaffLoyalty.pride_gain(tier, starting),
			"tasks": int(gs.staff_week_tasks.get(id, 0)),
		}
		var change := StaffLoyalty.weekly_total(counts_as_paid, int(parts["affinity"]), int(parts["tenure"]),
			int(parts["pride"]), int(parts["tasks"]))
		parts["total"] = change
		gs.staff_last_week[id] = parts
		var outcome := StaffLoyalty.after_week(clampi(RunStaffPay.staff_loyalty_of(gs, id) + change, 0, 100), not counts_as_paid, tier, starting)
		gs.staff_loyalty[id] = int(outcome["loyalty"])
		if paid:
			(report["paid"] as Array).append(name)
		else:
			(report["missed"] as Array).append(name)
		if bool(outcome["quits"]):
			leaving.append(id)
		elif bool(outcome["rank_lost"]):
			RunStaffPay._staff_lose_rank(gs, id)
			(report["rank_lost"] as Array).append(name)
	for id: String in leaving:
		var gone: Dictionary = RunStaffPay._staff_leave(gs, id)
		if not gone.is_empty():
			(report["quit"] as Array).append(gone)
	gs.staff_raise_pay = {}
	gs.staff_thanked = {}
	gs.staff_mentored = {}
	gs.staff_pepped = {}
	gs.staff_week_tasks = {}
	return report


## Makes a hired extra the role's primary, the person every scene, notice and
## item bonus reads; the old primary becomes an extra. "" when done.
static func make_primary(gs: Node, staff_id: String) -> String:
	var found: Dictionary = RunStaffHire.hired_member(gs, staff_id)
	if found.is_empty():
		return Text.say("staff.nobody_hired")
	if bool(found.get("primary", false)):
		return ""
	var role := str(found["role"])
	var old_primary: Dictionary = gs.staff_hired.get(role, {})
	var extras: Array = gs.staff_extra.get(role, [])
	for i in extras.size():
		if str((extras[i] as Dictionary).get("staff_id", "")) == staff_id:
			gs.staff_hired[role] = extras[i]
			extras[i] = old_primary
			return ""
	return Text.say("staff.nobody_hired")


## True for the Shop item that adds a place to every staff role (SH plus the
## Balance number "Staff Slots: Item Number").
static func is_staff_slot_item(gs: Node, item: Dictionary) -> bool:
	var number := Levers.whole("staff_slots_item_number")
	return number > 0 and str(item.get("item_id", "")) == "SH%d" % number


## True once the staff slot item has been bought the most times allowed
## (Balance "Staff Slots: Maximum Purchases").
static func staff_slots_maxed(gs: Node) -> bool:
	return gs.staff_slot_buys >= Levers.whole("staff_slots_maximum_purchases")


## Why the staff slot item cannot be bought now, in words, or "". The item's
## XP and Funds prices go through Items; its Reputation price is a Balance
## number (Cameron, 2026-11-08: no Shop column for it).
static func staff_slot_refusal(gs: Node, item: Dictionary) -> String:
	var refusal := Items.buy_refusal(item, RunInventory.item_count(gs, str(item.get("item_id", ""))), 0,
		gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())
	if not refusal.is_empty():
		return refusal
	if staff_slots_maxed(gs):
		return Text.say("shop.staff_slots_maxed")
	var need := Levers.whole("staff_slots_reputation_cost")
	if int(gs.meta.get("Reputation", 0)) < need:
		return Text.say("shop.reputation_short", {"count": need - int(gs.meta.get("Reputation", 0))})
	return ""


## The staff slot item: pays XP, Funds and Reputation, then every role holds one
## more person. { ok, message }.
static func buy_staff_slots(gs: Node, item_id: String) -> Dictionary:
	var item := DataDB.get_shop_item(item_id)
	var refusal := staff_slot_refusal(gs, item)
	if not refusal.is_empty():
		return {"ok": false, "message": refusal}
	var price := Items.costs(item)
	RunMeta._move_xp(gs, -int(price["XP"]))
	RunMeta._move_meta(gs, "Funds", -int(price["Funds"]))
	RunMeta._move_meta(gs, "Reputation", -Levers.whole("staff_slots_reputation_cost"))
	gs.staff_slot_buys += 1
	return {"ok": true, "message": Text.say("shop.staff_slots_bought")}


## A staff tier's reward, applied the moment it is reached (on hire, and
## again on every upgrade that reaches a new tier).
##
## Each reward is {"delta": int, "target": "BOxx or SGxx"}.
static func _apply_staff_reward(gs: Node, candidate: Dictionary, tier: int, sign: int = 1) -> void:
	var rewards: Variant = candidate.get("tier_%d_reward" % tier)
	if not (rewards is Array):
		return

	for reward: Variant in rewards:
		if not (reward is Dictionary):
			continue
		var target := str((reward as Dictionary).get("target", ""))
		var delta := int((reward as Dictionary).get("delta", 0)) * sign
		if target.begins_with("BO"):
			RunMeta._under_cause(gs, Text.say("record.cause_staff"), func() -> void: RunMeta._apply_booster_delta(gs, target, delta))
		elif target.begins_with("SG"):
			RunStance._apply_segment_delta(gs, target, delta)
		elif target.begins_with("SH") and sign > 0 and delta > 0:
			# "+1 of SH04": a one-time gift of shop items (Cameron, 2026-12-18).
			# Never taken back, and never given twice for the same person and rank.
			var gift_key := "%s:%d:%s" % [str(candidate.get("staff_id", "")), tier, target]
			if not bool(gs.staff_item_gifts.get(gift_key, false)):
				gs.staff_item_gifts[gift_key] = true
				RunInventory.add_item(gs, target, delta)

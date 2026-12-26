class_name RunPatron
extends RefCounted
## Patron Bills on the run (2026-10-19): requests from organizations, the levels they start, drafting, declining, and the backing a patron level can grant.
## Moved out of GameState.gd on 2026-12-23 (phase 3 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Pure rules stay in PatronRequests, PatronLevel and friends; every function here takes `gs`, the GameState autoload, which still owns the run's
## fields (patron_requests, patron_runtime, patron_composed ...).


## Patron bills that are due now: standing high enough, not yet asked, a
## Flagship only after its organization's Favor is resolved. Step 4's Requests
## block reads this; it moves nothing.
static func patron_bills_due(gs: Node) -> Array:
	var statuses := {}
	for id: String in gs.patron_requests:
		statuses[id] = str((gs.patron_requests[id] as Dictionary).get("status", ""))
	return PatronRequests.due(DataDB.patron_bills, gs.booster_standing, statuses, DataDB.balance)


## Starts the countdown for every request that has just become due (idempotent).
static func arm_patron_requests(gs: Node) -> void:
	# A due request whose every alternative component is already law can never
	# be offered. It is closed (lapsed, with no standing cost: it was never
	# shown), so an organization's Flagship, which waits for its Favor to be
	# resolved, is not held up behind it forever.
	for retired: int in range(8):
		var closed_one := false
		for id: String in patron_bills_due(gs):
			if not bool(PatronLevel.compose(id, gs.enacted_components)["ok"]):
				gs.patron_requests[id] = {"status": PatronRequests.LAPSED, "components": [], "amended": false, "tries": 0}
				gs.patron_armed.erase(id)
				closed_one = true
		if not closed_one:
			break
	for id: String in patron_bills_due(gs):
		if not gs.patron_armed.has(id):
			gs.patron_armed[id] = gs.time_units


## The requests the Requests block shows right now, oldest first: those whose
## countdown has run out, plus any returned to the queue, up to
## `patron_requests_waiting_at_once`. Requests that cannot be composed (every
## alternative already law) are left out. Moves nothing but the countdown.
static func patron_requests_shown(gs: Node) -> Array:
	arm_patron_requests(gs)
	var delay := Levers.whole("special_level_delay")
	var candidates: Array = []
	for id: String in gs.patron_armed:
		var status := str((gs.patron_requests.get(id, {}) as Dictionary).get("status", ""))
		var ready: bool = status == "" and gs.time_units - int(gs.patron_armed[id]) >= delay
		if ready or status == PatronRequests.WAITING or status == PatronRequests.OPEN:
			candidates.append(id)
	candidates.sort_custom(func(a: String, b: String) -> bool:
		return int(gs.patron_armed[a]) < int(gs.patron_armed[b]) or (int(gs.patron_armed[a]) == int(gs.patron_armed[b]) and a < b))
	var out: Array = []
	var cap := Levers.whole("patron_requests_waiting_at_once")
	for id: String in candidates:
		if out.size() >= cap:
			break
		if bool(PatronLevel.compose(id, gs.enacted_components)["ok"]):
			out.append(id)
	return out


## Accepts a patron bill (optionally amended) and starts its level. Returns
## false, changing nothing, when a level is already running or the bill cannot
## be composed. `replace`/`with_id` are an Amend swap, both blank for none.
static func start_patron_level(gs: Node, patron_bill_id: String, replace: String = "", with_id: String = "") -> bool:
	if RunLevel.is_in_level(gs):
		return false
	var current := str((gs.patron_requests.get(patron_bill_id, {}) as Dictionary).get("status", ""))
	if current in [PatronRequests.PASSED, PatronRequests.FAILED, PatronRequests.DECLINED, PatronRequests.LAPSED]:
		return false
	gs.last_level_start_refusal = ""
	var built := PatronLevel.register(patron_bill_id, gs.enacted_components, replace, with_id)
	if not built["ok"]:
		return false
	# The same rule as a written level: it must end within the work week
	# (Cameron, 2026-11-04). Sponsored and drafted bills are work-week levels.
	gs.last_level_start_refusal = RunOffices.level_office_refusal(gs, built["level"] as Dictionary)
	if gs.last_level_start_refusal.is_empty():
		gs.last_level_start_refusal = RunCalendar.work_week_level_refusal(gs, built["level"] as Dictionary)
	if not gs.last_level_start_refusal.is_empty():
		return false
	var tries := int((gs.patron_requests.get(patron_bill_id, {}) as Dictionary).get("tries", 0))
	gs.patron_requests[patron_bill_id] = {
		"status": PatronRequests.ACCEPTED, "components": built["component_ids"],
		"amended": built["amended"], "tries": tries,
	}
	gs.patron_composed[patron_bill_id] = {"bill": built["bill"], "component_ids": built["component_ids"]}
	gs.patron_runtime = {"patron_bill_id": patron_bill_id, "level": built["level"]}
	var runner := LevelRunner.new(BattleSetup.expand_level(built["level"] as Dictionary))
	RunLevel.begin_level(gs, runner)
	SaveManager.autosave(true)
	return true


## Declines a request: the organization's standing drops and the request is
## gone for the run.
static func decline_patron_bill(gs: Node, patron_bill_id: String) -> void:
	var row := PatronLevel.patron_bill(patron_bill_id)
	if row.is_empty():
		return
	for entry: Dictionary in PatronRequests.decline_deltas(row, DataDB.balance):
		RunMeta._apply_booster_delta(gs, str(entry["target"]), int(entry["delta"]))
	gs.patron_requests[patron_bill_id] = {"status": PatronRequests.DECLINED, "components": [], "amended": false, "tries": 0}
	SaveManager.autosave(true)


## The vote on a patron bill has happened: standing moves for the patron, the
## ally and the organizations the bill hurts, the components' own effects
## apply, and a passed bill's components become law.
static func _resolve_patron_vote(gs: Node, patron_bill_id: String, passed: bool) -> void:
	var state: Dictionary = gs.patron_requests[patron_bill_id]
	var row := PatronLevel.patron_bill(patron_bill_id)
	var bill: Dictionary = (gs.patron_composed.get(patron_bill_id, {}) as Dictionary).get("bill", {})
	var ally := str(row.get("ally", "")) if row.get("ally") != null else ""
	var org := str(row.get("organization", ""))
	var effects: Array = bill.get("effects", []) as Array
	var rivals := PatronRequests.rivals_of(effects, org, ally)
	var outcome := PatronRequests.outcome(row, ally, rivals, passed, bool(state.get("amended", false)), DataDB.balance)
	for entry: Dictionary in (outcome["standing"] as Array):
		RunMeta._apply_booster_delta(gs, str(entry["target"]), int(entry["delta"]))
	# What the vote did, for the result pop-up. Not saved: it is only read
	# right after the vote, on the same screen.
	gs.last_patron_outcome = {"patron_bill_id": patron_bill_id, "passed": passed,
		"standing": (outcome["standing"] as Array).duplicate(true),
		"backing_org": org if passed and int(outcome["free_backing_units"]) > 0 else "",
		"components": (state.get("components", []) as Array).duplicate()}
	if passed:
		RunAwareness.apply_delta(gs, "national", Levers.whole("awareness_passed_own_bill_national"))
		RunAwareness.apply_delta(gs, "district", Levers.whole("awareness_passed_own_bill_district"))
		RunMeta._apply_reward_entries(gs, effects)
		for component_id: Variant in (state.get("components", []) as Array):
			if not gs.enacted_components.has(component_id):
				gs.enacted_components.append(component_id)
		_grant_free_backing(gs, org, int(outcome["free_backing_units"]))
	state["status"] = PatronRequests.PASSED if passed else PatronRequests.FAILED
	gs.patron_requests[patron_bill_id] = state
	# What the special stages did for (or against) this vote becomes a news
	# story the Office ticker runs for a while, then the record is spent.
	if BillAssist.total(gs.bill_assist, "won_over") > 0:
		gs.record_news("visit_success")
	if BillAssist.total(gs.bill_assist, "worked_against") > 0:
		gs.record_news("lobbyist_work")
	gs.bill_assist = BillAssist.empty()


## Why a bill of `ids` cannot be drafted now ("" when it can).
static func draft_refusal(gs: Node, ids: Array, extra_visit: bool = false) -> String:
	# A custom bill is carried at the Capitol only (Cameron, 2026-11-21): refused first, with where to go.
	var elsewhere: String = RunOffices.level_office_refusal(gs, {"location": PatronLevel.office()})
	if not elsewhere.is_empty():
		return elsewhere
	return DraftBill.refusal(ids, {"enacted": gs.enacted_components, "xp": gs.xp, "funds": int(gs.meta.get("Funds", 0)),
		"time_units": gs.time_units, "last_draft_at": gs.last_draft_at, "in_level": RunLevel.is_in_level(gs),
		"extra_visit": extra_visit, "funds_limit": RunMeta.funds_limit(gs), "petition": funds_cap_item_name(gs)})


## The Marketplace item that raises the Funds limit (the one with a Funds Cap Increase), by name.
static func funds_cap_item_name(gs: Node) -> String:
	for item: Dictionary in DataDB.shop:
		if item.get("funds_cap_increase") != null:
			return str(item.get("name", ""))
	return ""


## Drafts a bill from `ids`: pays the cost, files it as a runtime patron row
## and starts its level. False (nothing paid) when it cannot be drafted.
static func start_draft(gs: Node, ids: Array, extra_visit: bool = false) -> bool:
	if not draft_refusal(gs, ids, extra_visit).is_empty():
		return false
	var draft_id := DraftBill.id_for(gs.draft_counter + 1)
	gs.patron_drafts[draft_id] = DraftBill.row_for(draft_id, ids, extra_visit)
	if not start_patron_level(gs, draft_id):
		gs.patron_drafts.erase(draft_id)
		return false
	gs.draft_counter += 1
	gs.last_draft_at = gs.time_units
	var xp_cost := Levers.whole("draft_bill_xp_cost")
	# The extra member visit's XP, only when the level really got its second
	# visit (a bill with no one left to win over never charges for it).
	if extra_visit and not (DataDB.get_level(PatronLevel.level_id_for(draft_id)).get("visit_2", {}) as Dictionary).is_empty():
		xp_cost += DraftBill.extra_visit_xp_cost()
	RunMeta._move_xp(gs, -xp_cost)
	RunMeta._move_meta(gs, "Funds", -Levers.whole("draft_bill_funds_cost"))
	return true


## A passed Flagship gives the patron's backing for free for a while, using the
## same clock-expiry machinery as a timed backing.
static func _grant_free_backing(gs: Node, org: String, units: int) -> void:
	if units <= 0:
		return
	for mod_id: Variant in (DataDB.get_booster(org).get("linked_modifiers", []) as Array):
		_grant_backing_for(gs, str(mod_id), units)


## Gives a backing for free, for `units` of the clock (0 = for good). One
## already held on a timer keeps the later of its own expiry and this grant's
## (Cameron, 2026-10-31); one held for good stays held for good.
static func _grant_backing_for(gs: Node, mod_id: String, units: int) -> void:
	if not gs.owned_modifiers.has(mod_id):
		gs.owned_modifiers.append(mod_id)
		if units > 0:
			gs.modifier_expires[mod_id] = gs.time_units + units
		return
	if units > 0 and gs.modifier_expires.has(mod_id):
		gs.modifier_expires[mod_id] = maxi(int(gs.modifier_expires[mod_id]), gs.time_units + units)
	elif units <= 0:
		gs.modifier_expires.erase(mod_id)


## A patron level ended. If the vote never happened (a stage lost ended the
## level first) the request returns once; a second time it lapses.
static func _conclude_patron_level(gs: Node) -> void:
	var patron_bill_id := str(gs.patron_runtime.get("patron_bill_id", ""))
	gs.patron_runtime = {}
	if not gs.patron_requests.has(patron_bill_id):
		return
	var state: Dictionary = gs.patron_requests[patron_bill_id]
	if state["status"] != PatronRequests.ACCEPTED:
		return
	if gs.patron_drafts.has(patron_bill_id):
		# A drafted bill that never reached its vote is lost; no organization is owed anything.
		state["status"] = PatronRequests.LAPSED
		gs.patron_requests[patron_bill_id] = state
		return
	state["tries"] = int(state.get("tries", 0)) + 1
	if int(state["tries"]) >= Levers.whole("patron_request_tries"):
		state["status"] = PatronRequests.LAPSED
		RunMeta._apply_booster_delta(gs, str(PatronLevel.patron_bill(patron_bill_id).get("organization", "")),
				-Levers.whole("patron_fail_standing"))
	else:
		state["status"] = PatronRequests.WAITING
	gs.patron_requests[patron_bill_id] = state


## Re-files every composed bill (and the level in progress) with DataDB after a
## load, so the statute book can name them and a resumed level finds its bill.
static func _register_saved_patron_bills(gs: Node) -> void:
	DataDB.clear_runtime()
	for patron_bill_id: String in gs.patron_composed:
		var entry: Dictionary = gs.patron_composed[patron_bill_id]
		DataDB.register_runtime_bill(entry.get("bill", {}) as Dictionary, entry.get("component_ids", []) as Array)
	var level: Variant = gs.patron_runtime.get("level")
	if level is Dictionary:
		DataDB.register_runtime_level(level as Dictionary)
	var scene_level: Variant = gs.scene_runtime.get("level")
	if scene_level is Dictionary:
		DataDB.register_runtime_level(scene_level as Dictionary)
		RunDebate.on_load(scene_level as Dictionary)

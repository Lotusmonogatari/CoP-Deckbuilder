class_name RunOffices
extends RefCounted
## The Capitol and a District office on the run (2026-11-20, Cameron): travel between them, tickets, travel encounters, and which level or event needs which office.
## Moved out of GameState.gd on 2026-12-23 (phase 3 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Pure rules stay in Travel, Offices and friends; every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## The town or neighborhood of this protagonist's District office ("Noheji"); "" if the data has none.
static func district_office_name(gs: Node) -> String:
	return str(DataDB.player.get("district_office", ""))


## One-way hours for `mode` for this protagonist; -1 when they do not have that mode.
static func trip_hours(gs: Node, mode: String = Travel.PASS) -> int:
	return Travel.hours(DataDB.balance, gs.protagonist_id, mode)


## The modes this player can travel by now: the member's rail pass always, and a paid train ticket or this
## protagonist's fast mode (a private car, or a plane ticket for PC04) while they hold one.
static func travel_modes(gs: Node) -> Array[String]:
	var modes: Array[String] = [Travel.PASS]
	for mode: String in [Travel.TICKET, Travel.fast_mode(DataDB.balance, gs.protagonist_id)]:
		if not mode.is_empty() and travel_tickets(gs, mode) > 0:
			modes.append(mode)
	return modes


## Whether a Shop item is sold to this protagonist (Offered For blank means everyone).
static func item_offered(gs: Node, item: Dictionary) -> bool:
	var offered: Variant = item.get("offered_for")
	return not (offered is Array) or (offered as Array).is_empty() or (offered as Array).has(gs.protagonist_id)


## The Shop item that pays for a travel mode, or "" for the rail pass (free) and a mode nothing pays for.
static func travel_item_id(gs: Node, mode: String) -> String:
	if mode == Travel.PASS:
		return ""
	for item: Dictionary in DataDB.shop:
		if str(item.get("travel_mode", "")) == mode and item_offered(gs, item):
			return str(item.get("item_id", ""))
	return ""


## How many trips by `mode` the player has paid for (tickets held).
static func travel_tickets(gs: Node, mode: String) -> int:
	var id := travel_item_id(gs, mode)
	return RunInventory.item_count(gs, id) if not id.is_empty() else 0


## Pays for `uses` trips by `mode`: that many tickets are handed over, and each use applies the ticket's own
## standing grants (the paid train ticket: +2 with three organizations). The rail pass costs nothing.
static func _use_travel_tickets(gs: Node, mode: String, uses: int) -> void:
	var id := travel_item_id(gs, mode)
	if id.is_empty():
		return
	var item := DataDB.get_shop_item(id)
	for _i in uses:
		if RunInventory.item_count(gs, id) <= 0:
			break
		RunInventory._take_item(gs, id)
		var split := Items.split_grants(item)
		var cause_before: Variant = gs._cause
		gs._cause = Text.say("record.cause_item", {"item": str(item.get("name", id))})
		RunMeta._apply_reward_entries(gs, split["meta"], "", 0)
		gs._cause = cause_before


## An encounter on the train, or "": one trip in `travel_encounter_one_in` by the rail pass or a paid ticket (a car
## or a plane skips it). Real-click tests turn chance events off with COP_NO_RANDOM_EVENTS.
static func roll_travel_encounter(gs: Node, mode: String) -> String:
	if mode == Travel.CAR or mode == Travel.PLANE or OS.has_environment("COP_NO_RANDOM_EVENTS"):
		return ""
	var one_in := Levers.whole("travel_encounter_one_in")
	if one_in <= 0 or randi_range(1, one_in) != 1:
		return ""
	var pool := EventEngine.train_events(DataDB.events, WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs)))
	return str(EventEngine.pick_weighted(pool, randf()).get("event_id", ""))


## The encounter a trip just brought, said once and forgotten ("" when none).
static func take_travel_encounter(gs: Node) -> String:
	var found: String = gs.travel_encounter
	gs.travel_encounter = ""
	return found


## Why a trip cannot be taken now, as a sentence; "" when it can.
static func travel_refusal(gs: Node, mode: String = Travel.PASS) -> String:
	var hours := trip_hours(gs, mode)
	if mode != Travel.PASS and travel_tickets(gs, mode) < 1:
		return Text.say("travel.refuse_no_ticket", {"mode": TravelText.mode_name(mode).to_lower()})
	var why := Travel.refusal({
		"in_level": RunLevel.is_in_level(gs), "weekend": RunCalendar.in_weekend(gs),
		"travel_at_weekend": bool(DataDB.get_rule("travel_at_weekend", false)),
		"hours_left": RunCalendar.work_hours_left(gs), "trip_hours": hours,
	})
	match why:
		Travel.REFUSE_IN_LEVEL:
			return Text.say("travel.refuse_in_level")
		Travel.REFUSE_WEEKEND:
			return Text.say("travel.refuse_weekend")
		Travel.REFUSE_HOURS:
			return Text.say("travel.refuse_hours", {"count": hours})
	return ""


## Takes the trip: spends its hours (so promise deadlines keep running, as decided), crosses to the other
## office and saves. False, changing nothing, when it is refused.
static func travel(gs: Node, mode: String = Travel.PASS) -> bool:
	if not travel_refusal(gs, mode).is_empty():
		return false
	gs.spend_hours(trip_hours(gs, mode))
	_use_travel_tickets(gs, mode, 1)
	gs.office_location = Offices.other(gs.office_location)
	gs.travel_encounter = roll_travel_encounter(gs, mode)
	SaveManager.autosave()
	return true


## True when `level` (or anything with a Location) can be started where the player stands.
static func level_at_this_office(gs: Node, level: Dictionary) -> bool:
	return Offices.is_here(level.get("location"), gs.office_location)


## Why `level` cannot start at this office, as a sentence; "" when it can.
static func level_office_refusal(gs: Node, level: Dictionary) -> String:
	if level_at_this_office(gs, level):
		return ""
	if RunTrips.is_abroad(gs) or Offices.is_abroad(level.get("location")):
		return Text.say("trip.refuse_level", {"place": TravelText.place_name(Offices.normalize(level.get("location")))})
	if Offices.normalize(level.get("location")) == Offices.CAPITOL:
		return Text.say("travel.refuse_elsewhere_capitol")
	return Text.say("travel.refuse_elsewhere_district")


## The hours a level's built-in trips add at `mode` (0 when it has none).
static func level_trip_hours(gs: Node, level: Dictionary, modes: Array = []) -> int:
	return Travel.level_hours(level, DataDB.balance, gs.protagonist_id, modes)


## A level's own hours plus its built-in trips, each by its mode in `modes`: what it takes from the week.
static func level_total_hours(gs: Node, level: Dictionary, modes: Array = []) -> int:
	return RunCalendar.level_hours(gs, level) + level_trip_hours(gs, level, modes)


## Why a level's trips cannot be paid as chosen: a kind of ticket picked for more trips than are held.
static func level_travel_refusal(gs: Node, level: Dictionary, modes: Array) -> String:
	var picked := Travel.trip_modes(level, modes)
	for mode: String in picked:
		if mode != Travel.PASS and picked.count(mode) > travel_tickets(gs, mode):
			return Text.say("travel.refuse_no_ticket", {"mode": TravelText.mode_name(mode).to_lower()})
	return ""


## The choice for each of a mixed level's trips, for the briefing: [ { to (the office it arrives at), back (it returns to where the level
## began), options: [ { mode, hours, left (tickets left once every trip is paid as chosen), chosen, enough } ] } ]. Empty when the rail
## pass is all there is.
static func level_travel_rows(gs: Node, level: Dictionary, modes: Array) -> Array:
	var rows: Array = []
	var ways := travel_modes(gs)
	if ways.size() < 2:
		return rows
	var picked := Travel.trip_modes(level, modes)
	var at: String = gs.office_location
	for trip in picked.size():
		at = Offices.other(at)
		var options: Array = []
		for mode: String in ways:
			var left := travel_tickets(gs, mode) - picked.count(mode)
			options.append({"mode": mode, "hours": trip_hours(gs, mode), "left": left, "chosen": picked[trip] == mode,
				"enough": mode == Travel.PASS or picked[trip] == mode or left > 0})
		rows.append({"to": at, "back": at == gs.office_location, "options": options})
	return rows


## Charges a level's built-in trips as it begins: their hours come off the week, a ticket is used for each trip that was given one, and
## the level remembers where the player started and how many trips it has, so it can end them at the right office. Call before begin_level.
static func pay_level_travel(gs: Node, level: Dictionary, modes: Array = []) -> void:
	var trips := Travel.level_trips(level)
	if trips == 0:
		gs.level_travel = {}
		return
	gs.spend_hours(level_trip_hours(gs, level, modes))
	for mode: String in Travel.trip_modes(level, modes):
		_use_travel_tickets(gs, mode, 1)
	gs.level_travel = {"start": gs.office_location, "trips": trips}


## The encounter a mixed level's trips bring ("" for none): one roll, when any of them is by train.
static func roll_level_encounter(gs: Node, level: Dictionary, modes: Array) -> String:
	for mode: String in Travel.trip_modes(level, modes):
		if mode == Travel.PASS or mode == Travel.TICKET:
			return roll_travel_encounter(gs, mode)
	return ""


## A level that had built-in trips is over (or abandoned): the player is where its trips left them.
static func _arrive_after_level(gs: Node) -> void:
	if gs.level_travel.is_empty():
		return
	gs.office_location = Offices.end_office(str(gs.level_travel.get("start", gs.office_location)), int(gs.level_travel.get("trips", 0)))
	gs.level_travel = {}


## A Dated event that belongs to one office opens the week there: the player is taken to it, at the Balance
## row's hours (0 = free). True when it moved them.
static func arrive_for_event(gs: Node, event: Dictionary) -> bool:
	gs.last_evening_trip = {}
	var office: String = RunEvents.event_office(gs, event)
	if office == Offices.EITHER or office == gs.office_location:
		return false
	var cost := Levers.whole("travel_forced_hours")
	if cost > 0:
		gs.spend_hours(cost)
	# A Mandatory Decision! scene sends the staff to bring the player back the evening before (P15, 2026-11-23, Cameron): no work
	# hours, but the after-hours trip costs XP, all they have up to the Balance cap.
	var scene: Dictionary = RunScenes.decision_scene_of(gs, str(event.get("event_id", "")))
	if not scene.is_empty() and DecisionScenes.is_mandatory(scene):
		var xp_cost := DecisionClash.evening_xp_cost(gs.xp, Levers.whole("evening_travel_xp_cap"))
		gs.last_evening_trip = {"xp": xp_cost, "place": office}
		if xp_cost > 0:
			RunMeta._move_xp(gs, -xp_cost)
	gs.office_location = office
	return true

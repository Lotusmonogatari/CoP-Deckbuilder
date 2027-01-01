class_name RunTrips
extends RefCounted
## Trips abroad on the run (2026-12-24, Cameron). The player leaves only from the Capitol, only on the weekend, with that city's ticket. The
## flight uses up what is left of the weekend: the week settles as it always does, and the player lands on Monday with a whole work week
## there. They fly home on the next weekend, which that flight uses up in the same way. One ticket is a round trip, so nobody is stranded.
## Every function takes `gs`, the GameState autoload; `office_location` holds the city's Zone while the player is there.

const REFUSE_NONE := ""


static func region(region_id: String) -> Dictionary:
	for row: Dictionary in DataDB.regions:
		if str(row.get("region_id", "")) == region_id:
			return row
	return {}


## The regions that can be visited today (Regions tab, Active = Yes), in the order their tickets go on sale (2026-12-24, Cameron).
static func active_regions() -> Array:
	var open := DataDB.regions.filter(func(row: Dictionary) -> bool: return str(row.get("active", "")).strip_edges().to_lower() == "yes")
	open.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return [sold_from(a), str(a["region_id"])] < [sold_from(b), str(b["region_id"])])
	return open


## The background file of the borrowed office in a city abroad: OFFICE_TOKYO, OFFICE_WASHINGTON_DC.
static func office_picture(zone: String) -> String:
	return "OFFICE_" + zone.to_upper().replace(",", "").replace(".", "").replace(" ", "_")


static func is_abroad(gs: Node) -> bool:
	return Offices.is_abroad(gs.office_location)


## The region the player is in now, or {} at home.
static func region_here(gs: Node) -> Dictionary:
	if is_abroad(gs):
		for row: Dictionary in DataDB.regions:
			if str(row.get("zone", "")) == gs.office_location:
				return row
	return {}


## Whether something that belongs to `tag` may come to the player where they are, or bring them to it: at home everything but another
## country's, abroad only that city's own. (A scene at home never fetches the player back from a trip; it waits.)
static func can_reach(gs: Node, tag: Variant) -> bool:
	return Offices.is_here(tag, gs.office_location) if is_abroad(gs) else not Offices.is_abroad(tag)


## The Decision! scenes that can open where the player is.
static func scenes_in_reach(gs: Node) -> Array:
	return RunScenes.scenes(gs).filter(func(scene: Dictionary) -> bool: return can_reach(gs, DecisionScenes.office(scene)))


# --- Tickets ------------------------------------------------------------------------------------------------------------------------

static func ticket_item(region_row: Dictionary) -> Dictionary:
	return DataDB.get_shop_item(str(region_row.get("ticket_item", "")))


static func tickets_held(gs: Node, region_row: Dictionary) -> int:
	return RunInventory.item_count(gs, str(region_row.get("ticket_item", "")))


## The first day this city's tickets are sold, as a day number; -1 when the workbook gives none (sold from the start).
static func sold_from(region_row: Dictionary) -> int:
	var raw: Variant = region_row.get("tickets_from")
	return WeekCalendar.parse_date(str(raw)) if raw != null else -1


static func tickets_on_sale(gs: Node, region_row: Dictionary) -> bool:
	return active_regions().has(region_row) and _today(gs) >= sold_from(region_row)


## Whether the Marketplace sells this item now. A ticket: once its city can be visited. Anything else from abroad (the gift hall's
## gifts) is sold only there. Everything with no Region ID is unaffected.
static func market_sells(gs: Node, item: Dictionary) -> bool:
	if item.get("region_id") == null:
		return RunMusic.on_sale(gs, str(item.get("item_id", "")))
	var row := region(str(item["region_id"]))
	return str(row.get("ticket_item", "")) == str(item.get("item_id", "")) and tickets_on_sale(gs, row)


## What a shop in the city the player is in sells (the gift hall), in the Shop tab's order.
static func goods_here(gs: Node) -> Array:
	var here := region_here(gs)
	if here.is_empty():
		return []
	return DataDB.shop.filter(func(item: Dictionary) -> bool:
		return str(item.get("region_id", "")) == str(here["region_id"]) and str(item.get("item_id", "")) != str(here.get("ticket_item", "")) \
			and RunMusic.on_sale(gs, str(item.get("item_id", ""))))


# --- The way there and back ---------------------------------------------------------------------------------------------------------

## The Monday a flight taken this weekend lands, and the Monday the player is home again, as day numbers.
static func landing_day(gs: Node) -> int:
	return _monday_after(gs, 1)


static func return_day(gs: Node) -> int:
	return _monday_after(gs, 2)


static func _monday_after(gs: Node, weeks: int) -> int:
	return WeekCalendar.today_number({"week": int(gs.calendar["week"]) + weeks, "phase": WeekCalendar.WORK, "hours": 0}, RunCalendar.calendar_config(gs))


## What needs the player at home during the week abroad: {"title", "day"}, the earliest; {} when nothing does. Only a real date counts:
## a dated event (a scene that opens by itself on its date among them) and an Election Day. A follow-up has no date of its own, so it
## waits until the player is home (2026-12-28, Cameron: a campaign visit had stopped the freshman delegation); see `waiting_at_home`.
static func needed_at_home(gs: Node) -> Dictionary:
	var first := _today(gs)
	var last := return_day(gs) - 1
	var found: Array = []
	var laws := RunStance.law_facts(gs)
	for event: Dictionary in EventEngine.upcoming_dated(DataDB.events, first, last - first, gs.dated_events_done):
		var scene := RunScenes.decision_scene_of(gs, str(event.get("event_id", "")))
		if not Offices.is_abroad(RunEvents.event_office(gs, event)) and LawGate.met(event.get("after_law"), laws) \
				and (scene.is_empty() or DecisionScenes.is_mandatory(scene)):
			found.append({"title": str(event.get("title", "")), "day": WeekCalendar.parse_date(str(event.get("on_date", "")))})
	var done: Array = gs.election_results.map(func(r: Dictionary) -> String: return str(r.get("cycle_id", "")))
	var election := ElectionCycle.election_owed(last, DataDB.election_cycles, done)
	if not election.is_empty():
		found.append({"title": Text.say("trip.election_day"), "day": int(election["day"])})
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["day"]) < int(b["day"]))
	return found[0] if not found.is_empty() else {}


## The scenes at home that come due while the player is away, as titles, the earliest first. None is lost: RunScenes.due_dated_event
## holds them back abroad and opens them once the player is home.
static func waiting_at_home(gs: Node) -> Array[String]:
	var out: Array[String] = []
	var laws := RunStance.law_facts(gs)
	for scene: Dictionary in DecisionScenes.due_follow_ups(RunScenes.scenes(gs), gs.decision_log, return_day(gs) - 1, RunCampaign.challenge_outcomes(gs), laws):
		var event := RunScenes.get_event(gs, str(scene.get("event_id", "")))
		if Offices.is_abroad(DecisionScenes.office(scene)) or not LawGate.met(event.get("after_law"), laws) \
				or (DecisionScenes.whip_is_banded(scene) and RunScenes.whip_line(gs, scene).is_empty()):
			continue
		out.append(str(event.get("title", "")))
	return out


## The days of the player's own election campaign that a flight taken now would cost: {"count", "total", "open"}; {} when it costs none.
static func campaign_days_missed(gs: Node) -> Dictionary:
	var cycle := ElectionCycle.cycle_ahead(_today(gs), DataDB.election_cycles)
	if cycle.is_empty() or not bool(cycle["player_runs"]) or not RunCampaign.campaign_locked(gs).is_empty():
		return {}
	var missed := mini(return_day(gs), int(cycle["day"])) - maxi(_today(gs), int(cycle["open"]))
	return {"count": missed, "total": int(cycle["day"]) - int(cycle["open"]), "open": int(cycle["open"])} if missed > 0 else {}


## Why the player cannot fly to `region_id` now, as a sentence; "" when they can.
static func fly_refusal(gs: Node, region_id: String) -> String:
	var row := region(region_id)
	var city := str(row.get("city", ""))
	if not active_regions().has(row):
		return Text.say("trip.refuse_not_yet")
	if is_abroad(gs):
		return Text.say("trip.refuse_abroad")
	if RunLevel.is_in_level(gs):
		return Text.say("travel.refuse_in_level")
	if not tickets_on_sale(gs, row) and tickets_held(gs, row) < 1:
		return Text.say("trip.refuse_not_on_sale", {"date": WeekCalendar.date_label(sold_from(row))})
	if tickets_held(gs, row) < 1:
		return Text.say("trip.refuse_ticket", {"ticket": str(ticket_item(row).get("name", "")), "yen": int(ticket_item(row).get("cost_yen", 0))})
	if not RunCalendar.in_weekend(gs) and not RunCalendar.work_week_is_full(gs):
		return Text.say("trip.refuse_weekday")
	if gs.office_location != Offices.CAPITOL:
		return Text.say("trip.refuse_district", {"city": city})
	if RunCalendar.in_weekend(gs) and RunCalendar.work_hours_left(gs) < Levers.whole("trip_flight_hours"):
		return Text.say("trip.refuse_hours", {"count": Levers.whole("trip_flight_hours")})
	var needed := needed_at_home(gs)
	if not needed.is_empty():
		return Text.say("trip.refuse_needed", {"title": str(needed["title"]), "date": WeekCalendar.date_label(int(needed["day"]))})
	return REFUSE_NONE


## What a flight costs at home, as sentences for the card that asks before it: campaign days, promises that fall due, and optional
## scenes that close before the player is back.
static func warnings(gs: Node) -> Array[String]:
	var out: Array[String] = []
	var cfg := RunCalendar.calendar_config(gs)
	var away := WeekCalendar.pool_hours(WeekCalendar.WORK, cfg) + WeekCalendar.pool_hours(WeekCalendar.WEEKEND, cfg)
	away += RunCalendar.work_hours_left(gs) if RunCalendar.in_weekend(gs) else WeekCalendar.pool_hours(WeekCalendar.WEEKEND, cfg)
	var campaign := campaign_days_missed(gs)
	if not campaign.is_empty():
		out.append(Text.say("trip.campaign_warning", {"count": int(campaign["count"]), "total": int(campaign["total"]),
			"date": WeekCalendar.date_label(int(campaign["open"]))}))
	for promise: Dictionary in gs.promises:
		if not Promises.is_vote(promise) and Promises.hours_left(promise, gs.time_units) < away:
			out.append(Text.say("trip.promise_warning", {"what": RunPromises.promise_what(gs, promise)}))
	for scene: Dictionary in RunScenes.scenes(gs):
		if gs.decision_log.has(str(scene.get("scene_id", ""))) or not DecisionScenes.is_optional(scene) or Offices.is_abroad(DecisionScenes.office(scene)):
			continue
		var span: Array = DecisionScenes.window(scene, gs.decision_log)
		if int(span[0]) >= 0 and int(span[1]) >= _today(gs) and int(span[1]) < return_day(gs):
			out.append(Text.say("trip.scene_warning", {"title": str(RunScenes.get_event(gs, str(scene.get("event_id", ""))).get("title", "")),
				"date": WeekCalendar.date_label(int(span[1]))}))
	return out


## What a flight does not cost, for the same card: the scenes that wait for the player, and a donor's test whose clock stops.
static func notes(gs: Node) -> Array[String]:
	var out: Array[String] = []
	for title: String in waiting_at_home(gs):
		out.append(Text.say("trip.waits_line", {"title": title}))
	for challenge: Dictionary in gs.campaign_challenges:
		if CampaignMoments.verdict(challenge, _today(gs)).is_empty():
			var scene := DecisionScenes.find(RunScenes.scenes(gs), str(challenge.get("scene_id", "")))
			out.append(Text.say("trip.challenge_line", {"title": str(RunScenes.get_event(gs, str(scene.get("event_id", ""))).get("title", ""))}))
	return out


## Flies to `region_id`: the ticket is handed over, the week settles, and the player lands on Monday. From the first landing on, the
## bars that city feeds pay. Returns what GameState.go_home returns, with "trip" (the words for the new week's report); {} when it is refused.
static func fly_out(gs: Node, region_id: String) -> Dictionary:
	if not fly_refusal(gs, region_id).is_empty():
		return {}
	var row := region(region_id)
	RunInventory._take_item(gs, str(row["ticket_item"]))
	# A donor's test ("three calls in two weeks") cannot be worked on abroad, so its clock stands still until the player is home.
	for i in gs.campaign_challenges.size():
		gs.campaign_challenges[i] = CampaignMoments.paused(gs.campaign_challenges[i], _today(gs), return_day(gs))
	var result: Dictionary = gs.go_home()
	gs.office_location = Offices.normalize(row["zone"])
	var lines: Array[String] = [Text.say("trip.landed", {"city": str(row["city"]), "date": WeekCalendar.date_label(_today(gs))})]
	for bar_id: String in RunBars.visit_region(gs, region_id):
		lines.append(Text.say("trip.bar_opened", {"bar": str(AlignmentBars.find(DataDB.bars, bar_id).get("name", ""))}))
	result["trip"] = lines
	return result


## The scene that still waits for the player in this city before the flight home: {"title", "day"}, the earliest; {} when none does.
static func waiting_here(gs: Node) -> Dictionary:
	if not is_abroad(gs) or RunCalendar.in_weekend(gs):
		return {}
	for entry: Dictionary in DecisionClash.mandatory_ahead(scenes_in_reach(gs), gs.decision_log, _today(gs)):
		if DecisionClash.hours_until_day(gs.calendar, RunCalendar.calendar_config(gs), int(entry["day"])) > 0:
			return {"title": str(RunScenes.get_event(gs, str((entry["scene"] as Dictionary).get("event_id", ""))).get("title", "")), "day": int(entry["day"])}
	return {}


## Lets the hours pass until the scene of waiting_here, which then opens as any due scene does.
static func go_on_to_waiting(gs: Node) -> void:
	var waiting := waiting_here(gs)
	if not waiting.is_empty():
		gs.spend_hours(DecisionClash.hours_until_day(gs.calendar, RunCalendar.calendar_config(gs), int(waiting["day"])))


## Why the player cannot fly home now; "" when they can. Only a level in progress stops them, so the way home is always open.
static func home_refusal(gs: Node) -> String:
	return Text.say("travel.refuse_in_level") if RunLevel.is_in_level(gs) else REFUSE_NONE


## Flies home: whatever is left of the week and its weekend passes, the week settles, and it is Monday at the Capitol. {} when refused.
static func fly_home(gs: Node) -> Dictionary:
	if not is_abroad(gs) or not home_refusal(gs).is_empty():
		return {}
	var result: Dictionary = gs.go_home()
	gs.office_location = Offices.CAPITOL
	var lines: Array[String] = [Text.say("trip.home")]
	result["trip"] = lines
	return result


static func _today(gs: Node) -> int:
	return WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))

class_name RunOuting
extends RefCounted
## An outing on the run (2026-12-26): what the stands and the drive share. Whether the player may go today, the sky, who may come along, what fits in
## the box, who turns up, what they make of a gift, and what it all earns when the player packs up. An `outing` is a plain Dictionary the game screen
## carries while it runs; nothing reaches the run until settle(), except the hours (charged on leaving) and the gifts handed out.
## The rules are StreetWeather, StreetGifts and StreetSpeech; the rows are the Drive Areas, Drive Sites, Times of Day and Weather tabs.

const STAND := "stand"
const DRIVE := "drive"
const ROLE_ORGANIZER := "Campaign Organizer"
const ROLE_FUNDRAISER := "Campaign Fundraiser"
const ROLE_ANNOUNCER := "Campaign Van Announcer"


static func time_row(time_id: String) -> Dictionary:
	for row: Dictionary in DataDB.times_of_day:
		if str(row.get("time_id", "")) == time_id:
			return row
	return {}


static func today(gs: Node) -> int:
	return RunCampaign.campaign_today(gs)


## Why an outing of `kind` cannot start today, or "". One stand a day all year, and one drive a day during the campaign.
static func refusal(gs: Node, kind: String, hours: int = 0) -> String:
	if RunLevel.is_in_level(gs):
		return Text.say("campaign.reason.in_level")
	if not RunCampaign.campaign_office_open(gs):
		return Text.say("campaign.reason.office_closed")
	if not RunCampaign.campaign_locked(gs).is_empty():
		return Text.say("campaign.reason.not_running")
	if int(gs.street.get("last_" + kind, -1)) == today(gs):
		return Text.say("street.reason.done_stand") if kind == STAND else Text.say("street.reason.done_drive")
	if hours > RunCalendar.work_hours_left(gs):
		return Text.say("street.reason.hours", {"hours": hours})
	return ""


# --- The sky ----------------------------------------------------------------------------------------------------------------------------

## The weather at one hour of a day (today by default).
static func weather(gs: Node, time_id: String, day: int = -1) -> Dictionary:
	var on := day if day >= 0 else today(gs)
	var month := int(WeekCalendar.civil_from_days(on)[1])
	return StreetWeather.at_time(StreetWeather.of_day(on, month, gs.run_seed, DataDB.weather_seasons, DataDB.weather_effects), time_id, month, DataDB.weather_effects)


static func sheltered(site: Dictionary) -> bool:
	return str(site.get("shelter", "")) == "Sheltered"


## How full a site is at an hour, in percent: 100 at its best times, less at others, changed by the weather. 0 is closed.
static func crowd_percent(gs: Node, site: Dictionary, time_id: String) -> int:
	var at_best := (site.get("best_times", []) as Array).has(str(time_row(time_id).get("name", "")))
	var sky := StreetWeather.crowd_percent(weather(gs, time_id), sheltered(site))
	return roundi(sky * (1.0 if at_best else Levers.num("street_offpeak_percent") / 100.0))


# --- Who comes along --------------------------------------------------------------------------------------------------------------------

## The campaign staff on the team, best rank first: [{member, row, lent}].
static func team(gs: Node) -> Array:
	var out: Array = []
	for member: Dictionary in gs.campaign_staff_hired:
		out.append({"member": member, "row": RunCampaign._campaign_row(gs, str(member.get("staff_id", ""))), "lent": CampaignStaff.is_lent(member, today(gs))})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["member"].get("tier", 0)) > int(b["member"].get("tier", 0)))
	return out


## Why a member cannot come at an hour, or "".
static func staff_refusal(entry: Dictionary, time_id: String) -> String:
	if bool(entry["lent"]):
		return Text.say("street.staff.lent")
	var least: Variant = time_row(time_id).get("staff_tier")
	if least == null:
		return Text.say("street.staff.alone")
	return "" if int(entry["member"].get("tier", 0)) >= int(least) else Text.say("street.staff.tier", {"tier": int(least)})


## Those who come at an hour: at most one of each role, the highest rank first. Returns their staff IDs.
static func staff_for(gs: Node, time_id: String) -> Array[String]:
	var ids: Array[String] = []
	var roles: Array = []
	for entry: Dictionary in team(gs):
		var role := str(entry["row"].get("role", ""))
		if staff_refusal(entry, time_id).is_empty() and not roles.has(role):
			roles.append(role)
			ids.append(str(entry["member"]["staff_id"]))
	return ids


## The best rank of a role on the team and not lent out (or only among `ids` when given): -1 for nobody.
static func role_tier(gs: Node, role: String, ids: Variant = null) -> int:
	var best := -1
	for entry: Dictionary in team(gs):
		if str(entry["row"].get("role", "")) == role and not bool(entry["lent"]) and (ids == null or (ids as Array).has(str(entry["member"]["staff_id"]))):
			best = maxi(best, int(entry["member"].get("tier", 0)))
	return best


# --- The box ----------------------------------------------------------------------------------------------------------------------------

## Tissues, posters and Hand Warmers: the things the campaign fund buys.
static func supplies() -> Array:
	return DataDB.shop.filter(func(i: Dictionary) -> bool: return not str(i.get("street_use") if i.get("street_use") != null else "").is_empty())


static func supply_refusal(gs: Node, item: Dictionary) -> String:
	if RunInventory.item_count(gs, str(item["item_id"])) + int(item.get("pack_size", 1)) > Items.stack_cap(item):
		return Text.say("street.reason.full")
	return Text.say("campaign.reason.no_fund") if gs.campaign_fund < int(item.get("campaign_price", 0)) else ""


static func buy_supply(gs: Node, item_id: String) -> String:
	var item := DataDB.get_shop_item(item_id)
	var why := supply_refusal(gs, item)
	if why.is_empty():
		gs.campaign_fund -= int(item["campaign_price"])
		RunInventory.add_item(gs, item_id, int(item["pack_size"]))
	return why


## Every item that can go in the box and that the player holds: supplies first, then gifts.
static func packable(gs: Node) -> Array:
	return (supplies() + DataDB.shop.filter(func(i: Dictionary) -> bool: return StreetGifts.is_gift(i))).filter(
		func(i: Dictionary) -> bool: return RunInventory.item_count(gs, str(i["item_id"])) > 0)


static func load_limits(gs: Node) -> Dictionary:
	return StreetGifts.load_limits(gs.campaign_van_tier, role_tier(gs, ROLE_FUNDRAISER))


## How many more of an item fit.
static func room_for(gs: Node, item_id: String, box: Dictionary) -> int:
	var items := {}
	for id: String in box.keys():
		items[id] = DataDB.get_shop_item(id)
	return StreetGifts.room_for(DataDB.get_shop_item(item_id), box, load_limits(gs), RunInventory.item_count(gs, item_id), items)


## The box the player last packed, as far as it can still be filled; the first time, the supplies that fit.
static func last_box(gs: Node) -> Dictionary:
	var box := {}
	var wanted: Dictionary = gs.street.get("box", {})
	for item: Dictionary in packable(gs):
		var id := str(item["item_id"])
		var want := int(wanted.get(id, 0)) if gs.street.has("box") else (99 if not StreetGifts.is_gift(item) else 0)
		var count := mini(want, room_for(gs, id, box))
		if count > 0:
			box[id] = count
	return box


# --- Who turns up -----------------------------------------------------------------------------------------------------------------------

## The organization a visitor speaks for: the first one their Reward names.
static func org_of(visitor: Dictionary) -> String:
	for entry: Variant in (visitor.get("reward", []) as Array if visitor.get("reward") is Array else []):
		var target := str((entry as Dictionary).get("target", ""))
		if not DataDB.get_booster(target).is_empty():
			return target
	return ""


## The suit an organization prefers (the Segment Map), or "".
static func suit_of_org(org_id: String) -> String:
	for row: Dictionary in DataDB.segment_map:
		if (row.get("organizations", []) as Array).has(org_id):
			return str(row.get("suit", ""))
	return ""


static func kin_of(suit: String) -> String:
	for row: Dictionary in DataDB.suits:
		if str(row.get("element", "")) == suit:
			return str(row.get("kin_suit", ""))
	return ""


## The organizations the player can recognize in an area: those met there before, and those the Campaign Organizer knows of (more with rank).
static func known_orgs(gs: Node, area_id: String) -> Array:
	var known: Array = ((gs.street.get("met", {}) as Dictionary).get(area_id, []) as Array).duplicate()
	var tier := role_tier(gs, ROLE_ORGANIZER)
	var counts := {}
	for id: String in RunStreet.area(area_id).get("pool", []):
		var org := org_of(DataDB.get_visitor(id))
		counts[org] = int(counts.get(org, 0)) + 1
	var orgs := counts.keys()
	orgs.sort_custom(func(a: String, b: String) -> bool: return a < b if counts[a] == counts[b] else counts[a] > counts[b])
	var told := orgs.size() if tier >= 2 else (0 if tier < 0 else (tier + 1) * Levers.whole("street_organizer_orgs_per_rank"))
	for org: String in orgs.slice(0, told):
		if not known.has(org):
			known.append(org)
	return known


static func _person(id: String, name: String, title: String, org: String, known: bool) -> Dictionary:
	var suit := suit_of_org(org)
	return {"id": id, "name": name, "title": title, "org": org, "suit": suit, "kin": kin_of(suit), "known": known or org.is_empty()}


## `count` people for a site, nobody in `seen`: half of them (rounded up) its Regulars, one in a few a passer-by with no organization, the rest from the
## area's pool. The same outing always meets the same people.
static func people_for(gs: Node, area_id: String, site: Dictionary, count: int, rng: RandomNumberGenerator, seen: Array, all_known: bool = false) -> Array:
	var known := known_orgs(gs, area_id)
	var regulars: Array = []
	var others: Array = []
	for id: String in RunStreet.area(area_id).get("pool", []):
		if seen.has(id):
			continue
		var visitor := DataDB.get_visitor(id)
		var org := org_of(visitor)
		var person := _person(id, str(visitor.get("name_en", "")), str(visitor.get("title", "")), org, all_known or known.has(org))
		(regulars if (site.get("regulars", []) as Array).has(org) else others).append(person)
	var walkers: Array = AreaCharacters.pool_present(DataDB.area_characters, {"venue_id": "", "zone": "District"}, RunVenues.weekday_today(gs), gs.current_month()) \
		.filter(func(c: Dictionary) -> bool: return not seen.has(str(c["character_id"])) and DataDB.visitors.all(func(v: Dictionary) -> bool: return str(v["visitor_id"]) != str(c["character_id"]))) \
		.map(func(c: Dictionary) -> Dictionary: return _person(str(c["character_id"]), str(c.get("name", "")), str(c.get("title", "")), "", true))
	for pool: Array in [regulars, others, walkers]:
		_shuffle(pool, rng)
	var out: Array = []
	for i in count:
		var from: Array = regulars if out.size() * 2 < count else (walkers if rng.randf() * 100.0 < Levers.num("street_walker_percent") else others)
		for pool: Array in [from, others, regulars, walkers]:
			if not pool.is_empty():
				out.append(pool.pop_back())
				break
	_shuffle(out, rng)
	return out


static func _shuffle(pile: Array, rng: RandomNumberGenerator) -> void:
	for i in range(pile.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var kept: Variant = pile[i]
		pile[i] = pile[j]
		pile[j] = kept


# --- One outing -------------------------------------------------------------------------------------------------------------------------

## Leaves the office: the day's outing is used and the hours are charged. `outing` carries what the game needs and collects what happens.
static func begin(gs: Node, kind: String, area_id: String, time_id: String, hours: int, staff: Array[String], box: Dictionary) -> Dictionary:
	var day := today(gs)
	var sky := weather(gs, time_id)
	gs.street["last_" + kind] = day
	gs.street["box"] = box.duplicate()
	var crate := {}
	for id: String in box.keys():
		if int(box[id]) > 0:
			crate[id] = int(box[id])
	var out := {"kind": kind, "area": area_id, "time": time_id, "weather": sky, "staff": staff, "box": crate, "standing": {}, "gifts": [], "met": [], "heard": 0,
		"warmth": 0, "seed": absi(("%d|%s|%d|%s|%s" % [gs.run_seed, kind, day, area_id, time_id]).hash()), "asked": (gs.street.get("asked", []) as Array).duplicate()}
	gs.spend_hours(hours)
	return out


## What a person would make of an item from the box: {reaction, warmth}.
static func reaction(gs: Node, outing: Dictionary, person: Dictionary, item_id: String, at_sheltered: bool) -> Dictionary:
	var item := DataDB.get_shop_item(item_id)
	var org := str(person["org"])
	var tastes := {}
	for row: Dictionary in DataDB.organization_tastes:
		if str(row.get("booster_id", "")) == org:
			tastes = row
	var had := ((gs.street.get("gifts", {}) as Dictionary).get(str(outing["area"]), []) as Array).has(item_id)
	var standing := int(gs.booster_standing.get(org, 50)) if not org.is_empty() else -1
	var word := StreetGifts.reaction(item, tastes, standing, had)
	return {"reaction": word, "warmth": StreetGifts.warmth(item, word, outing["weather"], at_sheltered)}


## Hands an item over: it leaves the box and the player's inventory, and a liked or disliked one moves the person's organizations by their own Reward or
## Penalty (kept until settle(), and never more than the cap for any one of them). Returns {reaction, warmth, standing: {org: moved}}.
static func hand_over(gs: Node, outing: Dictionary, person: Dictionary, item_id: String, at_sheltered: bool) -> Dictionary:
	var out := reaction(gs, outing, person, item_id, at_sheltered)
	out["standing"] = {}
	outing["box"][item_id] = int(outing["box"].get(item_id, 0)) - 1
	if int(outing["box"][item_id]) <= 0:
		outing["box"].erase(item_id)
	RunInventory._take_item(gs, item_id)
	var item := DataDB.get_shop_item(item_id)
	var visitor := DataDB.get_visitor(str(person["id"])) if not str(person["org"]).is_empty() else {}
	if out["reaction"] != StreetGifts.FINE and not visitor.is_empty():
		var dear := StreetGifts.is_gift(item) and int(item.get("cost_yen") if item.get("cost_yen") != null else 0) >= Levers.whole("street_dear_gift_yen")
		var entries: Variant = visitor.get("reward" if out["reaction"] == StreetGifts.LIKED else "penalty")
		for entry: Variant in (entries as Array if entries is Array else []):
			_move_org(gs, outing, out["standing"], entry, dear and out["reaction"] == StreetGifts.LIKED)
	(outing["gifts"] as Array).append({"person": person, "item": item_id, "reaction": out["reaction"], "warmth": out["warmth"], "standing": out["standing"]})
	return out


static func _move_org(gs: Node, outing: Dictionary, moved: Dictionary, entry: Dictionary, top_of_range: bool) -> void:
	var org := str(entry.get("target", ""))
	if DataDB.get_booster(org).is_empty():
		return
	var delta: Variant = entry.get("delta")
	var amount := int((delta as Dictionary)["max"]) if top_of_range and delta is Dictionary and (delta as Dictionary).has("max") else RunStance._resolve_delta(gs, delta)
	var cap := Levers.whole("street_standing_cap")
	var before := int(outing["standing"].get(org, 0))
	var after := clampi(before + amount, -cap, cap)
	if after != before:
		outing["standing"][org] = after
		moved[org] = after - before


## A question for a person: one their organization asks, or a general one for a passer-by; nothing asked lately.
static func question_for(outing: Dictionary, person: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var org := str(person["org"])
	var fresh: Array = []
	for ids: Array in [_question_ids(org), _question_ids("")]:
		if fresh.is_empty():
			fresh = ids.filter(func(id: String) -> bool: return not (outing["asked"] as Array).has(id))
	if fresh.is_empty():
		fresh = _question_ids("")
	var picked := str(fresh[rng.randi_range(0, fresh.size() - 1)])
	(outing["asked"] as Array).append(picked)
	return street_question(picked)


static func _question_ids(org: String) -> Array:
	return DataDB.street_questions.filter(func(r: Dictionary) -> bool: return str(r.get("organization") if r.get("organization") != null else "") == org) \
		.map(func(r: Dictionary) -> String: return str(r["question_id"]))


## A question's own row, wherever it stands in the workbook.
static func street_question(question_id: String) -> Dictionary:
	for pool: Variant in DataDB.questions.values():
		for row: Dictionary in (pool as Array):
			if str(row.get("id", "")) == question_id:
				return row
	return {}


## The player packs up: Warmth becomes Area Warmth, the standings and the awareness land, and the area remembers its gifts and its people. Returns the
## record the end screen tells: the outing with {area_moved, area_band, area_band_before, awareness, stored}.
static func settle(gs: Node, outing: Dictionary, cause: String) -> Dictionary:
	var area_id := str(outing["area"])
	var record := outing.duplicate(true)
	var warmth := int(outing["warmth"])
	var before := AreaWarmth.band(RunStreet.warmth(gs, area_id))
	var campaigning := RunStreet.campaigning(gs)
	var gain := clampf(warmth / Levers.num("street_area_gain_divisor"), Levers.num("street_area_gain_min"), Levers.num("street_area_gain_max"))
	if not campaigning:
		gain = Levers.num("street_offseason_warmth") if warmth > 0 else 0.0
	record["area_moved"] = RunStreet.warm(gs, area_id, gain, cause)
	record["area_band_before"] = before
	record["area_band"] = AreaWarmth.band(RunStreet.warmth(gs, area_id))
	record["stored"] = not campaigning
	for org: String in (outing["standing"] as Dictionary).keys():
		RunMeta._under_cause(gs, Text.say("record.cause_campaign"), func() -> void: RunMeta._apply_booster_delta(gs, org, int(outing["standing"][org])))
	record["awareness"] = clampi(int(outing["heard"]) / maxi(1, Levers.whole("street_heard_per_awareness")), 0, Levers.whole("street_awareness_max"))
	if int(record["awareness"]) > 0:
		RunAwareness.apply_delta(gs, "district", int(record["awareness"]))
	_remember(gs, "met", area_id, outing["met"])
	_remember(gs, "gifts", area_id, (outing["gifts"] as Array).map(func(g: Dictionary) -> String: return str(g["item"])).filter(
		func(id: String) -> bool: return StreetGifts.is_gift(DataDB.get_shop_item(id))))
	var asked: Array = outing["asked"]
	gs.street["asked"] = asked.slice(maxi(0, asked.size() - Levers.whole("street_questions_remembered")))
	return record


static func _remember(gs: Node, key: String, area_id: String, values: Array) -> void:
	if not gs.street.has(key):
		gs.street[key] = {}
	var kept: Array = (gs.street[key] as Dictionary).get(area_id, [])
	for value: Variant in values:
		if not kept.has(value) and not str(value).is_empty():
			kept.append(value)
	gs.street[key][area_id] = kept

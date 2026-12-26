class_name RunPledges
extends RefCounted
## The campaign's pledges on the run (2026-12-26, Cameron). When a campaign opens, the pledges of the last one are judged and the party names a bill;
## the player places it in an area and may add two more. `gs.street` keeps {pledges: [{bill_id, by, cycle, area, warmth, status}], judged: {cycle, kept,
## broken}}. The rules are Pledges.


static func all(gs: Node) -> Array:
	if not gs.street.has("pledges"):
		gs.street["pledges"] = []
	return gs.street["pledges"]


static func in_force(gs: Node) -> Array:
	return StatuteBook.in_force(gs.statute_book).map(func(law: Dictionary) -> String: return str(law["bill_id"]))


## The campaign opens (once a cycle, from RunStreet.open_cycle): judges the old pledges, then writes down the one the party names. Returns the Momentum
## the old ones start this campaign with.
static func open_cycle(gs: Node, cycle_id: String) -> int:
	var verdict := judge(gs, cycle_id)
	var bill := Pledges.party_pick(choices(gs), DataDB.floor_votes, RunParties.own_party_id(gs))
	if not bill.is_empty():
		all(gs).append({"bill_id": bill, "by": Pledges.BY_PARTY, "cycle": cycle_id, "area": "", "warmth": 0, "status": Pledges.OPEN})
	gs.street["pledges_told"] = false
	return Pledges.momentum((verdict[Pledges.KEPT] as Array).size(), (verdict[Pledges.BROKEN] as Array).size())


static func judge(gs: Node, cycle_id: String) -> Dictionary:
	var verdict := Pledges.judge(all(gs), in_force(gs))
	gs.street["judged"] = {"cycle": cycle_id, Pledges.KEPT: verdict[Pledges.KEPT], Pledges.BROKEN: verdict[Pledges.BROKEN]}
	return verdict


## This campaign's pledges.
static func now(gs: Node) -> Array:
	var cycle := str(gs.street.get("cycle", ""))
	return all(gs).filter(func(p: Dictionary) -> bool: return str(p["cycle"]) == cycle)


static func still_open(gs: Node) -> Array:
	return all(gs).filter(func(p: Dictionary) -> bool: return str(p["status"]) == Pledges.OPEN)


static func is_pledged(gs: Node, bill_id: String) -> bool:
	return still_open(gs).any(func(p: Dictionary) -> bool: return str(p["bill_id"]) == bill_id)


## The bills that can still be pledged: every bill the player could finish, less the ones pledged already.
static func choices(gs: Node) -> Array:
	return RunLastCall.bills(gs).filter(func(b: Dictionary) -> bool: return not is_pledged(gs, str(b["bill_id"])))


## Pledges the player may still add in this campaign.
static func left(gs: Node) -> int:
	if not RunStreet.campaigning(gs):
		return 0
	RunStreet._ready_for_today(gs)
	var own := now(gs).filter(func(p: Dictionary) -> bool: return str(p["by"]) == Pledges.BY_PLAYER).size()
	return Levers.whole("pledges_by_player") - own


## The party's pledge while it has no area yet, or {}.
static func unplaced(gs: Node) -> Dictionary:
	for pledge: Dictionary in now(gs):
		if str(pledge["area"]).is_empty():
			return pledge
	return {}


## The warmth a pledge on this bill would give an area now.
static func warmth_of(gs: Node, bill_id: String) -> int:
	for bill: Dictionary in RunLastCall.bills(gs):
		if str(bill["bill_id"]) == bill_id:
			return Pledges.warmth(int(bill["rooms"]))
	return 0


## Announces a pledge in an area: the party's, when `bill_id` is the one waiting for its area, or a new one of the player's. Returns the warmth given
## (0 when it cannot be made).
static func announce(gs: Node, bill_id: String, area_id: String) -> int:
	if RunStreet.area(area_id).is_empty() or not RunStreet.campaigning(gs):
		return 0
	RunStreet._ready_for_today(gs)
	var pledge := unplaced(gs)
	var worth := warmth_of(gs, bill_id)
	if str(pledge.get("bill_id", "")) != bill_id:
		if left(gs) <= 0 or is_pledged(gs, bill_id) or worth <= 0:
			return 0
		pledge = {"bill_id": bill_id, "by": Pledges.BY_PLAYER, "cycle": str(gs.street["cycle"]), "area": "", "warmth": 0, "status": Pledges.OPEN}
		all(gs).append(pledge)
	pledge["area"] = area_id
	pledge["warmth"] = worth
	RunStreet.warm(gs, area_id, worth, RunStreet.CAUSE_PLEDGE)
	return worth


## The verdict to tell at the start of a campaign, once: {kept, broken, party_bill}; {} when it has been told or there is nothing to tell.
static func take_news(gs: Node) -> Dictionary:
	if not RunStreet.campaigning(gs):
		return {}
	RunStreet._ready_for_today(gs)
	if bool(gs.street.get("pledges_told", true)):
		return {}
	gs.street["pledges_told"] = true
	var judged: Dictionary = gs.street.get("judged", {})
	var party := unplaced(gs)
	var news := {"kept": judged.get(Pledges.KEPT, []), "broken": judged.get(Pledges.BROKEN, []), "party_bill": str(party.get("bill_id", ""))}
	return news if not (news["kept"].is_empty() and news["broken"].is_empty() and str(news["party_bill"]).is_empty() and choices(gs).is_empty()) else {}

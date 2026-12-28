class_name RunCapital
extends RefCounted
## What Political Capital (XP) buys on the run, and how it fades: holds, trims, rush and rescue purchases, the monthly cap call, credibility, and the week-end fade of the meters.
## Moved out of GameState.gd on 2026-12-23 (core step of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Every function takes `gs`, the GameState autoload, which still owns the run's fields and the saved-field list.


## A Political Capital price on the current difficulty.
static func pc_price(gs: Node, base: int) -> int:
	return PcDecay.scaled_price(base, gs.difficulty)


## The calendar month as a key ("2018-11"): a monthly awareness effect pays once per key.
static func _month_key(gs: Node) -> String:
	var date := WeekCalendar.civil_from_days(RunCampaign.campaign_today(gs))
	return "%04d-%02d" % [int(date[0]), int(date[1])]


## The petition's own price: its base plus Cost Step XP for every petition already bought, on the difficulty's item price.
static func _sync_petition_price(gs: Node) -> void:
	for i in mini(DataDB.shop.size(), DataDB.shop_base.size()):
		var row: Dictionary = DataDB.shop[i]
		var original: Dictionary = DataDB.shop_base[i]
		if original.get("funds_cap_increase") == null or original.get("cost_xp") == null:
			continue
		var step := int(original.get("cost_step_xp", 0)) if original.get("cost_step_xp") != null else 0
		var percent := Difficulty.number(DataDB.balance_base, gs.difficulty, "item_price_percent", 100.0)
		row["cost_xp"] = Difficulty.scale(int(original["cost_xp"]) + step * gs.funds_cap_petitions, percent)


## How much of a meter would fade at this week's end if nothing were held.
static func meter_fade(gs: Node, name: String) -> int:
	match name:
		"Party support":
			return PcDecay.party_support_loss(int(gs.meta.get("Party support", 0)))
		"District awareness":
			return PcDecay.awareness_loss(int(gs.awareness.get("district", 0)), Levers.whole("awareness_start_district"))
		"National awareness":
			return PcDecay.awareness_loss(int(gs.awareness.get("national", 0)), Levers.whole("awareness_start_national"))
	var now := int(gs.meta.get(name, 0))
	for variable: Dictionary in DataDB.sanban:
		if str(variable.get("name_en", "")) == name and variable.get("decay_percent") != null:
			var scale := maxf(0.0, Levers.num("week_decay_multiplier"))
			return maxi(0, now - BoosterStanding.decayed_percent(now, RunMeta._meta_start(gs, name), float(variable["decay_percent"]) * scale))
	return 0


## How much of an organization's standing would fade at this week's end if nothing were held (its own decay, not neglect).
static func org_fade(gs: Node, booster_id: String) -> int:
	var booster := DataDB.get_booster(booster_id)
	var default_start := int(DataDB.booster_standing.get("start", 30))
	var own_start: Variant = booster.get("starting_standing")
	var own_percent: Variant = booster.get("decay_percent")
	var percent := float(DataDB.booster_standing.get("decay_percent", 0)) if own_percent == null else float(own_percent)
	var now := int(gs.booster_standing.get(booster_id, 0))
	return maxi(0, now - BoosterStanding.decayed_percent(now, default_start if own_start == null else int(own_start), percent * maxf(0.0, Levers.num("week_decay_multiplier"))))


static func hold_price_of(gs: Node, key: String) -> int:
	var organization := key.begins_with("org:")
	var base := Levers.whole("keep_in_touch_xp") if organization else Levers.whole("decay_hold_xp")
	var step := Levers.whole("keep_in_touch_step_xp") if organization else Levers.whole("decay_hold_step_xp")
	return pc_price(gs, PcDecay.hold_price(base, step, int(gs.hold_streaks.get(key, 0))))


## Why a hold cannot be bought now, or "".
static func hold_refusal(gs: Node, key: String) -> String:
	if gs.decay_holds.has(key):
		return Text.say("upkeep.refuse_held")
	var fading := org_fade(gs, key.substr(4)) if key.begins_with("org:") else meter_fade(gs, key.substr(6))
	if fading <= 0:
		return Text.say("upkeep.refuse_not_fading")
	if gs.xp < hold_price_of(gs, key):
		return Text.say("upkeep.refuse_pc")
	return ""


## Buys a hold against this week's end: "" when done, else why not.
static func buy_hold(gs: Node, key: String) -> String:
	var why := hold_refusal(gs, key)
	if not why.is_empty():
		return why
	RunMeta._move_xp(gs, -hold_price_of(gs, key))
	gs.decay_holds.append(key)
	return ""


## What will fade from the Political Capital at this week's end.
static func pc_fade_preview(gs: Node) -> int:
	return PcDecay.xp_loss(gs.xp)


## True from Wednesday on (and at the weekend): the Office tells the player what will fade.
static func pc_fade_visible(gs: Node) -> bool:
	return RunCalendar.in_weekend(gs) or RunVenues.weekday_today(gs) >= 3


## Political Capital, Party support and the awareness meters fade (holds respected), the holds are spent and their streaks counted.
## Returns lines for the new-week report.
static func _apply_pc_and_meter_decay(gs: Node) -> Array[String]:
	var lines: Array[String] = []
	var lost := PcDecay.xp_loss(gs.xp)
	if lost > 0:
		RunMeta._move_xp(gs, -lost)
		lines.append(Text.say("pc.fade_report", {"count": lost}))
	var loss := 0 if gs.decay_holds.has("meter:Party support") else PcDecay.party_support_loss(int(gs.meta.get("Party support", 0)))
	if loss > 0:
		gs._links_suspended = true
		RunMeta._under_cause(gs, Text.say("record.cause_decay"), func() -> void: RunMeta._apply_meta_reward(gs, "Party support", -loss))
		gs._links_suspended = false
		lines.append(Text.say("decay.week_meter", {"name": "Party support", "count": loss}))
	for pair: Array in [["District awareness", "district", Text.say("awareness.district")], ["National awareness", "national", Text.say("awareness.national")]]:
		if gs.decay_holds.has("meter:" + str(pair[0])):
			continue
		var fade := meter_fade(gs, str(pair[0]))
		if fade > 0:
			RunAwareness.apply_delta(gs, str(pair[1]), -fade)
			lines.append(Text.say("decay.week_meter", {"name": str(pair[2]), "count": fade}))
	gs.hold_streaks = PcDecay.next_streaks(gs.hold_streaks, gs.decay_holds)
	gs.decay_holds = []
	return lines


static func trim_price(gs: Node) -> int:
	return pc_price(gs, Levers.whole("trim_deck_xp") + Levers.whole("trim_deck_step_xp") * gs.trims_done)


## Why a card cannot be trimmed from the deck now, or "".
static func trim_refusal(gs: Node, card_id: String) -> String:
	if not gs.deck.has(card_id) or RunInventory.deck_size(gs) - 1 < Levers.whole("trim_deck_min_size"):
		return Text.say("trim.refuse_min", {"min": Levers.whole("trim_deck_min_size")})
	if gs.xp < trim_price(gs):
		return Text.say("trim.refuse_pc")
	return ""


## Removes one card from the deck for the rest of the run (and from the cards owned, so it cannot be put back); the deck loses one slot too, so it stays
## legal. "" when done, else why not.
static func trim_deck(gs: Node, card_id: String) -> String:
	var why := trim_refusal(gs, card_id)
	if not why.is_empty():
		return why
	RunMeta._move_xp(gs, -trim_price(gs))
	gs.deck.erase(card_id)
	gs.owned_cards.erase(card_id)
	gs.deck_size_bonus -= 1
	gs.trims_done += 1
	return ""


static func rush_price(gs: Node) -> int:
	return pc_price(gs, Levers.whole("rush_request_xp"))


## Why a rushed reading cannot be asked for: already today, or not enough Political Capital.
static func rush_refusal(gs: Node) -> String:
	if gs.rush_day == RunVenues.venue_today(gs):
		return Text.say("venue.rush_refuse_used")
	if gs.xp < rush_price(gs):
		return Text.say("venue.rush_refuse_pc")
	return ""


## Each segment with what it is made of and how it stands: [{segment_id, name, suit, orgs (names), plays, favorability, debit}] in the Segment Map's order.
static func segment_rows(gs: Node) -> Array:
	var out: Array = []
	var week := int(gs.calendar.get("week", 0))
	for row: Dictionary in DataDB.segment_map:
		var id := str(row.get("segment_id", ""))
		var standings: Array = []
		var names: Array[String] = []
		for org: Variant in row.get("organizations", []):
			standings.append(int(gs.booster_standing.get(str(org), 0)))
			names.append(str(DataDB.get_booster(str(org)).get("name_en", org)))
		var suit := str(row.get("suit", ""))
		var plays := Segments.plays_in_window(gs.suit_plays, week, Levers.whole("segment_suit_use_weeks"), suit)
		var debit := int(gs.segment_debits.get(id, 0))
		out.append({"segment_id": id, "name": str(DataDB.get_segment(id).get("name_en", id)), "suit": suit, "orgs": names, "org_ids": row.get("organizations", []), "plays": plays,
			"favorability": Segments.favorability(Segments.average_standing(standings), plays, debit), "debit": debit})
	return out


## The player's credibility: the average of the five favorabilities.
static func credibility_now(gs: Node) -> int:
	return Segments.credibility(segment_rows(gs).map(func(r: Dictionary) -> int: return int(r["favorability"])))


## Why `amount` of credibility cannot be spent, or "": it is more than there is, or nothing.
static func credibility_refusal(gs: Node, amount: int) -> String:
	return "" if Segments.can_spend(credibility_now(gs), amount) else Text.say("credibility.refuse")


## Spends credibility: the amount is added to every segment's debit, so credibility falls by that amount. "" when done, else why not.
static func spend_credibility(gs: Node, amount: int) -> String:
	var why := credibility_refusal(gs, amount)
	if not why.is_empty():
		return why
	for row: Dictionary in DataDB.segment_map:
		var id := str(row.get("segment_id", ""))
		gs.segment_debits[id] = int(gs.segment_debits.get(id, 0)) + amount
	return ""


## At a week's end every debit shrinks by the Balance percent (rounded down), and suit plays older than the window are forgotten.
static func _recover_credibility(gs: Node) -> void:
	for id: Variant in gs.segment_debits.keys():
		gs.segment_debits[id] = Segments.debit_after_week(int(gs.segment_debits[id]))
	var week := int(gs.calendar.get("week", 0))
	var keep := Levers.whole("segment_suit_use_weeks") + 1
	for key: Variant in gs.suit_plays.keys():
		if int(key) < week - keep:
			gs.suit_plays.erase(key)


static func bailout_price(gs: Node) -> int:
	return pc_price(gs, Levers.whole("dues_bailout_xp"))


static func bailout_refusal(gs: Node) -> String:
	if gs.dues_balance <= 0:
		return Text.say("upkeep.refuse_no_dues")
	if gs.xp < bailout_price(gs):
		return Text.say("upkeep.refuse_pc")
	return ""


## Writes off Balance dues_bailout_yen of the dues owed (never below nothing owed) for Political Capital. "" when done.
static func buy_bailout(gs: Node) -> String:
	var why := bailout_refusal(gs)
	if not why.is_empty():
		return why
	RunMeta._move_xp(gs, -bailout_price(gs))
	gs.dues_balance = maxi(0, gs.dues_balance - Levers.whole("dues_bailout_yen"))
	return ""


static func _cap_value(gs: Node, kind: String, party_key: String, finance_key: String) -> int:
	return Levers.whole(party_key if kind == gs.CAP_PARTY else finance_key)


static func cap_call_price(gs: Node, kind: String) -> int:
	return pc_price(gs, _cap_value(gs, kind, "cap_call_xp", "cap_call_finance_xp"))


## The organization whose standing the financial call spends (Rules cap_call_finance_org).
static func cap_call_org(gs: Node) -> String:
	return str(DataDB.get_rule("cap_call_finance_org", ""))


## Why a call on the party or the financial industry cannot be made now, or "": already used, the petition not at its ceiling, standing too low, or
## not enough Political Capital.
static func cap_call_refusal(gs: Node, kind: String) -> String:
	if gs.cap_calls_done.has(kind):
		return Text.say("upkeep.cap_refuse_done")
	var starting_cap := int(DataDB.rules.get("funds_starting_cap", 100000))
	if starting_cap + gs.funds_cap_bonus < Levers.whole("funds_petition_ceiling"):
		return Text.say("upkeep.cap_refuse_petition", {"ceiling": Levers.whole("funds_petition_ceiling")})
	if kind == gs.CAP_PARTY:
		if int(gs.meta.get("Party support", 0)) <= Levers.whole("cap_call_min_support"):
			return Text.say("upkeep.cap_refuse_support", {"min": Levers.whole("cap_call_min_support")})
	elif int(gs.booster_standing.get(cap_call_org(gs), 0)) <= Levers.whole("cap_call_finance_min_standing"):
		return Text.say("upkeep.cap_refuse_standing", {"org": str(DataDB.get_booster(cap_call_org(gs)).get("name_en", "")), "min": Levers.whole("cap_call_finance_min_standing")})
	if gs.xp < cap_call_price(gs, kind):
		return Text.say("upkeep.refuse_pc")
	return ""


## Calls on the party or the financial industry: pays the standing and the Political Capital together, raises the Funds limit. "" when done.
static func buy_cap_call(gs: Node, kind: String) -> String:
	var why := cap_call_refusal(gs, kind)
	if not why.is_empty():
		return why
	RunMeta._move_xp(gs, -cap_call_price(gs, kind))
	if kind == gs.CAP_PARTY:
		RunMeta._under_cause(gs, Text.say("record.cause_cap_call"), func() -> void: RunMeta._apply_meta_reward(gs, "Party support", -Levers.whole("cap_call_party_support")))
		gs.funds_cap_bonus += Levers.whole("cap_call_yen")
	else:
		RunMeta._under_cause(gs, Text.say("record.cause_cap_call"), func() -> void: RunMeta._apply_booster_delta(gs, cap_call_org(gs), -Levers.whole("cap_call_finance_standing")))
		gs.funds_cap_bonus += Levers.whole("cap_call_finance_yen")
	gs.cap_calls_done.append(kind)
	return ""

class_name RunPurchases
extends RefCounted
## Buying looks, levels, venues and organization backings on the run. Every purchase goes through the Ledger rules first, so a screen cannot spend what the run does not have.
## Moved out of GameState.gd on 2026-12-23 (core step of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Every function takes `gs`, the GameState autoload, which still owns the run's fields and the saved-field list.


## Spends Funds and/or XP on a cosmetic package — purely decorative, no
## gameplay effect. Buying does not equip it: see equip_cosmetic().
static func buy_cosmetic_package(gs: Node, package_id: String) -> String:
	var package := DataDB.get_cosmetic_package(package_id)
	if CityLooks.is_city(UiStyles.style_of(package)) and not gs.owned_cosmetic_packages.has(package_id):
		return Text.say("shop.style_city_locked", city_look_words(gs, package))   # earned, never sold
	var refusal := CosmeticPieces.buy_refusal(
		package, gs.owned_cosmetic_packages, gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())
	if not refusal.is_empty():
		return refusal

	var price := CosmeticPieces.cost(package)
	RunMeta._move_xp(gs, -int(price["XP"]))
	RunMeta._move_meta(gs, "Funds", -int(price["Funds"]))
	gs.owned_cosmetic_packages.append(package_id)
	return ""


## The package of the city look a country's bar earns, or {}.
static func city_look_package(bar_id: String) -> Dictionary:
	for package: Dictionary in DataDB.cosmetic_packages:
		var style := UiStyles.style_of(package)
		if CityLooks.is_city(style) and CityLooks.bar_of(style, DataDB.regions, DataDB.region_bars) == bar_id:
			return package
	return {}


## What a card says about a look still to be earned: { "bar", "count" (the points needed), "value" (where the bar stands) }.
static func city_look_words(gs: Node, package: Dictionary) -> Dictionary:
	var bar_id := CityLooks.bar_of(UiStyles.style_of(package), DataDB.regions, DataDB.region_bars)
	return {"bar": str(AlignmentBars.find(DataDB.bars, bar_id).get("name", bar_id)), "count": Levers.whole("city_look_alignment_needed"),
		"value": RunBars.value_of(gs, bar_id)}


## A country's bar stands at `value`: at the top of it (Balance "City Look: Alignment Needed") the look of its city is the player's for the
## rest of the game, free, even if the bar falls again (2026-12-27, Cameron). The Office says so on the next visit.
static func earn_city_look(gs: Node, bar_id: String, value: int) -> void:
	if value < Levers.whole("city_look_alignment_needed"):
		return
	var package := city_look_package(bar_id)
	var package_id := str(package.get("package_id", ""))
	if package_id.is_empty() or gs.owned_cosmetic_packages.has(package_id):
		return
	gs.owned_cosmetic_packages.append(package_id)
	gs.pending_trigger_alerts.append({"kind": "city_look", "edge": "entered", "name": CosmeticPieces.field(package, "name_en"),
		"count": Levers.whole("city_look_alignment_needed")})


## A game saved before the looks could be earned: a bar that stands at the top, or did in what is remembered of it, counts.
static func earn_past_city_looks(gs: Node) -> void:
	for bar_id: String in gs.alignment_bars:
		var best := RunBars.value_of(gs, bar_id)
		for entry: Dictionary in RunBars.history_of(gs, bar_id):
			best = maxi(best, int(entry.get("value", 0)))
		earn_city_look(gs, bar_id, best)


## Sets which owned package (or "" for Default) is active for one cosmetic
## slot. Each slot is independent — equipping an outfit does not touch the
## background or music slots. No refusal path: the UI only ever offers a
## slot's owned, piece-bearing packages plus Default.
static func equip_cosmetic(gs: Node, slot: String, package_id: String) -> void:
	if package_id.is_empty():
		gs.active_cosmetics.erase(slot)
	else:
		gs.active_cosmetics[slot] = package_id


## Spends XP to unlock a level (rules.json's "level_gating_enabled" only —
## OfficeScreen does not offer this button while gating is off, but the
## Ledger refusal is the real gate either way).
static func unlock_level(gs: Node, level_id: String) -> String:
	var level := DataDB.get_level(level_id)
	var refusal := Ledger.level_unlock_refusal(level, gs.levels_unlocked, gs.staff_hired, gs.xp, Text.phrase())
	if not refusal.is_empty():
		return refusal

	RunMeta._move_xp(gs, -Ledger.level_unlock_cost(level, gs.staff_hired))
	gs.levels_unlocked.append(level_id)
	return ""


## True while unpaid party dues lock the party's backings (audit W-2,
## 2026-11-16, Cameron: dues must bite). Balance "Dues Debt Locks Backings"
## switches it; 0 turns the lock off.
static func dues_debt_locks_backings(gs: Node) -> bool:
	return gs.dues_balance > 0 and Levers.whole("dues_debt_locks_backings") != 0


## Why a backing cannot be taken right now, as a sentence; "" when it can.
## The Ledger's own reasons first, then the dues lock for a party backing.
static func backing_refusal(gs: Node, modifier: Dictionary) -> String:
	var refusal := Ledger.modifier_refusal(modifier, gs.owned_modifiers,
		gs.meta, gs.booster_standing, DataDB.booster_standing,
		DataDB.boosters, Text.phrase())
	if not refusal.is_empty():
		return refusal
	if dues_debt_locks_backings(gs) and not PartyDues.party_backings(
			[str(modifier.get("mod_id", ""))], [modifier], DataDB.boosters).is_empty():
		return Text.say("backing.refuse_dues_owed")
	return ""


## Spends an organisation's activation cost (Funds, and since 2026-09-22
## sometimes Reputation and/or Constituency support too) on its backing.
static func buy_modifier(gs: Node, mod_id: String) -> String:
	var modifier := DataDB.get_modifier(mod_id)
	var refusal := backing_refusal(gs, modifier)
	if not refusal.is_empty():
		return refusal

	# Announced, the same as spending XP is. This used to write the number
	# straight in, so the Office's two spending doors behaved differently:
	# buying a card told the world and buying backing did not. Every
	# non-zero currency the modifier charges is spent, not just Funds.
	var costs := Ledger.modifier_costs(modifier)
	for name: String in costs.keys():
		var cost: int = costs[name]
		if cost > 0:
			RunMeta._move_meta(gs, name, -cost)

	gs.owned_modifiers.append(mod_id)
	var lasts := ModifierEffects.duration_units(modifier)
	if lasts > 0:
		gs.modifier_expires[mod_id] = gs.time_units + lasts
	return ""


## Backings with a Duration Units lapse once the clock reaches their expiry:
## they leave owned_modifiers (and can be bought again), and the Office tells
## the player which one lapsed. Runs each time the clock moves.
static func _expire_modifiers(gs: Node) -> void:
	for mod_id: String in gs.modifier_expires.keys():
		if gs.time_units < int(gs.modifier_expires[mod_id]):
			continue
		gs.modifier_expires.erase(mod_id)
		if gs.owned_modifiers.has(mod_id):
			gs.owned_modifiers.erase(mod_id)
			gs.pending_trigger_alerts.append({"kind": "backing_lapsed", "edge": "entered",
				"name": str(DataDB.get_modifier(mod_id).get("name_en", mod_id))})


## Opens a venue that a scene unlocks (a no-op for an ID that is already open).
static func open_venue(gs: Node, venue_id: String) -> void:
	if not venue_id.is_empty() and not gs.venues_opened.has(venue_id):
		gs.venues_opened.append(venue_id)
		if venue_id == gs.CAMPAIGN_VENUE and gs.campaign_office_opened_on < 0:
			gs.campaign_office_opened_on = RunCampaign.campaign_today(gs)


## Whether a venue is open to the player: any venue without Unlock `scene`, and a scene venue once opened.
static func venue_is_open(gs: Node, venue_id: String) -> bool:
	var unlock: Variant = RunVenues.venue_row(gs, venue_id).get("unlock")
	return unlock == null or str(unlock) != VenueRules.UNLOCK_SCENE or gs.venues_opened.has(venue_id)


## owned_modifiers, plus M09 (Party Backing) when party_support_modifiers()
## currently grants it for free — CLAUDE.md §8: "> 75 gives M09", never
## added to owned_modifiers
## itself, so losing the standing later correctly turns the free grant back
## off and buying one yourself is never made pointless by already having it
## free. M32 (Funding Freeze) is deliberately excluded here: it is a
## penalty enforced directly in _apply_stage_rewards(), not a bonus a
## reward-paying function should ever hand out.
static func _effectively_owned_modifiers(gs: Node) -> Array:
	var mod_ids: Array[String] = gs.owned_modifiers.duplicate()
	for mod_id: String in MetaRules.party_support_modifiers(RunParties.party_support_effective(gs), DataDB.balance):
		# Owing dues also switches the free Party Backing off (W-2, 2026-11-16).
		if mod_id == "M09" and dues_debt_locks_backings(gs):
			continue
		if mod_id != "M32" and not mod_ids.has(mod_id):
			mod_ids.append(mod_id)

	var found: Array = []
	for id: String in mod_ids:
		var modifier := DataDB.get_modifier(id)
		if not modifier.is_empty():
			found.append(modifier)
	return found

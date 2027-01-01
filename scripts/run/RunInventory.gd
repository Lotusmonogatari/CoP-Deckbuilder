class_name RunInventory
extends RefCounted
## The inventory on the run (design/proposals/inventory.md): items and their uses, the Market, cards offered and learned, deck size, recruitment and funds caps, item commitments and stage effects.
## Moved out of GameState.gd on 2026-12-23 (phase 6 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in Items, Ledger, Commitments and friends (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields and the core meta and standing helpers.


static func item_count(gs: Node, item_id: String) -> int:
	return int(gs.inventory.get(item_id, 0))


## The uses left on each held copy of an item, fewest first (Cameron, 2026-11-16).
## Kept in step with the count held: a copy with no record (a starting item, a
## coupon, a save from before uses) has full uses.
static func item_copies(gs: Node, item_id: String) -> Array[int]:
	var count := item_count(gs, item_id)
	if count <= 0:
		gs.item_uses.erase(item_id)
		return []
	var copies := ItemUses.normalize(gs.item_uses.get(item_id), count, ItemUses.full_uses(DataDB.get_shop_item(item_id)))
	gs.item_uses[item_id] = copies
	return copies


## Uses left on the copy the next use would spend (0 when none is held).
static func item_uses_left(gs: Node, item_id: String) -> int:
	return ItemUses.next_left(item_copies(gs, item_id))


## Spends one use of an item (the most-used copy first). A copy with no uses left
## is thrown away and a line says so in `staff_use_notes`. Returns true when a
## copy wore out.
static func _spend_use(gs: Node, item_id: String) -> bool:
	RunStats.bump(gs.run_stats, "items", item_id)
	var result := ItemUses.spend(item_copies(gs, item_id))
	gs.item_uses[item_id] = result["copies"]
	var worn_out := bool(result["worn_out"])
	if worn_out:
		_drop_copy_count(gs, item_id)
		var full := ItemUses.full_uses(DataDB.get_shop_item(item_id))
		if full > 1:
			gs.staff_use_notes.append(Text.say("item.worn_out", {"item": str(DataDB.get_shop_item(item_id).get("name", item_id))}))
	return worn_out


static func _drop_copy_count(gs: Node, item_id: String) -> void:
	var left := item_count(gs, item_id) - 1
	if left > 0:
		gs.inventory[item_id] = left
	else:
		gs.inventory.erase(item_id)
		gs.item_uses.erase(item_id)


## Adds up to `count` of an item, never past its Stack Cap. Returns how many
## actually went in — a visitor's gift beyond the cap is lost, not banked.
static func add_item(gs: Node, item_id: String, count: int = 1) -> int:
	var item := DataDB.get_shop_item(item_id)
	var cap := Items.stack_cap(item)
	var room := count if cap <= 0 else clampi(cap - item_count(gs, item_id), 0, count)
	if room > 0:
		item_copies(gs, item_id)   # lock in the uses of the copies already held
		gs.inventory[item_id] = item_count(gs, item_id) + room
		item_copies(gs, item_id)   # the new copies start with full uses
	return room


## Buys one item from the Supplies shop: the Ledger-style refusal first, then
## every non-zero price (XP and/or Funds) is spent and announced, and the item
## goes into the inventory. Returns the refusal, or "" when it went through.
static func buy_shop_item(gs: Node, item_id: String) -> String:
	var item := DataDB.get_shop_item(item_id)
	var refusal := Items.buy_refusal(item, item_count(gs, item_id),
		int(gs.shop_bought_this_level.get(item_id, 0)), gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())
	if not refusal.is_empty():
		return refusal

	var price := Items.costs(item)
	RunMeta._move_xp(gs, -int(price["XP"]))
	RunMeta._move_meta(gs, "Funds", -int(price["Funds"]))
	add_item(gs, item_id, 1)
	gs.shop_bought_this_level[item_id] = int(gs.shop_bought_this_level.get(item_id, 0)) + 1
	return ""


## Rhetoric Training (Cameron, 2026-09-27) — where new cards come from.
## SH09-SH11 (XP), each naming a "card_tier" in shop.json, and the free
## Training Session Coupon (SH21).
## A draw shows the player a card BEFORE they pay for it:
##
##   offer_random_card()  starts a draw: one random card of that tier the
##                        player does not own yet, look 1. Nothing is paid.
##                        A draw already in progress is returned as it is.
##   pass_offered_card()  swaps it for another card of the same tier, look
##                        2, then 3 — rules.json's card_training_looks (3).
##   learn_offered_card() pays the item's price, adds exactly the card on
##                        screen, and ends the draw.
##
## The last look cannot be passed and a draw cannot be walked away from
## (Cameron, 2026-09-27: "must learn it") — seeing a card commits the
## player to learning one of up to three. The draw is saved, so closing
## the app does not reroll it; learning a card is what starts a fresh one.
##
## Each returns { "ok": bool, "message": String }; an ok offer or pass also
## carries { "card_id", "look", "looks" } for the pop-up's "#/3" counter.
static func offer_random_card(gs: Node, item_id: String) -> Dictionary:
	if not gs.card_draw.is_empty():
		return _draw_result(gs)
	var item := DataDB.get_shop_item(item_id)
	var refusal := card_training_refusal(gs, item_id)
	if not refusal.is_empty():
		return {"ok": false, "message": refusal}
	var choices := _unowned_cards_at_tier(gs, _draw_tier(gs, item))
	var card_id: String = choices[randi() % choices.size()]
	# The session takes its hours when it begins; passing on a card or two costs no more.
	gs.spend_hours(training_hours(gs, int(item.get("card_tier", 0))))
	gs.card_draw = {"item_id": item_id, "card_id": card_id, "look": 1, "seen": [card_id]}
	return _draw_result(gs)


static func pass_offered_card(gs: Node) -> Dictionary:
	if gs.card_draw.is_empty():
		return {"ok": false, "message": ""}
	if not can_pass_offered_card(gs):
		return {"ok": false, "message": ""}
	var tier := _draw_tier(gs, DataDB.get_shop_item(str(gs.card_draw["item_id"])))
	var seen: Array = gs.card_draw.get("seen", [])
	# Something not shown yet in this draw where possible; with fewer unowned
	# cards left than looks, anything but the card on screen now.
	var fresh := _unowned_cards_at_tier(gs, tier).filter(func(id: String) -> bool: return not seen.has(id))
	if fresh.is_empty():
		fresh = _unowned_cards_at_tier(gs, tier).filter(
			func(id: String) -> bool: return id != str(gs.card_draw["card_id"]))
	var card_id: String = fresh[randi() % fresh.size()]
	gs.card_draw["card_id"] = card_id
	gs.card_draw["look"] = int(gs.card_draw["look"]) + 1
	seen.append(card_id)
	gs.card_draw["seen"] = seen
	return _draw_result(gs)


## True while the card on screen is not the draw's last look, and there is
## some other card of that tier to swap it for.
static func can_pass_offered_card(gs: Node) -> bool:
	if gs.card_draw.is_empty() or int(gs.card_draw["look"]) >= card_training_looks(gs):
		return false
	var tier := _draw_tier(gs, DataDB.get_shop_item(str(gs.card_draw["item_id"])))
	return _unowned_cards_at_tier(gs, tier).size() > 1


## How many cards one draw may show — rules.json's card_training_looks.
static func card_training_looks(gs: Node) -> int:
	return maxi(int(DataDB.get_rule("card_training_looks", 3)), 1)


static func learn_offered_card(gs: Node) -> Dictionary:
	if gs.card_draw.is_empty():
		return {"ok": false, "message": ""}
	var item_id := str(gs.card_draw["item_id"])
	var card_id := str(gs.card_draw["card_id"])
	var item := DataDB.get_shop_item(item_id)
	var free := _is_free_draw(gs, item)
	var refusal := "" if free else _card_training_refusal(gs, item)
	if refusal.is_empty() and not _unowned_cards_at_tier(gs, _draw_tier(gs, item)).has(card_id):
		refusal = Text.say("shop.no_cards_left_at_tier", {"tier": _draw_tier(gs, item)})
	if not refusal.is_empty():
		# Nothing the player did on this screen can cause this (the price was
		# checked when the draw began), so a draw that can no longer be paid
		# for is let go rather than left stuck on screen.
		gs.card_draw = {}
		return {"ok": false, "message": refusal}

	if not free:
		var price := Items.costs(item)
		RunMeta._move_xp(gs, -int(price["XP"]))
		RunMeta._move_meta(gs, "Funds", -int(price["Funds"]))
		gs.shop_bought_this_level[item_id] = int(gs.shop_bought_this_level.get(item_id, 0)) + 1
	gs.owned_cards.append(card_id)
	gs.card_draw = {}
	var card_name := str(DataDB.get_card(card_id).get("name_en", card_id))
	return {"ok": true, "card_id": card_id,
		"message": Text.say("shop.card_unlocked", {"name": card_name})}


static func _draw_result(gs: Node) -> Dictionary:
	return {"ok": true, "message": "", "item_id": str(gs.card_draw["item_id"]),
		"card_id": str(gs.card_draw["card_id"]), "look": int(gs.card_draw["look"]),
		"looks": card_training_looks(gs)}


## Why a training session cannot be had right now, or "": the item's own
## price and stock (Items.buy_refusal), then whether any card of its tier
## is left to learn. Shared by the Office's row (to grey its button) and
## both steps above.
static func card_training_refusal(gs: Node, item_id: String) -> String:
	var item := DataDB.get_shop_item(item_id)
	var refusal := _card_training_refusal(gs, item)
	# Starting a session takes its hours; reopening a draw already in progress does not (they were taken when it began).
	if refusal.is_empty() and (gs.card_draw.is_empty() or str(gs.card_draw.get("item_id", "")) != item_id):
		refusal = _hours_refusal(gs, training_hours(gs, int(item.get("card_tier", 0))))
	return refusal


static func _card_training_refusal(gs: Node, item: Dictionary) -> String:
	var item_id := str(item.get("item_id", ""))
	var refusal := Items.buy_refusal(item, item_count(gs, item_id),
		int(gs.shop_bought_this_level.get(item_id, 0)), gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())
	if not refusal.is_empty():
		return refusal
	var tier := int(item.get("card_tier", 0))
	if _unowned_cards_at_tier(gs, tier).is_empty():
		return Text.say("shop.no_cards_left_at_tier", {"tier": tier})
	return ""


## The card tier an item draws from: a coupon's Free Card Tier, else a
## training session's Card Tier.
static func _draw_tier(gs: Node, item: Dictionary) -> int:
	var free: Variant = item.get("free_card_tier")
	return int(free) if free != null else int(item.get("card_tier", 0))


## True for a Training Session Coupon: its draw costs nothing (the coupon was
## the payment).
static func _is_free_draw(gs: Node, item: Dictionary) -> bool:
	return item.get("free_card_tier") != null


## Whether a Rhetoric Training draw from this item costs nothing (a coupon), so the offer can say so.
static func draw_is_free(gs: Node, item: Dictionary) -> bool:
	return _is_free_draw(gs, item)


static func _unowned_cards_at_tier(gs: Node, tier: int) -> Array[String]:
	var choices: Array[String] = []
	for card: Dictionary in DataDB.cards:
		if int(card.get("tier", -1)) == tier and not gs.owned_cards.has(str(card.get("card_id", ""))):
			choices.append(str(card.get("card_id", "")))
	return choices


## A shop item with a "level_tier" (none in the current Shop tab; the code is
## kept and tested): the same on-purchase shape as
## the old one-step random-card purchase, and for the same reason — pays, then
## immediately unlocks one random not-yet-unlocked level of shop.json's
## own "level_tier". Ledger.is_level_unlocked() (not a bare levels_unlocked
## check) is what decides "not-yet-unlocked", so a level that is already
## open for some other reason (its own unlock cost is 0) is correctly
## never offered here.
static func buy_random_level(gs: Node, item_id: String) -> Dictionary:
	var item := DataDB.get_shop_item(item_id)
	var refusal := Items.buy_refusal(item, item_count(gs, item_id),
		int(gs.shop_bought_this_level.get(item_id, 0)), gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())
	if not refusal.is_empty():
		return {"ok": false, "message": refusal}

	var tier := int(item.get("level_tier", 0))
	var choices: Array[String] = []
	for level: Dictionary in DataDB.levels:
		if int(level.get("tier", -1)) == tier and RunLevel.is_level_discovered(gs, level) and not gs.is_event_only(level) and not gs.is_retired(level) and RunLevel.level_is_for_player(gs, level) and RunLevel.level_law_open(gs, level) \
				and not RunParties.act_is_settled(gs, level) \
				and not Ledger.is_level_unlocked(level, gs.levels_unlocked, gs.staff_hired):
			choices.append(str(level.get("level_id", "")))
	if choices.is_empty():
		return {"ok": false, "message": Text.say("shop.no_levels_left_at_tier", {"tier": tier})}

	var price := Items.costs(item)
	RunMeta._move_xp(gs, -int(price["XP"]))
	RunMeta._move_meta(gs, "Funds", -int(price["Funds"]))
	gs.shop_bought_this_level[item_id] = int(gs.shop_bought_this_level.get(item_id, 0)) + 1

	var level_id: String = choices[randi() % choices.size()]
	gs.levels_unlocked.append(level_id)
	var level_name := str(DataDB.get_level(level_id).get("description", level_id))
	return {"ok": true, "message": Text.say("shop.level_unlocked", {"name": level_name})}


## The Staff Training Consultancy Session (SH12): pays, then raises
## staff_recruitment_tier by 1 — Ledger.staff_hire_refusal() is where that
## actually opens up candidates. Refuses once every candidate's own
## highest_tier is already open, rather than let a purchase do nothing.
## The highest staff rank any candidate can reach (the Staff tab's own
## Highest Tier), so a new tier added to the workbook raises the ceiling.
static func staff_recruitment_max(gs: Node) -> int:
	var highest := 0
	for candidate: Dictionary in DataDB.staff:
		highest = maxi(highest, int(candidate.get("highest_tier", 0)))
	return highest


## True once recruitment has reached the top tier: the Staff Training
## Consultancy Session leaves the Marketplace (Cameron, 2026-10-31).
static func staff_recruitment_maxed(gs: Node) -> bool:
	return gs.staff_recruitment_tier >= staff_recruitment_max(gs)


static func buy_staff_recruitment_tier(gs: Node, item_id: String) -> Dictionary:
	var item := DataDB.get_shop_item(item_id)
	var refusal := Items.buy_refusal(item, item_count(gs, item_id),
		int(gs.shop_bought_this_level.get(item_id, 0)), gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())
	if not refusal.is_empty():
		return {"ok": false, "message": refusal}

	if staff_recruitment_maxed(gs):
		return {"ok": false, "message": Text.say("shop.recruitment_tier_maxed")}

	var price := Items.costs(item)
	RunMeta._move_xp(gs, -int(price["XP"]))
	RunMeta._move_meta(gs, "Funds", -int(price["Funds"]))
	gs.shop_bought_this_level[item_id] = int(gs.shop_bought_this_level.get(item_id, 0)) + 1

	gs.staff_recruitment_tier += 1
	return {"ok": true, "message": Text.say("shop.recruitment_tier_unlocked")}


## The Fund Limit Increase Petition (SH13): pays, then permanently raises how
## high Funds can go by the item's own "funds_cap_increase" — repeatable
## until the player's own current cap (rules.json's funds_starting_cap
## plus every funds_cap_bonus bought so far) reaches the hard ceiling
## (sanban.json's own Funds "max", 1,000,000). See _sanban_row(), where
## funds_cap_bonus is actually applied.
## The Balance levers with the deck size raised by any expansions bought, for
## everything that checks or builds the player's own deck.
static func deck_balance(gs: Node) -> Dictionary:
	var balance := DataDB.balance.duplicate()
	balance["starter_deck_size"] = Ledger.deck_size(DataDB.balance) + gs.deck_size_bonus
	return balance


## Why the player cannot carry these cards, or "": the size, cards they do not own, and the limits on the parties' cards (RunPartyCards).
static func deck_refusal(gs: Node, chosen: Array) -> String:
	var refusal := RunPartyCards.deck_refusal(gs, chosen)
	return refusal if not refusal.is_empty() else Ledger.deck_refusal(chosen, gs.owned_cards, deck_balance(gs), Text.phrase())


## How many cards the player's deck holds now.
static func deck_size(gs: Node) -> int:
	return Ledger.deck_size(deck_balance(gs))


## True once deck expansions have been bought the most times allowed (Balance
## "Deck Expansion: Maximum Purchases"): the item leaves the Marketplace.
static func deck_expansion_maxed(gs: Node) -> bool:
	return gs.deck_expansions >= Levers.whole("deck_expansion_maximum_purchases")


## A deck expansion: pays, then the deck holds `deck_size_increase` more cards
## for the rest of the run. Owned cards not yet in the deck fill the new
## slots at once, so the deck stays legal; it is refused when there are not
## enough of them. Returns { ok, message }.
static func buy_deck_expansion(gs: Node, item_id: String) -> Dictionary:
	var item := DataDB.get_shop_item(item_id)
	var refusal := Items.buy_refusal(item, item_count(gs, item_id),
		int(gs.shop_bought_this_level.get(item_id, 0)), gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())
	if not refusal.is_empty():
		return {"ok": false, "message": refusal}
	if deck_expansion_maxed(gs):
		return {"ok": false, "message": Text.say("shop.deck_expansion_maxed")}
	var increase := maxi(int(item.get("deck_size_increase", 1)), 1)
	var spare := RunPartyCards.spare_cards(gs, gs.deck, increase)
	if spare.size() < increase:
		return {"ok": false, "message": Text.say("shop.deck_no_spare")}

	var price := Items.costs(item)
	RunMeta._move_xp(gs, -int(price["XP"]))
	RunMeta._move_meta(gs, "Funds", -int(price["Funds"]))
	gs.shop_bought_this_level[item_id] = int(gs.shop_bought_this_level.get(item_id, 0)) + 1
	gs.deck_size_bonus += increase
	gs.deck_expansions += 1
	gs.deck.append_array(spare)
	return {"ok": true, "message": Text.say("shop.deck_expanded", {"count": deck_size(gs)})}


## True once the Funds limit has reached the hard ceiling, so no petition can
## raise it further (2026-11-11, Cameron: the Marketplace then stops listing it).
static func funds_cap_maxed(gs: Node) -> bool:
	var starting_cap := int(DataDB.rules.get("funds_starting_cap", 100000))
	return starting_cap + gs.funds_cap_bonus >= mini(Levers.whole("funds_petition_ceiling"), RunMeta._funds_hard_max(gs))


static func buy_funds_cap(gs: Node, item_id: String) -> Dictionary:
	var item := DataDB.get_shop_item(item_id)
	var refusal := Items.buy_refusal(item, item_count(gs, item_id),
		int(gs.shop_bought_this_level.get(item_id, 0)), gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())
	if not refusal.is_empty():
		return {"ok": false, "message": refusal}

	if funds_cap_maxed(gs):
		return {"ok": false, "message": Text.say("shop.funds_cap_maxed")}

	var price := Items.costs(item)
	RunMeta._move_xp(gs, -int(price["XP"]))
	RunMeta._move_meta(gs, "Funds", -int(price["Funds"]))
	gs.shop_bought_this_level[item_id] = int(gs.shop_bought_this_level.get(item_id, 0)) + 1

	var increase := int(item.get("funds_cap_increase", 0))
	gs.funds_cap_bonus += increase
	gs.funds_cap_petitions += 1
	RunCapital._sync_petition_price(gs)
	return {"ok": true, "message": Text.say("shop.funds_cap_increased", {"count": increase})}


## Uses one item from the Office. Its standing effects (boosters, segments,
## modifiers) apply now; its stage effects wait for the next stage, or the
## whole next level when its Duration is "Level".
##
## `chosen_target` is which of a Player Choice item's pool to use — required
## the moment Items.is_player_choice(item) is true; left empty first, this
## returns { "ok": false, "needs_choice": true } instead of a refusal, which
## tells the UI to open the picker and call this again with the answer,
## rather than a reason to show the player.
##
## Returns { "ok": bool, "message": String } or { "ok": false, "needs_choice": true }.
## Why an item that hosts an event cannot be used at the office the player stands in, or "" (the dinner is locked to the
## Capitol and the walking tour to the District, by the Hosted Events tab's Location).
static func item_office_refusal(gs: Node, item: Dictionary) -> String:
	var hosted_id := str(item.get("hosted_event", "")) if item.get("hosted_event") != null else ""
	if hosted_id.is_empty():
		return ""
	var hosted: Dictionary = RunHosted.get_hosted_event(hosted_id)
	return Items.office_refusal(hosted, gs.office_location, TravelText.place_name(Offices.normalize(hosted.get("location"))), Text.phrase())


static func use_item_in_office(gs: Node, item_id: String, chosen_target: String = "") -> Dictionary:
	var item := DataDB.get_shop_item(item_id)
	var refusal := Items.use_refusal(item, Items.OFFICE, item_count(gs, item_id), Text.phrase())
	if refusal.is_empty():
		refusal = item_office_refusal(gs, item)
	if not refusal.is_empty():
		return {"ok": false, "message": refusal}
	if Items.is_player_choice(item) and chosen_target.is_empty():
		return {"ok": false, "needs_choice": true}

	# Some Office items take time (the dinner and the walking tour: Shop "Hours"); a coaching coupon's session takes its tier's hours.
	var hours := _item_hours(gs, item)
	var hours_refusal := _hours_refusal(gs, hours)
	if not hours_refusal.is_empty():
		return {"ok": false, "message": hours_refusal}

	var name := str(item.get("name", item_id))
	# A dinner or a walking tour starts a hosted event: what comes of it depends
	# on how the guests react, not on whom you chose (Cameron, 2026-10-23).
	var hosted_id := str(item.get("hosted_event", "")) if item.get("hosted_event") != null else ""
	if not hosted_id.is_empty():
		RunStats.bump(gs.run_stats, "items", item_id)
		_take_item(gs, item_id)
		RunHosted.begin(gs, hosted_id, chosen_target, hours)
		return {"ok": true, "opens_hosted": hosted_id, "org": chosen_target, "message": ""}
	if _is_free_draw(gs, item):
		# A Training Session Coupon: a free Rhetoric Training draw. Refused
		# (coupon kept) while another draw is open or no card of the tier is left.
		if not gs.card_draw.is_empty():
			return {"ok": false, "message": Text.say("rhetoric.draw_in_progress")}
		var choices := _unowned_cards_at_tier(gs, _draw_tier(gs, item))
		if choices.is_empty():
			return {"ok": false, "message": Text.say("shop.no_cards_left_at_tier", {"tier": _draw_tier(gs, item)})}
		RunStats.bump(gs.run_stats, "items", item_id)
		_take_item(gs, item_id)
		gs.spend_hours(hours)
		var card_id: String = choices[randi() % choices.size()]
		gs.card_draw = {"item_id": item_id, "card_id": card_id, "look": 1, "seen": [card_id]}
		return {"ok": true, "opens_draw": true,
			"message": Text.say("rhetoric.coupon_used", {"name": name})}

	_spend_use(gs, item_id)
	var split := Items.split_grants(item)
	var cause_before: Variant = gs._cause
	gs._cause = Text.say("record.cause_item", {"item": str(item.get("name_en", ""))})
	var applied: Array[Dictionary] = RunMeta._apply_reward_entries(gs, split["meta"], chosen_target, _staff_bonus_total(gs, item))
	gs._cause = cause_before
	var outcome: String = RunMeta._describe_grant_outcomes(gs, applied)
	# A gathering takes its hours, and hosting an organization can bring up a
	# bill that was hidden until now (a level's Host Org).
	var gathering := _after_gathering(gs, hours, chosen_target)
	if (split["stage"] as Array).is_empty():
		return {"ok": true, "message": (Text.say("item.used_with_outcome",
			{"name": name, "outcome": outcome}) if not outcome.is_empty()
			else Text.say("item.used", {"name": name})) + gathering,
			"plain": Text.say("item.used", {"name": name}), "effects": RunMeta._effect_chips(gs, applied),
			"image": str(item.get("image", "")) if item.get("image") != null else ""}

	var level := Items.duration(item) == Items.DURATION_LEVEL
	var lasts := Items.duration_units(item)
	var target: Dictionary = gs.pending_level_bonuses if level else gs.pending_stage_bonuses
	if lasts > 0:
		# A timed item runs from now for that many clock units, whichever
		# stage or level it lands in (take_item_bonuses_for_stage()).
		target = {}
	for effect: Dictionary in _resolve_stage_effects(gs, split["stage"]):
		_add_bonus(gs, target, str(effect["token"]), int(effect["amount"]))
	if lasts > 0:
		gs.timed_bonuses.append({"bonuses": target, "expires_at": gs.time_units + lasts})
	if not outcome.is_empty():
		return {"ok": true, "message": Text.say(
			"item.queued_level_with_outcome" if level else "item.queued_with_outcome",
			{"name": name, "outcome": outcome}),
			"plain": Text.say("item.queued_level" if level else "item.queued", {"name": name}),
			"effects": RunMeta._effect_chips(gs, applied)}
	return {"ok": true, "message": Text.say(
		"item.queued_level" if level else "item.queued", {"name": name})}


## Why an item that takes `hours` cannot be used now, as a sentence; "" when it can.
## Why an Office item that takes hours (the dinner, the walking tour) cannot be
## used right now for lack of time, else blank. The item pop-up shows it on a
## disabled Use button (2026-11-12, Cameron).
static func item_hours_refusal(gs: Node, item: Dictionary) -> String:
	return _hours_refusal(gs, _item_hours(gs, item))


## The hours using an item takes: its Shop Hours cell, or for a coaching coupon the hours of its tier's session.
static func _item_hours(gs: Node, item: Dictionary) -> int:
	if item.get("free_card_tier") != null:
		return training_hours(gs, int(item.get("free_card_tier", 0)))
	return int(item.get("hours", 0)) if item.get("hours") != null else 0


## The hours a Rhetoric Training session of `tier` takes (Balance: Rhetoric Training: Hours Per Tier, times the tier).
static func training_hours(gs: Node, tier: int) -> int:
	return maxi(0, tier) * Levers.whole("rhetoric_training_hours_per_tier")


static func _hours_refusal(gs: Node, hours: int) -> String:
	if hours <= 0:
		return ""
	# The rule that decides whether a level can be played (WeekCalendar.
	# level_refusal, Cameron 2026-11-12): a full week refuses, and so does an
	# item that needs more hours than are left, on a weekday as well as in a
	# weekend. Items may be used in a weekend, so the weekend flag is "yes".
	match WeekCalendar.level_refusal(gs.calendar, RunCalendar.calendar_config(gs), hours, true):
		WeekCalendar.REFUSE_WEEK_OVER:
			return Text.say("item.refuse_week_over")
		WeekCalendar.REFUSE_TOO_LONG:
			return Text.say("item.refuse_hours")
	return ""


## What happens after a gathering: its hours pass, and hosting the organization
## `chosen_target` may reveal a level. Returns the sentences to add to the
## item's message ("" when there is nothing to add).
static func _after_gathering(gs: Node, hours: int, chosen_target: String) -> String:
	if hours <= 0:
		return ""
	gs.spend_hours(hours)
	var text := " " + Text.say("item.hosted_hours", {"hours": hours, "count": hours})
	var revealed := reveal_by_hosting(gs, chosen_target)
	if not revealed.is_empty():
		text += " " + Text.say("item.hosted_reveal", {"name": revealed})
	return text


## Hosting `org_id` reveals the first hidden level naming it as its Host Org.
## Returns that level's name, or "" when there is none left.
static func reveal_by_hosting(gs: Node, org_id: String) -> String:
	if org_id.is_empty():
		return ""
	for level: Dictionary in DataDB.levels:
		if str(level.get("host_org", "")) != org_id or RunLevel.is_level_discovered(gs, level):
			continue
		var level_id := str(level.get("level_id", ""))
		gs.discovered_levels.append(level_id)
		return str(level.get("description", level_id))
	return ""


## Uses one item during a stage. Its stage effects land on the battle now
## (BattleEngine.use_item(), which also enforces Uses Per Turn); a level
## buff keeps running for the rest of the level too. Standing effects apply
## now, the same as in the Office. Nothing is taken from the inventory if
## the battle refuses.
##
## `chosen_target` — see use_item_in_office()'s own note; the same
## needs_choice contract applies here.
static func use_item_in_stage(gs: Node, item_id: String, engine: BattleEngine, chosen_target: String = "") -> Dictionary:
	var item := DataDB.get_shop_item(item_id)
	var refusal := Items.use_refusal(item, Items.STAGE, item_count(gs, item_id), Text.phrase())
	if not refusal.is_empty():
		return {"ok": false, "message": refusal}
	if Items.is_player_choice(item) and chosen_target.is_empty():
		return {"ok": false, "needs_choice": true}

	var split := Items.split_grants(item)
	var effects := _resolve_stage_effects(gs, split["stage"])
	var result := engine.use_item(item_id, effects, Items.uses_per_turn(item))
	if not result.get("ok", false):
		return {"ok": false, "message": str(result.get("reason", ""))}

	_spend_use(gs, item_id)
	var cause_before: Variant = gs._cause
	gs._cause = Text.say("record.cause_item", {"item": str(item.get("name_en", ""))})
	var applied: Array[Dictionary] = RunMeta._apply_reward_entries(gs, split["meta"], chosen_target, _staff_bonus_total(gs, item))
	gs._cause = cause_before
	# A RUMOR effect is a chance (in percent) that using the item starts a Rumor! about the player
	# (the Bottle of District Sake, Cameron 2026-12-13). Seeded by the run, like every other roll.
	var rumor_started := false
	for effect: Dictionary in effects:
		if str(effect.get("token", "")) == "RUMOR":
			gs.blunder_rolls += 1
			rumor_started = Blunders.draw(gs.run_seed, gs.blunder_rolls) * 100.0 < float(effect.get("amount", 0))
			if rumor_started:
				gs.accusations_pending.append({"kind": Accusations.RUMOR, "target": Accusations.TARGET_PLAYER, "source": "blunder", "cancelled": false, "day": RunCampaign.campaign_today(gs)})
	var stage_lasts := Items.duration_units(item)
	if stage_lasts > 0:
		var carried := {}
		for effect: Dictionary in effects:
			_add_bonus(gs, carried, str(effect["token"]), int(effect["amount"]))
		gs.timed_bonuses.append({"bonuses": carried, "expires_at": gs.time_units + stage_lasts})
	elif Items.duration(item) == Items.DURATION_LEVEL:
		for effect: Dictionary in effects:
			_add_bonus(gs, gs.level_bonuses, str(effect["token"]), int(effect["amount"]))
	var name := str(item.get("name", item_id))
	var outcome: String = RunMeta._describe_grant_outcomes(gs, applied)
	var rumor_note := (" " + Text.say("item.rumor_started")) if rumor_started else ""
	if not outcome.is_empty():
		return {"ok": true, "message": Text.say("item.used_with_outcome", {"name": name, "outcome": outcome}) + rumor_note,
			"plain": Text.say("item.used", {"name": name}), "effects": RunMeta._effect_chips(gs, applied)}
	return {"ok": true, "message": Text.say("item.used", {"name": name}) + rumor_note}


## Everything item-driven the next stage starts with: the level's running
## buffs plus anything used in the Office for "the next stage", which is
## spent by asking. { "ENERGY": 2, ... }.
static func take_item_bonuses_for_stage(gs: Node) -> Dictionary:
	var bonuses: Variant = gs.level_bonuses.duplicate()
	for token: String in gs.pending_stage_bonuses.keys():
		_add_bonus(gs, bonuses, token, int(gs.pending_stage_bonuses[token]))
	gs.pending_stage_bonuses = {}
	if gs.exhausted:   # an invisible item given to the player and used on every stage of the week
		_add_bonus(gs, bonuses, "ENERGY", -Levers.whole("exhaustion_energy_lost"))
	# Timed items still running (the rest are dropped as they run out).
	var still_running: Array = []
	for entry: Variant in gs.timed_bonuses:
		var timed: Dictionary = entry
		if int(timed.get("expires_at", 0)) <= gs.time_units:
			continue
		still_running.append(timed)
		var carried: Dictionary = timed.get("bonuses", {})
		for token: String in carried.keys():
			_add_bonus(gs, bonuses, token, int(carried[token]))
	gs.timed_bonuses = still_running
	return bonuses


## Why a choice's commitments (Commitments.gd) cannot be paid now, in words,
## or "" when they can (2026-10-31). `with_hours` is what the event itself takes: a choice that costs hours needs room for both.
static func commitment_refusal(gs: Node, list: Array, with_hours: int = 0) -> String:
	if list.is_empty():
		return ""
	var cfg: Dictionary = RunCalendar.calendar_config(gs)
	var hours_left := 0 if WeekCalendar.is_full(gs.calendar, cfg) else WeekCalendar.hours_left(gs.calendar, cfg)
	if Commitments.hours(list) > 0:
		hours_left -= with_hours   # 2026-12-28, Cameron: three hours went by on a choice that said two
	var why := Commitments.refusal(list, hours_left, int(gs.meta.get("Funds", 0)), gs.inventory)
	match why:
		"":
			return ""
		Commitments.HOURS:
			return Text.say("event.refuse_work_hours")
		Commitments.FUNDS:
			return Text.say("event.refuse_funds")
	return Text.say("commit.refuse_item", {"item": str(DataDB.get_shop_item(why).get("name", why))})


## A choice's text with what it costs, e.g. "Commission a study (30,000円)".
static func commitment_label(gs: Node, text: String, list: Array) -> String:
	# What is paid the moment the choice is made (hours, Funds, an item) is
	# headed "Act Now:"; what comes later (a promise, a follow-up) is not, so the
	# two cannot be mistaken for each other (2026-11-02, Cameron).
	var now_parts: Array[String] = []
	var later_parts: Array[String] = []
	var hours := Commitments.hours(list)
	if hours > 0:
		now_parts.append(Text.say("commit.hours", {"count": hours}))
	var funds := Commitments.funds(list)
	if funds > 0:
		now_parts.append(Text.say("commit.funds", {"yen_amount": funds}))
	for item_id: String in Commitments.items(list):
		now_parts.append(Text.say("commit.item", {"item": str(DataDB.get_shop_item(item_id).get("name", item_id))}))
	for entry: Variant in list:
		if entry is Dictionary and str(entry.get("kind", "")) == "followup":
			later_parts.append(Text.say("commit.followup"))
		if Promises.is_promise(entry):
			var shown := Promises.make(entry, 0, Levers.whole("promise_default_deadline_hours"), "", "", 0)
			later_parts.append(Text.say("commit.promise", {"what": RunPromises.promise_what(gs, shown), "count": int(shown["due_at"])}))
		if Promises.is_vote(entry):
			later_parts.append(Text.say("commit.promise_vote", {"what": RunPromises.promise_what(gs, entry)}))
	var parts: Array[String] = []
	if not now_parts.is_empty():
		parts.append(Text.say("commit.act_now", {"costs": ", ".join(now_parts)}))
	parts.append_array(later_parts)
	if parts.is_empty():
		return text
	return Text.say("commit.label", {"text": text, "cost": "; ".join(parts)})


## What to tell the player once a choice's commitments have been paid: the hours
## that passed on the spot, then each line pay_commitments() returned (the
## promise made, Funds spent, an item handed over). Office Hours used to drop
## all of it, so an hour could pass or a promise be made without a word
## (2026-11-02).
static func commitment_note(gs: Node, list: Array, paid_lines: Array[String]) -> String:
	var lines: Array[String] = []
	var hours := Commitments.hours(list)
	if hours > 0:
		lines.append(Text.say("commit.hours_passed", {"count": hours}))
	lines.append_array(paid_lines)
	return "\n".join(lines)


## Pays a choice's commitments: the hours pass, the Funds are spent, the items
## are handed over. Returns lines for a result screen.
static func pay_commitments(gs: Node, list: Array, source: String = "", fallback_org: String = "", terms: Dictionary = {}, location: String = "") -> Array[String]:
	var lines: Array[String] = []
	# A promise is kept at the office of the choice that made it (two offices, 2026-11-20): the choice's own
	# Location when it sets one, else where the player stands now.
	var promise_office: String = Offices.normalize(location) if not location.is_empty() else gs.office_location
	# A choice that owes more than one thing (hours and Funds) carries its own
	# kept and broken terms on the first only; the rest use the Balance defaults.
	var terms_given := false
	# Hours a choice costs on the spot pass before any promise or follow-up is
	# dated, so those count from when the choice is done (2026-10-31).
	var hours := Commitments.hours(list)
	if hours > 0:
		gs.spend_hours(hours)
	# A follow-up from a choice that also made a promise belongs with that
	# promise: it waits while the promise is open and is dropped if the promise
	# breaks, so a follow-up never describes a promise kept that was not
	# (Cameron, 2026-11-09). The group ties them; a choice with no promise
	# ("follow up later") leaves its follow-up free.
	var group := ""
	for entry: Variant in list:
		if Promises.is_promise(entry):
			group = "%s#%d" % [source, gs.promise_serial + 1]
			break
	for entry: Variant in list:
		if entry is Dictionary and str(entry.get("kind", "")) == "followup":
			var scheduled := {"event_id": str(entry.get("event_id", "")),
				"due_at": gs.time_units + int(entry.get("after", 0))}
			if not group.is_empty():
				scheduled["group"] = group
			gs.scheduled_events.append(scheduled)
			continue
		if Promises.is_vote(entry):
			lines.append(_promise_a_vote(gs, entry, source, fallback_org, terms))
			continue
		if Promises.is_promise(entry):
			gs.promise_serial += 1
			var promise := Promises.make(entry, gs.time_units, Levers.whole("promise_default_deadline_hours"),
				fallback_org, source, gs.promise_serial, promise_office)
			# Made while a level is played: its clock starts when the level ends (Cameron, 2026-12-02).
			if gs.level_clock_started >= 0:
				promise["in_level"] = true
			# The choice's own kept/broken effects and kept line, when it has
			# them (Event Choices, 2026-10-31); otherwise the Balance defaults.
			for key: String in ["kept", "broken", "kept_text"]:
				if terms.has(key) and not terms_given:
					promise[key] = terms[key]
			terms_given = true
			# Who it was promised to, and at which evening: the scene that follows a broken promise shows them.
			for key: String in ["person", "hosted_id"]:
				if terms.has(key):
					promise[key] = terms[key]
			if not group.is_empty():
				promise["group"] = group
			gs.promises.append(promise)
			lines.append(Text.say("promise.made", {"what": RunPromises.promise_what(gs, promise), "who": RunPromises.promise_who(gs, promise),
				"count": int(promise["due_at"]) - gs.time_units}))
	var funds := Commitments.funds(list)
	if funds > 0:
		RunMeta._under_cause(gs, Text.say("record.cause_commitment"), func() -> void: RunMeta._apply_meta_reward(gs, "Funds", -funds))
		lines.append(Text.say("event.effect_line", {"name": "Funds", "change": Phrase.meta_amount("Funds", -funds, true)}))
	for item_id: String in Commitments.items(list):
		_take_item(gs, item_id)
		lines.append(Text.say("commit.item_given", {"item": str(DataDB.get_shop_item(item_id).get("name", item_id))}))
	return lines


## A choice that gives the player's word on a bill (`Promise Vote Aye`, 2026-12-24): the vote itself keeps or breaks it. Returns the line
## that says so, with what keeping and breaking it means.
static func _promise_a_vote(gs: Node, entry: Dictionary, source: String, fallback_org: String, terms: Dictionary) -> String:
	var org := str(entry["for"]) if entry.get("for") != null else fallback_org
	var promise := RunPromises.promise_vote(gs, str(entry.get("bill_id", "")), str(entry.get("vote", "")), org, source)
	if terms.has("person"):
		promise["person"] = terms["person"]
	var price := RunPromises.broken_price(Promises.VOTED_AGAINST)
	return Text.say("promise.made_vote", {"who": RunPromises.promise_who(gs, promise), "what": RunPromises.promise_what(gs, promise)}) + " " \
		+ Text.say("hosted.vote_terms", {"kept": "%+d" % Levers.whole("promise_kept_standing"), "standing": "%+d" % int(price["standing"]),
			"reputation": "%+d" % int(price["reputation"])})


## One whole copy leaves the inventory (handed over, promised, given away): the
## copy with the fewest uses left, whatever it had left.
static func _take_item(gs: Node, item_id: String) -> void:
	gs.item_uses[item_id] = ItemUses.remove_copy(item_copies(gs, item_id))
	_drop_copy_count(gs, item_id)


## An item's stage-effect entries as [ { "token", "amount" } ], each pool
## picked and each range rolled once, here, at the moment of use.
static func _resolve_stage_effects(gs: Node, entries: Array) -> Array:
	var effects: Array = []
	for raw: Variant in entries:
		if not (raw is Dictionary):
			continue
		var entry: Dictionary = RunMeta._choose_target(gs, raw, "")
		effects.append({
			"token": str(entry.get("target", "")).to_upper(),
			"amount": _stage_effect_amount(gs, entry.get("delta")),
		})
	return effects


## A stage effect written bare ("ENERGY") means +1 — the natural reading,
## unlike a booster target where a bare ID has no amount to apply.
static func _stage_effect_amount(gs: Node, delta: Variant) -> int:
	return 1 if delta == null else RunStance._resolve_delta(gs, delta)


static func _add_bonus(gs: Node, bonuses: Dictionary, token: String, amount: int) -> void:
	if amount == 0:
		return
	var key := token.to_upper()
	bonuses[key] = int(bonuses.get(key, 0)) + amount


## The sum of an item's Bonus 1/2/3 rows whose named Staff role is hired at
## or above that row's Min Tier — 0 where nobody qualifies. Cameron,
## 2026-09-25: SH01-03 work without the role; having it layers this on top.
static func _staff_bonus_total(gs: Node, item: Dictionary) -> int:
	var total := 0
	for row: Dictionary in Items.staff_bonus_rows(item):
		var hired: Dictionary = gs.staff_hired.get(str(row["role"]), {})
		if hired.is_empty():
			continue
		if int(hired.get("tier", -1)) >= int(row["min_tier"]):
			var amount := int(row["amount"])
			# A restless person's boosts count for less (Balance "Staff Loyalty: Restless Boost Percent").
			if StaffLoyalty.band(RunStaffPay.staff_loyalty_of(gs, str(hired.get("staff_id", "")))) != StaffLoyalty.BAND_NORMAL:
				amount = int(amount * Levers.num("staff_loyalty_restless_boost_percent") / 100.0)
			total += amount
	return total

class_name MarketModel
extends RefCounted
## What the Marketplace's buy list shows (P13, 2026-11-20), as plain data: one dictionary for each item on offer under a
## tab, with its name and price, what it does and, when it cannot be bought, the rules' own reason. It applies the same
## filter and asks the same questions the old Supplies rows asked (Items, GameState), and says nothing they did not;
## MarketView only draws it.
##
## `helpers` carries "price_text", a Callable taking an item and returning its price as the Office writes it.


## The items on offer under `tab` (Items.PERSONAL or Items.OFFICE_INVENTORY), in the Shop tab's order.
static func items(tab: String, helpers: Dictionary) -> Array:
	var out: Array = []
	for item: Dictionary in DataDB.shop:
		# Card sessions live in Rhetoric Training, not here; an item marked "In Marketplace: No" (the Training Session
		# Coupon) is only ever given.
		if item.get("card_tier") == null and str(item.get("in_marketplace", "")).strip_edges().to_lower() != "no" \
				and RunOffices.item_offered(GameState, item) and RunTrips.market_sells(GameState, item) \
				and Items.inventory_tab(item) == tab \
				and not (Items.is_yes(item.get("unlocks_recruitment_tier")) and RunInventory.staff_recruitment_maxed(GameState)) \
				and not (item.get("deck_size_increase") != null and RunInventory.deck_expansion_maxed(GameState)) \
				and not (item.get("funds_cap_increase") != null and RunInventory.funds_cap_maxed(GameState)) \
				and not (RunStaffDay.is_staff_slot_item(GameState, item) and RunStaffDay.staff_slots_maxed(GameState)):
			out.append(row(item, helpers))
	return out


## One item: its id, name, title line, description, price, refusal and whether it is sold out for this level.
static func row(item: Dictionary, helpers: Dictionary) -> Dictionary:
	var item_id := str(item.get("item_id", ""))
	var price_text: String = (helpers["price_text"] as Callable).call(item)
	var title := Text.say("shop.item_title", {"name": item.get("name", item_id), "price": price_text})
	# An item a promise owes says so (2026-10-31).
	if RunPromises.item_is_promised(GameState, item_id):
		title = Text.say("shop.promised", {"title": title})
	var bought := int(GameState.shop_bought_this_level.get(item_id, 0))
	var refusal := Items.buy_refusal(item, RunInventory.item_count(GameState, item_id), bought,
		GameState.xp, int(GameState.meta.get("Funds", 0)), Text.phrase(), RunMeta.funds_limit(GameState), RunPatron.funds_cap_item_name(GameState))
	if refusal.is_empty() and RunStaffDay.is_staff_slot_item(GameState, item):
		refusal = RunStaffDay.staff_slot_refusal(GameState, item)
	return {"item_id": item_id, "name": str(item.get("name", item_id)), "price": price_text, "title": title,
		"description": str(item.get("description", "")), "refusal": refusal,
		"out_of_stock": Items.is_out_of_stock(item, bought), "icon": InventoryPanel.icon_name(item)}


## The two chips on the top bar: Funds against the limit, and XP.
static func chips() -> Array[String]:
	return [Text.say("shop.funds_limit", {"yen_funds": int(GameState.meta.get("Funds", 0)), "yen_limit": RunMeta.funds_limit(GameState)}),
		Text.say("office.xp", {"count": GameState.xp})]

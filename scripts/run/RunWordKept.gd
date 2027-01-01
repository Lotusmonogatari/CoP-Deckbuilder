class_name RunWordKept
extends RefCounted
## The Word Kept card (2026-12-24, Cameron's design): a promised vote that is kept gives one, as an item, in the rhetorical style the
## organization likes best. Used in a debate, the item puts the card into the hand; once played, or when the debate ends, it is gone.
## The cards are Cards-tab rows whose Special is one_use; the items are Shop-tab rows whose Grants names one of them.


## The item a kept vote promise gives, or "" when it was made to no organization or the inventory holds no more of that one.
static func item_for(gs: Node, promise: Dictionary) -> String:
	var org := str(promise.get("for_org", ""))
	if org.is_empty():
		return ""
	var item_id := str(items_by_suit().get(favorite_suit(org), ""))
	if item_id.is_empty():
		return ""
	var cap := Items.stack_cap(DataDB.get_shop_item(item_id))
	return item_id if cap <= 0 or RunInventory.item_count(gs, item_id) < cap else ""


static func give(gs: Node, promise: Dictionary) -> void:
	var item_id := item_for(gs, promise)
	if not item_id.is_empty():
		RunInventory.add_item(gs, item_id)


## The style an organization's questions reward most (the same measure as the tastes shown in a debate); "" when it has none.
static func favorite_suit(org: String) -> String:
	var scores := BoosterSuitTendency.scores_for(DataDB.taste_questions(), org, items_by_suit().keys())
	var best := ""
	for suit: String in scores:
		if best.is_empty() or float(scores[suit]) > float(scores[best]):
			best = suit
	return best


## { suit: item ID } for the items that hold a one-use card.
static func items_by_suit() -> Dictionary:
	var out := {}
	for item: Dictionary in DataDB.shop:
		for grant: Dictionary in Items.split_grants(item)["stage"]:
			if RewardTargets.kind_of(str(grant.get("target", ""))) == RewardTargets.CARD \
					and str(DataDB.get_card(str(grant["target"])).get("special", "")) == SpecialEffects.ONE_USE:   # not a party's card
				out[str(DataDB.get_card(str(grant["target"])).get("suit", ""))] = str(item.get("item_id", ""))
	return out

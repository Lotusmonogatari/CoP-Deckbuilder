class_name Items
extends RefCounted
## The rules for shop items (SHxx): what one costs, whether it can be bought,
## where it can be used, and what using it does.
##
## Every answer comes from the item's own row in the Shop tab
## (design/proposals/inventory.md), so changing whether a cosmetic can be
## used mid-stage, or how many Coffees a player may carry, is a workbook
## edit rather than a code change:
##
##   Use In Office / Use In Stage   Yes/No: where the Use button works
##   Duration                       Stage or Level: how long a stage effect lasts
##   Uses Per Turn                  how often it may be used in one turn of a stage
##   Stack Cap                      how many the player may hold (blank = no cap)
##   Purchase Limit                 how many may be bought per level (blank = no limit)
##   Grants                         what using it does (target_delta_list)
##   Player Choice                  Yes: the player picks which of Grants' pool
##                                   it lands on, instead of a random pick
##   Bonus 1/2/3 Role/Min Tier/Amount   an extra delta layered on top of Grants
##                                       when the named Staff role is hired at
##                                       or above that tier (design/proposals/
##                                       inventory.md, 2026-09-25 follow-up)
##
## Pure, like everything in scripts/rules/: no autoload, no file, no scene.
## Callers hand over the item row and the counts; refusals come back as the
## words the player reads, from the Text tab.

const OFFICE := "office"
const STAGE := "stage"

const DURATION_STAGE := "stage"
const DURATION_LEVEL := "level"


## A workbook Yes/No cell. Blank, null or anything but a yes is No, so an
## item nobody has filled in yet is safely unusable rather than surprising.
static func is_yes(value: Variant) -> bool:
	if value == null:
		return false
	return ["yes", "y", "true", "1"].has(str(value).strip_edges().to_lower())


## The Marketplace tab an item is held and sold under (Shop "Inventory
## (Personal/Office)", Cameron 2026-10-31): Office for items only events and
## visitor choices use (the regional gifts), Personal for everything else.
const PERSONAL := "Personal"
const OFFICE_INVENTORY := "Office"


static func inventory_tab(item: Dictionary) -> String:
	var raw: Variant = item.get("inventory")
	return OFFICE_INVENTORY if raw != null and str(raw).strip_edges() == OFFICE_INVENTORY else PERSONAL


static func usable_in(item: Dictionary, context: String) -> bool:
	match context:
		OFFICE:
			return is_yes(item.get("use_in_office"))
		STAGE:
			return is_yes(item.get("use_in_stage"))
	return false


## "stage" or "level". Blank means one stage.
static func duration(item: Dictionary) -> String:
	var value: Variant = item.get("duration")
	if value == null:
		return DURATION_STAGE
	return DURATION_LEVEL if str(value).strip_edges().to_lower() == DURATION_LEVEL else DURATION_STAGE


## Game-clock units its stage effects last from the moment of use (the Shop
## tab's Duration Units, 2026-10-18); 0 = the Duration column decides (one
## stage, or one level). Never shown to the player.
static func duration_units(item: Dictionary) -> int:
	return _positive_int(item.get("duration_units"), 0)


## How many times it may be used in one turn of a stage. Blank means once —
## Cameron's default, 2026-09-25.
static func uses_per_turn(item: Dictionary) -> int:
	return _positive_int(item.get("uses_per_turn"), 1)


## How many may be held at once. 0 means no cap.
static func stack_cap(item: Dictionary) -> int:
	return _positive_int(item.get("stack_cap"), 0)


## How many may be bought per level. 0 means no limit. The count resets when
## a level concludes, win or loss (RunLevel.finish_stage()).
static func purchase_limit(item: Dictionary) -> int:
	return _positive_int(item.get("purchase_limit"), 0)


## { "XP": n, "Funds": n } — either or both may be charged.
static func costs(item: Dictionary) -> Dictionary:
	return {
		"XP": maxi(_positive_int(item.get("cost_xp"), 0), 0),
		"Funds": maxi(_positive_int(item.get("cost_yen"), 0), 0),
	}


## The item's Grants list, split into what moves standing right away (a
## booster, a segment, a modifier, another item) and what changes a stage
## (ENERGY, GUARD, DRAW, TURNS, GAFFE_CAP; and for the Bottle of District Sake GAFFE_DOUBLE, ENERGY_TURNS, RUMOR).
static func split_grants(item: Dictionary) -> Dictionary:
	var meta: Array = []
	var stage: Array = []
	var grants: Variant = item.get("grants")
	if grants is Array:
		for entry: Variant in grants:
			if not (entry is Dictionary):
				continue
			if [RewardTargets.STAGE_EFFECT, RewardTargets.CARD].has(RewardTargets.kind_of(RewardTargets.first_target(entry))):
				stage.append(entry)
			else:
				meta.append(entry)
	return {"meta": meta, "stage": stage}


## True when using it would do something. An item whose Grants cell is still
## blank is refused rather than silently used up.
static func has_effect(item: Dictionary) -> bool:
	# A Training Session Coupon's effect is a free card draw, not a grant.
	if item.get("free_card_tier") != null:
		return true
	# A dinner or a walking tour: its effect is the hosted event it starts.
	if item.get("hosted_event") != null and not str(item.get("hosted_event")).is_empty():
		return true
	var split := split_grants(item)
	return not ((split["meta"] as Array).is_empty() and (split["stage"] as Array).is_empty())


## "Player Choice" — Yes means using this item asks WHICH of its pool the
## effect lands on, rather than picking one at random. Cameron, 2026-09-25:
## SH19, SH20 and SH22-24 (a hosted dinner or tour, an op-ed, a leaked memo,
## a public rebuke) need this;
## SH01-03 ("one randomly-selected group") don't.
static func is_player_choice(item: Dictionary) -> bool:
	return is_yes(item.get("player_choice"))


## The pool or tier the player picks from when is_player_choice() is true —
## an entry's own "target_pool" list, or its "TIER:X" target. Read off the
## item's first Grants entry that has one; every item built so far has at
## most one. Pure: what a "TIER:X" spec actually CONTAINS is DataDB's
## question (DataDB.choice_options()), not this file's — this only says
## which spec to ask about. Null when nothing in Grants offers a choice.
static func choice_pool_spec(item: Dictionary) -> Variant:
	for entry: Dictionary in (split_grants(item)["meta"] as Array):
		if RewardTargets.is_pool_shaped(entry):
			var pool: Variant = entry.get("target_pool")
			return pool if pool is Array else str(entry.get("target", ""))
	return null


## The Bonus 1/2/3 Role/Min Tier/Amount columns, as
## [ { "role", "min_tier", "amount" }, ... ] — only the rows whose Role cell
## is filled in. Cameron, 2026-09-25: SH01-03 work without the named Staff
## role hired; hiring them layers this amount on top of the base Grants
## effect once their tier reaches Min Tier. Each row's Amount is what THAT
## row adds on top of whatever a lower row already gave — not the running
## total — so a Tier 2 row reading "+1" on top of a Tier 1 row already
## counted is written as Amount 1, not 2.
static func staff_bonus_rows(item: Dictionary) -> Array:
	var rows: Array = []
	for n in [1, 2, 3]:
		var role: Variant = item.get("bonus_%d_role" % n)
		if role == null or str(role).strip_edges().is_empty():
			continue
		rows.append({
			"role": str(role).strip_edges(),
			"min_tier": int(item.get("bonus_%d_min_tier" % n, 0)),
			"amount": int(item.get("bonus_%d_amount" % n, 0)),
		})
	return rows


## Why this item cannot be bought, in the player's words, or "" when it can.
## `held` is how many the player has, `bought` how many this level.
static func buy_refusal(item: Dictionary, held: int, bought: int, xp: int, funds: int,
		words: Phrase = null, funds_limit: int = 0, petition: String = "") -> String:
	var say := words if words != null else Phrase.new()
	if str(item.get("item_id", "")).is_empty():
		return say.say("shop.item_no_id")

	var limit := purchase_limit(item)
	if limit > 0 and bought >= limit:
		return say.say("shop.out_of_stock")

	var cap := stack_cap(item)
	if cap > 0 and held >= cap:
		return say.say("shop.stack_full")

	var price := costs(item)
	if xp < int(price["XP"]):
		return say.say("shop.xp_short", {"count": int(price["XP"]) - xp})
	if funds < int(price["Funds"]):
		# Priced above the Funds limit: no amount of saving reaches it until the limit is raised.
		if funds_limit > 0 and int(price["Funds"]) > funds_limit and petition != "":
			return say.say("shop.funds_over_limit")
		return say.say("shop.funds_short", {"count": int(price["Funds"]) - funds})
	return ""


## True when the reason an item cannot be bought is its purchase limit — the
## Supplies row greys it out and says "Out of Stock" rather than a price.
static func is_out_of_stock(item: Dictionary, bought: int) -> bool:
	var limit := purchase_limit(item)
	return limit > 0 and bought >= limit


## Why this item cannot be used here, or "" when it can. The per-turn limit
## is the battle's to enforce (BattleEngine.use_item()), since only the
## battle knows when a turn ends.
static func use_refusal(item: Dictionary, context: String, held: int,
		words: Phrase = null) -> String:
	var say := words if words != null else Phrase.new()
	if held <= 0:
		return say.say("item.refused.none_left")
	if not usable_in(item, context):
		# An item for the Staff Assignments screen (Printer, Shredder, Priority
		# Inbox, the person items) says where it CAN be used, instead of the
		# bare "can't be used here" (P4 item 6, 2026-11-17).
		if is_staff_item(item):
			return say.say("item.refused.staff_screen")
		return say.say("item.refused.not_here")
	if not has_effect(item):
		return say.say("item.refused.no_effect")
	return ""


## Why an item that hosts an event cannot be used at this office, or "": a hosted event may belong to one office (Hosted Events'
## Location: the dinner at the Capitol, the walking tour in the District; blank or Either means anywhere). `place` is the name of
## the office it belongs to, for the sentence. Pure.
static func office_refusal(hosted: Dictionary, here: String, place: String, words: Phrase = null) -> String:
	var where := Offices.normalize(hosted.get("location"))
	if hosted.is_empty() or where == Offices.EITHER or where == Offices.normalize(here):
		return ""
	var say := words if words != null else Phrase.new()
	return say.say("item.refused.hosted_office", {"place": place})


## True for an item that is used on the Staff Assignments screen (it has a
## staff effect or gives a staff member hours).
static func is_staff_item(item: Dictionary) -> bool:
	var effect: Variant = item.get("staff_effect")
	if effect != null and not str(effect).strip_edges().is_empty():
		return true
	var hours: Variant = item.get("staff_hours")
	return hours != null and str(hours).is_valid_int() and int(str(hours)) > 0


## The line in the item pop-up saying when its effect lands.
static func timing_line(item: Dictionary, context: String, words: Phrase = null) -> String:
	var say := words if words != null else Phrase.new()
	if (split_grants(item)["stage"] as Array).is_empty():
		return say.say("item.timing.now")
	if duration_units(item) > 0:
		return say.say("item.timing.timed_now" if context == STAGE else "item.timing.timed_next")
	var level := duration(item) == DURATION_LEVEL
	if context == STAGE:
		return say.say("item.timing.level_now" if level else "item.timing.stage_now")
	return say.say("item.timing.level_next" if level else "item.timing.stage_next")


static func _positive_int(value: Variant, fallback: int) -> int:
	if value == null:
		return fallback
	var text := str(value).strip_edges()
	if text.is_empty() or not text.is_valid_float():
		return fallback
	return maxi(int(float(text)), 0)

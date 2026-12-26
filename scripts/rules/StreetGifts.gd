class_name StreetGifts
extends RefCounted
## What a person on the street makes of something put in their hand (2026-12-26). Tissues and Hand Warmers please everyone a little; a poster
## depends on how the person's organization stands with the player; a gift from the shops is liked or disliked by the organization's tastes, and is only
## fine the second time an area gets it. Also how much the van and the Campaign Fundraiser let the player carry. Pure and UI-free.

const LIKED := "liked"
const FINE := "fine"
const DISLIKED := "disliked"
const TISSUES := "tissues"
const POSTERS := "posters"
const WARMERS := "warmers"


## The item's Street Use ("tissues", "posters", "warmers"), or "" for anything else (a blank cell is a null).
static func use_of(item: Dictionary) -> String:
	return str(item["street_use"]) if item.get("street_use") != null else ""


## `item`: a Shop row. `tastes`: the organization's {likes, dislikes} ({} for a person with none). `standing`: the organization's, or -1 for none.
static func reaction(item: Dictionary, tastes: Dictionary, standing: int, area_has_had_it: bool) -> String:
	match use_of(item):
		TISSUES, WARMERS:
			return FINE
		POSTERS:
			if standing < 0:
				return FINE
			if standing >= Levers.whole("street_poster_liked_from"):
				return LIKED
			return DISLIKED if standing < Levers.whole("street_poster_disliked_below") else FINE
	var tags: Array = item.get("gift_tags", []) if item.get("gift_tags") is Array else []
	var likes := tags.any(func(t: Variant) -> bool: return (tastes.get("likes", []) as Array).has(t))
	var dislikes := tags.any(func(t: Variant) -> bool: return (tastes.get("dislikes", []) as Array).has(t))
	if dislikes and not likes:
		return DISLIKED
	return LIKED if likes and not dislikes and not area_has_had_it else FINE


## The Warmth a reaction is worth in this weather.
static func warmth(item: Dictionary, reaction_id: String, weather: Dictionary, sheltered: bool) -> int:
	if use_of(item) == WARMERS:
		return Levers.whole("street_warmers_cold") if str(weather.get("cold", "")) == "Y" and not sheltered else Levers.whole("street_warmers_mild")
	match reaction_id:
		LIKED: return Levers.whole("street_warmth_liked") + (0 if sheltered else int(weather.get("liked_bonus", 0)))
		DISLIKED: return Levers.whole("street_warmth_disliked")
	return Levers.whole("street_warmth_fine")


## True for a present from the shops (not tissues, posters or warmers).
static func is_gift(item: Dictionary) -> bool:
	return item.get("gift_tags") is Array and not (item["gift_tags"] as Array).is_empty()


## What can be carried: {gifts, kinds, tissues, posters, warmers}. `van_tier` -1 is no van; `fundraiser_tier` -1 is nobody hired.
static func load_limits(van_tier: int, fundraiser_tier: int) -> Dictionary:
	var step := van_tier + 1   # 0 on foot, 1 to 3 for the three vans
	var extra := fundraiser_tier + 1
	return {
		"gifts": Levers.whole("street_load_gifts_on_foot") + step * Levers.whole("street_load_gifts_per_tier") + extra * Levers.whole("street_load_gifts_per_fundraiser"),
		"kinds": Levers.whole("street_load_kinds_on_foot") + step + (1 if extra > 0 else 0),
		"tissues": Levers.whole("street_load_tissues_on_foot") + step * Levers.whole("street_load_tissues_per_tier"),
		"posters": Levers.whole("street_load_posters_on_foot") + step * Levers.whole("street_load_posters_per_tier"),
		"warmers": Levers.whole("street_load_tissues_on_foot") + step * Levers.whole("street_load_tissues_per_tier"),
	}


## How many of `item` may still go in a box that already holds `box` ({item_id: count}), given the limits and what the player owns.
static func room_for(item: Dictionary, box: Dictionary, limits: Dictionary, owned: int, items: Dictionary) -> int:
	var id := str(item.get("item_id", ""))
	var held := int(box.get(id, 0))
	var use := use_of(item)
	if not use.is_empty():
		return maxi(0, mini(owned, int(limits.get(use, 0))) - held)
	var gifts := 0
	var kinds := 0
	for other: String in box.keys():
		if int(box[other]) > 0 and is_gift(items.get(other, {})):
			gifts += int(box[other])
			kinds += 1
	if held == 0 and kinds >= int(limits["kinds"]):
		return 0
	return maxi(0, mini(owned - held, int(limits["gifts"]) - gifts))

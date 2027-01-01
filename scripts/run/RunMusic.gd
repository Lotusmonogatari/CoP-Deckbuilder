class_name RunMusic
extends RefCounted
## The songs the player can hear and buy (2027-01-01, Cameron). Each track is an entry of data/sounds.json's "playlist". One with an "item"
## is on a CD, a Shop row with its price: it joins the player's music once that CD is held. One with no "item" is there from the start.
##
## WHERE A CD IS SOLD. A CD whose Shop row has a Region ID is sold only in that city, one at a time in the playlist's order, and that city's
## songs are the music played during a visit, bought or not. A CD whose entry names a "performer" is sold at the Marketplace once the
## player has heard it on the Sapporo Stage: the first time each day that performer is heard, one more of their songs comes out.


## The playlist entry of a CD, or {} for an item that is no CD.
static func song_of(item_id: String) -> Dictionary:
	for entry: Dictionary in DataDB.playlist:
		if item_of(entry) == item_id and not item_id.is_empty():
			return entry
	return {}


static func item_of(entry: Dictionary) -> String:
	return str(entry.get("item", ""))


static func is_cd(item_id: String) -> bool:
	return not song_of(item_id).is_empty()


## The player's own music: every track there from the start, and every CD held.
static func mine(gs: Node) -> Array:
	return DataDB.playlist.filter(func(entry: Dictionary) -> bool:
		return item_of(entry).is_empty() or RunInventory.item_count(gs, item_of(entry)) > 0)


## The songs of the city the player is visiting; empty at home and in a city with no songs of its own.
static func of_the_city(gs: Node) -> Array:
	var region_id := str(RunTrips.region_here(gs).get("region_id", ""))
	return [] if region_id.is_empty() else DataDB.playlist.filter(func(entry: Dictionary) -> bool:
		return str(DataDB.get_shop_item(item_of(entry)).get("region_id", "")) == region_id)


## Whether the Marketplace or a city's shop offers this item now. Anything but a CD always passes.
static func on_sale(gs: Node, item_id: String) -> bool:
	var song := song_of(item_id)
	if song.is_empty():
		return true
	if RunInventory.item_count(gs, item_id) > 0:
		return false
	if not str(song.get("performer", "")).is_empty():
		return _released(gs, str(song["performer"])).has(item_id)
	# A city's next song: the first one not bought yet.
	for entry: Dictionary in of_the_city(gs):
		if RunInventory.item_count(gs, item_of(entry)) == 0:
			return item_of(entry) == item_id
	return false


## The player listens while `performer` is on the Stage: one of their songs plays, at random. The first time each day it is one whose CD is
## not out yet, and the CD comes out. {"song": the entry, "released": the CD's item ID or ""}; {} when they have no songs.
static func hear(gs: Node, performer: String, seed_text: String) -> Dictionary:
	var songs := DataDB.playlist.filter(func(entry: Dictionary) -> bool: return not performer.is_empty() and str(entry.get("performer", "")) == performer)
	if songs.is_empty():
		return {}
	var out := _released(gs, performer)
	var today := RunVenues.venue_today(gs)
	var new_songs := songs.filter(func(entry: Dictionary) -> bool: return not out.has(item_of(entry)) and RunInventory.item_count(gs, item_of(entry)) == 0)
	var release: bool = not new_songs.is_empty() and int((gs.songs_heard.get(performer, {}) as Dictionary).get("day", -1)) != today
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(hash(seed_text))
	var from: Array = new_songs if release else songs
	var song: Dictionary = from[rng.randi_range(0, from.size() - 1)]
	if release:
		gs.songs_heard[performer] = {"day": today, "cds": out + [item_of(song)]}
	return {"song": song, "released": item_of(song) if release else ""}


## The CDs of a performer that are out, as item IDs.
static func _released(gs: Node, performer: String) -> Array:
	return (gs.songs_heard.get(performer, {}) as Dictionary).get("cds", []) as Array


# --- The stage director's offer (2027-01-01, Cameron) ---------------------------------------------------------------------------------

## The CD the director of the Stage offers once its song has played to the end: its Shop row at a lower price (Balance, Stage CD Discount),
## or {} when the player has it already. `item_id` is the song just heard, whether or not the Marketplace sells it yet.
static func offer(gs: Node, item_id: String) -> Dictionary:
	if not is_cd(item_id) or RunInventory.item_count(gs, item_id) > 0:
		return {}
	var item := DataDB.get_shop_item(item_id).duplicate()
	item["cost_yen"] = maxi(0, int(Items.costs(item)["Funds"]) - Levers.whole("stage_cd_discount"))
	return item


## Why the offer cannot be taken, as a sentence; "" when it can.
static func offer_refusal(gs: Node, item_id: String) -> String:
	return Items.buy_refusal(offer(gs, item_id), RunInventory.item_count(gs, item_id), 0, gs.xp, int(gs.meta.get("Funds", 0)), Text.phrase())


## Takes the offer: its price is paid and the CD is the player's. False when it cannot be.
static func take_offer(gs: Node, item_id: String) -> bool:
	if not offer_refusal(gs, item_id).is_empty():
		return false
	RunMeta._move_meta(gs, "Funds", -int(Items.costs(offer(gs, item_id))["Funds"]))
	RunInventory.add_item(gs, item_id)
	return true

class_name DailyTalk
extends RefCounted
## What people talk about today (2026-12-25, Cameron): out of every topic whose level is open and every open bill with no result yet, a few
## a day. Only their ticker lines and hallway lines may play, so they never crowd out the everyday news.
##
## Pure and UI-free: scripts/run/RunTalk.gd says which are open and passes the run's seed and the day.


## `count` of the `ids`, the same ones all day. Each ID has its own place in the day's order, so a level that opens at noon changes at most
## one of them.
static func pick(ids: Array, count: int, run_seed: int, day: int) -> Array[String]:
	# A text's hash alone would put the IDs in the same order every day, so it only seeds a real draw.
	var rng := RandomNumberGenerator.new()
	var place := {}
	for id: Variant in ids:
		rng.seed = ("%d|%d|%s" % [run_seed, day, id]).hash()
		place[str(id)] = rng.randi()
	var ordered: Array[String] = []
	ordered.assign(place.keys())
	ordered.sort_custom(func(a: String, b: String) -> bool: return a < b if place[a] == place[b] else place[a] < place[b])
	return ordered.slice(0, maxi(count, 0))

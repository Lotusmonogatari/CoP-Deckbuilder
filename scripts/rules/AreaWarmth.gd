class_name AreaWarmth
extends RefCounted
## How warm an area of the district is toward the player, 0 to 100 (2026-12-26, Cameron), and the Momentum the six areas give on Election Day.
## An area not visited cools by a little each day, worked out from the day it last changed. Pure and UI-free; numbers are Balance rows.

const COLD := "cold"
const COOL := "cool"
const WARM := "warm"
const HOT := "hot"
const BANDS := [COLD, COOL, WARM, HOT]


## The warmth today of an area that stood at `value` on day `since`.
static func now(value: float, since: int, today: int) -> float:
	return clampf(value - float(maxi(0, today - since)) * Levers.num("area_warmth_cooling"), 0.0, 100.0)


static func band(warmth: float) -> String:
	if warmth >= Levers.num("area_warmth_hot"):
		return HOT
	if warmth >= Levers.num("area_warmth_warm"):
		return WARM
	if warmth >= Levers.num("area_warmth_cool"):
		return COOL
	return COLD


## What a band adds to Momentum.
static func points(band_id: String) -> int:
	match band_id:
		HOT: return Levers.whole("momentum_hot")
		WARM: return Levers.whole("momentum_warm")
		COOL: return Levers.whole("momentum_cool")
	return Levers.whole("momentum_cold")


## Momentum from the areas' warmth plus anything else (the debate, kept and broken pledges), inside its limit either way.
static func momentum(warmths: Array, extra: int = 0) -> int:
	var total := extra
	for warmth: Variant in warmths:
		total += points(band(float(warmth)))
	var limit := Levers.whole("momentum_limit")
	return clampi(total, -limit, limit)

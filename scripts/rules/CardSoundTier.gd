class_name CardSoundTier
extends RefCounted
## Which sound a played card makes, by how much it moved the room (2026-12-09, Cameron).
##
## The strength of a play is what the room actually counted: the support the
## player gained plus the opposition they argued down (both are results of the
## engine's play_card(), after affinity and bar rules, so the same card can be
## louder in a room that favours its suit). Guard, gaffe and draw do not count.
## Three tiers: low (0 up to the first limit), mid (up to the second) and high.
##
## Pure arithmetic: no screens, no autoloads, no files. The two limits are
## Balance rows, passed in by the caller so tests can use any numbers.

const LOW := "low"
const MID := "mid"
const HIGH := "high"


## Support gained plus opposition lost, as absolute values, from a play_card() result's "applied" dictionary.
static func value(applied: Dictionary) -> int:
	return absi(int(applied.get("gained", 0))) + absi(int(applied.get("opponent_lost", 0)))


## "low", "mid" or "high" for a play result's "applied" dictionary.
static func tier(applied: Dictionary, low_max: int, mid_max: int) -> String:
	var total := value(applied)
	if total <= low_max:
		return LOW
	if total <= mid_max:
		return MID
	return HIGH

class_name AlignmentBars
extends RefCounted
## How close Yezo stands to another country, 0 to 100 (2026-12-24, Cameron): the rules of an alignment bar.
##
## Every active bar runs from day one, from its Start (Cameron, 2026-12-24): at each week's end it drifts by a small seeded step, and every
## few weeks a piece of international news (a "moment") moves one of them, the countries taking turns. Winning a room on a topic moves it
## to the side the player argued. Once the player has been to the country, it also pays their party and the organizations whose range it
## stood in all week.
##
## Pure and UI-free: callers pass the workbook's rows in and keep the values themselves (scripts/run/RunBars.gd).

const PARTY := "Party"
const ORGANIZATION := "Booster"


## True for a row the player may see: its Active cell starts with "Yes". A country prepared for later says "No (prepared)".
static func is_active(row: Dictionary) -> bool:
	return str(row.get("active", "")).strip_edges().to_lower().begins_with("yes")


static func find(bars: Array, bar_id: String) -> Dictionary:
	for bar: Dictionary in bars:
		if str(bar.get("bar_id", "")) == bar_id:
			return bar
	return {}


## The active bars a landing in `region_id` opens.
static func bars_of_region(region_bars: Array, bars: Array, region_id: String) -> Array[String]:
	var found: Array[String] = []
	for link: Dictionary in region_bars:
		var bar_id := str(link.get("bar_id", ""))
		if str(link.get("region_id", "")) == region_id and is_active(find(bars, bar_id)) and not found.has(bar_id):
			found.append(bar_id)
	return found


static func start_of(bar: Dictionary) -> int:
	return SafeNum.to_int(bar.get("start"))


## `value` moved by `delta` and kept inside the bar.
static func moved(bar: Dictionary, value: int, delta: int) -> int:
	return clampi(value + delta, SafeNum.to_int(bar.get("min")), SafeNum.to_int(bar.get("max")))


## The bar's bands, lowest first.
static func bands_of(bands: Array, bar: Dictionary) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for band: Dictionary in bands:
		if str(band.get("band_set", "")) == str(bar.get("band_set", "")):
			found.append(band)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["min"]) < int(b["min"]))
	return found


## The name of the band `value` stands in ("Stasis"), or "".
static func band_at(bands: Array, bar: Dictionary, value: int) -> String:
	for band: Dictionary in bands_of(bands, bar):
		if in_range(band, value):
			return str(band.get("band", ""))
	return ""


## True when `value` lies in a row's Min to Max, both ends included (a band or a goal).
static func in_range(row: Dictionary, value: int) -> bool:
	return value >= SafeNum.to_int(row.get("min")) and value <= SafeNum.to_int(row.get("max"))


## This week's drift: a whole number between Drift Min and Drift Max, the same for the same run, bar and week.
static func drift(bar: Dictionary, run_seed: int, week: int) -> int:
	return _rng(run_seed, week, str(bar.get("bar_id", "")) + "|drift").randi_range(
		SafeNum.to_int(bar.get("drift_min")), SafeNum.to_int(bar.get("drift_max")))


## The goals on this bar that concern this player: every organization's, and only their own party's.
static func goals_for(goals: Array, bar_id: String, party_id: String) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for goal: Dictionary in goals:
		if str(goal.get("bar_id", "")) == bar_id and (str(goal.get("kind", "")) == ORGANIZATION or str(goal.get("who", "")) == party_id):
			found.append(goal)
	return found


## Those of them that are paid while the bar stands at `value`.
static func paid_goals(goals: Array, bar_id: String, party_id: String, value: int) -> Array[Dictionary]:
	return goals_for(goals, bar_id, party_id).filter(func(goal: Dictionary) -> bool: return in_range(goal, value))


## True when a week's end brings a moment: every `every` weeks after the bar opened (never when `every` is 0).
static func moment_due(weeks_open: int, every: int) -> bool:
	return every > 0 and weeks_open > 0 and weeks_open % every == 0


## The bar whose turn it is for the news at the end of the run's `week` (counted from 0): one bar every `every` weeks, in the order of
## `bar_ids`, the first one picked by the run's seed. "" in the weeks between.
static func news_turn(bar_ids: Array, week: int, every: int, run_seed: int) -> String:
	if bar_ids.is_empty() or not moment_due(week + 1, every):
		return ""
	return str(bar_ids[posmod(run_seed + (week + 1) / every - 1, bar_ids.size())])


## The moments that may happen now. `seen` is { moment_id: the week it last happened }; `month` and `seasons` decide a seasonal one.
static func eligible_moments(moments: Array, bar_id: String, band: String, week: int, seen: Dictionary, month: int, seasons: Dictionary) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for moment: Dictionary in moments:
		if str(moment.get("bar_id", "")) != bar_id or not Seasons.in_season(moment, month, seasons):
			continue
		var only: Variant = moment.get("only_in_band")
		if only != null and not str(only).is_empty() and str(only) != band:
			continue
		var id := str(moment.get("moment_id", ""))
		if seen.has(id) and (str(moment.get("once", "")).to_lower().begins_with("y") or week - int(seen[id]) < SafeNum.to_int(moment.get("cooldown_weeks"))):
			continue
		found.append(moment)
	return found


## One of `pool`, by weight (a blank weight counts as 1), the same for the same run, bar and week. {} when there is none.
static func pick_moment(pool: Array, run_seed: int, bar_id: String, week: int) -> Dictionary:
	var total := 0
	for moment: Dictionary in pool:
		total += _weight(moment)
	if total <= 0:
		return {}
	var roll := _rng(run_seed, week, bar_id + "|moment").randi_range(1, total)
	for moment: Dictionary in pool:
		roll -= _weight(moment)
		if roll <= 0:
			return moment
	return {}


## What winning `stage` moves, for a player who argued `side` ("Support" or "Oppose"): { bar_id: points }. {} with no side taken.
static func stage_effects(stage: Dictionary, side: String) -> Dictionary:
	var effects := {}
	if side != "Support" and side != "Oppose":
		return effects
	var listed: Variant = stage.get("bar_effects_" + side.to_lower())
	for entry: Variant in (listed if listed is Array else []):
		var bar_id := str((entry as Dictionary).get("target", ""))
		effects[bar_id] = int(effects.get(bar_id, 0)) + SafeNum.to_int((entry as Dictionary).get("delta"))
	return effects


static func _weight(moment: Dictionary) -> int:
	return 1 if moment.get("weight") == null else maxi(0, SafeNum.to_int(moment.get("weight")))


static func _rng(run_seed: int, week: int, salt: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(("%d|bar|%s|%d" % [run_seed, salt, week]).hash())
	return rng

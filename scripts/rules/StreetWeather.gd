class_name StreetWeather
extends RefCounted
## The sky over a street outing (2026-12-26): one kind of weather a day, drawn from the season's chances (Weather by Season tab) and fixed by the run
## and the date, then changed by the hour (Weather Effects tab): lunch is the mildest, and a clear winter sky turns bitter after dark.
## Pure and UI-free: the rows and the month are handed in.


## The day's weather as a row of `effects` ({} when the month has no season).
static func of_day(day: int, month: int, run_seed: int, seasons: Array, effects: Array) -> Dictionary:
	var rows: Array = seasons.filter(func(r: Dictionary) -> bool: return (r.get("months", []) as Array).map(func(m: Variant) -> int: return int(m)).has(month))
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(("%d|sky|%d" % [run_seed, day]).hash())
	var roll := rng.randf() * 100.0
	for row: Dictionary in rows:
		roll -= float(row.get("chance", 0))
		if roll < 0.0:
			return _named(effects, str(row["weather"]))
	return {} if rows.is_empty() else _named(effects, str((rows.back() as Dictionary)["weather"]))


static func _named(effects: Array, weather_name: String) -> Dictionary:
	for row: Dictionary in effects:
		if str(row.get("name", "")) == weather_name:
			return row
	return {}


static func by_id(effects: Array, weather_id: String) -> Dictionary:
	for row: Dictionary in effects:
		if str(row.get("weather_id", "")) == weather_id:
			return row
	return {}


## The day's weather at one hour of it.
static func at_time(weather: Dictionary, time_id: String, month: int, effects: Array) -> Dictionary:
	if time_id == "lunch" and weather.get("at_lunch") != null:
		return by_id(effects, str(weather["at_lunch"]))
	var months: Variant = weather.get("after_dark_months")
	if time_id == "dark" and weather.get("after_dark") != null and months is Array and (months as Array).map(func(m: Variant) -> int: return int(m)).has(month):
		return by_id(effects, str(weather["after_dark"]))
	return weather


## The crowd a site draws in this weather, as a percentage of its usual one; 0 means an open site is closed.
static func crowd_percent(weather: Dictionary, sheltered: bool) -> int:
	return maxi(0, 100 + int(weather.get("sheltered_crowd" if sheltered else "open_crowd", 0)))


## True when the street is dark at this hour: after dark always, and rush hour in the dark months.
static func is_dark(time_id: String, month: int) -> bool:
	return time_id == "dark" or (time_id == "rush" and month in [11, 12, 1])

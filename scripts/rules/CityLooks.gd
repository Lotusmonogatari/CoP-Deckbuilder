class_name CityLooks
extends RefCounted
## Which look a city abroad wears, and which of its three pictures a room there is held in (2026-12-25, Cameron: "during a visit the
## city's look fully replaces the player's own style, on every screen"). Pure: it reads a row of the Regions tab and a stage's row, nothing
## else. The look is a style in the UI Styles tab whose name starts with city_; it lists only what it changes, and anything it leaves out is
## Living Office's (UiStyles.token). It changes how things look, never a rule, a number or a sentence.

const PREFIX := "city_"

const HALL := "hall"
const MEDIA := "media"
const CAUCUS := "caucus"

## The kinds of stage held before cameras or a crowd, and the ones held round a table. Every other fight is in the hall.
const MEDIA_ROOMS := ["Press Conference", "TV Debate", "Town Hall", "Media Ambush", "Radio Debate", "Radio Call-In", "Campus Q&A"]
const TABLE_ROOMS := ["Policy Study", "Caucus", "Colleague Meeting", "Whip Meeting", "Lobbyist Meeting"]
const COMBAT := "Combat"


## The look a region names, or "" (the player's own look stays on there).
static func look_of(region: Dictionary) -> String:
	var look: Variant = region.get("look")
	return "" if look == null else str(look)


static func is_city(style: String) -> bool:
	return style.begins_with(PREFIX)


## The alignment bar whose top earns this look for the player's own Office ("" when none): the bar the look's city feeds.
static func bar_of(look: String, regions: Array, region_bars: Array) -> String:
	for region: Dictionary in regions:
		if look_of(region) != look or look.is_empty():
			continue
		for link: Dictionary in region_bars:
			if str(link.get("region_id", "")) == str(region.get("region_id", "")):
				return str(link.get("bar_id", ""))
	return ""


## Which of the three rooms a stage is held in.
static func room_kind(stage: Dictionary) -> String:
	if str(stage.get("mode", COMBAT)) != COMBAT:
		return CAUCUS   # Office Hours and visits
	var type := str(stage.get("stage_type", ""))
	if type in MEDIA_ROOMS:
		return MEDIA
	return CAUCUS if type in TABLE_ROOMS else HALL


## The room the player works from in the city, whatever stage is played: where callers are met.
static func office_picture(region: Dictionary) -> String:
	var picture: Variant = region.get(CAUCUS + "_picture")
	return "" if picture == null else str(picture)


## The city's picture for a stage, or "" when the region names none.
static func room_picture(region: Dictionary, stage: Dictionary) -> String:
	var picture: Variant = region.get(room_kind(stage) + "_picture")
	return "" if picture == null else str(picture)

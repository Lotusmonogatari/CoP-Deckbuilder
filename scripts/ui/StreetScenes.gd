class_name StreetScenes
extends RefCounted
## The picture behind a street site (2026-12-26): each kind of site names an existing painting (Site Kinds tab), and a winter one for the snowy months
## when there is one. "{PC}" in a name is the protagonist's ID.

const WINTER_MONTHS := [12, 1, 2, 3]


static func picture_id(site: Dictionary, protagonist_id: String, month: int) -> String:
	for row: Dictionary in DataDB.site_kinds:
		if str(row.get("kind", "")) != str(site.get("kind", "")):
			continue
		var winter: Variant = row.get("winter_picture")
		var names := str(winter) if winter != null and WINTER_MONTHS.has(month) else str(row.get("picture", ""))
		var choices := names.split(";", false)
		var pick := choices[absi(str(site.get("site_id", "")).hash()) % choices.size()].strip_edges()
		return pick.replace("{PC}", protagonist_id)
	return ""


static func path_for(site: Dictionary, protagonist_id: String, month: int) -> String:
	return ArtLoader.background_path(picture_id(site, protagonist_id, month))

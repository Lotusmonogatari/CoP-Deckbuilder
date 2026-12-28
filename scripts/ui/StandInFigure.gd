class_name StandInFigure
extends RefCounted
## The stand-in for a person who has not been drawn yet (2026-12-28, Cameron): a dark figure outlined in the color of the person's party, with
## the person's name on it, in place of the plain square with a file name. It says nothing about who the person is: the same neutral figure for
## everybody. Test builds also print the file name small, so whoever draws the art knows what to call the file.
## ArtLoader.character() hands this out whenever no picture is found; PlaceholderArt writes the name over it.

const PLAIN := Color(0.62, 0.6, 0.55)   # the outline of somebody with no party

static var _textures: Dictionary = {}


## The figure for `character_id`, drawn once for each color.
static func texture(character_id: String) -> Texture2D:
	var colour := colour_of(character_id)
	if not _textures.has(colour):
		var image := Image.new()
		if image.load_svg_from_string(_svg(colour), 1.0) != OK:
			return null
		_textures[colour] = ImageTexture.create_from_image(image)
	return _textures[colour]


## The name to write on the figure, or "" for an ID the data does not know.
static func name_of(character_id: String) -> String:
	var row := _row(character_id)
	for key: String in ["name", "name_en"]:
		if row.get(key) != null:
			return str(row[key])
	return ""


## The person's party color, or a plain gray for somebody with no party.
static func colour_of(character_id: String) -> Color:
	var row := _row(character_id)
	var party := "" if row.get("party") == null else str(row["party"])
	for entry: Dictionary in DataDB.parties:
		if str(entry.get("name", "")) == party:
			return PartyDisplay.color_for(entry)
	return PLAIN


## Whoever has this ID, looked for quietly (an unknown ID is not an error here: the figure is only a stand-in).
static func _row(character_id: String) -> Dictionary:
	for list: Array in [[DataDB.opponents, "opp_id"], [DataDB.area_characters, "character_id"], [DataDB.visitors, "visitor_id"], [DataDB.staff, "staff_id"]]:
		for entry: Dictionary in list[0]:
			if str(entry.get(list[1], "")) == character_id:
				return entry
	return {}


static func _svg(colour: Color) -> String:
	var line := "#" + colour.to_html(false)
	return """<svg xmlns="http://www.w3.org/2000/svg" width="560" height="1400" viewBox="0 0 560 1400">
<g fill="#1d1f27" stroke="%s" stroke-width="12" stroke-linejoin="round">
<path d="M196 800 L176 1330 Q176 1372 216 1372 L262 1372 L280 960 L298 1372 L344 1372 Q384 1372 384 1330 L364 800 Z"/>
<path d="M232 262 L232 318 Q118 340 104 432 L76 800 Q74 842 110 844 Q142 846 146 806 L168 560 L176 860 L384 860 L392 560 L414 806 Q418 846 450 844 Q486 842 484 800 L456 432 Q442 340 328 318 L328 262 Z"/>
<ellipse cx="280" cy="172" rx="88" ry="112"/>
</g>
<path d="M280 520 L232 326 M280 520 L328 326" fill="none" stroke="%s" stroke-width="7" stroke-opacity="0.6"/>
</svg>""" % [line, line]

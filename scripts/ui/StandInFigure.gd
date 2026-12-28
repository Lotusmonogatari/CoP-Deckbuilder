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
	var body := "#" + colour.lerp(Color(0.1, 0.11, 0.14), 0.78).to_html(false)
	var line := "#" + colour.lerp(Color(0.9, 0.88, 0.84), 0.3).to_html(false)
	return """<svg xmlns="http://www.w3.org/2000/svg" width="560" height="1400" viewBox="0 0 560 1400">
<path fill="%s" stroke="%s" stroke-width="5" stroke-linejoin="round" d="
M280 44 C334 44 366 88 364 150 C362 208 340 250 322 268 L324 314 C350 334 424 346 446 384
C470 430 480 560 486 660 C490 730 490 790 482 836 C474 872 436 870 432 834 C430 770 422 690 406 600
C402 690 404 760 408 830 C412 960 402 1130 392 1290 C396 1322 422 1346 414 1366 L318 1366
C308 1340 306 1310 306 1286 L288 930 L272 930 L254 1286 C254 1310 252 1340 242 1366 L146 1366
C138 1346 164 1322 168 1290 C158 1130 148 960 152 830 C156 760 158 690 154 600
C138 690 130 770 128 834 C124 870 86 872 78 836 C70 790 70 730 74 660 C80 560 90 430 114 384
C136 346 210 334 236 314 L238 268 C220 250 198 208 196 150 C194 88 226 44 280 44 Z"/>
<path fill="none" stroke="%s" stroke-width="4" stroke-opacity="0.45" d="M236 316 L280 560 L324 316 M280 560 L280 800"/>
</svg>""" % [body, line, line]

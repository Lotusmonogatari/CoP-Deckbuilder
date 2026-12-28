class_name ArtLoader
extends RefCounted
## Finds artwork by ID, and invents a stand-in when the real thing isn't
## drawn yet.
##
## WHERE ART LIVES is data, not code: data/art.json names a folder for each
## kind of picture, the expressions a character comes in, and what a missing
## expression falls back to. See that file's README for the whole scheme.
##
##     ArtLoader.character("OP03", "attacking")
##         -> assets/characters/opponents/OP03_attacking.png, or failing that
##            OP03_neutral.png, or failing that a coloured placeholder
##     ArtLoader.character("OP03", "attacking", "ST04")
##         -> OP03_ST04_attacking.png first (a press-conference-only outfit,
##            say), then falls through to the plain chain above exactly as
##            if no stage_id had been given
##     ArtLoader.card("C11")          -> assets/cards/art/C11.png
##     ArtLoader.background("ST02")   -> assets/backgrounds/ST02.png
##     ArtLoader.icon("BO04")         -> assets/icons/BO04.png
##
## Missing art must never stop the game. Every request that finds nothing
## gets a flat coloured square, coloured from the ID so the same character is
## the same colour every run, and PlaceholderArt writes on it the file it is
## waiting for.

## The five faces every character should have (data/art.json can change
## them). Kept as constants so screens name them without typing strings.
const NEUTRAL := "neutral"
const ATTACKING := "attacking"
const GUARDING := "guarding"
const GAINING := "gaining"
const DAMAGED := "damaged"
const DEFEATED := "defeated"
const VICTORY := "victory"

## Used only when data/art.json does not say (it always should).
const _DEFAULT_FOLDERS := {
	"protagonist": "res://assets/characters/protagonists/",
	"opponent": "res://assets/characters/opponents/",
	"staff": "res://assets/characters/staff/",
	"visitor": "res://assets/characters/visitors/",
	"area": "res://assets/characters/area/",
	"accuser": "res://assets/characters/accusers/",
	"card": "res://assets/cards/art/",
	"background": "res://assets/backgrounds/",
	"icon": "res://assets/icons/",
}

const PLACEHOLDER_SIZE := 256

## Cached so a placeholder isn't rebuilt every time a card is redrawn.
static var _placeholder_cache: Dictionary = {}


# ---------------------------------------------------------------------------
# Textures
# ---------------------------------------------------------------------------

## A character portrait, by ID and expression: any protagonist, opponent,
## staff member, visitor or reporter. `stage_id`, when given, is tried first
## for a stage-specific outfit — entirely optional; nothing has to be drawn
## for it, and the plain portrait is used everywhere it isn't.
##
## A cosmetic outfit piece (2026-09-28) is tried before that: only when
## `character_id` is the CURRENT PROTAGONIST'S OWN ID and an outfit package
## is equipped (GameState.active_cosmetics), so no other character can ever
## pick one up by accident. See character_path()/_outfit_variant().
static func character(character_id: String, expression: String = NEUTRAL,
		stage_id: String = "") -> Texture2D:
	var path := character_path(character_id, expression, stage_id)
	if path.is_empty() and not Engine.is_editor_hint():
		var figure := StandInFigure.texture(character_id)   # nobody has drawn this person yet
		if figure != null:
			return figure
	return _load(path, character_id)


## A head shot (the floor vote's square portrait, 1024 x 1024, 2026-12-01, Cameron): {ID}_head_{expression}.png in the character's folder, the
## expression falling back to neutral like every other face. "" when none is drawn; the floor vote then uses the full-body picture, and then
## the party disc. Capital expression spellings are accepted here too.
static func head_path(character_id: String, expression: String = NEUTRAL) -> String:
	var candidates: Array[String] = []
	for face_name: String in expression_chain(expression):
		for face: String in [face_name, face_name.to_upper()]:
			candidates.append(character_folder(character_id) + "%s_head_%s.png" % [character_id, face])
			# The other order, {ID}_{expression}_head.png, is read too (OP10's head shots were uploaded that way, 2026-12-01).
			candidates.append(character_folder(character_id) + "%s_%s_head.png" % [character_id, face])
	return _first_existing(candidates)


## A card's picture, by card ID.
static func card(card_id: String) -> Texture2D:
	return _load(card_path(card_id), card_id)


## A stage background, by stage ID (or OFFICE). A cosmetic background piece
## (2026-09-28) is tried first, only for OFFICE, DINING and TOUR and only when one is
## equipped — see _background_variant(). Other stages are untouched; this
## build only covers the Office (CLAUDE.md's cosmetics plan).
static func background(stage_id: String) -> Texture2D:
	return _load(background_path(stage_id), stage_id)


## The drawn pictures a Decision! scene may wear when it names none of its own: DEC_PLACE_CAPITOL, and _1, _2 and so on
## (Cameron drew two for each office, 2026-12-26). One is picked each time.
static func shared_office_pictures(office: String) -> PackedStringArray:
	var found := PackedStringArray()
	var base := "DEC_PLACE_" + office.to_upper()
	for suffix: String in ["", "_1", "_2", "_3", "_4"]:
		if ResourceLoader.exists(folder("background") + base + suffix + ".png"):
			found.append(base + suffix)
	return found


## The file background() actually resolves to, or "" for none — split out
## the same reason character_path() is, so PlaceholderArt's "is this a
## placeholder?" check sees the same cosmetic-aware answer background()
## itself uses, rather than only ever checking the plain file.
static func background_path(stage_id: String) -> String:
	var candidates: Array[String] = []
	# Abroad a stage is held in one of the city's own three rooms (2026-12-25, the Regions tab's pictures).
	var city_room := CityLook.room_picture(stage_id)
	if not city_room.is_empty():
		candidates.append(folder("background") + city_room + ".png")
	# At the District office the shared Lobbyist, Policy Study and Media Ambush rooms show their District picture for this
	# protagonist (Cameron, 2026-11-20); a picture not drawn yet falls through to the usual one below.
	var district := _district_picture(stage_id)
	if not district.is_empty():
		candidates.append(folder("background") + district + ".png")
	var variant := _background_variant(stage_id)
	if not variant.is_empty():
		candidates.append(folder("background") + "%s_%s.png" % [stage_id, variant])
	candidates.append(folder("background") + stage_id + ".png")
	# A stage with no picture of its own borrows its default's (Stages tab,
	# Background ID), so a topic room never shows a placeholder where its
	# family already has a background.
	var borrowed := _stage_choice(stage_id, DataDB.stage_background_id(stage_id))
	if not borrowed.is_empty() and borrowed != stage_id:
		candidates.append(folder("background") + borrowed + ".png")
	# An outside scene (OUT_FESTIVAL ...) that has not been drawn yet shows the
	# Town Hall instead (data/art.json outdoor_background_*; Cameron, 2026-10-28).
	var prefix := str(_art().get("outdoor_background_prefix", ""))
	var fallback := str(_art().get("outdoor_background_fallback", ""))
	if not prefix.is_empty() and not fallback.is_empty() \
			and (stage_id.begins_with(prefix) or borrowed.begins_with(prefix)):
		candidates.append(folder("background") + fallback + ".png")
	# A place abroad that is not painted yet shows its city's drawing of that kind of room, in this season (art.json, 2026-12-26).
	var stand_in := str((_art().get("background_stand_ins", {}) as Dictionary).get(stage_id, ""))
	if not stand_in.is_empty():
		candidates.append(folder("background") + CityLook.in_season(stand_in) + ".png")
	return _first_existing(candidates)


## The District picture for a shared room, or "": the room is the stage itself (ST19, ST20, ST21) or the one it borrows its
## Background ID from. DistrictRooms holds the rule.
static func _district_picture(stage_id: String) -> String:
	var rooms: Variant = _art().get("district_backgrounds", {})
	if not rooms is Dictionary:
		return ""
	var room := stage_id
	if not (rooms as Dictionary).get(room) is Array:
		room = _stage_choice(stage_id, DataDB.stage_background_id(stage_id))
	return DistrictRooms.picture(rooms as Dictionary, room, GameState.protagonist_id, GameState.office_location == Offices.DISTRICT)


## The small picture on a travel-mode button (data/art.json "travel_mode_icons"), or null when none is drawn.
static func mode_icon(mode: String) -> Texture2D:
	var icons: Variant = _art().get("travel_mode_icons", {})
	if not icons is Dictionary:
		return null
	var name := str((icons as Dictionary).get(mode, ""))
	if name.is_empty():
		return null
	var path := _first_existing([folder("icon") + name + ".png"])
	return load(path) as Texture2D if not path.is_empty() else null


## A stage whose Background ID lists several pictures shows one of them,
## fixed for as long as the stage is on screen (every refresh asks again) and
## drawn afresh each time the stage's picture is set (PlaceholderArt calls
## forget_pick). Term pictures obey the stage's name (EventPicture).
static var _picks: Dictionary = {}


static func _stage_choice(stage_id: String, cell: String) -> String:
	if not cell.contains(";") and not cell.contains("|"):
		return cell
	if not _picks.has(stage_id):
		var context := str(DataDB.get_stage(stage_id).get("name_en", ""))
		_picks[stage_id] = EventPicture.pick(cell, context, _art().get("image_terms", {}))
	return str(_picks[stage_id])


static func forget_pick(stage_id: String) -> void:
	_picks.erase(stage_id)


## An icon — an organisation, a suit, a meta-variable.
static func icon(icon_name: String) -> Texture2D:
	return _load(_first_existing([folder("icon") + icon_name + ".png"]), icon_name)


## Whether an icon's file is there (a country or a party without one shows a labelled square, OrgChip).
static func icon_is_drawn(icon_name: String) -> bool:
	return exists(folder("icon") + icon_name + ".png")


## A Cafeteria dish's picture (assets/icons/dish_vc20.png for choice VC20), or
## null when that dish is not drawn yet: a dish without a picture simply shows
## no picture, not a placeholder square.
static func dish_icon(choice_id: String) -> Texture2D:
	var path := folder("icon") + "dish_" + choice_id.to_lower() + ".png"
	if not exists(path):
		return null
	return load(path) as Texture2D


## A shop item's icon (the Shop tab's Icon column). A missing file shows a
## plain blue square — Cameron, 2026-09-25 — rather than the ID-coloured
## placeholder other art gets, so every item without art yet looks the same
## and obviously unfinished.
static func item_icon(icon_name: String) -> Texture2D:
	var path := _first_existing([folder("icon") + icon_name + ".png"]) if not icon_name.is_empty() else ""
	if not path.is_empty():
		var texture := load(path) as Texture2D
		if texture != null:
			return texture
	return _blue_square()


# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------

## The file a character's face is read from: the expression asked for, then
## each fallback, then neutral — in the character's own folder first and the
## old shared folder last. Empty when none of them is drawn.
##
## `stage_id`, when given, is tried for each expression BEFORE the plain
## file of that same expression — a drawn stage outfit beats falling back to
## a plain drawing of a worse-matching expression, but a plain drawing of
## the RIGHT expression still beats a stage outfit of the wrong one.
##
## A cosmetic outfit piece (2026-09-28), resolved automatically via
## _outfit_variant(), is tried before EVERYTHING else for each expression —
## a bought-and-equipped outfit beats even a stage outfit of the base look —
## but still falls all the way through to the plain file if the variant art
## isn't drawn, the same "missing art never blocks anything" bargain every
## other axis here already keeps. Resolved once, here, so every caller
## (PlaceholderArt's "is this a placeholder?" check included) sees the same
## answer without having to know cosmetics exist.
static func character_path(character_id: String, expression: String = NEUTRAL,
		stage_id: String = "") -> String:
	return _first_existing(character_path_candidates(
		character_id, expression, stage_id, _outfit_variant(character_id)))


## The ordered list character_path() searches, most-specific first — split
## out so the ORDER is something a test can check without any file needing
## to exist on disk.
static func character_path_candidates(character_id: String, expression: String = NEUTRAL,
		stage_id: String = "", variant: String = "") -> Array[String]:
	var candidates: Array[String] = []
	var folders: Array[String] = [character_folder(character_id)]
	var legacy := str(_art().get("legacy_folders", {}).get("character", ""))
	if not legacy.is_empty():
		folders.append(legacy)
	for face_name: String in expression_chain(expression):
		# The expression may be spelled in lower case (OP10_neutral.png, the documented name) or in capitals (OP10_NEUTRAL.png, as pictures
		# were uploaded on 2026-11-30); a file name is case-sensitive on the phone and in a build, so both are tried, lower case first.
		for face: String in [face_name, face_name.to_upper()]:
			for where: String in folders:
				if not variant.is_empty():
					if not stage_id.is_empty():
						candidates.append(where + "%s_%s_%s_%s.png" % [character_id, variant, stage_id, face])
					candidates.append(where + "%s_%s_%s.png" % [character_id, variant, face])
				if not stage_id.is_empty():
					candidates.append(where + "%s_%s_%s.png" % [character_id, stage_id, face])
				candidates.append(where + "%s_%s.png" % [character_id, face])
	# Last of all, a picture with no expression tag at all ({ID}.png, e.g. the
	# staff portraits SF01.png ...) serves every expression (Cameron, 2026-10-28).
	for where: String in folders:
		candidates.append(where + "%s.png" % character_id)
	# A person who is both an opponent and a visitor shares one picture (art.json's character_aliases, P15, 2026-11-23): the
	# alias's pictures come after the character's own, so a picture drawn for this ID always wins.
	var alias := str((_art().get("character_aliases", {}) as Dictionary).get(character_id, ""))
	if not alias.is_empty() and alias != character_id:
		candidates.append_array(character_path_candidates(alias, expression, stage_id, ""))
	return candidates


# ---------------------------------------------------------------------------
# Cosmetics (2026-09-28)
# ---------------------------------------------------------------------------
# Both helpers read GameState directly — ArtLoader already reads DataDB the
# same way (_art()), and this keeps every existing call site (PlaceholderArt,
# PlayerPortraitPresenter, OfficeScreen's background) working unchanged: the
# cosmetic lookup happens here, once, rather than at every place art is drawn.

## The equipped outfit's filename token, or "" — only ever non-empty for the
## CURRENT PROTAGONIST'S OWN ID, so an opponent, staff member or visitor can
## never accidentally wear a cosmetic meant for the player.
static func _outfit_variant(character_id: String) -> String:
	if character_id.is_empty() or character_id != str(DataDB.player.get("player_id", "")):
		return ""
	return _piece_field(CosmeticPieces.OUTFIT, "outfit_variant")


## The equipped background's filename token, or "" — only ever non-empty
## for the Office (this build's own scope; see background()'s own comment).
static func _background_variant(stage_id: String) -> String:
	match stage_id:
		"OFFICE":
			return _piece_field(CosmeticPieces.BACKGROUND, "background_variant")
		# The dining room and the walking route have their own purchasable
		# alternatives (2026-10-23): DINING_ALT.png, TOUR_ALT.png.
		"DINING":
			return _piece_field(CosmeticPieces.DINING, "dining_variant")
		"TOUR":
			return _piece_field(CosmeticPieces.TOUR, "tour_variant")
	return ""


static func _piece_field(slot: String, key: String) -> String:
	var package_id := str(GameState.active_cosmetics.get(slot, ""))
	if package_id.is_empty():
		return ""
	# CosmeticPieces.field() reads the blank cell safely: a JSON null must
	# never become the literal text "<null>".
	return CosmeticPieces.field(DataDB.get_cosmetic_package(package_id), key)


static func card_path(card_id: String) -> String:
	var candidates: Array[String] = [folder("card") + card_id + ".png"]
	var legacy := str(_art().get("legacy_folders", {}).get("card", ""))
	if not legacy.is_empty():
		candidates.append(legacy + card_id + ".png")
	return _first_existing(candidates)


## Where a drawing of this character SHOULD go — what a placeholder tells
## the artist to name the file.
static func expected_character_path(character_id: String, expression: String) -> String:
	return character_folder(character_id) + "%s_%s.png" % [character_id, expression]


## The folder for a character, from the two letters its ID starts with
## (art.json's character_prefixes). An ID with no known prefix — a committee
## member's name — goes with the opponents.
static func character_folder(character_id: String) -> String:
	var prefixes: Dictionary = _art().get("character_prefixes", {})
	for prefix: String in prefixes.keys():
		if character_id.begins_with(prefix):
			return folder(str(prefixes[prefix]))
	return folder("opponent")


## A folder by kind: protagonist, opponent, staff, visitor, card,
## background, icon. Journalists are opponents (2026-09-26 pull).
static func folder(kind: String) -> String:
	var folders: Dictionary = _art().get("folders", {})
	return str(folders.get(kind, _DEFAULT_FOLDERS.get(kind, "res://assets/")))


## The faces to try, in order: the one asked for, its fallbacks, neutral.
static func expression_chain(expression: String) -> Array[String]:
	var fallbacks: Dictionary = _art().get("expression_fallbacks", {})
	var chain: Array[String] = []
	var face := expression
	while not face.is_empty() and not chain.has(face):
		chain.append(face)
		face = str(fallbacks.get(face, ""))
	if not chain.has(NEUTRAL):
		chain.append(NEUTRAL)
	return chain


## True when the real artwork exists. The boot check screen uses this to
## count how much art is still outstanding.
static func exists(path: String) -> bool:
	return not path.is_empty() and ResourceLoader.exists(path)


static func _first_existing(paths: Array[String]) -> String:
	for path: String in paths:
		if ResourceLoader.exists(path):
			return path
	return ""


static func _art() -> Dictionary:
	return DataDB.art


# ---------------------------------------------------------------------------
# Placeholders
# ---------------------------------------------------------------------------

static func _load(path: String, id_for_placeholder: String) -> Texture2D:
	if not path.is_empty():
		var texture := load(path) as Texture2D
		if texture != null:
			return texture
	return placeholder(id_for_placeholder)


const ITEM_ICON_FALLBACK := Color(0.2, 0.42, 0.85)
static var _squares: Dictionary = {}


static func _blue_square() -> Texture2D:
	return flat_square(ITEM_ICON_FALLBACK)


## A plain square of one color, kept so each is made once.
static func flat_square(color: Color) -> Texture2D:
	if not _squares.has(color):
		var image := Image.create(PLACEHOLDER_SIZE, PLACEHOLDER_SIZE, false, Image.FORMAT_RGBA8)
		image.fill(color)
		_squares[color] = ImageTexture.create_from_image(image)
	return _squares[color]


## A flat coloured square standing in for missing art.
##
## Drawing the ID onto the texture would need a font and a viewport, so the
## label is drawn by PlaceholderArt (the Control) on top of this instead.
## That keeps this function usable anywhere a plain Texture2D is wanted.
static func placeholder(id: String) -> Texture2D:
	if _placeholder_cache.has(id):
		return _placeholder_cache[id]

	var image := Image.create(PLACEHOLDER_SIZE, PLACEHOLDER_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(placeholder_color(id))

	var texture := ImageTexture.create_from_image(image)
	_placeholder_cache[id] = texture
	return texture


## The colour for an ID. Same ID, same colour, every run.
##
## The hue comes from the ID's hash so two different characters are unlikely
## to share a colour, while the saturation and brightness are fixed low and
## mid so placeholders read as obviously unfinished rather than as artwork,
## and white text stays legible on top.
static func placeholder_color(id: String) -> Color:
	var hue := float(abs(id.hash()) % 360) / 360.0
	return Color.from_hsv(hue, 0.35, 0.55)

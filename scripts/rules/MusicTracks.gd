class_name MusicTracks
extends RefCounted
## The music track list the player can switch on and off (2026-12-20, Cameron). Pure: it reads only file names.
##
## A track's file is named `<code><number>_<name>.ogg`: the code is the group (Y, MH, a new one later: any letters or digits),
## the number is the place in the group, and the rest is the title. So `y01_the_northern_chamber.ogg` is track Y01, "The Northern
## Chamber", in group Y. A new group in sounds.json's playlist needs no code at all: it appears as its own card.

## Little words that stay lower case inside a title ("Fall on Lake Akan").
const SMALL_WORDS: Array[String] = ["a", "an", "and", "at", "in", "of", "on", "or", "the", "to"]


## One file name split into its parts: file, id ("Y01"), group ("Y"), number (1) and name ("The Northern Chamber").
## A file with no code and number in front is its own group with no number; nothing is ever refused.
static func parse(file: String) -> Dictionary:
	var base := file.get_file().get_basename()
	var token := base.get_slice("_", 0)
	var rest := base.substr(token.length() + 1) if base.contains("_") else ""
	var digits := 0
	while digits < token.length() and token[token.length() - 1 - digits] >= "0" and token[token.length() - 1 - digits] <= "9":
		digits += 1
	var group := token.substr(0, token.length() - digits).to_upper()
	var number := int(token.substr(token.length() - digits)) if digits > 0 else 0
	if group.is_empty() or digits == 0 or rest.is_empty():
		return {"file": file, "id": base.to_upper(), "group": group if digits > 0 and not group.is_empty() else "", "number": number,
			"name": _title(base.replace("_", " "))}
	return {"file": file, "id": token.to_upper(), "group": group, "number": number, "name": _title(rest.replace("_", " "))}


## The groups, A to Z, each with its tracks in number order: [{"group": "Y", "tracks": [parse(...), ...]}].
static func groups(files: Array[String]) -> Array:
	var by_group := {}
	for file: String in files:
		var track := parse(file)
		var code := str(track["group"])
		if not by_group.has(code):
			by_group[code] = []
		(by_group[code] as Array).append(track)
	var codes: Array = by_group.keys()
	codes.sort()
	var out: Array = []
	for code: String in codes:
		var tracks: Array = by_group[code]
		tracks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if int(a["number"]) != int(b["number"]):
				return int(a["number"]) < int(b["number"])
			return str(a["file"]) < str(b["file"]))
		out.append({"group": code, "tracks": tracks})
	return out


## The list with `file` switched on or off; `off` is the files switched off. A new array comes back.
static func with_track(off: Array, file: String, on: bool) -> Array[String]:
	var out: Array[String] = []
	for entry: Variant in off:
		if str(entry) != file:
			out.append(str(entry))
	if not on:
		out.append(file)
	return out


## The same for every file of a group at once.
static func with_files(off: Array, files: Array, on: bool) -> Array[String]:
	var out: Array[String] = []
	for entry: Variant in off:
		if not files.has(str(entry)):
			out.append(str(entry))
	if not on:
		for file: Variant in files:
			out.append(str(file))
	return out


## Of `files`, how many are not switched off.
static func count_on(files: Array, off: Array) -> int:
	var total := 0
	for file: Variant in files:
		if not off.has(str(file)):
			total += 1
	return total


## The words of a title with a capital on each but the small ones (never the first).
static func _title(words: String) -> String:
	var parts := words.split(" ", false)
	var out: PackedStringArray = []
	for index in parts.size():
		var word: String = parts[index]
		if index > 0 and SMALL_WORDS.has(word.to_lower()):
			out.append(word.to_lower())
		else:
			out.append(word.substr(0, 1).to_upper() + word.substr(1))
	return " ".join(out)

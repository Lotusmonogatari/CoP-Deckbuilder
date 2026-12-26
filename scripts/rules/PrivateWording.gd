class_name PrivateWording
extends RefCounted
## What a line said for a crowd becomes in a small room (2026-12-26, Cameron: a lobbyist's office has no crowd). `rows` is the Private Wordings
## tab, read from the top: every phrase of its In Public column that the line holds is said as its In A Private Room column. Pure: no UI, no files.

static func fit(line: String, rows: Array) -> String:
	for row: Dictionary in rows:
		var public := str(row["public"])
		var private := str(row["private"])
		line = line.replace(public, private)
		# "Listen to this arena!" inside a sentence, or at its start: the plain words below work with a capital too.
		if public == public.to_lower():
			line = line.replace(_capital(public), _capital(private))
	return line


static func _capital(words: String) -> String:
	return words.left(1).to_upper() + words.substr(1)


## True for a room with no crowd: its Stage Type is on the list (the Rules tab's private_room_types).
static func is_private(stage: Dictionary, types: String) -> bool:
	return stage.get("stage_type") != null and types.split(";", false).has(str(stage["stage_type"]))

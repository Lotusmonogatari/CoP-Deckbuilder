class_name MusicPlaylist
extends RefCounted
## The order the background music plays in (2026-12-01, Cameron): the tracks of `data/sounds.json`'s "playlist", one
## after another, and back to the first after the last.
##
## Pure: it never opens a file. `exists` is a Callable that says whether a filename is really there, so a track that is
## missing is skipped instead of ending the music.


## The filenames in the order written, leaving out any entry with no file name.
static func files(entries: Variant) -> Array[String]:
	var out: Array[String] = []
	if not (entries is Array):
		return out
	for entry: Variant in entries:
		var file := ""
		if entry is Dictionary:
			file = str((entry as Dictionary).get("file", "")).strip_edges()
		elif entry is String:
			file = (entry as String).strip_edges()
		if not file.is_empty():
			out.append(file)
	return out


## The place after `index` in a list of `count`, wrapping to the first after the last.
static func next_index(index: int, count: int) -> int:
	if count <= 0:
		return -1
	return (index + 1) % count


## The first place at or after `start` (wrapping once round) whose file exists, or -1 when none does.
static func first_playable(names: Array[String], start: int, exists: Callable) -> int:
	var count := names.size()
	if count == 0:
		return -1
	var at := ((start % count) + count) % count
	for _step in count:
		if bool(exists.call(names[at])):
			return at
		at = next_index(at, count)
	return -1

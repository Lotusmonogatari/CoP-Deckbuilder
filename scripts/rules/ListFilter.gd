class_name ListFilter
extends RefCounted
## The matcher behind every search box (2026-12-20): pure text, no screens. A line matches when EVERY word typed is found
## somewhere in it, ignoring capital letters and accents (so "ono" finds "Ōno" and "tax school" finds "School tax").
## An empty query matches everything.


## `text` lowered and with accents taken off, ready to compare.
static func normalize(text: String) -> String:
	return _fold_known(text.strip_edges().to_lower())


## Does `haystack` hold every word of `query`?
static func matches(haystack: String, query: String) -> bool:
	var words := normalize(query).split(" ", false)
	if words.is_empty():
		return true
	var text := normalize(haystack)
	for word: String in words:
		if not text.contains(word):
			return false
	return true


## Long vowels and common accented Latin letters folded to plain ones by hand (the same letters the fonts carry).
static func _fold_known(text: String) -> String:
	var table := {"ō": "o", "ū": "u", "ā": "a", "ī": "i", "ē": "e", "é": "e", "ü": "u", "è": "e", "á": "a", "ö": "o"}
	var out := text
	for letter: String in table:
		out = out.replace(letter, str(table[letter]))
	return out

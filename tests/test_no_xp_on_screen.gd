extends GutTest
## The currency the code calls XP is Political Capital, "PC" for short, on every screen (Cameron, 2026-12-07; INFORMATION_STANDARDS.md
## section 2). No Text row may say "XP": a sentence that needs the word says Political Capital or PC.


func test_no_sentence_in_the_text_tab_says_xp() -> void:
	var offenders: Array[String] = []
	var word := RegEx.create_from_string("\\bXP\\b")
	for key: Variant in DataDB.strings.keys():
		var english := str(DataDB.strings[key])
		if word.search(english) != null:
			offenders.append("%s: %s" % [key, english.left(80)])
	assert_eq(offenders.size(), 0, "these sentences say XP: %s" % str(offenders))

extends GutTest
## The lines the player speaks in a bill level (2026-10-20): at least fifteen per style and
## lean, no repeats inside a pool, short, and different between the leans
## (except Duplicitous, whose double meaning is deliberate).


func _lines(bill: String, suit: String, stance: String) -> Array:
	var out: Array = []
	# Most bills write lines for any move; the laws of the USA's, Peru's and Italy's extremes write them move by move (2026-12-25).
	for verb: String in ["", "attack", "gain", "block"]:
		if verb.is_empty() or DataDB.bar_extremes.any(func(row: Dictionary) -> bool: return str(row["bill_id"]) == bill):
			for line: Dictionary in DataDB.get_bill_player_cue_lines(bill, suit, verb, stance):
				if verb.is_empty() or (not out.has(str(line["text"])) and (line.get("stages", []) as Array).is_empty()):
					out.append(str(line["text"]))
	return out


func test_every_bill_style_and_lean_has_fifteen_distinct_short_lines() -> void:
	for bill_id: String in DataDB.floor_votes.keys():
		if not bill_id.begins_with("BI"):
			continue
		# A story vote (P15) has the whip fight's five lines per stance, not the full bill-level set.
		if DataDB.floor_votes[bill_id].get("decision_scene") != null:
			continue
		for suit: String in ["Earnest", "Emotional", "Appeal", "Data Driven", "Divisive", "Duplicitous"]:
			for stance: String in ["Support", "Oppose"]:
				var lines := _lines(bill_id, suit, stance)
				# At least fifteen: BI08 has twenty per cell, and more lines only help (2026-12-02: this test had asserted nothing until
				# now, because a blank Decision Scene cell reads as the text "<null>" and every bill was skipped).
				assert_gte(lines.size(), 15, "%s %s %s" % [bill_id, suit, stance])
				var seen := {}
				for text: String in lines:
					assert_false(seen.has(text), "repeat in %s %s %s: %s" % [bill_id, suit, stance, text])
					seen[text] = true
					# About thirty words is the limit since voice guide 1.2 (three of the lines Cameron approved on 2026-12-29 have 22 to 27).
					assert_lte(text.split(" ").size(), 30, text)
					assert_false((" " + text.to_lower() + " ").contains(" still "), text)


func test_the_two_leans_do_not_share_lines_outside_duplicitous() -> void:
	for bill_id: String in DataDB.floor_votes.keys():
		if not bill_id.begins_with("BI"):
			continue
		for suit: String in ["Earnest", "Emotional", "Appeal", "Data Driven", "Divisive"]:
			var support := _lines(bill_id, suit, "Support")
			for text: String in _lines(bill_id, suit, "Oppose"):
				assert_false(support.has(text), "%s %s shares: %s" % [bill_id, suit, text])

extends GutTest
## Event text about unnamed people is genderless (Cameron's playtest note, 2026-11-25): "Unless a text is tied to a specific character the text
## needs to be genderless." So no he, she, him, her, his, man, girl and the like in event rows, except in the events about a named character,
## whose gender is theirs: Hanako Okuda (EV74), Ayako Kudo (EV81) and Minister Resu (EV114, EV115). A new event about a named person is added to
## NAMED below; anything else that needs a pronoun should say "they" or the person's role.

const NAMED := ["EV74", "EV81", "EV114", "EV115"]
## Venue lines Cameron wrote with a gendered word on purpose (2026-12-06: "Anything I edit can be allowed; the gates are for Claude's edits"). Add a
## line here when Cameron's own wording trips this check; Claude's own lines still follow the rule.
const CAMERON_ALLOWED_LINES := ["VL044"]
const FORBIDDEN := "\\b(he|she|his|him|himself|herself|her|hers|man|men|woman|women|boy|girl|gentleman|lady|madam|wife|husband|grandson|granddaughter|grandmother|grandfather)\\b"


## The words a trip's story may use for the city's own liaison, who is named in it: { event_id: the forbidden list without that person's
## pronouns }. The other people in the story are unnamed, so every other gendered word still fails.
func _stories_about_a_liaison() -> Dictionary:
	var out := {}
	for landing: Dictionary in DataDB.decision_scenes:
		if not DecisionScenes.is_landing(landing):
			continue
		var liaison := DataDB.get_opponent(str(landing.get("speaker", "")))
		var own := "(she|her|hers|herself)" if str(liaison.get("gender", "")) == "F" else "(he|his|him|himself)"
		var left := RegEx.create_from_string("\\b%s\\b" % own)
		var words := Array(FORBIDDEN.trim_prefix("\\b(").trim_suffix(")\\b").split("|")).filter(func(word: String) -> bool: return left.search(word) == null)
		var rule := RegEx.create_from_string("(?i)\\b(%s)\\b" % "|".join(words))
		for scene: Dictionary in DataDB.decision_scenes:
			var top := scene
			while DecisionScenes.is_follow_up(top):
				top = DecisionScenes.find(DataDB.decision_scenes, str(top["follows"]))
			if top == landing:
				out[str(scene["event_id"])] = rule
	return out


func test_event_text_about_unnamed_people_has_no_gendered_words() -> void:
	var every := RegEx.create_from_string("(?i)" + FORBIDDEN)
	var stories := _stories_about_a_liaison()
	var bad: Array[String] = []
	for table: Array in [DataDB.events, DataDB.event_choices, DataDB.event_options]:
		for row: Dictionary in table:
			var event_id := str(row.get("event_id", ""))
			if NAMED.has(event_id):
				continue
			var rx: RegEx = stories.get(event_id, every)
			for field: String in ["title", "flavor", "choice_text", "result_text", "promise_kept_text", "decline_text"]:
				var text: Variant = row.get(field)
				if text != null and rx.search(str(text)) != null:
					bad.append("%s %s: %s" % [event_id, field, str(text).left(70)])
	var rx := every
	# The same rule for the Office notices and the venue lines (the people in them are not named either).
	for row: Dictionary in DataDB.office_notices:
		if rx.search(str(row.get("text_en", ""))) != null:
			bad.append("%s: %s" % [row.get("notice_id"), str(row.get("text_en", "")).left(70)])
	for row: Dictionary in DataDB.venue_lines:
		var speaker := str(row.get("speaker", "")) if row.get("speaker") != null else ""
		if not speaker.is_empty() and speaker != "area":
			continue   # a line spoken by a named person is tied to that character
		var line_text := str(row.get("text", ""))
		if CAMERON_ALLOWED_LINES.has(str(row.get("line_id", ""))):
			continue
		if line_text.contains("women-only"):
			continue   # a train car's rule (the women-only car), not a person
		if rx.search(line_text) != null:
			bad.append("%s: %s" % [row.get("line_id"), str(row.get("text", "")).left(70)])
	assert_eq(bad, [], "gendered words in text about an unnamed person (say 'they' or the person's role)")


## Visitor reactions are stage directions about the visitor, and visitors have no recorded gender (Cameron, 2026-12-17: Kaede Okuda,
## drawn as a woman, got "his"). So no reaction line uses he, she, his, her or himself/herself until Visitors gain a Gender column.
func test_visitor_reactions_have_no_fixed_gendered_pronouns() -> void:
	var rx := RegEx.create_from_string("(?i)\\b(he|she|his|him|himself|herself|her|hers)\\b")
	var bad: Array[String] = []
	for row: Dictionary in DataDB.visitor_questions:
		for field: String in row.keys():
			if not field.begins_with("reaction_"):
				continue
			var text: Variant = row.get(field)
			if text != null and rx.search(str(text)) != null:
				bad.append("%s %s: %s" % [row.get("question_id"), field, str(text).left(60)])
	assert_eq(bad, [], "gendered pronoun in a visitor reaction (use 'their' or a plain article)")


## Gender on visitors (Cameron, 2026-12-17): M reads he/his, F reads she/her, G or blank reads they/their, in the reaction lines' slots.
func test_visitor_gender_fills_reaction_pronouns() -> void:
	var line := "{They} rolls {their} eyes and fans {themself}. {Their} smile fades."
	assert_eq(RunAccusations.fill_visitor_pronouns(GameState, line, {"gender": "M"}), "He rolls his eyes and fans himself. His smile fades.")
	assert_eq(RunAccusations.fill_visitor_pronouns(GameState, line, {"gender": "F"}), "She rolls her eyes and fans herself. Her smile fades.")
	assert_eq(RunAccusations.fill_visitor_pronouns(GameState, line, {"gender": "G"}), "They rolls their eyes and fans themself. Their smile fades.")
	assert_eq(RunAccusations.fill_visitor_pronouns(GameState, line, {}), "They rolls their eyes and fans themself. Their smile fades.")


func test_every_reaction_slot_is_one_the_game_fills() -> void:
	var rx := RegEx.create_from_string("\\{([A-Za-z_]+)\\}")
	var known := ["they", "their", "them", "themself", "They", "Their", "Them"]
	var bad: Array[String] = []
	for row: Dictionary in DataDB.visitor_questions:
		for field: String in row.keys():
			if field.begins_with("reaction_") and row.get(field) != null:
				for m in rx.search_all(str(row[field])):
					if not known.has(m.get_string(1)):
						bad.append("%s %s: %s" % [row.get("question_id"), field, m.get_string(0)])
	assert_eq(bad, [], "a reaction slot the game does not fill")


func test_visitor_and_area_gender_is_m_f_g_or_blank() -> void:
	for table: Array in [DataDB.visitors, DataDB.area_characters]:
		for row: Dictionary in table:
			var g: Variant = row.get("gender")
			assert_true(g == null or ["M", "F", "G"].has(g), "Gender %s on %s" % [str(g), str(row.get("visitor_id", row.get("character_id")))])

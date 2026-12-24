extends GutTest
## "The" before a name in a sentence (2026-12-24, Cameron): {the bill} in a Text row, with the names that never take it in one row.


func test_a_row_can_ask_for_the_before_a_name() -> void:
	var words := Phrase.new({"a": "your vote on {the bill}", "b": "{The party} supports this bill.", Phrase.WITHOUT_THE_KEY: "Butsutou; Joining *"})
	assert_eq(words.say("a", {"bill": "Carbon Levy Act"}), "your vote on the Carbon Levy Act")
	assert_eq(words.say("a", {"bill": "Joining the CPTPP"}), "your vote on Joining the CPTPP")
	assert_eq(words.say("b", {"party": "Frontier Party"}), "The Frontier Party supports this bill.")
	assert_eq(words.say("b", {"party": "Butsutou"}), "Butsutou supports this bill.")
	assert_eq(words.with_the("Carbon Levy Act, Butsutou, The Rokkasho Question"), "the Carbon Levy Act, Butsutou, The Rokkasho Question")


func test_every_exception_names_something_real() -> void:
	var names: Array[String] = []
	for row: Dictionary in DataDB.boosters:
		names.append(str(row["name_en"]))
	for row: Dictionary in DataDB.parties:
		names.append(str(row["name"]))
	for entry: String in Text.say(Phrase.WITHOUT_THE_KEY).split(";"):
		if not entry.strip_edges().ends_with("*"):
			assert_has(names, entry.strip_edges())


func test_a_topics_title_reads_as_a_headline() -> void:
	var title := str((DataDB.topics.values()[0] as Dictionary)["bill_name"])
	assert_string_ends_with(Text.say("record.cause_stance_drift", {"bill": title}), " " + title)
	assert_false(Text.say("record.cause_stance_drift", {"bill": title}).contains("the " + title))

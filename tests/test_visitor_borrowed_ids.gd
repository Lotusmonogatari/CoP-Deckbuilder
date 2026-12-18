extends GutTest
## A Visitors row may carry any character ID (CA, CB, DI, VEN, AC, OP), not only VI: the exporter fills the
## blank name, Japanese name, romaji, role and gender from the tab that owns the ID. These tests read the
## exported rows, so they hold whichever people Cameron adds.


func test_every_visitor_has_a_name_and_a_picture_folder() -> void:
	for row: Dictionary in DataDB.visitors:
		var id := str(row.get("visitor_id", ""))
		assert_false(str(row.get("name_en", "")).is_empty(), "%s has a name" % id)
		assert_false(ArtLoader.character_folder(id).is_empty(), "%s has a picture folder" % id)


func test_an_accuser_visitor_borrows_the_accusers_tab() -> void:
	for row: Dictionary in DataDB.visitors:
		var id := str(row.get("visitor_id", ""))
		if not id.begins_with("AC"):
			continue
		var accuser: Dictionary = {}
		for a: Dictionary in DataDB.accusers:
			if str(a.get("accuser_id", "")) == id:
				accuser = a
		assert_false(accuser.is_empty(), "%s is an accuser" % id)
		if str(row.get("name_en", "")) == str(accuser.get("accuser", "")):
			assert_string_contains(str(row.get("title", "")), str(accuser.get("title", "")))

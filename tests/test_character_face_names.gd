extends GutTest
## Every picture of a protagonist or an opponent is named {ID}_{face}.png (a protagonist's outfit variant {ID}_RED_{face}.png, a floor
## vote head shot {ID}_{face}_head.png or {ID}_head_{face}.png), and {face} is one of the words the game asks for. A misspelling
## (OP110_guading.png, found 2026-12-03) is never asked for, so the face silently fell back to neutral.

const FACES := ["neutral", "attacking", "guarding", "gaining", "damaged", "defeated", "victory"]


func _check_folder(kind: String) -> void:
	var folder := ArtLoader.folder(kind)
	var dir := DirAccess.open(folder)
	assert_not_null(dir, "the %s folder opens" % kind)
	if dir == null:
		return
	var pattern := RegEx.create_from_string("^[A-Z]+[0-9]+(_RED)?(_head)?_([A-Za-z]+?)(_head)?\\.png$")
	for file_name: String in dir.get_files():
		if not file_name.ends_with(".png"):
			continue
		var found := pattern.search(file_name)
		assert_not_null(found, "%s is named {ID}_{face}.png" % file_name)
		if found != null:
			assert_true(FACES.has(found.get_string(3).to_lower()), "%s: '%s' is not one of the faces %s" % [file_name, found.get_string(3), FACES])


func test_opponent_pictures_use_the_game_s_face_words() -> void:
	_check_folder("opponent")


func test_protagonist_pictures_use_the_game_s_face_words() -> void:
	_check_folder("protagonist")

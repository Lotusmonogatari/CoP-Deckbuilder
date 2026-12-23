extends GutTest
## A new game must start clean: nothing the last run left behind may reach it (2026-12-23). Every saved field is
## given a value no fresh run has, a new run is started, and no field may still hold that value. A field added to
## the saved list and forgotten in start_new_run() fails here by name.

var _saved: Dictionary


func before_each() -> void:
	_saved = GameState.to_save()


func after_each() -> void:
	GameState.load_save(_saved)


func _spoiled(value: Variant) -> Variant:
	match typeof(value):
		TYPE_BOOL:
			return not value
		TYPE_INT:
			return int(value) + 7919
		TYPE_FLOAT:
			return float(value) + 7919.5
		TYPE_STRING:
			return "left by the last run"
		TYPE_DICTIONARY:
			return {"left by the last run": 1}
		TYPE_ARRAY:
			var list: Array = (value as Array).duplicate()
			list.clear()
			if list.is_typed() and list.get_typed_builtin() == TYPE_DICTIONARY:
				list.append({"left by the last run": 1})
			else:
				list.append("left by the last run")
			return list
	return value


func test_nothing_from_the_last_run_reaches_a_new_one() -> void:
	GameState.start_new_run("PC01")
	var spoiled: Dictionary = {}
	for field: String in GameState._SAVED_FIELDS:
		var bad: Variant = _spoiled(GameState.get(field))
		if typeof(bad) == TYPE_BOOL and bool(bad) == bool(GameState.get(field)):
			continue
		GameState.set(field, bad)
		spoiled[field] = bad.duplicate(true) if bad is Dictionary or bad is Array else bad
	GameState.start_new_run("PC01")
	var left: Array[String] = []
	for field: String in spoiled:
		var now: Variant = GameState.get(field)
		if typeof(now) == typeof(spoiled[field]) and now == spoiled[field]:
			left.append(field)
	assert_gt(spoiled.size(), 100, "the sweep covers the saved fields")
	assert_eq(left, [] as Array[String], "fields a new run did not reset: %s" % ", ".join(left))

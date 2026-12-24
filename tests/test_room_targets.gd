extends GutTest
## Bonuses find their rooms by type (RoomTargets.gd, 2026-12-24), so a new room is covered without touching any bonus.


func test_a_target_matches_by_type_by_committee_or_by_id() -> void:
	var hall := {"stage_id": "ST900", "stage_type": "Town Hall", "committee": null}
	var finance := {"stage_id": "ST901", "stage_type": "Committee", "committee": "Finance"}
	assert_true(RoomTargets.covers(["TYPE:Town Hall"] as Array[String], hall))
	assert_false(RoomTargets.covers(["TYPE:Town Hall"] as Array[String], finance))
	assert_true(RoomTargets.covers(["COMMITTEE:Finance"] as Array[String], finance))
	assert_false(RoomTargets.covers(["COMMITTEE:War"] as Array[String], finance))
	assert_true(RoomTargets.covers(["TYPE:Caucus", "ST900"] as Array[String], hall), "any one entry is enough")


func test_a_blank_room_is_never_covered_by_a_type() -> void:
	assert_false(RoomTargets.covers(["TYPE:", "COMMITTEE:", ""] as Array[String], {"stage_id": "", "stage_type": null, "committee": null}))


func test_every_battle_room_has_a_type_and_every_committee_says_which() -> void:
	for stage: Dictionary in DataDB.stages:
		if str(stage.get("mode", "")) == "Combat":
			assert_false(str(stage.get("stage_type", "") if stage.get("stage_type") != null else "").is_empty(), "%s has a Stage Type" % stage["stage_id"])
		if stage.get("stage_type") == "Committee":
			assert_not_null(stage.get("committee"), "%s says which committee" % stage["stage_id"])


## A copied room keeps its family's type: the room whose picture it borrows is the generic room it was built from.
func test_a_room_built_from_a_generic_room_gets_the_generic_rooms_backings() -> void:
	for modifier: Dictionary in DataDB.modifiers:
		if not [ModifierEffects.STAGE_START_BONUS, ModifierEffects.HAND_SIZE_BONUS, ModifierEffects.GAFFE_LIMIT_BONUS].has(ModifierEffects.type_of(modifier)):
			continue
		var targets := ModifierEffects.targets_of(modifier)
		for stage: Dictionary in DataDB.stages:
			var family := DataDB.get_stage(str(stage.get("background_id", "")))
			if family.is_empty() or family.get("stage_type") != stage.get("stage_type"):
				continue
			assert_eq(RoomTargets.covers(targets, stage), RoomTargets.covers(targets, family), "%s in %s" % [modifier["mod_id"], stage["stage_id"]])

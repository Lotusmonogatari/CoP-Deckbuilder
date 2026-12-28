extends GutTest
## Where art is looked for (data/art.json, ArtLoader).


func test_each_kind_of_character_has_its_own_folder() -> void:
	assert_eq(ArtLoader.character_folder("PC01"), ArtLoader.folder("protagonist"))
	assert_eq(ArtLoader.character_folder("OP03"), ArtLoader.folder("opponent"))
	assert_eq(ArtLoader.character_folder("SF02"), ArtLoader.folder("staff"))
	assert_eq(ArtLoader.character_folder("VI01"), ArtLoader.folder("visitor"))
	# Journalists are opponents.json rows now (Role=Journalist), no separate
	# folder or ID prefix of their own (2026-09-26 pull) — OP110 (a real
	# journalist) goes with the opponents, same as any other OPxx.
	assert_eq(ArtLoader.character_folder("OP110"), ArtLoader.folder("opponent"))


func test_a_committee_members_name_goes_with_the_opponents() -> void:
	assert_eq(ArtLoader.character_folder("Member Tanaka"), ArtLoader.folder("opponent"))


func test_the_file_a_placeholder_asks_for() -> void:
	assert_eq(ArtLoader.expected_character_path("OP03", "guarding"),
		ArtLoader.folder("opponent") + "OP03_guarding.png")


func test_the_five_expressions_are_the_ones_the_art_file_lists() -> void:
	assert_eq(DataDB.art.get("expressions"),
		[ArtLoader.NEUTRAL, ArtLoader.ATTACKING, ArtLoader.GUARDING, ArtLoader.GAINING, ArtLoader.DAMAGED])


func test_a_missing_face_falls_back_to_neutral_in_the_end() -> void:
	assert_eq(ArtLoader.expression_chain("attacking"), ["attacking", "neutral"] as Array[String])
	assert_eq(ArtLoader.expression_chain("defeated"), ["defeated", "damaged", "neutral"] as Array[String])
	assert_eq(ArtLoader.expression_chain("neutral"), ["neutral"] as Array[String])


func test_art_that_is_not_drawn_gives_a_placeholder_not_nothing() -> void:
	assert_eq(ArtLoader.character_path("OP99", "attacking"), "")
	assert_not_null(ArtLoader.character("OP99", "attacking"))
	assert_not_null(ArtLoader.card("C999"))
	assert_not_null(ArtLoader.background("ST99"))


# ---------------------------------------------------------------------------
# Stage outfits (entirely optional, 2026-09-27) — a character can have one
# drawing for one room, without anything else needing to change.
# ---------------------------------------------------------------------------

func test_a_stage_id_is_tried_before_the_plain_file_of_the_same_expression() -> void:
	var candidates := ArtLoader.character_path_candidates("OP03", "attacking", "ST04")
	var folder := ArtLoader.folder("opponent")
	var stage_specific := candidates.find(folder + "OP03_ST04_attacking.png")
	var plain := candidates.find(folder + "OP03_attacking.png")
	assert_gte(stage_specific, 0, "the stage outfit is offered at all")
	assert_gte(plain, 0, "the plain drawing is still offered")
	assert_lt(stage_specific, plain, "the stage outfit comes first")


func test_a_plain_drawing_of_the_right_expression_still_beats_a_stage_outfit_of_the_wrong_one() -> void:
	# neutral (fallback) should never be offered, stage-specific or not,
	# before the plain RIGHT expression — expression_chain() order still
	# governs which expression is tried first.
	var candidates := ArtLoader.character_path_candidates("OP03", "attacking", "ST04")
	var folder := ArtLoader.folder("opponent")
	var plain_attacking := candidates.find(folder + "OP03_attacking.png")
	var stage_neutral := candidates.find(folder + "OP03_ST04_neutral.png")
	assert_gte(stage_neutral, 0)
	assert_lt(plain_attacking, stage_neutral)


func test_no_stage_id_means_no_stage_candidates_at_all() -> void:
	for candidate: String in ArtLoader.character_path_candidates("OP03", "attacking"):
		assert_false(candidate.contains("_ST"), candidate)


func test_a_stage_id_with_nothing_drawn_for_it_still_falls_back_cleanly() -> void:
	assert_eq(ArtLoader.character_path("OP99", "attacking", "ST04"), "")
	assert_not_null(ArtLoader.character("OP99", "attacking", "ST04"))


# ---------------------------------------------------------------------------
# PlaceholderArt's own art draws behind any child already in the scene
# (regression: the battle screen's "you" chip was hidden by the opponent
# portrait's own texture, which used to always land on top — 2026-09-27).
# ---------------------------------------------------------------------------

func test_the_art_and_label_are_always_the_back_two_children() -> void:
	var art := PlaceholderArt.new()
	var pretend_static_child := Control.new()
	pretend_static_child.name = "AlreadyThere"
	art.add_child(pretend_static_child)
	add_child_autofree(art)   # enters the tree -> _ready() -> _build()
	assert_eq(art.get_child_count(), 3)
	assert_eq(art.get_child(2).name, "AlreadyThere",
		"a child present before _build() runs stays in front of the art")


# ---------------------------------------------------------------------------
# Cosmetic packages (2026-09-28) — a bought-and-equipped outfit/background
# variant, resolved automatically from GameState.active_cosmetics, never
# passed explicitly by a call site. See CosmeticPieces.gd.
# ---------------------------------------------------------------------------

var _active_cosmetics_before: Dictionary = {}

# The workbook's own CP01/CP02 seed rows were removed 2026-09-30 (nothing
# to sell yet); these two fixtures stand in for them for this file's own
# duration, injected straight into DataDB the same way
# floor_vote_driver.gd/level_intro_driver.gd fake a row for a table that
# has nothing real in it.
const _FIXTURE_OUTFIT_BG := {"package_id": "CPTEST1", "outfit_variant": "RED",
	"background_variant": "UPGRADED"}
const _FIXTURE_MUSIC_ONLY := {"package_id": "CPTEST2", "music_office_sound": "music_office_test"}


func before_each() -> void:
	_active_cosmetics_before = GameState.active_cosmetics.duplicate(true)
	DataDB.cosmetic_packages.append(_FIXTURE_OUTFIT_BG)
	DataDB.cosmetic_packages.append(_FIXTURE_MUSIC_ONLY)
	DataDB._cosmetic_packages_by_id = DataDB._index(DataDB.cosmetic_packages, "package_id")


func after_each() -> void:
	GameState.active_cosmetics = _active_cosmetics_before
	DataDB.cosmetic_packages = DataDB.cosmetic_packages.filter(
		func(p: Dictionary) -> bool: return str(p.get("package_id", "")).begins_with("CPTEST") == false)
	DataDB._cosmetic_packages_by_id = DataDB._index(DataDB.cosmetic_packages, "package_id")


func test_an_explicit_variant_is_tried_before_stage_and_plain_candidates() -> void:
	var candidates := ArtLoader.character_path_candidates("OP03", "attacking", "ST04", "RED")
	var folder := ArtLoader.folder("opponent")
	var variant_stage := candidates.find(folder + "OP03_RED_ST04_attacking.png")
	var variant_plain := candidates.find(folder + "OP03_RED_attacking.png")
	var stage_only := candidates.find(folder + "OP03_ST04_attacking.png")
	assert_gte(variant_stage, 0)
	assert_gte(variant_plain, 0)
	assert_lt(variant_stage, variant_plain, "the variant's own stage outfit comes first")
	assert_lt(variant_plain, stage_only, "any variant candidate beats a plain stage outfit")


func test_no_variant_means_no_variant_candidates_at_all() -> void:
	for candidate: String in ArtLoader.character_path_candidates("OP03", "attacking"):
		assert_false(candidate.contains("_RED_"), candidate)


func test_an_equipped_outfit_only_ever_applies_to_the_current_protagonists_own_id() -> void:
	GameState.active_cosmetics = {CosmeticPieces.OUTFIT: "CPTEST1"}   # outfit_variant RED
	var protagonist_id := str(DataDB.player.get("player_id", ""))
	assert_eq(ArtLoader._outfit_variant(protagonist_id), "RED",
		"the protagonist's own portrait picks up the equipped outfit")
	assert_eq(ArtLoader._outfit_variant("OP03"), "",
		"an opponent never picks up the player's own cosmetic")
	assert_eq(ArtLoader._outfit_variant(""), "")


func test_no_outfit_equipped_means_the_plain_chain_unchanged() -> void:
	GameState.active_cosmetics = {}
	var protagonist_id := str(DataDB.player.get("player_id", ""))
	assert_false(ArtLoader.character_path(protagonist_id, "attacking").contains("_RED_"))


func test_an_equipped_background_only_ever_applies_to_office() -> void:
	GameState.active_cosmetics = {CosmeticPieces.BACKGROUND: "CPTEST1"}   # background_variant UPGRADED
	assert_eq(ArtLoader._background_variant("OFFICE"), "UPGRADED")
	assert_eq(ArtLoader._background_variant("ST02"), "",
		"a plain stage is never touched by the Office's own variant")
	# Real art or not, background() never comes back empty — either the
	# drawn OFFICE_UPGRADED.png/OFFICE.png, or a placeholder if neither is.
	assert_not_null(ArtLoader.background("OFFICE"))
	assert_not_null(ArtLoader.background("ST02"))


func test_a_music_only_package_never_touches_the_outfit_or_background_slots() -> void:
	GameState.active_cosmetics = {CosmeticPieces.MUSIC: "CPTEST2"}   # music-only package
	var protagonist_id := str(DataDB.player.get("player_id", ""))
	var with_music_only := ArtLoader.character_path(protagonist_id, "attacking")
	var office_with_music_only := ArtLoader.background_path("OFFICE")
	GameState.active_cosmetics = {}
	var with_nothing_equipped := ArtLoader.character_path(protagonist_id, "attacking")
	var office_with_nothing_equipped := ArtLoader.background_path("OFFICE")
	assert_eq(with_music_only, with_nothing_equipped,
		"CPTEST2 has no outfit_variant, so the plain (no-variant) chain is untouched")
	assert_eq(office_with_music_only, office_with_nothing_equipped,
		"CPTEST2 has no background_variant, so the Office background is untouched")


func test_a_plain_id_picture_is_the_last_resort_for_any_expression() -> void:
	var candidates := ArtLoader.character_path_candidates("SF01", "attacking")
	assert_eq(candidates[candidates.size() - 2], "res://assets/characters/staff/SF01.png")
	assert_true(candidates.find("res://assets/characters/staff/SF01_neutral.png")
		< candidates.find("res://assets/characters/staff/SF01.png"), "a tagged face still wins")


func test_the_real_staff_portraits_resolve_without_an_expression_tag() -> void:
	assert_eq(ArtLoader.character_path("SF01", "damaged"), "res://assets/characters/staff/SF01.png")


func test_an_undrawn_outside_scene_shows_the_town_hall() -> void:
	var fallback := "res://assets/backgrounds/%s.png" % str(DataDB.art.get("outdoor_background_fallback", ""))
	assert_eq(ArtLoader.background_path("OUT_NEVER_DRAWN"), fallback)
	assert_eq(ArtLoader.background_path(str(DataDB.art.get("outdoor_background_fallback", ""))), fallback)
	assert_eq(ArtLoader.background_path("NOT_A_SCENE"), "", "only OUT_ ids borrow the Town Hall")


func test_every_outside_scene_has_a_label_keywords_and_a_place() -> void:
	var scenes: Dictionary = DataDB.art.get("outdoor_scenes", {})
	assert_gt(scenes.size(), 0)
	for id: String in scenes.keys():
		assert_true(id.begins_with(str(DataDB.art.get("outdoor_background_prefix", "?"))), id)
		for field in ["label", "keywords", "place", "mood"]:
			assert_true(scenes[id].has(field), "%s lacks %s" % [id, field])


func test_a_screen_with_no_base_picture_keeps_its_flat_panel() -> void:
	# 2026-10-31: BASE_<SCREEN>.png, else BASE.png, else nothing (no placeholder).
	# With BASE.png drawn, an unknown screen falls back to it; without, to nothing.
	if not BaseImage.path_for("NO_SUCH_SCREEN").is_empty():
		assert_string_ends_with(BaseImage.path_for("NO_SUCH_SCREEN"), "BASE.png",
			"an unknown screen uses the shared base picture")
		return
	if BaseImage.path_for("NO_SUCH_SCREEN").is_empty():
		var screen := Control.new()
		var panel := ColorRect.new()
		panel.name = "BackgroundPanel"
		panel.color = Color(0.05, 0.05, 0.07, 1)
		screen.add_child(panel)
		add_child_autofree(screen)
		assert_null(BaseImage.install(screen, "NO_SUCH_SCREEN"))
		assert_eq(panel.color.a, 1.0, "the panel stays opaque with no base picture")


func test_a_picture_named_with_a_capital_expression_is_found() -> void:
	# OP10's pictures were uploaded as OP10_NEUTRAL.png (2026-11-30); the loader must find them as well as the documented lower-case names.
	var candidates := ArtLoader.character_path_candidates("OP10", "neutral")
	assert_true(candidates.has("res://assets/characters/opponents/OP10_NEUTRAL.png"), "the capital spelling is tried")
	assert_lt(candidates.find("res://assets/characters/opponents/OP10_neutral.png"), candidates.find("res://assets/characters/opponents/OP10_NEUTRAL.png"), "lower case first")
	# The OP10 pictures themselves were then renamed to the documented lower case (2026-11-30, Cameron); both spellings still load.
	assert_eq(ArtLoader.character_path("OP10", "neutral"), "res://assets/characters/opponents/OP10_neutral.png", "OP10's picture is found")
	assert_eq(ArtLoader.character_path("OP10", "attacking"), "res://assets/characters/opponents/OP10_attacking.png")


# --- Head shots for the floor vote (2026-12-01, Cameron: OP91_head_neutral.png, three faces, 1024 x 1024) -------------------------------------

func test_head_shots_are_found_in_either_name_order() -> void:
	# OP10's were uploaded as OP10_neutral_head.png; the documented order is OP10_head_neutral.png. Both are read.
	assert_eq(ArtLoader.head_path("OP10", "gaining"), "res://assets/characters/opponents/OP10_gaining_head.png")
	assert_eq(ArtLoader.head_path("OP10", "attacking"), "res://assets/characters/opponents/OP10_attacking_head.png")
	# A person with no head shot drawn yet (read from the art folder, not typed: pictures keep arriving).
	var undrawn := ""
	for opponent: Dictionary in DataDB.opponents:
		if ArtLoader.head_path(str(opponent["opp_id"]), "neutral") == "":
			undrawn = str(opponent["opp_id"])
			break
	assert_ne(undrawn, "", "some opponent still has no head shot")
	assert_eq(ArtLoader.head_path(undrawn, "neutral"), "", "no head shot of %s is drawn yet" % undrawn)


func test_a_leader_with_only_a_full_body_picture_still_shows_it_on_the_floor_vote() -> void:
	var art := PlaceholderArt.new()
	art.kind = PlaceholderArt.Kind.CHARACTER
	art.art_id = "OP01"
	art.expression = "gaining"
	art.head = true
	add_child_autofree(art)
	assert_false(art.is_placeholder(), "the full-body picture is the fallback")
	assert_eq(art._found_path(), "res://assets/characters/opponents/OP01_gaining.png")


func test_the_party_disc_still_appears_for_a_leader_with_nothing_drawn() -> void:
	assert_true(PartyDiscView.has_portrait("OP10"))
	var undrawn := ""
	for opponent: Dictionary in DataDB.opponents:
		if not PartyDiscView.has_portrait(str(opponent["opp_id"])):
			undrawn = str(opponent["opp_id"])
			break
	assert_ne(undrawn, "", "some opponent has no picture of either kind yet")
	assert_false(PartyDiscView.has_portrait(undrawn), "no picture of either kind yet")


func test_a_full_body_fallback_is_not_given_the_head_frame() -> void:
	var art := PlaceholderArt.new()
	art.kind = PlaceholderArt.Kind.CHARACTER
	art.art_id = "OP01"
	art.head = true
	art.head_ring = Color(1, 0, 0)
	add_child_autofree(art)
	assert_null(art.get_node("TextureRect").material if art.has_node("TextureRect") else null, "no head shot is drawn, so no round frame")


func test_somebody_undrawn_is_a_figure_with_a_name_in_the_party_color() -> void:
	var person: Dictionary = {}
	for row: Dictionary in DataDB.opponents:
		if ArtLoader.character_path(str(row["opp_id"])).is_empty() and row.get("party") != null:
			person = row
			break
	if person.is_empty():
		pass_test("everybody is drawn")
		return
	var id := str(person["opp_id"])
	assert_eq(StandInFigure.name_of(id), str(person["name"]))
	assert_eq(StandInFigure.colour_of(id), PartyDisplay.color_for(DataDB.get_party(str(person["party"]))))
	var picture := ArtLoader.character(id)
	assert_gt(picture.get_height(), picture.get_width(), "a standing figure, not a square")
	assert_eq(picture, ArtLoader.character(id), "drawn once")
	var art := PlaceholderArt.new()
	art.kind = PlaceholderArt.Kind.CHARACTER
	art.art_id = id
	add_child_autofree(art)
	assert_true(art.is_placeholder())
	assert_true(art._label.text.begins_with(str(person["name"])), "the name comes first")


func test_an_id_nobody_has_still_gets_a_plain_figure() -> void:
	assert_eq(StandInFigure.name_of("ZZ99"), "")
	assert_eq(StandInFigure.colour_of("ZZ99"), StandInFigure.PLAIN)

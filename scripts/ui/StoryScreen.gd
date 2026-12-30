class_name StoryScreen
extends Control
## The short story before a beginner's first arena (2026-12-30, Cameron): three pages, each a picture with one card at its foot. The
## last page names the gauntlet that follows and what it costs, and leads straight into it. Skipping goes to the same place.
##
## Page 2 is the protagonist's own blurb from the workbook, so each of the four has their own.

const TITLE_ART := "TITLE"
const ARGUING_ART := "ST20"

var _page := 0
var _card: LessonCard = null
var _picture: PlaceholderArt
var _person: PlaceholderArt


func _ready() -> void:
	SceneChange.warm(StageRouting.BATTLE_SCENE)
	_picture = PlaceholderArt.new()
	_picture.name = "Picture"
	_picture.kind = PlaceholderArt.Kind.BACKGROUND
	_picture.show_label = false
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_picture)
	_person = PlaceholderArt.new()
	_person.name = "Person"
	_person.kind = PlaceholderArt.Kind.CHARACTER
	_person.art_id = str(DataDB.player.get("player_id", ""))
	_person.expression = "neutral"
	_person.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_person)
	Audio.play_music("music_title")
	_show_page()


## The pages as plain data ({title, body, art}); How to Play lists the same words.
static func pages() -> Array[Dictionary]:
	var me := DataDB.player
	var first := RunBeginner.first_gauntlet()
	return [
		{"title": Text.say("beginner.story_1_title"), "body": Text.say("beginner.story_1_body", {"seats": HowToPlayPanel.data_tokens().get("seats", 0)}), "art": TITLE_ART},
		{"title": Text.say("beginner.story_2_title", {"name": str(me.get("name_en", "")), "party": PartyDisplay.party_name(me)}),
			"body": str(me.get("blurb", "")), "art": "DISTRICT_OFFICE_" + str(me.get("player_id", "")), "person": true},
		{"title": Text.say("beginner.story_3_title"), "body": Text.say("beginner.story_3_body"), "art": ARGUING_ART,
			"note": Text.say("beginner.story_3_first", {"name": str(first.get("description", "")), "hours": RunOffices.level_total_hours(GameState, first)})},
	]


func _show_page() -> void:
	var all := pages()
	var page := all[_page]
	_picture.art_id = str(page["art"])
	_person.visible = bool(page.get("person", false))
	if _card != null:
		_card.queue_free()
	var rows: Array[Control] = [LessonCard.words(str(page["body"]))]
	if page.has("note"):
		rows.append(LessonCard.words(str(page["note"]), "SmallLabel"))
	_card = LessonCard.make(Text.say("beginner.story_count", {"n": _page + 1, "count": all.size()}), str(page["title"]), rows)
	_card.add_button("SkipStory", Text.say("beginner.story_skip"), _finish, false)
	_card.add_button("ContinueStory", Text.say("beginner.continue"), _next, true)
	add_child(_card)
	_place()


## The words wrap a frame after the card has its width, so it is placed every frame: cheap, and right at any text size.
func _process(_delta: float) -> void:
	_place()


func _place() -> void:
	if _card == null:
		return
	_card.place(size, Rect2())
	# The person stands on the card's top edge, their face and hands clear of it.
	var room := _card.position.y + 60.0
	_person.position = Vector2(0.0, size.y * 0.1)
	_person.size = Vector2(size.x, maxf(room - _person.position.y, 100.0))


func _next() -> void:
	if _page + 1 < pages().size():
		_page += 1
		_show_page()
	else:
		_finish()


func _finish() -> void:
	set_process(false)
	RunBeginner.story_told(GameState)
	if RunBeginner.start_first_gauntlet(GameState):
		SceneChange.to(get_tree(), StageRouting.scene_for(GameState.level_runner.current_stage()))
	else:
		SaveManager.autosave()
		SceneChange.to(get_tree(), StageRouting.OFFICE_SCENE)

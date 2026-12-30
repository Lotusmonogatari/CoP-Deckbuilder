class_name LessonCard
extends PanelContainer
## The card the beginner section speaks from: a small green tag, a heading, a few lines, and one or two buttons in a row
## (2026-12-30). The story pages, the steps of the guided arena, and the small cards all use this one, so they look alike in every
## style. It draws what it is given and knows nothing about the run.

## The space kept free at each side of the screen.
const SIDE := 40.0

var _column: VBoxContainer
var _buttons: HBoxContainer


## `rows` are Controls for the body. Add the buttons with add_button, the way on last.
static func make(tag_text: String, title: String, rows: Array[Control]) -> LessonCard:
	var card := LessonCard.new()
	var look := OfficeFrameStyles.look()
	card.name = "LessonCard"
	card.add_theme_stylebox_override("panel", LevelBriefingStyles.card_box(look))
	card.theme = OfficeFrameStyles.card_theme(look)
	card._column = VBoxContainer.new()
	card._column.add_theme_constant_override("separation", 18)
	card.add_child(card._column)
	var tag := PopupCardStyles.tag(look, tag_text, PopupCardStyles.GOOD)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	card._column.add_child(tag)
	card._column.add_child(words(LevelBriefingStyles.title_text(look, title), "HeaderLabel"))
	for row: Control in rows:
		card._column.add_child(row)
	card._buttons = HBoxContainer.new()
	card._buttons.add_theme_constant_override("separation", 18)
	card._column.add_child(card._buttons)
	return card


## A line that wraps to the card, whatever its width.
static func words(text: String, variation: String = "") -> Label:
	var label := UiKit.line(text, variation)
	label.custom_minimum_size.x = 0.0
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func add_button(node_name: String, text: String, on_press: Callable, way_on: bool) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	ConversationStyles.dress_button(button, OfficeFrameStyles.look(), way_on)
	button.pressed.connect(Haptics.confirm)
	button.pressed.connect(on_press)
	_buttons.add_child(button)
	return button


## Takes the width of `screen` less its sides, and the height its words need; `hole` is what it must not cover (an empty one: the card
## sits at the foot). It goes under the hole when it fits there, else above it, else as low as it can.
func place(screen: Vector2, hole: Rect2) -> void:
	var insets: Dictionary = Layout.insets
	var width := screen.x - 2.0 * SIDE - float(insets["left"]) - float(insets["right"])
	custom_minimum_size.x = width
	var height := get_combined_minimum_size().y
	size = Vector2(width, height)
	var top := SIDE + float(insets["top"])
	var foot := screen.y - SIDE * 1.5 - float(insets["bottom"])
	var y := foot - height
	if hole.has_area():
		if hole.end.y + SIDE + height <= foot:
			y = hole.end.y + SIDE
		elif hole.position.y - SIDE - height >= top:
			y = hole.position.y - SIDE - height
	position = Vector2(SIDE + float(insets["left"]), maxf(y, top))

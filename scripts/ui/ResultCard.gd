class_name ResultCard
extends RefCounted
## The end of a room as one card over the dimmed room (P14 for the arena, 2026-11-20; every other room since 2027-01-01, Cameron: the floor
## vote, Office Hours, a member visit, and a lobbyist's trade still ended on plain dark panels). It changes the dress of the nodes the scene
## already has, and puts a card round their column; names, order, and signals stay. Draws only.


## The card round `column`, made the first time and dressed in the look in use.
static func around(column: Control, look: Dictionary) -> PanelContainer:
	var card := column.get_parent() as PanelContainer
	if card == null or card.name != "OutcomeCard":
		var holder := column.get_parent()
		card = PanelContainer.new()
		card.name = "OutcomeCard"
		holder.add_child(card)
		# Taking a node out of the tree clears its owner, and the screen finds these nodes by their unique names (%OutcomeClose),
		# which only resolve through the owner: put it back on the column and everything under it.
		var scene_owner := column.owner
		var moved: Array[Node] = [column]
		moved.append_array(column.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node.owner != null))
		holder.remove_child(column)
		card.add_child(column)
		for node: Node in moved:
			node.owner = scene_owner
	card.add_theme_stylebox_override("panel", LevelBriefingStyles.card_box(look))
	card.theme = OfficeFrameStyles.card_theme(look)
	return card


## Dresses `panel`: the scrim over the room, the card round `title`'s column, and `way_on` as its one button. `tag` is the kind of ending
## ("" for none), `kind` its colour (PopupCardStyles).
static func dress(panel: PanelContainer, title: Label, way_on: Button, tag: String = "", kind: String = PopupCardStyles.ACCENT) -> void:
	var look := OfficeFrameStyles.look()
	panel.add_theme_stylebox_override("panel", scrim_box())
	var column := title.get_parent() as Control
	around(column, look)
	var old := column.get_node_or_null("PopupTag")
	if old != null:
		column.remove_child(old)
		old.queue_free()
	if not tag.is_empty():
		var chip := PopupCardStyles.tag(look, tag, kind)
		chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		column.add_child(chip)
		column.move_child(chip, 0)
	if CityLook.active():
		CityLook.glow(title, "display", "title", "title_glow", true)
	ConversationStyles.dress_button(way_on, look, true)
	way_on.custom_minimum_size.y = maxf(way_on.custom_minimum_size.y, OfficeFrameStyles.touch_height())


static func scrim_box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = PopupCardStyles.scrim()
	return box

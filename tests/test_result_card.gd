extends GutTest
## The end of every room is one card in the look in use, over the dimmed room (2027-01-01, Cameron: four rooms still ended on a dark panel).

func after_each() -> void:
	UiStyle.trying = ""


func _panel() -> Dictionary:
	var panel := PanelContainer.new()
	var column := VBoxContainer.new()
	column.name = "Column"
	var title := Label.new()
	title.name = "Title"
	var way_on := Button.new()
	way_on.name = "WayOn"
	panel.add_child(column)
	column.add_child(title)
	column.add_child(way_on)
	for node: Node in [column, title, way_on]:
		node.owner = panel
		node.unique_name_in_owner = true
	add_child_autofree(panel)
	return {"panel": panel, "column": column, "title": title, "way_on": way_on}


func test_the_column_gets_one_card_however_often_it_is_dressed() -> void:
	for look: String in [UiStyles.LIVING_OFFICE, UiStyles.BROADCAST, UiStyles.WOODBLOCK]:
		UiStyle.trying = look
		var parts := _panel()
		var panel := parts["panel"] as PanelContainer
		ResultCard.dress(panel, parts["title"], parts["way_on"], "Won")
		ResultCard.dress(panel, parts["title"], parts["way_on"], "Lost")
		assert_eq(panel.get_child_count(), 1, look)
		assert_eq(str((parts["column"] as Node).get_parent().name), "OutcomeCard", look)
		assert_eq(panel.find_children("PopupTag*", "", true, false).filter(func(node: Node) -> bool: return not node.is_queued_for_deletion()).size(),
			1, look + ": one tag")


func test_the_screen_still_finds_its_nodes_by_name() -> void:
	var parts := _panel()
	var panel := parts["panel"] as PanelContainer
	ResultCard.dress(panel, parts["title"], parts["way_on"])
	assert_eq(panel.get_node_or_null("%WayOn"), parts["way_on"])
	assert_eq(panel.get_node_or_null("%Title"), parts["title"])

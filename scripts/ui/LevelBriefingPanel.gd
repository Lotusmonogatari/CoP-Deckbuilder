class_name LevelBriefingPanel
extends Overlay
## The level briefing's panel (P12, 2026-11-19, Cameron): an Overlay, so every caller and test that treats panels as
## Overlays (the `closed` and `confirmed` signals, Back, the escape key, find_child("Confirm")) keeps working, with its
## own layout: the back row fixed at the top, the bottom bar (Back and Go in) fixed at the foot, and only the middle
## scrolling. The ground is the style's flat colour from the mockups, not the scrolling-screen picture other panels use.
##
## It draws what LevelBriefing hands it (open_brief); the look comes from LevelBriefingStyles and the pieces from
## LevelBriefingView. Opening it again rebuilds everything, so a changed style or text size shows at once.

## The player picked another way to pay for one of a mixed level's trips (the trip's number, from 0).
signal travel_mode_chosen(trip: int, mode: String)

var _root: VBoxContainer
var _scroll: ScrollContainer


## Built once; the content is rebuilt on every open_brief().
func _build() -> void:
	if _body != null:
		return
	_root = VBoxContainer.new()
	_root.name = "Briefing"
	_root.add_theme_constant_override("separation", 0)
	add_child(_root)
	# The Overlay's own parts are the root and the buttons the bar makes, so its helpers stay valid.
	_body = _root


## Shows the briefing for `view` (LevelBriefing.build()'s dictionary).
func open_brief(view: Dictionary) -> void:
	_build()
	var look := LevelBriefingStyles.look()
	add_theme_stylebox_override("panel", LevelBriefingStyles.ground_box(look))

	for child in _root.get_children():
		_root.remove_child(child)
		child.queue_free()
	var banner := _city_banner(view)

	var top := MarginContainer.new()
	top.name = "TopMargin"
	top.add_theme_constant_override("margin_left", 40)
	top.add_theme_constant_override("margin_right", 40)
	top.add_theme_constant_override("margin_top", 24)
	var line := LevelBriefingView.top_bar(view, look)
	if line != null:
		top.add_child(line)
	_root.add_child(top)
	if banner > 0.0:
		var gap := Control.new()
		gap.name = "BannerGap"
		gap.custom_minimum_size.y = banner - 24.0 - LevelBriefingStyles.len_px(70.0)
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(gap)

	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	DragScroll.attach(_scroll)
	var padding := MarginContainer.new()
	# A scroll box gives its child the box's width only when the child asks to expand; without it a level with no
	# timeline (one room) shrinks to its narrowest, and every line stacks letter by letter.
	padding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	padding.add_theme_constant_override("margin_left", 40)
	padding.add_theme_constant_override("margin_right", 40)
	padding.add_theme_constant_override("margin_top", 8)
	padding.add_theme_constant_override("margin_bottom", 16)
	padding.add_child(LevelBriefingView.middle(view, look, travel_mode_chosen.emit))
	_scroll.add_child(padding)
	_root.add_child(_scroll)

	var bar := LevelBriefingView.bottom_bar(view, look, close, _on_confirmed)
	_root.add_child(bar)
	_back = bar.find_child("Back", true, false) as Button
	_confirm = bar.find_child("Confirm", true, false) as Button
	show()
	if banner <= 0.0:
		ComfortFit.after_frames(self, 2, _fill_room.bind(view, padding))


## A short briefing (one arena, no list of them) leaves the page half empty: the picture of the arena fills it, above the title, so the cards sit nearer the
## buttons (2026-12-28, Cameron). A page with little to spare shows none, and a gauntlet of several shows only its first, as the list does.
func _fill_room(view: Dictionary, padding: MarginContainer) -> void:
	if not is_instance_valid(padding) or padding.get_parent() != _scroll:
		return
	var rooms: Array = view.get("rooms", [])
	var column := padding.get_child(0) as VBoxContainer
	var spare := _scroll.size.y - padding.get_combined_minimum_size().y - column.get_theme_constant("separation")
	if rooms.is_empty() or spare < Levers.num("briefing_picture_shortest"):
		return
	var stage_id := str((rooms[0] as Dictionary).get("stage_id", ""))
	if ArtLoader.background_path(stage_id).is_empty():
		return
	var art := PlaceholderArt.new()
	art.name = "RoomPicture"
	art.kind = PlaceholderArt.Kind.BACKGROUND
	art.art_id = stage_id
	art.show_label = false
	art.fade_all_sides = true
	art.custom_minimum_size.y = minf(spare, Levers.num("page_picture_tallest"))
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(art)
	column.move_child(art, 0)


## In a city the first room's picture lies across the top, and the title's card over its foot (2026-12-25). Returns the picture's height, 0
## at home or when there is none.
func _city_banner(view: Dictionary) -> float:
	var old := get_node_or_null("BriefingBanner")
	if old != null:
		remove_child(old)
		old.queue_free()
	var rooms: Array = view.get("rooms", [])
	var picture := CityLook.room_picture(str((rooms[0] as Dictionary).get("stage_id", ""))) if not rooms.is_empty() else ""
	if picture.is_empty():
		return 0.0
	var holder := Control.new()
	holder.name = "BriefingBanner"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	move_child(holder, 0)
	var height := LevelBriefingStyles.len_px(150.0)
	var art := PlaceholderArt.new()
	art.name = "RoomPicture"
	art.kind = PlaceholderArt.Kind.BACKGROUND
	art.art_id = picture
	art.show_label = false
	art.set_anchors_preset(Control.PRESET_TOP_WIDE)
	art.offset_bottom = height
	holder.add_child(art)
	return height


## The whole panel counts as its content: there is no dimmed surround to tap, so a tap never "outside" closes it.
func content_rect() -> Rect2:
	return get_global_rect()

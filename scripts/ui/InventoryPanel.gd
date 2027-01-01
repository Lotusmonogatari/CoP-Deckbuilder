class_name InventoryPanel
extends Overlay
## The inventory, and the pop-up for one item in it.
##
## One panel, three views: the grid of everything held (tap an icon), that
## item's details — icon, how many, stack cap, what it does, when it lands —
## with Use and Close, and, for a Player Choice item (Items.is_player_
## choice()), a third view picking which booster group Use lands on. Built
## on Overlay so it keeps the three ways out every panel here has, and
## shared by the Office and the battle screen so the two can never drift
## apart; `context` is the only difference.
##
## Every sentence comes from the Text tab and every rule from Items.gd /
## GameState — this file only draws. See design/proposals/inventory.md.

## Items.OFFICE or Items.STAGE: where the Use button is being pressed.
var context := Items.OFFICE

## The battle an item is used on. Set by the battle screen; null in the
## Office.
var engine: BattleEngine = null

## Called with GameState's result after an item is used, so the screen
## behind can redraw what changed.
var on_used: Callable = Callable()

## What using an item returns to — show_inventory() (the grid alone) unless
## a caller sets this, so the Office's Marketplace (grid + Supplies shop,
## 2026-09-28) reopens as a whole rather than narrowing back to just the
## grid the moment something is used.
var reopen: Callable = Callable()

## The item whose pop-up is open, or "" while the grid is showing. The one
## confirm button means Use, and this says what it would use.
var _showing_item := ""

## What the last Use said, shown once at the top of the grid.
var _notice := ""
var _notice_effects: Array = []


func _ready() -> void:
	super._ready()
	confirmed.connect(_on_use_pressed)


## The grid of everything held, as rows ready to open — split out from
## show_inventory() so a caller (the Office's Marketplace, which shows this
## alongside the Supplies shop, 2026-09-28) can combine it with rows of its
## own rather than only ever being able to open it alone.
## `tab` (Items.PERSONAL / Items.OFFICE_INVENTORY) shows only the items held
## under that Marketplace tab; "" shows everything (2026-10-31).
func inventory_rows(tab: String = "") -> Array[Control]:
	_showing_item = ""
	var rows: Array[Control] = []
	if not _notice.is_empty():
		rows.append(UiKit.line(_notice))
		_notice = ""
		if not _notice_effects.is_empty():
			rows.append(OrgChip.row(OrgChip.merged(_notice_effects)))
		_notice_effects = []

	var held := _held_items()
	if not tab.is_empty():
		held = held.filter(func(id: String) -> bool: return Items.inventory_tab(DataDB.get_shop_item(id)) == tab)
	if held.is_empty():
		rows.append(UiKit.line(Text.say("inventory.empty")))
	else:
		# One sideways-scrolling row, so many kinds of item never push the
		# Marketplace down the screen. Tiles show the icon and quantity only;
		# the name is in the pop-up a tap opens.
		var scroll := ScrollContainer.new()
		scroll.name = "ItemsScroll"
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		# A real width: the panel centers its rows at their minimum size, so 0 here
		# would collapse the strip to nothing.
		scroll.custom_minimum_size = Vector2(760, 260)
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var strip := HBoxContainer.new()
		strip.name = "Items"
		strip.add_theme_constant_override("separation", 16)
		for item_id: String in held:
			strip.add_child(_item_button(item_id))
		scroll.add_child(strip)
		DragScroll.attach(scroll, false)
		rows.append(scroll)

	return rows


## The grid of everything held.
func show_inventory() -> void:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	for row: Control in inventory_rows():
		if row.name != "ItemsScroll":
			rows.append(row)
			continue
		row.free()
		for item_id: String in _held_items():
			rows.append(_item_card(look, item_id))
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("inventory.title"), "rows": rows})
	open_frame(frame)


## One item held, on a page of its own: its icon and count (a tap opens it, as in the strip), its name, and what it does.
func _item_card(look: Dictionary, item_id: String) -> Control:
	var item := DataDB.get_shop_item(item_id)
	var card := OfficeFrameStyles.card(look)
	card.name = "Held_" + item_id
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(10.0)))
	card.get_node("Column").add_child(line)
	line.add_child(_item_button(item_id))
	var words := UiKit.tight_column()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(words)
	var title := UiKit.line(str(item.get("name", item_id)), "HeaderLabel")
	title.custom_minimum_size.x = 0.0
	words.add_child(title)
	var what := UiKit.line(str(item.get("description", "")))
	what.custom_minimum_size.x = 0.0
	words.add_child(what)
	return card


## One item's pop-up: what it is, how many, and Use or Close.
func show_item(item_id: String) -> void:
	_showing_item = item_id
	var item := DataDB.get_shop_item(item_id)
	var rows: Array[Control] = []

	var icon := TextureRect.new()
	icon.texture = ArtLoader.item_icon(icon_name(item))
	icon.custom_minimum_size = Vector2(220, 220)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rows.append(icon)

	rows.append(UiKit.line(Text.say("item.quantity", {"count": RunInventory.item_count(GameState, item_id)})))
	# An item with several uses says how many are left on each copy.
	var full_uses := ItemUses.full_uses(item)
	if full_uses > 1:
		var copies := RunInventory.item_copies(GameState, item_id)
		if copies.size() <= 1:
			rows.append(UiKit.line(Text.say("item.uses_line", {"left": ItemUses.next_left(copies), "full": full_uses})))
		else:
			var parts: Array[String] = []
			for value: int in copies:
				parts.append(str(value))
			rows.append(UiKit.line(Text.say("item.uses_copies", {"list": ", ".join(parts)})))
	var cap := Items.stack_cap(item)
	if cap > 0:
		rows.append(UiKit.line(Text.say("item.stack_cap", {"count": cap}), "SmallLabel"))
	# The Description is display text, straight off the Shop tab — shown,
	# never read for what the item does (that is the Grants column's job).
	rows.append(UiKit.line(str(item.get("description", "")), "SmallLabel"))
	# A Staff Assignments item opened where it cannot be used says where to use
	# it (below) instead of "Takes effect immediately", which would be untrue here.
	# A CD is only listened to (its description says where), so nothing is said of using it.
	var cd := RunMusic.is_cd(item_id)
	if not cd and not (Items.is_staff_item(item) and not Items.usable_in(item, context)):
		rows.append(UiKit.line(Items.timing_line(item, context, Text.phrase()), "SmallLabel"))

	var refusal := _refusal(item_id, item)
	if not refusal.is_empty() and not cd:
		rows.append(UiKit.line(refusal))

	# An item that takes hours, with none left: the Use button stays but is
	# greyed out and says so, as a level that is too long for the week does
	# (2026-11-12, Cameron).
	var no_time := "" if not refusal.is_empty() or context != Items.OFFICE \
		else RunInventory.item_hours_refusal(GameState, item)
	# The picked item's details are a bottom sheet over the grid (P14b, 2026-11-20): the same pop-up card the Office uses, at the
	# foot, with Use (greyed with its reason when it cannot be used) and Close.
	var sheet := {"title": str(item.get("name", item_id)), "body": rows, "bottom": true}
	if not no_time.is_empty():
		open_card(sheet, no_time, Text.say("item.close"), false)
		return
	open_card(sheet, Text.say("item.use") if refusal.is_empty() else "", Text.say("item.close"))


## The icon file name for an item: its Icon cell, or its ID when blank.
static func icon_name(item: Dictionary) -> String:
	var value: Variant = item.get("icon")
	if value == null or str(value).strip_edges().is_empty():
		return str(item.get("item_id", ""))
	return str(value).strip_edges()


func _refusal(item_id: String, item: Dictionary) -> String:
	var refusal := Items.use_refusal(item, context, RunInventory.item_count(GameState, item_id), Text.phrase())
	# A dinner or a walking tour belongs to one office (Hosted Events' Location): greyed with the reason at the other one.
	if refusal.is_empty() and context == Items.OFFICE:
		refusal = RunInventory.item_office_refusal(GameState, item)
	if not refusal.is_empty() or context != Items.STAGE:
		return refusal
	# During a stage the battle has two more reasons of its own. Asked here
	# too, so the Use button is never offered only to be refused.
	if engine == null or engine.state == null or engine.state.is_over():
		return Text.say("item.refused.battle_over")
	if int(engine.state.items_used_this_turn.get(item_id, 0)) >= Items.uses_per_turn(item):
		return Text.say("item.refused.turn_limit")
	return ""


func _on_use_pressed() -> void:
	if _showing_item.is_empty():
		return
	var item := DataDB.get_shop_item(_showing_item)
	if Items.is_player_choice(item):
		_show_choice_picker(_showing_item)
		return
	_use(_showing_item, "")


## Which booster gets a Player Choice item's effect — "Host a dinner for a
## player-selected booster group" (SH19, SH20, SH22-24), and any later item the Player
## Choice column marks the same way. Every booster in the item's pool or
## tier, read live off DataDB.boosters, so a group added later appears here
## with no edit to the item itself.
func _show_choice_picker(item_id: String) -> void:
	var item := DataDB.get_shop_item(item_id)
	var options := DataDB.choice_options(item)
	var rows: Array[Control] = []

	if options.is_empty():
		# A data problem (DataDB's own validation should have caught it at
		# boot), not a player mistake — but the panel still has to say
		# something rather than open empty.
		rows.append(UiKit.line(Text.say("item.refused.no_effect")))
	else:
		var grid := GridContainer.new()
		grid.name = "Choices"
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 16)
		grid.add_theme_constant_override("v_separation", 16)
		for booster: Dictionary in options:
			grid.add_child(_choice_button(item_id, booster))
		rows.append(grid)

	open(Text.say("item.choose_heading", {"name": item.get("name", item_id)}),
		rows, "", Text.say("item.close"))


func _choice_button(item_id: String, booster: Dictionary) -> Button:
	var booster_id := str(booster.get("booster_id", ""))
	var button := Button.new()
	button.name = "Choice_" + booster_id
	# A zero width here, same as autowrap's other user (_item_button() below),
	# makes word-wrap shrink to fit — every word on its own line, 0 wide and
	# taller than the screen. A group with several boosters (the Walking Tour's
	# Constituency tier, seven of them) then renders as nothing at all: the
	# panel's CenterContainer only ever grants a child its own minimum size,
	# so there is no later layout pass to correct a minimum this wrong. A
	# real width, the same way _item_button() already gives its own grid
	# cells one, is what keeps this from happening again.
	button.custom_minimum_size = Vector2(488, 100)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var standing := int(GameState.booster_standing.get(booster_id, 50))
	button.text = "%s  —  %d" % [booster.get("name_en", booster_id), standing]
	button.pressed.connect(_use.bind(item_id, booster_id))
	return button


func _use(item_id: String, chosen_target: String) -> void:
	var result: Dictionary
	if context == Items.STAGE:
		result = RunInventory.use_item_in_stage(GameState, item_id, engine, chosen_target)
	else:
		result = RunInventory.use_item_in_office(GameState, item_id, chosen_target)
	_notice_effects = result.get("effects", []) as Array
	_notice = str(result.get("plain", result.get("message", ""))) if not _notice_effects.is_empty() \
		else str(result.get("message", ""))
	if on_used.is_valid():
		on_used.call(result)
	if reopen.is_valid():
		reopen.call()
	else:
		show_inventory()


func _held_items() -> Array[String]:
	var held: Array[String] = []
	for item_id: Variant in GameState.inventory.keys():
		if RunInventory.item_count(GameState, str(item_id)) > 0:
			held.append(str(item_id))
	held.sort()
	return held


func _item_button(item_id: String) -> Button:
	var item := DataDB.get_shop_item(item_id)
	var button := Button.new()
	button.name = "Item_" + item_id
	button.icon = ArtLoader.item_icon(icon_name(item))
	button.expand_icon = true
	# Without a cap the icon grows to the tile's whole width and squeezes the
	# name out of the tile at Large text.
	button.add_theme_constant_override("icon_max_width", 200)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.custom_minimum_size = Vector2(240, 240)
	button.text = Text.say("inventory.entry", {"count": RunInventory.item_count(GameState, item_id)})
	button.pressed.connect(show_item.bind(item_id))
	return button


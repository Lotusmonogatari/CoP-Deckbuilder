class_name PartyLeaderStrip
extends RefCounted
## Where each party stands on a bill, as its leader's full figure in a sideways strip (2026-12-24, Cameron), under it the party and its
## position: the sponsor and the supporters gaining, the opponents attacking, the undecided neutral. The player's own party comes first and
## says so, then the sponsor, the supporters, the opponents and the undecided. Display only; DataDB's parties and the bill's own positions.

const FIGURE := Vector2(320, 480)
## Extra width for the words under the figure.
const PLATE_ROOM := 40.0


## The strip for a bill or a topic, or null for one nobody has a position on.
static func build(bill: Dictionary, own_party_id: String) -> Control:
	var entries := order(bill, own_party_id)
	if entries.is_empty():
		return null
	var row := HBoxContainer.new()
	row.name = "Leaders"
	row.add_theme_constant_override("separation", 20)
	for entry: Dictionary in entries:
		row.add_child(_tile(entry))
	var scroll := ScrollContainer.new()
	scroll.name = "PartyLeaderStrip"
	scroll.set_meta("swipe_strip", true)   # swiped sideways on purpose: the next leader shows at the edge (tools/text_sweep.gd)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(row)
	DragScroll.attach(scroll, false)
	return scroll


## [{ party, stance: "sponsor" | "supports" | "opposes" | "undecided", own }] in the order they are drawn.
static func order(bill: Dictionary, own_party_id: String) -> Array[Dictionary]:
	var groups := {"own": [], "sponsor": [], "supports": [], "opposes": [], "undecided": []}
	for position: Dictionary in bill.get("positions", []):
		var party_id := str(position.get("party_id", ""))
		var party := DataDB.get_party_by_id(party_id)
		if party.is_empty():
			continue
		var stance := "undecided"
		if party_id == str(bill.get("proponent_party", "")):
			stance = "sponsor"
		elif str(position.get("disposition", "")) == "Supportive":
			stance = "supports"
		elif str(position.get("disposition", "")) == "Opposed":
			stance = "opposes"
		var own := party_id == own_party_id
		(groups["own" if own else stance] as Array).append(
			{"party": party, "stance": stance, "own": own, "topic": bool(bill.get("is_topic", false))})
	var out: Array[Dictionary] = []
	for group: String in groups.keys():
		for entry: Dictionary in groups[group]:
			out.append(entry)
	return out


## How the leader is drawn for a stance.
static func expression_for(stance: String) -> String:
	match stance:
		"sponsor", "supports":
			return ArtLoader.GAINING
		"opposes":
			return ArtLoader.ATTACKING
	return ArtLoader.NEUTRAL


static func _tile(entry: Dictionary) -> Control:
	var party: Dictionary = entry["party"]
	var leader := str(party.get("leader_opp_id", ""))
	var tile := VBoxContainer.new()
	tile.name = "Leader_" + str(party.get("party_id", ""))
	# Wider with larger text, so a party's name does not break into one word a line.
	var wide := FIGURE.x * maxf(1.0, TextScale.factor(Layout.text_size_setting, DataDB.balance)) + PLATE_ROOM
	tile.custom_minimum_size.x = wide
	tile.add_theme_constant_override("separation", 8)
	if PartyDiscView.has_portrait(leader):
		var figure := PlaceholderArt.new()
		figure.name = "Figure"
		figure.kind = PlaceholderArt.Kind.CHARACTER
		figure.expression = expression_for(str(entry["stance"]))
		figure.art_id = leader
		figure.custom_minimum_size = FIGURE
		figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(figure)
	else:
		var disc := PartyDiscView.build(party, FIGURE.x * 0.7)
		disc.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		tile.add_child(disc)
	var look := OfficeFrameStyles.look()
	var words := Label.new()
	words.name = "Position"
	words.text = position_text(entry)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size.x = wide
	words.size_flags_vertical = Control.SIZE_EXPAND_FILL   # every plate in the strip is as tall as the tallest
	words.add_theme_stylebox_override("normal", LevelBriefingStyles.card_box(look))
	words.add_theme_color_override("font_color", look["ink"])
	tile.add_child(words)
	return tile


static func position_text(entry: Dictionary) -> String:
	var words := {"party": str((entry["party"] as Dictionary).get("name", ""))}
	var line := ""
	match str(entry["stance"]):
		"sponsor":
			line = Text.say("level_intro.leader_sponsors")
		"supports":
			line = Text.say("level_intro.leader_supports_topic") if bool(entry["topic"]) else Text.say("level_intro.leader_supports")
		"opposes":
			line = Text.say("level_intro.leader_opposes_topic") if bool(entry["topic"]) else Text.say("level_intro.leader_opposes")
		_:
			line = Text.say("level_intro.leader_undecided")
	return "%s\n%s" % [Text.say("level_intro.leader_own", words) if bool(entry["own"]) else Text.say("level_intro.leader_party", words), line]

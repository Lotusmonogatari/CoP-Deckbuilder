class_name BillDossierView
extends RefCounted
## The cards of the Read the Bill page (one for each part, on the shared frame since 2027-01-01), for the lean screen, the dinner's promise and the Promises list (2026-12-24, Cameron: the player can
## read the law before promising anything about it). What the page holds is BillDossier's; the words are Text rows. A topic has no parties
## and no vote, so those parts are left out by themselves.


static func rows(subject: Dictionary) -> Array[Control]:
	var look := OfficeFrameStyles.look()
	var out: Array[Control] = []
	for section: Dictionary in BillDossier.sections(subject):
		out.append(_card(look, _heading(str(section["field"])), [UiKit.line(str(section["text"]))]))
	var leans := BillDossier.party_leans(subject, DataDB.parties)
	var lean_lines: Array[String] = []
	for disposition: String in ["Supportive", "Opposed", "Neutral"]:
		var names: Array = leans[disposition]
		if names.is_empty():
			continue
		var joined := ", ".join(PackedStringArray(names))
		match disposition:
			"Supportive": lean_lines.append(Text.say("dossier.supportive", {"parties": joined}))
			"Opposed": lean_lines.append(Text.say("dossier.opposed", {"parties": joined}))
			_: lean_lines.append(Text.say("dossier.neutral", {"parties": joined}))
	if not lean_lines.is_empty():
		out.append(_card(look, Text.say("dossier.parties"), lean_lines.map(func(line: String) -> Control: return UiKit.line(line))))
	# The vote as the player can read it right now (VoteRead, 2026-12-07): the house as the parties stand, a best guess with the black band
	# of doubt, no verdict.
	var vote := VoteProjectionBars.house_rows(subject, true)
	if not vote.is_empty():
		out.append(_card(look, Text.say("dossier.vote_heading"), vote))
	return out


static func _card(look: Dictionary, title: String, lines: Array) -> Control:
	var card := OfficeFrameStyles.card(look, title)
	for line: Control in lines:
		card.get_node("Column").add_child(line)
	return card


## Opens the page over `host` (a screen or an Overlay's parent), on one Overlay made the first time.
static func open_over(host: Node, subject: Dictionary) -> void:
	var page := host.get_node_or_null("BillDossier") as Overlay
	if page == null:
		page = Overlay.new()
		page.name = "BillDossier"
		host.add_child(page)
	host.move_child(page, host.get_child_count() - 1)
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": str(subject.get("bill_name", subject.get("name", ""))), "chips": [], "rows": rows(subject)})
	page.open_frame(frame)


## The button that opens it: "Read the Bill", or "Read the Topic".
static func button(host: Node, subject: Dictionary) -> Button:
	var read := Button.new()
	read.name = "ReadBill"
	read.text = Text.say("level_intro.read_topic" if bool(subject.get("is_topic", false)) else "level_intro.read_bill")
	read.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	read.pressed.connect(open_over.bind(host, subject))
	return read


## The same button for a card's body, where the text wraps: full width and a finger tall, in the card's own dress.
static func card_button(host: Node, subject: Dictionary) -> Button:
	var read := button(host, subject)
	read.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	read.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
	OfficeFrameStyles.dress_card_button(read, OfficeFrameStyles.look())
	return read


## Each section's heading, key by key so the exporter can see every one.
static func _heading(field: String) -> String:
	match field:
		"bill_description": return Text.say("dossier.what")
		"who_gains": return Text.say("dossier.who_gains")
		"who_pays": return Text.say("dossier.who_pays")
		"case_for": return Text.say("dossier.case_for")
		"case_against": return Text.say("dossier.case_against")
		"main_risk": return Text.say("dossier.main_risk")
		_: return Text.say("dossier.middle_ground")

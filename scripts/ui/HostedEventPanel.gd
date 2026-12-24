class_name HostedEventPanel
extends Overlay
## The walking tour and the dinner (2026-10-23, Cameron): three screens of
## choices, each followed by how the guests took it, then the result. Drives
## GameState.hosted_session; every number lives in HostedEvent.gd and the
## workbook's Hosted Events, Event Options, Organization Tastes and Reaction
## Lines tabs.
##
## Screen order: what to do (a walking route, or a three-part menu: one pick
## per slot), the guests' reactions; a policy topic, reactions; a promise,
## reactions; then the evening in total. The promise is made in two halves
## (2026-12-24, Cameron): which bill (dinner) or local topic (tour), with its
## page to read, and then how the player will vote or what they will do.

var _hosted: Dictionary = {}
var _step := 1
var _slots: Array[String] = []
var _slot_index := 0
var _picked: Array = []
## The bill or topic the promise is about ({} until one is picked), and the vote promised on it ("" for a topic's solution).
var _subject: Dictionary = {}
var _vote := ""


func _init() -> void:
	# Once the evening has begun the only way on is through its choices.
	dismissable = false
	show_back = false


## Begins the evening already set up in GameState.hosted_session.
func begin() -> void:
	_hosted = RunHosted.get_hosted_event(str(GameState.hosted_session.get("hosted_id", "")))
	if _hosted.is_empty():
		return
	_step = 1
	_drawn.clear()   # each evening draws its own promises
	_begin_step()


func _begin_step() -> void:
	_slots = HostedEvent.slots_for(DataDB.event_options, str(_hosted["hosted_id"]), _step)
	_slot_index = 0
	_picked = []
	_subject = {}
	_vote = ""
	_show_pick()


## How many steps this evening has, read from its options.
func _steps() -> int:
	return HostedEvent.step_count(DataDB.event_options, str(_hosted.get("hosted_id", "")))


## "YOUR EVENT · 1 OF 3": the kind tag of an arranged event.
func _step_tag() -> String:
	return Text.say("popup.tag_arranged", {"step": _step, "steps": _steps()})


func _picture() -> Control:
	var art := PlaceholderArt.new()
	art.name = "Picture"
	art.kind = PlaceholderArt.Kind.BACKGROUND
	art.art_id = str(_hosted.get("image", ""))
	art.custom_minimum_size = Vector2(0, 360)
	return art


func _show_pick() -> void:
	# The last step is a promise about a bill or a local topic, when there is one to promise about (2026-12-24).
	if _step == _steps() and not RunHosted.subjects(GameState).is_empty():
		_show_subjects()
		return
	var rows: Array[Control] = [_picture()]
	if _step == 1 and _slot_index == 0:
		rows.append(UiKit.line(str(_hosted.get("intro", ""))))
		rows.append(UiKit.heading(Text.say("hosted.guests_heading")))
		for guest: Dictionary in GameState.hosted_session.get("roster", []):
			var guest_name := str(guest.get("name", ""))
			var guest_title := str(guest.get("title", ""))
			# A representative whose name is only their title is listed once.
			rows.append(UiKit.line(guest_name if guest_title.is_empty() or guest_title == guest_name
				else Text.say("hosted.guest_line", {"name": guest_name, "title": guest_title}), "SmallLabel"))
		if (GameState.hosted_session.get("roster", []) as Array).is_empty():
			rows.append(UiKit.line(Text.say("hosted.no_guests"), "SmallLabel"))
	var slot := _slots[_slot_index] if _slot_index < _slots.size() else ""
	if slot.is_empty():
		rows.append(UiKit.heading(str(_hosted.get("prompt_%d" % _step, ""))))
	else:
		rows.append(UiKit.heading(Text.say("hosted.pick_slot", {"slot": slot.to_lower()})))
	var options: Array[Control] = []
	var choices: Array = _drawn_options(slot)
	options = _option_buttons(choices, rows)
	# The options are a two-column grid at the foot of the card (P14, 2026-11-20).
	open_card({"tag": _step_tag(), "meta": "", "title": str(_hosted.get("title", "")), "body": rows, "buttons": options, "grid": true})


## The buttons for these options. When every promise on the screen is the same one, it is said once above the buttons (added to `rows`), not on
## each of them (a tester's note, 2026-11-30).
func _option_buttons(choices: Array, rows: Array[Control]) -> Array[Control]:
	var out: Array[Control] = []
	var shared := _shared_promise(choices)
	if not shared.is_empty():
		var note := UiKit.line(Text.say("hosted.promise_note", {"time": _hours_phrase(int(shared["amount"])), "within": _hours_phrase(int(shared["within"]))}), "SmallLabel")
		note.name = "PromiseNote"
		rows.append(note)
	for option: Dictionary in choices:
		var words := str(option.get("choice_text", ""))
		out.append(_choice_button("HostedOption_" + str(option.get("option_id", "")), words if not shared.is_empty()
			else RunInventory.commitment_label(GameState, words, Commitments.of(option)), _on_pick.bind(str(option.get("option_id", "")))))
	return out


func _choice_button(node_name: String, text: String, pressed: Callable) -> Button:
	var button := Button.new()
	button.name = node_name
	button.custom_minimum_size = Vector2(0, 100)
	button.text = text
	button.pressed.connect(pressed)
	return button


## The promise, first half: which bill or topic, or none of them.
func _show_subjects() -> void:
	_subject = {}
	var rows: Array[Control] = [_picture(), UiKit.heading(str(_hosted.get("prompt_%d" % _step, "")))]
	var buttons: Array[Control] = []
	for subject: Dictionary in RunHosted.subjects(GameState):
		buttons.append(_choice_button("HostedSubject_" + str(subject.get("bill_id", "")), str(subject.get("bill_name", "")), _show_subject.bind(subject)))
	buttons.append_array(_option_buttons(RunHosted.quiet_options(GameState, _step), rows))
	open_card({"tag": _step_tag(), "meta": "", "title": str(_hosted.get("title", "")), "body": rows, "buttons": buttons, "grid": true})


## The promise, second half: the bill or topic with the page to read, who is for and against it, and what can be promised.
func _show_subject(subject: Dictionary) -> void:
	_subject = subject
	var about_bill := not bool(subject.get("is_topic", false))
	var rows: Array[Control] = [_picture(), UiKit.heading(str(subject.get("bill_name", "")))]
	var what: Variant = subject.get("bill_description")
	if what != null and not str(what).is_empty():
		rows.append(UiKit.line(str(what)))
	rows.append(BillDossierView.card_button(get_parent(), subject))
	var sides := BillStance.sides(subject, DataDB.law_effects, RunStance._party_tier_booster_ids(GameState))
	rows.append_array(StanceLines.org_group("level_intro.for_it", sides["supporters"], true))
	rows.append_array(StanceLines.org_group("level_intro.against_it", sides["opponents"], false))
	var buttons: Array[Control] = []
	if about_bill:
		var note := UiKit.line(vote_terms(ElectionCycle.next_open(RunCampaign.campaign_today(GameState), DataDB.election_cycles)), "SmallLabel")
		note.name = "PromiseNote"
		rows.append(note)
		buttons.append(_choice_button("HostedVote_Yes", Text.say("hosted.promise_aye"), _on_vote_promise.bind("Yes")))
		buttons.append(_choice_button("HostedVote_No", Text.say("hosted.promise_nay"), _on_vote_promise.bind("No")))
	else:
		buttons = _option_buttons(RunHosted.solutions(GameState, str(subject.get("bill_id", ""))), rows)
	buttons.append(_choice_button("HostedOtherSubject", Text.say("hosted.other_bill") if about_bill else Text.say("hosted.other_topic"), _show_subjects))
	open_card({"tag": _step_tag(), "meta": "", "title": str(_hosted.get("title", "")), "body": rows, "buttons": buttons, "grid": true})


## What a promised vote binds the player to: what keeping and breaking it does, and the day it runs out.
static func vote_terms(expires_day: int) -> String:
	var price := RunPromises.broken_price(Promises.VOTED_AGAINST)
	var words := {"kept": "%+d" % Levers.whole("promise_kept_standing"), "standing": "%+d" % int(price["standing"]), "reputation": "%+d" % int(price["reputation"])}
	var line := Text.say("hosted.vote_terms", words)
	if expires_day >= 0:
		var late := RunPromises.broken_price(Promises.EXPIRED)
		line += " " + Text.say("hosted.vote_terms_expiry", {"date": RunCodex.day_date_text(GameState, expires_day), "standing": "%+d" % int(late["standing"]),
			"reputation": "%+d" % int(late["reputation"])})
	return line


func _on_vote_promise(vote: String) -> void:
	_vote = vote
	_show_reactions()


## The step's options as offered: a step with more promises than it shows draws some of them, once, so going back and forth keeps the same set.
var _drawn := {}


func _drawn_options(slot: String) -> Array:
	var key := "%d|%s" % [_step, slot]
	if not _drawn.has(key):
		_drawn[key] = HostedEvent.shown(RunHosted.options(GameState, _step, slot), int(HostedEvent.settings(DataDB.balance)["promises_shown"]), RandomNumberGenerator.new())
	return _drawn[key]


## The one promise ({amount, within}, hours) that every option carrying a commitment on this screen makes, or {} when they differ, carry another
## kind of cost, or none does. An option with no commitment (promising only to keep listening) does not count against it.
func _shared_promise(choices: Array) -> Dictionary:
	var found := {}
	for option: Dictionary in choices:
		var list := Commitments.of(option)
		if list.is_empty():
			continue
		if list.size() != 1 or not (list[0] is Dictionary) or str((list[0] as Dictionary).get("kind", "")) != "promise_hours":
			return {}
		var this := {"amount": int((list[0] as Dictionary).get("amount", 0)), "within": int((list[0] as Dictionary).get("within", 0))}
		if not found.is_empty() and found != this:
			return {}
		found = this
	return found


func _hours_phrase(count: int) -> String:
	return Text.say("commit.hours.one" if count == 1 else "commit.hours", {"count": count})


func _on_pick(option_id: String) -> void:
	_picked.append(option_id)
	_slot_index += 1
	if _slot_index < _slots.size():
		_show_pick()
	else:
		_show_reactions()


func _show_reactions() -> void:
	var rows: Array[Control] = [_picture()]
	for option: Dictionary in DataDB.event_options:
		if str(option.get("hosted_id", "")) == str(_hosted["hosted_id"]) and _picked.has(str(option.get("option_id", ""))):
			var flavor := str(option.get("flavor", "")) if option.get("flavor") != null else ""
			if not flavor.is_empty():
				rows.append(UiKit.line(flavor, "SmallLabel"))
	if not _vote.is_empty():
		rows.append(UiKit.line(Text.say("hosted.vote_said", {"vote": VoteWords.vote_word(_vote), "bill": str(_subject.get("bill_name", ""))}), "SmallLabel"))
	rows.append(UiKit.heading(Text.say("hosted.reactions_heading")))
	var reactions := RunHosted.record_step(GameState, _step, _picked) if _vote.is_empty() \
		else RunHosted.record_vote_promise(GameState, _step, str(_subject.get("bill_id", "")), _vote)
	for entry: Dictionary in reactions:
		rows.append(UiKit.line(str(entry["line"])))
	var next := Button.new()
	next.name = "HostedNextButton"
	next.custom_minimum_size = Vector2(0, 100)
	next.text = Text.say("hosted.next" if _step < _steps() else "hosted.finish")
	next.pressed.connect(_on_next)
	var foot: Array[Control] = [next]
	open_card({"tag": _step_tag(), "meta": "", "title": str(_hosted.get("title", "")), "body": rows, "buttons": foot, "primary": 0})


func _on_next() -> void:
	if _step < _steps():
		_step += 1
		_begin_step()
	else:
		_show_result()


func _show_result() -> void:
	var result := RunHosted.finish(GameState)
	var rows: Array[Control] = [_picture()]
	var net := int(result.get("net", 0))
	var settings := HostedEvent.settings(DataDB.balance)
	var mood := "hosted.net_even"
	if net >= int(settings["good_net"]):
		mood = "hosted.net_good"
	elif net <= int(settings["bad_net"]):
		mood = "hosted.net_bad"
	rows.append(UiKit.line(Text.say(mood)))
	var entries: Array = []
	for org: Variant in (result.get("deltas", {}) as Dictionary).keys():
		if int((result["deltas"] as Dictionary)[org]) != 0:
			entries.append({"id": str(org), "delta": int((result["deltas"] as Dictionary)[org])})
	var chips := OrgChip.merged(entries)
	if not chips.is_empty():
		rows.append(OrgChip.row(chips))
	var meter_text := Text.say("awareness.district" if str(result.get("meter", "")) == "district" else "awareness.national")
	if int(result.get("awareness", 0)) != 0:
		rows.append(UiKit.line(Text.say("hosted.awareness_line",
			{"name": meter_text, "change": "%+d" % int(result["awareness"])}), "SmallLabel"))
	if int(result.get("reputation", 0)) != 0:
		rows.append(UiKit.line(Text.say("hosted.reputation_line",
			{"change": "%+d" % int(result["reputation"])}), "SmallLabel"))
	for line: String in result.get("lines", []):
		rows.append(UiKit.line(line, "SmallLabel"))
	var revealed := str(result.get("revealed", ""))
	if not revealed.is_empty():
		rows.append(UiKit.line(Text.say("item.hosted_reveal", {"name": revealed}), "SmallLabel"))
	if int(result.get("hours", 0)) > 0:
		rows.append(UiKit.line(Text.say("hosted.hours_line", {"hours": int(result["hours"]), "count": int(result["hours"])}), "SmallLabel"))
	var done := Button.new()
	done.name = "HostedDoneButton"
	done.custom_minimum_size = Vector2(0, 100)
	done.text = Text.say("event.continue")
	done.pressed.connect(close)
	var foot: Array[Control] = [done]
	open_card({"tag": Text.say("popup.tag_arranged_result"), "meta": "", "title": Text.say("hosted.result_title"), "body": rows,
		"buttons": foot, "primary": 0})

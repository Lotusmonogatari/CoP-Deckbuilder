extends Control
## National Assembly Floor Voting (ST23): a single Yes/No/Abstain choice.
##
## Deliberately simple, the same family as VisitorScreen — no cards, no
## energy, no turns. A bill's scroll text sits in the middle, six party
## leader portraits show where each party already stands (their own baked-in
## disposition — Supportive/Opposed/Neutral — decides which face they wear
## and which line they say), and three buttons decide the player's own
## party's seat. FloorVoteEngine.gd does the actual reallocation math and
## favorability deltas; this screen only shows what it returns.
##
## Layout, top to bottom:
##   header       "National Assembly Floor Voting 本会議採決"
##   party row    six leader portraits, their own cue underneath each
##   scroll       the bill's own descriptive text
##   choices      Vote Yes / Vote No / Abstain
## then an outcome panel: three PartyVoteBars (Yes/No/Abstain) and the
## result, the same overlay pattern VisitorScreen's own outcome panel uses.

const OFFICE_SCENE := StageRouting.OFFICE_SCENE

## Which level/stage to open when no level is in progress — running this
## scene on its own from the editor.
@export var level_id: String = "LV01"
@export var stage_id: String = "ST23"

var engine: FloorVoteEngine = null

var _stage: Dictionary = {}
var _ready_to_play := false
var _voted := false

@onready var _stage_name: Label = %StageName
@onready var _stage_name_jp: Label = %StageNameJP
@onready var _party_row: Control = %PartyRow
@onready var _bill_text: Label = %BillText
var _influence_panel: Overlay = null
var _whip_panel: Overlay = null
var _whip_details: Array = []

## (The projection bars' colours and words are VoteProjectionBars, shared with the Read the Bill page.)
@onready var _vote_yes: Button = %VoteYes
@onready var _vote_no: Button = %VoteNo
@onready var _vote_abstain: Button = %VoteAbstain
@onready var _background: PlaceholderArt = %Background
@onready var _notice: Label = %Notice

@onready var _outcome_panel: PanelContainer = %OutcomePanel
@onready var _outcome_title: Label = %OutcomeTitle
@onready var _outcome_body: Label = %OutcomeBody
## The organization changes of the player's stance at the vote, as chips.
var _stance_chips: Array = []

## Extra votes the player has chosen to whip, and the vote buttons' own words.
var _whips := 0
var _whip_note := ""
## What lost whip fights allow on this bill (RunScenes.vote_lock, P15, 2026-11-23): free, locked to one answer, or abstain only.
var _lock: Dictionary = {"state": "free", "allowed": ["Yes", "No", "Abstain"]}
var _vote_words := {}
@onready var _bar_yes: PartyVoteBar = %BarYes
@onready var _bar_no: PartyVoteBar = %BarNo
@onready var _bar_abstain: PartyVoteBar = %BarAbstain
@onready var _outcome_close: Button = %OutcomeClose

var _messages: MessagePresenter = null

## The influence-swing cutscene (2026-09-28, §7.7): built exactly like
## LevelIntroScreen's own CueBanner — this screen never used one before.
var _banner: CueBanner = null


## The veil behind the bill text: a mid grey, mostly see-through.
const VEIL_COLOR := Color(0.22, 0.23, 0.26, 0.66)


func _ready() -> void:
	# The picture under everything: BASE_FLOOR_VOTE.png, else BASE.png (2026-10-31).
	BaseImage.install(self, "FLOOR_VOTE")
	_background.kind = PlaceholderArt.Kind.BACKGROUND
	_background.show_label = false
	_messages = MessagePresenter.new(_notice, get_tree())
	_add_text_veil()
	if CityLook.active():   # the room's name stands on the darkened picture, whatever ink the city writes in
		(%StageName as Label).add_theme_color_override("font_color", Color.WHITE)

	_banner = CueBanner.new()
	_banner.name = "CueBanner"
	add_child(_banner)

	_vote_yes.pressed.connect(_on_vote.bind("Yes"))
	_vote_no.pressed.connect(_on_vote.bind("No"))
	_vote_abstain.pressed.connect(_on_vote.bind("Abstain"))
	# The three vote buttons stay fixed at the foot, dressed like every choice (P14, 2026-11-20).
	ConversationStyles.dress(null, [_vote_yes, _vote_no, _vote_abstain, _outcome_close], null)
	_outcome_close.pressed.connect(_on_outcome_closed)

	var outcome_scroll := _outcome_panel.get_node_or_null("Margin/Scroll") as ScrollContainer
	if outcome_scroll != null:
		DragScroll.attach(outcome_scroll)
	_outcome_panel.hide()
	start_voting()


## Builds the room from the level in progress, or the exported level/stage
## when run on its own — the same two routes VisitorScreen.start_visiting()
## offers.
func start_voting() -> void:
	if RunLevel.is_in_level(GameState):
		_stage = GameState.level_runner.current_stage()
	else:
		var expanded := BattleSetup.expand_level(DataDB.get_level(level_id))
		_stage = {}
		for stage: Dictionary in expanded.get("stages", []):
			if str(stage.get("stage_id", "")) == stage_id:
				_stage = stage
				break

	if _stage.is_empty():
		_ready_to_play = false
		_messages.say(Text.say("battle.no_stage"))
		StageStartFailure.show_on(self, Text.say("battle.no_stage"))
		return

	_stage_name.text = str(_stage.get("name_en", "National Assembly Floor Voting"))
	_stage_name_jp.text = UiKit.jp(_stage)
	_stage_name_jp.visible = not _stage_name_jp.text.is_empty()   # no Japanese name, nothing shown
	_fit_stage_name.call_deferred()
	_background.art_id = str(_stage.get("stage_id", ""))

	engine = FloorVoteEngine.new()
	if not engine.setup({
		"bill": _stage.get("floor_vote", {}),
		"player_party": str(DataDB.player.get("party", "")),
		"meta": RunParties.effective_meta(GameState),
		"booster_standing": GameState.booster_standing,
		"triggers": [] if RunExtremes.is_motion(str((_stage.get("floor_vote", {}) as Dictionary).get("bill_id", ""))) else DataDB.vote_influence_triggers,
		"default_threshold": Levers.whole("vote_influence_default_threshold"),
		"resistance_by_party": _resistance_by_party(),
		"default_resistance": Levers.whole("vote_swing_resistance_default"),
		"supermajority_percent": Levers.whole("supermajority_percent_of_house"),
		"assist": GameState.bill_assist,
	}):
		_ready_to_play = false
		_vote_yes.disabled = true
		_vote_no.disabled = true
		_vote_abstain.disabled = true
		var why := Text.say("battle.cannot_start",
			{"problems": "\n• ".join(Array(engine.setup_problems))})
		_messages.say(why)
		StageStartFailure.show_on(self, why)
		return

	_ready_to_play = true
	_voted = false
	GameState.mid_stage = RunLevel.is_in_level(GameState)
	Audio.play_music("music_office")

	_bill_text.text = str(engine.bill().get("bill_description", ""))
	_vote_yes.text = Text.say("floor_vote.vote_yes")
	_vote_no.text = Text.say("floor_vote.vote_no")
	_vote_abstain.text = Text.say("floor_vote.vote_abstain")
	_vote_words = {"Yes": _vote_yes.text, "No": _vote_no.text, "Abstain": _vote_abstain.text}
	_show_parties(engine.positions())
	_show_influence_and_preview()
	_lock = RunScenes.vote_lock(GameState, str(engine.bill().get("bill_id", "")))
	_show_lock_note()
	_refresh_vote_buttons()


## When a lost whip fight holds this vote (P15, 2026-11-23, Cameron), one line says why the other buttons are greyed; nothing
## else on the screen changes.
func _show_lock_note() -> void:
	var old := find_child("WhipLockNote", true, false)
	if old != null:
		old.queue_free()
	if str(_lock.get("state", "free")) == "free":
		return
	var column := _vote_yes.get_parent().get_parent() as VBoxContainer
	var note := UiKit.line(Text.say("floor_vote.whip_abstain" if str(_lock["state"]) == "abstain" else "floor_vote.whip_word"), "SmallLabel")
	note.name = "WhipLockNote"
	note.custom_minimum_size.x = 0.0
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(note)
	column.move_child(note, _vote_yes.get_parent().get_index())


## True when the lock lets the player press this choice.
func _lock_allows(choice: String) -> bool:
	return (_lock.get("allowed", ["Yes", "No", "Abstain"]) as Array).has(choice)


## A translucent grey veil behind the bill text in the middle of the screen, its
## edges melting into the picture like the soft edges on the pictures (2026-11-02,
## Cameron): the text used to sit straight on the busy chamber picture. It reaches
## a little past the text so the fade falls outside it, and never takes a touch.
func _add_text_veil() -> void:
	var area := get_node_or_null("Safe/Column/ScrollArea") as Control
	if area == null:
		return
	var veil := Panel.new()
	veil.name = "TextVeil"
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	var margin := SoftEdge.width_from_balance() * 0.5
	veil.offset_left = -margin
	veil.offset_right = margin
	veil.offset_top = -margin
	veil.offset_bottom = margin
	var style := StyleBoxFlat.new()
	style.bg_color = VEIL_COLOR
	veil.add_theme_stylebox_override("panel", style)
	area.add_child(veil)
	area.move_child(veil, 0)
	SoftEdge.apply(veil)


## The part under the party discs (P14b, 2026-11-20, Cameron: "build the mock up"): cards instead of gold-ruled blocks. The bill
## card (its name, what it does, the rule it must pass by, whether your influence can sway others), the Vote Projections card
## (one bar for each choice), the stance card (when you lean), a small research and whip note card, and, in one row, the
## three actions: Influence Status, Vote Intention Research and Whip Details. The numbers, the engine and every sentence are
## today's; only their grouping changed. The vote buttons stay fixed at the foot.
func _show_influence_and_preview() -> void:
	var column := _info_column()
	_clear_info_column(column)
	var veil := get_node_or_null("Safe/Column/ScrollArea/TextVeil") as Control
	if veil != null:
		veil.hide()   # the cards carry their own ground, so the grey veil is not needed
	var look := OfficeFrameStyles.look()

	_add_bill_card(column, look)

	# --- the three actions in one row, right under the bill (Cameron, 2026-11-20: moved up), then their notes after the projections
	var notes_card := OfficeFrameStyles.card(look, "")
	var notes := notes_card.get_node("Column") as VBoxContainer
	notes.name = "ResearchBlock"
	_add_action_row(column, notes, look)

	var labels := _vote_words.duplicate()
	_add_projections(column, look, labels)

	# --- what each vote does to the bill's supporters and opponents, when you lean
	if not RunStance.stance_lean(GameState).is_empty():
		_add_stance_card(column, look, labels)
	_add_party_cards_note(column, look, labels)
	# --- the research and whip notes close the body (the one row of actions is up under the bill)
	if notes.get_child_count() > 0:
		column.add_child(notes_card)


## The column the cards stand in, inside its own scroll box; built the first time it is asked for.
func _info_column() -> VBoxContainer:
	var column := find_child("InfoColumn", true, false) as VBoxContainer
	if column == null:
		# The text can run longer than the strip it sits in, so it scrolls.
		var holder := _bill_text.get_parent()
		var scroll := ScrollContainer.new()
		scroll.name = "InfoScroll"
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		holder.add_child(scroll)
		DragScroll.attach(scroll)
		column = VBoxContainer.new()
		column.name = "InfoColumn"
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation", 16)
		scroll.add_child(column)
		_bill_text.reparent(column, false)
	return column


## Removes the old cards from the column, keeping the bill text.
func _clear_info_column(column: VBoxContainer) -> void:
	# The bill text lives inside the bill card; take it out before the old cards go, then put it in the new one.
	if _bill_text.get_parent() != column:
		_bill_text.reparent(column, false)
	for child in column.get_children():
		if child != _bill_text:
			child.queue_free()


## The bill card: what the bill does, the rule it must pass by, your influence, and the members already swayed.
func _add_bill_card(column: VBoxContainer, look: Dictionary) -> void:
	# --- the bill card
	var bill_box := _section(column, look, str(engine.bill().get("bill_name", "")))
	_bill_text.reparent(bill_box, false)
	_bill_text.theme_type_variation = &""
	if bool(engine.bill().get("amended", false)):
		_add_amended_banner(bill_box, look)
	var rule := Label.new()
	rule.name = "VoteRequirement"
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var house := 0
	for position: Dictionary in engine.positions():
		house += int(position.get("votes_yes", 0)) + int(position.get("votes_no", 0)) \
			+ int(position.get("votes_abstain", 0))
	rule.text = Text.say("floor_vote.req_line", {
		"requirement": VoteWords.requirement_label(engine.requirement()),
		"needed": engine.yes_needed_now(), "house": house})
	bill_box.add_child(rule)
	# What the result does to another country's alignment bar, said before the vote (2026-12-24), as chips (2026-12-26).
	var bill_id := str(engine.bill().get("bill_id", ""))
	for passes: bool in [true, false]:
		var countries := StatuteBook.bar_chips(DataDB.law_effects, bill_id, passes, RunAmendment.law_size(bool(engine.bill().get("amended", false))))
		if countries.is_empty():
			continue
		var stake_row := HBoxContainer.new()
		stake_row.name = "CountriesIfPassed" if passes else "CountriesIfFailed"
		stake_row.add_theme_constant_override("separation", 16)
		var when := UiKit.line(Text.say("extreme.if_passed" if passes else "extreme.if_failed"))
		when.custom_minimum_size.x = 0.0
		when.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		when.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stake_row.add_child(when)
		var chips := OrgChip.row(countries, true, 90.0)
		chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stake_row.add_child(chips)
		bill_box.add_child(stake_row)
	for words: String in RunExtremes.stakes(bill_id):
		var stake := Label.new()
		stake.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stake.text = words
		bill_box.add_child(stake)
	# Whether the influence gate is open lives in one line; the pop-up behind its button is built fresh on each press, so it
	# always shows the standing right now.
	var influence_line := Label.new()
	influence_line.name = "InfluenceLine"
	influence_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	influence_line.text = Text.say("floor_vote.influence_line_will"
		if bool(engine.influence_status().get("ready", false))
		else "floor_vote.influence_line_will_not")
	bill_box.add_child(influence_line)
	# Members won over and lobbyists at work, when a patron bill's stages left any.
	var won := BillAssist.total(GameState.bill_assist, "won_over")
	var against := BillAssist.total(GameState.bill_assist, "worked_against")
	if won > 0:
		var won_label := Label.new()
		won_label.name = "AssistWon"
		won_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		won_label.text = Text.say("floor_vote.assist_won", {"count": won})
		bill_box.add_child(won_label)
	if against > 0:
		var against_label := Label.new()
		against_label.name = "AssistAgainst"
		against_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		against_label.text = Text.say("floor_vote.assist_against", {"count": against})
		bill_box.add_child(against_label)


## The card with the row of action buttons. What the research and the whip have to say goes into `notes`.
func _add_action_row(column: VBoxContainer, notes: VBoxContainer, look: Dictionary) -> void:
	var actions := HBoxContainer.new()
	actions.name = "ActionRow"
	actions.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	var influence_button := Button.new()
	influence_button.name = "InfluenceStatusButton"
	influence_button.text = Text.say("floor_vote.influence_button")
	influence_button.pressed.connect(_open_influence_status)
	actions.add_child(influence_button)
	_add_research_block(notes, actions)
	_build_whip_row(notes, actions)
	# The row sits on a card of its own, so the outlined buttons read on any room picture.
	var actions_card := OfficeFrameStyles.card(look, "")
	actions_card.name = "ActionCard"
	actions_card.get_node("Column").add_child(actions)
	column.add_child(actions_card)
	for button: Node in actions.get_children():
		_dress_action(button as Button, look)


## The Vote Projections card. `labels`: the words for each choice, by choice.
func _add_projections(column: VBoxContainer, look: Dictionary, labels: Dictionary) -> void:
	# --- Vote Projections: one bar per choice. Each is a best guess with a black band of seats still in doubt around it (VoteRead,
	# 2026-12-07): the band narrows with the player's read of the vote (rooms won, the research) and closes only when the vote is
	# confirmed. Whipped votes are certain, so they are a lighter block outside the band. A white line marks the Aye votes needed.
	var preview := _section(column, look, Text.say("floor_vote.preview_heading"))
	preview.name = "VotePreview"
	var read_points := RunVoteRead.vote_read_points(GameState)
	var confirmed := RunVoteRead.vote_confirmed(GameState, _whips)
	var half := VoteRead.half_width(read_points, confirmed, VoteRead.config())
	var read_label := Label.new()
	read_label.name = "ReadLine"
	read_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	read_label.text = VoteProjectionBars.read_line(read_points, confirmed)
	preview.add_child(read_label)
	engine.set_whips(_whips)
	for choice: String in labels:
		var trial := engine.preview(choice)
		if trial.is_empty():
			continue
		var needed := int(trial.get("yes_needed", 0))
		var shown := VoteRead.display(trial.get("totals", {}), choice, int(trial.get("whips_applied", 0)), half,
			RunVoteRead.vote_read_draw(GameState))
		var kind := VoteProjectionBars.verdict_kind(shown, half, needed)
		preview.add_child(_projection_head(choice, labels, shown, half, needed, kind, look))
		preview.add_child(VoteProjectionBars.bar(shown, needed))
	# What the bars mean, once, under them.
	var key := UiKit.line(Text.say("floor_vote.projection_marker", {"needed": engine.yes_needed_now()}), "SmallLabel")
	key.name = "ProjectionKey"
	preview.add_child(key)
	if half > 0:
		preview.add_child(UiKit.line(Text.say("floor_vote.projection_black"), "SmallLabel"))
	if _whips > 0:
		preview.add_child(UiKit.line(Text.say("floor_vote.projection_whipped"), "SmallLabel"))


## The line over one projection bar: the choice (with the cost of any whips) and how the vote looks.
func _projection_head(choice: String, labels: Dictionary, shown: Dictionary, half: int, needed: int,
		kind: String, look: Dictionary) -> Control:
	# The choice at the left; the best guess at the right, green when the bill looks to pass and red when it looks to fail
	# (Cameron, 2026-11-20), neither when it is too close to call. The words say it too, so colour is never the only signal.
	var head := HBoxContainer.new()
	head.name = "ProjectionHead"
	var caption := Label.new()
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.text = str(labels[choice])
	if _whips > 0:
		caption.text += " " + Text.say("floor_vote.preview_whip",
			{"cost": int(_whip_numbers(choice)["unit"]) * _whips})
	head.add_child(caption)
	var outcome := Label.new()
	outcome.name = "ProjectionOutcome"
	outcome.text = VoteProjectionBars.verdict_text(shown, half, needed)
	outcome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	outcome.set_meta(UiKit.ONE_LINE_META, true)
	if kind != VoteRead.CLOSE:
		outcome.add_theme_color_override("font_color", look["up"] if kind == VoteRead.PASSES else look["down"])
	head.add_child(outcome)
	return head


## The stance card: what each vote would change, in words and organization chips.
func _add_stance_card(column: VBoxContainer, look: Dictionary, labels: Dictionary) -> void:
	var stance := _section(column, look, Text.say("floor_vote.stance_heading", {
		"lean": StanceLines.lean_name(RunStance.stance_lean(GameState))}))
	stance.name = "StancePreview"
	for choice: String in ["Yes", "No", "Abstain"]:
		var trial := RunStance.preview_stance_vote(GameState, choice)
		var chips := StanceLines.chip_entries(trial.get("deltas", {}))
		var party := int(trial.get("party_delta", 0))
		var line := Label.new()
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.text = Text.say("floor_vote.stance_line", {
			"choice": labels[choice],
			"changes": StanceLines.describe_changes({}, party) if (party != 0 or chips.is_empty()) else "",
			"switch": Text.say("floor_vote.stance_switch") if bool(trial.get("flip", false)) else ""})
		stance.add_child(line)
		var promised := RunPromises.vote_preview(GameState, str(engine.bill().get("bill_id", "")), choice)
		if not promised.is_empty():
			var promise_line := UiKit.line(promised, "SmallLabel")
			promise_line.name = "PromisePreview_" + choice
			promise_line.custom_minimum_size.x = 0.0
			stance.add_child(promise_line)
		if not chips.is_empty():
			stance.add_child(OrgChip.row(chips, true, 90.0))


## The party cards this vote would earn, said before it is cast (RunPartyCards); no card when neither vote earns one.
func _add_party_cards_note(column: VBoxContainer, look: Dictionary, labels: Dictionary) -> void:
	var lines: Array[Label] = []
	for choice: String in ["Yes", "No"]:
		var earned := RunPartyCards.vote_preview(GameState, engine.bill(), choice, str(labels[choice]))
		if not earned.is_empty():
			var line := UiKit.line(earned)
			line.name = "PartyCardPreview_" + choice
			line.custom_minimum_size.x = 0.0
			lines.append(line)
	if lines.is_empty():
		return
	var card := _section(column, look, Text.say("party_card.heading"))
	card.name = "PartyCardsNote"
	for line: Label in lines:
		card.add_child(line)


## Above the bill's own words, once its amendment has carried: a tag and the amendment, so the player knows which bill is being voted on.
func _add_amended_banner(bill_box: VBoxContainer, look: Dictionary) -> void:
	var words := UiKit.line(str(engine.bill().get("amendment_text", "")))
	words.name = "AmendmentText"
	words.custom_minimum_size.x = 0.0
	var lines: Array[Control] = [words]
	var banner := DecisionBlock.make(look, Text.say("amendment.banner"), lines)
	banner.name = "AmendedBanner"
	bill_box.add_child(banner)
	bill_box.move_child(banner, _bill_text.get_index())


## A card in the body: the style's own card with an optional heading. Returns the column to fill.
func _section(column: VBoxContainer, look: Dictionary, title: String) -> VBoxContainer:
	var card := OfficeFrameStyles.card(look, title)
	column.add_child(card)
	return card.get_node("Column") as VBoxContainer


## An action button of the one row: outlined in the card ink, the same height as its neighbours, words wrapped.
func _dress_action(button: Button, look: Dictionary) -> void:
	if button == null:
		return
	OfficeFrameStyles.dress_card_button(button, look, not button.disabled)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 110)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.clip_text = true


## The research assistant's part (draft 2026-11-08): a line when the staff
## member has already narrowed the unknown share, and a Research Briefing
## button that clears a little more, once per vote, for hours and XP.
func _add_research_block(block: VBoxContainer, actions: Container) -> void:
	if _voted:
		return
	var refusal := RunVoteRead.research_briefing_refusal(GameState)
	if refusal.is_empty():
		var cost := Label.new()
		cost.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cost.theme_type_variation = &"SmallLabel"
		cost.text = Text.say("floor_vote.research_cost", {
			"hours": Levers.whole("research_assistant_briefing_hours"),
			"xp": Levers.whole("research_assistant_briefing_xp"),
			"points": RunVoteRead.research_briefing_points(GameState)})
		block.add_child(cost)
	var button := UiKit.action_button(Text.say("floor_vote.research_button"),
		refusal, _on_research_briefing)
	button.name = "ResearchBriefingButton"
	# A refusal is a sentence, so the button wraps it instead of widening the column.
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.clip_text = true
	actions.add_child(button)   # the button joins the one row of actions; its notes stay in the notes card


func _on_research_briefing() -> void:
	if _voted:
		return
	RunVoteRead.buy_research_briefing(GameState)
	_show_influence_and_preview()


## The Influence Status pop-up: whether the player's influence can sway
## other parties yet, and what is still missing.
func _open_influence_status() -> void:
	if _influence_panel == null:
		_influence_panel = Overlay.new()
		_influence_panel.name = "InfluenceStatusPanel"
		add_child(_influence_panel)
	var rows: Array[Control] = []
	var status := engine.influence_status()
	if bool(status.get("ready", false)):
		rows.append(UiKit.line(Text.say("floor_vote.influence_ready")))
	else:
		rows.append(UiKit.line(Text.say("floor_vote.influence_not_ready_heading")))
		# Every missing requirement gets its own row; the panel scrolls.
		var gaps: Array = status.get("missing", [])
		for gap: Dictionary in gaps:
			var row := UiKit.line(Text.say("floor_vote.influence_need", {
				"name": RequestLines.variable_name(str(gap.get("variable", ""))),
				"have": Phrase.with_separators(int(gap.get("value", 0))),
				"needed": Phrase.with_separators(int(gap.get("threshold", 0)))}))
			row.name = "InfluenceNeed"
			rows.append(row)
	_influence_panel.open(Text.say("floor_vote.influence_title"), rows)


## What a whipped vote costs and allows for `choice`: the price of one extra
## vote and how many may be whipped (Balance levers; VoteWhip is the arithmetic).
func _whip_numbers(choice: String) -> Dictionary:
	var unit := VoteWhip.unit_cost(engine.own_disposition(), choice,
		Levers.whole("whip_base_cost"),
		Levers.whole("whip_against_party_multiplier"))
	unit = VoteWhip.discounted_unit(unit, _discount_orgs().size(),
		Levers.whole("whip_discount_amount"),
		Levers.whole("whip_discount_floor"))
	var allowed := VoteWhip.max_whips(unit, int(GameState.meta.get("Party support", 0)),
		Levers.whole("whip_party_support_floor"), engine.whip_capacity(choice),
		Levers.whole("whip_max_per_vote"))
	return {"unit": unit, "allowed": allowed}


## The organizations whose goodwill discounts the whip (see VoteWhip).
func _discount_orgs() -> Array[String]:
	return VoteWhip.discount_orgs(DataDB.party_stakeholders, DataDB.vote_influence_triggers,
		GameState.booster_standing, RunParties.own_party_id(GameState),
		Levers.whole("whip_discount_standing"),
		int(DataDB.booster_standing.get("start", 30)))


## "Whip the vote": fewer / more extra votes from your own party, with the
## price. The vote buttons carry the cost for the choice they make.
func _build_whip_row(notes: VBoxContainer, actions: Container) -> void:
	var most := 0
	for choice: String in ["Yes", "No", "Abstain"]:
		most = maxi(most, int(_whip_numbers(choice)["allowed"]))
	_whips = mini(_whips, most)

	var box := VBoxContainer.new()
	box.name = "WhipRow"
	var heading := Label.new()
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.text = Text.say("floor_vote.whip_heading")
	box.add_child(heading)
	# The price printed here is the price the buttons charge: the base cost and
	# the against-your-party cost each after the discount your backers earn
	# (it said 10 while the button charged 9; 2026-11-02, Cameron).
	var base_cost := Levers.whole("whip_base_cost")
	var backers := _discount_orgs().size()
	var discount := Levers.whole("whip_discount_amount")
	var cheapest := Levers.whole("whip_discount_floor")
	var base := VoteWhip.discounted_unit(base_cost, backers, discount, cheapest)
	var against := VoteWhip.discounted_unit(base_cost * Levers.whole("whip_against_party_multiplier"),
		backers, discount, cheapest)
	var full_info := Text.say("floor_vote.whip_cost", {
		"base": base, "against": against,
		"have": int(GameState.meta.get("Party support", 0)),
		"floor": Levers.whole("whip_party_support_floor")})
	var friends := _discount_orgs()
	var perk_text := ""
	if not friends.is_empty():
		var names: Array[String] = []
		for booster_id: String in friends:
			names.append(str(DataDB.get_booster(booster_id).get("name_en", booster_id)))
		perk_text = Text.say("floor_vote.whip_discount", {
			"orgs": ", ".join(names), "amount": Levers.whole("whip_discount_amount")})
	_whip_details = [full_info, perk_text]
	if most <= 0:
		var none := Label.new()
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.text = Text.say("floor_vote.whip_none")
		box.add_child(none)
	else:
		var controls := HBoxContainer.new()
		controls.add_theme_constant_override("separation", 16)
		var less := Button.new()
		less.name = "WhipLess"
		less.text = Text.say("floor_vote.whip_less")
		less.disabled = _whips <= 0
		less.pressed.connect(_on_whip_changed.bind(-1))
		var count := Label.new()
		count.name = "WhipCount"
		count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count.custom_minimum_size = Vector2(0, 0)
		count.text = Text.say("floor_vote.whip_count", {"count": _whips, "max": most})
		var more := Button.new()
		more.name = "WhipMore"
		more.text = Text.say("floor_vote.whip_more")
		more.disabled = _whips >= most
		more.pressed.connect(_on_whip_changed.bind(1))
		controls.add_child(less)
		controls.add_child(count)
		controls.add_child(more)
		box.add_child(controls)
	# The full rules sit behind a button to keep the screen short (draft 2026-11-08).
	if most > 0:
		var details := Button.new()
		details.name = "WhipDetailsButton"
		details.text = Text.say("floor_vote.whip_details_button")
		details.pressed.connect(_open_whip_details)
		actions.add_child(details)
	notes.add_child(box)
	_refresh_vote_buttons()


## The whip rules in full: prices, the Party support floor, backer discounts.
func _open_whip_details() -> void:
	if _whip_panel == null:
		_whip_panel = Overlay.new()
		_whip_panel.name = "WhipDetailsPanel"
		add_child(_whip_panel)
	var rows: Array[Control] = []
	for text: String in _whip_details:
		if not text.is_empty():
			rows.append(UiKit.line(text))
	_whip_panel.open(Text.say("floor_vote.whip_details_title"), rows)


func _on_whip_changed(step: int) -> void:
	if _voted:
		return
	_whips = maxi(_whips + step, 0)
	_show_influence_and_preview()


## The vote buttons name what whipping costs for their choice, and are greyed
## when the player cannot afford that many whips for it.
func _refresh_vote_buttons() -> void:
	var buttons := {"Yes": _vote_yes, "No": _vote_no, "Abstain": _vote_abstain}
	for choice: String in buttons:
		var button: Button = buttons[choice]
		# Wraps, so a long price line never widens the whole screen.
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var numbers := _whip_numbers(choice)
		if _whips > 0:
			button.text = Text.say("floor_vote.vote_with_whip",
				{"vote": _vote_words[choice], "cost": int(numbers["unit"]) * _whips})
			button.disabled = _voted or _whips > int(numbers["allowed"])
		else:
			button.text = _vote_words[choice]
			button.disabled = _voted
		# A lost whip fight holds the vote to what the whip asked (P15): the other buttons are greyed.
		if not _lock_allows(choice):
			button.disabled = true


## Every real party's own "Vote Resistance" (parties.json's own
## vote_resistance), by party_name rather than party_id — the shape
## FloorVoteEngine wants, matching how its own positions are keyed. A party
## that leaves the column blank is simply absent here; the engine falls
## back to the flat default itself.
func _resistance_by_party() -> Dictionary:
	var resistance: Dictionary = {}
	for party: Dictionary in DataDB.parties:
		var value: Variant = party.get("vote_resistance")
		if value != null:
			resistance[str(party.get("name", ""))] = int(value)
	return resistance


## PartyRow's own effective width — 1080's own base resolution (§3) minus
## Safe's 40px margin on each side. A constant rather than PartyRow.size.x:
## _show_parties() runs from _ready(), before this Control's own sort pass
## is guaranteed to have run, so its size could still read as whatever the
## .tscn shipped (0) rather than what the VBoxContainer above it actually
## gives it once laid out.
const _ROW_WIDTH := 1000.0
const _CARD_WIDTH := 150.0
## How far the arc's peak rises above its own two ends (2026-09-30, Cameron:
## a semicircle, not a cramped single row) — a dome, the two end parties
## lowest and the two middle ones highest, the shape a hemicycle's own back
## benches are usually diagrammed in.
const _ARC_HEIGHT := 110.0
## The space kept under the longest party line.
const PARTY_ROW_GAP := 12.0


## One card per party, positioned along a semicircular arc rather than a
## single row (2026-09-30, Cameron: six full portrait-plus-cue blocks in one
## HBoxContainer row compressed and overlapped on a 1080px-wide screen) —
## left to right in the bill's own position order, the same order Cameron
## asked for (Butsutou, Yezo Heritage Party, Frontier Party, Five Point
## Independents, Keizaijiyuutou, Country Initiative), since that is simply
## the order floor_votes.json's own Floor Vote Party Positions rows are in
## for every real bill. A portrait faced for their disposition, their name
## in their own colour, and their own cue line underneath.
func _show_parties(positions: Array) -> void:
	var cards := _party_row.get_children()
	var last := maxi(cards.size() - 1, 1)
	for index in cards.size():
		var card: Control = cards[index]
		card.visible = index < positions.size()
		# Positioned whether visible or not — cheap, and means a bill with
		# fewer than six real positions (never happens today, but the loop
		# already guards for it) still lays out evenly rather than leaving
		# a gap where a hidden card's own slot would have been.
		# Evenly spaced left to right by x, not by angle: spacing every card
		# an equal angle apart around a true circle bunches the two end
		# cards against their neighbours (cosine is flattest near 0°/180°),
		# which is what overlapped Butsutou/Yezo Heritage Party and
		# Keizaijiyuutou/Country Initiative the first time this was tried —
		# caught on a real screenshot, not guessed at. Evenly spaced x with
		# a sine-curve height keeps the dome look with guaranteed gaps.
		var t := float(index) / float(last)
		var x := t * (_ROW_WIDTH - _CARD_WIDTH)
		var y := _ARC_HEIGHT * (1.0 - sin(PI * t))
		card.position = Vector2(x, y)
		if index >= positions.size():
			continue

		var position: Dictionary = positions[index]
		var portrait: PlaceholderArt = card.get_node("Portrait")
		var swatch: ColorRect = card.get_node("Swatch")
		var name_label: Label = card.get_node("Name")
		var cue_label: Label = card.get_node("Cue")

		var leader_id := str(DataDB.get_party_by_id(str(position.get("party_id", ""))).get("leader_opp_id", ""))
		portrait.kind = PlaceholderArt.Kind.CHARACTER
		portrait.art_id = leader_id if not leader_id.is_empty() else str(position.get("party_id", ""))
		portrait.expression = _expression_for(str(position.get("disposition", "")))
		portrait.head = true   # the leader's head shot when one is drawn (the slot is a 150 px square), else the full-body picture
		portrait.head_ring = _party_color(position)   # the frame the game draws round a head shot

		var color := _party_color(position)
		_show_disc_if_no_portrait(card, portrait, leader_id, color, DataDB.get_party_by_id(str(position.get("party_id", ""))))
		swatch.color = color
		name_label.visible = false   # the leader and the color say which party it is (Cameron, 2026-12-28)
		# The party's colour stays in its disc and the line under it (Cameron, 2026-11-20); the blurb is white on a
		# dark plate so it reads on any room picture.
		cue_label.add_theme_color_override("font_color", Color.WHITE)
		cue_label.add_theme_stylebox_override("normal", ConversationStyles.words_plate())
		cue_label.text = str(position.get("cue_text", ""))
	_fit_party_row.call_deferred()


## The row is as tall as its longest party line needs, so the bill card below never covers one (2026-12-23); never shorter than the scene's
## own height.
func _fit_party_row() -> void:
	await get_tree().process_frame   # wrapped labels know their height only once they have been laid out
	if not is_inside_tree():
		return
	var tallest := _party_row.custom_minimum_size.y
	for card: Control in _party_row.get_children():
		if card.visible:
			tallest = maxf(tallest, card.position.y + card.get_combined_minimum_size().y + PARTY_ROW_GAP)
	_party_row.custom_minimum_size.y = tallest


## A party whose leader has no portrait yet shows a colour disc holding the first kanji of its Japanese name, with the English
## initials small under it (P14, 2026-11-20, Cameron). With a portrait, the portrait stays and the disc is hidden. The disc is
## PartyDiscView's, shared with the level intro.
func _show_disc_if_no_portrait(card: Control, portrait: Control, leader_id: String, _color: Color, party: Dictionary) -> void:
	var disc := card.get_node_or_null("Disc") as Control
	if disc != null:
		card.remove_child(disc)
		disc.queue_free()
	if PartyDiscView.has_portrait(leader_id):
		portrait.visible = true
		return
	portrait.visible = false
	disc = PartyDiscView.build(party, _CARD_WIDTH)
	card.add_child(disc)
	card.move_child(disc, 0)


func _expression_for(disposition: String) -> String:
	match disposition:
		"Supportive": return ArtLoader.GAINING
		"Opposed": return ArtLoader.ATTACKING
		_: return ArtLoader.NEUTRAL


func _party_color(position: Dictionary) -> Color:
	var rgb: Array = position.get("party_color", [128, 128, 128])
	return Color(int(rgb[0]) / 255.0, int(rgb[1]) / 255.0, int(rgb[2]) / 255.0)


func _on_vote(choice: String) -> void:
	Haptics.confirm()
	if not _ready_to_play or _voted or engine == null or not _lock_allows(choice):
		return
	var numbers := _whip_numbers(choice)
	if _whips > int(numbers["allowed"]):
		return   # the button is greyed for this; belt and braces
	_voted = true
	_vote_yes.disabled = true
	_vote_no.disabled = true
	_vote_abstain.disabled = true

	engine.set_whips(_whips)
	var result := engine.choose(choice)
	var bill_name := str(engine.bill().get("bill_name", ""))
	var whipped := int(result.get("whips_applied", 0))
	var whip_cost := whipped * int(numbers["unit"])
	if whipped > 0:
		RunParties.spend_party_support(GameState, whip_cost, Text.say("record.cause_whip", {"bill": bill_name}))
		_whip_note = Text.say("floor_vote.whip_result", {"count": whipped, "cost": whip_cost})
	RunParties.apply_floor_vote_favorability(GameState, result.get("favorability_deltas", {}),
		Text.say("record.cause_vote", {"bill": bill_name}))
	# Into the statute book, applying the bill's own "once" Law Effects.
	RunParties.record_floor_vote(GameState, engine.bill(), result, choice)
	var stance_result := RunStance.apply_stance_vote(GameState, choice)
	var stance_note := ""
	if not stance_result.is_empty():
		_stance_chips = StanceLines.chip_entries(stance_result.get("deltas", {}))
		if int(stance_result.get("party_delta", 0)) != 0 or _stance_chips.is_empty():
			stance_note = Text.say("floor_vote.stance_result", {"changes": StanceLines.describe_changes(
				{}, int(stance_result.get("party_delta", 0)))})

	if bool(result.get("outcome_flipped_by_influence", false)):
		var bill_id := str(engine.bill().get("bill_id", ""))
		var direction := (VoteInfluenceCues.FLIPPED_TO_PASS if bool(result.get("passed", false))
			else VoteInfluenceCues.FLIPPED_TO_FAIL)
		var line := VoteInfluenceCues.resolve(DataDB.vote_influence_cues, bill_id, direction)
		_banner.say(CueBanner.PLAYER, "", line)
		var bonus := FloorVoteEngine.influence_bonus(engine.bill())
		RunParties.apply_floor_vote_influence_bonus(GameState, bonus["reputation"], bonus["party_support"],
			Text.say("record.cause_influence", {"bill": bill_name}))
		RunParties.record_bill_flip(GameState, bill_id)
		RunParties.apply_flip_backing(GameState, engine.bill(), result)

	_show_outcome(result, stance_note)


## The organization chips under the outcome text, rebuilt each time, in two
## headed rows (2026-11-04, Cameron): what the player's own vote moved, and
## what the bill's passing or failing did, which applies however they voted.
func _show_outcome_chips(entries: Array, outcome_entries: Array = [], passed: bool = false) -> void:
	var old := _outcome_body.get_parent().get_node_or_null("OutcomeChips")
	if old != null:
		old.free()
	if entries.is_empty() and outcome_entries.is_empty():
		return
	var box := VBoxContainer.new()
	box.name = "OutcomeChips"
	for group: Array in [[entries, Text.say("record.law_your_vote")],
			[outcome_entries, Text.say("record.law_now_passed" if passed else "record.law_now_failed")]]:
		if (group[0] as Array).is_empty():
			continue
		box.add_child(UiKit.heading(str(group[1])))
		box.add_child(OrgChip.row(OrgChip.merged(group[0])))
	_outcome_body.get_parent().add_child(box)
	_outcome_body.get_parent().move_child(box, _outcome_body.get_index() + 1)


func _show_outcome(result: Dictionary, stance_note: String = "") -> void:
	# The influence note and the choice preview are moot once the vote is cast,
	# and would show through the result panel.
	var info := find_child("InfoScroll", true, false) as Control
	if info != null:
		info.hide()
	var totals: Dictionary = result.get("totals", {})
	var passed := bool(result.get("passed", false))

	_outcome_title.text = Text.say("floor_vote.title")
	_outcome_body.text = Text.say("floor_vote.passed" if passed else "floor_vote.failed", {
		"yes": totals.get("Yes", 0), "no": totals.get("No", 0), "abstain": totals.get("Abstain", 0),
	})
	if not stance_note.is_empty():
		_outcome_body.text += "\n" + stance_note
	if not _whip_note.is_empty():
		_outcome_body.text += "\n" + _whip_note
	if not GameState.last_promise_line.is_empty():
		_outcome_body.text += "\n" + GameState.last_promise_line
	for line: String in GameState.last_law_lines:
		_outcome_body.text += "\n" + line
	for line: String in RequestLines.outcome_lines(GameState.last_patron_outcome):
		_outcome_body.text += "\n" + line

	if RunLevel.is_in_level(GameState):
		StageWorth.add_to(_outcome_body, GameState.level_runner.current_stage())

	_show_outcome_chips(RequestLines.outcome_entries(GameState.last_patron_outcome) + _stance_chips,
		StatuteBook.effect_chips(DataDB.law_effects, str(engine.bill().get("bill_id", "")), passed,
			StatuteBook.ONCE, RunAmendment.law_size(bool(engine.bill().get("amended", false)))), passed)
	_show_result_summary(result, totals, passed)
	_bar_yes.show_segments(_segments_for(result.get("positions", []), "votes_yes"))
	_bar_no.show_segments(_segments_for(result.get("positions", []), "votes_no"))
	_bar_abstain.show_segments(_segments_for(result.get("positions", []), "votes_abstain"))

	_outcome_close.text = (Text.say("outcome.close") if not RunLevel.is_in_level(GameState)
		else (Text.say("outcome.back_to_office") if OutcomePresenter.is_last_stage_of_level()
			else OutcomePresenter.next_stop_label()))

	_outcome_panel.show()


## Aye / Nay / Abstain tiles, a whole-house meter with the pass mark, and one
## line saying what the bill needed and by how much it cleared or missed it.
## Built in code beside OutcomeBody and rebuilt on every call (2026-10-15).
func _show_result_summary(result: Dictionary, totals: Dictionary, passed: bool) -> void:
	var column := _outcome_body.get_parent()
	for old in column.get_children():
		if str(old.name).begins_with("Summary"):
			column.remove_child(old)
			old.queue_free()

	var needed := int(result.get("yes_needed", 0))
	var yes := int(totals.get("Yes", 0))
	var house := yes + int(totals.get("No", 0)) + int(totals.get("Abstain", 0))

	var meter := VoteMeter.new()
	meter.name = "SummaryMeter"
	meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meter.show_totals(yes, int(totals.get("No", 0)), int(totals.get("Abstain", 0)), needed)

	var requirement_text := VoteWords.requirement_label(str(result.get("requirement", FloorVoteEngine.MAJORITY)))
	var reason := Label.new()
	reason.name = "SummaryReason"
	reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reason.text = Text.say("floor_vote.req_line", {
		"requirement": requirement_text, "needed": needed, "house": house}) + " " + (
		Text.say("floor_vote.result_cleared", {"n": yes - needed}) if passed
		else Text.say("floor_vote.result_short", {"n": needed - yes}))

	# The per-party bars are named in the same Aye / Nay words.
	for pair: Array in [["BarYesLabel", "floor_vote.bar_aye"], ["BarNoLabel", "floor_vote.bar_nay"],
			["BarAbstainLabel", "floor_vote.bar_abstain"]]:
		var label := find_child(str(pair[0]), true, false) as Label
		if label != null:
			label.text = Text.say(str(pair[1]))
	var index := _outcome_body.get_index() + 1
	for node: Node in [meter, reason]:
		column.add_child(node)
		column.move_child(node, index)
		index += 1


func _segments_for(positions: Array, vote_field: String) -> Array[Dictionary]:
	var segments: Array[Dictionary] = []
	for position: Dictionary in positions:
		segments.append({
			"color": _party_color(position),
			"votes": int(position.get(vote_field, 0)),
			"label": str(position.get("party_name", "")),
		})
	return segments


func _on_outcome_closed() -> void:
	_messages.clear()
	_banner.clear()

	if not RunLevel.is_in_level(GameState):
		get_tree().quit()
		return

	if not _ready_to_play:
		RunLevel.end_level(GameState)
		SceneChange.to(get_tree(), OFFICE_SCENE)
		return

	# A Floor Vote cannot be lost — it is a decision, not a contest — worth
	# whatever the stage's own win_delta_* fields say, same as Office Hours.
	var level_over := RunLevel.finish_stage(GameState, LevelRunner.WON)

	if level_over:
		RunLevel.end_level(GameState)
		SceneChange.to(get_tree(), OFFICE_SCENE)
	else:
		StageRouting.go_to_next_stage(get_tree(), StageRouting.FLOOR_VOTE_SCENE)


## A stage name that fits stays on one line beside its Japanese accent; one
## too long for the header (large text, a narrow phone) wraps instead of
## pushing the accent off the screen. Same rule as VisitorScreen's.
func _fit_stage_name() -> void:
	var header := _stage_name.get_parent().get_parent() as Control
	var font := _stage_name.get_theme_font("font")
	var font_size := _stage_name.get_theme_font_size("font_size")
	var needed := font.get_string_size(_stage_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var room := header.size.x - _stage_name_jp.get_combined_minimum_size().x - 48.0
	var wrap := needed > room
	_stage_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	_stage_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL if wrap else Control.SIZE_FILL

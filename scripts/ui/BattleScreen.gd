extends Control
## The battle screen.
##
## This owns the engine and routes the player's input to it. It makes no
## rules decisions of its own: every question of "can I play this" or "did
## that win" goes to BattleEngine, and this only shows the answer.
##
## WHAT IT KEEPS, AND WHAT IT HANDS OVER
## It keeps the things that are about the screen as a whole — starting a
## battle, the refresh that fans out to everything else, the status row,
## the reference panel, input, and what happens when a stage ends. Four
## presenters own the rest, each with its own file:
##
##   OpponentPresenter  the speaker row, and which face they are wearing
##   HandPresenter      the cards, kept between refreshes so they can move
##   MessagePresenter   the passing sentences, queued so none is cut short
##   OutcomePresenter   the end-of-stage panel
##
## The split is not tidiness for its own sake. Everything still to come —
## a card animating as it is played, a portrait reacting, a sound cued off
## what just happened — lands in one of those four, and would otherwise all
## have landed here.
##
## Layout, top to bottom, following the UI spec:
##   header        stage name with a small Japanese accent, and the turn count
##   opponent row  portrait, name, and what they are about to do, in words
##   support bar   with the threshold marked and a caption
##   status row    energy pips and the gaffe count
##   hand          three to five cards
##   footer        End turn

const OFFICE_SCENE := StageRouting.OFFICE_SCENE

## Which battle to open when no level is in progress — running this scene on
## its own from the editor. During a level the stage comes from the level.
@export var level_id: String = "LV06"
@export var stage_id: String = "ST02"

var engine: BattleEngine = null

var _stage: Dictionary = {}
var _selected_card_id: String = ""

## The step where a card that makes you discard waits for its discards
## (2026-10-21): the card, the cards chosen so far, and how many it needs.
var _pick_card_id := ""
var _picks: Array = []
var _pick_need := 0
var _pick_bar: HBoxContainer
var _pick_label: Label
var _pick_confirm: Button
## The card tapped once, whose organisation preview is showing.
var _previewed_card_id := ""
var _listening: ListeningStrip = null
## The paper note under the zoomed card (P9), built on first use.
## Space left between a held card's top and the status row above it.
## How solid the Woodblock status plaques and their shadows are (0.9 = 10% see-through).
const STATUS_PLAQUE_ALPHA := 0.9
var _zoom_note: PanelContainer = null
## Woodblock's intent seal (P9 review), drawn beside the intent line.
var _intent_seal: StyleMarks = null
var _intent_box: StyleBoxFlat = null
var _cutins: StyleMarks = null
var _intent_label_node: Label = null

## False when the battle could not be set up. Everything that would touch
## the engine checks this first, so a stage that failed to start shows its
## reason instead of crashing on the next click.
var _ready_to_play := false
## True after the first press of End turn with energy left: the next press ends it (2026-12-28).
var _end_turn_asked := false

## The gaffe count and warning state last announced on the noticeboard, so a
## refresh that changed nothing says nothing. Reset when a stage opens.
var _result_recorded := false
var _loss_cue_done := false
var _loss_cue_pending := false
var _announced_gaffe := 0
var _announced_critical := false

# --- The presenters --------------------------------------------------------
var _speaker: OpponentPresenter = null
var _hand: HandPresenter = null
var _messages: MessagePresenter = null
## The Open Debate popup is shown once per stage, however many bouts follow.
var _open_debate_announced := false
var _outcome: OutcomePresenter = null

## What is said out loud — the card's spoken line, the opponent's answer —
## slammed across the screen (CueBanner.gd). Quieter notices, such as a card
## being refused, stay in _messages.
var _banner: CueBanner = null
## What a move looks like as it lands, and the three stamps (2026-12-30).
var _impact: BattleImpact = null
## A beginner's guided first arena and the small cards after it (2026-12-30); null in any other run.
var _lesson: BattleLesson = null

## The opened card, built once and refilled. Created on first use rather
## than in the scene, so the frame stays a thing the script owns.
var _card_back: CardBackView = null

@onready var _stage_name: Label = %StageName
@onready var _stage_name_jp: Label = %StageNameJP
@onready var _turn_label: Label = %TurnLabel
@onready var _room_notice: Label = %RoomNotice
@onready var _support_bar: SupportBar = %SupportBar
## A flow container (2026-09-27), not a plain row: with a few energy
## buffs stacked the pips wrap onto a second line instead of pushing the
## Inventory/Details buttons off the side of the phone.
@onready var _energy_row: HFlowContainer = %EnergyRow
@onready var _gaffe_label: Label = %GaffeLabel
@onready var _end_turn_button: Button = %EndTurnButton
## Shown only while a won lobbyist room waits to be finished (Flip Vote At, 2026-12-19); built in _ready, above End turn.
var _finish_meeting_button: Button = null
@onready var _details_button: Button = %DetailsButton
@onready var _details_panel: PanelContainer = %DetailsPanel
@onready var _details_text: Label = %DetailsText

## "You: {name}" / "Opponent: {name}" each with their own party name right
## after, coloured with that party's own RGB (PartyDisplay.gd) — a plain
## Label cannot colour part of its own text, so each is an HBoxContainer of
## a plain name Label and a coloured party Label, sitting right where the
## "You:"/"Opponent:" lines used to sit inside _details_text's one big
## joined string. _details_text now only holds the room rules and deck/
## stage line that come before them; _details_text_after holds everything
## that comes after (2026-09-28 UI review: the party labels used to be
## appended at the very end of the whole block, nowhere near the name lines
## they described).
var _you_row: HBoxContainer
var _you_name_label: Label
var _you_party_label: Label
var _opponent_row: HBoxContainer
var _opponent_name_label: Label
var _opponent_party_label: Label
var _details_text_after: Label
var _rules_toggle: Button
var _rules_text: Label
@onready var _card_zoom: PanelContainer = %CardZoom

## The inventory, opened from its button in the header.
var _inventory: InventoryPanel

## The stage's own picture, behind everything. Blank until start_battle()
## names the stage; a background never needs the ID-label a missing
## character portrait gets (PlaceholderArt.show_label).
@onready var _background: PlaceholderArt = %Background

## Your own face, reacting to what you just did (PlayerPortraitPresenter),
## rather than the opponent's own show_state() which reads what they are
## about to do.
var _player_portrait: PlayerPortraitPresenter = null

## Where a press outside an open panel's content began (see _input()).
var _outside_press: Variant = null


func _ready() -> void:
	# The picture under everything: BASE_BATTLE.png if one exists, else BASE.png (2026-10-31).
	BaseImage.install(self, "BATTLE")
	_background.kind = PlaceholderArt.Kind.BACKGROUND
	_background.show_label = false

	_dress_the_table()
	_build_hand()
	_messages = MessagePresenter.new(%Notice, get_tree())
	_outcome = OutcomePresenter.new(
		%OutcomePanel, %OutcomeTitle, %OutcomeHeadline, %OutcomeReason, %OutcomeClose,
		%OutcomeBoosters)

	_end_turn_button.pressed.connect(_on_end_turn)
	_build_finish_meeting_button()
	_details_button.pressed.connect(_toggle_details)
	_details_button.pressed.connect(_withdraw_end_turn)
	%DetailsClose.pressed.connect(func() -> void: _details_panel.hide())
	_build_stage_menu()
	%ZoomClose.pressed.connect(func() -> void: _card_zoom.hide())
	%ZoomPlay.pressed.connect(_play_selected)
	%OutcomeClose.pressed.connect(_on_outcome_closed)

	_build_details_rows()
	_prepare_panels()
	_build_inventory()
	_build_banner()
	_impact = BattleImpact.new()
	add_child(_impact)
	_impact.setup(self, {"bar": _support_bar, "banner": _banner, "me": %PlayerPortrait, "them": %Portrait, "plate": %OpponentName,
		"room": $Safe/Column/OpponentRow/ArtBox, "pill": %IntentLabel,
		"plans": (%IntentLabel as Control).get_parent(), "panel": %OutcomePanel})
	if CityLook.active():
		_city = CityBattle.new()
		_city.setup(self)
	elif BattleFigures.view() == BattleFigures.CLOSE_UP:
		BattleFigures.frame_close_up($Safe/Column/OpponentRow/ArtBox as Control, %PlayerPortrait as Control, %Portrait as Control)
	start_battle()


## The mock-ups' arrangement while the player is in a city abroad, or null (2026-12-25).
var _city: CityBattle = null


## The two sides and the screen's trim: the opponent's portrait and chips, your
## party's colour on the bar, the printed marks and your own portrait.
func _dress_the_table() -> void:
	_speaker = OpponentPresenter.new(
		%Portrait, %OpponentName, %IntentLabel, %GuardLabel, %OpponentGuardLabel,
		%UpcomingIntentLabel)
	_style_intent_tag(%IntentLabel)
	_style_guard_chip(%OpponentGuardLabel)
	# Energy, Guard, Gaffes, Inventory, and Details share one row: these two keep one readable size at every text setting, or Large pushes
	# Details and End turn off the screen, or stacks the energy dots (2026-12-28).
	(%GuardLabel.get_parent() as HBoxContainer).add_theme_constant_override("separation", 6)
	for label: Label in [%GuardLabel, _gaffe_label]:
		label.add_theme_font_size_override("font_size", Levers.whole("text_size_smallest"))
	_style_chrome()
	# Your side of the bar is your party's colour (none: the usual blue).
	var own_party := PartyDisplay.party_name(DataDB.player)
	if not own_party.is_empty():
		_support_bar.player_colour = PartyDisplay.color_for(DataDB.get_party(own_party))
	StyleMarks.add_wave_band(self, 0.0, 40.0)
	StyleMarks.add_print_frame($Safe/Column/OpponentRow/ArtBox as Control)
	_add_gold_diagonal()
	_player_portrait = PlayerPortraitPresenter.new(%PlayerPortrait)


## The hand of cards and what it listens for, with the listening strip and the
## bar for picking discards.
func _build_hand() -> void:
	_hand = HandPresenter.new(%HandRow)
	# A card plays when its middle reaches the bottom of the battle bar (2026-11-19, Cameron).
	_hand.play_line = _support_bar.bottom_y
	_hand.card_chosen.connect(_on_card_chosen)
	_hand.card_flung.connect(_on_card_flung)
	_hand.card_lifted.connect(_on_card_lifted)
	_hand.card_dropped.connect(_on_card_dropped)
	_hand.card_pressed.connect(_on_card_pressed)
	_hand.card_released.connect(_on_card_released)
	_build_listening()
	_build_pick_bar()


## The hidden "finish the meeting" button, placed above End turn.
func _build_finish_meeting_button() -> void:
	_finish_meeting_button = Button.new()
	_finish_meeting_button.name = "FinishMeetingButton"
	_finish_meeting_button.custom_minimum_size = Vector2(0, 110)
	_finish_meeting_button.text = Text.say("battle.finish_meeting")
	_finish_meeting_button.visible = false
	_finish_meeting_button.pressed.connect(_on_finish_meeting)
	_end_turn_button.get_parent().add_child(_finish_meeting_button)
	_end_turn_button.get_parent().move_child(_finish_meeting_button, _end_turn_button.get_index())


## The Details panel's own rows: you, the opponent, the text after them, and
## the room rules behind their Show button.
func _build_details_rows() -> void:
	var details_column := _details_text.get_parent()

	_you_row = HBoxContainer.new()
	_you_row.name = "YouRow"
	_you_name_label = Label.new()
	_you_name_label.theme_type_variation = &"SmallLabel"
	_you_party_label = Label.new()
	_you_party_label.name = "YouParty"
	_you_row.add_child(_you_name_label)
	_you_row.add_child(_you_party_label)

	_opponent_row = HBoxContainer.new()
	_opponent_row.name = "OpponentRow"
	_opponent_name_label = Label.new()
	_opponent_name_label.theme_type_variation = &"SmallLabel"
	_opponent_party_label = Label.new()
	_opponent_party_label.name = "OpponentParty"
	_opponent_row.add_child(_opponent_name_label)
	_opponent_row.add_child(_opponent_party_label)

	_details_text_after = Label.new()
	_details_text_after.name = "DetailsTextAfter"
	_details_text_after.theme_type_variation = &"SmallLabel"
	_details_text_after.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_rules_toggle = Button.new()
	_rules_toggle.name = "RulesToggle"
	_rules_toggle.text = Text.say("details.rules_show")
	_rules_toggle.pressed.connect(_toggle_rules)
	_rules_text = Label.new()
	_rules_text.name = "RulesText"
	_rules_text.theme_type_variation = &"SmallLabel"
	_rules_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rules_text.visible = false

	details_column.add_child(_you_row)
	details_column.move_child(_you_row, _details_text.get_index() + 1)
	details_column.add_child(_opponent_row)
	details_column.move_child(_opponent_row, _you_row.get_index() + 1)
	details_column.add_child(_details_text_after)
	details_column.move_child(_details_text_after, _opponent_row.get_index() + 1)
	details_column.add_child(_rules_toggle)
	details_column.add_child(_rules_text)
	# Under the details, above the Back button.
	details_column.move_child(_rules_toggle, _details_text_after.get_index() + 1)
	details_column.move_child(_rules_text, _rules_toggle.get_index() + 1)


## The full-screen panels start hidden, above the cards, with their backing
## picture and drag scrolling.
func _prepare_panels() -> void:
	_details_panel.hide()
	_card_zoom.hide()
	# The scrolling-screen picture behind the two full-screen panels (2026-11-13).
	BaseImage.install_behind_panel(_details_panel)
	_dress_panels()
	# Details has the same Back as every page: bottom left, always in view, with the text ending above it (one way back, 2026-12-28).
	%DetailsClose.text = Text.say("ui.back")
	OfficeFrameStyles.dress_back(%DetailsClose, OfficeFrameStyles.look())
	(_details_panel.get_node("Foot") as PanelContainer).add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	Layout.set_designed_margin(_details_panel.get_node("Margin") as MarginContainer, "bottom", int(OfficeFrameStyles.touch_height()) + 80)
	for panel: Control in [_details_panel, _card_zoom, %OutcomePanel]:
		# Above a raised or selected card in the hand (z 2 to 4), below the cue banner (Overlay.POPUP_Z).
		panel.z_index = Overlay.POPUP_Z
		var scroll := panel.get_node_or_null("Margin/Scroll") as ScrollContainer
		if scroll != null:
			DragScroll.attach(scroll)
	# The end-of-stage panel is a full-screen scrim behind one card (P14, 2026-11-20). It once faded out along its top edge
	# (2026-11-02, when it was a dark box); as a scrim that left the stage name, the turn counter and the opponent's lines at full
	# brightness above the card (a tester's screenshot, 2026-12-07). It now dims the whole screen evenly, so it takes no soft edge.
	%OutcomePanel.hide()


## The card view and Details in the look in use (2027-01-01, Cameron: both still stood on the old default). The card view is a pop-up card over
## the room, as the Office's card view is; Details is one card on the look's own ground, its buttons dressed as every card's are.
func _dress_panels() -> void:
	var look := OfficeFrameStyles.look()
	_card_zoom.add_theme_stylebox_override("panel", ResultCard.scrim_box())
	ResultCard.around(%ZoomColumn, look)
	%ZoomClose.text = Text.say("ui.back")
	OfficeFrameStyles.dress_card_button(%ZoomClose, look)
	%ZoomClose.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	%ZoomPlay.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	var ground := StyleBoxFlat.new()
	ground.bg_color = BaseImage.ground_colour()
	_details_panel.add_theme_stylebox_override("panel", ground)
	var column := _details_text.get_parent() as Control
	ResultCard.around(column, look)
	for button: Node in column.get_children():
		if button is Button:
			OfficeFrameStyles.dress_card_button(button as Button, look)
			(button as Button).custom_minimum_size.y = OfficeFrameStyles.touch_height()


## The cue banner, which steps aside while a full-screen panel is open.
func _build_banner() -> void:
	_banner = CueBanner.new()
	_banner.name = "CueBanner"
	add_child(_banner)
	# The cue band sits above everything (z 50) and used to lie across the zoomed card,
	# hiding its name and text (design review 2026-11-17, Cameron: hide it while the
	# zoom is open). It steps aside (CueBanner.set_suppressed: its hold and tweens pause)
	# and comes back, with the line it was saying and that line's remaining hold, when
	# the zoom closes.
	# Details and Inventory do the same (tester report 2026-12-11: the cue showed over the Details panel).
	for covering: Control in [_card_zoom, _details_panel, _inventory]:
		covering.visibility_changed.connect(func() -> void:
			_banner.set_suppressed(_card_zoom.visible or _details_panel.visible or _inventory.visible))


## The Inventory button beside Details, and the panel it opens — the same
## InventoryPanel the Office uses, in its stage mode, so an item is used on
## this battle (design/proposals/inventory.md). Using one is free and is not
## a card play; the screen just redraws what it changed.
func _build_inventory() -> void:
	_inventory = InventoryPanel.new()
	_inventory.name = "InventoryPanel"
	_inventory.context = Items.STAGE
	_inventory.on_used = func(_result: Dictionary) -> void: _refresh()
	add_child(_inventory)

	var button := Button.new()
	button.name = "InventoryButton"
	button.set_meta("compact", true)   # slim padding like Details, so the row stays short on a 9:16 phone (Layout)
	button.text = Text.say("inventory.button")
	button.custom_minimum_size = _details_button.custom_minimum_size
	button.size_flags_vertical = _details_button.size_flags_vertical
	button.pressed.connect(_inventory.show_inventory)
	button.pressed.connect(_withdraw_end_turn)
	var parent := _details_button.get_parent()
	parent.add_child(button)
	parent.move_child(button, _details_button.get_index())


## The picture ends where the hand's scroll bar begins (Cameron, 2026-11-06),
## so the bar never sits over it. The picture pans, so the whole of it can
## still be seen. Everything below is the plain panel.
func _fit_background() -> void:
	if _city != null:
		return   # the city's arrangement places the picture itself
	var column := get_node_or_null("Safe/Column")
	if column == null:
		return
	var edge: Control = column.get_node_or_null("HandScrollBar")
	if edge == null or not edge.is_visible_in_tree():
		edge = %HandRow.get_parent() as Control
	var bottom := edge.get_global_rect().position.y - get_global_rect().position.y
	if bottom <= 0.0 or bottom >= size.y:
		return
	for node_name: String in ["Background", "BackgroundScrim"]:
		var strip := get_node(node_name) as Control
		strip.anchor_bottom = 0.0
		strip.offset_bottom = bottom
	var panel := get_node("BackgroundPanel") as Control
	panel.anchor_top = 0.0
	panel.offset_top = bottom


## The items this stage began with, kept so a save point can reuse them.
var _stage_item_bonuses: Dictionary = {}


## True when GameState holds a save point for exactly this stage.
func _checkpoint_applies() -> bool:
	return not GameState.stage_checkpoint.is_empty() \
		and str(GameState.stage_checkpoint.get("key", "")) == RunLevel.stage_checkpoint_key(GameState)


## Saves the run the moment an opponent is defeated in a stage with several,
## so a closed app resumes at the next opponent. A stage with one opponent has
## nothing to save: the save from before it covers it.
func _save_checkpoint() -> void:
	if engine == null or not RunLevel.is_in_level(GameState):
		return
	var point := engine.checkpoint()
	if point.is_empty():
		return
	GameState.stage_checkpoint = {"key": RunLevel.stage_checkpoint_key(GameState),
		"item_bonuses": _stage_item_bonuses.duplicate(), "engine": point}
	SaveManager.save_checkpoint()


## Opens the next battle.
##
## When a level is in progress, that means the level's current stage. When
## it isn't — opening this scene directly from the editor, say — it falls
## back to the module and step set in the inspector, so the scene stays
## runnable on its own.
func start_battle() -> void:
	var config: Dictionary = {}

	# The app was closed on this stage's result screen: the result was saved
	# when it was shown, so count it now and move on (2026-11-11, Cameron).
	if RunLevel.is_in_level(GameState):
		var saved := RunLevel.pending_result_for_current_stage(GameState)
		if not saved.is_empty():
			_ready_to_play = false
			_conclude_stage.call_deferred(saved)
			return

	if RunLevel.is_in_level(GameState):
		var runner := GameState.level_runner
		# The run's standing, not the starting values: a press conference
		# earlier in the level has already moved reputation, and the stage
		# after it should be fought with the reputation you actually have.
		config = BattleSetup.for_playtest_stage(
			runner.current_stage(), runner.carried_buffs(), GameState.meta)
		# Items used before this stage: a Coffee from the Office for "the
		# next stage", and any level buff still running. Spent by asking.
		if not config.is_empty():
			# Picking up a stage saved at an opponent's defeat: the items it
			# began with were already spent, so reuse them.
			if _checkpoint_applies():
				config["item_bonuses"] = (GameState.stage_checkpoint.get("item_bonuses", {}) as Dictionary).duplicate()
			else:
				config["item_bonuses"] = RunInventory.take_item_bonuses_for_stage(GameState)
			_stage_item_bonuses = config["item_bonuses"]
	else:
		config = BattleSetup.for_level_stage(level_id, stage_id)

	if config.is_empty():
		_ready_to_play = false
		_messages.say(Text.say("battle.no_stage"))
		StageStartFailure.show_on(self, Text.say("battle.no_stage"))
		return

	_stage = config.get("stage", {})
	var stage_id := str(_stage.get("stage_id", ""))
	_background.art_id = stage_id
	_player_portrait.show_state(stage_id)

	engine = BattleEngine.new()
	_inventory.engine = engine
	if not engine.setup(config):
		# A battle that cannot start says why, in words, rather than
		# presenting an empty screen. Nothing is left playable either: a
		# half-built battle that accepts input crashes instead of failing.
		_ready_to_play = false
		_end_turn_button.disabled = true
		var why := Text.say("battle.cannot_start",
			{"problems": "\n• ".join(Array(engine.setup_problems))})
		_messages.say(why)
		StageStartFailure.show_on(self, why)
		return

	_ready_to_play = true
	# From here until the stage is finished, the only save is the one taken
	# when an opponent is defeated (_save_checkpoint); otherwise coming back
	# to a save means coming back to the start of this stage.
	GameState.mid_stage = RunLevel.is_in_level(GameState)
	if RunLevel.is_in_level(GameState):
		if _checkpoint_applies():
			engine.restore_checkpoint(GameState.stage_checkpoint.get("engine", {}))
		else:
			GameState.stage_checkpoint = {}

	# English first, with the Japanese beside it as a small muted accent.
	_stage_name.text = str(_stage.get("name_en", "Battle"))
	_stage_name_jp.text = UiKit.jp(_stage)
	_stage_name_jp.visible = not _stage_name_jp.text.is_empty()   # no Japanese name, nothing shown
	_fit_stage_name.call_deferred()
	_support_bar.unit = str(_stage.get("bar_unit", "Support"))

	# A fresh stage announces its own opening gaffe count rather than
	# inheriting whatever the last one finished on.
	_announced_gaffe = 0
	_announced_critical = false
	_room_notice.hide()

	Audio.play_music("music_battle")
	# Keep the picture above the hand's scroll bar, now and whenever layout moves it.
	var hand_bar := get_node_or_null("Safe/Column/HandScrollBar")
	if hand_bar != null and not hand_bar.item_rect_changed.is_connected(_fit_background):
		hand_bar.item_rect_changed.connect(_fit_background)
	_fit_background.call_deferred()

	EventBus.turn_started.emit(engine.state.turn)
	# And what the opponent opens with. This used to be left out, so the very
	# first intent of every stage — the one the player reads before playing
	# anything — never reached the noticeboard at all.
	EventBus.intent_revealed.emit(engine.current_intent())
	_refresh()
	# A rival in the campaign's debate has something to say to the player first (2026-12-26).
	var opening := str(engine.current_opponent().get("opening_line", ""))
	if not opening.is_empty():
		_banner.say(CueBanner.OPPONENT, OpponentPresenter.display_name(engine), Text.say("battle.question_prompt", {"question": opening}))
	# The opening question, the same way the opponent's own opening intent
	# just was — the room's first word, before the player has done anything.
	_announce_question()
	_start_lesson()


## A beginner's run: the lesson over the first arena, or the small card a room calls for (BattleLesson).
func _start_lesson() -> void:
	if not RunBeginner.is_on(GameState) or not RunLevel.is_in_level(GameState):
		return
	_lesson = BattleLesson.new()
	add_child(_lesson)
	_lesson.setup(self, engine, _hand, {"bar": _support_bar, "gaffe": _gaffe_label, "plan": (%IntentLabel as Control).get_parent(),
		"quiet": _screen_is_quiet, "choose": _raise_card})
	_lesson.begin()
	_refresh()


## True while the arena waits for the player and nothing lies over it.
func _screen_is_quiet() -> bool:
	return not (_impact.playing or _banner.is_showing() or _card_zoom.visible or _details_panel.visible or _inventory.visible
		or _hand.any_lifted() or not _pick_card_id.is_empty() or (_menu_panel != null and _menu_panel.visible)
		or (_how_to_play_panel != null and _how_to_play_panel.visible))


## Raises a card as the first tap on it does, so one more tap opens it.
func _raise_card(card_id: String) -> void:
	if _previewed_card_id != card_id:
		_on_card_chosen(card_id)


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _refresh() -> void:
	if engine == null or not _ready_to_play:
		return

	var state := engine.state

	# The reporters' questions are the opposition in a press conference, so
	# they take the place of the turn count as well as the intent line.
	_turn_label.text = (engine.question_caption() if engine.is_press_conference()
		else engine.turn_caption())

	_speaker.show_state(engine, str(_stage.get("stage_id", "")))
	_refresh_intent_seal()
	_refresh_intent_pill()

	if state.bar != null:
		# A scored stage has no threshold, so the bar must not draw a line or
		# claim a number is needed to win. A press conference does have one
		# (2026-09-27): it still runs every question, but the tone it closes
		# on is judged against it, so the player is told the target up front.
		var has_threshold := state.win_mode != "score" and (not engine.is_press_conference()
			or state.bar.threshold > 0)
		# Reaching the threshold ends the STAGE only when nobody else is
		# waiting to rise. On the floor it ends one debater of five.
		var wins_stage := not engine.has_more_opponents()
		_support_bar.show_bar(state.bar, has_threshold,
			OpponentPresenter.display_name(engine),
			BattleNarration.is_percent(_stage), wins_stage)

	_refresh_energy(state)
	_refresh_gaffe(state)
	if _city != null:
		_city.refresh(engine, _stage_asks_questions())
	_hand.show_state(engine)
	if not _pick_card_id.is_empty():
		_hand.set_picks(_pick_card_id, _picks)
	_clear_preview()
	_refresh_listening()
	# The Details panel is only rebuilt while it is open (2026-10-11,
	# performance pass): it is hidden almost all the time. Opening it fills it.
	if _details_panel.visible:
		_refresh_details(state)

	UiKit.release_hold(_end_turn_button)
	_end_turn_button.disabled = state.is_over()
	_end_turn_asked = false
	_word_end_turn()
	_finish_meeting_button.visible = engine.can_finish_meeting()

	if state.is_over():
		_record_result_once()
		if state.outcome == "win":
			_player_portrait.show_victory()
		else:
			_player_portrait.show_defeat()
		# The result panel starts BELOW the picture box, so the victory and
		# defeat poses (yours and the beaten opponent's) stay in view instead
		# of sitting behind the dimmed panel (2026-10-31, Cameron's playtest).
		%OutcomePanel.offset_top = $Safe/Column/OpponentRow/ArtBox.get_global_rect().end.y
		if not _show_bill_loss_cue(state):
			_outcome.show_outcome(engine, _stage)


## A lost Act (a stage whose loss ends a bill level) says why the player was
## taken off it before the result panel appears (2026-11-12, Cameron): the party
## pulled them away, or, when the gaffe meter filled, their staff did. The band
## wears the party colour or crimson instead of gold. True while the cue is
## still to be shown or showing; the result panel follows it.
func _show_bill_loss_cue(state: BattleState) -> bool:
	if _loss_cue_pending:
		return true
	if _loss_cue_done or not RunLevel.is_in_level(GameState) or GameState.level_runner == null:
		return false
	var kind := BillLossCue.kind(
		not RunStance.level_bill(GameState).is_empty() and not DataDB.is_runtime_level(
			str(GameState.level_runner.level.get("level_id", ""))),
		state.outcome == "loss", LevelRunner.loss_ends_level(_stage),
		GameState.level_runner.abandoned, state.gaffe >= state.gaffe_limit)
	if kind == BillLossCue.NONE:
		return false
	_loss_cue_done = true
	var line := ""
	var edge := ResignScreen.CRIMSON
	if kind == BillLossCue.PARTY:
		line = Text.say("bill_loss.party")
		edge = PartyDisplay.color_for(DataDB.get_party(str(DataDB.player.get("party", ""))))
	else:
		line = Text.say("bill_loss.tongue_staff" if not GameState.staff_hired.is_empty()
			else "bill_loss.tongue_party_staff")
	_loss_cue_pending = true
	_impact.afterwards(func() -> void:
		_banner.drained.connect(_after_loss_cue, CONNECT_ONE_SHOT)
		_banner.say(CueBanner.PHASE, "", line, "", edge))
	return true


func _after_loss_cue() -> void:
	_loss_cue_pending = false
	if engine != null and engine.state.is_over():
		_outcome.show_outcome(engine, _stage)


## A room whose cards are answers to a drawn question (BattleSetup.
## QUESTION_POOL_BY_STAGE — Town Hall today) but whose bar is not Single, so
## the reporter-shaped row a press conference gets never shows it
## (OpponentPresenter.show_state()'s own check). A press conference itself
## is excluded too — that room already says this in the opponent row.
##
## Gates two things, both 2026-09-26: which room gets the CueBanner showing
## the question by default and the opponent's own cue after the player
## acts, rather than narration (see _announce_question()/_on_end_turn());
## and which room gets %RoomNotice at all (_show_room_notice()).
func _stage_asks_questions() -> bool:
	return engine != null and not engine.is_press_conference() \
		and int(_stage.get("question_pool_size", 0)) > 0


## The drawn question, as the CueBanner's own default content — what is on
## screen until the player's turn gives the banner something else to say
## (_on_end_turn()'s own cue-or-silence). Cameron, 2026-09-26: this used to
## be a separate, always-on label; now it rides the same banner every other
## spoken line in the game does, and the label that used to hold it
## (%RoomNotice) carries what actually HAPPENED instead — see
## _show_room_notice(). Does nothing outside a question-asking room.
func _announce_question() -> void:
	# A press conference asks its questions the same way (2026-10-16).
	if not (_stage_asks_questions() or (engine != null and engine.is_press_conference())):
		return
	if engine.turn_question().is_empty():
		_announce_open_debate()
		return
	_impact.afterwards(func() -> void: _banner.say(CueBanner.OPPONENT, OpponentPresenter.question_speaker_name(engine), _question_line()))


## The question of this turn as it is spoken, "" when there is none.
func _question_line() -> String:
	var question := engine.turn_question()
	return "" if question.is_empty() else Text.say("battle.question_prompt", {"question": str(question.get("text", ""))})


## A new move is made: lines of the moves before it that are still up or waiting are dropped, so none is ever spoken to somebody who has
## left (Cameron, 2027-01-01). Returns whether the question of this turn was among them: it is asked again if it still stands.
func _drop_old_lines() -> bool:
	var unread := not _question_line().is_empty() and _banner.holds(_question_line())
	_banner.clear()
	return unread


## The popup for the next opponent stepping up (2026-11-02): the gold PHASE
## band, shown when a bout was just won and another opponent takes over. It
## used to ride along inside the card's outcome line ("X is finished — Y
## rises"), which buried it. `bout` is the engine's own "bout_won" record;
## nothing is said when it is empty or when the beaten opponent was the last. While a move plays, BattleImpact shows a plate instead.
func _announce_next_opponent(bout: Variant) -> void:
	if _impact.playing or not (bout is Dictionary) or (bout as Dictionary).is_empty():
		return
	if int((bout as Dictionary).get("remaining", 0)) <= 0 or engine == null or engine.state.is_over():
		return
	var finished := str((bout as Dictionary).get("finished", "")).strip_edges()
	if finished.is_empty():
		finished = Text.say("narration.that_opponent")
	_banner.say(CueBanner.PHASE, Text.say("battle.next_up.tag"),
		Text.say("battle.next_up.title", {"next": OpponentPresenter.display_name(engine)}),
		Text.say("battle.next_up.detail", {"who": finished}))


## The popup for a room that has run out of questions but not of opponents
## (2026-11-02): "Open Debate!" on the CueBanner's gold PHASE band, once per
## stage. Called wherever a turn can begin (the stage's start, the end of a
## turn, and after a card that finished a bout and so began a new one).
func _announce_open_debate() -> void:
	if _open_debate_announced or engine == null or not engine.in_open_debate():
		return
	_open_debate_announced = true
	_impact.afterwards(func() -> void: _banner.say(CueBanner.PHASE, Text.say("battle.open_debate.tag"),
		Text.say("battle.open_debate.title"),
		Text.say("battle.open_debate.detail", {"opponent": OpponentPresenter.display_name(engine)})))


## What just happened, in a question-asking room only: the opponent's own
## narration, a bout finishing, or the player's own pass/decline penalty —
## everything that used to compete with the question/cue for the CueBanner,
## or sit in the separate %Notice queue, moved here instead. Blank text
## hides the label rather than leaving stale words up from a turn ago.
func _show_room_notice(text: String) -> void:
	if not _stage_asks_questions():
		return
	if text.is_empty():
		_room_notice.hide()
		return
	_room_notice.text = text
	_room_notice.show()


## Energy as pips rather than a number: three small marks are quicker to
## count than "3 / 3" is to read.
## The stage title is one line across the whole width of the screen, a step smaller than a heading; a longer name scrolls inside its plate
## (TitleScroll, 2026-12-26; it was cut with "..." before) (Cameron, 2026-12-07, a tester's report: "Committee on Government Administration: Specified Skilled Worker Visa" took five
## lines beside the Japanese name and the turn counter and crowded the battle). The Japanese accent and the turn counter share the
## thin row under it; the full name is the first line of the Details panel. The size is taken from the theme each time, so the
## player's text-size setting still applies.
func _fit_stage_name() -> void:
	_stage_name.remove_theme_font_size_override("font_size")
	var base := _stage_name.get_theme_font_size("font_size")
	_stage_name.add_theme_font_size_override("font_size", maxi(1, roundi(float(base) * Levers.num("stage_title_scale"))))
	TitleScroll.attach(_stage_name)


func _refresh_energy(state: BattleState) -> void:
	# One pip per point available, which is a turn's worth normally and the
	# whole pool in a caucus. Reading energy_per_turn here would draw three
	# pips for a five-point pool and quietly lie about what is left.
	var wanted := maxi(state.energy_max, 1)
	if _city != null:
		CityBattle.fill_energy(_energy_row, state.energy, wanted)
		return

	# Pips are kept rather than rebuilt: they are cheap, but a pip that
	# survives a refresh is a pip that can be animated when it is spent.
	while _energy_row.get_child_count() > wanted:
		_energy_row.get_child(_energy_row.get_child_count() - 1).queue_free()
		_energy_row.remove_child(_energy_row.get_child(_energy_row.get_child_count() - 1))
	while _energy_row.get_child_count() < wanted:
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(26, 26)
		_energy_row.add_child(pip)

	for index in _energy_row.get_child_count():
		var box := StyleBoxFlat.new()
		box.set_corner_radius_all(13)
		box.bg_color = (Color(0.95, 0.85, 0.45) if index < state.energy
			else Color(0.30, 0.30, 0.34))
		(_energy_row.get_child(index) as Panel).add_theme_stylebox_override("panel", box)


## The gaffe counter turns red ONLY when one more gaffe would end the stage.
## Colouring it earlier would cry wolf and make the real warning meaningless.
func _refresh_gaffe(state: BattleState) -> void:
	var critical := engine.gaffe_is_critical()
	_gaffe_label.text = Text.say("battle.gaffes_status", {"current": state.gaffe, "limit": state.gaffe_limit})
	# SmallLabel either way — same size as Guard beside it — so turning
	# critical only changes the colour and weight, never the size.
	_gaffe_label.theme_type_variation = "GaffeWarning" if critical else "SmallLabel"
	# One gaffe from defeat: light words on a solid plate in the look's own warning colors (the UI Styles tab's alert_ tokens, 2026-12-30,
	# Cameron). It was dark red words on a see-through dark plate, which vanished over a dark room.
	if critical:
		_gaffe_label.add_theme_stylebox_override("normal", UiStyle.alert_box(%GuardLabel.get_theme_stylebox("normal")))
		_gaffe_label.add_theme_color_override("font_color", UiStyle.colour("alert_ink", Color.WHITE))
		_gaffe_label.add_theme_constant_override("outline_size", 0)
	else:
		_gaffe_label.remove_theme_color_override("font_color")
		_gaffe_label.remove_theme_constant_override("outline_size")
		if UiStyle.current() == UiStyles.WOODBLOCK:
			_gaffe_label.add_theme_stylebox_override("normal", %GuardLabel.get_theme_stylebox("normal"))   # the same small card as Guard beside it
		else:
			_gaffe_label.remove_theme_stylebox_override("normal")

	# Announced only when it MOVED. This used to fire on every refresh — every
	# card, every turn, every stage opened — so a gaffe sound would have gone
	# off several times a turn, including on turns where nothing happened. The
	# label is redrawn regardless; redrawing a label is cheap and announcing a
	# thing that did not happen is not.
	if state.gaffe == _announced_gaffe and critical == _announced_critical:
		return
	var delta := state.gaffe - _announced_gaffe
	_announced_gaffe = state.gaffe
	_announced_critical = critical
	EventBus.gaffe_changed.emit(state.gaffe, delta, state.gaffe_limit, critical)


## Who is in the room, and what it takes to win one of them over.
##
## Both of these are rules a player would otherwise have to work out by
## losing: that the people already against you cost more to win than the
## people who have not decided, and that the audience is not the same crowd
## from one stage to the next.
func _room_lines(state: BattleState) -> Array[String]:
	var lines: Array[String] = []

	var parts: Array[String] = []
	for entry: Dictionary in RoomMix.entries(_stage, DataDB.segments, Text.say("battle.room_mix_other")):
		parts.append("%d%% %s" % [int(entry["pct"]), str(entry["name"])])
	if not parts.is_empty():
		lines.append(Text.say("battle.room_mix", {"mix": CauseLines.join(parts)}))

	return lines


func _refresh_details(state: BattleState) -> void:
	# The room's own rules come first, defaults included. Nine kinds of stage
	# now differ in how they hand out energy, how many questions they ask and
	# what winning means, and this panel used to explain only the two cases
	# that were unusual — so a policy study looked like it had finite energy.
	# The turns and how to win now open the Room rules section instead
	# (Cameron's playtest, 2026-10-31); the top keeps only the bill stance.
	var lines: Array[String] = []
	# The title above the battle is one line that scrolls when it is long, so the whole name is the first thing the Details panel says.
	lines.append(Text.say("battle.stage_full_name", {"name": _stage_name.text}))
	if not _lean().is_empty():
		lines.append(Text.say("battle.stance_head", {
			"bill": str(DataDB.get_bill(_bill_id()).get("bill_name", "")),
			"lean": StanceLines.lean_name(_lean())}))

	_details_text.text = "\n".join(lines)

	# The player's and the current opponent's own name, each with their party
	# right beside it rather than several lines further down (2026-09-28 UI
	# review) — an HBoxContainer per side so only the party half is coloured.
	var player := DataDB.player
	if str(player.get("name_en", "")).is_empty():
		_you_row.hide()
	else:
		_you_row.show()
		_you_name_label.text = Text.say("battle.you_name", {"name": player.get("name_en", "")})
	_show_party_line(_you_party_label, PartyDisplay.party_name(player))

	# No row at all where there is nobody, rather than "Opponent: ,".
	var opponent := engine.current_opponent()
	if opponent.is_empty():
		_opponent_row.hide()
	else:
		_opponent_row.show()
		_opponent_name_label.text = Text.say("battle.opponent_name", {"name": opponent.get("name", "")})
	_show_party_line(_opponent_party_label, PartyDisplay.party_name(opponent))

	var after: Array[String] = []

	# Asked, not sniffed. This used to test whether the sentence began with
	# "Nothing", so rewording that line would have silently hidden the block.
	if RunLevel.is_in_level(GameState) and GameState.level_runner.anything_carried():
		after.append("")
		after.append(GameState.level_runner.describe_carried_buffs(
			BattleSetup.booster_names(), Text.phrase()))

	# A developer note about missing data, not something a player can act on.
	if engine.used_default_intent_pattern and OS.is_debug_build():
		after.append("")
		after.append(Text.say("battle.default_pattern"))

	# 2026-09-22 workbook: stages.json no longer carries "signature_rule" at
	# all, so this is always empty now and the block below never shows. Left
	# in rather than deleted — it costs nothing, and degrades to nothing
	# happening rather than an error if the column ever comes back under a
	# different name.
	var rule := str(_stage.get("signature_rule", ""))
	if not rule.is_empty():
		after.append("")
		after.append(rule)

	_details_text_after.text = "\n".join(after)
	_details_text_after.visible = not after.is_empty()
	_rules_text.text = "\n".join(_rules_lines(state))
	_refresh_details_orgs(engine)


## The lines behind the Room rules toggle: how many questions and what
## skipping one costs, the deck counts, and who is in the room.
func _rules_lines(state: BattleState) -> Array[String]:
	var lines: Array[String] = StageBrief.headline(_stage, state)
	lines.append_array(StageBrief.details(_stage, state))
	lines.append(Text.say("battle.deck_hand_discard", {
		"deck": state.deck.size(), "hand": state.hand.size(), "discard": state.discard.size()}))
	lines.append_array(_room_lines(state))
	return lines


func _toggle_rules() -> void:
	_rules_text.visible = not _rules_text.visible
	_rules_toggle.text = Text.say("details.rules_hide" if _rules_text.visible else "details.rules_show")


## The organization chips in the Details panel: who is with and against the
## player's bill stance, and who the answers have pleased or annoyed so far.
func _refresh_details_orgs(engine: BattleEngine) -> void:
	var column := _details_text_after.get_parent()
	var old := column.get_node_or_null("DetailsOrgs")
	if old != null:
		old.free()
	var rows: Array[Control] = []
	# Who is listening this turn, the same organizations as the strip on the
	# stage screen. It replaces the With you / Against you chips, which read
	# as confusing next to the question's own organizations (2026-10-31).
	var scrutiny := _scrutiny_ids()
	if not scrutiny.is_empty():
		var heading := UiKit.line(Text.say("battle.scrutiny_heading"), "SmallLabel")
		heading.custom_minimum_size = Vector2.ZERO
		rows.append(heading)
		var flow := HFlowContainer.new()
		flow.name = "ScrutinyRow"
		flow.add_theme_constant_override("h_separation", 12)
		var tastes := _tastes_for(scrutiny)
		for booster_id: String in scrutiny:
			if not OrgChip.name_of(booster_id).is_empty():
				flow.add_child(OrgChip.make(booster_id, 0, false, 80.0, false, str(tastes.get(booster_id, ""))))
		rows.append(IconPlate.wrap(flow))
	for group_rows: Array[Control] in [StanceLines.org_group("battle.pleased_heading", engine.pleased_boosters(), true),
			StanceLines.org_group("battle.annoyed_heading", engine.displeased_boosters(), false)]:
		for row: Control in group_rows:
			rows.append(IconPlate.wrap(row) if row is HFlowContainer else row)
	if rows.is_empty():
		return
	var box := VBoxContainer.new()
	box.name = "DetailsOrgs"
	for row: Control in rows:
		box.add_child(row)
	column.add_child(box)
	column.move_child(box, _details_text_after.get_index())


## Fills a "You"/"Opponent" party label, or hides it when there is no
## party to show — a protagonist or opponent with none, per data (some
## opponents are not party members at all).
func _show_party_line(label: Label, party: String) -> void:
	if party.is_empty():
		label.hide()
		return
	label.text = " · %s" % party
	PartyLabel.apply(label, DataDB.get_party(party))
	label.show()


# ---------------------------------------------------------------------------
# Input
# ---------------------------------------------------------------------------

## Tapping a card opens the zoom view. Nothing is played until the player
## confirms there, so a mis-tap never costs a turn.
func _on_card_chosen(card_id: String) -> void:
	if not _ready_to_play:
		return
	_withdraw_end_turn()
	if not _pick_card_id.is_empty():
		_toggle_pick(card_id)
		return
	var card := DataDB.get_card(card_id)
	# Every card takes two taps (Cameron, 2026-11-18): the first raises it to the front and selects it, showing
	# what it would do to organisations when it would move any; a second tap, or Read, opens the card.
	if _previewed_card_id != card_id:
		_previewed_card_id = card_id
		_hand.select_only(card_id)
		# A card that moves no organization shows that too: a 0 on every icon, as a card that moves some shows its
		# changes (Cameron, 2026-11-18).
		_listening.preview(OrgPreview.changes(engine, card))
		return
	_open_card(card_id)


func _open_card(card_id: String) -> void:
	_clear_preview()
	_selected_card_id = card_id
	var card := DataDB.get_card(card_id)

	if _card_back == null:
		_card_back = CardBackView.new()
		# Big enough to read at arm's length: at 1250 tall the card is about
		# 890 wide, which is most of a 1080 screen. The back exists to be
		# read, so it is worth the room.
		#
		# BOTH numbers, not just the height. Leaving the width at zero meant
		# the card was laid out once at no width at all and only corrected
		# itself on the resize that followed — a frame of stretched artwork
		# every time a card was opened.
		_card_back.custom_minimum_size = Vector2(
			1250.0 * CardBackView.ASPECT, 1250.0)
		_card_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		%ZoomColumn.add_child(_card_back)
		%ZoomColumn.move_child(_card_back, 0)

	var effect_text := CardView.describe_effect(engine.preview(card), card)
	_card_back.show_card(card, effect_text)
	_show_zoom_note(effect_text, engine.card_cost(card))

	%ZoomPlay.disabled = (engine.card_cost(card) > engine.state.energy
		or not engine.play_block(card).is_empty())
	PopupCardStyles.undress(%ZoomPlay)   # its dress says whether it can be pressed, so it is put on afresh
	LevelBriefingStyles.dress_button(%ZoomPlay, OfficeFrameStyles.look(), true, not %ZoomPlay.disabled)
	%ZoomPlay.custom_minimum_size.y = OfficeFrameStyles.touch_height()
	%ZoomPlay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_zoom.show()


## Woodblock: the labels that sit straight on the room picture (the speaker line, the threshold, the
## tally, Guard and Gaffes) get the same cartouche as the room and turn plates at the top: paper, an
## ink edge and a vermilion offset shadow, with the plate and its shadow both 10% see-through. The
## buttons beside them keep their own plain paper.
func _style_status_plaques() -> void:
	var paper := UiStyle.colour("paper", Color(0.97, 0.94, 0.88))
	var shadow := UiStyle.colour("vermilion", Color(0.76, 0.23, 0.13))
	var bar := %SupportBar as Control
	for label: Label in [%OpponentName, bar.get_node("Caption"), bar.get_node("Readout"), %GuardLabel, _gaffe_label]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color(paper.r, paper.g, paper.b, STATUS_PLAQUE_ALPHA)
		box.border_color = UiStyle.colour("ink", Color(0.11, 0.1, 0.09))
		box.set_border_width_all(2)
		box.shadow_color = Color(shadow.r, shadow.g, shadow.b, STATUS_PLAQUE_ALPHA)
		box.shadow_offset = Vector2(6, 6)
		box.shadow_size = 1
		box.set_corner_radius_all(2)
		box.content_margin_left = 5.0
		box.content_margin_right = 5.0
		box.content_margin_top = 3.0
		box.content_margin_bottom = 3.0
		label.add_theme_stylebox_override("normal", box)


## The battle's own furniture in the style in use (P9, 2026-11-17): the room and turn plates and the
## End Turn button. Living Office: rounded plates and an amber pill. Broadcast: slanted plates with a
## gold rule and a gold slanted End Turn. Woodblock: cartouches with a red offset shadow and an indigo
## plank. The words are the same in every style.
func _style_chrome() -> void:
	if CityLook.active():
		return   # CityBattle dresses these
	var style := UiStyle.current()
	var plate := UiStyle.plate_colour()
	for label: Label in [_stage_name, _turn_label]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color(plate.r, plate.g, plate.b, 0.9)
		box.content_margin_left = 16.0
		box.content_margin_right = 16.0
		box.content_margin_top = 4.0
		box.content_margin_bottom = 4.0
		match style:
			UiStyles.LIVING_OFFICE:
				box.set_corner_radius_all(16)
			UiStyles.BROADCAST:
				box.skew = Vector2(SlantBar.SLANT * 0.5, 0.0)
				box.border_width_bottom = 4
				box.border_color = _gold()
				box.set_corner_radius_all(2)
			UiStyles.WOODBLOCK:
				box.bg_color = UiStyle.colour("paper", Color(0.97, 0.94, 0.88))
				box.border_color = UiStyle.colour("ink", Color(0.11, 0.1, 0.09))
				box.set_border_width_all(2)
				box.shadow_color = UiStyle.colour("vermilion", Color(0.76, 0.23, 0.13))
				box.shadow_offset = Vector2(6, 6)
				box.shadow_size = 1
				box.set_corner_radius_all(2)
		label.add_theme_stylebox_override("normal", box)
	if style == UiStyles.WOODBLOCK:
		_style_status_plaques()
	var end_turn := %EndTurnButton as Button
	var fill := StyleBoxFlat.new()
	var ink: Color
	match style:
		UiStyles.BROADCAST:
			fill.bg_color = UiStyle.colour("gold", Color(0.89, 0.7, 0.25))
			fill.skew = Vector2(SlantBar.SLANT, 0.0)
			fill.set_corner_radius_all(2)
			ink = UiStyle.colour("ground", Color(0.04, 0.07, 0.12))
		UiStyles.WOODBLOCK:
			fill.bg_color = UiStyle.colour("indigo", Color(0.13, 0.19, 0.35))
			fill.border_color = UiStyle.colour("vermilion", Color(0.76, 0.23, 0.13))
			fill.border_width_right = 22
			fill.set_corner_radius_all(2)
			ink = UiStyle.colour("paper", Color(0.97, 0.94, 0.88))
		_:
			fill.bg_color = UiStyle.colour("accent", Color(1.0, 0.84, 0.54))
			fill.set_corner_radius_all(55)
			ink = UiStyle.colour("ink_on_paper", Color(0.17, 0.11, 0.07))
	fill.set_content_margin_all(14)
	for state: String in ["normal", "hover", "pressed", "focus"]:
		end_turn.add_theme_stylebox_override(state, fill)
	var dim := fill.duplicate() as StyleBoxFlat
	dim.bg_color = Color(fill.bg_color.r, fill.bg_color.g, fill.bg_color.b, 0.55)
	end_turn.add_theme_stylebox_override("disabled", dim)
	for colour: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		end_turn.add_theme_color_override(colour, ink)
	end_turn.add_theme_color_override("font_disabled_color", Color(ink.r, ink.g, ink.b, 0.75))


func _gold() -> Color:
	return UiStyle.colour("gold", Color(0.89, 0.7, 0.25))


## Broadcast shows the two characters as two cut-in shots (P9 review): a slanted panel behind each, yours
## in blue and the opponent's in their pill colour, divided by a thin gold diagonal. Drawn behind the
## characters; it takes no touches and carries no words.
func _add_gold_diagonal() -> void:
	if UiStyle.current() != UiStyles.BROADCAST:
		return
	var art := $Safe/Column/OpponentRow/ArtBox as Control
	_cutins = StyleMarks.make(StyleMarks.Kind.CUTINS, UiStyle.colour("bar_player", Color(0.23, 0.51, 0.96)), Vector2.ZERO,
		_default_intent_red())
	_cutins.name = "CutIns"
	_cutins.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.add_child(_cutins)
	art.move_child(_cutins, 0)


## 攻 for an attack, 守 for a guard, 得 for a gain; no seal while the opponent waits.
func _refresh_intent_seal() -> void:
	if _intent_seal == null or engine == null:
		return
	var verb := str(engine.current_intent().get("verb", "none"))
	var glyph: String = {"attack": "攻", "block": "守", "gain": "得"}.get(verb, "")
	_intent_seal.visible = not glyph.is_empty()
	# No seal, no room kept for one: the words stand in the middle of the pill (a move that was stopped, or a wait).
	_intent_box.content_margin_left = 112.0 if _intent_seal.visible else 28.0
	_intent_seal.set_glyph(glyph)


## The opponent's intent line as a red tag (P9, 2026-11-17): a pill in Living Office, a square-cut
## tag in Broadcast, a vermilion seal in Woodblock. Colours come from each style's tokens; the words
## ("Attacking · -1 to -2") are the same in every style and still come from IntentRunner.
## "They guard 3 / 5" as a small chip on the intent pill's line (tester idea, 2026-12-21): it takes no line of its own, so the
## gauge and the cards below never move when the opponent's guard appears or goes.
func _style_guard_chip(label: Label) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.95, 0.92, 0.84, 0.92)
	box.set_corner_radius_all(32)
	box.content_margin_left = 22.0
	box.content_margin_right = 22.0
	box.content_margin_top = 6.0
	box.content_margin_bottom = 6.0
	if CityLook.active():
		box = CityLook.plate_box(5.0)
	label.add_theme_stylebox_override("normal", box)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


func _style_intent_tag(label: Label) -> void:
	var style := UiStyle.current()
	# A floating pill in every style (Cameron, 2026-11-17): rounded, as wide as its words, coloured for
	# the opponent's party (see _refresh_intent_pill). One line, so it never stacks letters.
	_intent_box = StyleBoxFlat.new()
	_intent_box.bg_color = _default_intent_red()
	_intent_box.set_corner_radius_all(48)
	_intent_box.content_margin_left = 28.0
	_intent_box.content_margin_right = 28.0
	_intent_box.content_margin_top = 6.0
	_intent_box.content_margin_bottom = 6.0
	if CityLook.active():   # the party's colour as everywhere, with the city's lit edge round it
		var lit := CityLook.frame_box(1)   # its edge and light only
		_intent_box.border_color = CityLook.colour("intent_edge")
		_intent_box.set_border_width_all(lit.flat.border_width_top)
		_intent_box.set_corner_radius_all(int(CityLook.px("intent_radius_px", 18.0)))
		_intent_box.shadow_color = lit.shadow_color
		_intent_box.shadow_size = lit.shadow_size
		_intent_box.content_margin_top = 12.0
		_intent_box.content_margin_bottom = 12.0
	label.add_theme_stylebox_override("normal", _intent_box)
	label.add_theme_constant_override("outline_size", 0)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	if style == UiStyles.WOODBLOCK:
		# A seal at the left of the pill: 攻 attacking, 守 guarding, 得 gaining (drawn, not text).
		_intent_box.content_margin_left = 112.0
		label.custom_minimum_size.y = 96.0
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_intent_seal = StyleMarks.make(StyleMarks.Kind.SEAL, Color(1, 0.97, 0.92), Vector2(84, 84),
			_default_intent_red(), "攻")
		_intent_seal.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		_intent_seal.offset_left = 14.0
		_intent_seal.offset_right = 98.0
		_intent_seal.offset_top = -42.0
		_intent_seal.offset_bottom = 42.0
		label.add_child(_intent_seal)
	_intent_label_node = label
	_refresh_intent_pill()


func _default_intent_red() -> Color:
	return UiStyle.colour("intent_default", Color(0.55, 0.11, 0.18), UiStyles.SHARED)


## The pill's colour for whoever is speaking now: their party's colour when they have a party that is
## not the player's, otherwise the default red (IntentPill). Light or dark ink, whichever reads.
func _refresh_intent_pill() -> void:
	if _intent_box == null or _intent_label_node == null or engine == null:
		return
	var opponent := engine.current_opponent()
	var party := PartyDisplay.party_name(opponent)
	var own_party := PartyDisplay.party_name(DataDB.player)
	var party_colour := PartyDisplay.color_for(DataDB.get_party(party)) if not party.is_empty() else Color.BLACK
	var fill := IntentPill.colour(party, own_party, party_colour, _default_intent_red())
	_intent_box.bg_color = fill
	_support_bar.opponent_colour = fill
	if _cutins != null:
		_cutins.back = fill
		_cutins.queue_redraw()
	_intent_label_node.add_theme_color_override("font_color", IntentPill.ink_for(fill))
	if _intent_seal != null:
		_intent_seal.back = fill
		_intent_seal.colour = IntentPill.ink_for(fill)
		_intent_seal.queue_redraw()


## The note under the zoomed card (P9, 2026-11-17): what it does in this room and what it costs
## of the energy left, so the player reads both before pressing Play (Standard 1). The same words in
## every style, on a tile of the card.
func _show_zoom_note(effect_text: String, cost: int) -> void:
	if _zoom_note == null:
		_zoom_note = PanelContainer.new()
		_zoom_note.name = "ZoomNote"
		_zoom_note.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_zoom_note.custom_minimum_size = Vector2(900, 0)
		var box := VBoxContainer.new()
		box.name = "NoteColumn"
		_zoom_note.add_child(box)
		for label_name: String in ["NoteHeading", "NoteLine"]:
			var label := Label.new()
			label.name = label_name
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			box.add_child(label)
		%ZoomColumn.add_child(_zoom_note)
		%ZoomColumn.move_child(_zoom_note, 1)
	# A tile on the card, in the card's own ink, in every look (2027-01-01).
	var look := OfficeFrameStyles.look()
	var ink: Color = look["ink"]
	_zoom_note.add_theme_stylebox_override("panel", LevelBriefingStyles.tile_box(look))
	var heading := _zoom_note.get_node("NoteColumn/NoteHeading") as Label
	var line := _zoom_note.get_node("NoteColumn/NoteLine") as Label
	heading.text = Text.say("zoom.note_heading")
	heading.theme_type_variation = &"SmallLabel"
	line.text = Text.say("zoom.note_line", {"result": effect_text, "cost": cost, "energy": engine.state.energy})
	for label: Label in [heading, line]:
		label.add_theme_color_override("font_color", ink)
		# The note is its own plate: no second plate behind each line.
		label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())


## A card dragged up out of the hand and let go: played straight away, the
## same as opening it and pressing Play.
func _on_card_flung(card_id: String) -> void:
	if not _ready_to_play or not _pick_card_id.is_empty():
		return
	_selected_card_id = card_id
	_play_selected()


## The organization icons answer the moment a card is pressed, as the card rises, not only once it moves
## (Cameron's playtest, 2026-11-19).
func _on_card_pressed(card_id: String) -> void:
	_withdraw_end_turn()
	if not _ready_to_play or not _pick_card_id.is_empty():
		return
	_listening.preview(OrgPreview.changes(engine, DataDB.get_card(card_id)))


## Whatever the press turned into, the icons settle on what is chosen once the tap (or the lift) has had its
## say: a tap leaves the card selected and its marks showing; a press slid off the card leaves none.
func _on_card_released(_card_id: String) -> void:
	_settle_marks.call_deferred()


func _settle_marks() -> void:
	if _hand == null or _hand.any_lifted() or _listening == null:
		return
	if _previewed_card_id.is_empty():
		_listening.clear_marks()
	else:
		_listening.preview(OrgPreview.changes(engine, DataDB.get_card(_previewed_card_id)))


## Holding a card up shows what it would do to the listening organisations.
func _on_card_lifted(card_id: String) -> void:
	if not _ready_to_play or not _pick_card_id.is_empty():
		return
	_listening.preview(OrgPreview.changes(engine, DataDB.get_card(card_id)))


func _on_card_dropped(_card_id: String) -> void:
	# A fling plays the card and redraws; a drop back just restores the view.
	if _previewed_card_id.is_empty():
		_listening.clear_marks()
	else:
		_listening.preview(OrgPreview.changes(engine, DataDB.get_card(_previewed_card_id)))


func _clear_preview() -> void:
	_previewed_card_id = ""
	if _hand != null:
		_hand.select_only("")
	if _listening != null:
		_listening.clear_marks()


## The strip of listening organisations lives in the elastic table space.
func _build_listening() -> void:
	var table := $Safe/Column/VSpacer as Control
	_listening = ListeningStrip.new()
	table.add_child(_listening)
	_listening.hide()


## Who is listening to this question: the organisations it pleases or sets
## back, and any already moved this stage. Backed ones also show their tastes.
func _refresh_listening() -> void:
	if _listening == null or engine == null:
		return
	# Nobody is "listening" once the stage is over. The strip sits under the
	# result panel, which is only 85% opaque, so its organization icons used
	# to show through behind "Taken care of" (P4 item 5, 2026-11-17).
	if engine.state.is_over():
		_listening.hide()
		return
	# Icons only on the stage screen: the red and green marks say what a card does
	# to each, and what each organization likes is in the tap-an-icon pop-up on the
	# Details screen (2026-11-02, Cameron).
	_listening.show_listeners(_scrutiny_ids())


## The organizations applying scrutiny this turn: everyone this turn's
## question pleases or sets back, up to six. The listening strip and the
## Details panel both show exactly these.
func _scrutiny_ids() -> Array:
	var ids: Array = []
	if engine == null:
		return ids
	var question := engine.turn_question()
	for key: String in ["pleases_boosters", "displeases_boosters"]:
		for booster_id: String in (question.get(key, []) as Array):
			if not ids.has(booster_id):
				ids.append(booster_id)
	# A Lobbyist Meeting's lobbyist's organization is always listed, first.
	var room_org := engine.room_organization()
	if not room_org.is_empty():
		ids.erase(room_org)
		ids.push_front(room_org)
	return ids.slice(0, 6)


## "divisive", "earnest and divisive": the rhetorical styles as the player
## knows them, lowercase, ready for "Likes {styles} rhetoric."
func _style_names(suits: Array) -> String:
	var lower: Array[String] = []
	for suit: String in suits:
		lower.append(suit.to_lower())
	return CauseLines.join(lower)


func _tastes_for(ids: Array) -> Dictionary:
	var out := {}
	var backed := RunStance.backed_booster_ids(GameState)
	var suits: Array = DataDB.suits.map(func(s: Dictionary) -> String: return str(s.get("element", "")))
	for booster_id: String in ids:
		if not backed.has(booster_id):
			continue
		var taste := BoosterSuitTendency.taste_of(DataDB.taste_questions(), booster_id, suits)
		var likes: Array = taste["likes"]
		var dislikes: Array = taste["dislikes"]
		if likes.is_empty() and dislikes.is_empty():
			continue
		var parts: Array[String] = []
		if not likes.is_empty():
			parts.append(Text.say("battle.taste_likes", {"styles": _style_names(likes)}))
		if not dislikes.is_empty():
			parts.append(Text.say("battle.taste_dislikes", {"styles": _style_names(dislikes)}))
		out[booster_id] = "\n".join(parts)
	return out


## The bar above the hand while a discard is being chosen.
func _build_pick_bar() -> void:
	var column := %HandRow.get_parent().get_parent()
	_pick_bar = HBoxContainer.new()
	_pick_bar.name = "PickBar"
	_pick_bar.add_theme_constant_override("separation", 16)
	_pick_label = Label.new()
	_pick_label.name = "PickLabel"
	_pick_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pick_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pick_confirm = Button.new()
	_pick_confirm.name = "PickConfirm"
	_pick_confirm.text = Text.say("discard.confirm")
	_pick_confirm.pressed.connect(_confirm_pick)
	var cancel := Button.new()
	cancel.name = "PickCancel"
	cancel.text = Text.say("discard.cancel")
	cancel.set_meta("cancel", true)
	cancel.pressed.connect(_end_pick)
	_pick_bar.add_child(_pick_label)
	_pick_bar.add_child(_pick_confirm)
	_pick_bar.add_child(cancel)
	column.add_child(_pick_bar)
	# Above the hand's scroll bar, which sits directly over the cards.
	var hand_scroll: Node = %HandRow.get_parent()
	var hand_bar := column.get_node_or_null("HandScrollBar")
	column.move_child(_pick_bar, hand_bar.get_index() if hand_bar != null else hand_scroll.get_index())
	_pick_bar.hide()


func _begin_pick(card_id: String) -> void:
	_clear_preview()
	_pick_card_id = card_id
	_picks = []
	_pick_need = engine.discard_required(DataDB.get_card(card_id))
	_update_pick()
	_pick_bar.show()


## Tap a card to add it to the discards, tap it again to take it back.
func _toggle_pick(card_id: String) -> void:
	var at := _picks.find(card_id)
	if at >= 0:
		_picks.remove_at(at)
	else:
		var available := 0
		for id: String in engine.state.hand:
			if id == card_id:
				available += 1
		if card_id == _pick_card_id:
			available -= 1
		if _picks.size() >= _pick_need or _count_of(_picks, card_id) >= available:
			return
		_picks.append(card_id)
	_update_pick()


func _count_of(list: Array, value: String) -> int:
	var n := 0
	for item: Variant in list:
		if str(item) == value:
			n += 1
	return n


func _update_pick() -> void:
	_pick_label.text = Text.say("discard.prompt_one" if _pick_need == 1 else "discard.prompt_many", {"have": _picks.size(), "need": _pick_need})
	_pick_confirm.disabled = _picks.size() != _pick_need
	_hand.set_picks(_pick_card_id, _picks)


func _confirm_pick() -> void:
	if _pick_card_id.is_empty() or _picks.size() != _pick_need:
		return
	var card_id := _pick_card_id
	var picks := _picks.duplicate()
	_end_pick()
	_selected_card_id = card_id
	_send_card(card_id, picks)


## Leaves the pick step without playing anything.
func _end_pick() -> void:
	if _pick_card_id.is_empty():
		return
	_pick_card_id = ""
	_picks = []
	_pick_need = 0
	_pick_bar.hide()
	_hand.set_picks("", [])
	if engine != null:
		_refresh()


func _play_selected() -> void:
	_card_zoom.hide()
	if not _ready_to_play or _selected_card_id.is_empty():
		return

	var card_id := _selected_card_id
	# A card that makes you discard first asks which cards to throw away.
	var played_card := DataDB.get_card(card_id)
	if engine.discard_required(played_card) > 0:
		if engine.play_block(played_card).is_empty():
			_begin_pick(card_id)
		return
	_send_card(card_id, [])


## Plays `card_id`, shown as it strikes (BattleImpact) unless the player switched that off or the room refuses the card.
func _send_card(card_id: String, discards: Array) -> void:
	var card := DataDB.get_card(card_id)
	if not _impact.is_on() or not engine.play_block(card).is_empty():
		_play_card_now(card_id, discards)
		return
	_question_dropped = _drop_old_lines()
	var effect := engine.preview(card)
	var face := CardView.new()
	face.ready.connect(func() -> void:
		face.show_card(card)
		face.show_effect_here(effect)
		face.show_cost(engine.card_cost(card)), CONNECT_ONE_SHOT)
	var strikes := int(effect.get("opp_minus", 0)) > 0
	if strikes:
		_player_portrait.ready_to(PlayerPortraitPresenter.ATTACKING)
	_impact.play_card(_hand.view_for(card_id), face, strikes, _play_card_now.bind(card_id, discards))


## True when a question nobody had read yet was dropped for the card in play.
var _question_dropped := false


## Plays `card_id` now, throwing away `discards` (already chosen). Returns the engine's result, {} for a refused card.
func _play_card_now(card_id: String, discards: Array) -> Dictionary:

	# Asked BEFORE the card is played, while it is still in hand. The engine
	# works out whether a card does anything in this room in preview() and
	# nowhere else, so playing first and asking after would be too late.
	# The hand already uses the same call to dim a card that is useless here.
	var useless := bool(engine.preview(DataDB.get_card(card_id))
		.get("does_nothing", false))

	# Read BEFORE the card is played, the same reason _on_end_turn() below
	# reads its own acting_opponent first: a card that finishes the current
	# opponent (a threshold win, or the instant win from arguing them down
	# to zero) advances the engine to whoever rises next before play_card()
	# even returns, and the sentence below is about who the card was
	# actually played against — not whoever the room has already moved on
	# to (2026-09-30, Cameron: a committee's "final blow" line named the
	# NEW opponent as who the seats were "argued away from").
	var acting_opponent_name := OpponentPresenter.display_name(engine)

	var org_changes := OrgPreview.changes(engine, DataDB.get_card(card_id))
	var result := engine.play_card(card_id, discards)
	if not result.get("ok", false):
		_messages.say(str(result.get("reason", Text.say("battle.card_refused"))))
		_player_portrait.relax()
		return {}
	Haptics.confirm()
	RunLevel.record_card_played(GameState, card_id)

	_selected_card_id = ""
	# Announced before the redraw, so anything listening can reach the card
	# view that played it while it is still on screen.
	#
	# The engine's own result says what the card did; whether it was worth
	# anything in this room is added here, because that is a question the
	# screen asks and the rules do not answer in play_card().
	result["does_nothing"] = useless
	EventBus.card_played.emit(card_id, result)
	_refresh()
	_listening.flash(org_changes)
	var applied: Dictionary = result.get("applied", {})
	# The one who was hit reacts, unless they were argued down and somebody else stands there already.
	if (result.get("bout_won", {}) as Dictionary).is_empty():
		if OpponentPresenter.is_hit(result, engine.is_press_conference()):
			_speaker.flinch()
		elif int(applied.get("guard_stopped", 0)) > 0:
			_speaker.flinch(OpponentPresenter.GUARDING)
	_player_portrait.react_to_card(applied)

	# What the player actually says, in big type across the screen, with
	# what it did to the room underneath. The line is Cameron's, from the
	# workbook; a card with none written yet puts what it did on the band
	# instead, so every card still lands with a line.
	var cue := CardCues.for_card(
		card_id, str(_stage.get("stage_id", "")), engine.state.turn, applied,
		_bill_id(), _lean(), str(engine.turn_question().get("reply_kind", "")), str(engine.turn_question().get("theme", "")),
		GameState.player_lines_said)
	cue["text"] = _for_this_room(str(cue["text"]))
	var did := BattleNarration.player_move(
		_as_told(result), _stage, engine.state, acting_opponent_name)
	var me := str(DataDB.player.get("name_en", ""))
	if not str(cue["text"]).is_empty():
		_banner.say(CueBanner.PLAYER, me, str(cue["text"]), did)
		# And the recording of it, when there is one. Silent until then: no
		# filename appears in any script, the same as every other sound.
		Audio.say(CardCues.speaker(), str(cue["line_id"]))
	else:
		_banner.say(CueBanner.PLAYER, me, did)
	# A card that finished a bout starts the next one at once: say who steps
	# up, and if the questions are already used up, that it is an open debate.
	if not (result.get("bout_won", {}) as Dictionary).is_empty():
		_save_checkpoint()
	_announce_next_opponent(result.get("bout_won", {}))
	_announce_open_debate()
	if _question_dropped and not engine.state.is_over():
		_announce_question()
	_question_dropped = false
	return result


## The result as the line under a card tells it. While a move plays, the next opponent is not named before they walk in.
func _as_told(result: Dictionary) -> Dictionary:
	if not _impact.playing or (result.get("bout_won", {}) as Dictionary).is_empty():
		return result
	var told := result.duplicate()
	told["bout_won"] = (result["bout_won"] as Dictionary).merged({"remaining": 0}, true)
	return told


## The bill the level in progress is about ("" for any other level), and the
## lean the player took on it ("" until one is picked).
func _bill_id() -> String:
	return str(_stage.get("bill_id", ""))


func _lean() -> String:
	if _bill_id().is_empty() or str(GameState.bill_stance.get("bill_id", "")) != _bill_id():
		return ""
	return RunStance.stance_lean(GameState)


## The player ends a won lobbyist room early (Flip Vote At); the bar as it stands is what counts.
func _on_finish_meeting() -> void:
	Haptics.confirm()
	if not _ready_to_play:
		return
	_end_pick()
	engine.finish_meeting()
	_refresh()


## Whether End turn should ask twice: the setting is on and energy a card in hand could use would be lost. The real-click tests switch it off
## with COP_NO_END_TURN_CHECK; end_turn_check_test turns it on.
func _warns_of_waste() -> bool:
	return Layout.energy_warning_enabled and not OS.has_environment("COP_NO_END_TURN_CHECK") and engine.would_waste_energy()


## End turn's words: how much energy would be lost, then the question, else what a clean turn does to the gaffe meter, else its plain name.
func _word_end_turn() -> void:
	var cooling := engine.cool_off_due()
	if not _warns_of_waste() and cooling > 0:
		_end_turn_button.text = Text.say("battle.end_turn_cooling", {"amount": cooling})
	elif not _warns_of_waste():
		_end_turn_button.text = Text.say("battle.end_turn")
	elif _end_turn_asked:
		_end_turn_button.text = Text.say("battle.end_turn_sure")
	else:
		_end_turn_button.text = Text.say("battle.end_turn_left", {"count": engine.state.energy})


## Turning to a card, the Inventory, or the Details takes the question back: the next press on End turn asks again (2026-12-30: the button
## stayed ready, and one stray tap long afterwards ended the turn).
func _withdraw_end_turn() -> void:
	if not _end_turn_asked or engine == null or engine.state.is_over():
		return
	_end_turn_asked = false
	UiKit.release_hold(_end_turn_button)
	_end_turn_button.disabled = false
	_word_end_turn()


func _on_end_turn() -> void:
	Haptics.confirm()
	if not _ready_to_play:
		return
	if _warns_of_waste() and not _end_turn_asked:
		_end_turn_asked = true
		UiKit.hold_commit(_end_turn_button, Text.say("battle.end_turn_hold", {"count": engine.state.energy}), Text.say("battle.end_turn_sure"))
		return
	_end_pick()
	if _impact.is_on():
		var verb := str(engine.current_intent().get("verb", "none"))
		_drop_old_lines()
		_speaker.ready_to(engine, verb)
		_impact.opponent_moves(verb, _finish_turn)
	else:
		_finish_turn()


## The turn ends: the opponent moves and says their line. Returns the engine's result, {} when the turn could not end.
func _finish_turn() -> Dictionary:
	# In a press conference the reporter who pressed the tone is the one who
	# asked this turn's question; after end_turn() the next question (and
	# its asker) is already drawn, so the name is read first.
	var is_press := engine.is_press_conference()
	var press_speaker := OpponentPresenter.question_speaker_name(engine) if is_press else ""
	var result := engine.end_turn()
	if not result.get("ok", false):
		return {}

	EventBus.turn_ended.emit(engine.state.turn)

	# Read the opponent's move BEFORE refreshing, because a finished bout
	# swaps in the next opponent and the sentence is about the one who just
	# acted. The name — and, for OpponentCues below, the whole opponent row —
	# comes from the same snapshot for the same reason.
	var speaker := press_speaker if is_press else OpponentPresenter.display_name(engine)
	var acting_opponent := engine.current_opponent()
	_refresh()

	var asks_questions := _stage_asks_questions()

	var lines := _turn_notices(result, asks_questions)

	var opponent_result: Dictionary = result.get("opponent", {})
	_player_portrait.react_to_opponent(opponent_result)
	# The opponent's own picture takes the face of the move they just made (not the one they will make next).
	_speaker.act(engine, str(acting_opponent.get("opp_id", "")), opponent_result)

	# What they SAY, from the workbook's Opponent Cues tab.
	var move_cue := OpponentCues.for_move(
		acting_opponent, str(opponent_result.get("verb", "")),
		str(_stage.get("stage_id", "")), engine.state.turn, -1.0, -1.0, _bill_id())
	move_cue["text"] = _for_this_room(str(move_cue["text"]))
	var has_cue := not str(move_cue["text"]).is_empty()

	var bout: Dictionary = result.get("bout_won", {})
	lines.append_array(_narrate_turn(opponent_result, bout, speaker, not has_cue or is_press))
	_say_opponent_turn(acting_opponent, speaker, move_cue, lines, asks_questions)

	if not engine.state.is_over():
		EventBus.turn_started.emit(engine.state.turn)
		EventBus.intent_revealed.emit(engine.current_intent())
		if not bout.is_empty():
			_save_checkpoint()
		_announce_next_opponent(bout)
		_announce_question()
	return result


## A line written for a crowd, as it is said in a small room (PrivateWording; 2026-12-26, Cameron).
func _for_this_room(line: String) -> String:
	return PrivateWording.fit(line, DataDB.private_wordings) if PrivateWording.is_private(_stage, str(DataDB.get_rule("private_room_types", ""))) else line


## The turn's news that is not the opponent's doing: a pass and what it cost,
## and the line rising. Returns the sentences to show with the opponent's move.
##
## The pass penalty has always worked; nothing ever said so, which is why
## a playtest read it as having stopped after the first time. It never
## compounds — every quiet turn costs the same one energy.
##
## This is the PLAYER's own consequence, not anything the opponent said —
## it used to ride along inside their banner under their name tag, which
## read as if Emi were telling you off for your own silence. It belongs
## with the quiet notices (a refused card, "no stage to play") instead —
## %RoomNotice in a question-asking room, the ordinary %Notice queue
## everywhere else.
func _turn_notices(result: Dictionary, asks_questions: bool) -> Array[String]:
	var lines: Array[String] = []
	if bool(result.get("passed", false)) and not engine.state.is_over():
		var passed_text := (Text.say("battle.declined") if engine.is_press_conference()
			else Text.say("battle.passed"))
		if asks_questions:
			lines.append(passed_text)
		else:
			_messages.say(passed_text)

	# A clean turn lowered the gaffe meter. Not said when a new opponent has just stepped up, whose fresh start may have emptied it anyway.
	var cooled := int(result.get("cooled_off", 0))
	if cooled > 0 and not engine.state.is_over() and (result.get("bout_won", {}) as Dictionary).is_empty():
		var cooled_text := Text.say("battle.cooled_off", {"amount": cooled})
		if asks_questions:
			lines.append(cooled_text)
		else:
			_messages.say(cooled_text)

	if bool(result.get("moderator_ignored", false)) and not engine.state.is_over():
		lines.append(Text.say("battle.moderator_ignored", {"rise": Levers.whole("debate_ignored_rise")}))
	# The TV debate's line rose: say so and by how much.
	var rise := int(result.get("threshold_rise", 0))
	if rise > 0 and not engine.state.is_over():
		lines.append(Text.say("battle.threshold_rises",
			{"rise": rise, "threshold": int(result.get("threshold", 0))}))
	return lines


## What the opponent's turn did, in narration: the move itself when
## `narrate_move` is true, and a debater it finished.
##
## What the opponent did, narrated ("Them: 3 support won over.") — ONLY
## when they have no written line for it. Showing both put the same move
## on screen twice, once clean and once as "Them: ..." (Cameron,
## 2026-09-27); the written cue is the one that stays.
## A press conference keeps both: a reporter's line never says what it
## did to the tone, so the move rides underneath it as the banner's
## detail, the same way a card's cue carries what the card did
## (2026-11-04, Cameron: attacks landed with nothing on screen).
func _narrate_turn(opponent_result: Dictionary, bout: Dictionary, speaker: String, narrate_move: bool) -> Array[String]:
	var lines: Array[String] = []
	if narrate_move:
		var said := BattleNarration.opponent_move(
			opponent_result, _stage, engine.state, speaker)
		if not said.is_empty():
			lines.append(said)

	# A debater finished by the clock or by their own attack, rather than by
	# a card — the same news, from the other end of the turn.
	if not bout.is_empty():
		var finished_line := BattleNarration.player_move(
			_as_told({"bout_won": bout}), _stage, engine.state, speaker)
		if not finished_line.is_empty():
			lines.append(finished_line)
	return lines


## Puts the opponent's line on the cue banner and in their voice, with the
## turn's other news under it (or in the room notice, where questions are asked).
func _say_opponent_turn(acting_opponent: Dictionary, speaker: String, move_cue: Dictionary,
		lines: Array[String], asks_questions: bool) -> void:
	var has_cue := not str(move_cue["text"]).is_empty()
	if asks_questions:
		# The CueBanner here is ONLY ever the question or the opponent's own
		# cue (Cameron, 2026-09-26) — never narration, and never restating
		# the name the banner's own tag already carries. Nothing written for
		# this opponent/verb yet leaves the banner showing whatever it last
		# said (the question) rather than falling back to narration.
		if has_cue:
			_banner.say(CueBanner.OPPONENT, speaker, str(move_cue["text"]))
			Audio.say(str(acting_opponent.get("opp_id", "")), str(move_cue["line_id"]))
		_show_room_notice("\n".join(lines))
	else:
		# A written line becomes the banner's big type, with only other news
		# (a debater finished) underneath it — never a narration of the same
		# move; nothing written yet falls back to the narration alone.
		if has_cue:
			_banner.say(CueBanner.OPPONENT, speaker, str(move_cue["text"]), "\n".join(lines))
			Audio.say(str(acting_opponent.get("opp_id", "")), str(move_cue["line_id"]))
		elif not lines.is_empty():
			_banner.say(CueBanner.OPPONENT, speaker, "\n".join(lines))


# ---------------------------------------------------------------------------
# The stage menu (2026-11-10, Cameron): three buttons in the stage info panel
# ---------------------------------------------------------------------------

var _menu_panel: Overlay = null
var _how_to_play_panel: Overlay = null

## Abandon Level, Settings and How to Play, added at the end of the Details panel.
func _build_stage_menu() -> void:
	var column := _details_text.get_parent() as Control
	var rows: Array[Control] = [
		UiKit.action_button(Text.say("stage_menu.abandon"), "", _ask_abandon, 100.0),
		UiKit.action_button(Text.say("stage_menu.settings"), "", _show_stage_settings, 100.0),
		UiKit.action_button(Text.say("office.how_to_play"), "", _show_how_to_play, 100.0)]
	var names := ["AbandonLevelButton", "StageSettingsButton", "StageHowToPlayButton"]
	for index in rows.size():
		rows[index].name = names[index]
		column.add_child(rows[index])
	# Abandoning only means something inside a level.
	rows[0].visible = RunLevel.is_in_level(GameState)


func _stage_menu_panel() -> Overlay:
	if _menu_panel == null:
		_menu_panel = Overlay.new()
		_menu_panel.name = "StageMenuPanel"
		add_child(_menu_panel)
	return _menu_panel


## Says what abandoning costs before it happens, and asks.
func _ask_abandon() -> void:
	if engine == null or engine.state.is_over():
		return
	var panel := _stage_menu_panel()
	var rows: Array[Control] = [UiKit.line(Text.say("stage_menu.abandon_warning"))]
	panel.ask(Text.say("stage_menu.abandon_title"), rows, Text.say("stage_menu.abandon"), _abandon_level)


## The stage is lost on the spot with its ordinary penalties, and that loss
## ends the level (LevelRunner.abandoned), whatever the stage's own rule.
func _abandon_level() -> void:
	if engine == null or engine.state.is_over() or not RunLevel.is_in_level(GameState):
		return
	GameState.level_runner.abandoned = true
	engine.forfeit()
	_details_panel.hide()
	_refresh()
	%OutcomeClose.text = Text.say("outcome.back_to_office")


func _show_stage_settings() -> void:
	var panel := _stage_menu_panel()
	for connection: Dictionary in panel.confirmed.get_connections():
		panel.confirmed.disconnect(connection["callable"])
	panel.open_card({"title": Text.say("stage_menu.settings"), "body": [], "buttons": SettingsRows.buttons(_show_stage_settings)})


func _show_how_to_play() -> void:
	if _how_to_play_panel == null:
		_how_to_play_panel = HowToPlayPanel.attach(self)
	HowToPlayPanel.open(_how_to_play_panel)


func _toggle_details() -> void:
	if not _details_panel.visible and engine != null:
		_refresh_details(engine.state)
	_details_panel.visible = not _details_panel.visible


# ---------------------------------------------------------------------------
# Getting out of an overlay
# ---------------------------------------------------------------------------
# Three ways out of every overlay, because being stuck on a screen with no
# exit is the worst thing a UI can do: its own button, the escape key, and
# tapping the dimmed area around it.
#
# The end-of-battle panel is deliberately excluded from the last two. It is
# not something to dismiss by accident — the stage is genuinely over, and the
# only way on is its own button.

## Overlays a player is allowed to back out of, front-most first.
func _dismissable_overlays() -> Array[Control]:
	return [_card_zoom, _details_panel]


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _dismiss_top_overlay():
			get_viewport().set_input_as_handled()
		return

	# A tap anywhere outside the panel's content closes it — on the finger
	# lifting, and only if it did not move, so a drag scrolls instead. Checked
	# against the content's own rectangle rather than the panel's, since the
	# panel covers the whole screen.
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var where: Vector2 = (event as InputEventMouseButton).position
		for overlay: Control in _dismissable_overlays():
			if not overlay.visible:
				continue
			var content := _overlay_content(overlay)
			if content == null:
				return
			if (event as InputEventMouseButton).pressed:
				_outside_press = where if not content.get_global_rect().has_point(where) else null
			elif Overlay.is_tap_outside(_outside_press, where, content.get_global_rect()):
				_outside_press = null
				overlay.hide()
				get_viewport().set_input_as_handled()
			return   # only ever the front-most one


## What a tap beside closes the panel: the card in its middle (ResultCard).
func _overlay_content(overlay: Control) -> Control:
	return overlay.get_node_or_null("Margin/Scroll/Centre/OutcomeCard") as Control


## Closes the front-most overlay. True when there was one to close.
func _dismiss_top_overlay() -> bool:
	for overlay: Control in _dismissable_overlays():
		if overlay.visible:
			overlay.hide()
			return true
	return false


# ---------------------------------------------------------------------------
# Leaving
# ---------------------------------------------------------------------------

func _on_outcome_closed() -> void:
	Haptics.confirm()
	_messages.clear()
	_banner.clear()

	if not RunLevel.is_in_level(GameState):
		get_tree().quit()
		return

	if not _ready_to_play:
		RunLevel.end_level(GameState)
		SceneChange.to(get_tree(), OFFICE_SCENE)
		return

	_conclude_stage(_stage_result_args())


## What finish_stage() needs to count the stage that just ended. A caucus has
## no threshold: how high the support got is the score, and that is what later
## stages draw on. The gaffe-loss flag and gaffe count feed GameState's own
## lifetime tracking — they change nothing about what the stage is worth.
## Checked directly off the numbers, not state.outcome_reason's own
## (already-translated) text: comparing translated text against a key never
## matches in a real build.
func _stage_result_args() -> Dictionary:
	var state := engine.state
	return {
		"outcome": state.outcome, "score": state.player_score(),
		"boosters": engine.pleased_boosters(),
		"gaffe_loss": state.outcome == "loss" and state.gaffe >= state.gaffe_limit,
		"gaffes": state.gaffe, "displeased": engine.displeased_boosters(),
		"crushed": engine.crushed_opponent_boosters(), "opposed": engine.opposed_boosters(),
		"tally": engine.booster_tally(), "win_kind": state.win_kind,
		"win_margins": state.win_margins.duplicate(), "flip_earned": state.flip_earned,
	}


## Saves the result the moment it is shown, once. Closing the app on the result
## screen then comes back to a stage that is already counted (2026-11-11).
func _record_result_once() -> void:
	if _result_recorded or not _ready_to_play or not RunLevel.is_in_level(GameState):
		return
	_result_recorded = true
	RunDebate.note_close(GameState, engine.state.player_score() - (engine.state.bar.threshold if engine.state.bar != null else 0), engine.turn_limit() - engine.state.turn)
	RunLevel.record_pending_stage_result(GameState, _stage_result_args())


## Counts the stage and moves on, from the result panel's button or, after the
## app was closed on a result screen, straight from the saved result.
func _conclude_stage(args: Dictionary) -> void:
	var level_over := RunLevel.finish_stage(GameState,
		str(args["outcome"]), int(args["score"]), args["boosters"] as Array,
		bool(args["gaffe_loss"]), int(args["gaffes"]), args["displeased"] as Array,
		args["crushed"] as Array, args["opposed"] as Array, args["tally"] as Dictionary, str(args.get("win_kind", "")),
		args.get("win_margins", []) as Array, bool(args.get("flip_earned", false)))

	if level_over:
		RunLevel.end_level(GameState)
		SceneChange.to(get_tree(), OFFICE_SCENE)
	else:
		# Same scene, next stage — unless it's an Office Hours stage (plays
		# on VisitorScreen instead) or the upcoming stage wants a Stage
		# Transition first. StageRouting.go_to_next_stage() is the one place
		# that decides between all three.
		StageRouting.go_to_next_stage(get_tree(), StageRouting.BATTLE_SCENE)


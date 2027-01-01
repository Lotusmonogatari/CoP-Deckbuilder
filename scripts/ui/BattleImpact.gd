class_name BattleImpact
extends Control
## What a move looks like as it lands (Cameron, 2026-12-30). A played card rises and strikes, the amount shows on the one it hit, and
## the bar follows; an opponent steps forward to attack; and three moments are stamped across the room: an opponent argued down, the
## arena won, and the arena lost.
##
## It changes nothing about the fight. The screen hands it the move as a callable (`land`); it plays the approach, calls it, and draws
## the difference between the bar before and after. The spoken lines wait meanwhile and follow. One tap ends the whole move.
##
## ONE THING AT A TIME (Cameron, 2027-01-01). When an opponent is argued down or the arena ends, the move is played in steps: the hit; the
## line, while the one it was said to is still there; the stamp and their exit; the next one's entrance, whose guard and next move show only
## then. A tap ends the step that is playing. Whatever the screen wants to say after that, it hands to `afterwards`.
##
## HOW IT RUNS: one tween is the script of the move (intervals and calls), and the pictures it starts are tweens of their own, all kept
## in `_live`. A tap steps every one of them to its end, so a skipped move finishes in the same state as a watched one, and `_rest`
## puts every figure back where it stood. Times are Balance rows ("Impact: ..."), divided by the speed of the player's setting.

const FULL := "full"
const SHORT := "short"
const OFF := "off"
const SETTINGS: Array[String] = [FULL, SHORT, OFF]

## True while a move is playing (the screen's buttons are covered).
var playing := false
## Tests set it: play even where there is no screen to see.
var always := false

var _screen: Control
var _bar: SupportBar
var _banner: CueBanner
var _me: Control
var _them: Control
var _room: Control
var _plate: Label
var _pill: Control
var _panel: Control
## The row with the opponent's next move and their guard: out of sight while one leaves and the next comes in.
var _plans: Control

var _live: Array[Tween] = []
var _home := {}
var _pieces: Array[Node] = []
var _land := Callable()
var _was := {}
## True while the line between the hit and the stamp is on screen, and what comes after it.
var _speaking := false
var _then := Callable()
## What the screen says once the move is over (the next question, the party's word on a lost bill).
var _afterwards: Array[Callable] = []
## The card in the hand that is out of sight while its copy flies, and the look it had.
var _lifted: CardView = null
var _lifted_look := Color.WHITE


func _init() -> void:
	name = "BattleImpact"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 60


## `parts` names the screen's own nodes: bar, banner, me, them, room, plate, pill, plans, panel.
func setup(screen: Control, parts: Dictionary) -> void:
	_screen = screen
	_bar = parts["bar"]
	_banner = parts["banner"]
	_me = parts["me"]
	_them = parts["them"]
	_room = parts["room"]
	_plate = parts["plate"]
	_pill = parts["pill"]
	_panel = parts["panel"]
	_plans = parts["plans"]
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Off in the setting, in the click tests and the bots (COP_NO_IMPACT), and where nothing is drawn.
func is_on() -> bool:
	if always:
		return true
	return Layout.impact_setting != OFF and not OS.has_environment("COP_NO_IMPACT") and DisplayServer.get_name() != "headless"


static func speed() -> float:
	return maxf(Levers.num("impact_short_speed" if Layout.impact_setting == SHORT else "impact_speed"), 0.05)


# --- The two moves -----------------------------------------------------------------------------------------------------------------

## A card is played: it rises from the hand, holds, and strikes the opponent (`hits`) or comes to the player. `land` plays it and
## returns the engine's result, {} for a card that was refused.
func play_card(view: CardView, face: CardView, hits: bool, land: Callable) -> void:
	_begin(land)
	var target := _them if hits and _them.is_visible_in_tree() else _me
	var flight := _tween()
	if view != null and face != null:
		var from := view.get_global_rect()
		_piece(face)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.size = from.size
		face.pivot_offset = from.size / 2.0
		face.position = from.position - global_position
		_lifted = view
		_lifted_look = view.modulate
		view.modulate.a = 0.0
		var grown := Vector2.ONE * Levers.num("impact_card_scale")
		var middle := Vector2(size.x / 2.0, size.y * 0.504) - from.size / 2.0
		flight.tween_property(face, "position", middle, Levers.num("impact_card_rise_seconds")).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		flight.parallel().tween_property(face, "scale", grown, Levers.num("impact_card_rise_seconds")).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		flight.tween_interval(Levers.num("impact_card_hold_seconds"))
		var strike := Levers.num("impact_card_strike_seconds")
		flight.tween_property(face, "position", _aim(target) - from.size / 2.0, strike).set_ease(Tween.EASE_IN)
		flight.parallel().tween_property(face, "scale", Vector2(0.45, 0.45), strike)
		flight.parallel().tween_property(face, "rotation", 0.35 if hits else -0.2, strike)
		flight.tween_callback(face.hide)
	flight.tween_callback(_card_lands.bind(hits))


## The turn ends and the opponent moves: the plate that names the move beats once, and an attack steps forward.
func opponent_moves(verb: String, land: Callable) -> void:
	_begin(land)
	var step := _tween()
	if not _pill_words().is_empty():
		_keep(_pill)
		_pill.pivot_offset = _pill.size / 2.0
		step.tween_property(_pill, "scale", Vector2(1.14, 1.14), 0.12)
		step.tween_property(_pill, "scale", Vector2.ONE, 0.12)
	if verb == "attack" and _them.is_visible_in_tree():
		_keep(_them)
		var x := _them.position.x
		step.tween_property(_them, "position:x", x + 40.0, 0.12)
		step.tween_property(_them, "position:x", x - Levers.num("impact_lunge_pixels"), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	step.tween_callback(_opponent_lands)


## One tap: everything still to come in this step happens now. A line on screen goes, and the stamp follows.
func skip() -> void:
	if _speaking:
		_banner.skip()
		return
	for round_ in 60:
		for tween: Tween in _live.duplicate():
			if not playing or _speaking:
				return
			if not tween.is_valid() or not tween.custom_step(1000.0):
				_live.erase(tween)
	_rest()


## Said once the move is over; at once when none is playing.
func afterwards(say: Callable) -> void:
	if playing:
		_afterwards.append(say)
	else:
		say.call()


# --- Landing -----------------------------------------------------------------------------------------------------------------------

func _card_lands(hits: bool) -> void:
	var result := _strike()
	if result.is_empty():
		_rest()
		return
	var applied: Dictionary = result.get("applied", {})
	var over := _state().is_over()
	var next := _state().opponent_index != int(_was["index"])
	var after := {"me": _bar.player, "them": _bar.opponent}
	if next:
		# The bar already belongs to the one who steps up: show what the card did to the one who leaves.
		var crossed := int((applied.get("gain_split", {}) as Dictionary).get("from_other_side", 0))
		after = {"me": int(_was["me"]) + int(applied.get("gained", 0)),
			"them": maxi(int(_was["them"]) - int(applied.get("opponent_lost", 0)) - crossed, 0)}
	var leaving: Control = _figure_left_behind() if next else null
	_flash(_room.get_global_rect(), "impact_flash", Levers.num("impact_flash_strength"), 0.18)
	var struck := leaving if leaving != null else _them
	_knock(struck if hits else _me, Levers.num("impact_knock_pixels") * (1.0 if hits else 0.37))
	_tell_change(after, struck)
	_tell_guard(-int(applied.get("guard_stopped", 0)), struck)
	_tell_guard(int(applied.get("guard", 0)), _me)
	_shake(int(_was["them"]) - int(after["them"]))
	_finish_move(after, leaving, over)


func _opponent_lands() -> void:
	var result := _strike()
	if result.is_empty():
		_rest()
		return
	var next := _state().opponent_index != int(_was["index"])
	var move: Dictionary = result.get("opponent", {})
	var after := {"me": _bar.player, "them": _bar.opponent}
	var leaving: Control = _figure_left_behind() if next else null
	if next:
		after = {"me": int(_was["me"]), "them": int(_was["them"])}
	if _home.has(_them):
		var back := _tween()
		back.tween_property(_them, "position:x", (_home[_them]["position"] as Vector2).x, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var hurt := int(_was["me"]) - int(after["me"])
	if hurt > 0:
		_flash(get_global_rect(), "impact_wound", Levers.num("impact_wound_strength"), 0.3)
		_knock(_me, -0.86 * Levers.num("impact_knock_pixels"))
		_shake(hurt)
	if not move.is_empty():
		_tell_change(after, _them)
		_tell_guard(-int(move.get("absorbed", 0)), _me)
		_tell_guard(int(move.get("guard", 0)), _them)
	_finish_move(after, leaving, _state().is_over())


## Steps the spoken lines aside and lets the screen make the move, then holds the bar at what it read before.
func _strike() -> Dictionary:
	_banner.set_suppressed(true)
	_panel.modulate.a = 0.0
	_put_card_back()
	var result: Dictionary = _land.call()
	# The panel that ends the stage was opened by the move itself; the catcher stays above it.
	move_to_front()
	if not result.is_empty():
		_was["next"] = _labels()
	return result


## The words that belong to whoever stands opposite: held back while the last one leaves.
func _labels() -> Dictionary:
	return {"plate": _plate.text, "pill": str(_pill.get("text")), "bar": _bar.opponent_name, "wins": _bar.threshold_wins_stage}


func _wear_labels(words: Dictionary) -> void:
	_plate.text = str(words["plate"])
	_pill.set("text", str(words["pill"]))
	_bar.opponent_name = str(words["bar"])
	_bar.threshold_wins_stage = bool(words["wins"])


## The bar follows, then what the move led to: the next opponent, the end of the stage, or simply the spoken line.
func _finish_move(after: Dictionary, leaving: Control, over: bool) -> void:
	var now := {"me": _bar.player, "them": _bar.opponent}
	var line := _tween()
	var moved: bool = after != {"me": _was["me"], "them": _was["them"]}
	_read_bar(0.0, _was, after)
	if moved:
		line.tween_interval(0.12)
		line.tween_method(_read_bar.bind(_was, after), 0.0, 1.0, Levers.num("impact_bar_seconds")).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		line.tween_interval(0.2)
	if leaving != null:
		_wear_labels(_was["labels"])
		_keep(_plans)
		_plans.modulate.a = 0.0
		line.tween_interval(_numbers_left())
		line.tween_callback(_speak_then.bind(_script_next.bind(leaving, now)))
	elif over:
		line.tween_interval(_numbers_left())
		line.tween_callback(_speak_then.bind(_script_end))
	else:
		line.tween_interval(0.15)
		line.tween_callback(_rest)


## How much longer the amounts stay (_pop) once the bar has moved: the line waits for them.
func _numbers_left() -> float:
	return maxf(0.48 + Levers.num("impact_amount_seconds") - 0.12 - Levers.num("impact_bar_seconds"), 0.0)


## Lets the lines of this move be spoken, then goes on with `next`: at once when there are none.
func _speak_then(next: Callable) -> void:
	_then = next
	for piece: Node in _pieces:
		if piece is Label:
			(piece as Label).hide()   # a tap may bring the line while the amounts are still up
	_banner.set_suppressed(false)
	if _banner.is_showing():
		_speaking = true
		_banner.drained.connect(_line_is_over, CONNECT_ONE_SHOT)
	else:
		_line_is_over()


func _line_is_over() -> void:
	_speaking = false
	_banner.set_suppressed(true)
	var next := _then
	_then = Callable()
	next.call()


## An opponent argued down: the stamp falls, they leave, and the next one walks in under their own name.
func _script_next(leaving: Control, now: Dictionary) -> void:
	var line := _tween()
	var hold := Levers.num("impact_stamp_down_seconds")
	line.tween_callback(_stamp_falls.bind(Text.say("battle.stamp_down"), ImpactMarks.DOWN, hold))
	line.tween_interval(0.15 + hold * 0.6)
	line.tween_callback(_walk_off.bind(leaving))
	line.tween_interval(0.45)
	line.tween_callback(_walk_in.bind(now))
	line.tween_interval(0.5 + Levers.num("impact_next_up_seconds"))
	line.tween_callback(_rest)


func _script_end() -> void:
	var line := _tween()
	var outcome := _state().outcome
	if outcome == "loss":
		line.tween_callback(_sink)
		line.tween_interval(0.65)
		_script_stamp(line, Text.say("outcome.defeated"), ImpactMarks.LOSS, Levers.num("impact_stamp_loss_seconds"))
	elif outcome == "win":
		line.tween_callback(_hop)
		var words := win_words(_screen.get("engine"))
		if not words.is_empty():
			_script_stamp(line, words, ImpactMarks.WIN, Levers.num("impact_stamp_win_seconds"))
	line.tween_property(_panel, "modulate:a", 1.0, 0.2)
	line.tween_callback(_rest)


## What a win is stamped with: the arena won, or a conference over. A room that is only scored was not won from anybody: no stamp.
static func win_words(engine: BattleEngine) -> String:
	if engine.is_press_conference():
		return Text.say("outcome.conference_over")
	return "" if engine.state.win_mode == "score" else Text.say("outcome.carried")


# --- The pictures ------------------------------------------------------------------------------------------------------------------

func _script_stamp(line: Tween, words: String, kind: String, hold: float) -> void:
	line.tween_callback(_stamp_falls.bind(words, kind, hold))
	line.tween_interval(0.15 + hold + 0.18)


func _put_plate(words: String, kind: String) -> PanelContainer:
	var box := _local(_room.get_global_rect())
	var plate := ImpactMarks.stamp(words, kind, Vector2(size.x / 2.0, box.end.y - minf(box.size.y * 0.1, 90.0)), size.x - 60.0)
	_piece(plate)
	ImpactMarks.settle_stamp(plate)
	return plate


func _stamp_falls(words: String, kind: String, hold: float) -> void:
	var plate := _put_plate(words, kind)
	plate.scale = Vector2(2.6, 2.6)
	plate.modulate.a = 0.0
	var fall := _tween()
	fall.tween_property(plate, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.parallel().tween_property(plate, "modulate:a", 1.0, 0.08)
	fall.tween_callback(_shake.bind(11))
	fall.tween_interval(hold)
	fall.tween_property(plate, "modulate:a", 0.0, 0.18)


## The amounts beside the figures: what the move took from one side and gave the other.
func _tell_change(after: Dictionary, them: Control) -> void:
	var other := _amount_between(int(_was["them"]), int(after["them"]))
	var mine := _amount_between(int(_was["me"]), int(after["me"]))
	_show_amount(other, them, 0.0)
	_show_amount(mine, _me, 40.0 if other != 0 else 0.0)


## Guard put up, or spent on stopping an attack, above the amount (Cameron, 2027-01-01).
func _tell_guard(change: int, figure: Control) -> void:
	if change == 0 or not is_instance_valid(figure) or not figure.is_visible_in_tree():
		return
	_pop(ImpactMarks.guard(Text.say("battle.guard_change", {"amount": "%+d" % change})), figure, -float(Levers.whole("impact_amount_size")) * 1.05)


## A change as the bar would write it: a share of the room where the bar shows percentages, else the count.
func _amount_between(from: int, to: int) -> int:
	if not _bar.as_percent:
		return to - from
	return BarModel.share_of_room(to, _bar.maximum) - BarModel.share_of_room(from, _bar.maximum)


func _show_amount(change: int, figure: Control, lift: float) -> void:
	if change == 0 or not is_instance_valid(figure) or not figure.is_visible_in_tree():
		return
	var words := ("%+d%%" if _bar.as_percent else "%+d") % change
	_pop(ImpactMarks.amount(words, change > 0), figure, lift)


## The words land on a figure, stay, and rise away.
func _pop(label: Label, figure: Control, lift: float) -> void:
	_piece(label)
	ImpactMarks.settle_amount(label, _local(figure.get_global_rect()), _local(_room.get_global_rect()), lift)
	label.scale = Vector2(2.0, 2.0)
	label.modulate.a = 0.0
	var show_ := _tween()
	show_.tween_property(label, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show_.parallel().tween_property(label, "modulate:a", 1.0, 0.06)
	show_.tween_interval(Levers.num("impact_amount_seconds"))
	show_.tween_property(label, "position:y", label.position.y - 90.0, 0.3)
	show_.parallel().tween_property(label, "modulate:a", 0.0, 0.3)


func _read_bar(part: float, from: Dictionary, to: Dictionary) -> void:
	_bar.player = roundi(lerpf(float(from["me"]), float(to["me"]), part))
	_bar.opponent = roundi(lerpf(float(from["them"]), float(to["them"]), part))
	_bar._refresh()


func _flash(where: Rect2, token: String, strength: float, seconds: float) -> void:
	var rect := ImpactMarks.wash(_local(where), Color(UiStyle.colour(token, Color.WHITE), strength))
	_piece(rect)
	_tween().tween_property(rect, "color:a", 0.0, seconds)


## The whole screen jolts, harder for a bigger move.
func _shake(points: int) -> void:
	var power := Levers.num("impact_shake_pixels") + Levers.num("impact_shake_per_point") * float(maxi(points, 0))
	_keep(_screen)
	var jolt := _tween()
	for part: float in [1.0, -0.8, 0.55, -0.35, 0.15, 0.0]:
		jolt.tween_property(_screen, "position", (_home[_screen]["position"] as Vector2) + Vector2(power * part * 0.5, power * part), 0.035)


## A figure is pushed back and returns, lit for an instant.
func _knock(who: Control, by: float) -> void:
	_keep(who)
	var x := (_home[who]["position"] as Vector2).x
	var push := _tween()
	push.tween_property(who, "position:x", x + by, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	push.tween_property(who, "position:x", x, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	who.modulate = Color(2.4, 2.4, 2.4)
	_tween().tween_property(who, "modulate", Color.WHITE, 0.25)


## A still picture of the opponent just argued down, in their place and wearing the face of it; the screen already holds the next one, who waits out of sight.
func _figure_left_behind() -> Control:
	var left: Control = _was["figure"]
	_was["figure"] = null
	# The copy is only a picture, so the new face is put into it as one. A figure nobody has drawn keeps its stand-in.
	var face: Texture2D = _was["beaten"]
	for part: Node in left.get_children():
		if face != null and part is TextureRect:
			(part as TextureRect).texture = face
	left.show()
	_keep(_them)
	_them.modulate.a = 0.0
	return left


func _walk_off(leaving: Control) -> void:
	var off := _tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	off.tween_property(leaving, "position:x", leaving.position.x + 620.0, 0.4)
	off.parallel().tween_property(leaving, "modulate", Color(0.35, 0.35, 0.4, 0.0), 0.4)


func _walk_in(now: Dictionary) -> void:
	_wear_labels(_was["next"])
	_read_bar(1.0, now, now)
	var x := (_home[_them]["position"] as Vector2).x
	_them.modulate = Color.WHITE
	_them.position.x = x + 560.0
	_tween().tween_property(_them, "position:x", x, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# "Next up" and who it is slides in with them and goes; what they have planned shows as they arrive.
	var plate := _put_plate(Text.say("battle.next_up.plate", {"next": _bar.opponent_name}), ImpactMarks.NEXT)
	plate.rotation = 0.0
	var stands := plate.position.x
	plate.position.x = stands + size.x
	var slide := _tween()
	slide.tween_property(plate, "position:x", stands, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slide.tween_property(_plans, "modulate:a", 1.0, 0.18)
	slide.tween_interval(Levers.num("impact_next_up_seconds") - 0.18)
	slide.tween_property(plate, "modulate:a", 0.0, 0.18)


func _hop() -> void:
	_keep(_me)
	var y := (_home[_me]["position"] as Vector2).y
	var hop := _tween()
	hop.tween_property(_me, "position:y", y - 34.0, 0.12).set_ease(Tween.EASE_OUT)
	hop.tween_property(_me, "position:y", y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _sink() -> void:
	var veil := ImpactMarks.wash(Rect2(Vector2.ZERO, size), Color(0.06, 0.05, 0.08, 0.0))
	_piece(veil)
	_tween().tween_property(veil, "color:a", 0.38, 0.6)
	_keep(_me)
	_tween().tween_property(_me, "position:y", (_home[_me]["position"] as Vector2).y + 30.0, 0.6)


# --- Beginning and ending ----------------------------------------------------------------------------------------------------------

func _begin(land: Callable) -> void:
	if playing:
		_rest()
	playing = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	move_to_front()
	_land = land
	_was = {"me": _bar.player, "them": _bar.opponent, "index": _state().opponent_index, "labels": _labels(), "figure": _still(_them),
		"beaten": _beaten_face()}


## The opponent's defeated picture, null while they have no picture at all.
func _beaten_face() -> Texture2D:
	var art := _them as PlaceholderArt
	return ArtLoader.character(art.art_id, ArtLoader.DEFEATED, art.stage_id) if art != null and not art._is_placeholder else null


## A copy of a figure as it looks now, hidden, beside the real one so the room's edges cut it off the same way.
func _still(figure: Control) -> Control:
	var copy: Control = figure.duplicate(0)
	copy.name = "LeftBehind"
	copy.hide()
	figure.get_parent().add_child(copy)
	figure.get_parent().move_child(copy, figure.get_index() + 1)
	_pieces.append(copy)
	return copy


## Everything back where it stood, and the waiting lines are spoken.
func _rest() -> void:
	for tween: Tween in _live:
		if tween.is_valid():
			tween.kill()
	_live.clear()
	for node: Variant in _home:
		if is_instance_valid(node):
			for property: String in _home[node]:
				(node as Node).set(property, _home[node][property])
	_home.clear()
	_put_card_back()
	if _state().bar != null:
		_bar.player = _state().bar.player
		_bar.opponent = _state().bar.opponent
	for piece: Node in _pieces:
		if is_instance_valid(piece):
			piece.queue_free()
	_pieces.clear()
	if _was.has("next"):
		_wear_labels(_was["next"])
	_panel.modulate.a = 1.0
	_land = Callable()
	_then = Callable()
	_speaking = false
	if _banner.drained.is_connected(_line_is_over):
		_banner.drained.disconnect(_line_is_over)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	playing = false
	_banner.set_suppressed(false)
	var waiting := _afterwards.duplicate()
	_afterwards.clear()
	for say: Callable in waiting:
		say.call()


func _put_card_back() -> void:
	if is_instance_valid(_lifted):
		_lifted.modulate = _lifted_look
	_lifted = null


func _keep(node: Control) -> void:
	if not _home.has(node):
		_home[node] = {"position": node.position, "scale": node.scale, "modulate": node.modulate}


func _piece(node: Control) -> void:
	add_child(node)
	_pieces.append(node)


func _tween() -> Tween:
	var tween := create_tween()
	tween.set_speed_scale(speed())
	_live.append(tween)
	return tween


func _state() -> BattleState:
	return (_screen.get("engine") as BattleEngine).state


func _pill_words() -> String:
	return str(_pill.get("text")) if _pill.is_visible_in_tree() else ""


## The middle of a figure as it shows inside the room (a close-up is larger than the room).
func _aim(figure: Control) -> Vector2:
	return _local(figure.get_global_rect().intersection(_room.get_global_rect())).get_center()


func _local(where: Rect2) -> Rect2:
	return Rect2(where.position - global_position, where.size)


func _gui_input(event: InputEvent) -> void:
	if not playing:
		return
	var press := event as InputEventMouseButton
	if press != null and press.pressed and press.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		skip()

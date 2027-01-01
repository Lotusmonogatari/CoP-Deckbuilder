class_name StageOffer
extends RefCounted
## The stage director's offer (2027-01-01, Cameron): when a song on the Sapporo Stage has played once to its end and the player is still
## there, the venue's director comes up and sells its CD on the spot for less than the Marketplace asks. What is offered and its price are
## RunMusic's; who the director is comes from the Area Characters tab (RunVenues.venue_director), and the words from the Text tab.

var panel: Overlay
## Where the last song was played.
var venue_id := ""
var _on_bought: Callable
var _scene: Control
## The director's character ID.
var _director := ""


func setup(offer_panel: Overlay, on_bought: Callable) -> void:
	panel = offer_panel
	_on_bought = on_bought
	panel.closed.connect(_clear_scene)


## The song of this file has ended: the offer, unless the player has its CD.
func song_ended(file: String) -> void:
	for entry: Dictionary in DataDB.playlist:
		if str(entry["file"]) == file:
			_open(entry)
			return


func _open(song: Dictionary) -> void:
	var item_id := RunMusic.item_of(song)
	var offered := RunMusic.offer(GameState, item_id)
	_director = RunVenues.venue_director(venue_id)
	if offered.is_empty() or _director.is_empty():
		return
	var price := _yen(offered)
	var words := Text.say("stage.offer", {"title": str(song["title"]), "price": price, "full": _yen(DataDB.get_shop_item(item_id))})
	var body: Array[Control] = [VenueViews.speaker_row(words, _director, "", false, false)]
	var funds := UiKit.line(MarketModel.chips()[0], "SmallLabel")
	funds.name = "OfferFunds"
	body.append(funds)
	var why := RunMusic.offer_refusal(GameState, item_id)
	_show(body, Text.say("stage.offer_buy", {"price": price}) if why.is_empty() else why, Text.say("stage.offer_no"), why.is_empty(),
		_buy.bind(song))


func _buy(song: Dictionary) -> void:
	if not RunMusic.take_offer(GameState, RunMusic.item_of(song)):
		return
	SaveManager.autosave()
	_on_bought.call()
	_show([VenueViews.speaker_row(Text.say("stage.offer_thanks"), _director, "", false, false),
		UiKit.line(Text.say("stage.offer_done", {"title": str(song["title"])}), "SmallLabel")], "", Text.say("stage.back"), false, Callable())


## The card at the foot with the director standing over it, above every other page of the venue.
func _show(body: Array[Control], yes: String, no: String, can: bool, on_yes: Callable) -> void:
	_clear_scene()
	for connection: Dictionary in panel.confirmed.get_connections():
		panel.confirmed.disconnect(connection["callable"])
	if on_yes.is_valid():
		panel.confirmed.connect(on_yes, CONNECT_ONE_SHOT)
	panel.get_parent().move_child(panel, panel.get_parent().get_child_count() - 1)
	panel.open_card({"tag": str(RunVenues.venue_row(GameState, venue_id).get("name", "")), "bottom": true, "body": body}, yes, no, can)
	if can:
		panel.hold_confirm()   # it comes up by itself, so a tap meant for the page under it cannot buy
	_scene = VenueSceneViews.stand_behind(panel, VenuesController.picture_of(RunVenues.venue_row(GameState, venue_id)), _director)


func _clear_scene() -> void:
	if _scene != null and is_instance_valid(_scene):
		_scene.queue_free()
	_scene = null


static func _yen(item: Dictionary) -> String:
	return Text.say("shop.item_price_yen", {"count": int(Items.costs(item)["Funds"])})

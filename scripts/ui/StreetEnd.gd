class_name StreetEnd
extends RefCounted
## The page after a street game (2026-12-26): the Warmth sum, what went well, what went badly and what to try next time, then every question with the
## card played and every gift by organization, gains in green and losses in red with the sign beside them.


static func rows(look: Dictionary, record: Dictionary) -> Array[Control]:
	var out: Array[Control] = [_sum_card(look, record), _lines_card(look, "Well", Text.say("street.end.well"), well(record)),
		_lines_card(look, "Badly", Text.say("street.end.badly"), badly(record)), _lines_card(look, "Next", Text.say("street.end.next"), [StreetDrivePage.next_time(record) if record.has("stops") else next_time(record)])]
	if record.has("stops"):
		out.append(StreetDrivePage.stops_card(look, record))
	if not (record.get("answers", []) as Array).is_empty():
		out.append(_answers_card(look, record))
	if not (record.get("gifts", []) as Array).is_empty():
		out.append(_gifts_card(look, record))
	return out


static func _sum_card(look: Dictionary, record: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, StreetViews.area_name(str(record["area"])))
	card.name = "SumCard"
	var column := card.get_node("Column")
	var moved := roundi(float(record["area_moved"]))
	var words := {"before": StreetViews.band_name(str(record["area_band_before"])), "warmth": StreetViews.signed(int(record["warmth"])), "moved": StreetViews.signed(moved), "band": StreetViews.band_name(str(record["area_band"]))}
	column.add_child(StreetParts.wrapped(Text.say("street.end.stored", words) if bool(record["stored"]) else Text.say("street.end.sum", words), 13.0, look["ink"], "WarmthSum"))
	if str(record["area_band"]) != str(record["area_band_before"]):
		column.add_child(StreetParts.wrapped(Text.say("street.end.band", words), 13.0, look["hot"], "BandStamp"))
	if int(record["awareness"]) > 0:
		column.add_child(StreetParts.wrapped(Text.say("street.end.awareness", {"people": int(record["heard"]), "delta": StreetViews.signed(int(record["awareness"]))}), 11.5, look["ink"], "HeardLine"))
	return card


static func _lines_card(look: Dictionary, node_name: String, title: String, lines: Array[String]) -> Control:
	var card := OfficeFrameStyles.card(look, title)
	card.name = node_name + "Card"
	for line: String in lines:
		card.get_node("Column").add_child(StreetParts.wrapped(line, 12.0, look["ink"]))
	return card


static func _count_gifts(record: Dictionary, reaction: String) -> int:
	return (record.get("gifts", []) as Array).filter(func(g: Dictionary) -> bool: return str(g["reaction"]) == reaction).size()


static func _count_answers(record: Dictionary, grade: String) -> int:
	return (record.get("answers", []) as Array).filter(func(a: Dictionary) -> bool: return str(a["grade"]) == grade).size()


static func well(record: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if _count_answers(record, StreetSpeech.STRONG) > 0:
		out.append(Text.say("street.end.strong_answers", {"count": _count_answers(record, StreetSpeech.STRONG)}))
	if int(record.get("front", 0)) > 0:
		out.append(Text.say("street.end.front", {"count": int(record["front"])}))
	if record.has("stopped") and int(record["stopped"]) > int(record["walked_off"]):
		out.append(Text.say("pavement.end.served", {"count": int(record["stopped"]) - int(record["walked_off"])}))
	if _count_gifts(record, StreetGifts.LIKED) > 0:
		out.append(Text.say("street.end.liked", {"count": _count_gifts(record, StreetGifts.LIKED)}))
	if out.is_empty():
		out.append(Text.say("street.end.nothing_well"))
	return out


static func badly(record: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if bool(record.get("moved_along", false)):
		out.append(Text.say("street.pavement.moved_along"))
	if _count_answers(record, StreetSpeech.WEAK) > 0:
		out.append(Text.say("street.end.weak_answers", {"count": _count_answers(record, StreetSpeech.WEAK)}))
	if int(record.get("walked_off", 0)) > 0:
		out.append(Text.say("pavement.end.walked_off", {"count": int(record["walked_off"])}))
	if int(record.get("left", 0)) > 0:
		out.append(Text.say("street.end.left", {"count": int(record["left"])}))
	if _count_gifts(record, StreetGifts.DISLIKED) > 0:
		out.append(Text.say("street.end.disliked", {"count": _count_gifts(record, StreetGifts.DISLIKED)}))
	for stop: Dictionary in record.get("stops", []):
		if bool(stop["limit_reached"]):
			out.append(Text.say("drive.end.loud", {"site": str(RunStreet.site(str(stop["site"]))["name"])}))
	if out.is_empty():
		out.append(Text.say("street.end.nothing_badly"))
	return out


## One piece of advice, the most useful first: a suit the crowd prefers that was never played, a gift for next time, then the weather's lesson.
static func next_time(record: Dictionary) -> String:
	if int(record.get("walked_off", 0)) > 0 and (record.get("box", {}) as Dictionary).is_empty():
		return Text.say("drive.end.tip_box")
	if bool(record.get("moved_along", false)) and record.has("walked_off"):
		return Text.say("pavement.end.tip_fast")
	var played := (record.get("answers", []) as Array).map(func(a: Dictionary) -> String: return str(a["suit"]))
	var wanted := {}
	for org: Variant in record.get("met", []):
		var suit := RunOuting.suit_of_org(str(org))
		if not suit.is_empty() and not played.has(suit):
			wanted[suit] = int(wanted.get(suit, 0)) + 1
	var best := ""
	for suit: String in wanted.keys():
		if best.is_empty() or int(wanted[suit]) > int(wanted[best]):
			best = suit
	if not best.is_empty() and not played.is_empty():
		return Text.say("street.end.tip_suit", {"count": int(wanted[best]), "suit": best})
	if (record.get("gifts", []) as Array).is_empty():
		return Text.say("street.end.tip_gifts")
	if (record.get("staff", []) as Array).is_empty():
		return Text.say("street.end.tip_staff")
	return Text.say("street.end.tip_time")


static func _answers_card(look: Dictionary, record: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("street.end.questions"))
	card.name = "AnswersCard"
	for answer: Dictionary in record["answers"]:
		var column := card.get_node("Column")
		column.add_child(StreetParts.wrapped(str((answer["question"] as Dictionary).get("text", "")), 11.5, look["ink"]))
		var worth := int(answer["warmth"])
		column.add_child(StreetParts.wrapped(Text.say("street.end.answer", {"card": str(DataDB.get_card(str(answer["card"])).get("name_en", "")), "suit": str(answer["suit"]),
			"warmth": StreetViews.signed(worth)}), 11.0, look["up"] if worth > 0 else look["down"]))
	card.get_node("Column").add_child(StreetParts.wrapped(Text.say("street.suits"), 10.5, look["muted"]))
	return card


## Every organization with what its people were given: "Fisheries Cooperative +2", then each item and what they made of it.
static func _gifts_card(look: Dictionary, record: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("street.end.items"))
	card.name = "GiftsCard"
	var by_org := {}
	for gift: Dictionary in record["gifts"]:
		var orgs: Array = [str((gift["person"] as Dictionary)["org"])]
		for org: String in (gift["standing"] as Dictionary).keys():
			if not orgs.has(org):
				orgs.append(org)
		for org: String in orgs:
			if not by_org.has(org):
				by_org[org] = []
			(by_org[org] as Array).append(gift)
	for org: String in by_org.keys():
		var column := card.get_node("Column")
		var moved := int((record["standing"] as Dictionary).get(org, 0))
		var title := str(DataDB.get_booster(org).get("name_en", "")) if not org.is_empty() else Text.say("street.end.passers_by")
		column.add_child(StreetParts.wrapped(Text.say("street.end.org", {"organization": title, "delta": StreetViews.signed(moved)}) if moved != 0 else title, 12.0,
			look["up"] if moved > 0 else (look["down"] if moved < 0 else look["ink"])))
		for gift: Dictionary in by_org[org]:
			column.add_child(StreetParts.wrapped(Text.say("street.end.gift", {"item": str(DataDB.get_shop_item(str(gift["item"])).get("name", "")),
				"name": str((gift["person"] as Dictionary)["name"]), "reaction": StreetWords.reaction_name(str(gift["reaction"]))}), 10.5, look["muted"]))
	return card

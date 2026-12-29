class_name RunAccusations
extends RefCounted
## Rumor! and Scandal! on the run (P21 phase D, 2026-11-29, Cameron): drawing an accusation, what its card offers, answering it, the Rumors left open and their growth.
## Moved out of GameState.gd on 2026-12-23 (phase 4 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in Accusations (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


static func _pool_row(gs: Node, rows: Array, key: String, id: String) -> Dictionary:
	for row: Variant in rows:
		if row is Dictionary and str((row as Dictionary).get(key, "")) == id:
			return row as Dictionary
	return {}


## Queues a hand-made accusation (a Claims row with Source Hand-made): an event choice or a Decision! scene starts it with `accusation:H01` in Activates.
## Its Kind and Target come from the row. False when there is no such row.
## `accuser_id` names who says it when the row's own Accuser is blank (the person at a broken promise's press conference).
static func queue_hand_made_accusation(gs: Node, claim_id: String, accuser_id: String = "") -> bool:
	var claim := _pool_row(gs, DataDB.claims, "claim_id", claim_id)
	if claim.is_empty() or str(claim.get("source", "")) != Accusations.SOURCE_HAND:
		return false
	var kind := Accusations.RUMOR if str(claim.get("kind", "")) == str(Accusations.KIND_WORD[Accusations.RUMOR]) else Accusations.SCANDAL
	var target := Accusations.TARGET_COLLEAGUE if str(claim.get("target", "")) == "Colleague" else Accusations.TARGET_PLAYER
	var entry := {"kind": kind, "target": target, "source": "hand", "claim_id": claim_id, "day": RunCampaign.campaign_today(gs)}
	if not accuser_id.is_empty():
		entry["accuser_id"] = accuser_id
	# A claim with an Accuser (a Claims column, 2026-12-15) is always spoken by that person; the draw only fills in who the cell leaves blank.
	if claim.get("accuser") != null and not str(claim.get("accuser")).strip_edges().is_empty():
		entry["accuser_id"] = str(claim.get("accuser")).strip_edges()
	gs.accusations_pending.append(entry)
	return true


## The accusation the Office should show now: the one already on a card, else the next pending one drawn from the pool ({} when the pool cannot make a
## card from it: no approved accuser, claim or outlet; that accusation is dropped and the next is tried).
static func accusation_next(gs: Node) -> Dictionary:
	if not gs.accusation_card.is_empty():
		return gs.accusation_card
	while not gs.accusations_pending.is_empty():
		var entry: Dictionary = gs.accusations_pending.pop_front()
		var drawn := _draw_accusation(gs, entry)
		if not drawn.is_empty():
			gs.accusation_card = drawn
			return drawn
	return {}


## One accusation drawn from the pool for a pending entry: the organization with the lowest standing, one of its accusers, a claim of the kind that
## organization likes, and a paper. A Scandal! grown from a Rumor! keeps the Rumor!'s accuser and organization. Every roll is seeded by the run.
static func _draw_accusation(gs: Node, entry: Dictionary) -> Dictionary:
	var kind := str(entry.get("kind", Accusations.RUMOR))
	var target := str(entry.get("target", Accusations.TARGET_PLAYER))
	var source := str(entry.get("source", "blunder"))
	var today: int = RunCampaign.campaign_today(gs)
	gs.accusation_counter += 1
	var counter: Variant = gs.accusation_counter
	var org_id := str(entry.get("org_id", ""))
	if org_id.is_empty():
		org_id = Accusations.organization(gs.booster_standing, Accusations.organizations_with_accusers(DataDB.accusers), Accusations.draw(gs.run_seed, counter, "org"))
	var accuser := _pool_row(gs, DataDB.accusers, "accuser_id", str(entry.get("accuser_id", "")))
	if accuser.is_empty():
		accuser = Accusations.pick_accuser(DataDB.accusers, org_id, Accusations.draw(gs.run_seed, counter, "accuser"))
	if accuser.is_empty():
		return {}
	org_id = str(accuser.get("tracked_org", org_id))
	var claim := {}
	if str(entry.get("claim_id", "")).is_empty():
		var likes: Array = _pool_row(gs, DataDB.organization_tastes, "booster_id", org_id).get("likes", [])
		claim = Accusations.pick_claim(DataDB.claims, kind, target, Accusations.SOURCE_BLUNDER, likes, gs.claim_history, today, Accusations.draw(gs.run_seed, counter, "claim"))
	else:
		claim = _pool_row(gs, DataDB.claims, "claim_id", str(entry["claim_id"]))
		if claim.get("claim_en") == null or str(claim.get("claim_en", "")).is_empty():
			claim = {}
	var outlet := Accusations.pick_outlet(DataDB.outlets, kind, Accusations.draw(gs.run_seed, counter, "outlet"))
	if claim.is_empty() or outlet.is_empty():
		return {}
	var colleague_id := ""
	if target == Accusations.TARGET_COLLEAGUE:
		colleague_id = CampaignMoments.pick_colleague(DataDB.opponents, DataDB.get_party(PartyDisplay.party_name(DataDB.player)), Accusations.draw(gs.run_seed, counter, "colleague"))
		if colleague_id.is_empty():
			return {}
	gs.claim_history[str(claim["claim_id"])] = today
	gs.claim_history = Accusations.trimmed_history(gs.claim_history, today)
	return {"id": "AQ%d" % counter, "kind": kind, "target": target, "colleague_id": colleague_id, "org_id": org_id, "accuser_id": str(accuser["accuser_id"]),
		"claim_id": str(claim["claim_id"]), "outlet_id": str(outlet["outlet_id"]), "lodged": today,
		"grow_at": Accusations.grow_day(today) if kind == Accusations.RUMOR and target == Accusations.TARGET_PLAYER else -1,
		"source": source, "outcome": "", "grew": bool(entry.get("grew", false)), "reopened": false}


## A visitor's reaction line with its pronoun slots filled ({they}, {their}, {them}, {themself}, {They}, {Their}, {Them}) from the visitor's Gender:
## M reads he/his, F reads she/her, G or blank reads they/their (Cameron, 2026-12-17). The words are the same Text rows the accusers use.
static func fill_visitor_pronouns(gs: Node, text: String, visitor: Dictionary) -> String:
	var forms := Text.say("accusation.pronouns_neutral")
	if visitor.get("gender") == "M":
		forms = Text.say("accusation.pronouns_male")
	elif visitor.get("gender") == "F":
		forms = Text.say("accusation.pronouns_female")
	return Accusations.fill(text, Accusations.pronoun_slots(forms))


## The words of one accusation: its sentence with every slot filled, who said it, the paper, the organization and the colleague.
static func accusation_text(gs: Node, card: Dictionary) -> Dictionary:
	var accuser := _pool_row(gs, DataDB.accusers, "accuser_id", str(card.get("accuser_id", "")))
	var claim := _pool_row(gs, DataDB.claims, "claim_id", str(card.get("claim_id", "")))
	var outlet := _pool_row(gs, DataDB.outlets, "outlet_id", str(card.get("outlet_id", "")))
	var colleague := str(DataDB.get_opponent(str(card.get("colleague_id", ""))).get("name", Text.say("campaign.colleague_unknown")))
	var accuser_full := Text.say("accusation.accuser_full", {"accuser": str(accuser.get("accuser", "")), "accuser_title": str(accuser.get("title", "")),
		"group": str(accuser.get("group", ""))})
	var slots := {"player": str(DataDB.player.get("name_en", "")), "accuser_full": accuser_full,
		"accuser": str(accuser.get("accuser", "")), "accuser_title": str(accuser.get("title", "")), "group": str(accuser.get("group", "")),
		"outlet": str(outlet.get("outlet", "")), "colleague": colleague}
	var forms := Text.say("accusation.pronouns_neutral")
	if accuser.get("gender") == "Male":
		forms = Text.say("accusation.pronouns_male")
	elif accuser.get("gender") == "Female":
		forms = Text.say("accusation.pronouns_female")
	slots.merge(Accusations.pronoun_slots(forms))
	var text := Accusations.fill(str(claim.get("claim_en", "")), slots)
	var story := "" if claim.get("story") == null else Accusations.fill(str(claim["story"]), slots)
	return {"accuser_id": str(card.get("accuser_id", "")), "text": text, "story": story, "outlet": str(outlet.get("outlet", "")), "colleague": colleague, "organization": str(DataDB.get_booster(str(card.get("org_id", ""))).get("name_en", ""))}


## The Media Spokesperson's price for an answer: {name, tier, price} with the difficulty's price change, or {} when none can be asked.
static func accusation_spokesperson(gs: Node, kind: String) -> Dictionary:
	var spokesperson: Dictionary = RunAwareness.spokesperson(gs)
	if spokesperson.is_empty():
		return {}
	return {"name": str(spokesperson["name"]), "tier": int(spokesperson["tier"]), "price": RunCapital.pc_price(gs, Accusations.answer_pc(kind, int(spokesperson["tier"])))}


## What the card shows and offers: {kind, target, tag, text, outlet, colleague, organization, penalty, options: [{id, cost, price, refusal}], reopened, days_left}.
## An option's `refusal` is why it cannot be pressed ("" when it can); the card says what each costs before the choice (INFORMATION_STANDARDS).
static func accusation_view(gs: Node) -> Dictionary:
	if gs.accusation_card.is_empty():
		return {}
	var card: Dictionary = gs.accusation_card
	var kind := str(card["kind"])
	var words := accusation_text(gs, card)
	var options: Array = []
	if str(card["target"]) == Accusations.TARGET_COLLEAGUE:
		var cost := Accusations.answer_credibility(kind)
		options.append({"id": "lend", "cost": cost, "refusal": RunCapital.credibility_refusal(gs, cost)})
		options.append({"id": "stay_out", "refusal": ""})
	else:
		var full := Accusations.answer_credibility(kind)
		var reopened := bool(card.get("reopened", false))
		options.append({"id": "credibility", "cost": full, "refusal": RunCapital.credibility_refusal(gs, full)})
		var spokesperson := accusation_spokesperson(gs, kind)
		if not spokesperson.is_empty():
			var price := int(spokesperson["price"])
			options.append({"id": "pc", "price": price, "spokesperson": str(spokesperson["name"]), "refusal": "" if gs.xp >= price else Text.say("blunder.refuse_pc")})
		if not reopened:
			var half_cost := Accusations.half_price(full)
			options.append({"id": "half_credibility", "cost": half_cost, "refusal": RunCapital.credibility_refusal(gs, half_cost)})
			if not spokesperson.is_empty():
				var half_pc := Accusations.half_price(int(spokesperson["price"]))
				options.append({"id": "half_pc", "price": half_pc, "spokesperson": str(spokesperson["name"]), "refusal": "" if gs.xp >= half_pc else Text.say("blunder.refuse_pc")})
		if not gs.campaign_favors.is_empty():
			var owed_by := str(DataDB.get_opponent(str((gs.campaign_favors[0] as Dictionary).get("colleague_id", ""))).get("name", Text.say("campaign.colleague_unknown")))
			options.append({"id": "favor", "colleague": owed_by, "refusal": ""})
		options.append({"id": "stand", "refusal": ""})
	return {"kind": kind, "target": str(card["target"]), "tag": Text.say("rumor.title") if kind == Accusations.RUMOR else Text.say("scandal.title"), "accuser_id": str(words["accuser_id"]), "text": str(words["text"]), "story": str(words["story"]), "outlet": str(words["outlet"]),
		"colleague": str(words["colleague"]), "organization": str(words["organization"]), "penalty": Accusations.penalty(kind), "staff_hired": not RunStaffPay.staff_members(gs).is_empty(), "options": options,
		"reopened": bool(card.get("reopened", false)), "grew": bool(card.get("grew", false)),
		"days_left": Accusations.days_left(card, RunCampaign.campaign_today(gs)) if int(card.get("grow_at", -1)) >= 0 else -1}


## Takes a penalty (positive numbers: constituency, reputation, standing) from the player; the lines that say what was lost.
static func _apply_accusation_penalty(gs: Node, org_id: String, penalty: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	if int(penalty.get("constituency", 0)) > 0:
		RunMeta._move_meta(gs, "Constituency support", -int(penalty["constituency"]))
		lines.append(Text.say("accusation.effect_meta", {"name": "Constituency support", "delta": "-%d" % int(penalty["constituency"])}))
	if int(penalty.get("reputation", 0)) > 0:
		RunMeta._move_meta(gs, "Reputation", -int(penalty["reputation"]))
		lines.append(Text.say("accusation.effect_meta", {"name": "Reputation", "delta": "-%d" % int(penalty["reputation"])}))
	if int(penalty.get("standing", 0)) > 0:
		RunMeta._apply_booster_delta(gs, org_id, -int(penalty["standing"]))
		lines.append(Text.say("accusation.effect_standing", {"name": str(DataDB.get_booster(org_id).get("name_en", org_id)), "delta": "-%d" % int(penalty["standing"])}))
	# The staff feel it too (2026-12-17): every hired person's Loyalty falls; nothing is said when nobody is hired.
	if int(penalty.get("staff_loyalty", 0)) > 0 and not RunStaffPay.staff_members(gs).is_empty():
		for member: Dictionary in RunStaffPay.staff_members(gs):
			RunStaffPay.staff_loyalty_add(gs, str(member["staff_id"]), -int(penalty["staff_loyalty"]))
		lines.append(Text.say("accusation.effect_staff", {"delta": "-%d" % int(penalty["staff_loyalty"])}))
	return lines


## Answers the accusation on the card with option `option` (an id from accusation_view). Returns {ok, outcome, text, lines} or {ok: false, reason}.
## Credibility and Political Capital are charged as the card promised; nothing is charged when the option is refused.
static func resolve_accusation(gs: Node, option: String) -> Dictionary:
	if gs.accusation_card.is_empty():
		return {"ok": false, "reason": ""}
	var card: Dictionary = gs.accusation_card
	var kind := str(card["kind"])
	var org_id := str(card["org_id"])
	var lines: Array[String] = []
	var outcome := ""
	var text_key := ""
	var words := accusation_text(gs, card)
	var reopened := bool(card.get("reopened", false))
	if str(card["target"]) == Accusations.TARGET_COLLEAGUE:
		match option:
			"lend":
				var cost := Accusations.answer_credibility(kind)
				var why: String = RunCapital.spend_credibility(gs, cost)
				if not why.is_empty():
					return {"ok": false, "reason": why}
				lines.append(Text.say("accusation.effect_credibility", {"delta": "-%d" % cost}))
				gs.campaign_favors.append({"colleague_id": str(card["colleague_id"]), "scene_id": str(card["id"]), "date": RunCampaign.campaign_today(gs)})
				_lend_reward(gs, kind)
				outcome = Accusations.LENT
			_:
				outcome = Accusations.STAYED_OUT
	else:
		var full_penalty := Accusations.penalty(kind)
		var pay_credibility := 0
		var pay_pc := 0
		var penalty := full_penalty
		match option:
			"credibility":
				pay_credibility = Accusations.answer_credibility(kind)
				outcome = Accusations.CLEARED
			"pc":
				var spokesperson := accusation_spokesperson(gs, kind)
				if spokesperson.is_empty() or gs.xp < int(spokesperson["price"]):
					return {"ok": false, "reason": Text.say("blunder.refuse_pc") if not spokesperson.is_empty() else Text.say("blunder.no_spokesperson")}
				pay_pc = int(spokesperson["price"])
				outcome = Accusations.CLEARED
			"half_credibility":
				pay_credibility = Accusations.half_price(Accusations.answer_credibility(kind))
				outcome = Accusations.HALF
			"half_pc":
				var spokesperson := accusation_spokesperson(gs, kind)
				if spokesperson.is_empty() or gs.xp < Accusations.half_price(int(spokesperson["price"])):
					return {"ok": false, "reason": Text.say("blunder.refuse_pc") if not spokesperson.is_empty() else Text.say("blunder.no_spokesperson")}
				pay_pc = Accusations.half_price(int(spokesperson["price"]))
				outcome = Accusations.HALF
			"favor":
				if gs.campaign_favors.is_empty():
					return {"ok": false, "reason": Text.say("accusation.refuse_no_favor")}
				var owed: Dictionary = gs.campaign_favors.pop_front()
				lines.append(Text.say("accusation.favor_used", {"colleague": str(DataDB.get_opponent(str(owed.get("colleague_id", ""))).get("name", Text.say("campaign.colleague_unknown")))}))
				outcome = Accusations.CLEARED if kind == Accusations.RUMOR else Accusations.HALF
			_:
				outcome = Accusations.STOOD
		if pay_credibility > 0:
			var why: String = RunCapital.spend_credibility(gs, pay_credibility)
			if not why.is_empty():
				return {"ok": false, "reason": why}
			lines.append(Text.say("accusation.effect_credibility", {"delta": "-%d" % pay_credibility}))
		if pay_pc > 0:
			RunMeta._move_xp(gs, -pay_pc)
			lines.append(Text.say("accusation.effect_pc", {"delta": "-%d" % pay_pc}))
		# A Rumor! reopened from the Office already took its penalty when it was let stand: answering it now only stops it growing.
		if not reopened:
			match outcome:
				Accusations.STOOD:
					lines.append_array(_apply_accusation_penalty(gs, org_id, full_penalty))
				Accusations.HALF:
					lines.append_array(_apply_accusation_penalty(gs, org_id, Accusations.half_penalty(full_penalty)))
		if outcome == Accusations.STOOD:
			if kind == Accusations.RUMOR and not reopened and int(card.get("grow_at", -1)) >= 0:
				var open_entry := card.duplicate()
				open_entry["outcome"] = Accusations.STOOD
				gs.accusations_open.append(open_entry)
		else:
			_close_open_accusation(gs, str(card["id"]))
	match outcome:
		Accusations.CLEARED: text_key = "accusation.cleared"
		Accusations.HALF: text_key = "accusation.half"
		Accusations.STOOD: text_key = "accusation.stood"
		Accusations.LENT: text_key = "accusation.lent"
		_: text_key = "accusation.stayed_out"
	gs.accusation_card = {}
	return {"ok": true, "outcome": outcome, "kind": kind, "lines": lines, "text": Text.say(text_key, {"colleague": str(words["colleague"])})}


## The Party Members segment gains favorability when the player lends credibility: its debit falls by the Balance amount (never below 0).
static func _lend_reward(gs: Node, kind: String) -> void:
	var segment_id := str(DataDB.get_rule("colleague_lend_segment", ""))
	if segment_id.is_empty():
		return
	gs.segment_debits[segment_id] = maxi(0, int(gs.segment_debits.get(segment_id, 0)) - Accusations.lend_reward(kind))


static func _close_open_accusation(gs: Node, id: String) -> void:
	for entry: Variant in gs.accusations_open.duplicate():
		if str((entry as Dictionary).get("id", "")) == id:
			gs.accusations_open.erase(entry)


## The Rumor! the player let stand and has not yet answered, for the Office: {count, days} (days until the nearest one grows); {} when none.
static func open_rumor_status(gs: Node) -> Dictionary:
	if gs.accusations_open.is_empty():
		return {}
	var days := 1000000
	for entry: Variant in gs.accusations_open:
		days = mini(days, Accusations.days_left(entry as Dictionary, RunCampaign.campaign_today(gs)))
	return {"count": gs.accusations_open.size(), "days": days}


## Puts the nearest open Rumor! back on a card so it can still be answered (stopping its growth, not refunding what it cost). False when none or a card
## is already waiting.
static func reopen_rumor(gs: Node) -> bool:
	if gs.accusations_open.is_empty() or not gs.accusation_card.is_empty():
		return false
	var nearest: Dictionary = gs.accusations_open[0]
	for entry: Variant in gs.accusations_open:
		if int((entry as Dictionary).get("grow_at", 0)) < int(nearest.get("grow_at", 0)):
			nearest = entry as Dictionary
	gs.accusation_card = nearest.duplicate()
	gs.accusation_card["reopened"] = true
	return true


## At a week's end: the hand-made claims whose meter is under its number (Rules accusation_triggers) are queued, unless one is already waiting
## or open.
static func _fire_accusation_triggers(gs: Node) -> void:
	var triggers := Accusations.parse_triggers(str(DataDB.get_rule("accusation_triggers", "")))
	for claim_id: String in Accusations.due_triggers(triggers, gs.meta, gs.claim_history, RunCampaign.campaign_today(gs)):
		var waiting: bool = gs.accusations_pending.any(func(entry: Variant) -> bool: return str((entry as Dictionary).get("claim_id", "")) == claim_id) \
			or str(gs.accusation_card.get("claim_id", "")) == claim_id \
			or gs.accusations_open.any(func(entry: Variant) -> bool: return str((entry as Dictionary).get("claim_id", "")) == claim_id)
		if not waiting:
			queue_hand_made_accusation(gs, claim_id)


## At a week's end: every open Rumor! whose day has come becomes a Scandal! (same accuser and organization), waiting for its card. A hand-made
## Rumor! may name the Scandal! it grows into (Rules accusation_triggers, "H01>H02"); any other draws one from the pool.
static func _grow_open_rumors(gs: Node) -> void:
	var today: int = RunCampaign.campaign_today(gs)
	for entry: Variant in gs.accusations_open.duplicate():
		var open_entry := entry as Dictionary
		if Accusations.grows(open_entry, today):
			gs.accusations_open.erase(entry)
			var next_claim := Accusations.grows_into(str(DataDB.get_rule("accusation_triggers", "")), str(open_entry.get("claim_id", "")))
			gs.accusations_pending.append({"kind": Accusations.SCANDAL, "target": Accusations.TARGET_PLAYER, "source": "growth", "day": today, "claim_id": next_claim,
				"accuser_id": str(open_entry.get("accuser_id", "")), "org_id": str(open_entry.get("org_id", "")), "grew": true})

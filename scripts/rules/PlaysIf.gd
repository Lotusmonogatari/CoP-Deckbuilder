class_name PlaysIf
extends RefCounted
## A stage that plays only when a condition holds (the Stages tab's "Plays If" column; 2026-12-15, Cameron).
##
## Blank means the stage always plays. The one word so far is `lean_against_party`: the stage plays when the lean the
## player took on the level's bill (Support or Oppose) is the opposite of their own party's line on it. This is how a
## level holds a whip fight that happens only to a player who is about to go against the party (BI57, BI58): the party's
## whip forces the vote, and losing the fight locks it (GameState.whip_locks, the same rules as a whip scene).
##
## A party with no line on the bill (Neutral) has no position to go against, and a level with no lean taken has nothing to
## compare, so the stage is skipped in both cases (the same "Neutral has no position" rule as VoteWhip.against_party).
##
## Pure and UI-free (CLAUDE.md section 12).

const LEAN_AGAINST_PARTY := "lean_against_party"

## Every word the exporter accepts in the column.
const WORDS: Array[String] = [LEAN_AGAINST_PARTY]


## The stage's condition word, "" when it has none (a blank cell is JSON null).
static func condition(stage: Dictionary) -> String:
	var raw: Variant = stage.get("plays_if")
	return "" if raw == null else str(raw).strip_edges().to_lower()


static func is_conditional(stage: Dictionary) -> bool:
	return not condition(stage).is_empty()


## True when `lean` ("Support", "Oppose" or "") goes against a party whose line is `party_line` (WhipPick.YES for a
## Supportive party, WhipPick.NO for an Opposed one, "" for Neutral).
static func lean_is_against_party(lean: String, party_line: String) -> bool:
	match lean:
		BillStance.SUPPORT:
			return party_line == WhipPick.NO
		BillStance.OPPOSE:
			return party_line == WhipPick.YES
	return false


## Whether `stage` plays, given the lean taken on the level's bill and the party's line on it.
static func holds(stage: Dictionary, lean: String, party_line: String) -> bool:
	match condition(stage):
		"":
			return true
		LEAN_AGAINST_PARTY:
			return lean_is_against_party(lean, party_line)
	return true

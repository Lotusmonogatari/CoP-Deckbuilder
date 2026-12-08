# Floor Debates for drafted and patron bills: what is needed and how the lines are sorted (draft, 2026-12-08)

Claude's draft outline for Cameron and the content team. Nothing here is written or built yet. The voice rules are in `design/FLOOR_DEBATE_VOICE.md`.

## Executive summary

| | |
|---|---|
| The gap | The 50 authored bill levels now have (or are getting) their own Floor Debate. Patron bills and bills the player drafts do not: they all end in the one generic Floor Debate room, **ST291**, which has no questions of its own and no For, Against or Undecided lines. |
| Why it is different | These bills are built from **180 components** (27 owners; slots X, Y, V = Favor, Z, W = Flagship, A to D = ally offers). A drafted bill is a mix chosen at play time, so lines cannot be written "for the bill"; they have to hang on the parts. |
| What decides who speaks For, Against or Undecided | Each party's position on a drafted bill is worked out from the components' value tags (`BillPositions`), so the Neutral parties, and so the Undecided speakers, differ from bill to bill. The side logic already works; only the lines are missing. |
| Recommendation | **Phase 1:** one shared set for ST291 so every drafted bill debates with its own voice (90 rows, plus a small code change). **Phase 2:** a set per owner organization (27 owners) for flavor. Do not write per component (16,200 rows) or per value tag (needs code that does not exist). |

## What exists today for these bills

| Piece | Today |
|---|---|
| Room | ST291 Floor Debate, the last room before the vote on every patron and drafted bill |
| Transition lines | 6 lines, all spoken by the three whips (OP132 to OP134), who are its whole cast |
| Questions | None of its own; it asks the shared Floor Debate questions |
| Opponent lines keyed to components | 6,630 lines across all 180 components (3,647 Against, 842 For, 2,141 neutral, **0 Undecided**), written as side-neutral "part" lines in Batch N |
| Player lines keyed to components | 1,080 rows |

## The options for how lines are keyed

| Option | Rows to write (per unit: 54 opponent + 36 player) | Code | Verdict |
|---|---|---|---|
| A. One shared set for ST291 | 90 rows | Small: rows with a Stage ID and no bill must be allowed to carry sides | **Recommended first** |
| B. One set per owner organization | 27 x 90 = 2,430 rows. One row can list all of an owner's Component IDs, so there are no duplicate lines. | None (room-tied component rows already work) | **Recommended second**, as flavor, by priority order |
| C. One set per value-tag family (26 families) | about 2,340 rows | New: rows keyed by tag | No |
| D. One set per component | 16,200 rows | None | No: too large, and most would never be heard |

Unit = what your 12-08 guide calls a full set: 3 stances (For, Against, Undecided) x 6 suits x 3 verbs = 54 opponent rows of five lines, and Support and Oppose x 6 suits x 3 verbs = 36 player rows of five lines.

## How the lines are sorted (the workbook layout for the content team)

Every row is one Opponent Cues or Player Cues row in the game's own columns, sorted in this order so a reviewer can read one voice at a time:

1. **Unit** (Phase 1: ST291 shared; Phase 2: owner BO03 to BO30, in ID order)
2. **Stance** (For, then Against, then Undecided; for player rows Support, then Oppose)
3. **Suit** (Earnest, Emotional, Appeal, Data Driven, Divisive, Duplicitous)
4. **Verb** (attack, gain, block)

| Column | Phase 1 (shared) | Phase 2 (per owner) |
|---|---|---|
| Stage ID | ST291 | ST291 |
| Bill ID | blank | blank |
| Component ID | blank | every Component ID of that owner, listed in the one cell |
| Cue N Side | For, Against or Undecided, the same on all five lines of a row | same |
| Player rows: Stance | Support or Oppose | same |
| IDs | continue from OC5989, PL4543, TD3457, TC351 | same |

Phase 1 lines must read for **any** drafted bill, so they name no specific measure: they argue the principle ("a floor under people who feed this country") and use the bill's name only through the `{bill}` / `{Bill}` tokens the game already fills in for player lines. Phase 2 may name the owner's own concerns.

## Voice rules that carry over (from your 12-08 guide)

Members of every party debate; the whips only speak in transitions. For lines carry the supporting parties' concerns, Against the opposing parties', Undecided bargains for a Middle Ground, a divided district or the missing figure. Suit tactics, "Friends," on Appeal, "!" only on Emotional, American English, about 20 words, no game words, no protagonist-party names. Leader rows do not apply: a drafted bill has no written party line.

## Code needed

| Change | Size | Notes |
|---|---|---|
| Stage-only cue rows read their Side column in a bill room | about 30 lines plus tests | Needed for Phase 1 only. Phase 2 needs none. |
| Question for the shared ST291 set | none | Two questions per stage, as for the other Floor Debates, tied to ST291. |

## Open questions for Cameron

| # | Question |
|---|---|
| 1 | Phase 1 first (90 rows), or go straight to owners (2,430 rows)? |
| 2 | Should patron bills (Favor and Flagship, 54 of them) get the owner's set before drafted bills do? They are what most players meet first. |
| 3 | Should the shared set name the owner organization through a token, or stay fully generic? |

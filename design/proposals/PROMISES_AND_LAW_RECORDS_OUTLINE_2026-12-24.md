# Promises, broken promises and law records: outline (2026-12-24)

**All four builds are done (2026-12-24)**; `design/GAME_SYSTEMS.md` (its last section) says how they work. The Promise Kept card is still held. Cameron's answers: a dinner promise expires when the campaign season officially starts, at a triple penalty; the person who was promised comes to the Office and criticizes the player; a broken vote is attacked at a press conference and becomes an accusation. What follows is the outline as it was approved.

## Summary

| Build | What the player gets | New code | Writing | Depends on |
|---|---|---|---|---|
| 1. Law records | The Library keeps a page for every bill that passes or fails | about 140 lines | 12 short template lines | nothing |
| 2. Dinner promises about bills | At a dinner you promise a vote; the vote keeps or breaks it | about 200 lines | 10 lines | nothing |
| 3. A broken promise has a sequel | Every broken promise brings an event; denying it can become a scandal | about 120 lines | 4 events, 2 claims | better after 2 |
| 4. Tour hands | The tour draws local topics, each with three solutions | about 150 lines | 6 topics, 18 solutions | nothing |
| Held | The Promise Kept card | | | 2, and Cameron's word |

**Suggested order:** 1, 2, 3, 4.

## 1. Law records (H)

One page for each bill the Assembly has decided, under Laws in the Library, made from what the bill already carries:

| Part | From |
|---|---|
| What it does | the bill's description (the amended text when it was amended) |
| For it / against it | the bill's Case For and Case Against |
| Result | "Passed" or "Failed", the date, and the votes needed |
| The final vote | the same three bars as the vote screen, **locked as they stood**: by party, with the player's own vote and any votes they moved |
| Missed vote | the bars with the player counted as Abstain, and "You were not there" |
| How it was received | one line for the side that won and one for the side that lost, naming the organizations that care most |

- Today the run keeps only the totals, so the build adds the party split to each saved result. A bill decided in an older save shows totals only.
- The 74 written law articles stay. A bill that has one shows it on the same page, under the record.
- The reaction lines are templates: 3 for each of winners and losers, passed and failed (12 in all).

## 2. Dinner promises about bills (2, D)

1. The dinner's last step shows **three national bills on offer now** and not yet decided.
2. Each offers two promises: vote for it, or vote against it. The guests' organizations react by which side of the bill they are on.
3. Above the choices, **Read the Bill** opens the same summary as the lean screen.
4. The promise is listed with the others, and the lean and vote screens remind the player of it.
5. Voting as promised keeps it. Voting the other way, abstaining, or losing the level before the vote breaks it, all at the same price.

The dinner's eight present promises would be replaced by these. The tour's stay.

## 3. A broken promise has a sequel (C)

- A new event Trigger, `Promise Broken`, with a cell for the kind of promise (hours, item, Funds, vote). The event arrives a few days later and names who was let down.
- Its choices, as a draft: **apologize** (costs Reputation, stops there), **make it right** (costs hours or Funds, wins back part of the standing), **deny it** (free now, and starts a Rumor! that can grow into a Scandal!).
- A second broken promise within eight weeks starts the Rumor! by itself.
- Rumors, Scandals and their cards exist already; this only opens a new door to them. Today a broken promise cancels the events that followed it; those stay canceled and the sequel takes their place.

## 4. Tour hands

The tour's last step draws three local topics, then three solutions for the one picked. The promise stays an hour of work within 48 hours.

## Held: the Promise Kept card (Cameron's design)

| | |
|---|---|
| Given for | a kept promise, in the suit the organization likes best |
| Used as | an **item**: the player chooses when to add it to the deck during a stage |
| After play | gone for good |
| Stacking | several can be kept, counted by suit |
| Pictures | one for each suit |
| Card | Cost 0, Guard +3, Gain +3, Draw +1, Gaffe -1 |

This answers the earlier worry about the fixed deck size: as an item it never takes a deck place until it is used.

## Decisions for Cameron

| # | Question | Suggestion |
|---|---|---|
| 1 | A dinner promise about a bill the player never brings to a vote: does it ever run out? | Yes, after four weeks, at the same penalty. Without a limit, not playing the level would be a free way out. |
| 2 | Does every broken promise get a sequel, or only a broken vote promise? | Every one |
| 3 | Should a law record appear for bills that came up while the player was elsewhere? | Only bills whose level the player started; the rest have no vote to record |

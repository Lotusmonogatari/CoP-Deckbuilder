# Hosted events and feedback loops: assessment of the two proposals (2026-12-24)

Assesses `Final-Recommendations-Feedback-Loops.md` and `Hosted-Events-Redesign-Pitch.md` (both dated 2026-12-23) against the code and the exported data. The authors could not see the code; this paper checks what they had to guess. **Nothing here is built.**

## In short

| # | Proposal | Their verdict | Mine | Why |
|---|---|---|---|---|
| 1 | Laws move staff Loyalty, with one follow-up scene | Pilot | **Do first** | The game already reads both columns and After Law scenes. It is mostly writing. |
| 2 | The "why" line | With 1 | **Do with 1** | Needed: a law's Loyalty change works today but tells the player nothing. |
| 3 | Hosted events: a hand of topics, then solutions | Build | **Do second** | The complaint is right: both events offer the same ten topics. |
| 4 | Promises tied to a bill's vote | Build | **Do for the dinner only, after 3** | Strong idea with two holes to settle first (below). |
| 5 | Promise Kept cards and dead cards | Later | **Hold** | The costliest part: a deck is a fixed size and the player chooses it. |
| 6 | Momentum perks on the meters | Two meters | **Shrink to one meter** | In 12 test runs Reputation and Funds never came near their high marks, so a perk there would never fire. |
| 7 | One event chain on a broken promise | Pilot | **After 4** | Today a broken promise cancels its follow-up; a small code addition reverses that. |
| 8 | Prepared (read the law, start stronger) | Pilot later | **Drop as written** | The law documents appear only after the vote. |
| 9 | Modifier variety | Defer | **Defer** | Agreed. |
| 10 | Scout the room | Defer | **Close** | Already in the game twice. |

## Their five pre-checks, answered

| Question | Answer |
|---|---|
| Are Staff Loyalty and Staff Loyalty Who read on Law Effects? | **Yes** (`RunStance._apply_law_effect_rows`). Who takes everyone, one person or a role. The message it produces is thrown away, so the change is silent. |
| Is After Law read on Events and Decision Scenes? | **Yes.** Scenes are the better route: three use it now (DS28, DS29, DS30). |
| Are the Sanban high consequences applied? | **No.** Those cells, high and low, are notes only. Filling them does nothing. |
| Are Favor Owed, Accusation and Needs read? | **Yes.** Accusation works on any event. Favor Owed is recorded only from a campaign scene and is spent answering an accusation. Needs reads campaign facts and staff facts. |
| Can a card frame be tinted? | **Yes**, without new art. |

## Where the papers are out of date or mistaken

| They say | The game |
|---|---|
| Hosted events end without consequence | A kept promise gives +2 standing. A broken one costs 5 standing and 2 Reputation. It is due within 48 hours, so it is short-lived rather than missing. |
| Nothing rewards a high meter | Party support above 75 switches on a free backing. Reputation at 80 or more starts press rooms +5. Constituency support and Funds have nothing. |
| Party support and Funds never decay | Party support loses 5 a week from 50 and 8 from 75. Funds are capped (100,000円 at the start) and drained by dues, wages and the Marketplace. |
| Funds need a sink at 950,000円 | The cap must be raised by many petitions before a player can hold that much. |
| Struggling players need a comeback event | The Town Hall and Steering Committee crisis levels already do this for Constituency support and Party support. |
| Laws have little aftermath | 3 scenes, 55 venue lines, 136 conditioned ticker lines and 74 Library documents exist. Staff are the gap, as they say. |
| Only 3 events have a cooldown | True, but all 81 Random events are set to happen once, so it does not matter. |

Their counts of rows are otherwise right (151 Law Effects, 53 modifiers, 146 events, 183 documents, 70 topics).

## The proposals in detail

### Laws and staff (1 and 2)

- **Who reacts:** each staff member already works for an organization (the one their rank reward raises). If the law moves that organization, they care. No new link is needed.
- **Example, BI71 to BI74:** Hana Takahashi works with the Care and Welfare Council, which gains from BI71, BI73 and BI74. Ari Inamu works with the Small Business Owners' Association, which gains from BI72 and BI73. Ako Ban works with both the Chamber of Commerce and the Labor Federation, which are on opposite sides of BI72, BI73 and BI74, so those laws split her.
- **The catch:** only hired staff can react, and a player has one person per role for most of a run. A line written for one named person is rarely seen. So use named reactions for the pilot scenes, and consider a general rule for the rest: a law that moves someone's own organization by 3 moves their Loyalty by 1 or 2. That covers all 74 bills with no new writing, but it is a mechanic, so it is Cameron's call.
- **Size:** about 40 lines of code for the message, 8 to 12 bills of data, and 8 to 12 short scenes.

### Hosted events (3 and 4)

- **Where topics come from:** most of the 70 Topics are local or regional (snow removal, festivals, harbor dredging). The national material is in the 74 bills. So the tour can draw from Topics and the dinner from bills. That keeps the tour local and the dinner national by construction.
- **What is missing:** Topics have no tags, scope or solutions. The pilot (6 topics for each event, 3 solutions each) is 36 rows of writing plus new columns, and more than 150 lines of code, so it needs its own outline.
- **Hole 1, what "kept" means:** the paper says a promise is kept or broken when the bill is voted on. The player controls their own vote, not the result. I suggest it is kept by **how the player votes**.
- **Hole 2, bills that never come up:** a bill is voted on only if the player plays its level. Without a deadline the promise can hang forever. I suggest only bills on offer now, and a deadline of about four weeks. Being absent or abstaining breaks it.
- **The tour:** local topics have no bill, so tour promises stay as they are (an hour of work within 48 hours).

### Cards from promises (5)

The deck has a fixed size and the player picks it. A single-use card has to enter and leave without breaking that. A dead card would simply be left out unless the game forces it in. It also needs six pictures while 20 opponents still have none. If promises prove popular, a cheaper reward is a small starting bonus in the next room with that organization.

### Momentum (6)

Their fourth pre-check, measured: 12 bot runs of about 20 weeks (four protagonists, seven ways of playing, Standard pressure, 252 weeks in all).

| Meter | High mark | Runs that ever reached it | Weeks spent there | Best score in a typical run |
|---|---|---|---|---|
| Constituency support | 80 | 6 of 12 | 24% | 78 |
| Reputation | 80 | **0 of 12** | 0% | 34 |
| Party support | above 75 | 3 of 12 | 6% | 65 |
| Funds | 950,000円 | **0 of 12** | 0% | 53,000円 |
| National Awareness | 65 | 10 of 12 | 39% | 99 |
| District Awareness | 65 | 1 of 12 | 3% | 34 |

- **A Reputation perk at 80 would never fire**, and neither does the press-room bonus already there. A Funds rule at 950,000円 would never fire either. Their skeptical reviewer was right to ask for this check.
- **Constituency support is the only sensible first meter:** it is reached about half the time and has no reward today.
- A bot is not a person. It plays cards well but handles visitors and money plainly, so read these as "rare" and "common", not as exact shares.
- If Cameron wants Reputation to feel rewarding, the real question is why it stays so low, or whether its mark should be nearer 50.

### Prepared (8)

Of the 74 Library documents tied to a law, 73 appear when the bill **passes** and one when it fails. None can be read before the vote. The Library's reference desk (2 hours, a full reading of one room's suits) already is the "study first" choice.

### Scout the room (10)

Rhetoric tips (heard in the Cafeteria and Gardens) name a room's favored suit, and the reference desk shows all six. Nothing to build.

## Found on the way

The awareness bonuses their plan leans on have fallen behind the content. **District Awareness at 65 is meant to start Town Halls +5, but only 16 of the 81 Town Hall rooms in play are on its list. National Awareness at 65 covers 35 of 87 press, TV and radio rooms.** Rooms added since are missing. It is a data fix, but it makes those rooms easier, so it waits for Cameron.

## Suggested order

| Step | Work | Size |
|---|---|---|
| A | Bring the awareness room lists up to date | Small, data only |
| B | Laws and staff: 8 bills, the message, 8 short scenes | Small |
| C | Hosted events: topic and solution hands, pilot of 6 topics each | Medium, outline first |
| D | Dinner promises about how you will vote | Medium, outline first |
| E | One chain that follows a broken promise | Small |
| F | One perk for high Constituency support | Small |

## Decisions for Cameron

| # | Question | I suggest |
|---|---|---|
| 1 | Do B first, and on which bills? | Yes: BI71 to BI74 plus four high-interest bills you choose |
| 2 | Staff reactions: named people only, or a general rule for every bill as well? | Named scenes for the pilot, then the general rule |
| 3 | Is a dinner promise kept by your vote, or by the bill's result? | Your vote |
| 4 | May a promise name a bill that is not on offer yet? | No |
| 5 | Promise Kept cards? | Hold until D has been played |
| 6 | Update the awareness room lists? | Yes |
| 7 | Should Reputation be easier to raise, or its high mark lower? | Look at it separately; do not add a perk yet |

## Cameron's answers (2026-12-24)

| # | Answer |
|---|---|
| 1, 2 | A general rule for every bill, at the lean and at the vote, sized by the Staff tab (built the same day) |
| 3 | Kept by the player's own vote. Never reaching the vote is an abstention, and an abstention breaks it |
| 5 | Held; his card design is in `PROMISES_AND_LAW_RECORDS_OUTLINE_2026-12-24.md` |
| 6 | Yes, and by room type so it never falls behind again (built the same day) |
| 7 | Deferred |

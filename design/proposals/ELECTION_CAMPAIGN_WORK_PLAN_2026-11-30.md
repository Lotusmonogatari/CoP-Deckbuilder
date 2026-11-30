# Election and campaign: work plan and list of needs

2026-11-30 · written by Claude · a draft for Cameron. Based on the code and data as they stand on `main` (07ebacf) and on Cameron's decided direction in `ElectionOutcome.gd` and `GAME_SYSTEMS.md` (P20 phase D). Nothing here is decided canon.

## 1. Summary

| Question | Answer |
|---|---|
| Goal state (Cameron's direction) | The campaign decides the player's seat. A Single-Member District seat can be **lost on low campaign strength: a game over**. The Candidate Selection Committee's safety net falls back to a **list seat**. Election results **feed the party's and the player's own success through thresholds**, the way bill influence does. |
| What is built | The whole run-up: three election cycles, the Campaign Office (actions, staff, van, fund, capital), Campaign Moment! scenes, polls, the Candidate Selection card, phase banners, two campaign skins, the end of the run for Not Selected and for stepping aside. |
| What is missing | **Election Day itself.** For a selected player `ElectionOutcome` only says "seated". Nothing a campaign earns changes the next term, the parliament or the player's standing. There is no election-night experience and no ending that reads as a win or a loss. |
| Biggest unknowns | (1) How seats are won (101 seats: how many Single-Member and how many list; two protagonists stand on the list). (2) How the other parties' seats move. (3) Whether new seat totals change the Floor Votes (every bill's party votes are written by hand). (4) How long a run is meant to be: the first Election Day is **164 weeks** after the game opens, the second **320**, the third **477**. |
| Biggest risks | The campaign content runs out long before the election (see section 3). The steady player is turned down at selection (measured: strength 32, score 37, Not Selected). The bot does not know the campaign, so nothing has been measured past the scripted runs. |
| Recommendation | Do the measurement and the decisions first (phases 0 and 1, no new mechanics), then build Election Day (phases 2 and 3), then the consequences (phase 4), with the content (phase 5) written alongside. About 6 phases, each ending in a full gate. |

## 2. What is built, and what it leaves open

| Area | Built (source) | Open |
|---|---|---|
| Cycles | EC01 21.12.12, EC02 24.12.08, EC03 27.12.12 (the player steps aside; the run ends). Banners, Campaign Open and Election Day dates; phases Building, Announcement, Mustering, Campaign, Election Day. | How the three cycles differ (stakes, rivals, wording) beyond dates. |
| Campaign Office | Opens on 18.11.01 through DS11. Actions (fundraising, letters, mailings, van speech), six campaign staff, the van, the campaign fund, campaign capital, two actions a week. | Nothing earned here carries past Election Day. |
| Election Strength | A slow 0 to 100 score from eight inputs (awareness 15+15, Constituency support 15, organizations 15, war chest 10, campaign capital 10, legislative record 10, party backing 10); +2.5 a week up, -1.5 down, faster in mustering. | Only the selection card and the polls read it. |
| Party alignment | From the bills the player voted on against the party's position. | Same. |
| Selection | Score = strength 50%, alignment 25%, influence 25%. Under 40 Not Selected (game over on Election Day), 40 to 59 list, 60 to 74 Single-Member District, 75 and over district with the list as a safety net. | **The thresholds are not confirmed.** Measured: a steady player scores 37 (Not Selected); a strong player 61; the 75 line needs strength near 95. |
| Polls | A card every 4 weeks, then every 2; a margin that narrows to 2; the true strength is always inside the range; the outlets rotate. | Nothing the poll says changes what Election Day does. |
| Campaign Moment! | 14 draft scenes (DS11 to DS24), `Campaign` events, a weekly draw (1 a week building, 2 late). | **Only 3 scenes repeat** (DS22 to DS24, cooldown 3 to 4 weeks). DS12, DS15 and DS19 are single chains. Over 164 weeks the pool is spent in the first months. |
| Skins and banners | Samurai and Gladiator skins on the campaign screens; four phase banners. | Banner wording for the cycle the player does not run in; "The Prime Minister speaks" kicker awaits your canon confirmation. |
| Election Day | A stub: every selected player is seated; `election_results` records it. A card for Not Selected and for stepping aside, then Goodbye (the same close as Resign). | **Everything in the goal state.** |
| Segments, credibility, Political Capital | Computed from standing and suit plays; credibility is spent on answers; PC decays. | Segments are not yet an election input. |

## 3. Gaps against the goal state

| # | Gap | Why it matters |
|---|---|---|
| G1 | No election result model | A selected player is always seated, so the campaign cannot be lost after selection. |
| G2 | No party result model | The six parties hold 101 seats (19, 14, 27, 5, 25, 11) forever. Floor Votes use hand-written party votes per bill, so a new seat total does nothing today. |
| G3 | No consequence for the player | Being seated changes nothing: no term benefit, no standing, no new term reset (capital, fund, staff, strength). |
| G4 | No election night and no ending | Election Day is a banner and a quiet settle. The run ends by reusing Resign's card. |
| G5 | Campaign content runs dry | 6 random scenes and 3 that repeat for roughly 160 weeks per term. |
| G6 | Pacing is unmeasured | The bot cannot play campaign actions, so strength at Campaign Open, the selection spread and the year-by-year economy are known only from two scripted runs. 164 weeks to the first election is also a very long run for a mobile game. |
| G7 | Two protagonists are list candidates | PC03 and PC04 stand in a Proportional Block, PC01 and PC02 in a Single-Member District, but selection treats all four alike. |
| G8 | Thresholds and weights are provisional | Not Selected is a game over, so they must be yours. |

## 4. Needs from Cameron (decisions and canon)

| # | Decision | My suggestion |
|---|---|---|
| D1 | **Selection thresholds and weights** (now 40 / 60 / 75; 50-25-25). A steady player is turned down. | Keep 40 for the list line only if you want steady play to risk a game over; otherwise lower the strength weight so Party support and alignment carry more, and lower the safety net from 75 to about 70. |
| D2 | **The electoral system, in canon**: how many of the 101 seats are Single-Member and how many list; does a party's list share follow its national vote; how does a Proportional Block protagonist's list rank work. | Needed before any seat math. I will not guess. |
| D3 | **How the player's own result is decided**: a fixed line on strength, or a seeded draw around the poll range (the final poll's margin is 2). A lost district seat is a game over; does a list seat survive a bad night? | A fixed line plus the poll margin as a seeded draw: close races feel real and a reload does not change them. |
| D4 | **How the other parties' seats move** | A seeded swing set by the player's campaign and a national mood (National awareness, bills passed). Small, so Floor Votes stay readable. |
| D5 | **Do new seat totals change Floor Votes?** Each bill's party votes are hand-written. | Scale each party's authored votes by its seat share against its starting share, rounded, so the bills still read as written. |
| D6 | **Government and the Prime Minister**: does the government change after an election; is "The Prime Minister speaks" correct canon. | Keep the government fixed unless you want coalition changes (a large system). |
| D7 | **What personal success gives**: Reputation, Constituency support, Funds, Political Capital, a committee seat or a party post. | A small bundle by margin of victory, so a landslide and a squeaker differ. |
| D8 | **The goal state of a run.** There is no win screen today. Is EC03 the end, with an epilogue and a final summary, or does the player keep playing after stepping aside? | EC03 ends the run with an epilogue card (seats held, laws carried, standing) in place of Resign's Goodbye. |
| D9 | **Run length.** 164, 320 and 477 weeks. | Decide whether time compresses (shorter terms) or the run stops at the first election. This changes the content volume needed by a factor of three. |
| D10 | **Rival candidates**: named opponents from the data in the player's district, or unnamed. | Unnamed placeholders first, named from the data later. |
| D11 | **The Candidate Selection Committee**: a named chair, or only the organization BO32. | Organization only until you name someone. |
| D12 | **Cycle differences**: stakes and wording of EC02 against EC01; what the banner says in EC03. | EC02 is the same flow with higher stakes; EC03 wording is yours. |

## 5. Work plan

Each phase ends with `tools/verify.sh` printing "All checks passed" and a short report. "Lines" are estimates of new code; anything over about 150 lines gets an outline and your "go" first.

| Phase | Name | Deliverables | Needs | Lines | Checkpoint |
|---|---|---|---|---|---|
| **0** | Decisions | Your answers to D1 to D12 (or my defaults); canon notes recorded in `GAME_SYSTEMS.md` | D1 to D12 | 0 | A signed-off model on one page |
| **1** | Measure | The bot plays campaign actions; runs for the four protagonists to Campaign Open; the selection spread, strength curve and economy year by year; the one-year scripted run the P21 plan still owes | D1, D9 | ~250 (bot) | A report: does a steady player reach 40; how long is a term in real play |
| **2** | Election Day rules | `ElectionOutcome` becomes real: district result, list result, safety net, game over; party seat changes; Balance rows; pure rules and tests; Rules or workbook tabs for the thresholds | D2 to D4 | ~200 | Scripted runs for all four protagonists with known outcomes |
| **3** | Election night | The experience: a results sequence (poll against result, your district, the party's night), the cards for Seated (district or list), Lost seat (game over) and the safety net; a real ending screen for Not Selected, a lost seat, stepping aside and EC03; both skins; click tests | D8, D10, art, content | ~350 | Screenshots of every state in both skins |
| **4** | Consequences | New seat totals reach the Floor Votes; personal success bundle; the new term reset (capital, fund, staff rehire, strength, party standing); documentation; economy-map flows | D5 to D7 | ~250 | A scripted run through EC01 and EC02 that changes a vote tally |
| **5** | Content | More Campaign Moment! scenes, election-night lines, poll sentences, news and ticker lines, how-to pages, banner wording per cycle (written alongside phases 2 to 4) | D9, D12 | data only | Content audit: no scene repeats inside its cooldown over a full term |
| **6** | Polish and phone | Text sweep on the new screens at three sizes and shapes, the Campaign click tests, a real phone pass, balance after a playtest | Your playtest | small | Gate and your sign-off |

Order: 0, 1, then 2 to 4 in turn with 5 running alongside, 6 last. Phases 2 and 3 can swap if you want to see the night before the numbers.

## 6. Content needs

| Need | Count now | Needed | Note |
|---|---|---|---|
| Campaign Moment! scenes that repeat | 3 (DS22 to DS24) | 20 or more per term if the run keeps its length; fewer if D9 shortens it | Claude drafts, you rewrite; every scene needs genderless text, a speaker and `Needs` conditions |
| Election-night scenes and lines | 0 | One sequence per cycle (3), 4 outcome cards, party-night lines | Includes the cycle EC03 epilogue |
| Poll copy | the outlets (PR01 to PR03) and a trend sentence | A few sentences per phase and trend | Reuses the outlets of the Rumor! pool |
| Rival candidates | 0 | Placeholder lines per cycle | Names come from you (D10) |
| Ticker and notices for campaign and election weeks | a few | 20 to 30 lines | Each names an outlet |
| How To Play pages | HT39 to HT43 | Pages for polls, selection, Election Day, the new term | |
| Banner wording | 4 banners | EC02 and EC03 variants | The Prime Minister kicker needs your canon call |
| Campaign Staff biographies and role flavor | 6 staff | Yours to write | They are drafts |

## 7. Art and data needs

| Need | Detail |
|---|---|
| Pictures | Election-night backgrounds (a counting hall, the party headquarters, a District office at night), result-card art, the Candidate Selection Committee's room, scene pictures (`DEC_PLACE_CAPITOL` and `DEC_PLACE_DISTRICT` are still undrawn), pictures for the Decision! scenes' speakers who have none (OP27, OP29) |
| Workbook | An **Election Outcomes** tab (thresholds by selection outcome, rewards and penalties by margin), a **Party Seat Changes** tab or Balance rows (swing rules), Election Cycles columns for stakes and wording; Text rows for every card (all drafts) |
| Code | `ElectionOutcome` and a seat model in `scripts/rules/`; `GameState` settlement and new term reset; Floor Vote seat scaling; the election-night screens in `scripts/ui/` |
| Tests | One test file per rule; scripted runs to each Election Day for all four protagonists; a Floor Vote test that a seat change moves a tally; click tests for each card |

## 8. Risks

| Risk | Handling |
|---|---|
| A game over after 160 weeks of play is a harsh result | D1 and D3; the poll cards already warn the player; a clear "you are at risk" line on the Office before the end |
| Seat changes make bills unreadable | D5: scale authored votes, never rewrite them |
| The run is too long to reach the first election | D9 and phase 1 measure it before anything is built on it |
| New content is thin | Phase 5 starts with the repeating scenes |
| The list protagonists (PC03, PC04) get the wrong rules | D2 settles it before phase 2 |

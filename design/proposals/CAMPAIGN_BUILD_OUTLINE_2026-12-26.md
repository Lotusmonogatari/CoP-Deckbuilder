# The campaign and the street: build outline

2026-12-26 · written by Claude · **all six phases were built on 2026-12-26; how each works now is in `design/GAME_SYSTEMS.md`.** The text below is the outline as approved. Sources: the content team's five campaign proposals, the drive note (then called Hand It Out), the street games package, and Cameron's answers of 2026-12-26.

## Executive summary

| Phase | What the player gets | Size | Needs from Cameron first |
|---|---|---|---|
| 0. Test start and measurement | Nothing (a tool for us) | Done | |
| 1. The Count, with rivals | Rivals who rise and fall all through the term, and an Election Day that can be lost | Medium | The three questions below |
| 2. Hours, weather and Streetside Speech | A street game open all year, played with the player's own deck | Large | A look at the first screen |
| 3. Senkyokā Drive | Six areas to drive in each district, with a clock and honking | Large | The playable page "round two" |
| 4. Hitting the Pavement | The fast street game, open all year | Medium, after phase 3 | |
| 5. Last Call, and The Host Remembers | The bills to finish before the freeze; hosts who recall the player's laws | Medium | |
| 6. Pledges and the debate | Promises quoted back in a debate and judged three years later | Medium | |

Phase 2 does not wait for phase 1; either can go first.

## Rulings (Cameron, 2026-12-26)

| # | Question | Ruling |
|---|---|---|
| 1 | What warms an area before the drive exists? | The four Campaign Office actions, each aimed at one area |
| 2 | Arata Ran and Jyurou Nishihara, who hold proportional block seats | The committee can pick them for a single-member district too |
| 3 | Rivals | A bank of rivals who ebb and flow in strength, so the player has a measure to stand against, in proportional blocks as well |
| 4 | The safety net | Easier: a committee score of 70, was 75 (done) |
| 5 | Which street game? | Both, open all year. They do not wait for the campaign |
| 6 | Weekends | The drives vary in length, and a couple in each district are short enough for a weekend day |
| 7 | Areas and sites | In two workbook tabs of their own, outside the ordinary list of levels |
| 8 | Name | Hand It Out is now **Senkyokā Drive** |

The fourteen rulings of 2026-12-25 in the content team's document stand (losing the seat ends the run without the net, never money, the freeze at Campaign Open, and the rest).

## Measured: how strong is a player at the first Campaign Open?

Four simulated runs of 165 weeks (`tools/strategy_playtest.gd`, `PLAYTEST_CAMPAIGN=1`), one seed each, so a guide and not a precise answer. The simulated player wins 82 to 98% of rooms.

| Player | Strength | Committee score | Outcome |
|---|---|---|---|
| Kenshin Sako, never uses the Campaign Office | 58 | 61 | District |
| Arata Ran, uses it, leaves dues unpaid | 63 | 44 | List |
| Jyurou Nishihara, careless with gaffes, leaves dues unpaid | 58 | 42 | List |
| Kenshin Sako, uses it, pays the dues | 77 | 77 | District with the net |

- **Strength is settled after about a year** and moves only a few points in the two that follow. Rivals who move give those years a purpose.
- **Dues decide the committee more than strength does:** the two on the list had Party support 0 and a committee standing of 3.
- **The strongest rival should usually sit around 60 to 70.** A fixed line of 55 would seat a player of 63 or 77 who does nothing.
- **Money is too small for its prices.** A fundraising call brings 40,000 yen; the players raised 1.2 to 2.2 million in three years. The fund's 10 points of strength need 25 million, and the van costs 500,000. Campaign Moment! scenes took most of what the best player raised.

| Suggested number (Cameron's to decide) | Now | Suggested |
|---|---|---|
| Campaign fund for the full 10 points (Election War Chest Target) | 2,500,000 (was 25,000,000) | Done |
| The van (Campaign Van Tier 0 Cost) | 200,000 (was 500,000) | Done |
| The two upgrades | 1,500,000 and 3,000,000 | Decide when the drive can be played |

## Phase 1: The Count, with rivals

**The rival bank.** A new tab, Rivals: name, party, the protagonist whose district or block they contest, and three numbers (lowest, usual and highest strength).

| Part | Draft rule |
|---|---|
| Size | Five rivals for each protagonist, 20 in all, from the other parties |
| Ebb and flow | Each week a rival's strength moves up to 2 points, pulled gently back toward their usual strength. Seeded by the run, so a reload changes nothing |
| Pushes | A law the rival's party fought and lost costs them 1; one it won gives 1. During mustering the moves are up to 3 |
| Where it shows | The Reputation page and the Campaign Office: the player and the five rivals in order, with an arrow for this week's move. Polls name the closest rival |

**Election Day** then measures the player against people instead of a fixed line:

| Standing for | Seated when |
|---|---|
| The district | Campaign strength + Momentum is at least the strongest rival's |
| The district with the safety net | The same; otherwise the block's list, below |
| The list | The player finishes in the top three of the six |

This replaces the fixed lines of 55 and 40 in the content team's draft. The forecast shows the order every day, with no hidden roll.

**Momentum** (−15 to +15) comes from the six areas: Cold −1, Cool 0, Warm +1, Hot +2. The debate adds up to 3 when phase 6 arrives. Until the drive exists, each Campaign Office action taken during the campaign warms the area the player chooses:

| Action | Area Warmth (draft) |
|---|---|
| Fundraising calls | +2 |
| Outreach letters | +6 |
| Mailings | +8 |
| Van speech | +12 |

An area starts at 25, and the areas not visited cool by 1 a day. Phases 2 to 4 add their own, larger, amounts.

**Count night:** the six areas report one at a time, each with its reason, then the result. A lost seat without the net ends the run, as Not Selected does today.

**Build:** two pure rule files (rivals, the count), about 25 Text rows, the Rivals and Areas tabs, a panel for the standings, the count screen, and tests. About 500 lines.

## Phase 2: hours, weather and Streetside Speech

- Four times of day, weather by season and hour, and shelter, as the package drafts them. The run and the date fix the weather.
- The street question is answered with a card from the player's deck; the crowd steps closer or back. Arrows show who would move.
- **Open all year** from the day the Campaign Office opens. Between elections an outing gives awareness, standing and suit practice, and stores 1 Area Warmth (at most 10 an area) for the next campaign.
- **During the campaign it is the day's speech**, at 1 or 2 hours. The heckler fight and its 12 cards are not built.
- **To fix while building:** pleasing the asker and pleasing the crowd pay about the same in the team's own test. Suggested: the crowd's moves pay a little more late in the speech, and the asker's answer more early.

## Phase 3: Senkyokā Drive

| Areas in each district | Hours | Sites in a drive | Van needed |
|---|---|---|---|
| Two short | 1 | 2 | Any |
| Two medium | 2 | 4 | Any |
| Two long | 3 | 6 | Tier 1 or 2 |

- Each area keeps the team's six sites. A short drive visits two of them, the ones not seen for longest, so a second visit is a new street.
- A weekend day has 4 hours, so a short drive and a speech both fit.
- One drive and one stand a day during the campaign; one stand a day, and no drives, the rest of the year.
- The countdown and the honking follow the drive note. A setting in Administration doubles the countdown.
- The draft areas, sites and people were checked against the workbook of 2026-12-26: every ID is free and every person, gift and site matches.

## Phases 4 to 6

- **Hitting the Pavement** reuses the drive's box and people, and phase 2's hours and weather.
- **Last Call** first shows the list; the freeze arrives with it once phases 2 and 3 give the campaign something to do.
- **The Host Remembers** is offered every few months from 2019. Halls stay 10 turns.
- **Favors** are already spent in the game, to answer accusations, so a favor used on the road is one fewer there.

## Answered (Cameron, 2026-12-26)

| # | Question | Answer |
|---|---|---|
| 1 | Who are the 20 rivals? | He named the parties; Claude drafts the names |
| 2 | Do the seat rules above replace 55 and 40? | Yes |
| 3 | How long is a drive? | Half an hour a site, rounded up: 2, 4 or 6 sites for 1, 2 or 3 hours |
| 4 | The van's tier | Which drives it can do, and how much it carries |
| 5 | Small and defunct parties | Usually 30 to 40, rarely as high as 55 |
| 6 | Pledges | The party names one, the player picks up to two from bills not yet passed |
| 7 | The freeze | Levels built around a bill close; the rest stay open |
| 8 | The debate | Against the strongest rival that day; a clear win costs that rival strength |
| 9 | Arrows in Streetside Speech | For groups the staff know or the player has met; a question mark for the others |

## Art

| Phase | Needed |
|---|---|
| 1 | 20 rival portraits, at leisure. A colored party card stands in |
| 2 | One crate seen from behind, optional; Hand Warmers icon |
| 3 | Three item icons and two cars. Site landmarks are drawn in code |

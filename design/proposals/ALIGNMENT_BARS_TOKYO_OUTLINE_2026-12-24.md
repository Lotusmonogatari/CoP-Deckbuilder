# Alignment bars and the Tokyo trips: build outline (steps 1 to 3)

**Status: waiting for Cameron's "go". Nothing here is built.** Sources: Cameron's spec, mock-up and content package of 2026-12-24, and his four rulings the same day.

## Summary

| Question | Answer |
|---|---|
| What the player gets | An International page with the Japan–Yezo bar, flights to Tokyo with four places to visit, the freshman trip for everyone, and the committee trip for Haru |
| New code | About 1,250 lines, plus about 450 lines of tests, in three parts that each work on their own |
| Workbook | Seven new tabs, a few new columns, and the first part of the content package |
| Not in this build | The other three committee trips, the two extremes with their bills, and the other five countries |
| Needs approval | The new tabs and columns, the size of the code, and the three choices in section 6 |

## 1. Cameron's rulings (2026-12-24)

| Subject | Ruling | How it is built |
|---|---|---|
| Extremes | Drift can carry the bar to an extreme, but only passing the bill turns the unlock on | Reaching an extreme offers the topic and the bill. The drift freeze and the weekly 15,000円 start when the bill passes. (Step 5, later.) |
| Party payment | Only after the first visit | A country pays nothing until the player has landed there once |
| International moments | Once every three weeks | One moment every third week, drawn from the run's seed so the same run repeats |
| Trip length | 4 hours each way | 8 hours for the round trip |
| Delegation dates | About two weeks later | Freshman: 18.11.05 becomes Monday 18.11.19. Committee: 19.02.06 becomes Monday 19.02.18 |

**Why Monday 19.02.18 and not Wednesday 19.02.20:** a Wednesday leaves 24 work hours. The trip needs 23 to 25, so one protagonist could not finish it.

| Trip | Flights | Rooms | Total of the 40-hour week |
|---|---|---|---|
| Freshman (everyone) | 8 | 14 | 22 |
| Committee: Kenshin / Haru / Arata / Jyurou | 8 | 15 / 16 / 15 / 17 | 23 / 24 / 23 / 25 |

## 2. Part 1: the bar and the International page

| Piece | What it does | Where | Lines, about |
|---|---|---|---|
| Bar rules | Bands, weekly drift, limits, who is in range, who is paid | `scripts/rules/AlignmentBars.gd` (pure) | 130 |
| The run's side | Holds each bar and its history, moves it, pays at the week's end, saves | `scripts/run/RunBars.gd` | 170 |
| Week's end | Pays on the value the player saw all week, then drifts, then plays a moment if one is due | `GameState.go_home` | 20 |
| Topic side | A room won for Support raises the bar, one won for Oppose lowers it, by the workbook's numbers | the level reward step | 40 |
| International page | The overview and the Japan detail page from the mock-up, in all three looks | `InternationalModel.gd`, `InternationalView.gd` | 330 |
| News | Moments appear on the Office ticker and as overheard lines | new condition `moment` | 30 |
| Exporter | The seven tabs, the Bar Effects columns, and checks for gaps and overlaps between bands | `tools/export_data.py` | 160 |

**Where the page opens.** Reputation already has six tabs, so a seventh would be cramped. The page opens from a button on Reputation's Overview tab, and from the station when the player holds a ticket.

**Differences from the mock-up**

- The five other countries are left off until they have content. A "Plan trip" button that can never be pressed would only frustrate.
- The Extremes box waits for step 5, for the same reason.
- "Plan trip" states the price, the 8 hours and what the trip can change before the player agrees.

## 3. Part 2: traveling to Tokyo

The game knows two places, the Capitol and the District, and treats "travel" as crossing to the other one. An unknown place reads as "Either", so Tokyo's levels would open in Sapporo. Tokyo becomes a proper third place.

| Piece | What it does | Lines, about |
|---|---|---|
| A place abroad | Tokyo as a location. "Either" goes on meaning Capitol or District, so home events, visitors and levels do not appear in Tokyo | 90 |
| The trip | Uses a ticket, charges the hours, lands in Tokyo, comes home | 110 |
| Tokyo screen | The Step out map with the four Tokyo places, each listing its own levels | 130 |
| Gift hall | Buys the eight gifts, which staff then like or dislike as they do any gift | 60 |
| Exporter and checks | Region columns, "Tokyo" as a Location, several levels unlocked by one choice | 60 |

**Rules of a trip**

- A trip leaves from the Capitol only, during the work week, and only with 8 hours left. Otherwise the button says why.
- All 8 hours are charged on boarding, so the flight home is always free and nobody is stranded. Charging each way separately would let a player skip the return cost by waiting for the week's end.
- The week's end brings the player home, as does a scene they must attend.
- One ticket is one round trip.

## 4. Part 3: content

| Content | Rows |
|---|---|
| Topics and levels | TP71 to TP73 and TP77 to TP79; LV218 to LV220 and LV224 to LV226 |
| Rooms | Ten of the package's rooms and the existing colleague room (ST261), with their cues, questions, transitions and cast |
| Places | The four Tokyo sites with activities, lines and milestones; Ayane Kirihara |
| News | The 40 moments, with their ticker and overheard lines |
| Tickets | The Tokyo ticket and the eight gifts |

**Corrected on the way in**

| Issue | Fix |
|---|---|
| IDs already used in 13 tabs | Renumbered; the links inside the package follow |
| No party positions on the topics | Drafted from Party Values and shown to Cameron |
| Ally lines not marked by side | Marked Ally For or Ally Against, with counterparts written |
| "The state" and "tonnes" | "The national government" and "tons" |
| The committee event unlocks all 12 levels | Only Haru's three for now. **The other protagonists do not get the committee event until step 4** |

## 5. Balance

One year, with the rulings above, 6,000 simulated runs a row:

| Trips | Reaches Friction | Reaches Conformity | Ends the year in Stasis or Coordination |
|---|---|---|---|
| None | 30% | 4% | 68% |
| Both, for closer ties | 1% | 66% | 23% |
| Both, against | 97% | 0% | 21% |

- Friction stays far easier to reach than Conformity. The unlock now needs a passed bill, so this matters less. The bands are data and can be changed after play.
- A run lasts about nine years. Over that time drift slowly washes out the effect of two early trips, so later trips have a purpose.

## 6. Choices for Cameron

| # | Question | Recommendation |
|---|---|---|
| 1 | Do organizations also wait for the first visit before their weekly +1? | Yes, the same rule for everyone |
| 2 | Does the bar move before the first visit? | No. It rests at 50 until the player lands, so nobody arrives to a value they never saw change |
| 3 | If the player declines the freshman seat, can they go later? | Yes, with a bought ticket: the three freshman levels open on the first landing |

Canon still to approve, before Part 3 goes in: Ayane Kirihara; the invented features and figures in the topics; and moment MO031, a speech in Tokyo about the northern islands.

## 7. Order of work and checks

| Step | Ends with |
|---|---|
| 1. Tabs, exporter, bar rules, week's end | Unit tests: bands, drift, payment only after a visit, a moment every third week, saving and loading |
| 2. International page | A click test and screenshots in the three looks for Cameron |
| 3. Tokyo as a place, tickets, trips | Tests that home content never appears in Tokyo, and that a player can always get home |
| 4. Tokyo screen and gift hall | A click test of a whole trip, and screenshots |
| 5. Freshman trip, then Haru's | Content tests, voice audit, and a played-through trip |

Each step is its own commit on the branch. Art is not needed to start: missing backgrounds and the portrait show labelled placeholders. Because this touches travel, saving and the week's end, a full gate is recommended before the merge; Cameron will be asked first.

# Harder late levels: outline for approval (2026-12-24)

**Status: built 2026-12-24** with Cameron's additions: the numbers live in Opponents-tab columns, as ranges, and attacks, gains and guards come up at rates of 3, 2 and 1.5. See `design/CHANGELOG.md` for the measured result; the text below is the outline as approved. Cameron asked for this outline after `design/review/ROOM_DIFFICULTY_2026-12-24.md`.

## In short

| Point | Detail |
|---|---|
| **The problem** | Levels have a Tier (0, 1, 2). Tier 2 levels cost more and pay more, but are hardly harder: the opening deck wins 70% of their fights, against 73% in Tier 0. |
| **The idea** | In higher-tier levels, opponents make stronger moves. Their Attack and Gain go up by **2 in Tier 1** and **4 in Tier 2**. |
| **Early game** | Tier 0 (55 levels) does not change at all. |
| **Left alone** | TV debates (Cameron, 2026-12-24), LV128 (it is Tier 0), the Amendment Debates (Tier 0), whip fights, the forced crisis levels, member fights. |
| **Half strength** | Party caucuses and press conferences get half (+1 and +2): they are already tight, and full strength makes them a wall. |

## Expected results

Average fights won out of 100 over eleven kinds of room, using a deck chosen for the room, no items, backings or staff.

| Extra cards owned | Roughly when | Today | Tier 1 | Tier 2 |
|---|---|---|---|---|
| None | Start of a run | 79 | 68 | 53 |
| 4 | About level 20 to 30 | 90 | 85 | 71 |
| 8 | About level 40 to 60 | 95 | 89 | 82 |
| 16 | Late | 98 | not worked out | 91 |
| Every card | Rarely reached | 100 | not worked out | 98 |

"Roughly when" comes from four bot runs of 80 levels. The Tier 1 press conference figures are estimated between two measured settings; everything else was measured, 100 fights per figure.

## By room, with eight extra cards

| Room | Today | Tier 1 | Tier 2 |
|---|---|---|---|
| Floor Debate | 95 | 88 | 83 |
| Town Hall | 97 | 91 | 83 |
| Party Caucus (half) | 72 | 61 | 52 |
| Press Conference (half) | 98 | about 90 | 81 |
| Committee, Construction | 92 | 88 | 69 |
| Committee, Finance | 95 | 89 | 80 |
| Committee, Environment | 100 | 100 | 94 |
| Committee, Foreign Affairs | 100 | 96 | 91 |
| Media Ambush | 98 | 85 | 80 |
| Lobbyist | 98 | 98 | 98 |
| Policy Study | 98 | 96 | 89 |

## Why this and not a lower start

| Option tried | What happened |
|---|---|
| **Stronger opponent moves** | Spread evenly over the rooms, and the player sees it: the opponent's next move already shows its size. **Recommended.** |
| Player starts 10 lower | Harder overall, but uneven: caucuses fall to 27 with eight new cards and TV debates to 25. |
| Opponent starts 10 higher | Little effect on floor debates and town halls; mostly hits caucuses and press conferences. |
| Two turns fewer | Similar strength, but takes away play instead of adding opposition. |
| Higher threshold | Changes numbers that carry meaning, such as 51 of 101 seats. |

## What the player is told

| Where | What |
|---|---|
| Level briefing | One line before the level is started, for example: "Seasoned opponents: their Attack and Gain are 2 higher here." (draft wording) |
| In the room | The opponent's next move shows its real size, as today. |

## What would be built

| Piece | Size |
|---|---|
| Three Balance rows: Tier 1 push (2), Tier 2 push (4), share for caucuses and press conferences (50%) | Workbook |
| One Text row for the briefing line | Workbook, a draft |
| A small rule that adds the push to an opponent's moves, used when a level's rooms are set up | About 50 lines |
| The briefing line | About 15 lines |
| Tests: Tier 0 unchanged, each tier's push, half rooms, exempt rooms, the briefing line | About 60 lines |

No new column, no new card, no change to pay. Setting the Balance rows to 0 switches it off.

## Limits to know

- **A very large collection still wins most fights.** At sixteen extra cards Tier 2 is back to 91. The bot picks the best 15 cards for every room, which few people do, so real players should find it harder than these figures.
- Pay is not raised. Tier 1 and Tier 2 already pay a completion bonus of 10% and 25%.
- Political Pressure "Harder" adds to this. The two together have not been measured; that is part of the build's checks.

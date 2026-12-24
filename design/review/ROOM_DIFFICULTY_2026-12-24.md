# How hard is each room? (2026-12-24)

Measured by the playtest bot with `tools/room_trial.gd`. Nothing in the game was changed. The bot is a plain player: read the gaps between rooms, not the exact percentages.

## In short

| Finding | Evidence |
|---|---|
| **The start of the game is well pitched** | With the dealt opening deck the bot wins 72% of fights on average, across 579 rooms. |
| **The challenge is gone after about eight more cards** | With eight extra cards and a deck chosen for the room, seven of the nine rooms below are won 90% of the time or more. With every card, the average over all rooms is 98%. |
| **Six TV debates punish the player for following the room** | They are lost on the first or second turn. See below. |
| **LV128 (Budō Education Act) is the hardest level** | Its media ambush was never won with an opening deck, its caucus 1 time in 10. |

## Where the challenge goes

Fights won out of 100, PC02, no items, backings or staff. "Best pick" means the 15 cards were chosen for that room.

| Room | Dealt deck | Best pick, no new cards | +4 cards | +8 | +12 | +24 | Every card |
|---|---|---|---|---|---|---|---|
| Town Hall (ST05) | 67 | 77 | 92 | 97 | 99 | 100 | 100 |
| Floor Debate (ST02) | 65 | 73 | 84 | 95 | 98 | 99 | 100 |
| Party Caucus (ST03) | 45 | 60 | 64 | 72 | 77 | 77 | 99 |
| Press Conference (ST04) | 73 | 79 | 91 | 98 | 98 | 100 | 100 |
| Committee, Construction (ST15) | 72 | 71 | 84 | 92 | 98 | 100 | 100 |
| Committee, Finance (ST16) | 52 | 62 | 86 | 95 | 99 | 100 | 100 |
| TV Debate (ST06) | 53 | 67 | 80 | 79 | 87 | 91 | 91 |
| Media Ambush (ST19) | 75 | 84 | 96 | 98 | 99 | 100 | 100 |
| Amendment Debate (ST681) | 45 | 59 | 64 | 90 | 92 | 97 | 100 |

A run gets there slowly: in four bot runs, eight extra cards came around the 40th to 60th level. Higher-tier levels are hardly harder than the first ones: the dealt deck wins 73% of fights in Tier 0, 73% in Tier 1 and 70% in Tier 2.

## Cameron's answers (2026-12-24)

| Question | Answer |
|---|---|
| Later game too easy | Outline harder late levels: `design/proposals/HARDER_LATE_LEVELS_2026-12-24.md` |
| TV debates in LV65, LV75, LV80 | Leave them |
| LV128 | Intended, leave it |

## By kind of room

Every room in a level that can still be played, 40 fights each, PC02.

| Kind | Rooms | Dealt deck: average | Easiest to hardest | Every card: average |
|---|---|---|---|---|
| Town Hall | 81 | 62% | 75 to 48 | 100% |
| Floor Debate | 75 | 64% | 85 to 45 | 100% |
| Committee | 72 | 79% | 100 to 22 | 99% |
| Press Conference | 58 | 61% | 72 to 5 | 98% |
| Party Caucus | 56 | 50% | 85 to 10 | 94% |
| Lobbyist | 54 | 94% | 100 to 80 | 100% |
| Hearing | 48 | 75% | 98 to 45 | 100% |
| Policy Study | 34 | 94% | 100 to 88 | 96% |
| TV Debate | 25 | 50% | 72 to 10 | 80% |
| Media Ambush | 13 | 69% | 82 to 0 | 94% |
| Amendment Debate | 4 | 49% | 58 to 42 | 100% |

The other 59 rooms (55 study sessions, 4 whip fights) are nearly always won. ST261 and ST393 are left out of the averages: they need a member visit first and cannot be tried alone.

## Rooms worth a look

| Room | Level | Dealt deck | Every card | Why |
|---|---|---|---|---|
| ST91 TV Debate on Surveillance Cameras | LV80 | 10% | 0% | Favors Data Driven |
| ST73 TV Debate on China Trade | LV75 | 25% | 13% | Favors Data Driven |
| ST41 TV Debate on Digital Identity Cards | LV65 | 25% | 23% | Favors Data Driven |
| ST44, ST84, ST98 (TV debates) | LV66, LV78, LV82 | 25 to 30% | 63 to 65% | Favor Earnest or Emotional |
| ST364 Media Ambush on the Budō Education Act | LV128 | 0% | 18% | Two opponents where other ambushes have one |
| ST369 Party Caucus on the Budō Education Act | LV128 | 10% | 73% | Needs 60 in 8 turns; other caucuses need 49 in 10 |
| ST46 Press Conference on Donation Transparency | LV67 | 5% | 43% | Favors Data Driven |

**Why those TV debates are lost so early.** You start at 60, the line is 65, and it is checked at the end of the first turn. Most Data Driven cards lower the opponent's number and leave yours alone. A player who follows the room's favored suit is therefore under the line when the first turn ends. A person can still win by playing cards that raise their own number, and the "every card" bot does not think of that, so the 0% is the trap at its worst.

## How the measuring works, and a correction

| Point | Detail |
|---|---|
| **Same conditions** | Each room gets the same decks, opponents and dice. |
| **Not included** | Items, backings, staff, standing and the difficulty setting. Those mostly help the player, so real play with a grown collection is easier still. |
| **Correction** | The older "full kit" figures, and the "about 13% with a larger deck" quoted for the Amendment Debate on 2026-12-23, came from the bot picking its cards badly (risky cards, blind to the room). With a sensible deck a full collection wins the Amendment Debate about every time. The opening-deck figure (47%) stands. |
| **Run it again** | `ROOM_TRIAL_STAGES="ST05;ST02" ROOM_TRIAL_KITS="opening;plus8_fitted;fitted" ROOM_TRIAL_N=100 .tools/godot --headless --path . tools/room_trial.tscn` |

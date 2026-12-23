# Amendment Debate: build outline (approved and built 2026-12-23; `design/GAME_SYSTEMS.md` section 8 says how it works)

## Summary

| Question | Answer |
|---|---|
| What the player gets | Before a bill's floor debate, a staff member offers to table an amendment. Accept: an Amendment Debate is played. Win it: the floor debate is skipped and the chamber votes on the amended bill. Lose it: the floor debate and the original vote follow as today. |
| New code | About 350 lines, plus about 200 lines of tests |
| Workbook changes | Seven new optional columns, no new tab, one stage row per bill, about 8 Text rows, 3 Balance rows |
| Pilot | BI71 to BI74 (LV214 to LV217). A bill with the new columns blank plays exactly as today. |
| Needs your approval | The new columns (a schema change) and the size of the code |

## The player's path

| Step | What happens | Code it leans on |
|---|---|---|
| 1. The offer | On the transition into the floor debate: the amendment in one sentence, its hours, what losing costs, and two buttons, "Table an amendment" and "Go to the floor debate". | `StageTransitionScreen`; the hours refusal the Office already uses |
| 2. When it is not offered | No amendment written for the bill, too few hours left, or a lost whip fight has locked this bill's vote. If the player can see it, the button says why. | `RunScenes.vote_lock` |
| 3. Accept | The bill's Amendment Debate is inserted before the floor debate; hours are charged once. | `LevelRunner.insert_stage`, as the Town Hall does |
| 4. Win | The floor debate is marked skipped and the vote stage carries the amended positions. A banner on the vote screen says so. | `RunTrade.refresh_vote_stage` does the same swap after a lobbyist trade |
| 5. Lose | Standing falls with the organizations and parties that hold a position. The floor debate and the original vote follow. No second offer in that level. | the stage-reward standing calls |
| 6. After the vote | An amended bill that passes writes the same Law Effects as the original. | unchanged |

## Workbook columns (all optional; blank means no amendment)

| Tab | New columns | Why here |
|---|---|---|
| Floor Vote Bills | Amendment Text; Amendment Stage (an ST id) | One amendment per bill |
| Floor Vote Party Positions | Amended Yes, Amended No, Amended Abstain, Amended Disposition, Amended Cue Text | Each party's two positions sit side by side on one row, so they are easy to compare. I first planned a separate tab; this is simpler and cannot fall out of step. |

The exporter would check that an amended bill has all six parties filled in, that each party's amended votes add up to its seats, and that the stage exists.

## Code pieces

| Piece | File | Lines, about |
|---|---|---|
| Rules: is it offered, why not, the amended bill, the standing cost | `scripts/rules/Amendment.gd` (pure) | 90 |
| The run's side: accept, settle a win or a loss, what is saved | `scripts/run/RunAmendment.gd` | 100 |
| The offer on the transition screen | `StageTransitionScreen.gd` | 80 |
| The banner on the vote screen | `FloorVoteScreen.gd` | 25 |
| Export and checks | `tools/export_data.py` | 55 |
| Tests: rules, run, exporter, one real-click test | `tests/` | 200 |

## Order of work

1. Columns, exporter and checks. The BI71 to BI74 positions and cue lines you approved go in.
2. Rules and run side with tests, no screen yet.
3. The offer and the banner, with a click test and screenshots for you.
4. BI71's room content (cast, cues, questions, transitions), as drafts for you to read.
5. BI72 to BI74 once BI71 reads right.

Each step is one commit on the branch; nothing merges until you say so.

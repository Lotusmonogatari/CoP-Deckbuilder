# Evaluation: the amendment debate before a floor debate (draft for Cameron)

Written by Claude on 2026-12-23 from Cameron's sequence, his answers to the five decisions, and the code and data as they are on `main` (`dac9e9a1`). Nothing was built. The only thing run was a bot trial on a **temporary** edit of ST363's numbers (reverted; `data/stages.json` is unchanged).

## Verdict

**Worth building, but not with the numbers as written, and not as a second set of vote data.** The sequence fits the game: it reuses three things that exist (a conditional room, the Floor Vote, the whip lock). Two parts are real work: an in-level offer the player answers, and the win path that skips the floor debate. The proposed room is **far too hard** in the bot trial. The amended vote is cheaper and safer as a **rule** than as per-bill hand-set positions.

## Your sequence against the code (checked in the code, not assumed)

| Step | What exists | Gap |
|---|---|---|
| 1. Transition into the floor debate | Yes (`Show Transition`) | None |
| 2. Staff offers to table an amendment | **No in-level choice exists** except dedicated screens (Level Intro stance pick, Visit, Lobbyist Trade). `DecisionBlock` only draws a block; it has no buttons. Transitions carry lines, not choices. | A new small popup (accept or decline, with its cost shown first). Medium work. |
| 3. Declined: normal flow | Yes | None |
| 4. Accepted: amendment room | **Two precedents.** (a) Plays If: a stage that plays only when a condition holds (`PlaysIf`, `LevelRunner.skip_unplayed(lean, party_line)`); today it knows one word, `lean_against_party`, and the function only receives the lean and the party line. (b) Runtime insertion: `LevelRunner.insert_stage()` already puts a stage into a running level (Town Hall and Steering Committee do). | Either add words to Plays If and pass the new `amend_state` into `skip_unplayed`, or insert the room at the moment of acceptance. **Insertion is the smaller change**: no change to the Plays If vocabulary or the exporter list. |
| 5. Lost: floor debate, then the original vote | The whip fight already reaches the vote after a loss and locks it (`GameState.whip_locks`, `_record_whip_result`). | Mirror it: a lost amendment sets `amend_state = lost`. |
| 6. Won: skip the floor debate, vote on the amended bill | **Precedent exists for swapping vote data mid-level**: the lobbyist trade recomposes the bill and calls `refresh_vote_stage` (now `RunTrade`), and `DataDB.register_runtime_bill` registers a changed bill. Skipping a room is `Plays If` or removing the stage. | Decide what "amended" means (see below). The vote screen needs no new machinery if the amended bill is a runtime bill. |

## The numbers (bot trial, indicative only)

`tools/playtest_optimal.gd` sweep, 25 trials per row, protagonist PC01, run on ST363's room with the numbers changed. The room is a **shared pool of 101 seats**: yours, the opponent's and undecided always add up. Undecided seats cost 1 point each; once they are gone every further seat is bought off the opponent at a variable price (`BarModel`).

| Room (player start, opponent start, opponents) | Seats to win | Undecided | Wins of 25 (full card kit) | Starter kit |
|---|---|---|---|---|
| **Floor Debate today (25, 40, 2)** | +26 | 36 | 20, 7, 4, 18 (four repeats) | 25 of 25 once |
| **Your spec (10, 60, 3)** | +41 | 31 | **1** | **0** |
| (10, 60, 2) | +41 | 31 | 10 | 0 |
| (10, 55, 3) | +41 | 36 | 2 | 0 |
| (10, 50, 3) | +41 | 41 | 0 | 0 |
| (10, 45, 3) | +41 | 46 | 3 | 0 |
| (15, 55, 3) | +36 | 31 | 5 | 0 |
| (20, 45, 3) | +31 | 36 | 10 | not run |

**Reading it honestly:** the same setting swung from 4 to 20 wins across four repeats, so the bot is noisy and small gaps mean nothing. The large gap does: your spec won 1 of 25 against a floor debate that wins between 4 and 20, and **no starter-kit bot won any hard variant**. Why it is hard: the player must take every one of the 31 undecided seats and then 10 more off an opponent who already holds 60 (above the 51 line), against three opponents.

Other number notes:
- **"Shorter":** a bill's floor debate (ST363) already has Time Units 2 and 10 turns. An amendment room at 2 hours and 10 turns is not shorter. Use 1 hour, or fewer turns.
- **Three opponents** need `Sequence Mode = continuous`, and the bar is rebuilt as each new debater rises. I have not confirmed it carries the running seat count across debaters; test before trusting any numbers.
- The seat meter would show the opponent already past the 51 line. The game allows it (`opponent_can_win_by_threshold` is false), but check that the meter reads clearly.

## Your answers to the five decisions, assessed

| # | Your answer | Assessment |
|---|---|---|
| 1 | Winning does not pass the bill: Tier 2 needs 2 whipped or convinced votes plus the player, Tier 1 needs 1 plus the player, Tier 0 needs 1 whipped or convinced vote plus the player; losing a whip room locks out amendments, so whip rooms come first | **Good design, but two things are unclear** (questions below). The lock rule is easy: the offer checks `whip_locks` for that bill. Placing whip rooms first is a level-order rule the content check can enforce. |
| 2 | Both supporter and opposer can press an amendment | Fine; the room uses the lean the player took. |
| 3 | A free retry is stopped by hours and by standing: losing costs standing with the supporting and opposing organizations and the parties with positions | Workable: the standing change is the same call the stage rewards already use. Needs a Balance row for the size. Show the cost on the offer (information standard 1). |
| 4 | Opponent starts at 60 | **Too hard as tested.** Try 45 to 50 with the player at 15 to 20, in a larger trial. |
| 5 | BI71 to BI74 as the pilot | Reasonable: four bills, one new mechanic. |

## Recommendations

1. **Amended vote as a rule, not per-bill data.** A won amendment changes how the existing vote is read by a Balance-driven rule (your tier requirements), not a second set of party positions. That drops the six "Amended Party Positions" rows per bill, the two hand-set Law Effects rows and most variants, and uses the existing `RunTrade` and runtime-bill path only if you do want positions to change.
2. **Insert the room on acceptance** instead of adding Plays If words.
3. **Rename it.** "Amend" already means *swap one part* of a sponsored bill (Patron Bills). Use **Amendment Debate** and keep "Table an amendment" for the offer, so one name means one thing (information standard 3).
4. **Tune before writing content:** a larger, seeded trial (100 trials per row, all four protagonists) to find the room that wins about 40 to 60 percent of the time with a good deck.
5. **Build order:** (a) the trial, (b) a code-only spike for the offer popup and the insert-on-accept path with one hand-written room and no content, (c) one bill's content, (d) widen to BI71 to BI74.

## Content per bill, revised

| Piece | Rows |
|---|---|
| Amendment text (from Middle Ground), gains and costs | 1 |
| Staff offer lines (offer, accept, decline, win, loss) | 5 |
| Amendment Debate stage, Room Cast of 9 or more | 1 stage, 9+ cast |
| Opponent Cues (amendment-scoped) | 9 to 18 |
| Player Cues (amendment-scoped) | 18 to 36 |
| Stage Questions | 6 to 8 |
| Transition exchanges | 3 or more |
| Office Ticker and Library lines | about 4 |
| **Total** | **about 50 to 70 per bill** (the earlier estimate minus the position and Law Effects rows) |

## Questions for Cameron

1. In decision 1, what counts as a "vote": each **whip action** the player spent, each **member won over** (the Convince Your Colleague fight), a **lobbyist flip**, or any of them?
2. Does the win change the **seat count** that the existing vote uses (for example the amended bill gains seats), or does it change only the **requirement** to pass?
3. What should the player see on the offer before accepting (cost in hours, the standing at stake, the odds)?

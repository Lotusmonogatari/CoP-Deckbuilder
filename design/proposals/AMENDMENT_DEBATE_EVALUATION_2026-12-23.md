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

## Cameron's answers to the three questions (2026-12-23)

| Question | Answer |
|---|---|
| What counts as one "vote" toward the amended bill's requirement | **Any persuasion event**: a whip, a member won over, a lobbyist flip. |
| What winning the amendment debate changes | **Per-bill amended positions**: each bill carries its own amended party positions in the workbook. (I had recommended a rule instead; this adds roughly 8 rows per bill and a schema decision, so it needs Cameron's approval at build time.) |
| Next step | The larger seeded trial first (below). |
| Name on screen | **Amendment Debate** (offer: "Table an amendment"). |

## Larger trial result (100 runs per cell, full card kit, ST363's room with the numbers changed; reverted afterwards)

Wins out of 100. Columns are the four protagonists.

| Player start / opp start / opponents | PC01 | PC02 | PC03 | PC04 |
|---|---|---|---|---|
| 25 / 40 / 2 (the floor debate today) | 23 | 87 | 24 | 72 |
| 20 / 45 / 3 | 1 | 3 | 8 | 70 |
| 20 / 40 / 3 | 15 | 12 | 0 | 7 |
| 15 / 45 / 3 | 22 | 15 | 12 | 2 |
| 15 / 40 / 3 | 0 | 9 | 10 | 48 |
| 10 / 40 / 3 | 3 | 13 | 5 | 57 |

**What this says:**
- The bot's results are **not stable enough to tune with**. The same room swings by 20 or more points between protagonists, and neighboring settings contradict each other (20/45/3 gives PC04 70 but 20/40/3 gives 7). The bot picks a random deck each run, so this measures the bot more than the room.
- Even the **floor debate that exists today** wins only 23 to 24 of 100 for PC01 and PC03, so the bot is a weak player. The numbers are only good for comparing rooms against that baseline.
- Three opponents with a start of 40 to 45 and a lower player start win far less often than today's room for three of four protagonists. **Your 60 stays too hard**; the earlier 25-run trial gave 0 to 1 wins.
- A trustworthy tuning needs the same decks on every row (a fixed seed per trial), or a human playtest of two or three candidate rooms. I'd stop bot-tuning here.

**Next decision for Cameron:** pick candidate numbers to hand-test (suggestion: player 20 / opponent 45 / 2 opponents, then 3), or ask me to add a fixed-seed option to the playtest bot (a small tool change, well under 150 lines).

## Repeatable room trial (2026-12-23, replaces both trials above)

**The two earlier trials are not usable.** Three faults in the bot, now fixed: the opening deck was dealt with dice the seed could not reach, so the same seed never meant the same fight; the "full card kit" never built a better deck and really used the opening one; and standing, items and Political Capital carried over from one fight to the next. PC03's low scores came from the bot drinking PC03's starting sake (gaffes doubled) in every fight.

`tools/room_trial.gd` now gives every room the same 150 decks, opponents and dice. It repeats exactly. Run on ST668 (BI71's floor debate) with an opening deck and no items. The protagonist makes no difference: PC01, PC02 and PC04 gave identical results. Chance still leaves about 4 points either way.

| Player start / opponent start / opponents | Turns | Won | Reading |
|---|---|---|---|
| **25 / 40 / 2** | 10 | **59%** | Today's floor debate: the yardstick |
| 22 / 42 / 2 | 10 | 48% | A little harder |
| 20 / 40 / 2 | 10 | 41% | Harder |
| 20 / 42 / 2 | 10 | 40% | Harder |
| **20 / 45 / 2** | 10 | **39%** | **Recommended**: clearly harder than the floor debate it lets you skip, still winnable with a starter deck |
| 15 / 45 / 2 | 10 | 17% | Very hard |
| 20 / 45 / 2 | 12 | 60% | Two more turns cancel the harder start |
| 25 / 40 / 3 | 10 | 9% | A third opponent does not fit in ten turns |
| 20 / 45 / 3 | 10 | 1% | Near impossible |
| 25 / 40 / 3 | 14 | 47% | Three opponents need about 14 turns |
| 25 / 45 / 3 | 14 | 45% | Same |
| 20 / 45 / 3 | 14 | 22% | Very hard |
| 10 / 60 / 3 (the first spec) | 10 | 0% | Cannot be won |

**What this says:** the player's own start and the number of turns decide the room; the opponent's start matters little. A third opponent only works with about 14 turns, which breaks "shorter than the floor debate". The bot is a plain player, so read the gaps, not the percentages.

**Correction (2026-12-24):** larger decks do not do worse here. The "about 13%" quoted for them came from the bot choosing risky cards blind to the room. With a deck chosen for the room, the bot wins 90% with eight extra cards and about every time with the full collection (`design/review/ROOM_DIFFICULTY_2026-12-24.md`).

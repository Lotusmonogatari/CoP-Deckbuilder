# Plan: shrinking `scripts/autoload/GameState.gd` (draft)

**Approved by Cameron 2026-12-23** (start now, phase by phase; folder `scripts/run/`; keep the forwarding functions for now, decide later). Phase 0 (baseline) and Phase 1 (the lobbyist trade pilot) are done; see "Progress" at the end.

## The problem

`GameState.gd` is **9,771 lines and 604 functions** (project rule: small files; gdlint's limit is 1,000). It is the run's single owner of state, which is right for an autoload, but it also holds the *logic* of 19 different systems. The pure rules already live in `scripts/rules/`; what is left in `GameState` is the glue that reads and writes the run's fields. That makes every change to staff, venues, events or the campaign touch the same huge file.

## Where the lines are (from the file's own section banners)

| Lines | Section | About |
|---|---|---|
| 1 to 378 | header, fields | state the run holds |
| 379 to 736 | Crisis triggers | 358 |
| 737 to 1183 | Saving | 447 |
| 1184 to 1485 | Spending | 302 |
| 1486 to 1623 | Staff wages and Loyalty | 138 |
| 1624 to 2368 | Daily staff tasks | 745 |
| 2369 to 2502 | Name awareness | 134 |
| 2503 to 2833 | Rumor! and Scandal! | 331 |
| 2837 to 3915 | The campaign | 1,079 |
| 3916 to 4289 | Events | 374 |
| 4290 to 5622 | Capitol venues | 1,333 |
| 5623 to 5772 | Hosted events | 150 |
| 5773 to 6201 | The week calendar | 429 |
| 6202 to 6957 | The party whip's Directive | 756 |
| 6958 to 7626 | Crisis triggers, lifetime tracking | 669 |
| 7627 to 8760 | The inventory | 1,134 |
| 8761 to 9030 | A bill level's stance | 270 |
| 9031 to 9402 | Patron Bills | 372 |
| 9403 to 9566 | The lobbyist trade | 164 |
| 9567 to 9770 | Two offices | 204 |

## The approach (no behavior change)

1. Keep `GameState` as the one owner of the run's **fields** and of the save list (`_SAVED_FIELDS`), so saving, loading and every `GameState.something` call in screens and tests keep working.
2. Move each section's **function bodies** into its own small script under `scripts/run/` (new folder), e.g. `RunVenues.gd`, `RunInventory.gd`, `RunCampaign.gd`. Each takes the run state as an argument; none is an autoload.
3. Leave a **one-line forwarding function** in `GameState` for every public function that moves, so **no call site changes** in the first pass. `GameState` shrinks to fields, save, and forwards (an estimated 2,500 to 3,000 lines).
4. A later, separate step can point screens at the new scripts directly and delete the forwards.

## Phases (one section per phase, smallest first)

| Phase | Section | Why this order |
|---|---|---|
| 0 | Safety net | Run the full gate once for a green baseline; note which tests cover each section (`tools/affected.py`) |
| 1 | Lobbyist trade (164) | Small and self-contained; a pilot to prove the pattern |
| 2 | Hosted events, Name awareness | Small |
| 3 | Bill stance, Patron Bills, Two offices | Medium |
| 4 | Events, Week calendar, Rumor! and Scandal! | Medium, more coupled to the week |
| 5 | Staff (wages, daily tasks), Directive | Large, heavily tested |
| 6 | Capitol venues, The campaign, The inventory | Largest; last |

Each phase: move the section, run the tests that cover it (Quick tier), commit, and report. The full gate runs at the end of phases 0, 3 and 6.

## Risks to decide on

| Risk | Handling |
|---|---|
| A moved function reads a field by a name that a test sets directly | The forwards keep the same public names; the tests are the net |
| Hidden callers by string (`call("name")`, signals in scenes) | `tools/code_shape.py` and a grep of `.tscn` files before each move |
| Save compatibility | Fields and `_SAVED_FIELDS` do not move, so saves are unaffected |
| Merge conflicts with content work | Content work touches the workbook, not these scripts |
| Time and usage | Phases are independent; stop after any one |

## What it buys

Smaller files to read and to change, one system per file, tests that point at one script, and a starting point for the same treatment of `OfficeScreen.gd` (5,685 lines). It does not change what the game does.

## Open questions for Cameron

1. Is a no-behavior-change refactor of this size worth the usage now, or after the content freeze?
2. Folder name `scripts/run/` (my suggestion) or another?
3. Should the forwards stay permanently, or be removed in the later step?

## Progress

| Phase | Result |
|---|---|
| 0 Baseline | Full gate run 2026-12-23: the click tests and the three text sweeps passed; three unit-test failures from the Wave imports were found and fixed (see CHANGELOG). |
| 1 Lobbyist trade | Done. `scripts/run/RunTrade.gd` (about 130 lines) holds the logic; `GameState` keeps three one-line forwards (`current_trade`, `conclude_trade_without_deal`, `conclude_trade_deal`), so no screen, test or tool changed. `GameState.gd` went from 9,771 to 9,672 lines. The three private helpers (`_patron_kind`, `_bill_positions`, `_refresh_vote_stage`) were used only inside the section and moved with it. Tests: `test_lobbyist_trade` 23 pass, the trade click test passes, `test_rules_stay_pure` passes, compile check 770 scripts 0 failed. |

**What the pilot showed:** the pattern works, but the saving per section is modest while the forwards stay (about 100 lines for a 164-line section). The big drop comes only when the forwards go (the "later step"). Moved functions reach back into `GameState` for its private helpers (`_apply_booster_delta`, `_apply_meta_reward`, `_move_xp`), so a bigger section pulls those helpers into the move or makes them public first. A rule for later phases: move a helper with the first section that needs it.

| 2 Hosted events, Name awareness | Done 2026-12-23. `scripts/run/RunHosted.gd` (about 150 lines) and `scripts/run/RunAwareness.gd` (about 140 lines); `GameState` keeps one-line forwards for every function screens, tests or tools call and drops the two helpers only the section used (`hosted_promise_terms`, `hosted_commitments`, `_blunder_roll`, `_queue_blunder`, which moved without forwards). `GameState.gd` 9,672 to 9,469 lines. Tests: `test_hosted_event` 24, `test_hosted_office_lock` 5, `test_awareness` 11, `test_awareness_effects` 9, `test_blunders` 13, `test_gaffe_sense` 5, `test_accusations` 17, `test_accusation_run` 26, click tests `hosted`, `accusation_card`, `campaign`, `test_rules_stay_pure`, compile check (772 scripts). |
| 3 Bill stance, Patron Bills, Two offices | Code done 2026-12-23. `RunStance.gd` (18 functions: stance and law effects), `RunPatron.gd` (13), `RunOffices.gd` (20); every one keeps a one-line forward in `GameState`. `GameState.gd` 9,469 to 9,061 lines (9,771 at the start). Moved with a helper script that rewrites bare `GameState` members to `gs.` and fixes `:=` types; one type error needed a hand fix. Quick-tier tests (about 190 unit tests, click tests floor_vote, travel, draft, requests, trade, purity, compile check 775 scripts) passed. **The full gate planned for the end of this phase was started and then stopped at Cameron's instruction ("no checks"); it has not run.** |
| 4 Events, Week calendar, Rumor! and Scandal! | Done 2026-12-23. `RunAccusations.gd` (16 functions), `RunScenes.gd` (24: dated events, Decision! scenes, the whip), `RunCalendar.gd` (16), `RunPromises.gd` (11); each keeps one-line forwards. `GameState.gd` 9,061 to 8,347 lines (9,771 at the start). Left in `GameState` on purpose: `spend_hours`, `_advance_clock`, `begin_level`, `finish_stage` and the other level-lifecycle functions, and the Directive, decay and vote-read functions that sit in the week-calendar banner (phase 5). A bug found and fixed on the way: the move helper typed a `gs.list.any(...)` result as an Array; `test_accusation_run` caught it, and the helper no longer types chained expressions. Quick-tier tests passed (accusation, scene, whip, event, calendar, promise and week tests, nine click tests, compile check 779 scripts). Full gate not run. |
| 5 Staff, Directive (and the week-end and vote-read functions that sat beside it) | Done 2026-12-23. `RunStaffPay.gd` (13), `RunStaffDay.gd` (42), `RunDirective.gd` (9), `RunWeekEnd.gd` (14), `RunVoteRead.gd` (14); one-line forwards kept. `GameState.gd` 8,347 to 7,461 lines (9,771 at the start). Two things the move script cannot see were caught by tests: a typed array field (`staff_office_items: Array[String]`) cannot be assigned a plain `[]` through `gs.`, and `:=` cannot infer a type from `gs.CONSTANT`; both fixed by hand. Left in `GameState`: level start and finish, the clock, saving, spending, the campaign, the venues and the inventory (phase 6). Quick-tier tests passed (all staff, directive, dues, decay, vote-read and week tests, click tests week, office_hours, floor_vote, whip, directive_card, staff_profile, assign_in_place, compile check 784 scripts). `tools/verify.sh --quick` passed after phase 4 (8 minutes); not re-run after phase 5. |
| 6 Capitol venues, The campaign, The inventory | Code done 2026-12-23. `RunCampaign.gd` (45 functions), `RunCodex.gd` (14, the Library and room files), `RunVenues.gd` (63), `RunEvents.gd` (18, bought and arriving events), `RunInventory.gd` (48, items, Market, cards, deck, commitments, stage effects); one-line forwards kept. `GameState.gd` 7,461 to 5,658 lines (9,771 at the start); `scripts/run/` now holds 40 files, about 6,200 lines. Still in `GameState` on purpose: the run's fields and save list, saving, spending (Ledger), the level lifecycle (`begin_level`, `finish_stage`, `end_level`), the clock, and the small core helpers many sections call (`_apply_booster_delta`, `_apply_meta_reward`, party opinion and favorability, `effective_meta`). Quick-tier tests passed for every piece (about 250 more unit tests and nine click tests, compile check 789 scripts). `tools/verify.sh --quick` on the phase 5 merge (run in a separate copy while phase 6 was being done) passed. The full gate planned for the end of phase 6 has **not** been run. |

## Finished (2026-12-23)

| Step | Result |
|---|---|
| The forwards | All 416 one-line forwards removed. Screens, tests and tools call the `Run*` file directly (`RunVenues.venue_visit(GameState, id)`). |
| The core | Levels, crises, meta numbers, parties, purchases, staff hiring and Political Capital moved to `RunLevel`, `RunCrisis`, `RunMeta`, `RunParties`, `RunPurchases`, `RunStaffHire`, `RunCapital`. |
| `GameState.gd` | 9,771 lines at the start, about 1,570 now: the run's fields, the saved-field list, starting, saving, loading and resetting a run, and the clock. |
| Where things go now | `design/ARCHITECTURE.md` section 3a |

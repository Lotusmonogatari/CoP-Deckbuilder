# Cleanup candidates (noted 2026-10-28, nothing deleted)

Cameron's call: **do not delete or remove any of these now.** This is a list for a future cleanup pass; each item needs a fresh check and his approval before it goes.

## Unused code

| Item | Where | Why it is a candidate |
|---|---|---|
| `StageBrief.how_this_room_works()` | `scripts/ui/StageBrief.gd` | Removed 2026-10-28 (the only public function found with no caller anywhere in scripts, tests or tools). Listed so the pass knows the scan has been done. |

## Tool scripts with few or no references

| Item | References found | Note |
|---|---|---|
| `tools/build_floor_vote_scene.gd` | 0 | Scene builder; check it is not the only way to rebuild FloorVoteScreen before removing. |
| `tools/art_prompt.py`, `tools/content_lint.py` | 1 each | Single mention; may be run by hand. |
| `tools/build_intro_scene.gd`, `build_stage_transition_scene.gd`, `build_theme.gd` | 1 each | Builders; CLAUDE.md section 13 says which are safe to rerun. |
| `tools/bench.sh`, `measure_plays.sh`, `build_level_intro_scene.gd` | 2 each | Likely still used by notes. |

The stress, benchmark and playtest scripts (`stress*.sh/.gd`, `benchmark.gd`, `rubric_playtest.gd`, `playtest_optimal.gd`, `balance_audit.*`) are referenced from the change log and each other, so they are not candidates.

## Text-tab rows nothing asks for (exporter notes: "nothing asks for ... yet")

| Rows | Why |
|---|---|
| `card.room_enhanced`, `card.room_greatly_enhanced`, `card.room_greatly_suppressed`, `card.room_neutral`, `card.room_suppressed` | Orphaned 2026-10-28 when the card back dropped the room's suit match line. |
| `card.question_strong`, `card.question_weak`, `card.question_medium` | Orphaned the same day (the question's effect line). |
| `election.c_district`, `election.c_national`, `election.component_line`, `election.inputs_heading`, `election.meter_line`, `election.potential_line`, `election.record_heading` | Not checked. Confirm they are not built up dynamically before removing. |
| `office.trigger.*` (backing_lapsed, funding_freeze, gaffe_penalty, steering_committee, town_hall; entered / left) | Not checked; the trigger alerts may build these keys dynamically. |
| `record.cause_gaffe_awareness` | Not checked. |

`tools/workbook/wbx.py` has no delete-row helper today, so removing Text rows would need one first.

## Tests

No test was found that covers a removed feature. The two click tests that `verify.sh` never ran (`intro_test`, `mash_test`) now run and pass, so they are not candidates either.

## Added 2026-10-30 (playtest fixes)
- Text rows no longer asked for: `briefing.against_one`, `briefing.against_many`, `briefing.reporters_ask` (the briefing no longer names opponents) and `dues.preview`, `dues.preview_owed` (the Friday dues line is gone; the Party Dues box shows it).
- Balance lever "Starting Training Session Coupons" (now 0): replaced by the Player tab's Starting Items; no longer read by the code (2026-10-31).
- Text rows no longer asked for after the briefing template (2026-10-30): `briefing.loss_ends_level`, `reward.if_lost` (the briefing no longer lists loss costs, carry-over lines, bill sides or "standing with whichever organizations"). `CarryOverLines.gd` and `StanceLines.briefing_lines()/briefing_sides()` may now be unused by the briefing; check other callers before removing.

## Cleanup pass (2026-10-31, approved by Cameron item by item)

**Removed:** the Text rows `briefing.against_one`, `briefing.against_many`, `briefing.reporters_ask`, `briefing.loss_ends_level`, `reward.if_lost`, `card.room_*` (5), `card.question_*` (3), `dues.preview`, `dues.preview_owed`, `election.c_district`, `election.c_national`, `election.component_line`, `election.inputs_heading`, `election.meter_line`, `election.potential_line`, `election.record_heading` and `record.cause_gaffe_awareness`; `scripts/ui/CarryOverLines.gd` and its test; `StanceLines.briefing_lines()` and `briefing_sides()`; `tools/build_floor_vote_scene.gd`; and the Balance row "Starting Training Session Coupons".

**Kept, in use:** the `office.trigger.*` rows. The Office builds their keys at runtime (`"office.trigger.%s.%s"`), so the exporter's "nothing asks for" note about them is a false alarm. **Kept by choice:** `tools/art_prompt.py` and `tools/content_lint.py`, which are run by hand.

**Removed in a second pass (Cameron, 2026-10-31: "delete if nothing uses them"; nothing did, not even by a built-up key):** the Text rows `briefing.between_all`, `briefing.between_resets`, `briefing.res_energy`, `briefing.res_gaffes`, `briefing.res_guard`, `briefing.res_hand`, `briefing.res_support` and `briefing.res_turns` (CarryOverLines' lines); and `briefing.bill_line`, `briefing.sides_for`, `briefing.sides_against` and `stance.nobody` (the StanceLines briefing helpers' lines).

## Added 2026-11-01
- **Done 2026-11-03 (Cameron: "Go clean up")**: `_question_concerns_lines()`, its helper `_booster_names_for()` and the rows `battle.question_concerns`, `battle.question_stakes`, `battle.question_sets_back` and `battle.nobody_pleased` were removed. Original note: the Details panel no longer shows them (Cameron's playtest). `StanceLines.stance_chip_rows()` may now be unused there too; check other callers.

## From the stage transition review (2026-11-02)

- Done 2026-11-02 (Cameron's instruction): the two Transition Dialogue rows tied to ST30 (TD31, TD32) moved to ST29, the harbor town hall in the same level; Transition Backgrounds TB08 (ST30, the Media Ambush room picture) was deleted, since only Media Ambush rooms use that picture and they show no transition.

## From the card face change (2026-11-02, second playtest round)

- **Done 2026-11-03 (Cameron: "Go clean up")**: these 11 rows were deleted from the Text tab. Original note: Text rows no longer asked for after the card face dropped the audience and bonus commentary and the "Answers this question." line: `card.answers_question`, `card.received_bonus`, `card.bonus_met`, `card.bonus_unmet`, `card.double_met`, `card.double_unmet`, `card.scale_now`, `card.behind_met`, `card.behind_unmet`, `card.gaffe_zero_met`, `card.gaffe_zero_unmet`.
- `SpecialEffects` still records `flags.special_bonus` (how much a conditional bonus added); nothing reads it now.

## Added 2026-11-06 (documentation review): working papers that look historical

Nothing below was deleted. The change log, the guides and the code are now the record of what was built; these files are the working papers behind them. Each needs a fresh check and Cameron's approval before it goes. Everything stays recoverable from git history.

| Group | Files | Why a candidate |
|---|---|---|
| Superseded reports | `design/MECHANIC_COVERAGE.md` (2026-09-28), `REVIEW_2026-10-14.md`, `STRESS_LATE_GAME_2026-10-14.md`, `UI_PLAYER_REVIEW.md`, `TERMINOLOGY_REVIEW_2026-10-16.md`, `JAPANESE_TEXT_REVIEW_2026-10-15.md`, `BILL_BOOSTER_PARTY_REPORT_2026-10-13.md`, `DYNAMIC_SCREEN_PLAN.md`, `THEME_REBALANCE_PROPOSAL.md` | Findings were applied; the decisions live in `INFORMATION_STANDARDS.md` and the change log summary |
| Balance audits | `design/BALANCE_AUDIT*.md` (five files plus the `.flags.json` files), `BALANCE_AUDIT_PROCESS.md`, `design/review/BALANCE_AUDIT_2026-10-31.md`, `design/bench/balance_logs_2026-10.tar.gz` | The 2026-10-18 audit retuned the game; the latest numbers are in the workbook |
| Plans already built | In `design/proposals/`: the patron-bill build plan, calendar and dues plan, custom bill mode, discard cards plan, district activities, guest events, office hours, inventory, intro screen, staff firing, stage rules columns, TV debate threshold, bill stages plan, choices and commitments plan, difficulty option, opponent cue expansion plan, component code plan, party activists plan, code simplification plan and prompt | The features exist; see `GAME_SYSTEMS.md` |
| Ideas not built | `AUDIO_PLAN`, `AUDIO_BRIEF`, `CAMPAIGN_LAYER_IDEATION`, `PARTY_CAPITAL_IDEATION`, `CARD_EFFECTS_IDEATION`, `INFLUENCE_BUILDING_*`, `UI_PROPOSALS`, `CONTENT_AND_STAGE_GAPS` | **Keep**: these are open ideas, the audio plan especially |
| Code review slices | `design/review/findings_slice*.md` (40 files) | The output of one code review; fixes were applied (see the 2026-10-14 sections of the old change log) |
| Content review and audit papers | `design/review/` (the `*_AUDIT_*`, `*_REVIEW_*`, `REWRITTEN_QUESTIONS_2026-10-25.md`, `TITLES_AND_THEMES_2026-10-31.md`, `PROMISE_WORDING`, `OPEN_ITEMS`, `DECISIONS`, `FIXES_APPLIED` files), `design/drafts/`, `design/archive/` | Applied; `OPEN_ITEMS_2026-10-31.md` was closed in the change log |
| Bench data | `design/bench/*.jsonl`, `*.json`, `visit_review_samples_*.md` (about 120 KB), the strategy and difficulty reports | Raw runs behind decisions already recorded |
| Prompts | `design/prompts/COMPONENT_REVISION_PROMPTS_2026-11-03.md` | The component revision is done |
| Possibly an older copy | `design/game_design_artifact.html` | May duplicate `GAME_DESIGN.md`; check before removing |

**Keep for reference:** `CONTENT_GUIDE.md`, `EDITING_TEXT.md`, `GAME_*.md`, `INFORMATION_STANDARDS.md`, `ARCHITECTURE.md`, `NEW_CHAT_STARTUP.md`, `PLAYTEST_CHECKLIST.md`, `PLAYTEST_RUBRIC.md`, the art and icon prompt files, `OUTDOOR_BACKGROUNDS.md`, `design/reference/` and `tools/workbook/README.md`.

## Other findings from the 2026-11-06 review (noted, not changed)

- `segment_favorability` (and its `last_segment_change`, `reset_segment_favorability`, `segments.json`'s Initial Favorability) is still stored and saved, but nothing reads it since staff audience rewards became organization rewards (2026-11-04).
- The Sanban tab's low and high "consequence" cells (for example "LV10 cannot be activated") are text only; no code enforces them.
- `GameState._apply_time_decays()` and the Balance lever `decay_interval` (0 = off) are a switched-off second decay path; decay runs once a week at "Go Home".
- `GameState.buy_random_level()` and the shop `level_tier` column are unused by the current Shop tab (kept and tested).

## Cleanup pass (2026-11-08, Cameron: "Approve all")

**Removed (still in git history):** the Text rows `floor_vote.preview_line`, `preview_passes`, `preview_fails`, `preview_flips`, `projection_unknown` and `whip_cost_short`, and 98 working papers that no script, test or tool reads: design/ (14); design/drafts (3); design/prompts (1); design/proposals (17); design/review (63).

**Kept on purpose:** `design/bench/` (the bots and `bench.sh` read and write it), the 17 papers whose file names scripts or tools still mention (`BALANCE_AUDIT.md`, `BALANCE_AUDIT_2026-10-18.md`, `BALANCE_AUDIT_PROCESS.md`, `DYNAMIC_SCREEN_PLAN.md`, `MECHANIC_COVERAGE.md`, `review/CHOICE_AUDIT.md`, `review/MC2T_TEST_KIT_2026-11-06.md` and nine plans in `design/proposals/`), the MC²T papers (the player-test kit uses them), `design/archive/` (its README is referenced), `game_design_artifact.html` (needs a duplicate check), and the "Ideas not built" group, which the list itself says to keep.

## From the writing review (2026-11-09)

- Patron Bills tab: the `request_line`, `accept_line` and `decline_line` columns (the same sentence on all 54 rows) are read by no script; only `fail_line` is shown. Cameron's decision #50: list them here rather than reword them.

## From the project audit (2026-11-10): code only the tests use

Nothing deleted. Each needs a fresh check and Cameron's say-so. These are referenced by `tests/` or `tools/` but by no game script or scene:

- Script: `scripts/rules/StageCarryOver.gd` (52 lines; `between_opponents`).
- Functions: `HandPresenter.view_for`, `CueBanner.current_line`, `MessagePresenter.is_saying_something`, `ListeningStrip.listener_ids`, `SaveManager.backup_time`, `DataDB.is_loaded`, `RewardTargets.is_modifier` / `is_shop_item` / `is_segment`, `LevelRunner.progress_caption` / `loss_penalties` / `variable_rewards`, `PatronRequests.room_to_open`, `BillName.sentence_start`, `HowToPlay.unresolved_tokens`, `IntentRunner.set_position`, `BarModel.totals_balance`, `Ledger.can_buy_card` / `can_buy_modifier` / `deck_is_legal` / `can_hire_staff` / `can_upgrade_staff` / `can_fire_staff`.

Several are test helpers (they exist so a test can look inside a presenter) and should stay; the `Ledger.can_*` and `LevelRunner` ones look like rules the game stopped calling.

## From the 2026-11 audit: workbook columns no script reads (nothing deleted; Cameron to rule)

`stages.win_pct`, `bar_value_kind`, `segment_check`; `shop.bonus_condition_1` and `_2` (13 items carry text); `sanban.low_consequence` and `high_consequence`; Balance `xp_tiers`; reference-only columns `cards.special_note`, `cards.suit_jp`, `suits.gloss`, `suit_jp`, `card_design_template`, `opponents.gender`, `party_acronym`; empty columns `bill_components.amend_options` and `each_level_effect`. `patron_bills.request_line`, `accept_line` and `decline_line` are now shown (2026-11-16, W-7). Source: `audit/mechanics.md` M-13 to M-19.


## From the 2026-11-17 documents and hard-coding pass (nothing deleted; Cameron to rule)

- Code for Shop effects no item uses any more (the six office-supply items replaced the drafts): `STRONG_FAMILY`, `REWARD_MULT`, `POOL_FAMILY`, `POOL_MAX` in `StaffTasks.gd`, `GameState` and the exporter's allowed list, with the Text rows `assign.item_cap_family`, `assign.item_desc_family`, `assign.item_cap_mult`, `assign.item_desc_mult`, `assign.item_cap_pool`, `assign.item_cap_max` and the `assign.item_desc_pool_*` and `assign.item_desc_max_*` rows. They still work if a row ever uses them (event choices still change the pool through `staff_pool_mods`).
- The Shop columns `Staff Hours` (superseded by Staff Effect HOURS; kept for the coffee and tea rows), `Staff Target` and `Staff Days` (no current item sets them).
- The Balance rows `Staff Tasks: Pool Size` and `Weekend Pool Size` were retired on 2026-11-16 (the ramp replaced them); confirm they are gone.

## From the 2026-11-19 level briefing redesign (P12): the old briefing's rows and code (nothing deleted; Cameron to rule)

The redesigned briefing no longer asks for these Text rows. Where any code still does, it is `LevelBonusView.rows()` (the old Level Bonus block), which only `tests/test_level_bonus.gd` calls; it can go with them.

| Text row | What it said |
|---|---|
| `briefing.level_hours` (and `.one`) | The old "Level hours" line |
| `briefing.stage_hours` (and `.one`) | A stage's hours in the old stage list |
| `briefing.stage_fallback` | The old stage name when a stage had none |
| `briefing.total_rewards` | The old "Total Rewards" heading |
| `briefing.rewards` | The old per-stage rewards line |
| `briefing.bullet` | The "• " in front of an old reward line |
| `briefing.level_bonus` | "Level Bonus (paid if you win the whole level):", the wording this redesign corrected |
| `briefing.level_bonus_orgs` | The old Level Bonus organizations line |
| `briefing.xp_growth_range` | The old XP range line |
| `reward.delta_range`, `reward.chip_range` | The old range wording for a meter line and an organization chip |
| `office.go_in` | The old plain "Go in" button on the briefing |

Also `LevelRunner.loss_penalties()`, which the briefing now only carries in its data (`LevelBriefing`'s rooms, kept so the loss costs can come back) without showing them. The exporter already prints the rows nothing asks for (`level_hours`, `rewards`, `stage_fallback`, `stage_hours`, `total_rewards`, `office.go_in`); the others on this list are asked for only by `LevelBonusView.rows()`. Removing these Text rows means `python3 tools/export_data.py --accept-wording` to refresh the wording snapshot.


## Cleanup pass (2026-11-20, Cameron: "execute the cleanup")

**Removed (still in git history):**

| What | Detail |
|---|---|
| The old Level Bonus block | `scripts/ui/LevelBonusView.gd` (nothing used it since the P12 briefing) and `LevelBonus.chip_numbers()` with its test. |
| The P12 retired Text rows (14) | `briefing.level_hours` (and `.one`), `briefing.stage_hours` (and `.one`), `briefing.stage_fallback`, `briefing.total_rewards`, `briefing.rewards`, `briefing.bullet`, `briefing.level_bonus`, `briefing.level_bonus_orgs`, `briefing.xp_growth_range`, `reward.delta_range`, `reward.chip_range`, `office.go_in` (workbook script: `tools/workbook/archive/cleanup_2026-11-20.py`). |
| Code only its own tests called | `scripts/rules/StageCarryOver.gd` and its test; `SaveManager.backup_time()`; `RewardTargets.is_modifier()`, `is_shop_item()` and `is_segment()`; `PatronRequests.room_to_open()` and its test; `BillName.sentence_start()`. |

**Kept on purpose, with the reason:**

| What | Why |
|---|---|
| `design/game_design_artifact.html` | The check was done: it is not an older copy of `GAME_DESIGN.md` but the HTML the game design page is published from (its commit says so). |
| The 17 papers whose file names code or tools mention (balance audits, `DYNAMIC_SCREEN_PLAN`, `MECHANIC_COVERAGE`, `CHOICE_AUDIT`, `MC2T_TEST_KIT` and nine plans in `design/proposals/`) | Code comments cite them as the source of a rule (for example `inventory.md` from about twenty files); deleting them would leave the comments pointing nowhere. |
| `design/bench/`, `design/archive/`, the "Ideas not built" group, the MC²T papers | As before: bots read and write the bench folder; the others were marked keep. |
| Test helpers: `HandPresenter.view_for`, `CueBanner.current_line`, `MessagePresenter.is_saying_something`, `ListeningStrip.listener_ids`, `DataDB.is_loaded`, `IntentRunner.set_position`, `HowToPlay.unresolved_tokens`, `BarModel.totals_balance`, `Ledger.deck_is_legal` | Click tests, bots or real tests use them to look inside a screen or set up a state. |
| `Ledger.can_buy_card`, `can_buy_modifier`, `can_hire_staff`, `can_upgrade_staff`, `can_fire_staff` | Thin wrappers whose tests are the only coverage of the rules under them; removing them means rewriting those tests. |
| `LevelRunner.progress_caption()` and `variable_rewards()` | Not called by the game, but removing them would orphan Text rows (`caption.stage`, `reward.by_finish`, `reward.head_start`, `reward.standing` is still used); a pass of its own. |
| Shop effect code and columns no item uses (the 2026-11-17 list), the unread workbook columns (the 2026-11 audit list) and `segment_favorability` | They are part of the workbook's schema, and removing a column or an effect a content author could still use is a schema change that needs its own go. |

**New candidates found by this pass (nothing deleted):**

- Text rows the exporter says nothing asks for: `assign.already_theirs`, `assign.family_max`, `assign.give_to`, `assign.item_caption`, `assign.item_caption_one`, `assign.max_line`, `assign.outcome_line`, `assign.refuse_blocks`, `assign.refuse_locked`, `assign.take_back`, `assign.tile_nothing`, `assign.why_line`, `brand.hook`, `intro.title`, `pressure.pick`, `pressure.picked`.
- Working-paper folders from finished, merged panels, about 210 MB in `design/review/` and 16 MB in `design/proposals/img/`: `director_shots_2026-11-17` (78 MB), `p3_text_sweep_2026-11-17` (40 MB), `p2_card_faces_2026-11-17` (32 MB), `p4_information_2026-11-17` (30 MB), `p9_ui_styles_2026-11-17` (16 MB), `p12_level_preview_2026-11-19` (7 MB), `hand_third_overlap`, `card_play_spot`, `p10_brand_b`, `card_overlap`, `report_2026-11-19`, `level_bonus_*`, `resign_hold`, and the mockups under `design/proposals/img/`. They are evidence screenshots for work already merged; they were not on the list, so they were left for Cameron's word.
- The remote branch `review/p11-two-offices-audit` (the audit, deliberately not merged).

## P13 Office screens (2026-11-20): found while building, nothing deleted

| What | Why it looks removable |
|---|---|
| `OfficeScreen._text_size_button()`, `_image_scroll_button()`, `_image_pan_button()`, `_backup_buttons()` | The Administration screen is now drawn by `AdministrationModel` and `AdministrationView`; nothing calls these four any more. (`SettingsRows`, which the stage menu still uses, is unchanged.) |
| The scene's `OrganisationsPanel`, `BackingPanel` and the code-built `RecordPanel`, `ElectionPanel`, `PartiesPanel`, and `OfficeScreen._menu_button()` | Reputation and Results is now one tabbed screen on the frame; these five panels and the helper that built the menu rows are no longer opened by anything (the Parties allies pop-up, the law pop-up and the factors pop-up are still used). |
| Text rows `office.your_record`, `office.organisations` | The tabs use their own names; check the exporter's "nothing asks for it" list after P13. |
| `OfficeScreen._supply_row()` | The Marketplace's cards are drawn by `MarketView` from `MarketModel`; nothing calls the old row builder. |
| `OfficeScreen._staff_hired_row()`, `_menu_button()`, and the scene's `%CardsPanel`, `%DeckPanel` | Office Management is one tabbed screen in `ManagementPanel`; the hired-person row, the menu-row helper and the two panels (the deck and training bodies now live in the management frame) are no longer opened by anything. `_deck_panel.confirmed` is still connected but nothing emits it. |
| Text rows `office.staff_blurb`'s old use, `office.deck_count` as a heading | Still used (the candidates pop-up and the chip); listed only so they are checked after P13. |
| Text row `event.list_title`'s old heading use | Still used as the title; listed so it is checked after P13. The old list built its row title and button in `_show_events_list`; that code is gone (nothing to delete). |

## P14 part one (2026-11-20): found while building, nothing deleted

| What | Why it looks removable |
|---|---|
| Text rows `popup.tag_moved`, `event.delegate_who`, `rhetoric.coupon_line`, `travel.closed_here`, `travel.destination` | Added for P14 screens not built yet (the moved-for-you card, the staff delegation line, the coupon line, the Travel page); keep until P14b decides. |
| The plain `Overlay.open(title, rows)` calls the nine group-1 pop-ups used to make | Those pop-ups are cards now (`open_card`); `open()` still serves every other panel, so nothing is dead yet. |
| `design/review/p14_remaining_screens_2026-11-20/img/` (12 MB) | Working pictures; removable once P14 is merged and signed off. |

## P14b: Floor Vote (2026-11-20)

| What | Why it looks removable |
|---|---|
| Text row `floor_vote.projection_label` ("{choice} - Likely {result}") | The projections now show the choice at the left and `floor_vote.projection_result` ("Likely {result}") at the right in green or red. Nothing asks for the old combined row. |
| `FloorVoteScreen._gold_rule()` and `UiKit.gold_rule()`'s use there | The Floor Vote body is cards now; check other screens before removing `UiKit.gold_rule()`. |

## P14b commit 1 (2026-11-20): found while building, nothing deleted

| What | Why it looks removable |
|---|---|
| `OfficeScreen.STAFF_TOP_GAP` | The staff profile is a frame now; nothing leaves air above the picture. |
| `StaffAssignmentsView.rows()`'s no-staff branch headings and `UiKit.heading` calls for the old section titles | The staff-present branch uses cards with titles; the no-staff branch still uses plain headings. |
| `StaffAssignmentsView.PLAIN_FRAME` and the dark staff card colours | The person card is the style's card now; the chips keep their own tiles. |

## P14b commit 2 (2026-11-20): found while building, nothing deleted

| What | Why it looks removable |
|---|---|
| `OfficeScreen.CARD_OFFER_CHROME` (700) | The card offer is a pop-up card now; the card's own header, foot and body sizing take the room the constant reserved. Still used to scale the faces; retune before removing. |

## P14b commit 3 (2026-11-20): found while building, nothing deleted

| What | Why it looks removable |
|---|---|
| `OfficeScreen._ally_row` colour argument for rivals, `party_opinion.popup_blurb` as a heading line | The party detail draws its own cards; check before removing. |
| `UiKit.heading` calls in the old Draft a Bill rows | Replaced by card titles. |

## P14b commit 4 (2026-11-20): found while building, nothing deleted

| What | Why it looks removable |
|---|---|
| `HowToPlayPanel.rows()` | The guide opens as cards (`cards()`); `rows()` is still used by tests that read the guide. |
| `CharacterCodex.text_color_for()` | The Characters buttons use the card ink with a coloured edge, so nothing picks a text colour for a filled button now. Used in `tests/test_character_codex.gd`. |

## New Game mock-up (2026-11-21): found while building, nothing deleted

| What | Why it looks removable |
|---|---|
| `OfficeScreen._swipe_strip()`, `_protagonist_row()` and the `NEW_GAME_SQUARE*` constants | New Game uses `_switch_row()`, `_champion_portraits()` and `_champion_card()`; nothing calls the old ones. |

## Branches closed with no action needed (Cameron, 2026-11-21)

| Remote branch | What it holds | Decision |
|---|---|---|
| `review/p11-two-offices-audit` | The two-offices audit (5 commits, 31 files, read-only review data) | **Not merged. No action needed.** Closed. The branch is kept; nothing is deleted. |
| `claude/vibrant-keller-w6u40g` | One file, `design/proposals/ART_WIRING_PLAN_2026-11-20.md` (the plan for the District pictures, which shipped) | **Not merged. No action needed.** Closed. The branch is kept; nothing is deleted. |

## For the mobile app build (Cameron, 2026-11-21): the on-screen keyboard

| What | Detail |
|---|---|
| Problem | A tester's report: when the keyboard opens for the problem report's note, the screen shrinks into the top part of the display. Probable cause: the keyboard resizes the Android window, and the game's scaling (canvas_items, expand) shrinks everything to fit what is left. |
| Scope | Cameron: the keyboard does not disturb other screens (the problem report is the only text box), so this is **not urgent**. |
| When | Look at it with the real mobile app build (M6). The likely fix is in the Android export settings (the manifest's soft-input mode, so the window is panned or left alone instead of resized), or a native text dialog for the note. The repo has no Android export settings yet, and it cannot be tested without a phone. |

## Living Office text rows no longer used (2026-11-21)

`shop.style_living_name` ("Living Office"), `shop.style_living_desc` and `shop.style_included` were for the free default style, which is now the package Yezo Office (CP09) with its name and description in the Cosmetic Packages tab. Nothing asks for them; the exporter lists them as unused. **Deleted 2026-11-22 on Cameron's say-so** (the three rows were removed from the Text tab).

## Capitol venues (P16, 2026-11-23)

`venue.tip_saved` and `venue.tip_saved_opponent` are used; the package's rows `venue.gossip_only` ("Gossip only. Nothing changes.") is shown only on plain lines. The tab-title Text row `office.rhetoric_training` is still the Speech Coach page's fallback title, and `office.subtitle_jp_*` rows for the old Rhetoric tab were never separate. Nothing is removable yet; once the Speech Coach venue's name comes from the Venues tab everywhere, `office.rhetoric_training` could go (ask Cameron first).

## "You overhear" lead (2026-11-23)

`venue.overhear_lead` ("You overhear two aides on the bench behind the hedge.") and the lead option of `VenueViews.speaker_row` are no longer used (Cameron: no automatic lead). Ask before removing the row; a line that wants the words can use them in its own Text.

- **Shippori Mincho B1 and Zen Kaku Gothic New fonts** (2026-11-24): `assets/fonts/ShipporiMinchoB1-*.woff2` and `ZenKakuGothicNew-*.woff2`, and the `SHIPPORI` and `ZEN` constants in `scripts/ui/UiStyleTheme.gd`, are no longer used for body text since Woodblock and Living Office moved to Antaka Brush Text. Kept in case the look returns; remove only with Cameron's say-so.

## Venue icons (2026-11-24)

The Venues tab's Icon column (`VEN_*`) is read by nothing now that the place map's cards use a picture banner (`feature/place-card-banner`). Left in place until Cameron says to remove it. The nine `VEN_*.png` rows were dropped from `tools/art_checklist.py` and `design/ART_CHECKLIST.md` on Cameron's say-so (2026-11-25).

## Speech coach Text rows (2026-11-25)

`rhetoric.coach_name`, `rhetoric.coach_name_jp` and `rhetoric.coach_title` are no longer asked for by any code: the Rhetoric Training page reads the coach's name, kanji and title from his Area Characters row (VEN01). Left in place until Cameron says to remove them.

## Text rows left by the two save files (2026-11-25)

The manual Save Game button is gone, so nothing asks for: `office.backup_now`, `office.backup_restore`, `office.backup_made`, `office.backup_failed`, `office.backup_overwrite`, `office.backup_overwrite_confirm`, `admin.chip_save`. Also unused: `SaveManager.LEGACY_MANUAL_PATH` can go once nobody has an old manual backup. Remove only with Cameron's say-so.

## Left by P20 phase A (2026-11-26)

`election.c_experience` (Text row: Experience) is read by nothing since the input became campaign capital. `GameState.xp_earned_total` is still kept and saved but read by nothing (strength reads campaign capital). The Balance row `Election: Max Experience` now caps the capital input; rename it to `Election: Max Capital` if you want the name to match. Remove only with Cameron's say-so.

- **Reward deltas on segments** (`segment_favorability`, the Segments tab Initial Favorability column, SGxx staff and item rewards): since P21 phase C segments are computed from standing and suit plays, so nothing the player sees reads these any more (2026-11-26).

## Left by the End of Week Payments wording (2026-11-29)

Text rows nothing asks for since the box and the breakdown read "None" or "##円": `office.week_payments_parts_none` ("Dues {dues} · Staff wages · none") and `office.week_payments_no_staff` ("Staff wages · none"). Remove only with Cameron's say-so.

## Cleanup pass (2026-11-29, Cameron: "Remove the cleanup candidates")

Cameron chose: the safe candidates, plus the finished working papers and the unused font; the schema-level ones stay listed.

**Removed (still in git history):**

| What | Detail |
|---|---|
| Dead code in `OfficeScreen` | `_text_size_button`, `_image_scroll_button`, `_image_pan_button`, `_menu_button`, `_supply_row`, `_staff_hired_row`, `_swipe_strip` with the `NEW_GAME_SQUARE*` constants, `STAFF_TOP_GAP`; `FloorVoteScreen._gold_rule`. |
| Scene panels nothing opens | `OrganisationsPanel`, `CardsPanel`, `DeckPanel` and `BackingPanel` (the scene nodes, their `@onready` lines and the `_deck_panel.confirmed` connection). |
| 30 Text rows (script: `tools/workbook/archive/cleanup_2026-11-29.py`) | `admin.chip_save`, `election.c_experience`, `event.delegate_who`, `floor_vote.projection_label`, `intro.title`, `office.backup_now`, `office.backup_made`, `office.backup_failed`, `office.backup_overwrite`, `office.backup_overwrite_confirm`, `office.organisations`, `office.your_record`, `rhetoric.coach_name`, `rhetoric.coach_name_jp`, `rhetoric.coach_title`, `venue.overhear_lead`, twelve `assign.*` rows (`already_theirs`, `family_max`, `give_to`, `item_caption`, `item_caption_one`, `max_line`, `outcome_line`, `refuse_blocks`, `refuse_locked`, `take_back`, `tile_nothing`, `why_line`) and the two payments rows `office.week_payments_parts_none`, `office.week_payments_no_staff`. |
| Working-paper folders (about 210 MB) | In `design/review/`: `director_shots_2026-11-17`, `p3_text_sweep_2026-11-17`, `p2_card_faces_2026-11-17`, `p4_information_2026-11-17`, `p9_ui_styles_2026-11-17`, `p12_level_preview_2026-11-19`, `hand_third_overlap_2026-11-19`, `card_play_spot_2026-11-19`, `p10_brand_b_2026-11-18`, `card_overlap_2026-11-19`, `report_2026-11-19`, `level_bonus_build_2026-11-19`, `level_bonus_outline_2026-11-19`, `resign_hold_2026-11-19`. |
| Zen Kaku Gothic New | The four font files and the `ZEN` constant. |

**Kept on purpose, with the reason:**

| What | Why |
|---|---|
| Shippori Mincho B1 | The Gladiator campaign skin's display face (`CampaignLook`); the earlier note was wrong that nothing uses it. |
| `design/proposals/img/` (74 MB) | The mock-ups and the UI-style PDFs Cameron supplied; code comments cite them (`LevelBriefingStyles.gd`) and the screens were built to them. They are references, not evidence screenshots. |
| `brand.hook`, `office.backup_restore`, `pressure.pick`, `pressure.picked`, `shop.supplies`, `how_to_play.campaign_1` to `_5`, `hint.*` rows | The exporter says nothing asks for them, but code builds their keys at runtime or tools read them. |
| `campaign.staff.title`, `campaign.staff.chain`, `campaign.van.price`, `directive.from`, `office.cosmetics_owned_heading`, `office.deck_ready`, `office.funds_buys`, `venue.responds_to` | Unused wording that was not on this list; left for Cameron to decide. |
| Code-built `RecordPanel`, `ElectionPanel`, `PartiesPanel` | Still the parents of live pop-ups (the law pop-up, the factors pop-up, the allies pop-up). |
| `VenueViews.speaker_row`'s `narration_lead` argument | Harmless; a line that wants a lead can still pass one. |

**Still listed, not removed (they change the workbook's schema or old saves; each needs its own go):** the unread workbook columns (`stages.win_pct`, `bar_value_kind`, `segment_check`; `shop.bonus_condition_1` and `_2`; `sanban` consequence cells; `cards`, `suits` and `opponents` reference columns; empty `bill_components` columns; Patron Bills request, accept and decline lines; the Venues Icon column), the Shop effect code and columns no item uses, `segment_favorability` and its saved field, `GameState.xp_earned_total`, and `SaveManager.LEGACY_MANUAL_PATH`.

## Text rows nothing shows any more (2026-12-03)

Struck from the Week's End and new-week screens at Cameron's word; the rows are kept until he says to delete them: `office.week_over_title`, `office.week_over_body`, `office.week_cost_heading`, `office.week_cost_relief`, `office.week_cost_settle`, `pc.fade_note`, `staff.week_paid`. `pc.fade_report` and `decay.week_meter` are still asked for by `GameState`, which builds the (hidden) fade lines.

## Text rows nothing shows any more, part 2 (2026-12-03)

Dropped from the venue line pop-up at Cameron's word; the rows are kept until he says to delete them: `venue.line_counter` ("Line {count} of {limit} today") and `venue.gossip_only` ("Gossip only. Nothing changes."). The 8-lines-a-day limit itself is unchanged; only the count is no longer shown.

## The station's tracks screen (2026-12-04)

The Sapporo Super Station is now one two-phase screen, so nothing opens the tracks screen any more. Kept until Cameron says to delete them: `VenuesController._show_tracks` (and `_tracks_panel`, `_station_on_tracks`), `VenueRules.tracks_background` (with its test), the picture `AREA_SUPER_STATION_TRACKS` if one exists, the Text rows `station.to_tracks`, `station.tracks_title`, `station.tracks_title_jp`, `station.tracks_blurb`, `station.back_concourse`, `station.concourse_hint`, and **the 50 overheard lines written for the tracks** (venue `VN06/tracks`), which can no longer be heard because nothing is gone to with the `tracks` screen. Cameron may want those lines moved to the concourse or heard when a train is chosen.

## Cleanup pass (2026-12-06, Cameron: "Work on clean up candidates": unused code and constants, the old tracks screen, dropped Text rows)

**Removed**

| What | Detail |
|---|---|
| 20 Text rows nothing asks for | `office.week_over_title`, `office.week_over_body`, `office.week_cost_heading`, `office.week_cost_settle`, `pc.fade_note`, `venue.line_counter`, `venue.gossip_only`, `campaign.staff.title`, `campaign.staff.chain`, `campaign.van.price`, `office.cosmetics_owned_heading`, `office.deck_ready`, `office.funds_buys`, `venue.responds_to`, `station.to_tracks`, `station.concourse_hint`, `station.tracks_title`, `station.tracks_title_jp`, `station.tracks_blurb`, `station.back_concourse` |
| The old tracks screen | `VenuesController._show_tracks`, `_tracks_panel` (the "StationTracksPanel"), `_station_on_tracks` and the "tracks" branch of `_enter_place`; `VenueRules.tracks_background` with its test; the "tracks" case of the screenshot tool |

**Kept on purpose (still used)**

| What | Why |
|---|---|
| `office.week_cost_relief`, `staff.week_paid` | A test asks for each (`test_followups_wage_and_resign`); removing them means removing that test too. Say the word. |
| `directive.from` | The Events screen shows it. |
| `pc.fade_report`, `decay.week_meter` | `GameState` still asks for them. |
| `SaveManager.LEGACY_MANUAL_PATH` | Not unused: it migrates an old manual save (`SaveManager.gd`, `tests/test_save_load.gd`). Dropping it means dropping that migration. |
| `GameState.xp_earned_total` | Saved and read in 11 places. |
| The 50 overheard lines for `VN06/tracks`, `OverheardLines`' tracks matching and the picture `AREA_SUPER_STATION_TRACKS` | Content for Cameron to decide: the lines can no longer be heard, because no screen is "tracks". |

**Reversed the same day (2026-12-06, Cameron):** the tracks screen is needed after all (trains on the tracks, car and plane on the concourse). Its code (`_show_tracks`, `_tracks_panel`, `tracks_background` and its test) and five Text rows (`station.to_tracks`, `station.tracks_title`, `station.tracks_title_jp`, `station.tracks_blurb`, `station.back_concourse`) are back, and the 50 tracks overheard lines can be heard again. Ignore those items in the lists above.

## The drawn campaign van (2026-12-06)

Cameron's van pictures (`assets/campaign/PCxx_VAN_1` to `_3`) replace it, so `van_samurai.svg` and `van_gladiator.svg` (and the SVG fallback in `CampaignSkinParts.van_picture`, with its name overlay) are only a fallback now. **Deleted 2026-12-06 (Cameron: "Delete the SVGs")**: the two SVG files and the fallback code. The skins' `art / van` tokens (US253, US298 in the UI Styles tab) are kept because the exporter requires the token; they no longer point at a file anything reads.

| Library Documents `LD01` and `LD03` (placeholders) | Batch M's upload asks to delete them now that LD14 to LD29 hold the real party platforms and histories (2026-12-07). They are hidden while their Note says DRAFT. Cameron, 2026-12-23: keep them. **Settled 2026-12-25:** Cameron asked for drafted content instead, so both are real pages now. |

## The Codex tabs are gone (2026-12-07)

| Candidate | Why |
|---|---|
| Text rows `codex.tab_desk`, `codex.tab_codex`, `codex.not_found`, `desk.done_today`, and `LibraryController._doc_row`'s sealed branch, the `TAB_CODEX` tab id kept for the Codex view | The Codex lists only found entries and has no tabs, so these may no longer be asked for. Not deleted; for Cameron's say-so. |

## The old vote-projection numbers (2026-12-07)

| Candidate | Why |
|---|---|
| `GameState.vote_unknown_percent` and `vote_briefed` (saved variables); `VoteProjection.split`, `narrowed_range`, `by_tier`; Text row `floor_vote.research_passive` | The vote reading (`VoteRead`) replaced the random Unknown share and the assistant's passive narrowing. Nothing reads them now except their own old tests. (The eight Balance rows `Vote Projection: Unknown ...`, `Research Assistant: Passive Points ...` and `Briefing Clears ...`, and the functions `lock_vote_unknown_percent` and `research_passive_points`, were **removed 2026-12-08 with Cameron's say-so**; they are in git history.) |

## Not a candidate: the 300 staff Floor Debate lines (corrected 2026-12-08)

TD3095 to TD3394 were Claude's 12-07 drafts of the staff briefings before each Floor Debate (speakers SF01 and SF08, replies by the player), six per stage. They are **not** whip lines. An earlier note here called them duplicate whip lines and suggested retiring them; Cameron corrected that (2026-12-08). Cameron then rewrote all 300 himself in his 2026-12-08 workbook, so nothing is left to decide here.

## Done 2026-12-16

Cameron approved removing superseded papers (and, later that day, the unreferenced `ICON_ART_PROMPT.md` and `ICON_PROMPT_AUDIENCE.md`): finished plans and prompts in `design/proposals/`, the 2026-10-18 balance audit, the 2026-11-20 chat prompt, `design/archive/` and the two older Content Expansion Templates. Still open: 23 old remote branches (`feature/*`, `fix/*`, `docs/*`, `claude/focused-rubin-dz896z`) are far behind `main` and their work is already in it; deleting them needs Cameron's say-so. `ICON_PROMPT.md` and `ICON_GENERATION_BRIEF.md` were removed too (2026-12-16, Cameron).

- **Text rows `travel.moved_line_research`, `travel.moved_line_media`, `travel.moved_line_district`** (2026-12-19): the lines now live in the Staff Roles tab's Moved Line column, so nothing asks for these rows. Safe to remove if Cameron agrees.

## The daily staff report (2026-12-24)

| Candidate | Why |
|---|---|
| `StaffAssignmentsView.report_rows` and Text rows `assign.report_*`, `dayreport.changed_heading`, `dayreport.change_line`, `dayreport.cause` | The staff's work is now told once, in the new week's report (`StaffWeekReportView`). Only an old test still calls `report_rows`. Not deleted; for Cameron's say-so. |

## The stance screen's old text (2026-12-24)

| Candidate | Why |
|---|---|
| Text rows `level_intro.bill_proponent`, `level_intro.party_*`, `level_intro.stakes`, `level_intro.stakes_topic` | The leaders' row now says each party's position, and the text about each stage won was removed at Cameron's request; nothing asks for them |
| Text rows `event.duration`, `event.duration.one` | An event's hours are now shown only in the card's top line (Cameron, 2026-12-24); nothing asks for them |

## Cleanup pass (2026-12-25, Cameron: "Review cleanup candidates to ensure nothing depends on those and then delete them if safe")

**Removed (still in git history).** Each was checked against scripts, scenes, tools and tests, and for keys built at runtime.

| What | Detail |
|---|---|
| 31 Text rows | The old daily staff report (`assign.report_*`, `dayreport.changed_heading`, `change_line`, `cause`), the Codex tabs (`codex.tab_desk`, `tab_codex`, `not_found`, `desk.done_today`), the old stance screen (`level_intro.bill_proponent`, `party_*`, `stakes`, `stakes_topic`), `event.duration` (and `.one`), `floor_vote.research_passive`, `travel.moved_line_*` (3), `office.week_cost_relief`, `staff.week_paid`, `caption.stage`, `reward.by_finish`, `reward.head_start`, `reward.standing`. The list is `tools/workbook/archive/cleanup_keys_2026-12-25.txt` |
| Code only old tests called | `StaffAssignmentsView.report_rows`; `VoteProjection.split`, `narrowed_range`, `by_tier`; `LevelRunner.progress_caption` and `variable_rewards`; `CharacterCodex.text_color_for`; the sealed branch of `LibraryController._doc_row` |
| Values nothing read | `GameState.vote_unknown_percent` and `vote_briefed` (an old save that has them still loads), the `special_bonus` flag in `SpecialEffects` |
| Pictures | `design/review/p14_remaining_screens_2026-11-20/img/` (21 MB): evidence for screens merged in November |

**Kept, because something depends on it:**

| What | Why |
|---|---|
| `segment_favorability` | The run still writes and saves it, and the economy tools track it |
| `xp_earned_total` | The playtest bot reads it |
| `SaveManager.LEGACY_MANUAL_PATH` | It brings an old manual save over |
| `GameState.buy_random_level` with Shop `level_tier`, and the Shop effects no item uses now | They work as soon as a workbook row asks for them |
| `_apply_time_decays` and `decay_interval` | A switch in the Balance tab (0 is off) |
| `LevelRunner.loss_penalties` | The briefing carries it in its data |
| `Ledger.can_*` | Their tests are the only cover for the rules under them |
| Workbook columns no script reads | They hold Cameron's own notes and the content team's files are laid out on them; removing a column changes the workbook's schema and needs its own go |
| LD01, LD03, `design/proposals/img/`, the audio plan, the ideas not built, the 17 papers the code cites | Kept by earlier decisions |
| 23 old remote branches | Not files or rows: ask Cameron separately |

**New candidates (nothing deleted):** Text rows `assign.office_has_it`, `assign.outcome_nothing`, `dayreport.attention_hint`, `dayreport.tasks_heading`, `staff.mentoring_body`, `stage.tag_listen`, `stage.tag_perform`, `trim.done`; the sealed look in `CodexViews.closed_scroll` with `codex.sealed`.

**2026-12-26, nothing deleted:** Text row `briefing.meta.one` (the briefing now counts arenas, meetings and votes with rows of their own).

**2026-12-28, nothing deleted:** Text rows no code asks for any more: `amendment.heading` and `amendment.parties`, `briefing.refuse_tickets`, `newweek.bar_line`, `newweek.bar_line_still`, `discard.chosen`, `battle.speaker_and_org`, `briefing.travel_by`, `station.where_title`, `briefing.travel_included_part`, `blunder.counter`, `blunder.progress`, `credibility.body`, `credibility.value`, `segments.line`, `segments.suit`, `segments.plays`, and `segments.orgs`.

**2026-12-28, after one way back, nothing deleted:** Text rows no code asks for any more: `ui.back_office`, `venue.screen_back`, `city.map_back`, `city.back_to_map`, `station.back_concourse`, `briefing.back_levels`, `codex.back_to_desk`, `desk.back`, `draft.back_to_orgs`, `event.heading_arrives`.

**2026-12-29, nothing deleted:** the "Response - Right" and "Response - Wrong" columns of the Visitor Questions tab (744 rows of older, short replies). The game falls back to them only when a question has no reply for the chosen letter, and every question has all four, so no player sees them.

**2027-01-01, nothing deleted:** Text row `venue.act_do_short`, which no code asks for since an activity's button says only "Do this".

## Left by the old default UI clean-up (2027-01-01): nothing deleted

- Text rows nothing shows any more: `living.object_events`, `living.object_results`, `living.object_promises`, `living.object_staff`, `living.object_marketplace` (Phone, Bookshelf, and the rest on the Yezo Office pins), `characters.detail_name`, and `characters.detail_name_jp` (the person's name is now the page's heading).

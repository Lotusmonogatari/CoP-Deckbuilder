# Code shape report (draft, a report only: nothing was changed)

Made by `tools/code_shape.py`. 293 scripts, 66,568 lines. Files over 1000 lines: 6. Functions over 100 lines: 26. Private functions nothing else mentions: 1.

## Files over the size limit

| Lines | File |
|---|---|
| 9673 | scripts/autoload/GameState.gd |
| 5685 | scripts/ui/OfficeScreen.gd |
| 2351 | scripts/autoload/DataDB.gd |
| 1967 | scripts/rules/BattleEngine.gd |
| 1792 | scripts/ui/BattleScreen.gd |
| 1025 | scripts/BattleSetup.gd |

## Longest functions

| Lines | Function | File | At line |
|---|---|---|---|
| 305 | _validate | scripts/autoload/DataDB.gd | 1916 |
| 203 | _kin_of | scripts/autoload/DataDB.gd | 283 |
| 167 | _show_influence_and_preview | scripts/ui/FloorVoteScreen.gd | 220 |
| 164 | load_all | scripts/autoload/DataDB.gd | 491 |
| 152 | _check_outcome | scripts/rules/BattleEngine.gd | 890 |
| 150 | _present_event | scripts/ui/OfficeScreen.gd | 1548 |
| 146 | _ready | scripts/ui/OfficeScreen.gd | 219 |
| 143 | evaluate | scripts/rules/StaffTasks.gd | 362 |
| 143 | _show_staff_profile | scripts/ui/OfficeScreen.gd | 4444 |
| 135 | _ready | scripts/ui/BattleScreen.gd | 151 |
| 127 | build_stage_for_slot | scripts/BattleSetup.gd | 154 |
| 123 | apply_event_choice | scripts/autoload/GameState.gd | 5284 |
| 122 | _on_end_turn | scripts/ui/BattleScreen.gd | 1475 |
| 120 | _open_draft | scripts/ui/OfficeScreen.gd | 5254 |
| 120 | _build_week_controls | scripts/ui/OfficeScreen.gd | 595 |
| 115 | finish_stage | scripts/autoload/GameState.gd | 6848 |
| 114 | popup_rows | scripts/ui/StaffAssignmentsView.gd | 523 |
| 113 | _draw | scripts/ui/StyleMarks.gd | 32 |
| 112 | apply | scripts/rules/SpecialEffects.gd | 74 |
| 111 | end_turn | scripts/rules/BattleEngine.gd | 579 |
| 109 | play_card | scripts/rules/BattleEngine.gd | 359 |
| 108 | reset_crisis_triggers | scripts/autoload/GameState.gd | 991 |
| 106 | setup | scripts/rules/BattleEngine.gd | 132 |
| 104 | _build | scripts/ui/Overlay.gd | 99 |
| 103 | start_battle | scripts/ui/BattleScreen.gd | 357 |
| 103 | _recipe_deck | scripts/rules/Ledger.gd | 487 |

## Private functions nothing else mentions (candidates only)

Check each by hand before it goes in `design/CLEANUP_CANDIDATES.md`: a name can be reached by a string that this search would only catch if the name is spelled out.

| Function | File | At line |
|---|---|---|
| _dues_report_rows | scripts/ui/OfficeScreen.gd | 1779 |

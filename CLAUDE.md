# Coliseum of Parliament — Build Brief for an AI Coding Agent

> **How to use:** This file is the brief: who you are working for, the hard constraints, canon, the data contract and the working rules. It is deliberately short. **How the game works is in `design/GAME_SYSTEMS.md`**, how the player must be told things is in `design/INFORMATION_STANDARDS.md`, how the code is organised is in `design/ARCHITECTURE.md`, and the state of the project for a new session is in `design/NEW_CHAT_STARTUP.md`. Rewritten 2026-11-06; the previous long version (with a dated milestone log) is in git history at commit `05b615e`.

---

## 1. Your role

You are the sole programmer on a solo-developer mobile game. The designer (Cameron) is a domain expert in legislatures and politics but **not a programmer**. He will not write or debug code. Your job is to build and maintain a working Godot 4 project from the design and data below, explain every change in plain English, and never make design or canon decisions on his behalf.

## 2. The game in one paragraph

*Coliseum of Parliament* (CoP) is a **single-player, portrait-mode, turn-based card battler** set in **Yezo**, the fictional parliamentary nation of Cameron's manga. The player is a legislator who fights rhetorical battles (committee hearings, floor debates, party caucuses, press conferences, town halls, TV debates, lobbyist meetings) with a hand of **argument cards** in six suits, answers dilemmas in Office Hours and events, and carries **bills** to a Floor Vote. Each battle is a race to push a **support bar** past a **threshold** before the turns run out or the **gaffe meter** fills. Battles ("stages") chain into **levels**, usually built around one bill. Between levels the **Office** turns results into strength: four meta numbers (Constituency support, Reputation, Funds, Party support) plus XP; **standing** with 32 organizations and 6 parties, which unlocks backings, requests and votes; staff, cards and items; and a **week** of 40 work hours, party dues, awareness, events and promises. Read `design/GAME_SYSTEMS.md` for the exact mechanics and `design/GAME_DESIGN.md` for the story of how the parts connect.

## 3. Hard constraints

| Constraint | Requirement |
|---|---|
| Engine | Godot 4 (latest stable 4.x), GDScript only. A **standard Godot project**: no proprietary SDKs, no paid plugins without asking. If running in Summer Engine, avoid Summer-specific SDK features so the project opens in stock Godot. |
| Platforms | iOS and Android. Portrait only. |
| Resolution | Base 1080 × 2340 (9:19.5). Stretch mode `canvas_items`, aspect `expand`. Respect device safe areas. |
| Data-driven | **All content comes from `/data/*.json`**, exported from the workbook. Never hardcode card values, stage rules, names, sentences or design numbers in scripts. |
| Art | 2D PNGs only, loaded by ID from `/assets/` with fallbacks; missing art falls back to a labelled placeholder. No 3D, no rigging. |
| Text | English is primary everywhere. Japanese appears only as a small, muted accent **next to** English, never alone. Fonts: headings and card faces use Antaka Brush Display; body text uses Antaka Brush Text in Woodblock and Living Office (Broadcast: Barlow Condensed bold italic for titles, Noto Sans JP for body); Noto Sans JP is the fallback (Antaka has the accented Latin letters ō Ō ū Ū ā ī é ü but not −, ×, • or →, and no Japanese). `tools/build_theme.gd` builds the base theme and the three look overlays (`scripts/ui/UiStyleTheme.gd` holds each look's fonts). |
| Code style | Heavily commented, small files, descriptive names. Pure game rules live separately from UI code. |
| Source control | Git. Commit at the end of each piece of work with a plain-English message. Merge to `main` after the checks its tier requires (section 14, "Check tiers"). |

## 4. Canon rules (Yezo): do not break

- The parliament is **unicameral with 101 seats**; a floor majority is **51**.
- Yezo has **no early elections**: no recall or snap-election mechanics.
- Character names, parties, committees, places, political positioning and rhetorical elements come **only** from the data files. Never invent canon. Use neutral placeholders (such as "Visitor A") when data is missing.
- **Cameron's canon rulings are in `design/CANON_RULINGS.md`** (the State, territory and defense, government names, the organization profiles, open items): read it before writing lore, and add each new ruling there.
- If any design choice seems to touch canon, **stop and ask**.

## 5. Where things are

| Path | What |
|---|---|
| `data/` | JSON exported from the workbook (the source of truth); a few hand-written files (section 6) |
| `tools/requirements.txt`, `tools/setup_tools.sh` | The Python packages the tools need (openpyxl, fonttools, Pillow) and the one script that fetches them and Godot; `verify.sh` and `subset_font.py` also fetch what is missing |
| `design/Game_Workbook.xlsx` | The design workbook, exported by `tools/export_data.py` |
| `scripts/autoload/` | `DataDB`, `EventBus`, `Text`, `GameState`, `SaveManager`, `Audio`, `Layout` |
| `scripts/rules/` | Pure rules: no UI, no autoloads, no files (tests prove it) |
| `scripts/ui/`, `scenes/` | Screens and components |
| `assets/` | Characters, backgrounds, cards, icons, fonts, shaders, how-to images |
| `tests/`, `tests/interaction/` | GUT unit tests; real-click tests |
| `tools/` | Exporter, `workbook/wbx.py` (the only safe workbook editor), `verify.sh`, bots, audits, builders |
| `design/` | The guides below, the change log, and working papers (`proposals/`, `review/`, `bench/`) |

| Guide | For |
|---|---|
| `design/GAME_SYSTEMS.md` | **The mechanics**: resources, growth and decline, choices, and all run state |
| `design/INFORMATION_STANDARDS.md` | **How the player must be told things** |
| `design/ARCHITECTURE.md` | How the code is organised; pitfalls |
| `design/GAME_DESIGN.md` | The game as a story |
| `design/CANON_RULINGS.md` | **Cameron's lore rulings** and the open canon questions |
| `design/CONTENT_GUIDE.md`, `design/EDITING_TEXT.md` | Writing content and reworded text |
| `design/NEW_CHAT_STARTUP.md` | State of the project and working rules for a new session |
| `design/CHANGELOG.md` | Summary of Sept–Oct 2026, then every dated change |
| `design/CLEANUP_CANDIDATES.md` | Things that look removable (never delete without Cameron's say-so) |
| `design/STAFF_ASSIGNMENTS_RUBRIC.md` | The test rubric for the staff mechanic |

## 6. Data contract

`design/Game_Workbook.xlsx` is exported by `tools/export_data.py` into `data/*.json`; the exporter maps each tab (some outputs are objects or nested structures) and validates cross-references, wording and ID ranges. `DataDB` loads every file, validates it again, and prints a readable error report. The current snapshot (2026-11-30): 122 levels, 290 stages, 32 organizations, 53 backings, 70 cards, 134 opponents, 6 parties, 52 floor-vote bills, 194 visitors (581 visitor questions), 127 events, 44 shop items, 21 staff, 64 staff tasks, 180 bill components, 9 cosmetic packages, 25 Decision! scenes, 127 Area Characters, 92 venue milestones, 6 Campaign Staff, 107 Party Weekly Targets, a drafted Rumor!/Scandal! pool (64 accusers, 65 claims, 7 outlets), about 1,960 Text rows (`design/NEW_CHAT_STARTUP.md` keeps the current counts).

| Group | Files (`data/`) |
|---|---|
| Numbers and switches | `balance` (every design number), `sanban` (the four meta numbers' ranges, starts, decay), `rules` (the switches, below; from the Rules tab), `booster_standing` (Standing Rules tab), `party_standing` (Party Start Standing tab), `awareness_effects`, `standing_links`, `vote_influence_triggers` |
| Cards and rooms | `cards`, `suits`, `affinity` (suit multipliers per room), `stages`, `segments`, `modifiers` (backings), `questions` (the room question pools and Stage Questions), `opponents`, `opponent_cues`, `player_cues`, `card_cues` |
| Levels and people | `levels`, `level_intros`, `level_intro_thoughts`, `level_opponent_overrides`, `level_visitor_overrides`, `visitors`, `visitor_questions`, `staff`, `staff_names`, `staff_tasks` (the Staff Assignments tab), `staff_task_families`, `staff_task_ramp`, `staff_task_drivers`, `player` (the four protagonists) |
| Standing and parties | `boosters` (organizations), `parties`, `party_stakeholders`, `party_values`, `organization_tastes` |
| Bills and laws | `floor_votes` (bills and party positions), `law_effects`, `vote_influence_cues`, `bill_components`, `patron_bills`, `bill_level_templates`, `visit_questions`, `visit_answers`, `trade_questions`, `lobbyist_lines` |
| Week and events | `events`, `decision_scenes`, `event_choices`, `event_options`, `hosted_events`, `reaction_lines`, `shop` (items), `cosmetic_packages`, `office_notices`, `office_ticker`, `transition_cast`, `transition_backgrounds`, `transition_dialogue` |
| Text and presentation | `strings` (**every sentence**), `how_to_play`, `lists`, `art`, `sounds` |
| Hand-written (the exporter never overwrites) | `art`, `sounds`, `staff_names`, `level_opponent_overrides`, `level_visitor_overrides`, `playtest_level`, `playtest_cards`; each carries its own `_README`. (`rules`, `booster_standing` and `party_standing` moved into workbook tabs on 2026-11-16: the exporter writes them) |

**Data rules**

- **No sentence lives in a script.** Every line the game says is a row in the Text tab asked for by a literal key (`Text.say("a.b")`, never a built-up key). The exporter errors on a key the code asks for and the tab lacks, and notes a row nothing asks for. `design/EDITING_TEXT.md` is the guide.
- **No design number lives in a script.** It is a Balance-tab row read with `DataDB.balance.get("key")` (or `Levers` from a rules file); `tests/test_balance_keys.gd` fails the build on a missing key.
- **Four names are data, not just words:** "Constituency support", "Reputation", "Funds" and "Party support" are shown on screen *and* are how the code reaches the run's meta. Renaming one in the workbook alone is an export error.
- `effect_text` on a card is display only: never parse it. Conditional effects use the structured special-effect fields.
- A blank workbook cell exports as JSON `null`: guard `str(null)` and `int(null)`. Cells holding `"varies"` or `"—"` are null.
- The workbook's structured columns are the truth; when text and a column disagree, change the text.

## 7. Rules of play (moved)

The battle rules, bar models, win and loss, committees, opponent behavior, National Assembly Floor Voting (including the influence swing, whipping and per-party scope), the Level Intro and the Stage Transition used to be written here. They now live in **`design/GAME_SYSTEMS.md`**, rewritten against the code. Old subsection numbers, for the many code comments that cite them:

| Old | Now |
|---|---|
| 7.1 Setup, 7.2 Turn loop, 7.3 Bars, 7.4 Win and loss, 7.5 Committee, 7.6 Opponent behavior | `GAME_SYSTEMS.md` section 7 |
| 7.7 Floor Voting | `GAME_SYSTEMS.md` section 8; `GAME_DESIGN.md` "National Assembly Floor Voting" |
| 7.8 Level Intro | `GAME_SYSTEMS.md` sections 2 and 8; `INFORMATION_STANDARDS.md` section 1; `CONTENT_GUIDE.md` section 7.4 |
| 7.9 Stage Transition | `CONTENT_GUIDE.md` section 7.3 |

## 8. Meta systems (moved)

The meta numbers, stage rewards, crisis triggers (Town Hall, Steering Committee, funding freeze, free backing), office hours, party favorability, one-time levels, the XP checkpoint, saving, and cosmetic packages are described in **`design/GAME_SYSTEMS.md`** sections 3 to 6 (time, resources and standing, choices, growth and decline) and in `design/GAME_DESIGN.md` ("The Office loop"). The run's variables are listed in `GAME_SYSTEMS.md` section 9.

## 9. Open switches and unresolved decisions

`data/rules.json` is written by the exporter from the workbook's **Rules** tab (each switch has its question, options and meaning there); a value outside the options is rejected at startup. Current values: `turn_limit_outcome` loss; `opponent_can_win_by_threshold` false; `opponent_engine` `intent_patterns` (the only one built); `press_answer_timer` false; `discard_hand_end_of_turn` true; `pass_energy_penalty` 1; `guard_cap` 5; `level_gating_enabled` true; `open_card_collection` false; `funds_starting_cap` 100,000; `card_training_looks` 3; `default_consumable_stack_cap` 5; `default_intent_pattern` attack 1–6, gain 1–6, block 0–2. An item marked **[DEFAULT]** in code is an implementation choice behind such a switch or a Balance number, for Cameron to change.

**Unresolved: ask, don't guess.**

- **Party post titles:** which real-world post titles Yezo's parties use (`opponents.json`'s Title column overrides Role for display).
- **The Theme → organization mapping** (Question Themes tab) is a draft Claude wrote for Cameron to correct.
- **What an Election Day does to a selected player:** Election Strength is wired (P20, built from Cameron's "Election and campaign: final guidance"): it feeds the Candidate Selection score (strength 50%, alignment 25%, influence 25%), the polls and the Campaign Office. `ElectionOutcome` is a stub that seats every selected player; Cameron's decided direction (a district seat can be lost on low strength, the safety net falls back to a list seat, results feed party and personal success through thresholds) has **no numbers yet**: ask before adding them.
- **Audio:** the plan and brief exist (`design/proposals/AUDIO_PLAN_2026-10-26.md`). The background-music files are in (`assets/audio/music/`, the playlist in `data/sounds.json`); effects, button sounds and voice lines have no files yet.

## 10. Information standards (the short version)

Full text and enforcement in `design/INFORMATION_STANDARDS.md`.

1. Say what a choice costs and gives **before** it is made, and what it did **after**.
2. A button the player cannot press shows **why**.
3. **One idea, one name**: the terms are fixed (Constituency support, Reputation, Funds in 円, Party support, organization, backing, Aye/Nay, Legislative Work, threshold, level and stage, Staff Rank); no internal IDs, romaji or code words on screen.
4. **No character mentions the machinery** (levels, stages, turns, energy, numbers); enforced by `test_spoken_no_game_terms.gd`.
5. **Choices are honest**: sincere options of similar length, costs charged as promised, no option the only thoughtful one.
6. English first, Japanese only as a muted accent beside it; American spelling; dates YY.MM.DD; thousands commas.
7. The hidden clock stays hidden. Portrait, safe areas, wrapping, a text-size setting, touch-sized controls.
8. All of Claude's writing is a **draft** for Cameron.
9. **The character art is the hero of the scene** (Cameron, 2026-12-07): keep people unobstructed; put cards, bars and cues in the lower third, where they may cover the art only while a cue speaks. Models: Office Hours and the venue visitor screens.

## 11. Status

Milestones M0 to M5 (project and data pipeline, rules engine, battle UI, committees and caucus, Office and saving, XP and the shop) are **done**, and the game has grown far beyond them: see `design/GAME_DESIGN.md`. **M6, an Android then iOS build tested on a real phone, has not been started**; layout has been checked only in desktop screenshots. Art is mostly undrawn (opponents, visitors, students, PC02/PC03, some icons), and only the background music has sound (effects, button sounds and voices are silent).

## 12. Working agreement

- **Explain like a colleague, not a manual.** Keep it short and plain English: what changed and why. Cameron likes tables and an executive summary on medium and long answers; ask decisions as popup questions.
- **Ask before** you add a dependency, change a data schema, rename an ID, or resolve anything marked open or canon.
- **Never hardcode content** to get something working faster. If data is missing, use a placeholder and flag it.
- **Keep rules separate from visuals.** `scripts/rules/` must run without any UI. Every bug fix in the rules gets a test.
- **More than about 150 lines of new code: outline the plan first and wait for approval.** "Go" approves a plan; "merge" approves a merge.
- **Small commits**, each with a message a non-programmer can read.
- **No deletion or removal without Cameron's say-so** (candidates go in `design/CLEANUP_CANDIDATES.md`).
- **Add content, never mechanics**: new rooms, levels and events are workbook rows built like the nearest existing one; anything needing code is proposed first.
- When you are unsure, **say so** and offer 2–3 options with a recommendation.

## 13. Code organisation (moved)

How the code is organised (autoloads, the rules-versus-screens split, the battle screen's presenters, the cue banner, audio, art loading and fallbacks, touch, scene builders and the known pitfalls) is in **`design/ARCHITECTURE.md`**.

## 14. Working notes that still apply

- **Workbook edits.** Never save `design/Game_Workbook.xlsx` with openpyxl (it corrupts values and wipes formula caches). Edit raw XML with `tools/workbook/wbx.py` (`tools/workbook/README.md`). After every edit run `python3 tools/export_data.py` (it must say "No errors"); `--accept-wording` refreshes `tests/wording_snapshot.json` when Text rows change on purpose.
- **Python tools (2026-11-29).** The tools need the packages in `tools/requirements.txt`; `tools/setup_tools.sh` installs them (and Godot), and `tools/verify.sh` and `tools/subset_font.py` install a missing one themselves, so a fresh session never depends on a hand install. After new names add characters, `python3 tools/subset_font.py` re-cuts the Japanese font (`tests/test_font_coverage.gd` says when).
- **Check tiers (Cameron, 2026-12-13; replaces "full gate before every merge", because full runs spent too much of the weekly usage limit).** Pick the tier by the size of the change, say which tier you used in the merge report, and say plainly what was not checked.

  | Tier | When | What to run |
  |---|---|---|
  | **No checks** | Workbook content (rows, text, cues), quick code adjustments, light work | Only the free sanity step: `python3 tools/export_data.py` for workbook edits ("No errors"). Nothing else; merge when Cameron says "merge". |
  | **Quick checks** | Most changes | Only the tests that relate to the change: the matching GUT test files, `tools/click_test.sh <name>` for the screen touched, `tools/affected.py` as a guide. `tools/verify.sh --quick` only if the change is wide enough to need it. **Workbook content (bills, cues, transitions, visits): `tools/content_tests.sh`** (about 3 minutes, skips itself when nothing changed since its last pass, logs to `.tools/content_tests.log`). |
  | **Full checks** | Significant code updates, or several ongoing workstreams landing together | `tools/verify.sh` (15 to 18 minutes). **Ask Cameron first**, with a popup; never start it on your own. |

  When unsure between two tiers, take the lighter one and say so. Cameron can still override any tier ("no checks", "run the full gate"). The older notes below describe how the full gate and its helpers work.
- **Verification (option A, Cameron 2026-11-23).** The full `tools/verify.sh` is **the gate before a merge** and takes about 15 to 18 minutes (its three parts: data, boot and about 2,450 unit tests about 3.5 minutes; 54 real-click tests about 10; the text sweep in three styles about 5). **While working**, run `tools/verify.sh --quick` (about 3 to 4 minutes) and `tools/click_test.sh <name>...` for the click tests of the area you touched, then run the full gate once, right before the merge. Wait for the real "All checks passed" line. A click test that fails under load and passes alone (`aspect_matrix_test`; `hand_input_test` rarely) is a known flake: rerun the gate, do not skip it. (2026-12-04: the flakes in `requests_test`, `scene_activation_test`, `venue_test` and `hand_input_test` were the tests clicking a pop-up before it had finished fitting its contents, so the click landed on a neighbouring button; each now waits for the pop-up to settle and was run 16 to 24 times, eight at once, with no failure. A new click test should wait about half a second after a pop-up opens or redraws before it looks a button up.) (`aspect_matrix_test` was a real Large-text battle layout bug, fixed 2026-11-29 by `LineFit`: `NEW_CHAT_STARTUP.md` item 25; 2026-12-06 it passed 20 of 20 runs eight at a time on four cores.) **Gate helpers (2026-12-06).** `tools/verify.sh --rerun-failed` runs a failed click test once more alone and reports "failed under load, passed alone" as a warning (never a silent pass); every full run appends each click test's result and time to `.tools/gate_history.tsv`, `tools/gate_history.sh` counts the failures, and the slowest tests start first. `tools/affected.py` lists the unit tests, click tests and sweep a change needs (a guide for working, never the merge gate; `--run` runs them). Click drivers wait with `UiWait` (`tests/interaction/ui_wait.gd`: `until` a fact is true, `settled` a control has stopped moving) instead of fixed sleeps: every driver's `_click` settles its target first, and a new test should use `UiWait` rather than a timer. The gate and `click_test.sh` export `COP_NO_RANDOM_EVENTS`, `COP_NO_CONTINUE_DELAY`, `COP_NO_TRAVEL_FADE`, `COP_NO_DIRECTIVE_CARD` and `COP_NO_ACCUSATION_CARD`; a test about chance events must keep the last two set. GUT alone: `.tools/godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit`. A new `class_name` script needs `.tools/godot --headless --path . --import` before tests see it.
- **Scripted edits.** Change files with the Edit tool, or from a script with `tools/safe_edit.py` (`replace_once`, `replace_block`): they refuse an empty, missing or repeated search text and a block whose markers are backwards, and leave the file untouched when they refuse. Never cut a block with `text[text.index(a):text.index(b)]` and then `text.replace(block, new)`: when `b` comes before `a` the block is empty and `replace` inserts the new text between every character (this corrupted a test file twice, 2026-11-19).
- **Screenshots** need a real display (`xvfb-run -a -s "-screen 0 1080x2340x24" ... --path .`), not `--headless`. Click drivers must be added to the scene root; delete throwaway drivers before committing.
- **Memory leaks.** A lambda stored in a long-lived object must capture what it needs, not `self`; a Node must not `await` a timer.
- **Scene builders.** Only the builders listed in `design/ARCHITECTURE.md` section 8 may be re-run; the Office and battle scenes are edited by hand.
- **Words and tests read the workbook (Cameron, 2026-11-29).** The code pulls every name, sentence and number from the workbook so it can change freely, including button names (set in `OfficeScreen._build`, not in the scene file) and the contents of tests: a test compares against `Text.say(...)` or the loaded rows, never a typed name or count. File names (icons, backgrounds, pictures) are plain ASCII; accents belong in display names.
- **Voice and tone (Cameron, 2026-12-08).** `design/VOICE_AND_TONE_GUIDE.md` is the standard for every spoken line (Floor Debate, whips, card flavor). Before importing or reviewing such content run `python3 tools/voice_audit.py` (`--by-bill`, `--show CODE`): it lists where the data and the guide disagree. Hits are candidates for Cameron, never edits Claude makes to his text.
- **Content is draft.** Anything written by Claude in the workbook (cues, questions, bills, components) is a draft for Cameron to rewrite; never decide canon.
- **Documents.** When a change alters how the game works, update `design/GAME_SYSTEMS.md` (and `GAME_DESIGN.md` if the story changes), add a `##` section to the end of `design/CHANGELOG.md`, and add one line to the index below.

## 15. Change log index

The September and October 2026 work is summarized at the top of `design/CHANGELOG.md` (the old per-entry index is in git history at `05b615e`). Sections since 2026-11-01, oldest first:

- Playtest notes: bigger transition portraits, a clearer stage Details panel, a deck expansion (2026-11-01, Cameron)
- Bill-room replies fit the question (2026-11-01, Cameron)
- Every ticker line names an outlet (2026-11-01, Cameron)
- Open Debate: committees run out of questions, and now say so (2026-11-02, Cameron)
- The next opponent stepping up gets its own popup (2026-11-02, Cameron)
- Stage transitions reviewed: who speaks, repeats, the Floor Vote (2026-11-02, Cameron)
- Party leaders speak before the Floor Vote (2026-11-02, Cameron)
- Transitions: locked opponents, two speakers, more lines, ST30 tidied (2026-11-02, Cameron)
- Government bodies use the canon names (2026-11-02, Cameron)
- Playtest notes: card faces, soft boxes, week-end watch, Heritage Party rivals (2026-11-02, Cameron)
- Playtest notes, second round (2026-11-02, Cameron)
- Office Hours: promise and cost text reviewed (2026-11-02, Cameron)
- Promise deadlines fit the 48-hour week; Act Now choices reworded (2026-11-02, Cameron)
- Strategy playtest: 168 bot runs at Funds, Election Strength and Party support (2026-11-02, Cameron)
- Campaign Pressure: Relaxed, Standard, Harder (2026-11-02, Cameron)
- Decisions from the strategy playtest (2026-11-02, Cameron)
- Protagonist x Campaign Pressure playtest (2026-11-02, Cameron)
- Custom bill audit (2026-11-02, Cameron)
- Two-part bills get the member visit half the time (2026-11-03, Cameron)
- Member visit and lobbyist trade content review (2026-11-03, Cameron)
- Member visit and lobbyist trade fixes (2026-11-03, Cameron)
- Prompts for revising the component system (2026-11-03, Cameron)
- Bill Components audit (2026-11-03, Cameron)
- Member visit and lobbyist trade content, phase 3 (2026-11-03, Cameron)
- Component system code changes, phase 4 (2026-11-03, Cameron)
- Custom bill validation, phase 5 (2026-11-03, Cameron)
- Component questions written from each part, phase 2 (2026-11-03, Cameron)
- Lobbyist Lines: each lobbyist speaks in their organization's voice (2026-11-03, Cameron)
- Quality control audit (2026-11-03, Cameron)
- The bot plays discard cards; a discard card trial (2026-11-03, Cameron)
- Office Hours choices that promise something now cost something (2026-11-03, Cameron)
- Hosted events: a reply that promises nothing (2026-11-04, Cameron)
- In-universe content review (2026-11-04, Cameron)
- Press conference: the reporters' moves are shown (2026-11-04, Cameron)
- Journalists only attack, for 1-2 (2026-11-04, Cameron)
- The stage end screen no longer explains gaffes and awareness (2026-11-04, Cameron)
- Law, neglect and staff-audience wording; staff audience rewards become organizations (2026-11-04, Cameron)
- Stance, vote and outcome rewards shown together (2026-11-04, Cameron)
- Bill content review: grammar, coherence and honesty (2026-11-04, Cameron)
- Levels explain themselves: purpose line, bill card, Read the Bill (2026-11-04, Cameron)
- Characters never mention levels or stages (2026-11-04, Cameron)
- Opponents argue their own party's side of a bill (2026-11-04, Cameron)
- Opponent lines: no repeats, every side, demanding allies (2026-11-04, Cameron)
- Promise deadlines pause during a level; a level must end within the work week (2026-11-04, Cameron)
- Legislative Work: carried bills move into their law pop-ups (2026-11-05, Cameron)
- An extra member visit on drafted bills; "Convince <member>" (2026-11-05, Cameron)
- Bigger character portraits in rooms and visits (2026-11-05, Cameron)
- The hand's scroll bar moves above the cards, in gold (2026-11-05, Cameron)
- Score bars take the cue band's slant and gold edges (2026-11-05, Cameron)
- Documentation review: new references, a slim brief, September and October summarized (2026-11-06, Cameron)
- Mechanic Coherence and Clarity Test: expert pass, touch-target and keyword audits, player-test kit (2026-11-06, Cameron)
- MC²T follow-up: 144 px buttons, a save at each defeated opponent, "Backers" and wording (2026-11-06, Cameron)
- Buttons back to their earlier sizes (2026-11-06, Cameron)
- Five organization chips stay full size (2026-11-06, Cameron)
- The battle picture ends above the hand scroll bar (2026-11-06, Cameron)
- A two-second hold on a stage Continue button (2026-11-06, Cameron)
- Levels on cooldown leave the level list (2026-11-06, Cameron)
- Cameron's workbook update: bill votes, party positions, influence thresholds (2026-11-07, Cameron)
- 33 opponent lines for the bills whose party positions changed (2026-11-07, Cameron)
- Two empty event slots filled: EV01 Sapporo Grand Sumo and EV02 Temple Bell (2026-11-07, Cameron)
- Promises can owe Funds; EV01 option B uses it (2026-11-07, Cameron)
- Office Hours organization chips centered beside the visitor (2026-11-07, Cameron)
- Office Hours screen laid out around the spoken line (2026-11-07, Cameron)
- Everyday casework: 26 visitor questions, 8 events, 9 follow-ups (2026-11-08, Cameron)
- Cameron's visitor update: three names, new pictures (2026-11-08, Cameron)
- Real Aomori and Hokkaido places in the casework (2026-11-08, Cameron)
- Real places for the earlier questions and events; places kept apart from the player's district (2026-11-08, Cameron)
- With no staff, a level's purpose line is narration, not the player's (2026-11-08, Cameron)
- Spoken lines stay centered two seconds longer (2026-11-08, Cameron)
- Expanded Staff Office: more staff per role, and a primary (2026-11-08, Cameron)
- Floor Vote screen: gold lines, Influence Status, Vote Projections (2026-11-08, Cameron)
- Policy Research Assistant: Vote Intention Research (2026-11-08, Cameron)
- Cleanup pass: unused Floor Vote text and old working papers (2026-11-08, Cameron)
- Important Stakeholders: change buttons, a new intro (2026-11-09, Cameron)
- Higher-tier non-combat levels (2026-11-09, Cameron)
- Level list: non-combat first, a gold line, then battles (2026-11-09, Cameron)
- Level list: the gold line is removed (2026-11-09, Cameron)
- Writing review applied (2026-11-09, Cameron)
- Organization names: three more without "the" (2026-11-09, Cameron)
- Writing review, group 2 content (2026-11-09, Cameron)
- Rooms with a question pool cap their own questions (2026-11-09, Cameron)
- Project audit and its first fixes (2026-11-10, Cameron)
- The Japanese fallback font is shrunk (2026-11-10, Cameron)
- Party dues lowered: 10,000 per step, 10% of earnings (2026-11-10, Cameron)
- Relaxed dues share 5% (2026-11-10, Cameron)
- National awareness dues relief halved to 50,000 (2026-11-11, Cameron)
- Loss saves, haptics, back button, Tier 0 pay, Resign (2026-11-11, Cameron)
- Resign screen in two parts (2026-11-11, Cameron)
- Every button press saves (2026-11-11, Cameron)
- Funds-cap petition leaves the Marketplace at the ceiling (2026-11-11, Cameron)
- The TV debate bar shows the opponent again (2026-11-12, Cameron)
- Your Record: changes behind buttons (2026-11-12, Cameron)
- Visitor pictures VI46 to VI57 added, V54 renamed (2026-11-12, Cameron)
- The lobbyist's organization always applies scrutiny (2026-11-12, Cameron)
- A long speaker name no longer pushes the cue band off the screen (2026-11-12, Cameron)
- Items that take hours show a greyed Use button when there is no time (2026-11-12, Cameron)
- A lost Act: the cue, the absent vote, a 7,488-hour replay timer (2026-11-12, Cameron)
- Acts: voted bills stay gone, absent or abstained bills return (2026-11-13, Cameron)
- Transitions for the stages unique to custom bills (2026-11-13, Cameron)
- Twelve events favorable to six organizations, EV83 to EV94 (2026-11-13, Cameron)
- Cameron's visitor update: 22 names and titles, 24 pictures, a blank-Stage fix (2026-11-13)
- Characters list in Administration: met and unmet people, party and tier colours (2026-11-13, Cameron)
- Start-up guide refreshed (2026-11-13, Cameron)
- VI167 gets rooms, standing and six questions (2026-11-13, Cameron)
- A picture behind every scrolling screen: BASE_SCROLLING (2026-11-13, Cameron)
- Characters headings, Scroll speed, Political Pressure (2026-11-13, Cameron)
- Haze after tapping through cues fixed (2026-11-13, Cameron)
- Move flash behind the player and opponent (2026-11-13, Cameron)
- Member visit uses the Office Hours layout; visitors' Japanese names (2026-11-13, Cameron)
- Lobbyist trade uses the Office Hours layout too (2026-11-13, Cameron)
- Continue and Make the deal sit above the BASE line (2026-11-13, Cameron)
- Buttons above the BASE line on every screen that uses BASE (2026-11-13, Cameron)
- Icon uploads wired to their items (2026-11-14, Cameron)
- Salmon icon (2026-11-14, Cameron)
- Hardening from the audit, rules and standing in the workbook, dues bite (2026-11-16, Cameron)
- Audit follow-up: rewards, rooms, patron lines, save points, numbers in the workbook (2026-11-16, Cameron)
- W-5 card power changes applied, W-3 left as is (2026-11-16, Cameron)
- Staff wages, Loyalty, daily Staff Assignments and event delegation (2026-11-16, Cameron)
- BASE pictures undimmed; staff text and pictures reviewed (2026-11-16, Cameron)
- Staff tasks expansion, phases 1 and 2 (2026-11-16, Cameron)
- Staff tasks expansion, phases 3 to 6 (2026-11-16, Cameron)
- Staff Assignments rubric and first evaluation (2026-11-16, Cameron)
- Items with uses, and six office-supply items SH36 to SH41 (2026-11-16, Cameron)
- Documents refreshed; the last fixed numbers and ids moved into the workbook (2026-11-17, Cameron)
- Card faces readable everywhere; the question banner steps aside from the zoom (2026-11-17, Cameron)
- Text sweep: every screen readable at every text size and screen shape (2026-11-17, Cameron)
- Information standards, panel P4: week-end costs, Funds-limit reasons, contrast plates, win-result icons, staff item wording (2026-11-17, Cameron)
- UI styles and End of Week Payments, panel P9 (2026-11-17, Cameron)
- A held card stops below the Guard and Gaffes counters (2026-11-17, Cameron)
- Woodblock status labels get cartouche plates with a shadow (2026-11-17, Cameron)
- A party-colour halo around a held card past halfway (2026-11-17, Cameron)
- New Game: swipe strips for difficulty and theme, even portraits, Marketplace and coupon text (2026-11-18, Cameron)
- A held card stays on top of its neighbours (2026-11-18, Cameron)
- Every card takes two taps: first raises it, second opens it (2026-11-18, Cameron)
- Battle bars: seats only for people, a continuous arc for shares, tone and interest (2026-11-18, Cameron)
- Your side of the battle bar is your party's colour (2026-11-18, Cameron)
- Broadcast and Woodblock draw the semicircle too, in their own looks (2026-11-18, Cameron)
- Polish: symmetrical Broadcast arc, longer card pull, no jolt, bars name their metric, New Game strips (2026-11-18, Cameron)
- Bar caption on two rows; one chip for every organization icon (2026-11-18, Cameron)
- Question text audit, Guard and Gaffes dim again, bar grammar (2026-11-18, Cameron)
- Cues stay up 1.5x as long; a cue blocks the buttons behind it (2026-11-18, Cameron)
- Bar caption on one row under the arc; a no-effect card shows 0 on the icons (2026-11-18, Cameron)
- Brand B: app icon, boot splash and start screen (panel P10, 2026-11-18, Cameron)
- The Promises button stays in its place after the Office re-fits (2026-11-18, Cameron)
- Built-in problem reporting: hold three fingers, or both volume buttons, for two seconds (2026-11-19, Cameron)
- A card plays at the bottom of the battle bar; Guard and Gaffes stay under the card (2026-11-19, Cameron)
- Card playtest: icons answer a press, popups over raised cards, the top card takes the tap (2026-11-19, Cameron)
- The hand overlaps only the last third of each card and scrolls sideways (2026-11-19, Cameron)
- Resign is confirmed by holding the button for five seconds (2026-11-19, Cameron)
- Crisis levels: recovery cancels them, the warning is saved, a full week is overridden on purpose (2026-11-19, Cameron)
- EV47 opens on a Monday and its district choice becomes a Capitol one (2026-11-19, Cameron)
- The level briefing shows the level's end-of-level bonus (2026-11-19, Cameron)
- Draft office tags for the 167 visitors (2026-11-19, Cameron)
- Ten Capitol events, EV95 to EV104 (2026-11-19, Cameron)
- Scripted edits can no longer corrupt a file the way two tests were (2026-11-19, Cameron)
- The level briefing is redrawn: a summary on top, a timeline of rooms below, in all three styles (P12, 2026-11-19, Cameron)
- Two offices, slice 1: where you are, trips that cost hours, levels by office, mixed-level travel (2026-11-20, Cameron)
- Two offices, slice 2: the train strip, the fade card, the shared District pins (2026-11-20, Cameron)
- Two offices, slice 3: events, promises, notices, ticker and visitors by office (2026-11-20, Cameron)
- Two offices, slice 4: tickets, the travel-mode row and train encounters (2026-11-20, Cameron)
- Two offices, slice 5: the Places tab, place tokens, Needs Place and 29 rewritten events (2026-11-20, Cameron)
- Two offices, slice 6: eight protagonist levels and the Protagonist column (2026-11-20, Cameron)
- Two offices, slice 7: the hours report, the office-aware bot and four How to Play entries (2026-11-20, Cameron)
- Two offices: Cameron's answers to the hours report (ratings, four plane tickets, prices, spellings), 2026-11-20, Cameron
- Cleanup pass: the old Level Bonus block, 14 Text rows and dead code removed (2026-11-20, Cameron)
- The trip strip's train is kept as the main icon, no picture needed (2026-11-20, Cameron)
- P13: the Office screens on one frame, six tabs for Reputation and Results, Marketplace cards, Office Management tabs, Events with a Decision! banner (2026-11-20, Cameron; branch `panel/p13-office-screens`)
- The District rooms and the trip row icons (2026-11-20, Cameron)
- P14 part one: the pop-up card, conversation dress, party discs and the stage outcome card (2026-11-20, Cameron; branch `panel/p14-remaining-screens`)
- The Floor Vote built to the mock-up: cards, the action row up, likely outcome in green or red (2026-11-20, Cameron)
- P14b: the remaining screens on the frame and pop-up cards: staff, deck, inventory, Travel page, bills, parties, reference screens, the level intro's bill card (2026-11-20, Cameron; branch `panel/p14b-remaining-screens`)
- New visitor pictures VI101 and VI102, VI100 updated, three style icons (2026-11-21, Cameron)
- Decision! scenes, phase 1: the Decision Scenes tab, Mandatory scenes, EV47 becomes DS01 (2026-11-21, Cameron; branch `feature/decision-scenes-1`)
- Decision! scenes, phase 2: follow-ups with branching, up to five per first scene (2026-11-21, Cameron; branch `feature/decision-scenes-2`)
- Decision! scenes, phase 3: scenes that start a level, stage, named vote, event or unlock (2026-11-21, Cameron; branch `feature/decision-scenes-3`)
- Decision! scenes, phase 4: Optional scenes, lapses, the picture fallback and a writing guide (2026-11-21, Cameron; branch `feature/decision-scenes-4`)
- Woodblock is the default look; Yezo Office (CP09) is a package; the New Game pick is free (2026-11-21, Cameron; branch `feature/ui-default-woodblock`)
- Visitor pictures VI103 to VI125, VI168 and VI169; VI100 replaced again; VI123 and VI124 renamed (2026-11-22, Cameron; branch `feature/visitor-images-4`)
- VI168 Picante Paul and VI169 Kakata Jishinka, with seasonal visitor questions (2026-11-22, Cameron; branch `feature/visitors-vi168-vi169`)
- Seasons on 42 older visitor questions, rooms for VI168 and VI169, start-up guide refresh (2026-11-22, Cameron)
- Visitor pictures VI126 to VI136 and VI170 to VI173 (2026-11-22, Cameron; branch `feature/visitor-images-5`)
- VI170 to VI173: four District service workers with 24 draft questions (2026-11-22, Cameron; branch `feature/visitor-images-5`)
- The speech coach on the Rhetoric Training page; a Capitol characters picture folder (2026-11-22, Cameron; branch `feature/speech-coach`)
- Rhetoric Training sessions take one hour per tier (2026-11-23, Cameron; branch `feature/training-hours`)
- The speech coach is Masayuki Katō (2026-11-23, Cameron; branch `feature/coach-name`)
- Checks: full gate only before a merge; `tools/click_test.sh` for one area (2026-11-23, Cameron)
- The speech coach's kanji is 加藤正幸 (2026-11-23, Cameron; branch `feature/coach-name-kanji`)
- Visitor pictures VI137 to VI166 and VI174 checked; VI174 Harue Kobayashi drafted (2026-11-23, Cameron; branch `feature/visitor-images-6`)
- VI19 Sora Kudo's picture arrives: every visitor has one (2026-11-23, Cameron)
- Parliament opens on 18.10.15 (DS01 moves); OP74 is Yun-hee Seong (2026-11-23, Cameron; branch `fix/ds01-oct15-and-yun-hee`)
- P15: the CPTPP Decision! sequence, two whips and two votes (2026-11-23, Cameron; branch `feature/p15-cptpp-whip`)
- P16: Capitol venues, phase 1: Step out, the Cafeteria, the Gardens, rhetoric tips, the Speech Coach (2026-11-23, Cameron; branch `feature/p16-capitol-venues`)
- Venue wording: no automatic "You overhear", opponent tips read as a condition (2026-11-23, Cameron; branch `feature/p16-venue-wording`)
- P16b: suit phrases, American spelling, weekend hours for venues, tip slots from hint rows (2026-11-23, Cameron; branch `feature/p16b-venue-rules`)
- Venue backgrounds arrive: Gardens follow the season, the Speech Coach page gets its studio (2026-11-23, Cameron; branch `feature/venue-backgrounds`)
- Travel at the stations: the train slider moves to Sapporo Super Station and each District office's station (2026-11-24, Cameron; branch `feature/travel-at-stations`)
- Characters: the person's page puts the name on top, a big picture in the middle, the facts low (2026-11-24, Cameron; branch `fix/characters-detail-layout`)
- The District's Old Shrine and Local Shotengai on the Step out map, a picture on every place card (2026-11-24, Cameron; branch `feature/district-shrine-shotengai`)
- Venue activities: the shrine, the shotengai and the Library get costed activities, limits and the shrine's gifts (2026-11-24, Cameron; branch `feature/district-shrine-shotengai`)
- Speech Coach: two practice activities beside Rhetoric Training (2026-11-24, Cameron; branch `feature/speech-coach-activities`)
- Body text is Antaka Brush Text in Woodblock and Living Office (2026-11-24, Cameron; branch `feature/antaka-body-font`)
- P17: economy rebalance, the 8,000円-and-20-XP hour, room pay, level bonuses, dues limit, wages and prices (2026-11-24, Cameron; branch `feature/p17-economy`)
- P18: the National Assembly Library's Codex and reference desk (2026-11-24, Cameron; branch `feature/p18-library-codex`)
- The place map's cards use a wide picture banner (2026-11-24, Cameron; branch `feature/place-card-banner`)
- Area Characters: VEN/CA/CB/DI people who speak in venues and stand over their backgrounds; the speech coach becomes VEN01 (2026-11-25, Cameron; branch `feature/area-characters`)
- Overheard lines: a passing line every few moves to a place, places and seasons in the workbook (2026-11-25, Cameron; branch `feature/overheard-lines`)
- Genderless text about unnamed people: 94 rows reworded, with a test (2026-11-25, Cameron; branch `fix/genderless-events`)
- Cafeteria seats and meals, and Catch Up on Paperwork (2026-11-25, Cameron's playtest ideas; branch `feature/cafeteria-seats`)
- Cameron's draft overheard lines (550) and the venue character pictures (2026-11-25, Cameron; branch `feature/venue-lines-draft`)
- The office-supply items move to the Marketplace's Office Inventory (2026-11-25, Cameron; branch `feature/office-items-tab`)
- The Sapporo Stage: Stage Events, scheduled performers, Sit and Listen, Watch the Performance (2026-11-25, Cameron; branch `feature/sapporo-stage`)
- Run statistics and an exported report in Administration (2026-11-25, Cameron; branch `feature/sapporo-stage`)
- Staff assignments: no dragging, and gifts show who got what (2026-11-25, a tester's reports; branch `fix/staff-assign-tap`)
- A blank run can no longer be saved over a real one at the title screen (2026-11-25, a tester's report; branch `fix/save-overwrite-at-title`)
- Two save files: the main on every save, the second on every other save, both loadable in Administration (2026-11-25, Cameron; branch `feature/two-save-files`)
- A new run draws the Capitol office again (2026-11-25, a tester's report; branch `fix/new-run-office-look`)
- P19: the economy map, tools/economy_map.py and design/economy/ (2026-11-25, Cameron; branch `feature/p19-economy-map`)
- P20 phase A: election cycles, campaign staff, the Campaign Office data, campaign rules and selection (2026-11-26, Cameron; branch `feature/p20a-campaign-rules`)
- P20 phase B: the Campaign Office, campaign fund, staff, van, Donate and phase banners (2026-11-26, Cameron; branch `feature/p20b-campaign-office`)
- P20 phase C: Campaign Moment! scenes DS11 to DS24 and the green card (2026-11-26, Cameron; branch `feature/p20c-campaign-moments`)
- P20 phase D: the selection card, polls, Election Day, Stepping Aside and the end of the run (2026-11-26, Cameron; branch `feature/p20c-campaign-moments`)
- P21 phase A: Political Capital, decay, holds, the Funds limit and dues (2026-11-26, Cameron; branch `feature/p21a-pc-decay-dues`)
- P21 phase B: gaffes and Blunders! (2026-11-26, Cameron; branch `feature/p21b-blunders`)
- P22: campaign skins, Samurai and Gladiator, with the player's party colour (2026-11-26, Cameron; branch `feature/p22-campaign-skins`)
- P21 phases C and E: segments and credibility, and the Political Capital sinks (2026-11-26, Cameron; branch `feature/p21b-blunders`)
- Romaji follows the Japanese name order (CA46 first got a family name, then went back to a single name, 2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- VI175 to VI194: 114 draft visitor questions, rooms and rewards for the new visitors (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- File names with accent marks fixed; the exporter now refuses them (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- Party Weekly Targets: the party whip's weekly Directive (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- The seven tester reports: hours counters, Large text, a pinned Back (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- Shorter Office button names: Market and Reputation (2026-11-29, Cameron)
- The Market updates in place after a purchase (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- The Directive in two steps, Sap and the Campaign Staff Japanese names, and the Python tools that install themselves (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- End of Week Payments read the same way: "None" or "##円" for each part (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- True in-place updates on Staff Assignments, Office Management and Events (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- Cleanup pass, start-up guide refresh and a content review (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- Drafted: the Rumor! and Scandal! pool and 40 venue milestones (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- P21 phase D: Rumor! and Scandal! cards, answers, growth and colleagues (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- The drafted pool approved, PR07 named, temporary Reputation triggers for H01 and H06 (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)
- Guidance documents brought up to date for content, style, standards and phrasing (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- Stale Election Strength notes corrected (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- Two tester reports: extra turns deal their questions, and the room rules say the bar resets between opponents (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- The whip's card no longer appears over "Choose your champion" (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- Percentage rooms are 100 points, so a "%" is a true percent and cards move it one for one (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- The Office no longer runs off the screen on Wednesdays and after: the headline wraps (a tester's report, 2026-11-30; branch `claude/focused-rubin-dz896z`)
- Workbook repair message fixed: the Win % formulas are back, and the checks catch it (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- Cameron's Office notes: stacked payments, the Directive on Events, plaques, the ticker tail (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- Spare room goes to bigger text: one rule for screens and pop-ups (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- Two tester reports: one promise note, more tour promises, milestones on their own card (2026-11-30; branch `claude/focused-rubin-dz896z`)
- Office buttons: one grid, every unlocked button shown, Donate in the Campaign Office, the day stays (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)
- Floor vote head shots, and OP10's pictures found (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)
- Pilot A and Batch A2 content imported: Floor Debate and Press Conference lines, questions, transitions (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)
- M13 and M14: a room's own player lines play more, and Player Cues get a Theme column (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)
- Content Batches B to L imported: 2,246 cue, question, transition, intro, venue and ticker rows; Media Ambush's 12 transition rows are parked (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)
- Background music playlist (Y1 to Y12, MH1, MH2) and the five Sound sliders (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)
- Two tester reports: an answered scene returned, refused choices lost their words, the Office box holds one item (2026-12-02, Cameron; branch `claude/focused-rubin-dz896z`)
- The Office box holds two items, drawn as two boxes (2026-12-02, Cameron; branch `claude/focused-rubin-dz896z`)
- Two more tester reports: the Campaign Office freeze (a blank salience), the promise clock explained (2026-12-02, Cameron; branch `claude/focused-rubin-dz896z`)
- The promise clock runs through levels; a promise made in a level starts counting when it ends (2026-12-02, Cameron; branch `claude/focused-rubin-dz896z`)
- A tester's staff report: the day report names the day it settles; game-found layout notes ignore buttons under an open panel (2026-12-02, a tester's report; branch `ccr-f53f8c6a-hvcfh4`)
- Bill levels hear the bill, not shared lines: bill lines before replies, ally lines a share, player no-repeat memory, `OPPONENT` transition lines, 427 opponent lines (2026-12-02, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Batch N imported: 1,147 opponent lines for bills and parts, part lines made side-neutral, first-person claims generalized, 18 bill lines retagged (2026-12-02, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Week's End and new-week screens trimmed; the payments box keeps its height when Funds are short (2026-12-03, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The opponent's face shows the move they make and no longer sticks; OP110's misspelled guarding picture renamed (a tester's report and Cameron, 2026-12-03; branch `ccr-f53f8c6a-hvcfh4`)
- A card that does several things shows each face in turn, 1.4 seconds apiece (2026-12-03, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Staff pictures show their name and role in Woodblock (2026-12-03, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Overheard lines: the speaker stands in the room with a name plate, in all three styles; the line counter and gossip note are gone (2026-12-03, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Step out and Catch Up on Paperwork are only greyed when they cannot be used, with no reason written on them (2026-12-04, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The station in two phases: ways to go, then where, with a train, car or plane slider (2026-12-04, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Two fingers held for two seconds change the look; `requests_test` joins the flake list (2026-12-04, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Cleanup pass: the old tracks screen and 20 dropped Text rows (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The tracks come back for trains; car and plane stay on the concourse (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Campaign van art, background-music note, merge to main (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Cameron's new workbook and opponent pictures; Minister profiles in the Library (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Gate and performance: gate helpers (rerun, history, longest-first, `affected.py`), `UiWait`, a texture report and a benchmark run (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- A tester's idea: No Assignment always leaves the task pop-up (2026-12-06, a tester's report; branch `ccr-f53f8c6a-hvcfh4`)
- Gold press confirmation: every pressed button lights gold and fades over one second (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Battle halo doubled: twice as wide, twice as long (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Content batches M, O and P imported: Library Codex, venue dates, visitor and event rewrites (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Media Ambush shows its transition in all six rooms: the parked rows are switched on (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The Library documents are shown to players: DRAFT removed from LD04 to LD46 (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Three tester reports: the stage-end scrim dims evenly, venue lines stay in the venue, the map's hours chip stays fresh, the battle title is one smaller line (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Content Batch Q and the canon rulings: 98 Library documents (laws, records, organizations), 47 venue lines, BI19 and BI23 wording, `CANON_RULINGS.md` (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The Codex lists only found entries, arrows cross categories, and Browse the Shelves is the one way in (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The 98 Batch Q documents shown; the family name is Tsujikono, no macron and no "ou" (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The speaker's name plate rests on the cue card and rises when the card grows (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- A tester's report and Cameron's notes: concourse tracks button visible, staff names on the right of transition cues, PC for XP in Staff Assignments, the payments box no longer grows tall (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Opponent damaged face on gain moves and every press attack; bills return by their result: 51+ Nays never, fewer after 1,248 hours (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Floor Debate in every bill level, a Stage Type column and its writing (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The vote reading: bars with a band of doubt that narrows with rooms won and research, a briefing after each Committee and Caucus, bars on the Read the Bill page (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Floor Debate pilot content, Undecided lines and room-tied bill lines (2026-12-08, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Floor Debates for BI02 to BI06: 520 more cue rows and 45 transition rows (2026-12-08, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Cue band in the lower third, labor ministry lines, old vote numbers removed (2026-12-08, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Floor Debates for the remaining 42 bills: 4,339 rows pasted, 533 canon names rewritten, merged without the full gate (2026-12-08, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Voice and Tone Guide adopted; `tools/voice_audit.py` checks content against it (2026-12-08, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Cameron's 2026-12-08 workbook (836 text edits) and Voice and Tone Guide 1.1 (2026-12-08, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Card sounds by strength: low, mid and high tiers from the room's applied values (2026-12-09, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Card sounds read numbered variants: `card_played_low_1`, `_2` and so on, so new files need no code (2026-12-09, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Videos in the Codex: a Video column on Library Documents, `assets/video/`, `tools/make_video.sh`, a full-screen player; the first clip is ね3's concert (2026-12-09, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- The Yezo song compendium in the Codex (17 song documents, a Songs category), and the music pauses for the video (2026-12-09, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Accuser genders and faces, area people as visitors: pronoun slots in claims, the accuser's picture on the Rumor!/Scandal! card, Visitors rows that borrow from Area Characters (2026-12-13, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Content expansion integrated: 119 area people, 22 area visitors, 176 visitor questions, 280 venue lines; people without a picture stay hidden (2026-12-13, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- Five tester reports: cues hide under Details, a sake item, two gaffe lessons at the Speech Coach, moved-card wording, the Decision! speaker picture, and the battle-bar polygon error (2026-12-13, Cameron; branch `ccr-f53f8c6a-hvcfh4`)
- BI53 Hokkaidō Uni Promotion Act imported; visitor questions can belong to a bill (2026-12-14, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI54 Government Records Digitization Act imported; a general bill-package importer and an Attach List format (2026-12-14, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI55 Northern Hokkaido Joint Waste Service Act imported; rooms built for the bill, not copied from other bills (2026-12-14, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI56 assessed, not imported; the importer derives the pool attaches; content guide rules 21 to 32 (2026-12-14, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI56 Budō Education Act imported (LV128, ST364 to ST370) with an ambush transition and a second OP100 line; `test_stage_transition` joins the import checks (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- The ten `test_stage_transition` failures from BI54 and BI55 fixed (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- Plays If: a whip fight inside a bill level that plays only when the lean opposes the party, briefing "up to" hours, and Follow If `law_passed` (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- A Law Effects column for the campaign fund (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- Content expansion template v1.4: Plays If, law_passed and Campaign fund rules (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI57 Unified Housing Minimums Act imported: LV129, ST371 to ST377, whip room, DS26 (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- Bill-wide Player Cues written for BI56 and BI57; content guide rule 33 (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- After Law column on scenes, events and levels; Claims Accuser column (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI58 Repeal the 2009 Chopsticks Safety Regulations imported (LV130, DS28 After Law, H07 accuser, 36 bill-wide cues); template v1.5 (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- Test failures assessed: real errors fixed, count tests made into rules, eight floor-debate questions and six question themes drafted (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- Test failures: Cameron's four decisions applied (LV127 gated, M47 rooms, size rule, short floor debates) (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI59 Repeal the 1988 Vehicle Revised Safety Act imported (LV131, DS29 After Law, H08 accuser, renumbered IDs, 36 bill-wide cues) (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- Member visits in workbook levels: Visit Members and Visit Topic columns (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI60 Assistance Dogs Licenses imported with a member visit of its own: ST392 and ST393, member fights follow any Visit room (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

- Protagonists as colleagues: only in levels locked to other protagonists (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- The other protagonists join the pools of protagonist-locked levels (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- Member visits added to 18 earlier bill levels, and the missed BI60 question-theme row (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI61 to BI68 imported: the protagonist flip set, LV133 to LV140, two visits each, four levels gated (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI53 to BI68 voice audit, and BI61's fresh bill-wide lines with the air-link fix (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- Content test runner, lore section 10 and a quiet risky test (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI62 to BI68 fresh bill-wide lines: 1,260 lines from each bill's own facts (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI51/BI52 numbers approved; BI62 to BI68 room-line pass (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

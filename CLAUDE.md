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
| `scripts/run/` | What the run does (levels, rewards, staff, venues, campaign ...): static functions that take the `GameState` autoload first; `GameState` holds the fields (`design/ARCHITECTURE.md` section 3a) |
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
| `design/STORY_BEATS_PENDING.md` | Cameron's story beats for later: **do not build one without his go** |
| `design/VOICE_AND_TONE_GUIDE.md`, `design/VOICE_EVIDENCE.md` | How lines and scenes should sound; Cameron's own lines, edits, and rejections (add one whenever he corrects wording) |
| `design/CONTENT_GUIDE.md`, `design/EDITING_TEXT.md` | Writing content and reworded text |
| `design/NEW_CHAT_STARTUP.md` | State of the project and working rules for a new session |
| `design/CHANGELOG.md` | Summary of Sept–Oct 2026, then every dated change |
| `design/LEGAL_AND_CREDITS.md` | **Credits, licenses, and store requirements**: update it when a font, sound, picture, or tool from someone else comes in |
| `design/CLEANUP_CANDIDATES.md` | Things that look removable (never delete without Cameron's say-so) |
| `design/STAFF_ASSIGNMENTS_RUBRIC.md` | The test rubric for the staff mechanic |

## 6. Data contract

`design/Game_Workbook.xlsx` is exported by `tools/export_data.py` into `data/*.json`; the exporter maps each tab (some outputs are objects or nested structures) and validates cross-references, wording and ID ranges. `DataDB` loads every file, validates it again, and prints a readable error report. The current snapshot (2026-12-26): 273 levels, 896 stages, 32 organizations, 53 backings, 70 cards (and 6 one-use cards, and 15 party cards), 165 opponents, 6 parties, 98 floor-vote bills (BI01 to BI98; the last twelve are emergency motions), 229 visitors (1,646 visitor questions), 858 events, 95 shop items, 24 staff, 64 staff tasks, 180 bill components, 15 cosmetic packages, 224 Decision! scenes, 307 Area Characters, 114 venue milestones, 346 Library documents (84 of them the amended version of a law, 24 of them places), 42 Sapporo Stage events, 187 Law Effects rows, about 3,100 Text rows, and tens of thousands of cue and transition lines (`design/NEW_CHAT_STARTUP.md` keeps the current counts).

| Group | Files (`data/`) |
|---|---|
| Numbers and switches | `balance` (every design number), `sanban` (the four meta numbers' ranges, starts, decay), `rules` (the switches, below; from the Rules tab), `booster_standing` (Standing Rules tab), `party_standing` (Party Start Standing tab), `awareness_effects`, `standing_links`, `vote_influence_triggers`, `local_groups` (the names that speak for an organization, by district) |
| Cards and rooms | `cards`, `suits`, `affinity` (suit multipliers per room), `stages`, `segments`, `modifiers` (backings), `questions` (the room question pools and Stage Questions), `opponents`, `opponent_cues`, `player_cues`, `card_cues` |
| Levels and people | `levels`, `level_intros`, `level_intro_thoughts`, `level_opponent_overrides`, `level_visitor_overrides`, `visitors`, `visitor_questions`, `staff`, `staff_names`, `staff_tasks` (the Staff Assignments tab), `staff_task_families`, `staff_task_ramp`, `staff_task_drivers`, `staff_roles` (what each role does beyond the other tabs), `player` (the four protagonists) |
| Standing and parties | `boosters` (organizations), `parties`, `party_stakeholders`, `party_values`, `organization_tastes` |
| The campaign (2026-12-26) | `election_cycles`, `rivals` (five for each protagonist), `drive_areas`, `drive_sites`, `site_kinds`, `street_questions`, `times_of_day`, `weather_seasons`, `weather_effects` |
| Bills and laws | `floor_votes` (bills and party positions), `law_effects`, `vote_influence_cues`, `bill_components`, `patron_bills`, `bill_level_templates`, `visit_questions`, `visit_answers`, `trade_questions`, `lobbyist_lines` |
| Week and events | `events`, `decision_scenes`, `event_choices`, `event_options`, `hosted_events`, `reaction_lines`, `shop` (items), `cosmetic_packages`, `office_notices`, `office_ticker`, `transition_cast`, `transition_backgrounds`, `transition_dialogue` |
| Text and presentation | `strings` (**every sentence**), `private_wordings` (what a line for a crowd becomes in a small room), `how_to_play`, `lists`, `art`, `sounds` |
| Hand-written (the exporter never overwrites) | `art`, `sounds`, `staff_names`, `level_opponent_overrides`, `level_visitor_overrides`, `playtest_level`, `playtest_cards`, `test_starts` (where a test build can begin a run); each carries its own `_README`. (`rules`, `booster_standing` and `party_standing` moved into workbook tabs on 2026-11-16: the exporter writes them) |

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
- **What an election does to the parties:** The Count (2026-12-26) decides the player's own seat against five rivals (`ElectionOutcome`, `design/GAME_SYSTEMS.md`). How votes follow a party's seats is ruled (2026-12-27, `SeatChange`) and runs only in the "New Assembly" test start. **How an election decides the seats is not built and has no go yet**; the story beats wait in `design/STORY_BEATS_PENDING.md`.
- **Audio:** the plan and brief exist (`design/proposals/AUDIO_PLAN_2026-10-26.md`). The background-music files are in (`assets/audio/music/`, the playlist in `data/sounds.json`); effects, button sounds and voice lines have no files yet.

## 10. Information standards (the short version)

Full text and enforcement in `design/INFORMATION_STANDARDS.md`.

1. Say what a choice costs and gives **before** it is made, and what it did **after**.
2. A button the player cannot press shows **why**.
3. **One idea, one name**: the terms are fixed (Constituency support, Reputation, Funds in 円, Party support, organization, backing, Aye/Nay, Legislative Work, threshold, gauntlet (an expedition abroad), arena for a card fight and meeting for the rest, gravitas for swaying votes, Staff Rank); no internal IDs, romaji or code words on screen.
4. **No character mentions the machinery** (levels, stages, turns, energy, numbers); enforced by `test_spoken_no_game_terms.gd`.
5. **Choices are honest**: sincere options of similar length, costs charged as promised, no option the only thoughtful one.
6. English first, Japanese only as a muted accent beside it; American spelling; the Oxford comma; dates YYYY.MM.DD; thousands commas.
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

- **Workbook edits.** Never save `design/Game_Workbook.xlsx` with openpyxl (it corrupts values and wipes formula caches). Edit raw XML with `tools/workbook/wbx.py` (`tools/workbook/README.md`). After every edit run `python3 tools/export_data.py` (it must say "No errors"); `--accept-wording` refreshes `tests/wording_snapshot.json` when Text rows change on purpose. **Merge an uploaded workbook by ID, never by row number**: Cameron may have sorted a tab (2026-12-26).
- **Python tools (2026-11-29).** The tools need the packages in `tools/requirements.txt`; `tools/setup_tools.sh` installs them (and Godot), and `tools/verify.sh` and `tools/subset_font.py` install a missing one themselves, so a fresh session never depends on a hand install. After new names add characters, `python3 tools/subset_font.py` re-cuts the Japanese font (`tests/test_font_coverage.gd` says when).
- **Check tiers (Cameron, 2026-12-13; replaces "full gate before every merge", because full runs spent too much of the weekly usage limit).** Pick the tier by the size of the change, say which tier you used in the merge report, and say plainly what was not checked.

  | Tier | When | What to run |
  |---|---|---|
  | **No checks** | Workbook content (rows, text, cues), quick code adjustments, light work | Only the free sanity step: `python3 tools/export_data.py` for workbook edits ("No errors"). Nothing else; merge when Cameron says "merge". |
  | **Quick checks** | Most changes | Only the tests that relate to the change: the matching GUT test files, `tools/click_test.sh <name>` for the screen touched, `tools/affected.py` as a guide. `tools/verify.sh --quick` only if the change is wide enough to need it. **Workbook content (bills, cues, transitions, visits): `tools/content_tests.sh`** (about 3 minutes, skips itself when nothing changed since its last pass, logs to `.tools/content_tests.log`). |
  | **Full checks** | Significant code updates, or several ongoing workstreams landing together | `tools/verify.sh` (15 to 18 minutes). **Ask Cameron first**, with a popup; never start it on your own. |

  When unsure between two tiers, take the lighter one and say so. Cameron can still override any tier ("no checks", "run the full gate"). The older notes below describe how the full gate and its helpers work.
- **Verification notes.** The full gate is `tools/verify.sh` (15 to 18 minutes: data, boot and unit tests; the real-click tests; the text sweep in three styles); wait for the real "All checks passed" line. A click test that fails under load and passes alone is a known flake: `tools/verify.sh --rerun-failed` reruns it alone and reports it as a warning, never a silent pass. Each full run appends results to `.tools/gate_history.tsv` (`tools/gate_history.sh` counts failures). `tools/affected.py` lists what a change needs (a guide, never the gate). Click drivers wait with `UiWait` (`tests/interaction/ui_wait.gd`) instead of fixed sleeps, and a new click test waits about half a second after a pop-up opens before it looks a button up. The gate and `click_test.sh` export `COP_NO_RANDOM_EVENTS`, `COP_NO_CONTINUE_DELAY`, `COP_NO_IMPACT`, `COP_NO_TRAVEL_FADE`, `COP_NO_DIRECTIVE_CARD` and `COP_NO_ACCUSATION_CARD`; a test about chance events must keep the last two set. GUT alone: `.tools/godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit`. A new `class_name` script needs `.tools/godot --headless --path . --import` before tests see it. Long runs exceed a tool call's time limit: start them in the background and poll the log.
- **New pictures (Cameron, 2026-12-30).** Whenever a picture comes in (his uploads to `main` too) or is made by a tool, run `python3 tools/clean_images.py` before committing: it takes out prompt text and every other hidden note, and writes Creator, Author, and Copyright (Lotus Monogatari); a picture that came with an AI mark gets Cameron's sentence instead of it ("Marked as made, edited, or informed by a digital tool with artificial intelligence."). The picture itself is copied byte for byte. `tools/verify.sh` checks it. A new character picture is first trimmed with `python3 tools/fit_figures.py` (a crouching or kneeling pose also gets its share of a standing person's height; the file's first lines say how).
- **Scripted edits.** Change files with the Edit tool, or from a script with `tools/safe_edit.py` (`replace_once`, `replace_block`): they refuse an empty, missing or repeated search text and a block whose markers are backwards, and leave the file untouched when they refuse. Never cut a block with `text[text.index(a):text.index(b)]` and then `text.replace(block, new)`: when `b` comes before `a` the block is empty and `replace` inserts the new text between every character (this corrupted a test file twice, 2026-11-19).
- **Screenshots** need a real display (`xvfb-run -a -s "-screen 0 1080x2340x24" ... --path .`), not `--headless`. Click drivers must be added to the scene root; delete throwaway drivers before committing.
- **Memory leaks.** A lambda stored in a long-lived object must capture what it needs, not `self`; a Node must not `await` a timer.
- **Scene builders.** Only the builders listed in `design/ARCHITECTURE.md` section 8 may be re-run; the Office and battle scenes are edited by hand.
- **Words and tests read the workbook (Cameron, 2026-11-29).** The code pulls every name, sentence and number from the workbook so it can change freely, including button names (set in `OfficeScreen._build`, not in the scene file) and the contents of tests: a test compares against `Text.say(...)` or the loaded rows, never a typed name or count. File names (icons, backgrounds, pictures) are plain ASCII; accents belong in display names.
- **Voice and tone (Cameron, 2026-12-08).** `design/VOICE_AND_TONE_GUIDE.md` is the standard for every spoken line (Floor Debate, whips, card flavor). Before importing or reviewing such content run `python3 tools/voice_audit.py` (`--by-bill`, `--show CODE`): it lists where the data and the guide disagree. Hits are candidates for Cameron, never edits Claude makes to his text.
- **Content is draft.** Anything written by Claude in the workbook (cues, questions, bills, components) is a draft for Cameron to rewrite; never decide canon.
- **Documents.** When a change alters how the game works, update `design/GAME_SYSTEMS.md` (and `GAME_DESIGN.md` if the story changes), add a `##` section to the end of `design/CHANGELOG.md`, and add one line to the index below.

## 15. Change log index

`design/CHANGELOG.md` is the full record: the September and October 2026 work is summarized at its top, then every dated `##` section follows (`grep '^## ' design/CHANGELOG.md` lists them). Add a `##` section there for every change; this index keeps only the latest entries (the full older list is in git history, before 2026-12-16). Latest, oldest first:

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
- Guidance documents refreshed and superseded papers removed (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- Three event chains imported: EV142 to EV148 (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)
- Follow If `level_not_played`: a level deadline for Decision! scenes (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Event choices can lodge a claim, move the staff's Loyalty and hold wages (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Staff Loyalty tied to events, laws and accusations; the deadline on the level; wage hold removed (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Staff Loyalty for one named person, a role or the person sent (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Coalition decisions (every protagonist, decline counts as passing, content team writes BI69) and visitor VI195 Umi Sorazami (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Guidance prompt for the BI69 package team (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI69 package assessed: clashing IDs, colleague rooms as Visit pairs, floor-debate gaps, VI195 test fix (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI69 and the Aomori Coastal Town Coalition chain imported: LV141, DS31 to DS33, EV149 to EV151 (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI69 package finished: scene dates 19.02.01 to 19.03.30, transitions, voice fixes, neutral lines, EV150 C hits the staff member picked (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Full-gate failures fixed: XP bonuses, 13 visitor-question choices, a pinned count test, M47 covers ST438 (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice guide 1.2 draft: Cameron's voice, leaders, non-combat text, Outlets Manner column (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Tone review, first tranche: 144 visitor replies rewritten, `tools/tone_triage.py` added (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Tone review, second tranche: 122 combat lines reworded to argue from the bill; invented-past ruling (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Tone review, third tranche: 88 law-conditioned ticker lines rewritten by outlet manner (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Visitor reactions made genderless: 530 lines, new test; Gender column for Visitors planned (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Gender column (M/F/G) on Visitors and Area Characters; reaction lines use pronoun slots (2026-12-17, Cameron; branch `claude/clever-goodall-aagrc8`)
- Visitor replies merged into cohesive thoughts: about 1,360 clipped replies rewritten (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- Staff rewards can give a one-time item (+N of SH##); Moderate Fit column for the Chief of Staff (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- Chief of Staff lines, dish pictures on meal cards, no blank Japanese, tests off typed numbers, performance findings (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- Faster start: four big data files load in the background; compressed import for backgrounds and dish pictures (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- Optimization pass: compact JSON, music at 96 kbps, scene warm-up; compressed character art rejected (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- Member-visit fallback (any seated member), VI197 art renamed, 18 drafted visitor questions for VI195 to VI197 (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- VI196/VI197 stages, six draft claims for AC66, overheard lines for CA92, CB72, DI87, DI88 (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- Visitors tab accepts AC and OP IDs; Myōtangaki is persimmons (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- Staff Roles tab: no role name typed in the code; the Chief of Staff speaks a moved line (2026-12-18, Cameron; branch `claude/clever-goodall-aagrc8`)
- Chief of Staff fits and eight task wordings copied from Cameron's attached workbook; Moderate Fit column filled (2026-12-19, Cameron; branch `claude/clever-goodall-aagrc8`)
- Lobbyist rooms that play on: one vote flips at 75% of the bar; ST434 in LV141 (2026-12-19, Cameron; branch `claude/clever-goodall-aagrc8`)
- Event promise texts rewritten as five-part scenes: 32 Promise Kept Text rows (2026-12-19, Cameron; branch `claude/clever-goodall-aagrc8`)
- Visitor "Fund…" choices rewritten as active steps: 532 choices (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Visitors rotate through their questions before repeating; 17 replies matched to the new Fund choices (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Character art cropped to the figure (423 PNGs); whip message reworded (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Events: Is Repeatable, Activation Duration, Repeat Duration Gap; 80 Random events set to No (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Middle answers mildly please or annoy by kin suit: Suits Kin Suit column, two Standing Rules rows (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Tester-report fixes: transitions, late Decision! scenes, name plate, buttons, press-conference end screen, weekend travel on (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Topic levels: a Topics tab, Topic and Retired columns on Levels, a side pick and an opposing-side draw; pilot LV142 bear-sightings town hall (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Topic series: a level of linked stages on one topic; player figures on the side pick; builder tool and first two series, LV142 bears and LV143 the minister's remark (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Topic series for all approved topics: LV144 to LV193, five builder specs, draft wording (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Generic levels retired (41), topic levels placed by room, XP bonuses, M47 coverage and theme taste fixed (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Search boxes on the Market, level list, Characters and Library documents (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Music track list with On/Off switches by group, and icons on the sound sliders (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- End of Week card with a decision block, and the staff Day report rebuilt on the Office frame (2026-12-20, Cameron; branch `claude/clever-goodall-aagrc8`)
- Visitor VI198 Daichi Moribe (OP103's crouching, stressed art): five stages, BO06 reward and six drafted questions (2026-12-21, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI70 An Act to Enhance Nikkei Ties imported: TP53, LV194 to LV196, ST603 to ST613, EV153 and EV154, DS34 and DS35 (2026-12-21, Cameron; branch `claude/clever-goodall-aagrc8`)
- Mentoring and pep talks cost more each use; Wave 1 topic package imported and improved: TP54 to TP57, LV197 to LV200 (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- Wave 2 topic package imported: TP58 to TP61, LV201 to LV204; six accusers became opponents OP148 to OP153 (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- Waves 3 and 4 imported: TP62 to TP70, LV205 to LV217, BI71 to BI74; opponents OP154 to OP159 (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- BI74 wording, character art imported lossy at q90 (pack 585 MB to 306 MB), economy map refreshed, `tools/code_shape.py` and `tools/lint.sh`, GameState split plan (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- A bill's own member-visit pair (ST392/ST393) found by Mode in the data check; LV132 warning gone (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- Wave import test failures fixed; GameState split started with the lobbyist trade in `scripts/run/RunTrade.gd` (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- Amendment Debate evaluation, mock-up screenshots, draft amended positions and party cue lines for BI71 to BI74 (proposals only), party cue lines no longer name their own party, playtest bot PLAYTEST_SEED (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- GameState split phases 2 and 3: hosted events, name awareness, bill stance, patron bills and the two offices move to `scripts/run/` (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- GameState split phases 4 to 6: accusations, scenes, calendar, promises, staff, campaign, venues, events and the inventory move to `scripts/run/` (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- GameState split finished: forwards removed, the core moved, `GameState.gd` 9,771 to about 1,570 lines; a new game no longer inherits exhaustion, vote reads, bill stances or visits from the last run (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- Playtest bot repeats from a seed, `tools/room_trial.gd` compares rooms fairly, faster unit tests in the gate, Amendment Debate numbers and build outline (proposals only) (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- Amendment Debate built for BI71 to BI74 (table an amendment before the floor debate), saved levels keep stages changed mid-level, no function over 100 lines (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- Amendment reactions: ±3 once when tabled, softer feelings after, law effects ±3 or ±1 when amended; the card in Cameron's words; open drafts gathered in `design/review/OPEN_DRAFTS_2026-12-23.md` (2026-12-23, Cameron; branch `claude/clever-goodall-aagrc8`)
- Card-safety test (no card lost, same dice same fight), and how hard every room is: `design/review/ROOM_DIFFICULTY_2026-12-24.md` (2026-12-24; branch `claude/clever-goodall-aagrc8`)
- Harder late levels: an outline with measured numbers (proposal only); the TV debates and LV128 stay as they are (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Harder late levels built: Tier 1 and Tier 2 bonuses and move rates in nine Opponents-tab columns (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Separate Tier 1 and Tier 2 move rates (Tier 1 opponents mostly gain, Tier 2 mostly attack) and a briefing warning for each tier (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Full gate passed; the content team's feedback-loop and hosted-event papers assessed against the code (proposal only) (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Bonuses find rooms by type, bills move staff Loyalty at the lean and the vote, the staff's work told once a week, dates on every event and on levels; outline for promises and law records (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Stance screen with party leaders, Staff Assignment Outcomes, "the" before names, law records in the Library, dinner promises as votes, tour promises as topics, scenes for broken promises (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- "The national government" instead of "the state", donations for broken promises, event hours shown once, LD170 to LD177 shown (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Expansion plan: six waves to take the recent work to all content (proposal only) (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Expansion waves 1 to 6: 12 broken-promise scenes, tour answers for 48 topics, visitors who ask for a vote, party positions on 70 topics, light amendments for 68 bills, date columns ready (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Follow-up content: texts for amended laws, party voices on topics, the Word Kept card for a kept vote, tour answers for all 70 topics, 6 more broken-promise scenes (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Topic lines on the wrong side (TP64) or wrong about Yezo Heritage Party (TP69, TP70) fixed; the Labor Federation scandals only after the original law and the player's own Aye (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Ally lines marked by side: Ally For and Ally Against on 635 lines, so advice fits the side the player took; four misplaced ally lines reworded (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Matching ally lines for the other side: 635 drafts, 585 Ally Against and 50 Ally For (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Alignment bars and the Tokyo trips: the package assessed, four rulings, outline of steps 1 to 3 (proposal only) (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Tokyo trips on weekends, Ayane Kirihara and the Japan topics approved, catch-up document for the content team (documents only) (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- The Japan–Yezo bar, the International page and trips to Tokyo: weekend flights, four sites, the gift hall; Cafeteria and Gardens milestones now given (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Five more cities: Washington, D.C., Lima, Rome, Beijing and Singapore with 15 levels, their trip stories, sites and gifts; Japanese names of Area Characters restored (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Alignment bars move from day one, one country in the news every three weeks, flights from Sapporo Super Station with the plane on its track, "base towns" reworded (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Cities open two weeks apart, two gifts each, and the city's own character leads every room there but the press (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- New faces on a second trip: nine visitors for each city's Office Hours, 100 more watching lines, the least-met fill a room out, how many people a city needs (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Seven new Area Characters for each city abroad, drafted for Cameron's approval and hidden until their pictures exist: VEN16 to VEN57 (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Canon of the five cities and the older open drafts settled in popups: Ainu radio twice a week, no real town without a bank, the 42 people and twelve names approved; the content team's request for the next three batches (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- The bars' extremes: a folder at Friction or Conformity, a law that stops the drift, donor groups, and an emergency motion back at 50; switched off until the content is in (2026-12-24, Cameron; branch `claude/clever-goodall-aagrc8`)
- Tokyo's freshman and committee trips and the extremes of Japan, the USA, Peru and Italy (still switched off), a Protagonist column on Decision Scenes, "craftspeople" and not "makers" (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- Pictures for 20 city people (VEN10 to VEN29); the six hosts use theirs as opponents and visitors too; Yū Teo, Nobuo Tadokoro and Mitsuo Iwasa renamed, Lin Yuxuan is a woman (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- Lin Yuxuan's Japanese name is 林雨萱 (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- China and Singapore, the twelve emergency motions, and all extremes switched on; events, news and hallway lines after every law and around every topic; the talk of the day (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- Library milestones paid, triggers for the rumors H02 to H05, a cleanup pass (31 Text rows, unused code, old pictures), EV464 and the TP06 lines (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- The Library's Places section (empty until its pages are written) and the "Friends," wording in the voice guides (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- Library pages for the motions, BI51 and BI52, 24 place pages, the first year of the Sapporo Stage; overheard lines now open Library pages (42 older pages could never be found) (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- The Winter Crane is a man and has seven lines, SE16's Japanese name, and drafted content for the last placeholders LD01, LD03 and SE01 (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- Tokyo wears its own look during a visit: the city map as home base, every screen in its colors and fonts, and the mock-ups' battle layout with a chest-up or full-figure switch; the first of six (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- Rome, Washington, D.C., Lima, Beijing and Singapore wear their own looks too; the close-up in battles abroad; snow in Beijing in winter only (2026-12-25, Cameron; branch `claude/clever-goodall-aagrc8`)
- The last 28 city people have pictures, the 18 places abroad show their city's room drawings, OP149 and OP151 borrow DI39 and CB61, and Tokyo's long titles glow on every line (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- 270 older character pictures cropped to the figure with every pose kept to scale, and a Look (age, clothes, items held) for every drawn character from the picture; 73 mismatches listed in `design/review/ART_FLAGS_2026-12-26.md` (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- The 73 flagged pictures checked again one by one: 62 stand, 3 can be read either way, 8 taken off; eight descriptions corrected (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- CB19 and CB33, and VI190 and VI191, had each other's picture: swapped, with their descriptions; CB37 cleaned and a new VEN54 (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Area Character genders that slipped to other people in the 2026-12-17 merge put back (34 rows, 16 of them blank for Cameron); merge workbooks by ID, never by row (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- SF08 renamed Nesakyu Suzuki, 16 genders given by Cameron (and VI191 with DI21), new VEN19 (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Written ages follow the pictures: SF20 and SF21 have younger biographies; Cameron ruled on every art flag and fixed the last five pictures and gave 12 more genders; VI32 stays the Party Elder (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Pictures of the 18 places abroad, test starts at the first Campaign Open (test builds only), the safety net at 70, and the build outline for the campaign, the street games and Senkyokā Drive (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- The race and The Count: twenty rivals, six areas for each district, an Election Day that can be lost; cheaper van (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- The street games: Streetside Speech, Hitting the Pavement and Senkyokā Drive, with weather, times of day, sites and a box of gifts (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Last Call, the campaign freeze on bills, and halls where the host recalls how you voted (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Pledges, and the debate against the strongest rival with a moderator (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Arena language: arenas, meetings, gauntlets, expeditions abroad and gravitas; no crowd in small rooms (Private Wordings tab) (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Home laws and topics move a country's bar: 35 effects, four motions give points back, a home topic counts once a game (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Icon chips for countries and parties (labelled squares until twelve icons are drawn), and five rulings on what moves a country's bar (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Two home topics drafted: boats without names (LV272) and the currency reserves (LV273) (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- The reserves topic is now "at least half in yen" (Cameron's ruling), and the semiconductor plant is a fabricator (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Long arena names scroll inside their plate above a fight, and the Office news strip stands still while its words move (2026-12-26, Cameron; branch `claude/clever-goodall-aagrc8`)
- Butsutou neutral on the patrols (LV272), five older lines say the reserves are in dollars today, three rivals renamed (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- Party names on a see-through wash of their color, no "(your party)" tag, country icons on the Reputation overview (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- The six cities' looks can be worn at home once alignment reaches 100, Sapporo skylines in each, and a Battle view button in Administration (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- The six country icons are in: crane, eagle, vicuña, wolf, panda and Merlion (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- City looks checked at the District office and at hosted dinners: a District skyline in each, one way back from every place (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- An earned city look is a surprise (nothing tells of it before), and Cameron's own cases for LV272 and LV273: three hundred nets, reserves primarily in dollars (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- Fixes from the full gate and from Godot 4.8: a test script, LV273's XP bonus, economy tables; 62 clearer arena names proposed (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- Arena names say what and where: town halls name a real place or one in the player's own district, three places ruled by Cameron, reserves primarily in dollars; political changes outlined (proposal only) (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- The political story of 2018 to 2024 recorded as rulings and assessed: Rono, Namu, Haibi, the Heritage split, elections from 2021 (documents and proposal only) (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- Test version of seats after an election: a "New Assembly" test start (Frontier Party 22, Keizaijiyuutou 28, Butsutou 21) and every bill's votes in proportion; test builds only (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- Test version: members who win new seats vote Aye or Nay, never abstaining (Cameron's rule); values of twenty parties, drafted sides for three new ones, and who moves where recorded (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- Tama and Yunan Tsujikonō spelled with the macron, the Oxford comma as a voice rule, and a list of pending story beats (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- 29 Library pages on Yezo in October 2018, the CPTPP signed but not ratified, the Iburi earthquake dated, and the card panel tested (no card changed) (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- The Oxford comma in every line players read (2,268 commas, Cameron's lines included), and where the Coast Guard may board foreign boats (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- District casework: 55 events (EV870 to EV924) from Cameron's package and his edits, gift and recall rulings, 100 ideas sorted (none built), and CA52 no longer on stage at the Sapporo Stage (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- (Set aside 2026-12-28, not in the game) Cards, first batch: Cool Off (a clean turn lowers the gaffe meter), six repaired cards, audience bonuses from 30%, C68 renamed, opponents attack and gain 2 more; an outline for answering accusations with a card (2026-12-27, Cameron; branch `claude/clever-goodall-aagrc8`)
- The card revision saved as a proposal, on hold: suit identities approved, all 70 cards drafted, `design/proposals/card_revision_2026-12-27/PROPOSAL.md` (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Playtest batches 1 to 8: missing replies and staff names, Parliament wording, clear and larger icons, one ticket for one trip, no white blocks behind text, 円 only, a new week report with party changes (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Travel paid by direction, Credibility as bars in the suits' card colors, event hours checked with the choice's, 42 drafted replies, the Office dressed behind every card (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Station slider: the destination is the heading and an idle train hops; Namu is the Speaker wherever a floor vote is shown (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Quality of life, first batch: no small print, fuller pages, the Directive after the CPTPP vote, an energy warning, list filters, figures for undrawn people; outline for one way back and a wording table (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Sixty approved wordings, one "‹ Back" at the bottom left of every framed page, and dates with four-digit years (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- "‹ Back" at the bottom left on the Gauntlets list, the older windows, the arena's Details page, and the Campaign Office's choosing pages (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Short questions (Payments, Fire, New game, Load a save, Abandon, End the work week) are pop-up cards, and only the question on screen is answered (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice review started: evidence file, voice guide 1.3 draft, and 12 pilot pieces on paper for Cameron's marks (documents only) (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Full gate on the day's changes: four failures fixed (one label color, three tests), and a text sweep four times faster (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice pilot version 3 after a second pass, with six rules waiting for Cameron (documents only) (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice pilot version 4: rulings on group names, humor, and length applied, and 72 proposed names in context for Cameron's yes or no (documents only) (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- The bin-pickup answer (VQ475 D) is a promise of 2 hours, and Yezo's Air Force is at Misawa beside US forces (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- Story follow-ups wait at home and no longer stop a trip abroad; the flight card names who waits and the campaign days a trip costs, Lumina's clock stops abroad, and the mayor's housing question is open two weeks (2026-12-28, Cameron; branch `claude/clever-goodall-aagrc8`)
- A shōtengai is a "shōtengai" or a "shopping street", never an "arcade": 82 cells reworded (2026-12-29, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice pilot version 5: Cameron's 13 rewrites read and cleaned, 27 more redone his way, 58 local group names approved, and people in a result may be funny while the narrator may not (documents only) (2026-12-29, Cameron; branch `claude/clever-goodall-aagrc8`)
- The voice pilot is in the game (8 events, 8 replies, 2 claim stories), a Local Groups tab with the `{group:BO06}` chip, a Story column on Claims, six voice rules, and The Boss as a plot idea (2026-12-29, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice review, wave 1: 692 results of the Decision! scenes, broken promises, and six follow-up chains rewritten as short scenes, `tools/voice_batch.py`, and 16 results for Cameron to mark (2026-12-29, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice review: the remaining 593 events rewritten, the leading group named again in 171 setups, and ten results in two versions for Cameron to mark (2026-12-29, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice review: all 822 events gone through again in the plain voice of Cameron's marks, 2,986 results, no humor written by Claude (2026-12-29, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice review: every visitor reply in the plain voice, 1,632 Office Hours questions and their kept promises, `tools/reply_batch.py` (2026-12-29, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice review: 79 claim stories and all 401 dinner and tour answers in the plain voice, `tools/story_batch.py`, and refreshed art lists (2026-12-29, Cameron; branch `claude/clever-goodall-aagrc8`)
- Twelve more opponents drawn (83 of 165), with DI89 Umiko Sagawatari and DI90 Aiko Fujiwara met in the District (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Defeated pictures for the four protagonists in both outfits, icons for the twelve city gifts and the street supplies, SH76 is Pastiglie al Limone, and Aiko Fujiwara (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- News strip, hallway lines, places, and milestones in the plain voice from Cameron's 54 marks (about 3,400 texts), `tools/line_batch.py`, and slips fixed in 143 debate lines (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- The stiffest stock debate lines of BI01 to BI50 rewritten for their own bill: 1,090 lines, `tools/stock_batch.py` (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Full gate after the voice review: committees and ministries named the canon way in 11 texts, two click tests corrected, and the canon-name test added to `tools/content_tests.sh` (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Shorter event results (703, now about 78 words), all 358 kept promises with their own openings, and 674 news lines without "says that" (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Four fixes from a gameplay review: Office buttons on a first launch, the Funds limit said on the briefing, a two-second wait on a yes that cannot be taken back, and a readable last-gaffe warning in every look (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- The result card says what the Funds limit turned away, and names the pay of the run's own difficulty (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Mock-ups of the impact pass and the beginner section (proposal only) (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- The last result card tells the bonus for finishing a gauntlet, meetings and votes tell their pay, and every Funds giver says what the limit turned away (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- The impact pass: cards strike, the bar follows, three stamps, a tap skips, and the setting Battle moves (Full, Short, Off) (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Second mock-up of the beginner section: a five-step lesson with universal rules only, hidden Office buttons (proposal only) (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- The beginner start: a switch on New Game, a three-page story, a five-step lesson in the first arena, and Office buttons that arrive one at a time (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Credits and Legal under Administration, and the catalog of licenses and store requirements in `design/LEGAL_AND_CREDITS.md` (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Clean picture files: no prompt text, Creator Lotus Monogatari on all 2,181, and `tools/clean_images.py` for every new one (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Eighteen new pictures without logos and emblems (lions for the Merlion, a green star, an invented van badge); the rest of the logo list cleared by Cameron (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- Five more opponents drawn (88 of 165): OP03, OP05, OP29, OP39, and OP44; Kina Kewtum is a woman and Yakuwakka Yayarini a man (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)
- The Library now says 62 men and 39 women sat in the 2018 Assembly, as the Opponents tab does, and lists their heritage without counting anyone twice (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- Seven more opponents drawn (95 of 165): OP07, OP24, OP36, OP42, OP47, OP53, and OP75 (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- Every opponent but thirteen can sit in at least 60 rooms: 85 people given about 2,860 seats (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- Protesters against either outcome of every bill (196 lines), the two protest groups as visitors with scenes and events, and 65 hallway lines for people who had none (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- The font error when the look changes: the old look's fonts are held until the new one is on (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- Full gate after the seating and the protesters: nine answers of the new protester questions give less or cost more, the economy reports refreshed, and the Office Hours tests added to `tools/content_tests.sh` (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- Review of the card mechanics: refine the 70 cards before adding any, with the order and four decisions (document only) (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- Stronger opponents and fewer turns tested: varied moves with answering cards, not flat bigger moves; stronger attack cards withdrawn (document only) (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- The card draft to edit, `design/review/CARD_DRAFT_2026-12-31.xlsx`: 12 answering cards, wider opponent moves in Tier 1 and Tier 2, and higher starts in three kinds of arena (on paper only) (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- The card draft says "gets ahead of" an attack or a gain, not "answers" (on paper only) (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- The 70 revised cards are in the game: a condition for each suit, twelve that get ahead of the announced move, Cool Off, stronger Tier 1 and Tier 2 opponents, and higher starts in three kinds of arena; no new cards (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- A selected card's name in the hand is written at full size and scrolls when it is longer than its plate (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- Cool Off is a lesson at the Speech Coach, who now stands in his room and speaks (34 lines); guard piercing checked on all 8 cards and told in the battle message; 269 debate lines for 29 bills (2026-12-31, Cameron; branch `claude/clever-goodall-aagrc8`)
- Songs on CD (24, from the Sapporo Stage, Tokyo, and Lima), the stage director's offer when a song ends, the BO4 video in the Library, and "Do this" under the text of every activity (2027-01-01, Cameron; branch `claude/clever-goodall-aagrc8`)
- Party cards: three concepts with every card drafted and tested on paper (proposal only) (2027-01-01, Cameron; branch `claude/clever-goodall-aagrc8`)
- Party cards built: 15 cards from the six parties for Directives met, votes on a party's side, and an opinion of 80; three in a deck at most, and a card rests when the opinion falls (2027-01-01, Cameron; branch `claude/clever-goodall-aagrc8`)
- Each new opponent starts with no guard, both sides of an attack show the right face, guard is written on the figure, and the gauntlet's organizations have their own heading on a vote's result (2027-01-01, Cameron; branch `claude/clever-goodall-aagrc8`)
- One thing at a time when an opponent is argued down or an arena ends: hit, line, stamp, then the next one under a "Next up" plate; a new move drops old lines (2027-01-01, Cameron; branch `claude/clever-goodall-aagrc8`)
- Pop-ups, the card view, result cards, and older pages wear the look in use, the cream paper is Woodblock's only, and the Yezo Office pins say only the button's name (2027-01-01, Cameron; branch `claude/clever-goodall-aagrc8`)
- An arena in a city's look no longer runs off the screen at Large text or with Finish the meeting, and the art checklist is refreshed (2027-01-01, Cameron; branch `claude/clever-goodall-aagrc8`)
- Six more opponents drawn (101 of 165): OP26, OP56, OP68, OP113, OP117, and OP142 (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- A visitor's picture moves right, and a wide group gets a little smaller, so the name plate covers nobody; three names stand one under the other (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- Eight more opponents drawn (109 of 165): OP08, OP49, OP86, OP89, OP95, OP96, OP137, and OP152 (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- The Winter Crane's three dances in the Library, and a smooth BO4 concert video (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- Two more opponents drawn (111 of 165): OP59 and OP85 (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- Harder arenas in Tier 1 (one change each) and Tier 2 (two each): turns, gaffe limit, energy, opponent start, or threshold (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- Voice and Tone Guide 1.4: one clean version with a quick reference, later rulings added, replaced rules taken out, and the outlet manners approved (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- A filter on the Gauntlets page no longer turns blank or cuts its word after a few taps (2027-01-02, a tester's report; branch `claude/clever-goodall-aagrc8`)
- A Gain that takes people from the opponent's side meets their guard first (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- The player's guard stops the opponent's Gain in the same way (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- Older character pictures fitted like the new ones: 76 crouching, kneeling, and seated poses keep a standing person's scale, 266 blank borders trimmed, and close-ups keep a crouching face in view (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- Character picture review: estimated heights, look-alikes, and quality flags for Cameron's marks (documents only) (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)
- DI71 Shingo Ueda keeps the drawing shared with CB44 Akira Nishimura, and the art checklist has a "Pictures to revisit" part with CB44 and the quality list (`design/ART_REVISIT.md`) (2027-01-02, Cameron; branch `claude/clever-goodall-aagrc8`)

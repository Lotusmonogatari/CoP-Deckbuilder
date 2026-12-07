# Coliseum of Parliament: new session start-up (2026-11-30, refreshed after the Rumor! and Scandal! build and the guidance-document review)

Point the assistant at this file at the start of a new session. The brief and the working rules are in `CLAUDE.md`; `README.md` is the short snapshot. This guide replaces the 2026-11-22 version.

## 1. Executive summary

| Item | State |
|---|---|
| Game | Godot 4.5, GDScript, portrait mobile card battler. Fictional nation Yezo (101 seats, floor majority 51, no early elections). |
| Repo and branches | `lotusmonogatari/cop-deckbuilder`. Work on the designated session branch; merge to `main` only after `tools/verify.sh` says "All checks passed" and Cameron says merge. `main` and `claude/focused-rubin-dz896z` were identical at 41dc2aa (2026-11-30); the guidance-document update after it is on the branch only. |
| Workbook | `design/Game_Workbook.xlsx` |
| Content (`data/`) | 290 stage rows, 122 levels, 70 cards, 32 organizations, 134 opponents (OP133 and OP134 are the whips), 52 floor-vote bills, 194 visitors (VI175 and VI176 the whips, VI177 to VI194 the area characters promoted) and 581 visitor questions, 127 events, 44 shop items, 21 staff, 64 staff tasks in 8 families, 180 bill components, 9 cosmetic packages, 118 Places, 25 Decision! scenes, 127 Area Characters, 6 Campaign Staff, 107 Party Weekly Targets, 92 Venue Milestones, 64 Accusers, 65 Claims, 7 Outlets, about 3,900 Opponent Cues rows and 1,956 Text rows. `design/CHANGELOG.md` has the detail. |
| Tests | About 2,990 GUT tests (about 285 scripts) and 66 real-click interaction tests. `tools/verify.sh` (export, compile of every script, unit tests, click tests, and the text sweep in three styles at three text sizes) takes about 15 to 18 minutes; `hand_input_test` is a known font-load flake (rerun the gate); `aspect_matrix_test` was a real Large-text layout bug, fixed on 2026-11-29 (see open item 25). |
| Missing | Effect, voice and interface sound files (the 14-track background playlist and five Sound sliders are built), most character art (opponents, students, PC02/PC03; every visitor now has a picture), 8 goods icons, `OUT_NEIGHBORHOOD`, and the two-offices art (four District office pictures, `TRAIN_INTERIOR`, `TICKET_*` icons, the three District rooms; a labelled placeholder shows until each exists). No real-phone build yet (milestone M6). |

## 2. The document map

| Read | For |
|---|---|
| `design/GAME_DESIGN.md` | What the game is and how its parts connect, as a story |
| `design/GAME_SYSTEMS.md` | **The exact mechanics**: resources, growth and decline, where the player chooses, and every piece of run state |
| `design/INFORMATION_STANDARDS.md` | **How the player must be told things**: what is shown before and after a choice, the terms, who may say what, layout |
| `design/ARCHITECTURE.md` | How the code is organised, the rules-versus-screens split, pitfalls |
| `design/CONTENT_GUIDE.md` | How to write levels, stages, events and the content they depend on |
| `design/EDITING_TEXT.md` | How to reword existing text, tab by tab |
| `design/STAFF_ASSIGNMENTS_RUBRIC.md` | The measurable test rubric for the staff mechanic, and how to run it |
| `design/CHANGELOG.md` | A summary of September and October, then every dated change since 2026-11-01 |
| `design/CLEANUP_CANDIDATES.md` | Things that look removable. Nothing is deleted without Cameron's say-so |

## 3. The person and the working rules

- Cameron is the designer and a legislature expert. He is not a programmer. He is often on a phone: ask decisions as popup questions (AskUserQuestion, at most four per popup), not long Markdown, and publish anything he must read as a short mobile-friendly page when it is more than a few lines. He likes tables, quick-reference layout and an executive summary on medium and long answers.
- Never decide design or canon for him. Draft, label the draft, and let him correct it. Names of characters, parties, committees and places come only from the data. Staff Biography and Role Flavor Text are his to write.
- Ask before adding a dependency, changing a data schema, renaming an ID, or resolving anything marked open. More than about 150 lines of new code: outline first and wait. He says "go" to approve outlines and "merge" to approve merges. **No deletion or removal without his say-so:** candidates go in `design/CLEANUP_CANDIDATES.md`.
- No sentence lives in a script and no design number lives in a script (workbook Text and Balance tabs; `tests/test_balance_keys.gd` enforces the second).
- Rules code (`scripts/rules/`) is pure, with no UI or scene access. Every rules bug fix gets a test.
- Commits: small, plain-English messages, ending with the `Co-Authored-By:` and `Claude-Session:` lines the session reminder gives. Do not open pull requests unless asked.
- Dates are YY.MM.DD everywhere. `WeekCalendar.parse_date()` is the one parser.

## 4. Commands

```
tools/setup_tools.sh                       # a fresh machine or session: Godot (tools/get_godot.sh) plus the Python packages in tools/requirements.txt (openpyxl, fonttools, Pillow)
tools/get_godot.sh                         # just Godot, if .tools/godot is missing
.tools/godot --headless --path . --import  # after adding a class_name script
python3 tools/export_data.py               # must say "No errors" (add --accept-wording when Text rows change)
python3 tools/workbook/check_formulas.py   # Excel-repair check; verify.sh runs it
.tools/godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit
tools/verify.sh                            # the whole gate, about 15 to 18 minutes; run it once, right before a merge (merge only on "All checks passed")
tools/verify.sh --quick                    # data, boot and unit tests only, about 3 to 4 minutes: use while working
tools/click_test.sh NAME [NAME...]         # just the click tests you name (12 to 36 s each); --list shows them all
python3 tools/subset_font.py               # re-cut the Japanese fallback font when test_font_coverage says a new name is missing (installs fonttools itself if needed)
python3 tools/cue_coverage.py              # which opponent bill-line pools would repeat inside 30 turns
python3 tools/outdoor_backgrounds.py       # the outside scenes: drawn?, who uses them, art prompts
xvfb-run -a -s "-screen 0 1080x2340x24" .tools/godot --path . --resolution 1080x2340 <scene>   # screenshots / one click test
```

When a gate's log is checked, look for the real "All checks passed" line; words like "failed" also appear in test names. Do not edit files while a gate runs. The "Parse Error: NavigationServer2DManager" lines in GUT output are harmless noise.

## 5. Things that bite

The code-level ones are in `design/ARCHITECTURE.md` section 8. Workbook and content ones:

1. **Never save the workbook with openpyxl** (it corrupts cached values). Edit with `tools/workbook/wbx.py` and run `python3 tools/export_data.py` after every edit. Header cells need `style=''` (or `style_from=1`). Setting cells without `save()` loses the edit. Copy a row with `w.copy_row(...)`, not by reading `rows()` and writing it back. A workbook upload from Cameron can land on `main` while you work: take his file in a merge and re-apply your edits with `wbx`.
2. A blank workbook cell exports as JSON null; guard `str(null)` and `int(null)`.
3. Agent-written text edits need guards: keep place names and proper names, keep digits, enforce word limits.
4. Content-budget tests pin visitor choice values and per-organization tastes; a content edit can trip them.
5. The export saying "No errors" is not the whole check: run `tools/verify.sh`, `python3 tools/content_depth.py` and a bot trial for new rooms.
6. The workbook's structured columns are the truth: when text and a column disagree, change the text. Drafting rules (the discard tiers) only warn.
7. Protagonist rows in the Opponents tab (OP06, OP22, OP35, OP40) are never seated; a test enforces it.
8. Tests must read workbook values, never type them.
9. Staff pictures resolve `SF01_{expression}.png` first and a plain `SF01.png` last; an `OUT_*` background id shows the Town Hall until its own picture exists.
10. The Decline generator under `tools/workbook/archive/` is a one-off; add a new event's Decline by hand (1.5 times the shortfall of the staff choice against choice A).
11. Shop item IDs were renumbered (2026-10-04): quote an item by name in prose, and never assume an old ID.
12. **Offices in tests.** A real-click driver must stand at the office of the level, event or promise it uses (`GameState.office_location = Offices.CAPITOL` or `DISTRICT`), or the list will not show it. `verify.sh` exports `COP_NO_RANDOM_EVENTS`, `COP_NO_CONTINUE_DELAY` and `COP_NO_TRAVEL_FADE`. Unit tests that count levels or events by office move with the data (`test_offices_travel`).
13. **Place tokens** (`{place:harbor}`, `{office_city}`) are filled when a protagonist is chosen (`DataDB.use_protagonist`); text read before that shows the token. An event that uses a token must list its type in Needs Place.
14. **The strategy bot knows the offices** (`tools/strategy_playtest.gd`): `PLAYTEST_OFFICES=0` plays the older way (offices ignored, no travel hours), the default plays as a batching player on the rail pass. Runs of 30 weeks take about 1 to 2 minutes each; `tools/strategy_runs.sh` runs four at a time.

15. **Python tools install themselves.** `tools/requirements.txt` lists the packages (openpyxl, fonttools, Pillow); `tools/setup_tools.sh` installs them with Godot, and `tools/verify.sh` and `tools/subset_font.py` fetch them when missing, so nothing depends on what a session happened to have installed. Re-cut the Japanese font (`python3 tools/subset_font.py`) whenever new names add characters; `tests/test_font_coverage.gd` says when.
16. **Click-test switches.** `verify.sh` and `click_test.sh` export `COP_NO_RANDOM_EVENTS`, `COP_NO_CONTINUE_DELAY`, `COP_NO_TRAVEL_FADE`, `COP_NO_DIRECTIVE_CARD` and `COP_NO_ACCUSATION_CARD`. A test that needs the party whip's Directive card (`directive_card_test`) unsets the last one; a test that turns chance events on must keep it set or the card stands in front of the scene.
17. **A panel's Back and Confirm are a pinned foot.** In `Overlay` (every plain panel) they sit below the scrolling column, not at its end, and the list's own bottom margin is raised by the foot's height (`Layout.set_designed_margin`). A click test that scrolls must not aim at the foot's rows; unit tests look for the buttons under `Foot/FootColumn`.
18. **Redraw in place when you can.** A screen thrown away and rebuilt after a change starts at the top for a frame or two (the Market's jolt, 2026-11-29). The Market updates only what changed (`OfficeScreenFrame.replace_row`, `set_chips`). Staff Assignments, Office Management and Events do the same through `OfficeScreen._sync_frame` and `OfficeScreenFrame.sync_rows` (rows compared by `signature`); every other frame screen keeps its scroll place but still redraws. To move one over, build its rows and call `_sync_frame(panel, title, tab, chips, rows, footer)` before drawing.
19. **Words come from the workbook, including button names.** Two Office buttons had their text fixed in the scene file (`OfficeScreen.tscn`), so renaming them in the Text tab did nothing; `OfficeScreen._build` now sets them. A test must compare against `Text.say(...)`, never a typed name; `test_campaign_staff` and `test_venue_activity_state` now read the workbook's own rows.
20. **File names are plain ASCII.** Picture and icon names are file names the code pulls ("DRIED_HOKKAIDO_SCALLOPS"); the accent belongs in the display name ("Dried Hokkaidō Scallops"). The exporter refuses an accent in a Shop, Cosmetic Packages, Venues or Venue Activities icon or background.
21. **Romaji follows the Japanese name order** (family first) in Visitors, Area Characters and Campaign Staff; the English Name column stays given-first. Names written given-first in Japanese (foreign names with a middle dot) keep that order.

## 6. What was done most recently (2026-11-06 to 2026-11-29)

Details are the sections at the end of `design/CHANGELOG.md`. In short:

- **2026-11-23 to 2026-11-26 (merged):** the CPTPP Decision! sequence and two whips (P15); Capitol venues, the Library's Codex and activities, the Sapporo Stage, Area Characters and overheard lines (P16, P18); the economy rebalance and its map (P17, P19); election cycles, the Campaign Office, Campaign Moment! scenes and the end of the run (P20); Political Capital, Blunders!, credibility and the PC sinks (P21); campaign skins (P22); two save files; run statistics.
- **2026-11-29 (merged to `main` at 41cc8f8; the full gate passed; the cleanup pass after it is on `claude/focused-rubin-dz896z`):**
  - **Party Weekly Targets:** at each week's start the player's party whip brings a Directive in two steps: the whip's picture with the cue, then an information card (the target for one organization's standing, and what meeting or missing it pays, always standing with Party Headquarters). Settled at the start of Going Home. `PartyWeeklyTarget`, `GameState.weekly_directive`, 107 workbook rows (Cameron's text).
  - **Visitors VI175 to VI194:** 114 draft questions, rooms and rewards; whip cue lines for OP133 and OP134 (drafts); names across the Area Characters and Campaign Staff tabs; romaji in Japanese order; CA46, VEN04 and VEN05 stay single names.
  - **Seven tester reports** (`design/review/TESTER_REPORTS_2026-11-28.md`): the hour counters refresh, Office tiles fit at Large text, Back is a pinned foot on every panel, Office Hours' Continue stays on screen.
  - **Market and Reputation** are the new button names; the Market updates in place after a Buy; Venue Milestones read their new Venue ID column and work for every kind of activity.
  - **In-place updates:** Staff Assignments, Office Management and Events change only the cards that changed (`OfficeScreenFrame.sync_rows`, row `signature`s, `OfficeScreen._sync_frame`); the other frame screens keep their scroll place and still redraw.
  - **End of Week Payments** read "None" or "##円" for each part, in the box and the breakdown; the Text tab's English column is a `sentence` column in the exporter so a row may say "None".
  - **Calendar and battle fixes:** the calendar square reads "N Work Hours Left Today" (weekends too); `LineFit` keeps an opponent's long name-and-title to two lines (the real bug behind the `aspect_matrix_test` flake); Sit and Listen and Watch the Performance now show the milestone's gift.
  - **Cleanup pass** (`design/CLEANUP_CANDIDATES.md`, last section): dead Office code, four unused scene panels, 30 Text rows, 14 finished picture folders (about 210 MB) and the Zen Kaku font went; the schema-level candidates stay listed.

- **Decision! scenes (new, 2026-11-21, four phases, merged):** the **Decision Scenes** tab. A scene wraps an event (Mandatory: opens by itself on its date and moves you; Optional: opened from the Events screen inside a window, and lapses with the reserved choice `L` as its penalty), with follow-ups (up to five per first scene, branching), `Activates` (a level, stage, named Floor Vote, event or unlock) and its own speakers and pictures. 25 scenes exist: DS01 to DS10 (the Prime Minister's address and the CPTPP chain with two whips and two votes, P15), DS11 to DS24 (Campaign Moment! drafts by Claude, P20) and DS25 (Stepping Aside); none has a scene picture yet (the `DEC_PLACE_*` fallbacks are undrawn) and the speakers OP27 and OP29 have no art. How to write more is in `design/CONTENT_GUIDE.md` and `design/proposals/DECISION_SCENES_SCHEME_2026-11-21.md`.
- **UI styles (changed 2026-11-21):** **Woodblock is the default** (Rules tab `default_ui_style`); the old Living Office is the package **Yezo Office** (CP09); all three are packages at 1 XP; the style picked on the New Game screen is owned free; a run or save with no pick is given Woodblock free. Known issue: organization icons on Woodblock's light paper reach about 2.8 to 1 on some chips.
- **Visitors (2026-11-21 to 22):** pictures VI101 to VI125, VI168 and VI169; VI123 and VI124 renamed (Javier and Gabriella Santos); **VI168 Picante Paul** and **VI169 Kakata Jishinka** (Capitol only; drafts); a **Seasons** column on Visitor Questions (a question with seasons is only asked in those months; a general matter also takes the season before, a temporal "now" matter only its own); 42 older questions tagged. The Liberal Party is canon but **historic, not in the parliament** (`design/proposals/LIBERAL_PARTY_VALUES_2026-11-22.md`).

- **Two offices (new, 2026-11-20, slices 1 to 7):** the player stands at the Capitol (Sapporo) or a District office (Noheji, Akeno Shinmachi, Teine Ward, Daikoku for PC01 to PC04). Levels, events, promises, notices, ticker lines and visitors carry a `Location`; the level list shows only what can start where the player stands; a trip is a train strip drag (or tap) that spends hours (7 / 1 / 1 / 6 by rail pass); tickets in the Marketplace (SH42 to SH44) change the mode; 24 "mixed" levels charge their built-in trips (`Travel Trips`); one trip in 8 by pass or paid ticket brings a train encounter (EV105 to EV110); the Places tab and `{place:...}` tokens give each district its own names; eight protagonist levels (LV115 to LV122) use the new Protagonist column. Rules: `GAME_SYSTEMS.md` section 3.1; plan and decisions in `design/proposals/TWO_OFFICES_*_2026-11-20.md`; the hours re-simulation and the PC01 and PC04 rating options in `design/review/two_offices_hours_2026-11-20/REPORT.md`. Everything written for it (prices, encounters, place names, the eight levels, text) is a draft for Cameron.
- **P9 to P12 (2026-11-17 to 2026-11-19):** the three UI styles (Living Office, Broadcast, Woodblock; `UiStyles`), End of Week Payments, the Brand B start screen and app icon, built-in problem reporting (hold three fingers for two seconds), the card hand and play-spot rework, Resign by holding five seconds, crisis levels that cancel on recovery, and the level briefing redrawn (`LevelBriefing` pure data, `LevelBriefingView`, three style palettes).

- **Stage results and saves:** a stage's result is saved when shown, so closing the app on a loss still counts it; every button press saves; haptics (with a setting); the Android back button is deliberately inert.
- **Resign:** a two-part screen (normal layout, then the mirrored goodbye and the title), available only while all three standings are far down.
- **Money:** party dues are 50,000 + 10,000 per 15 Party support above 40 + a share of the week's earnings (5% Relaxed); the national awareness dues relief is 50,000; Tier 0 stage pay is capped at 30,000; the Funds-cap petition leaves the Marketplace at the ceiling.
- **Lost Acts:** a failed win/lose stage in a bill level shows party-colour or gaffe cues; a lost Act records an absent vote. Whether a bill returns depends on its result (2026-12-07): passed, or failed with 51+ Nays, never; failed with fewer Nays, after 1,248 hours (six months), whatever the player voted.
- **Rooms and items:** the lobbyist's organization always applies scrutiny; the TV debate bar shows the opponent again; items that take hours show a greyed Use button when there is no time; Your Record's changes sit behind buttons.
- **Content:** transitions for custom-bill stages; EV83 to EV94 (twelve events favorable to six organizations); visitors 58 to 78 and 144 and 167 (VI167 has no stage, reward, penalty or questions yet, so it never appears); the Japanese font was re-subset for new names.
- **Characters list (new, 2026-11-13):** Administration, Characters. A scrolling list of every opponent and visitor; the button colour is the party colour, the player's party colour for a party body with no named party, or one muted tier colour (nine Balance rows). Unmet people read 誰ですか。 (a deliberate exception to English-first). "Met" is saved in `GameState.met_characters` and recorded when someone actually appears. Rules in `scripts/rules/CharacterCodex.gd`, UI in `scripts/ui/CharacterCodexPanel.gd`.
- **Staff Assignments (new, 2026-11-16):** staff have wages and Loyalty; each workday delivers tasks (64 tasks, 8 icon families, a ramp from 0 tasks in week 1 to 15) that the player gives to staff on Management > Staff Assignments; Due tasks nobody takes cost a penalty; events can delegate to staff. A person's day is 8, 9 or 10 hours by rank. Read `design/GAME_SYSTEMS.md` (Addendum: staff wages, Loyalty, daily tasks) and `design/STAFF_ASSIGNMENTS_RUBRIC.md` (the test rubric; run `audit/tests/staff_rubric_run.tscn` after any change to the staff tabs or rules).
- **Items with uses (new, 2026-11-16):** a Shop row's Uses column; copies wear out; six office-supply items SH36 to SH41 (Printer, Shredder, Flex-Work, Priority Inbox, Commendation Gift, Lunch Delivery) and the Kaiju-sized coffee and tea (2 uses) are the staff items. The Printer, Shredder and Priority Inbox act at once.
- **Words stay whole:** the `TextFit` autoload stops a wrapped word splitting across lines.
- **Hard-coded numbers moved (2026-11-17):** the Restless boost share, a patron request's tries, and four fixed ids (training coupon, bill vote stage, the two party-dues organizations) are now Balance and Rules rows.
- **Reviews (read-only reports):** `audit/` (project audit), `audit/gameplay/` (gameplay review), `design/review/ORG_REPRESENTATION_2026-11-13.md` and `ORG_OUTCOMES_2026-11-13.md` (how events and visitors treat each organization).

- **Cleanup pass (2026-11-20):** the old Level Bonus block, 14 retired briefing Text rows and some dead code were removed; what was kept and why, and the new candidates, are at the end of `design/CLEANUP_CANDIDATES.md`.
- **Art list for the two-offices build:** `design/ART_ASSETS_TWO_OFFICES_2026-11-20.xlsx` (14 assets: asset ID, file name, text name, how it is used, size, whether it is wired).

## 7. Open items

| # | Item | Notes |
|---|---|---|
| 1 | Audio build, step 1 (sliders and the music playlist built 2026-12-01; still to do: interface and stage-change hooks) | Five sliders, a Sound page in Administration, interface and stage-change hooks, vibration switch. Brief: `design/proposals/AUDIO_BRIEF_2026-10-26.md` |
| 2 | Real phone build | Milestone M6; Image Pan's tilt direction and the new portrait sizes need a real phone |
| 3 | Art | Opponents, students, visitors, PC02/PC03, 8 goods icons, `OUT_NEIGHBORHOOD`. Character art is Cameron's pipeline; Claude writes prompts on request |
| 4 | Election Day results | Election Strength feeds the Candidate Selection score, the polls and the Campaign Office (P20, from Cameron's "Election and campaign: final guidance"; segments, credibility and Political Capital are from his "Economy" guidance, P21). `ElectionOutcome` is still a stub that seats every selected player. His decided direction is in its header and in `GAME_SYSTEMS.md` (P20 phase D): a district seat can be lost on low strength (game over), the safety net falls back to a list seat, results feed party and personal success through thresholds. **No numbers yet**: ask before adding them | Work plan and list of needs: `design/proposals/ELECTION_CAMPAIGN_WORK_PLAN_2026-11-30.md` |
| 5 | Unused stored numbers | `segment_favorability` is stored but read by nothing since segments are computed from standing and suit plays (P21); the Sanban tab's low/high "consequence" notes are text only; `GameState.xp_earned_total` and `SaveManager.LEGACY_MANUAL_PATH` are read by nothing. All are schema-level cleanup candidates awaiting their own go |
| 6 | Cleanup | The safe candidates were removed on 2026-11-29 (Cameron: "Remove the cleanup candidates"). Still listed in `design/CLEANUP_CANDIDATES.md`: the unread workbook columns, the unused Shop effect code and columns, `segment_favorability`, and the mock-ups in `design/proposals/img/` (kept as references) |
| 7 | Ministers | Five ministers sit in every TV debate; Cameron chose to leave it |
| 8 | MC²T results | `design/review/MC2T_REPORT_2026-11-06.md`: touch targets (93% under 44 pt), no mid-stage save, "Boosters" naming clash; kit ready for a 5-player round on a real phone. Decisions are Cameron's |
| 9 | Gameplay review leftovers | `audit/gameplay/00-summary.md`: Tier 1 and 2 pay less XP per hour than Tier 0 and repeats do not decay; meters hit their ceilings by week 4 to 8; no audio. Cameron decides |
| 10 | Taxpayers' Alliance | Still the most over-represented organization with net negative outcomes (EV83 choice C and the Decline rows); a rebalance was offered, not approved |
| 11 | VI167 | Done 2026-11-13 as a draft: 16 rooms, standing and six questions (VQ424-VQ429). Cameron to rewrite |
| 12 | Characters list | Colours and the nine Balance rows are drafts; opponents faced before 2026-11-13 show as unmet until they reappear; unmet popup not yet seen on a phone |
| 15 | Staff Assignments tuning | The rubric (`design/STAFF_ASSIGNMENTS_RUBRIC.md`) has no FAIL; R4.2 (net points a week) is a WARN and the week 4 to 5 ramp step is a cliff (`audit/staff_tasks_tuning.md`). Item prices and the six office-supply items are drafts. Cameron decides |
| 14 | Party-support-locked events | Own-party events and levels that open at a Party support level; proposal in `design/proposals/PARTY_SUPPORT_LOCKED_EVENTS_2026-11-16.md`; needs the Party support re-tune first |
| 16 | Two offices: Cameron's review list (closed on 2026-11-20: no District nudge, the car price stays, LV10 stays, four tickets are enough) | The six train encounters, the 118 place names (six of them, for Misawa, Tohoku and Shichinohe, added 2026-11-20 as drafts), the 29 rewritten events (and the 10 left as written: EV01, EV14, EV18, EV23, EV34, EV51, EV85, EV88, EV92, EV93), the eight protagonist levels, the Text rows. Settled by Cameron on 2026-11-20: the ratings stay (PC01 Easy, PC04 Very Hard), PC01 starts with four plane tickets and PC04 with nothing, ticket prices 10,000 / 30,000 / 60,000円, the spellings Daikoku and Akeno Shinmachi (明野新町), and that Misawa, Tohoku and Shichinohe lie inside Aomori Block 3. Art IDs to draw: `DISTRICT_OFFICE_PC01` to `PC04`, `TRAIN_INTERIOR`, `TICKET_*`, `DISTRICT_LOBBYIST_MEETING`, `DISTRICT_POLICY_STUDY`, `DISTRICT_AMBUSH_STREET`, `OUT_NEIGHBORHOOD` |
| 17 | Pinned art (Cameron, 2026-11-20) | `DISTRICT_LEGISLATURE_1` to `_3` and `DISTRICT_LIBRARY_1` and `_2` are in `assets/backgrounds/` and not used by anything: **pinned for future stages and events, after P14**. |
| 18 | P13 and P14 | **P13 (the Office screens on one frame) is merged** (`design/review/p13_office_screens_2026-11-20/REPORT.md`). **P14 (the 32 remaining screens) is next**: the roadmap is `design/proposals/P13_P14_ROADMAP_2026-11-20.md`; the package is in the repo's upload, not yet copied in; groups 1 to 3 first, then P14b. Cameron's decisions so far: two `panel/` branches, party discs show the leader's portrait else a colour disc with the single kanji (initials BU, YHP, FP, FPI, KJT, CI; Japanese names 仏党, エゾの遺産党, 辺境党, 五無所属, 経済自由党, 国家維新党). |
| 19 | Decision! scenes content | 25 scenes exist (10 CPTPP, 14 Campaign Moment! drafts, Stepping Aside). Cameron wants more written after the other tasks; no scene has a picture, the shared pictures `DEC_PLACE_CAPITOL` and `DEC_PLACE_DISTRICT` are not drawn, and OP27 and OP29 have no art |
| 20 | Woodblock icon contrast | **Closed (Cameron, 2026-11-23): accepted as is.** Some stage Details organization icons reach about 2.8 to 1 on Woodblock's light paper; `party_plate_test` measures them in Yezo Office |
| 21 | Merged branches | The `feature/decision-scenes-*`, `feature/visitor-images-*`, `feature/ui-default-woodblock`, `feature/visitors-vi168-vi169` and docs branches are merged; deleting them needs Cameron's OK |
| 22 | Keyboard on Android | A phone keyboard coming up must not resize other screens: check at the mobile build (M6) |
| 23 | Seven tester reports (2026-11-28, Android): **fixed and merged to `main` (2026-11-29, gate passed); awaiting a look on the phone** | `design/review/TESTER_REPORTS_2026-11-28.md` has the diagnoses: the calendar and docket hours were not refreshed after hours were spent; Woodblock tiles cut words at Large text; Back sat at the end of a 27,000 px list (now a pinned foot on every panel); Office Hours' Continue left the screen after a promise note |
| 24 | Party Weekly Targets (2026-11-29) | Built, merged and through the gate: a two-step Directive (the whip's picture and cue, then the information card), settlement at going home, unit tests and a click test. Open: a look on a phone, and Cameron's rewrite of the draft whip lines and the cues |
| 26 | Draft content from 2026-11-29 | 114 questions for VI175 to VI194 (rooms are the ordinary Office Hours list), 18 whip cue rows (OP133, OP134), CB40 Nonno Mukashika, the Campaign Staff Japanese names and romaji. All for Cameron to rewrite |
| 27 | Milestone gifts on listen, read and watch activities | **Closed 2026-11-29:** Sit and Listen and Watch the Performance showed the person's line but not the gift; fixed, with `venue_gift_test`. Browse the Shelves and People Watching already showed theirs |
| 28 | Frame screens other than the Market, Staff Assignments, Office Management and Events still redraw after a change (they keep the scroll place) | `_sync_frame` is the one-line way to update in place; do it when a phone check shows a flicker |
| 29 | Duplicate people | VI177 to VI194 are the same people as Area Characters rows: a name change has to be made in both tabs |
| 25 | `aspect_matrix_test` flake was a real layout bug | **Fixed 2026-11-29** (`LineFit`, `battle_long_title_test`): a long opponent title took three lines and pushed End Turn past a 1920-tall screen at Large text. 60 random battles fit now |
| 30 | Rumor! and Scandal! (P21 phase D) | **Built and switched on (2026-11-29).** `Accusations` (rules), `GameState.accusation_*` and `resolve_accusation`, the card in the Office (`_show_accusation_if_any`), the open Rumor! on the Events screen, growth at the week's end, colleague accusations and `accusation:H01` in a Decision! scene's Activates; `design/GAME_SYSTEMS.md` has the rules. **Cameron approved the drafted pool as it is** (Accusers 60 Approved and 4 `Needs community review` for BO28 and BO29, Claims 65 Approved, Outlets 7) so the mechanics can be played, and will revise it afterwards; the accusers are placeholders ("Representative A/B"), and PR07's English name "Aomori Blue Sky 109.9" is a draft. **Temporary triggers:** Rules `accusation_triggers` fires hand-made H01 and H06 at a week's end while Reputation is under 5 (PC04 starts at 0, so a PC04 run meets them in week one). The other hand-made claims (H02 to H05) are fired by nothing yet. Click tests export `COP_NO_ACCUSATION_CARD` (only `accusation_card_test` turns it on). Open: org names read oddly in "{accuser_title} of the {group}" for a few organizations ("the Our Traditional Society"); the Ainu organizations' rows wait on a community review |
| 31 | Area Characters and venue milestones (reviewed 2026-11-29) | 127 Area Characters (44 CA, 40 CB, 36 DI, 7 VEN), every one with name, Japanese name, romaji, title and a picture. 648 venue lines, 550 of them Cameron's drafts; area people speak by pool and place (speaker `area`), not by their own ID. 92 milestones on 16 activities (52 were Cameron's; **40 drafted by Claude on 2026-11-29** for Eat with Colleagues, Clean the surroundings, Distribute flyers, Place 1,000円, Read about management practices, both Speech Coach practices, the Reference Desk and Catch Up on Paperwork: `tools/workbook/archive/milestones_draft_2026-11-29.py`, drafts for Cameron to rewrite). **Rhetoric Training, both Departures and the four Campaign Office actions have none because the game does not count their uses** (only `do_activity` and the desk reading do); a milestone there needs code first. Five milestones (VM08 to VM12) give flavor text only; VA11's rows were re-sorted by count on 2026-11-29 (each Milestone ID stays with its own row; milestones fire on a count crossed, so the order is for the reader) |
| 13 | Old branches | **Closed (Cameron, 2026-11-29): ignore them.** A session cannot delete remote branches, so do not raise them again |

## 8. A good first message

"Read design/NEW_CHAT_STARTUP.md, check git status and git log -5, and tell me the state in one table before we start."

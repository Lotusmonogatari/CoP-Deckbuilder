# Coliseum of Parliament: new session start-up (2026-12-16, refreshed after BI53 to BI68 and the guidance-document cleanup)

Point the assistant at this file at the start of a new session. The brief and the working rules are in `CLAUDE.md`; `README.md` is the short snapshot. This guide replaces the 2026-11-30 version; the long "what was done most recently" history that used to sit here now lives only in `design/CHANGELOG.md`.

## 1. Executive summary

| Item | State |
|---|---|
| Game | Godot 4.5, GDScript, portrait mobile card battler. Fictional nation Yezo (101 seats, floor majority 51, no early elections). |
| Repo and branches | `lotusmonogatari/cop-deckbuilder`. Work on the session branch the harness names; merge to `main` only when Cameron says "merge", after the checks of the tier the change needs (`CLAUDE.md` section 14, "Check tiers"). Old `feature/*` and `fix/*` branches on the remote are historical (their work is already in `main`); ignore them. |
| Workbook | `design/Game_Workbook.xlsx`, exported to `data/*.json` by `tools/export_data.py` |
| Content (`data/`, 2026-12-26) | 273 levels, 896 stages, 70 cards (and 6 one-use cards, and 15 party cards), 32 organizations, 53 backings, 165 opponents, 6 parties, 98 floor-vote bills (BI01 to BI98; the last twelve are emergency motions), 229 visitors with 1,646 visitor questions, 858 events, 95 shop items, 24 staff, 64 staff tasks, 180 bill components, 9 cosmetic packages, 224 Decision! scenes, 307 Area Characters, 114 venue milestones, 34 venues in the two offices' zones and six cities, 100 pieces of international news, 346 Library documents (84 of them the amended version of a law, 24 of them places), 42 Sapporo Stage events (to 19.09.24), 187 Law Effects rows, 3,102 Text rows, about 16,500 Player Cue rows, 17,300 Opponent Cue rows and 5,300 transition lines. `design/CHANGELOG.md` has the detail. |
| Tests | About 317 GUT test scripts and 115 click-test scripts. Tiers in `CLAUDE.md` section 14: no checks (export only), quick (`tools/content_tests.sh` for workbook content, related tests for code), full (`tools/verify.sh`, 15 to 18 minutes, **ask Cameron first**). |
| Missing | Effect, voice and interface sound files (the background playlist and five Sound sliders are built); most character art (opponents, students, PC02/PC03); 8 goods icons, `OUT_NEIGHBORHOOD`, the District office pictures, `TRAIN_INTERIOR`, `TICKET_*` icons (a labelled placeholder shows until each exists). No real-phone build yet (milestone M6). |

## 2. The document map

| Read | For |
|---|---|
| `CLAUDE.md` | The brief, hard constraints, working agreement, check tiers, change-log index |
| `design/GAME_DESIGN.md` | What the game is and how its parts connect, as a story |
| `design/GAME_SYSTEMS.md` | **The exact mechanics**: resources, growth and decline, where the player chooses, and every piece of run state |
| `design/INFORMATION_STANDARDS.md` | **How the player must be told things** |
| `design/ARCHITECTURE.md` | How the code is organised, the rules-versus-screens split, pitfalls |
| `design/CONTENT_GUIDE.md` | How to write levels, stages, events, bills and the content they depend on (rules 1 to 33) |
| `design/EDITING_TEXT.md` | How to reword existing text, tab by tab |
| `design/VOICE_AND_TONE_GUIDE.md` | The standard for every spoken line; `tools/voice_audit.py` and `tools/bill_voice_audit.py` check against it |
| `design/CANON_RULINGS.md` | **Cameron's lore rulings**, the bill and route facts for BI53 to BI68, and the open canon questions |
| `design/STAFF_ASSIGNMENTS_RUBRIC.md` | The test rubric for the staff mechanic |
| `design/CHANGELOG.md` | A summary of September and October, then every dated change |
| `design/CLEANUP_CANDIDATES.md` | Things that look removable. Nothing is deleted without Cameron's say-so |
| `design/economy/` | The economy map (`tools/economy_map.py`) |
| `design/proposals/card_revision_2026-12-27/PROPOSAL.md` | **On hold:** the card revision (suit identities approved, 70 cards drafted), its rulings, and how to pick it up |

Working papers (finished plans, specs, reports) are in `design/proposals/`, `design/review/` and `design/bench/`; read one only when a code comment or the change log points at it. Many of the older ones were removed on 2026-12-16 and are in git history.

## 3. The person and the working rules

- Cameron is the designer and a legislature expert. He is not a programmer. He is often on a phone: ask decisions as popup questions (at most four per popup), not long Markdown. He likes tables, quick-reference layout and an executive summary on medium and long answers.
- Never decide design or canon for him. Draft, label the draft, and let him correct it. Names of characters, parties, committees and places come only from the data. Staff Biography and Role Flavor Text are his to write. His own workbook edits override Claude-written style gates.
- Ask before adding a dependency, changing a data schema, renaming an ID, or resolving anything marked open. More than about 150 lines of new code: outline first and wait. He says "go" to approve outlines and "merge" to approve merges. **No deletion or removal without his say-so:** candidates go in `design/CLEANUP_CANDIDATES.md`.
- No sentence lives in a script and no design number lives in a script (workbook Text and Balance tabs; `tests/test_balance_keys.gd` enforces the second).
- Rules code (`scripts/rules/`) is pure, with no UI or scene access. Every rules bug fix gets a test.
- Commits: small, plain-English messages, ending with the `Co-Authored-By:` and `Claude-Session:` lines the session reminder gives. Do not open pull requests unless asked.
- Dates are YYYY.MM.DD everywhere. `WeekCalendar.parse_date()` is the one parser.
- Cameron may upload workbooks or art straight to `main`: `git fetch` and look at `origin/main` before editing the workbook.

## 4. Commands

```
tools/setup_tools.sh                       # a fresh machine or session: Godot plus the Python packages in tools/requirements.txt
tools/get_godot.sh                         # just Godot, if .tools/godot is missing
.tools/godot --headless --path . --import  # after adding a class_name script
python3 tools/export_data.py               # must say "No errors" (add --accept-wording when Text rows change on purpose)
python3 tools/workbook/check_formulas.py   # Excel-repair check; verify.sh runs it
tools/content_tests.sh                     # workbook content (bills, cues, transitions, visits): about 3 minutes, skips itself when nothing changed; --force reruns
tools/click_test.sh NAME [NAME...]         # just the click tests you name (12 to 36 s each); --list shows them all
tools/affected.py                          # which unit tests, click tests and sweep a change needs (a guide, not the gate)
tools/verify.sh                            # the whole gate, 15 to 18 minutes; ask Cameron first
tools/verify.sh --quick                    # data, boot and unit tests only, 3 to 4 minutes
python3 tools/voice_audit.py               # where spoken lines and the Voice and Tone Guide disagree
python3 tools/bill_voice_audit.py BI53 BI68 [--show]   # per-bill audit of player cues, opponent cues, transitions and visitor questions
python3 tools/subset_font.py               # re-cut the Japanese fallback font when test_font_coverage says a new name is missing
xvfb-run -a -s "-screen 0 1080x2340x24" .tools/godot --path . --resolution 1080x2340 <scene>   # screenshots / one click test
```

Long runs exceed a tool call's two-minute limit: start them with `nohup ... &` and poll the log, and wait for the real "Content tests passed" or "All checks passed" line (words like "failed" appear in test names). Do not edit files while a gate runs. The "Parse Error: NavigationServer2DManager" and `res://addons/gut/...` lines in GUT output are harmless noise.

## 5. Importing a bill (BI53 to BI68 worked this way)

1. A bill package (an xlsx from Cameron's content team) is imported with `tools/workbook/import_bill_package.py`. It is slow (about 25 minutes): run it in the background.
2. The importer fixes known package defects every time (ticker `passed`/`failed` operator column, floor-debate room Time Units 2 and Loss Ends Level No, a blank Decision Scene cell, a Question Themes row per bill, and 36 bill-wide Player Cue rows per bill). Read `design/CONTENT_GUIDE.md` rules 21 to 33 before reviewing one.
3. Gating: tier 2 must gate half its bill levels (`test_gated_levels`); a gated level needs a `Host Org` (hosting reveals one hidden level at a time; BO05 reveals exactly two, BO08 none) or an event choice that unlocks it.
4. Member visits come from the Levels tab's Visit Members and Visit Topic columns.
5. Bill-wide Player Cues: 36 rows per bill, 180 lines; most Appeal lines open "Friends,", not all; "!" only in Emotional lines, no digits, 20 words at most, none of the banned words (the full list is in `tests/test_bill_player_cues.gd`). BI61 to BI68 have fresh lines written from each bill's own facts; BI53 to BI60 still carry the package's seeded lines.
6. Run `python3 tools/export_data.py`, `python3 tools/bill_voice_audit.py <bill>` and `tools/content_tests.sh`. Canon questions go to Cameron in a Canon Questions workbook, and his answers are recorded in `design/CANON_RULINGS.md`.

## 6. Things that bite

The code-level ones are in `design/ARCHITECTURE.md` section 8. Workbook and content ones:

1. **Never save the workbook with openpyxl** (it corrupts cached values). Edit with `tools/workbook/wbx.py` and run `python3 tools/export_data.py` after every edit. Header cells need `style=''` (or `style_from=1`). Setting cells without `save()` loses the edit. Copy a row with `w.copy_row(...)`, not by reading `rows()` and writing it back. Columns are letters (`wb.rows(tab)` is `{row: {column letter: text}}`, row 1 holds the headers). A workbook upload from Cameron can land on `main` while you work: take his file in a merge and re-apply your edits with `wbx`.
2. A blank workbook cell exports as JSON null; guard `str(null)` and `int(null)`.
3. Agent-written text edits need guards: keep place names and proper names, keep digits, enforce word limits.
4. Content-budget tests pin visitor choice values and per-organization tastes; a content edit can trip them.
5. The export saying "No errors" is not the whole check: run `tools/content_tests.sh` for content, and a bot trial for new rooms.
6. The workbook's structured columns are the truth: when text and a column disagree, change the text.
7. Protagonist rows in the Opponents tab (OP06, OP22, OP35, OP40) are never seated except as colleagues in levels locked to other protagonists; a test enforces it.
8. Tests must read workbook values, never type them.
9. Staff pictures resolve `SF01_{expression}.png` first and a plain `SF01.png` last; an `OUT_*` background id shows the Town Hall until its own picture exists.
10. Shop item IDs were renumbered (2026-10-04): quote an item by name in prose, never by an old ID.
11. **Offices in tests.** A real-click driver must stand at the office of the level, event or promise it uses (`GameState.office_location = Offices.CAPITOL` or `DISTRICT`).
12. **Place tokens** (`{place:harbor}`, `{office_city}`) are filled when a protagonist is chosen (`DataDB.use_protagonist`); an event that uses one must list its type in Needs Place.
13. **Click-test switches.** `verify.sh` and `click_test.sh` export `COP_NO_RANDOM_EVENTS`, `COP_NO_CONTINUE_DELAY`, `COP_NO_TRAVEL_FADE`, `COP_NO_DIRECTIVE_CARD` and `COP_NO_ACCUSATION_CARD`. A test that turns chance events on must keep the last two set.
14. **A panel's Back and Confirm are a pinned foot** (`Overlay`); a click test that scrolls must not aim at the foot's rows.
15. **Redraw in place when you can** (`OfficeScreenFrame.sync_rows`, `OfficeScreen._sync_frame`): Market, Staff Assignments, Office Management and Events update only what changed; other frame screens still redraw.
16. **Words come from the workbook, including button names** (`OfficeScreen._build` sets them); a test compares against `Text.say(...)`, never a typed name.
17. **File names are plain ASCII**; accents belong in display names. The exporter refuses an accent in an icon or background field.
18. **Romaji follows the Japanese name order** (family first) in Visitors, Area Characters and Campaign Staff; the English Name column stays given-first. Cameron's rulings on spellings: Ōma has its macron; Tsujikonō has its macron too (2026-12-27); Daikoku and Akeno Shinmachi.
19. **Do not change the Area Character rows** in the workbook unless Cameron uploads them. VI177 to VI194 and the area visitors are the same people as Area Characters rows: a name change has to be made in both tabs.
20. **Python tools install themselves** (`tools/requirements.txt`); re-cut the Japanese font whenever new names add characters.

## 7. Open items

| # | Item | Notes |
|---|---|---|
| 1 | Audio | Sliders and the music playlist are built; effects, interface sounds and voices have no files. Brief: `design/proposals/AUDIO_BRIEF_2026-10-26.md` |
| 2 | Real phone build (M6) | Image Pan's tilt direction, portrait sizes, the keyboard not resizing other screens, touch targets (MC²T found 93% under 44 pt) need a real phone |
| 3 | Art | Opponents, students, PC02/PC03, 8 goods icons, `OUT_NEIGHBORHOOD`, District office pictures, `TRAIN_INTERIOR`, `TICKET_*`; no Decision! scene pictures (the `DEC_PLACE_*` fallbacks are undrawn); OP27 and OP29 have no art. Character art is Cameron's pipeline |
| 4 | Election Day results | `ElectionOutcome` is a stub that seats every selected player. Cameron's decided direction (a district seat can be lost on low strength, the safety net falls back to a list seat, results feed party and personal success through thresholds) has **no numbers yet**: ask before adding them |
| 5 | Governors | Cameron to name the governors of Hokkaidō, Aomori and Chishima; title only until then |
| 6 | Budō and moral education bans | Occupation-era bans are canon (BI56, BI29); the year each ended is not ruled |
| 7 | BI51 and BI52 Law Effects (LW136 to LW139) | Approved with Cameron's numbers on 2026-12-16 (Chamber ±5, Agricultural Cooperatives ±10) |
| 8 | BI53 to BI60 fresh bill-wide lines | BI61 to BI68 were rewritten from each bill's own facts (2026-12-16); BI53 to BI60 still carry the package's seeded lines. Cameron decides whether to do the same |
| 9 | Draft content | Everything Claude wrote is a draft for Cameron to rewrite: Campaign Moment! scenes, the Rumor! and Scandal! pool (approved to play, revisions later), venue milestones, the BI61 to BI68 cue lines, the two-offices text, visitor questions VI175 to VI194 |
| 10 | Rumor! and Scandal! | Built and on. Every hand-made claim has a trigger (2026-12-25; a test checks it); a few organization names read oddly ("the Our Traditional Society"); the Ainu organizations' accusers wait on a community review |
| 11 | Unused stored numbers | `segment_favorability`, the Sanban consequence notes, `GameState.xp_earned_total`, `SaveManager.LEGACY_MANUAL_PATH` read by nothing: schema-level candidates in `design/CLEANUP_CANDIDATES.md` |
| 12 | Staff Assignments tuning | The rubric has no FAIL; R4.2 is a WARN and the week 4 to 5 ramp step is a cliff. Item prices and the six office-supply items are drafts |
| 13 | Party-support-locked events | Proposal in `design/proposals/PARTY_SUPPORT_LOCKED_EVENTS_2026-11-16.md`; needs the Party support re-tune first |
| 14 | Taxpayers' Alliance | Still the most over-represented organization with net negative outcomes; a rebalance was offered, not approved |
| 15 | Pinned art | `DISTRICT_LEGISLATURE_1` to `_3` and `DISTRICT_LIBRARY_1` and `_2` are in `assets/backgrounds/` and unused: pinned for future stages and events |
| 16 | Rooms with no gift or milestone counters | Rhetoric Training, both Departures and the four Campaign Office actions have no milestones because the game does not count their uses; a milestone there needs code first |
| 17 | Ministers | Five ministers sit in every TV debate; Cameron chose to leave it |
| 18 | Aomori Coastal Town Coalition chain | **Imported 2026-12-17** (BI69, LV141, ST434 to ST436, ST438, ST439, ST442, OP135, VI195 with six questions, EV149 to EV151, DS31 to DS33, H09, H10, AC65). Cameron's rulings are in `CANON_RULINGS.md` section 12 (name 青森県沿岸都市連合, six towns, Umi Sorazami). LV141 is gated by DS32; its two colleague visits (OP70, OP32) are ST260 and ST261 pairs. **Still open:** the scene dates (19.05.06 to 19.05.20 are placeholders), OP135's gender (blank), the voice hits (see the changelog), and whether EV150 C's Staff Loyalty should aim at one role |

## 8. A good first message

"Read design/NEW_CHAT_STARTUP.md, check git status and git log -5, and tell me the state in one table before we start."

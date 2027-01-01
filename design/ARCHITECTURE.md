# How the Code Is Organised

*Written 2026-11-06. This replaces the "project structure" and "seams" sections that used to sit in `CLAUDE.md`. For what the game does see `design/GAME_SYSTEMS.md`; for the rules every contributor follows see `CLAUDE.md`.*

## 1. The one-paragraph picture

The designer edits a workbook. `tools/export_data.py` turns each tab into a JSON file under `data/`. The `DataDB` autoload loads every file and is the **only** thing that reads `data/*.json`. Pure rules in `scripts/rules/` (no UI, no autoloads, no files) hold the game's arithmetic and are handed everything they need. `GameState` holds the run (see `GAME_SYSTEMS.md` section 9) and calls the rules. Screens in `scripts/ui/` and `scenes/` draw state and send the player's choices back. `SaveManager` writes the run to disk.

```
Game_Workbook.xlsx ──export_data.py──► data/*.json ──► DataDB ──► GameState ◄──► screens
                                                         │            │
                                                         └─► rules ◄──┘   (scripts/rules/: pure)
```

## 2. Autoloads (load order matters)

| Autoload | Job |
|---|---|
| `DataDB` | Loads and validates every data file; hands out rows by ID; prints a readable error report at boot |
| `EventBus` | A noticeboard: a signal exists only if something emits it. Eight today: `card_played`, `turn_started`, `turn_ended`, `intent_revealed`, `gaffe_changed` (only when the meter moves; carries direction), `battle_ended`, `meta_changed`, `xp_changed` |
| `Text` | Looks up every sentence from `data/strings.json` (the Text tab) and fills its placeholders |
| `GameState` | The run's **fields** and the saved-fields list; starting, saving, loading and resetting a run; the clock. What a run *does* (rewards, levels, staff, venues, campaign ...) is in `scripts/run/` (section 3a) |
| `SaveManager` | One slot at `user://savegame.json`, plus one manual backup; when it saves is in `GAME_SYSTEMS.md` section 2 |
| `Audio` | Listens to `EventBus` and plays whatever `data/sounds.json` names. Four buses (Music, Effects, Speech, Interface) set by the five Sound sliders (`Layout.volume_level`, `VolumeMath`). It plays the background-music `playlist` of `sounds.json` (`MusicPlaylist`); no effect or voice files exist yet, so those are silent, and a missing file logs one quiet line Which tracks take turns is `RunMusic`'s to say (the CDs held, or the city visited); `play_song` plays one song by itself and `song_finished` tells its end. |
| `Layout` | Keeps every full-screen container ("Safe" for screens, "Margin" for panels) inside the device's safe area |
| `Reporter` | Loads last. The problem report: hold three fingers or both volume buttons for two seconds; keeps the black box (recent actions and errors) and offers a report after a crash. See the addendum of 2026-11-19 |

## 3. Folders

| Path | What is there |
|---|---|
| `data/` | Exported JSON (never hand-edited), plus a few hand-written files: `rules.json`, `booster_standing.json`, `party_standing.json`, `art.json`, `sounds.json`, `staff_names.json`, `level_opponent_overrides.json`, `level_visitor_overrides.json`, and the playtest fixtures (`playtest_level.json`, `playtest_cards.json`) |
| `design/` | The workbook, the guides, the change log, reviews and proposals |
| `scripts/autoload/`, `scripts/rules/`, `scripts/ui/` | As above. A few builders that read `DataDB` sit directly in `scripts/` (`BattleSetup`, `PatronLevel`, `DraftBill`) |
| `scenes/` | `battle/BattleScreen`, `menus/IntroScreen` and `BootCheck`, and in `office_hours/` the Office, Level Intro, Stage Transition, Visitor, Visit, Trade and Floor Vote screens |
| `assets/` | Pictures, fonts, icons, shaders, how-to-play images, `assets/audio/` (`music/` holds the playlist, `songs/` the in-story songs). Art loads by ID with fallbacks (section 6) |
| `tests/` | About 140 GUT scripts (about 1,750 tests) for the rules and data; `tests/interaction/` holds about 30 real-click tests run under a virtual display |
| `tools/` | The exporter, workbook tools, verification, audits, bots and playtest runners, the theme and scene builders |

## 3a. The run scripts (`scripts/run/`, 2026-12-23)

`GameState.gd` was 9,771 lines and is now about 1,500: it keeps the run's fields, and each part of the run has its own file of static functions. Every one takes `gs`, the `GameState` autoload, first: `RunVenues.venue_visit(GameState, id)` from a screen, `RunVenues.venue_visit(gs, id)` from another run script. A new function goes in the file for its subject, never back into `GameState`. A new saved field still goes in `GameState` and its `_SAVED_FIELDS` list.

| File | Holds |
|---|---|
| `RunMeta` | The four meta numbers, Political Capital and organization standing: every reward, penalty, link and cap |
| `RunLevel`, `RunCrisis` | A level from start to close and each stage's result; the Town Hall, Steering Committee and funding freeze |
| `RunAmendment` | Tabling an amendment: the offer, the added room, the amended vote, the standing lost (rules in `scripts/rules/Amendment.gd`) |
| `RunParties`, `RunVoteRead`, `RunStance` | Party opinion and the record of votes; reading a vote; a bill's stance and the laws it writes |
| `RunPurchases`, `RunInventory`, `RunCapital` | Looks, levels, venues and backings; items, cards and deck; what Political Capital buys and how it fades |
| `RunStaffHire`, `RunStaffPay`, `RunStaffDay` | Hiring and mentoring; wages and Loyalty; the day's tasks |
| `RunCalendar`, `RunWeekEnd`, `RunPromises`, `RunDirective` | The week, its end, promises, the whip's Directive |
| `RunScenes`, `RunEvents`, `RunHosted`, `RunAccusations`, `RunAwareness` | Dated events and Decision! scenes; bought and arriving events; hosted events; Rumor! and Scandal!; name awareness |
| `RunOffices`, `RunVenues`, `RunCodex`, `RunCampaign`, `RunPatron`, `RunTrade` | The two offices; Capitol venues; the Library; the campaign; patron bills; the lobbyist trade |

A field read through `gs` has no known type to the compiler: write `var x: int = gs.x`, not `var x := gs.x`, and never assign a plain `[]` to a typed-array field.

## 4. Rules versus screens

- **`scripts/rules/` is pure.** It never touches a scene, an autoload or a file; callers pass in the data and a plain answer comes back, which is how both the Office screens and the tests ask the same question. The file `Levers.gd` gives rules files read access to the Balance numbers without reaching into `DataDB`. A rules bug fix always gets a test.
- **Screen families.** `StageRouting.scene_for(stage)` maps a stage's mode to a screen: Combat to `BattleScreen`, Non-combat to `VisitorScreen`, Vote to `FloorVoteScreen`, Visit to `VisitScreen`, Trade to `TradeScreen`. `StageRouting.go_to_next_stage()` is the one place that decides whether a Stage Transition plays first. The Level Intro and Transition screens are built by scene builders in `tools/`.
- **The battle screen** keeps the engine, the refresh, the status row and navigation; four presenters own the pieces: `OpponentPresenter` (the opponent's face and move line), `PlayerPortraitPresenter` (your own reacting face), `HandPresenter` (the cards, reused between refreshes rather than rebuilt; a sideways drag scrolls it, an upward one lifts a card; its gold scroll bar is `HandScrollBar`), `MessagePresenter` (passing messages) and `OutcomePresenter` (the result panel). `CueBanner` throws spoken lines across the middle; `SupportBar`, `VoteMeter` and `PartyVoteBar` draw the score bars through `SlantBar`.
- **How a move lands (2026-12-30).** `BattleImpact` plays a card's flight, the opponent's lunge, the amounts, the bar, and the three stamps; `ImpactMarks` builds what it draws. The screen hands it the move as a callable, so the rules run once and only at the hit: `_send_card` leads to `_play_card_now`, and `_on_end_turn` to `_finish_turn`. Every motion is a tween kept in one list, and a tap steps them all to their end, so a skipped move and a watched one finish alike (when an opponent leaves or the arena ends, a move has steps, and a tap ends one step: `_speak_then` waits for `CueBanner.drained`; the screen hands what it wants to say later to `BattleImpact.afterwards`); `_rest()` puts everything back. Times are Balance rows (`Impact: ...`) divided by `Impact: Speed`; colors are UI Styles tokens (`impact_...`, `stamp_...`) in all nine looks. `COP_NO_IMPACT` switches it off for click tests and bots, and it is off where nothing is drawn; a test sets `always`.
- **The beginner start (2026-12-30).** `BeginnerOffice` (rules) says which buttons are earned, `LessonCards` (rules) finds the lesson's two cards, `RunBeginner` keeps the state, `StoryScreen` shows the story, `BattleLesson` lies over the arena, and `BeginnerOfficeView` hides, shows, and tells of the Office buttons. `BattleLesson` asks the battle screen each frame whether anything else has the screen (`_screen_is_quiet`) and steps aside while it does, so it needs no hooks into moves or spoken lines; it moves on when `EventBus.card_played` names its card. A new Office button that a beginner should not see at once goes into `BeginnerOffice`. Test runs start plain; `tests/interaction/beginner_test.gd` taps the switch, and `BEGINNER_SHOTS`, `BEGINNER_WHO`, `BEGINNER_LOOK`, and `BEGINNER_SIZE` make it take pictures.
- **Credits and Legal (2026-12-30).** `CreditsPanel` fills two Overlays from Administration: the page (`credits.*` Text rows) and the engine's components (`Engine.get_copyright_info` and `get_license_info`, so they fit the Godot version of the build). A new font needs a line in `ofl_fonts` or `gfl_fonts`, and a script that uses the internet needs a new privacy text; `tests/test_credits.gd` fails on either. What is owed and why: `design/LEGAL_AND_CREDITS.md`.
- **Opponents are scripted**, not deck AI: each follows a repeating list of moves (attack, gain, block with ranges). `rules.json`'s `opponent_engine` accepts only `intent_patterns`.

## 5. Text, numbers and data rules

- Every sentence is a Text-tab row asked for by a literal key; every design number is a Balance row; the exporter and `tests/test_balance_keys.gd` enforce both. See `design/INFORMATION_STANDARDS.md` section 6.
- A blank workbook cell reaches the game as JSON `null`, not `""` or 0: read optional cells with a guard (`SafeNum`, `str(x) if x != null else ""`). `int(null)` is a script error and `str(null)` is the literal text "<null>" (both have shipped bugs).
- `DataDB` validates cross-references at load: every card suit exists, every level's stages and opponents exist, and so on, and prints a report.
- Some workbook cells hold `"varies"` or `"—"`; those read as null.

## 6. Pictures and presentation plumbing

- **Characters:** `assets/characters/{kind}/{ID}_{expression}.png` with kinds protagonists, opponents, staff, visitors. Expressions: neutral, attacking, guarding, gaining, damaged, plus optional defeated and victory. A missing face falls back (defeated to damaged, victory to gaining) and finally to neutral, then to a plain `ID.png`, then to a labelled placeholder. An optional one-room outfit is `{ID}_{STAGE_ID}_{expression}.png`; a cosmetic variant adds `{ID}_{variant}_…`. `ArtLoader` finds all of this, and `PlaceholderArt` only re-reads its picture when its own setters run (a self-assignment re-triggers it).
- **Backgrounds:** `assets/backgrounds/{STAGE_ID}.png` (or `OFFICE.png`); a stage's Background ID cell names its picture (or several, one chosen each time). Outside scenes are `OUT_*`; an undrawn one shows the Town Hall. Image Scroll (drag) and Image Pan (tilt) use `PanMath`.
- **Cosmetics** (decorative packages): the equipped variant is resolved inside `ArtLoader` and `Audio`, so no call site knows cosmetics exist.
- **Fonts and theme:** built by `tools/build_theme.gd` (Antaka Brush Display for cards, Antaka Brush Text for the rest, Noto Sans JP as fallback; scroll bars 36 px).
- **Touch:** `DragScroll` makes every scrolling list draggable.

## 7. Verification

| Command | What it proves |
|---|---|
| `python3 tools/export_data.py` | The workbook exports with "No errors" (`--accept-wording` only when Text rows were reworded on purpose) |
| `python3 tools/workbook/check_formulas.py` | No Excel "repair" message |
| `tools/verify.sh` | The whole gate: export, workbook check, cue-coverage warning, boot, every script compiles, unit tests, real-click tests (four at a time under `xvfb-run`). Merge only on the real line "All checks passed" |
| `tools/verify.sh --quick` | Skips the click tests |
| `python3 tools/content_depth.py` | The three-times rule: every room holds at least three times the content a run meets |
| `tools/playtest_optimal.tscn`, `tools/rubric_playtest.tscn`, `tools/strategy_playtest.tscn` | Bot trials of a stage, the organization/bill rubric, and strategy runs |
| `tools/cue_coverage.py` | Which opponent bill-line pools would repeat within 30 turns |
| `tools/fill_batch.py` | Checks a file of new debate lines against the voice guide and adds them to the short pools |

A new `class_name` script is invisible to tests until `.tools/godot --headless --path . --import` has run. Screenshots need a real display (`xvfb-run -a -s "-screen 0 1080x2340x24" … --path .`), not `--headless`. A screenshot or click driver must be added to the scene root (`get_tree().root.add_child.call_deferred(driver)`), or the scene change frees it. Delete throwaway drivers before committing.

## 8. Pitfalls that have bitten

1. A Node must not `await` a timer; a lambda stored in a long-lived object must capture what it needs, not `self` (both leaked).
2. Containers that centre their children grant only a child's minimum size; a wrapping label with a zero width stacks one word per line. `UiKit.line()` forces a full-column minimum width: set `custom_minimum_size.x = 0` in a narrower column.
3. A "fixed" visual may not have changed anything: check a real screenshot or click test.
4. Scene builders: `tools/build_level_intro_scene.gd`, `build_stage_transition_scene.gd`, `build_visitor_scene.gd` and `build_intro_scene.gd` build their own scenes and may be re-run (check the diff of the `.tscn` afterwards, since hand edits to a scene, such as its sizes, are lost when its builder is re-run). The **Office and battle scenes are edited by hand** (they have no builder). `build_visitor_scene.gd` carries the current 420 × 760 portrait size, but the Visit and Trade scenes were sized by hand and have no builder.
5. Content tests pin choice values and per-organization tastes; a content edit can trip them (`tests/test_content_budget*.gd`, `test_party_bodies.gd`, `test_bill_player_cues.gd`).
6. A new copy of a family room must be added to every modifier whose Effect Target names that family, or its backings silently do nothing there.
7. Tests must read workbook values, never type them.
8. An unreachable piece of content (a room in no level, a person seated nowhere) is invisible; the exporter errors on some cases but not all.
9. A theme set on a panel reaches every descendant: `BaseImage.plate_theme()` (a dark plate behind every Label) is on each Overlay and on the battle's card zoom, so any Label that must stay plain inside them (the card faces) overrides its own "normal" stylebox (`CardView.no_plate`). `tests/interaction/card_faces_test.gd` catches a regression.
10. A wrapping label needs a width from a parent that gives it one: a label in a `HBoxContainer` that does not expand (the Floor Vote's title at Large text) gets zero width and stacks a letter to a line (the same trap as pitfall 2). Give the container and the label `size_flags_horizontal = 3`. `tools/text_sweep.sh` finds this and verify.sh fails on it.


## Addendum 2026-11-17: staff and item code

| File | Role |
|---|---|
| `scripts/rules/StaffTasks.gd` | Pure: draws a day's pool (`draw_pool`, `roll_quotas`, `day_maximum`), the extra draw and clearing for the Printer and Shredder (`draw_extra`, `clearable`, `pick_to_clear`), and `evaluate` (what a plan does: fits, caps, Loyalty, Flex-Work doubling, no-penalty and quiet days) |
| `scripts/rules/StaffLoyalty.gd`, `StaffPoolModifiers.gd` | Pure: wages and Loyalty bands; drivers and event changes to the pool |
| `scripts/rules/ItemUses.gd` | Pure: copies with uses left, spend a use (most-used copy first), remove a whole copy, normalize against the count held |
| `GameState` (`staff_*`, `item_uses`, `_spend_use`, `_take_item`, `item_copies`) | Run state and flow; instant Office items go through `_staff_use_instant` |
| `scripts/ui/StaffAssignmentsView.gd`, `TaskChip.gd`, `TaskBox.gd`, `StaffLoyaltyView.gd` | The screens; drag and drop, item popup, uses shown |

Design numbers and ids belong in the workbook: `tests/test_balance_keys.gd` checks Balance, Rules and `get_rule` keys against the data, and a scan on 2026-11-17 moved the last fixed numbers and ids out of code (see the CHANGELOG).

## Addendum 2026-11-16: words stay whole

`scripts/autoload/TextFit.gd` watches every Label and Button that wraps text (`autowrap_mode` not off). A few frames after it appears, when its box has a real width, it switches smart wrap to word wrap and, if the longest word is wider than the box, shrinks the font size (a step at a time, to Balance `Text Fit: Minimum Font Size`) until the word fits (`WordFit.gd` does the measuring). Cards (`CardView`, `CardBackView`) are skipped. Pitfall: a label with `custom_minimum_size.x` of 0 inside a flow container collapses to one letter wide, so give such notes a sensible minimum.

## Addendum 2026-11-17: the text sweep (panel P3)

`tools/text_sweep.gd` (+ `.tscn`, run by `tools/text_sweep.sh`) opens about 50 screens (title, picker, Office and its panels, level intro, transition, fights, Office Hours, visit, trade, Floor Vote and the week popups) at **1080 x 2340 and 1080 x 1920** and at **Small, Normal and Large** text, inside SubViewports, and writes `screen,shape,text_size,control,problem,detail` rows:

| Problem | Rule | Fails verify.sh |
|---|---|---|
| `letter_stacking` | a Label or Button wraps into more lines than it has words | yes |
| `off_screen` | a visible text control, not inside a scroll or clip box, is partly outside the screen (or sideways inside one) | yes |
| `overlap` | two visible text controls on the same layer overlap (rectangles cut down to what a scroll box shows) | no, report only |
| `small_target` | a Button under 122 px on its smaller side (one row a screen) | no, report only |

Deliberate overlays are named in `DELIBERATE` at the top of the script (the cue band, card faces, the hand, the ticker, listening strip and the labelled stand-in for undrawn art); only the top layer is checked when a panel is open. `tools/text_sweep.sh [out.csv] [shots_dir]` runs the three text sizes in parallel (about 70 seconds on 4 cores) and joins the files; `SWEEP_ALWAYS=id,id` also saves pictures of named screens. The full `tools/verify.sh` runs it after the click tests. To add a screen, add a step to `_sweep_shape`.

Layout that makes a screen fit: the Office front page and the Level Intro sit in a `Scroll` box (`Safe/Scroll/Column`); the character picture keeps its full size and is drawn behind the text (`PortraitBehind`: the column squeezes an empty slot, the picture follows the slot and the text lies over its lower part, on its translucent plate), then the Office's calendar and dues boxes turn compact (100 px, no weekday row), and only then does the page scroll (Cameron, 2026-11-17: "compact first, then scroll"; "don't minimize the character images").

## Addendum 2026-11-17: UI styles and End of Week Payments (panel P9)

**Three styles, one code path.** `UiStyles` (rules, pure) maps a Cosmetic Package's `UI Style` value to a style and indexes the tokens of the workbook's **UI Styles** tab (`data/ui_styles.json`). `UiStyle` (ui) reads the equipped package (`active_cosmetics["ui_style"]`; none means Living Office), serves tokens (`colour`, `number`, `plate_colour`, `plate_ink`) and `sync()`s the active style's theme overlay into the project theme. `Layout._on_node_added` calls `sync()` when a new screen enters the root; `Layout.apply_ui_style()` is the same for a switch. Nothing in `scripts/rules/` reads `UiStyle`; the rules know only `UiStyles`.

**Themes.** `tools/build_theme.gd` still writes `theme/cop_theme.tres` (sizes, scroll bars) and now also three overlays, `cop_theme_living.tres`, `_broadcast.tres`, `_woodblock.tres`, built by `UiStyleTheme` from the tokens. An overlay carries the fonts, ink colours and button boxes and the SAME items in every style, so merging one over another leaves nothing of the first. Sizes stay in the base theme. `Layout` mutates the project theme in place (party outlines, text size), so overlays are merged into it rather than replacing it; the button outline boxes are rebuilt from the style's button fill.

**Screens ask while they build.** A style shows on the next screen; a battle in progress keeps its look. `SupportBar` draws seats (`SeatsMeter`) in Living Office for a room of people and a continuous arc for a count that is not a head count (press tone, percentages); other styles keep the `SlantBar` with its gold lines. `BaseImage` plates and the Office's veils take the style's plate colour.

**The hand** (all styles) is the real `CardView` row, overlapped by `HandPresenter._fit_overlap` so every card of a hand of 3 to 6 shows; the selected card rises. **End of Week Payments:** `WeekPayments.build` (pure) is called by `RunWeekEnd.week_end_preview()`; `DuesBox` and `WeekPaymentsView` draw it.

**Tests.** `test_ui_styles`, `test_ui_style_switch`, `test_seats_meter`, `test_week_payments`; real-screen: `hand_visible_test`, `broadcast_gold_lines_test`, `ui_style_parity_test`, and `card_faces_test`, which now repeats its run for each style.

**Round 2 additions (P9).** `RoomObjects` moves five Office buttons onto the picture as pins from `art.json` `office_hotspots` (Living Office only; the same buttons keep their names and `%` lookups, so restore ownership when moving a node). `LevelFolder` wraps a level row in a folder (`OfficeScreen._level_row` calls `_level_row_plain`). `BattleScreen._style_intent_tag` skins the intent line; `CueBanner._skin_for_style` skins the band for each style (bubble, band with gold lines, scroll). `UiStyleTheme` gives Woodblock a paper plaque on every Label type but the cue's own.

**Finishing additions (P9).** `OfficeLayouts` arranges the Office's same buttons as tiles for Broadcast (2 x 2 grid plus a Reputation bar) and Woodblock (3 x 2 plaques); `LevelFolder.wrap_for_style` dresses a level row as a folder, a schedule strip or a print card; `BattleScreen._style_chrome` skins the room and turn plates and End Turn; `HandPresenter._apply_tilts` fans the hand in Living Office (a container resets rotation on each sort, so the tilt is re-applied after every sort). `tools/text_sweep.sh` takes `SWEEP_STYLE`, and `verify.sh` sweeps all three styles.

**Review additions (P9).** `StyleMarks` draws the small marks a style adds (folder, chevron, seal, gold diagonal, dotted leader) so they carry no words; `OfficeScreen._dress_docket` dresses the Start button in every style; `DuesBox` is a tray in Living Office; `LevelFolder.style_tier_heading` and `style_draft_button` dress the Levels list; `HandPresenter._raise` and `_settle` lift a touched card (and the tilt is re-applied after each container sort). Labels that lie over an icon (the organization marks) must set their own empty `normal` stylebox, or a style's label plaque will cover the icon.

**Last five (P9).** `StyleMarks` gained CURL (the calendar page's corner), TAIL (the narration bubble's tail), WAVES (`add_wave_band`), FRAME (`add_print_frame`) and CUTINS (Broadcast's two shots). `CalendarSquare._make_page` builds the Living Office page-a-day; it reads `RunCalendar.calendar_date_text()` and `calendar_weekday_text()`, which already follow the Era and Ainu calendar styles, so a new calendar style needs no change there. The narration bubble's ink comes from a Theme on the bubble (so lines added later inherit it). A panel stretches every child to fill it, so a mark that belongs in a corner draws itself in that corner of a full-size overlay.

**No old default (2027-01-01).** `BASE.png` and `BASE_SCROLLING.png` are cream paper and belong to Woodblock alone. `BaseImage` gives Yezo Office and Broadcast their flat `ground_colour()` with `ground_theme()` (no plate behind each line), or a `BASE_LIVING_OFFICE.png` / `BASE_BROADCAST.png` if one is ever drawn. New pages use `Overlay.open_frame`, short questions and notes `Overlay.open_card`; `Overlay.open` (the plain column) stands on the same ground. Every room's ending is `ResultCard.dress(panel, title, way_on)`, one card over the dimmed room. A button made inside a card body needs `OfficeFrameStyles.dress_card_button`, one on the ground `LevelBriefingStyles.dress_button`; without it, it shows the theme's default. The Yezo Office pins carry only the button's own name.

**A city's look (2026-12-25).** `CityLooks` (pure) reads the Regions tab: which look a city wears and which of its three pictures a room is held in. `UiStyle.look_id()` is the style the colors, fonts and theme are read from: the city's while the player is there, else `current()`; `equipped()` is always the player's own. Abroad `current()` answers Living Office, so a shape no city names is Living Office's, and a token the city leaves out falls back to Living Office's row. `CityLook` draws the boxes, buttons, answers and glowing words (`NeonGlow`), lays out a room (`fit_room`, `dress_room`) and gives the energy mark; `CityViews` draws the map and the level cards; `CityBattle` moves the battle's own nodes into the mock-ups' arrangement and places the figures (the Rules row `city_battle_figures`). The look is read as a screen builds, so landing in or leaving such a city reloads the Office (`OfficeScreen._on_landed`, which hands the week's result over). The city map is an Overlay that stays open under every other page: `VenuesController.is_standing_page` keeps it from counting as a pop-up in the way. Shapes: `CityLook.frame_box`, `button_box` and `blocked_box` answer a `CityBox` (a StyleBoxFlat plus the double line, slab, snow cap, paper grain or torn edge a city asks for); `quiet_box` and `plate_box` stay plain StyleBoxFlat. Which shapes a city uses is its `shape` rows (`place`, `energy`, `bar` pick a drawing in `CityPlaceMark`, `CityEnergyMark`, `CityBarPaint`); the exporter checks that each is one the game can draw. A city has two inks: `brief_ink` for words in a frame, `ink_on_dark` for words on the ground (they differ in Lima); a container inside a frame takes `CityLook.card_words()`. Seasons: a picture with a `_SPRING`, `_SUMMER` or `_AUTUMN` twin (any season of the Rules table) is swapped by `CityLook.in_season`, and `shape/lip_seasons` lists when snow lies on the frames. To add a city: its rows in UI Styles, its four cells in Regions, its pictures and fonts (`tools/build_city_fonts.py`); `SWEEP_STYLE=city_<name> tools/text_sweep.sh` sweeps every screen in it. Pitfall: `set_anchors_preset` alone keeps a control's old size; use `set_anchors_and_offsets_preset`.

**A city's look at home (2026-12-27).** The six cosmetic packages CP10 to CP15 carry a `city_*` style. `CityLook.active()` means such a look is on, at home or abroad: use it for colors, shapes and layout. `CityLook.abroad()` means the player is in the city: use it for content (its map, its rooms, its name, Fly Home). At home Step out shows Sapporo's skyline in that look (`art`/`home` in UI Styles), and at the District office a skyline of low roofs and a shrine gate (`art`/`district`). The drawings are `design/home_skylines/*.svg`, turned into pictures by `node tools/render_home_skylines.js`; a painted file of the same name can replace any of them. `BattleFigures` decides close up or full view in battles, in every look: the player's pick in Administration (`Layout.battle_view`, saved in the settings), else the look's own.

**The level briefing (P12, 2026-11-19).** `LevelBriefing.build()` (pure, `scripts/rules/`) gathers everything the briefing shows into one plain dictionary (hours, the week's numbers, totals, the level bonus, and one entry per shown room with its kind, start hour, rewards and loss cost); a test checks it against a record of what the old briefing showed on all 114 levels (`tests/fixtures/level_briefing_golden.json`). `LevelBriefingPanel` (an `Overlay` that fills the screen: back row fixed at the top, the scroll box in the middle, Back and Go in fixed at the foot) hands the dictionary to `LevelBriefingView`, which builds the cards, tiles, organization rows and the timeline, and asks `LevelBriefingStyles` how each is drawn in Woodblock, Living Office and Broadcast (the `brief_*` colour tokens of the UI Styles tab, and the badge, button and card shapes). `BriefingPlate` draws the small shapes a style needs (the seal, ring and slanted chip). Pitfalls met: a scroll box gives its child the box's width only when that child has `SIZE_EXPAND_FILL`; a Label with `autowrap` off sets the width of the whole panel, so every line that can be long wraps (the level-bonus marker did not, and pushed Large text off the screen); a container resets a child's rotation, so the tilted hours seal sits in a plain holder.

**Trips abroad and alignment bars (2026-12-24).** `RunTrips` holds a trip (`office_location` is the city's Zone while the player is there), `TripController` its cards, `RunBars` and the pure `AlignmentBars` the bars, `InternationalModel` and `InternationalView` the page. `DataDB` fills `Offices.abroad` from the Regions tab, so a new city needs no code. Anything that comes to the player by itself must ask `RunTrips.can_reach` first; anything the player starts asks `Offices.is_here`. The ends of a bar are `RunExtremes` (the folder, the law that stops the drift, the donor groups, the emergency motion) over the pure `BarExtremes`; `RunBars.move` tells it of every change, and `RunScenes.due_dated_event` asks it for a waiting scene. A law overturned later stays in `statute_book` with an `overturned_day`: read conditions through `RunStance.law_facts`, which leaves such laws out.

**Two offices (2026-11-20).** `Offices` and `Travel` (`scripts/rules/`, pure) hold the tags (Capitol, District, Either), where a level can start, a trip's hours (Balance rows `Travel Hours: Train PCxx`, `Car` or `Plane`), a level's built-in trips and when a trip is refused. `GameState` keeps `office_location` and `level_travel` as saved fields of their own, and its "Two offices" section at the end of the file has `travel()`, `level_at_this_office()`, `level_total_hours()`, `pay_level_travel()` (called by the Office as a level begins), `arrive_for_event()` and the crisis-level filter. `OfficeScreen` has the trip button and popup (`_build_travel`, `_show_travel`) and swaps the picture (`_apply_office_look`); `TravelText` says places and modes. Slice 2: `TravelStrip` (the draggable train; its drag maths is the pure `Swipe`) and `TravelCard` (the fade and travel card; `COP_NO_TRAVEL_FADE` skips the fades in click tests), and `RoomObjects.refresh()` re-places the Living Office pins after a trip. The data: Location and Travel Trips on Levels, Location on Events and Bill Level Templates, District Office on Player, two Rules switches. Pitfalls: a level started from the Office must have the player standing at its office, so real-click tests stand where the level is (`GameState.office_location`); the Dated event and any new forced move go through `arrive_for_event`; `WeekCalendar.normalized()` drops anything extra in `calendar`, so a new run-wide field belongs in `_SAVED_FIELDS`.


## Addendum 2026-11-18: the brand and the start screen (panel P10)

| Piece | What it is |
|---|---|
| `design/brand/source/*.svg` | The brand art: the icon, its Android layers, the seal and the wave band. Never redrawn or recoloured. `design/brand/.gdignore` keeps Godot from importing them. |
| `tools/brand/export_brand.gd` | Run with a display (`xvfb-run -a .tools/godot --path . -s tools/brand/export_brand.gd`): rasterizes the SVGs with Godot's own loader into `assets/brand/` and composes the feature graphic with real text. Reads Text rows straight from `data/strings.json` (autoloads do not run in a tool script). |
| `tests/test_brand_assets.gd` | Sizes, no alpha on the store icons, the adaptive foreground inside the 66% safe circle, the monochrome layer white on transparent. |
| `scripts/rules/IntroLayout.gd` | Pure: every rectangle of the start screen from the screen size, the safe-area insets and the plate's height; and the "cover" crop for the framed print. |
| `scripts/ui/BrandTheme.gd` | The brand's colours, its font (Antaka Brush Display, Cameron's choice, with Noto Sans JP behind it for the Japanese and any glyph Antaka lacks) and the three button styles. Only the start screen reads it; it does not touch `UiStyle`. |
| `scenes/menus/IntroScreen.tscn`, `scripts/ui/IntroScreen.gd` | The screen: nodes in the scene, positions from `IntroLayout`, the plate's height measured from the fonts (a wrapped `Label` knows its own height only a frame after it is sized). |
| `tests/interaction/intro_brand_test.gd` | Words are Text rows, touch targets at least 122 px, text 4.5 to 1 and shapes 3 to 1 measured from pixels, nothing overlapping or off screen at 2340, 1920 and Large text, with and without a save. |
| `tools/brand/export_presets.example.cfg` | Android and iOS presets with every icon wired and the short name "Coliseum". `export_presets.cfg` itself is git-ignored on purpose; copy the example to the project root. |

Pitfall: a `Label` with `autowrap_mode` set reports a huge minimum height until it has a width, so a container that sizes itself from such labels (the title plate) must measure the text with the font (`Font.get_multiline_string_size`) rather than read the label.

## Addendum 2026-11-19: problem reporting (the Reporter)

A tester holds three fingers on the screen, or both volume buttons (Android), for two seconds; a ring fills while they hold. The screen freezes, they circle the problem, pick a kind, add a note and save. The report text goes to the clipboard and a zip is written; the text carries what the game was doing and a compressed copy of the save, so one paste is enough to reproduce the problem. The game makes no network call. Switched off with Balance "Report: Enabled" (0) for a release build.

| Piece | What it is |
|---|---|
| `scripts/autoload/Reporter.gd` (autoload, loads last) | The black box (screens shown, button presses, taps and the engine's errors, through an `OS.add_logger` Logger that only queues; the newest 60 are kept and written to `user://reporter/blackbox.json` every few seconds), the clean-stop flag (`session.json`: a session that was neither closed nor sent to the background offers a report on the next start), the two gestures (`HoldGesture`), a layout check a moment after each screen and press, and `save_report()` which builds the text, copies it and writes the files. Nothing is written in test runs (`SaveManager.enabled` false) unless a test turns `persist` on and points `root_dir` and `report_dir` at a scratch folder. |
| `scripts/ui/ReportScreen.gd` | The steps on a CanvasLayer above everything: offer (after a crash), circle, form, done. Pauses the tree while open. |
| `scripts/ui/ReportHoldRing.gd`, `ControlProbe.gd`, `ReportFiles.gd` | The ring; the screen's controls as boxes; the folder and zip (and a copy to Downloads where the phone allows). |
| `scripts/rules/ActionLog.gd`, `HoldGesture.gd`, `LayoutWatch.gd`, `ReportCard.gd`, `StrokePaint.gd` | Pure: the ring buffer; "hold N things for S seconds"; faults in a list of boxes (`outside_group`, `off_screen`, `overlapping`) and which box was circled; the report text and the packed save; the circle painted onto the picture. |
| `tools/read_report.py` | Reads a pasted report, prints it, unpacks the save, and with `--install` puts it where the game reads it (keeping the existing save). |
| `tests/test_report_pieces.gd`, `tests/interaction/report_test.gd` | The pure parts; and the whole thing with real touches and keys held for the real two seconds. `tools/text_sweep.gd` also runs LayoutWatch on every screen: a button outside its group fails the sweep. |

Pitfalls found building it:
1. `DragScroll` listens in `_input` and swallows a drag to scroll the page, so a finger drawing a circle over the Office never reached the drawing surface. The report pauses the tree while it is open (its own nodes run in `PROCESS_MODE_ALWAYS`).
2. A Control that sets `set_anchors_preset(PRESET_FULL_RECT)` in its own `_ready` is zero-sized; use `set_anchors_and_offsets_preset` after the node is in the tree.
3. The exporter's Text-key check reads any quoted `word.word` as a key the code asks for, so file names are written in two parts (`"report" + ".md"`).
4. The Office's page is a ScrollContainer: a layout check that skips scrolled content skips the whole Office. LayoutWatch skips only the off-screen test there.
5. The Android volume buttons arrive as `KEY_VOLUMEUP`/`KEY_VOLUMEDOWN` key events; this is tested with synthetic key events only. iOS does not pass those buttons to the game, so iOS has the touch gesture alone. Neither gesture has been tried on a real phone yet.
## Addendum 2026-11-19: the hand's stacking and its taps

Pitfalls found in a playtest:
1. A click goes to the last child in the row that covers the point, ignoring `z_index`. The hand's cards overlap and the selected one is raised by z, so a tap on the raised card where a later card overlaps it went to the later card. `CardView._has_point` now refuses a point that a card drawn above it covers (higher z, or later in the row at equal z).
2. A raised card (z 2 selected, 4 pressed, 20 held) draws over anything at z 0, popups included. Every popup is at `Overlay.POPUP_Z` (10), which is above a raised card and below the cue banner (50); a new popup that is not an `Overlay` must set it.
3. The organization icons answer `card_pressed` (the press) as well as `card_lifted`; `card_released` settles them after the tap or the lift has had its say.
4. The hand's overlap is Balance "Hand: Card Overlap Percent" (33). `HandPresenter._fit_overlap` spreads a hand that fits with about that overlap or less (3 or 4 cards) and otherwise keeps the overlap and lets the row scroll; `select_only` scrolls a selected card into view. The scroll container does not clip (a raised or tilted card must show above it), so cards past the edge run on to the screen's edge. A sideways drag scrolls WITH the finger (`DragScroll`, Cameron 2026-09-24): a test that drags left scrolls nowhere.


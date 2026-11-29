# Tester problem reports, 2026-11-28 (Android, SM-S911U)

Seven reports made with the built-in problem reporter (hold three fingers, `design/CHANGELOG.md` 2026-11-19) on an Android phone, build 0.1.0, 1204 x 2340 screen (window 1080 x 2098), Woodblock look, Standard, PC01. Each zip holds `report.md`, `screen.png`, `marked.png` (the circled area, missing in one) and `save.json`. The zips are Cameron's uploads (not committed: 13 MB, and they hold a save); this page is what was read from their text.

**Status (2026-11-29): reviewed, diagnosed and fixed on branch `claude/focused-rubin-dz896z`; awaiting the full gate and Cameron's check on the phone.** The diagnoses are in the last section.

| # | Made | Kind | Tester's note | Screen | Text size | What the report shows |
|---|---|---|---|---|---|---|
| 1 | 19:18:33 | wording | "remaining hours phrasing and numbers are inconsistent" | Office | normal | Circled: the calendar square ("1 Weekend Hour", Sunday 18.10.07) and the Events button. Work hours left in the run block: 0. |
| 2 | 19:25:12 | wording | "using the paperwork hours did not change the hours left in the day" | Office | normal | After buying in the Marketplace. Layout lines say Step out, Paperwork and Start overlap the Buy button by 37%, 52% and 96%. Work hours left: 22. |
| 3 | 19:26:39 | looks | "large text cuts off wording" | Office | large | Circled: the docket line "25 hours left this week" (the run block says 22 hours left), Office Management and Marketplace buttons. |
| 4 | 19:28:32 | looks | "the back button is gone on large font" | Levels panel | large | Layout lines say Start overlaps a button by 75% and Administration by 45%. The panel's column runs y 40 to 26982. |
| 5 | 19:30:18 | (blank) | "large font pushes the buttons down with no responsiveness or scroll" | Visitor screen (Office Hours) | large | The Continue button sits at y 2279 to 2369 on a 2340-pixel screen, partly off the bottom; ChoiceD ends at y 2120. |
| 6 | 19:32:15 | looks | "step out venue actions did not seem to move this daily hour counter" | Office | large | Circled: the calendar square ("1 Work Hour", Wednesday 18.10.10). Work hours left: 12. |
| 7 | 19:35:12 | looks | "buttons moved below the screen" | Office | large | The Step out row ends at y 2303 and the week button at 2145 to 2145+; the scroll area ends at y 2250. |

## Diagnosis and fixes

All seven were reproduced on a 1080 x 2098 window at the phone's 1204 x 2340 viewport (`xvfb-run ... --resolution 1080x2098`).

| Reports | Root cause | Fix | Test |
|---|---|---|---|
| 1, 2, 6 (hours counters stale or "inconsistent") | `OfficeScreen._refresh_resources`, the callback every hour-spending action ends in (a venue activity, the paperwork, an item, a purchase), refreshed the dues box and the Step out buttons but **not the calendar square or the docket's hours line**, so they kept the old number until the Office was rebuilt: "1 Weekend Hour" and "4 hours left this week" on screen while the run had 0 hours left and Step out said "No weekend hours left". | `_refresh_resources` now calls `_refresh_calendar`, which refreshes the square and the docket line. One `GameState.hours_left_line()` serves the five places that said "hours left this week" and now says "this weekend" at the weekend and "1 hour" for one (3 Text rows). | `tests/interaction/hours_counters_test.tscn` |
| 3 (large text cuts off wording) | Woodblock's three-across tiles are 324 px wide; at Large text the single words "Marketplace" and "Management" are wider, so the button clipped them at the letter. | `OfficeLayouts.fit_tile_text` shrinks a tile's font until its longest word fits (never below 70%); run on every page fit. | `tests/test_office_tile_text.gd` |
| 4 (Back gone) | The Overlay put Back at the **end of the scrolling column**; the Levels list is about 27,000 px tall, so Back was effectively unreachable (the file's own comment promised the opposite). | Confirm and Back now live in a **foot pinned below the scroll** (`Margin/Foot`), with a spacer so the last rows clear it; a tap on the foot is not a tap outside. Applies to every plain panel. | `tests/test_overlay_foot.gd` |
| 5 (Continue below the screen) | `VisitorScreen` laid itself out once at start, and again only on a window resize; the **commit note** added after a choice that promises something (two or three lines at Large text) and each question's own length were never re-fitted, so Continue went to y 2369 on a 2340 screen. | `_refit()` after every question and after the note (a second pass once the labels know their line counts). | `tests/interaction/visitor_large_text_test.tscn` (fails without the fix at 2424 of 2340, passes with it) |
| 7 (buttons below the screen) | Same family as 3: at Large text the three-across tiles wrapped, and the page's fit left the Step out row at the very edge of the scroll. With the tiles fitted, the weekend and weekday pages measure exactly the scroll height at Large (probe: column 2180 of 2180, Step out row ends at 2250). | The tile fit above. The page still scrolls when the content is taller than the screen. | the probe measurements; the tile test |

**Not reproduced:** the extra 53 px overflow in report 7 (the run in the report had more notice lines). If it happens again, the page scrolls; the report's `save.json` can be loaded to look.

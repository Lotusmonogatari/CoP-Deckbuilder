# Tester problem reports, 2026-11-28 (Android, SM-S911U)

Seven reports made with the built-in problem reporter (hold three fingers, `design/CHANGELOG.md` 2026-11-19) on an Android phone, build 0.1.0, 1204 x 2340 screen (window 1080 x 2098), Woodblock look, Standard, PC01. Each zip holds `report.md`, `screen.png`, `marked.png` (the circled area, missing in one) and `save.json`. The zips are Cameron's uploads (not committed: 13 MB, and they hold a save); this page is what was read from their text.

**Status: not yet reviewed or diagnosed.** Cameron's instruction (2026-11-29): when the current work is complete, **before merging, review them, diagnose the bugs and address them.** This is item 23 in `design/NEW_CHAT_STARTUP.md`.

| # | Made | Kind | Tester's note | Screen | Text size | What the report shows |
|---|---|---|---|---|---|---|
| 1 | 19:18:33 | wording | "remaining hours phrasing and numbers are inconsistent" | Office | normal | Circled: the calendar square ("1 Weekend Hour", Sunday 18.10.07) and the Events button. Work hours left in the run block: 0. |
| 2 | 19:25:12 | wording | "using the paperwork hours did not change the hours left in the day" | Office | normal | After buying in the Marketplace. Layout lines say Step out, Paperwork and Start overlap the Buy button by 37%, 52% and 96%. Work hours left: 22. |
| 3 | 19:26:39 | looks | "large text cuts off wording" | Office | large | Circled: the docket line "25 hours left this week" (the run block says 22 hours left), Office Management and Marketplace buttons. |
| 4 | 19:28:32 | looks | "the back button is gone on large font" | Levels panel | large | Layout lines say Start overlaps a button by 75% and Administration by 45%. The panel's column runs y 40 to 26982. |
| 5 | 19:30:18 | (blank) | "large font pushes the buttons down with no responsiveness or scroll" | Visitor screen (Office Hours) | large | The Continue button sits at y 2279 to 2369 on a 2340-pixel screen, partly off the bottom; ChoiceD ends at y 2120. |
| 6 | 19:32:15 | looks | "step out venue actions did not seem to move this daily hour counter" | Office | large | Circled: the calendar square ("1 Work Hour", Wednesday 18.10.10). Work hours left: 12. |
| 7 | 19:35:12 | looks | "buttons moved below the screen" | Office | large | The Step out row ends at y 2303 and the week button at 2145 to 2145+; the scroll area ends at y 2250. |

## Themes to check first (guesses, not diagnoses)

| Theme | Reports | Where to look |
|---|---|---|
| The hours counters do not agree: the calendar square, the docket line and the run's hours left; and Step out, paperwork and venue hours not moving the day's counter | 1, 2, 3, 6 | The calendar square and `CalendarHours`, `DocketHours`, `work_hours_left()`, `venue_walk_hours`, `spend_hours`; the wording rows for "Weekend Hour", "hours left this week" and the day's hours |
| Large text pushes content below the screen with no way to scroll, and a back button disappears | 3, 4, 5, 7 | The Office column inside its `ScrollContainer`, the Levels panel's header, the Visitor screen's `Safe/Column` (not scrollable), the text-size sweep (`design/INFORMATION_STANDARDS.md` section on text size) |
| Buttons overlapping each other in the layout log | 2, 4 | The layout watch lines in the reports (`LayoutWatch`) |

Each report's `save.json` can be loaded to reproduce the exact run; each `screen.png` shows the screen as the tester saw it.

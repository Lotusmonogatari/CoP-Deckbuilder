# Event Chains: Context, Intent and Questionnaire

*Written 2026-12-16 for Cameron. A **draft**: nothing here is canon, and every event written from it is a draft for him. Mechanics are in `CONTENT_GUIDE.md` section 9.1 (events), "Decision! scenes" and "Event lead organizations"; this paper says **why** and **what to ask** before writing a chain.*

## 1. Context (the baseline, recounted from `data/` on 2026-12-16)

| Measure | Now |
|---|---|
| Events / choices / Decision! scenes | 133 / 446 / 29 (Random 77, Followup 30, Buyable 9, Train 6, Campaign 6, Dated 5) |
| Events whose own choice schedules a follow-up event | **2** (EV27 B to EV63, EV38 A to EV62). The other Followup events come from scenes, visitors and other systems |
| Events with a promise or cost choice | 37 events have a promise; 48 of 446 choices carry a cost or promise |
| Events that start or unlock a level | 19 |
| Events with no organization reward | 32 |
| Events with no season / with a lead organization | 121 / 26 |
| Random events with no delegate (send staff) choice | 25 |
| Least-rewarded organizations | BO20, BO31, BO32 (3 rewards each); BO28, BO18 (4) |
| Next free IDs | EV142, DS30 |

An outside review of the events (2026-12-16) was run on an older copy (129 events, 437 choices, 25 scenes). Its direction holds (the "2 of 129" finding is still true) but its counts are superseded by the table above.

## 2. Intent: what "more meaningful" means

An event is meaningful when the player can say **what it did to them later**. Today most events end on the result card. A good chain gives the choice a *consequence the player meets again*: a follow-up event, a promise they must keep, a level, an organization that remembers, a law line that mentions it.

| Principle | In practice |
|---|---|
| **Small and causal** | One follow-up per event (the cap). The follow-up answers *the choice taken*, not the event in general |
| **Honest** | The choice shows its cost and gain before it is taken; no option is the only thoughtful one (`INFORMATION_STANDARDS.md`) |
| **Organizations remember** | Every chain names one organization with a stake, favoring the least-rewarded ones |
| **The machinery stays hidden** | Characters never mention levels, stages, turns, hours or numbers |
| **Content, not mechanics** | Built from existing columns only (Follow-up commitment, Promise, Starts Level, Unlocks Level, Favor Owed, After Law, Needs). Anything needing code is proposed first |
| **Draft for Cameron** | Canon, party positions and real-world facts are asked, never decided |

Out of scope until Cameron decides: levels started or unlocked by a chain (the level must be gated or **Event Only**), links to Rumor! or Scandal! (each needs a hand-made claim), chains longer than one follow-up, and any new number outside the Balance tab.

## 3. Questionnaire (copy one block per chain)

**A. Seed event**

| # | Question | Answer |
|---|---|---|
| A1 | Event ID and title (existing, or next free EV) | |
| A2 | Trigger (Random / Dated / Followup / Buyable / Campaign) and which office | |
| A3 | Season, date window or place token the story depends on (blank = any) | |
| A4 | In one sentence: what happens to the player at the start? | |
| A5 | Which organization brings it (lead, up to two)? Is each named in the title or flavor? | |

**B. The choices (two to four; letters A to D)**

| # | Question | Answer |
|---|---|---|
| B1 | What does each choice honestly cost *now* (Funds, hours, standing)? At least one costs nothing | |
| B2 | Which choice *promises* something later (item, hours, Funds, deadline, for which organization)? What breaks if it is not kept? | |
| B3 | Which choice sends staff (wording must contain "a staff member", "a staffer" or "a deputy")? Random events need one | |
| B4 | Is any choice the only thoughtful one? (If yes, rewrite.) Are the options of similar length? | |
| B5 | Which Decline penalty applies (the 1.5 times rule), and is it scaled to standing only? | |

**C. The consequence (the chain)**

| # | Question | Answer |
|---|---|---|
| C1 | Which choice(s) schedule the follow-up, and after how many hours? | |
| C2 | Follow-up event ID and title; what does it say *back* about the choice taken? | |
| C3 | Does the follow-up differ by choice (separate letters) or is it one shared event? | |
| C4 | What does the player gain or lose in the follow-up, and is it different from the seed? | |
| C5 | Which organization's standing moves in each branch, and by how much? Is the stake named in the text? | |
| C6 | Does the follow-up need a gate (Needs, After Law, season, place)? Is there a way it can be missed, and is that acceptable? | |
| C7 | Does a Library document, Office notice, ticker line or venue line mention it afterward? | |

**D. Checks before it goes in**

| # | Question | Answer |
|---|---|---|
| D1 | Any real-world post, party position or Yezo canon assumed? (List for Cameron.) | |
| D2 | Voice: dry and observational, no machinery words, American spelling, dates YY.MM.DD? | |
| D3 | Does it start a level or touch Rumor!/Scandal!? (If yes, stop and ask.) | |
| D4 | Do text keys, place tokens and organization IDs resolve? Image IDs exist or fall back? | |
| D5 | Which tests apply (`python3 tools/export_data.py`, then `tools/content_tests.sh`)? | |

**E. Decisions for Cameron** (leave blank if none): canon questions, number choices, anything that needs code.

## 4. Process

1. Fill one block per chain; Claude drafts the rows from it and shows them for approval before touching the workbook.
2. Rows are added only with `tools/workbook/wbx.py`; run `python3 tools/export_data.py` ("No errors") and `tools/content_tests.sh`.
3. Each batch is recorded in `design/CHANGELOG.md`, and the next free IDs are updated in `CONTENT_GUIDE.md`.

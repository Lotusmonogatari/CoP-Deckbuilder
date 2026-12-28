# Event Chains: Context, Intent and Questionnaire

*Written 2026-12-16, extended 2026-12-17 (lessons from the first three chains and the link map), for Cameron. A **draft**: nothing here is canon, and every event written from it is a draft for him. Mechanics are in `CONTENT_GUIDE.md` section 9.1 (events), "Decision! scenes" and "Event lead organizations"; this paper says **why** and **what to ask** before writing a chain.*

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
| D2 | Voice: dry and observational, no machinery words, American spelling, dates YYYY.MM.DD? | |
| D3 | Does it start a level or touch Rumor!/Scandal!? (If yes, stop and ask.) | |
| D4 | Do text keys, place tokens and organization IDs resolve? Image IDs exist or fall back? | |
| D5 | Which tests apply (`python3 tools/export_data.py`, then `tools/content_tests.sh`)? | |

**F. Links to other mechanics** (fill only the rows the chain uses; the limits are in section 5)

| # | Question | Answer |
|---|---|---|
| F1 | Does it gate on a bill (After Law), start a Floor Vote, or need a new bill package? Name the BIxx | |
| F2 | Does it start or unlock a level? Is the level Event Only, one stage, and has it a deadline (needs code)? | |
| F3 | Does it fire a Rumor! or Scandal!? Which claim, which accuser, and what did the player do to earn it (rule 3)? | |
| F4 | Does it touch staff (a deputy sent, extra tasks, an item)? Is any "overwork" or "unpaid" idea needing a new column? | |
| F5 | Does a Decision! scene have to start it (because an event cannot fire an accusation or follow a scene)? | |
| F6 | Is the stake stated to the player before the choice (rule 2)? | |

**E. Decisions for Cameron** (leave blank if none): canon questions, number choices, anything that needs code.

## 4. Lessons from the first three chains (EV142 to EV148)

| Pitfall found | Rule |
|---|---|
| Promise values sat one column left (Promise Kept held the penalty, so a kept promise would have punished the player) | Column order is **Commitment, Promise Kept (gain), Promise Broken (penalty), Promise Kept Text (story), Delegate Role**. Read the exporter's header row before pasting; after import print the parsed `promise_kept` and `promise_broken` and check the signs |
| Delegate Role held a reward string | Delegate Role takes only a role name (District Representative, Media Spokesperson, Policy Research Assistant) |
| A lead organization was in the Lead column but not in the title or flavor | The flavor must **name** every lead (the exporter warns) |
| A content test flagged "grandmother" | Events are genderless: no he, she, mother, grandmother and the like |
| One choice was plainly the worst (keep the pot, with only a penalty) | Give every choice a real upside; check for a dominant option before import |
| A law-gated seed is Random, so it may take long to appear | Raise Weight, or start it from a Decision! scene |
| Decline rows | A Random or Followup event needs an `@event.decline` choice D and a Text row `event.decline.EVxx`; scale standing only |
| IDs | Draft IDs (CH1) are replaced by real IDs when imported; update every Followup commitment and Text key with them. Run `export_data.py --accept-wording` after the new Text rows |

## 5. Link map: what an event chain can touch today

| Mechanic | How a chain links to it | Limits (what does not exist) |
|---|---|---|
| **Another event** | Commitment `Followup EVxx after H` (hours) on a choice; the target is a Followup event. May sit beside a promise: `Promise Hours 2 within 96 for BO31; Followup EV148 after 120` | The follow-up always comes; it cannot depend on whether a promise was kept |
| **A level, started now** | **Starts Level** (the level is Event Only, one stage); **Go in** takes the choice and begins the level | A debate is one stage; the result of the stage does not choose the next event |
| **A level, unlocked** | **Unlocks Level** on a choice, or `unlock:LVxx` in a Decision! scene's Activates (DS26 does `unlock:LV129@A`) | The unlocked level has no deadline of its own; a **deadline scene** (Follow If `level_not_played`, built 2026-12-17) reacts if it is never played |
| **A bill** | **After Law** (`BI13 passed`) gates a seed event, a scene, a venue line or a level; `vote:BIxx` in a scene starts a Floor Vote; a bill package (`import_bill_package.py`) builds a new bill, its levels, Law Effects and Library page | A new bill is a whole package (about 25 minutes of import and an approved Law Effects row); a chain cannot create a bill by itself |
| **Standing and organizations** | Rewards (`BO07 +1`), leads, promise terms; every organization named needs an existing ID | A coalition or group that is not a Boosters row is flavor only; it has no standing |
| **Rumor! or Scandal!** | The **Accusation** column on an Event Choices row (`H09`), or a Decision! scene's Activates `accusation:Hxx`; the claim (`H##` in the Claims tab) names an **Accuser** (`AC##`, tracked to an organization). Rumor! is hearsay, Scandal! a specific allegation | A claim needs an approved accuser, so a new group means a new accuser row and an organization to track it; the chosen choice lodges it at once (a deadline needs a scene) |
| **A Decision! scene** | Chain scenes with **Follows**, **Delay** (days), **Follow If** (choice letters, `L`, `law_passed`, `level_not_played`); Optional scenes lapse on **Closes** and apply choice `L` | Closes is an **absolute date**, not "N days after"; use Delay with `level_not_played` for a relative deadline |
| **Staff treatment** | `Delegate Role` sends a person (strong fit +1 Loyalty, poor fit -1); `Task Pool Family/Change/Days` add tasks to the next days (EV55, EV84); **Staff Loyalty** (Event Choices, Law Effects, and automatically when a Rumor! or Scandal! stands) moves every hired person's Loyalty; `Needs` `office_staff_hired` shows a choice only when someone is hired | Staff Loyalty hits **everyone** unless **Staff Loyalty Who** names a staff ID, a role or `delegate` (the person sent). "Overwork" and "working without pay" are **flavor text in the choice** with the Loyalty drop as the cost; the game withholds no wage |
| **Promises** | `Promise Hours / Funds / Item`; deadlines run through levels and trips | There is **no promise to play a level** |
| **Hours and weeks** | An event's Hours, a delegate's hours, a trip, a level's time units | The player never sees the hidden clock; do not state hours in character speech |
| **Venues, notices, Library, ticker** | A venue line or Office notice with **After Law**, a Library page (`law` unlock), a ticker row when a chain ends | Venue lines have no hook to "this chain" except dates and After Law |

**Timer arithmetic.** Event follow-ups count in **hours**; scene follow-ups in **days**. Three months is about 90 days (the calendar uses real months from 18.10.01).

**Built 2026-12-17 (Cameron):** Follow If `level_not_played` (a deadline scene), the Event Choices columns Accusation and Staff Loyalty, the Law Effects column Staff Loyalty, the Loyalty cost of a Rumor! or Scandal! that stands, the Needs word `office_staff_hired`, and a "Move this bill by {date}" line on a sponsored level's row. A Loyalty change for one named person, a role or the person sent is built (Staff Loyalty Who).

## 6. Writing rules for linked chains

1. **One link per choice, two per chain at most.** A choice may start a debate *or* make a promise *or* schedule a follow-up; stacking three makes the cost unreadable.
2. **Tell the player the stakes before the choice.** If declining will cause a Rumor!, or ignoring a level will cause a Scandal!, say so in plain words in the choice text or flavor ("The Coalition will say so publicly if you refuse"); never leave a trap.
3. **A threat must be fair.** A Rumor! is for refusing, a Scandal! for a broken commitment the player took on; neither follows an action the player could not foresee.
4. **Staff treatment is a choice with a price on both sides.** Pushing staff (Staff Loyalty below zero, extra tasks; no wage is withheld, the Loyalty is the cost) must buy something the other options do not (hours saved, a faster result) and must show its cost in the choice text before it is taken; pair it with `Needs` `office_staff_hired`; an unpaid option is never the only thoughtful one, and no line praises it as a virtue.
5. **A bill link names the bill.** After Law needs a real `BIxx`; a bill the chain would sponsor needs its own package first.
6. **Accusers and organizations are never invented in a chain.** A claim names an existing accuser; a new group is Cameron's call (see section 3, E).
7. **After a chain ends, say so.** A result line, a ticker row or a notice tells the player what the chain did.

## 7. Worked example (a proposal for Cameron): the Aomori Coastal Town Coalition

*Asked 2026-12-17. The code is built; the chain's rows wait for the BI69 package (see the decisions below).*

| Step | What the player sees | How it is built | Status |
|---|---|---|---|
| 1. Meeting request | The Coalition (several Aomori coastal towns) asks for a meeting about coastal nourishment and living shorelines | A Random event (District, Aomori, seasonal if wanted) with choices: meet, send staff (a deputy), decline | Buildable now |
| 2. The debate | A short one-stage debate against the Coalition's representative | **Starts Level** on choice A: a new **Event Only** level of one stage (a Press Conference or Town Hall type) with a new opponent (in the Coalition worked example, Umi Sorazami; other unnamed people stay "Representative A" until named) | Buildable now (new level, stage, opponent, cues) |
| 3. Sponsor or pass | After the debate: "Sponsor the bill" or "Pass" | A Decision! scene (Optional) that **Follows** the meeting scene, or a Followup event; choices A (sponsor) and B (pass) | Buildable now, **but a scene follows only scenes**, so step 1 must be a Decision! scene too |
| 4a. Pass | The Coalition grows angry and lodges a Rumor! | Choice B and the decline carry the **Accusation** column `H09`; claim H09 (Rumor!, a draft) names accuser AC65 | Built; the accuser is a draft |
| 4b. Sponsor | A new level opens, and the bill must move within three months | Choice A has `unlock:LV141`; the level is a bill level | Needs the bill package and a level |
| 4c. Sponsor, staff on their own time | A third way to sponsor: the staff draft it on their own time | Choice C: no hours, **Staff Loyalty -4**, Needs `office_staff_hired`; the "extra work" is flavor text | Built (2026-12-17) |
| 5. The deadline | The level's row shows "Move this bill by {date}"; if it is not played in three months, a Scandal! (and the staff lose Loyalty, because a Scandal! that stands costs it) | A scene that **Follows** step 3 with Delay 90 and Follow If `A; C; level_not_played`; its event's choice carries the Accusation `H10` | Built (code, 2026-12-17) |

**Decisions (Cameron, 2026-12-17):** a full new bill, BI69, written by his content team; the accuser tracks the Fisheries Cooperative (BO07), because a Coalition is not a Boosters row; the chain is for every protagonist; declining the sponsor decision counts as passing; the representative is Umi Sorazami (空座見海), Lobbyist, Aomori Coastal Town Coalition, who is also visitor VI195. **Still open:** the scene dates, the Coalition's Japanese name and the towns it speaks for.

## 8. Process

1. Fill one block per chain; Claude drafts the rows from it and shows them for approval before touching the workbook.
2. Rows are added only with `tools/workbook/wbx.py`; run `python3 tools/export_data.py` ("No errors") and `tools/content_tests.sh`.
3. Each batch is recorded in `design/CHANGELOG.md`, and the next free IDs are updated in `CONTENT_GUIDE.md`.

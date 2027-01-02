# Coliseum of Parliament: change log

What changed and why, newest last. **Everything before 2026-11-01 is summarized in the next section** (2026-11-06, Cameron's instruction); the full original text of those September and October entries is in git history: `git show 05b615e:design/CHANGELOG.md` (and the old index of every entry is in `git show 05b615e:CLAUDE.md`, section 15). For how the game works today, read `design/GAME_SYSTEMS.md`, not this file: this file is the record of how it got there.

Each entry says what was built, why, and how it was checked. Add a new `##` section at the end for every change, with a one-line entry in `CLAUDE.md` section 15.

---

## Summary: September and October 2026

### How the build went

| Dates | What happened |
|---|---|
| 09-21 to 09-28 | **The first playable game.** Data pipeline and rules engine; the battle screen; Office Hours; the Office, level runner and saving; XP and the shop; the four meta numbers and their crisis triggers; National Assembly Floor Voting; the Level Intro; cosmetics; mobile playtest fixes and a code stress test |
| 09-29 to 10-06 | **Making it hold together.** Standing rules and question grading, Your Record, the Staff Profile, Rhetoric Training as the only way to gain cards, the random opening deck, a How to Play guide, the Office menus, stage transitions (10-01) |
| 10-07 to 10-17 | **Bots, balance and polish.** A playtest bot and stage trials, committee retuning, party opinion, the legislation plan (suit and stage cues, the statute book, law effects), organization content, workbook batches adding twenty bills (BI31-BI50) with their rooms and levels, interface passes (wrapping, safe areas, text size, button outlines), terminology passes |
| 10-18 to 10-20 | **A through-line from rhetoric to bills.** The game clock; special levels; bill stance (lean, drift, vote); bill-specific rooms for every bill level; opponents sounding different per style; **Patron Bills** (organizations ask you to carry a bill), influence building (member visit, lobbyist trade, whipping), Draft a Bill, the component system |
| 10-21 to 10-30 | **The week.** Calendar in hours, party dues, name awareness, election strength; events (arranged, random, dated, hosted); district outings; seasons; outside scenes; image scroll and pan; the level briefing template; the content guide |
| 10-31 | **Commitments.** Choices cost what they promise; promises with deadlines; follow-up events; regional goods; events that start a level; the choice-honesty rewrite of all 452 choice sets; a mechanics audit |

### What exists, by area (and where to read about it now)

| Area | What the September and October builds put in place | Read now |
|---|---|---|
| **Data pipeline** | The workbook is the source of truth; `tools/export_data.py` writes `data/*.json` and checks cross-references and wording in both directions; `wbx.py` edits the workbook without corrupting it; a Text tab holds every sentence; a Balance tab holds every design number (`Levers`, `test_balance_keys.gd`); `tools/verify.sh` is the full gate; `content_depth.py` enforces the three-times rule | `ARCHITECTURE.md`, `CONTENT_GUIDE.md` |
| **Battle rules** | Intent-pattern opponents shown a turn ahead; guard as a bank (cap 5); the cost of winning people over (1, or 1/2/3 by roll, per person); suit affinity per room; question grading (strong 1.3x, weak 0.7x); shared-pool, single and survival bars; committees that reset between opponents; town halls that carry gaffes; a rising TV-debate line; instant loss when your own support hits zero; discard cards; special-effect cards | `GAME_SYSTEMS.md` section 7 |
| **Standing** | Organization standing (every answer counts, gains harder as it rises, caps, neglect and percent decay, links between organizations), backings gated by standing, party opinion blended from a direct number and the organizations tied to each party, party salience per bill, Your Record explaining why each number moved | `GAME_SYSTEMS.md` sections 4 and 6 |
| **The four numbers and crises** | Constituency support, Reputation, Funds (a cap of 100,000円 raised by petitions) and Party support, with Town Hall at 15 or below, the Steering Committee check-in below 25, a funding freeze at 0, a free backing above 75, and a one-time penalty at 50 lifetime gaffes. The Party-support-below-50 penalty and the Jiban-triggered freeze were removed or redesigned | `GAME_SYSTEMS.md` section 6 |
| **Cards, deck and shop** | 70 cards in four tiers; a fixed-size deck; a random 15-card opening deck; Rhetoric Training (see the card before paying, up to three looks) as the only source of new cards; the Marketplace with stage, level and timed item buffs, regional gifts, hosted dinners and tours; deck expansion; the Training Session Coupon | `GAME_SYSTEMS.md` section 4.3 |
| **People** | Three staff roles with ranks, firing and a profile screen; a seating draw that leans toward people you have met least; committees, the Cabinet and the caucus seating only who belongs | `GAME_SYSTEMS.md` section 4.3 |
| **Floor Votes and laws** | One Aye/Nay/Abstain choice on one bill; a bill needs a majority of the whole house (abstentions count against it); supermajority bills; party favorability; the influence swing behind a gate; whipping; the statute book and Law Effects (once or every level); every organization has a stake; the bill-lean through-line | `GAME_SYSTEMS.md` section 8 |
| **Bills beyond the 50** | Patron Bills (Favor and Flagship requests from organizations), 180 bill components, the patron visit, the member visit and the lobbyist trade, Draft a Bill, the component questions, lobbyist voices | `GAME_SYSTEMS.md` section 8 |
| **Time and money** | A game clock, then a calendar in hours (40-hour work week, optional 8-hour weekend), party dues, decay at the week end, awareness meters and their effects, election strength | `GAME_SYSTEMS.md` sections 3 and 4 |
| **Events and choices** | Buyable, random, dated, follow-up and hosted events; event-only levels; district outings; a Decline on random events; commitments (hours, Funds, items) and promises with deadlines; choice honesty | `GAME_SYSTEMS.md` sections 5 and 6, `CONTENT_GUIDE.md` section 9 |
| **Content** | 50 bills with bill-specific rooms, cues, questions, transitions, visitors and level intros; opponents sounding different in each style; a question set for every organization (at least 15 each); 101 levels; 56 events; 166 visitors | `CONTENT_GUIDE.md` |
| **Interface** | The Office and its menus; How to Play; Your Record; organization chips; the briefing template; the cue banner; stage transitions; Level Intro; text-size setting; safe areas and wrapping everywhere; button outlines; soft picture edges; Image Scroll and Image Pan; cosmetics (outfit, Office background, music, calendar style) | `INFORMATION_STANDARDS.md`, `ARCHITECTURE.md` |
| **Language** | Two terminology passes: Constituency support, Reputation, Funds (円), Party support, Aye/Nay, Threshold, Staff Rank, American spelling | `INFORMATION_STANDARDS.md` section 2 |
| **Testing and balance** | A playtest bot with stage trials; balance audits that retuned committees and rewards; unit and real-click tests for the rules and every screen; a compile check of every script; fixes to several memory leaks | `ARCHITECTURE.md` section 7 |

### Retired, so nobody revives it

| What | Replaced by |
|---|---|
| The Yoron (public-opinion) topic list, `bills.json` and bill difficulty (2026-09-26) | Nothing; Floor Votes and standing carry the political layer |
| A per-member "lean and lock" committee model (2026-09-25) | Committees are ordinary sequential battles with a reset between opponents |
| Buying cards directly with XP (2026-09-27) | Rhetoric Training |
| The funding freeze at Constituency support 0 (2026-09-25) | The freeze at Party support 0 |
| The Party-support-below-50 "Cold Shoulder" backing, M10, whose discount nothing applied (2026-10-11) | Nothing |
| A cooldown counted in other levels played, and decay at the end of every level (2026-10-18) | Cooldowns in clock units; decay once a week |
| A ten-organization model and "this sitting only" standing | 32 organizations, saved with the run |

### Decisions that still shape the work

- **Add content, never mechanics.** A new room, level or event is workbook rows built like the nearest existing one; anything needing code is proposed first.
- **Draft, label, never decide canon.** Names, parties, committees, places and political positions come only from the data; Claude's writing is always a draft.
- **Numbers and sentences are data.** A design number is a Balance row; a sentence is a Text row; the exporter and tests enforce it.
- **Structured columns are the truth**; when text and a column disagree, the text changes.
- **No deletion without Cameron's say-so**; candidates are listed in `design/CLEANUP_CANDIDATES.md`.
- **Three-times rule:** every room holds at least three times the content a run meets.
- **Choices are honest and costs are real**: nothing is promised that is not charged, and no option is the only thoughtful one.

---

## Changes since 2026-11-01

## Playtest notes: bigger transition portraits, a clearer stage Details panel, a deck expansion (2026-11-01, Cameron)

| # | Note | Change |
|---|---|---|
| 1 | Transition portraits too small | The portrait box on the Stage Transition screen grew from 420 to 1480 px tall. The player's and the speaker's portraits each take about half the width, matching Cameron's outlines. The scene and `tools/build_stage_transition_scene.gd` were changed together. |
| 2 | Stage Details panel | "With you" and "Against you" are gone, along with the three question lines ("This question is about...", "A strong answer pleases...", "...sets back..."). A new heading, **Applying Scrutiny This Turn:**, shows the same organizations as the stage screen's listening strip (`BattleScreen._scrutiny_ids()`, shared by both). The Turns and Win lines open the Room rules section. "Gaffes 7 = loss" now reads **"Gaffe out at 7"**. The gaffe and energy figures in that line are the live numbers, so an item that raises either one shows. New Text row `battle.scrutiny_heading`; `brief.stat.gaffes` and `brief.stat.gaffes_multiplied` reworded. |
| 4 | A Marketplace item that grows the deck | **SH34 Expanded Briefing Binder** (200 XP, draft) permanently adds one card slot, filled at once with an owned card not already in the deck. It can be bought at most five times (Balance **Deck Expansion: Maximum Purchases**), then leaves the Marketplace. It is refused when there is no spare card to add. New Shop column **Deck Size Increase** (with a header note); `GameState.deck_balance()`, `deck_size()` and `buy_deck_expansion()`; `deck_size_bonus` and `deck_expansions` are saved. Tests: `test_inventory.gd`. Icon `deck_expansion` is not drawn yet. |

Not used any more (for a cleanup pass): `BattleScreen._question_concerns_lines()` and the Text rows behind it, and `battle.nobody_pleased`.

## Bill-room replies fit the question (2026-11-01, Cameron)

Playtest note 3: in a bill room the player's spoken line came from a short list of the bill's own slogans, whatever the opponent had just asked, which read as a non-answer. Now the reply is written for the **kind** of question asked. Full analysis: `design/review/BILL_REPLIES_ANALYSIS_2026-11-01.md`.

| Change | Detail |
|---|---|
| Stage Questions: new column **Reply Kind** (O) | Cost, Evidence, Oversight, Risk, Impact, Alternative, Party, Voters, Criticism or Principle. All 2,539 rows pre-filled by a word-matching draft; Principle is the catch-all. The 589 questions bill rooms ask split 188 Principle, 93 Cost, 66 Party, 54 Voters, 47 Impact, 34 Alternative, 33 Oversight, 31 Criticism, 30 Risk, 13 Evidence. |
| Player Cues: new column **Reply Kind** (M) | A row with one is a reply line for any bill room, written with `{bill}` / `{Bill}` in place of the name. 180 new rows (PL3517-PL3696), 480 lines: every kind × every style × Support (3 lines), Oppose (3) and no lean (2). Each style keeps its own move: Earnest admits the trade-off, Emotional answers through people, Appeal invites, Data Driven gives a measure, Divisive turns it on the other side, Duplicitous commits to nothing. Claude's drafts. |
| Balance: **Player Cues: Full Bill Name Chance** (25) | The bill's full name appears on about a quarter of reply lines; the rest say "the Act" or "the bill" ("the Agreement" for the two agreements). |
| Code | `CardCues.for_card()` takes the question's Reply Kind and tries a reply line first (lean, then no-lean lines), then the bill's own lines as before. `CardCues.fill_bill()` puts the name in. `DataDB.get_reply_player_cue_lines()`. `BattleScreen` passes `engine.turn_question()`'s kind. |
| Exporter | Checks that a reply line's kind is one Stage Questions uses, that it names no Bill ID, and warns when a kind asked has no reply. |
| Tests | `test_player_cues.gd`: reply before bill lines, lean and no-lean, never outside a bill room, the 25% full-name share, and every kind asked has lines in every style and lean. |

The bill's own slogans stay as the fallback for room-pool questions (press, town hall), which have no Reply Kind column yet.

## Every ticker line names an outlet (2026-11-01, Cameron)

The Office news ticker now names one of the seven canonical outlets in every line: Yezo Political Insider, Sapporo Broadcasting Center, Sapporo Digital Networks, Otaru Radio 今日, Aomori's Morning Mori, Yezo News Nightly and 青森の青空109.9!. 109 lines were rewritten in the Office Ticker tab: the 100 bill-result lines (TK44-TK143, eight templates, each with a fixed outlet) and nine others (TK144-146, TK150-155). "Yezo News" became "Yezo News Nightly". New lines use the unquoted format: outlet named in the text, then " - ☼". TK152 lost its "Single-day template:" prefix and TK155's "Monday's" became "Mondays". All of it is Claude's draft for Cameron to rewrite.

## Open Debate: committees run out of questions, and now say so (2026-11-02, Cameron)

**What was happening.** A room deals its questions once, when the stage starts, and deals `turn_limit` of them (one a turn). That matches every room except a **committee** (`sequence_mode: reset`): each new opponent restarts the clock at turn 1, but the questions are not dealt again. So the whole committee shares one queue of 7 or 10 questions. Measured on all 381 combat stage slots in the levels: every other room asks exactly as many questions as it has turns; the 84 committee-style stages (130 of the 381 slots: ST01, ST10-ST18, the hearings and the bill-specific committees) have 2 to 4 opponents and so 14 to 40 turns for 7 or 10 questions. Opponent one gets the questions; whichever opponent comes after the last one is argued with no question, no listening organizations and no strong or weak answers, with no word about it. (ST271 Radio Debate is different: it has no question pool at all, so it never asks anything.)

**What changed.**
- `BattleEngine.in_open_debate()`: true when the room dealt questions, has asked them all, the stage goes on, and no turn is half answered.
- The **Open Debate!** popup: the CueBanner gets a third side, `PHASE`, a gold unslanted band with a "New phase" tag, the big line and a detail line naming whoever is in front of you. It shows once per stage, at the start of the first turn with no question (including when a card beats an opponent and the next one begins already out of questions). It queues behind the player's own line and a tap skips it, like every other banner. Text rows: `battle.open_debate.tag`, `.title`, `.detail` (drafts for Cameron to reword).
- Tests: `test_questions.gd` (five open-debate cases) and `test_cue_banner.gd` (the phase band).

**Not changed.** The rule that committees deal one shared queue. Whether each committee opponent should get fresh questions is Cameron's call.

## The next opponent stepping up gets its own popup (2026-11-02, Cameron)

When a card or the clock finished an opponent, the card's outcome line began "X is finished — Y rises" and the announcement was lost in it. It now has its own gold PHASE popup (the one made for Open Debate): tag "Next up", line "{next} steps up!", detail "{who} is finished." It shows after the card's own line (or after the opponent's move, when the clock ended the bout) and before the Open Debate popup if both apply. The card's outcome line no longer mentions the handover. Beating the last opponent is unchanged: there is nobody to step up, so "X is finished" stays in the outcome line. Text rows `battle.next_up.tag`, `.title`, `.detail` (drafts). `test_battle_narration.gd` follows.

## Stage transitions reviewed: who speaks, repeats, the Floor Vote (2026-11-02, Cameron)

Reviewed against §7.9 by simulating every transition in all 101 levels (396 stage-to-stage handoffs). What was found, and what was done:

| Finding | Before | Change |
|---|---|---|
| Only 6 of 21 staff candidates had transition lines | Hiring any of SF03-07, SF10-14, SF17-21 meant your staff never spoke | All 15 added to Transition Cast (any stage) with 12 general lines each (180 rows, TD2084-TD2263), written from each person's biography. Drafts for Cameron to rewrite; bill-specific lines for them are not written, so they fall back to general lines in bill levels. |
| Staff drowned out the opponent | With staff hired they spoke in 72-80% of transitions | Balance **Transition: Staff Speaker Chance** (50): when both a hired staff member and a cast opponent could speak, the chance it is staff. Staff still always speak where no opponent is cast (55 stages) |
| Repeats | The same speaker twice running in 8% of consecutive transitions; no memory of lines heard | The speaker is not the one who spoke last, and a line is not one already heard this level, whenever anything else will do (`GameState.transition_memory`, cleared when a level begins). Back-to-back speakers went to 0; line repeats are now only opponents who have a single line written |
| Bill levels often said nothing about the bill | Opponents have no bill lines, so only the player's thought carried the bill (about half of bill-level transitions) | Balance **Transition: Bill Level Thought Chance** (60) replaces the flat 30% in levels about a bill |
| The Floor Vote had no transition | None of the 50 bill levels paused before the vote (ST23's Show Transition was blank) | ST23 Show Transition = Yes: handoffs with a transition went from 326 to 376 of 396. With nobody cast it is a staff member or the player's thought; who else speaks there is Cameron's call |
| Name label | Centered across the screen, so it read as the player's name | Sits under the speaker's own portrait |

`StageTransition.pick_speakers()` and `resolve()` take `staff_chance` and `avoid` (both optional); the speaker record carries a `line_key`. Eight of the new media lines were reworded because the every-room rule (`test_generic_transition_lines_fit_every_room`) bans press words in lines that fit any stage. Tests: `test_stage_transition.gd` (staff chance, last speaker, heard lines, heard thoughts, all 21 staff can speak, ST23 shows one).

**Left as it was (decisions for Cameron):** every transition happens over the Office picture in 83% of cases (Keep Office, Cameron); 53 of 56 cast opponents have no drawn picture, so the speaker is a blank box; each cast opponent has exactly one line per stage, so the same line returns every time the stage is played; four Office Hours handoffs and the Media Ambush rooms have no transition (Media Ambush by design); Transition Speaker Count is 1 everywhere.

## Party leaders speak before the Floor Vote (2026-11-02, Cameron)

Cameron pointed to the Opponents tab's Title column, where some people hold several titles separated by "; ", party leader among them. Six rows read "Leader of the ...": OP10 Aki Rono (Prime Minister; Yezo Heritage Party), OP27 Ichizaki Namu (President and Speaker of the National Assembly; Frontier Party), OP67 Okabe Hideriai (Country Initiative), OP80 Soma Umehori (Five Point Independents), OP83 Teinei Macmillan (Keizaijiyuutou), OP91 Utemaru Naizen (Minister of Ethics and Prosecution; Butsutou). They match Parties' Leader Opp ID exactly, so nobody needed deciding.

- **Cast at ST23.** The six are in Transition Cast for ST23, each with four lines for the eve of a vote (24 rows, TD2264-TD2287), neutral about how anyone votes since that depends on the bill. OP10 and OP83 had no transition lines before; OP27 and OP80 had one. Drafts for Cameron to rewrite.
- **Party leader title kept.** `OpponentDisplay.title_for()` still shows only the first title (so Naizen reads "Minister of Ethics and Prosecution" in battle). New `OpponentDisplay.party_leader_title()` finds the "Leader of ..." part, and the name under a speaker on the transition screen uses it ("Ichizaki Namu, Leader of the Frontier Party").
- Tests in `test_stage_transition.gd`: the title is found among several, and every party's leader is cast at ST23 with at least four lines.

None of the six leaders has a drawn picture yet except as a placeholder.

## Transitions: locked opponents, two speakers, more lines, ST30 tidied (2026-11-02, Cameron)

| Request | What was done |
|---|---|
| ST30's two dialogue rows and one background | The rows (TD31 "Cameras are waiting at the dock...", TD32 "They will ask about labels...") are staff lines about the seafood-labeling level; they moved to ST29, the Town Hall at the Harbor in the same level (LV62). The background (TB08, the Media Ambush room picture) was deleted: only Media Ambush rooms use that picture and they show no transition. A new test fails if any transition row is tied to a stage that shows none. |
| An opponent who speaks is the opponent in the next stage | The transition now knows the stage that follows (who is seated, who is eligible, how many seats). An opponent speaks only if eligible for it and never more of them than it has seats; one already seated is preferred. Whoever speaks is then seated first, in speaking order, with the seat count unchanged (`StageTransition.lock_opponents()`, `GameState.reseat_current_stage()`, which also moves the met-people counts). Simulated over all 376 transitions with no staff hired: 301 opponent slots, 62 were already seated and 239 were swapped in; the seat count never changed and the order was always right. So most of the time the transition now decides the opponent, drawn from Transition Cast rather than the whole eligible pool. |
| The multiple speaker path | Works end to end: distinct speakers (opponents capped by the stage's seats, staff added freely), each with their own exchange, a name under the right portrait, the previous speaker sliding out before the next slides in. **Transition Speaker Count = 2** on the 20 stages that seat two or more opponents and have two cast opponents who can sit there: ST01, ST05, ST18, ST21, ST29, ST122, ST131, ST136, ST149, ST174, ST180, ST187, ST198, ST201, ST208, ST214, ST219, ST235, ST244, ST254. Every other stage stays at 1; it is one column to change. Real-click test: both speakers appear in turn and both are seated in the battle. |
| Three more lines per opponent | 174 rows (TD2288-TD2461), three any-stage lines for each of the 58 opponents who appear in transitions (the stage-scoped line they already had stays), each in the voice of their role, committee and rhetorical styles. Drafts for Cameron to rewrite; no policy positions. Every opponent now has at least four lines. |

Tests: `test_stage_transition.gd` (lock eligibility, preference for the seated, seat cap, `lock_opponents`, two speakers, the column only asks for two where two can sit, four lines per opponent, no dead rows) and `stage_transition_driver.gd` (the speaker is the battle's opponent; the two-speaker walk).

## Government bodies use the canon names (2026-11-02, Cameron)

Cameron asked for every named ministry in questions, cues, events and choices to match the canon ministries, which follow the committees and ministers. The canon is eight: Agriculture, Construction and Development, Ethics and Prosecution, Finance, Foreign Affairs, Government Administration, War, and the Environment (the eight "Minister of ..." titles in Opponents, each with a matching committee). All 62 data files were scanned for ministry, minister, committee, department and agency wording.

Found and fixed (4, all in the workbook):
| Where | Was | Now |
|---|---|---|
| Visitor Question VQ106, choice D | "the finance ministry's review" | "the Ministry of Finance's review" |
| Visitor Question VQ119 (tariffs for exports), choice D | "the trade ministry" (no such ministry) | "the Ministry of Foreign Affairs" (the canon home of trade agreements: the EU and China trade bills sit with the Committee on Foreign Affairs) |
| Visitor Question VQ47 (a direct flight to Mongolia), choice D | "the transport committee" (no such committee) | "the Committee on Construction and Development" (transport bills such as the Shinkansen one go there) |
| Event EV64, choice B | "the transport committee" | "the Committee on Construction and Development" |

Already correct: "Ministry of Government Administration" (SF04's biography), every "Minister of ..." title, and every "Committee on ...". Dozens of lines say only "the ministry" or "ministers" without naming one; those name nobody, so they were left alone. New `test_canon_names.gd` fails on any "Ministry/Minister of X" or "Committee on X" outside the canon lists, on a topic written in front of "ministry" or "committee" ("trade ministry"), and if the ministers in Opponents ever stop matching the list.

Noticed, not changed: "Cabinet Legislation Bureau Chief Rika Ashikaga" in an Office notice names a body (a bureau) that is not one of the ministries or committees; the Assembly's "Secretary-General" is likewise outside this rule.

## Playtest notes: card faces, soft boxes, week-end watch, Heritage Party rivals (2026-11-02, Cameron)

| # | Note | Cause and fix |
|---|---|---|
| 1 | "Work the Room First" often shows no "+2" line though it works | The face (`CardView.describe_effect()`) printed only the five plain numbers, "Answers this question." and, when nothing else applied, the workbook text. A card whose whole effect is a special (C11 prints 0 for every number) fell back to the workbook text only when no question was open, which is why it was "often" missing. The same hole hid the "+N more if ..." line of every conditional card (24 cards), the reveal, the discount and the pierce. Now `_special_parts()` writes each special from its structured columns: "Your next card this turn gets +2.", "+2 more to gain if Party Members ≥ 50%." (or "Includes +2 because ..." once it fires), "Doubled if/because ...", "+1 more to gain for every 20% Constituents, now +3.", "+3 more to gain if you trail the opponent.", "Ignores 3 of the opponent's Guard.", "Reveal the opponent's move after this one.", "Your next card this turn costs 1 less.", and "Includes +2 from the card before." on the card that received a buff. 14 new Text rows (Card face), drafts. `SpecialEffects` now records how much a bonus added (`flags.special_bonus`). **Audit:** `test_card_faces.gd` plays all 70 cards in six real rooms (floor debate, committee, press conference, town hall, TV debate, caucus) and four situations (plain, behind, ahead, gaffe) and checks that the face carries every number and special, that the played result equals the preview, that the energy charged equals the cost shown, and that the discards match the face. The only defect found was the missing special text; the test fails without the fix. |
| 2 | Soft blur on the top of the dark end-of-stage box | New `SoftEdge.gd` puts the picture fade (`soft_edge.gdshader`) on a panel's own fill, so the text stays sharp. Applied to the top of the battle's outcome panel. New Balance lever **Panel Edge Fade** (56 px; 0 = hard edges). |
| 3 | A translucent grey overlay under the Floor Vote text with the same edge blur | A grey veil (22/23/26, 66% opaque) behind the text block, reaching a little past it, all four edges soft, never taking a touch (`FloorVoteScreen._add_text_veil()`). Same lever. |
| 4 | After a level on a Friday and two walking tours the hours reached 0 but no choice (weekend or pay dues and go home) appeared until save and reload | The choice was only checked when the Office rebuilt itself. Hours are also spent where it does not rebuild (a promise kept, an event, an item), and a pop-up that opens under another is lost. I could not reproduce the exact sequence, but the Office now watches once a second (`_check_week_over`): when the work week is full and nothing else is open it shows the choice, and waits while another pop-up is open. The week button also stays, reading "The Work Week Is Over", so the choice is one tap away. Real-click test added to `week_test` (hours spent with the Office open; it waits under another pop-up and shows after). |
| 6 | Opponents for the Yezo Heritage Party: Our Traditional Society, Chamber of Commerce, Financial Industry | Read as the party's **Rivals** (the Parties popup shows "Rivals: None" for it). Added to Party Standing as PT02 rivals (negative weight -2 each, drafts for Cameron to tune): BO15 Our Traditional Society, BO05 Chamber of Commerce, BO24 Financial Industry Association. A rival's good standing with you now counts against the party's opinion of you. |

## Playtest notes, second round (2026-11-02, Cameron)

| # | Note | Change |
|---|---|---|
| 1 | No audience conditions or value-adjusting effects on a card face | The face keeps the live numbers and says only what the card does to what comes next: the buff or discount for the next card, the reveal, the pierce. The "+N more if ..." / "Includes +N" / "Doubled" / "now +N" / "from the card before" sentences are gone; the back explains conditions. `test_card_faces.gd` now checks the face never says them. |
| 2 | Remove "Answers this question." | Gone from the face (every card answers). |
| 3 | Custom bill start screen: player at the top center, stance lines centered | The player's portrait shows at the top (the spacer above it no longer pushes it down) and the With you / Against you headings and icons are centered (`StanceLines.stance_chip_rows(true)`). |
| 4 | "The case for the A bill to ..." | New `BillName.gd`: a name that starts with its own article reads "this bill to cap ..." (a drafted bill) or "the ... Act" (a named one), never "the A bill". `CardCues.fill_bill()` uses it; `test_bill_name.gd` checks every bill name and scans all content for "the A ...". All static cue lines were already fine (the bad one was the reply line `{bill}` I added on 2026-11-01). |
| 5 | Whip price on the info line differed from the buttons | The line now prints the price after the backers' discount, base and against-party (`VoteWhip.discounted_unit()`), the same arithmetic as the buttons; the Floor Vote click test compares them. |
| 6 | Statute book: "The bill passes, and Commuter Committee ..." | Pass and fail lines for all 54 patron bills now read "The bill passed. {org} will not forget who carried it." and "The bill fell short. {org} knows you tried." Tenses checked on the Your Record screens: laws and carried bills already read in the past (passed, failed, You voted). |
| 7 | Stage codes (ST04, ...) on the Boosters page | The modifier text replacer only worked when a modifier named one stage; most now name a family. `ModifierEffects.plain_stage_names()` replaces every code with the stage's name (and drops a code that is already followed by its name). A test checks every modifier. No other player-facing text carries a stage code (scanned all data). |
| 8 | Move "Likes ... Dislikes ..." off the combat screen | The strip of icons on the stage screen shows icons and marks only; the likes and dislikes are in the pop-up that opens when an icon is tapped on the Details screen (`OrgChip.make(..., detail)`). Still only for organizations whose backing you hold. |
| 9 | Office hours choice costs | Costs paid on the spot read "(Act Now: 1 hour)" (hours, Funds and items together), deferred ones "(Promise: ...)" and "(Follow-up later)", separated by a semicolon. New Text row `commit.act_now`; `commit.promise` is capitalized. |

## Office Hours: promise and cost text reviewed (2026-11-02, Cameron)

Reviewed all 397 visitor questions (1,588 choices): 92 carry a promise, 24 an Act Now cost (hours, Funds or an item).

| Finding | Status |
|---|---|
| **Silent costs.** `pay_commitments()` returned the lines "You promised X 1 hour of your time within N hours." and the Funds / item lines, but the visitor screen threw them away, and an hour spent on the spot had no line at all. A choice could spend time or record a promise with no word on screen. | **Fixed.** A small note under the choices after an answer: "1 hour passes." plus whatever was paid or promised (`GameState.commitment_note()`, Text rows `commit.hours_passed`). Test in `test_commitments.gd`. |
| **Deadlines in hours that do not match the game's hours.** A game week is 48 hours (40 work + 8 weekend), but 56 of the 92 promises say "within 168 hours" (a real week; here 3.5 game weeks), 17 say 96, 12 say 120, 3 say 72 and 2 say 48. | **Asked** (see below). |
| **Act Now choices written as later promises.** 18 of the 24 Act Now choices are phrased in the future ("I'll come and take the hard questions", 2 hours spent on the spot). | **Asked.** |
| Three promise choices carry no first-person future phrase (VQ21 a "I'm fine, Obaachan, I promise.", VQ58 c, VQ89 d, both imperatives). | Noted only. |
| The reaction chips sit over the visitor's title line. | Noticed, not changed. |

## Promise deadlines fit the 48-hour week; Act Now choices reworded (2026-11-02, Cameron)

| What | Change |
|---|---|
| Deadlines | 117 promise deadlines retuned to the 48-hour game week: 168→48, 120→36, 96→24, 72→18, 48→12, 32→8 (Visitor Questions, Event Choices, Event Options). Follow-up delays and the Balance default (48) are unchanged. |
| Act Now wording | 17 visitor choices that cost hours on the spot are now worded in the present ("Let me call the ward office right now.") instead of as later promises; a few replies adjusted to match. All drafts for Cameron to rewrite. |

## Strategy playtest: 168 bot runs at Funds, Election Strength and Party support (2026-11-02, Cameron)

| What | Detail |
|---|---|
| New tools | `tools/strategy_playtest.gd` (a bot with named strategies, run for a fixed number of game weeks), `tools/strategy_runs.sh` (four at a time), `tools/strategy_report.py` (tables) |
| Bot changes | `tools/playtest_optimal.gd`: the gaffe price, draw value, funds buffer and stage cap are now variables so a strategy can set them. No game rule changed. |
| Findings | `design/review/STRATEGY_PLAYTEST_2026-11-02.md`: dues exceed the Funds cap, paying dues earns nothing, Election Strength plateaus near 42 because gaffes zero out awareness, a Party-support death spiral, Media Ambush never won |

Addendum, same day: the bots never bought the Funds-cap petition (SH13), so the first batch's Funds and dues findings were overstated. `tools/strategy_playtest.gd` now has a `cap` option, simulated awareness-gaffe rules (`awareness_rule`) and in-memory Balance overrides (`balance`). 45 more runs are in `design/bench/strategy_cap.jsonl`; the review document has an addendum.

## Campaign Pressure: Relaxed, Standard, Harder (2026-11-02, Cameron)

| What | Detail |
|---|---|
| Setting | Chosen on the New Game screen above the protagonists; raised (never lowered) from Administration; shown in Your Record; saved with the run (an old save loads as Standard) |
| Rules | `scripts/rules/Difficulty.gd` (pure). `GameState.difficulty`, `raise_difficulty()`. `DataDB.balance_base` and `shop_base` keep the workbook's numbers so the live ones can be rewritten and restored |
| What changes | Fight margin (opponent start, or the bar for single-bar rooms), gaffe room (never under 2), awareness cost of leftover gaffes, Funds and XP paid by a win (stage and level), dues share and a new **Dues Holiday Weeks** row (3 on Standard and Relaxed, 0 on Harder), standing decay, promise deadline and broken penalty, item prices, Election Strength gain and fall |
| Data | 25 Balance rows named `Difficulty Relaxed: ...` / `Difficulty Harder: ...` plus `Dues Holiday Weeks`; 13 Text rows (`pressure.*`, `admin.*`, `record.pressure_line`) |
| Standard changed | Only by the new 3-week dues holiday (Cameron approved the proposal that included it) |
| Bot | `PLAYTEST_DIFFICULTY` on the strategy bot and runner; calibration in the proposal |
| Tests | `tests/test_difficulty.gd` (14 tests) |

## Decisions from the strategy playtest (2026-11-02, Cameron)

| Decision | What changed |
|---|---|
| Media Ambush | `Opponent Count` is 1 on ST19, ST30, ST188, ST194, ST203 and ST234 (was 2, where the bot never won). With one opponent the bot wins 100% with a full kit and 98% with the starter kit, so it may now be too easy; it is Cameron's to retune. |
| Gaffes and awareness | Leftover gaffes now add up over the whole run (`GameState.awareness_gaffe_tally`, saved). Every 65 cost 1 District awareness and every 35 cost 1 National (Balance: `Awareness Gaffes Per District Point`, `... Per National Point`). Was 1 point of each per gaffe. The stage result line explains the rule. The tiers' awareness percent still scales how fast the tally grows. |
| Dues | `Dues: Reward Percent` 30 to 15. To keep the Campaign Pressure tiers in order, Relaxed is 10 and Harder 20 (were 15 and 35). |
| Not changed | A grace week, lower base and step, and any hint about the Funds-cap petition (SH13) |

## Protagonist x Campaign Pressure playtest (2026-11-02, Cameron)

144 bot runs (4 protagonists, 3 tiers, 3 strategies, 4 seeds). Findings in `design/review/PC_DIFFICULTY_PLAYTEST_2026-11-02.md`; tools `tools/pc_difficulty_report.py`. No game rules changed. Main result: Election Strength now ends exactly on weekly gain x 30 weeks (90 / 75 / 60), so it measures time, not play.

## Custom bill audit (2026-11-02, Cameron)

Review of Draft a Bill and patron bills: `design/review/CUSTOM_BILL_AUDIT_2026-11-02.md`. New tools `tools/bill_audit.gd` (vote audit under the real gates), `tools/bill_draft_probe.gd` (draft lifecycle), drafting strategies in `tools/strategy_playtest.gd`. Two bot bugs fixed in `tools/playtest_optimal.gd` (drafted "PD" bills were not treated as patron bills; `visit_wins` was never filled). CLAUDE.md corrected: Reputation gate 60 (not 85), swing resistance 85 (not 70). No game rule changed.

## Two-part bills get the member visit half the time (2026-11-03, Cameron)

| What | Detail |
|---|---|
| Templates | BT01 (patron Favor) and BT03 (drafted, two parts) now list `MP_VISIT` after the hearing, with Visit Parties PT04 and PT02 as on the three-part templates |
| Chance | New optional column **Visit Chance (%)** on Bill Level Templates (blank = always): 50 on BT01 and BT03. The roll is made once, when the level is built (`PatronLevel.build_visit`), and kept with the level, so a saved level resumes with the same rooms. Three-part templates are unchanged (always) |
| Measured | Of 200 random two-part drafts, 106 got a visit (53%); 10 of 27 patron Favors (37%, a small sample); all 200 three-part drafts and all 27 Flagships |
| Tests | `test_patron_level.gd` (share between 40% and 60%, three parts always, visit stages follow the hearing); `test_mp_visit.gd`; the trade and level-length tests now allow or skip the visit |
| Tool fix | `tools/bill_audit.gd` used a fresh identically seeded generator per level, which repeated one roll; it now shares one |

## Member visit and lobbyist trade content review (2026-11-03, Cameron)

Ten real samples plus 400-level statistics, judged against each bill's theme: `design/review/VISIT_CONTENT_REVIEW_2026-11-03.md` (tools `tools/visit_review.gd`, `VISIT_STATS=1` for the statistics). Main findings: 9 of 24 member questions are ungrammatical with the part's phrase, answers are not tied to the question, the same few members and 12 lobbyists from 4 organizations recur, and several lobbyist grievances do not fit the part they target. No content or rule was changed.

## Member visit and lobbyist trade fixes (2026-11-03, Cameron)

All seven findings of the content review were applied: nine member questions rewritten; Reply Kind on every member and trade question with 120 kind-matched answers (a used kind needs two answers in every style, checked at export); questions take the bill's parts in turn; visit parties widened to all six and drawn at random, committee members used only when three or more sit there; every part's Loses rewritten from its own policy tags (180 rows, a draft opposition table for Cameron to correct); equally hurt organizations take turns to send a lobbyist; the part a lobbyist asks for is always tradeable. New exporter columns: Reply Kind on Visit Questions, Trade Questions and Visit Answers. Re-test results: `design/review/VISIT_CONTENT_REVIEW_2026-11-03.md`, last section.

## Prompts for revising the component system (2026-11-03, Cameron)

`design/prompts/COMPONENT_REVISION_PROMPTS_2026-11-03.md`: a shared briefing and five self-contained prompts (Bill Components audit, component-tagged content pass, member visit and lobbyist trade content, code revisions with a plan-first gate, balance validation), each with the facts already measured, the steps, deliverables and acceptance checks. No game change.

## Bill Components audit (2026-11-03, Cameron)

Phase 1 of the component revision plan. All 180 bill parts were checked: phrase, tags, loser, gains, hearing committee and exclusions. The full table is in `design/review/COMPONENT_AUDIT_2026-11-03.md`.

| What | Change |
|---|---|
| Losers | Each one rated Good (44), Fair (50) or Poor (86). Every Poor loser was replaced, 114 in all. No organization now loses more than 21 parts (12%); before, Chamber of Commerce lost 24 and Taxpayers' Alliance 23. Party bodies now lose only on party matters, 3 parts instead of 21. |
| Gains | 26 parts also gain a natural second organization by +1. |
| Hearing committees | 25 parts moved out of Government Administration (72 down to 47). They went to National Assembly, Finance, Construction, Ethics and Prosecution, Environment, and Cabinet (ST18, which now hears 4 parts). |
| Excludes | 8 new pairs for contradictions and repeats, entered on both rows. |
| Tags | CB254 no longer counts public loans as Economic Liberalization. |
| Effect | The Chamber of Commerce lobbyist's share of trades fell from about 34% to 25%. Vote results in `bill_audit.gd` are unchanged. |

## Member visit and lobbyist trade content, phase 3 (2026-11-03, Cameron)

Phase 3 of the component revision plan. Details: `design/review/VISIT_CONTENT_REVIEW_2026-11-03.md`, section "Phase 3 content pass".

| What | Change |
|---|---|
| Member questions | 24 to 30. MV07 and MV19 rewritten. MV24 moved from Party to Trust. Every Reply Kind now has at least two questions. |
| Trade questions | 12 to 20, in aggrieved, bargaining and resigned registers. None uses the Party kind, because a lobbyist has no party. |
| Answers | Three per Reply Kind and style, up from two (MA157 to MA216). Voters and Deal lines now suit a lobbyist as well as a member. Three clock words removed. |
| Fit | Ten new samples (`design/bench/visit_review_samples_phase3_2026-11-03.md`): member visits Good 8 of 10, lobbyist trades Good 8 of 10. |
| Proposed only | New reaction lines, and organization flavor for the ten lobbyist organizations; the flavor lines need a new column. |

## Component system code changes, phase 4 (2026-11-03, Cameron)

Phase 4 of the component revision plan; details and audit output in `design/proposals/component_code_plan_2026-11-03.md` ("Built").

| What | Change |
|---|---|
| Readiness before committing | The Request and Draft panels show "Still needed: ..." for the parties a sway would have to move. |
| Hearing committee | The Draft panel names the hearing committee chosen by the first part. |
| Best case | The "not winnable" refusal says it is checked in the best case. |
| Member visits | A hearing-committee member half the time (Balance: MP Visit: Committee Member Percent, 50); parties weighted by open seats. |
| Lobbyists | Among equally hurt organizations, the least-met lobbyist speaks. |
| Bots | Draft looks, refusals by reason, visits and trades in drafts; report section 12b. |
| Not built (Cameron's call) | No refund on a lapsed draft; no standing floor; no Funds cap hint. |

## Custom bill validation, phase 5 (2026-11-03, Cameron)

Phase 5 of the component revision plan, a report only: `design/review/CUSTOM_BILL_VALIDATION_2026-11-03.md`. The data is 54 bot runs (`design/bench/custom_bill_validation.jsonl`), the vote audit and three draft probes.

| Measure | Before | After |
|---|---|---|
| Bot drafts passed | 4 of 78 | 37 of 233 |
| Prepared player's drafts passed | 8 or 9 of 14 | 27 of 42 |
| Bot drafts lapsed at the hearing | most failures | 25 of 233 |

The vote is now the wall: bots never meet the influence gates. Drafting pays in Party support (+11) and standing (+41 summed) but costs Funds. Three decisions are listed for Cameron.

## Component questions written from each part, phase 2 (2026-11-03, Cameron)

Phase 2 of the component revision plan, limited to the questions (Cameron's call; the cues stay templated).

| Measure | Before | After |
|---|---|---|
| Component questions | 1,440 | 1,440 (same IDs, grades and themes) |
| Distinct question wordings | 572 | 1,440 |
| Wordings used more than twice | 32 (five used on 150 to 180 parts each) | 0 |
| Questions whose Reply Kind did not match what they asked | 738 | 0 |

The 900 templated rows (five per part) were rewritten in 15 batches so each asks about its own policy, covering the principle, the voters, the impact on an ordinary person, oversight and a smaller alternative. Measured but not rewritten: player and opponent component cues (about 80 and 70 wordings across 5,400 lines each) and transition lines (56 wordings across 900). All of it is draft for Cameron.

## Lobbyist Lines: each lobbyist speaks in their organization's voice (2026-11-03, Cameron)

A new workbook tab, **Lobbyist Lines** (`data/lobbyist_lines.json`): Line ID, Organization ID, Kind and Line (EN). It has 20 draft rows, a Protect line and a Deal line for each of the ten organizations with a lobbyist.

| Kind | When it is said |
|---|---|
| Protect | When the lobbyist names the part they want dropped (the pick screen) |
| Deal | When the player chooses what to ask for in return (the package screen) |

Lines appear under the screen's question, quoted and attributed to the lobbyist (Text row `trade.flavor`; `TradeScreen._with_flavor`, `LobbyistTrade.flavor_line`); one line of each kind is drawn per trade. They were first put on the spoken banner, but the banner covered the buttons and blocked the trade, so they moved into the question text. If an organization has several rows of one kind, one is picked at random; if it has none, the lobbyist says nothing extra. The exporter checks the Organization ID, the Kind and the 20-word limit. Tests: `test_lobbyist_trade.gd` (+2) and `trade_test` (the Protect line is spoken).

## Quality control audit (2026-11-03, Cameron)

A full code and asset audit: `design/review/QC_AUDIT_2026-11-03.md`. Fixed: crisis-alert Text keys are written out and tested (`test_trigger_alert_text.gd`); a test that had stopped asserting; the art checklist now counts bare `{ID}.png` staff portraits (Staff 105 of 105); the Assets tab's Drawn column (88 rows); one placeholder list. Seven items are left for Cameron, including PC03's name in the Assets tab and the minimum art sizes.

## The bot plays discard cards; a discard card trial (2026-11-03, Cameron)

- **Bot.** `tools/playtest_optimal.gd` (`_best_play`, `_best_combo`, `_score_card`) now plays cards that make you discard: it plans the rest of the turn with the energy left and throws away cards it would not have played, then the weakest. Before, it never played one, so no balance figure covered C55 to C70.
- **Trial.** `PLAYTEST_CARD_TRIAL=N` swaps each card (`PLAYTEST_CARD_TRIAL_CARDS`) into a fixed deck (`PLAYTEST_CARD_TRIAL_BASE`) for its weakest card and fights eight rooms N times with the same seeds. Results and options in `design/review/DISCARD_CARD_TRIAL_2026-11-03.md`: C69, C70 and C67 add 17 to 19 points of win rate, more than any ordinary card tested. No card was changed; Cameron chose to leave them as they are (rare unlocks meant to feel strong).
- **Exporter.** The "has no Stage listed" warning skips the four protagonists' own opponent rows (OP06, OP22, OP35, OP40), which are unseated on purpose.

## Office Hours choices that promise something now cost something (2026-11-03, Cameron)

From Cameron's playtest: some choices read as promises but cost nothing. Full table in `design/review/PROMISE_WORDING_2026-11-03.md`.

| What | Change |
|---|---|
| Pledges and follow-ups | 102 visitor choices ("I'll push for ...", "I will ask the culture office", "Yes" to "Will you back ...?") now make a promise of 1 hour within 48 game hours (2 for an evening event), each with its own Promise Kept Text. |
| On the spot | VQ220 A "Yes, here is my share." pays 20,000円; VQ84 D "First round's mine" takes 1 hour. |
| Reworded | 51 choices that only stated a disposition ("I vote on each bill on its merits", the eleven bill dilemmas' "Yes. I support it, and here is why.") no longer promise anything; 4 replies adjusted. |
| Events (second pass) | All 198 event choices read with their results. EV36 B and EV54 C now make a promise (1 hour within 12 and 24 hours); six choices worded as a later action now happen on the spot or state a position (EV17 A, EV25 C, EV26 A, EV40 C, EV47 C, EV58 C); EV37 A and EV39 C results and EV18 B's kept line no longer imply an unpaid promise or the wrong time. Hosted events needed nothing. |

## Hosted events: a reply that promises nothing (2026-11-04, Cameron)

- **What changed.** The last step of the Walking Tour (HE01) and the Dinner (HE02) now has a ninth option, TC9 and DC9 "Promise only to keep listening". It has no tags, so no guest reacts, and no commitment, so nothing is owed. Before this, every step-3 option was a promise of an hour.
- **Also fixed.** DC1's kept line no longer says "local" business.
- **Report.** `design/review/PROMISE_WORDING_2026-11-03.md`, section "Hosted event pass".

## In-universe content review (2026-11-04, Cameron)

- **What was checked.** Every player-facing string, for offices, the legislature, places, foreign powers, history and election rules, against the canon titles, parties and bills. Report: `design/review/CANON_REVIEW_2026-11-04.md`.
- **Fixed (162 cells, workbook only).**
  - "the president's new building" now reads "the university president's new building".
  - "Party Leader Hideriai" now reads "Country Initiative Leader Hideriai".
  - ST18's Japanese accent: 内閣員会 is now 内閣委員会.
  - VQ50 and VI25 now name the party Secretary-General.
  - 156 nationwide "Hokkaido" phrases from the bill parts (ports, foreign banks, jobs, firms, graduates) now say "Yezo".
- **Kept, by Cameron's decision.** The six Japanese-only ticker lines, and both "Parliament" and "National Assembly".
- **Follow-up.** VQ50's reply to choice B ("my district needs more attention") was about a bigger office. It now reads "Your district? Every member says that. Earn the attention first."

## Press conference: the reporters' moves are shown (2026-11-04, Cameron)

- **The problem.** Each turn a reporter attacks, gains or guards on a pattern like any opponent, and attacks take press tone. The screen showed none of it: the reporter's row left its move line blank on purpose (written when reporters had no moves), and after the turn their spoken cue appeared with an empty name tag and no word of what it did.
- **Before the turn.** The reporter's row shows their move, "Attacking · −2 to −4", "Gaining · +1 to +3" or "Guarding · 2 to 4" (`OpponentPresenter.show_state()`). A card that reveals the next move (C12 Head Count) now works here too.
- **After the turn.** The banner speaks under the name of the reporter who asked that turn's question, with what the move did underneath, for example "Aoba Shindou: 4 press tone taken from you." (`BattleScreen._on_end_turn()`). Elsewhere a written cue still replaces the narration; in a press conference both show, since a reporter's line never says what it did.
- **Rules unchanged.** A reporter's gain and guard still do nothing to a single tone bar, and the banner says so ("... pressed the case and won nobody over.", "developed 3 guard").
- **Test.** New click test `press_test` plays three real turns. It fails without the fix: blank row, no named move.

## Journalists only attack, for 1-2 (2026-11-04, Cameron)

- **Change.** The eight journalists (OP110-OP117) now have one move, an attack of 1-2, every turn. Their Gain and Block range cells in the Opponents tab are blank, which means "never does this". Before, attacks ranged from 1-3 up to 4-7, and each journalist also gained and guarded. In a press conference those two moves did nothing.
- **Where it applies.** Everywhere the journalists appear (Cameron's choice): press conferences, Media Ambush (ST19) and the bill-specific press and ambush rooms. Nothing else changed, because no other opponent has the Journalist role.
- **Balance check.** In the bot's stage trial (a fully equipped player, 2 x 60 fights) ST04 won 100% before and after; ST19 went from 98% to 100%. That bot is too strong to show the difference; newer players will feel it most.

## The stage end screen no longer explains gaffes and awareness (2026-11-04, Cameron)

- **Removed.** The line "N gaffes left at the end count against your name. Every X cost 1 National awareness; every Y cost 1 District." under a Combat stage's result (`OutcomePresenter._body_for()`), and its Text row `awareness.gaffe_line`.
- **Unchanged.** Leftover gaffes still cost awareness (`GameState.apply_awareness_gaffes()`), at the same Balance rates.

## Law, neglect and staff-audience wording; staff audience rewards become organizations (2026-11-04, Cameron)

| # | Question | Finding | Change |
|---|---|---|---|
| 1 | Public Broadcasting Act: an Aye vote, yet "Reactions to Your Vote" showed National Media -1 | Not a penalty for the vote. The -1 is the bill's own failed-outcome effect (Law Effects LW71), which applies however the player voted. The heading was wrong. | The heading now reads "Because the bill passed:" or "Because the bill failed:" (new Text rows `record.law_now_passed` / `record.law_now_failed`, replacing `record.law_now`). |
| 2 | "Going unvisited this level" | Neglect runs at the end of each **week**, not each level, for any organization whose standing did not move at all that week (from any cause). It drifts `neglect_decay` (1) × Week Decay Multiplier (2.5, rounded to 3) toward its starting standing. | `record.cause_neglect` now reads "not engaged this week" (Cameron's wording, same day). |
| 3 | A staff bonus to Bureaucrats | Audience-group (SGxx) rewards moved a saved `segment_favorability` number that nothing in the game read: no stage, screen or Election Strength. | The five staff with audience rewards now name an organization instead (Staff tab, drafts). |

Staff swaps (point values unchanged; where the organization was already in the same reward, the two merge):

| Staff | Was | Now |
|---|---|---|
| SF04 Policy Research Assistant | Bureaucrats | BO16 Innovation Society |
| SF11 Media Spokesperson | Press | BO08 National Media (+4 from rank 1) |
| SF13 Media Spokesperson | Party Members | BO31 Party Activists (+4 at rank 2) |
| SF18 District Representative | Constituents | BO18 Constituency Voters |
| SF21 District Representative | Boosters | BO03 Local Kōenkai |

**Tests.** Two tests had used SF04's audience reward as their real-data example. They now use a reward of their own, since the rule still handles one. New `test_no_real_staff_reward_names_an_audience` fails if an audience target comes back.

## Stance, vote and outcome rewards shown together (2026-11-04, Cameron)

**The question.** On the Public Broadcasting Act (LV66), a player who leaned Support and voted Aye saw only a −1 for National Media in Your Record, which read like a penalty. A probe of the same run showed the rewards do arrive: National Media 10 → 12 (one stage won) → 14 (Aye vote) → 13 (the bill failed). Each of LV66's three Combat stages is worth +2, and the Aye vote +2. Failing costs every supporter 1, however they voted. The screens just never showed these together.

| Screen | Before | Now |
|---|---|---|
| Stance choice (Level Intro) | Who is with you and against you, no numbers | Adds "Each stage you win: +2 with your side, −2 with the other. Your vote: +2 with your side. Changing your vote costs 5 standing." (new Text row `level_intro.stakes`, numbers from Balance: Stance Win Drift, Stance Vote Delta, Stance Flip Abandoned Penalty) |
| Vote result | The vote's chips, unlabeled. The outcome's own effects were applied but not shown. | Two headed rows: "Your vote:" and "Because the bill passed/failed:" (`FloorVoteScreen._show_outcome_chips()`) |
| Your Record law panel | The outcome's effects only | "Your vote:" chips first, then the outcome's. The statute-book entry now keeps a `vote_effects` field, so only votes cast from now on show it. |

New `StatuteBook.effect_chips()` builds the outcome chips for both screens. New Text row `record.law_your_vote` ("Your vote:"). Tests: `test_effect_chips_lists_each_organization_move_for_the_outcome`, `test_the_statute_entry_remembers_what_the_vote_moved`. All three screens were checked on a real run with screenshots.

## Bill content review: grammar, coherence and honesty (2026-11-04, Cameron)

About 1,300 workbook cells were rewritten across Player Cues, Opponent Cues, Stage Questions, Transition Dialogue, Level Intro Thoughts and Vote Influence Cues, plus the bill facets. The causes were all at the template level: a cost slot used for people, non-people "gain" groups, "who/what" clauses after "for", verbs right after slots that can be singular or plural, three alternatives containing "instead", and a few garbled frames. Six bills' opposition now speaks for a principled constituency rather than only insiders (Cameron's choices, two of them weighted between two phrases). The facets README records the rules. Report: `design/review/BILL_CONTENT_REVIEW_2026-11-04.md`.

## Levels explain themselves: purpose line, bill card, Read the Bill (2026-11-04, Cameron)

Before this, the stance choice came with no description of the bill. The Levels tab's Description only repeated the level name, and the 51 levels without a bill had no purpose text at all. All three designs are built, as Cameron chose:

| Piece | What the player sees | Data |
|---|---|---|
| **Purpose line** | The first line on every level's intro screen: what the level is for. Spoken by the staff member in the level's Purpose Speaker role, else the first hired staff member, else the player's own thought. Every level now opens on the intro screen. | New Levels columns **Level Purpose** and **Purpose Speaker**, drafted for all 101 levels (bill levels from a template naming who is for it and who is wary; the others hand-written) |
| **Bill card** | Above the lean buttons: the bill's name and description, then the sponsor and party line as before, then "For it / Against it" organization chips (replaced by the stance chips once a lean is picked) | Existing Bill Description |
| **Read the Bill** | A button that opens a page: what it does, who gains, who pays, the case for, the case against, the main risk, the middle ground, and where each party stands | New Floor Vote Bills columns **Who Gains, Who Pays, Case For, Case Against, Main Risk, Middle Ground**, filled from the reviewed bill phrases. Case For is new writing for all 50 bills. A blank cell skips its section. |

Code: `scripts/rules/LevelPurpose.gd` and `scripts/rules/BillDossier.gd` (pure), `LevelIntroScreen` (card, button, dossier, purpose first), and `OfficeScreen` (a level with a purpose opens the intro). There are 14 new Text rows (`level_intro.read_bill`, `level_intro.for_it` / `against_it`, `dossier.*`) and header notes on the 8 new columns.

Tests: `test_level_purpose.gd` (5, including "every level has a purpose"), `test_bill_dossier.gd` (3, including "every bill has a full dossier"). `level_intro_test` now checks that the purpose speaks first and that the card and dossier open on LV66. `loop_test` and `inventory_test` step through the intro screen. All text is a draft for Cameron.

## Characters never mention levels or stages (2026-11-04, Cameron)

- The 50 bill-level purpose lines said "...comes to a floor vote at the end of this level." They now say "...is heading for a floor vote in the National Assembly."
- A scan of every spoken line (cues, transitions, thoughts, intro lines, visitor and vote cues, lobbyist lines, purposes) found no other game-mechanic use. Ordinary English stays: "at this stage" as a hedge, a festival's stage, a level voice.
- New `test_spoken_no_game_terms.gd` fails on "this/next/each/every level or stage" in any spoken line. The rule is also in `design/CONTENT_GUIDE.md`.

## Opponents argue their own party's side of a bill (2026-11-04, Cameron)

Before this, bill lines were picked by speaking style only, so an MP or a party leader could profess the opposite of their party's position. Every bill and bill-part opponent line now has a Side (new Opponent Cues columns Cue 1-5 Side, drafted by sentence frame). `MemberStance.gd` decides who may say which side:

- **Leaders** speak for their party, and also say their party's Floor Vote line for the bill.
- **Members** speak their party's side. When the party is Neutral, or 30%+ of its seats abstain (Balance "Member Stance: Split Party Abstain Percent"), each member takes a personal side rolled from the party's Aye/Nay/Abstain split, fixed per member and bill.
- **People with no party** follow their organization's side.

`DataDB.get_bill_opponent_cue_lines()` filters by side. The exporter rejects a bad Side value. `test_member_stance.gd` has 7 tests, including a real-data audit of every bill room. Report: `design/review/MEMBER_STANCE_REVIEW_2026-11-04.md`.

## Opponent lines: no repeats, every side, demanding allies (2026-11-04, Cameron)

Cameron asked for enough opponent bill lines that 30 opponent turns go by
without a repeat, covering every side and every speaking style, and that an
opponent who supports a bill can argue for it against a player who opposes it.
The plan is `design/proposals/opponent_cue_expansion_plan_2026-11-04.md`.

| Change | What it does |
|---|---|
| No-repeat picker | `OpponentCues.pick_unused()` remembers the lines a level has heard (`GameState.opponent_lines_said`, cleared when a level begins) and picks an unused one first; once a pool is used up, the line said longest ago comes back. |
| The player's own side counts | `MemberStance.sides()` takes the player's lean. An opponent on the other side says Neutral lines plus their own side's (For or Against): a supporter argues for the bill against a player who opposes it, and the reverse. An opponent on the player's own side says Neutral lines plus **Ally** lines instead. Before this, 368 Against lines ("You would ask us to...") could reach a player who also opposed the bill. |
| Ally lines | A new Side value. An Opponent Cues row with Ally lines and no Bill ID is shared by every bill and bill part (`DataDB._ally_opponent_cues`), and never joins the general pools. 84 lines, 24 rows. |
| Coverage tool | `tools/cue_coverage.py` simulates 30-turn stretches of every bill level and of drafted and sponsored bills, with the player leaning either way, and lists short pools. `tools/verify.sh` runs it as a warning (a random simulation can shift by a line after an unrelated edit). |
| New lines | 1,082 lines in 698 new Opponent Cues rows, filled from 145 frames (138 for written bills, 7 for bill parts) into only the short pools: written bills to 85% of stretches, bill parts to 75% (Cameron: about 1,000 lines, only short pools). All drafts; the frames are listed for review in `design/review/opponent_line_frames_2026-11-04.md`. |
| Facets | BI30's and BI36's `local` phrases were clauses ("who votes in...", "which firms..."); now noun phrases, as the facets README requires. Older Player Cues built from BI30's old phrase still read "the right thing for who votes in your town's mayoral race" and are not changed here. |

`test_component_content.gd` now asks for at least five attack lines per part and style (new For lines make some six or seven). Bill parts carry attack lines only, as before; their gain and block moves
still use the general pools. Tests: `test_opponent_cues.gd` (no repeats, the
oldest line comes back, a new level forgets, shared Ally lines reach only a
same-side speaker), `test_member_stance.gd` (the player's side decides argued
or Ally lines; the real-data audit now checks every player lean). The
generator is archived in `tools/workbook/archive/b7/`.

## Promise deadlines pause during a level; a level must end within the work week (2026-11-04, Cameron)

| Change | What it does |
|---|---|
| Promises pause | The Office, where promises are kept, cannot be reached mid-level, so promise deadlines no longer run while a level is played. `GameState.level_clock_started` (saved) marks the level's start; `_break_overdue_promises()` waits while it is set. When the level ends or is abandoned, `Promises.resume_after_level()` moves each due time on by the hours the level took (from the level's start, or from when the promise was made if it was made during the level, e.g. in Office Hours), then any still overdue break. Each promise now records `made_at`. |
| Work-week rule | `WeekCalendar.level_refusal()`: on a weekday a level must end within the hours left in the work week ("Too long for the hours left"); before this the extra hours spilled away. The weekend rule (flagged levels that fit) is unchanged. Sponsored and drafted bill levels, which had no calendar check, now get the same work-week check (`GameState.work_week_level_refusal()`); the Office shows the reason. |

No written level is longer than a week (the longest is LV19, 35 hours), so none
is blocked outright; the rule decides the latest day each can start (at the
start of the day: Monday 40 hours left, Tuesday 32, Wednesday 24, Thursday 16,
Friday 8):

| Latest start | Levels |
|---|---|
| Monday only | 3: LV19 (35 h), LV24 (34), LV30 (33) |
| Up to Tuesday | 5: LV25 (32), LV23 (31), LV18 (31), LV10 (27), LV29 (25) |
| Up to Wednesday | 23 (17-24 h) |
| Up to Thursday | 46 (9-16 h) |
| Any weekday | 24 (8 h or less) |

Still able to run past Friday: hours added once a level is under way (a Town
Hall or Steering Committee check-in inserted by a crisis, or a visitor choice
that costs hours). Those hours spill away as before. Tests:
`test_week_calendar.gd`, `test_promises.gd`, `test_patron_level.gd`.

## Legislative Work: carried bills move into their law pop-ups (2026-11-05, Cameron)

| Change | What it does |
|---|---|
| Rename | Your Record's "Statute book" heading is now **Legislative Work** (Text row `office.record_statute_heading`). |
| Carried bills | The separate "Bills you carried" section is gone. A bill an organization asked the player to carry is already one of the Legislative Work buttons (a drafted or sponsored bill is filed there when voted on), so tapping it now shows, under PASSED or FAILED, "You carried this bill for {organization}." and that organization's own comment on how it went ("The bill passed. {organization} will not forget who carried it."). Bills that were not carried show neither line. New Text row `record.law_carried`; the four `record.carried_*` rows nothing asks for any more were removed. |

Checked on a real screen with one carried and one ordinary bill: the heading reads
Legislative Work, the old section is absent, and only the carried bill's pop-up
carries the two lines. The button text itself is unchanged.

## An extra member visit on drafted bills; "Convince <member>" (2026-11-05, Cameron)

| Change | What it does |
|---|---|
| Draft toggle | The Draft a Bill screen has a button, "Add a second member visit (2 Hours, 50 XP)". Tap again to remove it. It is greyed out, with a reason ("No member left to win over for this bill."), when every party is already fully on the player's side of the vote. Drafts only; sponsored bills do not offer it. |
| Where it sits | One more Member Visit and Win Over a Member pair, directly before the vote (after the lobbyist trade). It is added on top of whatever the template already gives, so a Flagship draft (three parts, always a visit) gets two, and a Favor draft (two parts, a visit half the time) gets one or two. |
| Who | A different party from the first visit's when another has a seat left to win, else another member of the same party; never the same member twice. Same questions, rapport and fight as the first visit. Winning each fight wins 1 seat. Declining one visit keeps the other. |
| Cost | 50 XP on top of the draft's 350 (`Draft Bill: Extra Visit XP Cost`, Balance), paid only if the level really gets its second visit. The visit and the fight are **1 hour each**, so 2 hours: the Stages tab's Time Units for ST260 and ST261 were 2 each and are now 1 each. That also shortens every existing member-visit level (sponsored and drafted) by 2 hours. The work-week rule applies, so a draft that would not fit this week is refused with nothing paid. |
| Fight title | The Win Over a Member fight (ST261) is titled "Convince <member's name>" (`stage.convince_member`). The Stages tab's own name is now "Convince Your Colleague", the fallback shown when no member is known. |
| How it is built | A level holds `visit` and `visit_2`; each visit stage records `visit_index` (1 or 2, by order in the level), and `GameState.current_visit()` and the start bonus read the one in progress. Old saves load unchanged. `DraftBill.row_for()` records `extra_visit`. Also fixed: `GameState.level_hours()` did not recognise a sponsored or drafted bill's vote slot as the Floor Vote room (it only matched "BI..") and fell back to the default of one hour, which happened to be the same number. |

Checked with real clicks: the toggle flips, Draft charges 400 XP, and the level ends trade, extra visit, fight, vote. Tests: `test_extra_visit.gd` (12).

## Bigger character portraits in rooms and visits (2026-11-05, Cameron)

Playtest on a phone: the two portraits in a battle were small, with a lot of
background above them and unused space below the status row.

| Screen | Before | Now |
|---|---|---|
| Battle (every combat room) | Portraits filled the lower 70% of the art box; the art zone took 3/4 of the free height | Portraits fill the whole art box (anchor top 0.30 to 0.0), and the art zone takes 8/9 of the free height (stretch ratio 3 to 8). On a 1080 x 2340 screen: portraits 471 to 837 px tall (about 1.8 times as big); the spare gap above the hand shrank from 295 to about 130 px. |
| Office Hours, Member Visit, Lobbyist Trade | Portrait box 220 x 320 beside the visitor's name, with half the screen empty below | 420 x 760 |
| Level Intro and stance screen | Staff portrait already fills the spare height; the stance row is tight | Unchanged (tried bigger lean-row portraits; the Let's go button moved down, so it was reverted) |
| Stage Transition, Office | Already large (a 1480 px art box; a 525 px Office portrait) | Unchanged |
| Floor Vote party cards | Small by design (six at once) | Unchanged |

Only scene sizes changed (`BattleScreen.tscn`, `VisitorScreen.tscn`, `VisitScreen.tscn`,
`TradeScreen.tscn`); no code. Checked with before and after screenshots of each
screen with real art. A portrait still keeps its own proportions, so a wide pose
is limited by the width of its half of the screen.

Side effect found by the click tests: with the portrait taller, the choices on the
Office Hours, Member Visit and Lobbyist Trade screens moved down into the middle
band where a character's reply is shown. The previous reply's band stayed up after
Continue and sat over the next question's choices, swallowing taps. Pressing
Continue now takes the band down on all three screens.

## The hand's scroll bar moves above the cards, in gold (2026-11-05, Cameron)

| Change | What it does |
|---|---|
| Position | The bar that scrolls the hand sideways now sits directly above the cards, not underneath them (under the thumb that holds them). With a discard pick in progress, the Confirm / Cancel bar sits above it. |
| Colour | The game's standard gold (the same as the cue banner's edge, `CueBanner.EDGE_COLOUR`): a gold grabber, a little brighter while held, on a faint gold track, 34 px high. Only this bar is gold; other lists keep the theme's white scroll bars. |
| How | A new `HandScrollBar` (one small script) mirrors the hand's own scroll bar, which is switched off. Dragging it scrolls the hand; dragging the cards moves it. When the whole hand fits on screen the bar fades out but keeps its space, so the cards do not jump up and down as the hand grows. |

Checked on a real screen with a hand wider than the screen (bar and hand follow each
other both ways) and with `test_hand_scroll_bar.gd` (3 tests).

## Score bars take the cue band's slant and gold edges (2026-11-05, Cameron)

| Change | What it does |
|---|---|
| Slanted sides | The support bar (a battle's win bar), the Floor Vote result bar (Aye / Abstain / Nay) and the three party bars under it lean at the cue band's own angle: the top edge sits 0.18 of the bar's height to the right of the bottom edge. Every division inside a bar, the threshold line and the "votes needed" mark lean the same way. |
| Gold edges | A thin gold border along the top and bottom of each bar (4 px on the support bar, 3 px on the other two; the band's is 8 px on a taller box), in the band's gold (`CueBanner.EDGE_COLOUR`). None down the sides, as on the band. |
| How | A new `SlantBar` helper draws all three, so they always match each other. `CueBanner` now takes its slant from `SlantBar.SLANT`, so changing it moves the band and the bars together. |

Checked on a real screen (a battle, and a Floor Vote result) and with
`test_slant_bar.gd` (5 tests of the geometry). The bars have the same height as
before, so the slant is subtle (about 10 px across the support bar), the same angle
as the band rather than the same width of lean.

## Documentation review: new references, a slim brief, September and October summarized (2026-11-06, Cameron)

| What | Change |
|---|---|
| New: `design/GAME_SYSTEMS.md` | The mechanics, written against the code and data: names, the player's journey, time (calendar and hidden clock), every resource and standing with how it grows and declines, where the player chooses, growth and decline in one place (stage, level, week end, crisis triggers, decay, dues), the shape of a fight, bills and votes, **every `GameState` variable** (saved or not), and where the numbers live |
| New: `design/INFORMATION_STANDARDS.md` | How the player must be told things: what is shown before and after each kind of choice, the fixed terms, who may say what, honest choices, layout and touch, and that wording and numbers are data |
| New: `design/ARCHITECTURE.md` | How the code is organised, taken from the old `CLAUDE.md` "seams" and working notes and checked against the code |
| `CLAUDE.md` | From 82 KB to about 19 KB: the brief, constraints, canon, data contract (every data file grouped), open switches, status, information-standards summary, working agreement. The mechanics, the code notes and the 290-entry change index moved or were removed; the old section numbers still resolve (7, 8 and 13 are short pointers) because many code comments cite them. The previous version is at commit `05b615e` |
| `design/CHANGELOG.md` | The September and October entries (about 2,880 lines, 390 KB) were summarized into one section and erased, as Cameron asked; the November entries (since 2026-11-01) are unchanged. Old text: `git show 05b615e:design/CHANGELOG.md` |
| Updated | `GAME_DESIGN.md` (November's changes, dues share, counts), `CONTENT_GUIDE.md` (counts, next free IDs, the dues share, Level Purpose, the dossier columns, the Opponent Cues Side columns), `EDITING_TEXT.md` (stale "ships empty" notes, bill range, spelling), `NEW_CHAT_STARTUP.md` (rewritten for today), `README.md` |
| Stale facts corrected | Party dues take **15%** of the week's Funds, not 30% (the Balance row; a comment and two documents said 30%); standing decay runs **once a week**, not at the end of every level; the game has **32 organizations**, not ten; XP is spent on much more than a "checkpoint"; shop item IDs had been renumbered, so comments citing SH13 to SH19, SH25 and SH26 were rewritten to the current items (the Fund Limit petition is SH13, the Staff Training Consultancy SH12, card training SH09 to SH11); the comments saying saving was not built were removed; `stage_types.json` no longer exists |
| Code comments only | `GameState.gd`, `DataDB.gd`, `OfficeScreen.gd`, `OutcomePresenter.gd`, `InventoryPanel.gd`, `Ledger.gd`, `Items.gd`, `RewardTargets.gd`, `PartyDues.gd`, `BattleEngine.gd`; and `tools/build_visitor_scene.gd` now builds the 420 × 760 portrait the scene has (one number) |
| Noted for Cameron, not changed | `design/CLEANUP_CANDIDATES.md` lists historical working papers (nothing deleted) and four findings: `segment_favorability` is stored but read by nothing; the Sanban low/high "consequence" cells are text only; a switched-off second decay path; an unused level-purchase function |

## Mechanic Coherence and Clarity Test: expert pass and test kit (2026-11-06, Cameron)

**What:** Cameron supplied a research protocol (MC²T) for judging whether a mobile deckbuilder's mechanics are clear and coherent to players. I ran every part that needs no participants and prepared the rest. No game content, layout or rules were changed.

| Piece | Result |
|---|---|
| Touch-target audit (`tools/ui_target_audit*`) | Walks 21 real screens, measures 405 controls: 93% are under the iOS 44 pt minimum; the standard button is about 34 dp |
| Keyword audit (`tools/mc2t_lexicon.py`) | No forbidden terms on screen; found "Boosters" naming both the backing shop button and an audience group, several words for standing, two discard phrasings |
| Expert pass and scores | `design/review/MC2T_REPORT_2026-11-06.md`: provisional composite about 3.2; fails two mobile gates (touch targets, nothing saved mid-stage) pending real-phone tests |
| Test kit (`tools/mc2t_kit.py`) | 12 predict-then-reveal items with answers computed from the game's own card rule, freeze probes, term definitions, recording sheet |
| Protocol kept at | `design/reference/MC2T_PROTOCOL.md` |

**Decisions waiting for Cameron:** taller buttons, a per-turn stage save, renaming the "Boosters" button to "Backings", and which opacities to declare intended (report sections 3 and 4).

**Checked:** the tools run; `tools/verify.sh` passes.

## MC²T follow-up: 144 px buttons, a save at each defeated opponent, wording (2026-11-06, Cameron)

| Change | What it does |
|---|---|
| Buttons 144 px | New Balance row `Touch: Minimum Button Height`. `Layout` raises every button to it a moment after it appears; picture-only buttons (organization chips) become square. Card faces, invisible click overlays and the gold hand scroll bar are exempt |
| Save when an opponent is defeated | In a stage with several opponents (committees, floor debate, Town Hall) the run is saved when one is defeated, with where to resume: the next opponent, plus what carries over in that stage type (gaffes, hand, guard, clock) and the items the stage began with. Closing the app and returning picks the stage up at the next opponent. A stage with one opponent still returns to the start of that stage. The save point is cleared when the stage ends |
| Wording | The Office button into the backing shop reads "Backers"; "Their goodwill" and "approval among" become "standing"; card text "Discard 1 other card (to play)" becomes "Discard N card(s)" |
| MC²T report | Opacity declaration approved; decisions recorded (`design/review/MC2T_REPORT_2026-11-06.md` §8) |

Checked: 7 new tests in `tests/test_stage_checkpoint.gd`; `tools/verify.sh`.

## Buttons back to their earlier sizes (2026-11-06, Cameron)

Cameron found the 144 px buttons too large. The Layout rule and the Balance row `Touch: Minimum Button Height` are removed; every button is the size it was before. The MC²T touch-target finding (most buttons under 44 pt) is still open, to be revisited at a size Cameron picks. The save at each defeated opponent and the wording changes stay.

## Five organization chips stay full size (2026-11-06, Cameron)

On the stage screen the "who is listening" strip switched to two rows as soon as there were five organizations, which shrank every icon to about half size even though five fit side by side. It now uses one row whenever the icons fit across the screen at full height, and wraps to two only when they really cannot. Test: `tests/test_listening_strip_size.gd`.

## The battle picture ends above the hand's scroll bar (2026-11-06, Cameron)

The stage picture used to stop at a fixed three-quarters of the screen, which left the gold hand scroll bar sitting over it. The picture (and its darkening layer) now ends exactly where the scroll bar begins, and the plain panel starts there. The picture still pans vertically, so all of it can be seen.

## A two-second hold on a stage's Continue button (2026-11-06, Cameron)

When a stage's opening scene (the Stage Transition) first appears, its Continue button stays inactive for 2 seconds so the scene is seen before it can be tapped past. The delay is a Balance row, `Stage: Continue Delay Seconds` (0 turns it off). Tests and bots skip it with the `COP_NO_CONTINUE_DELAY` setting that `tools/verify.sh` sets; the stage-transition click test turns it back on to prove it holds, then releases. Other Continue buttons (Level Intro, visits, events) are unchanged: tell me if they should wait too.

## Levels on cooldown leave the level list (2026-11-06, Cameron)

A level that is still cooling down after being played no longer shows as a greyed-out "wait" row in Choose a Level; it is taken off the list and comes back when its cooldown is over. Locked levels (not yet bought with XP) and levels the calendar refuses still show with their reason. Only applies while `level_gating_enabled` is on (it is). Checked with a throwaway script: clearing LV01 dropped the list from 75 buttons to 74.

## Cameron's workbook update: bill votes, party positions, influence thresholds (2026-11-07)

Cameron uploaded a new workbook and new protagonist art (PC01, PC02, PC03 expressions). Reviewed and re-exported; nothing in the code had to change.

| What changed in the workbook | Effect |
|---|---|
| Seat splits for 20 bills (BI02-10, 12-14, 17-22, 26, 29) | Fewer bills pass at baseline: 14 now do (was 27). 13 of those pass even if you vote against (was 27). BI02 now sits exactly on the 51 line, so your own seat can decide it |
| 12 party dispositions turned (for example Keizaijiyuutou Supportive to Opposed on BI04, BI10, BI14; Heritage and Frontier Opposed on BI29) | Opponents of those parties now argue the other side in those bills' rooms (derived at run time from the positions, no edit needed). 44 position cue lines were reworded by Cameron to match |
| Vote Influence Triggers: Constituency support 60 to 50 and several organization gates lowered by 5 to 15 | The influence swing opens sooner |
| Small wording edits: three level intro cues, one lobbyist line, ticker lines, a few transition lines | None |

Fixed: the upload carried calcChain records Excel would "repair" (`Vote Tally & Swing`); a no-change save by `wbx` dropped the chain. Checked: export "No errors", every bill's party splits still add up to each party's seats, `tools/verify.sh` passes, and the bill rubric scores the same as before (59 of 64; its two failures, D1 and D3 on law effects, were failing before this update).

For Cameron: **BI18, Five Point Independents** now reads 4 Yes / 1 No but is still "Opposed" with the cue "No one person should hold that power" (it was 2 / 3). Likely the numbers were swapped; left as is. Twelve "Neutral" positions have lopsided splits (for example BI29 Keizaijiyuutou 2 / 18 / 5); that reads as a split party, so left alone.

## 33 opponent lines for the bills whose party positions changed (2026-11-07, Cameron)

After the workbook update the new party positions moved which sides draw from which line pools, leaving 33 pools (bill, rhetorical style, move) one line short on BI02, 04, 10, 12, 13, 14, 20 and 29. One line was added to each as a new row in the Opponent Cues tab (OC3831 to OC3863): 22 Neutral, 9 For and 3 Against, written in the voice of the existing lines and built from each bill's own facts. All are Claude's draft for Cameron to rewrite. `tools/cue_coverage.py --list` now shows none of those bills short (overall shortfall 544 to 511 lines). The batch is kept in `tools/workbook/archive/b8/opponent_line_top_up.py`.

## Two empty event slots filled: EV01 and EV02 (2026-11-07, Cameron)

The Events tab had two empty rows at the top (EV01 and EV02, with six empty rows in Event Choices). They are now filled with draft events, so no new IDs were used (next free is still EV66). Both are Random, weight 5, with three choices each, one of which costs nothing.

| Event | Trigger | Content |
|---|---|---|
| EV01 Sapporo Grand Sumo Wants an Answer | Random, both days, 2 hours, Summer, festival picture | The tournament can return every year if the city and legislators stand behind it. A: pledge to fight for it yearly (promise of 2 hours within 72 for the Small Business Owners' Association; Mayors' Network and small business up, Taxpayers' Alliance down); B: welcome it once and ask for the public costs first (Taxpayers' Alliance and Neighborhood Associations up, small business down); C: send a staff member to hear both sides |
| EV02 The Temple Bell Needs a Ringer | Random, both days, 1 hour, Winter, winter festival picture | The Buddhist Temples Association asks you to ring out the old year; the bell tower roof leaks. A: take a turn at the bell; B: send a staff member with a 10,000円 donation; C: offer to speak for the roof at the next heritage debate (promise of 1 hour within 72) |

All text is Claude's draft for Cameron to rewrite; EV02 was my choice of subject. Only existing organizations are used, and "the sumo association" is left unnamed. The batch is `tools/workbook/archive/b10/fill_ev01_ev02.py`. Checked: export "No errors", `tools/verify.sh` passes.

## EV01 Sapporo Grand Sumo rewritten to Cameron's spec (2026-11-07, Cameron)

EV01 now opens with the sumo association's organizing committee lobbyist asking legislators to back an annual Sapporo Grand Sumo tournament (Japanese culture, alignment with Japan, visitors in local shops, a low-barrier sport for students). Random, both days, 1 hour for the visit, Summer.

| Choice | Cost | Pleased (+) | Annoyed (-) |
|---|---|---|---|
| A. Go on the radio to back an annual tournament | Promise 2 hours within 72 hours | Our Traditional Society, Small Business Owners' Association (+1) | Care and Welfare Council, Innovation Society (-1) |
| B. Welcome it this year and fund tickets for constituents | Promise 4 hours within 120 hours, and 100,000円 paid now | Our Traditional Society, Students United, Local Kōenkai (+2, double the usual) | Taxpayers' Alliance, Care and Welfare Council, Innovation Society (-1) |
| C. Reply that you are focused on more pressing issues | The visit's 1 hour only | Care and Welfare Council, Innovation Society (+1) | Our Traditional Society, Small Business Owners' Association (-1) |

Broken promises cost the named organizations more than a kept one pays (A: -3 each and Reputation -2; B: -4 each and Reputation -2). Two points to confirm: the game cannot yet owe Funds later, so B's 100,000円 is paid when chosen and only the hours are owed within 120 hours; and C's one hour is read as the visit itself (the event's Hours), because the export requires every event to keep a choice with no extra cost. Draft wording by Claude. Batch: `tools/workbook/archive/b10/rewrite_ev01_sumo.py`.

## Promises can owe Funds; EV01 option B uses it (2026-11-07, Cameron)

Cameron approved the plan: a choice can say `Promise Funds N within H for BOxx`. The Funds are taken when the player keeps the promise in the Promises panel (the button greys out with "Not enough Funds" while short); nothing is held back when the promise is made; one still unpaid at its deadline is broken like any other. The choice label shows it before it is picked (for example "Promise: 100,000円 within 120 hours"). A choice owing hours and Funds gives its own kept and broken terms to the first promise only, so bonuses and penalties are not doubled. Changes: the exporter's commitment grammar, `Promises.gd`, `GameState` (what, refusal, keep), one Text row (`promise.what_funds`), the CONTENT_GUIDE grammar table, and seven tests in `tests/test_promises.gd`.

EV01 option B now owes both: 4 hours and 100,000円 within 120 hours for Our Traditional Society (the earlier "paid now" reading is replaced), and its result text says the player pledges the tickets.

## Office Hours organization chips centered beside the visitor (2026-11-07, Cameron)

After an answer, the organization chips used to float at a fixed spot that sat over the visitor's name and title (a long name wrapped across them). They are now placed once the screen has laid out: centered in the space to the right of the visitor's picture and level with the middle of the picture, wrapping to more rows only if they must. Checked with a throwaway screenshot driver (since deleted).

## Office Hours screen laid out around the spoken line (2026-11-07, Cameron)

Following Cameron's sketches, third version: the visitor's picture fills the office window (760 px wide, centered), with the name box over its top left corner. The organization chips sit across the middle where the spoken-line band normally is, sized to fill the row (up to 200 px, never under 120 px). The question and the four choices sit in the plain panel below the window, and the spoken line pops up over them (`CueBanner` now has a per-screen `centre`; `CueBanner.zone()` is the shared rule). The layout is worked out from the window's anchor and the screen's margins, so it is right before the first layout pass, and it re-fits when the window changes. `VisitorScreen.tscn` is untouched, so re-running its builder does not lose the change. Checked with throwaway screenshots (deleted), including one with real visitor art.

Neutral picture fallback: already how the game works (`ArtLoader.expression_chain`: the face asked for, its fallbacks, then neutral, then a plain `ID.png`, and only then a labelled placeholder), and every visitor, opponent, staff member and protagonist with any art has a neutral or plain picture, so none shows a placeholder for a missing expression. No change made.

## Everyday casework: 26 visitor questions, 8 events, 9 follow-ups (2026-11-08, Cameron)

Small requests modelled on real Japanese and American constituency casework (potholes, crows at the garbage point, a stuck passport, a missing pension, a veteran's claim, a barking dog, a station with no elevator, a sidewalk sign, a broken harbor ice machine, phone scams, a turbine on the ridge, a valley with no signal), each spoken by an existing visitor whose role fits, plus random events and follow-ups that pay the story off later. Of Cameron's 50 ideas, 13 were already in the game (streetlight, crosswalk, sidewalk shoveling, festival road closure, wildlife, rural buses, school lunch, library hours, interns, heating bills, card fees, childcare, shop openings) and were not repeated.

| Added | IDs | Notes |
|---|---|---|
| Visitor Questions | VQ398-VQ423 | Four sincere answers each, inside the content budget; promises carry kept text; at least one answer costs nothing |
| Random events | EV66-EV73 | Elders' day certificates (Autumn), blossom litter (Spring), the car that never moves, the washed-out farm road (Summer, Autumn), old campaign boards, a supporter's grandson's wedding (weekend), the flooding ditch (Summer), lending your name to a charity run; Declines by the 1.5x rule with seven new Text rows |
| Follow-ups | EV74-EV82 | The streetlight is back on (from VQ01 A, now scheduling it), the passport arrives, the crows move a street over, the pothole is patched, the veteran's claim comes back, the empty house's owner is found, the phone company writes back, the scam calls come again, the turbine meeting |

All Claude's draft for Cameron to rewrite; only existing visitors, organizations and places are used. Batch: `tools/workbook/archive/b11/mundane_casework.py`. Checked: export "No errors", `tools/verify.sh` passes (content budget, promise text, spoken-terms and follow-up checks included).

## Cameron's visitor update: three names, new pictures (2026-11-08)

Cameron uploaded a new workbook and new visitor pictures. The only data change is three visitor names: VI03 Saki Mori is now Inra Mori, VI11 Leo Aoyama is now Lele Aoyama (with Japanese and romaji to match), and the placeholder VI24 "Party Member A" is now Hiroshi Furuya, Party Steering Committee Member. No other content refers to the old names (one historical review paper mentions "Leo"), and none of the 2026-11-08 casework uses these three visitors, so nothing else needed changing. The casework batch (VQ398-VQ423, EV66-EV82) is intact in the new workbook. As with the last upload, Excel's calculation chain on the Vote Tally & Swing tab would have triggered a "repair" message; a no-change save by `wbx` dropped it. Checked: export "No errors", `tools/verify.sh` passes.

## Real Aomori and Hokkaido places in the casework (2026-11-08, Cameron)

Cameron allowed any real town, landmark or geographic name in Aomori or Hokkaido. The casework batch now sits in real places, spread across both, and each follow-up points back to the same town: the pothole on the road into Hakodate's morning market, crows in Kotoni, garbage rules in Niseko, roof snow on Otaru's Sakaimachi Street, the Sapporo passport office, the Kushiro pension office, a Nemuro coast guard veteran, a hundredth birthday in Hirosaki, an Asahikawa night shift, Nakajima Park, a station on the Gonō Line, bicycles by Hachinohe Station, an empty house in Imabetsu, a Muroran bathhouse, a sign on Tanukikōji, the Shari harbor ice machine, a park by the Ishikari River in Takikawa, the Nibutani museum, a Neputa float in Hirosaki, temple graves in Esashi, the prefectural office in Aomori City, the Kita Ward office, scam calls in Obihiro, a fish plant in Monbetsu, a turbine near Cape Sōya and the valley road out of Yūbari. Events: Furano, Hirosaki Park, Ebetsu, Biei, Chitose, Hachinohe, Iwamizawa and Lake Ōnuma, and EV02's temple bell is now in Matsumae. Batch: `tools/workbook/archive/b12/place_names.py`. Claude's draft.

## Real places for the earlier questions and events; places kept apart from the player's district (2026-11-08, Cameron)

109 earlier Visitor Questions and 18 earlier events now name a real Aomori or Hokkaido place where they describe a concrete local situation; policy questions stay general. Each recurring visitor keeps one home town across all their questions (Hanako Okuda in Kotoni, Gen Tsukamoto in Rausu, Fumiko Sugawara in Betsukai, Ryo Kawabata in Muroran, Daigo Ishikari at Lake Akan, Hiroshi Wada in Esashi, Kiyoshi Murata in Shimokawa, Tomoko Ide in Asahikawa, Haruto Ebina in Furano, Sora Kudo on the Ōma-Hakodate ferry, and the one-room visitors in towns that fit their trade: Niseko ski staff, Abashiri drift ice, Rishiri kombu, Itayanagi apples, Noboribetsu inns, the Sapporo Snow Festival, Takayama Inari Shrine, and more), and follow-ups share their source's place (the Kitami transfer station and its meeting, the Hakodate port letter and the ministry's reply).

Named places are never described as the player's own district, since each protagonist has a different one: questions about "the district" and the player's own campaign stay unnamed (EV70's campaign boards lost their town), EV71's wedding is in Hachinohe "where the bride's family lives", and VQ234-VQ235's "onsen district" became "onsen town". Batch: `tools/workbook/archive/b13/place_names_earlier.py`. Claude's draft.

## With no staff, a level's purpose line is narration, not the player's (2026-11-08, Cameron)

Cameron saw a line written to "you" ("Lobbyists have asked for your time...") spoken by the player character on a Level Intro, just before the player's own thought. It was the level's Purpose line: it is spoken by a staff member, and with no staff hired it fell back to the player. It now shows as narration instead, with no name tag and no portrait, and the player's own thought follows as before. With staff hired nothing changes. The Stage Transition already falls back only to the player's own written thoughts (PLAYER rows), so it needed no change.

## Spoken lines stay centered two seconds longer (2026-11-08, Cameron)

Every line on the cue banner (battles, Office Hours, visits, Level Intro, Stage Transitions) now holds in the middle of the screen 2 seconds longer than its reading time; the slide in and the slide out keep their speed. The extra is a Balance row, `Cue: Extra Hold Seconds` (set it to 0 to go back).

## Expanded Staff Office: more staff per role, and a primary (2026-11-08, Cameron)

A new Marketplace item, SH35 Expanded Staff Office (150 XP, 300,000円 and 15 Reputation), adds one place to every staff role; it can be bought up to twice (three people per role at most). The first person hired in a role stays its **primary**, the one every scene reads (Level Intro cues, the purpose line, notices, ticker, item bonuses, Member Visit briefing), so nothing conflicts. Extra staff pay their rank rewards on hire and upgrade, can be upgraded and fired on their own, and may speak in stage transitions (Cameron's choice). The staff screen lists everyone in a role with the primary tagged; an extra's profile has a **Make primary** button; firing the primary promotes the first extra. Both new fields (`staff_extra`, `staff_slot_buys`) are saved; old saves load with no extras.

Decisions by Cameron: the Reputation price is a Balance row, not a new Shop column (`Staff Slots: Reputation Cost` 15), so the code finds the item by a Balance number (`Staff Slots: Item Number` 35) and the cap is `Staff Slots: Maximum Purchases` (2). Nine Text rows added. Tests: `tests/test_staff_slots.gd` (13). Checked with throwaway screenshots (deleted): the staff screen lists every person with the primary tagged and an extra's profile shows Make primary.

## Floor Vote screen: gold lines, Influence Status, Vote Projections (2026-11-08, Cameron)

Gold lines now separate the information blocks. The influence gate moved behind an **Influence Status** button (every missing requirement on its own row, scrolling), with a line above it: "Your influence will / will not affect the vote." "If the vote went each way" became **Vote Projections**: a bar per choice with the label "Vote Aye - Likely Passes/Fails". Part of the house (10 to 25%, drawn when a level begins or a stage ends, so it is fixed before the screen is built) shows black as Unknown, pulled from Aye, Nay and Abstain in proportion; the exact tally waits for the outcome screen. Influence and whips are inside the projection. Whip rules sit behind a **Whip Details** button (Cameron picked this of two layouts).

Balance: `Vote Projection: Unknown Minimum Percent` 10 and `Maximum Percent` 25. New rules file `VoteProjection.gd` with `tests/test_vote_projection.gd`. The "influence flips the result" note is no longer shown. Wording is Claude's draft.

## Policy Research Assistant: Vote Intention Research (2026-11-08, Cameron)

A hired **primary** Policy Research Assistant helps on the Floor Vote screen in two ways. Passively, their tier takes points off both ends of the Unknown range when it is drawn (Tier 0/1/2: 1/2/3 points; the tier's own number, not added up). Actively, a **Vote Intention Research** button above the whip block clears a further 1/2/3% of the house from the Unknown share, once per vote, for 2 hours and 50 XP; the cost line sits above the button and a disabled button says why (no assistant, already done, no hours, not enough XP, nothing left to clear). A line says "Your research assistant has narrowed the vote projection uncertainty." The drawn Unknown share and the "already briefed" flag are now saved.

Balance rows: `Research Assistant: Passive Points Tier 0-2`, `Briefing Clears Tier 0-2`, `Briefing Hours` (2), `Briefing XP` (50). Rules: `VoteProjection.narrowed_range()` and `by_tier()` with tests. Decisions by Cameron: points of the whole house, 2 hours kept even inside a level, the "Likely Passes/Fails" label stays as it is. Wording is Claude's draft.

## Cleanup pass (2026-11-08, Cameron: "Approve all")

Six unused Floor Vote Text rows and 98 working papers nothing reads were removed (details and what was kept on purpose are in `design/CLEANUP_CANDIDATES.md`). Everything is in git history.

## Important Stakeholders: change buttons, a new intro (2026-11-09, Cameron)

Each organization's change in standing is now a button reading only the signed number (for example +3); pressing it opens a pop-up listing the factors behind it, one per row ("a hosted gathering: +6"). The small line of linked backings under each organization is gone. The intro paragraph now reads: "Your performance and conduct are scrutinized closely. The following are key organizations that can support or oppose you based on their sentiment." (Claude fixed "performace" and "is" to "are"; reword freely.) New Text rows: `office.stakeholder_factor`, `office.stakeholder_no_cause`, `office.stakeholder_change_title`.

## Higher-tier non-combat levels (2026-11-09, Cameron)

Non-combat levels now climb in tiers. Six families, each with a Tier 1 level (two stages) and a Tier 2 level (three stages): Ward Tour and District Tour, Regional Festival and Grand Festival, Extended Office Hours and Open House Day, Health Fair and Regional Health Forum, Education Forum and Graduation Ceremony, Trade Fair and Export Expo (LV102-LV113, 15 new stages ST274-ST288). Tier 1 pays 120-180 XP over 5-8 hours and Tier 2 pays 200-280 XP over 9-12 hours, both about 20-25 XP per hour as at Tier 0, and they add Funds (20,000-120,000円), Reputation, Party support, and national awareness. Unlock prices are 60/50/40/30 XP and 120/100/80/60 XP (by Policy Research Assistant rank); cooldowns 48-72 and 96-144 hours. All are hidden until the right organization's gathering is hosted (Tier 1 Regional Festival: a Summer or Autumn season instead). Tier 1 reveals through BO06, BO18, BO21, BO11 and BO25; Tier 2 through BO03, BO20, BO04, BO26, BO15 and BO13. The follow-up, receiving line and closing reception stages are shared across levels. Visitors were added to the new stages' Stage cells. Names, purpose lines and numbers are Claude's draft for Cameron to rewrite (the script is `tools/workbook/archive/b14/higher_tier_noncombat.py`); `tests/test_noncombat_tiers.gd` checks the shape.

## Level list: non-combat levels first, a gold line, then battles (2026-11-09, Cameron)

Inside each tier of the level selection screen, the non-combat levels (office hours, festivals, walkabouts and the like) are listed first, then a thin gold line, then the combat levels. A level counts as non-combat when all of its stages are Non-combat rooms (`Ledger.level_is_non_combat`). No line shows when a tier has only one kind. The gold line is now one shared helper, `UiKit.gold_rule()`, also used by the Floor Vote screen.

## Level list: the gold line is removed (2026-11-09, Cameron)

The gold line between non-combat and combat levels in the level list did not look good and is gone. Non-combat levels are still listed first within each tier. Each level row is now named after its level (`Level_LV01`), and the click tests pick the first combat level by looking that level up, instead of relying on the line.

## Writing review applied (2026-11-09, Cameron)

The wording fixes from the six writing reviews (R1 interface text, R2 opponent lines, R3 player lines and thoughts, R4 questions and visitors, R5 transitions and level text, R6 events and bills) are now in the workbook, following Cameron's 62 decisions. 7,028 cells changed in 32 tabs. Of the 3,918 ledger rows that proposed a change, 3,807 were applied (R1 100, R2 2,607, R3 53 single lines plus 13 pattern findings expanded into 3,096 lines, R4 273, R5 687, R6 74), 111 were skipped, and none failed to match. A further 120 lines changed from the decisions themselves: every organization takes "the" except Local Kōenkai, Our Traditional Society and Students United (#62); Students United and the Neighborhood Associations take the singular (#13); every ticker line ends with the dash and the ☼ (#59); the serial comma in the bill-facet lists; and three small drafts (T27 "introduce" working visas, VQ229's reply, LV103's purpose line). Highlights: opponents rally their own side on a gain move instead of praising the player (#27), bill-part lines no longer assume the player backs the part (#28), visitor replies match what a choice costs (#36), "Say ..." options read as speech (#35), the card C16 is now "Release the White Paper" (#16; its Japanese name 白書を突きつける was left for Cameron to check), follow-up events carry the heading "Following up" (#21), and Funds backings read "after each level you win" (#19).

Skipped on purpose, with the decision number in the log: canon and style Cameron kept ("my district", "the opposition", "every yen", spoken yes/no, LV24, the Media Ambush accusations), Cameron's own card cues C01-C54 where the suggestion was low confidence, the unused patron request, accept and decline lines (listed in `design/CLEANUP_CANDIDATES.md` instead), and the five bill-part renames (CB123, CB134, CB143, CB185, CB273), because a part's short label is also the Theme key its questions are filed under, so renaming it is a key change to ask about. Two drafts were adjusted to pass the tests: TD2157 keeps its grammar fix without the word "press" (generic transitions must fit every room), and two long player lines use "the Chamber of Commerce's members" to stay within 25 words.

Deferred to group 2 (code, moves or new writing; outlines in `design/proposals/WRITING_REVIEW_GROUP2_PLAN_2026-11-09.md`): follow-ups only after a kept promise (#20, so EV81 is unchanged), BI26 and BI35 positions (#12), moving room questions and S573-S582 (#31, #32), T32 and T33 (#33), journalist lines (#55, #57), rotating bill templates (#56), topic-room stance tags (#58), per-bill visitor replies VQ135-VQ156 (#37), per-event decline lines (#49), renaming the Boosters segment and backings M05/M25 and M06/M24 (#17, #14), bill facts BI01, BI08 and BI09 (#48), EV16 B's dues (#24), varied ambush hints for LV02, LV05 and LV62 (#42), the critic-clause variety (#30), and rewording EV17-EV27 and EV71 for repeats (#22, #23, no ledger rows yet).

Files: the log of every row (applied, skipped with its reason) is `design/review/WRITING_REVIEW_APPLIED_2026-11-09.csv`; the scripts are `tools/workbook/archive/b15/build_change_list.py` and `writing_review.py`, with the change list `changes.json`. `design/reference/bill_facets.json` gained its serial commas. New canon recorded in `design/CONTENT_GUIDE.md` (Sapporo is the capital; the opposition at the start of the session includes Country Initiative and Keizaijiyuutou), and "room" is now an allowed player-facing word in `design/INFORMATION_STANDARDS.md` (#18). All rewrites are drafts for Cameron.

## Organization names: three more without "the" (2026-11-09, Cameron)

After the writing review, Members of Parliament, Neighborhood Associations and Constituency Voters join Local Kōenkai, Our Traditional Society and Students United as names that take no "the" in a sentence, and Neighborhood Associations takes plural verbs ("Neighborhood Associations want"). 150 opponent, player and transition lines changed (`tools/workbook/archive/b15/no_article_names.py`). The bill-part names CB123, CB134, CB143, CB185 and CB273 and card C16's Japanese name stay as they are.

## Writing review, group 2 content (2026-11-09, Cameron)

The content half of the second group of writing-review items (decisions #12, #15, #31-#33, #37, #55-#58, #66-#68 in `design/review/WRITING_REVIEW_DECISIONS_2026-11-09.md`). Scripts in `tools/workbook/archive/b16/`. All new writing is a draft for Cameron.

| Item | What changed |
|---|---|
| B. BI26 and BI35 | Civil Service Merit Act: Butsutou turns Supportive (16 Aye / 2 Nay / 1 Abstain); the others become Yezo Heritage 1/12/1, Frontier 5/22/0, Five Point 0/5/0, Keizaijiyuutou 1/24/0, Country Initiative 3/8/0, so the totals stay 26/73/2 and the Vote Tally formulas still agree. Butsutou's Floor Vote line is now "A post earned fairly serves everyone." Opponent bill lines carry their own side, so Butsutou members now argue For with no other change; no transition, intro or question named the parties' positions. Political Donation Transparency Act: proposed by the Yezo Heritage Party (still Neutral). |
| C, E. Room questions | 244 questions that name a policy area leave the shared pools for the generic room's own Stage Questions (S2540-S2783): Press 11 (to ST04), Town Hall 110 incl. T32 and T33 (ST05), Lobbyist 82 (ST20), Policy Study 39 (ST21), Media Ambush A21-A22 (ST19). Pools keep 23, 34, 25, 21 and 31 general questions, above every room's turn limit. Kept as general: Q28-Q30, T24, T25, T30, T34, T99, T103, T111, T121-T124, L70, L78, L84, L93, L95, B26, A23-A33. List: `b16_2_moved.tsv`. Note: a room deals its own questions first, so the generic Town Hall (17 questions a stage) now asks almost only the moved, policy-specific ones. |
| F. Reporter lines | The journalists' 48 gain and block line sets become attack sets: 34 lines kept as they were, 206 reworded as a reporter's challenge in the same style, none repeating a journalist's existing line. |
| I. Bill visitors | VQ135-VQ156: choices and replies written for each visitor's own bill (176 cells); costs, effects, promises, reactions and the right answer unchanged. |
| G. Bill-part lines | Two new frame sets per style for player and opponent part lines (`component_frames_v2.py`, which also records today's wording as set A). A part's set follows its slot (X, Z: A; Y, W: B; A, B, C, D, V: C), so the parts of a sponsored bill never share one. 756 player and 756 opponent sets rewritten; set A rows untouched. |
| H. Topic-room lines | PL169-PL528 tagged Support (61 rows), Oppose (77) or blank (222); in the donation rooms the tags follow that the bill restricts donations. New Balance row Player Cues: Room Line Chance = 25. The exporter accepts a Stance on a room's own lines. |
| 7. Candidate selection | New room ST289 Candidate Selection Committee (a copy of the Party Caucus, its people and picture; JP 候補者選考委員会, draft) and a one-room Tier 1 level LV114 Candidate Selection Interview (150/100/50/10 XP, cooldown 96, always listed). S573-S582 now come up only there. |

Test change: `tests/test_stage_rules_columns.gd` now expects ST04's and ST05's question count to be the pool plus their own Stage Questions.

## Rooms with a question pool cap their own questions (2026-11-09, Cameron)

After the writing review moved 244 policy-specific questions into the generic rooms' own Stage Questions, a generic Town Hall would have asked almost nothing else. A room that also has a general pool now deals its own questions for at most a third of what it asks (Balance `Questions: Own Share Percent`, 34; 100 turns the cap off), picked at random each time, and fills the rest from the pool. A room with no pool, or one too small to fill the rest, still uses all of its own. Tests in `tests/test_questions.gd`.

## Project audit and its first fixes (2026-11-10, Cameron)

A read-only audit of the whole project is in `audit/` (seven reports, 55 findings: 5 blockers about shipping, none about game logic). Cameron approved four batches of fixes; what was done is in `audit/07-actions.md`. In short:

- **Art weighs less.** Backgrounds, card art, card frames and characters import as Lossy with a size limit; the source PNGs are untouched. The imported texture data fell from 175 MB to 27 MB. The duplicate `ST22.png` is gone (ST22 borrows ST08's picture).
- **A stage menu.** The stage info panel has three new buttons: **Abandon Level** (asks first; the stage is lost with its ordinary penalties and the level ends), **Settings** (the same text size, Image Scroll and Image Pan buttons as the Office) and **How to Play**.
- **Screen changes fade.** Every change of screen goes through `SceneChange.to()`, with a short fade to black (Balance `Scene Change: Fade Seconds`, 0.12).
- **Tidy-ups.** Developer reports print only in debug builds; one gold-line helper; one constant for the Office scene path; `Layout` no longer rebuilds the party name every frame.

New Text rows: `stage_menu.abandon`, `stage_menu.settings`, `stage_menu.abandon_title`, `stage_menu.abandon_warning`, `outcome.reason.abandoned` (Claude's draft). Tests: `forfeit` and an abandoned level in `tests/test_battle_engine.gd` and `tests/test_level_runner.gd`.

## The Japanese fallback font is shrunk (2026-11-10, Cameron)

`assets/fonts/NotoSansJP[wght].ttf` went from 9.6 MB to 3.0 MB (audit A-07). The new `tools/subset_font.py` keeps every character used anywhere in `data/*.json` or in script strings, all hiragana and katakana, ASCII, Latin, punctuation, arrows and symbols, and the 2,965 common (JIS level 1) kanji as headroom for new names. The full font stays in `tools/fonts/` (not shipped, hidden from the editor) so the tool can be run again. `tests/test_font_coverage.gd` fails the build if a character the data uses is lost, so after adding content with an unusual kanji, run `python3 tools/subset_font.py` (it needs the `fonttools` Python package, which is not a game dependency). Two symbols the data uses, ☼ (every ticker line) and ✕, are missing from the full font too and were already drawn by Godot's fallback; they are unchanged.

## Party dues lowered (2026-11-10, Cameron)

Two Balance rows changed in the workbook: `Dues: Step Amount` 50,000 to 10,000 and `Dues: Reward Percent` 15 to 10. The week-end dues are now 50,000円, plus 10,000円 for every full 15 points of Party support above 40, plus 10% of the Funds earned Monday to Friday. No code changed. `GAME_SYSTEMS.md`, `GAME_DESIGN.md` and `CONTENT_GUIDE.md` updated. The unit tests build their own settings and do not read these two rows. Open question for Cameron: Relaxed's dues share is still 10%, which now equals Standard (Harder is 20%).

## Relaxed dues share 5% (2026-11-10, Cameron)

`Difficulty Relaxed: Dues Reward Percent` 10 to 5, so the tiers stay in order after Standard fell to 10% (Harder stays 20%). A workbook row only; `GAME_SYSTEMS.md` updated.

## National awareness dues relief halved (2026-11-11, Cameron)

`AE01` (National awareness 80 or more) now takes 50,000円 off the base party dues instead of 100,000円, because the base itself fell when the dues were lowered (2026-11-10). A workbook row only; `GAME_SYSTEMS.md` and the awareness test updated. Cameron's workbook upload of 2026-11-10 (two visitor renames and 20 new visitor pictures) was brought in first and re-exported.

## Loss saves, haptics, back button, Tier 0 pay, Resign (2026-11-11, Cameron)

| Item | What changed |
|---|---|
| Result saved when shown | When a stage's result appears it is written to the save (`pending_stage_result`); `finish_stage` clears it. Reopening on a result screen counts the result, so closing the app on a loss no longer gives a free retry. Tests in `test_pending_stage_result.gd`. |
| Gaffe, then threshold | Already how the engine ran; now pinned by two tests (gaffe beats a same-card crossing; a crossing ends the stage before the queued attack) and written in `GAME_SYSTEMS.md`. |
| Haptics | `Haptics.confirm()` on confirming buttons; Balance `Haptics: Confirm Milliseconds` (25); on/off switch in Administration and the stage menu (Text `office.haptics`). |
| Back button | Swallowed in `Layout`; overlays already have Back buttons. |
| Tier 0 stage pay | 18 stage rows used by Tier 0 levels cut to 30,000 (Win ΔYen): ST05, ST06, ST15, ST17, ST20, ST29, ST98, ST122, ST123, ST132, ST133, ST134, ST136 to ST139, ST271, ST273. The six shared with Tier 1 and 2 drop there too, so the Tier 1 average is now 29,143. |
| Resign | New button, rules (`ResignRules`), Balance rows (`Resign: ...`), Text rows (`office.resign`, `resign.body`, `resign.to_title`) and screen (`ResignScreen`). RESIGN.png is a labelled placeholder until the picture is added. |
| Not changed | Losses paying a little XP or Funds is by design (audit T-06 withdrawn); the Funds cap is raised by an item up to 1,000,000, and patron bills do not check Funds. |

## Resign screen in two parts (2026-11-11, Cameron)

The Resign screen now has a crimson "Goodbye" button (Text `resign.to_title`, same style as the Resign button). Goodbye swipes the first part off to the left and a second part in from the right: RESIGN_2.png with the words and button mirrored, then a hold, a fade to black, a pause in black and the title screen. The four timings are Balance rows (`Resign: Swipe Seconds` 0.6, `Hold Seconds` 2, `Fade Seconds` 1 (first draft), `Black Seconds` 2). The mirror is applied to the margin box, because a container resets its children's scale. RESIGN.png and RESIGN_2.png are labelled placeholders until the pictures are added (`assets/backgrounds/`).

## Every button press saves (2026-11-11, Cameron)

`SaveManager` now connects to every button as it enters the game and saves the run once the frame after a press (presses in one frame share one save). It stays silent (no "Saved" flash), does nothing during a stage (the stage's own saves cover that), and does nothing until a run is started or loaded, so a title-screen button can never overwrite the real save with a blank run. A save takes about 1 ms for a new run's 4 KB file (measured). Not covered by a unit test: the save manager is switched off in test runs so tests never touch a real save.

## Resign and title pictures added (2026-11-11, Cameron)

Cameron uploaded `Resign.png`, `Resign_2.png` and `Title.png`. They were renamed to the game's ids (`RESIGN.png`, `RESIGN_2.png`, `TITLE.png`): picture ids are upper case, and a folder holding both `Title.png` and `TITLE.png` would break a checkout on Windows or macOS. `TITLE.png` replaces the earlier 37 KB title picture (still in git history). Screenshots of the title screen and both Resign parts were taken at 1080 x 2340.

## The Funds-cap petition leaves the Marketplace at the ceiling (2026-11-11, Cameron)

Once the Funds limit reaches its 1,000,000 ceiling (`GameState.funds_cap_maxed()`), the Marketplace no longer lists the Funds Cap Increase Petition (SH13), the same way the staff-recruitment, deck-expansion and staff-slot items already leave when maxed. Buying still refuses at the ceiling as a safeguard. Test added in `test_inventory.gd`.

## The TV debate bar shows the opponent again (2026-11-12, Cameron)

TV and radio debates (the `Survival` bar model) now count people like a floor debate: yours, undecided and the opponent's, with the minimum line kept and still judged at the end of every turn. Before, the opponent's Gain did nothing, their Guard had nothing to block and the player's Opp minus cards did nothing, because the bar was one number. Now they all work (`BarModel.counts_people()`). `Opp start` on the 11 Survival stages (ST06, ST41, ST44, ST73, ST84, ST91, ST98, ST205, ST224, ST245, ST271) went from 50 to 25, so a room starts at 60 you, 15 undecided, 25 them (50 would have overfilled the 100 bar). Decisions by Cameron: opponent Gain takes the undecided first and then the player; Opp minus works as in a floor debate. Tests updated and added in `test_battle_engine.gd`. Balance check with the bot (4 runs, indicative): TV and radio debates were won 43 of 51 times (84%), against 684 of 693 (99%) before.

## Your Record: changes behind buttons (2026-11-12, Cameron)

On Your Record, the "(-14) because of ..." text after Constituency support, Reputation, Funds and Party support is gone from the line. Each number that moved last level now has a button beside it showing only the change (for example -14 or -115,820円), the same way Important Stakeholders does. Pressing it opens a panel, titled "<name>: what changed", with one row per factor and its signed amount (commas and 円 for Funds). It shares the stakeholder factors panel (`_open_factors`). The line's 760 px minimum width is lowered to 300 on these rows so the wide Funds button fits.

## Visitor pictures VI46 to VI57 added; V54 renamed (2026-11-12, Cameron)

Ten new visitor pictures arrived (VI46, VI47, VI48, VI50, VI52, VI53, VI54, VI55, VI56, VI57) with their Godot import files. The file uploaded as `V54.png` was renamed `VI54.png` so the game finds it. 57 of the 166 visitors now have a picture.

## The lobbyist's organization always applies scrutiny (2026-11-12, Cameron)

In a Lobbyist Meeting (the rooms that draw from the `lobbyist_meeting` question pool, 13 stages), the opponent's organization (Affiliation) is now always in the list of organizations applying scrutiny, shown first. Before, it was there only about 14% of the time (29 of 200 lobbyist and question pairings in the data), because each question carries its own fixed list. When a question names the organization on neither side, it is added to the organizations the question pleases, so the icon and the real standing effect agree; a question that already pleases or displeases it is left as written. Cameron chose this over a display-only icon and over limiting it to a displeased side, and limited it to Lobbyist Meetings. Tests in `test_battle_engine.gd`. Checked on LV07: the Labor Federation lobbyist's organization (BO09) is first of five.

## A long speaker name no longer pushes the cue band off the screen (2026-11-12, Cameron)

From Cameron's phone screenshot of an Office Hours visit: the speaker tag on the cue banner could not wrap, so "Ainu Language and Culture Foundation Representative" made the band about 1,436 px wide on a 1,080 px screen and pushed it off the right edge, over the choices. `CueBanner._limit_tag_width()` now gives a name that would not fit the band's text width and lets it wrap onto a second line inside its tag; a name that fits keeps its own width. Tests in `test_cue_banner_long_name.gd` use a phone-sized viewport and fail without the fix.

## Items that take hours show a greyed Use button when there is no time (2026-11-12, Cameron)

In the Office item pop-up, an item that expends hours (the Outreach Dinner SH19 and the Walking Tour SH20) used to show a live Use button and refuse only after it was pressed. When there is no time for it, the button is now greyed out and its text gives the reason ("The work week is over." or "Not enough hours left for that."), the same way a level that is too long for the week shows a disabled button with its reason. The rule itself is unchanged (`GameState.item_hours_refusal`, the existing `_hours_refusal`): a full work week refuses; in a weekend, more hours than remain refuses. `Overlay.open` gained a `confirm_enabled` option. Tests in `test_item_use_needs_hours.gd`.

## Items that take hours follow the level rule (2026-11-12, Cameron)

Following Cameron's reply, the time check for an Office item that takes hours (the dinner, the walking tour) and for the Research Assistant's briefing is now the same rule that decides whether a level can be played (`WeekCalendar.level_refusal`): a full week refuses, and so does an item that needs more hours than are left, on a weekday as well as in a weekend. Before, a weekday item was refused only when the work week was completely full. The greyed Use button shows the same reasons ("The work week is over." or "Not enough hours left for that."). A new test covers a 4-hour dinner with 2 hours left.


## A lost Act: the cue, the absent vote, and a 7,488-hour replay timer (2026-11-12, Cameron)

| Piece | What |
|---|---|
| Replay timer | The 50 bill levels (Acts) changed from cooldown 5,994 and One-Time Yes to cooldown **7,488 hours** and One-Time No: about three years, a parliament's tenure at 48 hours a week. Patron, sponsored and drafted bills keep their own rules. |
| Cue | A stage whose loss ends a bill level shows a cue on the battle screen before the result panel (`BattleScreen._show_bill_loss_cue`, `BillLossCue`). Gaffes full: the tongue-tied line ("your staff", or "your party staff" with none hired) with crimson lines. Any other loss: "Your party pulled you away from this bill due to lackluster performance." with lines in the player's party colour. Abandoning: no cue. `CueBanner.say` takes an optional edge colour and the banner has a `drained` signal. |
| Absent vote | A lost or abandoned Act still comes to a vote with the player abstaining (`GameState.record_absent_vote_if_lost_act`). The result goes into the statute book through the normal route, so a passed bill takes effect with its normal Law Effects, and the entry is marked `absent`. |
| The record | Legislative Work shows "<Bill>: passed in your absence." or "failed in your absence."; its pop-up shows the result and "Stakeholders for this bill observed your absence from proceedings." A real vote later replaces an absent entry. |
| Text | Six new rows (`bill_loss.*`, `office.record_law_absent_*`, `record.law_absent_note`). The lines you wrote are verbatim; the two record rows are a Claude draft. |
| Tests | `test_lost_act.gd`. |

## Acts: voted bills stay gone, absent or abstained bills return (2026-11-13, Cameron)

A bill the player voted Aye or Nay on never comes back. A bill they were absent for (a lost or abandoned Act) or abstained on returns after the 7,488-hour replay timer, and a later real vote replaces that entry. `GameState.act_is_settled` leaves a settled Act out of the level list and out of level purchases; `StatuteBook.player_took_a_side` and `is_replaceable` carry the rule. The 50 Act levels keep One-Time No and cooldown 7,488; the Aye-or-Nay case is decided by the statute book instead of the One-Time flag. Tests in `test_lost_act.gd`.

## Transitions for the stages unique to custom bills (2026-11-13, Cameron)

Patron Visit (ST263), Member Visit (ST260) and Lobbyist Trade (ST262), the stages that exist only in patron, sponsored and drafted bill levels, had no transition: no Show Transition flag, no cast, no lines. Cameron chose these three (not Convince Your Colleague, ST261) and staff-only speakers. Workbook rows only, no code: Show Transition is now Yes on the three stages; 126 staff lines (two per stage for each of the 21 staff, written per role: Policy Research Assistant, Media Spokesperson, District Representative); nine lines for the player's own thought when no staff is hired; and three Transition Backgrounds rows (the backgrounds the stages already use: ST07, ST07, ST20). All of it is a Claude draft for Cameron to rewrite. Tests in `test_custom_bill_transitions.gd`.

## Twelve events favorable to six organizations (2026-11-13, Cameron)

From the representation analysis (`design/review/ORG_REPRESENTATION_2026-11-13.md`, `ORG_OUTCOMES_2026-11-13.md`): twelve new Random events, EV83 to EV94, two for each of Taxpayers' Alliance, Chamber of Commerce, Small Business Owners' Association, Financial Industry Association, Innovation Society and Our Traditional Society. Workbook rows only (Events, Event Choices and the twelve Decline result lines in Text); no code. Every event has the usual four choices: A favors the winners at a cost to a named loser, B sends a staff member for half the benefit, C favors the loser instead, D is the Decline (1.5 x the shortfall of sending staff against accepting, rounded half up). Nothing costs Funds or time beyond the event's hours (1, or 2 for EV85 and EV90).

| ID | Title | Winners (choice A) | Losers (choice A) |
|---|---|---|---|
| EV83 | The Auditor's Report Is Out | Taxpayers' Alliance | Care and Welfare Council |
| EV84 | The Budget Hearing Draws a Crowd | Taxpayers' Alliance, Consumer Advocacy Network | Rural Revitalization Council |
| EV85 | The Chamber Hosts a Trade Fair | Chamber of Commerce, Small Business Owners' Association | Neighborhood Associations |
| EV86 | A Foreign Buyer Visits the Port | Chamber of Commerce, Fisheries Cooperative | Labor Federation |
| EV87 | The Shopping Street Wants Late Hours | Small Business Owners' Association | Urban Neighborhood Alliance, Family Network |
| EV88 | The Family Shop Faces a New Rule | Small Business Owners' Association, Our Traditional Society | Consumer Advocacy Network |
| EV89 | The Bank Offers a Small Loan Scheme | Financial Industry Association, Innovation Society | Students United |
| EV90 | A Savings Fair at the Community Hall (weekend) | Financial Industry Association, Care and Welfare Council | Family Network |
| EV91 | The Startup Demo Day | Innovation Society, Students United | Our Traditional Society |
| EV92 | The Data Center Wants the Old Mill | Innovation Society, Chamber of Commerce | Rural Revitalization Council |
| EV93 | The Old Craft Fair Needs Support | Our Traditional Society, Yezo Artisans Guild | Financial Industry Association |
| EV94 | The Hall's Roof Is Failing | Our Traditional Society, Neighborhood Associations | Financial Industry Association |

Also fixed: two Text rows added on 2026-11-12 (`office.record_law_absent_*`) now list their `{name}` placeholder. Next free event is EV95. Every sentence is a Claude draft for Cameron to rewrite.

**What it did to the numbers** (events plus promise outcomes): Chamber of Commerce 1 to 4 events (index 0.85 to 1.04), Financial Industry Association 2 to 4 (0.98 to 1.08), Innovation Society 4 to 7, Small Business Owners' Association 6 to 9, Our Traditional Society 6 to 10. Taxpayers' Alliance rose from 16 to 20 events and stays the most over-represented, still 62% negative (it loses in EV93 and EV94, and every Decline costs the target organization standing).

**Follow-up the same day (Cameron's call):** in EV93 and EV94 the Taxpayers' Alliance's part was swapped for the Financial Industry Association (it is the loser in choice A and the winner in choice C). Taxpayers' Alliance is no longer a loser in any new event, but its net standing is unchanged (it also lost its two gains in choice C): 12 gained, 21 lost, still the most negative organization at 64%. EV83 choice C still costs it 1; removing that is the next step if it should come out ahead.

## Resign screen: slower swipe, longer linger (2026-11-13, Cameron)

Two Balance rows doubled: `Resign: Swipe Seconds` 0.6 to 1.2 (the swipe from the player-facing part to the reversed-text part) and `Resign: Hold Seconds` 2 to 4 (how long the reversed-text part stays before the fade). The fade (1 s) and the black pause (2 s) are unchanged, so the whole sequence now runs about 8.2 seconds, up from 5.6. Workbook rows only.

## Cameron's visitor update: 22 names and titles, 24 pictures, one new visitor (2026-11-13)

Cameron's 2026-11-13 uploads: a workbook update and new visitor pictures (VI58 to VI78, VI144, VI167). In the workbook, 21 visitors (VI60 to VI81) went from "<Organization> Representative" placeholders to named people with titles (for example VI60 Sannyoaino Masanori, Sirur Council Envoy; VI67 Riichi Fukuda, Kita Corporate Group Lobbyist), and VI167 Masashi Mumotsu, Volcanologist, is new. 81 of 167 visitors now have a picture (57 before).

Found and fixed while checking it: VI167 has **no Stage cell**, so its `stages` is null; the game cast that to an Array and every visitor lookup crashed (`DataDB.get_visitors_for_stage`, the data check, and several tests). Fixed: a blank list cell now reads as empty (`DataDB._list_or_empty`), the three test helpers do the same, and the export warns "has no Stage cell, so it never appears in any room". Test in `test_visitor_without_stage.gd`. VI167 still has no stages, rewards, penalty or questions, so it never appears until Cameron fills them. Also: Excel's stale formula chain in the uploaded workbook (Vote Tally & Swing F33 and J33, which hold no formula) was cleared by re-saving through the workbook tool, so the check passes.

Also re-subset the shrunken Japanese font (`python3 tools/subset_font.py`) because the new names use 絆 (Kizuna Ienaga); the font is still 2.99 MB.

## Characters list in Administration (2026-11-13, Cameron)

A new **Characters** button in Administration opens a scrolling list of every opponent and visitor, in two groups (**Opponents**, then **Visitors**). Met people are listed A to Z by name; people not yet met come last, in a fixed order that does not hint at who they are. Tapping a button opens the character: picture, English name, Japanese name (visitors only; opponents have none in the data), title, party and organization.

- **Met** means the person actually appeared: seated in a bout, spoke in a stage transition, or showed up in Office Hours, a member visit or a lobbyist trade. It is saved in the new `GameState.met_characters` (additive; old saves load and start unmet). It is filled when someone appears, not when a level starts, so nobody is spoiled. Opponents faced before this change are therefore shown as unmet until they appear again.
- **Unmet** buttons read exactly **誰ですか。** (Text row `characters.unmet_name`) and keep their colour. This is Cameron's deliberate exception to "Japanese only beside English" (noted in `INFORMATION_STANDARDS.md`).
- **Colours:** an opponent with a named party takes that party's colour. A person whose organization is a party body (Party Headquarters, Faction, Activists, Selection Committee) but who names no party takes the **player's party colour**. Everyone else takes one muted colour per tier of their organization (Constituency, National) or "no organization". These three are nine Balance rows (`Characters colour ... red/green/blue`) in the workbook. A visitor's organization is the first target of their reward list.
- New: `scripts/rules/CharacterCodex.gd` (pure rules), `scripts/ui/CharacterCodexPanel.gd`, `tests/test_character_codex.gd`, eleven Text rows (`characters.*`, `office.characters`). Draft wording for Cameron to rewrite.

## Start-up guide refreshed (2026-11-13, Cameron)

`design/NEW_CHAT_STARTUP.md` updated: current counts, what changed from 2026-11-06 to 2026-11-13 (saves, Resign, dues, lost Acts, the Characters list), and the open items.

## VI167 Masashi Mumotsu gets rooms, standing and six questions (2026-11-13, Cameron)

Chosen by Cameron in a popup; all wording and numbers are **drafts for him to rewrite**.

| Part | Draft |
|---|---|
| Rooms (16) | Office Hours (ST07), Follow-Up, Extended, Open House Day, Receiving Line, Closing Reception, plus Health Fair, Regional Health Forum, Education Forum, Ward Tour, District Tour and the five festival rooms (ST264-266, ST279-280) |
| Reward | Innovation Society +1 to +2, Mayors' Network +1 |
| Penalty | Innovation Society -2 |
| Questions VQ424 to VQ429 | Seismometers, a shared evacuation map, simpler alert levels, a field-station grant, crater-trail closures, an ash plan. Real Hokkaido places only (Mount Usu, Mount Tarumae). Each follows the budget in CONTENT_GUIDE section 6: a friend-pleaser, a rival-pleaser, a middle path and a refusal. One choice per question costs an hour; the evacuation map is a promise of 2 hours within 48 for the Mayors' Network. |

The old test that pinned "VI167 is never offered" now checks that he is offered in Office Hours and asks six questions. The next free visitor ID is VI168 and the next question ID is VQ430.

## A picture behind every scrolling screen: BASE_SCROLLING (2026-11-13, Cameron)

Cameron added `assets/backgrounds/BASE_SCROLLING.png` (flat cream, 1080 x 1350). It now sits behind every panel built on `Overlay` (events, hosted events, information screens, Administration, Characters, shops, the inventory, How to Play and the rest) and behind the battle's Details and card-zoom panels. `BaseImage.install_behind_panel()` puts the picture at the back with a dark tint over it (the same 0.55 the bottom panels use), because the theme's text is light and would not read on bare cream. Both ignore touches, so scrolling and taps are unchanged. With no picture drawn the panels keep their old dark colour. Not changed: the stage-end and visit result boxes (the soft-edged panels over a room picture) and the full-screen scenes that already use `BASE_<SCREEN>.png`. The tint is a draft for Cameron to judge on a real screen. Test: `test_base_scrolling.gd`.

## Characters headings, Scroll speed, Political Pressure (2026-11-13, Cameron)

| Change | Detail |
|---|---|
| Characters list | The group headings read "Those in the arena." and "Those in the community." (Text rows `characters.opponents_heading`, `characters.visitors_heading`). |
| Scroll speed (new setting) | Administration and the stage menu have a "Scroll speed: N" button; one tap goes up a level, 5 wraps to 1. Level 1 is the original speed. It multiplies how far every list moves for the same finger drag, wheel notch and glide (`DragScroll`, rules in `scripts/rules/ScrollSpeed.gd`). The five percentages are Balance rows `Scroll speed level 1` to `5` (100, 150, 200, 250, 300: **draft numbers** for Cameron). Saved in the player's settings file, kept apart from the save. Test: `test_scroll_speed.gd`. |
| Political Pressure | "Campaign Pressure" is now "Political Pressure" everywhere the player sees it (the New Game heading, Your Record, the Administration raise button and its already-at-top line, the Office report line). Code and Balance names (`difficulty_*`) are unchanged. |

## Haze after tapping through cues fixed (2026-11-13, Cameron)

Cameron's report: after several cues were tapped through quickly in a combat stage, a faint haze stayed over the screen (and the Details panel) until the next card. Cause: each cue flashes a full-screen white layer that fades over a quarter second; tapping a cue (`skip()`) or `clear()` killed that fade part-way and nothing reset it. `CueBanner._stop_motion()` now sets the flash back to clear. Test: `test_cue_banner_haze.gd`.

## Move flash behind the player and opponent (2026-11-13, Cameron)

A short glow just outside the character's edge, in the same moment the picture changes: attack, gain, guard, hit, defeat and victory, for the player and for the opponent.

| Part | Detail |
|---|---|
| New workbook tab **Move Flashes** | 12 rows (6 moves x player and opponent): Colour (blank = the character's Characters-list colour, or "R, G, B"), Width (5 px), Strength, Hold and Fade seconds. **Draft numbers** (0.8 strength, 0.15 s hold, 0.65 s fade) for Cameron. More variety later is more rows or a colour in a row. The exporter checks sides, moves, one row each, colours and ranges. |
| Colour | Opponents: `CharacterCodex.opponent_color` (the same rule as the Characters list: party colour, the player's party colour for party bodies, else the tier colours in Balance). The player: their own party colour. |
| Code | `scripts/rules/MoveFlash.gd` (pure), `scripts/ui/MoveFlashLayer.gd`, shader `assets/shaders/move_glow.gdshader` (traces the picture's transparent outline; an undrawn portrait glows around its square). Called from `PlayerPortraitPresenter` and `OpponentPresenter` where the face changes. |
| Behavior notes | The opponent flashes when their face changes (including when a new opponent steps up), not on every redraw. The glow never takes a touch. Test: `test_move_flash.gd`. |

## Member visit uses the Office Hours layout; visitors' Japanese names (2026-11-13, Cameron)

The member visit now lays out like Office Hours: the person's picture big at the top, filling the office window, the name box over its top left corner, and the question and choices in the blank space below. Office Hours and the member visit share one function, `VisitLayout.fit()` (Office Hours' own layout code moved there unchanged). The lobbyist trade followed in the next entry. In Office Hours a visitor's Japanese name now sits under the English name and above their title (muted, hidden when a visitor has none). Opponents have no Japanese name in the data, so the member visit shows none. Test: `test_visitor_japanese_name.gd`.

## Lobbyist trade uses the Office Hours layout too (2026-11-13, Cameron)

Following Cameron's answer on the trade screen: the picture sits on top as in Office Hours, the leverage label and bar sit directly under it, and the lines below move up to fill the space. `VisitLayout.fit(..., fit_to_content: true)` gives the picture exactly the height the rest of the screen leaves it and moves the room picture's lower edge (and the plain panel's upper edge) to meet it, so the deal screen's leverage bar, four rewards, Walk away and Make the deal all fit. The picture is therefore shorter on the deal screen than on the first pick screen, and the name box may sit over its top corner. Checked with the trade click test and screenshots of both phases.

## Continue and Make the deal sit above the BASE line (2026-11-13, Cameron)

On Office Hours, the member visit and the lobbyist trade, the Continue (and "Make the deal") button is 90 px tall instead of 110, and the screen's bottom margin is 90 px instead of 50, so the button ends about 2250 px down a 2340 px screen, above the brush line at the bottom of `BASE.png` (it starts at about 2271 px). Scene edits only (`Safe` margin and `ContinueButton` height in the three scenes); the shared layout code reads both values, and the trade's picture simply takes the space.

## Buttons above the BASE line on every screen that uses BASE (2026-11-13, Cameron)

Audit: each screen that sits on `BASE.png` was opened at 1080 x 2340 and the lowest button measured against the brush line that starts about 2271 px down.

| Screen | Lowest button before | After |
|---|---|---|
| Office | 2250 | 2250 (already clear) |
| Office Hours, member visit, lobbyist trade | 2250 | 2250 (fixed earlier today) |
| Floor Vote (Yes, No, Abstain) | 2290, over the line | 2250 |
| Battle (End Turn; the hand sits higher) | 2290, over the line | 2249 |

The fix is the Safe area's bottom margin, 50 to 90 px, on the battle and Floor Vote scenes. The stage-end and result boxes already keep 120 px, and the full-screen panels use the flat `BASE_SCROLLING` picture, which has no line. `test_base_line_margin.gd` keeps all six screens at 90 px or more.

## Icon uploads wired to their items (2026-11-14, Cameron)

Cameron's 2026-11-13 uploads added nine item icons named after the items (`BOX_OF_AOMORI_APPLES.png` and so on) and re-saved the organization, Sanban and item icons at a larger size. The pictures matched their names, but the Shop tab's Icon column was blank for SH25 to SH33 (the game then looks for a file named after the item ID, `SH25.png`, and shows the blue square) and SH34 still said `deck_expansion`, a file that does not exist. The Icon cells now name the files exactly: SH25 `BOX_OF_AOMORI_APPLES`, SH26 `TSUGARU_LACQUER_CHOPSTICKS`, SH27 `DRIED_HOKKAIDO_SCALLOPS`, SH29 `WAKKANAI_MILK_CARAMELS`, SH30 `WHITE_CHOCOLATE_COOKIES`, SH31 `NEBUTA_FESTIVAL_HAND_TOWEL`, SH32 `BOTTLE_OF_DISTRICT_SAKE`, SH33 `HASKAP_YOITOMAKE`, SH34 `EXPANDED_BRIEFING_BINDER`. Still undrawn: SH28 Wind-Dried Salmon. Test: `test_icon_names.gd` (every named icon is a real, exactly spelled file).

## Salmon icon (2026-11-14, Cameron)

Cameron uploaded the Wind-Dried Salmon picture as `WIND-DRIED_SALMON.png`. Every other icon file uses underscores, so it is now `WIND_DRIED_SALMON.png` and SH28's Icon cell names it. All regional gift items (SH25 to SH33) now have pictures. `test_icon_names.gd` also fails the build on a hyphen in an icon file name.


## Audit hardening, rules in the workbook, dues that bite (2026-11-16, Cameron)

Cameron approved the audit's roadmap items one popup at a time (`audit/roadmap.md`). Done so far:

| Item | What changed |
|---|---|
| E-01 / W-9 | A blank win threshold, start or bar size on a combat room is now an **export error** (it was a warning) and `BattleEngine.setup` refuses such a stage; no fight can fail to end |
| E-02 / C-5 | `int(null)` reads in the battle engine and set-up use `SafeNum` defaults (energy 3, hand 5, gaffe limit 5, card cost 0) |
| E-03 / C-1 | Reading a newer-version backup or undo file no longer switches saving off; only the main slot does |
| E-05, E-06 / C-2 | A loaded save is checked: ranges, a negative clock, a deck of the wrong size, and a text standing are put right (`GameState.sanitize_loaded_run`); Funds above the current cap are kept on purpose |
| W-11 | The exporter now also errors on a Balance lever a script asks for that the workbook lacks, a Text row with no English, an Icon naming a missing file, and a visitor naming a missing stage |
| F-16 / C-7 | `PatronVisit` no longer calls `DataDB`/`Text`; a new `test_rules_stay_pure.gd` fails the build if any rules file reaches an autoload or a file |
| F-25 / C-10 | The button-outline colour follows the protagonist when one is chosen instead of being checked every frame |
| C-12 | The party-body lean on laws is documented in `GAME_SYSTEMS.md` section 8 (intended, Cameron). The rubric tool still expects different numbers for BO01/BO32 on some bills: open, see `audit/followup.md` |
| **W-1** | New workbook tabs **Rules**, **Standing Rules** and **Party Start Standing**. The exporter writes `rules.json`, `booster_standing.json` and `party_standing.json` from them; the values were copied across unchanged (checked identical). Lists and objects are JSON text in the cell; `true`/`false` are booleans. One-off builder: `tools/workbook/archive/w1_rules_tabs_2026-11-16.py` |
| **W-2** | Owing party dues now (1) locks the party's backings and switches the free Party Backing off (Balance `Dues Debt Locks Backings`, new Text row `backing.refuse_dues_owed`) and (2) raises the unpaid-dues Party support penalty from 10 to 30 (**draft number**). In 30-week simulations (3 seeds) a debtor ends near Party support 70 instead of 90 (penalty 20: 80; 40: 29 to 55 and more lost stages). Tests: `test_dues_lock.gd`, `test_audit_hardening.gd` |

Future action item recorded: Party-support-locked events for the player's own party (`design/proposals/PARTY_SUPPORT_LOCKED_EVENTS_2026-11-16.md`).

## Audit follow-up: rewards, rooms, patron lines, save points, numbers in the workbook (2026-11-16, Cameron)

| Item | What changed |
|---|---|
| **W-4** | Level rewards in the Levels tab (columns S to W) are 20% larger on the 31 hardest levels. Draft numbers for Cameron to retune |
| **W-6** | The 15 easiest rooms are harder (Stages tab: threshold, opponent start and gaffe limit moved together; thresholds or energy alone barely changed committee rooms) |
| **W-7** | The sponsor's own lines are shown in the request panel (`RequestLines.patron_line`), with a spoken answer when the player accepts or declines |
| **C-3** | Stage save points checked and proven by `test_save_points.gd`: at the start of a level (now explicit in `begin_level`, it was race-dependent), at each defeated opponent, and when the result is shown |
| **C-6** | Typed-in gameplay numbers in the rules files moved to 12 new Balance rows read through `Levers` (bill positions, special effects, election overdue share, staff severance). `test_no_balance_fallbacks.gd` bans code defaults for Balance keys. Structural constants that are not design numbers stay in code |
| **C-8** | `BattleSetup` can take a seed for its people draws, so audit runs repeat exactly |
| **C-9** | Measured on desktop: `DataDB.load_all()` takes about 0.7 s, JSON parsing about 0.3 s of it (the cue files are the largest). Not a problem at start-up; measure on a phone before changing anything. Tool: `audit/tests/load_profile.tscn` |

Waiting on Cameron: W-3 (Sanban decay), W-5 (card drafts, `audit/w5_card_proposal.md`), W-8.

## W-5 card power changes applied, W-3 left as is (2026-11-16, Cameron)

Cameron approved the recommended Draft 2 (`audit/w5_card_proposal.md`) without the C41 change. Cards tab: C63 Opp −9 to −6, C64 −11 to −9, C65 −11 to −8, C67 Gain 11 to 8, C69 Gain 10 to 7; C04, C16 and C44 cost 3 to 2; C20 gaffe +3 to +2. Effect text updated to match. W-3: Cameron keeps the current Sanban decay values (no change).


## Staff wages, Loyalty, daily Staff Assignments and event delegation (2026-11-16, Cameron)

Built from the two proposals in `design/proposals/` (`STAFF_LOYALTY_2026-11-16.md`, `STAFF_ASSIGNMENTS_2026-11-16.md`) after Cameron's answers. Details in `GAME_SYSTEMS.md`, "Addendum 2026-11-16: staff wages, Loyalty, daily tasks and delegation".

| Phase | What |
|---|---|
| 1 Wages and Loyalty | Weekly wage (10% of invested), Loyalty from 30, Restless and About to leave, rank loss, resignation, severance 3 x hire price, Raise pay, Thank in public; the profile shows Loyalty and why it moved; the week-end popup lists wages |
| 2 Task pool | New **Staff Assignments** tab (17 tasks, 8 icon families LL01 to LL08), `StaffTasks.gd`, a seeded daily pool, projection and resolution from one function |
| 3 The screen | Management > Staff Assignments: cards with an 8-block workload bar and a drop box, task icon popup, projection, Confirm, and a day report |
| 4 Delegation | Event Choices gains `Delegate Role` and `Delegate Blocks`; 42 "send a staff member" choices name a role; a "Who goes?" screen |

Also: the Save button-hook no longer connects a re-added button twice. Tests: `test_staff_loyalty.gd`, `test_staff_tasks.gd`, `test_staff_assignments_view.gd`, `test_staff_delegation.gd`. Open for Cameron: the draft task numbers and the 42 role assignments, gifts as recognition, the Restless/leaving bands.

## BASE pictures undimmed; staff text and pictures reviewed (2026-11-16, Cameron)

- **BASE tint removed everywhere.** `BaseImage` no longer lays a dark navy tint over `BASE_SCROLLING.png` (every scrolling panel) or makes the bottom panel of the BASE screens translucent-dark (it is now clear, so `BASE.png` shows as drawn). Over the scrolling panels each line of text gets its own dark translucent plate instead (`BaseImage.plate_theme()`), so the picture shows between and around the lines. The other BASE screens keep their own boxes behind their text. A theme with no plates is used inside dark cards.
- **Staff text to current norms.** Informational lines on the Staff Assignments screen, the Staff list and the profile were 26 px small text (about 10 sp on a phone); they are now body size (34 px). Section headings in the task popup are headings. The fit is said in words under each placed icon as well as by the frame colour; the fit colours are brighter for contrast. The person's name is a 90 px touch target. Staff pictures on the assignment cards are large (up to 340 x 640, as large as the profile's picture allows beside the task box).
- **Every word editable in the workbook.** The "XP" and awareness names in projections are Text rows; the posts and committee phrase that find ministers and committees in the opponents' Title column are Rules tab rows (`staff_task_official_prefixes`, `staff_task_committee_marker`); task titles, context and work are the Staff Assignments tab; effect names in that tab are fixed keywords (the four meta names, XP, District awareness, National awareness, Standing, Loyalty, Loyalty all).

Task popup redesign (2026-11-16, Cameron): the outcome is three slanted colour-coded blocks (positive, neutral, negative) with no staff role named; staff are large pictures in a gold-framed row that scrolls sideways (tap to give); a No Assignment button takes the task back; Close is at the bottom. New `SlashBlock.gd`.

## Staff Assignments: hours, Assign To, roles, items for staff (2026-11-16, Cameron)

"Blocks" is now "Hours" everywhere the player reads it (the Event Choices column is `Delegate Hours`). The task popup says "Assign To", its Time cost is one line ("Time cost" left, "3 Hours" right), and each staff picture shows the person's role with no fitness colour. New: the **Items for your staff** row at the top of the screen (coffee +1 hour, tea +1, Kaiju-sized +2), one item per person, drag into their box, used up when the day is confirmed. New Shop column `Staff Hours`; tests `test_staff_items.gd`.

Staff pictures in the popups are wider and taller (340 x 580) with room for a name and a role on two lines each, so the longest names and "Policy Research Assistant" show in full. Cameron's icons `LL01` to `LL08` are in `assets/icons/` and show on the task cards.

Task family names (2026-11-16, Cameron): a one-word `Family` column on the Staff Assignments tab (Correspondence, Press, Analysis, Meetings, Constituents, Administration, Chores, Rest) shows under each task icon in a staff box in place of the fit note.

## Staff tasks expansion, phases 1 and 2 (2026-11-16, Cameron)

From `design/proposals/STAFF_TASKS_EXPANSION_2026-11-16.md`.

| Part | What |
|---|---|
| 47 new tasks | 64 in all, 8 per icon family (Claude's draft names, text and numbers). Rest has eight time-off variants (1 to 4 hours of the person's day) |
| Staff Task Families tab | Each family's daily Min, Max, Cap and Weekend Factor |
| Staff Task Ramp tab | The most tasks a day delivers by week: 0, 1, 2, 3, then 15 |
| The draw | `StaffTasks.draw_pool` rolls each family, picks its tasks, then trims to the day's maximum (a family's chance follows the count it rolled) |
| No staff, ignored days | Tasks arrive with no staff hired; every delivered day's Due tasks cost their penalty at day end, confirmed or not; the player sees a report |
| Retired | Balance rows `Staff Tasks: Pool Size` and `Weekend Pool Size` |

Tests: `test_staff_tasks.gd` (quotas, ramp, trim, no-staff, ignored days) and the other staff tests now use a fixed day. Next (not built): drivers, person items, pool items, gift tastes.

## Staff tasks expansion, phases 3 to 6 (2026-11-16, Cameron)

| Phase | What |
|---|---|
| 3 Drivers | New Staff Task Drivers tab (14 draft rows); `StaffPoolModifiers.gd`; the screen says why the day looks as it does and how many tasks it may deliver |
| 4 Person items and gifts | Seven Reference Sets, Training Voucher, Quiet Desk Pass; the nine regional gifts now work as Loyalty gifts; gift tastes (likes, dislikes, per-person Loyalty) on all 21 staff, revealed by giving a gift |
| 5 Office box | Eight Office items change the next pool; event choices can too (Task Pool columns); the Office box on the screen |
| 6 Tuning | `audit/tests/staff_pool_sim.tscn` and `audit/staff_tasks_tuning.md`: no numbers changed; the week 4 to 5 step is a cliff you may want to smooth |

New Shop columns (Staff Effect, Value, Target, Slot, Days), Staff columns (Gift ...), Event Choices columns (Task Pool ...), Balance rows `Staff Gift: ...`. Fixed: a staff task's awareness change now reaches the right meter. Tests: `test_staff_pool_modifiers.gd`. New items have no pictures yet (the blue square shows): name the file in the Shop tab's Icon cell when drawn.

The "Most tasks today" and "why these tasks today" lines are no longer shown on the Staff Assignments screen (2026-11-16, Cameron): they are working detail, kept in the run state only.

Staff Assignments testing rubric (`design/STAFF_ASSIGNMENTS_RUBRIC.md`) and its first evaluation (`audit/staff_assignments_rubric_run.md`, tool `audit/tests/staff_rubric_run.tscn`) (2026-11-16, Cameron): 20 back-to-back days, 20 days at full volume and 10 days interrupted by levels. Findings: the ramp strands staff (Loyalty), rewards run richer than intended, levels cost most of the staff value. No game numbers were changed.

Rubric follow-up (2026-11-16, Cameron: "Both"): `Staff Tasks: Cap Meta` 3 to 2, `Staff Wage: Percent` 10 to 15, Funds rewards on five tasks roughly halved. Funds now PASS the rubric; net points a week still FAIL (XP). See `audit/staff_assignments_rubric_run.md`.

Rubric fixes 1 and 3 (2026-11-16, Cameron): idle Loyalty loss only when work was left that would have fitted, and new hires start at Loyalty 50. The ramp weeks now pass the rubric (R1.7, R5.6). Remaining: net points a week (XP).

XP cap (2026-11-16, Cameron, rubric R4.2): `Staff Tasks: Cap XP` 6 to 3. R4.2 moves from FAIL to WARN; the rubric now has no FAIL. R6.4 left as is.

Staff rank adds working hours (2026-11-16, Cameron): Tier 0 works 8 hours, Tier 1 works 9, Tier 2 works 10 (Balance `Staff Tasks: Hours Per Tier`), counted from the rank held when tasks are given out; stacks with coffee and tea; no weekend bonus.

Dragging a staff item or task card (2026-11-16, Cameron): the whole card is carried as one piece (frame, picture and words) and held up and to the left of the finger instead of below and to the right. `test_task_chip_drag.gd`.

Words stay whole (2026-11-16, Cameron): wrapped text no longer breaks in the middle of a word and leaves a hanging letter. The `TextFit` autoload looks at every wrapping label and button once it has its real width, wraps at word boundaries only, and shrinks the type a size at a time (down to Balance `Text Fit: Minimum Font Size`, 20) when one word is wider than its box; only if even that fails does it allow a split. Cards are left alone. `WordFit.gd` measures; tests `test_word_fit.gd`. The Staff Assignments empty-box notes no longer force the screen wider than the phone.

Kaiju-sized coffee and tea (2026-11-16, Cameron): now Office box items that add +1 hour to every staff member today (Shop effect HOURS_ALL); regular coffee and tea stay one-person items.

## Items with uses, and six office-supply items (2026-11-16, Cameron)

| Piece | What |
|---|---|
| Uses | New Shop column **Uses** (blank = 1). A copy has that many uses; one use comes off the **most-used copy first**; at 0 the copy is thrown away and a line says so. Handing an item over (gift, promise) removes a whole copy. Run state `item_uses`, saved; old saves and starting items get full uses (`ItemUses.gd`, `GameState._spend_use`, `item_copies`) |
| Shown | Staff item cards ("· 2 uses left"), the item popup ("Uses left: 2 of 3"), Inventory (uses on each copy), Marketplace ("3 uses") |
| Kaiju-sized coffee and tea | 2 uses each; one use is spent per confirmed day in the Office box, each use gives every staff member +1 hour that day |
| SH36 Printer | Office, 3 uses. Used at once: adds 3 tasks to today's list, past the week's maximum |
| SH37 Shredder | Office, 3 uses. Used at once: clears up to 3 tasks nobody has been given and that are not Due, at random |
| SH38 Flex-Work | Person, 3 uses. The best-paying task that person completes pays double; +2 Loyalty |
| SH39 Priority Inbox | Office, 1 use. Used at once: today's tasks are drawn again, given tasks included |
| SH40 Commendation Gift | Person, 1 use. No Loyalty change from an idle or overworked day |
| SH41 Lunch Delivery | Person, 1 use. None of a weak fit's penalties |

The 17 draft staff items SH36 to SH52 are replaced. Prices are drafts (6,000 to 20,000円). Item pictures (`SH36.png` to `SH41.png`) are to come from Cameron; the Icon cells are blank until then. Builders: `tools/workbook/archive/shop_item_uses_2026-11-16.py`, `item_uses_text_2026-11-16.py`. Tests: `test_item_uses.gd`; `test_staff_pool_modifiers.gd` and `test_staff_items.gd` updated.

## Documents refreshed; the last fixed numbers and ids moved into the workbook (2026-11-17, Cameron)

| Piece | What |
|---|---|
| Documents | `NEW_CHAT_STARTUP.md` (counts, what was done, open items), `GAME_SYSTEMS.md` (person items, Office box, new state tables for staff and item uses, numbers section, where the player chooses), `GAME_DESIGN.md` (Staff Assignments and item uses), `ARCHITECTURE.md` (staff and item code), `CLAUDE.md` (snapshot counts, data files, guide list), `CLEANUP_CANDIDATES.md` (unused staff effect code and columns) |
| Scan | Every script was searched for design numbers and ids typed into code, and every `.get("key", default)` was checked against the data. Nearly all of it was already in the workbook; the rest were runtime state keys, which are not design |
| Balance (new) | `Staff Loyalty: Restless Boost Percent` 50 (a Restless person's boosts were fixed at half), `Patron Request: Tries` 2 (a request lapsed after a fixed two tries) |
| Rules (new) | `training_coupon_item` SH21, `bill_vote_stage` ST23, `party_dues_hq_organization` BO01, `party_dues_selection_organization` BO32 (were typed into `GameState` and `BattleSetup`) |
| Tests | `test_balance_keys.gd` now also checks every `get_rule("...")` key and that the four id rules name rows that exist |

Known and left alone: the majority of 51 in two places (canon), default fallbacks used only when a data row is missing (`50` starting standing, `3` energy), and the 0 to 100 range of Loyalty.

## Card faces readable everywhere; the question banner steps aside from the zoom (2026-11-17, Cameron)

Design review of 2026-11-17: card fronts and backs were dark with dark text in Rhetoric Training, the Office card View and the battle zoom, while the hand was fine. Cause: every panel built on `Overlay`, and the battle's card zoom, carry `BaseImage.plate_theme()` (a dark translucent plate behind every Label, added when `BASE_SCROLLING` arrived on 2026-11-13); the card's own Labels inherited it, so ink sat on a dark plate. Each card label (`CardView`, `CardBackView`) now overrides its plate with an empty box (`CardView.no_plate`). The cue banner, which lay across the zoomed card, is hidden while the zoom is open and returns when it closes. New real-screen test `tests/interaction/card_faces_test.gd` renders a front and back of each of the six suits in the hand, the Rhetoric Training offer, the card View and the zoom, and fails if the effect-text area is more than 10% darker than the plain face or its ink contrast is under 4.5 to 1 (measured from pixels; the faces measure 7 to 15 to 1). Decisions (Cameron): the question's grade and the room's affinity stay off the zoom (INFORMATION_STANDARDS section 1 reworded to match), and no "people reached" range. Report and shots: `design/review/p2_card_faces_2026-11-17/`.

Round 2 of the same panel (2026-11-17): the zoom no longer just hides the cue banner. `CueBanner.set_suppressed(on)` pauses its hold timer and its slide, flash and jolt tweens and hides the band and flash; on release the same line returns with its remaining hold, the queue is untouched, `lines_shown` does not move while the zoom is open, a band that was not showing or was cleared meanwhile stays hidden, and a line said during the zoom waits for the release. New real-screen test `tests/interaction/cue_zoom_test.gd` (it fails on the old visibility toggle). Also: `design/review/` and `design/proposals/img/` now hold a `.gdignore` so Godot no longer imports review pictures, and their 34 `.import` files were deleted (Cameron, 2026-11-17).

## Text sweep: every screen readable at every text size and screen shape (2026-11-17, Cameron)

Panel P3. At Large text the Floor Vote's title wrapped one letter per line and pushed the whole screen off the bottom, so the vote could not be read or cast. New checker `tools/text_sweep.gd` / `tools/text_sweep.sh` (documented in ARCHITECTURE) sweeps about 50 screens at 1080 x 2340 and 1080 x 1920 and at Small, Normal and Large text for letter-stacking, off-screen text, overlapping text and small buttons; verify.sh (full run) now fails on the first two (Cameron's choice). Fixes, layout only: the Floor Vote title and header expand (`FloorVoteScreen.tscn`) and its scroll area is lower; the Office front page and the Level Intro are inside a scroll box; the character pictures are **never made smaller** (Cameron: "don't minimize the character images"): when the screen is short or the text is big, `PortraitBehind` lifts the picture out of the column, draws it full size behind the text and the text lies over its lower part (the Office's text blocks already carry a translucent plate; the Level Intro gets a faint one, `BaseImage.faint_plate_theme`); then the Office's calendar and dues boxes turn compact, and only then does the page scroll ("compact first, then scroll"); the Promises button follows the dues box's real height. Before 39 letter-stacking or off-screen rows (Large text) and 45 overlap rows; after, none of the first two and no overlap rows on these screens. Report only, unchanged: 90 px buttons in most lists. Files: `design/review/p3_text_sweep_2026-11-17/` (`sweep_before.csv`, `sweep_after.csv`, before and after pictures).

## Information standards, panel P4 (2026-11-17, Cameron)

Item 1, the week-over popup: before the player chooses Work the Weekend or Pay Party Dues and Go Home it now says what going home costs and pays: this week's dues (base for Party support, the share of the week's earnings, any National awareness relief), dues still owed from earlier weeks, staff wages, Funds now and after dues and wages, and, when Funds fall short, the shortfall, the Party support and standing penalties and the party backings that would be withdrawn, and that standing settles back. `GameState.week_end_preview()` works the numbers out with the functions that settle the week (`PartyDues.settle`, `overdue_penalties`, `party_backings`, `StaffLoyalty.pay_order` and `settle_wages`), and `tests/test_week_end_preview.gd` checks the preview against what `go_home()` then charges (Funds covered, dues short, wages short, awareness relief, dues holiday). Wording is draft Text rows `office.week_cost_*`. Shots: `design/review/p4_information_2026-11-17/item1/`.

Item 2, costs above the Funds limit: Draft a Bill and any Marketplace item priced above the Funds limit now say why they are greyed and what raises the limit. The draft button reads "Drafting costs 300,000円, more than your Funds limit of 100,000円, so you cannot afford it yet. Buy the Funds Cap Increase Petition in the Marketplace to raise the limit." (`DraftBill.refusal`, `Items.buy_refusal`; the petition is found by its Funds Cap Increase column, not its id). Text rows `draft.cost_over_limit` and `shop.funds_over_limit`, drafts for Cameron. Tests in `tests/test_week_end_preview.gd`. Shots: `design/review/p4_information_2026-11-17/item2/`.

Item 3, the Marketplace header: when Funds are at (or above) the limit the header now adds one line, in Cameron's wording: "Earnings exceed the approved limit. Request a Funds cap increase. Excess funds go to the parliament pension program." (Text row `shop.funds_limit_note`, draft.) In real play Funds are clamped to the limit, so "above the limit" in the review shots was a hand-set state. Test in `tests/test_week_end_preview.gd`. Shots: `design/review/p4_information_2026-11-17/item3/`.

Item 4, contrast: party names in their party colours now sit on a plate chosen per party (light or dark, whichever reads better), so the hues are untouched. Applied at the party title, the party picker, the Parties heading and the allies heading, and to the Scrutiny, Pleased and Annoyed icons in Details (a light plate behind each icon group). Measured from screenshot pixels: party names 4.6 to 15.5 to 1 (Butsutou 8.3, Yezo Heritage 15.5, Frontier 4.6, Five Point 5.6, Keizaijiyuutou 4.8, Country Initiative 5.7; target 4.5), Details icons 16.6 to 1 (target 3). New: `PartyLabel`, `IconPlate`, `PartyDisplay.plate_for`, tests `test_party_plate.gd` and `party_plate_test`.

Item 5, the win result: the two organization icons seen "behind" Taken care of were the battle screen's listening strip showing through the result panel (the panel is 85% opaque). The strip is now hidden once the stage is over. The question band was checked first with a capture 8 seconds later: it times out by itself (gone in the second shot), so it was left alone. Layout only.

Item 6, Staff Assignments items: the Office box note (`assign.office_hint`) now says that items which act at once (Printer, Shredder, Priority Inbox) are used from the Items row and take effect immediately; only Office-slot items placed in the box wait for Confirm. A Staff Assignments item opened in the Marketplace or Inventory pop-up now says "Use this on the Staff Assignments screen." (`item.refused.staff_screen`) instead of "This can't be used here.", and no longer shows the untrue "Takes effect immediately." line there. New `Items.is_staff_item`, with a test. Both are Text rows (drafts for Cameron).

Item 7, Election Strength: Cameron said no, so the eight bars stay as they are. Nothing changed.

## UI styles and End of Week Payments, panel P9 (2026-11-17, Cameron)

What is in, what is not. See `design/review/p9_ui_styles_2026-11-17/REPORT.md` for the acceptance table.

- **Framework (A1).** A `ui_style` cosmetic slot; a `UI Style` column on Cosmetic Packages and a new **UI Styles** tab (colours, fonts, radii per style, seeded from the proposal's tokens); `UiStyles`, `UiStyle`, `UiStyleTheme`; three theme overlays; three fonts added (Barlow Condensed Bold Italic, Shippori Mincho B1, Zen Kaku Gothic New, Latin subsets, SIL OFL; Japanese falls back to Noto Sans JP). Living Office is the default; the style is saved with the run.
- **End of Week Payments (A2).** The Office dues box is now one total of party dues plus staff wages with its two parts and the Funds on hand; a tap opens the breakdown (each person's wage, raised pay marked, what is still owed, Funds after paying, who goes unpaid and what it costs); the same breakdown shows in the week-over pop-up before the choice. `WeekPayments` (pure) calls the same functions the week end settles with; `tests/test_week_payments.gd` checks the preview against the settlement line for line, including raised pay and a shortfall. Five old Text rows retired through the workbook.
- **Living Office, battle seats (A3, first part).** Seats in a semicircle for a room of people (20 seats of 5, rows 12 and 8, Balance rows `UI Style: Seat Count` and `UI Style: Seat Outer Row Percent`); a continuous arc, filled like the regular bar, for the press tone and percentages (Cameron's note).
- **The hand (all styles).** The cards overlap so every card of 3 to 6 shows; no sideways scroll needed.
- **Buying and switching (B3).** A Marketplace **Office styles** tab (swatch, description, state, unlock with a reason when refused, use this style), a row in Administration › Appearance and Music; Broadcast and Woodblock cost 1 XP each (placeholder, for playtesting).
- **Round 2 (Cameron's picks: Living Office first, rooms placed by Claude, Woodblock plaques):**
  - **Room objects.** In Living Office five Office buttons (Events, Reputation and Results, Promises, Office Management, Marketplace) become lamp pins on the picture, placed from a new hand-written `office_hotspots` key in `data/art.json` (one set for `OFFICE`, one for `OFFICE_UPGRADED`, fractions of the screen). They are the SAME buttons, moved, so every name, count and refusal reads the same; each pin is 122 px tall with its label always showing. The Start button is the paper docket card. The positions are Claude's first placement for Cameron to adjust. Labels are the destination names (the mockup's "Phone ·" object words would show different text in one style).
  - **Levels as manila folders** (Living Office): the first room's picture, the name, the hours (shown under every level's name in every style) and the button or the reason it cannot start; a folder that cannot be started is dimmed.
  - **Intent tag.** The opponent's line ("Attacking · -1 to -2") is a red pill (Living Office), a square tag (Broadcast) or a vermilion tag (Woodblock).
  - **Speech-bubble cue** (Living Office): a paper bubble in dark ink, no gold lines, same timing and tap to skip. **Hanging-scroll cue** (Woodblock): paper between two rods. Broadcast keeps today's band with its gold lines.
  - **Woodblock plaques** replace the halo: each label carries a light paper plaque, so dark ink reads over a picture.
- **Finishing the design (Cameron: "Finish this design first").**
  - **Broadcast Office:** the Start button is a gold slanted bar; Events, Promises, Office Management and Marketplace are a 2 x 2 grid of navy tiles with a gold edge; Reputation and Results is a wide bar with Administration beside it; the name is a slanted lower-third with a gold rule and the narration a strip with a red edge.
  - **Woodblock Office:** the Start button is an indigo plank with a red seal edge; the six destinations are a 3 x 2 grid of paper plaques with indigo tops; the name is a cartouche with a red offset shadow; the calendar and payments boxes have red seal edges.
  - **Levels:** Broadcast rows are schedule strips with a gold hours chip and the level's picture; Woodblock rows are print cards with a framed picture and a red hours seal.
  - **Battle:** room and turn plates and the End Turn button per style (amber pill and rounded plates in Living Office; slanted gold bar and plates with a gold rule in Broadcast; indigo plank and cartouches in Woodblock).
  - **Card fan:** Living Office tilts the hand's cards a little about their bottom centre.
  - **Text sweep in all three styles.** `tools/text_sweep.sh` takes `SWEEP_STYLE`; `tools/verify.sh` runs it for Living Office, Broadcast and Woodblock. It found a sideways scroll in Broadcast's levels list and a broken party name in Woodblock's Floor Vote, both fixed.
  - Everything in the Broadcast, Woodblock and Living Office mockups is now built, except the pieces listed in the report (folder-divider tier tabs, hours rings, picture previews in the styles shop).
- **Review of P9 (Cameron's panel), answered.**
  - **Blocker fixed:** the +/-/0 marks over the organization icons carried Woodblock's paper plaque, hiding the icons while a card was held. Marks now carry no plaque (`test_org_marks`, `org_marks_test`, which fails without the fix).
  - **Built (Cameron: "build all of them"):** Woodblock's 攻/守/得 intent seal (drawn, follows the opponent's move); Broadcast's gold diagonal between the characters; a docket card in every style (title, "N hours left this week", a folder and chevron in Living Office, a chevron in Broadcast, a red 行 seal in Woodblock); Living Office's payments tray (Funds left, payments right); Woodblock's ledger lines with dotted leaders; tier headings as tabs (a divider tab, a gold chip, a stamp) and a styled Draft a Bill tab; the hours left at the top of the Levels list.
  - **Hand (Cameron: raise the touched card):** a touched or held card rises 44 px and is drawn over its neighbours, so its full face and name can be read (`hand_raise_test`). The hand no longer clips, so raised and tilted cards show in full.
  - **Styles are bought in the Marketplace only (Cameron's pick):** Administration > Appearance and Music only switches between owned styles; its row is "Office styles", the same as the tab.
  - **Smaller:** a mark at the threshold on the seats; "1 of 2" and "Turn 1 of 10" use no-break spaces so the number is not left alone on a line; organization icons get a dark backing (Broadcast's measured 2.7 to 1, now 3.7 or more); a level that cannot be started dims only its picture, so the reason on its button stays at full strength.
  - **Evidence added:** week-end pop-up, a Levels list late in the week with levels that cannot start, a touched-card moment, and icon contrast per style measured from pixels.
- **Hour rings (Cameron: "Build the hour rings").** In Living Office each level row has its hours in a ring at the right of the folder: amber when the level can be started, red and tilted when it cannot (the reason stays on the button). The ring holds the same "N hours" line every style shows, moved rather than rewritten, so the same-information rule holds. Test: `style_elements_test`.
- **The last gaps closed (Cameron: "Finish the remaining gaps, use a screenshot for the preview").**
  - **Styles shop previews are real screenshots** of the Office in each style (`assets/ui_styles/preview_<style>.png`, see its README to retake them), replacing the colour swatches.
  - **Room-object words on the Living Office pins** ("Phone", "Bookshelf", "Notice board", "Front desk", "Errand list"): a small label of its own above each destination, so the button still reads only the destination. The parity test lets this one label through, as the room metaphor's decoration.
  - **Draft a Bill is a dashed tab** in Living Office: a dashed frame drawn over a paper tab (`StyleMarks.DASHED_FRAME`).
  - (Corrected later: five mockup elements are still not built; see the review follow-up below.)
- **The intent line is a pill, coloured for the opponent's party (Cameron, 2026-11-17).** In every style the opponent's intent ("Attacking · -1 to -2") is a floating pill as wide as its words (it was a full-width band). Its fill is the opponent's party colour when the opponent has a party that is not the player's; with no party, or the player's own party, it is the default red, `intent_default` in the UI Styles tab (#8C1D2F, a deep crimson). That default is held well apart from Keizaijiyuutou's red (255, 0, 0): `test_intent_pill` requires a distance over 100 from it and over 55 from every party colour. The ink is light or dark, whichever reads (4.5 to 1 or better on every party colour). It follows the opponent who is speaking, so each floor debater gets their own party's colour. New: `IntentPill` (rules), `test_intent_pill`, `intent_pill_test` (every style, four cases, read from the style box and the rendered pixels).
- **Review follow-up (all minor).** The report said nothing from the mockups was missing; five elements are: Woodblock's wave pattern and framed print, Broadcast's split character cut-ins, Living Office's page-a-day calendar and narration bubble. The report now lists them. The opponent was two colours (party-coloured pill, red seats and bar); the seats and bar now use the pill's colour, with a thin light ring on each seat. Every shot was retaken (three stale Living Office "short" Office shots and three stale "can't start" Levels shots among them). New tests: `hand_input_test` (a tap on a raised card still opens the zoom, a drag still plays it, the card settles) and, in `intent_pill_test`, the pill's text contrast for every party colour and no party, in every style.
  - Icon backings now follow the icon: a dark plate behind a light organization icon and a light plate behind a dark one (`IconBacking`, `test_icon_backing` over every organization icon), after a single dark backing left some icons at 1.8 to 1. Seats get a ring chosen the same way (yours 6.1, undecided 4.9, opponent 7.0 against it).
- **The five remaining mockup elements, built (Cameron: "build all five now"; the calendar adopts Era and Ainu).**
  - **Living Office page-a-day calendar:** a tear-off page with a red header strip (the weekday), the date and hours on paper, and a curled corner. It reads the same sources as the square, `GameState.calendar_date_text()` and `calendar_weekday_text()`, so it shows plain dates (Monday 月曜日 / 18.10.01), **Era** years (月曜日 / 平成30年10月1日) and the **Ainu** form (クンネチュプ / 2018.ウレポク.01) exactly as the square does; a long date wraps inside the page. `style_elements_test` checks all three against the calendar's own text.
  - **Living Office narration bubble:** the Office narration is a rounded paper bubble in dark ink with a tail toward the protagonist. A theme on the bubble gives every line, including lines added later, dark ink (a first version left late lines in light ink on paper; a check now fails on that).
  - **Woodblock wave (seigaiha) band** along the foot of the Office and the battle, drawn behind the content so it never covers text, and the **framed print** (indigo frame, paper mat, red offset shadow) round the Office portrait and the battle's character area, with the characters breaking its lower edge.
  - **Broadcast split cut-ins:** two slanted shots behind the characters, yours in blue and the opponent's in their pill colour, divided by the gold diagonal with gold rules top and bottom.
  - All are drawn marks (`StyleMarks`): no art files, no new words, so the same-information rule holds.


## 2026-11-17: A held card no longer covers the Guard and Gaffes counters

- While a card is held it rises only as far as just below the Guard and Gaffes counters, in every style and screen shape. Playing it still needs the same drag distance. No rule or number changed.
- `hand_input_test` now checks mid-drag that the card does not overlap either counter. The nine mid-drag battle shots in the P9 review folder were retaken.

## 2026-11-17: Woodblock status labels get the same plates as the room and turn labels

- In Woodblock, the speaker line, the threshold line, the tally, Guard and Gaffes now sit on paper plates with an ink edge and a vermilion offset shadow, like the room and turn plates at the top. The plates and their shadows are 10% see-through. The Inventory and Details buttons and the other styles are unchanged. No words or rules changed.

## 2026-11-17: A party-colour halo shows when a drag is past halfway

- Once a held card has been pulled halfway to the distance that plays it, a glow and outline in the player's party colour fade in behind it, reaching full strength when letting go would play the card. It disappears on release. Purely visual: no rule or number changed. Shots: `*_battle_2340_halfway.png` in the P9 review folder.
- `hand_input_test` checks there is no halo before halfway, some at 80% of the pull, and none after release.

## 2026-11-18: New Game screen: swipe strips for difficulty and theme, even portraits; marketplace and coupon fixes

- **New Game screen:** the three difficulty buttons (their descriptions removed) are now square buttons in a strip you swipe sideways, and beside it a second strip does the same for the display theme (Living Office, Broadcast, Woodblock). Picking a theme restyles the screen at once and the choice carries into the run: the chosen style is free here, owned from the start and equipped. A back-out from New Game in Administration restores the run's own style. Rules unchanged; the XP prices in the Marketplace stay.
- **Portraits:** the four protagonists are cropped to the visible figure and held to one height, so none looks smaller.
- **Party names:** Keizaijiyuutou (pure red) now sits on the light plate (3.6 to 1) instead of black; the plate rule is 3 to 1 on the light plate and 4.5 to 1 on the dark one. The party colour itself is untouched.
- **Rhetoric Training coupon:** Learn it says "Free" instead of an XP price (nothing was ever charged).
- **Marketplace:** an item above the Funds limit shows a greyed button reading "Insufficient Funds", not the long sentence. The header note about the limit is unchanged.
## 2026-11-18: A held card stays on top of its neighbours

- Pressing a card raised it above the others, but the moment the drag began it dropped back underneath the card on its right (starting a drag releases the press, which reset its layer). A held card now keeps its place on top until it is dropped. Visual only.
- `hand_input_test` now checks mid-drag that no neighbouring card is drawn over the held one (it fails without the fix).

## 2026-11-18: Every card takes two taps

- A card that would move organisations already took two taps (the first raised it and showed the listening strip, the second opened it); a card that moved nobody opened at once, which read as inconsistent. Now every card takes two taps: the first raises it to the front and selects it (with the organisation preview when it has one), the second, or Read, opens the popup (Cameron's choice, 2026-11-18). No rule changed.

## 2026-11-18: Battle bars: seats for people, a continuous arc for everything else

- The stage data says which battles measure a share (Bar Value Kind "Percentage": 187 stages, such as Favorability, Support, Appeasement, Consensus and Media Ambush's Press tone), but the code looked for a flag nothing ever set, so every shared-pool battle drew seats and none showed a percentage. It now reads the data.
- Living Office draws seats only where the bar counts people: Floor Debate and the four special committees. Percentage battles, the TV and radio debates (viewer interest) and the press conference (a single tone score) draw the continuous arc that fills like the plain bar. Those battles now also read in percent ("80% to advance", "You 30% · Undecided 25% · ..."). Other styles' bars are unchanged.
- `test_bar_drawing` pins it: exactly five combat stages draw seats.

## 2026-11-18: Your side of the battle bar is your party's colour

- The player's share of the bar (seats, arc and the straight bar in Broadcast and Woodblock) is drawn in the colour of the player's party, as in the demo. A player with no party keeps the usual blue. The opponent's side keeps its own rule (their party's colour, or the default crimson when they have no party or share yours). Visual only.

## 2026-11-18: Broadcast and Woodblock draw the semicircle too

- Every style now draws the battle bar as the semicircle (seats for Floor Debate and the special committees, a continuous arc for everything else), each in its own look. **Broadcast:** angular facets with slanted divisions, gold along the outer and inner rims (the bar's gold top and bottom), diamond seats edged in gold. **Woodblock:** a printed band with an ink edge, a vermilion offset shadow and ink division lines, printed discs for seats with the same shadow. The caption and the readout are centred and sized to their words, so Woodblock's plates no longer run across the arc. Visual only; the numbers and the straight bar code are unchanged.

## 2026-11-18: Polish: symmetrical Broadcast arc, longer card pull, no jolt, bars name their metric, New Game strips

- **Broadcast arc:** both feet are now mirror images (the right foot ran flat while the left leaned), and the inner gold rim stops at the leaned ends.
- **Card pull:** letting go plays a card once its bottom edge has been pulled up to halfway up the screen (never less than the old 220 px). The held card follows the finger all the way, so the Guard and Gaffes counters are drawn above it instead of the card stopping beneath them.
- **No jolt:** the held card used to leap by the lift distance (about 30 px) as the drag took over from the press; it now follows the finger from where the lift begins.
- **Battle bars name their metric:** the row under "80% to advance" says what it measures (Favorability, Appeasement, Seats...), unless the sentence already does.
- **New Game screen:** the difficulty and theme squares share their half of the row, so they fit with no scrolling and no cut-off, and the buttons' outlines are the title screen's gold.

## 2026-11-18: Bar caption on two rows; one chip for every organization icon

- **Bar caption** (Cameron): "[Number] of [Metric]" on one row and "to Advance" or "to Win" on the next, inside the arc: for example "80% of Favorability" over "to Advance". It replaces the separate metric line added earlier today. Text rows `bar.amount_of_metric`, `bar.to_win` and `bar.to_advance` (the last two now hold only "to Win" and "to Advance").
- **Organization icons** (Cameron): every icon in the battle's listening strip sits on the same light chip at 50% see-through, instead of a light or dark chip chosen per icon. The seat ring's per-colour rule is unchanged.

## 2026-11-18: Question text audit; Guard and Gaffes dim again; bar grammar

- **Questions unreadable:** on the Office Hours visitor, member visit and lobbyist trade screens the question sat in light ink on the light lower panel (measured 1.0 to 1.2 to 1: invisible in Living Office and Broadcast; Woodblock's own plaque hid it). It now sits on the style's plate (13 to 1 and better, measured from pixels). The visitor, member or lobbyist also says the question aloud as a cue, as every other spoken line is; the cue gives way to their reply when an answer is picked.
- **Guard and Gaffes at full brightness through the end-of-stage fade:** my "counters above the held card" change left them drawn above everything all the time. They now rise above the card only while a card is held, and dim with the rest of the screen otherwise (a check in `hand_input_test`).
- **Bar grammar:** "of" read wrongly for most bars. The first row is now "[Number] [Metric]" for a count or a share ("51 Seats", "20 Members", "80% Favorability") and "[Number] points of [Metric]" for a score on a scale ("55 points of Press tone", "65 points of Viewer Interest"); the second row is "to Win" or "to Advance". Text rows `bar.amount_metric` and `bar.amount_points` replace `bar.amount_of_metric`.

## 2026-11-18: Cues stay up 1.5 times as long; a cue blocks the buttons behind it

- **Longer cues** (Cameron): every spoken line stays on screen 1.5 times as long (Balance "Cue: Hold Multiplier", 1.5, on top of reading time plus the extra hold). The slides in and out keep their speed.
- **Click block** (Cameron): on the question screens (Office Hours visitor, member visit, lobbyist trade) the tap that dismissed a cue also pressed the choice behind it. While a cue is up, and for 0.35 s after it goes (Balance "Cue: Click Block Grace Seconds"), every tap on those screens is swallowed. Tapping the cue still dismisses it. In a battle the hand and End Turn stay usable while a line is up. `cue_block_test` taps with real clicks and fails without the block.

## 2026-11-18: Bar caption on one row under the arc; a no-effect card shows 0 on the organization icons

- **Caption** (Cameron): the two-row caption covered the arc (Woodblock's plate sat over its feet). It is now one row under the arc, above the figures row: "65 points of Viewer Interest to Win". The arc is never covered, in every style.
- **Organization icons** (Cameron): a card that moves no organization now shows a 0 on every listening icon when it is selected, as a card that moves some shows its changes. (The two-tap rule had left such a card with no marks at all.) `org_preview_test` checks it.

## 2026-11-18: Brand B: app icon, boot splash and start screen (panel P10)

- **Brand B, "The Assembly Seal"** is the brand: the icon, the boot splash and the start screen look the same whichever UI style is owned (the style is saved with the run; there is none before Continue). Card fronts and backs are untouched.
- **Assets:** `tools/brand/export_brand.gd` rebuilds every PNG in `assets/brand/` from the SVGs in `design/brand/source/` (the 1024 render matches the reference to within 22 of 255 on any pixel): the store icons, every iOS size Godot 4.5.1 reads, Android's legacy and adaptive layers (the seal inside the 66% safe circle, plus the monochrome layer), the splash seal, the start screen's wave band and the Google Play feature graphic. `tests/test_brand_assets.gd` checks them.
- **Project:** the icon, the version (0.1.0, a placeholder number) and the boot splash (the seal on washi) are set. Android and iOS export presets are in `tools/brand/export_presets.example.cfg` (copy to `export_presets.cfg`, which the repo ignores), with a placeholder package name and the short name "Coliseum".
- **Font:** the start screen and the feature graphic are set in **Antaka Brush Display** (Cameron's choice after seeing the start screen in every custom font), with Noto Sans JP behind it, so the 蓮物語 in the footer is drawn by the Japanese font.
- **Start screen:** rebuilt as bands, a framed print of the `TITLE` painting, a paper title plate with the seal, three buttons and a footer, over waves. Only the print flexes (shorter screens and Large text shrink it). Behaviour is unchanged; words are Text rows (`intro.title_top`, `intro.title_bottom`, `intro.tagline`, `intro.footer_mark`, `intro.version`). `intro_brand_test` measures contrast from pixels.

## 2026-11-18: The Promises button stays in its place (playtest)

- **Bug** (Cameron's playtest, Woodblock): with a promise open, the Promises tile was right after a level, but after buying the Funds cap increase and returning to the Office it floated up over the End of Week Payments box, leaving a gap in the grid. Cause: whenever the Office page changes height (here, the report gained a line) it re-fits itself, and that re-fit still wrote a bottom offset meant for the button's old corner spot above the payments box. In Woodblock and Broadcast the button is now a grid tile, so the write dragged it about 360 px up (Broadcast showed it already on the first view). Living Office had the same stray write: its Promises pin sat about 140 px higher than the room layout puts it.
- **Fix:** that corner spot is applied only while the button is still in its old corner holder (`_pin_promises_above_dues` in `OfficeScreen`); a grid tile or a room pin is left to where its layout puts it.
- **Test:** `promises_placement_test` builds the Office with an open promise in all three styles, grows the report a line, switches the compact layout on and off, and re-fits; the button may not move (and in the grid styles must stay inside the grid). It fails on the old code with exactly the playtest's jump.

## 2026-11-19: Built-in problem reporting (hold three fingers, or both volume buttons)

- **What it does** (Cameron's request): from any screen, hold three fingers on the screen for two seconds, or hold both volume buttons for two seconds (Android). A ring fills while you hold. The screen freezes; circle the problem with a finger (or skip), pick *Looks wrong, Doesn't work, Unclear wording, Too hard or too easy* or *An idea*, add an optional note, and save. The report text is copied to the clipboard and a zip is written. Cancel at any step saves nothing. The Administration menu says how (two Text lines; the volume line shows on Android only).
- **What a report holds:** a picture of the screen (and a copy with the circle), the screen name, display style, text size, phone model, screen and safe-area size, the run's week, hours, Funds and level, the last 60 things done (screens, buttons, taps), any errors the game noticed, layout faults found, which control was under the circle, and a compressed copy of the save so the run can be reloaded. It holds no name, email or device ID, and the game makes no network call; the form says so before saving.
- **The black box and crashes:** the game keeps the last 60 actions and the engine's errors in a small file. If the last session ended without closing (a crash, a freeze and a kill), the next start offers "Save a report about it". A script error shows a brief line ("The game noticed a problem...") at most once a minute.
- **Layout watch:** a moment after each screen and button press the game checks for a button outside the box of the group that holds it (the Promises tile that jumped over the payments box), off the screen, or on top of another button; a fault seen on two looks a second apart goes into the black box. `tools/text_sweep.gd` runs the same check on every screen (about 400 screen-views, none found), and a button outside its group now fails the sweep.
- **For the developer:** `python3 tools/read_report.py <pasted report>` prints it and unpacks the save; `--install` drops the save where the game reads it, keeping the existing one.
- **Numbers (Balance, "Report: ..."):** Enabled 1, Hold Seconds 2, Hold Fingers 3, Action Log Length 60, Layout Watch 1, Max Saved 10, Max Paste Characters 120,000. 32 Text rows `report.*` (Claude's draft).
- **Not tried yet, so please check on the phone:** that the Android volume buttons reach the game (tested with synthetic key events only; iOS cannot pass them on), that a three-finger hold is not taken by the phone's own gestures, that the touch circle feels right, and that the zip can be written to Downloads (without that, the pasted text still carries everything but the picture; a share-sheet plugin would be the smooth route and needs your approval as a dependency).

## 2026-11-19: A card plays when its middle reaches the bottom of the battle bar; Guard and Gaffes stay under the card

- **Where a dragged card plays** (Cameron, from a screenshot): letting go plays a card once its **middle** has risen to the bottom of the battle bar's semicircle, instead of its bottom edge reaching halfway up the screen. On the standard screen that is a pull of about 590 px instead of about 930. The line is read from the bar itself (`SupportBar.bottom_y`, handed to every card by `HandPresenter`), so it follows the bar on a shorter screen. The old rule stays only for a card shown outside a battle. The halo and the ready tint still scale to the new distance.
- **Guard and Gaffes** (Cameron): the two boxes are back to ordinary drawing order, so the held card covers them (as it already covers Inventory and Details), instead of my earlier change that drew them above it. They dim with the rest of the screen when a stage ends, as before.
- **Checks:** `hand_input_test` (all three styles) now measures the pull from the card's middle to the bar's bottom, that a drag short of it plays nothing, that the card's middle ends at the line, and that the boxes are under the held card. A picture of each style at the play point is in `design/review/card_play_spot_2026-11-19/`.

## 2026-11-19: Card playtest: icons answer a press; popups over raised cards; the top card takes the tap

- **Organization icons on press** (Cameron's playtest): pressing a card used to raise it but leave the organization icons blank until the card moved. They now show what the card would do the moment it is pressed. A tap leaves the card selected and the marks showing; a press slid off the card leaves the icons blank again.
- **Popups above raised cards:** a raised or selected card (z 2 to 4) was drawn over the Details panel, the card zoom and the outcome panel (z 0). Every popup, the Overlay class and those three battle panels, now draws at z 10, above a raised card and below the cue banner (z 50).
- **The Read button of a raised card** (Cameron's playtest): the hand's cards overlap, and a click goes to the last card in the row that covers the point, whatever is drawn above it. With a card raised over its right-hand neighbour, pressing the Read button (which the neighbour overlaps) opened the neighbour instead. A card is now hit only where no card drawn above it covers the point (`CardView._has_point`), so the tap reaches the card on top. This holds at any overlap, so the overlap itself did not have to change.
- **Overlap ("overlap only the last third", Cameron):** a standard hand is 5 cards in 995 px; each card is 336 px wide and now shows 165 px (49%) of itself. Showing two thirds of each card (overlapping only the last third) needs the cards about 19% smaller (271 px). A picture of both is in `design/review/card_overlap_2026-11-19/`; not built, waiting for Cameron's choice.
- **Checks:** `hand_stack_test` (new, two styles, real clicks): the icons show on press and clear after a slide-off; the raised card's overlapped part opens the raised card; each popup is above a selected card. All three failed before the changes.

## 2026-11-19: The hand overlaps only the last third of each card, and scrolls sideways

- **Overlap** (Cameron: current size, a horizontal scroll is acceptable): each card now shows its left two thirds (about 224 px of 336) instead of about half, so the cost, name, picture and most of the effect read, and the Read button sits clear of the next card. Cards keep their size. The overlap is Balance "Hand: Card Overlap Percent" (33).
- **A hand of 3 or 4 cards** still fits the row and is spread to fit (the overlap is a third or a little less). **A standard 5-card hand** is 231 px wider than the row, so it scrolls sideways: the gold bar above the hand shows where you are, a finger drag on the cards scrolls (drag right to bring the cards on the right into view, as everywhere in the game), and a card that is tapped while part of it is past the edge scrolls fully into view, so its Read button can be pressed. A card past the row's edge runs on to the screen's edge, which reads as "more this way".
- **Checks:** `hand_visible_test` now checks each hand size in all three styles (spacing, nothing hidden, a scroll only when the hand does not fit, every card reachable); `hand_stack_test` adds a sideways drag that scrolls without playing a card and a tap on the half-hidden last card. Pictures are in `design/review/hand_third_overlap_2026-11-19/`.

## 2026-11-19: Resign is confirmed by holding the button for five seconds

- **Hold to resign** (Cameron): the Resign button used to resign the instant it was pressed. It now has to be held. From the press the screen darkens from its outside edges inward and is fully black after 5 seconds (Balance "Resign: Confirm Hold Seconds"); holding all that time is the confirmation, so a stray tap does nothing. Letting go, sliding off the button or a drag that takes the press stops it and the screen lightens again in a moment. When the hold completes the run ends exactly as before (the Resign screen in two parts).
- **Words:** the button reads "Resign (hold 5 seconds)" and a small line under it says "Keep holding while the screen darkens. Let go to stop." (Text rows `office.resign`, `resign.hold_hint`; Claude's draft).
- **How:** `ResignHold` (a child of the button) draws a full-screen veil with a small shader on a canvas layer above every panel; the veil never takes a touch. The darkening maths (`ResignHold.shade`) is tested without a screen; `resign_hold_test` holds the real button: a tap does nothing, half a hold darkens the corners and then lightens, nothing happens at 4.4 seconds, the full hold resigns. Pictures at 0, 25, 50, 75 and 95 percent are in `design/review/resign_hold_2026-11-19/`.

## 2026-11-19: Crisis levels: recovery cancels them, the warning is saved, a full week is overridden on purpose

From the two-offices audit (`design/review/p11_two_offices_audit_2026-11-19/forced_and_dated.md`). Cameron decided three things; Claude made the changes.

- **A crisis that recovers cancels its level** (Cameron): when Constituency support (Town Hall) or Party support (Steering Committee) climbs back above its line, the waiting level is dropped: a countdown still running, or a level already at the top of the list, and a forced start with it. Before this the Office said "Constituency support has recovered." and the level arrived anyway. Falling in again starts a fresh countdown. A special level the player is already playing is untouched (its own end clears it). Code: `GameState._cancel_special()`, called from `_check_town_hall()` and `_check_steering_committee()`.
- **A crisis overrides a full week** (Cameron: left as it is, now on purpose): a forced Town Hall or Steering Committee starts at once even when the work week has no hours left, and its hours stop at the cap, so it costs nothing then. Written into `GAME_SYSTEMS.md` and pinned by two tests so a later change is deliberate.
- **The crisis warning is saved:** `pending_trigger_alerts` is now in the save. It was left out, so closing the app between a stage and the Office lost the warning. It is still cleared once the Office has shown it.
- **Checks:** `test_special_levels` gains 10 tests (recovery before the delay, after it is due, the Steering Committee, only its own level, a fresh countdown, a special level played to the end, the full-week override and its hours, the saved warning); `test_save_load` round-trips a warning. The recovery tests fail without the change.
- **Also:** a blank line before the previous section's heading.

## 2026-11-19: EV47 opens on a Monday, and its district choice becomes a Capitol one

From the two-offices audit: a Decision! event (today's Dated trigger) will move the player to the Capitol and open the week, so EV47 (the Prime Minister's Opening Address) had two things that did not fit. Cameron chose the fix; the wording is Claude's draft for Cameron to rewrite.

| What | Before | After |
|---|---|---|
| On Date | 18.10.09 (a Tuesday) | **18.10.08** (Monday, the first thing in the second week) |
| Choice C | "Keep your appointments in the district instead" | "Skip it and work through committee papers" (a sincere Capitol option, the same length as B; Party support -1 unchanged) |
| Choice C result | "The chamber is full without you. Someone in the party notices." | "You clear a stack of committee papers. The chamber is full without you, and someone in the party notices." |

- **Checks:** `test_events` now checks the address is not due on Friday 18.10.05 or the weekend, is due on Monday 18.10.08 and plays once, and that none of EV47's three choices names the district; `event_driver` (real clicks) follows the new date. Only the Events and Event Choices sheets changed in the workbook.

## 2026-11-19: The level briefing shows the level's end-of-level bonus

From the two-offices audit's finding that 93 of 114 levels pay a bonus when won (74 a meter or XP bonus, 69 organization standing) that no briefing said first, against Information Standard 1. Cameron approved the outline ("Show all of it", under Total Rewards, the full range on each chip). Pictures: `design/review/level_bonus_build_2026-11-19/`; the outline is `design/proposals/LEVEL_BONUS_BRIEFING_OUTLINE_2026-11-19.md`.

- **The block:** under "Total Rewards", a heading ("Level Bonus (paid if you win the whole level):"), one bullet for each of Reputation, Constituency support, Party support, XP Growth and Funds (a range such as "+1 to +2" when it is one), then "Standing with organizations:" and one chip per organization showing its range ("+2-4", "0-1"). A level that pays no bonus shows none of it. Funds and XP are after the Campaign Pressure, the same scaling the payout uses.
- **One source for the payout and the preview:** the new `LevelBonus` (rules) says which Levels columns are the bonus; `GameState._apply_level_bonus_win` now reads them from it, in the same order as before, so the random rolls are unchanged. `LevelBonusView` builds the rows; `OrgChip.make` takes an optional label (in a smaller font) for a range.
- **Words:** five Text rows (`briefing.level_bonus`, `briefing.level_bonus_orgs`, `briefing.xp_growth_range`, `reward.delta_range`, `reward.chip_range`), Claude's draft for Cameron to rewrite. The briefing's "nothing pays out yet" line no longer shows for a level whose only reward is its bonus.
- **Not previewed** (nor are they in the rooms' rewards): backings the player owns, a Funding Freeze, and standing other organizations pass along. The Funds ceiling is not applied either (at Standard, LV80's bonus alone is 96,000 to 144,000円, over the 100,000円 ceiling). **That is intended (Cameron, 2026-11-19):** a level can reward more than the ceiling and the excess is lost; the player buys the ceiling increase and chooses which levels to take, and when, so the briefing shows the whole amount.
- **Checks:** `test_level_bonus` (11 tests, including every payout of every level on every Campaign Pressure landing inside its preview, 12 rolls each; it fails if the preview is narrowed); `level_bonus_test` (real clicks: LV11 shows the block in order with three chips and their ranges, a level with no bonus shows none; it fails with the block removed); the text sweep already opens LV04's briefing, which has a bonus, at every text size and style.

## 2026-11-19: Draft office tags for the 167 visitors

From the two-offices audit: Office Hours is an Either level (it is held at both offices), but constituents belong to the District and fellow members and party people to the Capitol, so the visitor draw will need each visitor to carry an office. Cameron asked for a draft. **Claude's draft for Cameron to correct; nothing in the workbook or the game uses it yet** (there is no Location column until the two-offices build).

- **What:** `design/proposals/visitor_office_tags_2026-11-19/`: `visitor_office_tags.csv` (one row per visitor: proposed office, confidence, reason), `README.md` (method, the visitors to look at, three open questions) and `make_tags.py` (rebuilds the CSV from `data/visitors.json` and `data/boosters.json`).
- **Result:** District 128, Capitol 23, Either 16. Confidence: 114 high, 41 medium, 12 low (the low ones are left Either: lobbyists and people whose title and organizations disagree).
- **Method:** the title's words, and which kind of organization the visitor's reward and penalty touch (Party and Members of Parliament lean Capitol, Constituency organizations lean District); "Constituent" is always District, per the spec. Both agreeing is high confidence.

## 2026-11-19: Ten Capitol events, EV95 to EV104

From the two-offices audit: of 65 Random events, 37 were district casework and only 14 were Capitol, so once the Capitol is its own office its event pool would be thin. Cameron asked for about ten more. **All wording is Claude's draft for Cameron to rewrite.** Workbook rows only: no mechanic, no schema change, and no Location column (that waits for the two-offices build; each event's intended office is in the table below).

| ID | Title | Hours | Weight | Needs National awareness | Organization it touches | Intended office |
|---|---|---|---|---|---|---|
| EV95 | A Committee Clerk Needs a Signature | 1 | 6 | none | Members of Parliament | Capitol |
| EV96 | A Member From Another Party Asks You to Co-Sign | 1 | 5 | 10 | Members of Parliament | Capitol |
| EV97 | The Press Gallery Wants a Word After the Vote | 1 | 6 | 15 | National Media | Capitol |
| EV98 | A Lobbyist Leaves a Gift Basket | 1 | 5 | none | Chamber of Commerce | Capitol |
| EV99 | The Session Runs Late | 2 | 6 | none | Candidate Selection Committee | Capitol |
| EV100 | The Party Faction Invites You to Lunch | 2 | 5 | none | Party Faction, Party Headquarters | Capitol |
| EV101 | A Budget Annex Arrives Without a Summary | 2 | 5 | none | Taxpayers' Alliance | Capitol |
| EV102 | A School Group Visits the Gallery | 1 | 5 | none | Students United | Capitol (constituents visiting the Assembly) |
| EV103 | A Rival's Aide Offers to Compare Notes | 1 | 4 | 20 | Members of Parliament | Capitol |
| EV104 | The Labor Federation Asks for a Seat at the Table | 1 | 5 | none | Labor Federation | Capitol |

- **Built like the nearest existing event** (EV54, EV55, EV61): Random, Weekday, three choices (A engage, B send a staffer, C a careful middle path, four of them with a promise) and a **Decline** row. The Decline rows are computed from the content guide's rule (1.5 times what sending staff gives up against accepting, rounded half up; standing and awareness only, never XP or Funds) so they are not hand-set. Sending staff uses the Policy Research Assistant, or the Media Spokesperson for the press event, and greys out with "No staff hired" when nobody is hired.
- **Canon:** no new people, parties or committees. The only bodies named are the Ministry of Finance and the Candidate Selection Committee, both already in the data; organizations are existing ones.
- **Next free event ID is now EV105** (`CONTENT_GUIDE.md`); the data snapshot is 97 events.
- **Checks:** `python3 tools/export_data.py` "No errors" (the wording snapshot refreshed for the 10 new Decline lines); only the Events, Event Choices and Text sheets changed.

## 2026-11-19: Scripted edits can no longer corrupt a file the way two tests were

- **What went wrong (twice):** a script cut a block out of a file with `text[text.index(first):text.index(last)]` and then called `text.replace(block, new)`. When `last` came before `first`, the block was empty, and Python's `replace` on an empty string puts the new text between every character. The first time it mangled `hand_visible_test.gd`; the second, `event_driver.gd`, whose click test then hung and made a verify run time out. Both were caught and restored from git, and nothing broken was ever committed.
- **The fix:** `tools/safe_edit.py` with `replace_once` and `replace_block`. They refuse an empty search text, a search text that is missing or occurs more than once, a block whose markers are backwards or ambiguous or too long, and an edit that gives the wrong length; a refused edit leaves the file untouched. `python3 tools/safe_edit.py --selftest` checks all of that, including the original mistake, and `tools/verify.sh` runs it first thing.
- **The rule:** a "Scripted edits" note in `CLAUDE.md` section 14: use the Edit tool or `safe_edit.py`, never a slice followed by `replace`. The two docs, the verify step and this note were themselves written with `safe_edit.py`.

## 2026-11-19: The level briefing is redrawn (P12)

The panel that opens from the level list ("Go in, or Back") was rebuilt from the P12 package. **Cameron's choices: the top of the screen follows Template A (header, purpose, week, totals, organizations) and "Rooms, in order" follows Template B (a timeline with one block per room); the new Text rows were added with his corrections ("paid when you win the level", not "win all"); loss costs are left out for now.** The branch is `panel/p12-level-preview`; it is not merged.

| Part | What it is now |
|---|---|
| Header | The level's name, "Tier N · N rooms", an hours badge (a tilted vermilion seal in Woodblock, an amber ring in Living Office, a gold slanted chip in Broadcast), the purpose line (a staff member's, or narration when no staff is hired), and the week as a bar with "This week: N hours left" and "N left after this level" |
| "If you win every room" | A tile for each meter in the fixed order, then XP Growth and Funds, with the level bonus as a small line under each ("+1 to +2 bonus"), and a dashed note: each room pays when you win it, the bonus when you win the level (a level with no bonus says only the first half) |
| "Organizations, if you win" | Icon, name and range for each organization the bonus touches; the whole card is absent when there are none (45 of 114 levels) |
| "Rooms, in order" | One block per room, a number square, name, kind and hours ("Debate · 2 h"), reward chips, "Losing this stage costs you, but the level carries on." where it is true, an hour ruler and rail, and a marker for the level bonus at the end. One-room levels list no rooms |
| Foot | Back and **Go in · N hours**, fixed while the middle scrolls. When the level cannot start, Go in is greyed and shows the game's own reason (`GameState.level_calendar_refusal`) |

- **Rules and data:** `LevelBriefing.build()` (pure) gives the screen one plain dictionary. A test (`tests/test_level_briefing.gd`) checks it against a record of what the old briefing showed on all 114 levels at every Campaign Pressure, so no number changed; hidden rooms ("Reveal In Briefing" No) stay unnamed but their hours still count.
- **Three styles:** the palette is 30 new `brief_*` colour rows in the UI Styles tab (Claude's draft from the mockups); shapes live in `LevelBriefingStyles`. The contrast test (`tests/test_level_briefing_contrast.gd`) holds every text pair to 4.5:1 and every icon, bar and rail to 3:1 in all three styles.
- **Text:** 31 new `briefing.*` rows (a draft for Cameron to rewrite). No row says "win all" or "the whole level" (`tests/test_level_briefing_wording.gd`).
- **Not built, on purpose:** the "District office" badge (it needs a Location column; the data builder carries an empty `location` for it) and "If you lose" costs (carried in the data, not shown). **`INFORMATION_STANDARDS.md` is corrected:** it said the briefing listed "If you lose" costs; it no longer does.
- **Replaced:** the old Total Rewards, stage list and Level Bonus block. The Text rows they used are listed in `CLEANUP_CANDIDATES.md` (nothing deleted). `tests/interaction/level_bonus_driver.gd` was rewritten for the new layout.
- **Bugs found while checking the screenshots, fixed:** a one-room level shrank to a narrow column with its words stacked letter by letter (the scroll box needs its child set to expand); at Large text the level-bonus marker did not wrap and pushed the whole panel wider than the phone; the hours ring was too small for Large text.
- **Pictures and the deviations from the mockups** are in `design/review/p12_level_preview_2026-11-19/` (`REPORT.md`).

## 2026-11-20: Two offices, slice 1: where you are

**The first of seven slices of the two-offices build** (plan: `design/proposals/TWO_OFFICES_BUILD_PLAN_2026-11-20.md`; decisions: `TWO_OFFICES_DECISIONS_2026-11-20.md`). The player now stands at the Capitol or at their District office, and trips between them cost hours.

| Part | What changed |
|---|---|
| Districts swapped | Cameron's workbook upload swapped PC01 and PC04's districts. **PC01 Kenshin Sako is now the Aomori protagonist (District office Noheji, 7 h by train, plane ticket 2 h), PC04 Jyurou Nishihara the Wakkanai one (Daikoki, 6 h by train, private car 4 h).** Their district starting items flip: PC01 starts with the Box of Aomori Apples, PC04 with the Wakkanai Milk Caramels. PC02 keeps Akenoshinmachi (Tomakomai) and PC03 Teine Ward. |
| Data | `Location` (Capitol 80, District 29, Either 5) and `Travel Trips` on Levels, tagged from the audit; `Location` on Events (EV47 only for now) and on the Bill Level Templates; `District Office` on Player; nine Balance travel rows; two Rules switches (`travel_at_weekend` off, `start_office` Capitol); 28 Text rows (Claude's drafts). The exporter checks the new columns. |
| The trip | A button under "Choose a level": "To Noheji · 7 h · Rail pass". A popup states the cost and the hours left; the trip spends the hours (promise deadlines keep running), swaps the office picture (a labelled placeholder until the District pictures are drawn) and the level list. Refused with a reason: a level in progress, the weekend, too few hours. |
| Levels by office | The list shows only levels at the player's office, plus Either levels; each row says where it starts. A level elsewhere cannot start. |
| Mixed levels (24) | **Cameron's change to the spec's rule 5:** a mixed level charges its trips with its hours: a full round trip (2 trips; +14 h for PC01, +12 for PC04, +2 for the others), 1 trip for LV12, LV61 and LV62 (they end at the Capitol). The briefing says so ("Includes 14 h of travel by rail pass") and the hours badge, week bar and Go in count it. **Consequence: PC01 cannot play LV10 (27 h + 14 h) on the rail pass; it needs the plane ticket, which the Marketplace does not sell yet.** |
| Crisis levels, EV47 | LV83 (District) and LV84 (Capitol) wait at their own office and are forced in on arrival; the Dated EV47 opens the week at the Capitol. |
| Tests | New: `test_offices_travel`, `test_office_state`, the travel click test; the existing click drivers now stand at the office of the level they start. The text sweep and touch-target audit include the trip popup and a mixed level's briefing. |
| Not yet | The swipe, the District office in three styles, events/promises/notices/visitors by office, tickets and train encounters, the Places tab, the eight protagonist levels, re-simulation. |

## 2026-11-20: Two offices, slice 2: the train strip

The trip button became **a train on a track**. The words (where, how long, by what) are on the strip before anything is pressed. **Drag the train past 60% of the track and let go to travel** (a Balance number, `Travel Swipe Commit Percent`); short of that it springs back; **a tap opens the same confirm**, so the drag is the fast path and not the only one. The Office then fades to a card ("Rail pass / To Noheji / 7 h"), the trip is taken behind it, and the other office fades in. The train points the way it travels and sits at the other end after each trip. The strip is drawn in all three styles from the briefing's palette (placeholder train until `TRAIN_STRIP` is drawn). The four District offices share one set of room-object pins (`DISTRICT_OFFICE` in art.json, a copy of the Capitol's until the pictures exist), and the Living Office pins re-place after a trip. New: `Swipe` (pure) with `test_swipe`, drag/spring-back/greyed-strip checks in the travel click test.

## 2026-11-20: Two offices, slice 3: events, promises, notices, ticker and visitors by office

| Part | What changed |
|---|---|
| Data (drafts for Cameron, tagged from the audit) | `Location` on **Events** (all 97), **Event Choices** (the 20 promise-bearing rows), **Office Notices** (20), **Office Ticker** (the column exists; the audit flagged no line that must be pinned to one office) and **Visitors** (the 167 draft office tags); one Balance row, `Travel Promise Warning Hours`; three Text rows. |
| Events | Random events arrive only at their office; Buyable ones are listed only where they can be held; a follow-up that falls due elsewhere waits until the player arrives. |
| Promises | Each promise remembers where it can be kept (the choice's own Location, else where the player stood). "Keep it at Noheji" on the panel and on a greyed Keep button; the trip popup warns about a promise due soon that can only be kept at the office being left. |
| Notices and ticker | A line shows only at its office (the District Representative's greeting and the constituents' visits at the District). |
| Visitors | Office Hours draws the visitors tagged for the office first, and fills the room out with others rather than seating fewer people. |
| Tests | `test_offices_content` (the tags, each office's own draw, a follow-up waiting, promises, notices, ticker, visitors); the travel click test covers the Promises panel, the Keep button and the trip warning; `test_promises` stands at a follow-up's office. |

## 2026-11-20: Two offices, slice 4: tickets and train encounters

| Part | What changed |
|---|---|
| Tickets (Shop; **prices are drafts for Cameron**) | Paid Train Ticket SH42 (5,000円; +2 with BO23, BO05 and BO14 on each use), Private Car Trip SH43 (15,000円; PC02, PC03, PC04) and Plane Ticket SH44 (40,000円; PC01). New Shop columns `Travel Mode` and `Offered For`; the Marketplace lists a ticket only for the protagonists it is for. |
| Modes | With a ticket held, a row of modes appears under the train strip (the pass and a paid ticket set what the strip is pulled with; a car or plane has its own confirm and is instant). A mixed level's briefing has a "Travel by" row and its hours, badge, week bar and Go in follow the choice; each trip uses a ticket, and Go in is greyed when there are too few. **LV10 can now be played by PC01 by plane (31 h).** |
| Encounters | One trip in 8 (Balance `Travel Encounter One In`) by the pass or a paid ticket brings a short dilemma on the train: six draft Events with Trigger Train (EV105 to EV110, three choices each). Shown after a swipe trip, and before a mixed level begins. |
| Tests | `test_travel_tickets` (who is sold what, modes, a ticket's hours and standing, tickets per trip, the encounter rate and its exceptions); the travel click test covers the mode row, a ticket drag, a plane, the briefing row and an encounter. |
| Pictures | Art IDs still to be drawn: `TICKET_*` icons (the items have none yet), `TRAIN_INTERIOR` (the encounters' picture; the export warns it is missing). |

## 2026-11-20: Two offices, slice 5: places and place tokens

| Part | What changed |
|---|---|
| Places tab | New tab, 112 rows: each protagonist's named places by type, from the spec's catalog with PC01 and PC04 swapped. Real towns, mountains and straits keep their real names; companies and branded venues use the adopted Yezo brand names. A draft for Cameron to correct (notes such as "early August" were dropped from names). |
| Tokens | `{place:harbor}` and `{office_city}` in event text become the protagonist's own names; the pick among several names is stable per event. New pure rule `PlaceTokens`; `DataDB` fills the text when a protagonist is chosen and keeps the unfilled text. |
| Needs Place | New Events column. An event that asks for a type the district lacks is never drawn (and a Buyable one is not listed). The exporter errors on an unknown type, on a token the event does not list, and on a type no protagonist has. |
| Events rewritten (drafts) | 29 of the audit's 39 place-bound events now use tokens: EV02, EV12, EV13, EV17, EV19, EV20, EV24, EV26, EV27, EV35, EV37, EV39, EV42, EV48, EV49, EV50, EV52, EV53, EV56, EV57, EV58, EV63, EV66, EV69, EV82, EV86, EV87, EV90, EV94. **Ten were left as written because no place in their text could be replaced by a type:** EV01 (Sapporo's tournament), EV14, EV18, EV23, EV34, EV51 (a TV station, not a rail station), EV85, EV88, EV92, EV93. Some of the swaps change the setting (the Hakodate harbor letters now come from the district's own harbor; EV82's turbine meeting may pick a nuclear site in the Aomori district), so each is worth a read. |
| Tests | `test_place_tokens` (fill, stable picks, the swap, no token left on screen for any protagonist, Needs Place). |


## 2026-11-20: Two offices, slice 6: the eight protagonist levels

| Part | What changed |
|---|---|
| Protagonist column | New optional `Protagonist` column on **Levels** (approved 2026-11-20): blank means every protagonist, `PC02` means only that one. The level list and the random level offer skip a level that is not for the player (`GameState.level_is_for_player`). The exporter checks the IDs. |
| Eight levels (drafts for Cameron, LV115 to LV122) | One District fight and one Capitol policy fight for each protagonist, as ordinary workbook rows copied from the nearest level (LV11 for tier 1, LV21 for tier 2): **PC04 Wakkanai** "Keep the Sōya Line Running" (District) and "The Sakhalin Ferry" (Capitol); **PC02 Tomakomai** "Carbon Under the Harbor" (District) and "A Casino by Lake Utonai?" (Capitol); **PC03 Teine and Ishikari** "Wind on Ishikari Bay" (District) and "The Tunnel Under Teine" (Capitol); **PC01 Aomori** "The Rokkasho Question" (District) and "Ōma's Bluefin Quota" (Capitol). Each is 8 to 16 hours and reuses existing stages. |
| Trade-off | LV118 (the casino) charges standing with two organizations (BO26 and BO19, -2 to -1) on a win, shown in the briefing's Organizations card, as decision 20 allows. |
| Places | District purpose lines use place tokens (`{place:landmark}`, `{place:harbor}`, `{place:beach}`) or a real town; the exporter now checks tokens in a level's purpose line too. |
| Left out, on purpose | Weekend play for LV117 and LV119 (a weekend level must fit a 4-hour day); gating by discovery; a mixed Rokkasho variant; the spec's "unique hooks" (new mechanics need their own proposal). |
| Tests | `test_protagonist_levels` (who sees each level, places, hours, the trade-off); the travel click test checks that PC01 sees its own two levels at the right offices and not another protagonist's. Counts in `test_offices_travel`, `test_level_bonus` and `test_level_briefing` moved with the data. |

## 2026-11-20: Two offices, slice 7: measuring the week, the guide, the bot

| Part | What changed |
|---|---|
| Report (no number changed) | `design/review/two_offices_hours_2026-11-20/REPORT.md`: what travel takes of the 40-hour week, from a replay of the 144 old bot runs and from 336 new live bot runs (standard, harder and relaxed pressure, three policies). **PC02 and PC03 lose 2 to 5% of the week; PC01 and PC04 lose 10% if they stay put and 18 to 19% if they cross whenever the next level is at the other office**, about 16% (PC01) and 23% (PC04) less XP by week 10. Stage win rates do not move. With offices Kenshin (Easy) ends level with Jyurou (Very Hard) at week 30. Five options for PC01's and PC04's rating are in the report; the choice is Cameron's. |
| A finding | A bot that never leaves the Capitol never plays a District level, because the Capitol list never runs out, and ends with District awareness 56 to 69 instead of 100. Nothing in the game says to go home; a nudge would be a new proposal. |
| The strategy bot | `tools/strategy_playtest.gd` knows the offices: `PLAYTEST_OFFICES=0` plays the old way, `1` (default) crosses only when nothing is left at its office, `2` follows its own order and crosses whenever it needs to; it pays a mixed level's built-in trips. New: `tools/offices_bench_report.py` (the comparison tables), `tools/two_offices_hours.py` (the log replay); runs are in `design/bench/offices/`. |
| How to Play | Four new entries in Between Levels, HT35 to HT38: the two offices, taking the train, tickets and trips inside levels, promises and staff. Drafts for Cameron. |
| Documents | `NEW_CHAT_STARTUP.md` refreshed to 2026-11-20 (counts, the offices, P9 to P12, things that bite, the offices review list). |

## 2026-11-20: Two offices: Cameron's answers to the hours report

| Part | What changed |
|---|---|
| Ratings and starting items | The labels stay. **PC01 starts with four Plane Tickets (SH44 x4)**; PC04 gets nothing. New test: only PC01 starts with tickets. |
| Ticket prices | Paid Train Ticket **10,000円**, Private Car Trip **30,000円**, Plane Ticket **60,000円** (Shop tab; they were 5,000 / 15,000 / 40,000円). At the new price a plane trip costs about 12,000円 for each hour it saves PC01. |
| Spellings | PC04's District office is **Daikoku** and PC02's is **Akeno Shinmachi** (明野新町) in the Player tab; the tests and documents follow. The earlier changelog sections of 2026-11-20 still use the old spellings, which were Claude's guesses. |
| Places | Misawa, Tohoku and Shichinohe are confirmed inside Aomori Block 3: six draft names for PC01 (Places 112 to 118 rows). |
| Where it is written | `design/proposals/TWO_OFFICES_DECISIONS_2026-11-20.md` (decisions 25 to 28), the report's header, `GAME_SYSTEMS.md` section 3.1, `NEW_CHAT_STARTUP.md`. The workbook edit is `tools/workbook/archive/two_offices_decisions_2026-11-20.py`. |

## 2026-11-20: Cleanup pass (Cameron: "execute the cleanup")

| Part | What changed |
|---|---|
| Removed | The old Level Bonus block (`LevelBonusView`, `LevelBonus.chip_numbers`), 14 Text rows the redesigned briefing no longer asks for, `StageCarryOver` and its test, and five functions only their own tests called (`SaveManager.backup_time`, `RewardTargets.is_modifier` / `is_shop_item` / `is_segment`, `PatronRequests.room_to_open`, `BillName.sentence_start`). 2,270 unit tests pass (seven fewer, the tests of what was removed). |
| Kept, and why | `game_design_artifact.html` (it is the source of the published game design page, not a copy), the 17 papers code comments cite, and the helpers and wrappers tests rely on. The reasons are in `CLEANUP_CANDIDATES.md`. |
| New candidates | 16 more unused Text rows and about 210 MB of finished-panel screenshots in `design/review/`, noted for Cameron's word. |
| Decisions recorded | `TWO_OFFICES_DECISIONS_2026-11-20.md` decisions 29 to 32: no District nudge, no car price change, LV10 stays, four tickets are enough. |

## 2026-11-20: The trip strip's train is kept as the main icon

Cameron likes the train drawn in code (seen in the slice 2 screenshots) and keeps it as the main icon for now. So `TRAIN_STRIP` is no longer a picture to draw: the art list (`design/ART_ASSETS_TWO_OFFICES_2026-11-20.xlsx`) shows it as a grey Deferred row, the start-up guide and prompt no longer list it, and the comment in `TravelStrip.gd` says the code-drawn train is the icon. No behavior changed.

## 2026-11-20: P13, the Office screens on one frame (branch `panel/p13-office-screens`, not merged)

| Part | What changed |
|---|---|
| One frame | `OfficeScreenFrame` and `OfficeFrameStyles`: back control and chips, title with its Japanese accent, wrapping tabs, a scrolling column of cards, an optional fixed button; drawn in Woodblock, Living Office and Broadcast from the UI Styles tab (six new colours, `frame_up` and `frame_down`). It lives inside the panel (`Overlay.open_frame`), so the way out is unchanged. |
| Administration | Four grouped cards and a Political Pressure box (`AdministrationModel`, `AdministrationView`); a Scroll speed row and a "Saved" chip (Cameron). |
| Reputation and Results | Six tabs; a new Overview; Resign at its top (Cameron); every change a button showing only the signed number, the reasons only in the pop-up (`ReputationOverview`, `ReputationModel`, `ReputationView`). Your Record is folded into the Overview and the Laws tab. |
| Marketplace | Chips, the three tabs under their old names, a "You have" card, one card shape; the reason as a red line with a greyed button (`MarketModel`, `MarketView`). |
| Office Management | Tabs Staff, Your deck, Rhetoric Training; a card for every hired person, a dashed row for every open place, Staff Assignments fixed (`StaffRosterModel`, `StaffRosterView`, `DashedFrame`). |
| Events | Two tabs, a Decision! banner with no price or button, location badges, reasons in red (`EventsModel`, `EventsView`); `EventEngine.upcoming_dated` and the Balance number Events Coming Up Days (7). |
| Text and data | About 60 draft Text rows (the report lists which were not in the approved list), 6 UI Styles rows, 1 Balance row. |
| Tests | 80 new unit tests across seven files; the office menus, staff profile, shop items, inventory, how to play, new game, event and party plate click tests were updated on purpose (each change is named in the report). The text sweep passes in all three styles at three sizes. |
| Found, not fixed | A staff wage prints without a thousands comma ("6000円", an old row); the Resign button's black-on-crimson text is about 3.6:1; EV47's decision pop-up and the other pop-ups are still the old panels (P14). |
| Where | Report with before-and-after pictures: `design/review/p13_office_screens_2026-11-20/REPORT.md`; plan: `design/proposals/P13_PLAN_2026-11-20.md`; roadmap: `design/proposals/P13_P14_ROADMAP_2026-11-20.md`. |

## 2026-11-20: Follow-ups to P13, and Cameron's art uploads wired

| Part | What changed |
|---|---|
| Wage comma | A staff wage printed as "6000円". The money formatter only knew the placeholder names `count`, `cost`, `price` and `yen_*`, so rows written with `{yen}`, `{funds}`, `{base}`, `{share}` and `{earned}` (staff wages, dues, drafting costs) showed raw numbers. They now get thousands separators; a value already written with them is left alone. New test. |
| Resign contrast | The Resign and Goodbye buttons' text is white instead of black on the crimson fill (3.6 to 1 became 5.9 to 1). Same crimson. |
| Art uploads | Cameron's 27 pictures arrived named `X.png.png` and could not be found. They are renamed to `X.png` (a git rename). **Wired:** the three ticket icons (Shop Icon cells for SH42 to SH44: PAID_TRAIN_TICKET, PRIVATE_CAR_TRIP, PLANE_TICKET) and the six train interiors (the Image cell of EV105 to EV110 lists TRAIN_INTERIOR and _2 to _6; one is picked at random each time, the existing way). **Not wired, waiting on Cameron:** the District rooms (DISTRICT_LOBBYIST_MEETING, POLICY_STUDY and AMBUSH_STREET and their variants need a small code change so the shared rooms use them at the District office), DISTRICT_LEGISLATURE_1 to 3 and DISTRICT_LIBRARY_1 to 2 (not on the art list), and POLITICIAN_TRAIN_TICKET (a member's rail pass card; nothing shows an icon for the rail pass yet). |

## 2026-11-20: The District rooms and the trip row icons (Cameron: Go)

| Part | What changed |
|---|---|
| District rooms | At the **District office** the shared Lobbyist Meeting (ST20), Policy Study (ST21) and Media Ambush (ST19) rooms, and every stage that borrows them, show the District picture for the protagonist standing there: picture 1 for PC01, 2 for PC02, 3 for PC03, 4 for PC04 (Cameron). At the Capitol nothing changes; a picture not drawn falls back to the usual one. The list is the new `district_backgrounds` key in `data/art.json`; the rule is the pure `DistrictRooms`, used by `ArtLoader.background_path`. |
| Policy Study files | Cameron asked to swap the Policy Study pictures 2 and 4, so file numbers match protagonist numbers in all three rooms. The two files were swapped (a git rename). |
| Trip row icons | The travel-mode buttons (Office row and the level briefing's "Travel by" row) show a small picture: the member's rail pass card (`POLITICIAN_TRAIN_TICKET`), the paid ticket, the car and the plane (`travel_mode_icons` in `art.json`). No picture drawn: no icon. Words, names and hours are unchanged. |
| Still open | `DISTRICT_LEGISLATURE_1` to `_3` and `DISTRICT_LIBRARY_1` and `_2` are in the game folder but not used: Cameron to say where they go. |
| Tests | `tests/test_district_rooms.gd` (9): the rule, the data, the loader through real stages (at the District, at the Capitol, a borrowing stage, an unshared room), and the icons. |

## 2026-11-20: P14 part one: the pop-up card, the conversation screens, the Floor Vote and the stage outcome (Cameron: Go)

| Part | What changed |
|---|---|
| Pop-up card | `PopupCard` and `PopupCardStyles`, hosted by `Overlay.open_card`: a kind tag (DECISION!, SOMETHING COMES UP, YOUR EVENT n OF 3, WEEK'S END, PROMISES, PROMISE BROKEN, LEVEL IN PROGRESS), a meta line, a title, a scrolling body and a fixed button row, over a dimmed room. The Overlay keeps the way out, so a pop-up that must be answered still cannot be dismissed. |
| Screens on the card | Decision! and scenario events and their results, the arranged event (its step count read from its options), the gathering result, week over, promises, promise broken, trigger alerts, the level in progress, the forced special level, and the P13 reasons and open-place pop-ups. |
| Conversation dress | `ConversationStyles`: name plate, filled choices, accent Continue on Office Hours, the member visit, the lobbyist trade, the level intro, the stage transition and the Floor Vote's buttons. A held Continue now says "Hold for 2 seconds". |
| Stage outcome | A STAGE WON or STAGE LOST card over the dimmed room. |
| Floor Vote | Party discs: the leader's portrait, or else a colour disc with the first kanji of the Japanese name and the English initials (`PartyDisc`). The line under each party stays in its colour; the party name and position blurb are white on a dark plate so they read on the room picture (Cameron). |
| Data | Parties tab: Short Name and Japanese Name. UI Styles: `scrim`, `alarm`, `scrim_alpha`. Text: 20 rows. |
| Not built (P14b or later) | One card per promise, the redrawn bill card, the stacked Vote Projections, the staff speech card on a forced move. Left out on purpose: each answer's rhetorical style (Cameron to decide). |
| Where | Report with pictures: `design/review/p14_remaining_screens_2026-11-20/REPORT.md`; plan: `design/proposals/P14_PLAN_2026-11-20.md`. |

## 2026-11-20: The Floor Vote built to the mock-up (P14b, Cameron: "Build the mock up")

| Part | What changed |
|---|---|
| Layout | Under the party discs the Floor Vote is now cards in the style's own look: the bill card (its name, what it does, the rule it must pass by, whether your influence can sway others), the Vote Projections card (one bar for each choice), the stance card when you lean, a research and whip note card, and one row of three actions (Influence Status, Vote Intention Research, Whip Details). The vote buttons stay fixed at the foot. |
| Unchanged | The engine, every number and every sentence. The gold-ruled blocks and the grey veil are gone; the cards carry their own ground. |
| Likely outcome | Each projection shows the choice at the left and "Likely Passes" or "Likely Fails" at the right, green when the bill passes and red when it fails (Cameron). The words carry the meaning too. New Text row `floor_vote.projection_result`. |
| Actions | The row of three actions sits on its own card right under the bill, above the projections (Cameron: moved up); the research and whip notes close the body. |
| Not built | The mock-up's colour legend under the bars (it needs new wording). |
| Where | Pictures: `design/review/p14_remaining_screens_2026-11-20/img/floor_vote_cards_*.png`; side-by-side with the old: `floor_vote_projections_side_by_side.png`. |

## 2026-11-20: P14b commit 1: Staff Assignments, the staff profile and Rhetoric Training (Cameron: Go)

| Part | What changed |
|---|---|
| Staff Assignments | On the shared Office frame (place and hours as chips). Section cards: Today's tasks (date, how to play, the tray), Items for your staff, Office box, one card for **every hired person** (picture, role and rank, Loyalty, the 8-block bar, the box tasks are dropped into), and "If you confirm". Confirm is fixed in the frame's foot and greyed with its reason. Task and item chips stay dark tiles in every style. |
| Staff profile | On the frame as cards: identity (picture, role, flavor, hiring cost, biography), Loyalty and pay with Raise pay and Thank, Bonuses by rank, and one actions card where **Fire is last, drawn in the fall colour**. Hire for a candidate. |
| Rhetoric Training | Already cards on the frame from P13. It now names a coaching coupon you hold (the coupon is redeemed from your items for a free session; the spec's line "your next session is free" would have said something the game does not do, so the Text row is reworded). |
| Tests | `tests/test_group4_staff.gd` (3): every hired person has a card and Confirm is in the foot, the profile's cards with Fire last, the coupon note. No click test changed. |

## 2026-11-20: P14b commit 2: Your Deck, the card offer, the card look and the inventory sheet (Cameron: Go)

| Part | What changed |
|---|---|
| Your Deck | The tab shows a chip for each suit with how many of its cards are in the deck being built, a switch between **In your deck** and **Collection** (the Collection, every card you own with the ones left out dimmed, is the default, as before), and the cards in two columns. Each tile is the pick-or-drop button with its cost, the effect, and View. Three Text rows: `deck.filter_deck`, `deck.filter_all`, `deck.suit_chip`. |
| Card offer | A pop-up card: "Your coach suggests" in the header, the 1/3 counter, the card's two faces, Pass (while it is not the last look) above Learn it. |
| Card look | A pop-up card with the card's name, its Japanese name as a muted line, and both faces. |
| Inventory | The picked item's details are a bottom sheet over the grid, with Use (greyed with its reason) and Close; the same view in the Office and the battle. |
| Tests | `tests/test_group5_cards.gd` (4). No click test changed. |

## 2026-11-20: P14b commit 3: Travel, Draft a Bill, a bill to carry, the law detail, the party detail and the promises (Cameron: Go)

| Part | What changed |
|---|---|
| Travel | The confirm after a tap on the train strip is a **bottom sheet** (the cost, what is left, the promise and crisis-level warnings, Take the trip, Stay here) with a new **All trips** button. All trips opens the full **Travel page** (Cameron: the page too): where you are and the hours left, then the other office with what waits there and one button for each way you can go (rail pass, paid ticket, car, plane), each greyed with its reason. The strip and the mode row on the Office are unchanged. |
| Draft a Bill | On the frame: Your bill (each part removable, the hearing committee), If it passes (the vote, the influence it needs, the effects, the extra visit), Add a part from (organizations, then one organization's parts). **Draft** is fixed in the foot, greyed with its reason. |
| A bill to carry | A pop-up card: the organization's icon and what it asks, the vote and your party's position, the rewards, the amend options in the body; **Carry** filled and **Decline** (with its cost) last. |
| Law detail | A pop-up card whose tag is the outcome: PASSED in green or FAILED in red. |
| Party detail | On the frame: a band in the party's colour, its seats and leader (two Text rows), how it sees you, then Allies and Rivals as cards. Rival bars are the card's ink (white on the old dark panel would vanish on a light card): `office_menus_driver.gd` now expects that. |
| Promises | One tile for each promise: what and for whom, the time left (in the fall colour when it is close), the office, Keep. |
| Text | `travel.page_title`, `travel.where_title`, `travel.all_trips`, `party_opinion.seats_line`, `party_opinion.seats_line_no_leader`. |
| Tests | `tests/test_group6_bills_travel.gd` (6). One click test changed on purpose (`office_menus_driver.gd`, the rival bar colour). |

## 2026-11-20: P14b commit 4: Appearance and Music, How to Play, Characters and New Game (Cameron: Go)

| Part | What changed |
|---|---|
| Appearance and Music | On the shared frame (Funds and XP chips): one card for each package still to buy (picture, name and price, description, Buy), then one card for each slot with its owned options. The equipped option is **filled** in the accent colour. |
| How to Play | On the frame: the group names, then one numbered card for each entry with its picture or video slot. Used from the title screen, the Office and the battle. |
| Characters | On the frame: a card for Opponents and one for Visitors, the names in **two columns**, each with the character's colour as a thick left edge; people not met yet are dimmed as 誰ですか。 |
| New Game | On the frame: the Pressure and Theme strips in one card, then one card for each champion with its Choose button in the accent colour. **Not built:** the spec's pick-a-portrait-then-"Play as {name}" flow and three-way switches. That would change how a run starts, and you tuned the swipe strips and the Choose buttons recently, so I kept them; tell me if you want the new flow. |
| Tests | `tests/test_group7_reference.gd` (4). No click test changed. |

## 2026-11-20: P14b commit 5: the level intro's bill card (Cameron: yes, redraw it)

| Part | What changed |
|---|---|
| Bill card | The bill's name, what it does and who is for and against it are one card in the style's own look, with the stance note on a plate under it, so none of it sits as thin text on the room picture (it overlapped itself at some sizes before). Read the Bill and Let's go are dressed like every other choice. |
| Party disc | The two lean buttons show the party leader's portrait where one is in the assets, else a round colour disc with the first kanji of the party's Japanese name and its English initials. `PartyDiscView` is shared with the Floor Vote's party strip. |

## 2026-11-21: New Game built to the mock-up (Cameron: "Use the mock up version")

| Part | What changed |
|---|---|
| Flow | The four champions are a row of portraits; tapping one shows that champion's card (name, party, district and office, blurb, starting numbers in two columns). **Political Pressure** and **Theme** are three-way switches under it. **Play as {name}** is fixed in the foot and starts the run. Before, each champion had a card with its own Choose button, and the two choices were swipe strips. |
| Behavior kept | Choosing a theme still tries it at once and reopens this screen; the picked champion is remembered across that restyle. Backing out works as before (a first launch plays the default champion). |
| Text | `new_game.district_line` ("{district} · office in {office}"). |
| Tests | `new_game_driver.gd` and `intro_driver.gd` changed on purpose (tap the portrait, then Play as); `tests/test_group7_reference.gd` checks the portraits, the picked card, Play as in the foot and the switches. |

## 2026-11-21: The forced move card, with one line per staff role and a list true of the office (Cameron)

| Part | What changed |
|---|---|
| MOVED FOR YOU | A calendar event at the other office now opens a card of its own first (red tag, the day and "0 h"), then the event. The card says where you are, has a line from your **first primary staff member, one line per role** (Policy Research Assistant, Media Spokesperson, District Representative), says why you were taken there, lists what is not open here, and says the trip cost no hours. Continue opens the event. |
| "Not open while you are here" | **Reflective of the office** (Cameron): `ClosedHere` reads the Location tags on levels, events and visitors and lists the kinds that belong only to the other office, so it is true at either office and a kind with nothing tagged is not listed. |
| Text | Seven new rows, all drafts for you to reword: `travel.moved_line_research`, `_media`, `_district`, `travel.moved_speaker`, `travel.closed_levels`, `_events`, `_visitors`. |
| Tests | `tests/test_closed_here.gd` (4). |

## 2026-11-21: Lead organizations on events (Cameron)

| Part | What changed |
|---|---|
| Column | The Events tab has an optional **Lead Organizations** column (workbook schema change, approved): up to two organization IDs. A lead is an organization the event's own text names, usually the one bringing the issue forward; an organization with only a passive plus or minus from a choice is not a lead. |
| Filled | 24 events name one or two organizations in their own title or flavor, and those are filled as drafts for you to confirm. 79 events name none and stay blank by your rule. **EV90** is flagged: Family Network is named only as the picnic held at the same time. |
| Checked | The exporter errors on more than two or an unknown organization, and warns when a lead is not named in the event's own text. `EventLeads` reads the column; `tools/audit_event_leads.py` writes the review (`design/review/event_lead_organizations_2026-11-21.md`): no event names more than two; organizations named only in choices (EV01, EV93, EV99); 22 events whose choices give a passive plus to three or more organizations; 16 events with no organization at all. |
| Shown | The event card shows each lead's icon and name under the story. |
| Tests | `tests/test_event_leads.gd` (4). |

## 2026-11-21: Lead organization flags closed (Cameron: "Close out the flags")

| Flag | Decision |
|---|---|
| EV90 | Both organizations stay leads: the event is a choice between the Financial Industry Association's workshop and the Family Network's picnic, and both are named in its own flavor. Delete one ID to change it. |
| EV93, EV99, EV01 | No lead: their organizations appear only in choice results (passive). |
| 22 events with passive plus to three or more organizations; 16 with no organization | No change, by the rule. |
| Audit | `tools/audit_event_leads.py` keeps these decisions in `REVIEWED` and lists them under "Closed", so they are not raised again. No data changed. |

## 2026-11-21: The dinner is the Capitol's and the walking tour the District's (Cameron)

| Part | What changed |
|---|---|
| Lock | The Hosted Events tab has an optional **Location** column (workbook schema change, approved): HE02 the dinner = Capitol, HE01 the walking tour = District (blank or Either means anywhere). At the other office the Marketplace item's **Use button is greyed with the reason** ("This can only be hosted at the Capitol."), and the rules refuse it too, so nothing is spent and no evening begins. The item can still be bought. |
| Code | `Items.office_refusal` (pure), `GameState.item_office_refusal`, used by `use_item_in_office` and by the inventory's Use button. The exporter checks the new column like every other Location. |
| Text | `item.refused.hosted_office`, a draft for you to reword. |
| Tests | `tests/test_hosted_office_lock.gd` (5). Changed on purpose: `inventory_driver.gd` (host the tour from the District) and three unit tests that used the dinner or tour (`test_gated_levels`, `test_hosted_event`, `test_inventory`) now stand at the right office. |

## 2026-11-21: Sponsored and custom bills are Capitol-only (Cameron)

| Part | What changed |
|---|---|
| Where | Sponsored bills (organizations asking you to carry one) and custom bills (**Draft a Bill**) are carried at the Capitol only. At the District the levels list hides both and says so ("Sponsored and custom bills are carried at the Capitol."). |
| Rules | The office is read from the bill-level templates' Location (all four are Capitol), so retagging a template moves the bills. A bill level now carries that office, so the same office check as every other level refuses a sponsored bill started from the other office, and a draft is refused with "go to the Capitol". Nothing is spent and the request stays as it was. |
| Text | `office.bills_capitol_only`, a draft for you to reword. |
| Tests | `tests/test_bills_capitol_only.gd` (4). No existing test needed changing. |
## 2026-11-21: Accented letters match their sentence (a tester's problem report; Cameron)

| Part | What changed |
|---|---|
| The problem | A tester's report: the "Ō" in "Ōminato" was drawn in a different font from the rest of its sentence. Shippori Mincho B1 (Woodblock body) and Zen Kaku Gothic New (Living Office body) have no ō, Ō, ū, Ū, ā or ī, so those letters were borrowed from Noto Sans JP. |
| Fix | You asked for the Latin-extended pieces and for Antaka to be checked. The Latin-extended pieces of Shippori and Zen turned out to hold no macron letters at all (the fonts do not have them), so none were added for those two. **Antaka Brush Text has every accent the game uses**, so it is now the first fallback behind both body fonts; Noto stays last for Japanese and the symbols none of them has. Barlow Condensed (Broadcast headings) takes its own Latin-extended piece (one new font file, 15 KB, same family and licence). Antaka Brush Display and Text are unchanged where they are used. |
| Documents | The brief said Antaka had no ō; it does. Fixed in `CLAUDE.md`. |
| Tests | `tests/test_accent_fonts.gd` (2): the fallback order, and every accented letter the text uses is in a face of the chain. |

## 2026-11-21: Cameron's workbook merge, the district swap and the neighborhood pictures

| Part | What changed |
|---|---|
| Workbook merge | Cameron's upload (`cee6b85`) is exported into the game's data: **104 new office notices** (ON21 to ON124, 54 at the District and 50 at the Capitol, by staff role) and new blurbs for the four protagonists. |
| District swap (final, Cameron) | Kenshin Sako (PC01) is now **Sōya, office Daikoku**; Jyurou Nishihara (PC04) is now **Aomori, office Noheji**. Everything that follows a district moved with it: the **travel hours** (PC01 6 h train and 4 h car; PC04 7 h train and 2 h plane), the **plane ticket** offer and the four **starting plane tickets** (now PC04's; the private car is offered to PC01, PC02 and PC03), all **65 Places rows**, the four **protagonist levels** (LV115 and LV116, Sōya, to PC01; LV121 and LV122, Aomori, to PC04), and the district starting items (SH25 and SH29, from the Player tab). The **District office pictures are not swapped**: each protagonist keeps `DISTRICT_OFFICE_<their id>`. |
| Neighborhood pictures | The four events and three stages that named `OUT_NEIGHBORHOOD` now list all eight numbered pictures (`_1` to `_5` and `WINTER_1` to `_3`); the winter ones are chosen when the text is wintry. |
| Tests | Eight tests that pinned the old assignment now expect the new one: `test_office_state`, `test_offices_content`, `test_offices_travel`, `test_place_tokens`, `test_protagonist_levels`, `test_travel_tickets`, and the click drivers `travel_driver` and `level_briefing_driver`. |
## 2026-11-21: New backgrounds uploaded (Cameron): 12 pictures

| Picture | State |
|---|---|
| `DISTRICT_OFFICE_PC01` to `_PC04` | **In use already.** The Office asks for `DISTRICT_OFFICE_<protagonist>` at the District, so each protagonist now shows their own District office picture (before, a labelled placeholder). Checked for all four. |
| `OUT_NEIGHBORHOOD_1` to `_5`, `OUT_NEIGHBORHOOD_WINTER_1` to `_3` | **Not yet used.** Events and stages name the scene `OUT_NEIGHBORHOOD` with no number, so these need the workbook's Image cells to list them (`OUT_NEIGHBORHOOD_1; OUT_NEIGHBORHOOD_2; ...`); a picture whose name carries WINTER is chosen when the text is wintry. Waiting for Cameron's workbook merge so the two edits do not collide. |
| Files | The import files Godot makes for the 12 pictures are added. |

## 2026-11-21: Protagonist pictures for PC02 and PC03 (Cameron)

| Part | What changed |
|---|---|
| Updated pictures | The six expressions (neutral, attacking, damaged, gaining, guarding, victory) of **PC02 Haru Yashi** and **PC03 Arata Ran** were replaced with the new drawings. |
| Red outfit | Twelve new red-outfit pictures arrived named `PC02_attacking_red.png` and so on. The game looks for `<ID>_RED_<expression>.png` (as PC01 and PC04 already have), so the files were **renamed** (a git rename) to `PC02_RED_attacking.png` etc. The red outfit (cosmetic package CP01) now has all four protagonists and all six expressions. |
| Test | `tests/test_protagonist_outfit_pictures.gd` (2): the red picture resolves for every protagonist and expression, and the plain one is used without the outfit. |
## 2026-11-21: New visitor pictures (Cameron): 23 visitors

| Part | What changed |
|---|---|
| Pictures | `VI79` to `VI100` and `VI164` arrived (Rera Saru, Koichi Satomi, Takashi Hamada, Michiko Sasaki, Setsuko Omura and the rest). All 23 are in the Visitors tab and use the `<ID>.png` name the loader expects, so they show at once. The import files Godot makes for them are added. |
| To check | **VI79 (Rera Saru) is 154 x 493 px**, about a third the height of the others (most are over 1,300 px), so it will look soft at the size a visitor is shown. |
| Still without a picture | 63 visitors in the Visitors tab (VI19 and VI101 onward, with gaps) still show the labelled placeholder. |

## New visitor pictures VI101 and VI102, VI100 updated, three style icons (2026-11-21, Cameron)

| Part | What changed |
|---|---|
| Pictures | `VI101` (Sachiko Nomura, Farmers' Market Manager) and `VI102` (Tomekichi Sakai, Eighty-Four-Year-Old Farmer) arrived and match their Visitors-tab rows, so they show at once. `VI100` (Kenta Aoki) was replaced with a new picture. Their import files are added. |
| Style icons | `CP07`, `CP08` and `CP09` arrived in `assets/icons`, with import files. They are not shown yet: the Cosmetic Packages tab's Icon cells for CP07 and CP08 are blank and CP09 has no row; that waits on the Yezo Office decision. |
| Still without a picture | 61 visitors in the Visitors tab. |
## Decision! scenes, phase 1: the Decision Scenes tab and Mandatory scenes (2026-11-21, Cameron; branch `feature/decision-scenes-1`)

The first of four phases of the plan in `design/proposals/DECISION_SCENES_SCHEME_2026-11-21.md` (on branch `docs/art-gaps-and-decision-scenes-2026-11-21`). Content only so far: the Prime Minister's Opening Address (EV47) is now scene **DS01**, and plays exactly as before with two differences: its speaker comes from the new tab, and its card says **Mandatory**.

| Part | What changed |
|---|---|
| New tab | **Decision Scenes** in the workbook: Scene ID, Event ID, Kind (Mandatory or Optional), Opens, Closes, Office, Speaker, Second Speaker, Speaker Face, Scene Picture, Follows, Delay, Follow If, Activates, Notes. Exported to `data/decision_scenes.json`. The Events row still holds the title, flavor text, choices and rewards. |
| Checks | The exporter errors on: an Event ID that is not in Events, is not Dated, or whose On Date or Location differs from the scene's Opens or Office; an unknown Kind, Office or Speaker Face; a Speaker that is not an opponent, staff or visitor ID; an Optional scene with no Closes or a Closes before Opens; a scene ID or event used twice. A Scene Picture with no file is a warning. Follows is refused until phase 2. |
| Card | A scene's card ends with a note: "Mandatory. It opens on its date, wherever you are." (Optional text exists for phase 4.) Speakers can be opponents, staff or visitors, up to two side by side, wearing the Speaker Face. A scene's own pictures come before the event's Image cell. |
| Where you are taken | The scene's Office decides where a Mandatory scene takes you, and the Events lists show it. |
| Rules | `scripts/rules/DecisionScenes.gd` (pure) and `GameState.decision_scene_of`, `event_speakers`, `event_office`. A scene fires once because its event is Dated and is remembered in `dated_events_done`, as before. |
| Tests | `tests/test_decision_scenes.gd` (new) and a Mandatory check in the Dated-event click test. |
| Not yet | Follow-ups (phase 2), activations (phase 3), Optional scenes (phase 4), the `DEC_` picture fallback chain and the art checklist section. |

## Decision! scenes, phase 2: follow-ups with branching (2026-11-21, Cameron; branch `feature/decision-scenes-2`, stacked on `feature/decision-scenes-1`)

Content is still only DS01; the machinery now exists for you to write follow-ups in the Decision Scenes tab. Nothing in play changes until a follow-up row is added.

| Part | What changed |
|---|---|
| How to write one | A follow-up is a row whose **Follows** names an earlier scene, with **Delay** (days after that scene was *answered*) and **Follow If** (the earlier scene's choice letters that lead here; blank = any choice). Its **Event ID** is an Events row with Trigger **Followup** that holds its title, text and choices. **Opens** stays blank. |
| Branching | Two follow-ups may follow the same scene with different Follow If letters; only the one matching the choice made comes. A follow-up may itself be followed. |
| Limit | One first scene has at most **five** follow-ups in all, down every branch; the exporter errors above that. It also errors on a Follows that is not a scene or loops back, a Follow If letter the earlier event has no choice for, and a follow-up whose event is not Followup or which has an Opens. A blank Delay is a warning (the follow-up comes the day the earlier scene is answered). |
| In play | Answering a scene records the day and the letter (`GameState.decision_log`, saved). A follow-up comes due on that day plus its Delay and opens by itself at the next Office open, taking you to its office free, like any Mandatory scene; it wears the same DECISION! tag and Mandatory note, with no counter. It fires once. |
| Coming up | A follow-up whose Delay is running shows in the Events screen's Coming up tab. |
| Rules | `DecisionScenes.due_day`, `due_follow_ups`, `upcoming_follow_ups`, `descendant_count`, `follow_if`, `children_of` (pure). |
| Tests | Eight new tests in `tests/test_decision_scenes.gd` (delay from the answered day, branching, window, five-limit counting, loops, saving). |

## Decision! scenes, phase 3: scenes that start other parts of the game (2026-11-21, Cameron; branch `feature/decision-scenes-3`, stacked on phase 2)

Machinery only; no scene in the workbook activates anything yet, so nothing in play changes until you fill an **Activates** cell.

| Part | What changed |
|---|---|
| How to write it | The **Activates** cell lists entries `kind:ID` separated by `;`. Kinds: `level:LVxx` (an existing level, usually Event Only), `stage:STxx` (one room on its own), `vote:BIxx` (a Floor Vote on a named bill or motion row of the Floor Votes tab), `event:EVxx` (queued for the next Office visit), `unlock:LVxx` (the level becomes available, like a choice's Unlocks Level). |
| One addition to the scheme | An entry may end with `@A,B` to fire only for those choices ("vote:BI51@A; event:EV30"). Without it the entry fires whatever was chosen. This lets "Skip it" differ from "Take part" without a second scene. |
| In play | Answering the scene applies unlock and event at once. A level, stage or vote waits: the result card says "Next: <name>.", Continue opens its normal briefing, **Back leaves it waiting** and the Office offers it again each time it opens until Go in begins it. A stage or vote becomes a one-stage level (`DSL_<kind>_<ID>`); a debate-then-vote is a level that ends in the vote, or a stage entry followed by a vote entry on a later follow-up scene. |
| Not a cleared level | A scene's one-stage level is not added to the levels-cleared list. |
| Saving | Waiting activations and the level being played are saved (`pending_activations`, `scene_runtime`). |
| Checks | The exporter errors on an unknown kind, an ID that is not a level, stage, bill or event, a malformed entry, and an `@` letter the scene's event has no choice for. |
| Tests | Six unit tests (parsing, limits by choice, the one-stage level, unlock, queued event, playing a vote to its end) and a real-click test `scene_activation_test` (answer, result card, briefing, Back, offered again, Go in, a one-stage Floor Vote). |
| Not yet | Optional scenes (phase 4) and the `DEC_` picture fallback chain. |

## Decision! scenes, phase 4: Optional scenes, lapses and the picture fallback (2026-11-21, Cameron; branch `feature/decision-scenes-4`, stacked on phase 3)

The scheme is now fully built. Nothing in play changes until you write scenes: only DS01 (Mandatory) exists. A how-to is in `design/CONTENT_GUIDE.md` ("Decision! scenes").

| Part | What changed |
|---|---|
| Optional scenes | Kind `Optional` with a Closes date (or, for a follow-up, a window from its Delay to its Closes). They never open by themselves and never move you. The Events screen's Arrange here tab lists each as a red DECISION! card with "Optional · N days left" (or "last day"), its office, and **Open it**; away from its office the button is greyed with "Open this at <place>." The Coming up tab lists ones opening soon. Opening one shows the usual card, with the note "Optional. You chose to open this one." |
| Lapse | When the window closes unopened, the Office opens with one "Missed decisions" card: each title, "You let this one pass.", the L choice's result text and its effects. The scene is then remembered, so it is told once. The penalty charges what there is (never refused), spends no hours, and a scene with no L row lapses quietly. Follow If may use `L`. |
| Reserved letter | An event may have a choice lettered `L` only if its scene is Optional; it is never a button (`EventEngine.choices_for` hides it). |
| Pictures | A scene with no Scene Picture and no event Image wears `DEC_PLACE_CAPITOL` or `DEC_PLACE_DISTRICT` when drawn (one picture per office, a simplification of the planned `DEC_PLACE_<OFFICE>_<name>`). The art checklist has a Decision scenes section. |
| Text | Eight Text rows (`event.optional_*`, `decision.lapsed_*`). |
| Tests | Nine unit tests (windows, lapse, never self-opening, the hidden letter, penalty once, quiet lapse) and a real-click test `optional_scene_test` (lapse card on opening the Office, the listed card with its days, Open it, the note, answering once). |

## Woodblock is the default look; Yezo Office is a package (2026-11-21, Cameron; branch `feature/ui-default-woodblock`)

| Part | What changed |
|---|---|
| Default | A new Rules-tab switch, `default_ui_style`, is `woodblock`. The New Game screens, the loading screen and any run or save with no style picked show Woodblock. Before, the code assumed Living Office in these places. |
| Yezo Office | The old Living Office is now **Yezo Office**, package **CP09** (Name 会議室, "A modern office inspired by tradition.", 1 XP, UI Style `living_office`). All three styles are packages; the exporter requires exactly one package for each. |
| The pick | The style chosen on the New Game screen is owned free and equipped; the other two are bought in the Marketplace Styles tab ("Unlock · 1 XP"). A run with no pick, and a loaded save with no style, is given Woodblock free. A loaded save that already wears an owned style keeps it. |
| Marketplace | The Styles tab draws all three cards from their packages, with the icon beside the name. The blurb reads "The style you picked at the start is yours; the others cost XP." |
| Icons | CP07, CP08 and CP09 are named in the Icon column, so the three new pictures show. |
| Old saves | A save made before this with the old default (no style equipped) now opens in Woodblock. |
| Tests | Three test files updated for the new default; two new tests (a save with no style is given the default; a worn style is never overwritten). |
| Cleanup candidates | Three Text rows are now unused: `shop.style_living_name`, `shop.style_living_desc`, `shop.style_included` (listed in `design/CLEANUP_CANDIDATES.md`). |

**Known issue found while making Woodblock the default (2026-11-21); closed 2026-11-23: Cameron accepted it as is.** on the stage Details screen the organization icons sit on a light plate. In Yezo Office each icon has a dark tile and reaches 8.7 to 1; in Woodblock the tile is light paper and some icons reach only about 2.8 to 1 (the standard is 3 to 1), with a grey halo behind neutral ones. `tests/interaction/party_plate_test.gd` therefore measures those icons in Yezo Office. (Options were a dark tile under organization icons in every style, or redrawn icons; neither is planned.)

## Visitor pictures VI103 to VI125, VI168, VI169; VI100 replaced again; two renames (2026-11-22, Cameron; branch `feature/visitor-images-4`)

| Part | What changed |
|---|---|
| **Replaced picture (flagged)** | **`VI100` (Kenta Aoki) was replaced again** (first on 2026-11-21, now a second time). No other existing picture changed. |
| New pictures | `VI103` to `VI116`, `VI118` to `VI125` (VI117 is not in the upload), plus `VI168` and `VI169`, with their import files. Visitors VI103 to VI125 already had rows; **VI168 and VI169 have no workbook rows yet**, so their pictures wait (see `design/proposals/UPCOMING_VISITORS_VI168_VI169_2026-11-22.md`, with the questions for you). |
| Renames | VI123 is now **Javier Santos** (ハビエル・サントス, was Masato Kondo) and VI124 **Gabriella Santos** (ガブリエラ・サントス, was Michiko Aoki). Name, Japanese name and the romaji cell changed; nothing else did. |
| Font | The shrunken Japanese font was re-subset so the new katakana names draw in Japanese rather than the fallback. |

## VI168 Picante Paul and VI169 Kakata Jishinka; a Seasons column for visitor questions (2026-11-22, Cameron; branch `feature/visitors-vi168-vi169`)

All wording, effects and rooms are **drafts for Cameron**. The full record of his answers is in `design/proposals/UPCOMING_VISITORS_VI168_VI169_2026-11-22.md`.

| Part | What changed |
|---|---|
| Seasons column | The Visitor Questions tab has a **Seasons** column. A question naming seasons is only asked in those months, using the same season table as Events and Levels; if none of a visitor's questions is in season, any may be asked. The exporter checks the names. |
| VI168 Picante Paul (ピカンテ・ポール), Celebrity | Capitol only; Chamber of Commerce (BO05) and Innovation Society (BO16). Four questions, VQ430 to VQ433, one per season, about the brand Doki Doki Picante Pulse. The season's flavor is right (Spring Mikan, Summer Cherries, Autumn Chestnut, Winter Yuzu); the other twelve flavors are out of season or not Japanese, and none repeats across the questions. |
| VI169 Kakata Jishinka (侍臣家 過形), Retired | Capitol only; Members of Parliament (BO17) and Innovation Society (BO16). Four questions, VQ434 to VQ437, on the Liberal Party of the nineties and the Ministry of Ethics and Prosecution. His 1993 ministry and the coalition are never stated; his reactions only hint at them. |
| Rooms | Both use VI14's Capitol room list as a draft; please say where they should appear. |
| Liberal Party | The values Cameron gave are saved in `design/proposals/LIBERAL_PARTY_VALUES_2026-11-22.md`; it is historic and not in the game's parliament, so it is not in the Parties tab. |
| Tests | `tests/test_picante_and_jishinka.gd`: one question per season, the right flavor for each, sixteen distinct flavors, the question drawn matches the current season, no backstory in the questions, Capitol and organizations. |
| To do | Review the other 421 visitor questions for seasonality (noted, not started). |

The four right-answer replies of Picante Paul's questions carry ドキドキ・ピカンテ・パルス as an emphasis (Cameron's note, 2026-11-22). The draft effects were rebalanced to the content budget (a gain needs a cost, every choice 2 to 7 in size), and the Capitol visitor count in `tests/test_offices_content.gd` is now 25.

## Seasons on 42 older visitor questions, rooms for VI168 and VI169, a start-up guide refresh (2026-11-22, Cameron)

| Part | What changed |
|---|---|
| Seasons applied | Cameron approved the draft list (`design/review/visitor_questions_seasonality_draft_2026-11-22.md`) with a rule: a question about a **general matter** also takes the season before ("Autumn; Winter"); a **temporal** matter about what is happening now takes only its own season (VQ230, VQ260, VQ232, VQ250, VQ261, VQ270, VQ323, VQ374, VQ375, VQ380, VQ401, VQ413, VQ416, VQ421, VQ02). 42 Seasons cells were filled. |
| VI168 rooms | ST07, ST113, ST153, ST213, ST281, ST275, ST276, ST282, ST274 (Cameron's list). |
| VI169 rooms | ST07, ST281, ST105, ST110, ST170, ST193, ST118, ST120, ST274 (the suggestion without ST253, ST22 and ST276). |
| Text rows deleted | `shop.style_living_name`, `shop.style_living_desc` and `shop.style_included` (Cameron's go). |
| Documents | `design/NEW_CHAT_STARTUP.md` and the data snapshot in `CLAUDE.md` now describe Decision! scenes, Woodblock as the default, the new visitors and the current counts. |

**Layout fix found by the text sweep (2026-11-22):** adding VI168 and VI169 to the Office Hours room changed which visitor the sweep's fixed random draw picks (it now draws VI74), and that exposed an old problem: at 1080 x 1920 with Normal or Large text, a question whose choices wrap pushed Continue (and at Large, Choice D) partly off the bottom of the screen. The Office Hours window now keeps its usual height but gives up room when the question and choices below it need it, and grows back when they do not (`VisitLayout.fit`, new `shrink_only` option, used by `VisitorScreen`). Nothing changes on a screen where everything already fits.

## Visitor pictures VI126 to VI136 and VI170 to VI173 (2026-11-22, Cameron; branch `feature/visitor-images-5`)

| Part | What changed |
|---|---|
| Where they were | The upload put the 15 pictures in `assets/` instead of `assets/characters/visitors/`; they were moved. |
| Typo fixed | `V134.png` was renamed **`VI134.png`** (Taro Yoshida, Hospital Cleaner). |
| New pictures | `VI126` to `VI133`, `VI134`, `VI135`, `VI136`: all have visitor rows, so they show at once. **No existing picture was replaced.** |
| Pictures without a visitor | `VI170` to `VI173` had no rows; they were drafted the same day (next entry). |
| Still without a picture | 28 of the 173 visitors. |

## VI170 to VI173: four District service workers, 24 draft questions (2026-11-22, Cameron's "Go")

All names, titles, wording and effect numbers are **drafts for Cameron to rewrite**; the descriptions were drawn from the pictures.

| Visitor | Draft | Organizations | Questions |
|---|---|---|---|
| **VI170** Chizuru Nagai 長井千鶴 | Home Care Agency Coordinator | Care and Welfare Council, Labor Federation | VQ438 to VQ443: unpaid travel, night staff, forms, snow-closed routes, mentors, pay |
| **VI171** Mio Sugita 杉田美緒 | Senior Meal Delivery Worker | Care and Welfare Council, Family Network | VQ444 to VQ449: fuel, a skipped lunch, a broken van heater, the menu, paid chat time, cutting delivery days |
| **VI172** Nanami Arai 新井七海 | Visiting Nurse | Care and Welfare Council, Labor Federation | VQ450 to VQ455: travel pay, a patient who refuses help, a snowed-in dialysis patient, overtime, medication records, rural placements |
| **VI173** Reina Mochizuki 望月玲奈 | Courier Rider | Labor Federation, Small Business Owners' Association | VQ456 to VQ461: insurance, snow-day bans, per-parcel pay, fines for road delays, medicine runs, small-shop shipping |

All four are District visitors in the same rooms as VI125 (ST268, ST283, ST284). Each question follows the content budget (a friend-pleasing choice, a rival-pleasing one, a middle path and a refusal; a gain always has a cost) and the right answer rotates through A to D. The four winter questions (VQ441, VQ446, VQ452, VQ457, each a general matter) carry `Autumn; Winter`. `tests/test_visitors_170_to_173.gd` covers it, and the District visitor count in `tests/test_offices_content.gd` is now 132.

## The speech coach on the Rhetoric Training page (2026-11-22, Cameron; branch `feature/speech-coach`)

| Part | What changed |
|---|---|
| Picture | Cameron's `SPEECH_COACH.png` (an older man in a wheelchair with a microphone and headphones, 720 x 815) was uploaded into a folder spelled `captial area`. It now lives in **`assets/characters/capital_area/`**, a new folder kind for **special characters in the Capital Area, outside the Capitol building** (Cameron: the Capitol and the Capital Area are distinct), registered in `data/art.json` (`folders.capital_area`, and `character_prefixes` maps `SPEECH_COACH` to it). Future Capital Area pictures go in `assets/characters/capital_area/` named by their ID. |
| The page | The **Rhetoric Training** tab (Office Management) opens with a card: the coach's picture, the heading **Speech Coach** and the page's own introduction ("Book a session with a speaking coach..."), then the coupon note and the three sessions as before. |
| Name | The heading is a title only: **no personal name has been given**, so none is shown. Please say if he has one (and a Japanese name). |
| Art checklist | A new "Capital Area characters" line lists SPEECH_COACH. |
| Tests | `tests/test_speech_coach.gd`. |

## Rhetoric Training sessions take time: one hour per tier (2026-11-23, Cameron; branch `feature/training-hours`)

| Part | What changed |
|---|---|
| The rule | A Tier 1 session takes 1 hour, Tier 2 takes 2 and Tier 3 takes 3. The number is a new Balance row, **Rhetoric Training: Hours Per Tier** (1), times the tier. |
| When | The hours are taken when the session **begins** ("See a card"). Passing on a card, learning it, or reopening a draw already in progress takes nothing more, and a draw left open when the app closes has already been paid for. |
| Coupons | A Training Session Coupon's free session takes its tier's hours too (decided here; say if a coupon should be free of time as well). |
| No time | The "See a card" button is greyed with the usual reason ("Not enough hours left for that." or "The work week is over."), and a coupon's Use button is greyed the same way. |
| The page | Each session row names its hours: "Tier 2 session  —  500 XP  —  2 hours" (Text rows `rhetoric.session` and `rhetoric.session_one`). |
| Tests | `tests/test_training_hours.gd`. |
## The speech coach has a name: Masayuki Katō (2026-11-23, Cameron; branch `feature/coach-name`)

The Rhetoric Training card now shows **Masayuki Katō** as its heading with **加藤** (the surname, the only kanji given) as a muted accent beside it, then "Speech Coach" and the page's introduction. Two Text rows (`rhetoric.coach_name`, `rhetoric.coach_name_jp`). If he has a given-name kanji, say so and the accent can read in full.
## Checks: the full gate only before a merge; one-area click tests (2026-11-23, Cameron's option A; branch `docs/checks-option-a`)

| Part | What changed |
|---|---|
| Why it was slow | A full `tools/verify.sh` takes 15 to 18 minutes on this 4-core machine: data, boot and about 2,450 unit tests about 3.5 minutes; 54 real-click tests (each starts a fresh game on a virtual screen, 12 to 36 s) about 10 minutes at two at a time; the text sweep in three UI styles about 5 minutes. The old header said 2 to 3 minutes. |
| The routine now | While working: `tools/verify.sh --quick` (about 3 to 4 minutes) and `tools/click_test.sh NAME...` for the click tests of the area touched. The full gate runs once, right before a merge, and a merge still needs its "All checks passed". |
| New tool | `tools/click_test.sh`: runs only the named click tests the way verify.sh runs them; `--list` shows all 54. |
| Docs | `tools/verify.sh`'s header, `CLAUDE.md` section 14 and `design/NEW_CHAT_STARTUP.md` section 4 say this. |
| Closed out | The Woodblock icon contrast item (accepted as is) and the coupon-takes-hours decision (confirmed). |

## The speech coach's kanji: 加藤正幸 (2026-11-23, Cameron; branch `feature/coach-name-kanji`)

Cameron added 正幸 for Masayuki: the muted accent beside **Masayuki Katō** now reads **加藤正幸** (family name first, as is usual in Japanese). The Japanese font was re-subset so 正 and 幸 draw in it. **Merged without the full check at Cameron's instruction** (a one-text change); the speech coach unit test and the data export were run.

## New visitor pictures VI137 to VI166, VI174 checked; VI174 Harue Kobayashi added (2026-11-23, Cameron; branch `feature/visitor-images-6`)

**Review of the upload (28 files):**

| Check | Result |
|---|---|
| Replaced pictures | **None.** All 28 are new files; no existing picture changed. |
| Valid files | All 28 are PNGs in `assets/characters/visitors/` and imported (import files added). |
| Rows | 27 match a Visitors-tab row (`VI137`, `VI139` to `VI143`, `VI145` to `VI163`, `VI165`, `VI166`). `VI174` had none; it is drafted below. |
| Low resolution (flag) | `VI143` (Mika Kobayashi) is **397 x 915**, under half the usual 720 x 1648 and soft at portrait size. `VI79` (Rera Saru) is 411 x 1122 (it was 154 x 493 before it was redrawn; better, still small). Every other picture is at least 413 x 1181. |
| Gaps left | **1 of 174 visitors has no picture: `VI19`.** Every other visitor has one, and every picture has a visitor. |

**VI174, a draft for Cameron to rewrite.** From the picture (short brown hair with orange tips, glasses, a cow-print vest, a grey apron, pink boots, a big grin, a jug of milk) and the sister link to VI154 Kimiko Hasegawa, Dairy Farmer in Nakashibetsu:

| Part | Draft |
|---|---|
| Name | **Harue Kobayashi**, 小林春江 (Cameron, 2026-11-23: the family-name kanji VI143 Mika Kobayashi has; a different name from her sister Kimiko Hasegawa) |
| Title | Farm Creamery Owner |
| Office and rooms | District; the same rooms as her sister (ST270, ST287, ST288) |
| Organizations | Rural Revitalization Council (BO30), Small Business Owners' Association (BO25); Taxpayers' Alliance (BO23) as the cost-minded rival |
| Questions VQ462 to VQ467 | lighter inspection rules for small bottlers; a cheese-room license fee; school lunch milk for local farms; a snow-closed delivery route to Kushiro (`Autumn; Winter`); farm-of-origin labels; succession for a farm with a creamery. Real places only (Nakashibetsu, Kushiro). The right answer rotates through A to D. |
| Tests | `tests/test_visitor_174.gd`; the District count in `tests/test_offices_content.gd` is now 133. |

## VI19 Sora Kudo's picture arrives: every visitor has one (2026-11-23, Cameron)

`VI19.png` (592 x 1452, Ferry Captain Sora Kudo) was uploaded; it is a new file and replaces nothing. With it **all 174 visitors have a picture** and every picture has a visitor. The import file is added. Merged after the quick check.

## Parliament opens on 18.10.15; Yun-hee Seong (2026-11-23, Cameron; branch `fix/ds01-oct15-and-yun-hee`)

| Part | What changed |
|---|---|
| DS01 date | The Prime Minister's Opening Address (EV47, scene DS01) now opens on **Monday 18.10.15**, the day parliament opens (it was 18.10.08). Events On Date and Decision Scenes Opens both read 18.10.15. It shows on the Events screen's "Coming up" list from 18.10.08. |
| Name order | **OP74** is now **Yun-hee Seong** (was "Seong Yun-hee"), matching Lee-min Seong's order. The opponent data, the art checklist and the tests that mention her follow from the Opponents tab. |
| Tests | Date-pinned Decision! and events tests moved a week (week 2, 18.10.15); one new check that nothing opens on Monday 18.10.08 or the Friday after it. |
| Not part of this | The rules asked for with it (staff arranging evening travel the day before a Decision!, keeping levels from running over a Decision!) are in `design/proposals/P15_CPTPP_WHIP_PLAN_2026-11-23.md` and wait for "Go". |

## P15: the CPTPP Decision! sequence, two whips and two votes (2026-11-23, Cameron; branch `feature/p15-cptpp-whip`)

| Part | What changed |
|---|---|
| The chain | DS02 opens **Monday 18.10.22** and has eight follow-ups (approved): DS03 Home Front (Optional, Wed 18.10.24 to Thu 18.10.25, so a long level can outlast it and the Start anyway card shows) and DS04 Business Lobby (Optional, Wed 18.10.24 to Fri 18.10.26), DS05 Resu on the amendment and DS06 Resu on the final (Thu 18.10.25, back to back), DS07 the party whip (Fri 18.10.26), DS08 the amendment vote and DS09 the final vote (Mon 18.10.29, the same sitting), DS10 After the Vote (Optional). Every vote falls before Tuesday 18.10.30; the exporter checks it (`Must End By`). |
| Two whips | OP29 Imekanu Resu, Minister of Agriculture, whips every player in her own scenes: Aye on the amendment, Nay on the final vote. The party whip comes after and only on the final vote; the amendment is a free vote for the party. Siding with a whip moves on; pushing back starts **Whipped into Line** (ST290). Lose one fight and that vote is locked to what that whip asked; lose both whips on the final vote and the player must abstain, taking both penalties. |
| Votes | **BI51** the amendment (34 Aye, 58 Nay, 9 abstain: fails) and **BI52** Joining the CPTPP (63, 29, 9: passes) from Cameron's Story Votes sheet, Absent counted as abstain; no member-level copy is kept, the Floor Votes party positions hold the numbers. Floor Votes gains **Decision Scene**; Decision Scenes gains **Whip Bill, Whip Line, Minister, Vote Bill, Max Follow-Ups, Must End By**. |
| People | OP132 Tomoe Sakamoto, OP133 Isamu Takaoka, OP134 Nobuko Ezaki (Party Whip's Office, party blank: the whip wears the player's party) and visitors VI175, VI176 (they ask the existing whip questions VQ62 to VQ64); `art.json` `character_aliases` gives each opponent its visitor's picture. Parties gains three whip columns, Rules `whip_bands` and `whip_stage`. |
| Rules | A level that would run over a Mandatory Decision! is refused; one that would outlast an Optional window asks first. When a Mandatory scene opens and the player is at the other office, the staff's after-hours trip costs 100 XP (or all they have). A follow-up waits for the fight or vote its earlier scene started. |
| Tests | `test_whip_pick.gd`, `test_decision_clash.gd`, `test_whip_scenes.gd`, the click test `whip_fight_test`, and an exporter check for every new column. Review pictures: `design/review/p15_cptpp_whip_2026-11-23/REPORT.md`. |
| Also recorded | VI143 (Mika Kobayashi, 397 x 915) was accepted on screen: no redraw (Cameron, 2026-11-23). |

## P16: Capitol venues, phase 1 (2026-11-23, Cameron; branch `feature/p16-capitol-venues`)

| Part | What changed |
|---|---|
| Step out | A button on the Capitol office opens a place map: the Capitol Building (Cafeteria, Library, Gardens) and the Capital Area (Speech Coach, Sapporo Stage, Super Station). Walking is free; every venue is open every day; the Library, Stage and Station are greyed "Coming soon". Hidden at the District office, greyed with a reason during a level or when the week is full. |
| Cafeteria and Gardens | Eat with Colleagues and People Watching cost 1 hour a visit. Each venue deals 12 lines a day (seeded by run, day and venue, so a reload never reshuffles); Keep listening reveals up to 8 a day free, then one dry line and "Come back tomorrow". |
| Rhetoric tips | About 1 in 8 lines is a tip about a stage's Favored Suit or an opponent's lead suit, only for levels on offer this week or the next Decision!. Up to 10 are held, each for 14 days; a new one replaces the oldest; the same target refreshes. They show in the tip box, as a Tips button and pop-up on the Levels list, a "tip" badge on a level, and a mark under the tipped room in the briefing. |
| Speech Coach | Now a Capital Area venue; its activity opens the Rhetoric Training page unchanged (sessions, coupons, 1 hour per tier). The Rhetoric Training tab is gone from Office Management. |
| Data | New tabs Venues (6), Venue Activities (6) and Venue Lines (90); the 56 hint and UI Text rows; Rules rows `venue_walk_hours_building`, `venue_walk_hours_area`, `venue_daily_set`, `venue_daily_heard`, `venue_hint_share` (8 = one in eight), `tips_max_held`, `tips_days`. Exporter checks for every column. The run gains `run_seed`, `venue_days`, `venue_heard_once` and `held_tips` (old saves load with none). `GameState.levels_on_offer()` now holds the Levels list's filters. |
| Tests | `test_venue_rules`, `test_venue_lines`, `test_rhetoric_tips`, `test_venue_state`, the click test `venue_test`; the Rhetoric Training click path now goes through Step out. Review pictures: `design/review/p16_capitol_venues_2026-11-23/REPORT.md`. |

## Venue wording: no automatic "You overhear", opponent tips read as a condition (2026-11-23, Cameron; branch `feature/p16-venue-wording`)

| Part | What changed |
|---|---|
| "You overhear..." | No longer added to Gardens tips. A line that wants it writes it in its own words. |
| Opponent tips | Marked under every room the person can be seated in, and worded as a condition: "If {name} is seated here, they respond to [suit]". A stage tip is unchanged. |
| Guide | The rules, style guide and hint and chatter guidelines are compiled in one claude.ai doc; `CONTENT_GUIDE.md` points to it. |

## Tip wording: each suit gets a grammatical phrase; hint phrasings reviewed (2026-11-23, Cameron's comment on the venues guide)

| Part | What changed |
|---|---|
| Suit phrases | Tips say "responds to earnest / emotional / appealing / data-driven / divisive / duplicitous rhetoric" instead of the suit's name; the suit chip stays only in the Tips you hold list. A stage tip reads "The audience in the {stage} responds to ...". |
| Phrasing review | Eleven hint phrasings rewritten: no past events ("last session", "once changed a vote"), no invented facts about people ("half the committee are accountants"), and the people in the room, not the stage, do the liking and deciding, so a TV debate or a press conference reads right. |

## P16b: suit phrases, American spelling, weekend hours, tip slots from hint rows (2026-11-23, Cameron; branch `feature/p16b-venue-rules`)

| Task | Status before | What changed |
|---|---|---|
| 1. Suit phrases | Partly matched (mechanism built, three values differed) | `tips.rhetoric_emotional` is "emotive rhetoric", `_data_driven` "logical rhetoric and data", `_duplicitous` "double-speak". The test now checks the six values and fails on any Text row saying "rhetoric of". |
| 2. American spelling | Partly matched | "theatre" became "theater" in the Earnest stage hint. No other British spelling found in the venue content. |
| 3. Hours, weekdays and weekends | Mostly matched (the hours were already the current phase's pool) | The reasons now say weekday or weekend (two new Text rows), and a refused visit or a look at a venue deals no set. |
| 4. Tip slots from hint rows | Matched | Tests added; the exporter now fails a hint row with Text or a Topic other than `hint`. |

## Venue backgrounds arrive: Gardens follow the season, the Speech Coach page gets its studio (2026-11-23, Cameron; branch `feature/venue-backgrounds`)

Fourteen new pictures in `assets/backgrounds/` (all landscape, 1456 x 816 for rooms and 1792 x 672 or 1792 x 603 for stations). Only Capitol-side work was done; the District places are noted below and left unbuilt, as asked.

| Picture | Used now? |
|---|---|
| `CAPITOL_CAFETERIA`, `CAPITOL_GARDENS`, `AREA_COACH_STUDIO` | Yes: the Cafeteria and Gardens screens, and the Speech Coach page (a new picture at the top). |
| `CAPITOL_GARDENS_AUTUMN`, `CAPITOL_GARDENS_WINTER` | Yes: a venue shows `<its background>_<SEASON>` when that file exists, else the plain one. Seasons are rules.json's table (September to November autumn, December to March winter), the same one the seasonal levels and events use. Any venue gets seasons by adding such files. |
| `CAPITOL_LIBRARY` | Named by the Library's row already; shows when the Library is built ("Coming soon" today). |
| `AREA_SUPER_STATION`, `AREA_SUPER_STATION_TRACKS` | Not wired: Sapporo Super Station (the Departures venue) is "Coming soon". Two views: the concourse and the tracks. |
| `AREA_SAPPORO_STAGE` (renamed from `AREA_SAPPORO_STAGE_STAGE`, Cameron's say-so), `AREA_SAPPORO_STAGE_WINTER` | Named right for the Sapporo Stage row and the seasonal rule; shown when the Stage is built ("Coming soon" today). |
| `AREA_NOHEJI_STATION`, `AREA_TEINE_WARD_STATION`, `AREA_AKENO_SHINMACHI_STATION`, `AREA_DAIKOKU_STATION` | Not wired: District stations, noted for the later District venues work. Renamed 2026-11-24 (Cameron) from Aomori, Sapporo West, Tomakomai and Wakkanai to the District office each serves. |

Code: `VenueRules.seasonal_background`, `VenuesController.venue_picture_id`, the studio picture in `OfficeScreen._show_speech_coach_page`, and a `venue:gardens` screenshot case. Tests: two in `test_venue_rules.gd`.

## Travel at the stations: Cameron's decisions on the mock-up (2026-11-24, Cameron; branch `docs/travel-stations-mockup`; nothing built)

Mock-up: `design/proposals/img/travel_stations/` (board and eight screens).

| Question | Decision |
|---|---|
| Plane tickets and the private car | As mocked up: the plane boards on the concourse (no tracks), the car is listed greyed for protagonists who do not have one. Stations are the hub for travel for now. |
| District offices | Get **Step out**, listing the local station. |
| District station picture names | Named for the District office they serve: `AREA_DAIKOKU_STATION` (PC01), `AREA_AKENO_SHINMACHI_STATION` (PC02), `AREA_TEINE_WARD_STATION` (PC03), `AREA_NOHEJI_STATION` (PC04). The files are renamed. |
| Mixed levels with built-in trips | Travel **stays built into the level**: the trip is taken as the level begins, with the level briefing's own "Travel by" row, unchanged. |

Not built yet: moving the train strip, the mode row and the Travel page to the Super Station and the District stations. That needs a build brief (it touches the Office screen, the venue map and the trip rules) and is outlined for approval before any code.

## Travel at the stations: built (2026-11-24, Cameron; branch `feature/travel-at-stations`)

Cameron's go-ahead on the mock-up and his decisions (above), built as one piece. The train slider is the same component, unchanged in look and behavior (no extra marks).

| Part | What changed |
|---|---|
| The Office | The train strip and the row of ways to go are gone. Step out shows at both offices. |
| Capitol | Sapporo Super Station is built (VN06): the concourse with the Departures card and a To the tracks button, then the tracks screen with the strip. A plane or car leaves from the concourse. Only the protagonist's own fast mode is listed (Cameron, 2026-11-24: no plane for a protagonist who cannot use it, unless other destinations are added); the other is not shown at all. |
| District | One place, `{office} Station` (new Venues row VN07, zone District, new Venue Activities row VA07): one screen with the Departures card and the strip. Its picture is `AREA_<OFFICE>_STATION`, so the renamed files are found by office. |
| Trip | Unchanged (confirm sheet, fade card, hours, tickets, train encounters). Arriving closes the station screens. Travel in a level stays built in. |
| Workbook | 7 new Text rows (`station.*`, `venue.zone_district`), HT36 and HT37 rewritten (three sentences each), `venue.refuse_elsewhere` reworded ("You cannot get there from this office."). Script: `tools/workbook/archive/travel_stations_build.py`. |
| Exporter and tools | Zone District allowed; the art checklist expands the four station pictures and the tracks picture; screenshot, text-sweep and touch-target audits cover the station screens. |
| Tests | New rules and state tests; the travel click test now drives the stations. |

Note on the mock-up: it showed a plane for Kenshin Sako (PC01). The Balance rows give PC01 a private car (4 h) and only PC04 a plane (2 h), so the screens follow the data.

## Characters: the person's page puts the name on top, a big picture in the middle, the facts low (2026-11-24, Cameron; branch `fix/characters-detail-layout`)

On the Characters list's detail page for someone you have met, the name is pinned to the top, the picture is trimmed of empty margin and fills all the room between, and the four facts (name, Japanese name, title, party, organization) and Back sit at the bottom. A person not yet met keeps the old centered page. No rule or wording changed. Screenshot case: `popup:characterdetail`.

## The District's Old Shrine and Local Shotengai on the Step out map (2026-11-24, Cameron; branch `feature/district-shrine-shotengai`)

Eight new backgrounds (`AREA_SHRINE_PC01` to `PC04`, `AREA_SHOTENGAI_PC01` to `PC04`, one of each for every protagonist) and two activity icons (`ACT_SHRINE`, `ACT_SHOTENGAI`) arrived.

| Part | What changed |
|---|---|
| Step out at the District office | Now lists three places under "Around <office>": the station, the Old Shrine (VN08) and the Local Shotengai (VN09). The shrine and shotengai show their own protagonist's picture (a `{PC_ID}` token in the Background cell, filled from the protagonist). |
| What they do | Nothing yet: both are "Coming soon" until Cameron says what a visit gives. Their Venue Activities rows (VA08, VA09) use two placeholder kinds, `shrine` and `shotengai`, which the exporter now accepts. |
| Map cards | Every place card (Capitol too) has a small square of its picture at the left, with the name, Japanese accent and blurb beside it, as in the mock-up. |
| Art checklist | Lists each protagonist's shrine and shotengai picture, and the two new venue icons (`VEN_SHRINE`, `VEN_SHOTENGAI`) still to draw. |

Names, blurbs and Japanese are Claude's drafts. The Places tab has real names for each protagonist's shrine and market (Hokumon Shrine, Tarumae Shrine, Ishikari Benten Shrine, Osorezan Bodaiji or Tanabu Shrine; Wakkanai Central Arcade, Tomakomai Port Fish Market, Benten historic street, Towada Farmers' Market); the venues use generic names until Cameron says whether to show those.

## Venue activities: the Old Shrine, the Local Shotengai and the Library (2026-11-24, Cameron; branch `feature/district-shrine-shotengai`)

Cameron's spec for what each place lets the player do, built as one piece with the shrine and shotengai places above (they merge together). A venue now lists **every** activity it has, one card each, showing cost, what it gives and how many times are left today before it is pressed; doing one shows a result card.

| Place | Activity | Cost | Gives | Limit per day |
|---|---|---|---|---|
| Old Shrine | Clean the surroundings | 2 h | +2 Shrine Association, Buddhist Temples Association, Our Traditional Society | 2 |
| | Place 1,000円 in the saisenbako | 1,000円 | +2 to the same three | 1 |
| | Pay your respects | 1 h | counted; gifts at 5, 30, 75 and 150 times | 1 |
| Local Shotengai | Distribute district office flyers | 2 h | +1 District awareness | 1 |
| | Speak through a megaphone | 3 h | -1 Constituency Voters, -1 Local Kōenkai, +3 District awareness | 1 |
| | Treat local kōenkai members to a meal | 1 h, 15,000円 | +3 Local Kōenkai | 2 |
| Library | Nap | 2 h | +1 energy in the next stage | 1 |
| | Read about management practices | 2 h | +1 work hour for all staff today (+2 from the 51st use) | 1 |

Shrine gifts (Venue Milestones tab, cumulative count of Pay your respects): 5 gives 5,000円; 30 gives a free rhetoric training coupon; 75 gives +10 to the three organizations and District awareness; 150 gives +25 to the same and 100,000円. The screen shows only "Times done: N"; the gifts are a surprise. The Library's Browse the Shelves stays as a greyed Coming soon row.

| Part | What changed |
|---|---|
| Workbook | Venue Activities has six new columns (Rewards, District Awareness Δ, Staff Hours, Bonus After Uses, Bonus Staff Hours, Result Text) and a new Venue Milestones tab (VM01 to VM04). A new Kind `act` (the two placeholder kinds `shrine` and `shotengai` from the places commit are gone). 17 Text rows. Script: `tools/workbook/archive/venue_activities_build.py`. |
| Rules | `VenueActivities` (pure): daily limits, the use log, the staff-hour bonus, milestones crossed. `VenueRules.venue_built`. |
| Game state | `do_activity`, `activity_refusal`, `activity_gives_lines`; saved: `venue_activity_log`, `venue_activity_totals`, `staff_activity_hours`. The Library's staff hours join the Office-box hours in the staff day (`staff_office_hours`). |
| Screens | `VenueActivityViews` (the card), `VenuesController._show_activities` and a result card. |
| Funds limit | A Funds gift is told as the part that fit under the Funds limit (the 150th respect gives up to 100,000円, less if the player is already near the limit). |
| Tests | `test_venue_activities.gd` (rules), `test_venue_activity_state.gd` (the run), the venue click test drives the Library and the shrine. |

Follow-up on the same branch: a long screen title ("National Assembly Library" at the large text size) now steps down in size until it fits the width of the screen (`OfficeScreenFrame._fit_title`); before, it pushed the whole Library screen wider than the phone. Found by the text sweep, which now covers the shrine, its result card and the Library.

## Speech Coach: two practice activities beside Rhetoric Training (2026-11-24, Cameron; branch `feature/speech-coach-activities`)

The Speech Coach's screen now lists three cards: **Rhetoric Training** (opens the page, as before), **Practice your talking points** (1 h, 10,000円, +1 to the gaffe limit for the next stage, once a day) and **Work on your speech timing** (1 h, 20,000円, +1 turn for the next stage). The effects are the same one-stage bonuses the Tea and Wristwatch items give (`GAFFE_CAP`, `TURNS`), so they are handed to the next stage's setup.

Cameron gave a daily limit for the first only. The second is **once a day too**, so the bonus cannot be stacked without end; say if you want that changed. Workbook script: `tools/workbook/archive/speech_coach_activities_build.py` (VA16, VA17, three Text rows). Wording of the two result lines is a draft.

## Body text is Antaka Brush Text in Woodblock and Living Office (2026-11-24, Cameron; branch `feature/antaka-body-font`)

Woodblock's body face was Shippori Mincho B1 and Living Office's Zen Kaku Gothic New; both now use Antaka Brush Text, as the project did before the UI styles (P9). Headings stay Antaka Brush Display. Broadcast is unchanged (Barlow Condensed titles, Noto Sans JP body). Antaka Brush Text draws lowercase as small capitals, so body lines are wider; the text sweep checks every screen at every text size. `scripts/ui/UiStyleTheme.gd` names the fonts; `theme/cop_theme_woodblock.tres` and `cop_theme_living.tres` were rebuilt with `tools/build_theme.gd`. The `CLAUDE.md` fonts line is updated to match.

Follow-up on the same branch: with the body text in Antaka Brush Text, the Inventory and Details buttons on the battle screen came out about 10 px taller, which pushed End turn 10 px off the bottom of the 9:16 screen at the large text size (the text sweep and the aspect matrix click test both caught it). First fix tried: the opponent picture's minimum height 300 px instead of 320. **Reversed on Cameron's say-so (the character image has priority):** the picture is 320 px again, and the room is won from the two buttons instead. The battle's Inventory and Details buttons (metadata `compact`) are cancel buttons with 4 px of top and bottom padding instead of 8 (`Layout.COMPACT_CANCEL_VARIATION`), about 12 px shorter.

## P17: economy rebalance, the hourly standard (2026-11-24, Cameron; branch `feature/p17-economy`)

Cameron's economy review, built as briefed (`P17_ECONOMY_PROMPT.md`). One hour of play at standard difficulty now pays **8,000円 and 20 XP**; a room pays hours x that x a difficulty factor from its room type's starter-kit win rate in a fresh balance audit; a level adds a completion bonus by tier. The full report, with the bands, totals and every difference from the brief, is `design/bench/p17_economy_report.md`.

| Step | What changed |
|---|---|
| 1. Bands | Fresh starter-kit sweep (`tools/balance_audit.sh`), room types banded Easy 0.8, Standard 1.0, Hard 1.25, Very hard 1.5; bands saved in `design/bench/p17_bands.json`. |
| 2. Room pay | `tools/economy_apply.py` (rates as named constants, rerunnable, `--dry-run`): Win Funds and Win XP on 284 of 290 stages. A room that paid no Funds still pays none. |
| 3. Level bonus | Tier 0 none; tier 1 10% and tier 2 25% of the rooms' total (a level with no Funds bonus keeps none): 122 levels. |
| 4. Dues and wages | Balance: dues reward 15%, dues step 5,000円, staff wage 10%, new `Dues: Max Per Week` 90,000円. `PartyDues.week_dues` caps the dues, then the National-awareness relief comes off. Funds earned this week are counted before the Funds limit clamps them (`MetaRules` `requested`). The week-cost screen says when the limit holds the dues down. |
| 5. Prices | Commission Policy Research 12,000円, Press and District Engagement 24,000円; events EV03, EV05, EV06, EV31, EV35 cheaper; EV04's gains x4; the Paid Train Ticket gives +1 with the Commuter Committee only. |
| Campaign Pressure dues | Relaxed share 10% (was 5%), Standard 15%, Harder 20%: five either side of Standard (Cameron's call, 2026-11-24). |
| 6. Tests | `test_economy_p17.gd` (no Funds where there were none, the limit, Funds earned above the Funds limit, 10% wages); the briefing record's pay figures refreshed; tests that pinned the old wages, ticket standing, non-combat XP rate and bonus counts updated. |

## P18: the National Assembly Library's Codex and reference desk (2026-11-24, Cameron; branch `feature/p18-library-codex`)

Built as briefed (`SPEC.md` and `P18_LIBRARY_CODEX_PROMPT.md`). Cameron approved the schema first and chose: one hidden placeholder row per category, Nap and Read under the Reference desk tab below the desk, the kanji seal as drawn, and no XP for Room files.

| Step | What changed | Rows added | Tests added |
|---|---|---|---|
| 1. Codex | `read` is a built kind; Browse the Shelves opens the Codex tab. Categories, closed scrolls (NEW, Sealed), the reader with Previous, Roll up and Next, the first-read XP once, the four unlocks, "Added to the Codex" under a venue line. Scroll look is 14 colour and 13 other tokens per style in the UI Styles tab (`ScrollStyle`, `ScrollPaper`, `ScrollRoller`, `CodexViews`). | Library Documents tab (LD01 to LD03, hidden drafts); Rules `codex_first_read_xp`; UI Styles US130 to US213; 48 Text rows (`codex.*`, `desk.*`, `tips.source_library`) | `test_codex_rules.gd` (10), `test_codex_state.gd` (13) |
| 2. Reference desk | Kind `research`, VA18 (2 h, once a day). Room picker, the six-style reading with five-step meters, the tip box, the tip added through `RhetoricTips` (source `library`) and a Room file that lives as long as its tip. | Venue Activities VA18 | in the state tests above; the venue click test drives the desk, the Room file and the reader |
| 3. Saving | `codex_found` and `room_files` are saved; an old save has only its start and own-party documents and no Room files. | | state tests |
| 4. Checks | The exporter checks Library Documents (IDs, categories, unlocks, `line` documents named by a line and the reverse, `law` values, `own_party` parties) and warns on DRAFT rows. The text sweep draws the three screens. | | `tools/test_venue_exporter.py` (12 new) |

Differences from the spec: the desk's hours and daily limit live on the activity row (Hours 2, Per Day 1), so there are no `reference_desk_*` Rules rows; the Room file keeps its read mark when its room is researched again; the reader uses the Office's dimmed ground of each style rather than a separate picture. The three placeholder rows are in the tab so the structure is visible, and are hidden until their Note stops beginning with DRAFT.

## The place map's cards use a wide picture banner (2026-11-24, Cameron; branch `feature/place-card-banner`)

Each place on the Step out map now shows its picture as a wide banner across the top of the card (in the season it is now, so the Gardens follow the year), then its name, Japanese name and blurb, then Go. The 170 px thumbnail is gone. Cameron picked this from a mock-up of three ways to use a venue picture or the unused `VEN_*` icons (`design/review/venue_icons_2026-11-24/`) and chose the picture without a new icon; the Venues tab's Icon column and the nine `VEN_*.png` rows in the art checklist are therefore not needed by the map (left in place until Cameron says to remove them: candidates for `design/CLEANUP_CANDIDATES.md`).

## Area Characters: open-world people who speak in venues and stand over their backgrounds (2026-11-25, Cameron; branch `feature/area-characters`)

Cameron's design: a new tab for open-world characters, with a prefix on each ID. `VEN##` are specific venue characters (limited by a **Site** column, such as the speech coach), `CA##` appear in the Capital Area, `CB##` in the Capitol interior (Cameron's choice over `CP##`, which the Cosmetic Packages use) and `DI##` in the District. A venue pulls its zone's prefix unless a line names a VEN person; a line whose Speaker is `area` takes someone from the venue's pool.

| Step | What changed |
|---|---|
| Tab and checks | **Area Characters** tab (`area_characters.json`); the exporter checks the ID shape, that a VEN person has a Site, that every Site names real venues of the right zone, and that a line's speaker can appear at its venue. |
| Speech coach | `SPEECH_COACH` is now **VEN01** (picture `assets/characters/area/VEN01.png`, folder renamed from `capital_area`); his name, kanji and title are read from his row, so the Text rows `rhetoric.coach_name`, `coach_name_jp` and `coach_title` are no longer asked for (left in place). |
| Pictures | `art.json` maps `VEN`, `CA`, `CB` and `DI` to the area folder; the art checklist lists each person. |
| Overheard lines | A line an area person speaks puts the person full height over the venue's background with the card at the foot (`VenueSceneViews`); any other line keeps the plain card. The tag of a line at a place other than the Cafeteria or the Gardens is the place's name. |
| Tests | `test_area_characters.gd` (pool and Site rules, the seeded pick, the prefix folders, the coach as VEN01, speaker `area`, and the scene against the plain card for Cameron's six sample lines, used as fixtures: none is in the data); `tools/test_venue_exporter.py`; the text sweep draws the scene. |

Not built: lines for Capital Area and District places. Only the Cafeteria and the Gardens deal lines, so those venues need a line pool before their people can be overheard in the game itself.

## Overheard lines: a passing line every few moves, with the places and seasons in the workbook (2026-11-25, Cameron; branch `feature/overheard-lines`)

Cameron chose "every N moves" from three ways to make venues trigger lines, with N = 6, a wobble of 2 and a priority weight of 5, and asked that new venues and seasons need no code and that venue-specific lines beat general area lines.

| Step | What changed |
|---|---|
| Workbook | Venue Lines gets a **Where** column and the Pool value `overheard`; Venues gets **Overheard Every**; four Balance rows (`Overheard Every` 6, `Wobble` 2, `Specific Boost` 5, `No Repeat` 4); Cameron's six sample lines are rows (Capital Area, District and Capitol Building, speaker `area`). |
| Rules | `OverheardLines`: where a line fits (venue, zone or tracks), the pace and its seeded wobble, the weighted draw with the boost for a line that names the place, and the recent-line skip. The move counter, recent list and line count are saved; an old save starts at 0. |
| On screen | Go (and To the tracks) counts a move; on the N-th a line is overheard first (the stand-over scene for an area speaker, the plain card otherwise) with one Continue button, and the place opens after it. |
| Checks and tests | The exporter checks Where (places that exist, `/tracks` only on a station, no hint rows, speakers who can appear there) and Overheard Every; `test_overheard_lines.gd` (18) and 10 exporter cases. |

Your draft places map as: the Capitol and the Capital Area and District streets are zone names; Capitol Gardens, Library, the Shotengai and the Old Shrine are their venue IDs; Sapporo Odori Park is the Sapporo Stage (VN05); the station concourse is VN06 and the tracks `VN06/tracks`. The six sample lines are in the data; the Capital Area and District zone lines are heard at the stations, the shrine and the shotengai.

## Tester reports: the Marketplace's Back control, and "a bill comes up" for a level (2026-11-25; branch `feature/overheard-lines`)

| Report | Cause | Fix |
|---|---|---|
| "The back to office button is gone" (Android, Marketplace after a hosted event result) | A pop-up card wraps the buttons it borrows (its Back). When the Marketplace was drawn again on the same panel, the Back control kept the wrapping and shrank to one letter wide and many lines tall, so it could not be seen or tapped. | `dress_back` always sets one line (and marks it so nothing wraps it again); the card's `undress` turns wrapping off. `test_frame_back_button.gd` repeats the card-then-frame sequence. |
| "A bill opened after the district tour, but the level is District Tour" | The reveal sentence `item.hosted_reveal` said "a bill comes up"; what a gathering reveals is a level. | Now "Over the evening a new subject comes up: {name}. It is now open to you to pursue." (Cameron's wording.) |

## The Marketplace keeps your place after a purchase (2026-11-25; branch `feature/overheard-lines`)

A tester's idea (Android, 2026-11-24): "when purchasing an item don't spring back to the top of the page". Buying redraws the Marketplace; it now returns to the scroll place it had when drawn again on the same tab (`OfficeScreenFrame.restore_scroll`, waiting for the cards to be laid out), and a tab change still starts at the top. `test_market_scroll.gd`. Other screens that redraw after a button press were not changed.

## Tester reports: Staff Assignments text (2026-11-25; branch `feature/overheard-lines`)

| Report | Fix |
|---|---|
| "Staff text is too hard to read, could just be regular colour" (the staff result lines on the new-week screen, "Fair fit" in pale grey) | The result lines use the room's own ink; the words ("Strong fit", "Fair fit", "Poor fit") already say how well they suited it. The gold, grey and red frames on the task boxes are unchanged. |
| "The assignments said the outcome would be shown at the end of the day, not the end of the work week" | `assign.locked_note` now reads "Locked in. The results are shown at the end of the week." (Claude's draft wording for Cameron.) The results are settled each day and shown on the new-week screen. |
| "Vertical text" (Staff Assignments, "Every task has been given out." one letter per line) | The empty-tray message sat inside the wrapping flow of task chips, which gave it no width once the Office frame released its fixed width. It now sits in a column. `test_staff_assign_empty_tray.gd`. |

## Genderless text about unnamed people (2026-11-25, Cameron's playtest note; branch `fix/genderless-events`)

Cameron noticed a train reaction that said "He": unless a text is tied to a specific character it must be genderless. 94 rows about unnamed people were reworded with the person's role or a singular "they" (all Claude's drafts for Cameron): 78 event rows (title, flavor, choice, result and kept-promise text, including the six train events EV105 to EV110) and 3 shared decline lines in the Text tab, 3 gendered nouns (grandson, grandmother, old man), 9 Office notices and 6 venue lines. Left as they were, because they are tied to a named character: Hanako Okuda (EV74), Ayako Kudo (EV81), Minister Resu (EV114, EV115) and the venue lines spoken by a named person (such as OP75's grandmother). `test_events_genderless.gd` fails the build if a new event, Office notice or venue line about an unnamed person says he, she, him, her, his, man, woman, boy, girl and the like; a new event about a named person is added to its NAMED list.

Not changed, and for Cameron to decide: the 34 room questions in `questions.json` (an audience member asks "my mother ... she", "my uncle ... his shop"; relatives are gendered by nature), the visitors' and staff members' own lines (they are named characters), and `rules.json` notes.

## Cafeteria seats and meals, and Catch Up on Paperwork (2026-11-25, Cameron's playtest ideas; branch `feature/cafeteria-seats`)

Cameron's ideas, built from his answers (meals free, the Ainu bonus drawn at random between the two Ainu groups, the paperwork button beside Step out).

| Piece | What it does |
|---|---|
| Venue Choices tab (new) | Seats and meals for any venue (Venue ID, Step, Name, Blurb, Party, Weight, sure Rewards, Party Opinion, XP, then a Chance 1 in N with Extra Rewards, Extra Party Opinion and Extra Tip). The Cafeteria has **11 seats** (a member of each of the six parties, the mixed-party table, young staffers, a member and a staffer, older staffers, anywhere open) and **10 meals**. Every name, blurb and extra is Claude's draft; the 1 in 10 odds on meals and paperwork are Cameron's. |
| Eat with Colleagues | Asks where to sit (three seats drawn by weight from a seed of the run, day and lunches taken, so a reload shows the same three) and what to eat. **The hour is taken when the meal is ordered**, so backing out costs nothing. A party's table gives +1 to that party's opinion of you (your own party: Party support); each choice may give an extra on its chance (a rhetoric tip about a room or about one of that party's members; +1 to a group; one of two Ainu groups for the Sito dumplings). The odds and what they may give are shown on the card before choosing. A lunch result card says what landed, and Listen in opens the conversation as before. |
| Catch Up on Paperwork | A button beside Step out at both offices (VA19, Kind `office`, Venue ID `OFFICE`): asks first (cost and odds), takes one hour and 1 time in 10 gives +1 to Party Headquarters, Party Faction, Party Activists, the Candidate Selection Committee or Members of Parliament (an explicit pool in the cell, so it can be edited). Venue Activities gets Chance and Extra Rewards columns. |
| Tests | `test_venue_choices.gd` (16), 10 exporter cases, the venue click test now picks a seat and a meal. |

Not built: lines spoken at a table (a seat could add its own overheard lines); say if wanted.

## Staff assignment drag and drop on a phone (2026-11-25, a tester's report; branch `feature/cafeteria-seats`)

Report (Android): "The staff assignment drag and drop feature was not working." The task chips already ask `DragScroll` to leave their drags alone, so the code path was right on a desktop and in the click tests. **Diagnosis (not reproduced; there is no touchscreen here):** on a phone Godot's own touch panning in the list's `ScrollContainer` runs as well as `DragScroll`, takes a finger's drag from a chip before the chip's drag-and-drop can start, and would scroll the list a second time. **Fix:** `DragScroll.attach` now sets the scroll's `scroll_deadzone` to a number no finger can cross, which turns the built-in panning off on every list `DragScroll` scrolls (`test_drag_scroll_deadzone.gd`). If a drag still fails on the phone, the fallback is a hold-to-pick-up of the chip's own; tapping a task and choosing who does it works either way.

## Cameron's draft overheard lines (550) and the venue character pictures (2026-11-25, Cameron; branch `feature/venue-lines-draft`)

Cameron uploaded 57 venue character pictures (`assets/characters/area/`) and a draft sheet of 550 overheard lines (OH001 to OH550, with Place, Season and Venue ID columns). `tools/workbook/archive/overheard_draft_import.py` took the sheet apart into the workbook.

| Part | What was done |
|---|---|
| Venue Lines | 550 rows (VL097 to VL646): Pool `overheard`, Speaker `area` (someone from the place's pool), Seasons from the Season column (Spring 15, Summer 20, Autumn 13, Winter 21 lines), the draft ID in the Note. Places become **Where**: The Capitol = zone `Capitol Building`; The Capital Area and Sapporo = zone `Capital Area`; The Capitol garden VN03; The Capitol library VN02; Odori Park VN05 (the Sapporo Stage); Sapporo Station concourse VN06; Station tracks `VN06/tracks`; District office streets = zone `District` (Cameron's answer: district wide); Shotengai VN09; The old shrine in the forest VN08. Each place has 44 to 46 lines of its own; the Capitol has 52 zone lines and the Capital Area 102 (the draft's 90 plus the sample lines). |
| Genderless rule | 40 draft lines said he, she, his, man, girl, grandmother and the like about unnamed people. They are reworded with "they", "someone" or the role (all Claude's drafts, listed in the import script's REWORD table, with the draft ID in each row's Note). "The last car is women-only during rush hour." is kept: it is a train car's rule. |
| Area Characters | A row for every picture: VEN02 to VEN07 and CA, CB and DI people (57 in all). **Names are placeholders** ("Passerby" for zone people) until Cameron names them. The VEN roles and Sites: Cameron's for VEN03 (Sapporo Stage Manager, VN05), VEN06 (Special Parliament Staff, Library, VN02) and VEN07 (Special Parliament Staff, Cafeteria, VN01); read from the picture and still his to confirm for VEN02 (station attendant, VN06 and VN07), VEN04 (street musician, VN05) and VEN05 (shamisen player, VN05). A test keeps the tab and the folder in step (every picture has a row, every row a picture). |

Cameron's answers (same day): the District office streets lines are district wide (Where `District`, so any District place can have them, 50 lines); VEN03, VEN06 and VEN07 as above.

## The office-supply items move to the Marketplace's Office Inventory (2026-11-25, Cameron; branch `feature/office-items-tab`)

The Printer, Shredder, Flex-Work, Priority Inbox, Commendation Gift and Lunch Delivery (SH36 to SH41) had a blank Inventory cell, so the Marketplace and the inventory screen listed them under Personal Inventory. Their Shop row's `Inventory (Personal/Office)` is now `Office`, so they are bought and held under Office Inventory, beside the gifts (SH25 to SH33). Workbook cells only; `test_office_items_tab.gd`.


## The Sapporo Stage (2026-11-25, Cameron; branch `feature/sapporo-stage`)

Cameron's spec: events by calendar dates, scheduled performers (VEN04 and VEN05), Sit and Listen always open, and Watch the Performance with one of two rewards.

| Piece | What it does |
|---|---|
| Stage Events tab (new) | Event ID, Name, Dates, Performer; one hidden DRAFT row, ready for real events |
| Area Characters: Days, Months | VEN04: Wed and Sun, October to December and April to July. VEN05: Fri and Sat, August to March |
| Sit and Listen (VA05) | Always open, 1 hour, 3 a day, same icon as the Gardens; one passer-by and line |
| Watch the Performance (VA20) | 2 hours, once a day, only when a performer or event is on; one of (+1 Our Traditional Society and +1 Urban Neighborhood Alliance) or +50 XP |
| Shared lines | VL647 and VL648 (the crisp notes, the birds swaying), spoken by whichever of VEN04 and VEN05 is about |
| Wording | `stage.*` Text rows; the card reads "Gives: one of ..., or XP 50" |
| Tests | `test_sapporo_stage.gd` (11), exporter cases, the venue click test |

Still to supply: real Stage Events rows; whether VEN02/VEN04/VEN05's roles and Sites are right (they are my guesses).

## Run statistics and an exported report (2026-11-25, Cameron; branch `feature/sapporo-stage`)

| Counted over the run | How |
|---|---|
| Suit played most, and every suit's count | each card the engine accepts |
| Each item used | each copy spent (hosted dinners, tours and coupons too) |
| Each person met | once per stage in play |
| Promises kept and broken | at keeping and at the deadline |
| Gaffes made, stages lost to the gaffe meter | already kept by the run; now shown |
| Stage wins: threshold, opponent argued to zero, neither | the battle records how it ended |
| Times going to each place; times each activity was done | each Go press; the venues' own activity counts |

Saved with the run, cleared by New Game, and an older save loads with none. **Administration, Your Statistics** shows them and **Export report** saves a text file (game folder and, on a phone, Downloads) and copies it to the clipboard. Tests: `test_run_stats.gd` (16) and four win-kind cases in `test_battle_engine.gd`. All wording is `stats.*` Text rows, a draft for Cameron.

## Staff assignments: no dragging, and gifts show who got what (2026-11-25, a tester's reports; branch `fix/staff-assign-tap`)

Reports: the staff assignment drag and drop still did not work on a phone, and (Wording report, Android) after a gift the "Office notes" pop-up said only "Miharu Daitani is glad of it. Loyalty +4." with no clear connection to the gift.

| Change | Detail |
|---|---|
| No dragging | A task or item card is only tapped: its pop-up lists the people (and, for an Office item, the Office box). `TaskChip` lost its drag code and `TaskBox` its drop code, so a drag can no longer swallow a tap. |
| Wording | The hint, the empty-box lines, the "Choose a person" heading and a new hint over the items say "tap, then choose in the window that opens". |
| Gift scene | After Confirm, each gift is a pop-up card showing the person beside the gift's picture, with the answer as narration under them ("You hand <item> to <name>. <name> is glad of it. Loyalty +4."). |
| Tests | `test_task_chip_tap.gd` replaces `test_task_chip_drag.gd`; two gift cases. |

Text rows are drafts for Cameron to reword.
## A blank run can no longer be saved over a real one at the title screen (2026-11-25, a tester's report; branch `fix/save-overwrite-at-title`)

Report (Android): "game closed on the cafeteria listening scene. rebooted it and pressed continue but the run reset to day one."

| What was wrong | What changed |
|---|---|
| At boot the game already holds a blank default run (`GameState._ready` picks the first protagonist). The guard before every save only asked for a protagonist, which is never empty, so the phone pausing the game at the title screen, or any title-screen button, could write that blank run over the real save before Continue loaded it. A second boot then found day one. | `GameState.run_is_live` is false until a run is really started or loaded (`start_new_run`, which loading uses too). `SaveManager` writes nothing (autosave, button-press save, checkpoint, manual backup) until it is true. |
| Tests | `test_save_not_overwritten_at_boot.gd` (5): a pause, a button press, a checkpoint and a backup at the title screen leave the save alone; Continue loads it and saving then works; a new game makes saving live. |

This is the cause the code shows; I could not read the tester's lost save, so it is the likely, not a proven, explanation of that report. A run already overwritten cannot be brought back (the manual backup, if one was made, still can).

## Two save files (2026-11-25, Cameron; branch `feature/two-save-files`)

Cameron's request: a report on the game closing cannot be run (the game restarts), so keep two saves: "saves in the main file each time but skips every other save in the secondary file", both reachable in Administration. His answers: the second is a **copy of the current run**, and the manual backup is **replaced** by the two files.

| Piece | What it does |
|---|---|
| Main file | `user://savegame.json`, written on every save (as before). |
| Second file | `user://savegame.second.json`, written on the 1st, 3rd, 5th ... save of a session; so it is the same run or one save behind. Its path follows the main path (`SaveManager.second_path`), so tests never touch a real one. |
| Administration | The Save group has a short "How saving works" note, **Main save · YY.MM.DD HH:MM** and **Second save · ...** rows (each only once its file exists) that load that file after a confirm showing both runs, and Undo as before. Loading makes that run the main save; the other file is left alone. |
| Removed | The manual "Save Game" button and its overwrite question, and `SaveManager.backup_now/restore_backup/has_backup`. A manual backup file from an older build is copied into the second save once, when there is no second save. |
| Tests | five two-file cases in `test_save_load.gd`; the administration, boot and save-point tests follow. |

Text rows nothing asks for now (listed in `CLEANUP_CANDIDATES.md`): `office.backup_now`, `office.backup_restore`, `office.backup_made`, `office.backup_failed`, `office.backup_overwrite`, `office.backup_overwrite_confirm`, `admin.chip_save`. Nothing was deleted.
## A new run draws the Capitol office again (2026-11-25, a tester's report; branch `fix/new-run-office-look`)

Report: after a run left at the PC01 District office, a new run as PC01 still drew that District office, and a new run as PC02 showed the same PC01 District office.

| What was wrong | What changed |
|---|---|
| A new run puts the player back at the Capitol (the rules did), but the picture behind the Office is set only when the screen opens or after a trip, so it kept the District office. | The Office re-applies its picture right after a new run starts (from New Game, and from backing out of the first-run choice). |
| Test | `test_new_run_office_look.gd` fails without the fix and passes with it. |

## P19: the economy map, `tools/economy_map.py` (2026-11-25, Cameron; branch `feature/p19-economy-map`)

Tooling only: no game data, rules or code paths changed. Built from Cameron's "Economy and mechanics map" method doc and the P19 prompt.

| Output (`design/economy/`) | Contents |
|---|---|
| `economy_catalog.csv` | 108 flows: a generated data pass (stages, levels, shop, events, event choices, venues, staff, staff tasks, backings, laws, cosmetics, grouped by mechanic with median and range) and 57 hand-kept rows (`economy_flows_manual.csv`: dues, wages, decay, awareness effects, thresholds, whipping, the Funds cap, difficulty, the two unused stocks) |
| `economy_links.csv` | 87 links between stocks, signed + - g ~, with the gate condition and which side of it |
| `economy_loops.md` | 387 simple cycles of up to six links, R or B, with the 20 expected loops checked, spirals grouped by low gate and dead ends named |
| `economy_week.md` / `.json` | the standard and early weeks in hours-equivalent; dues and wages; the forced-sink share against 35-50%; the levers in no catalog row |

`verify.sh` now runs `tools/test_economy_map.py` and `economy_map.py --check`: a change to Balance, the shop, events, staff or stage pay must be followed by rerunning the tool and committing the outputs. `tests/test_economy_week.gd` runs the real `PartyDues` and `StaffLoyalty` on the tool's week inputs. DRAFT weekly frequencies and typical stock levels are constants at the top of the script. `design/economy/.gdignore` stops Godot importing the CSVs.

## P20 phase A: election and campaign, data and rules (2026-11-26, Cameron; branch `feature/p20a-campaign-rules`)

Source: Cameron's "Election and campaign: final guidance" and the P20 prompt (`design/proposals/`). No screens in this phase.

| Piece | What was done |
|---|---|
| Workbook | Tabs **Election Cycles** (EC01 to EC03) and **Campaign Staff** (CS01 to CS06, placeholder names); **VN10 Campaign Office** and activities **CM01 to CM04**; new columns on Decision Scenes (7) and Event Choices (5); 46 Balance rows; Rules rows `campaign_van_speech_penalty_orgs`, `campaign_van_voters_org`, `campaign_office_open_date`; 80 Text rows (the prompt's 72 plus 7 refusal reasons and `election.c_capital`). Build script: `tools/workbook/archive/p20a_build.py`. |
| Exporter | New specs and checks for Election Cycles, Campaign Staff, the Random scene kind and its columns, the `venue:`, `campaign_staff:` and `challenge:` Activates, Follow If `challenge_met` and `challenge_failed`, event Trigger `Campaign`, venue Unlock `scene`, and the campaign choice columns. `tools/test_campaign_exporter.py` (46 cases). |
| Rules | `ElectionCycle`, `CampaignOffice`, `CampaignStaff`, `PartyAlignment`, `Selection`, `CampaignPolls`; `ElectionStrength` reads campaign capital and the campaign fund and rises faster in mustering. |
| State | `campaign_fund`, `campaign_capital`, `venues_opened` saved with the run; older saves load with none; `GameState.election_phase()`, `open_venue()`, `venue_is_open()`. VN10 stays off the map until opened. |
| Tests | 11 election cycle, 25 campaign office, 12 campaign staff, 8 party alignment, 5 selection, 15 polls, 10 data and state, and 3 changed in `test_election_strength.gd`. |
| Economy map | Refreshed; FL525 (election strength) describes the new inputs. |

**Decided without the prompt** (questions for Cameron): campaign capital fades by `floor(capital x 5%)` (so under 20 it does not fade); the Balance row `Election: Max Experience` keeps its name though it now caps the capital input; `Election: Experience Target` was removed (nothing reads it); the Banners day counts as mustering; a poll outlook shows the lower outcome as "could be" when both ends differ from the middle; the Voters' organization for the Announcer bonus is a Rules row (BO18); refusal reasons are Text rows `campaign.reason.*`. The merge check that needs a scripted run to Sengoku no Hi waits for phases B to D.

## P20 phase B: the Campaign Office (2026-11-26, Cameron; branch `feature/p20b-campaign-office`)

The campaign becomes playable: spend hours and Political Capital on campaign actions, build a campaign fund, hire campaign staff, buy the van and donate your own Funds.

| Piece | What was done |
|---|---|
| Screens | `CampaignController` and `CampaignViews`: Actions, Staff and Van tabs, the letters' organization list, a result card, the Donate card (District office only), a first-visit How To pager (HT39 to HT43), two-page phase banners, a status card also on the Election tab. All through `CampaignViews.look()`, the one place a campaign skin (P22) will change. |
| State | `GameState` campaign section: `campaign_act`, `campaign_preview`, donate, van, hire and upgrade (each with a refusal that says why), week-end settling (`_settle_campaign_week`: wages from the fund, Loyalty, quits, rank loss, capital fading, the weekly count back to zero), staff leaving after Election Day, banners due and shown. Seven new saved fields. |
| Rules | `ElectionCycle.days_until_next_phase`, `passed_between`, `start_of`; `VenueRules` counts the four campaign kinds as built. |
| Data | 91 Text rows, five How To Play entries (HT39 to HT43), Rules `campaign_donate_steps`. Build scripts `tools/workbook/archive/p20b_build.py` and `p20b_build2.py`. |
| Tests | `tests/test_campaign_state.gd` (22). |
| Economy map | Six campaign flows (FL570 to FL575) added to the manual rows; the map regenerated. |

**Still open for later phases:** Campaign Moment!, the selection card, Not Selected, polls and the Election Day result (phases C and D); campaign staff have no portraits yet; the Mustering banner's "half again" is tied to `campaign_sprint_multiplier` 1.5 by a test. Cameron's P22 answers are recorded: the third nobori banner takes the Frontier Party when the player is KJT or YHP; party-coloured accents use the party colours as given; "The Prime Minister speaks" is the announcement kicker.

## P20 phase C: Campaign Moment! scenes (2026-11-26, Cameron; branch `feature/p20c-campaign-moments`)

The campaign trail now has scenes of its own: a storefront that opens the Campaign Office, people who offer to join the campaign, and colleagues who ask for help.

| Piece | What was done |
|---|---|
| Content | Decision Scenes DS11 to DS24, Events EV120 to EV133 (EV134 comes with phase D), 35 choices, 10 Text rows. Written by Claude as a draft for Cameron. Reworded so no unnamed person has a gender (the genderless rule): the man, the woman and the pronouns of the first draft became "a person", names and "they". The challenge counts CM01 (Fundraising calls), this project's ID for the prompt's CA01. Build script `tools/workbook/archive/p20c_build.py`. |
| Rules | `CampaignMoments` (eligibility by phase, needs, office, log and cooldown; the weighted draw; the colleague; the challenge); `DecisionScenes` follow-ups can be decided by a challenge; the activation kinds `venue`, `campaign_staff` and `challenge`. |
| State | The draw once a day, kept until answered; cooldowns and the week's budget; the colleague remembered; the choice columns applied; eight new saved fields. |
| Screens | The green CAMPAIGN MOMENT! card; {colleague} and {campaign_staffer} filled in; a choice whose Needs fail is not shown; a Random scene says it came by itself. |
| Tests | 10 in `test_campaign_moments.gd`, 13 in `test_campaign_scenes.gd`. |
| Economy map | FL576 and FL577. |

## P20 phase D: selection, polls, Sengoku no Hi and the run's end (2026-11-26, Cameron; branch `feature/p20c-campaign-moments`, built on phase C)

| Piece | What was done |
|---|---|
| Screens | `CampaignCards`: the Candidate Selection Committee card, the poll card and the end-of-run card, shown before anything else on the day they are owed (`OfficeScreen._show_campaign_card_if_due`). |
| Rules | `ElectionOutcome` (a stub: every selected player is seated; its header comment keeps the decided direction), `ElectionCycle.selection_owed` and `election_owed`. |
| State | `GameState` selection, Election Day and poll functions; `campaign_locked` now returns `not_selected`, and `stepped_aside` only from the Banners date of the cycle the player does not run in (before it the office is open to build). Seven new saved fields. |
| Content | DS25 / EV134 Stepping Aside (Mandatory, 27.10.11); 14 Text rows (card tags, score and trend lines); Rules `campaign_committee_org` = BO32. Build script `tools/workbook/archive/p20d_build.py`. |
| End of the run | **Decision for Cameron:** the project had only Resign as an end of run, so Not Selected and stepping aside reuse it (a card with Goodbye, the save deleted, the title screen). A fuller ending screen can replace it. |
| Tests | 13 in `test_campaign_run.gd`; the Campaign click test now also covers the selection card and the Election Day end. |

**Scripted runs** (`test_campaign_run.gd`, 18.10.15 to 21.12.13, Relaxed is not set, standard pressure; the player opens the office on 18.11.01, hires the three office staff, takes campaign actions every week):

| Run | Polls | Strength | Alignment | Score | Outcome |
|---|---|---|---|---|---|
| Steady (Party support 70, nothing else lifted) | 43 | 32 | 50 | 37 | Not Selected |
| Strong (Party support 90, committee standing 80, awareness 70 and 60, Constituency 75) | 43 | 55 | 50 | 61 | Single-Member District, seated |

The steady player falls short of the 40 line, which is the point of the bot checkpoint that follows (does a typical player reach it?).

## P21 phase A: Political Capital, decay, holds, dues and the Funds limit (2026-11-26, Cameron; branch `feature/p21a-pc-decay-dues`)

| Piece | What was done |
|---|---|
| The name | 25 Text rows, the How To Play pages, the backing and price texts and three labels in the code say **Political Capital** (PC); the data key, save field and Balance rows stay `xp`. |
| Decay | `PcDecay`: Political Capital, Party support and both awareness meters fade at the week's end; the Office shows the fade from Wednesday; the new-week report lists what faded. |
| Holds | Shore up support and Keep in touch, with streak prices, on a new **Upkeep** tab of Reputation and Results. |
| Dues and the Funds limit | Dues limit is 90% of the current cap (the flat row removed); the petition's price steps up (new Shop column Cost Step XP); the two cap calls; Funds maximum 2,000,000; dues bailout. |
| Coupon | The District 80 coupon pays once a calendar month (new Awareness Effects column Once Per). |
| Difficulty | PC prices follow Relaxed 85% and Harder 115%. |
| Data | 25 Balance rows, 27 Text rows, 2 Rules rows (`campaign_committee_org` came with phase D), Sanban Funds maximum, two new columns. Build scripts `tools/workbook/archive/p21a_build.py`, `p21a_build2.py`, `p21a_build3.py`. |
| Tests | 7 in `test_pc_decay.gd`, 12 in `test_pc_upkeep.gd`. |
| Economy map | Flows FL580 to FL585. |

**Measurement** (`design/proposals/P21A_MEASUREMENT_2026-11-26.md`): with the draft week's gains the new decay lets Party support settle near 92 and both awareness meters near 99, so the runaway Cameron feared is only slowed. The numbers are Balance rows ready to retune.

## P21 phase B: gaffes and Blunders! (2026-11-26, Cameron; branch `feature/p21b-blunders`)

| Piece | What was done |
|---|---|
| Rules | `Blunders`: threshold crossings, the seeded draw, the loss with its floor, the cancel price by tier, the accusation roll. |
| State | `apply_awareness_gaffes` replaced by one run total with threshold rolls and a roll for each stage lost to gaffes; the Blunder! card queue, the spokesperson (highest tier, free of delegated work), `resolve_blunder` (cancel or take), pending accusations; five new saved fields; the per-meter tally migrates. |
| Screens | The Blunder! card (what it costs, Have the spokesperson handle it with its price and reason, Take it) and its result; a counter card on the Upkeep tab. |
| Data | 13 Balance rows (two old rows removed), 12 Text rows. Build script `tools/workbook/archive/p21b_build.py`. |
| Tests | 13 in `test_blunders.gd`; `test_awareness.gd` updated for the run total. |
| Economy map | FL523 rewritten; FL590 to FL592 added (FL592, the accusation, is `planned` until phase D). |
## P22: campaign skins, Samurai and Gladiator (2026-11-26, Cameron; branch `feature/p22-campaign-skins`)

| Piece | What was done |
|---|---|
| Your answers | Samurai always; the accent family takes the player's party colour; the banners' nobori are the player's party, Keizaijiyuutou and the Yezo Heritage Party (a third banner takes the Frontier Party when the player is one of those two); skins replace every look; the phase bar is on the Campaign Office only; short variants for stepping aside and Not Selected come later. |
| Data | 114 UI Styles rows for the two skins (the spec's tokens plus the briefing palette and the party accent family), Rules `campaign_skin`, `campaign_banner_parties`, `campaign_banner_spare_party`, 3 Text rows, 12 SVGs in `assets/campaign/`. The exporter checks that each skin carries every token, that colours are `#RRGGBB`, and that a skin is never a selectable style. Build script `tools/workbook/archive/p22_build.py`. |
| Rules | `CampaignSkin` (which skin a phase wears, the numerals, the party colours and the nobori recolouring). |
| Screens | `CampaignLook` (the scope around each build, the display face, the SVG art), `CampaignSkinParts` (phase bar, stat tiles, pips and badges, van with the player's name, range bar, stamp), `CampaignBannerLayer` (the full-screen phase banners), the Selection and Poll cards, the Campaign Moment! card and the Office frame all read the skin from `UiStyle.scope`. |
| Checks | `test_campaign_skin.gd` (6) and `test_campaign_look.gd` (8); the text sweep covers the campaign screens in both skins and the Upkeep tab; `design/proposals/img/campaign_skins/` holds the 20 states and the differences I kept. |

**Decided without your say:** no saved `.tres` theme overlays (the scoped tokens and an explicit display face do the same work with nothing merged into the project theme); the emblem sits beside the card label rather than inside it; action-card tags, stat captions and the bottom action bar of the mock-ups are not built.

## P21 phases C and E: segments and credibility, and the Political Capital sinks (2026-11-26, Cameron; branch `feature/p21b-blunders`, gated and merged with phase B)

| Piece | What was done |
|---|---|
| Segment Map | New tab and `data/segment_map.json` (SG01 to SG05, your draft), exporter checks (segment, suit, organizations), `DataDB.segment_map`. |
| Credibility | `Segments`; suit plays per week; segment favorability, credibility, spending and weekly recovery; a Credibility card on the Upkeep tab. 3 Balance rows, 9 Text rows. |
| Sinks built | Trim the deck, Mentoring, Pep talk, Rush request; 7 Balance rows, 17 Text rows; Build scripts `p21c_build.py` and `p21e_build.py`. |
| Sinks not built | Reserved table, Private session, Committee seat, Backstage pass, Rush a favor, Rare books room: reasons in `GAME_SYSTEMS.md`. |
| Tests | 9 in `test_segments.gd`, 7 in `test_pc_sinks.gd`. |
| Economy map | FL593 to FL596. |

**Not done:** the one-year scripted run the prompt asks for after phase E (weeks to Party support 75, awareness at the year's end, Political Capital earned against spent, Blunders!, credibility). The P21 phase A measurement note (`design/proposals/P21A_MEASUREMENT_2026-11-26.md`) is the analytic version; the bot does not play the new systems yet.

## Romaji follows the Japanese name order; CA46 gets a family name (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Romaji order | In **Visitors** and **Area Characters**, the Romaji of every person whose Japanese name is family-first now reads family-first (`Okuda Hanako`, `Kayano Rera`, `Wari Hime`). 287 cells. Names written given-first in Japanese (foreign names with a middle dot such as キャロライン・ホイットフィールド, and the nicknames Brad Chunchun, Granny Chiyo, Dog Man) keep their order. Compound names mirror the Japanese sequence (`Arai Kenji Mitchell`, `Gordon Takeda-Hale`). The English Name column is unchanged (given-first). Romaji is never shown on screen. |
| Left as they were | VI177, VI178, CA01, CA02, CA08, VI180 and VEN01 (already family-first). Campaign Staff has no Romaji values yet. |
| CA46 | The single name Sap became **Sap Tomita** (富田サプ, `Tomita Sap`), the same rule as the other Ainu first names. DRAFT: the family name is Claude's choice. |
| Data | `tools/export_data.py` regenerated `data/*.json` from the revised workbook. **Open export error, not from this change:** SH27's icon is spelled `DRIED_Hokkaidō_SCALLOPS` in the workbook but the file is `DRIED_HOKKAIDO_SCALLOPS.png`. |

## VI175 to VI194: 114 draft visitor questions (2026-11-29, Cameron's "6 questions each, whips too"; branch `claude/focused-rubin-dz896z`)

All names, wording and effect numbers are **drafts for Cameron to rewrite**.

| Piece | What was done |
|---|---|
| Questions | VQ468 to VQ581: three for each whip (VI175, VI176; each now has six) and six for each of the 18 area characters promoted to visitors (VI177 to VI194). Each follows the content budget (friend-pleaser, middle path, refusal, rival-pleaser; a gain always has a cost); the right answer rotates through A to D; the friend choice costs 1 hour in some questions; seasonal matters carry a Seasons cell. |
| Visitors tab | VI177 to VI194 get a Stage list (the ordinary Office Hours rooms, the same list as VI01), a Reward and a Penalty drawn from each person's title (for example Rera Yamamaru, salmon and scallops: Fisheries Cooperative +1-2, Rural Revitalization Council +1, penalty Fisheries Cooperative -2). Location was already set by Cameron. |
| Test | `tests/test_visitors_175_to_194.gd` (written without a Godot runner: run it before merging). `tests/test_offices_content.gd`'s visitor count is now Capitol 40, District 138, Either 16. |
| Open | **No picture** for VI175, VI176 and VI177 in `assets/characters/visitors/` (the others have one). VI177 is the same person as CA01, whose picture is in the area folder. |

## File names with accent marks fixed; the exporter now refuses them (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

A global replace had put "ō" into names the code pulls as **file names**, so the picture was never found (and the export stopped on SH27). The display names were already right ("Dried Hokkaidō Scallops", "Local Shōtengai"); the game data has no plain "Hokkaido" or "Shotengai" left in anything the player reads.

| Tab | Cell | Was | Now |
|---|---|---|---|
| Shop | SH27 Icon | `DRIED_Hokkaidō_SCALLOPS` | `DRIED_HOKKAIDO_SCALLOPS` |
| Venues | VN09 Icon | `VEN_Shōtengai` | `VEN_SHOTENGAI` (no picture file yet, so the fallback shows, as for the other venue icons) |
| Venues | VN09 Background | `AREA_Shōtengai_{PC_ID}` | `AREA_SHOTENGAI_{PC_ID}` (the four backgrounds exist) |
| Venue Activities | VA09, VA12, VA13 Icon | `ACT_Shōtengai` | `ACT_SHOTENGAI` (the picture exists) |

**Guard:** `tools/export_data.py` (check 3b) now errors on any accent mark in an icon or background name of Shop, Cosmetic Packages, Venues and Venue Activities, so this cannot slip in again. **Left alone on purpose:** the event tag `shōtengai` (the Event Options tag and the Organization Tastes lists agree with each other, and a tag is matched, not loaded) and the hand-written `art.json` search label "Shotengai and town street".

## Party Weekly Targets: the party whip's weekly Directive (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

At each week's start the whip of your own party brings one **Directive**: an organization and a target movement in how it feels about you. By the week's end a met target pays the reward and a missed one the penalty (today always standing with Party Headquarters).

| Piece | What was done |
|---|---|
| Data | The **Party Weekly Targets** tab exports to `data/party_weekly_targets.json` (107 rows: party, organization, cue, standing range, target change, reward, penalty). Exporter checks: real party and organization, `lo-hi` range inside 0 to 100, a target that is not 0 and can be reached, only `{Booster Name}` and `{Party Leader}` in the cue, one row per party and organization, reward and penalty naming organizations. |
| Rules | `scripts/rules/PartyWeeklyTarget.gd` (pure): range, eligible rows, the pick, making a Directive, met or missed, the cue's names. |
| Run | `GameState`: `weekly_directive` (saved), `ensure_weekly_directive`, `weekly_directive_view`, `settle_weekly_directive`. Settled at the **start** of Going Home, before dues, awareness and decay; the next week's is rolled after the decay. A week with no matching row has no Directive. |
| Screen | A card in the Office when the week's Directive has not been read (who asks, the cue, the target, what meeting it pays and missing it costs); a progress line in the week-end cost box; a result line in the new-week report. 13 Text rows (`directive.*`, `record.cause_directive`). |
| Tests | `tests/test_party_weekly_target.gd`, 12 tests: the rules, the data, a met and a missed week, going home, saving. |
| Decisions (Cameron, 2026-11-29) | The whip always delivers it (never the researcher); the reward and penalty are standing with Party Headquarters as written; a week with no matching row has no Directive. |
| Open | The cues spell "disucssion" in the "{Party Leader} is meeting..." lines (left as written). The Booster Name column is only checked against the Boosters tab; the game shows the Boosters tab's name. |

## Whip cue lines, a re-cut Japanese font and the accented golden file (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Whip cues | OP133 Isamu Takaoka (Deputy Party Whip) and OP134 Nobuko Ezaki (Chief Party Whip) each get 9 general Opponent Cues rows (Divisive, Emotional, Earnest; attack, gain, block; 5 lines each), OC3874 to OC3891, scoped to ST290. They already had 6 bill-specific CPTPP rows each; I wrongly said they had none. **Drafts for Cameron to rewrite.** |
| Japanese font | `tools/subset_font.py` re-run (it needs the `fonttools` Python package, installed for the session only) so the shrunk fallback font has 澪, 翔 and 颯 from the new names. |
| Golden file | `tests/fixtures/level_briefing_golden.json` now records "Hokkaidō Shinkansen Acceleration", the accented display name the workbook uses. |

## Campaign staff pictures get their own folder; four campaign icons renamed (2026-11-29, Cameron's answers; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| CS01 to CS06 | Moved from `assets/characters/area/` to **`assets/characters/campaign_staff/`**, registered in `data/art.json` (`folders.campaign_staff`, and the prefix `CS`), so the Area Characters picture test no longer expects a row for them and the staff pictures are found by ID. |
| Campaign icons | `ACT_CAMPAIGN_FUNDRAISE-Photoroom.png` and the LETTERS, MAILINGS and VAN files are now `ACT_CAMPAIGN_FUNDRAISE.png` and so on. The Venue Activities tab already named them without "-Photoroom", so these four icons were not being found before. |
| Still failing (not from these changes) | `test_campaign_staff` (CS04 is "Lumina Kota" in the workbook, the test says "Umina Kota"), `test_canon_names` (DI37's "Ministry of International Relations National High School"), `test_sapporo_stage` and `test_venue_activity_state` (see the next section when investigated). |

## Cameron's 2026-11-29 workbook: Venue Milestones and the Stage's performers (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Venue Milestones | The tab now starts with a **Venue ID** column (VN08, VN09, VN05, VN02, VN03; 52 rows). The exporter keyed on the first column, so it silently skipped every row and the shrine's gifts vanished. It now reads Venue ID as the first column (`id_pattern` `^VN\d+$`) and exports `venue_id`. |
| Shrine tests | `test_venue_activity_state` follows the new VA11 numbers (5th: 1,000円; 66th: the coupon; 78th: standing, awareness and 100,000円; 134th: the small matsuri). |
| Stage performers | `StageEvents.performers` counted anyone with Days or Months as a performer, but 83 area people now keep schedules for their own sake. A scheduled person is a performer only when the Stage is named in their **Site**. |
| **Open: 24 export errors** | 24 milestones (VM25 onward) are on VA05 Sit and Listen, VA02 Browse the Shelves and VA03 People Watching. The exporter allows milestones only on Kind `act` activities, so these rows are not used yet. Awaiting Cameron: allow milestones on every kind (a small code change), or move them. |

## Ministry of Foreign Affairs, milestones on every kind, CB40, typos (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Ministry | DI37 is now "Student, Ministry of Foreign Affairs National High School"; CB10 "Ministry of Foreign Affairs Staff" (was "Ministry on"). |
| Milestones | The exporter no longer requires Kind `act`: the 24 rows on Sit and Listen, Browse the Shelves and People Watching are valid (the code already counted every kind). The export is back to "No errors". |
| CB40 | Now **Nonno Mukashika** (昔鹿ノンノ, `Mukashika Nonno`): the surname CS06 Shiri Mukashika keeps, with a different female Ainu first name (ノンノ, "flower"). Draft. |
| Typos | "disucssion" in 12 Weekly Targets cues; team titles "Boys's / Boy's / Girl's" now "Boys' / Girls'" (CA31, CA32, CA30, DI15 to DI20); the double space in "Hakodate City  Men's Hockey" (CA20 to CA22) and in the Modifiers romaji "Shōtengai  no Kai". A spell check of the new cues, questions and titles found nothing else. |
| Tests read the workbook | `test_campaign_staff` no longer remembers a name: it checks every row has a name, a role and sensible tiers (CS04 is now Lumina Kota without a test change). `test_venue_activity_state` checks every VA11 milestone against its own workbook row (count, sentence, Funds, standing, district awareness, item). |

## The Directive card in the click tests; the tester reports on the work list (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Click tests | The Directive card is hidden by `COP_NO_RANDOM_EVENTS` like the other pop-ups the click tests are not about (without it the card covered the Office and `office_menus_test` failed). New `directive_card_test` unsets it and clicks through the card, the result line and the next week's Directive. |
| Work list | Seven tester problem reports from 2026-11-28 added as item 23 in `design/NEW_CHAT_STARTUP.md`, with `design/review/TESTER_REPORTS_2026-11-28.md`: to be reviewed, diagnosed and fixed **before merging**. |

## The seven tester reports: hours counters, Large text, a pinned Back (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

The diagnoses are in `design/review/TESTER_REPORTS_2026-11-28.md`; each was reproduced on the phone's window shape first.

| Fix | What changed |
|---|---|
| Hours counters agree | The calendar square and the docket's "hours left" line refresh whenever hours are spent (a venue activity, the paperwork, an item, a purchase). One `GameState.hours_left_line()` words it: "28 hours left this week", "4 hours left this weekend", "1 hour left ...". 3 Text rows. |
| Large text, Office tiles | A tile's font shrinks until its longest word fits ("Marketplace", "Office Management"). |
| Back never leaves | Confirm and Back are in a **foot pinned below the scrolling column of every plain panel** (they used to sit at the end of it; the Levels list is about 27,000 px). A tap on the foot is not a tap outside. |
| Office Hours at Large text | The visitor screen re-fits after every question and after a promise note, so Continue stays on the screen. |
| Tests | `test_overlay_foot`, `test_office_tile_text`, click tests `hours_counters_test` and `visitor_large_text_test` (the latter fails without the fix: Continue at 2424 of 2340). |

## Gate fixes after the tester-report work (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Directive card switch | Four click tests (`event`, `optional_scene`, `whip_fight`, `scene_activation`) turn chance events on, and the new Directive card then stood in front of the scene they were about (one of them hung). The card has its own switch, `COP_NO_DIRECTIVE_CARD`, exported by `tools/verify.sh` and `tools/click_test.sh`; `directive_card_test` turns it on. |
| Pinned foot | The first version laid the foot over the bottom of the scrolling list, so a row scrolled to the edge sat under it (the inventory click test clicked Back instead of a level). The foot is now a child of the panel and the list's own bottom margin is raised by the foot's height (`Layout.set_designed_margin`), so the list ends where the foot begins. The end-of-list spacer is gone. Unit tests that expected Back inside the column follow the new structure. |

## Shorter Office button names: Market and Reputation (2026-11-29, Cameron)

| Was | Now | Where |
|---|---|---|
| Marketplace | **Market** | The Office button and the panel's title (`office.marketplace`), and the sentences that name it: `assign.items_none`, `draft.cost_over_limit`, two How To Play bodies and the entry "Market and staff". |
| Reputation and Results | **Reputation** | The Office button and the panel's title (`office.reputation_and_results`). |

The internal names (`InventoryButton`, `ReputationButton`, `_show_marketplace`) are unchanged. The Supplies heading inside the Market stays.

**Also (2026-11-29):** the Office's *Reputation* and *Office Management* buttons had their words fixed in the scene file, so a change in the Text tab did not reach them (it is why "Reputation and Results" stayed after the Text row changed). `OfficeScreen._build` now sets both from `office.reputation_and_results` and `office.management`.

## The Market updates in place after a purchase (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

A tester saw the Market jolt after buying, "as if wanting to scroll back to the top but it catches". The cause: the whole screen was thrown away and drawn again after every Buy, and the new copy sat at the top for two frames before being scrolled back. Cameron chose to update in place.

| Piece | What was done |
|---|---|
| In place | After a Buy, `OfficeScreen._update_marketplace_in_place` changes only what changed: the Funds and XP chips (`OfficeScreenFrame.set_chips`), the Funds-limit note if it should now show or go, the "You have" card, and the item cards whose data changed (a refusal appearing, Out of Stock), each swapped at its own place (`replace_row`, `insert_row`, `remove_row`). The screen, its scroll box and every other card stay. When that is not possible (another tab, a missing card) it draws the Market again, as before. |
| Coming back from an item's detail view | The screen has to be drawn again (the detail took it). It now keeps its scroll place (`_market_scroll_memory`) and stays invisible for the two frames until it is back in place. The Market button always opens at the top. |
| Tests | `tests/interaction/market_in_place_test.tscn` presses a real Buy and checks: the same screen node, the scroll place never moves, never hidden, the Funds chip changes, and a new tab starts at the top (it fails when the old rebuild is switched back on). |
| Other screens | Buying a style (the Styles tab) and any other redraw still rebuild; they now at least keep their place without a flash. Other Office screens that rebuild after a change are a candidate for the same treatment later. |

## The Directive in two steps; Sap stays single; Campaign Staff Japanese names; self-installing tools; docs refreshed (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Directive, two steps | The whip's **picture and cue** come first (a card with the Chief Whip's picture, the post and the cue; Continue), then the **information card** (the target, what meeting it pays and missing it costs; Understood). `weekly_directive` keeps `cue_seen` and `seen`; a save between the two cards resumes at the second. New Text row `directive.cue_tag`. `directive_card_test` clicks both. |
| CA46, VEN04, VEN05 | All three are single names. CA46 is **Sap** (サプ, `Sap`) again: the family name I added on 2026-11-29 is removed. |
| Campaign Staff | Japanese names and romaji: CS01 伴弘人 (`Ban Hiroto`), CS02 ダン・ブロンコ (`Dan Buronko`), CS03 普泉寺蓮 (`Fusenji Ren`), CS04 ルミナ・コタ (`Rumina Kota`), CS05 太田瞳 (`Ota Hitomi`), CS06 昔鹿シリ (`Mukashika Shiri`). Drafts for Cameron. |
| Tools install themselves | `tools/requirements.txt` (openpyxl, fonttools, Pillow), `tools/setup_tools.sh` (Godot and the packages), `tools/verify.sh` and `tools/subset_font.py` install a missing package themselves (proved by uninstalling fonttools and re-cutting the font). The Japanese font was re-cut for the new names. |
| Documents | `CLAUDE.md` (the data snapshot, the tools, the click-test switches, the "words and tests read the workbook" rule) and `design/NEW_CHAT_STARTUP.md` (counts, commands, things that bite 15 to 21, what was done 2026-11-23 to 2026-11-29, open items 23 to 29) were refreshed. |

## Calendar wording, the battle's long names, milestone gifts, a name check and a test audit (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Calendar square | Reads "8 Work Hours Left Today" (weekend too, as Cameron asked); the docket keeps "28 hours left this week". Tests read the wording from the workbook. |
| Battle at Large text | **The real bug behind the flaky `aspect_matrix_test`.** The opponent's name-and-title line ("Kenta Aoshima, Chief Political Correspondent") took three lines instead of two and pushed End Turn 77 px past a 1920-tall screen, whenever that opponent was drawn (about one battle in nine). New `LineFit` keeps the line to two lines (the font shrinks, never below 70%, then an ellipsis). 60 random battles all fit now. `battle_long_title_test` gives every opponent a very long title and checks End Turn (fails without the fix); `test_line_fit` covers the rule. |
| Milestone gifts | Sit and Listen and Watch the Performance ended on the person's line and **gave the milestone's gift without showing it**. The gift's sentence and effects now show there. `venue_gift_test` (fails without the fix). Browse the Shelves and People Watching already showed theirs. |
| Same person in two tabs | The export warns when a visitor and an Area Character who share a name, Japanese name or romaji differ in any of the three or in the title (`check_people_in_two_tabs`). |
| Tests read the workbook | `tools/audit_test_content.py` lists tests that type workbook content. 767 hits in 137 test files, most of them short words the code uses as keys; 70 were sentence-like. 28 typed Text sentences became `Text.say(...)` and 7 became "has wording" checks (the campaign phase names, `outcome.carried`). The rest are canon committee names and fixtures. Re-run the script after new tests. |
| Environment | A personal cloud environment `cop-deckbuilder` (setup script: `tools/setup_tools.sh`) was created for this repository; it is unproven until a fresh session starts on it. |

**Place-keeping on every frame screen (2026-11-29).** `Overlay.open_frame` now notes the scroll place of the frame on screen and, when the new frame is the same screen (same title and tab, `OfficeScreenFrame.identity()`) and the panel is still showing, scrolls it back and keeps it hidden until it is there (`restore_scroll`). About 20 screens that redraw after a tap no longer jump to the top; a new tab, another screen or a panel opened afresh starts at the top. `tests/test_overlay_frame_scroll.gd`. The Market-style update in place (changing only what changed) is still to come for Staff Assignments, Office Management and the Events list.

## End of Week Payments read the same way (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| The box | Each part reads **"None"** when it costs nothing and **"12,000円"** when it does: "Dues None · Staff wages None", "Dues 12,000円 · Staff wages None", and so on. Before, a week with no staff said "Dues 0 · Staff wages · none", and a week with staff showed bare numbers with no 円. |
| The tap-through breakdown | Same rule: "Party dues: None" when nothing is due this week, and a "Staff wages: None" line when there is nobody to pay (it used to be a sentence, "Staff wages · none"). The total, the Funds after paying and each person's wage still read "##円". One helper (`WeekPaymentsView.amount_or_none`) serves both. |
| Exporter | The Text tab's English column is a new column type, `sentence`, in which only a blank cell is empty. The exporter treats the word "None" (like "N/A" and "TBD") as an empty cell everywhere else, which would have rejected a Text row that says "None". No other tab changes. |
| Text rows | New: `office.week_payments_none` (None), `week_end.breakdown_wages` (Staff wages). Changed: `office.week_payments_parts` ("Dues {dues} · Staff wages {wages}"). Unused now and listed in `CLEANUP_CANDIDATES.md`: `office.week_payments_parts_none`, `office.week_payments_no_staff`. |
| Tests | `tests/test_week_payments.gd` (three new). Also fixes a test the last gate caught: `test_venue_state.gd` looked up a sentence inside a `const`, which Godot refuses; it is a function now. |

## True in-place updates: Staff Assignments, Office Management, Events (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| The idea | The Market already changed only what a purchase changed. The same now holds for the other three busy frame screens: after a gift, an assignment, a take-back, a hire or an upgrade the screen on show is kept, and only the cards whose data changed are replaced. The scroll box, the place in it, the tab and every untouched card stay exactly as they were, so nothing redraws or flickers. |
| How | `OfficeScreenFrame.sync_rows` rebuilds the screen's rows off screen and compares each with the row in the same place by its **signature** (`OfficeScreenFrame.signature`: every control's kind, name, text, greyed state, colours and the plain values its script keeps). A row that matches is dropped unused; one that differs takes the old one's place in one step; rows at the end are added or removed. `sync_footer` does the same for the foot button (text, greyed, the reason). Names Godot makes up are ignored. `OfficeScreen._sync_frame` is the one place that decides: it only syncs when the same screen (same title and tab) is on show, otherwise the screen is drawn afresh as before. |
| Screens | Staff Assignments (`_show_staff_assignments`), Office Management's Staff and Deck tabs (`_show_management_tab`), Events (`_show_events`). A new tab, another screen or a panel opened afresh still starts at the top. The Market keeps its own, finer update. |
| Tests | `tests/test_frame_sync.gd` (rows kept, one replaced, added or removed, the foot button); real-click `assign_in_place_test` and `panels_in_place_test` (same screen node, scroll place never moves, never hidden, untouched rows are the same nodes; both fail with the sync switched off). |
| Not done | Other frame screens still use place-keeping (they redraw, then return to the scroll place). They can move to `_sync_frame` the same way, one line each, if a phone check shows a flicker. |

## Cleanup pass, start-up guide refresh and a content review (2026-11-29, Cameron; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Cleanup (Cameron: "Remove the cleanup candidates") | Removed: dead `OfficeScreen` code (`_text_size_button`, `_image_scroll_button`, `_image_pan_button`, `_menu_button`, `_supply_row`, `_staff_hired_row`, `_swipe_strip` and its constants, `STAFF_TOP_GAP`), `FloorVoteScreen._gold_rule`, the scene's `OrganisationsPanel`, `CardsPanel`, `DeckPanel` and `BackingPanel`, 30 Text rows (`tools/workbook/archive/cleanup_2026-11-29.py`), 14 finished picture folders in `design/review/` (about 210 MB) and the Zen Kaku Gothic New font. **Kept** (and why, in `CLEANUP_CANDIDATES.md`): Shippori Mincho B1 (the Gladiator skin uses it), `design/proposals/img/` (the mock-ups the screens were built to), and the schema-level candidates (unread workbook columns, unused Shop effect code, `segment_favorability`, saved fields), which need their own go. |
| Start-up guide | Refreshed: what is merged and what is on the branch, the Decision! scene count (25), closed items 25 and 27, new items 30 (Rumor! and Scandal!) and 31 (Area Characters and venue milestones). |
| Content review | Read-only: Decision! scenes (25: ten CPTPP, fourteen Campaign Moment! drafts, Stepping Aside; no scene pictures); Rumor! and Scandal! (the roll and a pending list exist, no content or screen: P21 phase D waits on Cameron's pool export); Area Characters (127, complete, all with pictures); venue milestones (52 in 8 groups; 16 of 24 activities have none). Details in start-up items 19, 30 and 31. |

**Venue milestones re-sorted (2026-11-29, Cameron: "you can resort").** The Pay your respects (VA11) rows ran 5, 17, 43, 66, 47, 78, 134, then 4, 14, 24, 44. They now run 4, 5, 14, 17, 24, 43, 44, 47, 66, 78, 134. Each row kept its own Milestone ID (no ID was renamed) and milestones fire when a count is crossed, so play is unchanged (`tools/workbook/archive/sort_milestones_2026-11-29.py`).

## Drafted: the Rumor! and Scandal! pool and 40 venue milestones (2026-11-29, Cameron: "Draft the rumor scandal pool. Draft the milestones, all, as recommended"; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Pool tabs | The Accusers, Claims and Outlets tabs, their exporter checks (`check_accusation_pool`) and `tools/test_accusation_exporter.py` were brought over from the unmerged branch `feature/p21d-workbook-structure` (only those parts: its campaign-art folder rename conflicts with `main`). `verify.sh` runs the new test. |
| Pool content (all drafts) | 64 accusers (two per organization, neutral placeholder names, titles and a manner note; the two Ainu organizations are `Needs community review`), 65 claims (26 Rumors and 25 Scandals about the player, 8 about a colleague, 6 hand-made for event choices and Decision! scenes), 7 outlets (the six named in the ticker and poll cards, with Reach and Lodges drafted, and one Japanese-only name for Cameron to give in English). Every row is `Draft`: nothing can be drawn until Cameron marks rows Approved. Nothing in the game reads them yet (phase D is not built). |
| Milestones (all drafts) | 40 new venue milestones (VM53 to VM92) for Eat with Colleagues, Clean the surroundings, Distribute flyers, Place 1,000円, Read about management practices, Practice your talking points, Work on your speech timing, Ask the Reference Desk and Catch Up on Paperwork: found money, a Training Session Coupon or a bottle of sake, standing steps, District awareness, and one complaint. The activities whose uses the game does not count (Rhetoric Training, Departures, the four Campaign Office actions) got none: they need code first. |
| Exporter | A milestone's Venue ID may be `OFFICE` (Catch Up on Paperwork is a desk activity). |

## Rumor! and Scandal! built (P21 phase D, 2026-11-29, Cameron: "Proceed with pool, implement code, and implement code for scandal"; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Rules | `scripts/rules/Accusations.gd` (pure): the organization with the lowest standing that has an approved accuser, its accuser, a claim that fits what it likes, a paper (a Scandal! only in a National one), the answer prices, the half answers, the penalties and growth; `tests/test_accusations.gd` (14). |
| The run | `GameState.accusation_next`, `accusation_view`, `resolve_accusation`, `open_rumor_status`, `reopen_rumor`, `queue_hand_made_accusation` and growth at the week's end; saved: `accusation_card`, `accusations_open`, `claim_history`, `accusation_counter`; `tests/test_accusation_run.gd` (23). |
| The cards | The Rumor!/Scandal! card after the Blunder! card (`OfficeScreen._show_accusation_if_any`): the sentence, the paper, what it costs if it stands, every answer with its price and a reason on a grey button; a result card after. An open Rumor! shows on the Events screen and the Office report, and a tap puts it back on a card. Real-click test `accusation_card_test`. |
| Scandal | A Scandal! comes from a Blunder! (1/8), from a Rumor! left open for 2 weeks, or from a hand-made claim; it takes 10 Constituency support, 10 Reputation and 10 standing if it stands, costs 40 credibility or 250/200/150 PC to answer, and is printed only by a National paper. |
| Data | 17 Balance rows, the Rules row `colleague_lend_segment`, 29 Text rows (all drafts), `DataDB` loads `accusers`, `claims` and `outlets`; the exporter accepts `accusation:H01` in a Decision! scene's Activates and checks it names a Hand-made claim (`tools/test_campaign_exporter.py`). |
| Economy map | FL592 is live; new flows FL597 (answering and lending), FL598 (a Rumor! that stands) and FL599 (a Scandal! that stands). |
| Nothing happens until approval | Every Accusers and Claims row is `Draft`. Cameron marks rows Approved to switch the cards on. |

## The drafted pool is approved and the hand-made claims get temporary triggers (2026-11-29, Cameron: "Utilize draft content and merge to main with it... Use a draft english name for PR07. Put temporary threshold for H01 and H06 to trigger of reputation under 5"; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Approved as drafts | 60 accusers and all 65 claims are now Approved, so the Rumor! and Scandal! cards can be drawn and the mechanics played; Cameron will revise the content afterwards. The four accusers of the two Ainu organizations stay `Needs community review`. |
| PR07 | The Japanese-only outlet is "Aomori Blue Sky 109.9" (a draft English name; the ticker still shows 青森の青空109.9!). |
| Temporary triggers | The Rules row `accusation_triggers` ("H01:Reputation<5; H06:Reputation<5"): at a week's end a hand-made claim named there is queued while its meter is under the number (once per `claim_repeat_weeks`, never twice at once). `Accusations.parse_triggers` and `due_triggers`; the exporter checks each names a Hand-made claim and one of the four meters. |
| Milestones | No counting added for Rhetoric Training, Departures or the Campaign Office actions (Cameron: not yet). |

## Guidance documents brought up to date (2026-11-30, Cameron: "review the guidance documents for expanding content. Update to latest form for content, style, standards, phrasing"; branch `claude/focused-rubin-dz896z`)

| Document | What changed |
|---|---|
| `design/INFORMATION_STANDARDS.md` | Three new standards (11 "None, or ##円", 12 screens update where they stand, 13 genderless text about an unnamed person) and standard 10 now says a drafted person is a placeholder and only Approved rows reach the player. New "what the player is told, and when" rows: the whip's Directive, a Blunder!, a Rumor! or Scandal!, venue activities and milestone gifts; the calendar and week-end rows follow the new wording. Terms: Political Capital (PC, never XP), Credibility, Blunder!/Rumor!/Scandal!/Decision!/Campaign Moment!, The Whip's Directive, Work Hours, Reputation. Who may say what: placeholders for people not in the data, genderless text. Layout: in-place updates, the pinned Back and Confirm foot, long names kept to two lines, no preferred button when the choices are a judgment. Wording is data: button names, tests read the workbook, "None" rows, ASCII file names. |
| `design/CONTENT_GUIDE.md` | Status and counts refreshed; four new rules (Approved-only rows, placeholders and genderless text, marking drafts, words and numbers read from the workbook in tests); the dependency table gains venue activities, milestones, Directives, accusations and Decision! activations; new sections: Visitors VI175 to VI194 and the whips, Venue activities and milestones (which activities can have them), Party Weekly Targets, the Rumor! and Scandal! pool. The Activates row lists the new kinds. |
| `design/EDITING_TEXT.md` | The quick reference covers the tabs that hold wording outside the Text tab; a new section 6b says where each kind of sentence lives, the "None", spelling, exclamation, genderless and draft-marking rules, and how an unused Text row is removed. |
| `design/GAME_DESIGN.md` | The week section describes the whip's Directive and the Blunder!, Rumor! and Scandal! loop; the draft content note includes the pool and the milestones. |
| `tools/workbook/README.md` | Read the whole export output (a filtered view hid a crash); how to add a whole tab with `add_sheet`; the helpers a batch script uses. |
| `design/NEW_CHAT_STARTUP.md`, `CLAUDE.md` | Counts, the branch and merge state. |

## Two fixes from the PC04 screenshots (2026-11-30, Cameron: "Show screenshots of pc04 scandal"; branch `claude/focused-rubin-dz896z`)

| Piece | What was done |
|---|---|
| Greyed answers keep their name | On the Rumor!/Scandal! card a button that cannot be pressed said only the reason, so two different answers both read "Not enough credibility." Each greyed answer now reads its own name and price, with the reason beneath it ("Answer it with credibility (40) / Not enough credibility."). The shop's one-button rows still say only the reason; the card has several answers side by side, so it needs both. |
| H06 reworded | The first draft named the player three times ("...Jyurou Nishihara's name appears on a letter that Jyurou Nishihara says Jyurou Nishihara never signed"). It now reads "...a letter carrying {player}'s signature is circulating in the district, and that the office has not answered it." A draft for Cameron, like every claim. |

## Stale Election Strength notes corrected (2026-11-30, Cameron: "I previously provided docs about election phases that addresses segment favorability, party opinion, election strength"; branch `claude/focused-rubin-dz896z`)

Four older lines still said Election Strength "fires nothing" and a run has no ending (`CLAUDE.md` section 9, `NEW_CHAT_STARTUP.md` item 4, `GAME_DESIGN.md`, `GAME_SYSTEMS.md` sections 2 and 4). They predate P20: Election Strength feeds the Candidate Selection score, the polls and the Campaign Office, and a run ends at Not Selected or at the stepping-aside cycle. Only the Election Day result for a selected player is still a stub, with Cameron's decided direction recorded and no numbers. The segments (P21 phase C, computed from standing and suit plays) replaced the old stored favorability numbers, as his Economy guidance says; the leftover stored field stays a cleanup candidate.

## Two tester reports: a Wristwatch that gave no extra turn, and a bar that "backfired" (2026-11-30, Cameron: "nothing on the bar carries over between opponents; the pool will need to reuse questions if turn limit extending items are used"; branch `claude/focused-rubin-dz896z`)

| Report | Diagnosis | What was done |
|---|---|---|
| Wristwatch on the last turn of a press conference did nothing (`CoP-report-20261129-183919`) | **Valid.** The item raised the turn limit, but a press conference (and any room that asks one question a turn) deals exactly as many questions as the room's own turns, so after the last question it closed at the end of the turn anyway. The Wristwatch and the AI-Powered Clock never added a turn in those rooms. | A turn an item adds (used in the Office or mid-stage, and again after a restored save point) now deals that turn its question(s): questions not yet asked first, then questions asked again, never the same one twice running while another is left. The draw has its own generator (the battle's random stream is untouched) and works on the battle's own copy (the stage's data is never changed). A room with no clock gains nothing. `tests/test_battle_items.gd` (7 new; four fail without the change). |
| Moves that reduce the opponent seemed to reduce the player's bar (`CoP-report-20261129-185701`, a Policy Study Session) | **Not a bug: by design, and unexplained.** Arguing an opponent down to nothing (or winning them over) ends that opponent; the next steps up and the bar is rebuilt from the opening split (Cameron: nothing on the bar carries over between opponents), so a lead of 43 became 1. Nothing told the player. | The room rules (Details, "Room rules") now say it for every room with more than one opponent, and the "Next up" card adds "The bar starts again." `StageBrief.has_several_opponents`; `tests/test_stage_brief_opponents.gd`. |

**Left for Cameron:** the Policy Study bar shows raw points as "%" (43 of a 50-point room reads "You 43%"), and ST131, ST187 and ST214 have a win threshold of 47 (94% of the room) and an opening opponent of 20 where their siblings (ST21 and the others) have 35 and 10 and a Win Pct that says 0.7. Both look like data worth a look.

## The whip's card no longer appears over "Choose your champion" (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)

A tester saw the party whip's Directive card on top of the New Game screen (after trying a theme there). Cause: trying a theme reloads the Office, and the Office's build checked for everything owed (campaign cards, Blunders, Rumors, the Directive, alerts, promises, events, the week-over card) even though the champion screen was about to open. Fix: while the New Game screen is owed (a first launch, or the restyle that reopens it), the build shows none of those; they come up after the player has chosen. `directive_card_test` now checks it (it fails without the fix).

## A "%" on the bar is a share of the room: the percentage rooms are 100 points (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)

Cameron's note: the unit symbol or word must match the measurement ("% consensus uses %"), and then: the card movement must show in the bar's number, so restructure these bars on a scale of 100%. Thirty-three Percentage rooms (13 Appeasement, 14 Consensus, 6 Press tone) were 50-point rooms, so a bar of 43 points said "43%" when it was 86%.

| Tried | Result |
|---|---|
| Double the room, opening split and win line (all in points) | Measured with the bot (20 fights a room, PC01): starter deck 488 to 163 wins of 660; full kit 656 to 239. Appeasement, Press tone and the 47-point rooms went to 0 wins. Not kept. |
| Show a share of a 50-point room (43 of 50 reads 86%) | Built (`BarModel.share_of_room`), but a "+5" card then moved the bar 10%. Kept only as a guard for a room of another size. |
| **Kept:** Bar max 50 to 100 for the 33 rooms; the win line, opening split and cards unchanged; Win % set to the line over 100 | "35%" is 35 points and a "Gain 5" card moves the bar 5%. Measured: starter deck 488 to 624 wins of 660, full kit 656 to 659. The rooms are easier, most of all Press tone (2 to 5 wins up to 13 to 19) and the three 47-point Consensus rooms (8 to 11 up to 19 to 20), because there are twice as many undecided people to win. |

The exporter now refuses a Percentage room whose Bar max is not 100. `tests/test_percent_share.gd` (6). The bot's trial sweep can be limited to some rooms with `PLAYTEST_TRIAL_STAGES="ST21;ST25"`. ST131, ST187 and ST214 keep their 47 line and 20 opening opponent (Cameron: intended); the bar now shows them as 47%.

## The Office no longer runs off the screen on Wednesdays and after (2026-11-30, a tester's report; branch `claude/focused-rubin-dz896z`)

A tester on a phone whose window was 1080 x 2098 saw the right side of the Office cut off after a level (report 2026-11-29 21:59). Cause: the headline label ("The office is in order.") was the one text label on that panel that did not wrap. From Wednesday, when Political Capital is due to fade, it gets a second line, "23 Political Capital will fade at week's end.", which at the heading size is 1,086 px wide: wider than the 1,080 px screen, so the whole Office column (and its panels, the Choose a level button and the Dues box) was laid out 1,168 px wide and clipped on the right. The ticker line's long text scrolls on purpose and was not the cause. Fix: the label wraps (scene file, `Resources` node); the tester's own save, opened at 1080 x 2098, now fits (column minimum 603 px). `tests/test_office_resources_wrap.gd`. Nothing in the text sweep could catch it because the second line only exists from Wednesday with Political Capital to fade.

## Workbook repair message fixed: the Win % formulas are back (2026-11-30, Cameron's report; branch `claude/focused-rubin-dz896z`)

Excel said "Removed Records: Shared formula from /xl/worksheets/sheet6.xml part" on opening the workbook. Cause: when the 33 percentage rooms were set to 100 points (commit `9345c72`), the script also wrote the Win % cell over their formulas on the Stages tab; one of them (J89) was the master of a shared formula, so the cells that followed it had nothing to follow. Fix: every overwritten Win % cell is its formula again (the stored numbers are the new line over 100); `data/` is unchanged by the repair. Guards: `check_formulas.py` (part of `tools/verify.sh`) now reports a shared formula with no master (it caught the broken file, and it passed the repaired one); `wbx.set_cell` refuses to overwrite a shared formula's master; the new `set_cached_value` refreshes just a formula cell's number. Documented in `tools/workbook/README.md`.

## Cameron's Office notes: stacked payments, the Directive on Events, plaques, the ticker tail (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)

| Note | Change |
|---|---|
| Dues and staff wages on one line | The End of Week Payments box stacks them: "Dues None" over "Staff wages 18,000円" (Text row `office.week_payments_parts` now has a line break). |
| Remove who goes unpaid | The box says only "Funds are short by 18,000円." (new Text row `office.week_payments_short_box`). The week's-end breakdown still lists who goes unpaid. |
| Step out and Paperwork wore the old party-colour outline | In Broadcast and Woodblock, Step out, Catch Up on Paperwork, Donate and End the Work Week are drawn with the style's own plate (`OfficeLayouts.dress_lower_buttons`), greyed as a dimmed plate. End the Work Week and Donate were the same old look, so they changed too. Living Office keeps its own arrangement. |
| Ticker's white tail | The ticker's label was 2,000 px wide, so in styles that draw a plate behind a label the plate trailed the text. The label is now exactly as wide as its line (`TickerPresenter._pull_next`). |
| Events: the whip's weekly direction | A "The Whip's Directive" card at the top of Arrange here: the whip's picture, name and title, the direction's flavor text, the goal, and beside the goal "Current change: +4" (the live movement of that organization's standing, coloured by whether it moves the way the Directive asks; a plain chip at 0). New Text row `directive.current_change`; `EventsView.directive_card`. |

`tests/test_office_polish_1130.gd` (6). Not done yet: the review of screens with spare room for larger or stacked text (planned, waiting for Cameron's go).

## Spare room goes to bigger text (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)

Cameron's note: many screens and pop-ups leave unused room at the top and bottom; use it for larger or stacked text. Done as one rule, `ComfortFit`, used by the Office screens' shared frame (`OfficeScreenFrame`) and by every pop-up card (`PopupCard`): after a screen is laid out, if its content takes less than 75% of the room it has, its body text is raised in steps (1.3, 1.2, then 1.1 times) and the largest step that still fits without scrolling is kept; if none fits it stays at the standard size. Only labels are scaled (never buttons, chips or one-line badges). It runs again whenever a screen's rows change in place. Screens that are already full (Reputation, Backing, Market, Levels) do not change. Seen on Staff Assignments, Office Management's staff list, Election Strength, Travel, the Promises pop-up and other short screens.

The text sweep also caught a bug in the Events screen's new Directive card: before anything has moved, its "Current change: +0" chip wrapped letter by letter. It is now a button in the muted ink like the others. `tests/test_comfort_fit.gd` (4). The text sweep passes in all three styles at the three text sizes.

## Two tester reports: one promise note, more tour promises, milestones on their own card (2026-11-30, a tester's reports 267 and 945; branch `claude/focused-rubin-dz896z`)

| Report | Valid? | Change |
|---|---|---|
| 267: the walking tour's promises do not fit the tour, there should be more, and "(Promise: 1 hour of your time within 48 hours)" is on every button | **Valid** (an idea). The last step offered eight national-policy promises (crypto-yen, leave the alliances, trade agreements) after a walk through a neighborhood, each with the same 40-character suffix. | The tour now has **14 promises** (the eight and six drafted local ones: a bus stop, the river bank, a crossing guard, snow clearing, the shopping street's roofs, the fish market's dock: Claude's draft for Cameron to rewrite) and shows **8 of them at random** (Balance `Hosted: Promises Shown`), always with "Promise only to keep listening". When every promise on a screen is the same, the buttons carry only the choice and one line above them says "These are promises to act shortly: 1 hour of your time within 48 hours." The dinner is unchanged (Cameron). `HostedEvent.shown`. |
| 945: a venue milestone's text sits in the same card as the person who is speaking | **Valid** (an idea). Sit and Listen and Watch the Performance put the milestone's sentence and reward under the person's line. | A milestone has **its own card** ("Milestone") after the person's card is closed, then the Stage again. Other activities' results show it on a card after the result. **Catch Up on Paperwork** reached its milestones silently (the reward was given and nothing was said); it now tells them too. |
| Both reports' error log | A real, small bug: the visitor screen connected `process_frame` twice. | Guarded. |

The "overlaps" in the reports' layout notes (Office buttons "overlapping" pop-up buttons) are controls under an open pop-up, not a screen problem. `tests/test_hosted_event.gd` (+6), `venue_gift_test` updated.

## Office buttons: one grid, every unlocked button shown, Donate in the Campaign Office, the day stays (2026-11-30, Cameron; branch `claude/focused-rubin-dz896z`)

Cameron's notes on two screenshots: the gaps where buttons are not active looked bad; the campaign donation should only be in the Campaign Office; the District office's calendar dropped its day; no hanging letters. Four layouts were built and shown (close the gap, pin to the bottom, tile grid, tile grid with every button shown); Cameron chose the last.

| Change | Detail |
|---|---|
| Layout (Woodblock and Broadcast) | End the Work Week, Step out and Catch Up on Paperwork are tiles in the same grid as Events, Market and the rest (3 across in Woodblock, 2 in Broadcast), so a missing tile only shortens the last row. Living Office keeps its own arrangement. |
| Every unlocked button shown | The Promises button stays on the screen and is greyed, "Promises · none owed" (Text row `office.promises_none`), when nothing is owed. Step out and Paperwork already greyed with their reasons. End the Work Week still hides until it can be used. |
| Donate | Removed from the Office home screen. It is the last card of the Campaign Office's Actions tab ("Donate to your campaign", greyed with the reason when not at the District office, before the Office opens, or when not running: Text row `campaign.reason.not_running`). `GameState.campaign_donate_refusal`, `CampaignViews.donate_card`. |
| The calendar's day | The compact calendar square keeps its weekday row (it is 26 px taller than it was) instead of dropping it when the front page is crowded. |
| No hanging letters | The hour mark of "Catch Up on Paperwork · 1 h" and "{action} · {hours} h" is joined to its number with non-breaking spaces, so the "h" can never wrap onto a line of its own. |

`campaign_test` updated (Donate on the Campaign Office tab and not on the Office); the text sweep passes in all three styles.

## Floor vote head shots, and OP10's pictures (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)

| Change | Detail |
|---|---|
| OP10's pictures did not show | They were uploaded as `OP10_NEUTRAL.png` (capital expression) and the loader looked for `OP10_neutral.png`, which is a missing file on a phone or in a build. The loader now tries lower case first and capitals second, for every character; the six OP10 files were renamed to lower case. |
| Head shots for the floor vote | The party leaders' 150 px square slots are too small for a full-body picture, so a leader may have `OP91_head_neutral.png`, `_head_gaining.png` and `_head_attacking.png` (1024 x 1024, head and shoulders, transparent). The floor vote uses the head shot of the party's stand, else the head shot's neutral, else the full-body picture, else the party's colour disc. No other screen uses head shots. `ArtLoader.head_path`, `PlaceholderArt.head`; art.json's README says so. |
| Either name order | OP10's head shots arrived as `OP10_neutral_head.png`, `OP10_gaining_head.png` and `OP10_attacking_head.png`; the loader reads that order as well as `OP10_head_neutral.png`. |
| The frame is drawn by the game | A head shot is drawn plain (no vignette, circle or outline in the file). The game puts a soft backdrop and a ring in the party's colour round it and fades the picture out cleanly before the edge (`assets/shaders/head_disc.gdshader`, `PlaceholderArt.head_ring`); a full-body fallback is not framed. |
| Expressions elsewhere | Unchanged: a scene or event calls for a face and gets the neutral when that face is not drawn. |

`tests/test_art_scheme.gd` (+6). No head shots are drawn yet; five leaders (OP91, OP27, OP80, OP83, OP67) have no picture of any kind and show the disc.

## Pilot A and Batch A2 content imported (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)

Two content drafts (Claude's drafts from 2026-11-30, for Cameron to rewrite) were reviewed in a scratch copy of the workbook (exporter clean, quick check green, then the same in the real one) and imported.

| Tab | Rows added |
|---|---|
| Opponent Cues | OC3892 to OC3993: 102 rows (510 lines): personal lines for OP10, OP83 and OP91 in the Floor Debate (ST02) and their other rooms, and 48 room lines (ST02 and ST04) with no Opponent ID |
| Player Cues | PL3715 to PL3750: 36 rows, a second row for every ST02 and ST04 suit and move cell |
| Press Questions | Q31 to Q46: 16 |
| Stage Questions | S2784 to S2813: 30 (ST02 20, ST04 10) |
| Transition Cast / Dialogue | TC244 to TC247 (4) / TD2597 to TD2616 (20) |
| Existing rows (6 cells) | OP10 and OP91 gain ST02 in their Stage cell; VI169's Role; EV47's flavor text (names Aki Rono); BI51's description and Proponent Party (PT02 to PT06) |

Decisions (Cameron): opponent-scoped and stage-scoped lines may run to **twelve words** (INFORMATION_STANDARDS and CONTENT_GUIDE 7.1 say so); CONTENT_GUIDE 7.1's party voices are replaced by the lore leanings (a member's own sheet wins); the old noun-swapped personal rows for OP10, OP83 and OP91 stay. **Press Questions:** its writing checks (strong totals and the fit key) moved from rows 25 to 30 to columns M to S, counting down to row 1000, so new questions are always added at the end of the data. One line was changed on import: OC3943 now says "Minister of Ethics and Prosecution", the canon name `test_canon_names` requires.

Not built, for the programmer (from the Pilot A README): **M11** (character- and bill-specific lines are weighted over general lines, but every tier can appear) and **M12** (opponents sometimes speak a room's own lines). The room lines are already heard today when the existing general-pool chance (Balance `Opponent Cues: General Pool Chance`, 25%) comes up. A bot trial of ST02 and ST04 on the new data wins 7 of 10 and 10 of 10 with the starter kit and 9 and 10 of 10 with a full kit, with no errors.

## M13 and M14: a room's own player lines, and lines for a question's theme (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)

From the content chat's two open questions. **M13:** when more than one Player Cues row names a room for a suit and move, the rows that list the fewest rooms are the room's own and play at **Player Cues: Own Room Row Chance** (Balance, 50%); the rest play otherwise. Before, a committee's one own row pooled evenly with the three shared rows that list all 85 committee rooms, so its lines played about a quarter of the time. **M14:** Player Cues gets an optional **Theme** column (semicolon list like Stage ID; Suit required, Verb optional with blank = attack, gain and block, Stage ID optional; no Bill ID, Reply Kind or Stance). The order is: bill rows, then theme rows at **Player Cues: Theme Line Chance** (40%), then the room's own rows, then the shared rows. `DataDB.get_player_cue_split`, `get_theme_player_cue_lines`; `CardCues.for_card` takes the question's theme (the battle screen passes it); the exporter checks the themes exist. `tests/test_player_cue_own_and_theme.gd` (7). Writers may now fill the new Theme column.

## Content Batches B to L imported (2026-12-01, Cameron's "incorporate the attached content batches"; branch `claude/focused-rubin-dz896z`)

The content file `CoP_Content_Batches.xlsx` (Claude's drafts, 2026-11-30 and 12-01, for Cameron to rewrite) was pasted into the workbook as new rows at the end of each tab; the only edit to older rows is the one in the file's `_Edits` tab.

| Tab | Rows added |
|---|---|
| Opponent Cues | OC3994 to OC4479 (486) |
| Player Cues | PL3751 to PL4218 (468): room rows, plus the first **Theme** rows (M14) in batches E to G |
| Stage Questions | S2814 to S2879 (66) |
| Visitor Questions | VQ582 to VQ1082 (501): every visitor now has at least five questions; Correct Choice is blank on all of them (the game never used it to judge) |
| Transition Cast / Dialogue | TC248 to TC305 (58) / TD2617 to TD2844 (228) |
| Level Intro Thoughts / Cues | 131 / 197: every level LV01 to LV25 and LV83 to LV124 has thoughts and a cue from each staff role |
| Venue Lines | VL649 to VL720 (72): the Consumption Tax law lines and seasonal overheard, cafeteria and garden lines |
| Office Ticker | TK156 to TK194 (39): a Consumption Tax pair and 37 yearly festival headlines |
| Existing rows | OC3982 to OC3993's Stage ID now lists the 26 Press Conference slots (the file's one `_Edits` row) |

Decisions taken on Cameron's "Go" (my recommended options, except ST19; say if you want any reversed):

| Question | What I did |
|---|---|
| Media Ambush (ST19) shows no transition on purpose (`test_no_media_ambush_stage_shows_a_transition`), so Batch C's 3 cast (TC254 to TC256) and 9 lines (TD2645 to TD2653) never show | **Parked, unchanged**: ST19 stays off and the test skips ST19. **Cameron to decide:** switch ST19 on (and drop that test), or remove the 12 rows |
| 25 new speakers carry only their room's two lines, not four with three for any room | `test_stage_transition` now asks for two lines that fit the rooms the speaker is cast in (a line for any room, or tied to a room they are cast in) |
| 495 new visitor choices gain 2 or more with a promise or visit and no negative effect | `test_office_hours_engine` counts a commitment (hours, Funds, item or promise) as the choice's cost |

Fixes to the draft text, so it passes the canon-name test: "finance ministry" became "Ministry of Finance", "Foreign Ministry" became "Ministry of Foreign Affairs"; there is no canon trade, health or education ministry, so those lines say "the ministry"; one cue's "finance committee" (a company board's) became "finance panel"; one note's "Minister of Ethics" became "Ethics Minister"; TD2831's "reporters" became "the press" (a studio word in a radio room).

Also: `tools/export_data.py` checked a Player Cues Theme against a list it had already emptied, so every real theme looked unknown (the M14 test used made-up themes); it now keeps the theme names. The Japanese fallback font was re-cut (籠). Tests that typed counts now read the data or look only at the questions they were written for: `test_venue_lines`, `test_overheard_lines`, `test_picante_and_jishinka`, `test_visitor_174`, `test_visitors_170_to_173`, `test_visitors_175_to_194`, `test_visitor_without_stage`.

Not imported (notes, not content): the file's `_Voice Sheets`, `_Checks` and `_Where these lines play` tabs, and Batch K's remark that festival ticker windows repeat every year though several were canceled in 2020 and 2021 (the COVID-19 batch should add per-year exceptions).

## Background music playlist and the Sound sliders (2026-12-01, Cameron; branch `claude/focused-rubin-dz896z`)

Cameron's request: "play audio tracks in order starting with Y1. MH and MH come after the Y series. Build the audio volume settings." Built from the approved plan of 2026-10-26 (five sliders, every one starting at 50).

| Part | What changed |
|---|---|
| Files | The 16 uploaded tracks moved from the root `audio/` folder (`git mv`, nothing deleted) to `assets/audio/music/` (Y1 to Y12, MH1, MH2) and `assets/audio/songs/` (BO1, KH1), with plain ASCII names; MH2's Japanese title is only a note in the data. |
| Playlist | `data/sounds.json` gains `playlist`; `MusicPlaylist` (pure) keeps the order and the wrap; `Audio` plays it on the Music bus, nonstop, starting at the title screen. |
| Sliders | A **Sound** card in Administration: Master, Music, Cues, Effects, Interface. `VolumeMath` (pure) turns a level into decibels (0 is silent); `Layout` saves the five levels; a fourth bus, Interface, joins the layout. Default 50 is the Balance row `Audio: Default Volume`. |
| Words | 8 new Text rows (`admin.group_sound`, `admin.sound_*`), drafts for Cameron to reword. |
| Tests | `test_volume_math` (10), `test_audio_playlist` (6), five more in `test_administration_screen`, and the click test `sound_settings_test` (real press and drag on a slider). |

Not heard here: this session cannot play sound, so the tests prove the order, the wrap, the bus levels and the saved settings, not the loudness. Check the mix on a phone. Not built yet: see the Sound section of `design/GAME_SYSTEMS.md`.

## Two tester reports: an answered scene returned, refused choices lost their words, the Office box holds one item (2026-12-02, Cameron; branch `claude/focused-rubin-dz896z`)

Reports `CoP-report-20261201-092142-692` (The Farewell Party shown again after the week's start, with two identical grey buttons) and `-093422-636` (a second coffee or tea "rejected" while the Office box looked free). Both read from the report's log and save.

| Report | Cause | Fix |
|---|---|---|
| 692: the scene came back | Two builds of the Office both found the District scene due: the first opened the MOVED FOR YOU card, the second (after the whip's card closed) opened the scene underneath it. After "Stay away" the card's own Continue opened the scene again. | The card's Continue opens nothing for a scene already answered; a due event is not opened while the card waits (`event_is_answered`). |
| 692: both choices read "The campaign fund cannot cover it." | A refused button replaced its words with the reason. | Event choices and delegate picks keep their words and add the reason on a second line. Shop rows are unchanged. |
| 636: "rejected" | The Office box holds one item and a second placed item replaces it; nothing on the card said so. | Wording: the box hint, a "box is full" note beside the placed item, and "Place in the Office box instead of {name}". Whether the box should hold two is a design call for Cameron; not changed. |

3 new Text rows and one reworded (`assign.office_hint`); 8 tests in `tests/test_tester_reports_1201.gd`. The reports' other "layout notes" (Office buttons overlapping a pop-up) are the buttons behind a full-screen card, not a fault.



## The Office box holds two items (2026-12-02, Cameron; branch `claude/focused-rubin-dz896z`)

Cameron's answer to the tester report (a second coffee or tea was replaced, not added): "office box can have two items. but for the UI make the current long box divided into two. no additional words on the second box."

| Part | What changed |
|---|---|
| Rule | `staff_office_items` replaces `staff_office_item`; places come from Balance `Staff: Office Box Slots` (2). Hours add across items; each is used up on confirming the day; a full box refuses a third ("The Office box is full."); taking out removes the named item; old saves load their one item. |
| Screen | The long box is two equal boxes. The empty first box keeps "No Office item placed"; the second has no words. Yesterday's "box is full" note and "instead of {name}" button are gone. |
| Words | `assign.office_hint` and `assign.office_one_rule` say the box holds {count} items; `assign.office_full` now reads "The Office box is full."; `assign.office_place_replace` removed (my own row from the day before); `assign.office_has_it` is no longer asked for (left in the workbook). |
| Tests | Four new in `test_tester_reports_1201` (two items and their hours, taking one out, an old save, the drawing); three older staff tests follow the new rule. |

### Office box places are squares that the item fills (2026-12-02, Cameron)

Cameron: each place holds one item, so "the icon and description should fill the box. make each box squares and balance the image and text evenly." Each place is now a square as wide as its half of the box (`TaskBox.make_square`); a placed item fills it (`TaskChip.setup_item_fill`): the picture in the upper half, the name a size above an ordinary label and the description below it, centred. The empty first place keeps its one line, centred; the second still has no words. One test added (`test_tester_reports_1201`: squares, the item filling its box across and down, picture and words about equal in height).

### Office box places 30% smaller, uses left on their own row (2026-12-02, Cameron)

Cameron: "decrease size by 30%, and put the uses left on the second row so there is no hanging value." The two squares now take 70% of the row between them and sit centred (`StaffAssignmentsView.OFFICE_PLACE_SHARE`); their words use the small label size so they fit the smaller square. The description row no longer ends in "· 2 uses left": that goes on a second row as "2 uses left" or "1 use left" (two new Text rows, `assign.box_uses_left`, `assign.box_uses_left_one`; the older "· {left} uses left" rows still serve the Items row). Two tests added.

### Full gate: five fixes (2026-12-02)

The first full gate since the 11-30 Office buttons work failed six checks. Two were mine of the last two days, three were older, one was load.

| Check | Cause | Fix |
|---|---|---|
| Text sweep (Woodblock and the default look) and `report_test`: PaperworkButton outside its grid | Since the Office buttons became one grid (2026-11-30) the Catch Up on Paperwork tile kept a height from an earlier layout pass (169 px in a 122 px row) until something re-sorted the grid | `OfficeLayouts.resort_later` asks the grid to lay out again two frames after it is built |
| `ui_style_parity_test` | Broadcast and Woodblock show the greyed "Promises · none owed" tile (Cameron, 2026-11-30); Living Office hides it | The test allows that one text |
| `how_to_play_test` | The Sound card pushed the How to Play row below the screen; the click missed it | The driver scrolls the row into view (as `office_menus_test` now does) |
| `venue_test` | Load: the Confirm clicks did not register in time; it passes alone and passed before | None; rerun |

## Two more tester reports: the Campaign Office freeze, and the promise clock (2026-12-02, Cameron; branch `claude/focused-rubin-dz896z`)

Reports `CoP-report-20261202-002738-560` (a crash: the game froze after the Campaign Office's how-to pages, and again on every re-entry) and `-001901-382` (promise hours "due in" did not change after a level).

| Report | Cause | Fix |
|---|---|---|
| 560 | The Campaign Office's status card works out party alignment from the votes. The CPTPP bills BI51 and BI52 have a blank Salience on their party positions, and `float(null)` stopped the sum, leaving the screen half drawn behind a modal. | `PartyAlignment.score` counts a blank salience as a typical bill (Balance `party_salience_reference`, 50). Two tests. The blank cells are the workbook's to fill if the weights matter. |
| 382 | By design (2026-11-04): promise deadlines pause during a level and move on by the level's hours, so they read the same afterward. Doing a promise spends hours, so those change. | Nothing changed. Cameron to say if the clock should run through a level. |

The canon-name test also allows "Ministry of the National Assembly" in text (Cameron's new visitor questions say it; the Lore Databook's cabinet lists a Minister of the National Assembly). The list the data is compared with is unchanged.

The work branch was merged into `main` after Cameron's workbook uploads (opponent pictures, 7 visitor questions, 6 venue lines, 6 Campaign Staff rows): his workbook kept, my text and Balance rows reapplied on top.

## The promise clock runs through levels (2026-12-02, Cameron; branch `claude/focused-rubin-dz896z`)

Cameron, after a tester noticed that promise hours did not change after a level: "A promise clock does not start during the level during which it is promised. A promise clock starts after completion of the level during which it is promised. A promise clock continues during levels subsequent to which it was acquired." This replaces the 2026-11-04 pause.

| Case | Before | Now |
|---|---|---|
| Made before a level | Frozen for the level, then moved on by its hours | Counts down through the level (a promise due in 10 hours, before a 4-hour level, has 6 left afterwards) |
| Made during a level | Moved on by the hours since it was made | The same: its clock starts when the level ends; it carries `in_level` until then |
| Falls due during a level | Waited | Still nothing breaks mid-level, but it breaks the moment the level is over |

`Promises.start_clocks_after_level` replaces `resume_after_level`; `GameState` marks a promise made while a level is played. Four promise-clock tests rewritten (`test_promises`). Longer levels can now break a promise: a level's hours count against the 48-hour default.


## A tester's staff report: a late day report read as being about today (2026-12-02, a tester's report; branch `ccr-f53f8c6a-hvcfh4`)

The report (kind "Unclear wording", Android, Woodblock, week 7, 18.11.21): a pop-up said staff tasks were left incomplete and penalties were charged, yet Staff Assignments was still locked with the player's selections.

| Finding | Detail |
|---|---|
| The saved run is consistent | Staff day 18.11.21 is today, confirmed, all 8 tasks given out, every person within their hours, no report waiting. Moving the calendar on a day settles it normally (8 results, nothing undone), so no rule was wrong in this save |
| Why it reads as a bug | A day's report settles the day that just ended and can wait behind events or other pop-ups. Its heading was a bare date, so a late report looked like it was about today's already locked plan |
| Wording fixed | `assign.report_date` now reads "Settled for {date}, the day that just ended. Today's tasks are separate and keep their own plan." (a Claude draft for Cameron) |
| Game-found layout notes were noise | "Back overlaps Back", "StaffAssignmentsButton overlaps ConfirmDayButton" and the like were the Office's buttons sitting under the open panel. `ControlProbe` now flags anything drawn before an open `Overlay` as covered, and `test_report_pieces` has a test that fails without it |

Not changed, for Cameron: a day that ends while the player is inside a level settles at once, confirmed or not, so a player who had not confirmed gets the penalties without a chance to act (2026-11-16 rule). Options: keep; or show the report before Staff Assignments can open; or let an unconfirmed day carry its plan over. The tester's exact history before the report was not in the log, so the late-report cause is inferred, not reproduced.

## Bill levels hear the bill, not shared lines (2026-12-02, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron: playthroughs of bill levels felt dominated by general content, which should not happen. A count over 2,000 simulated 30-turn stretches (every bill level, the real data and rules) showed why, and the same simulation after the fixes is below. All four fixes Cameron picked were built; the numbers 70 and 25 are drafts for him to change in the Balance tab.

| What was measured (30 turns) | Before | After |
|---|---|---|
| Player lines from shared reply templates | 92% | 27% (mean; 31% of single stretches pass 30%) |
| Player lines that are the bill's own or the room's | 8% | 73% |
| Player lines repeated in a stretch | 14 | 0.8 (of about 72) |
| Opponent lines from the shared general pool | under 1% | 0.1% |
| An allied opponent's lines that are the shared demanding-ally lines | 64% | about 7% overall (25% of an ally's draws) |
| Opponent lines repeated in a stretch | 2.7 of about 29 (after A and B) | 1.75 of about 29 (after the new lines) |

| Change | Where |
|---|---|
| A. The bill's and the room's own player lines come before the shared reply template at 70% | `CardCues.for_card`; Balance `Player Cues: Bill Before Reply Chance` |
| B. The shared demanding-ally opponent lines join an ally's lines only on 25% of draws (all of them when the bill wrote nothing for that move) | `OpponentCues.for_move`, `DataDB.get_ally_opponent_cue_lines`; Balance `Opponent Cues: Ally Line Chance` |
| Player no-repeat memory, like the opponents have | `GameState.player_lines_said`, passed to `CardCues.for_card` |
| C. A Transition Dialogue row with Character ID `OPPONENT` plays for whichever opponent speaks in a level about its bill; 250 drafted rows (five per bill: three neutral, one Support, one Oppose) | `StageTransition`, the exporter's check (an OPPONENT row needs a Bill ID) |
| D. Opponent bill lines for every pool `tools/cue_coverage.py` listed as short: 427 new lines in 306 Opponent Cues rows | Opponent Cues tab; the tool now counts the shared ally lines at their 25% share |

Findings along the way, for Cameron:

- **BI51 and BI52 need no level lines.** They are story votes (Decision! scenes DS08 and DS09), so the "no lines" cells I first listed were not a gap.
- **Four older tests had been checking nothing.** A blank Decision Scene cell reads as the text `<null>`, so every bill was skipped as a "story vote". They now check the real bills. One expectation was stale ("exactly fifteen" player lines; BI08 has twenty) and is now "at least fifteen".
- **The gate's coverage warning for drafted and sponsored bills is still on.** Bill parts (components) need about 370 more neutral lines to cover 30 turns without a repeat; I did not write them (they belong to bills the player drafts or is sponsored). Run `tools/cue_coverage.py` to see the list.
- Theme-row (M14) lines were not added in this round.
- All new lines are Claude drafts for Cameron to rewrite; the 250 transition lines are templated from each bill's own fields (who gains, who pays, the risk, the middle ground, the case for and against).

## Batch N imported: 1,147 opponent lines for bills and bill parts (2026-12-02, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron's content writer answered the gap list (`design/review/CUE_GAPS_2026-12-02.csv`) with 1,147 Opponent Cues lines. I reviewed them and imported them with the changes below; the gaps are closed (`tools/cue_coverage.py --pct 95 --parts-pct 90`: 0 short pools, 0 shared ally lines).

| What | Count |
|---|---|
| Lines imported (written bills and bill parts) | 1,147 + 18 new |
| Opponent Cues rows added | 732 (OC4786 to OC5517) |
| Neutral part lines that leaned toward the part, rewritten as side-neutral frames built from the part's own phrase | 259 (179 Emotional, 80 Appeal) |
| First-person claims stripped of place and time (for example "I spent planting season on Tokachi dairy farms" is now "I have spent time on family farms myself") | 13 |
| Written-bill Neutral Emotional attack lines retagged For or Against (text unchanged) | 18 |
| New side-neutral Emotional attack lines for those 18 bills, so allies and critics keep a Neutral pool | 18 |

Left as the writer wrote them, on Cameron's word: the Singapore line (CB162). The one clock word, "ever" in CB145's commuter-pass line, was dropped at Cameron's word ("Has your camp bought a commuter pass?"), so `tests/test_component_content.gd` passes. Only new content was touched.

All new lines are Claude or writer drafts for Cameron to rewrite; the part frames are deliberately plain and are good first targets for his own wording.

## Week's End and new-week screens trimmed; the payments box keeps its height (2026-12-03, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron marked up three screenshots: teal rows to strike, a red circle for a layout fault.

| Screen | Struck | Where |
|---|---|---|
| Week's End pop-up | The title "The work week is over"; the line "The work week is over. Work the weekend, or go home?"; the heading "If you pay dues and go home"; "National awareness has already taken 50,000円 off."; "Over the week, standing with organizations you did not move settles back toward where it started." | `OfficeScreen._show_week_over_if_due`, `_week_cost_rows` |
| New-week report | "The week is over." (the line now reads "A new week begins on 18.12.10."); "Staff wages paid"; "37 Political Capital faded."; "Party support faded by 8."; "District Awareness faded by 1."; "National Awareness faded by 1." | Text row `office.new_week_body`; `StaffLoyaltyView.week_rows`; `OfficeScreen._go_home` |
| Office headline | "15 Political Capital will fade at week's end." | `OfficeScreen._refresh_resources` |

The fading itself is unchanged (`go_home` still returns the fade lines; nothing shows them). **Layout fault:** in Living Office the red "Funds are short by" line made the payments box about 65 px taller, so it grew up over the Market pin on a shorter phone. The line now sits under the Funds on hand in the box's left column, so the box keeps its 200 px (`DuesBox.make`). Checked at 1024 x 2000 with the new `office:short` option of `tools/office_screen_shots.gd`.

Nine Text rows are now unused (`office.week_over_title`, `office.week_over_body`, `office.week_cost_heading`, `office.week_cost_relief`, `office.week_cost_settle`, `pc.fade_note`, `staff.week_paid`; `pc.fade_report` and `decay.week_meter` are still asked for by the code). They are listed in `design/CLEANUP_CANDIDATES.md`, not deleted.

## The opponent's face shows the move they make, and no longer sticks (2026-12-03, a tester's report and Cameron; branch `ccr-f53f8c6a-hvcfh4`)

A tester's report (Android, a TV Debate): the opponent's picture stayed on one reaction and only changed to the defeated picture at the end. **Cause:** the code gave a "rattled" damaged face to an opponent who had lost a quarter of the seats they opened on, and that beat their attacking, guarding and gaining faces for the rest of the bout. A TV or Radio Debate opponent opens at 25 seats (some rooms at 10 to 20), so one or two cards caused it. The face also read the move they were *about to* make, not the one they had made.

| Decision (Cameron) | Built |
|---|---|
| The face follows the move, but on their turn, not before; a turn that attacks shows the attacking picture, not the next turn's | The opponent rests on neutral. When they make their move the picture takes its face (attacking, guarding, gaining) for 1.8 seconds (`OpponentPresenter.act`, `MOVE_SECONDS`), then neutral. The next move is still told by the intent seal and pill |
| The rattled rule goes | The damaged face stays only as the 1.8-second flinch when a card lands |
| A TV or Radio Debate win keeps the defeated picture | Unchanged |
| Check that the picture names and the code agree | Both read neutral, attacking, guarding, gaining, damaged, defeated (and victory for the player). One misspelled file was found and renamed: `OP110_guading.png` is now `OP110_guarding.png` (that opponent had no guarding face and fell back to neutral). A new test (`test_character_face_names.gd`) fails on any opponent or protagonist picture whose face word is not one of the seven |

Not changed, for Cameron:
- **No "defending" or "gaining" mix-up exists:** nothing in the code, data or files is called "defending"; the words are the seven above.
- **Four opponents have a `_victory` picture but no `_defeated` one** (OP06, OP22, OP35, OP40): the game never shows an opponent's victory, so they show damaged when beaten. Rename the picture or draw a defeated one if they should differ; OP102 and OP104 have only neutral (undrawn). No protagonist has a defeated picture (it shows damaged).
- **The player's own face** is unchanged: attacking when a card takes seats, gaining when it adds support, guarding when it banks Guard, damaged when an attack gets through, victory on a win; a card that only draws or buffs shows no reaction.
- `design/ART_PROMPT_TEMPLATE.md` still describes attacking as "about to press the point", written when the face was a warning; it now shows as they press it.

## A card that does several things shows each face in turn (2026-12-03, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Before, a card that took seats, won support and banked Guard showed only the first of those faces (attacking). Now the player's portrait plays every face the card earns, in order, and then rests on neutral.

| Card does | Faces shown |
|---|---|
| One thing | That face for 1.8 seconds (unchanged) |
| Two or three things | Attacking (took seats), then gaining (won support), then guarding (banked Guard), **1.4 seconds each** (`PlayerPortraitPresenter.COMBO_SECONDS`, a draft number) |
| None of the three | No face change |

A newer reaction, a new stage or the win/loss pose cuts a running sequence short. `face_for_card` stays for the cue text, which still reads the first face.

## Staff pictures show their name and role in Woodblock (2026-12-03, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

In the task window's "Choose a person" row (and the item window's), Woodblock draws each person's tile as pale paper, but the name and role were set in light ink meant for the dark tiles of Living Office and Broadcast, so they were invisible. Woodblock's tiles now use the style's own dark ink and muted ink; Living Office and Broadcast are unchanged. The task and item chips on the Staff Assignments screen stay light on their dark tiles in all three styles. New test: `test_staff_tile_ink.gd`. `tools/office_screen_shots.gd` gets a `popup:assigntask` screen for checking this window in each style.

## Overheard lines: the speaker stands in the room, in all three styles (2026-12-03, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron's note on the Cafeteria line card: the speaker's picture was too small. He picked mock-up B.

| Change | Detail |
|---|---|
| The scene for everyone with a picture | The venue's background fills the top of the screen and the speaker stands over it full height, as the Area Characters already did. Now an opponent, staff member or visitor does the same (`VenuesController._show_heard`). No picture, a colleague or no speaker keeps the plain card |
| A name plate | The name, a party swatch (opponents) and the title sit on a plate beside the figure, in each style's own card colours (Woodblock paper, Living Office cream, Broadcast navy). The card at the foot holds the words and the two buttons |
| Removed | The "Line 4 of 8 today" counter and the "Gossip only. Nothing changes." note. The daily limit still applies; its two Text rows are listed in `CLEANUP_CANDIDATES.md` |

Tests: `test_area_characters.gd` (an opponent with a picture stands in the scene with a plate; a speaker with no picture keeps the plain card). `tools/office_screen_shots.gd` gets a `popup:overheard` screen.

## Step out and Catch Up on Paperwork are only greyed when they cannot be used (2026-12-04, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

A reason such as "No weekend hours left." written on the two buttons made them several lines tall and pushed the lower block of the Office into the Market button. Now each keeps its plain label ("Step out", "Catch Up on Paperwork · 1 h") and is greyed. The reason is kept as the button's tooltip, which a phone does not show, so this is a small step back from "a button the player cannot press shows why" (INFORMATION_STANDARDS 2), made on Cameron's word; the Office screen's own lines (0 hours left, the week is over) still say the week is full. `venue.no_hours_weekend` and the other refusal rows are still used for the tooltip. New test in `test_venue_choices.gd`; `tools/office_screen_shots.gd` gets `office:nohours`.

## The station in two phases: ways to go, then where (2026-12-04, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

A tester's phone showed Sapporo Super Station with its "To the tracks" button pushed off the screen under the tall picture. The station is now one screen with two phases, the same at the Capitol and at the District office.

| Phase | What the player sees |
|---|---|
| 1. Ways to go | The Departures card lists Rail pass, Paid train ticket and the protagonist's own Private car or Plane ticket, each with its hours and tickets left; a way with none left is greyed. Under the card's title, "Choose how to go, then where." |
| 2. Where | Pressing a way opens a **Where to · {way}** card right under it (the pressed button is drawn filled). It lists the areas one can go to: for now the other office's town. Each area has the slider that takes the trip: the train for the rail pass and the paid ticket (as before), a **car** for the private car, a **plane** for the plane ticket. Drag it past the commit point, or tap it for the confirm sheet. The hours left after the trip are shown under it, and a refused trip greys the slider with the reason on it. Pressing the open way again closes it. |

The screen scrolls when it is long, so more areas can be added later. The old tracks screen is no longer reached; it is listed in `CLEANUP_CANDIDATES.md` with the 50 overheard lines written for it, which can no longer be heard (a decision for Cameron).

Code: `TravelStrip.vehicle` (train, car or plane, drawn in code in the style's accent colour), `StationViews` (`departures_card`, `areas_card`, `mode_button`, `train_strip(hooks, mode)`), `VenuesController._open_station_mode`. New Text rows `station.choose` and `station.where_title`; the How to Play "Taking the train" entry is reworded. Tests: `tests/test_station_two_phases.gd`, `travel_test` (reworked), the text sweep case `B27f3_station_areas_open`; `tools/office_screen_shots.gd` gets `popup:station` (set `STATION_OPEN=train|car|plane`).

## Two fingers held for two seconds change the look (2026-12-04, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Holding two fingers on the screen in the Office for two seconds now changes to the next look the player owns: Living Office, then Broadcast, then Woodblock, then round again, skipping any not yet bought. A ring fills while the fingers are down. With only one look owned it says so; in a battle or on the New Game screen it says to change the look from the Office. Three fingers are still the problem report's, and two fingers do not open it.

| Part | What |
|---|---|
| Rule | `UiStyles.next_style` (pure); `HoldGesture` gains an `exact` count so two fingers are not also met by three |
| Screen | `LookHoldWatcher` (touch input and the ring; a child of Layout), `OfficeScreen.cycle_look` (the Market's Use button's change) |
| Numbers and words | Balance `Look: Hold Fingers` and `Look: Hold Seconds` (both 2); Text `look.holding`, `look.changed`, `look.only_one`, `look.office_only`; How to Play HT44 |
| Tests | `test_look_hold.gd`; the click test `look_hold_test` presses and holds real touches through all three looks |

Also: `requests_test` is added to the known-flake list in `CLAUDE.md` (it failed about one run in three on `main` too).

## Flaky click tests fixed (2026-12-04, Cameron: "work on flakes"; branch `ccr-f53f8c6a-hvcfh4`)

The click tests that failed now and then in the full gate were the tests' own timing, not the game: a pop-up fits its contents over a few frames after it opens or redraws, and the test pressed a button before it stopped moving. Under load the click landed on the neighbour (in `requests_test` the Decline click pressed Accept and started the wrong level). No game code changed.

| Test | What was wrong | Fix |
|---|---|---|
| `requests_test` | Decline pressed Accept after Amend redrew the panel (failed about half the runs) | Wait for each pop-up to settle before pressing |
| `scene_activation_test` | Continue was pressed while the result card was still fitting (failed 4 of 8 runs at once) | Settle waits after each pop-up |
| `venue_test` | The ninth Keep listening press and the tipped level's button were pressed too early | The ninth press is polled and retried; settle waits |
| `hand_input_test` | A card still settling in the hand was aimed at; the play was awaited a fixed 0.4 s | Wait for the hand to settle; poll up to 2 s for the play |

Each was run 16 to 24 times, eight at once, with no failure. `aspect_matrix_test` is a different case (a real Large-text layout bug) and is still listed as a flake.

## Cleanup pass: the old tracks screen and 20 dropped Text rows (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

At Cameron's word ("Work on clean up candidates"), three groups were removed. Nothing the player sees changes.

| What | Detail |
|---|---|
| Text rows | 20 rows nothing asks for were deleted from the Text tab (the Week's End and new-week lines struck on 12-03, the venue line counter and gossip note, three Campaign Office rows, the station's tracks and concourse lines, and a few others). The list is in `design/CLEANUP_CANDIDATES.md`. |
| Tracks screen | The station has been one two-phase screen since 12-04, so the code for the second "tracks" screen, its pop-up, its picture lookup and that lookup's test were removed. |
| Left alone | Rows and code still in use (a test or a screen asks for them), the old-save migration (`LEGACY_MANUAL_PATH`) and the 50 overheard tracks lines: each is listed in `CLEANUP_CANDIDATES.md` with the reason. |

## The tracks come back for trains; car and plane stay on the concourse (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron's direction, confirmed with mock-ups: "The player can visit the tracks for the train travel options. The car and plane travel and destination selection are on the super station screen."

| Where | What the player sees |
|---|---|
| Sapporo Super Station (concourse) | A **To the tracks** button with the train icon, and the Departures card with the protagonist's own plane or car. Pressing it opens its Where to list and the car or plane slider, as on 12-04. |
| The tracks (second screen, Back returns to the concourse) | The tracks picture, a **switch** between Rail pass and Paid train ticket (greyed with none left), and one Where to card with the train slider. |
| District office's station | Unchanged: one screen with all four ways. |

Going to the tracks counts as a move there, so the 50 tracks overheard lines can be heard again. The five Text rows removed in the cleanup earlier today (`station.to_tracks`, `station.tracks_title`, `station.tracks_title_jp`, `station.tracks_blurb`, `station.back_concourse`) are back, and so are `VenuesController._show_tracks` and `VenueRules.tracks_background`. Tests, the screenshot tool (`STATION_OPEN=tracks`) and the audits follow the new layout. Wording is a draft for Cameron.

## Campaign van art, background-music note, merge to main (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

| What | Detail |
|---|---|
| Merge | The branch was merged into `main` with no checks, at Cameron's word ("Merge quick with no checks"). Cameron's uploaded workbook was kept; the cleanup's Text row removals and the trips guide wording were applied to it again and the data re-exported (his new venue lines came with it). |
| Campaign van | The van card shows the protagonist's own picture for the tier owned: `PCxx_VAN_1` for tier 0 (the van), `_2` for tier 1 (the truck), `_3` for tier 2 (the van with the name banner). With no van yet, the first picture is faded. The drawn SVG vans were deleted at Cameron's word (a missing picture now leaves a blank space). |
| Audio notes | The brief said there were no sound files; the background music has been in since 12-01. The brief now says only effects, button sounds and voices are still silent. |

**Later the same day (Cameron):** the van picture shows on the Campaign Van card in every look, not only the Samurai and Gladiator skins; the drawn SVG vans were deleted.

## Cameron's new workbook and opponent pictures; Minister profiles in the Library (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

| What | Detail |
|---|---|
| New workbook | Your upload was built on the merged one, so the cleanup edits survived. 42 venue lines were reworded; the data was re-exported. |
| Opponent pictures | OP60 (Migimura Okamuradonzai), OP65 (Nonaka Tomiko) and OP111 (Reiko Habutae, neutral only) are in `assets/characters/opponents/`; pictures are found by ID, so nothing needed wiring. |
| Minister profiles | Ten new Library Documents rows (LD04 to LD13) use a new category, `minister_profile`. The Library has a heading for it (Text row `codex.category_minister_profile`, a draft). A row with neither a Body nor an Unlock stays hidden (the export warns instead of failing) until you fill both in. No change to how documents are unlocked. |

## Gate and performance: faster, steadier checks and a measured baseline (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron asked for the gate to be more accurate and faster and for game performance to be assessed, then said "Go with 1-6". Nothing in the game's rules, data or art changed.

| What | Detail |
|---|---|
| **Steadier click tests** | New `UiWait` (`tests/interaction/ui_wait.gd`): `until` waits for a fact, `settled` waits for a control to stop moving. The `_click` of 39 drivers now lets its target settle before pressing it, the cause of most past flakes (a click landing on a pop-up that was still fitting). 7 unit tests in `tests/test_ui_wait.gd`. Five flake-prone tests (`aspect_matrix`, `hand_input`, `requests`, `scene_activation`, `venue`) passed 20 of 20 runs eight at a time on four cores. |
| **`aspect_matrix_test`** | Already fixed on 2026-11-29 (`LineFit`); the brief still called it open and now says so correctly. |
| **Gate helpers** | `tools/verify.sh --rerun-failed` (a failed click test is run once more alone; passing alone is a loud warning, never a silent pass), a per-run history in `.tools/gate_history.tsv` read by `tools/gate_history.sh`, slowest-first ordering of the click tests (`tools/gate_order.py`), JOBS from the core count (at most 4). `tools/test_gate_tools.py` is part of the data stage. Importing is only about 6 seconds once cached, so there was nothing to gain there. |
| **`tools/affected.py`** | Lists the unit tests, click tests and sweep a change needs, from the files changed since `main`; `--run` runs them. A change to a shared class (GameState, Text, the autoloads, `data/`) says to run `tools/verify.sh --quick`. A guide for working; the full gate stays the merge gate. |
| **Performance baseline** | `tools/bench.sh` run today (`design/bench/now_2026-12-06.json`, against `baseline.json` of 2026-10-11). Data loading takes about 1.0 to 1.2 s now (was about 0.1 s; read and parse of the 15 MB of JSON is about 0.37 s, the rest is checking and building lookups) and the game holds about 190 MB at start (was 53 MB). Screen and panel times are noisy on a shared machine and are not a reliable comparison. |
| **Textures** | `tools/texture_report.py` lists video memory per folder: about 3 GB if every picture were loaded at once, but a screen holds a background and a few portraits (the benchmark saw 48 to 207 MB resident). VRAM compression was tried on three portraits and reverted: it saves about 75% per picture and imports in about 0.02 s each, but it visibly softens the line art (see `design/bench/texture_trial_VI71_2026-12-06.png`). No art was changed; this is Cameron's call. |

## A tester's idea: No Assignment always leaves the task pop-up (2026-12-06, a tester's report of 2026-12-04; branch `ccr-f53f8c6a-hvcfh4`)

| What | Detail |
|---|---|
| The report | On a task nobody had been given, the No Assignment button was greyed, so the only way out of the pop-up was Close. The tester expected it to leave the screen. |
| The fix | No Assignment is now pressable on any task or item pop-up. With nobody on it, pressing it simply closes the pop-up and changes nothing; with someone on it, it takes the task back as before. It is greyed only when the day is locked (nothing can be taken back then). |
| Checks | `test_staff_assignments_view` covers the three cases (nobody on the task, someone on it, day locked); `assign_in_place_test` now presses it with a real click on a free task and sees the pop-up close with the plan unchanged. |

## Gold press confirmation on every button (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron: on screens that change little (the Market, a visitor's answers) the only feedback to a press was the buzz or a big change, so a pressed button should confirm for one second, in the gold used elsewhere.

| What | Detail |
|---|---|
| The effect | A pressed button is lit by a translucent gold plate with a solid gold edge (the cue banner's gold) that fades out over one second. Pressing again restarts the fade. Seen in all three looks; the plate follows the button's rounded corners. |
| Why a plate, not a tint | The sample code tints the button (`self_modulate`). A tint multiplies, so gold over the dark Woodblock and Broadcast buttons would hardly show; the plate shows on light and dark buttons alike, costs nothing until a press, and is removed after the fade. The sample also tweened gold to gold (it never faded back); this one fades out. |
| Where it applies | Every button, set up once by `Layout` as each node enters the tree (`scripts/ui/PressFlash.gd`), so no screen needed an edit. Hand cards keep their own raise-and-zoom and never flash; any other control can opt out with `set_meta("no_press_flash", true)`. |
| Your numbers | Balance rows **Press Flash: Seconds** (1; 0 turns it off) and **Press Flash: Strength** (0.6; how solid the gold fill is at its brightest). |
| Checks | `tests/test_press_flash.gd` (6 tests). `FLASH_BUTTON=first` on `tools/office_screen_shots.tscn` draws a button mid-flash. The economy map was regenerated for the two new Balance rows. |

## Battle halo doubled: twice as wide, twice as long (2026-12-06, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron asked for the colour halo behind the player and the opponent to reach twice as far from the picture and stay on screen twice as long. This is data only: the Move Flashes tab's 12 rows (every move, both sides) went from Width 5 px to 10 px, Hold 0.15 s to 0.3 s and Fade 0.65 s to 1.3 s, so a flash now lasts 1.6 seconds instead of 0.8. Strength (0.8) and colours are unchanged. No code changed; a different width or length per move is still just a different row. I did not capture a battle screenshot of the wider halo: the shader and layer size themselves from the row's width, and `test_move_flash` passes.

## Content batches M, O and P imported: Library Codex, venue dates, visitor and event rewrites (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron's `CoP_Content_Batches.xlsx` was checked against the workbook first: every one of its 4,643 edits had an "Old value" that still matched the workbook cell, so none of Cameron's own changes was overwritten. The tabs B to L and N of that file were already in the workbook from earlier imports.

| What | Detail |
|---|---|
| New rows | 36 Player Cues (PL4219 to PL4254, bills BI28, BI42, BI48), 174 Venue Lines (VL724 to VL897: seasonal copies, dated yearly copies, and the Library unlock lines), 33 Library Documents (LD14 to LD46), 135 Assets (VI60 to VI194, neutral only). |
| Edits | Visitor Questions 2,944 cells (reactions, replies, genderless relatives, game and British words), Transition Dialogue 500, Opponent Cues 427, Event Choices 293, Venue Lines 239 (text, `Date From` / `Date To` windows, seasons), Assets 236, Accusers 196 (64 named, AC55 to AC58 approved), Claims 65, Event Options 65, Events 32, Library Documents 60 (fills the minister profiles LD04 to LD13), and 10 Text rows. |
| Deleted | The 118 visitor "gaining" and "damaged" rows on the Assets tab (Cameron, 2026-12-06: visitors are neutral only). That tab is an art tracker, not game data. |
| Not applied | The upload's request to delete the placeholders LD01 and LD03: they stay (hidden while their Note says DRAFT) and are listed in `design/CLEANUP_CANDIDATES.md`. Pre-canon wording in the upload's older copies of existing rows (for example "Secretariat", "finance ministry") was not pasted over the workbook's canon names. |
| Still hidden | Every Library Document (LD01 to LD46) still has DRAFT in its Note, so players see none until Cameron removes it. |
| Checks | `python3 tools/export_data.py` ends "No errors" (wording snapshot refreshed for the 10 Text rows); `tools/cue_coverage.py` reports 0 gaps. |

## Media Ambush shows its transition (2026-12-07, Cameron; branch `ccr-f53f8c6a-hvcfh4`)

Cameron's decision on the rows parked since 2026-12-01: "Revive Media ambush transitions."

| What | Detail |
|---|---|
| The change | Stages tab, ST19 Media Ambush: **Show Transition** No to Yes. Batch C's three reporters (TC254 to TC256: OP111, OP112, OP115) and nine lines (TD2645 to TD2653: six reporter exchanges and three player thoughts) now play before the room. |
| The bill ambush rooms too (Cameron, "Yes") | ST30, ST188, ST194, ST203 and ST234 also switch Show Transition to Yes. The nine lines list all six rooms in their Stage ID cell; the Transition Cast takes one room per row, so TC257 to TC271 repeat the three reporters once for each of the five rooms. |
| Tests | `test_no_media_ambush_stage_shows_a_transition` is replaced by a test that ST19 shows one with its own cast; the "ST19 is parked" skip in `test_no_transition_row_is_tied_to_a_stage_that_never_shows_one` is gone. `stage_transition_test` (real clicks) passes. |

## Content batches, follow-up fixes (2026-12-07)

The first quick gate after the import found five failures, all fixed: Claude's Library notes and one body line (LD07, LD11, LD12, LD13, LD22) now use the canon ministry names; `test_canon_names.gd` allows "Committee on the Cabinet" (the Prime Minister's committee, in LD22, LD31 and the Cabinet room ST18); `test_overheard_lines.gd` now asks for at least 50 track lines (Batch O and P added 7); the Japanese font was re-cut for 渕 (a new accuser name). The quick gate then ended with 3,138 of 3,138 unit tests passing.

## The Library documents are shown to players (2026-12-07, Cameron: "Make them accessible now")

| What | Detail |
|---|---|
| The change | The DRAFT mark is removed from the Note of 43 Library documents (LD04 to LD46), so the Codex shows them. Each Note now reads "Claude's draft, <date>; shown to players on Cameron's 2026-12-07 go-ahead", with its sources kept. |
| Still hidden | LD01 to LD03, the three placeholders, still say DRAFT and stay out of the Codex. |
| How each one is found | Start of the run: LD21, LD22, LD24, LD26, LD27. Your own party: the six party platforms LD14 to LD19. A law: LD28 (BI52 passes) or LD29 (BI52 fails). A venue line: the 24 minister profiles and the other histories (LD20, LD23, LD25, LD30 to LD32), when the player hears the overheard line that names them. |
| Test | `venue_test` assumed the Room file was the only document with a NEW mark; it now counts the marks before and after reading it. The Codex, canon-name and venue unit tests pass. |
| Still a draft | Everything in these documents was written by Claude from the Databook and Master Doc and is for Cameron to rewrite; the Notes say so. |

## Three tester reports: the stage-end scrim, the venue line cards, the hours chip and the battle title (2026-12-07, Cameron's screenshots and three problem reports)

| What | Detail |
|---|---|
| Battle: the stage-end pop-up dims everything | The scrim behind the Stage Won / Stage Lost card used to fade out along its top edge (`SoftEdge`), so the stage name, turn counter and the opponent's lines stayed at full brightness above it. The fade is removed: the whole screen dims evenly. Test in `test_outcome_presenter.gd`. |
| Overheard lines stay in the venue | A line with no character picture (narration, a colleague, a speaker with no art) used to fall back to a plain card over the Step out map. It now keeps the venue's background with no figure, and the speaker is named inside the card beside a small portrait placeholder. One scene is ever up. |
| Name plate and card spacing | The speaker's name plate sat at 55% of the height and the tall card (a line that adds a Codex document) grew up over it. The plate now sits at 32%, clear of the card. |
| Step out map hours chip | The map stays drawn under every venue screen and its "hours left" chip went stale after a venue spent hours (the report: 4 hours on the map, 0 at the station). The map's chips are now read fresh after every spend and when a venue screen closes. Test in `test_area_characters.gd`. |
| Battle stage title | One line across the screen, 0.8 of a heading's size (new Balance row "Stage title scale"), cut with "..." when long; the Japanese name and the turn counter share the thin row under it. The full name is the first line of the Details panel ("Stage: ..."; new Text row `battle.stage_full_name`). The battle scene's header is now a column (title, then a row), so the node paths under `Header` changed (all the code uses the unique names). Test in `test_outcome_presenter.gd`. |
| Screenshot tool | `tools/office_screen_shots.gd` gets `popup:overheard_codex` and `popup:overheard_nopicture`. |
| Draft | Cameron chose "both" for the title (smaller and trimmed). The bill part of a long name is cut first; the Details line keeps it. |

## Content Batch Q and the canon rulings (2026-12-07, Cameron)

| What | Detail |
|---|---|
| Canon rulings logged | New `design/CANON_RULINGS.md`: Cameron's rulings of 2026-12-06 and 2026-12-07 (sources, the State, territory and defense, economy, the Codex, government structure and names to use, the 25 organization profiles, open items). `CLAUDE.md` sections 4 and 5 point to it. |
| Library documents | 98 new rows, LD47 to LD144: 50 laws (one per bill BI01 to BI50, found when the bill passes), 22 records (ministers of each office, Speakers and Presidents, general elections, the 2018 Assembly, eleven parties no longer seated), "Yezo at a Glance" (found at New Game) and the 25 organization profiles. Every Note begins DRAFT, so the Codex hides them until Cameron approves, as for LD04 to LD46. |
| New Codex categories | Law, Record and Organization (three Text rows, the exporter's allowed list and `LibraryController._category_name`). Places is named in the rulings and not built yet. |
| Venue lines | 47 new lines, VL898 to VL944, each opening one record or organization document. |
| Bills BI19 and BI23 | Cameron's canon wording: BI19 says "no new permanent bases" and "without adding permanent bases" (US forces are stationed in Yezo); BI23 says Yezo holds the southern Chishima islands and Russia claims them. Their two "Flipped to Pass" cues follow ("hosting more bases"; "won" dropped). The two Transition Dialogue lines that were to quote the new Case For no longer quote it in the live workbook, so they stay as they are. |
| LD21 | The Constitution document now names Reiwa from May 2019. |
| Left alone on purpose | The file's older copies of rows already merged (Batches B to P) and its edits already applied. Eleven Batch P edits (the DRAFT Notes of LD04 to LD13 and LD07's "War ministry") would undo today's go-ahead and the Ministry of War canon wording, so they were skipped. |
| Test | `test_canon_names.gd` fails the build if "Ministry of Government Affairs", "Health Bureau", "Ministry of Parliament" or "Tama Tsujikono" (without the "u") appears in any data. |
| Draft | All 98 documents and 47 lines are Claude's draft for Cameron to rewrite. |

## The Codex lists only what is found, and Browse the Shelves is the one way in (2026-12-07, Cameron)

| Change | Detail |
|---|---|
| Undiscovered entries | The Codex no longer lists a document that is not found: no sealed card, no hint. A category with nothing found is left out, and a heading counts what is found ("3 found"). |
| Arrows | Previous and Next in the reader step through the whole Codex's found entries (Room files first, then each category in order), so they cross from one category into the next and skip anything not found. The reader's number still counts within the entry's own category. Pure rule: `Codex.reading_order`, with a test. |
| One button | The Codex tab and the Reference desk tab are gone; Browse the Shelves opens the Codex, and it carries the "N new" line the tab used to show. The Codex page ends in "Back to the Reference desk" (Text `codex.back_to_desk`) and the desk's reading page gets a Back button where it had a greyed "Done for today". |
| Tests | `test_codex_rules.gd` (reading order), `venue_test` (no tabs, only found documents listed, Previous and Next). |
| Candidates | `codex.tab_desk`, `codex.tab_codex` and the sealed-card branch (`codex.not_found`) are logged in `CLEANUP_CANDIDATES.md`. |

## The 98 Batch Q documents are shown, and the family name is Tsujikonō (2026-12-07, Cameron)

| Change | Detail |
|---|---|
| Documents shown | The DRAFT note is removed from LD47 to LD144; their Notes now read "Claude's draft, 2026-12-07; shown to players on Cameron's 2026-12-07 go-ahead", as LD04 to LD46 do. Only the placeholders LD01 to LD03 stay hidden. |
| Spelling | Cameron's ruling: Tsujikonō, with the macron, for Tama and for Yunan. It replaces Tsujikono and Tsujikonou in the Opponents tab (OP82) and in seven documents. |
| Test | `test_canon_names.gd` now fails the build on "Tsujikono" without the macron or on "Tsujikonou". |

## Tsujikono corrected again: no macron, no "ou" (2026-12-07, Cameron)

| Change | Detail |
|---|---|
| Spelling | Cameron checked the source data: Tama Tsujikono and Yunan Tsujikono, with no ō and no "ou". My earlier note that the Opponents spelling was Tsujikonou was wrong, and so was the Tsujikonō entry above. OP82 and seven documents are back to Tsujikono. |
| Test | `test_canon_names.gd` now fails the build on "Tsujikonō" or "Tsujikonou". |

## The name plate rests on the cue card (2026-12-07, Cameron)

| Change | Detail |
|---|---|
| Plate follows the card | On an overheard line the speaker's name plate was hung at a fixed height, so a card that grew (a Codex line, a tip, larger text) could cover it, and a short card left it floating. It now rests just above the card's top edge, on the right, and moves up when the card grows (`VenueSceneViews.follow_card`). |
| Test | `test_area_characters.gd`: the plate is above the card and resting on it, with a short line and again with a taller card. |

## Tester report and Cameron's notes: concourse button, staff name side, PC, tall payments box (2026-12-07, Cameron)

| Item | What changed |
|---|---|
| Concourse: "To the tracks" invisible | The button was dressed with the dark ink of a light card but sat loose on the dark ground (Yezo Office and Broadcast), so its words could not be seen. It now sits in its own card, like the Departures list (`ToTracksCard`). |
| Stage transition cues | A staff member speaking keeps the blue and the slide from the left, but their name block now sits on the right of the cue; the player's name stays on the left (`CueBanner.say(..., tag_right)`, test in `test_cue_banner.gd`). The Level Intro's staff cues follow the same rule (Cameron, same day). |
| XP becomes PC | The one place the code's "XP" reached the screen was a Staff Assignments task's reward or penalty ("XP +3"); it now reads **PC +3** (Text `assign.name_xp` is "PC", used by both the plan's totals and a task's own lines). A new test (`test_no_xp_on_screen.gd`) fails the build if any Text sentence says "XP", and `test_staff_assignments_view.gd` checks every task's reward, penalty and due penalty. The workbook's structured columns (a task's `XP:2`, a backing's `effect_target`) keep the code's name, as they are never shown. |
| Bug report: Office broke after a new week (Yezo Office, Android) | The End of Week Payments box stood about a thousand pixels tall over the room. Its red "Funds are short by" line, shown for the first time that week, had never been laid out, so it was measured at no width (one letter per row) and pushed everything around. Every line in the box now has a floor to wrap at (`DuesBox.LINE_FLOOR`); `test_dues_box_height.gd` reproduces it (4,816 px before, a few hundred after). |

## Opponent damaged face on gains and press attacks; bills return by their result (2026-12-07, Cameron)

| Item | What changed |
|---|---|
| Gain moves that cost the opponent | A card that gains support and takes people off the opponent's side now also shows the opponent's damaged face (`OpponentPresenter.is_hit`). A gain that only takes undecided people does not. |
| Press Conference attacks | The press room has no bar to lose, so every attack card the player plays there shows the damaged face. |
| Bills that come back | The bill's own result decides, not the player's vote. Passed, or failed with 51 or more Nay votes: never comes back. Failed with 50 or fewer Nays: returns after 1,248 hours (six months), whatever the player voted or if they were absent. The 50 Act levels' Cooldown goes from 7,488 to 1,248 in the Levels tab. A passed bill stays gone (my reading, since the examples were all failures; say if a law should be votable again). |
| Tests | `test_opponent_faces.gd` (hit rules); `test_lost_act.gd` rewritten for the new rule and the 1,248-hour timer. |

## Floor Debate in every bill level, a Stage Type column, and its writing (2026-12-07, Cameron)

| Item | What changed |
|---|---|
| Stage Type | New Stages-tab column (Committee, Caucus, Floor Debate or blank), filled for 84 committee and hearing rooms, 51 caucus rooms and 52 floor debates. The exporter refuses any other word. A later vote reading will use it. |
| A Floor Debate per bill | The 50 Acts each end with "Floor Debate on {Topic}" (ST292 to ST341) just before the vote: two hours, a loss lets the level go on, 16,000円 and 40 XP (half of ST02's pay). Acts now take 12 to 24 hours. The new rooms are listed wherever ST02 was (Opponents, cues, questions, the backing that boosts Floor Debates). |
| Patron and drafted bills | A `FLOOR_DEBATE` step before `VOTE` in all four Bill Level Templates, resolved to the generic two-hour ST291. |
| The writing | All 50 Acts (BI01 to BI50, LV31 to LV82): two questions each for that bill's debate alone (100) and six transition lines each (300): a research assistant, a media spokesperson and the player's own thought, Support and Oppose. Drawn only from each bill's own gains, costs, risks and middle ground. All of it is Claude's draft for Cameron to rewrite. In the Stage Questions tab from S2880, in Transition Dialogue from TD3095. |
| Completion bonuses | The Acts' completion bonuses (10% of the rooms' pay for a tier 1 level, 25% for tier 2, the P17 rule) are recomputed for the 40 Acts that have one, so they include the new room (`tools/workbook/archive/floor_debate/build_bonus.py`). `tools/economy_apply.py` was not run, because it also wants to change the pay of 148 older rooms; ask when you want the whole economy re-run. |
| Tests | New `test_floor_debate_stages.gd`: every bill level has the debate before the vote, a Stage Type is a known kind, the debate is shorter than ST02's and a loss does not end the level, every template ends in a debate then the vote, and every bill's debate has its own two questions and six lines. Older tests that listed a bill level's rooms (patron, member visit, lobbyist trade, the level briefing's old record) now expect the debate. The economy map was regenerated. |
| Scripts | `tools/workbook/archive/floor_debate/` holds the builders and the question list. |

## The vote reading: bars with a band of doubt, a briefing, and the Read the Bill page (2026-12-07, Cameron)

| Item | What changed |
|---|---|
| The projection | Vote Projections on the Floor Vote screen are now a best guess with a black band of seats still in doubt, a lighter block for whipped votes (certain), a white line at the Aye votes needed, and the words Likely Passes, Likely Fails, Too close to call or Settled. They no longer read the true result. |
| The Read | A new 0 to 100 Read per level (`VoteRead`, saved): won Committee (10), Caucus (15) and Floor Debate (20) stages add to it, a bare win 25% of the maximum and the rest by the turns left when each opponent fell (the stage's own limit, items ignored, averaged over opponents); a lost stage adds nothing. Vote Intention Research adds 20, 25 or 30 by staff tier. The band is 16 seats either side at Read 0 and 3 at Read 100; the best guess is off by a hidden, saved draw. Words: Weak, Fair, Good; Confirmed (no band) only with the research done, a Tier 2 assistant and one whipped vote. 13 new Balance rows `Vote Read: ...`. |
| Read the Bill | The page now ends with "Where the vote stands": the house as the parties stand, with the widest band. |
| The briefing | After a won Committee or Caucus in a level that ends in a vote, the screen before the next stage shows the same bars, presented by the hired Policy Research Assistant ("Here is where the vote stands.") or, with none hired, a party whip (four lines that lean no way). New Transition Dialogue Character IDs `BRIEFING_STAFF` and `BRIEFING_WHIP` (the exporter allows them). Claude's draft lines. |
| Text | 14 new Text rows (the Read words, the new verdicts, the bar key, the Read the Bill heading) and three reworded research rows (it now adds to your read instead of clearing a percent). |
| Old numbers | The `Vote Projection: Unknown ...` and `Research Assistant: Passive ...` and `Briefing Clears ...` Balance rows are no longer read; they are listed in `CLEANUP_CANDIDATES.md`, not deleted. `GameState.lock_vote_unknown_percent` and the old helpers are unused too. |
| Characters first | The briefing's card rests at the bottom of the screen, just above Continue, and its cue band drops to the lower third, so both characters stay fully visible. The rule is now Information Standard 14 and CLAUDE.md section 10, item 9: character art is the hero of the scene, information goes in the lower third and may cover the art only while a cue speaks. The ordinary transitions still centre their cue band; moving it is not done yet. |
| Tests | New `test_vote_read.gd` (the arithmetic, the band, the engine's margins and their save), `test_vote_projection_bars.gd` and `test_vote_briefing.gd`. Click tests for the Floor Vote, whips and the level intro still pass. |

## Floor Debate pilot content, Undecided lines and room-tied bill lines (2026-12-08, Cameron)

| Item | What changed |
|---|---|
| Content in | Cameron's `CoP_Integration_2026-12-08.xlsx` pasted with `wbx.py`: 176 Opponent Cues (OC5518 to OC5693), 108 Player Cues (PL4255 to PL4362), 15 Transition Cast and 27 Transition Dialogue rows (TC321 to TC335, TD3400 to TD3426) for the pilot Floor Debates of BI24 Tomari (ST315), BI01 Ainu language (ST292) and BI08 consumption tax (ST299), plus the three whips (OP132 to OP134) in the cast of ST02 and ST291. 129 cells of older rows edited (18 Opponent Cues, 24 Player Cues, 15 Stage Questions, 38 Transition Dialogue, 33 Level Intro Thoughts, 1 Text); every "current text" matched the game before the paste. |
| Undecided | A new Side value on Opponent Cues. A member whose party is Neutral on the bill, or whose own roll comes out Abstain, says the bill's Undecided and neutral lines (one side per person); where the bill has no Undecided line for that move, they keep the sides they had. `MemberStance.is_undecided` and `with_undecided`; the exporter accepts the value. |
| Room-tied lines | A bill line (opponent or player) that also names a Stage ID is heard only in that room. It used to be heard in every room of the bill; the 28 older rows for ST290 (BI51 and BI52, "Whipped into Line") now play only there. |
| Tests | New `test_undecided_lines.gd`. Three older tests follow the new content: the Floor Debate line count leaves the whips aside, a Floor Debate may have reporters in the gallery, and the briefing test reads the workbook's line (Cameron's edit). The wording snapshot was refreshed for his `dossier.vote_note` edit. |
| Docs | `design/FLOOR_DEBATE_VOICE.md` (Cameron's rulings and voice guide); next free IDs in `CONTENT_GUIDE.md` now OC5694, PL4363, TC336, TD3427. |

## Floor Debates for BI02 to BI06 (2026-12-08, Cameron)

| Item | What changed |
|---|---|
| Content in | Cameron's `CoP_Floor_Debates_Remaining_2026-12-08.xlsx` pasted with `wbx.py`: 295 Opponent Cues (OC5694 to OC5988), 180 Player Cues (PL4363 to PL4542), 15 Transition Cast and 30 Transition Dialogue rows (TC336 to TC350, TD3427 to TD3456) for the Floor Debates of BI02 (ST293), BI03 (ST294), BI04 (ST295), BI05 (ST296) and BI06 (ST297). New rows only; 450 of the opponent lines use the Undecided side. |
| Checks before the paste | Every Stage ID and Bill ID pair is the Floor Debate right before that bill's vote; no ID clashes; no unknown opponents; no protagonist-party names or game words; no digits in transition lines. |
| Next free IDs | `CONTENT_GUIDE.md`: OC5989, PL4543, TC351, TD3457. |

## Cue band in the lower third, labor ministry lines, old vote numbers removed (2026-12-08, Cameron)

| Item | What changed |
|---|---|
| Transitions | The ordinary stage transitions put their cue band in the lower third, like the vote briefing, so the characters stay clear (Information Standard 14). |
| Labor lines | The 35 cue cells that said "labor ministry" or "labor committee" now name the Ministry of Government Administration or the Committee on Government Administration (Cameron's ruling: Labor Standards sits there). The other invented bodies stay as "the ministry" or "the committee". The before and after of every line is in the working notes. |
| Old numbers removed | The eight Balance rows `Vote Projection: Unknown Minimum/Maximum Percent`, `Research Assistant: Passive Points Tier 0 to 2` and `Briefing Clears Tier 0 to 2`, and the two functions that read them. The other old items stay listed in `CLEANUP_CANDIDATES.md`. |
| Rulings | A Hearing counts as a Committee for the vote Read (confirmed). The 28 ST290 "Whipped into Line" cue rows stay room-only; `economy_apply.py` is left alone; the Vote Read numbers wait for a playtest. |
| Outline | `design/proposals/DRAFTED_BILL_FLOOR_DEBATES_2026-12-08.md`: what drafted and patron bills need for their Floor Debate and how the lines are sorted for the content team (a proposal, nothing built). |

## Floor Debates for the remaining 42 bills (2026-12-08, Cameron)

| Item | What changed |
|---|---|
| Content | Cameron's "Floor Debates Remaining" workbook: every authored bill level now has its own Floor Debate lines (BI01 to BI50 all covered). The file repeated the 520 BI02 to BI06 rows already in the game, so only the new rows were pasted: 2,449 opponent cue rows (OC5989 to OC8437), 1,512 player cue rows (PL4543 to PL6054), 126 transition cast rows (TC351 to TC476) and 252 transition dialogue rows (TD3457 to TD3708). |
| Canon names | 533 invented ministry and committee names in the new cue cells were rewritten on the way in, as for the earlier batch: labor to the Ministry or Committee of Government Administration (Cameron's ruling), finance, foreign, agriculture, war and the environment to their canon bodies, and any other invented body to the bare "the ministry" or "the committee". The overlapping BI02 to BI06 rows were left as they were in the game. |
| Checks | Stage and Bill pairs match the levels; no ID clashes, no unknown opponents, no "someone", "tomorrow" or "this morning", no game words in the cue cells; workbook formulas and the export say "No errors". |
| Cameron's edits to older rows | The file also carried six hand edits to rows already in the game (OC5891, OC5969, PL4485, PL4529, PL4536, TD3455). The first paste skipped them; a full row-by-row comparison found them, and they are now in the workbook. Every other overlapping row matched the game once the canon names were rewritten. |
| Not checked | At Cameron's instruction this merge skipped the full `tools/verify.sh` gate, and the unit and click tests were not run on these rows. |
| Next free IDs | `CONTENT_GUIDE.md`: OC8438, PL6055, TC477, TD3709. |

## Voice and Tone Guide adopted; a voice audit tool (2026-12-08, Cameron)

| Item | What changed |
|---|---|
| Guide | `design/VOICE_AND_TONE_GUIDE.md`: Cameron's Master Voice and Tone Guide v1.0 (flavor cues, Floor Debate lines, party leaders, whips, generic debate). It supersedes `FLOOR_DEBATE_VOICE.md`. |
| Tool | `tools/voice_audit.py` runs the guide's checklist over the data: game, vague, time, chamber, party-name and gendered words, "!" outside Emotional, Appeal lines that do not open "Friends,", ellipses, digits and length in whip lines, flavor-cue rules, ID gaps, exact and 85% near-duplicates across bills. Read-only; `--by-bill`, `--show CODE`, `--csv`. |
| What it found (before Cameron's rewrite of the staff lines, same day) | About 2,800 candidates, of which most are old: 1,560 near-duplicates and 184 exact duplicates sit in the 300 staff briefing drafts of 2026-12-07 (TD3095 to TD3394, speakers SF01 and SF08, not whips); 266 ellipses are in the BI01, BI08 and BI24 pilots (written before the ellipsis rule); 89 Appeal lines and 80 "the house" or "bench" lines are in the older BI-less floor rows. Cameron's newest batches are mostly clean except about 400 near-duplicates (a player line close to an opponent line) and 75 uses of "room". Nothing was edited. |
| Correction | An earlier version of this section called those 300 rows whip lines and suggested retiring them. They are the staff briefings; Cameron said no (2026-12-08). Nothing is removed. |

## Cameron's workbook of 2026-12-08, Voice and Tone Guide 1.1 (2026-12-08, Cameron)

| Item | What changed |
|---|---|
| Workbook | 836 text edits applied from Cameron's workbook: the 300 staff briefing lines before each Floor Debate (TD3095 to TD3394) rewritten, 198 opponent and 112 player cue rows reworded (invented ministries replaced by canon ones, tighter lines), and 13 card flavor cues (C06, C12, C13, C28, C31, C37, C38, C49, C54, C60, C65, C66, C70). Applied cell by cell with the workbook tool so the formulas stay intact; every other tab was identical. |
| Guides | `design/VOICE_AND_TONE_GUIDE.md` and `design/FLOOR_DEBATE_VOICE.md` are now version 1.1. Changes: gendered words only for a specific character; "points" and "room" judged by context; "anyone" allowed; card titles exempt; canon government names only; a table of what each staff speaker says before a Floor Debate. |
| Audit tool | `tools/voice_audit.py` follows 1.1 (general kin words, "room at the table", "talking points" and "anyone" no longer flagged; invented ministry names and long staff replies flagged). It now finds about 840 candidates, down from about 2,800: the staff-line duplicates are gone. What is left is mostly the three pilot bills' ellipses (266), 89 Appeal lines and 84 "house" or "bench" lines in the older generic rows, and about 380 near-duplicates. |

## Voice audit candidates accepted (2026-12-08, Cameron)

| Item | What changed |
|---|---|
| Decision | Cameron accepted the candidates `tools/voice_audit.py` still lists after Guide 1.1: about 266 mid-line ellipses (BI01, BI08, BI24 pilots), 89 Appeal lines and about 84 "house" or "bench" lines in the older generic rows, and about 380 near-duplicates. Nothing is to be changed for them. Future audits report only hits beyond these. |

## Card sounds by strength (2026-12-09, Cameron)

| Item | What changed |
|---|---|
| Rule | A played card is sorted into low, mid or high by what it actually did in the room: support gained plus opposition lost (after affinity and bar rules; guard, gaffe and draw do not count). Zero is low. New pure rule `CardSoundTier`; `Audio.card_sound_name()` picks the entry. |
| Numbers | Two Balance rows (draft): `Card Sound: Low Max` 4 and `Card Sound: Mid Max` 9. Low is 0 to 4, mid 5 to 9, high 10 and up. |
| Sounds | `sounds.json` has `card_played_low`, `card_played_mid` and `card_played_high` (blank files, so silent). A tier with no file plays the plain `card_played`; a card the room ignores still plays `card_useless`. No sound files exist yet, so nothing is heard until Cameron names one. |
| Tests | `tests/test_card_sound_tier.gd` (9 tests). |

## Card sounds read numbered variants (2026-12-09, Cameron)

| Part | What changed |
|---|---|
| Names | The tier sounds are now `card_played_low_1`, `card_played_mid_1`, `card_played_high_1` (renamed from `..._low` and so on; they were blank, so nothing audible changed). The game reads each stem plus a number: `card_played_low_2`, `_3` and so on. |
| Adding sounds | A new variant is one new row in `data/sounds.json` with its file; no code change. Numbers run in order and may skip. A blank file is ignored. |
| Choice | One variant is picked at random, never the same twice running. A tier with no file at all falls back to the `card_played` stem (also numbered); a card the room ignores uses `card_useless` (also numbered). |
| Tests | `tests/test_card_sound_tier.gd` (15 tests): number order, blank skipped, a stem does not borrow another stem's numbers, no immediate repeat. |
| Checks | Merged at Cameron's instruction without the full gate; only this unit test file was run. |

## The first card sound files are wired (2026-12-09, Cameron)

Cameron's `Card_Sound_Low_1`, `_Mid_1` and `_High_1` (`.ogg` for the game, `.wav` as sources) sit in `assets/audio/effects/` and are now the `file` of `card_played_low_1`, `card_played_mid_1` and `card_played_high_1` in `data/sounds.json`. The tier test now starts every card sound blank, so it does not depend on which files ship.

## Videos in the Codex: the first clip, ね3's concert (2026-12-09, Cameron)

| Part | What changed |
|---|---|
| Files | `assets/video/<name>.ogv` (Ogg Theora with Vorbis sound, 540x960) and `<name>.png` (a poster frame). The first is `ne3_concert_1` (18 MB, from Cameron's 146 MB mp4). `tools/make_video.sh` makes both from an mp4; `assets/video/README.txt` says how. Names are `subject_slug_number`, lowercase ASCII. |
| Data | A new **Video** column on Library Documents (the file name without the extension). LD02 (ね3) names `ne3_concert_1`. The exporter refuses a name that is not lowercase ASCII or has no `.ogv`, and warns when the poster is missing. |
| Screen | A document with a video shows its poster on the scroll and a **Watch the video** button. It opens the clip full screen (9:16) with a Stop button and Close. The clip's sound is on the Music bus, and the background playlist pauses while it plays and resumes when the screen closes. The code is `scripts/ui/CodexVideo.gd`. |
| Words | Three new Text rows: `codex.watch`, `codex.stop`, `codex.video_close` (drafts for Cameron). |
| Tests | `tests/test_codex_video.gd`: every named video is lowercase ASCII, has a file and a poster, loads as a video stream, a missing one shows no button, and closing the screen stops the clip. |
| Not done | How to Play still has its own video box (16:9, `assets/howto/`); it was not changed. Playback on a real phone is untested (the M6 build). Originals stay outside the repo (GitHub's 100 MB limit). |

## The Yezo song compendium in the Codex; music pauses for the video (2026-12-09, Cameron)

| Part | What changed |
|---|---|
| Songs | 17 Library documents, LD145 to LD161, from Cameron's "Yezo Song Lyrics Compendium", all found from the start for now (Unlock `start`). The seven ね3 album songs sit in the ね3 category after the ね3 page (Order 2 to 8); the other ten (the debate-game vocal theme, the standalone single, the eight Sapporo Seasons songs) are in a new **Songs** category. A page gives the Japanese title with its reading, a kicker with the collection and track, the meaning, then the kanji, kana and English lyrics in that order. |
| Yezo | In the Japanese lyrics Yezo is written エゾ (two lines in LD147); English text keeps "Yezo". |
| Video | The ね3 concert moves from the ね3 page (LD02) to the Festival Sound page, LD152 (祭りの音, まつり の ね). |
| Music | The background music pauses in place when the video starts and carries on from the same spot when the video ends, is stopped, or the screen closes (it used to resume only on close). |
| Code | One new category name (`songs`) in the exporter and `LibraryController`, one Text row (`codex.category_songs`), and a test for the music pause. The Japanese font was re-cut for the new kanji. |
| Checks | Merged at Cameron's instruction without the full gate; only the unit tests for the Codex and the video were run. |


## 2026-12-13: Cameron's 12-12 and 12-13 uploads assessed; "arcade" becomes shōtengai; a plate behind the red gaffe counter (Cameron; branch `ccr-f53f8c6a-hvcfh4`)

| Part | What changed |
|---|---|
| Uploads | Two workbook uploads and about 200 pictures (Capitol, Capital Area and District people, accuser pictures). Area Characters grew from 128 to 250 rows, 120 of them placeholders (a Note and a picture, no Name); Visitors gained 22 ID-only rows (DI and CA); Accusers gained a Gender column and lost Status and Note. |
| Exporter | An Area Characters row with no Name is no longer an error: it is left out of `data/area_characters.json` until named, with a note in the report (like an unfinished Library Document). Visitors rows whose ID is not VI## were already skipped. |
| Wording | 72 cells across Visitor Questions, Opponent Cues, Player Cues, Transition Dialogue, Event Choices, Venue Lines, Library Documents, Claims and Places say "shōtengai" ("shopping street" for "shopping arcade"; "Wakkanai Central Shōtengai"). "An arcade" became "a shōtengai"; plurals use the same word. |
| Place tokens | A place name that opens with "The" ("The Sōya Hills") reads "the Sōya Hills" in the middle of a sentence, and keeps its capital at the start of a sentence (`PlaceTokens.fill`, with a test). |
| Gaffe counter | When one more gaffe would end the stage (the red zone), the counter also gets a slightly transparent dark plate. |

## 2026-12-13: Accuser genders and faces, area people as visitors (Cameron's popup answers; branch `ccr-f53f8c6a-hvcfh4`)

| Part | What changed |
|---|---|
| Accusers tab | The exporter reads the new **Gender** column (Male, Female or blank) and no longer reads Status and Note, which Cameron removed. A row is now in the pool when it has an Accuser, Title, Group and Tracked Org ID; before this change the empty Status column would have left no accuser drawable. |
| Pronouns | A claim may use `{they}`, `{their}`, `{them}`, `{themself}` and the capitalized `{They}`, `{Their}`, `{Them}`. They follow the accuser's Gender (he/his/him/himself, she/her/her/herself, else they/their/them/themself). The words are three Text rows, `accusation.pronouns_male`, `_female` and `_neutral`. The 65 claims need no change: none refers to the accuser by pronoun yet. |
| Rumor!/Scandal! card | The accuser's picture (`assets/characters/accusers/AC##.png`, folder and `AC` prefix added to `data/art.json`) tops the card. |
| Visitors tab | A row whose ID is a CA, CB, DI or VEN ID borrows its blank Visitor (EN), Visitor (JP), Romaji and Role from Area Characters; a name typed in Visitors wins. The picture already follows the ID prefix. A row still unnamed is left out of `visitors.json` until it is named (22 rows today). Such a visitor still needs rooms, questions and rewards. |
| Genderless rule | The genderless test covers events, notices and venue lines only, so it needed no exemption; the gender comes from the Accusers tab. |
| Checks | `tools/verify.sh --quick`, the accusation card click test, and a screenshot of the card. |

## 2026-12-13: No "Approved" check on the accusation pool (Cameron; branch `ccr-f53f8c6a-hvcfh4`)

The Claims tab's Status column is no longer read, so the pool runs like the other tabs: a claim is drawn when it has text (a claim row with no text is a warning, not drawn), an accuser when its row is complete. The check for "Approved" is gone from the exporter, the rules, `GameState` and the tests.

## 2026-12-13: Content expansion integrated: 119 area people, 22 area visitors, 176 questions, 280 venue lines (Cameron's uploads; branch `ccr-f53f8c6a-hvcfh4`)

The uploaded `Game_Workbook_2026-12-13_area-cues.xlsx` (the plain `Game_Workbook_2026-12-13.xlsx` is the same without the venue lines) was built on Cameron's 12-13 workbook. Its changes were compared cell by cell with that base and applied to the master workbook, so nothing made since (the shōtengai wording, the accuser pronoun Text rows, the CB71 placeholder row) was lost.

| Tab | Added | Notes |
|---|---|---|
| Area Characters | 119 unnamed rows filled (names, Japanese, romaji, titles, sites, days, months), 28 couples and families with both names, CB70 | 17 named people still have no picture and stay hidden until it arrives (CA49, CA66, CA85, CA87, CB43, CB45, CB47 to CB56, CB70). CB71 stays an empty placeholder. |
| Visitors | 22 rows (DI39 to CA91): Stage, Reward, Penalty, Location | Names come from Area Characters. 9 are Capitol and 13 District. |
| Visitor Questions | VQ1083 to VQ1258 (8 per new visitor) | Fixed to pass the content budget (below). |
| Venue Lines | VL945 to VL1224, 40 for each of VN01, 02, 03, 05, 06, 08 and 09 | 7 lines about unnamed people reworded to be genderless. |

**Changes made to the expansion so that it passes the gates** (all Claude drafts, for Cameron to revise): 79 choices that gained 2 or more standing without a cost now cost 1 hour (Commitment "Hours 1"); 25 questions had no strongly pleasing choice, so their best choice now moves 3; VQ1233's three one-point choices now move 2; "arcade" in four new lines became "shōtengai". Seven venue lines said "he", "her", "boy", "lady" or "grandmother" about unnamed people. Tests updated: the overheard-line test accepts a named Area Characters speaker, the visitor location counts are 49, 151 and 16, and a named person with no picture is hidden until it arrives (`DataDB`).

## 2026-12-13: Five tester reports (cues, sake, gaffe lessons, moved-card wording, Decision! picture)

Checked at the **quick tier** (Cameron's new rule, 2026-12-13): the unit tests of the areas touched and four click tests (`venue_test`, `scene_activation_test`, `optional_scene_test`, `shop_items_test`); the full gate was not run.

| What | Change |
|---|---|
| Cue over Details and Inventory | The cue band now steps aside while Details, Inventory or a card zoom is open (`BattleScreen`), and returns with its line. |
| Polygon error in the battle bar | A very thin share at either end of the Broadcast arc folded the band over itself ("triangulation failed", 22 to 27 times a report); the inner points now meet, and a share that still cannot be drawn is skipped (`SeatsMeter`). |
| Moved card wording | `travel.evening_arranged` now reads "The National Assembly staff pulled strings to get you back to {place} last evening, so you are here in time." |
| Bottle of District Sake (SH32) | Usable in a stage, 20,000円 (double), moved to the Personal tab. Drinking it gives one extra energy for three turns (`ENERGY_TURNS`), doubles every gaffe in that stage (`GAFFE_DOUBLE`) and has a 50% chance to start a Rumor! (`RUMOR`, the chance is the Grants number). The effect lasts the stage it is drunk in, not the whole level (a level-long effect would repeat the three energy turns every stage): Cameron to say if he wants it longer. New text row `item.rumor_started`. |
| Gaffe lessons at the Speech Coach | Two Venue Activities of the new Kind `learn` (VA21, VA22; Condition Value is the lesson). Lesson 1 (2 hours, 30,000円) lights a card red when playing it would reach the gaffe limit; lesson 2 (3 hours, 60,000円, needs lesson 1) also lights a card yellow when it would leave one gaffe before the limit. Each is learned once and kept. Costs are drafts. Rule: `BattleEngine.gaffe_warning`; tint: `CardView.set_gaffe_warning`; progress is derived from the saved activity counts. |
| Decision! speaker and picture | DS01 and DS02 use the Floor Debate chamber (`Scene Picture` ST02). On any Decision! card with a picture, the speaker now stands on the picture (as on other screens), at 640 px tall (480 for two), set by two new Balance rows. The other Capitol scenes (DS05, DS06, DS08, DS09) keep their pictures. |

**Not reproduced:** the tester's note that the three choice buttons reach x 1216 on a 1197-wide screen. On a 1080-wide test screen all three sit inside the card.

## 2026-12-14: BI53 Hokkaidō Uni Promotion Act imported (Cameron's package; branch `claude/clever-goodall-aagrc8`)

Checked at the **quick tier**: `python3 tools/export_data.py` says "No errors" and five bill test files pass (`test_bill_stages`, `test_bill_visitors`, `test_bill_content`, `test_bill_player_cues`, `test_bill_level_cue_balance`: 40 tests). Import script: `tools/workbook/archive/bi53_uni_import_2026-12-14.py` (safe to run twice).

| What | Change |
|---|---|
| New content | Bill BI53 with six party positions, Law Effects LW104 and LW105, Library document LD162, two Vote Influence Cues, stages ST342 to ST350 (Office Hours, two committees, Town Hall, Policy Study, Media Ambush, Lobbyist, Caucus, Floor Debate), level LV125, three intro cues and thoughts, 93 opponent cue rows, 72 player cue rows, 53 transition dialogue rows with their cast and backgrounds, seven stage questions and ten visitor questions. |
| Affinity | The package had no Affinity columns, so ST342 to ST350 each copy the column of the room they clone (ST07, ST16, ST13, ST05, ST21, ST19, ST20, ST03, ST02). A draft for Cameron to tune. |
| Attach List | 595 edits applied: the new stage ids were appended to existing opponent, cue and question rows. |
| Visitors narrowed (Cameron) | Only six visitors are attached to ST342: Gen Tsukamoto (VI02), Kiyoshi Murata (VI12), Tomoko Ide (VI13) from the District and Yui Sato (VI177), Rera Yamamaru (VI182), Ryota Kamiya (VI188) from the Capitol. A Capitol level draws Capitol-tagged visitors first and only fills up from the District when fewer than six are tagged there, so a six-person pool is what lets both offices appear. VI02 is also pinned to slot 1 in `level_visitor_overrides.json` (the file allows one pin per slot). The 68 other visitor attachments were left out. |
| Dormant questions | Visitor questions for VI01, VI19, VI47 and VI191 are in the workbook but those people are not in the room, so they never ask them. Cameron can swap them in. |
| Fixed in the package | LV125 was marked Needs Discovery = Yes, which nothing can unlock (the exporter refused it). Set to No, as in the sibling bill levels. |
| Fixed in the package, 2 | The seven Stage Questions (S2980 to S2986) named only ST350, so BI53 counted no bill questions and `test_bill_content` failed. They now carry Bill ID BI53 and no Stage ID, like every other bill's, so every room in LV125 can ask them. |
| Canon | Chinese boats may be named outright and opponents sometimes say "shadow fleet": recorded in `CANON_RULINGS.md` section 3. |

**Not checked:** the voice audit on the new lines, the six lines the package flagged as 65 to 70 percent similar, the click tests and a bot trial of LV125.

## 2026-12-14: Visitor questions can belong to a bill (Cameron; branch `claude/clever-goodall-aagrc8`)

Checked at **no checks** for the merge, as Cameron asked: `python3 tools/export_data.py` says "No errors", and the new `tests/test_visitor_question_bills.gd` (4 tests) passes. The older visitor tests were not rerun.

| What | Change |
|---|---|
| Problem | A visitor's questions were tied only to the visitor, so a question about the uni tax could be asked in any of the 37 Office Hours rooms that visitor attends. |
| New column | Visitor Questions has an optional **Bill ID** column. A question with one is asked only in that bill's level, and there it comes before the visitor's general questions. A blank cell keeps the old behavior. The exporter checks the bill exists. |
| Code | `DataDB.get_questions_for_visitor(visitor_id, bill_id = "")` returns general questions only unless a bill is given; `BattleSetup._question_for_visitor` passes the level's bill and prefers its own. |
| Content | VQ1259 to VQ1268 (BI53) now carry Bill ID BI53. |
| Guide | `design/CONTENT_GUIDE.md` (the Seasons note) explains the column. |

**Then, the same day (Cameron: "Yes"):** when a room has too few visitors of the player's office, the game now fills it with other-office visitors **at random** instead of lowest ID first (`BattleSetup.prefer_here`, all levels). LV125 therefore seats the four formerly dormant visitors too (VI01, VI19, VI47, VI191): ten eligible, three Capitol and seven District, six drawn into the pool and five seated each time. Quick tier: `test_offices_content`, `test_visitor_question_bills`, `test_bill_visitors` and `test_bill_stages` pass (24 tests); no click tests were run.

**Guide:** `design/CONTENT_GUIDE.md` gains a checklist for content packages (the last section), written from what the BI53 import needed fixed. Documentation only.

## 2026-12-14: BI54 Government Records Digitization Act imported (Cameron's package; branch `claude/clever-goodall-aagrc8`)

Checked at the **quick tier**: `python3 tools/export_data.py` says "No errors" and five test files pass (`test_bill_stages`, `test_bill_content`, `test_bill_visitors`, `test_visitor_question_bills`, `test_offices_content`: 36 tests). No click tests, bot trial or voice audit.

| What | Change |
|---|---|
| New content | Bill BI54 with six party positions (38 Yes, 45 No, 18 Abstain: deliberately short of 51), Law Effects LW106 and LW107, Library document LD163, two Vote Influence Cues, stages ST351 to ST359, level LV126, intro cues and thoughts, 95 opponent cue rows, 72 player cue rows, 53 transition rows with cast and backgrounds, seven bill questions and ten visitor questions (all with Bill ID BI54). Affinity columns for ST351 to ST359 copy their cloned rooms. Importer: `tools/workbook/import_bill_package.py`. |
| Visitors (Cameron) | Dropped VI20 and VI04 (the "Either" visitors), so eight are attached: VI49, VI180, VI185 and VI189 from the Capitol and VI58, VI83 and VI149 from the District, plus VI69 (Either). Five are local to a Capitol room, so the game adds a random District visitor to fill it. VQ for VI04 and VI20 stay in the workbook, scoped to BI54, and never show. |
| Package error fixed | The Attach List appended **ST342** (BI53's room) to the visitors instead of ST351; corrected so they join this level's room only. |
| Study session pool (Cameron) | ST355 had only two eligible people; it now lists the same 12 as the room it clones (ST187). BI53's study session (ST346) has the same two-person pool and was not changed. |
| Japanese name (Cameron) | ST351 is 政府記録電子化法案, romaji Seifu Kiroku Denshika Hōan (the other Office Hours rooms end in 陳情). |
| Canon | The Yezo Heritage Party can still vote against bills on the floor (`CANON_RULINGS.md` log). |
| Guide | `CONTENT_GUIDE.md` gains an Attach List format: Clone Rules, Pool Exceptions and Visitors tables instead of one row per edit. |

## 2026-12-14: BI55 Northern Hokkaido Joint Waste Service Act imported, and rooms built for the bill (Cameron; branch `claude/clever-goodall-aagrc8`, not merged)

| What | Detail |
|---|---|
| New | Bill BI55, level LV127 (District, one trip to the Capitol, discoverable through EV135 and EV136), stages ST360 to ST363, visitors, questions, cues, transitions, Library document. |
| Cameron's rulings | Whips do not take part in floor debates, only members of parliament. YHP written as Neutral on BI55 is approved. The Japanese names for ST360 to ST363 are approved. EV38 does not mention the bill yet. |
| Dropped | The two "Either" visitors VI11 and VI67 (so the other office fills the room). |
| Rooms built for the bill | Affinity columns copy the generic family rooms (ST04, ST21, ST02; ST342 for the walkabout, since ST267 has no column), not other bills' rooms. Study-session and floor-debate casts for BI53, BI54 and BI55 (ST346, ST350, ST355, ST359, ST362, ST363) are now twelve chosen members of parliament each; whips removed from ST350, ST359 and ST363 transitions. |
| Tools and guide | `import_bill_package.py` reads a Room Cast tab, `--skip-keys` and `--affinity-from`; `cast_tools.py`; the CONTENT_GUIDE checklist is rewritten (generic family rooms only, Room Cast table, MPs only in floor debates, "Either" counts as local, Decline text rows). |
| Fixes | EV136's Speaker Title "Mayor" matched no opponent, so it is blank. Two Decline Text rows added. `test_offices_content` tally 66 to 68 District events. |
| Not checked | Click tests, bot trial, voice audit, full gate. Quick tier only. |

## 2026-12-14: Tests no longer pin content counts (Cameron; branch `claude/clever-goodall-aagrc8`)

| Test | Was | Now |
|---|---|---|
| `test_staff_tasks` | exactly 64 tasks, 8 icon families, 32 organizations | at least 64 and 8; organizations equal the loaded count |
| `test_venue_choices` | exactly 11 seats, 10 meals, 6 party tables | at least 11 and 10; party tables equal the party count; meal cards equal the meal count |
| `test_protagonist_levels`, `test_offices_content` | exact level and event counts | at least / relationship checks (earlier today) |

Left as they were: `test_level_briefing` (a golden record of the 114 levels of 2026-11-19, a snapshot by design), synthetic-data tests, and structural facts (four seasons, six parties). Quick tier: the two files above pass.

## 2026-12-14: BI56 assessed (not integrated); canon names fixed in BI54 and BI55; guide rules 21 to 32 (Cameron; branch `claude/clever-goodall-aagrc8`)

| What | Detail |
|---|---|
| BI56 | The content team's Budō Education Act package was assessed, not imported. Its findings became rules 21 to 32 in `CONTENT_GUIDE.md` (level settings, room order, canon names, spelling, questions, baseline, background, attach list). |
| A miss of mine | The BI54 and BI55 imports were merged without `test_canon_names.gd`, leaving 25 cue cells with "Environment Ministry" and "Finance Committee". Corrected to "Ministry of the Environment" and "Committee on Finance" (14 opponent cue cells, 11 player cue cells). The guide now lists the checks every import must pass. |

Correction (2026-12-14, Cameron): BI56's Media Ambush-first order and its 53-Yes baseline (the bill passes on its own and the player blocks it) were Cameron's decisions, not defects, and BI56 is Tier 0. Guide rules 21, 22 and 29 now treat tier, room order and baseline direction as decisions stated in the brief; a new "Decisions, defects and questions" section and a brief table of level design decisions were added, and the template (v1.2) carries both.

## 2026-12-14: The importer derives the pool attaches (Cameron; branch `claude/clever-goodall-aagrc8`)

| What | Detail |
|---|---|
| Importer | `import_bill_package.py` derives the Opponent Cues, Player Cues and Stage Questions attach rows from the QA line's cloned family rooms (`attach_tools.py`), skipping rows scoped to a bill or bill part. On the BI56 package it produced the same 632 pool attaches (213, 216, 203) and identical cells as the team's 683-row Attach List, in under two minutes instead of fifteen. `wbx.WB.set_cells` edits many cells of one sheet in one pass. |
| Package | Sends only the visitors' attach rows; no Opponents rows (the Room Cast sets the casts). Guide rule 31 and the "Attach List" section are rewritten and template v1.2 matches. |
| Check tier | Quick: the derivation was compared with the manual import on a scratch copy (no workbook cell outside the 25 canon-name fixes differed), and `test_attach_tools.py` passes. Not run: click tests, the full gate. |

## Guidance documents refreshed: content, voice, floor debate (2026-12-14, Cameron; branch `claude/clever-goodall-aagrc8`)

| Part | Change |
|---|---|
| `CONTENT_GUIDE.md` | Status line; three new summary rules (13 to 15: bill rooms written for the bill, canon names and spelling checked, whips in transitions only); pointers from 4.2 and 4.4 to the package checklist; import tests in 10.2; six new pitfalls in 10.3 |
| `VOICE_AND_TONE_GUIDE.md` | Government names cite `CANON_RULINGS.md` section 6 (the old file name did not exist); checklist rows for canon names, spelling and whips; change-log row |
| `FLOOR_DEBATE_VOICE.md` | Change-log row for the whips ruling and the checks |
| Check tier | No checks (documents only), except the export check. |

## BI56 Budō Education Act imported (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

| Part | Change |
|---|---|
| Content | LV128 and ST364 to ST370, 220 Opponent Cues and 216 Player Cues rows, 26 transition rows, 10 visitor questions, Room Cast for six rooms, LD165; the importer derived the pool attaches |
| Claude's fixes | ST364 shows its transition (the three reporters, a staff line, background ST19); OP100 gets a second line in ST366 (TD3880 to TD3884, drafts for Cameron; script in `tools/workbook/archive/bi56_transition_fixes_2026-12-15.py`) |
| Cameron's edits kept | Room values that differ from the family, including Opponent Count 2 on ST364 and ST367; `test_bill_stages` no longer pins Opponent Count |
| Guide | `test_stage_transition` joins the import checks; the ambush-room recipe and the room-size rule are written down |
| Check tier | Quick. Passing: canon names, bill stages, bill content, bill visitors, visitor question bills, spoken terms, level briefing, non-combat tiers, custom bill transitions, offices content, protagonist levels, and the export check. `test_stage_transition` still fails on 10 checks that `main` already had (BI54 and BI55 rooms ST342, ST346, ST351, ST355, ST362, OP103, TD3791); none is BI56's. Not run: click tests, a bot trial, the full gate. |

## The ten `test_stage_transition` failures fixed (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

| Failure | Fix (drafts for Cameron; script `tools/workbook/archive/transition_failures_fix_2026-12-15.py`) |
|---|---|
| ST342 and ST351 had a transition line and background but did not show one (4 checks) | Show Transition set to Yes on both bill Office Hours rooms, as the rows intended. This is new behavior: a staff line plays before those two Office Hours rooms. |
| TD3791 spoke of reporters in an Office Hours room | "a few reporters" removed from the line |
| ST346, ST355, ST362 asked for two transition speakers but seated too few | OP29 seated in ST346; OP42 and OP12 seated in ST355 and ST362 (the Room Cast rebuild had dropped them) |
| OP103 had one line (2 checks) | A second line, TD3885, in ST345 |
| Check tier | Quick: `test_stage_transition` passes all 44 checks, plus the canon, bill, visitor, spoken-terms, briefing and tier tests; the export says "No errors". Not run: click tests, a bot trial, the full gate. |

## Plays If: a whip fight inside a bill level, and `law_passed` (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

| Part | Change |
|---|---|
| Stages tab | New column **Plays If** (blank = always). `lean_against_party`: the room plays only when the player's lean on the bill is opposite their party's line; a Neutral party or no lean skips it. The exporter checks the word and that the room is Combat. |
| Level runner | `LevelRunner.skip_unplayed` passes over rooms whose condition fails (outcome `skipped`: no rewards, penalties or hours); run when a lean is picked and after every room. |
| Whip fight | `GameState.level_whip` picks the party's whip by Party support; `BattleSetup` seats them and attaches the whip to the room; losing it locks the Floor Vote exactly as a whip scene does. |
| Briefing | A level with a conditional room says "Go in · up to ## hours" and the badge "hours at most" (3 new Text rows, drafts); the room is hidden with Reveal In Briefing No, its hours counted. |
| Decision scenes | Follow If **`law_passed`**: the follow-up comes only once the vote its earlier scene started has passed. Scenes fire once. |
| Tests | `tests/test_plays_if.gd` (14): the lean matrix, skip, last-stage skip, the lock after a loss, the level whip, the briefing, `law_passed`, and a whole real bill level. |
| Check tier | Quick. Passing: `test_plays_if`, level runner, runner snapshot, briefing (and wording, contrast), `level_briefing_test` click test, whip scenes, whip pick, vote whip, decision scenes, decision clash, stage rules columns, stage routing, bill stages, stage transition, canon names, spoken terms; the export says "No errors". Not run: the other click tests, a bot trial, the full gate. No level uses Plays If yet: the BI57 and BI58 rooms come with the content team's package. |

## A Law Effects column for the campaign fund (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron chose a new column (option B) so a law can pay or take from the campaign fund. **Law Effects** gets an optional **Campaign fund** column (a number in 円): a plus goes into the fund up to its limit, a minus comes out and never takes it below 0. **Funds** still means the player's own money and **XP** is Political Capital. The law's pop-up shows it as "Campaign fund +##円". New: `StatuteBook.campaign_fund_delta`, one test in `test_statute_book`. Quick checks: export "No errors", `test_statute_book`.

## Content expansion template v1.4 (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

The content team template gains rules 35 to 37 (the conditional whip room with Plays If, the `law_passed` follow-up, and the Law Effects money and points columns including Campaign fund), two pointers in the bills section and a version line. File: `design/CoP_Content_Expansion_Templates_2026-12-15_v1.4.docx`; v1.3 is kept until Cameron says to delete it.

Segments are not used in Law Effects (2026-12-15, Cameron): the Effects column keeps accepting SG entries, but nothing reads them. The guide and template rule 37 now tell content teams to use organizations instead. No code was changed.

## BI57 Unified Housing Minimums Act imported (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

The complete BI57 package (LV129, ST371 to ST377, the whip room with Plays If, 215 Opponent Cues, 180 Player Cues, 23 Stage Questions, 10 visitor questions, transitions, Decision! scene DS26 with event EV137, six overheard lines, two ticker rows) is in the workbook. Cameron's answers: the five package fixes are applied (DS26 Opens 19.03.04, EV137 choice A unlocks LV129, ST372 named "Special Committee: Unified Housing Minimums Act", ST375 seats the Party Caucus family's ten people), the package's own Affinity numbers are used, and Constituency support -5 is back on the Passed law row. No Akiya follow-up yet (see the proposal on linking bills and events). Open: the package has no bill-wide Player Cues (verb blank, no room), so `test_bill_player_cues` fails for BI57 as it does for BI56; DS26's dates are placeholders; the Library title's Japanese is blank. Check tier: quick (the bill, stage, level, decision, plays-if and statute tests pass; `test_bill_player_cues` is the known failure).

## Bill-wide Player Cues for BI56 and BI57 (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron asked Claude to write the missing bill-wide Player Cues from the guidance documents and his voice. 72 rows (PL6811 to PL6882, 360 lines): BI56 and BI57, six suits, Support and Oppose, three rows each, no room and no verb, so every combat room of the bill can fall back to them. All are drafts for Cameron. Written fresh (no mirrored skeletons), checked by script for banned words, length, exclamation marks, Appeal openings, ellipses, near-duplicates (none at 80% against 91,000 existing lines) and checked by `test_bill_player_cues`. One BI55 line of 21 words lost the word "right" so that test passes. Content guide rule 33 added. Check tier: quick (player cue, bill content, canon names, spoken-terms, stage tests pass). BI58 and later packages must start Player Cues at PL6883.

## After Law: a law's result starts or gates scenes, events and levels; Claims can name an accuser (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron chose Version C. New optional **After Law** column (`BI58 passed` / `BI58 failed`) on Decision Scenes, Events and Levels, read by `LawGate.gd` (pure). A Mandatory scene with After Law and no Opens or Follows comes Delay days after the law was decided, once (so a bill level's own Floor Vote can start a Scandal!); an event is offered, and a level listed, only once the law has that result. The statute book now notes the calendar day each law was decided (`enacted_day`; older saves read -1 and a scene comes at once). The Claims tab gets an optional **Accuser** column: a hand-made claim with an Accuser ID is always spoken by that person. The exporter checks the After Law words and the Accuser ID. Tests: `tests/test_law_gate.gd` (7), one more in `test_accusation_run.gd`. Content guide rules 34 and 35. Check tier: quick (full unit-test suite run; click tests and the text sweep not run).

## BI58 Repeal the 2009 Chopsticks Safety Regulations imported (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron approved importing the BI58 package with five fixes. Added: LV130 (ST378 to ST381, the last a whip room that plays only when the lean opposes the party), the opponent, player and question pools, transitions, venue lines, ticker rows TK197 and TK198, Law Effects, the Library page, EV139 and DS28 (the Labor Federation scandal, H07, accuser AC17). Fixes to the package: the vote-start scene DS27 and event EV138 are dropped (a bill level starts its own vote); DS28 now uses After Law `BI58 passed`; Claims H07 names AC17 in the new Accuser column; the ticker's passed/failed sit in the right column; EV139's speaker title is blank; the Floor Vote Bills Decision Scene cell is blank. The package's own Affinity numbers are used. Claude drafted the 36 bill-wide Player Cues (PL6883 to PL6918) from the Voice and Tone Guide, a draft for Cameron. `test_floor_debate_stages` now looks past a whip room to find the debate before the vote. Content team template v1.5 replaces rule 36 (After Law, Claims Accuser); v1.4 is kept. Tier: quick checks (the bill, cue, scene and law-gate tests); the full gate was not run, and 15 test files that already failed on `main` were not fixed.

## Test failures assessed: real errors fixed, count tests made into rules (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron asked which failing tests were real errors and which only pinned content counts, then said "go". **Real errors fixed:** OP06 (PC03's own row) no longer sits in ST344; EV135 and EV136 and the shared "cannot stop today" line no longer say "her/she" for an unnamed member; LV125, LV126 and LV129 XP bonuses are 45, 44 and 32 (10% of their rooms' XP; the importer had copied a flat 41); the 50 shared floor-debate questions now reach ST350 and ST359; eight own floor-debate questions (S3068 to S3075, drafts for Cameron) for ST350, ST359, ST363 and ST370; six Question Themes rows for the BI53 to BI58 themes (draft: organizations taken from each bill's Passed law effects, for Cameron to correct) so 88 stage questions name an organization to please. **Tests made into rules:** `test_level_bonus`, `test_offices_travel`, `test_staff_delegation`, `test_bar_drawing` and the question and line counts in `test_floor_debate_stages` no longer pin totals that every import changes. **Left for Cameron:** LV127 gating, the M47 backing's room list, light Office Hours choices (VQ1278 to VQ1288), and the length and loss rule for BI56 to BI58 floor debates. Tier: quick (the touched tests and the export).

## Test failures: Cameron's four decisions applied (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

LV127 stays gated on purpose (the gated-levels test names it as the one tier 0 exception). The five newer Caucus and Town Hall rooms (ST345, ST349, ST358, ST369, ST375) are on backing M47. The Office Hours size rule now allows a 1-point choice (minimum 1, still at most 7). The BI56 to BI58 floor debates (ST370, ST376, ST380) follow the 2026-12-07 rule: 2 hours and a loss lets the level go on. Found on the way: VQ1261 to VQ1288 (21 questions) have no choice worth +3 or more, which a second Office Hours rule asks for; left for Cameron. Tier: quick.

## Office Hours "best choice" rule lowered (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron: lower the rule, leave the package questions as written. The test now asks that every question has a choice that pays at least +1 (it asked +3). VQ1261 to VQ1288 are unchanged. Tier: quick.

## Remaining unit-test failures cleared (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

The full unit suite (3,267 tests) now passes. The last failure was `test_events`: EV139 (BI58's scandal scene) has one choice, so the test now treats a Mandatory scene that only sets off a hand-made Rumor! or Scandal! like the other one-choice notes. The click tests and text sweep were not run (tier: quick).

## BI59 Repeal the 1988 Vehicle Revised Safety Act imported (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron approved importing the package with fixes. Added: LV131 (Tier 0, Capitol; ST382 Press Conference, ST383 Policy Study Session, ST384 Floor Debate, ST385 whip room), the opponent, player and question pools, transitions, ticker TK199 and TK200, Law Effects LW116 and LW117 (BO26, BO25, BO30 +2; BO09 -10; BO27 -5 as applied, Cameron's pick), Library page LD168, EV140 and DS29 (the Labor Federation scandal, claim H08, accuser AC17, After Law `BI59 passed`). **Fixes to the package:** its Player Cue IDs (PL6811 to PL6954) and Stage Question IDs (S3068 to S3084) already existed in the game, so they became PL6919 to PL7062 and S3076 to S3092; ticker passed/failed moved to the right column; EV140's speaker title blanked; ST384 is 2 hours and a loss lets the level go on (the 2026-12-07 floor-debate rule); a draft Question Themes row (organizations from the Passed law effects). Claude drafted 36 bill-wide Player Cues (PL7063 to PL7098) for Cameron to rewrite. Open for Cameron: the party splits behind 52 Yes and whether Butsutou is present, the H08 wording, the title spelling and "pallet truck", XP 3 and the failed row, the LD168 Japanese title. Next free IDs: PL7099, S3093, OC9456, TD3963, TC555, TB121, LW118, LD169, EV141, DS30, TK201, ST386, BI60, LV132, H09. Tier: quick (export and the full unit suite, 3,267 passing).

## Member visits in workbook levels (2026-12-15, Cameron; branch `claude/clever-goodall-aagrc8`)

Until now only sponsored and drafted bills could send a member to convince, because the person and the questions were drawn when the bill's level was built. A regular level can now do it: it lists the Member Visit stage (ST260) and the one-on-one fight (ST261), names the people in two new optional Levels columns, **Visit Members** (Opponents IDs, one per ST260 in order) and **Visit Topic** (the phrase the questions are about), and the existing visit screen and fight run unchanged. Winning still wins one seat for that level's vote only.

| Piece | What changed |
|---|---|
| Rules | `MpVisit.build_named_visit` builds the visit for a fixed member (pure). |
| Run state | `GameState.level_visits` (saved) keeps each workbook visit; `level_visit()` builds it on first use; `current_visit()` falls back to it; a new level clears it. |
| Battle setup | `BattleSetup._visit_of` takes a sponsored bill's own visit, else the workbook one. |
| Exporter | `check_visit_members`: one person per ST260, a Visit Topic, a real opponent with a party. |
| Workbook | Headers `Visit Members` and `Visit Topic` added (cols BQ, BR); no level uses them yet. |
| Test | `tests/test_workbook_visit.gd` (5 tests). Checked: quick tier (it plus the visit tests). |

Not changed: no level was given a visit; which levels get one, and who, is Cameron's call.

## New area character names and 19 pictures (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron uploaded a new workbook and 19 area-character pictures straight to `main`. Merged with the member-visit work (the two new Levels headers were re-added to his workbook). Names filled for CA85, CA87, CB43, CB45, CB48, CB50, CB55, CB56 and VEN08; titles and notes for CA49, CA66, CB47, CB49, CB51 to CB54; new people DI84 to DI86. Pictures added: CA49, CA66, CA85, CA87, CB43, CB45, CB47 to CB56, DI84 to DI86; none replaced an existing file. Still without a picture: CB70. Checked: export "No errors", area, venue, font-coverage, genderless and visit tests (50 pass); full suite not run.

## BI60 Assistance Dogs Licenses imported, with a member visit of its own (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron's new workbook (the LD168 note fix) was merged first. The BI60 package (Approving a Regulation to Expand Eligibility for Assistance Dogs Licenses) is in: LV132 (Tier 0, starts in the District), ST386 to ST391, the opponent, player, question and transition content, LW118 and LW119, LD169, EV141, DS30 (After Law `BI60 failed`), TK201 and TK202. Cameron asked for a unique member visit after ST390.

| Piece | What |
|---|---|
| Package fixes | Player Cue IDs (PL6955 to PL7098) and Stage Question IDs (S3085 to S3104) collided with BI59's, so they became PL7099 to PL7242 and S3093 to S3112. Ticker `passed`/`failed` moved to the right column. ST391 is 2 hours and a loss lets the level go on. ST387's picture list copies the earlier walkabouts. ST387 seats five (it had six, but only five shopkeepers list it). The package's own Affinity numbers are used for ST388 to ST391. |
| The visit | ST392 "Member Visit: Assistance Dogs Licenses" and ST393 "Convince Your Colleague: Assistance Dogs Licenses" sit after ST390 and before the Floor Debate. LV132 names **OP12 Chi Zoku** (Frontier Party, 17 abstentions to win over; first drafted as OP40 Kenshin Sako, but Sako is a playable protagonist, so the exporter now refuses a protagonist as a visit member) and the Visit Topic "widen who may have a licensed assistance dog". |
| Visit content (drafts) | 9 Opponent Cue rows for OP12 in ST393 for BI60 (OC9593 to OC9601: Earnest, Emotional and Appeal, attack, gain and block), 7 transition lines for ST392 (TD3994 to TD4001: Zoku, two staff pairs) with cast TC565 and picture TB125, 36 bill-wide Player Cues (PL7243 to PL7278). |
| Code | A Combat room that follows a Visit-mode room is its one-on-one fight (`stage["member_fight"]`, set in `BattleSetup`), instead of only ST261; skipping a visit, the rapport start bonus and the seat won follow that flag. The exporter counts Visit-mode rooms. `test_bill_stages` knows member fights. |
| Tests | New `test_the_assistance_dogs_level_sends_its_own_member_after_the_study_session`; the bill, stage, cue, transition and visit tests pass. Tier: quick checks; the full gate was not run. |

## Protagonists as colleagues (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron chose option B: a protagonist's Opponents row (OP40 Sako, OP22 Yashi, OP06 Ran, OP35 Nishihara) can be named in a level only when that level's Protagonist column is set and leaves them out, so a player never meets themselves.

| Piece | What |
|---|---|
| Exporter | `check_protagonists_as_colleagues` refuses a protagonist named in Visit Members, in a room's cast (the Opponents Stage cell) or in a room's cue rows when the level is open to every protagonist or locked to that protagonist. Replaces the blunt "no protagonist as a visit member" guard. |
| Play | A transition no longer seats the protagonist being played (`StageTransition.without_character`). This was a small existing gap: OP06 sits in the generic ST02 transition cast, so a player of Arata Ran could have seen themselves speak. Transition casts are therefore not checked by the exporter. |
| Tests | Two new tests (the cast filter; no level names the protagonist who may play it). Quick checks only. |
| Guide | Rule for content teams: name a protagonist as a colleague only in a protagonist-locked level that leaves them out. |

## The other protagonists join the pools of locked levels (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

In a level whose Protagonist column locks it to a protagonist (today LV115 to LV122), the other protagonists' Opponents rows now join the draw for every battle room that already seats members of parliament. The player's own row is never drawn, open levels have no rivals, and a room that seats only reporters (a press room) stays reporters. No workbook change: the lock column is the switch, and a rival draws on the general cue pools like any other member.

| Piece | What |
|---|---|
| Code | `BattleSetup.eligible_opponents(stage_id, level_id)` takes the level; `rival_protagonists(level_id)` lists the others; the level-aware draw, pin check and single-opponent pick pass the level. Calls with no level behave as before. |
| Tests | `tests/test_rival_protagonists.gd` (4 tests); the opponent-draw, seating, question-asker, real-battle and bill-stage tests still pass (78). Quick checks only. |
| Open | A rival's lines come from the general pools by suit; nothing is written for protagonist-versus-protagonist yet. A room that is Own Party Only keeps only same-party rivals. |

## Member visits added to 18 earlier bill levels (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron approved the candidate list from the vote-split review (priority 1 and 2). Each level now has the generic Member Visit and Convince Your Colleague pair (ST260 then ST261, one hour each) directly before its Floor Debate, with a named member and a Visit Topic in the Levels tab. Only the Levels tab changed (no new stages, cues or Text rows); the fight uses the shared one-on-one cues. All members, topics and the chosen lean are **drafts for Cameron**.

| Group | Levels (member) |
|---|---|
| Priority 1, one seat or one whip decides | LV32 (OP25), LV38 (OP41), LV43 (OP76), LV44 (OP13), LV36 (OP89), LV39 (OP26), LV42 (OP81), LV127 (OP71), LV131 (OP101) |
| Priority 2, visit plus two or three whips | LV35 (OP54), LV40 (OP96), LV50 (OP55), LV52 (OP61), LV130 (OP16), LV128 (OP45), LV68 (OP53), LV47 (OP31), LV70 (OP17) |
| Not done (no room for two more rooms) | LV125, LV48, LV33, LV45, LV55 (each would have to drop a room first) |

| Rule | What it means for the member choice |
|---|---|
| A won-over seat comes from the member's party's larger bucket outside the player's pick (`FloorVoteEngine._apply_won_over`) | For a **Support** pick any member helps (a Nay or an abstainer becomes an Aye). For an **Oppose** pick the member's party needs more Ayes than abstainers, or the Aye count does not move; so the Oppose-side levels (LV131, LV130, LV128, LV68, LV47, LV70) name members of Frontier, Butsutou, Country Initiative or Keizaijiyuutou parties with a big Aye bloc. |
| Eighteen different members (Cameron's note, same day, regardless of art) | Nobody repeats. Each is in the same party as before (so the seat rules hold) and, where possible, sits on the committee that fits the bill (for example OP41 on Finance for the consumption tax, OP25 on Agriculture for farm prices). Most have no picture yet, so the placeholder shows. |

Also fixed: the BI60 import (2026-12-15) never got its **Question Themes** row, so its 12 bill questions (S3093 to S3104) named no organization to please and `test_questions` failed. The row is added (pleases BO21, BO27, BO22; annoys BO25, BO23, from the Passed law effects), a draft. Test added: `test_every_level_with_visit_members_builds_its_visit_and_fight`. Checked at the quick tier: export "No errors", `test_questions` and `test_workbook_visit` pass, and the wider bill, level, stage, cue, transition and opponent tests (1,090) passed except the question-theme failure now fixed. The full gate and click tests were not run, and no real run or screenshot of these visit screens was made.

## BI61 to BI68 imported: the protagonist flip set (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

Eight Tier 2 bill levels, two per protagonist, built so that whipping and member visits can turn a vote: the "success" bill passes once the Aye count reaches 47 (BI63: 46), the "fail" bill is defeated once it drops below 54. All content is **draft for Cameron**.

| Level | Bill | Protagonist | Split (Aye-Nay-Abstain) | Visit members |
|---|---|---|---|---|
| LV133 | BI61 Rishiri and Rebun Island Lifeline | PC01 Kenshin Sako | 47-45-9 | OP87; OP62 |
| LV134 | BI62 Sarobetsu Wetland Reclamation (gated, host BO10) | PC01 | 54-38-9 | OP75; OP01 |
| LV135 | BI63 Port Security and Foreign Vessel Inspection | PC02 Haru Yashi | 46-45-10 | OP72; OP95 |
| LV136 | BI64 Foreign Port Operator Lease (gated, host BO24) | PC02 | 54-40-7 | OP97; OP18 |
| LV137 | BI65 Corporate Farmland Ownership | PC03 Arata Ran | 47-45-9 | OP47; OP70 |
| LV138 | BI66 Port Operations Public Corporation (gated, host BO25) | PC03 | 54-39-8 | OP77; OP86 |
| LV139 | BI67 Oma and Mutsu Bay Harbor Safety Grants | PC04 Jyurou Nishihara | 47-45-9 | OP39; OP36 |
| LV140 | BI68 Towada Seasonal Agricultural Worker Visa (gated, host BO10) | PC04 | 54-39-8 | OP46; OP98 |

| Piece | What |
|---|---|
| Import | Package imported with `import_bill_package.py` on a renumbered copy (the package's IDs collided with BI60: stages +2, opponent cues +9, player cues +180, questions +8, transition dialogue +8, transition cast +1, backgrounds +1). Ticker `passed`/`failed` moved into the operator column; floor debates set to 2 hours and a loss does not end the level. |
| Member visits | Each level has two Visit/Convince pairs (ST260/ST261 twice) with two draft members and a Visit Topic. For the four "fail" bills the visited parties have more Ayes than abstainers, so an Oppose pick can still move the count. |
| Draft additions | Question Themes (8 rows); 288 bill-wide Player Cue rows (the package's stage lines plus 36 new lines per bill, 15 per suit and lean); 48 floor-debate transition rows (SF01, SF08, PLAYER per lean); 20 generic transition lines for ten members the package cast without lines (OP15, OP18, OP20, OP24, OP30, OP68, OP75, OP77, OP79, OP98). |
| Gating (a draft choice) | Tier 2 must gate half its bill levels (`test_gated_levels`): LV134, LV136, LV138, LV140 start hidden and are revealed by hosting BO10, BO24, BO25, BO10. Cameron may pick other levels or hosts. |

Flags for Cameron: BI67's name is spelled "Oma" in the package, the game uses "Ōma"; BI63 has zero margin (three whips plus two visits reach exactly 51); BI63 overlaps BI21 (port screening) and BI68 overlaps BI06 (skilled worker visa); PC02 to PC04 start below 30 Party support, so whipping needs them to have built it up first. Quick tier only; the full gate, click tests and a real run of these levels were not done.

## BI61 pilot: fresh bill-wide lines, room-line frames, and the air-link fix (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron answered the six knowledge questions for BI61 (places and routes, daily life, money, precedent, voices, care) and approved the pilot. All writing is a **draft for Cameron**.

| Piece | What |
|---|---|
| Fact fix | The only air link is Rishiri to Sapporo (Rebun's Wakkanai flights stopped in 2003). The bill description, Library document, ticker, LV133 visit topic and a player cue now say "ferry sailings between Wakkanai and the islands, and the air link from Rishiri to Sapporo". |
| Fresh bill-wide lines | The 36 Player Cue rows for BI61 (12 groups of 15 lines) were rewritten from the bill's own facts: Wakkanai, Oshidomari, Kafuka and Kutsugata, the crossing times, Samui Waves Transit, the clinic, school, kelp, urchin and inns, the 1980 and 2006 Acts, the Chishima Islands Caucus, the Taxpayers' Alliance and the Urban Neighborhood Alliance. Numbers are spelled out. Ainu fishing families and the real tragedies (Okushiri 1993, Toya Maru 1954) are not used. |
| Room-line frames | 45 room lines that used sentence frames repeated in six or more of BI61 to BI68 were rewritten to name the bill's places and people; the six near-duplicates and the " still " lines in BI61 are gone. |
| Checks | `tools/bill_voice_audit.py BI61 BI61` reports no near-duplicates and no banned words; the bill, cue, floor-debate, transition and wording tests are re-run (quick tier). |
| Next | BI62 to BI68 wait for Cameron's six answers per bill. |

## Content test runner, lore section 10 and a quiet risky test (2026-12-16, Cameron; branch `claude/clever-goodall-aagrc8`)

| Piece | What |
|---|---|
| `tools/content_tests.sh` | One command for workbook content work: exports the workbook, runs only the 100 content-related unit test files (about 3 minutes, 1,160 tests), prints only failures and totals, and logs to `.tools/content_tests.log`. It fingerprints the workbook, data and tests, so a repeat run with nothing changed skips at once. It never pipes through `tail` or a timeout, which is what cut earlier runs off. |
| Lore | `design/CANON_RULINGS.md` section 10: Rishiri, Rebun and Wakkanai routes, Samui Waves Transit G.K., the 1980 and 2006 ferry acts, the Chishima Islands Caucus, island economy and care notes (confirmed by Cameron), and a draft table of BI61 to BI68 with sponsors, places and open questions. The Ōma spelling is recorded. |
| Test | `test_no_level_names_the_protagonist_who_plays_it` now asserts that opponents load, so it no longer shows as "risky". |

## BI62 to BI68 fresh bill-wide lines (2026-12-16, Cameron)

Following the BI61 pilot, the 36 bill-wide Player Cue rows of each of BI62 to BI68 (180 lines per bill, 1,260 in all) were rewritten from each bill's own facts (places, firms, costs, voices) using the approved Canon Questions answers. Draft for Cameron. Room-line frames shared across bills (the "Word is ... could still be added" family) were left alone; five package lines with "today" or "someone" and four repeated lines were fixed. Checks (quick tier): export "No errors", `tools/content_tests.sh` 1,160 pass; not run: full gate, click tests.

## Canon rulings from the BI01 to BI52 review (2026-12-16, Cameron)

`design/CANON_RULINGS.md` now holds Cameron's new rulings (Ainu Community Council and Japan, the occupation-era budō and moral education bans, open items for BI51 and BI52 Law Effects and BI15's real university name). BI18's Five Point Independents is now Neutral (4-1-0 kept). Six "Tama Tsujikonou" cells in the Assets tab now read "Tama Tsujikono". Checks (quick tier): export "No errors"; `tools/content_tests.sh` 1,160 pass; full gate not run.

## BI15 university name and BI51/BI52 Law Effects drafts (2026-12-16, Cameron)

The real university name in six BI15 cue cells became "Yezo National University" (Cameron's choice). Draft Law Effects rows LW136 to LW139 added for the two CPTPP motions, for Cameron to correct. Checks (quick tier): export "No errors"; `tools/content_tests.sh` 1,160 pass; full gate not run.

## BI51/BI52 numbers approved and the BI62 to BI68 room-line pass (2026-12-16, Cameron)

LW136 to LW139 now carry Cameron's edits (Chamber of Commerce ±5, Agricultural Cooperatives ±10). In BI62 to BI68, 197 repeated room-line frames ("Friends, shall we tell...", "Whose side are you on...", "Word is that claim...", "Halfway, yes, if...") were reworded to fit each bill, and 12 "could still be added" lines became "Rumor has it ... may yet be added". About 40 harmless room lines with " still " remain. Checks (quick tier): export "No errors"; `tools/content_tests.sh` 1,160 pass; full gate and click tests not run.

## Guidance documents refreshed and superseded papers removed (2026-12-16, Cameron)

Cameron asked for all guidance brought up to date and old documents deleted ("superseded papers only", "all core guides").

| Area | What changed |
|---|---|
| Refreshed | `NEW_CHAT_STARTUP.md` (rewritten: current counts, document map, bill-import section, 20 pitfalls, open items), `CLAUDE.md` (snapshot counts, shorter verification notes, change-log index cut to the latest 20), `GAME_DESIGN.md` (counts, two save files, music, Floor Debate and vote reading, bill return rules, two offices, venues, Decision! scenes, campaign), `CONTENT_GUIDE.md` and `GAME_SYSTEMS.md` headers, `README.md` (gate times, working papers) |
| Deleted (23 files, all in git history) | Finished build plans and prompts in `design/proposals/` (P9, P10, P12 to P16, P20, P21, phased plan, Two Offices build plan, patron bills plan, content review plan, writing review plan, code simplification plan, roadmap), `BALANCE_AUDIT_2026-10-18.md`, `NEW_CHAT_PROMPT_2026-11-20.md`, `design/archive/` (three draft workbooks), and the two older Content Expansion Templates (v1.5 is kept) |
| Kept | Specs of live systems, rubrics, bench data, `economy/`, `reference/`, `brand/`, `prompts/`, the voice guide, canon rulings |
| Code touched | Two comments pointing at deleted plans (`tools/export_data.py`, `tools/content_lint.py`); no behavior change |
| Checks | Tier: no checks. `python3 tools/export_data.py` says "No errors". Not run: GUT, click tests, full gate. Some other code comments still name deleted plans; they are history notes only |

## Event chains guide: context, intent and questionnaire (2026-12-16, Cameron)

Cameron asked for an assessment of an outside events review and a questionnaire for writing event chains. Added `design/EVENT_CHAINS_GUIDE.md`: the recounted baseline (133 events, 446 choices, 29 scenes; only 2 events schedule a follow-up from their own choices), the intent, the one-follow-up cap, and a copyable questionnaire. The review's own workbook was not available in this session, so its pilots (EV142 to EV145) and its 25 written ideas were **not** imported. Tier: no checks, docs only.

## Three event chains imported: EV142 to EV148 (2026-12-16, Cameron)

Cameron approved fixing and improving the Event Chains draft and merging it. All rows are Claude's drafts for Cameron to rewrite.

| Chain | Rows | Mechanic |
|---|---|---|
| Slate (Candidate Selection Committee, Party Activists) | EV142 seed; EV143 and EV144 follow-ups after 72 hours, one per choice A or B | A follow-up scheduled by the choice; promises in the follow-ups |
| Door-knockers (Party Activists, Autumn) | EV145 seed, new EV148 "The Route Sheet Comes Back" after 120 hours | Hours or item promise, plus a follow-up; the staffer choice now costs 15,000 Funds |
| Hiba beams (Shrine Association) | EV146 (After Law `BI13 passed`, weight 10), EV147 follow-up after 96 hours | Law-gated seed, a promise to the Buddhist Temples Association |

**Fixes to the draft:** the promise columns were one cell off (Promise Kept held the penalty), stray Delegate Role values cleared, real IDs assigned, lead organizations named in the flavor of EV143 and EV144, "grandmother" changed to "neighbor" (the genderless rule). **Improvements:** EV143 C now gives Party Activists +1, EV148 added, EV145 C dearer, EV146 weight raised. Open for Cameron: real-world details (ishikari-nabe, nishin-zuke, hiba, barley tea), the follow-up payoffs, and whether Candidate Selection Committee standing should touch the selection score. Next free: EV149. Tier: quick (`tools/content_tests.sh`, 1,160 passing); not run: click tests, full gate.

## Event chain guidance extended: link map, lessons and the Coalition proposal (2026-12-17, Cameron)

Cameron asked for better guidance on linking chains to bills, staff treatment, rumors and decisions, and for a chain about the Aomori Coastal Town Coalition. `design/EVENT_CHAINS_GUIDE.md` now has the lessons from the first three chains, a link map of what each mechanic allows today (with limits), writing rules for linked chains, a section F in the questionnaire, and a worked proposal for the Coalition chain. **Not built:** the chain needs a new bill or level, an accuser, and a Follow If level-played condition (code), which are asked of Cameron first. Tier: no checks, docs only.

## Follow If `level_not_played`: a level deadline for Decision! scenes (2026-12-17, Cameron)

Cameron approved a small code change for the Aomori Coastal Town Coalition chain: a deadline scene that fires only if a sponsored level is still unplayed after its Delay (about 90 days for three months). Added the word to `DecisionScenes.gd` (`LEVEL_NOT_PLAYED`, `level_unlocked_by`, a branch in `due_day`), `GameState.challenge_outcomes()` (records `level_played`), the exporter check (the earlier scene must `unlock:`), a test file `tests/test_level_deadline_follow_if.gd` (4 tests), and the guides. Tier: quick (the new test plus `test_decision_scenes.gd` and `test_law_gate.gd`, 40 passing; export "No errors"). Not run: click tests, full gate.

## Event choices can lodge a claim, move the staff's Loyalty and hold wages (2026-12-17, Cameron)

Cameron asked for the code that fills the linkage gaps so the Aomori Coastal Town Coalition chain works as written. Added three optional Event Choices columns (**Accusation**, **Staff Loyalty**, **Wage Hold Weeks**; workbook headers AF to AH), the Needs word `office_staff_hired`, a pure rules file `EventLinks.gd`, `GameState._apply_event_links`, the saved counter `staff_wage_hold_weeks` (the week's staff settlement pays nobody while it is above 0), two Text rows (`event.link.staff_loyalty`, `event.link.wage_hold`), and exporter checks (the claim must be hand-made, Staff Loyalty -30 to +15, Wage Hold Weeks 1 to 4). Guides and the chain draft updated: EV150 gained a third way to sponsor (the staff draft it unpaid), and the Rumor! and Scandal! now come from the event choices. Tier: quick (`test_event_links.gd` 5 tests plus the staff, event, scene and campaign test files, 316 passing, 1 failing, see below). **Known failure, not from this change:** `test_event_leads` flags EV141 (BI60): its lead BO21 is not named in its own text. Not run: click tests, content tests, full gate.

## Staff Loyalty tied to events, laws and accusations; the deadline on the level (2026-12-17, Cameron)

Cameron: withholding pay is not a mechanic, it is flavor text for asking staff to work extra, and the Loyalty is the penalty; build the Loyalty change into scandals, events and the like; build the deadline. **Removed** (the morning's draft): Wage Hold Weeks (column, saved counter, week-end payroll branch, Text row). **Added:** Staff Loyalty column on Law Effects (workbook header M, `StatuteBook.staff_loyalty_delta`); a Rumor! or Scandal! that stands (or is half-answered) lowers every hired person's Loyalty (Balance rows `Rumor Penalty Staff Loyalty` 2 and `Scandal Penalty Staff Loyalty` 5, drafts for Cameron to tune), with the card saying so beforehand when someone is hired; `DecisionScenes.level_deadline` and `GameState.level_deadline_day`, shown on the level's row as "Move this bill by {date}" until it is played. Chain draft EV150 C reworded as extra work. Tier: quick (event-links, deadline, scene, law, staff, accusation and statute tests, 150+ passing; the accusation card click test passes). Not run: other click tests, content tests, full gate. Known failure, not from this change: `test_event_leads` on EV141.

## Staff Loyalty for one named person, a role or the person sent (2026-12-17, Cameron)

Cameron asked for the Loyalty change for one named person. Added the optional **Staff Loyalty Who** column (Event Choices header AH, Law Effects header N): a staff ID, a role name or `delegate`; blank keeps the old everyone-hired behavior. `EventLinks.loyalty_targets`, `GameState._staff_loyalty_change`, an exporter check (bad ID or role, `delegate` without a Delegate Role, a Who with no number) and a Text row `event.link.staff_loyalty_one`. Tier: quick (event-links, law, event, delegation and staff tests, 80 passing; the exporter check was run on fake rows). Not run: click tests, content tests, full gate.

## Coalition decisions and a new visitor, VI195 Umi Sorazami (2026-12-17, Cameron)

Cameron answered the Aomori Coastal Town Coalition questions: the chain is for **every protagonist**; declining the sponsor decision **counts as passing**; the BI69 package is written by his **content team**; the Coalition's representative is **Umi Sorazami (空座見海), Lobbyist, Aomori Coastal Town Coalition**. Added her to the Visitors tab as **VI195** (romaji Sorazami Umi, Location Either, placeholder standing BO07 +1-2 and BO18 +1, penalty BO07 -2, all drafts to tune) with a neutral Assets row (art not drawn). She has no Stage cell yet, so she is offered nowhere until the BI69 rooms exist, and her six questions arrive with that package. The chain draft's accuser AC65 now carries her name and title (the same person is also the debate opponent OP135). Docs updated: the package brief (decisions table and a handover note), `EVENT_CHAINS_GUIDE.md` section 7, `NEW_CHAT_STARTUP.md` open item 18, `CONTENT_GUIDE.md` (next free visitor VI196). Tier: quick (export "No errors"; 62 visitor, art, canon-name and codex tests passing). Not run: content tests, click tests, full gate. Still open: scene dates, the Coalition's Japanese name and towns.

## Guidance prompt for the BI69 package (2026-12-17, Cameron)

Cameron kept EV151 as provided and asked for a guidance prompt for the content team. Added `design/proposals/BI69_TEAM_PROMPT_2026-12-17.md`: the story, what already exists (VI195, the chain code and rows), what the team sends (bill, party positions, Law Effects, LV141 gated by DS32, debate stage ST434 and opponent OP135, visitors including VI195's rooms and six questions, cues), the decisions the team must state first, canon guards and the checks. No code or workbook change. Tier: no checks (documents only).

## BI69 package assessed (2026-12-17, Cameron)

Assessed the team's BI69 package on a scratch copy with the chain rows imported: export "No errors"; content tests 1,158 passing and 7 groups failing, all traced to package defects (clashing IDs, hand-cloned colleague rooms that should be Visit pairs, a floor debate missing two questions and Loss Ends Level No, a missing Question Themes row, transition lines) plus my own VI195 (one test pinned 16 Either visitors and crashed on a visitor with no rooms; fixed). Nothing imported. The write-up is `design/proposals/BI69_ASSESSMENT_2026-12-17.md`. Tier: quick. Not run: click tests, full gate.


## BI69 and the Aomori Coastal Town Coalition chain imported (2026-12-17, Cameron)

Cameron answered the assessment: drop ST440; leave Umi Sorazami's gender blank and give her the title "Lobbyist, Aomori Coastal Town Coalition"; approve the team's proposals (47 / 37 / 17 split, title, sections, Law Effects numbers); the Coalition is 青森県沿岸都市連合 and speaks for Hachinohe, Rokkasho, Yomogita, Sotogahama, Imabetsu and Ōmagoshi (recorded in `CANON_RULINGS.md` section 12). Claude applied the assessment's fixes to the package (renumbered clashing IDs; ST437 and ST441 became two ST260/ST261 Visit pairs with Visit Members OP70 and OP32; ST440 and its rows dropped; ST442 Loss Ends Level No and two floor-debate questions S3224 and S3225; a Question Themes row; OP135's and OP23's transition lines without a Bill ID) and imported it: LV141 (10 parts, Needs Discovery Yes, unlocked by DS32 and the Unlocks Level column on EV150 A and C), BI69, LW140 and LW141, LD178, ST434 to ST436, ST438, ST439 and ST442, OP135 and VI195's six questions plus nine bill questions. The chain rows came with it (EV149 to EV151, DS31 to DS33, H09, H10, AC65 with Group (JP)). Next free: BI70, LV142, LW142, LD179, OC10533, PL8791, S3226, TD4202, TC657, TB166, VQ1353, VI196, EV152, DS34, H11, AC66 (ST437, ST440 and ST441 stay unused). Tier: quick (export "No errors"; `tools/content_tests.sh` 1,165 passing). The package's voice hits (today, win, still, near-duplicates of opponent lines) are left for Cameron. Not run: click tests, a bot trial, the full gate, a playthrough.

## BI69 package finished: dates, transitions, voice, enough lines, EV150 C picks one person (2026-12-17, Cameron)

| Item | What changed |
|---|---|
| Scene dates | EV149 and DS31 open 19.02.01; DS31 closes 19.03.30 (DS32 and DS33 follow as before) |
| Transitions | ST442 now has its cast (OP132, OP133, OP134, TC657 to TC659); every cast speaker in ST436, ST438 and ST439 has at least two lines (TD4202 to TD4206); staff (SF01) has two more briefing lines in each of those rooms (TD4207 to TD4212) |
| Voice | 96 + 12 cue lines reworded; `bill_voice_audit.py BI69 BI69` shows 0 flags and 0 near-duplicates |
| No repeats | 16 neutral opponent bill-line rows (OC10533 to OC10548, 32 lines, no Stage ID, no side) cover every short pool; `cue_coverage.py --list` lists nothing for BI69; five Stage Questions (S3226 to S3230: three for the committee ST436, two more for the floor debate ST442); ticker rows TK219 (passed) and TK220 (failed) |
| EV150 choice C | Now a delegated choice: the player picks one hired Policy Research Assistant (2 hours); only that person's Loyalty drops (Staff Loyalty -4, Who `delegate`). It no longer needs a hired staff member to show, so the usual "nobody to send" text explains a locked button. No code was needed; `tests/test_event_links.gd` has a new test for the row |

Checks: quick tier. Export "No errors"; `tools/content_tests.sh`; GUT `test_event_links`. Not run: click tests, bot trial, full gate, a playthrough.

## EV141 names its lead organization (2026-12-17, Cameron)

EV141's flavor text now names the Care and Welfare Council, its lead (Cameron chose option A). A draft sentence for Cameron to rewrite. Fixes the `test_event_leads` failure. Quick tier: export "No errors", `test_event_leads` 4/4.

## Full-gate failures fixed (2026-12-17, Cameron)

The full gate ran 3,297 unit tests with 4 failing; click tests and text sweeps passed. Fixes (Cameron: "apply fixes"):

| Failure | Fix |
|---|---|
| XP bonus on LV133 to LV140 (67) and LV141 (41) off the 10% / 25% rule | Set to the rule: 56 for LV133 to LV140, 22 for LV141 |
| Visitor questions VQ1339 to VQ1352: a choice gained with no cost | The second small gain was dropped from those 13 choices so each nets +1 (draft for Cameron to rewrite) |
| "27 events ask for place types" | The test no longer types a count (the real count is 29) |
| M47 did not cover the new Town Hall ST438 | ST438 added to M47's rooms |

Also regenerated `design/economy/` (the gate's freshness check). Checks: quick tier for the fixes (six related GUT files, `content_tests.sh` 1,165 passing); the full gate is not rerun after the fixes.

## Voice and Tone Guide 1.2 draft from Cameron's own sample lines (2026-12-17, Cameron)

Cameron wrote eight sample lines (Earnest, Emotional, two Duplicitous, Data Driven, Divisive, Appeal, whip) and answered questions on voice. New section 2A in `design/VOICE_AND_TONE_GUIDE.md` records how he writes and what to avoid (invented anecdotes, aphorism closers, matched pairs, disconnected second sentences). Appeal ("Friends," on most lines, not all) and Data Driven (how data is presented) are resolved; about half the lines are questions; line length is uneven; staff and whip lines are toned down. Open: whether "!" stays Emotional-only, and the named members' habits. Docs only: `tools/voice_audit.py` and `tools/bill_voice_audit.py` still enforce the 1.1 rules, and no existing line was rewritten.

## Voice guide 1.2: Cameron's answers and a 20-line sample audit (2026-12-17, Cameron)

Cameron's answers: about half of the lines use his patterns (30% provision-first and argued from the bill, 10% concession-and-turn and formal wording, 10% direct address; the other 50% is ordinary speech); Emotional may use "!"; leaders use no template, follow their listed rhetoric and are firm and in control; the audit tools follow 1.2. The guide has a "How often" table and a "Party leaders and whips" section. `tools/voice_audit.py` no longer flags an Appeal line without "Friends,", and `tools/bill_voice_audit.py` no longer flags it or lines over 20 words (now about 30). A random sample of 20 existing lines with proposed rewrites is in `design/review/VOICE_SAMPLE_AUDIT_2026-12-17.md`. One of my own new BI69 transition lines (TD4203) said "tonight" and was reworded. No existing line was rewritten. Checks: export "No errors", BI69 voice audit 0 flags.

## Voice guide 1.2: section 2B for non-combat text (2026-12-17, Cameron)

New section 2B in `design/VOICE_AND_TONE_GUIDE.md` covers events and Decision! scenes (warmer and more human; flavor, choice and result read as one conversation; choice is the plain action and cost; result is what others do), visitors (own trade and worry, formal for lobbyists and officials; a reply must respond to the choice, not restate it, and give the visitor's reason) and accusers, claims, outlets and the ticker (by outlet or accuser manner; specific and checkable). Draft before and after examples are in the guide. Open: outlets have no Manner column (a schema change, so it needs Cameron's approval). Docs only; no content rewritten.

## Outlets get a Manner column (2026-12-17, Cameron)

Cameron approved a Manner column on the Outlets tab (column F, exported as `manner` in `outlets.json`; optional, nothing in the game reads it yet) and approved the visitor-reply and event-result examples in guide section 2B as models. The seven outlet manners are Claude's draft for Cameron to correct. Export "No errors".

## Tone review, first tranche: 144 visitor replies (2026-12-17, Cameron)

Cameron asked for a full content review and rewrite of text that is clearly out of voice. New read-only tool `tools/tone_triage.py` counts the markers the guide names. First tranche: 144 visitor replies in 140 questions (Visitor Questions, Response A to D) that only repeated the player's choice with a filler word ("Top three. Fine.", "Labels. Trust.") now answer it and give the visitor's reason, per guide section 2B. Reactions, effects and choices are unchanged. Also fixed a doubled "and and" in EV151's flavor. Events were sampled (22 flavors, 483 results) and are not clearly out of voice, so none were rewritten. Not yet done: 607 combat lines with an invented first-person anecdote ("I asked the Ministry ... and got silence", "I sat with ...", "Every family I met ..."), which the guide now bans; 66 begin "I asked the Ministry". Checks: export "No errors", `content_tests.sh` 1,165 passing, `test_office_hours_engine`, `test_events_genderless`, `test_spoken_no_game_terms`.

## Tone review, second tranche: 122 combat lines and the invented-past ruling (2026-12-17, Cameron)

Cameron ruled that a member's invented past within the working of the bill is acceptable as long as it creates no permanent lore flag, that "I asked my members to ... They came back ready ..." needs scrutiny, and that arguing from the bill is the right intent for most cases. Guide section 2B/2A now says so (and retires the "I asked my members" skeleton). Rewritten (Opponent Cues and Player Cues, all drafts for Cameron): the 28 "I asked my members" lines (BI05 to BI55, one per bill, each now a provision-first question), 22 "I sat with" lines, 21 generic "Every family I met raised ..." lines, 15 "In committee I asked for X. I'm still asking" lines, and about 36 "I asked the Ministry for a figure ... They said they'd consult" and "Has the member asked?" lines, whose repeated tails were varied. Lines of the form "I asked the Ministry about X myself, and section N says Y" were kept: they argue from the bill. `tools/tone_triage.py` combat count: 614 to 460; the rest are the kept "myself, and section N" lines and similar bill-rooted ones. Checks: export "No errors", `content_tests.sh` 1,165 passing, voice audit counts unchanged from before. Not run: the full gate, click tests.

## 2026-12-17: Tone review, third tranche: 88 law-conditioned ticker lines

The templated passed and failed ticker lines for BI01 to BI50 (TK44 to TK143, 88 rows) were rewritten in each outlet's manner, each with a fact from its own bill. Outlets and conditions are unchanged; draft for Cameron. Checks (quick tier): export "No errors", `tools/content_tests.sh` 1,165 passing. Not run: click tests, the full gate.

## 2026-12-17: Tone review, fourth tranche: venue lines, claims, accusers, library

Reviewed the 573 Claude-drafted venue lines, 69 claims, 65 accuser manners and 178 library documents. They are already concrete and in voice (claims name checkable records; accusers carry manner notes; library entries are reference text), so only one line changed: VL1042 lost "tonight". The 24 "someone" lines are scene narration, not spoken lines, and were left; Cameron may overrule. Checks (quick tier): export "No errors". Not run: content tests, click tests.

## 2026-12-17: Visitor reactions made genderless

Cameron's playtest: Kaede Okuda (drawn as a woman) was narrated "Pulls his bag higher". Cause: Visitors have no gender recorded, yet 530 reaction lines (Reaction Right, Wrong and A to D on 338 questions) were written with he, she, his and her by guess. They now read "their", "themself" or "theirs", with two lines reworded by hand. Third people inside a visitor's own question or choice (a neighbor, a carver) were left, since the visitor is speaking about them. New test `test_visitor_reactions_have_no_gendered_pronouns`. Agreed next step: add a Gender column to Visitors later (schema change, Cameron to confirm each person's gender). Checks (quick tier): export "No errors", `test_events_genderless` passing. Not run: the content tests, click tests.

## 2026-12-17: Gender column on Visitors and Area Characters (M / F / G)

Cameron: add the column, M male pronouns, F female, G group (neutral), and populate several examples. The Visitors and Area Characters tabs gained an optional **Gender** column (exporter checks M, F, G or blank; a CA/CB/DI/VEN visitor row borrows a blank Gender from Area Characters). The 528 reaction lines made neutral earlier now carry the slots `{they}`, `{their}`, `{them}`, `{themself}` (and capitalized forms), and `GameState.fill_visitor_pronouns` fills them when the reply is shown on the visitor screen, using the same Text rows as accusers (`accusation.pronouns_male`, `_female`, `_neutral`). Blank Gender reads they/their, so nothing changes for the many visitors not yet filled in. Two reaction lines about a stall were reworded ("beside {their} own").

Examples filled in (draft, Cameron to confirm): M: VI56 New Father, VI64 and VI70 (Spokesman roles), DI72, DI79, CA47, CB50; F: VI117 Kaede Okuda (drawn female), DI66, DI81, CA30, DI15; G: DI42, DI52, DI55, CA57, CA88, DI77, DI78, DI80 (couples and parent-child pairs). New tests in `test_events_genderless.gd` (slots fill correctly, only known slots appear, Gender values are valid). Checks (quick tier): export "No errors", `test_events_genderless`, `test_office_hours_engine`, `test_spoken_no_game_terms`, click tests `office_hours` and `visitor_large_text`; `content_tests.sh` 1,169 passing. Not run: the full gate.

## 2026-12-17: Tone review, fifth tranche: rest of the ticker, notices, seven visitor replies

- **Ticker:** reviewed the 120 lines outside the law-conditioned set. Removed time words (this evening, tomorrow morning, "the evening broadcast") from TK02, TK21, TK26 and TK38, and fixed TK195 and TK196 (a missing full stop, and "a sixty-year elder resident" became "a resident in their sixties"). Everything else is seasonal or festival color, or Cameron's own lines, and was left. Flag for Cameron: TK16, TK17, TK18, TK29 and TK42 are Japanese only, which the text rule says should sit beside English.
- **Office notices:** all 124 reviewed; varied and concrete, none changed.
- **Visitor replies:** a stricter check (reply echoes a few words of the choice and adds only "Good", "Yes" or "Thank you") found seven; each now gives the visitor's reason (VQ19 a, VQ36 d, VQ37 d, VQ59 a, VQ335 a, VQ538 a, VQ971 a).
- Checks (quick tier): export "No errors". Not run: content tests, click tests.

## 2026-12-18: Visitor replies merged into cohesive thoughts (tone review, sixth tranche)

Cameron asked for the clipped visitor replies (`Response A` to `D`) to become longer, cohesive thoughts. About 1,360 replies were rewritten as one or two flowing sentences that answer the choice and give the visitor's reason (voice guide rule 2B). Draft for Cameron. A check ran on every line (no he/she/his/her/him, someone/somebody, time words or machinery words; "Sapporo Stage" is a venue name and allowed). Checks (No checks tier plus quick): export "No errors"; `tools/content_tests.sh` 1,169 passing; `test_office_hours_engine`, `test_events_genderless`, `test_spoken_no_game_terms`. Not run: the full gate and click tests.

## 2026-12-18: Staff rewards can give items; a second middle fit for the Chief of Staff

Cameron's two decisions on the new staff upload.

- **"+N of SH##" staff rewards.** A staff rank's reward cell may now say `+1 of SH04` beside `+2 for BO07`. It is a one-time gift of that shop item: handed over when the rank is first reached (hire or upgrade), never taken back, and never repeated for the same person and rank in a run (`staff_item_gifts`, saved). The exporter checks the item exists; the Staff Profile shows "One-time gift: 1 of <item>" (Text row `staff.reward_item`).
- **Moderate Fit.** The Staff Assignments tab may have a second middle column, "Moderate Fit", for the fourth role. Strong, Fair and Poor are still required; a role a task leaves out already reads as fair in play, and "Moderate Fit" counts as fair too. The exporter and `test_staff_tasks` now accept the column (it is optional and not yet in the workbook: Cameron to add it and fill the Chief of Staff column).
- Checks (quick): export "No errors"; `test_staff_tasks` 49, `test_staff_profile` 8, `test_save_*`, `test_balance_keys`. Not run: the full gate. **Open:** `test_staff_items`, `test_staff_loyalty` and `test_staff_slots` (8 failures) pin the old staff prices and hours, which the new staff data changed; they pass on the old data.

## 2026-12-18: Staff tests brought in line with the new staff data

The new staff prices (hire 230,000 to 300,000円, explicit firing costs) broke tests that typed the old numbers. `test_staff_loyalty` now reads the hiring price, upgrade price, firing cost and wage percent from the data; `test_staff_items`, `test_staff_slots` and `test_closed_here` give the run enough Funds; `test_offices_content` counts 19 "Either" visitors (VI196, VI198). Full unit run: 3,297 passing; 3 failing tests remain, all real content gaps in the workbook, not test faults: SF22 to SF24 (Chief of Staff) have no Transition Cast rows or general lines, and VEN01's Name JP (the speech coach's kanji) is empty because the Area Characters tab has no Name JP column in the uploaded workbook.

## 2026-12-18: Chief of Staff lines, dish pictures, no blank Japanese, tests off typed numbers, performance findings

- **Chief of Staff transition lines (draft).** 42 lines for SF22, SF23 and SF24 (14 each) and their three Transition Cast rows: confident and brisk, saying the opponents come one after another, that everything resets after each one so there is a breath to regroup, and restating the room tips (what the room favors, answer a question in a style its organization respects, guard stays up between exchanges, read the opponent, mind gaffes). Written in-world: no level, stage, turn or energy words. `test_stage_transition` and `test_spoken_no_game_terms` pass.
- **Cafeteria dish pictures.** `assets/icons/dish_vc20.png` to `dish_vc29.png` now show on the matching meal card (`ArtLoader.dish_icon`, `VenueChoiceViews`); a dish without a picture shows none. New test in `test_venue_choices`.
- **No Japanese name, nothing shown.** A blank Japanese name used to print as "<null>". `UiKit.jp()` now returns "" and every screen that shows a Japanese name (stage names on the five room screens, venues, the speech coach, organizations, the codex, the library, banners) hides the line when it is empty. New `test_japanese_name_blank`; `test_speech_coach` reads the workbook.
- **Tests off typed numbers.** Prices, counts, dates and caps in `test_calendar_styles`, `test_economy_p17`, `test_election_cycle`, `test_hosted_event`, `test_segments`, `test_noncombat_tiers`, `test_pc_upkeep`, `test_inventory`, `test_overheard_lines` and the two visitor-group tests now read the workbook or check only that a value exists. The old-save petition count in `GameState` reads the SH13 step from the shop instead of a typed 100,000. Still to do (listed, not changed): the default 50 for a missing standing in eight places, the 100,000 Funds fallbacks, and tests that pin sizes of fixtures they build themselves (those are fine).
- **Performance and asset size.** Findings and options in `design/proposals/PERFORMANCE_AND_ASSET_SIZE_2026-12-18.md`. Nothing built.

## 2026-12-18 — Faster start: four big data files load in the background, and compressed art test

- `DataDB` now loads `questions`, `visitor_questions`, `opponent_cues` and `player_cues` on a background thread after the light data is ready, so the title screen no longer waits for them. Every accessor that reads them (`get_questions_for_visitor`, the cue getters, `get_bill_questions`, `get_stage_questions`) calls `ensure_heavy()` first and waits if the load is not done, so a room always sees complete data. `BootCheck` and `test_real_battle` call `ensure_heavy()` before reading `DataDB.errors`.
- New `tests/test_data_lazy_load.gd`. Full unit run: 3,307 passing, 0 failing. Not run: the full gate, click tests, or a real-device check.
- Background and dish pictures use compressed import (mode 2); on the dev branch only, not merged.


## 2026-12-18 — Full gate run: four failures fixed

- The full gate (`tools/verify.sh`) ran on the lazy-load build and found four failures, all fixed: (1) the compile check crashed because the new background data reader was still running when it reloaded scripts, so `DataDB` now joins its reader thread on exit and the compile check finishes the load first; (2) `tests/test_data_lazy_load.gd` did not parse (arrays have no keys) and is fixed; (3) the economy map files were stale and are regenerated; (4) the staff profile click test gave itself 400,000 Funds, too little at the new staff prices, so it now reads hiring, upgrade and firing costs from the workbook.
- Still reported, not failures: 59 short opponent line pools (`tools/cue_coverage.py --list`), and visitors VI195 to VI197 with no Visitor Questions.

## 2026-12-18 — Optimization pass: compact data, smaller music, scene warm-up

| Change | Result |
|---|---|
| `tools/export_data.py` writes any JSON file over 300 KB without indentation | `data/` 24.6 MB down to 19.9 MB; small files stay readable |
| Music re-encoded from about 155 kbps to 96 kbps Vorbis (same lengths) | `assets/audio/music` 47.8 MB down to 26.2 MB; the full-quality files are in git history |
| `SceneChange.warm(path)` starts a background read of a scene; the title screen warms the Office and the battle screen | The first move from the title to the Office finds its scene already loaded; skipped in test runs |
| Character art tried as compressed (BC7/ASTC) import | **Not kept.** At 35 dB the cutout edges of a portrait showed dotted noise, which breaks the "character art is the hero" rule. Characters stay lossless. |

Not done: shrinking picture sizes (changes Cameron's art files; needs his say-so), showing the title before the data finishes, and the Noto Sans JP subset (Cameron excluded the font).

Also: the member-visit rooms ST260 and ST261 draw their fighters from each level's Visit Members, so the "no eligible opponent" warnings for them are false alarms (recommendations sent to Cameron).

## 2026-12-18 — Member-visit fallback, VI197 art, and 18 drafted visitor questions

- **ST260 and ST261 (Cameron: "A and B").** A: the data check no longer warns about the member-visit pair when a level names Visit Members; it reports an unknown member as an error. B: a level that uses the pair but names no Visit Members now gets any seated member (an opponent who belongs to a party), kept for the run (`MpVisit.fallback_member`, `GameState.level_visit`); the data check flags it as a warning. Tests: `test_visit_stage_validation.gd`, `test_workbook_visit.gd`.
- **Art:** `assets/characters/visitors/VI198.png` renamed `VI197.png` (it is Fey Ishigani's picture).
- **Drafted visitor questions (for Cameron to rewrite):** VQ1353 to VQ1358 for VI195 Umi Sorazami (patient and exact, tide tables), VQ1359 to VQ1364 for VI196 Kanzu Otsunomi (formal and dutiful), VQ1365 to VQ1370 for VI197 Fey Ishigani (proud of tradition, aloof). Written only from the organization profiles and the Coalition ruling; the Nanbu Myōtangaki product is left unnamed because canon does not say what it is.
- **Open:** VI196 and VI197 have no Stage cell, so they never appear in a room.

## 2026-12-18 — Where VI196 and VI197 appear, six draft claims for AC66, and lines for four area characters

- **Visitors' Stage cells (Cameron):** VI196 Kanzu Otsunomi: ST435 (BI69) plus ST386 (BI60 Assistance Dogs, veterans among those who gain), ST404 (BI63 Port Security), ST424 (BI67 Harbor Safety Grants), ST109 (BI39 Shipbuilding and Defense Industry). VI197 Fey Ishigani: ST429 (BI68 Towada Seasonal Agricultural Worker Visa), ST414 (BI65 Corporate Farmland), ST114 (BI44 Farm Succession), ST399 (BI62 Sarobetsu Wetland), ST360 (BI55 Northern Hokkaido Joint Waste Service).
- **Claims R31 to R33 and S30 to S32 (Draft):** three Rumor! and three Scandal! for AC66 Chimi Suga's organization (BO10 tastes: rural, protect, humble), office conduct only. They are not drawn until Cameron sets them to Approved. (A claim may be pinned to an accuser only when it is Hand-made, so these are not pinned.)
- **Overheard lines VL1232 to VL1243 (drafts):** three each for CA92 (red-line protesters), DI88 (community-consensus protesters), CB72 (Peaches from Peace lobbyist) and DI87 (Chief of Staff, hands in pockets), heard anywhere in their zone.
- **Noticed, not changed:** the Visitors tab has a stray row 219 holding `AC66` (skipped by the exporter).
- Content tests: 1,175 passing.

## 2026-12-18 — Visitors tab accepts accuser and opponent IDs; Myōtangaki is persimmons

- A Visitors row may now carry an `AC##` ID (name, Japanese name, romaji, "Title, Group" and gender come from the Accusers tab) or an `OP##` ID (name, title and gender from the Opponents tab), as `CA/CB/DI/VEN` rows already borrowed from Area Characters. Blank cells you fill yourself win. This makes the stray `AC66` row work (Chimi Suga, Lobbyist, Peaches from Peace G.K.; it still needs a Stage cell). The exporter does the borrowing (`fold_area_visitors`); the game needed no change because pictures already follow the ID's prefix. Test: `test_visitor_borrowed_ids.gd`.
- Canon ruling 13 recorded: Myōtangaki is persimmons. VQ1365, VQ1366, VQ1369 and VQ1370 now say persimmons.

## 2026-12-18 — AC66 Chimi Suga placed in five rooms

- Visitors row AC66 Stage cell: ST213 (BI20 Yezo–EU Economic Partnership), ST113 (BI43 Yezo–China Trade Normalization), ST342 (BI53 Hokkaidō Uni Promotion), ST414 (BI65 Corporate Farmland Ownership), ST114 (BI44 Farm Succession), chosen from the Consumer Advocacy Network's tastes (rural, protect, local; dislikes open trade and foreign goods). Draft for Cameron.

## 2026-12-19 — Grammar pass on the six AC66 draft claims

- R32 no longer uses the `{group}` slot (a group name read badly there: "asking Peaches from Peace G.K. whether…"); it now reads "…keep asking whether {player} read the safety notices before voting." S31 says "a manufacturer" instead of "the maker". No other claim used `{group}`.

## 2026-12-19 — The accuser line is standardized (Cameron)

- Text row `accusation.accuser_full` now reads "{accuser}, {accuser_title}, {group}," (before: "{accuser}, {accuser_title} of the {group}"). No "the" before the group, and a closing comma, so every claim reads "Chimi Suga, Lobbyist, Peaches from Peace G.K., says …", matching the Role style in the Visitors tab. All 75 claims (and the six drafts) begin with the slot followed by a verb. Two tests that typed the old wording now read the Text row. Content tests: 1,177 passing.

## 2026-12-19 — Staff Roles tab: no role name typed in the code (Cameron)

- New workbook tab **Staff Roles** (`data/staff_roles.json`): one row per Staff role with **Moved Line** (what the primary staff member says when the player is moved), **Briefs Votes And Visits** (Y/N) and **Handles Blunders** (Y/N). The exporter requires a row for every role in the Staff tab, Y or N in the two columns, and at most one Y per column.
- The code no longer names a role: `DataDB.staff_role_for(job)` and `staff_role_moved_line(role)` replace the typed "Policy Research Assistant" and "Media Spokesperson" in the vote and visit briefings (`GameState.research_tier`, `take_vote_briefing`, `MpVisit.briefing_available`, the Visit screen), the Blunder! handler (`blunder_spokesperson`), and the moved-line speaker. `MpVisit.briefing_available` takes the briefing role as its third argument.
- The Chief of Staff now has a moved line (a draft for Cameron) and is set N for both jobs until he decides; set Y in the tab to give the Chief a job. The three old Text rows `travel.moved_line_*` are no longer asked for (listed in CLEANUP_CANDIDATES.md; nothing deleted).
- Tests: `test_staff_roles_tab.gd` (new); `test_mp_visit` reads the role from the tab. Unit tests for blunders, vote briefing, staff, inventory, gating and accusations pass; click tests `travel` and `visit` pass.

## 2026-12-19 — Chief of Staff fits and task wording copied from Cameron's workbook

- From the workbook Cameron attached (an older snapshot), every Staff Assignments task now names the **Chief of Staff** in a fit column. The new optional **Moderate Fit** column (column P) holds the fourth role; Strong, Fair and Poor were rewritten to place the Chief where his file did. Where the current order of the other three roles differed from his file (TK12, TK15, TK16, TK33), the current order was kept and the Chief inserted at his rank. The seven Time Off tasks (TK17, TK58 to TK63), which had no fits, took his file's fits.
- Task wording from his file: TK23, TK31, TK32, TK34, TK35, TK36 (title, and Context and Work Performed on TK23 and TK32).
- Tests no longer pin which task pays Funds to a researcher or which task is the lunch: `test_staff_pool_modifiers` and `test_staff_tasks` find them in the data and respect the daily Funds cap.
- Checks: quick tier (staff unit tests 199 passing, content tests 1,177 passing).

## 2026-12-19 — Quick-check fixes: costs on 16 visitor choices, six questions for AC66

- The full unit suite found two failures from the 12-18 visitor content. (1) The 16 best choices in VQ1353 to VQ1370 (VI195, VI196, VI197) gained support with no cost; each now also costs one point with a rival organization (BO23 for VI195 and VI196, BO16 for VI197), the way older questions do it. (2) AC66 had stages but no questions; six drafted questions VQ1371 to VQ1376 (the orchard growers; organization BO10) were added.
- Both are drafts for Cameron: the rival organizations, the wording and AC66's blank reward and penalty are his to set.
- Checks (quick tier): export no errors; content tests 1,177 passing; full unit suite 3,318 passing, 0 failing. Not run: click tests on the final state, full gate.

## 2026-12-19 — Lobbyist rooms that play on: one vote flips at 75% of the bar (ST434 in LV141)

- **New Stages column "Flip Vote At (% of bar)"** (optional, a number 1 to 100, Combat rooms only; the exporter checks it). A stage with a number is won at its threshold as usual but **does not end there**: it ends when the turns run out or the player taps the new **Finish the meeting** button. A gaffe-out still loses it, even above the threshold. If the bar then stands at or above that percentage of the bar's **maximum**, one vote flips to the player: a won-over seat (the kind a member visit gives) from the largest party outside the player's lean on the level's bill. Balance **Lobbyist Flip: Seats** (1, draft) sets how many.
- **Words:** the briefing line is Cameron's ("Impress the lobbyist enough and they will help convince a member to vote with you", Text `briefing.lobbyist_flip`); the button and three result lines (`outcome.vote_flipped`, `vote_not_flipped`, `vote_no_one_to_flip`) are drafts.
- **Code:** `LobbyistFlip.gd` (pure rules), `BattleState`/`BattleEngine` (`flip_pct`, `flip_threshold_met`, `flip_earned`, `finish_meeting()`), `GameState.finish_stage(..., flip_earned)`, `lobbyist_flip_party()`, `BattleScreen` (button), `OutcomePresenter` (result line), `LevelBriefing` and its view (`flips_vote`).
- **Content:** ST434 (Lobbyist Meeting: Aomori Coastal Town Coalition, Umi Sorazami OP135) is set to 75 and now sits in **LV141** in place of its second member visit (slots 7 and 8 are now ST434, then ST442 and BI69); Visit Members is OP70 only; the level's XP bonus is 26 (10% of its rooms, the P17 rule).
- Docs: `GAME_SYSTEMS.md`, `CONTENT_GUIDE.md`. Test: `test_lobbyist_flip.gd` (19).
- Checks (quick tier): export no errors, content tests 1,177, battle engine 188, outcome presenter, balance keys, level briefing, lobbyist flip 19, click tests battle_long_title and level_briefing passing. Not run: the full suite on the final state, the full gate, a play of ST434 on screen.

## 2026-12-19: Event promise texts rewritten as short scenes (draft)

All 32 "Promise Kept Text" cells in Event Choices now follow Cameron's five-part shape: restate the commitment, name who is involved (the organization or a local branch), reflect the tension in a fresh way, describe the player's actions, then the payoff. Hours and items match each choice's Commitment. Wording only; no mechanics changed. All lines are drafts for Cameron to rewrite. Checked at the No-checks tier (export says "No errors"; wording snapshot refreshed).

## 2026-12-19: Visitor "Fund…" choices rewritten as active steps, all 532 (draft)

All 532 visitor choices that began "Fund…", "Finance…" or "Subsidize…" now name something the player does: refer a proposal to the Committee on Finance, send a proposal to a city, town or prefectural budget office, help an organization apply for a grant (Hours 3), or offer ¥20,000–¥50,000 from office funds (Funds plus Hours 1). Referrals and proposals cost Hours 2. Effects and the correct-answer marks are unchanged. Choices that already had a cost kept it. The work ran in four tranches; checked at the Quick tier after each: content tests (1,177) and the Office Hours engine test pass. All lines are drafts for Cameron.

## 2026-12-20: Visitors rotate through their questions; replies match the new Fund choices (draft)

- **Question rotation.** A visitor who appears again is no longer asked at random. The run now remembers each visitor's asked question IDs (`GameState.visitor_questions_asked`, saved, cleared on a new run), and `QuestionRotation` (pure rules) picks only from the applicable questions not yet asked. When all of them have been asked, the visitor starts a new round. Applicable means the same filters as before: bill scope, then season. Questions asked in another bill's level stay on record. New test `tests/test_question_rotation.gd`.
- **Reply lines.** 17 visitor replies that still said "Fund it", "Funded", "A subsidy" or "Funding…" now fit the new action (referral, proposal, grant). The other replies already answered the outcome and were left alone. They are drafts for Cameron.
- Checked at the Quick tier: content tests, Office Hours engine, spoken-terms, question rotation and visitor selection tests. Not run: the full gate and click tests.

## 2026-12-20: Character art cropped to the figure; whip message reworded (draft)

- **Art.** 423 full-body character PNGs (169 opponents, 104 area characters, 69 visitors, 49 accusers, 22 protagonists, 9 staff, 1 campaign staff) had faint see-through pixels near their edges, so the game's trim step saw a full-size picture and scaled the figure down (report: opponent far smaller than the player on the stage transition). Each was cropped to its visible figure plus 2 pixels; nothing else was changed. Head shots were left alone (the round frame needs a square). Files shrank from 310 MB to 248 MB. `test_art_scheme`, `test_player_portrait`, `test_area_characters`, `test_character_codex` pass.
- **Whip.** `floor_vote.whip_none` now reads "There remain no party members for you to whip today." (Cameron's wording, grammar adjusted.) The line is shown whenever the whip limit is zero, including when Party support is too low, so it is not accurate in that case. Flagged for Cameron.

## 2026-12-20: Events can be once-only, dated and spaced apart (Cameron)

Three optional Events columns: **Is Repeatable** (`No` or a number of repeats), **Activation Duration** (`YY.MM.DD to YY.MM.DD`) and **Repeat Duration Gap** (weeks between showings). A blank Is Repeatable means once for a Random event (so a chance event no longer comes back after the player has done it) and unlimited for other triggers. The run keeps `event_fire_log` (count and last day per event; saved, cleared on a new run); an event shown before the log existed counts once. All 80 existing Random events were filled with `No` at Cameron's instruction; set a number to let one return. The exporter checks the three columns. Rules in `EventEngine`; test `tests/test_event_repeats.gd`. Quick tier: new test (7), event and save-related unit tests, content tests (1,182). Not run: the full gate and a play-through.

## 2026-12-20: Middle answers can mildly please or annoy by kin suit (Cameron)

Cameron asked for a way to cut the zero reactions without new content. Each suit now has a **Kin Suit** (new Suits column; pairs Earnest and Data Driven, Emotional and Appeal, Divisive and Duplicitous; the exporter checks each names the other back). A Middle grade whose kin suit is Strong on the same question is a **moderate strong**: it mildly pleases the organizations behind the question (new Standing Rules row `per_mild_please`, draft 2). If the kin suit is Weak it is a **moderate weak** and mildly annoys them (`per_mild_displease`, draft 1). Strong and Weak answers are unchanged, and the card's own numbers are unchanged. Of 20,280 question grades, 8,977 (44%) are Middle; 5,351 of those now count, so zero reactions fall to about 18%. The stage tally carries `mild_pleased` and `mild_displeased` (the preview, outcome net, per-stage cap, bands and bill-stance far-side reduction all include them). The two amounts and the three pairs are drafts for Cameron. Rules in `BattleEngine.kin_effect` and `BoosterStanding.net_for`; test `tests/test_kin_suits.gd` (8). Quick tier: that test, battle engine, standing, preview, outcome, questions, real battle, stance and suit-reading tests. Not run: the full gate or an on-screen look at the strip.

## 2026-12-20: Tester-report fixes: transitions, late Decision! scenes, name plate, buttons, press-conference end screen, weekend travel (Cameron)

From the 13 tester reports of 12-19. All Claude's changes are drafts for Cameron where they touch wording.

| Report | Fix |
|---|---|
| "No transition appears" (ST369) | A thought about a bill that was pinned to another stage hid all the general thoughts, so a stage with no speaker lost its whole transition. `StageTransition.player_thought` now keeps only thoughts that suit the stage, then prefers the bill ones. Up to 46 bill-level stages were exposed. Test added. |
| Decision! came a day late (DS13) | The Office looked for due Decision! scenes only when it was built. Hours spent on the Office screen (mailings, paperwork) could carry the calendar into the next day without a rebuild. The one-second watch now runs the same two checks when the day changes and nothing else is open. Not covered by a new test; the event click test passes. |
| "2 of 2 actions" vs "none available" | `campaign.office.actions_left` now reads "{used} of {limit} campaign actions used this week". |
| Name past its plate; plate over the cue layer | `VisitLayout`: the name shrinks (to 60% at most) until its longest word fits the plate, and the plate sits under the spoken-line layer. Test `test_visit_layout_name.gd`. |
| Inventory and Details buttons too tall | They no longer stretch to the height of the energy dots (centered at their own height). |
| Last reporter vanishes at the end of a press conference | The last asker stays on the end screen, in the defeated face when the conference is won. Test `test_press_conference_last_asker.gd`. |
| Weekend travel | Rules `travel_at_weekend` is now on (Cameron, 2026-12-20). A trip spends weekend hours like any hours (the longest, 7 h, fits the 8-hour weekend). The travel click test now expects an open slider at the weekend and a greyed one when too few hours are left. |

Quick tier: the new and related GUT tests, and click tests event, office_hours, visit, visitor_large_text, press, stage_transition, travel, inventory, trade, battle_long_title. Not run: the full gate, and an on-phone look at the name plate, buttons and press-conference end screen.

## 2026-12-20 — Topic levels: a level about a topic instead of a bill (pilot: the bear-sightings town hall)

Cameron's direction: move away from generic stages toward topic-specific ones, with a side pick so lines and opponents follow the player's side. Rulings: stay within existing organizations; no lasting vote after a topic level; the lean is required; generic lines stay as fallback pools; Office Hours-type levels stay; town halls become topic levels; old generic levels are kept in the workbook but hidden.

| Piece | What it does |
|---|---|
| **Topics tab** (`data/topics.json`) | One row per topic (TP01…): name, description, room, Stakeholders Override (`BOxx+; BOxx-`, existing organizations only), case for/against, who gains/pays. Read like a bill for the lean pick, stance sides and line scoping. |
| **Levels `Topic` and `Retired` columns** | A level with a Topic and no bill shows the lean screen ("Read the Topic"); stakes are the win drift only (`level_intro.stakes_topic`). `Retired = Yes` hides a level from the Office list and the shop's level choice but keeps the row. |
| **Opposing draw** | After the lean is picked, ordinary Combat rooms of a topic level redraw their opponents so each draw prefers people from the other side (Balance `Topic: Opposing Draw Percent`, draft 70). Least-faced still comes first. |
| **Lines** | Cues, questions and transition lines accept TP ids in the existing Bill ID columns. |
| **Pilot** | TP01 "A Regulated Bear Cull Near Towns" (no Ainu organizations: canon-sensitive), ST443 "Town Hall on Bear Sightings", LV142, 16 questions, 18 player and 18 opponent cues, 6 transition lines, 7 question themes. All of it is a draft for Cameron. LV83 and LV89 are untouched (fixtures and tests reference them). |

Quick tier: `test_topic_levels` (new, 7), `test_people_draw`, `test_bill_stance`, `test_stage_transition`, `test_gated_levels`, `test_balance_keys`, `test_questions`, `test_real_battle`; content tests. Not run: the full gate, a click test of the pilot, an on-phone look.

## 2026-12-20 — Topic series: a level of linked stages on one topic; side-pick figures; first two series

Cameron's direction: a topic is a **level of several stages** (a "discussion series"), with the player's full figure on the side pick (gaining for Support, attacking for Oppose), and the topic list reviewed before building.

| Piece | What it does |
|---|---|
| Side pick | On a topic level the player stands full size over each button (`gaining` over Support, `attacking` over Oppose); the neutral speaker picture steps aside. Bills still show the party leader's face. |
| `tools/topic_series.py` and `tools/topic_specs/` | One spec per series builds the Topics row, the stages (each copied from a base room: a Town Hall, Study Session, Committee, Press Conference, TV Debate, Media Ambush…), their questions, 18 player and 18 opponent topic-wide cues, the level, and optionally an event that opens it. Opponents come from the base room's own people (journalists in a press room, committee members in a hearing); a room of residents also takes the people of the topic's organizations. Protagonists' colleague entries are never used. Safe to run twice. |
| Series 1: Bear Population Management (LV142, TP01) | The pilot town hall grown to four stages: town hall, study session, environment committee hearing, press conference. |
| Series 2: Fallout from the Minister's Remark (LV143, TP06) | Opened by event EV152 (choices: condemn, back an open process, decline); media ambush, press conference, construction committee hearing, TV debate. Event-only level; both active choices unlock and start it. |

All wording is a draft for Cameron. Quick tier: `test_topic_levels`, `test_stage_transition`, `test_questions`, `test_events`, `test_gated_levels`, `test_balance_keys`; `tools/content_tests.sh` (1,193 passing). Not run: the full gate, an on-phone look. The other 49 topics are not built yet.

## 2026-12-20 — Review of the first two topic series: line changes, bear committees, affiliated guests

| Change | Detail |
|---|---|
| Lines | Cameron's eight rewordings applied: the bear count and patrol questions, the permit-authority question, the bear and permit "Divisive block" player lines, the permit "Earnest attack" and "Emotional gain" lines. |
| Bear committees | The study session and the hearing now draw Environment and Agriculture committee members only. |
| Guests | Affiliated guests are EXISTING opponents (up to two per organization the topic names) who also sit in every stage of the series; no new people are created (Cameron, 2026-12-20: the placeholder "Delegate A/B" rows first added were removed again). The builder (`tools/topic_series.py`) does this for every later series and accepts per-topic cue overrides. |

Quick tier: topic, transition and question GUT tests; `tools/content_tests.sh` (1,193 passing). Not run: the full gate.

## 2026-12-20: Topic series for all 52 approved topics (DRAFT)

| Part | What changed |
|---|---|
| Series | 50 new topic levels, LV144 to LV193 (topics 2 to 4 and 6 to 51 on Cameron's list; LV142 bears and LV143 the minister's remark were first). Each has one side pick, three or four linked stages, four questions per stage, 18 player and 18 opponent topic-wide cues, and a Topics row. Built by `tools/topic_series.py` from `tools/topic_specs/spec_batch1.py` to `spec_batch5.py`. |
| Rooms | Varied by topic from the base rooms (town hall, study session, lobbyist, press, hearings, floor debate, TV debate, media ambush). |
| Organizations | Backers and opponents are existing organizations only. |
| Canon touch points | Topic 43 (northern island ferry) and 48 (Rokkasho fuel): built normally at Cameron's say-so; flagged for his review. |
| Not done | The generic levels are NOT retired yet (needs fixtures and tests for LV83 and LV89 fixed first, then Cameron's go). All wording is draft for Cameron to rewrite. |

Quick tier after each batch: topic, transition, question, gated-level and spoken-words GUT tests; `tools/content_tests.sh` (1,193 passing). Not run: the full gate, click-through of the new series, an on-phone look.

## 2026-12-20: Generic levels retired; tests and data fixed (DRAFT)

| Part | What changed |
|---|---|
| Retired | 41 generic levels now have Retired = Yes (LV11 to LV30, LV61, LV62, LV85, LV88 to LV91, LV98 to LV101, LV115 to LV124): the topic series replace them. Rows stay in the workbook; the Office list and shop never offer them. Office Hours, festivals, tours, clinics, candidate selection, the crisis levels (LV83, LV84) and LV01 to LV10 stay live. |
| Offices | Topic levels now sit at the office their room implies (town hall District, study and lobbyist Either, hearing, press, floor and TV Capitol), so most live levels are not all District. |
| XP bonus | The 10% / 25% bonus was set on 34 topic levels, as the rule requires. |
| Backing M47 | Now covers every Town Hall and Caucus stage, including the 45 new ones. |
| Question themes | 76 topic questions moved off themes that please the Activists (Compromise, Motive, Money, Limits and others), so their taste stays Divisive and Duplicitous. |
| Weekend test | The "no travel at the weekend" test now switches the house rule off first, since weekend travel is on. |

Checks: the whole GUT suite (3,371 tests) and the five click tests that touch levels; content tests. Not run: `tools/verify.sh` (the full gate).

## 2026-12-20: The press-flash test error fixed at its source

`test_press_flash` failed only in a full run with "Error calling deferred method 'fit': Cannot convert argument 1 from Object to Object". It was not the press flash: an earlier test closed a battle screen while `OpponentPresenter` still had a deferred `LineFit.fit(label, ...)` queued, and the engine refuses a deferred call whose label has been freed whenever the parameter is typed (Label or Object), so the function's own freed-label guard never ran. The error landed on whichever test was running next. `LineFit.fit` now takes an untyped first parameter and checks it itself. This could also have shown in play when a screen closed quickly. Whole suite: 3,370 passing, 0 failing (the one risky test, the blunder handler, is long-standing and asserts nothing).

## 2026-12-20: Topic cues checked against the Stance column; opponents' sides fixed for topics

| Part | Finding |
|---|---|
| Player cues | **Honor the side.** A topic cue row (TPxx in the Bill ID column) with Stance Support or Oppose is heard only by a player on that side; a blank Stance is heard by both; a side line comes before the shared line. New test `tests/test_topic_cue_stance.gd`. |
| The cause of "oppose sounds like support" | The 18 player cues per topic I built carry **no Stance**, so both sides hear the same lines. It is content, not code. |
| Opponent cues | **Was broken, now fixed.** `OpponentCues` looked a topic up among the Floor Vote bills, found nothing, and so gave every opponent only neutral lines; For and Against lines were never heard in a topic. It now reads the topic row, so an opponent's side follows their organization (a backer's person argues For, an opposing organization's person Against, each toward a player on the other side). |

Checks: the new test (4), opponent cue, member stance, bill stance, topic level and real-battle tests. Not run: the full suite, `tools/content_tests.sh`.

## 2026-12-20: Content team's topic cue pass imported (DRAFT)

| Part | What changed |
|---|---|
| Player cues | All 52 topics: 954 existing rows became the Support rows (Stance set) and 954 Oppose rows were added (PL9745 on). |
| Opponent cues | 954 rows rewritten with a Side on each line (Cue 1-2 For, 3-4 Against, 5 Ally). |
| Questions | 12 added (S11503 to S11514); 7 bear questions moved off the crowded first stage. |
| Wording | S3311 and S3590 made neutral ("my child"), at Cameron's say-so. |

Checks: export "No errors"; topic cue stance, topic level, question, spoken-words, opponent cue and genderless tests; `tools/content_tests.sh` (1,197 passing). Not run: the full gate. Next: a second pass on Appeal, Duplicitous and Divisive lines.

## 2026-12-20: Appeal, Duplicitous and Divisive second pass, pilot on three topics (DRAFT)

TP14 (sake), TP26 (permits) and TP37 (health devices): Appeal lines no longer all open "Friends," and end in a question; Duplicitous lines use varied shapes and keep every claim exactly as written (Cameron: do not touch the invented claims); Divisive lines attack the other side's motives (their next election, lobbyists, donors). Ally lines (Cue 5) unchanged. 108 player and 108 opponent lines. The other 49 topics are not yet done. Checks: export "No errors"; `tools/content_tests.sh` 1,197 passing.

## 2026-12-20: Appeal, Duplicitous and Divisive second pass for the other 49 topics (DRAFT)

Done by rule, not by hand, so the claims stay exactly as written (Cameron: do not touch the invented claims): 876 player rows and 427 opponent rows (4,336 lines; Ally lines and TP01's stage-specific rows untouched).

| Suit | What the rule does |
|---|---|
| Appeal | "Friends," is dropped or swapped for Neighbors, Colleagues or nothing; a stock closing question of four words or fewer is cut from the first and third lines. |
| Duplicitous | "I hear", "I'm told", "I'd never say", "I couldn't possibly say" and their kin are replaced by rotating openers (Word is, One hears, Rumor has it, Apparently, So I gather, It is not my place to say, Far be it from me to say). The claim in each line is unchanged. |
| Divisive | The last Against/attack line of each row is replaced from three shared pools of 30 lines (attack, gain, block) that attack the other side's motives and name no organization, so they repeat across topics (Cameron OK'd reuse). |

Checks: export "No errors"; `tools/content_tests.sh` 1,197 passing. Not run: the full gate; a read of every line in play.

## 2026-12-20 — Search boxes on the Market, level list, Characters and Library documents

- A search box with a Clear button now sits at the top of the Market (Personal and Office tabs), the Office level list, the Characters list and the Library's document list. It narrows what each list already shows (tabs and chips keep working); every typed word must be found, ignoring capitals and accents ("ono" finds "Ōno"). Headings and cards with nothing left are hidden, and "Nothing matches" appears when no row is left.
- The Characters search looks only at what the player can already see: a person not met yet is found by the unmet label, never by name.
- New: `ListFilter` (pure matcher, `scripts/rules/`), `ListSearch` (the box, `scripts/ui/`), three Text rows (`search.hint`, `search.clear`, `search.none`), `tests/test_list_search.gd` and the click test `list_search_test`.
- Checked: quick tier (the new unit test, the new click test, market click tests, text and purity tests). Not checked: full gate, a look on a phone, the Library list by click (it uses the same helper).

## 2026-12-20 — Music track list and sound icons

- Administration, Sound: a new "Music tracks" row opens a list of every background track, grouped by the code at the front of its file name (Y, MH, ...). Each row shows the ID (Y01), the name ("The Northern Chamber", both cut from the file name) and an On/Off switch; each group card has its icon and a "Turn all off/on" button. The music skips tracks that are off; with all off it is silent and the screen says so. A track playing when it is switched off moves on at once.
- What is switched off is kept with the other device settings (volumes, text size), not in the save file. A new group needs only its files in `sounds.json`'s playlist (and, for a picture, `assets/icons/music_<code>.png`; without one it uses the plain music icon).
- The Music, Effects and Interface sliders now carry their icons (`audio_music`, `audio_effects`, `audio_ui`); the 16 icons import at 128 px.
- New: `MusicTracks` (rules), `MusicTracksPanel`, `Layout.music_off`, `Audio.refresh_playlist`, 9 Text rows, `tests/test_music_tracks.gd`, click test `music_tracks_test`; `tools/office_screen_shots.gd` gets a `music` screen.
- Checked: quick tier. Not checked: full gate, a look on a phone, hearing a switched-off track skipped (the rule is unit-tested).

## 2026-12-20 — End-of-week card and staff Day report re-laid out

- **End of Week card:** the bill (dues, wages, total, funds after) first; then a block of its own with a bright outline and the tag "Needs your decision" holding what is still open (the party whip's directive progress, then, only when they apply, the shortfall and its penalties, withdrawn backings and the missed-wage warning); the two choices stay at the foot. The block turns red when Funds are short.
- **Staff Day report** moved onto the shared Office frame (its Back button was nearly invisible on the old plain screen). Order: "Needs your attention" (tasks left undone and what each cost, with a pointer to the cure; only when something was), "What changed" (each number before and after, with the tasks that moved it), "What each person did". Each fact is said once (the left-undone line used to appear twice).
- GameState's day report now keeps the numbers before and after the day (`before_meta`, `after_meta`, `before_xp`, `after_xp`).
- New: `DecisionBlock`, `StaffDayReportView`, 7 Text rows, `tests/test_staff_day_report_view.gd`; `tools/office_screen_shots.gd` gets `weekend` and `dayreport` screens. Before and after pictures in `design/review/end_screens_2026-12-20/`.
- Checked: quick tier (new unit test, staff view and task tests, week and directive-card click tests). Not checked: full gate, a phone, the other day-over report in the Office after a level (`_dues_report_rows`, still the old rows).

## 2026-12-20 — The new-week report on the Office frame

- The report shown after "Pay Party Dues and Go Home" now follows the same order as the other end-of-period screens: "Needs your attention" first (dues still owed, the penalty and withdrawn backings, unpaid, demoted or departing staff), then "The whip's directive" result, then "What changed this week" (dues paid, awareness, campaign lines), then the staff's last day. "Start the Week" stays at the foot.
- New: `NewWeekReportView`, two Text rows (`newweek.directive_heading`, `newweek.changed_heading`); `StaffDayReportView.rows` is now public; `tools/office_screen_shots.gd` gets a `newweek` screen. Picture: `design/review/end_screens_2026-12-20/new_week_new.png`.
- Checked: quick tier (week and directive-card click tests). Not checked: full gate, a phone, a week with a staff member quitting.

## 2026-12-20 — Name recognition on the new-week report: blocks by amount, with icons

- The new-week report no longer lists every organization by name for name recognition's standing moves. One block per amount (for example -10, then -5), headed "Name recognition: standing with these organizations changes by -5.", holds the organizations' icons in a wrapping row; the name is on each icon's tooltip. An organization hit by two effects of the same amount shows once.
- `GameState.go_home` now also returns `awareness_standing` (amount, organization ids, the original line) alongside the old text lines, which other code and tests still read. One new Text row (`newweek.standing_block`).
- Icon sizes were too large on three screens (the mockup-pixel scale is about 2.8x): the new-week icons, the Music tracks group icons and the sound-slider icons are now about 80 px.
- Checked: quick tier (awareness, upkeep, Day report and text tests; week, directive-card, music-tracks and sound-settings click tests). Not checked: full gate, a phone. The tooltip shows on a mouse hover only; there is no touch equivalent yet.

## 2026-12-20 — Visitor VI198 Daichi Moribe added

- New Visitors row VI198, Daichi Moribe (from opponent OP103), role "Neighborhood Association Member" (his organization is BO06), male, location Either. Japanese name, romaji, stages, reward, penalty and visitor questions are blank: without a Stage cell he never appears (the exporter says so as a warning). Drafts and canon are Cameron's to fill.
- Checked: no-checks tier (export "No errors") plus the visitor unit tests.

## Visitor VI198 Daichi Moribe: stages, reward and six drafted questions (2026-12-21)

VI198 is the same man as opponent OP103, shown in different art (crouching and stressed; art not made yet). He now appears in five visit stages (ST360, ST371, ST119, ST181, ST267), rewards `BO06 +2-4` and penalizes `BO06 -4`. Six draft questions VQ1377 to VQ1382 (lane trash, dues and the festival, snow, association merger, flooding drain, tall block of flats): the best answer is A with `BO06 +3` and a small rival move. All wording is a draft for Cameron; Japanese name and romaji left blank until he supplies them. Checks: export "No errors"; quick visitor and question tests pass.

## BI70 An Act to Enhance Nikkei Ties and the Nikkei work-permit chain imported (2026-12-21)

Imported from the content team's package with `tools/workbook/import_bill_package.py` after Cameron's decisions: **49 Yes** baseline (Frontier Party 4 / 13 / 10), DS35 a **56-day** timer after the summit scene, the two colleagues **OP52 Koyki Kurasno** and **OP39 Kaya Ukor** (LV196's Visit Members), ST613 named 党議拘束 / Tōgi Kōsoku, and EV153's Starts Level dropped (DS34's Activates starts LV194). The team confirmed by message that the blank Bill ID and Stance on all 72 Player Cue rows were their builder's mistake: PL10800 to PL10835 are TP53 and PL10836 to PL10871 are BI70, the first 18 of each block Support and the next 18 Oppose.

What arrived: TP53 and BI70, LV194 (event only: media ambush, emergency caucus), LV195 (topic level), LV196 (ten parts), ST603 to ST613, EV153 and EV154, DS34 and DS35, LW142 and LW143, LD179, TK221 and TK222, and the cue, question and transition rows.

What Claude added or changed to make the tests pass (all drafts for Cameron):

| Item | What |
|---|---|
| Bill-wide Player Cues | 36 rows, PL10872 to PL10907 (180 lines, 15 per suit and lean), written from the act's own sections |
| Transition lines | TD4314 to TD4325 (bill and stance tagged), TD4326 to TD4328 (town hall and study session speakers) |
| Affinity | Eleven new columns copied from the package (ST603 to ST613) |
| Rooms | ST604 background ST03; ST604 seated like the party caucus; ST613 seated like the other whip fights; derived pool attaches for ST603 to ST612 from ST19, ST03, ST05, ST21, ST04, ST10 and ST02 |
| Cast | The two ST608 cast rows and their two lines moved to the town hall (ST605), since Office Hours shows no transition; ST603 and ST607 gained the three generic reporters |
| Questions | ST612's two own questions lose their Bill ID (like ST433's); `Asked By Organization` set to someone seated in the room (or blank in the caucus) on 14 questions |
| Other | LV194 Needs Discovery No (event only); BI70's Decision Scene left blank (the vote is in LV196) |

Not changed from the package: PL10861, OC11918, OC11934 and OC11935 trip the voice audit (`today`, `turned`); they are candidates for Cameron. Checks: export "No errors" and `tools/content_tests.sh` passed (1,197 tests). Not run: the full gate, a bot trial of LV194 to LV196, a look at the new screens.

## Full-gate failures fixed after the BI70 import (2026-12-21)

The first full gate since the topic, cue and BI70 work found these; all fixed and re-checked one by one.

| Failure | Fix |
|---|---|
| Travel click test looked for the two retired PC04 levels (LV121, LV122) | The driver now reads a live PC04 level and a live PC01 level from the workbook; no PC04 level sits at the Capitol any more, so it checks the District-only rule there |
| OP91 art tests assumed OP91 had no pictures | They now find someone with no head shot or portrait from the data |
| M47 did not cover the caucus ST604 and the town hall ST605 | Both added to M47's rooms |
| EV153 and EV154 named no lead organization in their text | One sentence each now names the Chamber of Commerce (and, in EV154, the Consumer Advocacy Network): a draft for Cameron |
| LV194 to LV196 XP bonuses off the tier rule | Set to 12, 12 and 58 |
| VQ1378 and VQ1382 best choice gained with no cost | A small rival loss added (BO23 -1 and BO05 -1) |
| S11605's theme tipped the Candidate Selection Committee's taste | Theme changed from Party platform to Position |
| Economy map out of date | Regenerated with `tools/economy_map.py` |

Checks: export "No errors"; the failing test files and `tools/content_tests.sh` (1,197 tests) pass. Not rerun: the whole gate after these fixes.

## Level search no longer pushes the list down (2026-12-21, tester report)

A tester on an Android phone typed a few letters in the Levels search box and the whole list jumped down the screen. The panel centres its column, so a list that got shorter while searched re-centred, and the phone's keyboard also shrinks the window. Now a panel holding a search box keeps its column at the top (`Overlay.pin_to_top`, applied by `ListSearch` when it enters a panel) and pins it again whenever the panel's area changes. The list-search click test now fails if the heading moves while typing (it failed before the fix: 40 to 587 px). Checks: `list_search` click test and `test_list_search`. Not checked: on a real phone with the keyboard open.

## 2026-12-21: "Back" and "Support" visitor choices now cost an hour (draft)

Cameron chose option B after asking why "Back a winter heating allowance for seniors" cost nothing. The earlier commitment pass only covered "Fund…", "Finance…" and "Subsidize…" choices and first-person promises ("I will"); "Back a…" and "Support a…" matched neither. All 106 visitor choices that open with Back or Support and had no commitment now have Commitment `Hours 1`. Effects and correct-answer marks are unchanged. Checked at the Quick tier: content tests (1,197) and the Office Hours engine test. The list of visitor-question policy ideas that could become levels is in `design/review/visitor_policy_level_candidates_2026-12-21.md`. All lines are drafts for Cameron.

## 2026-12-21: Exhaustion, an invisible energy penalty after an overworked week (draft)

Cameron's idea after a Sunday level, visitor choices and an event ran past the weekend's hours. Hours that run past the end of a week's work or weekend pool (before, silently lost) are now added up for the week (`week_overtime`). When the week ends, if they reach Balance `Exhaustion: Overtime Hours` (1, so any overage), the run is exhausted for the next week: every stage's battle starts with Balance `Exhaustion: Energy Lost` (1) less energy per turn, never below 1. It works as an invisible item used automatically (the stage-bonus path items already use), and is never named while it applies. The only notice is a line in "Needs your attention" on the new-week report: "You worked too much and are now exhausted. Therefore, levels will start with one fewer energy available." A week without overtime clears it. New: `WeekCalendar.overflow`, `GameState.week_overtime` and `exhausted` (saved), Text row `newweek.exhausted`, test `tests/test_exhaustion.gd`. The note says "one fewer", so if Energy Lost is changed in Balance the sentence must be reworded. Checked at the Quick tier. Not checked: a real battle starting exhausted on screen, and the full gate.

## 2026-12-23: A hired person's page no longer shows the hiring cost

From a tester screenshot of the Chief of Staff's profile. `OfficeScreen._show_staff_profile` shows "Hiring cost" only while the person is not yet hired. Checked at the Quick tier: `staff_profile` click test.

## 2026-12-23: Tester follow-ups: EV16, guard chip, staff page buttons, mentoring feedback, "Will" wording (draft)

| Change | Detail |
|---|---|
| EV16 "The Treasurer Drops By" | Now arrives only from 18.10.22 (after the three dues-holiday weeks; Activation Duration `18.10.22 to 29.12.31`). Choice B reads "Advance payment on future dues and funding"; its result says it is goodwill and does not reduce any week's dues (the choice never credited dues; the game's dues effect only writes down debt carried over from an unpaid week). |
| Guard chip | "Guarding 3 / 5" is a small chip on the same line as the opponent's intent pill (new `IntentRow` in `BattleScreen.tscn`), so the gauge and cards no longer move when it appears. |
| Intent wording | The pill reads "Will Attack", "Will Gain", "Will Guard"; the opponent's guard chip reads "Guarding N / cap". |
| Staff page buttons (option B) | Raise pay, Thank, Mentor and Pep talk each show the action's name, then a muted line "Costs … · Loyalty +N" (`UiKit.effect_button`); a refused button keeps its name and gives the reason on the second line. |
| Mentoring | A pop-up says what it did; the page now says when this week's wage will be late ("Funds fall short … Loyalty will fall by 20") and whether mentoring covers it. New `GameState.staff_wage_at_risk`. |
| Hiring cost | Hidden once the person is hired (2026-12-23 earlier entry). |
| Search box | Market search checked for movement in the click test; the phone report is not reproducible on a desktop (see report). |

Checked at the Quick tier: export, `content_tests` (1,197), click tests `intent_pill`, `press`, `battle_long_title`, `staff_profile`, `list_search`, and GUT `intent_runner`, `battle_engine`, `text`, `pc_sinks`, `exhaustion`, `spoken_no_game_terms`. Not checked: a phone, the full gate.

## 2026-12-23: Mentoring costs 5 times more each use; pop-up and EV16 wording (draft)

Cameron's wording: the mentoring pop-up reads "You sat down with {name}. If you miss this week's pay, it will not lower their loyalty or hamper their professional development." Each mentoring session in a run now multiplies the next one's Political Capital price by Balance `Mentoring Cost Multiplier` (5: 100, 500, 2,500 and so on, counted over the whole run, saved as `mentoring_uses`). EV16's choice B reads "Advance payment on future contribution requirements". Pep talk's price is unchanged (not asked). Merged with no checks at Cameron's request; the pc_sinks test (8) passed.

## 2026-12-23: Pep talk costs 2 times more each use (draft)

Cameron asked for the mentoring rule on pep talks, at 2 times. Each pep talk in a run multiplies the next one's Political Capital price by Balance `Pep Talk Cost Multiplier` (2: 60, 120, 240; counted over the whole run, saved as `pep_talk_uses`). Checked: `test_pc_sinks` (9).

## 2026-12-23: Wave 1 topic package imported and improved: TP54 to TP57, LV197 to LV200 (draft)

Imported the content team's "Winter and Clinic Topics" package (4 topics, 4 levels, 12 stages, 144 Player Cues, 72 Opponent Cues, 48 Stage Questions, 16 transition lines, room casts). Assessment and fixes:

| Finding | Fix |
|---|---|
| ST614 (first stage, asks for two speakers) had nobody in its transition cast | Added OP103 and OP122 with a line each (TC1484, TC1485; TD4345, TD4346) |
| Seven speakers (OP39, OP97, OP137, OP140, OP136, OP49, OP93) had only one transition line | Wrote each a second line in the same room (TD4347 to TD4353) |
| 22 stage questions named an asking organization with nobody from it in the room (Care and Welfare Council and Taxpayers' Alliance have no characters at all) | Cleared Asked By Organization on those 22, so the usual rotation picks the asker |
| "Twenty years" frozen park budget in six cues (flagged by the team) | Dated figure cut: the budget is "frozen" or "has not moved"; Cameron can restore it |
| Ten lines with invented witnesses ("A retiree tells me…", "As a care worker, I see…") | Rewritten to argue from the bill or to attribute the claim to the group |

Left for Cameron: whether to restore "twenty years"; Duplicitous "I hear…" rumor lines kept (they are rumor by design); transitions are generic to the role; the ST15 committee setting for the two hearings (Finance and Government Administration) was not checked in play; Wave 2 topics. Checks: Quick tier, content tests re-run after the fixes.

## 2026-12-23: Wave 1 follow-ups: four drafted people, the witness rule loosened, "twenty years" stays cut (draft)

Cameron: keep "twenty years" cut. The Care and Welfare Council (BO21) and the Taxpayers' Alliance (BO23) had no people, so four were drafted as opponents, names and genders for Cameron to change: OP144 Hisako Ogimura and OP145 Reiji Kanbara (BO21), OP146 Tadashi Mizusawa and OP147 Yukari Hoshizaki (BO23), seated in the Wave 1 rooms where their organizations are asked about. The 22 "Asked By Organization" entries cleared earlier are restored. For the seven whose organization had people but not in that room, an existing member now sits there too: OP103 in ST616, OP122 in ST619, OP142 in ST621, OP136 and OP118 in ST622, OP119 in ST623. Voice guide: vague witnesses (care workers, families, ministry staff) are allowed; a member of a small named pool ("a minister told me") is not; not applied to lines already written. Quick tier.

## 2026-12-23: Wave 2 topic package imported: TP58 to TP61, LV201 to LV204 (draft)

Imported the "Market, Care, School and Trades" package (4 topics, 4 levels, 12 stages, 144 Player Cues, 72 Opponent Cues, 48 Stage Questions, 32 transition lines, room casts). Assessed first: no ID clashes, every two-speaker stage has two speakers, every speaker has two lines or more, every asking organization is seated, no dated figures. Three lines use vague witnesses, which the 2026-12-23 rule allows. Cameron's decisions: tiers and Locations confirmed; TP60 stays one level; LV204 gets no backing gains; hearings checked (the committee follows the seated chair: ST627 Construction and Development, ST632 Government Administration).

Small Business Owners' Association (BO25), Commuter Committee (BO14) and Yezo Artisans Guild (BO13) had no opponents. Following the AC65/OP135/VI195 precedent, their six existing accusers became opponents with the same names, genders and titles: OP148 Sōjirō Urushibara (AC25) and OP149 Kana Higuchi (AC26) for BO13, seated in ST635 to ST637; OP150 Shun Takemura (AC27) and OP151 Yuka Hattori (AC28) for BO14 and OP152 Kunihiko Ōzeki (AC49) and OP153 Masae Yoshinaga (AC50) for BO25, seated in ST626 to ST628. Visitors were checked first; none is an officer of these groups. Quick tier: content tests passed (1,197); Japanese font re-cut for the new names.

## 2026-12-23: Waves 3 and 4 imported: nine topic levels and four regulation bills (draft)

Imported the content team's package: TP62 to TP70 with LV205 to LV213, and the regulation bills BI71 to BI74 with LV214 to LV217 (43 stages, 612 Player Cues, 234 Opponent Cues, 132 Stage Questions, 31 visitor questions, Law Effects LW144 to LW151, Library LD180 to LD183, ticker TK223 to TK230). Cameron's answers: Ainu joint-board proposals in TP67 stay as flagged drafts; the Ministry of Foreign Affairs keeps BI72's list of towns and the Committee on Foreign Affairs reviews it yearly (added to the Library text); the "old contract rule" name in BI74 stays for now (about 40 lines) and Cameron may rename it; the three earlier hearings cloned from the wrong committee family are re-attached.

| Change | Detail |
|---|---|
| Six accusers seated as opponents | OP154 Kanto Ishigami (AC55), OP155 Wakka Okumura (AC56), OP156 Kina Ishimori (AC57), OP157 Pewre Hiraga (AC58) in the four Ainu topics; OP158 Kiyotaka Mizushiro (AC47) and OP159 Marcus Hsu (AC48) for BI72 |
| TP65 and the Fisheries Cooperative | BO07 removed as an opposing backer and as asker of S11771 and S11776; OP121 leaves ST648 and ST649; OP146 speaks in ST649 (TD4414 and TD4415 rewritten) |
| Hearings re-attached to the right committee family | ST615 to ST16 (Finance); ST623 and ST632 to ST17 (Government Administration), in Opponent Cues, Player Cues and Stage Questions |
| Importer problems | Walkabout Affinity taken from ST360 (ST267 has no Affinity column); Visit Members cut to one person per bill level like LV127; protagonist OP06 removed from ST646 and ST647 |
| Bill floor debates (ST668, ST672, ST676, ST680) | Missing against the standing rules: rewards, time and "a loss does not end the level" now copy ST363; two own questions each (S11861 to S11868); seven lines each; eight Support/Oppose lines per bill (TD4478 to TD4537), written by Claude in the staff voice as drafts |
| Press words | TD4453, TD4458, TD4459 and TD4460 said "reporter" in rooms that are not press rooms; now "journalist" |

Left for Cameron: the Ainu topics (TP67 to TP70) and the invented joint board; the BI74 rule name; draft lines above; art for OP144 to OP159 (list in `design/review/op_art_priority_2026-12-23.md`). Checks: Quick tier passed (1,197); the full gate was run next at Cameron's instruction for sensitive scope.

## 2026-12-23: BI74 wording, new character art and the art list (draft)

Cameron: "the old contract rule" in BI74 now reads "current contracting practice" (32 cells in the bill, Library text, ticker and cue tabs; the bill's title still says "Contract Rule"). Four uploaded opponent pictures merged and imported; the opponent art list is refreshed (`design/review/op_art_priority_2026-12-23.md`). The earlier full gate run stopped partway (its process ended with the session), so it still needs a clean run. Quick tier: content tests passed (1,197).

## 2026-12-23: Character art imported lossy (q90), economy map refreshed, lint reports, two plans (draft)

Cameron approved lossy import for character art after comparing a face crop at 100% (PNG source, q95, q90) and the two lowest-scoring portraits of a 150-file sample.

| What | Detail |
|---|---|
| **Character art** | 933 `.import` files under `assets/characters/` changed from lossless (`compress/mode=0`, quality 0.7) to lossy at quality 0.9 (`compress/mode=1`). 92 files were already lossy at 0.9. No PNG was touched, so the change is reversible (set the mode back to 0). Cutout edges are unchanged (alpha difference 0 in the sample); median picture quality 40.8 dB, lowest 35.7 dB. |
| **Size (measured with a data-pack export, not a phone build)** | Whole pack 585 MB to 306 MB. Nothing about pixel sizes changed. |
| **Economy map** | `design/economy/` regenerated (it was out of date, which failed the gate's economy check); `tools/test_economy_map.py` passes. |
| **`tools/code_shape.py`** | Report only: 6 files over 1,000 lines, 26 functions over 100 lines, 1 private function nothing mentions. Output in `design/review/code_shape_2026-12-23.md`. |
| **`tools/lint.sh`** | Report only. `gdlint` (4,462 notes, mostly line length and member order; 10 unused arguments, 4 unused variables) and `ruff` on the Python tools. Optional packages in `tools/requirements-lint.txt`, kept out of `requirements.txt` so nothing else installs them. Not part of the gate. |
| **Godot's own GDScript warnings** | Tried and dropped: they do not print in a headless run, only in the editor, so they cannot feed a report here. `project.godot` is unchanged. |
| **Reference copy of four Godot skills** | `design/reference/awesome-gamedev-skills/` (Apache-2.0, unmodified, with `NOTICE`); deliberately not in `.claude/skills/`, which would load them into every session. |
| **Plan** | `design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md`: shrinking `GameState.gd` (9,771 lines); waiting for Cameron's go. |

Checks: Quick tier. `test_art_scheme`, `test_character_codex`, `test_area_characters`, `tools/test_economy_map.py` pass. Not run: the full gate, a click test with the new art, a real phone. Not done yet: icon size cap, unused-asset audit, size budgets in `texture_report.py`.

## 2026-12-23: Merged to main; a bill's own member-visit pair no longer warns (draft)

| What | Detail |
|---|---|
| **Merge** | Waves 3 and 4, BI74 wording, the lossy character art, the new OP106 art (imported lossy at q90 like the rest), the economy map refresh and the lint and code-shape reports are on `main`. |
| **LV132 warning** | The data check warned that LV132's ST392 and ST393 had "no eligible opponent". They are the Assistance Dogs member-visit pair (BI60), not CPTPP and not story stages. The game already plays them correctly, because it finds a visit pair by the stage's Mode (Visit, and the fight straight after it). Only the data check looked for the IDs ST260 and ST261. It now uses Mode too (`DataDB._is_member_visit_slot`). No column or schema change. New test in `tests/test_visit_stage_validation.gd` (84 member-visit slots checked). |
| **Checks** | Quick tier: `test_visit_stage_validation` (4 pass, 1 old test is "risky": it asserts nothing, as before), compile check 769 scripts 0 failed, export "No errors". Not run: the full gate. |

## 2026-12-23: Full-gate failures from the wave imports fixed (draft)

The full gate (`tools/verify.sh`) after the Waves 3 and 4 merge had one failing check group (three unit tests). The click tests and the text sweeps in all three styles passed.

| Failure | Fix |
|---|---|
| **XP bonus rule** (`test_economy_p17`) | 13 topic levels (LV197, LV198, LV199, LV201, LV202, LV203, LV205, LV206, LV207, LV209 to LV212) carried the package's flat 14 (tier 1) or 40 (tier 2). Set to the rule's 10% or 25% of the rooms' XP: 10 to 15 for tier 1, 26 or 38 for tier 2. |
| **M47 covers Town Hall and Caucus rooms** (`test_party_bodies`) | 17 new rooms added to M47's Effect Target: ST614, ST618, ST621, ST624, ST626, ST630, ST633, ST637, ST639, ST642, ST644, ST649, ST650, ST654, ST657, ST660, ST664. |
| **The committee has no taste** (`test_party_bodies`) | Two new questions asked by the committee (S11683, S11796) pushed its Earnest score to the edge (0.25). S11683's Earnest grade changed from S to M, a draft change for Cameron to review. |

Checks: Quick tier. The three failing test files now pass (`test_economy_p17` 11, `test_party_bodies` 16, `test_workbook_visit` 8); export "No errors". Not rerun: the full gate and `tools/content_tests.sh`.

## 2026-12-23: GameState split, phase 1: the lobbyist trade (draft)

Cameron approved `design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md` (start now, phase by phase, folder `scripts/run/`, keep the forwarding functions for now).

| What | Detail |
|---|---|
| **New file** | `scripts/run/RunTrade.gd`: the lobbyist trade's logic (current trade, conclude without a deal, conclude a deal, refresh the vote stage). Static functions that take `GameState`. No behavior change. |
| **GameState** | The section became three one-line forwards with the same names. 9,771 to 9,672 lines. No screen, test or tool changed. |
| **Checks** | Quick tier: `test_lobbyist_trade` 23, `test_rules_stay_pure`, trade click test, compile check (770 scripts, 0 failed). A wider run is in the merge report. |

## 2026-12-23: Playtest bot: PLAYTEST_SEED option (partial)

`PLAYTEST_SEED=word` on a trial sweep seeds the run start, the kit setup, each trial's random draws and who is drawn as opponents, so trial i of every room starts from the same draws. **It does not yet make a sweep exactly repeatable**: with the same seed the win counts still moved (for example 4, 4, 4 of 10 on the full kit, but 10, 9, 10 on the starter kit, and the cards played differ). Some other random source in the battle or the bot's own play is not seeded; it was not found. Use the option to cut noise, not to compare two rooms by small gaps. Tool only; no game code or data changed.

## 2026-12-23: Party cue lines no longer name their own party

Cameron: parties shouldn't reference their own name. Fourteen Floor Vote Party Positions cue lines named their own party (BI72 six, BI74 six, BI58 one, BI59 one); each is now in the first person ("we", "our caucus") with the same meaning and stance. The 24 draft cue lines for the amended BI71 to BI74 follow the same rule (`design/proposals/AMENDED_PARTY_CUES_BI71_BI74_2026-12-23.md`). Workbook content: exporter "No errors"; no other checks run.

## 2026-12-23: GameState split, phase 2: hosted events and name awareness

| What | Detail |
|---|---|
| **New files** | `scripts/run/RunHosted.gd` (walking tour and dinner) and `scripts/run/RunAwareness.gd` (the two awareness meters, gaffe rolls, Blunder! cards). No behavior change. |
| **GameState** | One-line forwards with the same names for every function a screen, test or tool calls. 9,672 to 9,469 lines. |
| **Checks** | Quick tier: the matching GUT tests (hosted, awareness, blunders, accusations, gaffe sense), the hosted, accusation card and campaign click tests, the purity test, the compile check. Full gate not run; planned at the end of phase 3. |

## 2026-12-23: GameState split, phase 3: bill stance, patron bills, the two offices

| What | Detail |
|---|---|
| **New files** | `scripts/run/RunStance.gd` (bill stance, law effects), `scripts/run/RunPatron.gd` (patron bills, drafting, backing grants), `scripts/run/RunOffices.gd` (Capitol and District office, travel). No behavior change. |
| **GameState** | 51 functions moved, each with a one-line forward of the same name. 9,469 to 9,061 lines. |
| **Checks** | Quick tier: about 190 matching unit tests, six click tests, the purity test and the compile check. **The full gate was not run** (Cameron: no checks before the merge). |

## 2026-12-23: GameState split, phase 4: accusations, scenes, calendar and promises

| What | Detail |
|---|---|
| **New files** | `scripts/run/RunAccusations.gd` (Rumor! and Scandal!), `RunScenes.gd` (dated events, Decision! scenes, the whip), `RunCalendar.gd` (the week calendar and levels on offer), `RunPromises.gd` (promises and follow-ups). No behavior change. |
| **GameState** | 67 functions moved, each with a one-line forward. 9,061 to 8,347 lines. Level start and finish, the clock, the Directive, decay and vote reading stay for now. |
| **Checks** | Quick tier: matching unit tests and nine click tests, the compile check. One real bug (a wrongly typed variable in the helper's output) was caught by `test_accusation_run` and fixed. Full gate not run. |

## 2026-12-23: GameState split, phase 5: staff, the Directive, the week's end, vote reading

| What | Detail |
|---|---|
| **New files** | `scripts/run/RunStaffPay.gd`, `RunStaffDay.gd`, `RunDirective.gd`, `RunWeekEnd.gd`, `RunVoteRead.gd`. No behavior change. |
| **GameState** | 92 functions moved, each with a one-line forward. 8,347 to 7,461 lines. |
| **Checks** | Quick tier: about 400 matching unit tests and eight click tests, the compile check (784 scripts). Two typing slips from the move were caught by the staff tests and fixed. Full gate not run. |

## 2026-12-23: GameState split, phase 6: the campaign, the Capitol venues, events and the inventory

| What | Detail |
|---|---|
| **New files** | `scripts/run/RunCampaign.gd`, `RunCodex.gd`, `RunVenues.gd`, `RunEvents.gd`, `RunInventory.gd`. No behavior change. |
| **GameState** | 188 functions moved, each with a one-line forward. 7,461 to 5,658 lines (9,771 at the start of the split, 42% smaller). |
| **Checks** | Quick tier: matching unit tests and nine click tests, the compile check (789 scripts). `verify.sh --quick` passed on the phase 5 merge. **The full gate has not run for phases 4 to 6.** |

## 2026-12-23: GameState split finished, a new-game bug fixed, and trustworthy room trials

| What | Detail |
|---|---|
| **Split finished** | The 416 one-line forwards are gone and the core (levels, crises, meta numbers, parties, purchases, staff hiring, Political Capital) moved to `scripts/run/`. `GameState.gd` is about 1,570 lines, from 9,771. `design/ARCHITECTURE.md` section 3a says what goes where. |
| **Bug fixed: a new game started dirty** | Ten things from the last run reached the next New Game: exhaustion (one less energy every stage), overtime hours, a pending stage result, what was read and briefed about a vote, bill stances, member visits and two staff-day counters. Loading an old save that lacked a field had the same fault. `tests/test_new_run_is_clean.gd` now sweeps every saved field. |
| **Gate** | `tools/verify.sh` runs the unit tests in three processes and checks that every test file ran. |
| **Playtest bot** | `PLAYTEST_SEED` repeats exactly: the opening deck had dice of its own. The bot's "full kit" now really builds a deck from every card; **figures from before today described as the full kit used the opening deck.** |
| **`tools/room_trial.gd`** | Compares rooms with the same decks, opponents and dice. First use: the Amendment Debate numbers. |
| **Code shape report** | 0.3 seconds instead of minutes, and it measures the real length of a function. Ten loop-variable warnings in the Python tools settled. |

## 2026-12-23: The Amendment Debate, and the long functions split

| What | Detail |
|---|---|
| **Amendment Debate** | On the way into a bill's floor debate the player can table an amendment. Win: the chamber votes on the amended bill with no floor debate. Lose: the floor debate as usual. Tabling draws one reaction, win or lose: the bill's supporters −3, its opponents +3 (organizations and parties). Once tabled, a won room or your vote moves organizations by 1, not 2; once carried, your vote moves them by 0. Law Effects of BI71 to BI74 on organizations are now ±3, and ±1 when the bill was amended. BI71 to BI74 (LV214 to LV217) have one; every other bill plays as before. |
| **Workbook** | Seven optional columns (two on Floor Vote Bills, five on Floor Vote Party Positions), rooms ST681 to ST684, four Balance rows, eleven Text rows, and drafted cues, questions and transitions for the four rooms. The exporter checks them (`tools/test_amendment_exporter.py`). |
| **Bugs fixed** | A saved level forgot stages added or changed while it was played (a Town Hall, a lobbyist's trade, an amended vote): it now keeps them. A blank transition reply is no longer spoken as "<null>". Long party lines on the Floor Vote no longer slide under the bill card. The result panel of a lost room in a bill level no longer shows organization changes that only a win pays. |
| **Code health** | No function is over 100 lines any more. 2,529 seeded fights played identically before and after the battle split. |
| **Known, not fixed** | `test_decision_scenes.gd` leaves something behind that fails tests in `test_inventory.gd` when both run in one process in that order. |

## 2026-12-23: Open drafts gathered for review (draft)

`design/review/OPEN_DRAFTS_2026-12-23.md` lists what waits for Cameron, with a suggestion for each, and what turned out to be settled; `design/review/AMENDMENT_LINES_BI71_BI74_2026-12-23.md` holds every Amendment Debate line by bill, with its workbook ID. `test_decision_scenes.gd` now leaves a fresh run behind it, so `test_inventory.gd` no longer fails after it. No game rule changed.

Cameron's first answers, applied the same day: BI74 is now the "Regulation on Direct Hiring of Hospital Cleaners" (its level, two rooms and Library title too); the Taxpayers' Alliance moves with BI71's result (−3 passed, +3 failed; LW144, LW145); the ferry topic's island is Kunashiri (TP44, LV185); LD01 and LD03 stay.

## 2026-12-24: Card-safety test, and how hard every room is

| What | Detail |
|---|---|
| **`tests/test_card_safety.gd`** | About 10,000 random plays with all 70 cards in one room of every shape: no card is ever lost, doubled or invented, the meters stay in bounds, every fight ends, and the same dice always give the same fight. It found no fault. Two deliberate faults put into the engine were both caught, then taken out. |
| **`tools/room_trial.gd`** | Can now play any list of rooms with their own numbers (`ROOM_TRIAL_STAGES`), say how fights were lost, and build a deck chosen for the room ("fitted", "plus8_fitted"). |
| **Findings** | `design/review/ROOM_DIFFICULTY_2026-12-24.md`: the opening deck wins 72% on average; about eight extra cards end the challenge in most rooms; six TV debates punish the player for playing the room's favored suit; LV128 is the hardest level. |
| **Correction** | The "about 13% with a larger deck" quoted for the Amendment Debate was the bot choosing badly, not the room. |
| **Not changed** | No game rule, number or text. |

## 2026-12-24: Harder late levels, outline only (proposal)

`design/proposals/HARDER_LATE_LEVELS_2026-12-24.md`: opponents in Tier 1 and Tier 2 levels would make stronger moves (+2 and +4). Measured, not built; waiting for Cameron. His other answers the same day: the three TV debates (LV65, LV75, LV80) and LV128 stay as they are.

## 2026-12-24: Harder late levels built

| What | Detail |
|---|---|
| **Opponents tab** | Nine new columns, filled for all 159 people (draft values): Tier 1 bonus Attack `1-3`, Gain `1-3`, Guard `0-1`; Tier 2 bonus Attack `3-5`, Gain `3-5`, Guard `0-2`; rates Attack 3, Gain 2, Guard 1.5. A move the person never makes is left blank. |
| **What it does** | In a Tier 1 or Tier 2 level the bonus is added to the person's own range and the moves come up 6 attacks, 4 gains, 3 guards in every 13. One move a turn, as before. |
| **Unchanged** | Tier 0 levels, TV and radio debates, whip fights, member fights, the two crisis levels, pay. |
| **Balance tab** | "Late Level Moves": press rooms 50%, caucuses 50%, TV and radio debates 0% of the bonus. |
| **Briefing** | A Tier 1 or 2 level whose opponents are stronger warns the player in Cameron's words (Text row `briefing.late_moves`); the sizes show on the move display in the fight. |
| **Checks in the data** | The exporter refuses a bonus below 0 or back to front, a rate below 0, and a person left with no move to make. |
| **Tool** | `tools/room_trial.gd` takes `ROOM_TRIAL_TIER`. |

Fights won in 100, average of eleven kinds of room, PC02, a deck chosen for the room (starting cards / +4 / +8 / +16 cards):

| | Start | +4 | +8 | +16 |
|---|---|---|---|---|
| Tier 0 (and every level before) | 77 | 89 | 95 | 98 |
| Tier 1 | 67 | 83 | 89 | 95 |
| Tier 2 | 51 | 69 | 80 | 91 |
| Tier 2, Political Pressure Harder | 37 | 56 | 71 | 85 |

The rates alone barely change how often a fight is won: more attacks mean fewer gains. The bonuses do the work. The press conference is the hardest room in Tier 2 (37 / 40 / 45 / 55).

## 2026-12-24: Move rates for each tier, and a Tier 1 warning

| What | Detail |
|---|---|
| **Opponents tab** | The three Rate columns became six. **Tier 2** keeps Attack 3, Gain 2, Guard 1.5. **Tier 1** is Attack 1.5, Gain 3, Guard 2: 3 attacks, 6 gains and 4 guards in every 13 moves. The bonuses are unchanged. |
| **Briefing** | Tier 1 and Tier 2 levels each have their own warning, in Cameron's words (`briefing.late_moves_tier_1`, `briefing.late_moves_tier_2`). |
| **Measured, Tier 1** | Fights won in 100, average of eleven kinds of room: 69 / 84 / 90 / 96 (starting cards / +4 / +8 / +16), against 67 / 83 / 89 / 95 with the old rates. The Tier 1 press conference is easier (74 / 78 / 77 / 77, was 49 / 51 / 60 / 63), because fewer attacks reach the player there. |

## 2026-12-24: Full gate passed; the feedback-loop proposals assessed (nothing built)

| What | Detail |
|---|---|
| **Full gate** | Passed on the merged work (harder late levels, tier move rates, Amendment Debate, GameState split): 3,432 unit tests with none failed, every click test, and the text sweep in three styles. |
| **Assessment** | `design/proposals/FEEDBACK_LOOPS_ASSESSMENT_2026-12-24.md` checks the content team's two papers against the code: laws moving staff Loyalty first, then the hosted-event hands; drop "Prepared" as written; close "Scout the room". |
| **Measured** | In 12 bot runs Reputation never passed 57 and Funds never passed 100,000円, so perks at their high marks would never fire. |
| **Found** | The awareness starting bonuses cover 16 of 81 Town Hall rooms and 35 of 87 press, TV and radio rooms: newer rooms were never added. Waiting for Cameron. |

## Bonuses by room type, bills and staff Loyalty, the staff's week, dates everywhere (2026-12-24, Cameron)

| Part | What changed |
|---|---|
| Art | Motoharu Zenke (OP107) and Chiyo Hatakenaka (OP119): twelve pictures, cropped to the figure and imported like the rest. |
| Room types | Stage Type filled for all 339 battle rooms that had none; new **Committee** column for the 125 committee rooms. 29 backings and 2 awareness effects now name a type or a committee instead of a list. The export stops on a battle room without a type, a target nobody matches, and two types spelled almost alike. |
| Reach | Rooms in play each bonus covers, before and after: Town Hall backings 7 to 81, Policy Study 7 to 89, Lobbyist 8 to 54, press 16 to 58, TV and radio debates 4 to 25, Caucus 31 to 56, Floor Debate 51 to 75, National Awareness 40 to 96, District Awareness 16 to 81. **The backings are therefore stronger than they were; how much easier rooms get was not measured.** M16 (Party Headquarters) and M30 (Traditionalist Bloc Support) cover no room in play, before or after. |
| Staff and bills | Three Staff columns, **Bill Loyalty Tier 0, 1, 2** (1, 2, 3), read by the rank the person holds. Loyalty moves at the lean and at the vote. The profile line is Cameron's wording; the lean screen names the staff on each side. |
| Staff's week | The daily report pop-up is gone; the new week's report carries the whole week and the Loyalty changes from bills. |
| Dates | Activation Duration works for Train, Dated, Buyable and Followup events too, and on Levels (a new optional column, empty for now). |
| Outline | `design/proposals/PROMISES_AND_LAW_RECORDS_OUTLINE_2026-12-24.md`: law records, dinner promises, broken promises, tour hands. Nothing built. The Promise Kept card is held, with its design written down. |

Checks (Quick tier, with every unit test): 3,449 unit tests, none failed, 2 that check nothing; 12 click tests ok; compile check 815 scripts; export and formulas clean; the week report looked at in two styles, the profile and lean screen in one. Not run: the full gate's other click tests and the text sweep.

## Stance screen, week report, law records, promised votes and broken promises (2026-12-24, Cameron)

| Part | What changed |
|---|---|
| Stance screen | Party leaders in a sideways row by position (attacking, gaining, neutral), position under each; the two leans below with the player's picture. The stakes and party-position text is gone. |
| Week report | One block, "Staff Assignment Outcomes", with a sideways row of staff and what each brought in, then the tasks left undone. |
| Staff profiles | Show every organization a person is close to, at any rank (Marcus O'Connor: three). Each moves Loyalty when a bill touches it. |
| "The" | About 45 sentences put "the" back before names; `{the bill}` does it from now on. |
| Backings | M16 covers every whip meeting; M30 pays +10,000円 and +15 PC per level won. This replaces the note above that they cover no room. |
| Library | A record page for every bill passed or failed, with the vote bars as they stood. |
| Dinner | The promise is a vote on a bill on offer, with Read the Bill above the choices. The vote keeps or breaks it; it costs triple when the campaign season opens first. |
| Tour | The promise answers one of three local topics; 12 new answers across six topics (drafts). |
| Broken promises | Four events (EV155 to EV158), three claims (H11 to H13), all drafts. A visit to the Office, or a press conference and an accusation. |
| Columns | Hosted Events: Promise About. Event Options: Topic. Modifiers: Second Effect Target and Value. Events: four new Triggers. |

Found: eight written law articles (LD170 to LD177) are hidden because their Note begins "Draft"; the made record page stands in for them.

## "The national government", donations for broken promises, hours said once, eight law articles shown (2026-12-24, Cameron)

| Part | What changed |
|---|---|
| Wording | "The state" is now "the national government" (or "the government", "government-paid", "a national fund") in about 250 lines: 152 cues, 58 stage questions, 14 topics, 13 visitor lines and others. The ruling is in `CANON_RULINGS.md` section 15, and the export warns if it comes back. |
| Broken promise | "Promise two hours instead" is gone from EV155 and EV156. In its place: a donation of 100,000円 to 350,000円, greyed out without the Funds; it wins back 5 standing (draft). "Apologize and leave it there" now costs 3 Reputation (was +1) and starts a Rumor! (H14, draft wording). |
| Events | The "Duration" line is gone from every event card. The hours stay at the top right; "Act Now" costs stay on their buttons. |
| Library | LD170 to LD177 (laws BI61 to BI68) are no longer drafts and appear when their bill passes. |
| Accusations | Confirmed: voting against a promise is a Scandal!, a missed vote a Rumor! |

## Expansion plan (2026-12-24, proposal only)

`design/proposals/EXPANSION_PLAN_2026-12-24.md`: how far each recent piece reaches, and six waves to take the rest to all content (broken-promise scenes, tour topics, promised votes from visitors, party positions on topics, amendments for more bills, dates). Nothing built; five decisions wait for Cameron.

## Expansion waves 1 to 6 (2026-12-24, Cameron)

| Wave | What changed |
|---|---|
| 1. Broken promises | 12 more scenes (EV159 to EV170): seven in all for late work, three for each other kind, none repeated until all are seen. Eight event and visitor promises that named nobody now name the organization they are owed to, so breaking them is answered. Denying a promise is a Scandal!. |
| 2. Tour topics | 126 new answers for 42 topics (three each): 48 of the 70 topics can now come up on the tour. The other 22 have no tour answers yet. |
| 3. Promised votes | Visitors ask for a vote on the bill of the level. 51 older answers and 22 "Will you stand behind ...?" answers became promised votes, and 31 new questions were written. Several people can hold a promise on one bill; the one vote settles them all. |
| 4. Parties on topics | Each party stands somewhere on each of the 70 topics. The leaders show it, unattached members argue it, and picking a side moves Party support by 1. |
| 5. Amendments | 68 bills (BI01 to BI50, BI53 to BI70) have a light Amendment Debate (rooms ST685 to ST752), amended seats and party lines. No bill changes between passing and failing. |
| 6. Dates | Seasons and Activation Duration on the Levels tab are ready for Cameron, with header notes. No dates filled. |

All text is Claude's draft. `design/review/EXPANSION_REVIEW_2026-12-24.md` has the amended votes with the large swings, the open points in the amendment sentences, the party positions with the guesses marked, and 56 tensions inside parties. Rulings recorded in `CANON_RULINGS.md` sections 16 and 17: BI01 and BI08 amendments reworded (about 40 lines), Butsutou opposes BI62, which now fails on its own with 47 Ayes, and Yezo Heritage Party supports BI63. Section 18: the 20 guessed topic positions that took a side are settled, four of them changed (TP02, TP41, TP42, TP62). Balance: `Visitor: Vote Question Chance`, `Lean: Topic Party Support Delta`.

## Follow-up content after the expansion (2026-12-24, Cameron)

| Part | What changed |
|---|---|
| 1. Amended laws | A second Library article for the 72 bills with an amendment, 35 ticker lines and 6 overheard lines for the amended version. Conditions on a law now take `passed`, `amended`, `unamended` or `failed`. TK106 was about the wrong bill (it plays for BI32 and described BI31) and was rewritten. |
| 2. How to Play | Amending a bill, Promising your vote, Where parties stand on a topic (HT45 to HT47). |
| 3. Vote requests | One visitor question for each of BI71 to BI74 (VQ1445 to VQ1448). |
| 4. Vote swings | The missing lines for BI51 (Flipped to Pass) and BI52 (Flipped to Fail). |
| 5. Party voices | 1,026 lines (OC rows): every party that argues a topic has its own attack, gain and block on it. |
| 6. Tour answers | 66 answers for the last 22 topics (TC154 on): all 70 can come up. |
| 7. Kept votes | The Word Kept card and item (C71 to C76, SH45 to SH50). |
| 8. Broken promises | Six more scenes (EV171 to EV176), two each for the three vote kinds, five in all for each. |

All text is Claude's draft; `design/review/FOLLOW_UP_REVIEW_2026-12-24.md` lists what to look at. Rulings are in `CANON_RULINGS.md` section 19. New tests: `test_word_kept.gd`, `test_party_voices.gd`, and three in `test_law_gate.gd`.

## Topic lines on the wrong side, and two scandals (2026-12-24, Cameron)

| What | Change |
|---|---|
| TP64 | Four opponent lines moved to the side they argue for; one reworded. |
| TP69, TP70 | Nine lines said Yezo Heritage Party sees help for the Ainu as a threat, against its Library page and its position on both topics. Reworded to argue from the proposal, with the two lines that leaned on them. One TP70 line that argued for the other side reworded. |
| EV139, EV140 | The Labor Federation's scandals come only when BI58 or BI59 passes as written (an amended law costs the Federation 1 standing, not 15 or 10) and the player voted Aye. Before, a player who voted Nay was accused of voting for repeal. |
| After Law | May end with `aye` or `nay`, on scenes, events and levels (`LawGate.VOTES`). |

Two new tests in `test_law_gate.gd`. The new wording is Claude's draft.

## Allies advise the side the player took (2026-12-24, Cameron)

A member on the player's own side says Ally lines, and most of those written for a topic assumed the player supports it. All 1,278 on the 70 topics and 408 on bills were read. On the topics and BI70 to BI74, 585 lines are now marked **Ally For** and 50 **Ally Against** in the Side columns of Opponent Cues, and are heard only by a player on that side. A plain Ally line still fits either. Where no line of the topic's own fits, the shared ally lines speak, so nobody falls silent.

Four ally lines (TP42, TP43, TP45, TP46) belonged to another topic or named the wrong person and were reworded; the new wording is Claude's draft. Code: `MemberStance.sides`, `MemberStance.SIDES`, the exporter's Side check and `tools/cue_coverage.py`. New test in `test_member_stance.gd`. The list with each line's side as read: `design/review/ALLY_LINES_2026-12-24.csv`.

## Matching ally lines for the other side (2026-12-24, Cameron)

Each of the 635 ally lines marked for one side now has a counterpart for the other: 585 new **Ally Against** lines and 50 new **Ally For** lines, on the 70 topics and BI70 to BI74 (Opponent Cues OC14234 to OC14868). Each keeps the style and move of the line it answers and argues from the topic's own case for or case against. All are Claude's drafts: `design/review/ALLY_LINES_ADDED_2026-12-24.csv` lists them beside the lines they answer.

## Alignment bars and the Tokyo trips: outline (2026-12-24, Cameron)

Proposal only, nothing built. Cameron's spec, mock-up and content package for the international alignment bars were assessed against the code, and his four rulings recorded: an extreme's unlock starts only when its bill passes; a country pays the party only after the first visit; one international moment every three weeks; Tokyo is 4 hours each way, with the delegations moved to 18.11.19 and 19.02.18. `design/proposals/ALIGNMENT_BARS_TOKYO_OUTLINE_2026-12-24.md` outlines steps 1 to 3.

## Tokyo trips on weekends, content approvals and the team's catch-up (2026-12-24, Cameron)

Documents only.

- **Flights:** out on a weekend from Sapporo, a full work week in Tokyo from Monday, home the next weekend. Each flight uses up its weekend. A bought ticket works at any time, so a declined seat is never lost. The build outline follows this rule.
- **Approved:** Ayane Kirihara (also as an opponent in the Tokyo debates; she never gives her view on unification), all 17 topics, both bills, the four sites and the eight gifts. Changed: no exact figures in TP73, no past trials in TP77, TP86 and TP87, BI76 starts at 43 Aye, 46 Nay, 12 abstaining, and moment MO031 is now critical of how Yezo handles the northern islands. Recorded in `design/CANON_RULINGS.md` section 20.
- **For the content team:** `design/proposals/CONTENT_TEAM_CATCHUP_2026-12-24.md` covers the rulings, the voice, ID blocks and columns, and the scenes and events each trip still needs.

## The Japan–Yezo bar, the International page and trips to Tokyo (2026-12-24, Cameron)

Steps 1 and 2 of `design/proposals/ALIGNMENT_BARS_TOKYO_OUTLINE_2026-12-24.md`. How they work: `design/GAME_SYSTEMS.md`, "Alignment bars and trips abroad".

- **Bars:** six new tabs, weekly drift and pay, one piece of international news every three weeks (40 moments with ticker and overheard lines), a card in the new week's report and the International page.
- **Trips:** tickets, the flight from the End of Week card, the International page or Sapporo Super Station, a full week in Tokyo, the flight home, and nothing from home reaching the player there.
- **Tokyo:** four sites with 8 activities, 100 lines and 12 milestones, Ayane Kirihara as a person met there, and a gift hall with eight gifts.
- **Changed from the package:** the Tokyo ticket no longer says "two hours of sky" (the flight takes 4 hours), and line VL1411 follows the new MO031.
- **Cameron's answers:** the ticket stays at 120,000円; the register and the tea move the bar once a week each, so the Per Week column of Venue Activities now works.
- **Fixed:** the milestones of the Cafeteria and the Gardens were never given, because those visits were not counted.
- **Not yet in:** the Tokyo levels, Ayane as an opponent and visitor, the invitations and trip stories. Pictures still to draw: `OFFICE_TOKYO`, `TOKYO_PARLIAMENT`, `TOKYO_CORRESPONDENTS`, `TOKYO_CAUCUS`, `TOKYO_STATION`, Ayane, the ticket and the eight gifts (the ticket borrows the plane ticket's icon).

Tests: `test_alignment_bars.gd`, `test_trips.gd`, and the click tests `international` and `trip`. The new wording is Claude's draft.

## Five more cities: Washington, D.C., Lima, Rome, Beijing and Singapore (2026-12-24)

The content team's five-regions package, assessed, fixed and imported. The file, what was changed on the way in and what waits: `design/proposals/five_regions_2026-12-24/README.md`. How it works: `design/GAME_SYSTEMS.md`, "Alignment bars and trips abroad". All of it is draft wording for Cameron.

- **In the game:** 15 topics with 15 levels and 30 rooms, 30 trip scenes, 20 sites, 20 gifts, five local characters, 60 pieces of international news, five more bars with their pay by party.
- **Waiting:** the 10 extreme topics and the 10 bills (BI77 to BI86). They have no lines yet, and the game cannot yet start something when a bar reaches an extreme.
- **New in the game:** a scene that opens on the first landing in a city; the fly-home card leads to a scene that still waits; answers and won rooms move a bar, and the briefing and win report say so; Office Hours in a topic level asks that topic's own questions.
- **Default for Cameron to confirm:** tickets to the five cities are sold from 18.11.12, like Tokyo's.
- **Fixed with it:** everybody on the Area Characters tab had lost their Japanese name since 2026-12-18 (a column title in the workbook had been overwritten); a sentence that ends in "Washington, D.C." no longer ends in two periods; one test left the player at the District office for the test after it.
- **Pictures still to draw:** an Office backdrop and four sites for each city, the five characters, 20 gifts.

Tests: `test_trips.gd`, `test_names_with_the.gd`, and the click test `trip`, which now flies to a second city and plays its story.

## Bars from day one, flights from the station, and no more "base towns" (2026-12-24, Cameron)

- **Alignment bars** move from the first day of a run, visited or not. This replaces the rule that a bar rested until the first landing. A country still pays only after the first visit, and one country has news every three weeks, taking turns (both Cameron's answers). The new week's report gives a card to each country the player has been to or that is in the news, and one shared card, a line each, to the others.
- **Flights** leave from Sapporo Super Station: a Flights card with a button for each city, the plane icon and the plane on its track, as the private car works. The End of Week card's button leads to the station, and the International page tells about the flights but no longer starts one.
- **Wording:** 14 lines that said "base towns" now speak of communities that host US military bases, and two more in the same scene no longer assume the player's district hosts one. All in `tools/workbook/archive/day_one_bars_2026-12-24.py`; Claude's drafts.

Tests: `test_alignment_bars.gd`, `test_trips.gd`, and the click tests `trip` (one flight tapped, one pulled), `international` and `travel`.

## Cities open one by one, two gifts each, and the city's own character leads its rooms (2026-12-24, Cameron)

- **Tickets** go on sale two weeks apart: Tokyo 18.11.12, Washington 18.11.26, Lima 18.12.10, Singapore 18.12.24, Rome 19.01.07, Beijing 19.01.21. The Flights card lists the cities in that order.
- **Gifts:** two for each city, one to keep and one to use up. Sixteen shop rows were cut, six of them Tokyo's; a saved game that held one simply loses it.
- **The city's own character** has the first seat in all 22 rooms with opponents that are not press rooms, speaks first on the way in, and comes first in the five Office Hours. They had no seat in nine of those rooms and were drawn by chance in the rest. For the nine rooms they have 405 new lines (Claude's drafts), and in six of them two people speak on the way in again.
- **Pictures:** one drawing of each local character now serves for the debates, the Office Hours and the places in the city, and a city's office picture also stands behind its trip scenes. `design/ART_CHECKLIST.md` lists the file names.

Tests: `test_trips.gd`, `test_stage_transition.gd`. The workbook changes: `tools/workbook/archive/city_leads_2026-12-24.py`.

## New faces on a second trip (2026-12-24, Cameron)

- **Fixed:** when a room has too few people of its own office, the seats are filled by those the player has met least. They were drawn blind, so a second trip to a city could seat the same visitors again. Someone who has already asked about the room's bill or topic now waits until everyone else has, however well the others are known from elsewhere. Both apply at home too.
- **Office Hours abroad:** nine people for each of the five rooms instead of five. The twenty who joined are people from Yezo already in the game, each with a question on the room's topic. Each city's own character has a second question.
- **Watching lines:** ten more for each gallery and street of the five cities (100). They had 6 or 7, all heard in the first hour.
- **The guide:** how many people a city needs and how to write them (`design/CONTENT_GUIDE.md`, "A city abroad"). The seven new Area Characters for each city are asked for in `design/proposals/five_regions_2026-12-24/README.md`, with their IDs reserved (VEN16 to VEN57).

All new wording is Claude's draft. Scripts: `tools/workbook/archive/city_second_visits_2026-12-24.py`, `city_visitors_2026-12-24.py`. Tests: `test_trips.gd`, `test_offices_content.gd`.

## Forty-two people for the cities abroad (2026-12-24, Cameron)

Seven new Area Characters for each city, Tokyo too (VEN16 to VEN57), so each has eight. Names, Japanese names, titles and looks are Claude's drafts for Cameron to approve; nobody shares a name with anyone already in the game. A person with no picture stays hidden from players, so nothing shows until the art exists. They speak the overheard lines already written. Script: `tools/workbook/archive/city_people_2026-12-24.py`.

## Canon of the five cities and the open drafts settled (2026-12-24, Cameron)

Cameron answered twenty popup questions; the answers are in `design/CANON_RULINGS.md` sections 14, 21 and 22. What changed in the game (129 cells, `tools/workbook/archive/cameron_rulings_2026-12-24.py`):

| Change | Where |
|---|---|
| Ainu-language radio is a full hour twice a week, hosted by elderly speakers. The topic is now about training younger reporters to join and follow them | TP70, LV213, about 60 debate lines, 5 room questions, VQ780 |
| No real town is named as having lost its bank | TP109, 7 lines |
| A thin Ethics Office is what critics say, not a fact | TP108's Case Against |
| Two Amendment Debate lines in Cameron's words | OC12321, OC12324 |
| EV153 in two sentences | Events |
| The 42 people in the cities marked approved | Area Characters |

New papers: the content team's request for the next three batches (`design/proposals/CONTENT_TEAM_REQUEST_2026-12-24.md`) and the list of what each numbered provision says (`design/review/PROVISIONS_FIVE_CITIES_2026-12-24.md`).

## The bars' extremes: folders, donor groups and emergency motions (2026-12-24, Cameron)

Built from `design/proposals/BAR_EXTREMES_OUTLINE_2026-12-24.md` and Cameron's answers in it. **Nothing shows in the game yet:** the twelve rows of the new Bar Extremes tab are switched off until the content team's batch 2 is in.

- **A bar at Friction or Conformity brings a folder.** Taking it up opens a topic level and a bill level. Passing the bill stops the bar's weekly drift, and a donor group pays 15,000円 in Funds and 15,000円 for the campaign each week to a player who voted Aye.
- **Back at 50, the government overturns the law** by an emergency motion: announcement, whip, vote. The country's general levels can be played again at once; the extreme ones wait for the next folder.
- **Said on screen:** the International page (a warning near an extreme, "At the extremes", "It no longer drifts from week to week"), the briefing, the vote screen before and after, the new week's report, and the Library's page of an overturned law.
- **Workbook:** the Bar Extremes tab, the Bar Effects column on Law Effects, the event Trigger `Bar Extreme`, two Balance rows, 26 sentences (Claude's drafts). Script: `tools/workbook/archive/bar_extremes_2026-12-24.py`.
- **Fixed with it:** on a vote's result, the Nay and Abstain counts printed on top of each other when both were small.
- **Content team:** table 2D of `design/proposals/CONTENT_TEAM_REQUEST_2026-12-24.md` asks for the twelve motions (36 scenes, 12 motions, 72 party rows).

Tests: `test_bar_extremes.gd`, `test_vote_meter.gd`, the click test `bar_extremes_test` (they use a made-up country, `tests/bar_extreme_country.gd`).

## Tokyo's two trips and the extremes of Japan, the USA, Peru and Italy (2026-12-25, Cameron)

Six files of the content team, with the parts of the Japan and five-region packages they build on. Scripts: `tools/workbook/archive/tokyo_and_extremes_2026-12-25.py` and `tokyo_and_extremes_answers_2026-12-25.py`.

| Part | In the game |
|---|---|
| **Freshman trip** (invitation 18.11.12) | LV218 to LV220, nine scenes, for everyone |
| **Committee trip** (invitation 19.02.11) | Three levels and eight scenes for each protagonist: LV221 to LV232 |
| **Ayane Kirihara** | OP160 as an opponent and VI199 as a visitor. She has the first seat in every Tokyo room but the press |
| **The extremes** of four countries | TP86, TP87, TP91, TP92, TP96, TP97, TP101, TP102, BI75 to BI82 with their amendment rooms, the folders, and what follows. **Switched off** until the emergency motions arrive |

- **New column:** Protagonist on Decision Scenes (blank means everyone). A city may have two arrivals if they are for different people or different days.
- **An event that gives an item says so** on its result card ("Tokyo Plane Ticket added to your inventory").
- **Drafted by Claude:** 16 floor-debate questions (S13200 to S13215), which the packages left out, and shorter forms of six player lines.
- **Changed in the packages:** 15 Office Hours answers that pleased two organizations at no cost please one; ten question themes, so that the party's activists and Steering Committee keep the taste Cameron gave them; EV263's first choice no longer promises a vote that nothing would record; the first name on each bill's two-name visit list (Lyosha Morozov in all eight) gave way to the second.
- **Cameron's rulings:** `design/CANON_RULINGS.md` section 24, among them "craftspeople" and not "makers".
- **Still missing:** `design/proposals/CONTENT_TEAM_MISSING_2026-12-25.md`.

## Twenty pictures for the city people (2026-12-25, Cameron)

VEN10 to VEN29: the six hosts, and everyone for Tokyo and Washington. The people hidden until they had a picture now show there. The hosts' opponent and visitor versions (OP160 to OP165, VI199 to VI204) use the same picture in every mood until their own are drawn (`data/art.json`, `character_aliases`). Four people changed to match their picture (`design/CANON_RULINGS.md` section 24; `tools/workbook/archive/city_people_pictures_2026-12-25.py`). Still to draw: VEN30 to VEN57.

## Full gate on the Tokyo trips, the extremes and the pictures (2026-12-25, Cameron)

The unit tests, the click tests and the text sweep passed. Three data-step checks failed and were fixed: the exporter's follow-up count stopped with an error when no protagonists were loaded (only its own self-test does that), and the tables in `design/economy/` were older than the import, which failed two checks. No game file changed; every check in the data step was rerun and passed.

## Lin Yuxuan's Japanese name is 林雨萱 (2026-12-25, Cameron)

Changed on the Visitors and Area Characters tabs, because 宇軒 is usually a man's name. The reading (Rin Uken) stays the same. The Japanese font was cut again to hold 萱.

## The extremes switched on, the emergency motions, and what comes after a law (2026-12-25, Cameron)

Five new files of the content team, in the later copies Cameron sent as a zip the same day (`tools/workbook/archive/china_singapore_motions_echoes_2026-12-25.py`).

| Part | What came in |
|---|---|
| China and Singapore | TP106, TP107, TP111, TP112; BI83 to BI86 with an Amendment Debate each (ST890 to ST893); LV261 to LV264 and LV268 to LV271; their folders (DS176 to DS179) and results |
| Emergency motions | BI87 to BI98, each with an announcement, a whip and a vote (EV330 to EV365). **All twelve rows of Bar Extremes are on.** The announcement opens from the bar, so its After Law cell is blank |
| After a law | 470 events, 32 Decision! scenes, 1,013 ticker lines and 1,220 hallway lines for BI01 to BI98. 32 older ticker lines now say `unamended`, because those bills have a line of their own for the amended law |
| Around a topic | 448 ticker lines and 448 hallway lines |
| Lines already in the game | Speaker Namu's four results (EV309, EV311, EV312), a few visitor and opponent lines, and the team's own sixteen floor-debate questions (S13200 to S13215) in place of Claude's drafts |

**New rule: the talk of the day** (`scripts/rules/DailyTalk.gd`, `scripts/run/RunTalk.gd`). Five open topics and five undecided bills a day have their lines play (Balance: Talk: Topics per Day, Talk: Bills per Day). The words `topic` and `pending` are new conditions for ticker and hallway lines only.

The exporter no longer counts a follow-up as a price when it looks for a choice that costs nothing. Changed in the files: Yū Teo's and Lin Yuxuan's names and pronouns. New tests: `test_daily_talk.gd`, and `test_bar_extreme_rows.gd`, which plays every extreme from its folder to the motion.

## EV464 about women again, and the lines of TP06 play (2026-12-25, Cameron)

- **EV464** ("The Last Line of the List", after the Candidate Gender Parity Act) has the team's own first sentence back: "There are three new women on your party's list". The genderless-text test allows that one word in that one event.
- **TP06** (the fast-track permits): its four news lines and four hallway lines join the talk of the day once the event "The Minister's Remark Reaches the Press" (EV152) has come, whatever the player answered. Before it, nobody knows of the idea. The rule holds for any event-only level with a topic (`RunTalk.is_out`).

## Library milestones, rumor triggers and a cleanup pass (2026-12-25, Cameron)

**Library milestones.** The nine milestones of Browse the Shelves (VM36 to VM40) and Ask the Reference Desk (VM85 to VM88) were never given: the desk counted its uses without looking for a milestone, and the shelves were not counted at all. Both pay now, on the milestone card. **Browse the Shelves counts once a day**, because it is free and has no limit; uses of the desk before today are counted, but a milestone already passed is not paid later.

**Rumors and scandals nothing fired.** Every hand-made claim has a trigger now, and a test checks it:

| Claim | What it says | What fires it |
|---|---|---|
| H02 Scandal! | A message shows the player knew of the leak | The Rumor! H01 (the leaked vote count) left unanswered for two weeks grows into it. New form in the Rules row `accusation_triggers`: `H01>H02` |
| H03 Rumor! | A colleague rolls their eyes at the party line | EV116 "The Whip Counts Heads", choices B and C |
| H04 Scandal! | A colleague's donation box at a party dinner | EV46 "An Invitation to the Party Fundraiser", choices A and B |
| H05 Rumor! | The district office's sign-in book shows no visit in weeks | A week that ends with Constituency support under 10 (Rules; the 10 is Claude's default) |

**Cleanup.** 31 Text rows, seven unused functions, three unused values and 21 MB of old pictures are gone; what was kept, and why, is at the end of `design/CLEANUP_CANDIDATES.md`. Script: `tools/workbook/archive/rumor_triggers_and_cleanup_2026-12-25.py`.

## The Library's Places section, and "Friends," in the guides (2026-12-25, Cameron)

- **Places.** The Library accepts pages with Category `place` and shows them under their own heading (Text `codex.category_place`). There are no pages yet, so players see no change: a heading appears only once a page is found. How to write one: `design/CONTENT_GUIDE.md`, after "Library Documents".
- **"Friends,".** `VOICE_AND_TONE_GUIDE.md`, `FLOOR_DEBATE_VOICE.md` and `NEW_CHAT_STARTUP.md` still said every Appeal line opens "Friends,". They now follow the 2026-12-17 ruling: most lines, not all. No line in the game changed.

## Library pages, places and the first year of the Sapporo Stage (2026-12-25, Cameron)

From `CoP_Library_and_Stage.xlsx` (`tools/workbook/archive/library_stage_import_2026-12-25.py`). Rulings: `design/CANON_RULINGS.md` section 26.

| Part | What came in |
|---|---|
| Law pages | The twelve emergency motions (LD302 to LD313), the CPTPP amendment and the CPTPP motion (LD314, LD315) |
| Places | Four districts and 20 landmarks (LD316 to LD339), each opened by one overheard line (VL3478 to VL3501) |
| Sapporo Stage | 41 events from 18.10.05 to 19.09.24 (SE02 to SE42) |

**Fixed on the way**

- **Overheard lines never opened a Library page.** Only lines heard at the Cafeteria and the Gardens did, so 42 pages already in the game could not be found (Yaerou Hall, the profiles of ministers, the lists of past ministers, the old parties), and none of the new places could. Every way of hearing a line now goes through one function (`RunVenues._line_heard`), Sit and Listen at the Stage included.
- A line marked Once and heard at Sit and Listen no longer comes back.
- LD01 and LD03 ("Placeholder text.") had lost their DRAFT note in a merge on 2026-12-09 and showed to players. They are hidden again.
- When a result has a law page and a history page (the CPTPP motion), the record of the vote shows under the law page only.
- A performer with no line of their own (the Winter Crane) no longer shows an empty pair of quotation marks.
- Changed in the content: SE27 is read on 19.05.01 itself, so its new era "began" at midnight; Ume Oho's line about the Winter Crane's performance (VL1054) is heard in winter only.

## The Winter Crane speaks, and the last placeholders are written (2026-12-25, Cameron)

| Part | Change |
|---|---|
| SE16 | "The Long White Night" is 冬の鶴「長き雪の夜」 (a long night of snow) in Japanese; 白夜 means the midnight sun |
| The Winter Crane (VEN08) | A man (Gender M), with seven lines of his own (VL3502 to VL3508), heard on his days at the Sapporo Stage |
| LD01 | "The Parties of the National Assembly": the six parties, their seats and who governs. Found from the start |
| LD03 | "Yezo by the Years": a short timeline from 1945 to September 2018. Found from the start |
| SE01 | "The Season Opens", 18.10.01 to 18.10.03, with Ume Oho |

All wording is Claude's draft. The two pages use only facts already in the Library. Script: `tools/workbook/archive/winter_crane_and_placeholders_2026-12-25.py`.

## Tokyo wears its own look (2026-12-25, Cameron)

From the mock-ups "City looks abroad". During a visit the city's look replaces the player's own style on every screen, and the player's style comes back when they land in Sapporo. Tokyo is built first, for Cameron to review; the other five cities keep the player's own style until theirs are built.

| Part | What it does |
|---|---|
| City map | Where a visit is lived from: the player lands on it and comes back to it from every room. The alignment bar, the four places as neon signs, Choose a Level and Fly Home. "‹ Office" opens the Office page with all of today's buttons |
| Places, gifts, levels, level preview, landing scene, new week, Fly Home, results | The same facts and buttons in Tokyo's colors, fonts and lit frames |
| Battle | The mock-up's layout: the room across the top, the question, a straight support bar with a flag, energy lamps, the hand, and Inventory, Details and End Turn side by side |
| Battle figures | The Rules row `city_battle_figures`: `chest_up` (the mock-up) or `full` (whole figures), to compare |
| Rooms | Three pictures (hall, TV studio, night office) for every room there, chosen by the kind of room. Drawn from the mock-ups; a painted file with the same name replaces one |
| Fonts | Tilt Neon, Zen Kaku Gothic New and Zen Maru Gothic (all free for commercial use). Their long vowels (ō, ū and the others) are built from each font's own letters by `tools/build_city_fonts.py` |
| Appearance and the two-finger look change | Say that the city's look is on until the player is home |

**New columns:** Regions: Look, Hall Picture, Media Picture, Caucus Picture. **New rows:** about 80 `city_tokyo` rows in UI Styles, one Rules switch, seven Text rows (drafts). No rule, number, card or party color changed.

**Picture files a painted version can replace** (`assets/backgrounds/`): `CITY_TOKYO_HALL.png`, `CITY_TOKYO_MEDIA.png`, `CITY_TOKYO_CAUCUS.png` (the three rooms), `CITY_TOKYO_SKYLINE.png` (the window), `CITY_TOKYO_MAP.png`, `CITY_TOKYO_GROUND.png` (behind every page) and `TOKYO_STATION.png`.

**Differences from the mock-ups:** the ways back keep their words ("‹ Office", "‹ Map") instead of a bare arrow; the station does not show a free overheard line, because People Watching costs an hour for one; the menu stays inside Details; the opponent's move keeps their party's color.

## Rome, Washington, D.C., Lima, Beijing and Singapore wear their own looks (2026-12-25, Cameron)

The other five cities of "City looks abroad", built like Tokyo: the same facts, buttons and layout on every screen, each city in its own colors, fonts, frames and pictures. The player's style comes back in Sapporo.

| City | Look | Support bar | Energy |
|---|---|---|---|
| Rome | Torn parchment on travertine, inscription capitals, Roman numerals | Bricks | Coins |
| Washington, D.C. | Banknote green on cream, double lines, engraved rosettes | Engraved lines | Stars |
| Lima | Cream cards on plum, gold and teal frames, woven bands | Woven diamonds | Woven diamonds |
| Beijing | Red lacquer, gold and blue, door studs, snow on the frames | Gold studs | Lanterns |
| Singapore | Pastel shophouses, thick green lines, Peranakan tiles | Tiles | Tiles |

| Part | Change |
|---|---|
| Battles | The close-up (chest up) in every city: the Rules row `city_battle_figures` stays `chest_up` (Cameron) |
| Beijing's seasons | Snow in winter only (Cameron): blossoms, falling petals and fresh green hills in spring, green hills and leaves in summer, golden hills, persimmons and ginkgo leaves in autumn, and no snow on the frames |
| Passing messages | Abroad a line such as "this card does not discard anything" stands on a small panel, so it reads over a daylight picture |
| Press conferences | The icons of the people listening have their room again when a question is shown (they were cut in Tokyo too) |
| Long names | Take two lines before they shrink |

**New rows:** about 610 in UI Styles (five looks), the look and room cells of five Regions rows. No rule, number, card or party color changed. Script: `tools/workbook/archive/five_city_looks_2026-12-25.py`.

**Picture files a painted version can replace** (`assets/backgrounds/`, PNG), for each of `ROME`, `WASHINGTON`, `LIMA`, `BEIJING`, `SINGAPORE`:

| File | What |
|---|---|
| `CITY_<CITY>_HALL`, `_MEDIA`, `_CAUCUS` | The three rooms: hearings and debates, press and TV, small meetings |
| `CITY_<CITY>_SKYLINE` | The view on the Office page and the landing |
| `CITY_<CITY>_MAP`, `_GROUND` | The city map; what lies behind every other page |
| `<CITY>_D` | The gift hall or street |
| `CITY_BEIJING_…` and `BEIJING_D` with `_SPRING`, `_SUMMER` or `_AUTUMN` at the end | Beijing without snow: media room, caucus room, skyline, map, ground and street |

**Fonts** (all free for commercial use, licenses beside them): Cinzel, Shippori Mincho B1, Playfair Display SC, Bungee, Noto Serif SC and Righteous, with their long vowels added by `tools/build_city_fonts.py`. Playfair Display SC and Righteous reserve their names, so our changed copies are called City Engraved and City Shophouse.

**Differences from the mock-ups:** Beijing's small panels are blue with cream words instead of cream, so gold and red words read on them; Washington, D.C.'s title takes two lines beside the dome.

**Tests:** `tests/test_city_looks.gd` checks every ink against its paper in every city (4.5 to 1), and that snow lies only in its seasons.

## The last 28 city people, pictures for the 18 places, and two opponents (2026-12-26, Cameron)

- **VEN30 to VEN57 have their pictures**, so all 42 people of the six cities can now show. Each file was cropped to the figure (plus 2 pixels) and imported lossy at q90 like the other character art. Uploads carry faint see-through dust out to the edge of the canvas, so the game's own trim cannot find the figure: **crop every new character picture on import.**
- **The 18 places abroad show their city's own room drawing** (hall, media room or caucus room) until they are painted, instead of a colored block: `background_stand_ins` in `data/art.json`, read by `ArtLoader.background_path`. A picture with the place's own name takes over by itself.
- **OP149 Kana Higuchi and OP151 Yuka Hattori use DI39 and CB61** until their own pictures are drawn (`character_aliases`).
- **Fixed:** in Tokyo the light behind a long title stayed on one line while the title took three (`NeonGlow` now copies the wrapping and the line spacing).
- **Fixed in the tests:** `test_decision_scenes` and `test_events` start from a new game, because an alignment bar left at an extreme by an earlier test made its folder the event that was due.

## Older pictures cropped, and descriptions that match the pictures (2026-12-26, Cameron)

- **270 pictures of 126 people cropped to the figure** (226 MB to 188 MB on disk): opponents added since 2026-12-20, VEN10 to VEN29, and some visitors, accusers and area people. The faint dust round each figure is cleared. Where a person has several poses, every pose keeps the same share of the canvas above and below, so nobody grows or shrinks from one pose to the next.
- **Every drawn character has a description from the picture**: age, hair, clothes, what they carry (556 people). On Area Characters it is the "Look:" in the Note (187 people; Cameron's own short notes are untouched). Opponents, Visitors, Accusers, Staff, Campaign Staff and Player have a new last column, **Look**; a row that borrows a picture says whose. The column is for people: the exporter does not read it and the game never shows it. Script: `tools/workbook/archive/looks_from_pictures_2026-12-26.py`.
- **73 pictures that disagree with a name, gender, title or age, or that have a drawing fault,** are listed for Cameron in `design/review/ART_FLAGS_2026-12-26.md`. Nothing was changed for them.

## The 73 flagged pictures checked one by one (2026-12-26, Cameron)

- Every picture on the list was opened by itself at full size and compared with its row, and the drawing faults were looked at close up in the original file. **62 stand, 3 can be read either way (OP124, AC14, AC64), and 8 had nothing wrong** (AC18, AC42, SF24, CS01, VI66, VI117, VEN36, VI65). `design/review/ART_FLAGS_2026-12-26.md` is rewritten to match.
- **Added:** a second possible brand mark (three stripes on AC23's shoes) and garbled words on VEN23's name badge.
- **Eight descriptions corrected** in the workbook: DI06, VI58, VI106, VI117, VI120, VI180, CA08, VEN23.

## Two pairs of people have the right pictures (2026-12-26, Cameron)

- **Naoko Yamazaki (CB19) and Masato Okada (CB33) had each other's picture.** Cameron confirmed it; the two files and their descriptions are swapped.
- **Meridith Tanner (VI190) and Konrusan Mizushima (VI191) too:** Meridith has the dog, Konrusan the cap, as on DI23 and DI21. Swapped the same way.
- **CB37:** the stray line on the briefcase is gone; nothing else in the picture changed.
- **VEN54:** Cameron's new picture (silver watch, gray wrist wrap, no gray shape by the apron tie), cropped like the others, with the description to match.
- **VEN19:** Cameron's new picture, with the whole lunch tray in view, cropped the same way.

## Genders back on the right people (2026-12-26, Cameron)

- On 2026-12-17 an uploaded workbook had Area Characters in another order, and the Gender column was merged by row number, so 26 people had somebody else's gender and 14 had lost their own.
- **Corrected by Character ID (34 rows):** 14 put back; CB70 is M, and DI06, DI09 and DI11 are F, as drawn; 16 cleared (CB45, CB46, CB55, CB56, CB58, CB59, CB69, DI19, DI21, DI50, DI64, DI83, DI84, DI85, DI86, VEN02), so the game says "they" until Cameron fills them in. Six that were right by chance stay. Script: `tools/workbook/archive/genders_put_back_2026-12-26.py`.
- **Review of the whole picture work:** compared with the workbook from before it, only the Look, the Note (its Look) and the Gender cells changed. Of the 303 character pictures touched, 302 have the same visible figure pixel for pixel (VEN54 against Cameron's new upload), and CB37 differs only along the briefcase edge. Twenty-eight names are drawn more than once; none has a crossed picture now.
- **Rule:** an uploaded workbook is merged by ID, never by row number.

## Nesakyu Suzuki, 16 genders and a new VEN19 (2026-12-26, Cameron)

- **SF08** is now Nesakyu Suzuki (name and biography). CA06 keeps the name Aoi Suzuki. The Japanese name, 鈴木ねさきゅ, is recorded in `design/CANON_RULINGS.md` section 28; the Staff tab has no column for Japanese names.
- **Genders:** Cameron gave the 16 that were blank. VI191 Konrusan Mizushima is the same person as DI21 and got the same value.
- **VEN19:** Cameron's third version, with the boot sole whole, cropped like the others.

## Written ages follow the pictures; a shorter list of art flags (2026-12-26, Cameron)

- **Cameron's rule:** when a picture and a written age clearly differ (an elder drawn as a young adult), the text changes, not the picture.
- **Reworded, as drafts:** VI32 Yoshiko Tanabe is a Youth Wing Officer, not a Party Elder, with four lines changed (VQ71, VQ757, VQ758); the biographies of SF20 Haruka Kamikawa and SF21 Ari Inamu no longer need ten or more years of work. Script: `tools/workbook/archive/ages_match_the_pictures_2026-12-26.py`. The nine city people already described the picture. The gray-haired elders stay.
- **Art flags:** `design/review/ART_FLAGS_2026-12-26.md` is rewritten: 4 to fix, 6 small faults, 8 to confirm, 13 names against the picture. Seven earlier flags are withdrawn (DI15, DI20, VI131, AC21, OP118, VI28, VI44).
- **Canon:** yen and US dollars are both in use in Yezo; VI44 is a pastor (`design/CANON_RULINGS.md` section 28).

## Every art flag ruled on, and 12 more genders (2026-12-26, Cameron)

- **Genders:** VI41, VI52, VI60, CB05, CB38 and DI08 are women; VI32, VI58, VI78, VI116, CB53 and DI26 are men; DI02 stays they. Their history was traced back to the first row and the first picture: no name and no picture was ever swapped.
- **VI32 is the Party Elder again,** with the original lines. Cameron gave him that title on 2026-11-10 together with this picture; "Youth Wing Officer" (the section above) is withdrawn.
- **VEN17** is titled Wine Reporter (it said Wire Reporter). **OP79's** description says mouth tattoo, not mask.
- SF20's and SF21's biographies are approved.
- **Art flags:** 5 left to fix, 2 for a later quality pass, and a list of settled ones that must not be flagged again (`design/review/ART_FLAGS_2026-12-26.md`).

## The last five flagged pictures are fixed (2026-12-26, Cameron)

- New pictures from Cameron for AC17, DI18 and AC23 (no brand marks on the shoes), CA19 (函館市 reads correctly) and VI45 (a whole cane tip). DI18, AC23, CA19 and VI45 cropped like the others; AC17 already fills its file.
- DI18's description now says black cleats. No art flag is left to fix; VEN23 and AC28 wait for a later quality pass.

## Pictures of the 18 places abroad, test starts, and the campaign's build outline (2026-12-26, Cameron)

- **Pictures:** Cameron's paintings of the three places in each of the six cities are in, compressed like the other backgrounds. They show on the city map, at the top of the place's page and behind the people overheard there; the battle rooms are separate files and did not change.
- **Test starts:** the New Game screen has a fourth row, **in test builds only**: Day one, Election behind, close or ahead. Each opens the run on the morning of the first Campaign Open (21.11.30) with a pretend player's numbers, votes, van and staff, and closes what the skipped years would have settled. The rows are `data/test_starts.json` (hand-written); the code is `scripts/run/RunTestStart.gd`; tests in `tests/test_test_starts.gd` and the New Game click test.
- **The safety net** is earned at a committee score of 70, was 75 (Balance, Selection Threshold Safety Net).
- **The strategy bot** can work the Campaign Office (`PLAYTEST_CAMPAIGN=1`) and reports what the committee would decide. 165 weeks end the day before the first Campaign Open.
- **Outline, nothing built:** `design/proposals/CAMPAIGN_BUILD_OUTLINE_2026-12-26.md`, with Cameron's eight rulings. Hand It Out is now Senkyokā Drive.

## The race and The Count: five rivals, six areas, and an Election Day that can be lost (2026-12-26, Cameron)

- **Rivals.** Twenty people in a new Rivals tab, five for each protagonist, from the parties Cameron named. Names, strengths and words are Claude's drafts. They rise and fall all term, and their order with the player shows on the Reputation page and in the Campaign Office.
- **Areas.** The content team's 24 areas and 144 sites are in two tabs of their own. Each area has a warmth that cools a little every day of the campaign; the four Campaign Office actions now ask which area they are for.
- **The Count.** On Sengoku no Hi the six areas report one by one with their reasons, and strength plus Momentum is measured against the rivals. A district lost without the safety net ends the run.
- **Prices.** The van costs 200,000 yen (was 500,000), and 2,500,000 yen in the campaign fund earns its full 10 points of strength (was 25,000,000).
- **Art.** Word Kept cards and icons, two office pictures each for the Capitol and the District (a scene wears either), and two activity icons.

## The street games: Streetside Speech, Senkyokā Drive and Hitting the Pavement (2026-12-26, Cameron)

- **Three games, two kinds of outing.** A stand (one a day, all year, one hour) is played as Streetside Speech or Hitting the Pavement; the van's drive goes out once a day during the campaign. Drives follow Cameron's lengths: two sites for each hour.
- **From the content team's package:** 28 kinds of site, 245 street questions, times of day, and weather by season, each in its own tab. Three new items (tissues, posters, hand warmers) with placeholder icons.
- **The van's tiers** decide the load and the longest drive. The first van does 1- and 2-hour drives.
- **Measured with a simulated player:** a careful stand warms an area by about 10 to 17, a well-packed one by up to 25; a matched drive by 10 to 20.
- **Setting:** More time on the street doubles every countdown.

## Last Call, the freeze and The Host Remembers (2026-12-26, Cameron)

- **Last Call:** from the Banners date the player can push up to three bills; one that becomes law before the campaign counts double in the halls.
- **The freeze:** for the 12 campaign days no level built around a bill can start. One already open is set aside with half of its finished rooms and goes on after the election.
- **Halls:** organizations invite the player and recall up to three laws, liked or disliked. A win warms an area at the next campaign. The hall has 10 turns, so it opens at 30: with 15 an opening deck never won in 20 trials.

## Pledges and the debate (2026-12-26, Cameron)

- **Pledges:** the party names a bill and the player may add two; each warms an area, and all are judged at the next election (+1 kept, -2 broken).
- **The debate:** one evening from the middle of the campaign against the strongest rival, five turns, with a moderator who names a suit each turn. Worth -3 to +3 Momentum; a clear win costs the rival 3 strength.
- **An empty chair costs 1 Momentum** on Election Day, and the invitation says so. **Van upgrades** cost 600,000円 and 1,200,000円 (were 1,500,000円 and 3,000,000円). Both are Cameron's answers.
- **Rivals tab:** three suit columns, which decide the card art and lines of a rival in the debate. The twenty rivals have no portraits yet.
- **How to Play** has six new pages about the campaign, and the Election Strength page says what it decides.
- **Rule for the debate:** the moderator asks only for Earnest, Emotional, Appeal or Data Driven, and only for suits in the player's deck (Rules tab, `debate_moderator_suits`).

## Arena language (2026-12-26, Cameron)

- **Cameron's language pass is in** (`CoP_Arena_Language_Pass.xlsx`, matched by ID): room and stage became **arena** in the game's own words and in heated lines. Three cards are renamed: "Work the Crowd First", "Bring the Arena to Its Feet" and "Tell the Crowd What It Wants".
- **Level is now gauntlet**, and in a city abroad **expedition**. Two Text rows (`grammar.abroad_words`, `grammar.abroad_keep`) say which words change abroad and which lines keep the home words.
- **A meeting is not an arena.** The briefing counts "4 arenas, 1 meeting, 1 vote". The start button says "Enter the arena" only when the gauntlet opens with a card fight, and the button after a stop names what comes next.
- **No crowd in small rooms.** The new Private Wordings tab lists what a line for a crowd becomes there; the Rules row `private_room_types` lists the small rooms. A Policy Study is not a small room (Cameron). Used for opponent, player and transition lines.
- **Influence is now gravitas** where it means swaying a vote.
- **Reasons on the record** read "victory (Town Hall)", "defeat (Town Hall)" and "meeting (Office Hours)".
- Code, data columns and IDs still say level and stage.

## Home laws and topics that move a country's bar (2026-12-26, Cameron)

- **35 effects** from `CoP_Level_Bar_Effects.xlsx`, its High and Medium rows: 14 home bills, three home topics (TP49, TP50, TP53), a second country for seven city topics and the four strategic laws, and the CPTPP vote. The 17 Low rows are left out (Cameron).
- **A home topic counts once a game**, whichever side is argued; the briefing says when it has counted. City levels and the levels at the extremes count every time.
- **Four emergency motions** (BI89, BI90, BI95, BI96) give the second country its points back.
- **Two countries in one cell** are read correctly, and the briefing names them in one line: "If it passes: China–Yezo Alignment +4, USA–Yezo Alignment -2."
- **Balance**, from a separate model of 26 weeks: a player who pushes the USA or China down reaches Friction about 8 to 10 times in 100, against 6 today.
- **Waiting for a ruling that day, and given with the icons (next section):** TP35, BI48, BI06, BI68, BI72.

## Icon chips for countries and parties (2026-12-26, Cameron)

- **A country's change is now a chip beside the organizations' chips**, not a sentence: the result of an arena, the vote's result, an event's result, a law's page, and the vote screen before the vote ("If it passes"). The briefing's organizations card has a "Countries" part with what moves each.
- **Parties have icons** on the Parties tab, a party's own page, the Reputation overview and the card that offers an amendment. The International page shows the country's icon.
- **Twelve icons to draw**, on the Assets tab and in `design/review/ART_NEEDED_2026-12-26.md`: one famous building for each country (`BR01.png` to `BR06.png`), the initials on the party's color for each party (`PT01.png` to `PT06.png`). Until then a labelled square stands in.
- **Five rulings applied:** the chip plant (TP35) moves the USA and China by 1 each, the camera bill (BI48) China +1 and USA -1, the three bills on workers from abroad (BI06, BI68, BI72) Singapore +1 and Peru +1. 18 home bills move a country now.

## Two home topics: boats without names, and dollars in the reserves (2026-12-26, Cameron asked for drafts)

- **LV272 Boats Without Names (TP113):** nightly Coast Guard patrols off Nemuro and Kushiro, or talks with Beijing first. Town Hall, Press Conference, Committee on War. In support China -2, in opposition China +2.
- **LV273 (TP114):** the currency reserves; turned around the same day on Cameron's ruling (next section).
- **Everything in them is a draft for Cameron:** 468 spoken lines, 29 questions, news, hallway talk, tour answers, which organizations gain and lose, and where each party stands. The words are in `tools/topic_specs/home_patrols.py` and `home_reserves.py`.
- **Not decided for him:** how large the reserves are. No line says.

## Half the reserves in yen, and "fabricator" (2026-12-26, Cameron)

- **LV273 is now Half the Reserves in Yen (TP114).** Cameron's ruling: the reserves are in US dollars today, and the proposal requires at least half in yen. In support USA -2 and Japan +2, in opposition the reverse. The party positions are his. All 234 lines, the questions and the tour answers were rewritten for it; the organizations changed sides with the proposal and wait for his review.
- **The semiconductor plant is a fabricator** in everything written for TP35 (65 cells). LV176 is now "Siting a Semiconductor Fabricator", its arenas "Hearing on the Semiconductor Fabricator Site" and "Town Hall on the Semiconductor Fabricator".
- **For the next voice and tone check:** arena names shortened until they read oddly (`design/VOICE_AND_TONE_GUIDE.md`, "To do at the next check").
- **A slip from the first draft of the two topics, put right:** three of their questions carried the theme "Compromise", which only Party Activists like, and one "Position". Together they changed two organizations' favorite styles (Party Activists stopped liking Duplicitous, and BO01 stopped liking Earnest). The four questions have other themes and both organizations are as they were. `tools/content_tests.sh` now also runs the tests about parties, which it had skipped.

## Long arena names scroll, and the news strip stands still (2026-12-26, Cameron)

- **A long arena name scrolls above a fight** instead of ending in "...". The plate stands still and only the words move: they rest two seconds so the beginning can be read, slide at the news ticker's speed, and come round again. A name that fits does not move. `TitleScroll`; the rest and the gap are "Stage Title: Rest Seconds" and "Stage Title: Gap" in the Balance tab. Office Hours, visits, trades and the Floor Vote put a long name on a second line, as before.
- **The Office news strip:** in Woodblock the paper block travelled with the words over a dark band. The strip itself is the paper now. The other styles and the cities already stood still.

## Butsutou neutral on the patrols, the reserves in dollars in five older lines, three rivals renamed (2026-12-27, Cameron)

- **LV272 (TP113):** Butsutou is neutral on the patrols and has three new lines for it. The other party positions, and the organizations of LV272 and LV273, stand as drafted.
- **The reserves:** five lines about Japan and the USA (TP79, TP91, BI77) now say that the reserves are in dollars today. The amounts are in flux, so characters may argue about how much is held, and no line gives a fixed size.
- **Rivals:** RV05 is Tadahiko Horinouchi (was Kimihito Saionji), RV14 is Shigemasa Tachikawa (was Masamune Kitabatake), RV20 is Wataru Sakuraba (was Wataru Amamiya). The other 17 names stay.
- **Party icons:** Cameron's six badges (`PT01.png` to `PT06.png`) replace the lettered squares on the Parties tab, the party pages, Your Record and the amendment card. Forty-six pictures are left on the list of what is needed (`design/review/ART_NEEDED_2026-12-26.md`).

## Party names on a wash of their color, no "(your party)" tag, country icons on Reputation (2026-12-27, Cameron)

- **Party names** stand on a see-through wash of the party's color with blurred edges, in place of the near-black or near-white plate: the Parties tab, the Office header, the new-game picker and the battle's Details. The letters are in the page's ordinary ink, because letters in the party's own color could not be read on a wash of the same color. `PartyLabel`; the strength and the blur are "Party Name: Wash" and "Party Name: Blur" in the Balance tab.
- **No tag for your own party:** "(your party)" on the Parties tab, ", your party" on a country's page and "(yours)" on the leaders' strip are gone, with their three Text rows. Your own party's leader still stands first in the strip.
- **Reputation, Overview:** the International card shows each country's icon beside its name (a labelled blue square until it is drawn).

## The six cities' looks at home, and a battle view button (2026-12-27, Cameron)

- **Earned, never sold:** the looks of Tokyo, Washington, D.C., Lima, Rome, Beijing and Singapore can be worn at home. Each is free once alignment with its country reaches 100 ("City Look: Alignment Needed" in the Balance tab), and is kept for the rest of that game even if the number falls. The Office says when one is earned; the country's page and the Market's Office styles say what is still needed. An older save whose bar has already reached 100 gets its look when it is loaded. New Game does not offer them.
- **A city always takes over:** during a visit the visited city's look replaces whatever is worn at home, another city's look included.
- **Sapporo's skyline in each look:** Step out at home shows the Coliseum of Parliament, the tower and the Super Station in each city's style (`design/home_skylines/`). Beijing has one for each season. Claude's drawings; a painting can replace any of them.
- **At home it reads as home:** no city name, no Fly Home, home places on the map, every home place name in the sign fonts, and the usual corridor between arenas. Words keep clear of the glowing or heavy edges of buttons, and a party name that falls to a second line loses its leading dot.
- **Battle view:** Administration, Display, has a button between Close up and Full view. It works in all nine looks, at home and abroad, and is remembered on the device. Until it is pressed the cities' looks use close up and the other three full view, as before.
- **Fixed on the way:** the two-finger hold that changes the look now says the look's name (it was blank).

## The six country icons (2026-12-27, Cameron)

- Cameron's drawings `BR01.png` to `BR06.png` replace the blue squares wherever a country's alignment is shown: a crane for Japan, an eagle for the USA, a vicuña for Peru, a wolf for Italy, a panda for China and the Merlion for Singapore. They take the place of the famous buildings first planned. Forty pictures are left on the list of what is needed (`design/review/ART_NEEDED_2026-12-26.md`).

## City looks at the District office and at hosted dinners (2026-12-27, Cameron)

- **Step out at the District office** shows hills, low roofs and a shrine gate in the look the player wears, not Sapporo's landmarks (nine more drawings in `design/home_skylines/`).
- **One way back:** the station, the Library, the campaign office and the meal choice use the same short "Map" button as every other place while a city's look is worn.
- **The dinner's list of organizations** fills the width of the page in every style.
- Hosted dinners were checked from the invitation to the result in all six looks and needed nothing else.

## Cameron's wording for the city looks and two topics (2026-12-27)

- **An earned look is a surprise.** The Market lists a city's look only once the player has it, and a country's page says nothing of it before. The Office tells the player when one is earned, in Cameron's words. The six descriptions are short moods ("Neon and rain.").
- **LV272 (patrols):** both cases are Cameron's own. About **three hundred** nets are cut a season (it was thirty), also in the cues and in the Beijing trip's two choices. No line says any more that one owner was found and paid; four lines that leaned on that case argue from due diligence and proof.
- **LV273 (reserves):** both cases are Cameron's own. The reserves are held **primarily** in dollars, not only.
- The travel click test read the old "Go in" wording for a briefing whose button says "Enter the arena"; it reads the Text tab now.

## Fixes from the full gate and from Godot 4.8 (2026-12-27)

- Cameron opened the project in Godot 4.8. One script used only for testing (`audit/tests/staff_rubric_run.gd`) did not parse; it does now. All 1,011 scripts now load in 4.8. (Our checks run in 4.5.1, where four files of the GUT test add-on do not load; the game does not use them.)
- The full gate found LV273's XP bonus at 15 where the rule for Tier 1 levels gives 14 (fixed), the economy tables out of date (refreshed), and a test that still expected long arena names to be cut (they scroll since 2026-12-26; the test asks for that now).
- Clearer names for 62 arenas are proposed in `design/review/ARENA_NAMES_2026-12-27.md`; nothing is changed yet.

## Arena names say what and where (2026-12-27, Cameron)

Cameron found the drafts too generic ("the town", "the lake") and asked for names that are specific.

- **Town halls** are "Town Hall on <the subject>, <the place>". The place is a real one that the topic is about ("Rokkasho Village Office"), or one in the player's own district from the Places tab ("Port of Wakkanai" for one protagonist, "Ishikari Bay New Port" for another). `{place:harbor}` in a Stages name does this; `DataDB` fills it and the exporter checks that every protagonist has that kind of place.
- **Every other arena** names its subject in full. "Study Session on", "Policy Study Session on" and "Policy Study on" are all "Policy Study on".
- **His rulings:** the casino (LV187) has several lakeside candidates with Lake Utonai in Tomakomai leading, also in BI25; carbon storage (LV186) is under Yezo's harbors, the player's own among them; the congestion toll (LV165) is for Chūō Ward in Sapporo and the streets around Aomori Station.
- **Reserves:** "held primarily in dollars" replaces his ruling of December 24. Eleven spoken lines that said "only", "none" or "the whole reserve" follow it.
- **Fabricator** replaces "plant" in 12 written texts about semiconductors.
- **Political changes:** models and dependencies are outlined in `design/proposals/POLITICAL_CHANGES_2026-12-27.md` (proposal only).

## The political story assessed (2026-12-27, Cameron)

Documents only. Cameron's story baseline for 2018 to 2024 is recorded in `design/CANON_RULINGS.md` and checked against the data in `design/proposals/POLITICAL_STORY_PLAN_2026-12-27.md`: what fits, what clashes, how votes would follow members who change party, a sketch of the election system, six phases and sixteen questions. The earlier outline said the four protagonists were not among the 101 named members; they are, and it is corrected.

## Test version: seats and bill votes after an election (2026-12-27, Cameron)

The smallest version that shows it, for test builds only. A fifth test start, "New Assembly" (21.12.13, the day after the election), opens with the Frontier Party at 22 seats, Keizaijiyuutou at 28 and Butsutou at 21; the other three parties keep theirs. Each party keeps its typed Aye, Nay and abstain proportions on every bill, amended votes included, at its new size (`scripts/rules/SeatChange.gd`, `DataDB.seat_the_assembly`). The seats are saved with the run (`GameState.assembly_seats`), a new game goes back to the workbook's, and a law passed before the election keeps the count it passed with. Laws, bills and levels of a normal game are unchanged, and no election moves seats yet. The seats are in `data/test_starts.json`; `tools/seat_test.tscn` prints all 98 bills before and after (`design/review/SEAT_TEST_2026-12-27.md`). Not in it: members changing party, new parties, a new government, and a bill in progress across an election.

## Test version: new members take a side (2026-12-27, Cameron)

- **Votes after an election (test builds only).** A party that wins seats keeps every old vote, and each new member votes Aye or Nay, never abstaining: by the party's side; with no side, as the larger of its Ayes and Nays; with those equal, Aye, then Nay, and so on. A party that loses seats keeps its proportions. Nothing limits how many old members abstain. With the "New Assembly" seats, 9 of 98 bills start on the other side (6 before this change) and 38 pass by themselves (35 with today's seats).
- **Recorded, not in the game:** the values of twenty parties, drafted sides for First Heritage Alliance, Democracy Reform Club and Yezo Vitality (`design/review/NEW_PARTY_SIDES_2026-12-27.xlsx`), and Cameron's list of who moves to which party (`design/reference/members_story.tsv`, `design/CANON_RULINGS.md` section 31). The plan's section 11 measures the elections again with eight members crossing to the Frontier Party.

## Tsujikonō, the Oxford comma, and the pending story beats (2026-12-27, Cameron)

- **Tsujikonō** with the macron, for Tama and Yunan: 19 workbook cells. It corrects the ruling of 2026-12-07, and `test_canon_names.gd` now fails the build on "Tsujikono" and "Tsujikonou".
- **The Oxford comma** is a rule for all content (voice guide section 2, information standards). `tools/voice_audit.py` has a new code, OXFORD, for floor, whip, and card lines. Older lines are not changed yet.
- **Story beats** wait in `design/STORY_BEATS_PENDING.md`: the change of government and the parties, and six more from Cameron. None is in the game.
- **Elections:** the rule for how votes follow a party's seats goes to `main` with the "New Assembly" test start. An election in a normal game still moves no party's seats.

## Yezo in October 2018: 29 Library pages (2026-12-27, Cameron)

- **LD340 to LD368** say how Yezo stood before the new Assembly's first vote, subject by subject. Each opens when the player overhears its line (VL3517 to VL3545, drafts). Corrected on the way in: three hundred nets, reserves held primarily in US dollars, fabricators, no word on carbon storage, and Cameron's rulings on the earthquake and the port leases.
- **The CPTPP is signed and not ratified.** Eleven lines that spoke of declining to sign now speak of ratifying (BI51, LD314, EV728 and one choice, five news lines, VL2514, and one vote cue).
- **The Iburi earthquake was in September 2018.** The news line that said "years since the quake" is reworded.
- **The card panel** was checked in the game's own fight engine: `design/review/HELD_DOCUMENTS_2026-12-27.md`. No card has changed.

## The Oxford comma in every line, and where the Coast Guard may board (2026-12-27, Cameron)

- **2,268 commas in 2,188 workbook cells**, Cameron's own lines included at his word: cues, bills, topics, events, news, Library pages, choices, and buttons. A grammar parser found the candidates and each one was read before it was changed. Pairs ("the pay and the pension"), names (Committee on Ethics and Prosecution), and phrases such as "won or lost" are untouched. Working notes and picture descriptions that players never see were left alone.
- The one list the code builds itself (the organizations a staff member is close to) takes the comma too when it has three or more.
- **The Coast Guard** boards foreign boats at sea under authorized circumstances, and otherwise mainly at port (`design/CANON_RULINGS.md` section 32; LD345).

## District casework: 55 events, and a tourist who is no longer on stage (2026-12-27, Cameron)

**EV870 to EV924** are in the game: 47 chance events about the ordinary requests that reach a district office (noise, chairs, snow, a lost cat), and 8 follow-ups. They come from Cameron's casework package, revised around his edits to its Overview tab.

| Part | What changed from the package |
|---|---|
| Cameron's edits | Carried through choices, results, prices, and follow-ups. "Ask for pictures" gives District awareness |
| Prices | 30,000円 at most (the package went to 60,000円). The Taxpayers' Alliance minds spending above 10,000円 |
| Frequency | Weight 4, about one in three of the chance events early in a game |
| Places and seasons | Each district's own town hall, harbor, and hospital. No month or season that could be wrong |
| Organizations | A lead is named in the story or left blank. Penalties for organizations outside the scene removed or explained |
| Claims | H15 (office funds paid a private business's bill) from EV883, EV884, and EV889; H16 (a call about a job) from EV914. Family parties and youth teams bring no claim (Cameron's ruling, `CANON_RULINGS.md` section 33) |

Every line before and after, and a verdict on each of the 100 ideas, is in `design/review/CASEWORK_AND_IDEAS_2026-12-27.xlsx`. None of the 100 ideas is built.

**Fix.** Niamh Gallagher (CA52, a tourist) was listed as "on stage today" at the Sapporo Stage beside Akahime (VEN05), and Watch the Performance could pick the tourist. The code took anyone with days and months at the Stage for a performer. Now only the VEN people perform; Niamh is in the audience and can still be overheard.

## Cards, first batch: Cool Off, six repairs, and opponents tuned to match (2026-12-27, Cameron)

**Set aside on 2026-12-28: none of this is in the game.** It waits with the card revision proposal.

- **Cool Off.** A turn with at least one card played, and none that adds a gaffe, lowers the gaffe meter by 1 when it ends. The End turn button says so before, a notice after, and How to Play explains it (HT10).
- **Six cards:** C01 gains 5 (was 4); C03 costs 2 (was 3); C11 costs 0 (was 1); C12 also gains 1; C52 and C54 no longer add a gaffe.
- **Seven cards** (C09, C18, C30, C38, C47, C48, C51) pay their audience bonus from 30% of the arena, not 50%.
- **Fifteen cards** no longer name an audience they never used. A test keeps it so.
- **C68 is Let Your Voice Break** (was Words from the Soul).
- **Opponents** attack and gain 2 more in every tier: one Balance row, Opponent Move Bonus. The opening deck wins 82% of the bot's fights (80% before the batch), and gaffe-heavy decks win far more than they did.
- **Not done, at Cameron's word:** the seven trims, any change to attack cards, and The Law You Carried. Answer the Accusation is an outline only (`design/proposals/ANSWER_THE_ACCUSATION_2026-12-27.md`). The measurements are in `design/review/CARD_REVIEW_2026-12-27.md`.

## The card revision saved as a proposal (2026-12-28, Cameron)

Suit identities with one signature condition each are approved, and all 70 cards are drafted to fit them. The work is **on hold** behind Cameron's playtest issues, and none of the draft is in the game. Everything needed to pick it up is in `design/proposals/card_revision_2026-12-27/PROPOSAL.md`.

## Playtest batches 1 to 8 (2026-12-28, Cameron)

| Batch | What was reported | What changed |
|---|---|---|
| 1 | A cue said "Null" | 42 opponent lines have no written reply; the other person now has the last word (`StageTransition._reply`) |
| 1 | `{staff}` shown with nobody hired | It was never filled in. It is now the first hired person's name, or "a National Assembly staffer" at the Capitol and "a party staffer" elsewhere |
| 2 | "The House" for the National Assembly | 139 lines say Parliament or the National Assembly; the two voice guides say so too |
| 2 | Floor votes without the floor | The 14 "Floor Vote:" scenes show the National Assembly floor |
| 3 | Amendment icons hidden by the color | One line of text, then clear icons with the change under each (`OrgChip.clear`) |
| 3 | Party names on the vote screen | Removed under the leaders |
| 4 | Icons too small | One rule for every organization, party, audience, and country icon (`IconSize`): never under the Balance row Icon Size: Smallest (96), and they follow the text-size setting. Nothing lies over an icon that has no change to show |
| 4 | A ticket and a car that could not be pressed | A gauntlet with two trips asked for two tickets. One ticket now pays for one trip and the rail pass takes the other; the briefing says which. The words on the buttons no longer run out of them |
| 4 | "From the opening split" | Removed from both lines that said it |
| 5 | The Credibility card | Suggestions only: `design/review/credibility_mockups_2026-12-28.png` |
| 6 | White blocks behind text | Gone in Woodblock. Ink on paper is plain; words straight on a room picture are light with a thin dark edge (`TextHalo`). The see-through cards stay |
| 7 | The yen sign | 84 visitor choices now say 30,000円, and the exporter refuses the yen sign |
| 7 | The new week report | "Party Opinion Changes" (party icons, changes, and the dues line), "Drift in Organizations' Opinion", and the countries as icons. Every icon shows only the change; a tap gives the name and where it now stands. New saved field: `party_opinion_week` |
| 8 | The discard line | "Selected 0 of 1 card to discard." |
| 8 | The reporter's organization shown twice | Only the name and title now |

## Travel by direction, Credibility as bars, and the 42 replies (2026-12-28, Cameron)

| What | How it works now |
|---|---|
| Travel in a gauntlet's briefing | One row for each direction ("To Akeno Shinmachi", "Back to the Capitol") with the rail pass and every kind of ticket held, and how many are left. Each is chosen on its own (`Travel.trip_modes`, `RunOffices.level_travel_rows`). The line about travel at the top shows only when there is no ticket to choose |
| Credibility (Upkeep) | One bar with a mark where a Rumor! and a Scandal! can be answered, then a bar for each group beside its suit. A tap opens the group: the cards played, and its organizations as icons (`CredibilityCards`). Slips and Blunders! sits directly above and no longer says when the next check comes |
| The travel slider | No words in the box with the train, car, or plane: the card around it says where, how long, and by what. A flight that cannot be taken says why on a line under the slider. The card's heading is the destination ("To Akeno Shinmachi"). Left alone for 3 seconds (Balance row Travel Swipe Hint Seconds), the train hops along its track and bounces back |
| Namu at a floor vote | "Speaker of the National Assembly" on the 14 floor-vote cards and on the scene before a floor vote (`OpponentDisplay.title_in`): the event's Speaker Title is shown when the person holds that post |
| Suit colors | Taken from the card templates: Earnest straw gold, Emotional cherry pink, Appeal wave blue, Data Driven shoji wood, Divisive castle stone, Duplicitous ninja night. The venue screens' suit names use the same colors |
| Hours | A choice that costs hours needs room for the event's own hours too; the button still shows only the choice's |
| Missing replies | All 42 opponent lines have a player reply (drafts for Cameron) |
| The Office behind a card | The page kept its plain list of buttons behind the whip's Directive and other cards. It is dressed first now. Each refresh also left an empty grid that pushed the page up; it is removed |
| The news strip | Removing the white blocks had left Woodblock's strip with words the color of the strip; the strip is paper again |


## Quality of life, first batch (2026-12-28, Cameron)

Cameron chose the ten "do first" items of `design/review/QUALITY_OF_LIFE_CHECKLIST_2026-12-28.xlsx`. Eight are built; two wait for his word.

| Item | What changed |
|---|---|
| Text size | The default stays Normal; only the smallest print grew (Balance `text_size_smallest`, 32) |
| Cut-off words | A pop-up card is the right height from its first frames, and text longer than the screen fades with an arrow (`EdgeFade`) |
| Blank screens | Text grows, then the page's pictures take what is left (`RoomFill`): places, station, and tracks. A short briefing shows its first arena. Who Goes and the Inventory are pages of cards with portraits and descriptions |
| The whip's Directive | Starts on the first Monday at least 7 days after the CPTPP vote (Rules `directive_after_scene`, Balance `directive_wait_days`) |
| End turn | Names the energy left and asks once before wasting it; a switch in Administration |
| Gauntlets list | Filters: Fits my hours, Bills, Topics, Not yet won. The search box is paper with dark words. "27 hours" stays on one line |
| People not drawn yet | A dark figure in the party's color with the name (`StandInFigure`), in place of a file name |
| One way back | Outline only: `design/proposals/ONE_WAY_BACK_2026-12-28.md` |
| Wording | Before-and-after table for approval, nothing changed: `design/review/WORDING_REVIEW_2026-12-28.xlsx` |

New Text rows are drafts for Cameron. "This office" was planned as a filter and left out: the list already shows only the office the player is at.


## Sixty wordings, one way back, and four-digit years (2026-12-28, Cameron)

| Item | What changed |
|---|---|
| Wording | All 60 rows of `design/review/WORDING_REVIEW_2026-12-28.xlsx` are in the workbook (about 167 Text rows): hours written out, refusals without a final period, "Not enough work hours", three How To Play pages corrected and one added (HT57, the whip's Directive) |
| One way back | "‹ Back" at the bottom left and the main button at the bottom right on every page of the shared frame (`FrameBar`). It goes back one step. The top line holds only the title and the numbers. The Gauntlets list at home and the older small windows are not changed yet |
| Dates | YYYY.MM.DD everywhere a date is shown (`WeekCalendar.date_label` writes them all, the Library's found dates and the saves included). `parse_date` and the exporter read both 2018.10.15 and the workbook's older 18.10.15, so no cell had to change |
| Staff Assignments | The first quality-of-life batch had squeezed the pictures in the task boxes; the words there are 28 (Balance `text_size_office_box`) and the pictures are back to their size |
| Living Office pins | A long name keeps to one line and widens its pin; "Office Management" used to sit on top of the words "Front desk" |

New Text rows are drafts for Cameron.


## Back at the bottom left on the older windows too (2026-12-28, Cameron)

| Item | What changed |
|---|---|
| Older windows | The Gauntlets list, End of Week Payments, Fire, New game, Abandon, the whip's details, and every other window on the plain panel: "‹ Back" at the bottom left, the main button to its right (it used to sit above Back), in the same place and look as the framed pages (`Overlay._dress_foot`) |
| The arena's Details page | Its Back was at the end of the text; it stays in view at the bottom left now |
| Campaign Office | Choosing an organization or an area had a second Back inside the page; the one at the bottom left does that job now, and returns to the actions |
| Gauntlets list | Its scroll bar made the page wider than the screen, so its Back stood a little too far right; the foot is lined up with the screen |


## Short questions are pop-up cards (2026-12-28, Cameron)

| Item | What changed |
|---|---|
| Cards | End of Week Payments, Fire, New game (in Administration and on the title screen), Load a save, Undo, Abandon, End the work week, and "Saved game" (a save that cannot be read) are cards over the room (`Overlay.ask`); each was a few lines on an empty page. A tap outside closes the payments card, which is only read |
| Two answers at once | Backing out of "New game" and then loading a save (or the other way round) used to run both answers. Only the question on screen is answered now (`test_overlay_foot.gd`) |
| Dates | The question before a save is loaded wrote 2026-12-28 17:56:11; it is 2026.12.28 17:56 now, as in Administration |

## Voice review started: evidence file, guide 1.3 draft, and 12 pilot pieces (2026-12-28, Cameron)

Cameron asked for a plan to review the tone of all content, because many events, decisions, rumors, and Office Hours replies are too short to tell a story. Documents only: no game text, data, or code changed.

| Item | What it holds |
|---|---|
| `design/proposals/VOICE_REVIEW_PLAN_2026-12-28.md` | The plan, the counts (half of 3,070 results are 19 words or fewer), eight waves, and Cameron's four answers |
| `design/VOICE_EVIDENCE.md` | Cameron's own lines, his edits beside the drafts they replaced, his rejections, what he kept, and a test of the guide |
| `design/VOICE_AND_TONE_GUIDE.md` 1.3 draft | Results are scenes of about 60 words (70 to 100 in Decision! scenes), humor in the setup only, three levels of wording (fixed, set shape, free), eight review questions, and word bans judged by context outside debate and card lines. The three short event models are retired |
| `design/review/VOICE_PILOT_2026-12-28.md` and `VOICE_PILOT_MARKS_2026-12-28.xlsx` | Eight events, a rumor, a scandal, and two Office Hours questions, rewritten on paper for Cameron's marks |

Approved but not built: a story column on the Claims tab. Nothing goes into the game until Cameron has marked the pilot.

## Full gate on the 2026-12-28 changes: four failures fixed, and a faster text sweep (2026-12-28, Cameron)

| Found | Cause | Fix |
|---|---|---|
| `draft_test` (click test) | It pressed the "Back" inside the Draft a Bill page, which the one-Back change replaced | It presses the one Back at the bottom left. The screen itself worked |
| Suit labels on venue tips | Emotional and Data Driven read at 4.3 to 1 in white since the suits took their card colors; our standard is 4.5 | `VenueViews.chip_colors` darkens those two labels a little; the Credibility bars keep the card colors. The test measures the letters really used |
| End of Week Payments box | Exactly 500 px tall since small print grew, against a limit of "under 500" | The limit is a quarter of the space (the old fault was about a thousand pixels) |
| TV debate test | On about 2 run seeds in 60 the moderator names a suit whose only card asks for a discard, which the test did not give | The test gives the discard. The game was right |

`OrgChip` no longer looks up an organization's ID among the parties, which filled the log with warnings. `tools/text_sweep.gd` does not draw the frames it only waits through: a style takes about 3.5 minutes instead of 13 to 18, and finds the same things. The 16 extra frames had been added earlier the same day.

Text sweep: 0 off-screen or letter-stacked texts in all three styles. After the fixes the failed tests and the screens they touch were run again, not the whole gate.

## Voice pilot, version 3, and the rules to rule on (2026-12-28, Cameron; documents only)

Cameron sent a second pass on the voice pilot (not his final word) with a list of in-universe names. It was checked line by line against the game: `design/review/VOICE_RULES_2026-12-28.md` says what was right, what was wrong, and which six rules wait for him. `design/review/VOICE_PILOT_2026-12-28_v3.md` and its marks spreadsheet hold the 40 pieces: 15 unchanged, 13 in the second pass's wording, and 12 new. The first pilot's mistake about the Ethics Office (it is canon) is noted at its top. None of the 72 proposed names is used. Nothing in the game changed.

## Voice pilot, version 4: Cameron's rulings applied, and the 72 proposed names in context (2026-12-28, Cameron; documents only)

Cameron ruled in popups: a person comes from a local group and the national name is used when the organization itself acts or the setup or follow-up names it; a funny event may stay in a result when it is what happened; his earlier length (about 60 words) stands; and all 72 proposed names go into a new pilot for his decision. `design/review/VOICE_PILOT_2026-12-28_v4.md` uses four of them in the scenes and shows the rest in a sentence each (63 fit, 9 need a second look). The spreadsheet has a tab for the pieces and one for the names. **No proposed name is canon until he marks it Yes.** The guide (section 2B) and the evidence file hold the rulings. Nothing in the game changed.

## The bin-pickup answer is a promise, and Yezo's Air Force is at Misawa (2026-12-28, Cameron)

"Press the city to restore daily pickup" (VQ475 D) cost nothing. It is now a promise: 2 hours within 48, for the Small Business Owners' Association, with a drafted text for when it is kept. Misawa holds both US forces and Yezo's own Air Force (`design/CANON_RULINGS.md`). Cameron also ruled on what follows the voice pilot: his marks, then six more scenes with their follow-ups, and the large rewrite only if no more than one of the six needs a rewrite.

## Story follow-ups no longer stop a trip abroad (2026-12-28, Cameron)

Cameron accepted the freshman delegation to Tokyo and could not fly: Dan's visit, the third scene of a campaign chain, was due that Friday. The review found the same cause behind 79 follow-ups at home (campaign chains, topic follow-ups, the chains at a bar's extremes, and each trip's own letter three weeks later); after the first tickets go on sale only the committee delegation's invitation (19.02.11), one dated event in 2027, and the Election Days have a real date.

| Clash | Cameron's ruling | Built |
|---|---|---|
| A follow-up stops a flight | It waits until the player is home | `RunTrips.needed_at_home` counts real dates only |
| The player is not told | Say who will wait | `RunTrips.waiting_at_home`; the flight card names each one |
| A follow-up stops a long level | Keep the ruling of 2026-11-23 | Nothing changed (`DecisionClash.mandatory_clash`) |
| A flight on the eve of the campaign costs six of its twelve days without a word | Warn, but allow it | `RunTrips.campaign_days_missed`, on the flight card |
| "A Mayor Asks Where You Stand on Housing" was open for five days | Two weeks | DS26 closes 19.03.17 |
| "A Test From Lumina" ran on while no call could be made | The clock stops abroad | `CampaignMoments.paused` |

Text rows `trip.waits_line`, `trip.challenge_line`, and `trip.campaign_warning` are drafts. The refusal spilling out of the plane's box in Cameron's photo was already gone: since earlier the same day that box holds no words.

## "Shōtengai" or "shopping street", never "arcade" (2026-12-29, Cameron)

82 cells reworded in the workbook: 67 player and opponent lines, five cells of one visitor question (VQ1300), and ten in events, a level's purpose, transitions, a Stage Question, a dinner option, and a Library page. "Browse the station arcade" (VA42) stays: it is Termini Station in Rome. The ruling is in `design/CANON_RULINGS.md` section 35 and `design/VOICE_EVIDENCE.md`. In the voice pilot the proposed name became Lantern Shōtengai Shopkeepers' Club, and the note on the three "lantern" names says what it means: they are easy to mix up.

## Voice pilot, version 5: Cameron's 13 rewrites read, the other 28 redone his way (2026-12-29, Cameron; documents only)

Cameron rewrote all 13 results he marked. `design/review/VOICE_PILOT_2026-12-29_v5.md` lists what his edits have in common, gives his scenes with only typos and grammar repaired, rewrites 27 of the 28 he left unmarked (EV903 B was already approved), and proposes 10 new names for the 12 he left blank. 58 local groups are canon (`design/CANON_RULINGS.md` section 36) and two were turned down. The humor rule changed: people in a scene may be funny, the narrator may not. Guide and evidence file updated. Nothing in the game changed.

## The voice pilot is in the game, local group names by district, and The Boss as a plot idea (2026-12-29, Cameron)

Cameron marked version 5 and gave six notes, now rules in `design/VOICE_AND_TONE_GUIDE.md` section 2B.

| What | Built |
|---|---|
| The pilot's 41 pieces | 8 events, 8 visitor replies, one kept promise, and the stories of R21 and S22, with typos repaired and the notes applied (`tools/workbook/archive/voice_pilot_2026-12-29.py` lists every change to his wording) |
| Their setups and follow-ups | EV923, EV783, EV694, EV924, and EV62 name the same people and groups |
| Local groups | A **Local Groups** tab (70 approved names) and the chip `{group:BO06}`; Text row `event.lead_group` (draft) on the event card |
| Rumors and scandals | A **Story (EN)** column on the Claims tab, shown under the claim |
| Titles and choices | 3 titles and 9 choices reworded (drafts) |
| EV14 | Arrives at the Capitol only: its elevator, lounge, and Assembly staff are there |
| The Boss | Beat 17 in `design/STORY_BEATS_PENDING.md`; one hint in EV782 D, by his choice. Not built |

**Two things the screenshots showed.** A 45-word visitor reply ran off the bottom of the screen and closed after four seconds: a long spoken line is now set smaller and stays up for its reading time (two Balance rows, drafts). The tag on every ordinary event read "SOMETHING COMES UP (the tag only)": a note from the wording table of 2026-12-28 that was copied in by mistake, now removed.

**The transfer station is in the player's own district (Cameron).** EV38 and EV62 no longer name Kitami, which is in no protagonist's district: the player's own town hall needs the site. A follow-up event now also names the same place as the event before it, as it already did with local groups.

## Voice review, wave 1: the Decision! scenes, broken promises, and six follow-up chains (2026-12-29, Cameron)

The first of the eight waves in `design/proposals/VOICE_REVIEW_PLAN_2026-12-28.md`. All of it is a draft for Cameron.

| What | Amount |
|---|---|
| Events with new results | 236 |
| Results rewritten as short scenes | 692 (median 19 words before, 87 now) |
| Setups reworded | 215 |
| Choice texts reworded | 383 |
| Left as they were | EV120 and EV149 (Cameron's own texts), and 17 broken-promise events already written as scenes on 2026-12-24 |

**The six chains** rewritten as whole stories: EV895 and EV921, EV579 and EV580, EV838 and EV839, EV711 and EV712, EV506 and EV507, and EV879 and EV922.

**Two things found on the way.** Too many scenes ended with an organization asking a question, so 39 endings now land on something a person does. And shorter choice texts had dropped the hint of who will mind, so 87 choices say it again ("..., though the growers will want to know why"). Hours are printed on the button by the game and are not repeated in the words.

**The tool:** `tools/voice_batch.py` shows, checks, and applies a batch of texts, and lists the events still to do. The batches are kept in `design/review/voice_waves/`. **For Cameron to mark:** 16 results in `design/review/VOICE_WAVE_1_MARKS_2026-12-29.xlsx`.

## Voice review: the remaining 593 events rewritten (2026-12-29, Cameron)

Every event that wave 1 had not reached is rewritten in batches 16 to 45 of `design/review/voice_waves/`: everyday events and train rides, the follow-ups of every law, the district casework, and the last long chains. All of it is a draft.

| What | How it stands |
|---|---|
| Results over 100 words | 115 cut by one to four sentences; 24 are left, all in the scene chains of wave 1 |
| Results still longer than the 60 to 80 words Cameron approved | Most of them: the middle length is 87 words, and 434 run over 95 |
| Voice | The later batches drift toward a whimsical narrator, stock last lines ("The Taxpayers' Alliance has asked..."), and favorite words (eleven, quite, rather). To be corrected from Cameron's marks |
| Leading organizations | 171 setups had lost the name of the group whose icon stands on the card; it is named again (`tests/test_event_leads.gd`) |

**For Cameron to mark:** `design/review/VOICE_ALL_EVENTS_MARKS_2026-12-29.xlsx`, ten results as they stand beside a plainer, shorter version. The visitor replies wait for those marks.

## Voice review: every event in the plain voice of Cameron's marks (2026-12-29, Cameron)

Cameron marked ten results in two versions and took the plainer one ten times out of ten: "Don't try to write humor or jokes ... Lean towards version B, with my notes, and I can punch up the lines later." All events were gone through again in 17 batches of 50, with the rules read again before each batch.

| What | Amount |
|---|---|
| Events gone through | 822 |
| Results rewritten | 2,986 |
| Setups made plain | 669 |
| Middle length of a result (declining aside) | 82 words (it was 23 in `main`, and 89 after the first pass) |
| Left as they were | EV120 and EV149, 17 broken promises, his marked pilot, and the results in his own words (`design/review/voice_plain/LEAVE.md`) |

**The voice in short** (`design/VOICE_AND_TONE_GUIDE.md`, 2B): every sentence names who acts and what they want, the problem is stated outright, each side answers with one clear complaint, and the outcome stays unfinished. Claude writes no humor in it; Cameron adds that himself.

**Two rules in the checks.** An event led by the voters says "your constituents" or "the voters in your constituency" and never "Constituency Voters". The follow-ups of the candidates' law (EV463, EV465 to EV467) may say "women", as EV464 does, and the people in them stay genderless.

The texts are kept in `design/review/voice_plain/`, and `tools/voice_batch.py` checks and applies them. All of it is a draft. The visitor replies, the claim stories, and the dinner and tour answers come next.

## Voice review: every visitor reply in the plain voice (2026-12-29, Cameron)

After "Merge and proceed with the visitor replies", every Office Hours question was gone through in 33 batches of 50, with the rules read again before each batch. The questions, the choices, and what each choice costs and gives are unchanged, apart from one wording (below).

| What | How it stands |
|---|---|
| Questions gone through | 1,632 (Cameron's two approved ones, VQ309 and VQ475, were left out) |
| Middle length of a reply | 32 words (it was 8) |
| Kept promises | rewritten as short scenes; the middle length for the third choice is 77 words (it was 9) |
| Choice wording corrected | VQ456 B says "the National Assembly" and no longer "Diet" |

**The rules for a reply** (`design/VOICE_AND_TONE_GUIDE.md`, 2B): two or three connected sentences from the visitor's own trade and worry, with a concrete detail that explains why the visitor is pleased or annoyed. A reply never repeats the choice back, unnamed people have no gender, and Claude writes no jokes. A kept promise tells what was in the way, what the player does, what comes of it, and who is still waiting.

**After Cameron's answers the same day.** Yezo has no counties: one choice (VQ460) and four debate lines now say sub-prefecture, town, or village. Seven questions about the port had the visitor quoting themselves by name ("Mr. Kikuchi says", asked by Kikuchi: VQ1322, VQ1326 to VQ1329, VQ1332, and VQ1333); they now quote the harbor master, the crew, or a supplier.

The texts are kept in `design/review/voice_replies/`, and `tools/reply_batch.py` checks and applies them. All of it is a draft. The claim stories and the dinner and tour answers come next.

## Voice review: claim stories, and dinner and tour answers (2026-12-29, Cameron)

After "continue with the claim stories and dinner and district tour answers", the last long texts of the review were gone through in the same plain voice. The choices, their costs, and what they change are as before.

| What | How it stands |
|---|---|
| Claim stories | 79 rewritten (R21 and S22, which Cameron approved, were left out) |
| Dinner and tour answers | all 401: the answer at the table or on the walk, and for 358 of them the kept promise |
| Middle length of an answer | about 40 words |
| Middle length of a kept promise | about 78 words |

**Two rules.** A claim story tells what people say and never states that the player did it. An answer at a dinner or on a tour names no guest by organization, because the player picks the guests and that person may not have been invited: residents, shop owners, servers, and "one guest" speak in place of them.

The texts are kept in `design/review/voice_hosted/`, and `tools/story_batch.py` checks and applies them. All of it is a draft. A test about a claim without a story now makes its own (`tests/test_accusation_run.gd`).

**Art lists refreshed.** `design/review/op_art_priority_2026-12-30.md` (opponents: 85 with nothing drawn, 9 with one borrowed picture) and `design/review/ART_NEEDED_2026-12-30.md` (40 other pictures needed, and what would be nice).

## Twelve more opponents drawn, and two of them in the District (2026-12-30, Cameron)

- **Art.** Cameron uploaded all six pictures for OP55, OP58, OP61, OP66, OP90, OP112, OP116, OP121, OP125, OP136, OP141, and OP143. Each was cropped to the figure and imported lossy at q90 like the rest. Bowed, kneeling, and fallen poses (OP58, OP66, OP90, OP116, OP121) keep empty space above them, so nobody turns into a giant when they lose. 83 of 165 opponents are now drawn in full.
- **DI89 Umiko Sagawatari and DI90 Aiko Fujiwara** (rows from Cameron's workbook) are met in the District in everyday clothes and poses of their own. They are the same people as OP121 and OP143, who keep their arena pictures. DI90's gender is filled in from OP143.
- **Look** descriptions written from the pictures for the twelve opponents and DI90 (drafts).
- The uploaded workbook differed from ours only in these two rows. The opponent list is `design/review/op_art_priority_2026-12-30.md`.

## Defeated pictures for the protagonists, sixteen icons, and two names (2026-12-30, Cameron)

- **The four protagonists have a "defeated" picture** in both outfits (`PC0#_defeated.png`, `PC0#_RED_defeated.png`), shown when an arena is lost; before, the game used the "damaged" one. Each was cropped to the figure, and the bowed and kneeling ones keep empty space above them, so the head stays the size it has in the neutral picture.
- **Icons** for the twelve gifts from the six cities (SH57 to SH83) and painted ones for the four street supplies, centered on a 512 x 512 square. The Shop tab's Icon column names the twelve.
- **SH76 is "Pastiglie al Limone"** (was Lemon Pastilles). Three gift descriptions follow their pictures: the Edo Kiriko Glass is blue and amber, the sweets come in a yellow box, and the kaya jam is golden.
- **Aiko Fujiwara** (Cameron's ruling): DI90 and OP143 had the English surname Fujikawa; the Japanese name 冨地原愛顧 stays, and the reading is "Fujiwara Aiko" like the other rows.
- OP55's guarding and damaged pictures stay as uploaded (Cameron).
- The list of art still wanted is `design/review/ART_NEEDED_2026-12-30.md`.

## News, hallway lines, places, and milestones in the plain voice (2026-12-30, Cameron)

Cameron marked 54 short lines (`design/review/VOICE_SAMPLE_PLACES_NEWS_DEBATE_2026-12-29_CMG.xlsx`). His marks are in, and the full sets were gone through the same way.

| What | How it stands |
|---|---|
| His 54 marks | in the workbook, with four small repairs of grammar (`design/VOICE_EVIDENCE.md`) |
| News strip | 1,598 lines read, 1,587 rewritten |
| Places and milestones | 72 texts |
| Hallway lines on laws and topics, and on the towns and the Library | 1,731 read, 1,720 rewritten |
| Player and opponent debate lines | only slips: 12 lines that began with "==>", and wrong capitals after "Friends,", "Neighbors,", and "Colleagues," (143 cells) |

- What each line is about, its side, its law, and when it appears are as before. Only the words changed.
- The hallway lines before VL1810 are people and small scenes, and were left alone.
- **Canon:** the Alliance Caucus building in Washington (`CANON_RULINGS.md` section 38).
- `tools/line_batch.py` shows, checks, and applies one-line texts; the batches are in `design/review/voice_lines/`.
- All of it is a draft.

## The stiffest stock debate lines of BI01 to BI50 rewritten (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron's choice: "Fix only the stiffest". The lines stay in play, and only the ones that read worst were reworded.

| | |
|---|---|
| Player lines | 14 for each bill (seven for each side), less the three that Cameron had already rewritten: 697 |
| Opponent lines | 5 to 11 for each bill, wherever the old sentence stood: 393 |
| Gone from the game | "Friends, we all want what is best", "Half measures are", "A rushed vote is for", "If we turn away from", "over tea may differ", "Every proposal has its quiet", "Try a plainer answer", "Say it simply, or not", "That is a trap", "Funny how your tune", and the others of the same kind |

- Each new line is about its own bill: who gains, who pays, the risk, or the middle ground. No jokes, no invented people, and no line keyed to a side it does not fit.
- Suits, verbs, and sides are as before. Only the words changed.
- The other stock lines stay as they are (about 8,100 cells whose first five words are on 20 bills or more).
- `tools/stock_batch.py` checks and applies them; the lines are in `design/review/voice_debate/`.
- All of it is a draft.

## Full gate after the voice review: bodies named the canon way, and two click tests (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)

The full gate ran 377 unit-test files, every click test, and the text sweep (184 screens, three text sizes, three looks, nothing off screen). Three checks failed.

| Failure | Cause | Fix |
|---|---|---|
| Twelve rewritten texts named a body by its topic ("budget committee", "defense ministry") | Claude's wording in the voice review | Committee on Finance, Committee on Government Administration, and Ministry of War, in 11 cells |
| `amendment_test` | Long spoken lines have been held for longer since 2026-12-29 (about 13 seconds), and the test waited 12 | The test waits 25 seconds. The game was right: a tap moves the line along |
| `party_plate_test` | It judged an icon by its middle shade, for whichever organizations the drawn opponent has, so gold icons with dark outlines failed on some runs | It now measures all 32 organization icons every time, and asks how much of each stands out from its plate |

`tools/content_tests.sh` now runs `test_canon_names.gd` too, so wording of this kind is caught before a merge.

## Shorter event results, kept promises, and news lines (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)

Cameron's choice: all three finishing passes of the voice review.

| Pass | Changed | How |
|---|---|---|
| Event results over 84 words | 703 results, median 87 words before and 78 after | The weakest sentence came out, or two were joined. Every organization whose standing moves is still named where it was |
| Kept promises from dinners and district tours | All 358 | Every one began "You promised your guests". Each now begins with what the player does, or with what was said on the walk or at the table |
| News strip lines with "says that" or "say that" | 674 of 676 | A plain statement, a short quotation, or a verb for what the person does (warns, objects, plans, asks). TK05 and TK147 are older lines and stay |

- Nine event results are still over 84 words: Cameron's own, and those he asked to leave.
- Only words changed: no costs, effects, or conditions.
- The batches are in `design/review/voice_plain/19_trims.txt`, `design/review/voice_hosted/05.txt`, and `design/review/voice_lines/tk_14.txt`.
- All of it is a draft.

## Four fixes from the gameplay review (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)

A fresh playthrough from a first launch found six things to fix first. Cameron chose these four; the spoken line covering the support bar and the result card is not built.

| Fix | Before | Now |
|---|---|---|
| **Buttons on a first launch** | New Game, then "Play as" with nothing changed, opened an Office whose buttons sat two screens below the picture (4 of 4 tries) | The page is laid out again when it is taller than it needs to be (`OfficeScreen._fit_portrait`) |
| **The Funds limit** | The briefing promised Funds that the limit then turned away, and only the Market said so. Kenshin Sako starts at his limit | A warning under the rewards says that none will fit, or how much will, before the player commits |
| **A yes that cannot be taken back** | "Tap again to end the turn" stayed ready for as long as the player did other things, and one stray tap ended the turn | The button waits two seconds, then asks. Turning to a card, the Inventory, or the Details takes the question back. The same wait is on the yes of every question card (Fire, New game, Load a save, Abandon, End the work week) and on Abandon when a gauntlet is resumed |
| **One gaffe from defeat** | Dark red words on a see-through dark plate | Light words on a solid plate, with colors of its own in each of the nine looks |

- New workbook rows: Balance "Commit: Hold Seconds" (2), 27 UI Styles rows (`alert_fill`, `alert_ink`, `alert_edge`), and three Text rows (drafts).
- The weekly payments card has no wait: it is routine, and it already lists what is paid.

## Every yen amount has its commas (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)

All of the text in the workbook was read by a script for yen and Funds amounts. The written text was already right. Amounts that the game fills in were missing their commas in four places:

| Where | Read | Reads now |
|---|---|---|
| Staff Assignments, what a task gives or costs | Funds +4000 | Funds +4,000円 |
| Staff Assignments, the totals before confirming | Funds +4000 | Funds +4,000円 |
| Venues, a gift of Funds | Funds +2000円 | Funds +2,000円 |
| Reputation, Upkeep: the Funds limit from petitions (two sentences) | 1000000円 | 1,000,000円 |

- `Phrase` now adds commas to any number written directly before 円, whatever its slot is called, so a new sentence cannot miss them. `tests/test_yen_commas.gd` checks every Text row and the workbook's content.

## The result card says what the Funds limit turned away (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)

The briefing now warns that Funds will not fit; the card after the arena says what did not.

| Situation | The card adds |
|---|---|
| At the limit | "30,000円 in Funds was over your limit of 100,000円 and went to Parliament's pension program." |
| Close to the limit | The part that landed is listed with the other rewards, and the sentence names only the rest |
| All of it fits, or Funds are frozen | Nothing |

- The sentence is a draft, built from Cameron's own Market note (`outcome.funds_over`).
- Two mistakes found on the way and fixed: on the Relaxed and Harder settings the card named the standard pay, and while party support had frozen Funds it still promised them. The card and the payout now read the same row (`RunLevel.paid_stage_of`).
- Not covered: the Funds bonus for a whole gauntlet is drawn after the last card closes, so the card cannot name it.

## Mock-ups of the impact pass and the beginner section (2026-12-30, Cameron; branch `claude/clever-goodall-aagrc8`)

Proposal only; nothing in the game changed. `design/proposals/impact_and_beginner_2026-12-30/PROPOSAL.md` has the two outlines and the questions for Cameron.

## The result card tells the bonus for finishing a gauntlet, and every Funds giver says what the limit turned away (2026-12-30, Cameron)

| Where | Before | Now |
|---|---|---|
| The last arena's result card | The bonus for finishing the gauntlet (and what backings pay for it) landed after the card closed, untold | "For finishing the gauntlet: ..." with the exact amounts, the organizations' icons, and what the Funds limit turned away |
| Office Hours and the floor vote | The card named no pay at all | The same sentences as an arena |
| Venue gifts, a lobbyist's donation, a country's weekly pay, donor groups, and events | Some named the full amount at the limit, some said nothing | The amount that landed, and the sentence about the limit |

The bonus is a roll. It is now made once, before the last card is drawn, saved with the run (`level_pay_plan`), and paid exactly as told, so
closing the game on that card does not roll it again. `RunLevelPay` holds the pay, `StageWorth` the words. No event in the workbook gives
Funds today; the event path is ready for one that does. New Text row: `outcome.gauntlet_bonus` (draft). Tests: `tests/test_level_pay.gd`.

## The impact pass (2026-12-30, Cameron)

| Moment | Before | Now, at the speed Cameron picked (the mock-up's Half speed) |
|---|---|---|
| A card is played | The bar jumped and the line covered it | The card rises and strikes, the amount shows, the bar follows, then the line (about 2.7 s) |
| The opponent attacks | Only the line | Their plate beats, they step forward, one red flash, the amount, the bar (about 2.6 s) |
| An opponent is argued down | The next one replaced them in one frame | "Argued down" is stamped, they leave, the next walks in (about 5.2 s) |
| The arena is won or lost | The result card at once | The pose, a stamp, then the card (about 5.4 and 6.9 s) |

One tap skips to the end of a move. New setting: **Battle moves** (Full, Short, Off), in Administration and the arena's menu. Every time and size is a
Balance row (`Impact: ...`, 19 rows), the colors are UI Styles rows for all nine looks (81 rows), and there are five new Text rows; all drafts. The fight itself is
unchanged. A slip found by the tests: `CueBanner` tried to restart a motion that had already ended when a line was held back and released.
Code: `BattleImpact`, `ImpactMarks`. Tests: `tests/test_battle_impact.gd`, `tests/interaction/impact_test.gd`.

## The beginner section, second mock-up (proposal only, 2026-12-30, Cameron)

The lesson went from six steps to five and teaches only what holds in nearly every arena: the bar, Gain, the two sides meeting, Opponent, and the
opponent's turn. No seat counts; the story page about 51 votes is gone; Office buttons are hidden until they arrive. Rulings and steps:
`design/proposals/impact_and_beginner_2026-12-30/PROPOSAL.md`. Nothing of it is in the game.

## The beginner start (2026-12-30, Cameron)

| Part | What the player sees |
|---|---|
| Switch | "Beginner start: On / Off" on the New Game screen. On for a first run, off for a player starting over |
| Story | Three pages: Yezo in October 2018, the protagonist's own blurb, and how votes are won, with the first gauntlet's name and hours |
| Lesson | Five steps in the first arena of LV04, a real one. The player plays a Gain card and an Opponent card in the course of it |
| Small cards | The first gaffe, and the first press conference |
| Office | Seven buttons hidden until they arrive; each is told of once and can be opened from its card |
| How to Play | The story and the lesson come first, to read again |

An older save, and a run with the switch off, are exactly as before. New rows, all drafts: 46 Text, 7 Balance, 1 Rules (`first_gauntlet`). New
saved field: `beginner`. Tests: `tests/test_beginner.gd`, `tests/interaction/beginner_test.gd`. Mechanics: `design/GAME_SYSTEMS.md`.

## Credits and Legal (2026-12-30, Cameron)

| Part | What |
|---|---|
| Button | Administration → Help → Credits and Legal |
| The page | Credit to Lotus Monogatari, how the game was made (Cameron's wording, one doubled verb removed), a fiction notice, privacy, fonts, Godot Engine |
| Open-source software | The components of the engine and their licenses, read from the engine itself |
| The catalog | `design/LEGAL_AND_CREDITS.md`: what is owed, what is done, what is open before a store release, a draft privacy page, and sources |
| Rulings | Public name: Lotus Monogatari. Suno: a paid plan on both dates. Merlion: Cameron draws a new icon |

The page names the tools that use AI, in Cameron's words. Every kind of asset and the code were then checked for outside sources: four pictures with a
Merlion, one with a red cross, and others with marks like those of sports brands and carmakers are listed for changing in
`design/review/ART_NEEDED_2026-12-30.md`; nothing was changed yet. The page also gives Cameron's contact address.

New rows: 42 Text. No new saved field. Tests: `tests/test_credits.gd`, `tests/interaction/credits_test.gd`.


## Clean picture files: no prompt text, one creator (2026-12-30, Cameron)

Every PNG and JPG of the project (2,181) lost its hidden notes: Midjourney's prompt, job number, and date in 208 of them, a background remover's tag
in 353, and leftover data after the end of two (`C33` and `OP70_neutral`). Each now says Creator, Author, and Copyright: Lotus Monogatari.
The pictures themselves are unchanged, byte for byte. `tools/clean_images.py` does it, `tools/verify.sh` checks it, and it is run for every new picture.

The 210 files that came with a mark that AI made them now say, in Cameron's words: "Marked as made, edited, or informed by a digital tool with artificial
intelligence." Older versions of the files, prompts included, are still in git history.
The list of Midjourney reference pictures was removed: they are typically Cameron's own base pictures.

## New pictures without logos and emblems (2026-12-30, Cameron)

| Pictures | What changed |
|---|---|
| Singapore's icon, two backgrounds, Yū Teo's shirt | Lions in place of the Merlion |
| The paramedic (`VI132`) | A green star in place of the red cross |
| Seven campaign vans | An invented badge (車) in place of a carmaker's |
| `CA24`, `CA58`, `CA60`, `CA65`, `CA67`, `DI16` | No sports stripes, bottle labels, or shirt badge |

Cameron cleared the other flagged pictures by eye, so nothing on the logo list is open. Sixteen files came as JPG, which cannot have a transparent
background: the nine figures were cut out of the white by Claude, and the vans kept their old pictures with only the new badge (and the hood around it
on `PC01_VAN_1`) brought over. The uploaded JPG files were
deleted afterward at his word.

## Five more opponents drawn (2026-12-30, Cameron)

All six pictures for OP03 Ani Aman, OP05 Aptoas Ahun, OP29 Imekanu Resu, OP39 Kaya Ukor, and OP44 Kina Kewtum: 88 of 165 opponents are now drawn in
full. Each was trimmed to the figure, cleaned of hidden text, and imported at q90 like the rest. Three crouching or kneeling poses (OP05 and OP44
defeated, OP39 guarding) keep empty space above them, so nobody grows from one pose to the next. A strip of ground shadow was taken out of
OP44's attacking pose.

Kina Kewtum (OP44) is now F, as drawn. To keep the Yezo Heritage Party at nine men and five women, Yakuwakka Yayarini (OP96, not drawn yet) is now M.
The five have a written Look in the workbook.

## The Assembly has 62 men and 39 women (2026-12-31, Cameron)

Two Library pages (LD107, LD354) said 61 men and 40 women. The Opponents tab was right, and the pages now match it.

LD107 also counted the 8 members of two heritages twice, so its list added up to 109. It now uses Cameron's list of all 101: 7 are Ainu and Japanese, and 1 is American and Japanese.

## Seven more opponents drawn (2026-12-31, Cameron)

Arisu Fukunaga (OP07), Hideaki Terada (OP24), Kakuei Sato (OP36), Keu Shibatani (OP42), Kitahime Haibi (OP47), Leonard Ridgway (OP53), and Seta Anramasu (OP75), six poses each: 95 of 165 opponents are drawn.
The pictures are trimmed to the figure and carry the clean file information. Five bent poses (OP07 defeated, OP24 attacking, OP36 defeated, OP53 defeated, OP75 defeated) keep empty space above them, so nobody grows from one pose to the next. The seven have a written Look in the workbook (Claude's draft, from the pictures).

## Every opponent in at least 60 rooms (2026-12-31, Cameron)

85 opponents could sit in fewer than 60 rooms that a player can reach. They now have at least 60 each (about 2,860 seats added in the Stage column of
the Opponents tab). A person was added where they fit: their committee owns the bill, the bill touches their committee, their organization has a stake,
their party meets, or they live in the district of the town hall. Thirteen stay under 60 on purpose: the four protagonists' own rows, the three whips, and
the six city hosts. A caucus now draws from about 15 people and not 10. Butsutou, Yezo Heritage Party, and Five Point Independents members never
sit in a caucus, because no protagonist belongs to those parties.

## Protesters after every vote, and lines for the people who had none (2026-12-31, Cameron; Claude's drafts)

- **Protest lines:** 196 lines, two for each of the 98 bills (one if it passed, one if it failed), each under 20 words and each arguing for the side that
  lost. The two groups of protesters (CA92 and DI88) say them at the Capitol Gardens, the Sapporo Super Station, and the Sapporo Stage.
- **The protesters as visitors:** both groups come to Office Hours with six questions each (VQ1710 to VQ1721), and each has a Decision! scene of its own
  (DS252, DS253).
- **Nine events** (EV925 to EV933) about the protesters, the astronomy club, the hockey players, and the singer and the record producer.
- **65 hallway lines** for 26 Area Characters who had none or only one.
- **VI196, VI197, and VI198** also come to the six general Office Hours rooms.
- **One small change in the code:** a Site on the Area Characters tab may name a whole zone and extra places (`District; VN03`).
- **DI84 Amami Sataka:** the Japanese name is now 佐高天文 and the romanized name Sataka Amami, to match the English name (Cameron). The surname was 佐竹, which reads Satake.

## The font error when the look changes (2026-12-31, Cameron)

Changing the look while a screen was open threw the old look's fonts away before the screen had finished measuring its words, and Godot reported an error.
The game now holds the old look until the new one is fully on (`UiStyle.sync`). Nothing was wrong on screen: 1,075 parts of the Office had the same size
with and without the error. The test of the news strip had found it only when it ran alone, because other tests kept the fonts in use.

## Full gate after the seating and the protesters (2026-12-31, Cameron)

Two things failed and are fixed. Eight of the twelve new protester questions (VQ1711 to VQ1713, VQ1715 to VQ1718, and VQ1720) gave too much: a question may
have two strongly good answers at most, and a good answer has to cost something, so nine answers give less or cost more. The economy reports in
`design/economy/` were out of date and have been written again. `tools/content_tests.sh` now includes the Office Hours tests, which would have found the first one.

## Review of the card mechanics: refine before expanding (2026-12-31, Cameron)

A review only; nothing in the game changed. `design/review/CARD_MECHANICS_REVIEW_2026-12-31.md` measures how much good play matters, what the opponent's announced
move changes (2% of turns), why attack cards do not pay, how fast a bigger collection outgrows the opponents, and how slowly cards arrive (4 to 12 new cards in 80
gauntlets). It recommends refining the 70 cards, then tuning the opponents, then new players, and only then more cards. Four decisions wait for Cameron.

## Stronger opponents and fewer turns, tested (2026-12-31, Cameron)

A test only; nothing in the game changed. Section 9 of `design/review/CARD_MECHANICS_REVIEW_2026-12-31.md` compares fewer turns, a higher opponent start, and bigger
opponent moves. All but the start make fights much harder, and none makes the opponent's announced move matter. Moves that vary more, with cards that answer them, do. The
suggestion of attack cards 2 points stronger is withdrawn, because it makes Committees automatic and Floor Debates worse.

## The card draft with answering cards and stronger opponents (2026-12-31, Cameron)

On paper only; nothing in the game changed. `design/review/CARD_DRAFT_2026-12-31.xlsx` replaces the December 27 draft for Cameron's edits: 12 of the 70 cards now answer
the opponent's announced move (two in each suit), the highest Attack and Gain bonus goes up by 2 in Tier 1 and Tier 2, and opponents begin 10 higher in Committees,
Lobbyist Meetings, and Policy Studies. Tested with the drafted cards: the first gauntlets become too easy (96 of 100), and Press Conferences get much harder in Tier 2.
Both are tuned after his edits. The older workbook's "Today" column showed the set-aside first batch for 11 cards; the new one shows the game.

## "Gets ahead of", not "answers" (2026-12-31, Cameron)

In `design/review/CARD_DRAFT_2026-12-31.xlsx` the 12 new cards are now said to get ahead of an attack or a gain, because the player acts after the move is announced and
before it happens. The reasons for the 12 cards are reworded to match. No number changed, and nothing is in the game.

## The 70 revised cards are in the game (2026-12-31, Cameron)

Cameron: "Revise existing cards. Hold on new ones. Merge so i can play test". Built as drafted in `design/review/CARD_DRAFT_2026-12-31.xlsx`; no card was added or removed.

| Part | What changed |
|---|---|
| Cards tab | Numbers, text, and conditions of all 70 cards. Formal Apology costs 2 (was 3), Work the Crowd First costs 0 (was 1), C68 is "Let Your Voice Break" (was "Words from the Soul"). Type follows each card's largest number |
| Getting ahead | Twelve of the 70 pay a bonus while the opponent's announced move is an attack or a gain (`bonus_if_opponent_will_attack`, `bonus_if_opponent_will_gain`) |
| Bonuses on attacks | `attack_` in front of a condition's key puts its bonus on the Opponent number |
| Cool Off | A turn with a card played and no gaffe added lowers the gaffe meter by 1 (Balance "Cool Off Per Clean Turn"). The End turn button and a notice say so |
| Opponents tab | Attack and Gain bonus 1 to 5 in Tier 1 (was 1 to 3) and 3 to 7 in Tier 2 (was 3 to 5) |
| Stages tab | The opponent starts 10 higher in 162 Committees, 68 Lobbyist Meetings, and 113 Policy Studies |
| A card face | A card that only attacks says "Nothing this card does counts in this arena" where the opponent's support cannot be lowered. A bonus or a pierce used to hide that |
| How to Play | "Gaffes" and "Card numbers change as you play" reworded |

To watch in the playtest: the first gauntlets are probably too easy, press conferences in Tier 2 much harder, and Duplicitous the weakest suit.
Tests: `test_gets_ahead.gd`, `test_cool_off.gd`.

## A selected card's name scrolls (2026-12-31, Cameron)

The first tap on a card in the hand now writes its name at full size, and a name longer than its plate scrolls (57 of the 76 are longer). It rests 0.8 seconds first
(Balance "Card Title Rest Seconds", a draft), moves at the Office news strip's speed, and starts again each time the card is selected. A name that fits stands still,
and a card put back shows its small, still name as before. `CardView._fit_name_label`, `TitleScroll`; tests in `test_title_scroll.gd`.

## The Speech Coach: a lesson, his own room, and lines; guard piercing checked; 269 debate lines (2026-12-31, Cameron)

| Part | What changed |
|---|---|
| Cool Off is learned | The clean turn that lowers the gaffe meter by 1 no longer comes with a new game. The Speech Coach teaches it once: "Learn to keep your composure" (VA56), 2 hours and 40,000円, a draft price. Saved games start without it, too. It stands apart from the two gaffe lessons, which keep their order. The card says what it gives before it is paid for, and How to Play (HT10) says where it comes from |
| Masayuki Katō in his room | His picture moved from the Rhetoric Training page to the Speech Coach's own page, standing in the studio with his name |
| He speaks | 34 drafted lines (VL3807 to VL3840) in the pop-up with his full figure, on most visits. His introduction comes first and once. Three lines answer a low Reputation, Constituency support, or Party support, and one is for winter |
| Guard piercing | It works: all 8 cards were played against 0, 1, 3, and 5 Guard, and each attack lands as if that much Guard were not there. The Guard it ignores is left in place, not used up. The battle message now says so ("3 of Itō's guard ignored"); it said nothing before |
| Debate lines | 269 lines in 187 Opponent Cues rows (OC18522 to OC18708) for the short pools of 29 bills. 240 may be said by anyone, so they ask or explain and take no side. `tools/cue_coverage.py` at the gate's setting now finds no short pool. The lines are in `design/review/voice_debate/fill_2026-12-31.txt`; `tools/fill_batch.py` checks and adds them |
| Economy report | Refreshed |

All words are Claude's drafts. Tests: `test_guard_piercing.gd` (new), `test_cool_off.gd`, `test_speech_coach.gd`.

## 2027-01-01: Songs on CD, the stage director's offer, the BO4 video, and "Do this" under the text

Asked for by Cameron, from his uploads of 25 songs, one video, and three icons.

| What | Now |
|---|---|
| Activity buttons (Speech Coach and every other place) | The button is under the text at full width and says only "Do this". The card above it already gives the price. In the city looks the button had stood beside the text and squeezed it into a column |
| IR, AK, ZB songs | 12 CDs. Each day the player first hears Ciarán Doyle, Akahime, or Zenbō on the Sapporo Stage, one of their songs plays and its CD goes on sale at the Marketplace (50,000円, 25,000円, 15,000円) |
| The stage director | When the song has played to its end and the player is still at the Stage, Ume Oho offers the CD for 10,000円 less |
| CJ and PE songs | The music during a visit to Tokyo and to Lima. Their CDs are sold only there, one at a time, 55,000円 each |
| BO4 | In the music from the start, and its video is on the Library page "Under the TV Tower" (LD157) |
| Music tracks screen | Lists the CDs the player has, with each song's own title and its Japanese title under it; titles have more room |

- Files have plain names (`ak01_capital_beneath_the_waves.ogg`), as the project needs. The songs were re-encoded to 96 kbps like the rest (the originals are in git history); the video is as uploaded, with a poster frame.
- The English names of the songs titled in Japanese are Claude's drafts, as are the CD descriptions and the director's words.
- New: `RunMusic`, `StageOffer`, `tests/test_songs.gd`, 24 Shop rows, 7 Text rows, one Balance row. The saved run has one new field, `songs_heard`.
- PE has no icon yet: its CDs and its group show the plain music icon. A file named `music_pe.png` is used for the group at once; the Icon cells of SH104 to SH110 then need that name.

## Party cards: Cameron's concept and two alternatives (2027-01-01, Cameron; proposal only)

Nothing in the game changed. `design/proposals/party_cards_2027-01-01/PARTY_CARDS.md` has three ways for the six parties to give the player a card for high opinion, and a card for
the protagonists of KJT, the Country Initiative, and the Frontier Party: a party signature (his concept), a one-use favor, and a card that is stronger when the player stands with the
party on the bill. All drafts were played in test fights in a separate copy of the project. Waiting for his choice.

Cameron's answers the same day joined the concepts into a ladder (`PARTY_CARDS_LADDER.md`): a small one-use card from the player's own party for five whip missions, a strong one-use favor from any party
for five votes on its side, and a permanent card at a very high opinion, with three party cards in a deck at most. Fifteen cards are drafted and tested. Still open: 80 or 90 for the opinion.

## Party cards in the game (2027-01-01, Cameron)

The ladder of `PARTY_CARDS_LADDER.md` is built, with Cameron's answers: an opinion of 80, the whip's weekly Directives, and another one-use card at every five.

- **Fifteen cards** (C77 to C91) and nine items (SH111 to SH119). Three are small cards from the player's own party for 5 Directives met, six are one-use cards for 5 votes on a party's side, and six are cards for good at an opinion of 80.
- **New in a fight:** a card can stop the opponent's announced move, close half the distance, wait in the hand and grow, empty the gaffe meter, or count at the strength of the suit the arena favors most. One card can be played once a turn.
- **Two limits:** three cards given for good in a deck, and a card rests while its party's opinion is under 60.
- **How the player gets one:** the chief whip or the party's leader comes up in a pop-up in the Office, says a line, and hands over the card. Nothing tells the player beforehand (Cameron, the same day: no advance notices, they clutter). So this is an exception to "say what a choice gives before it is made".
- The Cards tab has five new columns (Party, Party Step, One Use, Once A Turn, Giver Line). There are 8 Balance rows and 17 Text rows. The saved run has four new fields; an older save starts its counts from zero.
- Also fixed: a pop-up with room to spare enlarged the words printed on a card, and cut off long names and effects (Rhetoric Training, the deck's View, and the new pop-up).
- Also fixed: the words on the opponent's pill stand in the middle when it has no seal (a wait, or a stopped move).
- All names and wording are drafts, the 15 spoken lines included. The Japanese names are Claude's drafts too. The 15 pictures are not drawn, so the cards show the stand-in picture.

## 2027-01-01: Guard that stayed for the next opponent, faces on both sides of an attack, and a heading over the gauntlet's organizations

From Cameron's screenshot of a vote result and his problem report from a Party Caucus (ST197).

- **The next opponent no longer starts behind the last one's guard.** In every room where the clock runs on between opponents (caucus, floor debate, town hall, policy study, media ambush), the beaten opponent's guard stayed up for whoever stepped in. Each one now starts at 0. The player's own guard still carries over.
- **Vote result.** The organizations that finishing the gauntlet moves stand under their own heading, "For finishing the gauntlet:". They had none, so they read as part of "Because the bill failed", and one organization showed -1 and +1 in the same list. The numbers were right.
- **Faces.** An opponent puts on the face of their move before they step forward. The player wears the attacking face while the card flies. Whoever is attacked wears the damaged face as it lands, or the guarding face when guard stopped all of it. The one argued down leaves with the defeated face, and the next one no longer arrives looking hit.
- **Guard is written on the figure**, like the amounts: "Guard +3" when it goes up, "Guard -4" when it stops an attack. New rows: Text `battle.guard_change` and `outcome.gauntlet_orgs`, Balance "Impact: Guard Size", and the color `impact_guard` in every look.
- The order of lines, stamps, and entrances was decided the same day: the next section.

## 2027-01-01: One thing at a time when an opponent is argued down or an arena ends

Cameron's choice from his problem report: lines were spoken to somebody who had already left, and piled up behind the stamps.

- **The order.** The hit with its faces and numbers; the line, while the one it was said to is still there; the stamp and their exit; the next opponent under a plate, "Next up: (name)"; then their guard and next move. An arena's end: hit, line, stamp, result card. The party's word on a lost bill comes after the stamp.
- **Lines** stay as long as before, and a tap ends the step that is playing (one tap used to end the whole move).
- **A new move drops the lines of earlier moves.** A question nobody had read yet is asked again after the card's line.
- **"Next up" is a plate now, not a spoken line.** The line under the card says who is finished and no longer names the next one before they arrive. With Battle moves set to Off, the order is as it was.
- New rows: Text `battle.next_up.plate`, Balance "Impact: Next Up Seconds", and the color `stamp_next` in every look.
- **Not changed:** in a press conference the next reporter still stands there while the last one's line is spoken.

## 2027-01-01: Pop-ups and pages that still wore the old default now wear the look in use

Cameron found pop-ups and the card view still in the old default. All of the game's screens were photographed in Yezo Office, Broadcast, Woodblock, and Tokyo's look, before and after.

- **The cause.** A cream paper picture and a dark strip behind each line, drawn before there were looks, lay under every screen in every look. They belong to Woodblock now. Yezo Office and Broadcast stand on their own ground color, also in the strip under an arena, Office Hours, and a floor vote.
- **Pop-up cards in the look:** the card view in an arena, the staff item and task pop-up, office notes, Gravitas, Vote Intention Research, and Settings inside an arena.
- **Full pages in the look:** the Gauntlets list, Read the Bill (one card for each part), a person's page in Characters (a larger picture), and the arena's Details.
- **Endings:** a floor vote, Office Hours, a member visit, and a lobbyist trade end on the same card an arena does.
- **Small repairs:** Abstain and the captions under a vote's numbers could not be read on paper; the staff pictures sit in a box of the look's own color; the campaign staff's introduction was white on paper in Broadcast; Stop the Video wears the look.
- **Yezo Office pins** say only what the button does: Phone, Bookshelf, Notice board, Front desk, and Errand list are gone.
- No rule, number, or sentence changed. Seven Text rows are no longer shown (`design/CLEANUP_CANDIDATES.md`).

## 2027-01-01: An arena in a city's look stays on the screen

- At the Large text size, Tokyo's End Turn held its words on one line and made the whole arena 48 pixels wider than the screen. In a meeting that can be finished early, a fourth button pushed it up to 421 pixels too wide, in every city's look and at Normal size too.
- End Turn and Finish the meeting may take two lines. Where four buttons do not fit beside each other, End Turn stands on a row of its own, and the count of the piles (also in Details) and a little of the picture give it their height, so it stays on a short phone.
- `aspect_matrix_test` now checks the arena in every city's look, at both text sizes, with and without the fourth button.
- `design/ART_CHECKLIST.md` refreshed: the 15 party cards and nine icons are listed.
- Cameron's `music_pe.png` is in: the seven Lima CDs (SH104 to SH110) and the PE tracks in the music list wear it.

## Six more opponents drawn (2027-01-02, Cameron)

Hyun-jae Hyeong (OP26), Mao Saeki (OP56), Okita Shiori (OP68), Miyu Katsuranagi (OP113), Nanase Orikuchi (OP117), and Kenji Inamura (OP142), six poses each: 101 of 165 opponents are drawn.
The pictures are trimmed to the figure and carry the clean file information; the gaps in OP142's wire-frame cape are see-through. Six bent poses (OP142 guarding, OP56 guarding and defeated, OP117 guarding and defeated, OP113 defeated) keep empty space above them, so nobody grows from one pose to the next. The six have a written Look in the workbook (Claude's draft, from the pictures).

## A visitor's picture makes room for the name plate (2027-01-02, Cameron)

The plate with the three protesters' names covered a sign and a face. In Office Hours, the member visit, and the lobbyist trade (`VisitLayout`):

- Where the drawn figure would be under the plate, the picture moves right, only as far as it must. A group too wide for that gets a little smaller too (never below 80%), with its feet where they were. A figure already clear of the plate does not move (`scripts/ui/FigureRoom.gd`). The neutral picture decides, so nobody jumps when their face changes.
- The names of three or more people stand one under the other, in smaller letters where needed, so a first name and a surname stay together where the line has room.
- `tests/test_figure_room.gd` checks every drawn visitor against a tall plate.

## Eight more opponents drawn (2027-01-02, Cameron)

Atsuko Takeo (OP08), Kiyomi Gima (OP49), Tomihisa Shimao (OP86), Tsuneo Yoneda (OP89), Xiong Xiaodan (OP95), Yakuwakka Yayarini (OP96), Satomi Akaishi (OP137), and Kunihiko Ōzeki (OP152), six poses each: 109 of 165 opponents are drawn.
The pictures are trimmed to the figure and carry the clean file information. Crouching, kneeling, kicking, and wide-legged poses keep empty space above them, so nobody grows from one pose to the next. The eight have a written Look in the workbook (Claude's draft, from the pictures).

## The Winter Crane's three dances in the Library, and a smooth BO4 concert video (2027-01-02, Cameron)

| Part | What |
|---|---|
| His page | LD369, The Winter Crane, under a new Performers heading. The text is Claude's draft from facts already in the game |
| How it opens | Watch the Performance (VA20) while he is the one on stage: the first day finds the page with Dance 1, and the second and third days add Dance 2 and Dance 3. The card at the Stage says what was added; nothing tells of it before |
| The videos | `winter_crane_dance_1` to `_3`, converted from Cameron's clips at their own shape (512x768). They have no sound, so the game's music plays on |
| Data | Library Documents: the Unlock `performance` (Unlock Value: the performer's ID), the Category `performer`, and several names in one Video cell with `;` between them. The save has `performances_watched`; an older save starts with none |
| `bo4_concert_1` | Replaced with Cameron's new file. The old one was 1080x1920 in only 3.4 MB, and about 108 of its 1,215 frames were different pictures. The new one is 720x1280 in 24 MB and keeps every frame the source has |

## Two more opponents drawn (2027-01-02, Cameron)

Masayoshi Sera (OP59) and Tobira Hideyoshi (OP85), six poses each: 111 of 165 opponents are drawn.
The pictures are trimmed to the figure and carry the clean file information. Masayoshi Sera's crouching pose keeps empty space above it, so he does not grow when he is hit. Both have a written Look in the workbook (Claude's draft, from the pictures).

## Harder arenas in Tier 1 and Tier 2 (2027-01-02, Cameron)

Each of 326 Tier 1 arenas has one change and each of 241 Tier 2 arenas has two: fewer turns, a lower gaffe limit, less energy, a higher opponent start, or a higher threshold. Only numbers in the Stages tab moved (808 cells). Tier 0 is as it was, and a floor majority stays 51.

| | Tier 1 | Tier 2 |
|---|---|---|
| Fights the test player wins, before and after | about 85 and 80 of 100 | about 70 and 63 of 100 |

The sizes are Claude's draft: `design/review/TIER_DIFFICULTY_2027-01-02.md`, with every change in the CSV beside it.

## Voice and Tone Guide 1.4 (2027-01-02, Cameron)

One clean version with a quick reference at the front. Rules that later rulings replaced are taken out (humor in a setup or from a person in a scene, three lists of suits, lengths in five places, finished to-do lists); version 1.3 is at commit `585ce5cc`. New in it: the word list, surprises, the six parties, and how protesters, allies, the Speech Coach, and card givers speak. Section numbers are as before, so the tools' references hold. Cameron's answers the same day: a party leader speaks in their own suits from the Opponents tab, kept promises run 55 to 80 words, and the seven outlet manners are approved (the "draft" note is off their rows in the Outlets tab). `INFORMATION_STANDARDS.md` and `CONTENT_GUIDE.md` no longer give an old reply length or ask for dry wit.

## A filter that turned into a blank button after a few taps (2027-01-02, a tester's report)

Tapping "Topics" on the Gauntlets page a few times left a pale, blank button with a green edge, and sometimes cut the word to "Topi". On a phone the finger still counts as resting on a button after a tap, and a button that is switched on and touched had no dress of its own, so the plain one showed: pale words on a pale fill, in a narrower box. `ConversationStyles.dress_button` now dresses that state, too. This also covers the squares on New Game and the deck's view buttons. A test in `test_list_filters.gd` checks it in the three looks.

## A gain that takes the opponent's people meets their guard first (2027-01-02, Cameron)

Cameron's report: cards that do not pierce went past a guard. They did. Once nobody in the room is undecided, a Gain takes people off the opponent's side, and only the Opponent number of a card was checked against guard. Now the points of a Gain that turn to the opponent's people meet the guard first, one for one, and spend it (`BarModel.player_gains`, `BattleEngine._apply_effect`). The undecided still come across past it. A card that ignores guard does so for its Gain too, and a card that gains and attacks spends the same guard once. The result line names what the guard stopped and no longer counts those points as "short". How to Play says it under Guard. `tests/test_gain_meets_guard.gd`.

The opponent's Gain still goes past the player's guard: that is a separate choice for Cameron. In 784 practice fights each way, the win rate did not change with either rule (79 of 100 in Tier 1, 61 of 100 in Tier 2).

The same report listed an error the game had noticed ("Lambda capture at index 0 was freed"). It was harmless: a button that waits a moment before it can be pressed was gone before the wait ended. Both places that wait (`UiKit.hold_commit`, the scene between stages) now look the button up instead of holding on to it.

## Your guard stops the opponent's Gain too (2027-01-02, Cameron)

One rule for both sides, at Cameron's yes: when the opponent's Gain runs out of undecided people and turns to the player's own, it meets the player's guard first, one for one, and spends it (`BarModel.opponent_gains`, `BattleEngine._resolve_intent`). The line after the move says what the guard absorbed, the number shows on the player's figure, and the player wears the guarding face when nobody was taken. A press conference, where a Gain moves nothing, spends no guard. How to Play says the rule once for both sides. Win rates in 784 practice fights did not change.

## Everybody the same size, crouching or standing (2027-01-02, Cameron)

The game fits each picture to one height, so an older picture of somebody kneeling was drawn as tall as that person standing, head and all. All 1,347 character pictures were measured (the face against the picture's height) and then looked at, pose beside pose.

| What | How many |
|---|---|
| Poses given empty space above them, so the person keeps their standing size | 76: 64 battle poses of 42 looks (opponents and protagonists) and 12 people with one picture (DI70, DI74, DI75, DI76, VI198, AC20, CA89, VI136, VEN01, SF20, VI130, CB50) |
| Other pictures trimmed of a blank border, so nobody stands smaller than the rest | 266 (VI01, VI12, and SF07 had the widest) |

Nothing inside a figure changed. Differences left as they are: a pose that leans toward the viewer has a larger head, and a group or a wide prop is fitted by its width.

In a close-up the panels cut everybody off at the waist, and a crouching person would have sunk out of view. There the picture moves up so the face stays just under where the others' faces are (`FigureRoom.rise`, `PlaceholderArt.keep_head`), at the same size.

`tools/fit_figures.py` does the trimming and the space for new pictures, with the shares used here in its first lines. Run `tools/clean_images.py` after it.

## Character picture review: heights, look-alikes, and quality (2027-01-02, Cameron)

Documents only; nothing in the game changed. Cameron asked for three things, and all of them are in `design/review/CHARACTER_REVIEW_2027-01-02.md`, with a workbook beside it that has a yellow column for his marks.

| Item | Result |
|---|---|
| Height chart | 658 figures ranked from tallest to shortest, and 23 not measured because they are bent, seated, or seen from above |
| Look-alikes | 32 groups of different people who look nearly the same, and 70 groups that are partly alike or alike for a reason (family, uniform, group) |
| Quality | 9 faults in the drawing, 11 opponents or protagonists whose clothes or colors change between poses, and 8 groups in a style unlike the rest |

The heights are estimates from the drawn proportions, with an assumed average of 172 cm for men and 160 cm for women. They are not canon until Cameron says so.

## One drawing, two people: DI71 keeps it, CB44 waits for a new one (2027-01-02, Cameron)

The picture of CB44 Akira Nishimura and DI71 Shingo Ueda is one drawing that was uploaded under both names, 39 minutes apart. Cameron ruled that Shingo keeps it. Akira shows the same drawing until a new one is uploaded.

The art checklist has a new part near the top, **Pictures to revisit**, for pictures that are drawn but wait for a better one. It names CB44 and the quality list of the character review. It is kept by hand in `design/ART_REVISIT.md`, and `tools/art_checklist.py` copies it in.

The file of DI71 is now the larger of the two uploads (1,359 pixels tall instead of 914).

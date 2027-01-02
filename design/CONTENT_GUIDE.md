# Content generation guide: levels, stages, events and what they depend on

**Status: written 2026-10-29; brought up to date 2026-12-16** (140 levels, 433 stages, 134 opponents, 216 visitors with 1,337 questions, 68 bills, 133 events, 29 Decision! scenes, 253 Area Characters, 648 venue lines, 92 venue milestones, 107 Party Weekly Targets, the Rumor! and Scandal! pool, 32 organizations; `design/NEW_CHAT_STARTUP.md` keeps the current counts). It replaces the 2026-10-12/13 expansion guide, the content prompts and the visitor-dilemma note (see section 11). Everything an assistant writes is **a draft for Cameron** and never a canon decision.

Read with: `design/EDITING_TEXT.md` (how to reword existing text, tab by tab), the workbook's **Tone Guide** tab and the header notes on each column, `tools/workbook/README.md` (the editing tool) and `CLAUDE.md` (the brief).

---

## 1. Executive summary

| # | Rule | Why it matters |
|---|---|---|
| 1 | **Add content, never mechanics.** A new room, level or event is rows in the workbook, built like the nearest existing one. Anything needing code (a new room kind, a new column a script must read) is proposed to Cameron first. | Cameron is not a programmer; the engine is verified against today's shapes. |
| 2 | **Draft, mark it, never decide canon.** No new named characters, parties, committees, places or political positions he has not written. Where there is a Why/Note cell write "Draft YYYY-MM-DD". | Canon is his. People you need but cannot name: report the shortfall. |
| 3 | **A room is a family member.** Copy the nearest stage row and change only its name, audience, affinity and rewards inside that family's range. | Stages are tuned in families; a new shape is a new kind of room. |
| 4 | **Content is keyed by stage ID, never by level or bill** (bill-scoped rows excepted, section 6). A topic needs its own `STxx` row. | Questions, cues, transitions and people all look up the stage. |
| 5 | **Every line obeys its scope.** The wider it can appear, the less it assumes (section 7). | One bad universal line shows up everywhere. |
| 6 | **Numbers are numbers, text is Text-tab rows or tab cells, and workbook numbers beat code.** No sentence or design number goes in a script. | The exporter and `test_balance_keys.gd` enforce it. |
| 7 | **Every new thing must be reachable.** A room is in a level, a level is unlocked or discoverable, an event has choices, a person is seated somewhere. | Unreachable content is invisible and the export errors on some cases. |
| 8 | **Rows with a Status are drawn only when Approved** (Accusers and Claims; Stage Events and Library Documents hide a row whose Note begins `DRAFT`). Write a draft as Draft; Cameron may approve a whole drafted pool to play it, then revise. | A draft in play is still Cameron's to rewrite. |
| 9 | **A person who is not in the data gets a neutral placeholder name, and an unnamed person gets no gendered word.** "Representative A", "a shop owner", "the visitor". | Names and positions are canon; `tests/test_events_genderless.gd` enforces the second. |
| 10 | **Mark what you write.** Put "Claude's draft YYYY-MM-DD" in the row's Note or Notes cell, and keep a script of the batch under `tools/workbook/archive/` that can be read later. | Cameron needs to find his rewrites, and a batch must be reproducible. |
| 11 | **Words and numbers are read from the workbook, in tests too.** A test compares with `Text.say(...)` or the loaded rows, never a typed name, sentence or count; `tools/audit_test_content.py` lists tests that type content. | Cameron changes wording freely. |
| 12 | **Verify before handing over.** `python3 tools/export_data.py` must say "No errors", then `tools/verify.sh` must say "All checks passed". New rooms get a bot trial. | Section 10. |
| 13 | **A bill's rooms are built for the bill.** Only rules come from the family room (cost, turns, hand, Background ID); cast, questions, cues and transitions are written for the bill. Full list: "Checklist for a content package" (rules 1 to 32). | BI53 to BI56 showed copied rooms read as one bill pasted over another. |
| 14 | **Names and spelling are checked, not remembered.** Government bodies use `CANON_RULINGS.md` section 6 ("Ministry of X", "Committee on X"; no "Health Ministry", "Education Board"). American spelling ("program", not "programme"). | `tests/test_canon_names.gd` fails the build on a made-up body. |
| 15 | **Whips speak transitions only.** OP132 to OP134 never sit in a Floor Debate or any combat cast; floor debates seat members of parliament. | Cameron's ruling, 2026-12-14. |

**Canon Cameron has settled** (writing review, 2026-11-09): **Sapporo is Yezo's capital** (lines that say so are correct). At the start of the parliamentary session **the opposition includes Country Initiative and Keizaijiyuutou**, so "the opposition" and "the majority" may appear in player lines. In a sentence every organization takes "the" (the Chamber of Commerce, the National Media) except **Local Kōenkai, Our Traditional Society and Students United**, and an organization takes the singular ("Students United is", "the Neighborhood Associations wants").

After any workbook edit: edit with Excel or `tools/workbook/wbx.py` (**never save with openpyxl**, it corrupts cached values), run the export, and commit the workbook and the regenerated `data/*.json` together.

---

## 2. How the content system fits together

```
 Level (Levels tab)                       the player's choice in the Office
   └─ stage slots 1-10 ── STxx / BIxx     (BIxx = the Floor Vote for that bill)
        │
        ├─ Stage row (Stages tab) ── Affinity column (suits x room)
        │     ├─ who is drawn ........ Opponents "Stage" cell (Combat)  /  Visitors "Stage" cell (Office Hours)
        │     ├─ what is asked ........ Stage Questions + a room Question Pool
        │     ├─ what is said ......... Player Cues, Opponent Cues, Flavor Text (card)
        │     ├─ beat before it ....... Transition Cast / Dialogue / Backgrounds (if not the first slot)
        │     └─ its picture .......... Background ID (own picture, else its family's, else OUT_ scenes)
        │
        └─ win/loss deltas ─► meta values, XP, organization standing, awareness
                                   │
 question Theme ─► Question Themes ─┴─► organizations pleased / set back ─► backing, party opinion, vote influence
 bill (Floor Vote Bills + Party Positions) ─► vote ─► Law Effects ─► standing, meta, Funds
 week layer: hours per stage ─ work week / weekend ─ party dues ─ awareness ─ events (Buyable, Random, Dated)
```

The loop that matters when writing: **questions move organizations; organizations move parties and votes; votes become laws; laws move organizations again.** A question's Theme is not flavour: it changes who likes the player for the rest of the run.

---

## 3. Levels (Levels tab)

A level is a row of up to ten stage slots plus rewards, cost and availability.

| Column | What it does |
|---|---|
| **Level ID, Description** | Next free `LVxx` (today **LV102**). The description is the briefing title; for a bill level it is the bill name. |
| **Level Purpose, Purpose Speaker** | Every level needs a purpose line, the first thing said on its intro screen (`test_level_purpose.gd` fails without one). Purpose Speaker is a Staff-tab role name; blank or not hired falls back to the first hired staff member, then to the player's own thought. Write what the level is for, in the speaker's voice, with no game terms. |
| **Cooldown** | Hours before it can be played again (the calendar is in hours). A number cell. |
| **Level Tier** | 0, 1 or 2. Tier gates the XP unlock price (four cost columns: PRA vacant, tier 0, tier 1, tier 2). |
| *Non-combat tiers* | Non-combat levels climb in tiers (2026-11-09): Tier 0 is one stage (2-4 hours, 30-80 XP, free, cooldown 8-24); Tier 1 is two stages (5-8 hours, 120-180 XP, unlock 60/50/40/30 XP, cooldown 48-72); Tier 2 is three stages (9-12 hours, 200-280 XP, unlock 120/100/80/60, cooldown 96-144). Pay stays near 20-25 XP per hour. Tier 1 and 2 levels are hidden until a Host Org's gathering (Tier 1 festival: a season). `tests/test_noncombat_tiers.gd` checks the shape. |
| **Stage ID for Part 1-10** | `STxx` for a room, or `BIxx` where the Floor Vote for that bill is played (ST23 with that bill). The last slot of a bill level is its `BIxx`. |
| **Bonus Win Range Δ** (5 meta columns) and **Win ΔBOxx** (BO01-BO32) | Extra rewards on completing the level. Numbers, not text. |
| **One-Time** | Yes: disappears once completed (a payoff that must not be farmed). |
| **Special Trigger** | `Town Hall` or `Steering Committee`: a crisis level (LV83, LV84) shown in the Special Levels block when due. One level per trigger; the export checks. |
| **Weekend OK** | Yes: can start in the optional weekend if it fits the hours left. Short levels (one stage of 2-4 hours) are the weekend ones. |
| **Needs Discovery** | Yes: hidden until revealed. It must be reachable: an Event Choice whose **Unlocks Level** names it, or a **Host Org** (a BOxx) whose hosting reveals it (the export errors on an unreachable hidden level). Tier 0 levels stay shown. |
| **Host Org (BOxx)** | The organization whose dinner (National tier) or walking tour (Constituency tier) reveals this level. Party-tier organizations cannot host. |

**Kinds of level in use**

| Kind | Shape | Notes |
|---|---|---|
| Generic levels (LV01-LV30) | Chains of generic rooms | Original campaign levels. |
| **Bill levels** (50 of the rows from LV31 to LV82; LV61 and LV62 are topic levels without a bill) | Every stage is a **bill-specific copy** of a generic room (section 4), ending in the bill's Floor Vote | Each has Level Intro Cues, a Level Intro Thought, a bill visitor in its Office Hours, bill-scoped questions/cues/transitions (section 6). Half are gated (Needs Discovery). |
| Special / crisis levels | LV83, LV84 | One room, `Special Trigger`. |
| **Single-stage outings** | LV85-LV97: a lobbyist word, weekend Office Hours, a local festival (LV87, 92, 93), press gaggle, town hall, study evening, TV interview, walkabout, clinic day, school visit, farmers' market | Office Hours clones seating several local visitors; weekend-ready; short cooldowns. |
| **Patron / drafted bills** | Built at run time from **Patron Bills**, **Bill Components** and **Bill Level Templates** (section 8) | Not rows in the Levels tab; nothing to add there. |

**Recipe: a new level.** (1) Pick the shape of an existing level of the same kind and copy its row. (2) Fill stage slots from existing or new rooms (section 4). (3) Set tier, cooldown, XP costs and rewards as **numbers**, close to a comparable level. (4) If it is a bill level, add the bill (section 8) and put its `BIxx` last. (5) Decide availability: ordinary, Weekend OK, Needs Discovery (then wire a reveal), or Special Trigger. (6) Add Level Intro Cues and a Thought (section 7). (7) Make sure every room appears in at least one level.

---

## 4. Stages (Stages tab)

A stage is one room. **Mode**: `Combat` (card battle), `Non-combat` (Office Hours-style visitor room), `Vote` (ST23 only), `Visit` and `Trade` (the patron member visit and lobbyist trade, run by the patron machinery). Next free IDs: see the list under "How a package is sent" (checked 2026-12-17; ST437, ST440 and ST441 stay unused).

### 4.1 The columns that matter

| Column | Meaning |
|---|---|
| Bar unit / value / max, **Win threshold**, **Turn limit**, energy, hand size, gaffe limit, player/opponent start | The shape of the fight. Copy the family row, vary inside its range. In a Tier 1 gauntlet, make one thing harder than the family row, and in Tier 2 two: turns, gaffe limit, energy, opponent start, or threshold, by the table in `design/review/TIER_DIFFICULTY_2027-01-02.md`. |
| **% Press ... % Other** (six audience columns) | Who is watching; fractions summing to 1. They trigger audience modifiers and aimed cards. |
| **Bar Model** | `Shared_pool` (most rooms), `Single` (press conference tone), `Survival` (TV debate; rising threshold columns Threshold Rise Min/Max/Cap). |
| **Energy Mode / Pool** | `per_turn` or a stage-long `pool`. |
| **Sequence Mode** | `single`, `reset` (committees: everything restarts per opponent), `stream` (town hall: clock and gaffes carry), `continuous` (floor debate, caucus). |
| **Opponent Count** | A number or range. On a Non-combat room it counts **visitors**. More than one opponent in a Combat room needs a non-`single` sequence mode. |
| **Question Pool** | `press_conference`, `town_hall`, `media_ambush`, `lobbyist_meeting`, `policy_study`, or blank. **Blank means no pool**: only Stage Questions are asked (the old built-in defaults were removed on 2026-10-27, so a copy of a pooled room such as ST05 must set the cell, e.g. `town_hall`). |
| **Stage Type** | **Every battle room needs one** (2026-12-24, Cameron): use the generic room's word: `Press Conference`, `Town Hall`, `TV Debate`, `Media Ambush`, `Lobbyist Meeting`, `Policy Study`, `Committee`, `Caucus`, `Floor Debate`, `Whip Meeting`, `Colleague Meeting` and so on. Backings and name-awareness bonuses find their rooms by it, so a new room gets every bonus of its kind with no list to update. Hearings are `Committee`. A new word is allowed; the export stops if it looks like a misspelling of another. |
| **Committee** | Only for a `Committee` room, and needed there: which one (`Finance`, `Agriculture`, `Special` ...). Backings that belong to one committee use it. |
| **Effect Target** (Modifiers), **Target** (Awareness Effects) | For a room bonus: `TYPE:Town Hall`, `COMMITTEE:Finance`, or a single stage ID; several with semicolons. |
| **Flip Vote At (% of bar)** | Blank = an ordinary room. A whole number from 1 to 100 (Cameron, 2026-12-19) makes a **lobbyist room that plays on after it is won**: reaching the threshold wins it but does not end it; it ends when the turns run out or the player taps **Finish the meeting**, and a gaffe-out still loses it. If the bar then stands at or above that percentage of the bar's **maximum**, one vote flips to the player (a won-over seat from the largest party outside the player's lean on the level's bill; Balance `Lobbyist Flip: Seats`). The briefing says "Impress the lobbyist enough and they will help convince a member to vote with you"; the result panel says whether a vote moved. Combat rooms only. ST434 (OP135 Umi Sorazami, 75) is the first; `LobbyistFlip.gd`. |
| **Plays If** | Blank = always plays. `lean_against_party` (2026-12-15, Cameron) = plays only when the lean the player took on the level's bill (Support or Oppose) is the opposite of their own party's line on it (Supportive means Aye, Opposed means Nay). A Neutral party, or no lean, skips the room. Combat rooms only. The **whip fight inside a bill level**: a copy of ST290 (Whipped into Line) placed in the slot **just before the Floor Vote** (never slot 1: the lean is picked on the Level Intro), with **Plays If** `lean_against_party`, **Reveal In Briefing** No (the briefing then lists no whip room, counts its hours in the total and says "up to ## hours"), and **Loss Ends Level** No (a lost fight must reach the vote, not end the level). The opponent is the party's whip for the player's Party support (Rules `whip_bands`), not the room's cast. **Losing the fight locks the Floor Vote** to what the party asked (`GameState.whip_locks`, the same lock rules as a whip scene: two locks make the player abstain); winning locks nothing. Its lines are Opponent Cues rows with the whip opponents in Opponent ID, the new Stage ID and the bill in Bill ID (Side For when the party backs the bill, Against when it opposes), exactly like the ST290 rows. A skipped room gives no rewards, no penalties and takes no hours. |
| **Own Party Only** | Yes: seats only the player's own party (the caucus family). |
| **Reveal In Briefing / Loss Ends Level** | `No` hides a surprise room; Loss Ends Level blank = Yes (press conference and ambush are No). |
| **Show Transition / Transition Speaker Count** | A beat before the room when it is not a level's first slot. Yes on 233 stages today; blank is No. Every Media Ambush room shows one (Cameron, 2026-12-07): ST19 and the five bill-specific ambush rooms share the same three reporters and nine lines. |
| **Time Units** | **Hours** the room takes on the calendar (2 for most single rooms, 4 for committees, caucus, steering and floor debate, 3 for a TV debate, 1 for a floor vote or ambush). |
| **Win Δ District / National Awareness** | Awareness gained on a win; draft values by room type. |
| **Background ID** | Picture to borrow (4.3). |
| Win/Loss Δ columns | Jiban (constituency support), Yen, Reputation, XP, Party support. Numbers; blank = 0. |

### 4.2 Families and bill-specific copies

| Family | Rooms | Questions come from |
|---|---|---|
| Committees / hearings | ST01, ST09-ST18 | Stage Questions only |
| Floor debate, caucus, steering | ST02, ST03, ST08 | Stage Questions (usually few). **Every Act ends with its own "Floor Debate on {Topic}" (ST292 to ST341, copies of ST02) just before the vote; patron and drafted bills use the generic two-hour ST291.** |
| Press | ST04 conference, ST19 ambush | `press_conference` / `media_ambush` pool (+ Stage Questions) |
| Public | ST05 Town Hall, ST06 TV debate | `town_hall` pool / Stage Questions |
| Interest groups | ST20 Lobbyist, ST21 Policy Study | `lobbyist_meeting` / `policy_study` pool |
| Non-combat | ST07 Office Hours, ST22 Check-In | visitors and their dilemmas |
| Vote | ST23 | the bill itself (section 8) |

**Every bill level plays bill-specific stages, never a generic room.** Each is a **copy of its generic family room about the bill**, named "{Room} on {Topic}" ("Town Hall on Ainu Heritage and Language"), "Committee on Finance: {Topic}" or "Office Hours: {Topic}", with the family row's numbers, its own **Affinity column**, and every table that names the family room also naming the copy (Opponents, Stage Questions, Player/Opponent Cues, Visitors, Modifiers, transition rows). A new bill level repeats this for each room it chains. The seating rule follows the room kind before a colon, so "Committee on Finance: Topic" still seats only Finance members. `tests/test_bill_stages.gd` enforces: no generic room in a bill level, every combat stage seats people, every copy has questions of its own, a copy of a pooled room (town hall, policy study) has its pool cell set, and every stage resolves to a background.

**Bill levels: read the package checklist first (2026-12-14).** The copy rule above gives a new room its *rules*. Its *content* is written for the bill: set the cast with a Room Cast (people chosen by topic first, then party, members of parliament only), copy the family room's Background ID, write static Affinity values (never formulas), and give the room its own questions, cues and transition lines. See "Checklist for a content package" near the end of this guide.

### 4.3 Pictures: Background ID

A room's picture is `assets/backgrounds/{STAGE_ID}.png` if drawn; otherwise it **borrows** the picture named in **Background ID** (every stage from ST24 on has one: its family room, a hearing taking its committee's room). The cell may list **several pictures separated by semicolons**; one is chosen when the room's picture is set and kept while it is on screen. A picture whose name carries a **term** (`..._WINTER`, `..._SNOW`) is only eligible when the room's name contains that term or a related word (terms and related words are listed in `data/art.json` `image_terms`; Cameron edits them). Order of preference: a term picture the room invokes, else a picture with no term, else any. Names beginning `OUT_` are generic outside scenes (`data/art.json` `outdoor_scenes`; `python3 tools/outdoor_backgrounds.py` lists them and writes prompts); an undrawn `OUT_` picture shows the Town Hall (ST05) until drawn. A thematic outdoor room (a festival, school visit, harbor town hall) should list the matching `OUT_` pictures. Pictures need not be portrait; events and stages crop them to fit.

### 4.4 Recipe: a new room

**Copying a row with `wbx` (read this first).** Use `w.copy_row("Stages", "ST05", {"A": "ST272", "Stage (EN)": "...", "Background ID": "ST05"})`: it keeps numbers as numbers (a plain `rows()` then `append_row` round trip stores them as text), turns formula cells into plain values, accepts column letters or row-1 header text in the overrides, and refuses a copy that keeps the original key. Then `w.save()` and re-run the export. It copies one row only: the Affinity column, people, questions and cues are separate steps.

**For a bill's rooms use the package checklist, not this recipe alone:** it adds the Room Cast, the Background ID copy and the static-value rules.

1. Choose the family and read its live row. Add a Stages row (copy it), next `STxx`, named for the topic.
2. **Affinity tab**: add the `STxx` column (export error for Combat otherwise): two suits at 1.5 and 1.3, two at 0.5 and 0.7, two at 1.0, chosen from what the room rewards. Do **not** paste formulas into the new Stages row: its Segment check (W) and Favored suit (X) cells are formulas on older rows, but the Favored suit formula only reads Affinity columns B to V and already shows "—" for every stage from ST24 on. Write the audience shares so they add to 1 (the export errors otherwise), put `1` in Segment check and `—` in Favored suit as plain values. Shared formulas copied by hand are what made Excel ask to repair the file.
3. **Opponents tab**: add the `STxx` to the Stage cell of the people who belong there (existing people only; section 5). Or, for Non-combat, the Visitors tab.
4. Questions (section 6), cues (section 7), transitions (section 7), picture (4.3).
5. Put it in a level (section 3). A Combat room needs at least its Opponent Count of seated people.
6. Bot-trial it (section 10).

---

## 5. People: opponents, visitors, staff

| Who | Tab | Key facts |
|---|---|---|
| **Opponents** | Opponents | Opp ID (next **OP160**), Name, Title (overrides Role for display), Party, Affiliation (a BOxx), Role, **Stage** (every STxx they can be drawn for), Suit 1-3, attack/gain/block ranges (`min-max`, one number = fixed, `0` = never), **Tier 1 / Tier 2 Attack, Gain and Guard Bonus** (added to those ranges in a level of that tier; new people start from `1-3`, `1-3`, `0-1` and `3-5`, `3-5`, `0-2`), **Tier 1 / Tier 2 Attack, Gain and Guard Rate** (how often each move comes up in that tier: 1.5, 3, 2 and 3, 2, 1.5; blank = 1). A new person left blank here does not get harder in later levels. Opponents are drawn at random from everyone listing the room; the draw favours people met least and nobody is seated twice in one stage. |
| **Visitors** | Visitors | Visitor ID (next **VI196**; VI195 is Umi Sorazami, 2026-12-17), Role, **Stage** (rooms they visit), Reward/Penalty. **Any character ID** (2026-12-18): a Visitors row may use `CA##`, `CB##`, `DI##`, `VEN##`, `AC##` (borrows from Accusers: name, Japanese name, romaji, "Title, Group", gender) or `OP##` (borrows from Opponents: name, title, gender); fill only Stage, Reward, Penalty and Location. **Gender** (optional, 2026-12-17): `M`, `F` or `G` (a pair or group), blank reads they/their; a CA, CB, DI or VEN row borrows a blank Gender from the Area Characters tab, which has the same column. A visitor's reaction lines never write he, she, his or her: they write `{they}`, `{their}`, `{them}`, `{themself}` (capitalized `{They}`, `{Their}`, `{Them}` at the start of a sentence) and the game fills them from Gender (M he/his, F she/her, G or blank they/their). A third person inside a question (a neighbor, a cousin) is written out in the sentence, with the same pronoun in the question, choices and responses. Generic roles like "Fishing Cooperative Member"; bill visitors are "{Organization} Representative" (no invented person). A level can pin a visitor to a slot in `data/level_visitor_overrides.json` (hand-kept) and an opponent in `level_opponent_overrides.json`. |
| **Staff** | Staff | The hireable people (Role, tiers, costs, rewards, Biography, Role Flavor Text). Cameron writes Biography and Role Flavor Text. |

**Seating rules the export enforces:** a "Committee on X" room, and any hearing or study run by one, lists only MPs whose Role is that committee; the Special Committee (ST01) seats any MP who is not a minister; the Committee of the Cabinet (ST18) seats ministers and committee chairs (from Title); the Party Caucus is **Own Party Only** (each protagonist's party needs enough MPs listing it); press rooms seat the journalists (BO08). Outside those rules the same person may appear in several rooms. **People are canon**: raising a room's people count is done by listing it in more *existing* people's Stage cells where their job allows, or by reporting how many new characters it needs. A new person needs an Opponents (or Visitors) row **and** `Assets` rows for each expression (three for a visitor, six for an opponent, the name spelt identically in both). A staff portrait may be a plain `SF##.png` with no expression.

---

## 6. Questions

A question does three jobs: its **suit grades** scale the card that answers it, its **Theme** decides which organizations are pleased or set back, and standing feeds backing, party opinion and the vote-influence gate.

| Grade | Answering card | Organizations behind the Theme |
|---|---|---|
| **S** Strong | x1.3 this round | pleased +5; those in the theme's **Annoys** cell set back -3 |
| **M** Medium | unchanged | nothing |
| **W** Weak | x0.7 this round | the pleased organizations are annoyed -1 |

The multiplier stacks with the room's affinity; per organization one stage's net change is capped. **Rules for every question:** at least 2 S, at most 2 W, a W on at least one suit for a new question, no time references, no assumed past events. Room-tab questions (Press, Town Hall, Lobbyist, Study Session, Media Ambush) must also name no specific policy area (they fit any audience); **Stage Questions** are exempt, because specificity to the room's business is their point. **Spread across a batch** (Strong/Weak share per suit, from the master): Earnest 54/14, Emotional 38/27, Appeal 29/20, Data Driven 42/19, Divisive 35/38, Duplicitous 35/24; stay within about 15 points of each, no suit Weak on 0%, none Strong on more than 60%, each Strong on at least 20%. Report the table with a batch.

**Grading by suit.** Earnest wins on accountability or a plain commitment; Emotional on people and harm; Appeal on unity, belonging and favours; Data Driven on cost, evidence and yes/no; Divisive on loyalty, sides and in-group versus out-group; Duplicitous only where deflection is the smart move (usually Weak in public rooms).

### 6.1 Where questions live and how many a room asks

| Tab | For | Notes |
|---|---|---|
| Press / Town Hall / Lobbyist / Study Session / Media Ambush Questions | The five room pools | Theme must match a Question Themes row (join is case-sensitive). Optional **Asked By Party** / **Asked By Organization**. |
| **Stage Questions** | One or more rooms (Stage ID cell takes a list) | Asked first. Columns: Q ID, Stage ID, Question, Theme, six grades, Asked By Party, **Bill ID**, **Component ID**, Asked By Organization. |
| **Question Themes** | Theme -> organizations (and Annoys) | Reuse a theme before adding one; a new theme needs a Why cell starting "Draft". A theme mapped to nobody pleases nobody (export warning). Every organization should keep at least 15 questions across the game. |

A stage asks `questions per turn x turn limit` questions **in total**, drawn once into one bag (a `reset` room does not refill it per opponent). Stage Questions are dealt first, then the pool. Sizing: a room with no pool asks only Stage Questions, so write at least 3 (the committee norm) up to its turn limit, sharing general sets across rooms; a pooled room keeps its pool in play, so write at most about a third of the turn limit; a topic-pure room writes its turn limit and leaves Question Pool blank. A press conference asks exactly its turn limit. **Turning questions on in a room that asked none changes its difficulty** (the first Stage Question switches on the multiplier): bot-trial before and after.

**Who asks.** The asker is drawn from the people the room seats. **Asked By Party** (`PT05`, `PT03; PT06`, or `OWN` for the player's own party) and **Asked By Organization** limit it; if nobody of that party or organization sits in the room the question is not asked there (the export errors for a named party). A party-limited question may be written in that party's voice (section 7).

**Bill-scoped questions.** Leave Stage ID blank and set **Bill ID**: the question is dealt in any Combat room of that bill's level, up to half the questions the room asks. **Component ID** does the same for a patron/drafted bill's component.

---

## 7. Cues, transitions and level intros (the spoken lines)

### 7.1 Scope decides wording

| Scope | Where it can appear | May mention | Must not |
|---|---|---|---|
| **Universal** (no Stage ID / Opponent ID: Flavor Text, general cues) | Any room, any opponent | Only what is true everywhere | name a venue, audience, party, post, date or past event; answer the last move |
| **Stage-scoped** | That room, any opponent eligible there | The room's business and audience | name a party or person |
| **Opponent-scoped** | That person only | Their party's line, organization's interest, role | invent history or relationships |
| **Bill-scoped** (Bill ID, optional Stance) | That bill's level | The bill's subject; Support lines argue for it, Oppose against | state an opponent's party position as fact |

**No game terms in spoken lines** (Cameron, 2026-11-04): no character says "this level", "the next stage" or similar; speak of the vote, the hearing or the week instead. `tests/test_spoken_no_game_terms.gd` enforces it.

**The five Tone Guide rules** (universal lines; good practice everywhere; stage lines may break rule 2 for their own room, nothing breaks 3-5): (1) nine words or fewer; (2) universal setting; (3) no time references (now, today, again, still, already, always, never); (4) no invented history; (5) not a reply to what was just done. **Suit voice:** Earnest plain, first person, short; Emotional exclamations, faces, families; Appeal we/us/together/favours; Data Driven numbers, yes/no, no exclamations; Divisive us versus them, sides, labels; Duplicitous hedges, passive voice, ellipses. Party voice only in opponent-scoped (or party-limited) lines, from Cameron's lore (ruling 2026-11-30: his lore supersedes the workbook and these guides; a member's own sheet wins over the party's leaning, so a member may depart from it): **Butsutou** consensus-seeking centrists with a Buddhist conscience (environment first, peace, balanced budgets and stable government; cautious about markets); **Yezo Heritage Party** Ainu-first preservationists of local autonomy, rural life, heritage and the land, with cautious modernization (it leads the 2018 coalition under Rono's open-doors agenda); **Frontier Party** ambitious regionalists (infrastructure and innovation for rural areas, controlled global integration; split on trade); **Five Point Independents** maverick reformers and kingmakers (fiercely localist, anti-elite, for transparency, civic tech and decentralized fiscal tools); **Keizaijiyuutou** market technocrats (growth, deregulation, foreign investment, close to the US and Europe, hungry for power); **Country Initiative** populist nationalists (protect domestic industry, strong state planning, national identity, the strongest wish for unification with Japan). The key scores behind each are in the Pilot A batch's _Party Leanings sheet (2026-11-30). **Length:** opponent-scoped and stage-scoped lines may run to **twelve words** (Cameron, 2026-11-30; the established norm is about seven, so most lines should stay short); universal lines stay at nine.

### 7.2 Cue lookup (so you know what a row replaces)

| Tab | Read order, most specific first | Note |
|---|---|---|
| **Player Cues** (suit, verb attack/gain/block; Stage ID, Bill ID, Stance, Component ID, **Theme**) | bill + verb + stance, bill + verb, this stage + verb, this stage any verb, any stage + verb, any stage any verb, then the card's own five Flavor Text lines | A more specific tier **replaces** the less specific ones; rows at the same tier pool. Bill lines are chosen by the lean the player took. |
| **Opponent Cues** | bill (suit or opponent), this opponent in this stage, this opponent in this style, this opponent anywhere, the style's pool for this stage, the style's pool anywhere | An opponent picks a style by weight (Suit 1 55%, Suit 2 30%, Suit 3 10%, other 5%). **Side columns (Cue 1 to 5 Side):** every line on a row with a Bill ID or Component ID carries a Side, blank (Neutral, anyone), **For**, **Against**, or **Ally**. An opponent may say Neutral lines plus their own side's: a supporter says For lines to a player who opposes the bill, a critic says Against lines to a player who supports it, and anyone on the player's own side says Ally lines instead (Ally rows with no Bill ID are shared by every bill). **An Ally line is heard by a player on either side**, so mark one that fits only one: **Ally For** ("Paint the locked clinic door", heard when both support it) or **Ally Against** (when both oppose it). Both need a Bill ID. Never write a line that assumes the player's stance on the wrong side ("You would ask us to ..." is an Against line). Within a level no line repeats while unused ones remain, so write enough lines per cell: `tools/cue_coverage.py` lists pools that would run dry in 30 turns. An opponent-scoped row follows that person into every room unless a Stage ID is set; leave Stage ID blank only for party leaders. |

**Own rows and theme rows (M13 and M14, Cameron, 2026-12-01).** *Own rows:* when more than one Player Cues row names a room for a suit and move, the rows that list the **fewest rooms** are that room's own rows; they play at the Balance chance **Player Cues: Own Room Row Chance** (50%), the other (shared) rows the rest. So a committee's own row is no longer drowned by the shared rows that list all 85 committee rooms. Rows that list the same number of rooms still pool. *Theme rows:* an optional **Theme** column (one or more Question Themes names, separated by semicolons like Stage ID) ties a row to the theme of the question the card is answering. **Suit** is required; **Verb** is optional (blank = attack, gain and block); **Stage ID** is optional (blank = every room); a theme row has no Bill ID, Reply Kind or Stance. **Order:** bill rows first (as before); then theme rows at the Balance chance **Player Cues: Theme Line Chance** (40%); then the room's own rows at the own-room chance; then the shared rows. With no matching theme row, or a missed roll, the own and shared split of 50/50 applies.

**Sizing.** Cover a cell you write with at least two rows (10 lines) so it is no thinner than the universal pool; cover attack, gain and block for the suits the room favours; an uncovered cell keeps the card's own lines. Committee-style rooms are appended to the Stage ID list of the committee Player Cue rows.

### 7.3 Transitions

A transition plays before a stage that is **not first in its level**, shows one exchange, and the banner holds a line for about 4 seconds. **Transition Cast** (Stage ID, Character ID: an OPxx or SFxx; a blank Stage ID is a wildcard), **Transition Backgrounds**, **Transition Dialogue** (Character ID, Stage ID, Character Line, Player Reply, Bill ID, Stance, Component ID). Lines: character up to about 18 words (110 characters), reply up to 8, no numbers; describe the room's feel in-world, never energy, turns or thresholds. A cast member needs at least one dialogue row or they never speak; staff speak only if hired. A speaker is drawn from the wildcard cast plus any room-scoped cast, then a line from that character's rows, so for a topic room give **every** cast member a room-scoped line. A transition may open with the player's own **thought** (a `PLAYER` row; Balance lever `transition_player_thought_chance`). Media Ambush shows none. A room that fires often needs at least 3 variants. Bill rows are preferred over general ones. A row with the Character ID **`OPPONENT`** (and a Bill ID, which is required) is a line **any opponent** may say in a level about that bill, so a bill is heard from every opponent and not only from those with rows of their own; keep it neutral about the speaker's side. A line one opponent has said is not said by another in the same level. Five such drafts exist for each of the 50 bills (three neutral, one for a player who supports it, one for a player who opposes it).

### 7.4 Level Intro Cues and Thoughts

**Level Intro Cues** (Level ID, Role, Cue Text): a hired staff member's own line about a level, shown between the Office and its first stage; every hired role with a row speaks, in Staff-tab order; a level with no rows skips the screen. Role is one of the Staff-tab roles (Policy Research Assistant briefs on substance, Media Spokesperson on optics, District Representative on stakes at home). Under about 12 words, in that person's voice, no mechanic talk (no "stages", "win" or numbers), and do not hint at a room whose **Reveal In Briefing** is No. **Level Intro Thoughts** (Level ID, Thought Text): the player's own private thought for the level.

---

## 8. Bills, votes, laws and patron bills

| Tab | Unit | Rules |
|---|---|---|
| **Floor Vote Bills** | one bill, `BIxx` (BI01-BI50) | Name, description (the scroll text), three Favorability Δ (Supportive/Opposed/Neutral; scale by how salient the bill is: high +5/-5, ordinary +3/-2, low +1/-1), Influence Bonus columns, **Vote Requirement** (Majority, Supermajority or blank), **Proponent Party**, optional **Stakeholders Override**, and the six dossier columns **Who Gains, Who Pays, Case For, Case Against, Main Risk, Middle Ground** that fill the "Read the Bill" page (a blank cell skips its section; `test_bill_dossier.gd` requires them for every bill; each side argues its strongest honest case). A bill is named by exactly one level; the level names it in a stage slot. |
| **Floor Vote Party Positions** | six rows per bill (PT01-PT06) | Yes + No + Abstain must equal that party's seat count (Butsutou 19, Yezo Heritage 14, Frontier 27, Five Point Independents 5, Keizaijiyuutou 25, Country Initiative 11 = 101; the exporter warns). Disposition Supportive/Opposed/Neutral. A high-salience party is about 90-100% unified, medium 70-89%, low 55-69%; a Neutral position mostly abstains. Cue Text: the party leader reacting, under about 12 words, no mechanic talk. |
| **Vote Influence Cues** | per bill and direction | **A bill passes only when Yes reaches a majority of the whole house (51 of 101); abstentions count against it.** Compute each bill's default outcome: a bill that fails by default needs a "Flipped to Pass" cue, one that passes by default a "Flipped to Fail" cue. |
| **Law Effects** | per bill per outcome | Beneficiaries +2/+3, those it hurts -2; failed rows mirror smaller; Timing Once or Each level. Money columns: **Funds** is the player's own 円; **Campaign fund** (2026-12-15) adds to the campaign fund instead (up to its limit; a minus takes from it, never below 0); **XP** is Political Capital. **Do not enter voter segments (SG01 to SG05) in Effects**: nothing reads them (Cameron, 2026-12-15); move a segment's people through their organizations. House rule: **every organization is pleased by at least one bill outcome and annoyed by at least one** (the playtest rubric checks it). |
| **Party Values / Party Standing** | reference data | Use as the reference when drafting positions and effects. |
| **Bill Components, Patron Bills, Bill Level Templates, Visit/Trade Questions** | the patron system | Components are the parts of a composed bill (slot, owner organization, hearing committee, gains/loses, each-level effect, excludes, amend options). A Patron Bill names an organization, kind (Favor or Flagship), components, an ally and a template, plus its request/accept/decline/pass/fail lines. A **Bill Level Template** lists tokens (`PATRON_VISIT`, `HEARING`, `PUBLIC`, `CAUCUS`, `MP_VISIT`, `LOBBYIST_TRADE`, `VOTE`; the last must be `VOTE`) and, for `PUBLIC`, the room per organization tier (Public Room (Constituency/National) columns, defaults Town Hall and Press Conference). Component-tagged rows (Component ID on questions, cues, transitions) reach the composed bill. |

**Recipe: a new bill level.** (1) Bill row, six Party Positions rows (seats add up), Law Effects, Vote Influence Cues in the right direction. (2) The level and its bill-specific stages (3, 4.2). (3) Bill-scoped questions, cues and transitions (6, 7), a bill visitor for Office Hours, Level Intro Cues and a Thought, an Office Ticker line per outcome. (4) Check every organization still has a stake (Law Effects).

---

## 9. Events and the week layer

### 9.1 Events (Events and Event Choices tabs)

An event is a screen of flavor text with two to four fixed choices; each choice rolls its own ranges. Next free **EV152**; shop items: see `NEW_CHAT_STARTUP.md`. Writing a chain of events: `design/EVENT_CHAINS_GUIDE.md` (context, intent and a questionnaire).

| Events column | Meaning |
|---|---|
| **Trigger** | `Followup` (only scheduled by a choice's Followup commitment), `Buyable` (an arranged event: listed under Events, price paid when arranged), `Random` (may arrive after a level or week end; Balance chance, weighted), `Dated` (a scripted event on **On Date**, forced the first time the Office is open on or after it, once per run; **Speaker Title** names the opponent shown) |
| Available | `Weekday`, `Weekend` or `Both` |
| Hours | 1, 2 or 4; a weekend event must fit the hours left, a finished work week takes none |
| Cost (Funds / XP), Weight, Cooldown Hours | price and frequency |
| **Is Repeatable**, **Activation Duration**, **Repeat Duration Gap** (2026-12-20) | **Is Repeatable**: `No` (once a run) or a number of repeats after the first showing; blank means once for a Random event and unlimited for any other trigger. **Activation Duration**: `YYYY.MM.DD to YYYY.MM.DD`, the dates between which it can arrive or be arranged. **Repeat Duration Gap**: weeks that must pass between showings (the run keeps each event's count and last day). All three are optional. |
| Min District / National Awareness | the player must be known enough |
| **Needs Dues Owed** | arrives only while party dues are carried over |
| **Image** | one background ID, or several separated by semicolons; one is chosen each time and the result screen keeps it. Term pictures obey the event's title and flavor (4.3). Outdoor events use `OUT_` scenes. A picture with no file is an export warning (an `OUT_` one just shows the Town Hall). |

| Event Choices column | Meaning |
|---|---|
| Event ID, **Choice** (A-D), **Choice Text**, **Result Text** | Either text cell may hold `@some.key` to read a Text-tab row (the export swaps in the English; an unknown key is an error). The Decline choices use this. |
| Funds Cost, Funds Δ, XP Δ, Constituency / Reputation / Party support Δ, District / National Awareness Δ | Ranges (`min-max`, a bare number is both). Never put a penalty in XP. |
| **Rewards** | Organization standing in the usual format (`BO06 +1; BO20 -1`) |
| **Unlocks Level** | Reveals a gated level (the event is one way in) |
| **Commitment** | What the choice costs on the spot (2026-10-31): `Hours N`, `Funds N`, `Item SHxx`, several separated by semicolons. The choice shows its cost, greys out ("Insufficient Work Hours", "Not enough Funds", "Needs: ...") when it cannot be paid, and pays when taken. Visitor Questions have the same per choice (Commitment A-D). Keep at least one choice per event or question that costs nothing (the export errors otherwise). **Promises** (owed later): `Promise Item SHxx within 48 for BO06`, `Promise Hours 2 within 72 for BO04` or `Promise Funds 100000 within 120 for BO15` (Funds are taken from the Promises panel when the player pays; nothing is held in the meantime, and a promise still unpaid at the deadline is broken. A choice that owes both hours and Funds gives its own kept and broken terms to the first promise only; the other uses the Balance defaults) (`within` defaults to the Balance lever; `for` defaults to the first organization the choice raises). **Follow-ups:** `Followup EVxx after H` schedules an event (Trigger **Followup**, never random or for sale) for the first Office visit H game hours later; today EV62 (EV38 A), EV63 (EV27 B), EV64 (VQ47 A), and EV74-EV82 from the 2026-11-08 casework batch (VQ01, VQ398, VQ399, VQ402, VQ404, VQ410, VQ420, VQ422, VQ423). The player keeps it from the Office's Promises panel; kept = standing with that organization, broken when it falls due = standing and Reputation lost (Balance "Promise: ..." levers). Regional goods for gifts: SH25-SH32 (Aomori apples, Tsugaru lacquer chopsticks, dried scallops, wind-dried salmon, milk caramels, white chocolate cookies, Nebuta hand towel, district sake). |
| **Starts Level** | Starts a level (2026-10-31): the choice opens that level's usual briefing; **Go in** takes the choice (its rewards and the event's own hours) and begins the level, **Back** returns to the event with nothing taken. The level must be marked **Event Only** on the Levels tab (it then never shows in the Office list) and should be one stage; the export errors otherwise. The choice greys out with "Insufficient Work Hours" when the event's hours plus the level's do not fit the hours left, and the event screen shows its duration from the quickest choice to the longest. Give the starting choice a small direct reward so the Decline rule has something to scale. |
| Dues Δ | A negative number writes down the carried balance |
| **Accusation** (2026-12-17) | A hand-made claim ID (`H09`, a Claims row with Source Hand-made) that the choice lodges as a Rumor! or Scandal! when taken. The claim names its own Accuser. Say in the choice text that the person will say so publicly: no surprise accusations |
| **Staff Loyalty** (2026-12-17) | A whole number added to **every hired person's** Loyalty when the choice is taken (a cost is negative, within -30 to +15). This is how "asking the staff to work extra" is priced: the choice text is flavor, the Loyalty is the cost, and no wage is withheld. A line tells the player afterward; say the cost in the choice text beforehand. Pair it with `Needs` `office_staff_hired` so the choice shows only when someone is hired, or a player with no staff gets the benefit for free |
| **Staff Loyalty Who** (2026-12-17) | Optional: who the Staff Loyalty change is for. Blank = every hired person; a staff ID (`SF03`); a role name (`Media Spokesperson`, everyone hired in that role); or `delegate` (the person this choice sent, needs a Delegate Role). Someone who is not hired is not reached and no line is shown. Needs a Staff Loyalty number; the exporter checks the ID, role and word |

**Event levels today:** LV98 Radio Debate (ST271), LV99 Radio Call-In Hour (ST272), LV100 the Fisheries Cooperative's meeting at the harbor (ST29, OP121 pinned in `data/level_opponent_overrides.json`), LV101 Campus Q&A (ST273, the three Students United members); started by EV51-EV53 and by the converted EV36 A, EV27 A and EV50 A.

**Rules.** Every event needs at least one choice and every choice lettered once. A choice whose text contains one of `data/rules.json` `staff_delegation_phrases` ("a staff member", "a staffer", "a deputy") is greyed out with "No staff hired" when nobody is hired, so word a send-staff option with one of those phrases. **Decline:** a Random event whose choices have no decline-like option gets a **Decline** choice whose penalty is **1.5 x the shortfall of sending staff against accepting** (choice A), applied as a loss and rounded half up; an event with no send-staff choice counts staff as giving nothing. Scale Constituency, Reputation, Party, District, National and organization standing; never XP, Funds, dues or unlocks. Label `@event.decline`, result `@event.decline.EVxx`. The one-off generator in `tools/workbook/archive/b9/decline_options.py` is **not reusable as it stands**: its Decline wording is a fixed table of the 17 events, so a new event stops it with a `KeyError`; for a new event add the Decline row by hand (or add the event's line to that table first) using the rule above. It reads `data/*.json`, so export before running it. Keep every event inside the content budget used by Office Hours (below): meaningful rewards cost something somewhere.

### 9.2 Hosted events, shop events and the week

- **Hosted Events + Event Options**: the walking tour (Constituency organizations) and dinner (National): three steps of options with tags; organizations like and dislike tags (**Organization Tastes**); **Reaction Lines** give guest reactions. Hosting an organization reveals one of its hidden levels. Items **SH19/SH20** and the Shop **Hours** column take 4 hours.
- **Calendar**: five 8-hour days pooled into a 40-hour work week, an optional 2 x 4-hour weekend, then "Pay Party Dues and Go Home". **Party dues**: a base plus a step per 15 Party support above 40 plus a share of the week's Funds earned (Balance "Dues Reward Percent", 10% at Standard), less National Awareness relief; unpaid dues roll over and cost Party support, backings and standing (Balance "Dues: ..." levers). Awareness meters (District and National) and **Awareness Effects** rows are data.
- **Office Ticker** (`ticker_id`, `condition_type/target/op/value`, `text_en`, optional `weekdays`, `from_date`, `to_date`, `yearly`; dates YYYY.MM.DD, inclusive; `{player}` fills the protagonist's name) and **Office Notices** are Office flavor lines under conditions (staff, meta thresholds, `always`, or a law passed/failed).

### 9.3 Office Hours content (visitors and dilemmas)

A visitor question has **no right answer**: each of the four choices carries its own **Effects** (a target list like `BO06 +3; BO04 -1`: organizations, a pool `BO01|BO02 +1`, a tier `TIER:Party +1`, a shop item or a modifier; a range is `BO06 +1-3`; Sanban variables are not supported), **Response** (what the visitor says back; 14 words or fewer, no time words) and **Reaction** (a short stage direction). A choice with blank cells falls back to the visitor's Reward/Penalty. **Budget (enforced by `tests/test_office_hours_engine.gd` on every real question):** each choice is 2 to 7 points counting minus signs as plus; any choice gaining more than 1 also costs something somewhere; at least one choice pleases someone by +3 or more; no more than two choices net 2 or more; typical mix: a friend-pleaser, a rival-pleaser, a middle path (+1) and a refusal (-2 to -4). Standing from visitors is flat. Festival and district-activity pools are local-only visitors (not in ordinary Office Hours); a bill's visitor appears first in that bill's Office Hours.

---

## 10. Dependency checklist and verification

### 10.1 If you add X, also touch Y

| You add | Also needed |
|---|---|
| A **stage** | Stages row; Affinity column (Combat); seated people (Opponents Stage cell, or Visitors, enough of them for the room's seats); Background ID; appear in a level; questions/cues/transition rows as sized; Assets row only for new art files. **Modifiers tab, Effect Target cell**: a backing that applies to a family of rooms lists their stage IDs (`ST05; ST122; ...`); a new copy of a family room must be appended to every modifier that names its family or the backing silently does nothing there (one test, `test_party_bodies.gd`, checks only M47: every stage named "Town Hall" or "Caucus") |
| A **bill-specific room copy** | the above, plus its name added to every table that names the family room, bill-scoped rows, and a Background ID of the family room |
| A **level** | stage slots reachable; tier, cooldown, costs as numbers; Level Intro Cues + Thought; if gated, an event Unlock or Host Org; if a bill level, section 8 |
| An **opponent** | Opponents row (Stage cell, suits, ranges), Assets rows (six expressions), cue rows if they should sound distinct, name identical in both tabs |
| A **visitor** | Visitors row (Stage cell), two or more dilemma questions inside the budget, Assets rows (three) |
| A **question** | a Theme that exists (or a new Question Themes row with a "Draft" Why), six grades, asker limits if party-voiced |
| An **event** | Events row + choices; Decline choice if Random and none exists; Image; an Unlock/Host path if it reveals a level |
| A **new sentence the game says** | a Text-tab row asked for by a literal key (`Text.say("a.b")`); money placeholders named `cost`, `price`, `count` or `yen_...` so they get commas |
| A **number the code uses** | a Balance-tab row read with `DataDB.balance.get(...)` or `Levers.num(...)`; `tests/test_balance_keys.gd` fails on a missing key |
| A **venue activity** | Venue Activities row (hours, Funds, limits, a result sentence, rewards); Venue Lines of its Pool if it deals lines; optional Venue Milestones (see its section: only uses the game counts can have them) |
| A **venue milestone** | Venue Milestones row: the activity's ID, a Count not yet used for it, Result Text, and any Rewards, District Δ or Funds Δ |
| A **Directive** (a weekly target for the party whip) | Party Weekly Targets row: Party ID, Booster ID, a standing range, a target change, Reward and Penalty; a week with no matching row has no Directive |
| An **accusation** | Accusers (two or more per organization), Claims (both kinds, several per tag, a few any-fit), Outlets (a National paper that lodges Scandals); a hand-made claim is fired by `accusation:H01` in a Decision! scene's Activates |
| A **Decision! scene that starts something** | Activates cell with `level`, `stage`, `vote`, `event`, `unlock`, `venue`, `campaign_staff`, `challenge` or `accusation` entries; the exporter says which ID is wrong |

### 10.2 Hand-over checklist

1. `python3 tools/export_data.py` ends **No errors**; read the warnings (unmapped theme, seats not adding up, picture with no file). `--accept-wording` only when Text rows were reworded on purpose.
2. After a bill import also run `test_canon_names`, `test_bill_stages`, `test_bill_content`, `test_bill_visitors`, `test_visitor_question_bills` and `test_spoken_no_game_terms` (the list in "Checks every bill import must pass"). `python3 tools/workbook/check_formulas.py` and `tools/verify.sh` (about 2 minutes; `--quick` for a fast check) say all clear.
3. `python3 tools/content_depth.py` (the **three-times rule**: every room holds at least three times the content a run meets: questions 3 x turn limit, people 3 x opponent count, each cue cell 3 x its moments, transitions at least 3 exchanges). One general question or cue row can serve many rooms by listing them in its Stage ID cell.
4. A new or changed room: `PLAYTEST_PROTAGONIST=PC02 PLAYTEST_STAGE_TRIAL="STxx:40" .tools/godot --headless --path . tools/playtest_optimal.tscn` and report the win rate (a fair room is won roughly half to most of the time; questions make a room easier).
5. Anything touching organizations, bills or votes: `xvfb-run .tools/godot --path . tools/rubric_playtest.tscn` still scores full marks.
6. **README tab**: Cameron's overview still says "259 stages, 82 levels"; update its counts when you add stages or levels. Mark new rows as drafts where a Why/Note cell exists; keep numbers as numbers (the master has a few hundred text-typed numbers the export tolerates, but do not add more); re-read current values from today's workbook before editing existing rows.
7. Hand over an audit: ID ranges and collisions, seat totals per bill, default outcome against cue direction, Strong/Weak share per suit, questions per room against turn limit, cue lines per (suit, verb) cell, transition word counts, rooms in no level, seated people per room against Opponent Count, and every new place or institution listed for Cameron.

### 10.3 Pitfalls that have happened

| Problem | Rule |
|---|---|
| An edit written against an older workbook undid a later fix | Re-read current values; Cameron's uploads can land on `main` while you work: take his file and re-apply your edits with `wbx` |
| Numbers typed as text (tier, cooldown, costs) | Number cells only |
| Too many Stage Questions on a pooled room hid its pool | Section 6.1 sizing |
| Questions switched on for a room that asked none, with no difficulty check | Bot trial before and after |
| One suit Strong on 90% of a batch | Spread targets |
| Cue pools thinner than the 10-line universal pool | Two rows per cell |
| Transition lines too long for a 4-second banner | 18 words / 8 words |
| A room in no level | Section 3, step 7 |
| Same hand/energy/gaffe numbers on every new room | Vary inside the family's range |
| Amounts without commas ("100000円") | `cost`/`price`/`count`/`yen_` placeholder names |
| A picture name that never loads | IDs are exact; a typo only warns for non-`OUT_` pictures |
| An Office Hours room with no seated visitor, or fewer visitors than seats | The export now **errors** on a Non-combat room no visitor lists (rooms in `data/rules.json` `rooms_without_visitors`, today the patron visit ST263, are exempt) and warns when visitors are fewer than seats |
| A stage's Background ID with a typo | The export now **errors** unless every entry is a stage, an outside scene (`OUT_`) or a file in `assets/backgrounds` |
| A new outing or festival | `tests/test_district_activities.gd` is data-driven: any single-stage, Weekend OK, non-crisis Non-combat level is checked for a pool at least as big as its seats, two questions for each visitor written for that room alone, distinct visitors with questions, and a weekend-sized duration |
| `content_depth.py` on a brand-new room | It has no measured plays for it and assumes a default; run `tools/measure_plays.sh` for a real figure |
| A made-up government body in a cue ("Environment Ministry", "Finance Committee", "Health Ministry") | Canon forms only (`CANON_RULINGS.md` section 6); `test_canon_names` catches it, and it was missed once by running only the quick tier |
| A cloned stage with no Background ID | `test_bill_stages` fails ("has no background to show"); copy the family room's Background ID |
| Affinity pasted as a formula | Static numbers only |
| A whip seated in a floor debate | Transition speaker only; Room Cast decides who sits |
| A test that pins a count of content (events, levels, tasks) | Compare with the loaded data or use a greater-than-or-equal check |
| Sending hundreds of mirrored attach rows | The importer derives the Opponent Cues, Player Cues and Stage Questions attaches; send only Visitors attach rows |

---

## 11. What this guide replaces, and what stays

Replaced and deleted (2026-10-29): `design/WORKBOOK_EXPANSION_GUIDE.md` (the 2026-10-12/13 expansion guide, counts and room list out of date, missing events, calendar, bill-specific stages, pictures), `design/CONTENT_PROMPT.md` (early cue/question drafting prompt), `design/LEVEL_INTRO_PROMPT.md`, `design/FLOOR_VOTE_PROMPT.md`, `design/VISITOR_DILEMMA_GUIDE.md` and `design/EXPANSION_DRAFT_FEEDBACK_2026-10-13.md` (feedback on one finished draft). Kept: `design/EDITING_TEXT.md` (rewording existing text), `design/OUTDOOR_BACKGROUNDS.md` (the outside scenes), the art prompt and checklist files, `design/PLAYTEST_CHECKLIST.md` and `design/PLAYTEST_RUBRIC.md`, `design/GAME_DESIGN.md`, and the archived batch scripts in `tools/workbook/archive/`, which remain worked examples of how each earlier batch was generated.

**When the workbook is not enough (ask Cameron first):** a new kind of room (a new Mode or Bar Model); a sixth room question pool; any new column a script must read.

## Which office a new event, notice or visitor belongs to (2026-11-20)

Events, Event Choices (the rows that make a promise), Office Notices, Office Ticker lines and Visitors each have an optional `Location` column: **Capitol**, **District** or **Either** (blank means Either). A District event is casework (constituents, the local harbor, a festival); a Capitol one is the Assembly's business (committees, lobbyists, the press gallery, fellow members). A new Random event with no Location arrives at both offices. A promise takes its choice row's Location, or where the player stands when it is made, so an hours promise to "spend two hours with the fishermen" should say District. The audit that proposed today's tags is `design/review/p11_two_offices_audit_2026-11-19/` on the branch `review/p11-two-offices-audit`.

## Place tokens in event text (2026-11-20)

Write `{place:harbor}` (a type from the **Places** tab: district_office is `{office_city}`, then station, travel_route, town_hall, harbor, onsen_town, mountain, farmland, fishing_grounds, school, university, hospital, shrine_temple, market, festival, factory, energy_site, island, landmark, ainu_site, beach, ski_area, park, community_hall) where the line would otherwise name a real town. The token gives the whole name, so write "at {place:harbor}" and not "at the {place:harbor}". List every type the event uses in the Events tab's **Needs Place** column (separated by ";"): an event is never drawn for a protagonist whose district lacks one, and the exporter refuses a token that is not listed. **Arena names (2026-12-27)** in the Stages tab may end with one too, after a comma: "Town Hall on Harbor Dredging, {place:harbor}". Every protagonist needs a place of that kind, and the exporter checks it. Several names for one type are picked between by event, so a flavor line and its results agree.

## Local groups in event text (2026-12-29)

Write `{group:BO06}` where a local group should speak for an organization. The **Local Groups** tab holds the names: Organization ID, Name (EN), Protagonist (blank = may appear anywhere), and Town, which is for you to read. The game picks one from the player's own district or from anywhere, always the same one for an event, its results, and its follow-ups. It works in event titles, setups, choices, results, kept promises, level purposes, and claim stories, **not** in visitor questions. Write "the" yourself, and a verb that fits a plural name too ("members of the {group:BO06} put up a sign"). The event card then says whom the group speaks for ("Neighborhood Associations, through the Early Sun Neighbors") when the organization is in Lead Organizations and its chip is in the setup. The export stops when a chip asks for an organization that lacks a name for some protagonist.

## A level for one protagonist (2026-11-20)

The Levels tab's optional **Protagonist** column keeps a level to one protagonist: write an ID (`PC01` to `PC04`); a blank means everyone. Set **Location** (Capitol or District) at the same time: a District level reads naturally in place tokens (`{place:harbor}`) in its purpose line, a Capitol one in the Assembly's business. Copy the nearest existing level row (`tools/workbook/wbx.py copy_row`) and change it rather than starting empty. A level's stages must still fit the work week (a weekend level must fit a 4-hour day).

## Event lead organizations (2026-11-21)

The Events tab has an optional **Lead Organizations** column: up to two organization IDs (`BO19` or `BO05; BO16`). A lead is an organization the event's own title or flavor text **names**, usually the one bringing the issue forward. An organization that only gets a passive plus or minus from one of the choices is **not** a lead. A blank cell means no lead, and the card shows nothing. The event card shows each lead's icon and name under the story.

The exporter errors on more than two, or an ID that is not an organization, and warns when a lead is not named in the event's own title or flavor. `python3 tools/audit_event_leads.py` lists what needs a look (events that name more than two, a lead that is not named, organizations named only in a choice).

## Seasonal visitor questions (2026-11-22)

The Visitor Questions tab has a **Seasons** column like the Events and Levels tabs: `Winter`, or `Autumn; Winter`; blank means all year. A question with a Seasons cell is only asked in those seasons' months (the table is the Rules tab's `seasons`). If none of a visitor's questions is in season, any may be asked, so a visitor is never left without one.

The tab also has a **Bill ID** column (2026-12-14, Cameron). A question with a Bill ID is asked only in that bill's level, and there it comes before the visitor's general questions; a blank cell means any Office Hours the visitor attends. Use it whenever a question names a bill or its subject, so an everyday visitor can carry bill questions without asking them in unrelated rooms. The exporter checks the bill exists.

## Decision! scenes (2026-11-21)

A Decision! scene is an event the calendar schedules, shown on the red DECISION! card. The **Decision Scenes** tab holds one row per scene; the title, flavor text, choices and their rewards stay in **Events** and **Event Choices**.

| To make | Do this |
|---|---|
| A **Mandatory** scene | An Events row with Trigger `Dated` and an On Date; a Decision Scenes row with that Event ID, Kind `Mandatory`, **Opens** equal to the On Date, an Office and a Speaker (opponent, staff or visitor ID). It opens by itself on that day and moves you to its office, free. |
| An **Optional** scene | The same, with Kind `Optional` and a **Closes** date. It never opens by itself and never moves you: the Events screen lists it (with its days left) at its own office. If the window closes unopened it lapses and applies **Event Choices letter `L`** for its event (never shown as a button; any reward or cost column works as the penalty). |
| A **follow-up** | An Events row with Trigger `Followup`; a scene row with **Follows** (the earlier scene's ID), **Delay** (days after that scene was answered) and optionally **Follow If** (the earlier choice letters that lead here; blank = any; `L` for a lapsed Optional scene). Leave Opens blank. Up to five follow-ups in all under one first scene, branching allowed. An Optional follow-up needs a Closes date. | **Follow If `law_passed`** (2026-12-15): the follow-up comes only once the Floor Vote that the earlier scene started (its Vote Bill, or `vote:BIxx` in Activates) stands as a passed law; never after a failed vote, and once only (a scene fires once). Use it for a scene that must follow a bill passing, with `accusation:H01` in Activates for a hand-made Rumor! or Scandal!. **Follow If `level_not_played`** (2026-12-17, Cameron): a deadline scene. The earlier scene must unlock a level (`unlock:LVxx` in Activates); the follow-up comes Delay days after that scene was answered (a Delay of 90 is about three months) and **only while the level is still unplayed**. Once the level has been played, win or loss, the follow-up never comes. Choice letters may sit beside the word (`A; level_not_played`) and still apply. Put `accusation:Hxx` in its Activates for the Scandal!.
| A scene **a bar at an extreme** opens (2026-12-24) | A Mandatory scene with Opens, Follows and After Law blank, and an Events row with Trigger `Bar Extreme`. The Bar Extremes tab names it as a Folder Event ID or an Overturn Event ID, and that row must be Active. Follow-ups work as usual |
| A **landing** scene (2026-12-24) | A Mandatory scene whose **Office** is a city's Zone (`Rome`), with Opens, Follows and After Law blank, and an Events row with Trigger `Followup`. It opens by itself the first time the player lands in that city, one for each city. Scenes that follow it count their Delay from its answer, which is on the Monday: 2 is Wednesday, 4 is Friday, and give them the same Office. From the Friday scene, 3 is Monday at home (Office `Capitol`). |
| **Whose** scene it is (2026-12-25) | **Protagonist** (optional): `PC01` to `PC04`, more than one separated by semicolons. Blank means everyone. A scene marked for one protagonist never reaches another. Its follow-ups are marked the same way. A city may have more than one landing scene if they are for different protagonists or their events' **Activation Duration** windows do not meet; the exporter checks it. The five follow-ups a first scene may have are counted for each protagonist |
| Something a scene **starts** | The **Activates** cell: `level:LV12; stage:ST30; vote:BI51; event:EV30; unlock:LV98; venue:VN10; campaign_staff:CS02; challenge:CM01x3in14; accusation:H01` (the last four are the campaign and accusation kinds: a venue opens, a campaign staffer is found, a campaign challenge starts, a hand-made Rumor! or Scandal! is lodged), each optionally limited to some choices with `@A,B` (`vote:BI51@A`). A vote is a Floor Vote on a bill or motion row in the Floor Votes tab; a debate-then-vote is a level ending in that vote. |
| Pictures | Name them in **Scene Picture** (`DEC_EV47_1`). With none, the scene shows `DEC_PLACE_CAPITOL` or `DEC_PLACE_DISTRICT` if drawn, else the event's Image cell. `tools/art_checklist.py` lists what is missing. |
| A **whip scene** (P15) | A Decision Scenes row with a **Whip Bill** (a Floor Votes ID) and, on the choices that push back, `stage:ST290@B,C` in Activates. Leave **Speaker** blank to have the player's Party support pick the whip (set **Minister** to an opponent ID for the 90 to 97 band; the Parties tab holds each party's three whips and leader). Name a Speaker (and optionally a **Whip Line**, Aye or Nay) for a fixed whip who whips everyone, like OP29. Word the choices relative to the line ("I'll vote with the party") so one set of rows serves every party. The whip's lines are Opponent Cues rows with the whip opponents in Opponent ID, Stage ID ST290 and the bill in Bill ID (Side For when the party backs the bill, Against when it opposes). |
| A **vote scene** (P15) | A scene whose **Vote Bill** names the Floor Vote it ends in; set that bill's **Decision Scene** cell to the scene. Its one choice is "Take your seat". The bill's party positions hold the story's real votes. |
| A **longer chain** (P15) | Only with Cameron's approval: **Max Follow-Ups** on the first scene (the usual limit is 5). **Must End By** on the first scene fails the export when a vote scene falls after it. |
| Speakers | **Speaker** and **Second Speaker** with a **Speaker Face** (`neutral`, `attacking`, `gaining`). |

The exporter checks every cell and says what to fix. A scene fires once: answering it, or letting an Optional one lapse, is remembered for the run.

## Venue lines (P16, 2026-11-23)

The Capitol venues (Venues, Venue Activities, Venue Lines tabs) deal gossip, people watching and rhetoric tips. The full spec is `design/proposals/CAPITOL_VENUES_SPEC_2026-11-23.md`.

**Library Documents (P18, 2026-11-24).** The Library's Codex reads the **Library Documents** tab (IDs `LD01`...): Category (`party_platform`, `ne3`, `history`, `minister_profile`, and from 2026-12-07 `law`, `record` and `organization`, and from 2026-12-25 `place`, each a Codex heading; the heading is a Text row `codex.category_<id>`; a row with neither a Body nor an Unlock yet is an unfinished profile and stays hidden until both are filled in), Order, Title and Title JP, Kicker (the small line over the title), Body (paragraphs split by a blank line), Party (a party ID, for `own_party`), Unlock (`start`, `own_party`, `line`, `law`), Unlock Value (for `law`: `BI12 passed` or `BI12 failed`), Hint (shown while sealed) and Note. A `line` document must be named by a Venue Lines row's `Unlocks Doc`, and every `Unlocks Doc` must name a real document; the exporter checks both, and that a `law` bill and an `own_party` party exist. **A Note that begins `DRAFT` hides the row from players** (the exporter warns so none is forgotten): no placeholder is left since 2026-12-25 (LD01 and LD03 are now "The Parties of the National Assembly" and "Yezo by the Years"). Room files are not rows: the reference desk makes them. **Several videos, and pages that grow (2027-01-02):** the Video cell may hold several names with `;` between them. With the Unlock `performance` and a performer's Area Character ID as the Unlock Value (`VEN08`), the page is found the first day the player uses Watch the Performance while that person is the one on stage, and each later day adds the next video. Category `performer` is the Performers heading.

**Writing a place page (2026-12-25).** One Library Documents row per place, plus the line that leads to it. The Places heading shows once the player has found a page.

| Cell | What to write |
|---|---|
| Doc ID | The next free number: LD340 on 2026-12-25 |
| Category | `place` |
| Order | 1 for the first page, then counting up; the four districts first |
| Title, Title JP | The place's name as the Places tab writes it, and its Japanese name |
| Kicker | `PLACE · ` and the Japanese name |
| Body | Two to four short paragraphs, split by a blank line. Geography, nature, landmarks and festival dates may be real; anything about Yezo's own history needs Cameron's ruling (`CANON_RULINGS.md` section 1). No real people, companies or politics |
| Unlock | `line`. Unlock Value and Party stay blank |
| Hint | Where the line is heard, such as "Heard at the Sapporo Super Station." |
| Note | `DRAFT` hides the page until Cameron approves it |
| Venue Lines | One line whose Unlocks Doc is the page's ID. **District pages are found through Capital Area lines** (Cameron's ruling), so every protagonist can read all four |

**Area Characters (2026-11-25).** The **Area Characters** tab holds the people met in passing around the venues. Character ID `VEN##` (named venues: Site is required, venue IDs separated by semicolons, such as `VN04; VN06`), `CA##` (Capital Area), `CB##` (Capitol interior) or `DI##` (District); Name, Name JP, Romaji, Title and Note. A zone person leaves Site blank to appear anywhere in their zone, or fills it to narrow them. To keep the zone and add places in other zones, name both: `District; VN03` (2026-12-31). In Venue Lines, a Speaker may be one of these IDs, or `area` to take someone from the venue's pool. Write these lines as **overheard in passing**: one short remark, no one answering. Their picture is `assets/characters/area/<ID>.png`. **The Look (2026-12-26):** write age, hair, clothes and what they carry as "Look: ..." in the Note, and in the **Look** column on Opponents, Visitors, Accusers, Staff, Campaign Staff and Player. When the picture arrives, change the Look to match it; the game never shows it.

**Overheard lines (2026-11-25).** A Venue Lines row with **Pool `overheard`** is heard in passing when the player goes to a place, not dealt by the day. Its **Where** cell names the places: venue IDs (`VN03`), zone names (`Capitol Building`, `Capital Area`, `District`, which cover every place of the zone) and `VN06/tracks` for a station's tracks screen, separated by semicolons. A line that names the place itself is favored over a zone-wide line (Balance `Overheard Specific Boost`). Speaker may be an Area Characters ID or `area` (someone from the place's pool); leave it blank for narration. Seasons, On Date, Date From and To, After Law, Weight and Once work as for any venue line. A Venues row's **Overheard Every** sets how many moves apart lines come at that place (blank: Balance `Overheard Every`; 0: never). Write them as one short remark, no one answering; they are not hint rows. **After a new bill, add two protest lines** (2026-12-31): Topic `law`, Speaker one or both protest groups (`CA92|DI88`), Where `VN03; VN05; VN06`, After Law `BI## passed` and `BI## failed`, fewer than 20 words, each arguing for the side that lost, with a Note that begins "The protesters against the outcome." (`tests/test_area_characters.gd` checks that every bill has both).

**A line** is a Venue Lines row: Pool (`cafeteria`, `gardens` or `dry`), Topic, Speaker (an opponent, staff or visitor ID, `colleague`, or blank for narration; never a protagonist: OP06, OP22, OP35, OP40), Text, an optional condition (as Office Notices: meta, law, staff role), and optional gates: **On Date**, **Date From / Date To**, **Seasons**, **After Law** (`BIxx passed` or `BIxx failed`). Weight raises a line's chance; **Once** (Y) keeps a line from coming back. A **hint row** has no Text and a Hint Kind (`stage_suit` or `opponent_suit`); its Hint Target is a stage with a Favored Suit or an opponent, or blank to pick one. Its words are the Text rows `hint.stage_suit.<suit>_<n>` (with `{stage}`) and `hint.opponent_suit.<suit>_<n>` (with `{name}`), suits in lower case with underscores (`data_driven`).

**Writing rules.** One or two sentences, 8 to 25 words, no exclamation marks; plain, with no joke or riddle at the end (voice guide 2B). An attributed line is "Line." and the name below it: the speaker's lead suit sets the tone (Earnest plain, Emotional personal, Appeal rallying, Data Driven a figure, Divisive needling, Duplicitous a wink), and their party's position sets the subject (a governing party: the coalition and ministries; an opposition party: its cracks). Plain gossip names no organization; a bill or stage appears only in a law line or a hint. A line about a moment fills its date, season or After Law. A hint's wording keeps its token and never names the suit; write at least three phrasings per suit per kind; a hint is a tilt, never a promise.

### Hints and chatter: the short rules (P16 follow-up, 2026-11-23)

Plain chatter and attributed lines carry no automatic "You overhear..." lead: a line that wants it writes it in its own Text. Hint phrasings keep their `{stage}` or `{name}` token, never name the suit (the chip does), never promise, and have at least three phrasings per suit per kind. A stage tip is certain and is marked under that room in the briefing; an opponent's tip is marked under every room they can be seated in and reads "If {name} is seated here, they respond to [suit]". The full compiled guide (rules, style guide, hint and chatter guidelines) is the claude.ai doc "Capitol venues: rules, style guide and writing guidelines for chatter, hints and tips".

**Suit wording (2026-11-23, Cameron).** A tip's sentence ends in a grammatical phrase for the suit, not the suit's name: earnest rhetoric, emotive rhetoric, appealing rhetoric, logical rhetoric and data, divisive rhetoric, double-speak (Text rows `tips.rhetoric_<suit>`; never "rhetoric of [suit]", never the bare suit name). A stage tip reads "The audience in the {stage} responds to ..."; an opponent tip "{name} responds to ..."; the briefing says "Responds to ..." and, for a person who may be seated there, "If {name} is seated here, they respond to ...". Hint phrasings never invent a past event or a fact about a named person, and describe the people in the room (they), not the stage as a person, because a stage can be a TV debate or a press conference.

**Stage Events, Days, Months, Or XP (2026-11-25).** The **Stage Events** tab lists what is on at the Sapporo Stage: Event ID, Name, Name JP, Kind, Date From and Date To (YYYY.MM.DD-style dates the exporter checks; From not after To), Performer (a VEN ID of Area Characters, shown as "who is on"), Blurb, Note. A Note beginning `DRAFT` is a placeholder and hidden; **the tab holds 18.10.01 to 19.09.24 (SE01 to SE42); a yearly festival needs a new row for each year.** The Blurb is read on the day itself, so write it as "today". Area Characters has **Days** (weekday names, semicolons) and **Months** (numbers or ranges, semicolons) for performers who come on a schedule; blank means every day or month. Venue Activities has **Or XP**: when filled with Rewards, the activity gives one of the two (50/50). Kinds `listen` and `perform` belong to the Sapporo Stage. A Venue Lines Speaker may be several Area Characters IDs separated by `|` for a line shared between performers.

**P20 campaign tabs and columns (2026-11-26).** *Election Cycles*: Cycle ID `EC##`, Banners Date, Campaign Open Date, Election Day (YYYY.MM.DD, in that order, each cycle after the last Election Day), Player Runs Y or N (at most one N, the last). *Campaign Staff*: like Staff (Staff ID `CS##`, Role, Name, tiers, Biography, Role Flavor Text, gift columns) plus Available (`office` once VN10 is open, `chain` once a Campaign Moment! finds them); no price or reward columns (Balance `campaign_*`); a Note beginning DRAFT marks placeholders. *Venues* Unlock `scene` hides a venue until a scene's `venue:VNxx` opens it. *Venue Activities* IDs may be `CM##` (the Campaign Office's); leave the numeric columns blank. *Decision Scenes*: Card (`Decision` or `Campaign`), Weight and Weight Late (Random scenes only), Repeat Y, Cooldown Weeks, Phase (`any`, `building`, `mustering`, `campaign`, semicolons), Needs (`office_open`, `van`, `van_speech_done`, `campaign_staff_hired`, `campaign_staff_free`); Kind `Random` has a Weight, no Opens and an event with Trigger `Campaign`; Speaker may be `colleague` or a `CS##`; Follow If may be `challenge_met` or `challenge_failed` when the earlier scene Activates a `challenge:`. *Event Choices*: Campaign Fund Delta, Donate Funds, Lend Campaign Staff Weeks, Favor Owed (Y), Needs (hides the choice). Write unnamed people in campaign events without he, she or her (`test_events_genderless.gd`).

## Visitors VI175 to VI194 and the whips (2026-11-29)

The two party whips are also visitors: **OP133** (Deputy Party Whip) and **OP134** (Chief Party Whip) appear in Office Hours as **VI175** and **VI176** through an art alias; VI177 to VI194 are Area Characters promoted to visitors (the same person in two tabs: a name, Japanese name or romaji change has to be made in both, and the exporter warns when they differ). Each new visitor has **six questions**, rooms from the ordinary Office Hours list, and four choices that obey the Office Hours rules (section 9.3): each choice has its own effects, any choice that gains more than 1 costs something, and one choice is free. The whips' opponent cue rows are general (by suit and move, five lines each), not bill-specific; they are Claude's drafts for Cameron.

## Venue activities and milestones (2026-11-29)

A **Venue Milestones** row is a gift for reaching a count of uses of one activity: Venue ID (`VN##`, or `OFFICE` for the desk), **Milestone ID** (`VM##`, never renamed), Activity ID, **Count** (1 or more; two milestones of one activity may not share a count), **Result Text** (always shown), and any of **Rewards** (`BO20 +15; BO19 +10; SH21` : organization standing, an item), **District Awareness Δ** and **Funds Δ**. A milestone may be **flavor only** (no reward). The gift is shown after the activity that reached it, with its effects. Keep the rows in count order for the reader (the game fires on the count crossed, not the row order).

**Which activities can have milestones:** the ones the game counts: everything done through the Step out screens' activity button (kinds act, chat, read, listen, watch, perform, office) and the Library's reference desk reading. **Rhetoric Training, the Departures at the stations and the four Campaign Office actions are not counted yet** (Cameron, 2026-11-29: not yet), so a milestone there would never fire: do not write one until a count exists for it.

**Writing a milestone.** Second person, one or two sentences, plain and observational, American spelling, no exclamation marks, no names that are not in the data. Mix the kinds along an activity's counts: an early flavor or small standing step, found money (1,000 to 10,000円 early, more later), an item (a Training Session Coupon, a bottle of sake), a District awareness step, an organization's standing (up to +10 for a late milestone), and now and then a small **complaint** (a negative standing) so the gifts are not all good. Choose counts the player can reach (use per day times the days of a run: 1 to 3 early, 100 or more late for a cheap daily activity). Reward the organizations the place is about (the shrine's three, the shōtengai's shop owners, the Library's reformers). Every row Claude writes is a draft.

## Party Weekly Targets: the whip's Directive (2026-11-29)

The **Party Weekly Targets** tab has one row for a party, an organization and a standing range: **Party ID**, **Booster ID** (and Booster Name for reading), **Directive Cue** (what the whip says: `{Party Leader}` and `{Booster Name}` are filled in), **Trigger Opinion Range Threshold** (`40-100`: the organization's standing must be inside it, ends included), **Target Opinion Change at end of week** (`+10` raise it by at least 10; `-15` lower it by at least 15), **Reward** and **Penalty** (target lists, almost always standing with Party Headquarters `BO01`). At each week's start the player's party picks one matching row at random (seeded by the run); no matching row means no Directive that week. The whip is always the messenger (the party's Chief Whip; the cue is spoken in their voice, never the machinery's). The week is settled when the player goes home, before dues and decay move anything. Cameron wrote the 107 rows; a cue Claude drafts is a draft.

## The Rumor! and Scandal! pool (P21 phase D, 2026-11-29)

Three tabs: **Accusers** (ID `AC##`, Accuser (EN), Title, Group (EN), **Tracked Org ID**, Name (JP), Romaji, Group (JP), Region, Manner, Status, Note), **Claims** (ID `R##` Rumor!, `S##` Scandal!, `H##` hand-made; Kind; Claim (EN); **Fits**; Target; Source; Status; Note) and **Outlets** (ID `PR##`, Outlet (EN), Reach, Lodges, Note, Manner). **Status** is Draft, Needs JP check, Needs community review or **Approved**; only Approved accusers and claims are drawn (a claim of `To write` is skipped). An Approved accuser needs a name, title, group and organization.

**How a card is drawn** (`Accusations`): the organization with the lowest standing among those with an approved accuser, one of its accusers, a claim of the right kind and Source (Blunder! for ordinary ones) whose **Fits** tags overlap what the organization likes (the tags are Organization Tastes' likes and dislikes; `any` fits anyone) and that was not used in the last 8 weeks, and a paper (a Scandal! only from a **National** outlet that lodges it; a blank Lodges lodges both). So write **several claims per tag** (three or more) and a few `any`, and at least two accusers per organization.

**Writing a claim.** A Rumor! is hearsay ("has heard that", "says people are repeating"); a Scandal! is a specific allegation ("alleges that", "has records showing"). One sentence, American spelling, **no he or she** (use {player} again, or the sentence's own subject), no invented person, party, committee or place, no real person. The drafts stay with office conduct: attendance, promises, money, favors, leaks; anything graver is Cameron's to decide. Slots: `{player}`, `{accuser_full}` ("Name, Title of the Group"), `{accuser}`, `{accuser_title}`, `{group}`, `{outlet}`, and `{colleague}` only when Target is Colleague. A Target of Colleague claim is about a party colleague; Player claims are about the protagonist. A claim's sentence stays in the Claims tab (a Text row per claim would need a built-up key).

**Accusers are placeholders until Cameron names them** ("Representative A", "Representative B", a title and a manner note for his own writing). The Ainu organizations' accusers (BO28, BO29) stay `Needs community review`. **Hand-made claims** (`H##`, Source Hand-made) are fired by `accusation:H01` in a Decision! scene's Activates, or by the Rules row **`accusation_triggers`** (`H01:Reputation<5; H01>H02`: a claim fires at a week's end while the meter is under the number, once per 8 weeks; `H01>H02` names the Scandal! an unanswered hand-made Rumor! grows into). Name an outlet's English name and Reach and Lodges yourself when you add one (a Japanese-only outlet needs an English name).

## Hosted events: a pool of promises (2026-11-30)

A hosted event's last step (the promises) is a pool, not a fixed list. **Event Options** rows for the event with Step 3 and a Commitment of `Promise Hours 1 within 48` are the pool; the game offers **8 of them at random** each time (Balance `Hosted: Promises Shown`) and always the row with no Commitment ("Promise only to keep listening"). So write more promises than are shown, and make them fit the occasion (the District Walking Tour's are local: a bus stop, the river bank, a crossing guard; the Dinner's are national). Tags must be ones Organization Tastes uses (an unknown tag is warned about). When every promise on the screen is the same one, the buttons show only the choice and one line above says "These are promises to act shortly: 1 hour of your time within 48 hours"; do not repeat the promise in a choice's text. Text about unnamed people stays genderless ("Someone in rubber boots", not "A man").

**Promises about bills and topics (2026-12-24).** Hosted Events' **Promise About** says what the last step promises: `Bill` (a vote on a bill on offer; nothing to write), `Topic` (a local topic), or blank (the pool above, which is also the fallback). For `Topic`, give each Event Options row a **Topic** (`TP##`) and at least two rows per topic, three if you can; each needs a Commitment and a Promise Kept Text. The topic's page and its organizations come from the Topics tab.

**An answer that promises a vote (2026-12-24).** In Visitor Questions, a Commitment cell may read `Promise Vote Aye for BO##` or `Promise Vote Nay for BO##`. The bill is the row's own **Bill ID** (exactly one), or write it: `Promise Vote Aye on BI## for BO##`. Leave its Promise Kept Text blank: the vote itself is the result. Choose an organization the bill really helps or hurts, and one that this answer pleases.

**Party positions on a topic (2026-12-24).** Topics columns J to O, one per party: `Supportive`, `Neutral` or `Opposed`. Fill all six or none. Column P, "Check (Claude)", names the positions that are still guesses; it is not exported.

**A light amendment (2026-12-24).** To give a bill an Amendment Debate: (1) Floor Vote Bills: Amendment Text (one sentence beginning "The amendment") and Amendment Stage; (2) Party Positions J to N for all six parties, each adding up to its seats; (3) a copy of the bill's Floor Debate row in Stages (14 turns, 3 opponents, 25 to 40); (4) in that room: 12 Opponent Cue rows (six suits, attack and gain, a line for and a line against), 36 Player Cue rows, 8 Stage Questions, and Transition Dialogue rows, one of them from `AMENDMENT` (the staff member's offer). When the room runs out of lines, the bill's own fill in. Opponents argue the amended text; a member who was against the bill may still be against it.

**A text for an amended law (2026-12-24).** After Law (events, levels, Decision! scenes, Venue Lines), the ticker's condition_op and a Library document's Unlock Value take four words: `passed` (with or without the amendment), `amended`, `unamended` and `failed`. A line that is true either way stays `passed`. If the amendment makes it wrong, change it to `unamended` and add a second row with `amended`. A Library article is simpler: leave the first as `BI12 passed` and add one with `BI12 amended`; the game shows the one that fits. On a scene, an event or a level, After Law may end with `aye` or `nay`: `BI58 unamended aye` comes only when the player voted Aye. Use it whenever the text says how the player voted; a player who abstained or missed the vote fits neither.

**A party's own words on a topic (2026-12-24).** Opponent Cues: Party ID in **Opponent ID** (`PT03`), the topic in **Bill ID**, Suit blank, one row per verb (attack, gain, block), Cue 1, and Cue 1 Side matching the party's position (Supportive `For`, Opposed `Against`, Neutral `Undecided`). Attacks argue from the proposal; gains say what "we" want. An undecided party says what is still missing. The speaker never names their own party. If a party's position changes, its lines must be rewritten: `tests/test_party_voices.gd` fails until they are.

**A one-use card (2026-12-24).** A Cards row with Special `one_use` (no Tier, no XP) is given only by an item: write its Card ID in the Shop row's Grants (`C71 +1`), Use In Stage Yes, In Marketplace No.

**A party card (2027-01-01).** A Cards row with a **Party** (`PT03`) and a **Party Step** (`Directive`, `Votes`, or `Opinion`), no Tier and no XP; one card for each party and step, with a **Giver Line**: what the whip (Directive) or the party's leader says when they hand it over, without naming their own party or calling it a card. Directive and Votes cards are **One Use** `Yes` and need a Shop row whose Grants names them, as above. **Once A Turn** `Yes` limits any card to one play a turn.

**Dates on a level (2026-12-24).** Levels columns **Seasons** and **Activation Duration** (`YYYY.MM.DD to YYYY.MM.DD`) are ready to fill; both have a note on the header. Blank means always.

## Scenes for a broken promise (2026-12-24)

An **Events** row with Trigger `Promise Late` (hours, item or Funds not delivered), `Promise Expired` (a promised vote that never came before the campaign season), `Promise Voted Against` or `Promise Not Voted`. Several rows with the same Trigger take turns. In the story, the choices and the results you may use `{person}`, `{organization}` (write `{the organization}` or `{The organization}`), `{promise}` ("a vote of Aye on the ...", "two hours of your time") and `{occasion}` ("the dinner", "the walking tour", "your last talk"); no other event can use them. The person may be anyone, so no he or she. A choice's Accusation names a hand-made claim whose **Accuser is blank**: the person in the scene says it. A choice whose Commitment is `Donation` asks for a donation to the organization: the game draws a round amount for that scene (Balance, `Promise: Donation Lowest`, `Highest`, `Step`), shows it on the button, greys it without the Funds, and gives back `Promise: Donation Standing`. No other event may use it.

## Venue milestones are their own card (2026-11-30)

A **Venue Milestones** row's Result Text is shown on a card of its own ("Milestone"), after the person's card or the activity's result is closed, never inside a speaker's card. Write it as the thing that happened because of the count ("A monk joins you for a while..."), not as a line the speaker says.

## Character pictures (2026-12-01)

Names are `{ID}_{expression}.png` in the character's folder, expression in lower case (capitals are read too): `neutral` first, then `attacking`, `guarding`, `gaining`, `damaged`, optionally `defeated`. A face that is not drawn falls back to the neutral, so a scene or an event that asks for an attacking face is safe. **Head shots** are for the floor vote's party leaders only: `{ID}_head_{expression}.png` (or `{ID}_{expression}_head.png`), 1024 x 1024, plain (the game draws the party-colour frame and fade). Full detail: art.json's README. Which pictures the floor vote still needs: the five leaders OP91, OP27, OP80, OP83, OP67 (neutral at least).

## Checklist for a content package: a bill and its level (revised 2026-12-14)

**Principle (Cameron, 2026-12-14): build every room for the bill; take rules from the generic family room, never from another bill's room.** The first three packages (BI53 to BI55) copied rooms from earlier bills: BI54 and BI55 named another bill's Office Hours, committee, press, study and floor rooms as their "source" (ST101, ST189, ST187, ST292 and so on), so a room inherited that bill's cast and Affinity, and the study sessions and floor debates ended up with two-person pools or with the party whips as the only speakers. Everything below exists to stop that. Everything in a package is a draft for Cameron.

### What is inherited, what is customized

| Part of a room | Inherit | Customize for the bill |
|---|---|---|
| Rules and numbers (turns, hand, threshold, bar, Stage Type) | The **generic family room's** row: ST02 Floor Debate, ST03 Caucus, ST04 Press Conference, ST07 Office Hours, ST16 and ST17 and the other committee rooms, ST19 Media Ambush, ST20 Lobbyist, ST21 Policy Study, ST05 Town Hall, ST267 Constituency Walkabout. Never another bill's room. | A threshold or turn limit that suits the bill's difficulty, with a one-line reason. |
| **Affinity** (suit multipliers) | Start from the family room's column. | Then choose two suits up, two down and two level for what this bill's room rewards, and say why in the QA tab. |
| **Cast** (the people drawn for the room) | Nothing. | A **Room Cast** tab (see below): members of parliament whose committee the bill touches, spread across the parties, each with a reason. |
| Cues and questions | The family room's shared pool rows get the new stage id (mechanical). | The bill's own lines, tagged with its Bill ID, are the content. |
| Visitors | Nothing. | About ten themed visitors by Location (rule 6). |
| Transition speakers | Wildcard speakers and `OPPONENT` lines. | Room-scoped speakers who suit the room, each with at least one line. |

### The rules

| # | Rule | Why |
|---|---|---|
| 1 | The level has `Needs Discovery = No` unless the package ships discovery events (Events and Event Choices rows whose choice has `Unlocks Level`); then `Yes`. Leave Weekend OK and Event Only as the sibling bill levels have them. | `Yes` with nothing to unlock the level is refused by the exporter. |
| 2 | Stage Questions for a bill carry the **Bill ID** and **no Stage ID**; write at least four. | The tests count a bill's questions by Bill ID, and every room can then ask them. |
| 3 | Every new stage gets an **Affinity** column. The QA tab line `Cloned source rooms: ST361<-ST04; ST362<-ST21 ...` names the **generic family room** each copies; the importer copies that column. | The exporter errors on a stage with no Affinity column. |
| 4 | Use the workbook's exact header text and real numbers; no formulas in the Stages tab (Win %, Segment check, Favored suit). | Hand-copied shared formulas make Excel ask to repair the file. |
| 5 | A Visitor Question that names a bill or its subject carries a **Bill ID**. | Otherwise it is asked in every Office Hours room the visitor attends. |
| 6 | Attach visitors by Location. **"Either" counts as local in both offices.** Rooms draw from visitors local to the player's office and add random visitors from the other office only when fewer than (seats + 1) are local. Count local = this office's tag + Either, and keep it at (seats) or fewer so the other office appears. Attach the visitors to the level's **own** first room's Stage ID. | BI53, BI54 and BI55 each miscounted this once. |
| 7 | A level slot takes one visitor pin (`level_visitor_overrides.json`). | The pin file is keyed by level and slot. |
| 8 | List new canon in the README as a **question**. | Canon is Cameron's call (`CANON_RULINGS.md`). |
| 9 | Run `python3 tools/voice_audit.py` or the equivalent; list lines 65 to 70 percent similar to existing ones. | The Voice and Tone Guide is the standard for spoken lines. |
| 10 | State the intended Floor Vote baseline. | It saves a question. |
| 11 | Mark Japanese names for Cameron's check. | His Japanese is the authority. |
| 12 | **The source of every cloned room is a generic family room**, never another bill's. | Prior bills' rooms carry their cast, Affinity and cue scoping. |
| 13 | **Send a Room Cast tab** (Stage ID, Opponent ID, Reason) for every combat room, using existing people. A **policy study** needs at least 8 eligible people, a **committee** room its committee's members, a **press** room journalists, a **lobbyist** room lobbyists and organization members. | The importer sets each room's cast exactly from the tab; copying another room's pool is what produced two-person pools. |
| 14 | **A floor debate seats members of parliament only**: no party whips, journalists or lobbyists. Choose the party leaders plus members of the committees the bill touches, one or two per party. | Cameron, 2026-12-14. (Whips speak in the whip scenes and the vote, not in the debate. Older floor debates still list whips as transition speakers; they were left as they are.) |
| 15 | **Write at least one room-scoped transition line for each Room Cast speaker you name in Transition Cast**, and none for people who will not be seated in that room. | A cast member with no line never speaks. |
| 16 | **Discovery events** (EV, Event Choices) need real Decline results: add Text rows `event.decline.EVxxx` (the Decline choice reads them). | The exporter errors on an unknown text key. |
| 17 | **Cloned values are static.** A cloned Affinity column, or any row copied from a family room, holds plain numbers and text, never a formula or a cell reference. The importer refuses a copied formula. | Cameron, 2026-12-14. A reference points back at the source room and changes when it changes. |
| 18 | **Whips are fine as transition speakers; they are never floor-debate opponents.** A whip may speak a transition line or a whip scene. A floor debate's Opponents cell lists members of parliament only, so no whip (OP132 to OP134 and the other party whips) is ever seated in it. | Cameron, 2026-12-14. Two different tables: Transition Cast (whips allowed) and a stage's opponent pool (whips not allowed). |
| 19 | **Tests must not pin content.** A new package must not make a test fail only because there is one more level, event, bill or row. Tests check relationships ("every event has an office", "at least N") against the loaded data; when a test pins a count, loosen it in the same change. | Cameron, 2026-12-14. Content expands every week. |
| 20 | **An event's Speaker Title must match an opponent's Title.** Visitors cannot be an event's speaker (only Decision! scenes name visitors), so leave it blank, or ask for a Decision! scene. | The exporter refuses a title no opponent carries. |
| 21 | **Level settings are decisions, recorded in the brief.** The brief states Tier, unlock costs, end-of-level bonus, cooldown, Location, Travel Trips and Needs Discovery. When the brief is silent: cooldown is **1248** (every bill level), and the costs and bonus are those of the sibling bill level of the same tier (Tier 0: LV127; Tier 1: LV125 and LV126). Never invent a number, never call a spreadsheet limit a standard, and if the tier is not stated, ask. BI56 is Tier 0 (Cameron, 2026-12-14). | BI56 used a cooldown of 5994 and copied a Tier-1 bonus from LV45 without a decision behind either. |
| 22 | **Room order is a decision, recorded in the brief.** Most bill levels open with a non-combat room (LV31, LV38, LV125 to LV127), but any order the brief states is correct: BI56 opens with Media Ambush (Cameron's decision, 2026-12-14). Visitors attach to the level's Office Hours (or Walkabout) room wherever it sits; a level with no non-combat room has no visitors, so a package that opens with a combat room points its visitor attach rows at the non-combat room it does have. Do not "correct" the order, and do not ask about it when the brief states it. | Visitors appear only in a level's non-combat room. |
| 23 | **Names of government bodies come from `CANON_RULINGS.md` section 6, and nowhere else.** Ministries and committees are "Ministry of X" and "Committee on X"; bureaus sit inside a ministry (Education Bureau and Department of Health are in Government Administration; Budget Bureau is in Finance). "Education Board", "Health Ministry" and "Recreation Department" are not canon. The check is a search of section 6 **before** asking Cameron; `tests/test_canon_names.gd` fails the build on a made-up "X ministry". | BI56 asked Cameron which names exist; section 6 already answers it. |
| 24 | **American spelling everywhere**: program (not programme), center, color, favor, neighbor, organize, defense, labor, centralize. Run a search for the British forms before sending. | BI56 shipped "programme" nine times; the information standards require American spelling. |
| 25 | **Before asking Cameron a question, search `CANON_RULINGS.md`, `GAME_SYSTEMS.md` and this guide, and say in the README what was searched.** A question that a document already answers is a defect; a canon ruling already in the log (for example, YHP can vote against a bill) is not asked again. | BI56 asked about YHP opposing a bill; the 2026-12-14 canon log rules it can. |
| 26 | **Do not edit or "fix" content that is already integrated.** Packages in chat are not the source of truth; `design/Game_Workbook.xlsx` is. If an integrated row looks wrong, report it as a note with the row ID and evidence; Claude checks it and Cameron decides. Never re-send an older package as corrected. | BI56 patched and re-sent the BI53 to BI55 packages for a Theme change that the workbook does not need. |
| 27 | **Stage Question `Theme` is a free label** for bill questions: the bill's name (BI01 and BI38 add "debate"; BI53 to BI55 do not). It is matched against nothing today (the Question Themes tab maps only its own 19 organization themes, and a bill's Player Cues leave Theme blank), so it is cosmetic. Use the bill name and do not change it in old rows. | The BI56 note called the missing "debate" an error that affected three bills; it has no effect. |
| 28 | **The Room Cast follows the topic first, the party second.** Pick the committee that owns the subject (for a school bill, Government Administration, whose bureaus include Education; then Environment, Finance for cost, the National Assembly for procedure), then spread across parties. A Reason must say why *this* person speaks about *this* bill, and it may not claim a position the person's party does not hold on the bill. | BI56 seated a Foreign Affairs member of the KJT to argue "not the state's job" because the party needed a voice. |
| 29 | **The Floor Vote baseline is Cameron's design decision for each bill, stated in the brief.** Either the bill passes on its own and the player must block it (BI56: 53 Yes, Cameron, 2026-12-14), or it falls short and the player must persuade (BI53 to BI55: 50, 38 and 49 Yes; older bills range from 25 to 72). The package restates the decision in the README with the Yes, No and Abstain per party, the total and what the player must change. Never reverse the direction, and never cite a "note" that the brief does not quote. | A baseline without its stated direction cannot be checked. |
| 30 | **Do not substitute characters.** If the bill needs a person who does not exist (a trainer, an influencer), ask Cameron to add one; do not borrow a celebrity visitor whose own questions concern something else (VI168 is Doki Doki Picante Pulse's brand ambassador). | BI56 used VI168 as the trainer stand-in. |
| 31 | **A package sends only the visitors' attach rows.** The importer derives the rest (2026-12-14): every generic Opponent Cues, Player Cues and Stage Questions row that lists a cloned family room also lists the new stage, taken from the QA line `Cloned source rooms: NEW<-FAMILY; ...`. Rows scoped to a bill (Bill ID) or a bill part (Component ID) and rows with no Stage ID are never attached. The Opponents rows are not sent either: the Room Cast sets every cast. The only Attach List rows are `Visitors | VIxx | Stage | append | ; STxxx`. **The QA line therefore matters most: a wrong family room attaches the wrong pool**, so name each room correctly (rule 12) and check the importer's per-stage counts. | BI56 sent 683 mirrored rows; the derivation reproduced its 632 pool rows exactly and took under two minutes instead of fifteen. |
| 32 | **Every cloned stage copies its family room's Background ID**: the Stages column `Background ID` holds the family room's stage ID (ST19, ST07, ST21, ST04, ST06, ST03, ST02, a committee room), or a list of outside scenes for a walkabout. A stage with a blank Background ID has no picture and fails `test_bill_stages`. | BI56's seven stages had no Background ID column. |
| 33 | **Every bill sends bill-wide Player Cues as well as room rows (2026-12-15).** `test_bill_player_cues` counts the lines with Bill ID and Stance but no Stage ID and no verb: **15 per suit and lean (36 rows: 6 suits x 2 stances x 3 rows of 5 lines)**, each 20 words or fewer, the leans sharing no line (Duplicitous excepted), and none containing "still". Room-keyed rows (one per room, verb and lean) come on top of these, never instead. BI56 and BI57 arrived without them and Claude wrote them from the Voice and Tone Guide as a draft. | The two missing sets failed the test on `main` for BI56 and, after import, BI57. |
| 34 | **After Law: a law's result starts or gates anything (Version C, Cameron, 2026-12-15).** An optional **After Law** column (`BI58 passed` or `BI58 failed`, the words the venue lines and the ticker already use) on three tabs. **Decision Scenes:** a Mandatory scene with no Opens and no Follows, whose event has Trigger `Followup`; it comes **Delay days after the law was decided**, once, and never when the law went the other way. This is how a **bill level's own Floor Vote** starts a Scandal! (`Activates` `accusation:H07`) or a follow-up: do **not** invent a vote-start scene for a bill level (the level starts its own vote; a `Vote Bill` scene would hold a second vote). **Events:** the event is offered (Random, or Dated on its date) only once the law has that result. **Levels:** the level is listed only once the law has that result. A saved game from before 2026-12-15 has no day on its laws, so such a scene comes at once. | BI58's DS27/EV138 (a vote-start scene) and DS28's `law_passed` follow-up become one scene, DS28, with After Law `BI58 passed`. |
| 35 | **A hand-made claim can name its accuser (2026-12-15).** The Claims tab has an optional **Accuser** column (an Accusers ID such as `AC17`, Hand-made claims only). The named person always speaks the claim, and their organization is the card's; blank keeps the draw. | BI58 asked how to force AC17 as H07's accuser. |

### Checks every bill import must pass (run by Claude on a scratch copy before assessing, and again after the import)

| Check | What it catches |
|---|---|
| `python3 tools/export_data.py` | Unknown IDs, missing Affinity, Text keys, cross-references |
| `tests/test_canon_names.gd` | "Environment Ministry", "Health Ministry", "Finance Committee": any made-up ministry or committee |
| `tests/test_bill_stages.gd`, `test_bill_content.gd`, `test_bill_visitors.gd`, `test_visitor_question_bills.gd` | Backgrounds, minimum cue and question counts, visitor attachment |
| `tests/test_stage_transition.gd` | A Media Ambush room with no transition (it needs Show Transition = Yes, three Transition Cast reporters, a Transition Backgrounds row and room lines), a speaker with fewer than two lines that fit their rooms, a cast too small to seat. Run it **before and after** the import and compare: it already had failures from BI54 and BI55 that only this comparison shows |
| `tests/test_spoken_no_game_terms.gd` | Characters naming "level", "turn", "threshold" |
| A search for British spellings and for names of bodies not in `CANON_RULINGS.md` section 6 | What the tests cannot see |

The BI54 and BI55 imports were first merged without `test_canon_names.gd` and left 25 cue cells wrong ("Environment Ministry", "Finance Committee"); they were corrected on 2026-12-14 (Ministry of the Environment, Committee on Finance). Do not narrow this list.

**Media Ambush as the first room (BI53 to BI56):** Show Transition Yes, Transition Cast OP111, OP114 and OP115, Transition Background ST19, one room line each plus one from the staff speaker SF01 (see ST347, ST356, ST364). BI56's first package left these out.

**Room size is the designer's call:** a bill room may seat two opponents where its family seats one (BI56's ambush and press rooms); tests do not pin Opponent Count to the family.

### Decisions, defects and questions (how every package is assessed)

| Kind | What it is | What happens |
|---|---|---|
| **Decision** | Something the brief or Cameron states: room order, tier, baseline direction, discovery, location, trips, what the bill does. | Honored exactly. Never "corrected", never asked again. If a decision looks risky, the assessment says so once and still follows it. |
| **Defect** | Something that breaks a test, the exporter, canon (`CANON_RULINGS.md`), the voice or spelling rules, or the data (a missing Background ID, a formula, a wrong ID). | Listed with the evidence; Claude fixes it or sends it back. |
| **Question** | A fact that neither the brief nor the documents give (a new character, a figure, a ruling). | Asked once, in the README, after the team searched the documents and wrote down what was searched (rule 25). |

A package that spots a conflict between its brief and these rules lists it as a **question**, never decides it.

### The brief states the level's design decisions

Every package brief answers these before any rows are written, so the package never has to guess or ask: **Tier** (0 or 1); **room order** (the list of rooms, in order); **Floor Vote baseline direction** (passes on its own, or falls short) and the party positions behind it; **Needs Discovery** and which events unlock it; **Location** and **Travel Trips**; **cooldown** (default 1248); **new characters** the bill needs (ask Cameron); **canon questions** (listed, not decided).

| Level | Tier | Room order | Baseline | Discovery | Location |
|---|---|---|---|---|---|
| LV125 BI53 | 1 | walkabout first | 50 Yes (falls short) | No | Capitol |
| LV126 BI54 | 1 | walkabout first | 38 Yes (falls short) | No | Capitol |
| LV127 BI55 | 0 | walkabout first | 49 Yes (falls short) | Yes | District, 1 trip |
| LV128 BI56 | 0 | Media Ambush first | 53 Yes (passes on its own; the player blocks it) | No | Capitol (the package's choice; confirm) |

### How a package is sent

1. One tab per table, with the real workbook headers: Floor Vote Bills, Floor Vote Party Positions, Law Effects, Library Documents, Vote Influence Cues, Stage Questions, Stages, Levels, Level Intro Cues, Level Intro Thoughts, Opponent Cues, Player Cues, Transition Dialogue, Transition Cast, Transition Backgrounds, Visitor Questions. Optional: Events, Event Choices, Text.
2. **Room Cast** tab (rule 13). **Attach List** tab (Tab, Row key, Column, Action, Append value, Reason) with **only the visitors' rows** (rule 31); the pool rows are derived from the QA line.
3. README (scope, canon questions, Japanese names, baseline, next free IDs) and QA (counts, the rule check, similar lines, cloned family rooms, a short reason for each Affinity change and each cast).
4. Cameron assesses it first; after his answers the importer applies it and the export check runs.

Importer: `python3 tools/workbook/import_bill_package.py PACKAGE.xlsx [--drop-visitors ...] [--skip-keys ...] [--affinity-from NEW=FAMILY,...] [--mirror-opponents NEW=SOURCE] [--set "Tab:Key:Header=value"]`. A Room Cast tab is applied automatically, and the pool attaches are derived from the QA line (`--auto-attach` forces it even when the package sent its own pool rows). `tools/workbook/cast_tools.py` has `set_room_cast` and `pick_members` (committee members spread across the parties) for drafting a cast.

### Attach List: what is derived and what is sent (2026-12-14)

| | Before | Now |
|---|---|---|
| Pool rows (Opponent Cues, Player Cues, Stage Questions) | The team listed hundreds of rows ("this row lists the family room, so it also lists the new stage"). | **Derived** by `tools/workbook/attach_tools.py` from the QA line's family rooms. |
| Opponents rows | Sent, duplicating the Room Cast. | Not sent; the Room Cast sets the cast. |
| Visitors rows | Sent. | Still sent (the team chooses the visitors). |
| Time to import | About fifteen minutes (one workbook edit per row). | About two minutes (one pass per tab). |
| Main risk | A wrong or mis-scoped row. | A wrong family room in the QA line, which attaches the wrong pool. |

`tools/workbook/test_attach_tools.py` checks the rule on made-up rows.

**Next free IDs (2026-12-17, after BI69; always check the workbook first, because stale numbers clashed in the BI69 package):** BI70, ST443, LV142, LW142, LD179, OC10549, PL8791, TD4213, TC660, TB166, VQ1353, S3226, VI196, EV152, DS34, H11, AC66.; also S3231 (stage questions), TK221 (ticker)

**Protagonists as colleagues (2026-12-16).** The four playable characters (Kenshin Sako OP40, Haru Yashi OP22, Arata Ran OP06, Jyurou Nishihara OP35) also have Opponents rows. Name one in Visit Members, a room's cast or a room's cue rows only in a level whose Protagonist column is set and leaves that person out. The exporter refuses anything else.
In a level locked to a protagonist, the other protagonists are also drawn into its battle rooms that seat members of parliament (BattleSetup.rival_protagonists); no workbook row is needed for that.


## Staff Loyalty on laws and accusations; the level deadline (2026-12-17, Cameron)

| Where | How |
|---|---|
| **Law Effects** | Optional **Staff Loyalty** (header M) and **Staff Loyalty Who** (header N) columns: a whole number added to the Loyalty of everyone hired, or of the named staff ID or role, when the law's row applies (a cost is negative; `delegate` is not allowed here). Say it in the Library page or ticker so the player is not surprised |
| **Rumors and Scandals** | A claim that stands (or is half-answered) takes every hired person's Loyalty down by the Balance rows `Rumor Penalty Staff Loyalty` (draft 2) and `Scandal Penalty Staff Loyalty` (draft 5), half when half-cleared. The card says so before the player answers ("If it stands, every member of your staff loses N Loyalty"), shown only when someone is hired. Cameron tunes the numbers |
| **A sponsored level's deadline** | A level that a Decision! scene unlocked (`unlock:LVxx`) and that has a deadline scene (Follow If `level_not_played`) shows "Move this bill by {date}" in its row of the Levels list until it is played. The Scandal! and the scene are the consequence |

## Topic levels (2026-12-20, Cameron)

A non-bill level can be about a **topic** (wildlife, a service, an industry). Add a row to the **Topics** tab (TP01, TP02…): name, description, room, **Stakeholders Override** (`BOxx+; BOxx-`, both sides, existing organizations only), case for and against, who gains and pays. Put the topic's id in the level's **Topic** column; a level may not hold both a bill and a topic. The player picks a side on the level intro (required); lines scoped with the TP id in a Bill ID column (and Support/Oppose Stance) follow the pick; opponents come more often from the other side (Balance `Topic: Opposing Draw Percent`). Give each opponent who should appear the stage in their Stages cell, from both sides. A won stage moves standing by the win drift only; no vote follows. **Retired = Yes** hides a level but keeps its row. Question themes need a Question Themes row. Transition lines for a cast member must have no Bill ID (the cast test counts only stage-scoped lines).

## Dates and staff numbers (2026-12-24, Cameron)

| Where | What to fill |
|---|---|
| **Activation Duration** on Events and Levels | `YYYY.MM.DD to YYYY.MM.DD`, both days included; blank = always. It works for every Trigger. For a follow-up Decision! scene, fill it on the scene's Events row: the scene waits for the first day and is lost after the last. A first Decision! scene keeps its own Opens and Closes. |
| **Bill Loyalty Tier 0 / 1 / 2** on Staff | How far one bill moment (the lean, or the vote) moves this person's Loyalty for each organization of theirs it touches, at the rank they hold. A whole number; 0 = laws never move them. |

## A city abroad (2026-12-24)

| Row | How |
|---|---|
| Level | Location is the city's Zone; Needs Discovery `No` (the ticket is the key); no Visit Members unless a room is a member visit |
| What moves the bar | For a topic, on **Stages**: `BR02 +1` in Bar Effects (Support), `BR02 -1` in Bar Effects (Oppose); the briefing adds up the rooms. For a bill, on **Law Effects**, Timing Once. Two countries go in one cell: `BR05 +4; BR02 -2`. A home topic counts once a game. Sizes: 1 a side effect, 2 a clear interest, 3 or 4 when the subject is that country; a link the player could not guess gets none (Cameron, 2026-12-26). **Event Choices** and **Venue Activities** have a Bar Effects column too |
| Office Hours in a topic level | Visitor Questions with the topic in the Bill ID column; the same visitor needs that room in their Stage ID cell. Nine people for a five-seat room (below) |
| Place | Zone is the city; at least one activity, or the map shows it as Coming soon. One place in each city has an activity of Kind `shop` |
| Gift | Two for each city. Shop: Region ID is the city's region (`RG02`), which is also what keeps it out of the Market at home |
| The city's own character | Leads every room that is not a press room: the room in their Stage cell (Opponents, and Visitors for Office Hours), a pin for the first seat in `data/level_opponent_overrides.json` (or `level_visitor_overrides.json`), and lines of their own for that room, five for each of their three styles and three moves. They are never in a press room, so write them no way-in lines there |
| News | Condition Type `news`, target the moment's ID |
| A promise made abroad | Keep its scene's Office at `Capitol` if the player must keep it at home, and always write its Promise Kept Text |

**How many people a city needs (Cameron, 2026-12-24).** One trip should never show everyone. A trip is one week: about 32 hours are left after the trip's story and one level, a level cannot be repeated in the same week, and somebody is overheard about every six moves between places.

| Who | Each city | Why |
|---|---|---|
| Office Hours visitors, for a room with five seats | **9**, the city's own character among them (6 at the very least) | The character always has the first chair. Nine people give four new faces on the first trip and four more on the second. For another room: twice the seats, less one |
| Area Characters | **8**, the city's own character among them (6 at the very least) | Even a player who spends every free hour going from place to place meets all eight in fewer than 1 trip in 10,000. With six it is about 1 in 40 |
| Questions for the city's own character | **2** or more on that room's topic | They come every time, and should not ask the same thing twice |
| Watching lines for each gallery and street | **16** or more | The player hears up to 8 in one hour. With 6 or 7 they heard all of them on the first day |

| Rule for these people | |
|---|---|
| Visitors | People from Yezo who are already in the game are best: they need a question on the topic and that room in their Stage cell, and no new picture. Leave their Location at a home office. If any are tagged with the city, tag all of them: the city's own people are seated before the others |
| Area Characters | Site: all four of the city's places. They speak only in overheard lines whose Speaker is `area`. Do not name them on a watching line: the player hears those every day, and would soon have met everyone |
| Names | Every new person's name, role and Japanese name is a proposal for Cameron to approve |

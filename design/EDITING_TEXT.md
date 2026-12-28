# Editing the writing

Every word the game says comes out of `design/Game_Workbook.xlsx`.
Nothing is typed into the code. This says which tab holds what, and what to
run afterwards. For adding whole new stages, questions and cues (how the
systems connect and how to phrase lines by scope), see
`design/CONTENT_GUIDE.md`.

---

## The one command

After **any** edit to the workbook:

```
python3 tools/export_data.py
```

It rewrites `data/*.json` and prints a report. Read the last line:

| It says | What to do |
|---|---|
| **No errors** | You are done. |
| **Wording: …** | Your wording changed. If that was deliberate, run it again with `--accept-wording` (below). |
| **N ERROR(S)** | It names the tab and the row. Nothing was written to the game until you fix it. |

---

## Quick reference

| What you want to reword | Tab | Column |
|---|---|---|
| A card's name | **Cards** | Name (EN), Name (JP) |
| What a card's rules text says | **Cards** | Effect text |
| What a card says out loud when played | **Flavor Text** | Cue 1 – Cue 5 |
| What the player says, by suit (checked before Flavor Text) | **Player Cues** | Cue 1 – Cue 5 |
| A question one particular stage asks (e.g. a committee) | **Stage Questions** | Question |
| A question a reporter or lobbyist asks | **Press Questions** and its four siblings | Question |
| Which organization a question's theme belongs to | **Question Themes** | Organization |
| How well each suit answers a question | the five question tabs | Earnest … Duplicitous |
| Anything else on any screen | **Text** | English |
| What the party whip says when a week begins (the Directive) | **Party Weekly Targets** | Directive Cue |
| What happens (a sentence) when a venue activity reaches a count | **Venue Milestones** | Result Text |
| What a venue activity says when it is done | **Venue Activities** | Result Text |
| A line heard at a venue (chatter, a tip, an overheard line) | **Venue Lines** | Text |
| A person met in passing (name, title) | **Area Characters** | Name, Name JP, Romaji, Title |
| A scene's title and what it says | **Events** and **Event Choices** (a Decision! scene's own row is in **Decision Scenes**) | Title, Flavor, Choice Text, Result Text |
| What a Rumor! or Scandal! says, who says it and which paper prints it | **Claims**, **Accusers**, **Outlets** | Claim (EN); Accuser (EN), Title, Group (EN); Outlet (EN) |
| A visitor's questions and answers | **Visitor Questions** | Question, Choice texts, Response |
| A level's description | **Levels** worksheet | Level Description |
| The four standing names | **Sanban** | ask first — see the warning below |

---

## 1 · Screen wording — the **Text** tab

Everything the game says that is not a card, a question or a level line: the
buttons, the outcome panel, the room brief, the shop refusals, the narration
after a card lands. The Text worksheet is the source for these catalog strings.

| Column | What it is |
|---|---|
| **Key** | The name the code asks for. **Never change this.** |
| **Where** | Which screen it appears on. Yours, for finding things. |
| **English** | The words. This is the one you edit. |
| **Placeholders** | Which `{things}` this line may use. |
| **Notes** | Anything worth knowing about this line. |

**Placeholders** are the bits the game fills in. In

```
Turn {turn} of {total}
```

`{turn}` and `{total}` are replaced with real numbers. You may **move** them
and **write around** them freely:

```
Turn {turn} of {total}          →  {turn} / {total}
                                →  Turn {turn} — {total} in all
```

You may **not** invent a new one. A `{whatever}` the game does not fill in
appears on screen exactly as you typed it, which is ugly and obvious, so you
will see it immediately.

**Plurals.** Where a line reads differently for one and for many, it is two
rows with `.one` and `.other` on the end of the key:

```
narration.gaffe.one     1 gaffe on your record
narration.gaffe.other   {count} gaffes on your record
```

The code asks for `narration.gaffe` and the right one is picked. Where one
wording serves both — `{count} PC` — one row is enough. (2026-11-26: the player sees **Political Capital**, short form **PC**, where the data, the save and the code still say `xp`; write "Political Capital" in sentences and headings, "PC" beside a number.)

**Adding a line.** A new row that no code asks for does nothing: the export
notes it and moves on. Ask for the line to be wired up.

**Deleting a line** the code still asks for is an **error**, and the export
names the file and line number that wanted it. Nothing is written until you
put it back.

---

## 2 · Cards — the **Cards** tab

Name, Japanese name, and **Effect text**. Effect text is the sentence printed
on the card face when nothing more specific is known; the screen usually
shows what the card will actually do in the room you are standing in, worked
out from the numbers, which is why rewording Effect text often does not
change what you see in play. That is deliberate — the card showed a promise
the rules did not keep, once.

The numbers beside it (`Self +`, `Opp −`, cost, and so on) are rules, not
wording. Changing one changes the game.

---

## 3 · What a card says out loud — the **Flavor Text** tab

Five spoken lines per card, in **Cue 1** to **Cue 5**. One is said when the
card is played.

- Under ten words. The **Max words** column turns red at ten.
- The **Tone Guide** tab has your own rules for these: universal setting, no
  time references, no invented history, not a reply.
- The Card ID, Name and Suit columns on the left are copies for reference.
  Leave them; edit the cues.

A card with fewer than five is fine — it uses what is there. A card with none
says nothing and goes straight to what it did.

If a line is ever recorded, its filename goes in `data/sounds.json` under
`speech → PROTAGONIST → C01_1` (card, then which cue). The game already asks
for it at the right moment.

### 3a · By suit instead of by card — the **Player Cues** tab (2026-10-12)

The game checks this tab **first**, and only uses a card's own Flavor Text
lines when nothing here fits. A suit and verb with no row here keeps the
card's own lines.

| Column | What it is |
|---|---|
| **Cue ID** | `PL01`, `PL02`… Unique. |
| **Suit** | The suit of the card played, exactly as in the Suits tab. |
| **Verb** | What the card did: `attack` (argued support away from the opponent), `gain` (won support), `block` (only banked guard). Blank = any. |
| **Stage ID** | Blank = every stage. `ST16` or `ST16; ST13` = only there. |
| **Cue 1 – Cue 5** | The lines. |

Most specific wins: this stage and verb, then this stage any verb, then any
stage this verb, then any stage any verb, then the card's own lines.

**Opponent Cues** also has a new optional **Stage ID** column the same way:
a row naming a stage is used there before the any-stage rows.

---

## 4 · Questions — the five question tabs

**Press Questions**, **Town Hall Questions**, **Lobbyist Questions**,
**Study Session Questions**, **Media Ambush Questions**. Twenty each.

| Column | What it is |
|---|---|
| **Q ID** | Its name. Keep it unique within the tab. |
| **Question** | What is asked. Edit freely. |
| **Theme** | One word. This is what decides **which organization** cares — see §5. |
| **Earnest … Duplicitous** | `S`, `M` or `W` for each suit. |
| Strong suits, Words, Sample answers | Your own checks. The game ignores them. |
| **Asked By Party** | Optional: `PT05`, `PT03; PT06`, or `OWN` (the player's own party). Only someone of those parties who is in the room asks it; if nobody is, it is not asked there. Blank = anyone in the room. |

**What the grades do (2026-09-28: redesigned as an effectiveness
multiplier, not a tone cost):**

| Grade | Answering in that suit |
|---|---|
| **S** | Boosts that card's own numbers 1.3× this round, and pleases the organization behind the question. Standing carries between levels. |
| **M** | Nothing either way. |
| **W** | Cuts that card's own numbers to 0.7× this round, and annoys the same organization a Strong answer would have pleased. No tone cost. |

A grade that is not S, M or W is an **error** and the export names the
question.

**Adding a question** is one row. The current project has 20 questions per
question worksheet. Adding rows changes the available question pool; it does
not by itself change how many questions a room asks. Check the current stage
configuration and code before changing that behavior; this workbook does not
define a general `questions_count` field.

### 4a · Questions for one stage — the **Stage Questions** tab (2026-10-12)

Same columns as the five room tabs, plus **Stage ID** (`ST16`, or
`ST16; ST13`). A stage asks its own questions first and then fills up from
its room's tab. A stage with no room tab (every committee, ST01 and
ST09–ST18) asks **only** these, so writing rows for a committee is what makes
it start asking questions. The Theme still decides who is pleased (§5), and
whoever sits on the first stage named is the one asking.

---

## 5 · Who cares about a question — the **Question Themes** tab

69 themes, each mapped to an existing booster organization. **This mapping is
a draft for review.** The **Why** column explains the reasoning, so a row can
be reviewed without reading every related question.

- **Organization** must be a booster ID that exists in the current workbook.
  Anything else is an error at export.
- Change a theme's organization and every question with that theme follows.
- A theme with no organization is a **warning**: answering those well pleases
  nobody.

---

## 6 · Level descriptions — the **Levels** worksheet

The Levels worksheet contains the canonical level descriptions and stage
references. `data/levels.json` is generated from that worksheet; do not edit
the JSON directly. Run the exporter after workbook changes. The currently
used playtest level has a separate hand-maintained configuration in
`data/playtest_level.json`.

---

## 6a · What a law does — the **Law Effects** tab (2026-10-12)

Every bill voted on goes into **Legislative Work** (shown in Your Record),
passed or failed. This tab says what that outcome does. One row per effect;
a bill can have several rows. A bill with no rows does nothing when it
is voted on.

| Column | What it is |
|---|---|
| **Law ID** | `LW01`, `LW02`… Unique. |
| **Bill ID** | The bill, `BI01`–`BI50`. |
| **Outcome** | `Passed` or `Failed`: the row applies only when the vote went that way. |
| **Timing** | Blank or `Once` = once, at the vote. `Each level` = after every later level, win or loss (not the level that held the vote). |
| **Effects** | Same list as a Shop item's Grants: `BO05 +3; SG02 -2; M09; SH04` (organizations, segments, a modifier, an item). |
| **Constituency support / Reputation / Funds / Party support / XP** | Plain numbers, `+` or `-`. Blank = no change. |
| **Note** | Your own reminder. The game ignores it. |

**Office Notices and the Office Ticker** can react to a law too: set
`condition_type` to `law`, `condition_target` to the bill (`BI01`), and
`condition_op` to `passed` or `failed`.

---

## 6b · Words that are not in the Text tab (2026-11-30)

A sentence the game says is in the Text tab **unless it belongs to one row of a content tab**: an event's flavor and choices (Events, Event Choices), a visitor's questions, a card's cue, a claim's sentence (Claims), a milestone's gift (Venue Milestones), a venue line (Venue Lines), a Directive's cue (Party Weekly Targets). Those are edited in their own tab and are checked by that tab's rules (word limits, slots, no gendered word about an unnamed person; `design/CONTENT_GUIDE.md` has each). A claim's `{slot}` is filled by the game: `{player}`, `{accuser_full}`, `{outlet}`, `{colleague}`; do not invent others.

Four rules hold everywhere:

- **Say "None", not "0",** for a part that costs or gives nothing, and write an amount as "12,000円" (thousands commas, 円). A Text row may say just "None" (the export treats the Text tab's English column as a sentence column; in other tabs "None", "N/A" and "TBD" mean an empty cell).
- **American spelling.** Dates YYYY.MM.DD. No exclamation mark except in the system names Blunder!, Rumor!, Scandal!, Decision! and Campaign Moment!.
- **A person who is not named gets no he or she, no man or woman.** (`tests/test_events_genderless.gd` catches it.)
- **Mark Claude's drafts.** A batch written by Claude carries "Claude's draft YYYY-MM-DD" in the row's Note, so Cameron can find his rewrites.

**Removing a Text row nothing asks for** is a code-side job (`WB.delete_row` in `tools/workbook/wbx.py`, with a script saved under `tools/workbook/archive/`), done only on Cameron's say-so; the export lists the rows nothing asks for. A row the exporter lists may still be used by a key the code builds (`office.trigger.*`, `hint.*`): check before deleting.

---

## 7 · The four names that are **not** just wording

**Constituency support**, **Reputation**, **Funds** and **Party support**
live in the **Sanban** tab. They are shown on screen *and* they are how the
code finds each variable.

Renaming one in the Sanban tab alone disconnects the code from the variable,
so the export **refuses** and names which files use it. This is on purpose.
If you want one renamed, say so and it will be changed in both places
together.

---

## 8 · Changing wording on purpose

The test suite holds a copy of every line as it last read, in
`tests/wording_snapshot.json`. This is what catches a **code** change that
quietly alters what the player reads.

When **you** reword something, the export tells you:

```
Wording: 'outcome.carried' now reads "Passed" (was "Carried")
Wording: if those were your edits, run
         'python3 tools/export_data.py --accept-wording' to record them
```

Run that, and the change is recorded. The repository then shows exactly
which lines you changed and to what.

If you skip it, nothing breaks in the game — only the test suite complains,
naming the line. (Tests read the workbook's own wording rather than a typed copy, so rewording a button or a heading does not break one; only this snapshot notices.)

---

## 9 · When something goes wrong

| What you see | What it means |
|---|---|
| A word in curly brackets on screen, like `{count}` | A placeholder the game does not fill in for that line. Check the Placeholders column. |
| A dotted name on screen, like `outcome.carried` | That Key has no English. The export would normally refuse, so this means the game is running on older data — re-export. |
| The export says **ERROR** | Nothing was written. Fix what it names and run it again. |
| The game looks unchanged after an edit | The export was not run, or it errored. Run it and read the last line. |

Everything in one go, including the tests:

```
python3 tools/export_data.py
tools/verify.sh
```

---

## Event choices that read their wording from the Text tab

An Event Choices cell (Choice Text or Result Text) may hold `@some.key` instead of sentences; the export replaces it with the Text tab's English for that key and errors if the key is missing. The Decline choices use this: the label is `event.decline` (edit it once for every event) and each result is `event.decline.EVxx`. To do the same elsewhere, add the Text row, then type `@that.key` in the Event Choices cell.


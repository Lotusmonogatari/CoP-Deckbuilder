# Bill voice, tone and consistency audit: BI53 to BI68 (2026-12-16)

Report only. No workbook row was changed. Every hit is a candidate for Cameron, not an error. Tools: `tools/voice_audit.py` (guide v1.1 checks, per bill) and the new `tools/bill_voice_audit.py` (`python3 tools/bill_voice_audit.py BI53 BI68 --show --csv out.csv`). Every hit is in `BILL_VOICE_AUDIT_2026-12-16_hits.csv`.

## Executive summary

| Finding | Verdict |
|---|---|
| The eight newest bills (BI61 to BI68) have no hard-rule hits in their own writing: no banned game words, no digits, no unnamed-person pronouns, nothing over the length limit in the bill-wide cues, and the official voice audit finds 0 to 1 hit per bill. | Clean |
| Support and Oppose are balanced: average line length differs by under 0.3 words in BI61 to BI68 (BI56 to BI60 differ by up to 1.3). | Clean |
| **Template sameness is the main weakness.** The package's room lines reuse the same sentence frames across all eight bills ("Whose side are you on...", "Friends, shall we tell...", "Word is a ... could still be added", "I will accept published..."). Twenty-four four-word openers appear in six or more of the eight bills. BI53 to BI60 have 9 such openers. | Cameron's call |
| " still " appears 5 to 9 times per bill, but only in room lines the package wrote (the bill-wide rows I wrote have none). The test forbids it only in bill-wide cues. | Informational |
| Roughly 138 bill-wide cues per new bill are copies of the package's room lines (by design, to reach 15 per suit and lean). A player who meets both a room line and the same bill-wide line sees a repeat. | Known trade-off |
| Older bills carry real hits: BI56 and BI57 use "won" 70 times (mostly "a won vote" style), BI53 to BI55 have "today" and party acronyms (YHP, FPI, BU) in lines, BI53 has 14 lines over 20 words, and BI53, BI54, BI58 and BI59 repeat 60 to 72 lines exactly across rows. | For Cameron to decide |

## Table: per bill

| Bill | Lines | Avg words | ? rate | ! rate | Support / Oppose avg | Near-duplicates | Notes |
|---|---|---|---|---|---|---|---|
| BI53 | 923 | 13.7 | .18 | .15 | 12.0 / 12.5 | 12 | "today" 9, acronyms 2, long 14, repeats 60 |
| BI54 | 931 | 11.8 | .16 | .15 | 11.4 / 11.5 | 8 | "today" 7, acronyms 4, repeats 60 |
| BI55 | 887 | 12.6 | .16 | .16 | 11.8 / 11.8 | 7 | "today" 9 |
| BI56 | 2,430 | 12.5 | .30 | .16 | 16.2 / 15.2 | 119 | "won" 34, near-duplicates high |
| BI57 | 2,214 | 11.1 | .23 | .15 | 15.5 / 14.5 | 67 | "won" 36, "still" 29 |
| BI58 | 1,700 | 10.3 | .21 | .16 | 15.8 / 15.3 | 52 | repeats 65 |
| BI59 | 1,700 | 10.5 | .19 | .16 | 17.0 / 15.8 | 80 | repeats 72 |
| BI60 | 1,708 | 13.0 | .21 | .16 | 16.8 / 15.5 | 47 | "boy" and "man" in lines |
| BI61 | 465 | 11.8 | .20 | .15 | 12.2 / 12.3 | 26 | clean |
| BI62 | 465 | 11.9 | .19 | .15 | 12.2 / 12.3 | 7 | clean |
| BI63 | 465 | 11.7 | .20 | .15 | 11.9 / 11.9 | 10 | clean |
| BI64 | 465 | 11.9 | .19 | .15 | 12.2 / 12.2 | 4 | "someone" 1; one vague line |
| BI65 | 465 | 11.7 | .17 | .15 | 11.8 / 11.9 | 10 | clean |
| BI66 | 465 | 11.8 | .19 | .15 | 11.9 / 11.9 | 4 | "today" 2 |
| BI67 | 465 | 11.5 | .18 | .15 | 11.9 / 11.7 | 5 | clean |
| BI68 | 552 | 11.1 | .16 | .13 | 12.0 / 11.7 | 4 | clean |

Reading the table: the new bills run 465 lines against 1,700 to 2,400 for BI56 to BI60, so they have fewer room lines. BI61 has the most near-duplicates because several package frames repeat inside one bill ("could a fuel reserve be the common ground?" next to "could a ridership review be the common ground?").

## Consistency checks

| Check | Result |
|---|---|
| Ōma spelling | Consistent in all 23 cells after the fix (bill name, description, briefing, ticker, questions, Library) |
| Visit members and party | Opposing parties are paired in every level; the Oppose-side levels have Aye-heavy parties (checked earlier) |
| Visit members and committee | Seven of sixteen visit members sit on the committee that fits the bill (for example OP75 and OP01 on Environment for the wetland; OP46 and OP98 on Agriculture for the visa). The others are drafts chosen for their party and their open slot: OP87 and OP86 (Government Administration) for ferry and port bills, and OP72 and OP95 (Foreign Affairs) for port inspection, are reasonable. OP47 (Finance) and OP39 and OP05 (Finance) for farmland and harbor grants are the loosest fits. |
| Visit topics | Eight topics, all verb phrases that fill `{component}`; LV138 and LV134 are the longest (about nine words). Earlier LV38 and LV35 are still long (noted before). |
| Floor-debate transitions | SF01, SF08 and PLAYER lines all name the bill and have both leans. One line (TD4121, BI64) is flagged "vague" by the official audit. |
| Generic opponent lines (20) | Fit each member's party and committee in tone; none names a game term. |
| Bill-wide cue rules | Every Appeal line opens "Friends,"; "!" only in Emotional; no digits; none over 20 words |

## Open questions for Cameron

1. **Sentence frames.** Should the room lines of one bill be rewritten so that no opener repeats in more than three of the eight bills? Approximately 24 frames would change. I would propose bill-specific rewrites, in the same order as the guide's originality rule.
2. **Seeded copies.** Is it acceptable that about 138 bill-wide lines per new bill duplicate a room line? The alternative is 36 fresh lines per group (about 2,300 more lines), which I would not write without your approval.
3. **Older bills.** Should "won" (BI56, BI57), "today" (BI53 to BI55) and the party acronyms in spoken lines (BI53, BI54, BI55) be treated as hits? The guide v1.1 lists "points" and "room"; it does not ban these words. I treated them as candidates only.
4. **Visit members for the loosest committee fits** (LV137, LV139): swap to Agriculture and Construction members?

## Not done

- No rewrite of any line, and no workbook change.
- I did not read all 16 bills line by line; the read-through was of BI61 to BI68's bill-wide cues, transitions and generic lines (which I wrote), plus samples of the package room lines flagged above.
- The tests were not re-run; nothing in the game changed, and no file but the audit tool and these two reports was added.

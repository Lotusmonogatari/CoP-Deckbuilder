#!/usr/bin/env python3
"""Reviews and rewrites event texts in batches (the voice review, 2026-12-29). The rules are design/VOICE_AND_TONE_GUIDE.md section 2B.

    python3 tools/voice_batch.py show EV38 EV62 ...      each event with its costs, effects, and follow-ups
    python3 tools/voice_batch.py check FILE              what the guide would question in a batch file
    python3 tools/voice_batch.py apply FILE              the same, then writes the texts into the workbook (export afterwards)
    python3 tools/voice_batch.py left [WORD]             the events no batch in design/review/voice_waves has covered yet

A batch file: a line "## EV38", then "A: new result", "A? new choice text", "T: new title", "S: new setup", "P A: new kept-promise text",
"N: town_hall" (Needs Place), one line each. What is not listed stays as it is.
"""
import collections
import difflib
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools" / "workbook"))
WAVES = ROOT / "design" / "review" / "voice_plain"   # the second pass, in version B (2026-12-29); the first is in voice_waves


def load(name):
    return json.loads((ROOT / "data" / f"{name}.json").read_text(encoding="utf-8"))


EVENTS = {e["event_id"]: e for e in load("events")}
CHOICES = collections.defaultdict(dict)
for row in load("event_choices"):
    CHOICES[row["event_id"]][row["choice"]] = row
SCENES = {s["event_id"]: s for s in load("decision_scenes")}
ORGS = {b["booster_id"]: b["name_en"] for b in load("boosters")}
GROUPS = collections.defaultdict(list)
for row in load("local_groups"):
    GROUPS[row["organization"]].append(row["name"])
PEOPLE = {o["opp_id"]: o["name"] for o in load("opponents")}
PEOPLE.update({v["visitor_id"]: v["name_en"] for v in load("visitors")})
PARENTS = collections.defaultdict(list)
for eid, rows in CHOICES.items():
    for letter, row in rows.items():
        for owed in row.get("commitment") or []:
            if owed.get("kind") == "followup":
                PARENTS[owed["event_id"]].append(f"{eid} {letter} after {owed.get('after')}h")

# Organizations that a scene may show by the people in them, since they have no local groups.
SEEN_AS = {"BO01": r"\bparty\b|\bwhip", "BO02": r"\bfaction\b", "BO03": r"\bsupporters?\b|\bk.enkai\b", "BO05": r"\bChamber\b", "BO08": r"\breporters?\b|\bpaper\b|\bnews",
           "BO17": r"\bcolleagues?\b|\bmembers?\b|\bminister\b", "BO18": r"\bvoters?\b|\bresidents?\b|\btown\b|\bdistrict\b", "BO31": r"\bactivists?\b|\bvolunteers?\b",
           "BO32": r"\bcommittee\b", "BO04": r"\bmayors?\b", "BO06": r"\bneighbors?\b|\btowns?\b|\bcouncil\b", "BO07": r"\bfish\w*|\bcrews?\b|\bharbor\b", "BO09": r"\bworkers?\b|\bforeman\b|\bunion\b",
           "BO10": r"\bgrowers?\b|\bdair(y|ies)\b|\bfarm\w*", "BO11": r"\bstudents?\b", "BO12": r"\bfamil(y|ies)\b|\bparents?\b|\bchild(ren)?\b", "BO13": r"\bGuild\b|\bpotters?\b",
           "BO16": r"\bengineers?\b|\blaborator\w+|\bresearch\w*", "BO21": r"\bcare\b|\bcaregivers?\b|\bnurses?\b|\bclinic\b", "BO22": r"\bveterans?\b|\bsoldiers?\b",
           "BO24": r"\bbank(s|er|ers)?\b|\binvestors?\b", "BO25": r"\bshop(s|keepers?)?\b|\bshop owners?\b", "BO30": r"\bvalley\b|\bvillages?\b"}
SEEN_AS["BO05"] += r"|\bexporters?\b|\bcompan(y|ies)\b|\brefiner(y|ies)\b|\bbusiness\w*"
SEEN_AS["BO25"] += r"|\bhotel\b|\btraders?\b|\bowners?\b|\binn(keeper)?\b|\bbutcher\b"
SEEN_AS["BO01"] += r"|\bHeadquarters\b"
SEEN_AS["BO05"] += r"|\bemployers?\b|\bfirms?\b"
SEEN_AS["BO25"] += r"|\bteahouse\b|\bcaf\w|\bstall(s|holders?)?\b"
SEEN_AS["BO06"] += r"|\bassociations?\b|\bresidents?\b"
SEEN_AS["BO09"] += r"|\bdockhands?\b|\bsteelworkers?\b|\btypists?\b|\bcleaners?\b|\bclerk\b|\bLabor Federation\b"
SEEN_AS["BO16"] += r"|\bfounder\b|\bInnovation Society\b"
SEEN_AS["BO22"] += r"|\bofficers\b"
SEEN_AS["BO11"] += r"|\bschool\b|\bhockey\b|\bcollege\b"
SEEN_AS.update({"BO26": r"\bConsumer\b|\bshoppers?\b", "BO23": r"\bTaxpayers\b|\btax office\b|\bauditor\b", "BO19": r"\bpriest\b|\babbot\b|\btemple\b", "BO20": r"\bcaretaker\b|\bshrine\b|\bpriest\b", "BO15": r"\bTraditional Society\b|\bfolk\b|\btradition\w*", "BO14": r"\bcommuters?\b|\bpassengers?\b|\bCommuter Committee\b|\bdrivers?\b",
                "BO27": r"\bresidents?\b|\bapartments?\b|\btenants?\b|\bneighbors?\b|\bcoach\b", "BO28": r"\belders?\b|\bAinu\b", "BO29": r"\bAinu\b|\bguide\b"})
QUESTIONED = [(r"\bassistants?\b", "say staff member"), (r"Constituency Voters", "voters are not a group: your constituents"), (r"\b(health|the|its|their) cover\b", "say health insurance"),
              (r"\bone (can|could|might|may)\b|\b(quite|rather|astonishingly|a good (deal|many)|a great many)\b", "narrator's manner"), (r"\bIt (turns|comes) out\b", "narrator's manner"),
              (r"\beleven\b", "favorite number"), (r"\b(nobody|somebody)\b[^.]*\bnobody\b", "riddle?"), (r"\bas if\b|\blike an? \w+", "simile?"),
              (r"\bthe state\b", "the state"), (r"\barcades?\b", "arcade"), (r"\bmakers\b", "makers"), (r"¥", "yen sign"), (r"\bthe house\b", "the house?"),
              (r"\b(two|three|four|five|both|all|half) of your staff\b|\byour staff (are|have|is|answer|ask|hear|heard)\b", "assumes staff"),
              (r"\breceptionist\b", "assumes a receptionist"), (r"\b(he|she|his|her|him|hers|grandmother|grandfather|mother|father|man|woman|husband|wife)\b", "gendered?"),
              (r"\ball (afternoon|day|morning|evening|night)\b|\bspend the (afternoon|day|morning)\b", "longer than the hours?"),
              (r"\bat (six|seven|eight|nine|ten|five|four|three|two)( in the| o'clock|[.,])", "clock time"), (r"[“”‘’—;]", "typographic mark or semicolon"),
              (r"\b(was|were|is|are|been) (made|given|sent|told|taken|placed|asked|written|moved|kept|held|built|sold|bought|put)\b", "passive?"),
              (r"\bnobody\b.*\bnobody\b", "nobody twice")]


def amounts(row):
    out = []
    for key, short in (("funds_cost", "cost"), ("funds_delta", "Funds"), ("xp_delta", "PC"), ("constituency_delta", "Constit"), ("reputation_delta", "Rep"),
                       ("party_support_delta", "Party"), ("district_delta", "DistAw"), ("national_delta", "NatAw"), ("campaign_fund_delta", "campfund"),
                       ("donate_funds", "donate"), ("staff_loyalty", "loyalty"), ("staff_loyalty_who", "who"), ("unlocks_level", "UNLOCKS"), ("starts_level", "STARTS"),
                       ("accusation", "ACCUSE"), ("delegate_role", "SENDS"), ("needs", "needs"), ("favor_owed", "favor"), ("dues_delta", "dues"), ("bar_effects", "bar"),
                       ("lend_weeks", "lend"), ("promise_kept", "kept"), ("promise_broken", "broken")):
        value = row.get(key)
        if value not in (None, "", [], 0):
            out.append(f"{short} {value['min']}..{value['max']}" if isinstance(value, dict) and "min" in value else f"{short} {value}")
    for gain in row.get("rewards") or []:
        delta = gain["delta"]
        delta = f"{delta['min']}..{delta['max']}" if isinstance(delta, dict) else f"{delta:+d}" if isinstance(delta, int) else str(delta)
        out.append(f"{ORGS.get(gain['target'], gain['target'])}{'(' + gain['target'] + ')' if gain['target'] in ORGS else ''} {delta}")
    for owed in row.get("commitment") or []:
        out.append("then " + " ".join(str(v) for k, v in owed.items()))
    return "; ".join(out)


def show(ids):
    for eid in ids:
        event, scene = EVENTS[eid], SCENES.get(eid)
        facts = [event["trigger"], event.get("available"), f"{event.get('hours')}h", event.get("location"), "needs " + ",".join(event["needs_place"]) if event.get("needs_place") else "",
                 "leads " + ",".join(event["lead_organizations"]) if event.get("lead_organizations") else "", "seasons " + ",".join(event["seasons"]) if event.get("seasons") else "",
                 "after " + str(event["after_law"]) if event.get("after_law") else ""]
        print(f"\n## {eid} {event['title']} [{' | '.join(str(f) for f in facts if f)}]")
        if scene:
            print("   scene:", {k: PEOPLE.get(v, v) if isinstance(v, str) else v for k, v in scene.items() if v and k not in ("scene_id", "event_id", "notes", "office", "scene_picture", "speaker_face", "card")})
        if PARENTS.get(eid):
            print("   from:", "; ".join(PARENTS[eid]))
        print("   S:", event["flavor"])
        for letter, row in CHOICES[eid].items():
            print(f"   {letter} [{row['choice_text']}] {row['result_text']}  <{amounts(row)}>")
            if row.get("promise_kept_text"):
                print(f"     P {letter}: {row['promise_kept_text']}")


def read(path):
    batch, eid = [], None
    for number, line in enumerate(pathlib.Path(path).read_text(encoding="utf-8").splitlines(), 1):
        line = line.strip()
        if line.startswith("## "):
            eid = line[3:].split()[0]
            assert eid in EVENTS, f"line {number}: no event {eid}"
        elif line:
            found = re.match(r"(P [A-L]|[A-L]\??|[TSN]):? (.+)$", line)
            assert found and eid, f"line {number}: cannot read {line[:60]!r}"
            part = found.group(1)
            assert part in ("T", "S", "N") or part.strip("P ?") in CHOICES[eid], f"line {number}: {eid} has no choice {part}"
            batch.append((eid, part, found.group(2).strip()))
    return batch


def check(batch):
    new = {(eid, part): text for eid, part, text in batch}
    notes, texts = [], []
    for (eid, part), text in new.items():
        def note(words):
            notes.append(f"{eid} {part}: {words}")
        event = EVENTS[eid]
        if part == "N":
            continue
        for token in set(re.findall(r"\{place:([a-z_]+)\}", text)):
            if token not in (event.get("needs_place") or []) and token not in new.get((eid, "N"), ""):
                note(f"!! uses the place {token}, which Needs Place lacks")
        for org in set(re.findall(r"\{group:(\w+)\}", text)):
            if org not in GROUPS:
                note(f"!! {org} has no local groups")
        for pattern, why in QUESTIONED:
            hit = re.search(pattern, text, re.I)
            if hit:
                note(f"{why}: ...{text[max(0, hit.start() - 20):hit.end() + 20]}...")
        if len(part) != 1 or part in "TS":
            continue
        row, words = CHOICES[eid][part], len(text.split())
        decline = row["choice_text"] == "Decline" or part == "L"
        low, high = (20, 45) if decline else (60, 98) if eid in SCENES else (50, 84)   # Cameron, 2026-12-29: version B
        if not low <= words <= high:
            note(f"{words} words")
        setup = new.get((eid, "S"), event["flavor"] or "")
        seen = setup + " " + text
        for gain in row.get("rewards") or []:
            org = gain["target"]
            if org in ORGS and ORGS[org] not in seen and "{group:%s}" % org not in seen and not any(g in seen for g in GROUPS[org]) \
                    and not re.search(SEEN_AS.get(org, r"(?!)"), seen, re.I):
                note(f"{ORGS[org]} moves and is not in the scene")
        for org, name in ORGS.items():
            if org in GROUPS and event.get("location") == "District" and re.search(r"(?<! of the )\b" + re.escape(name) + r"(?!'s? [A-Z])", text):
                note(f"national name: {name}")
        texts.append((f"{eid} {part}", text))
    first = collections.Counter(" ".join(t.split()[:3]) for _, t in texts)
    notes += [f"{n} results open with {o!r}" for o, n in first.items() if n > max(3, len(texts) // 12)]
    for i, (a, x) in enumerate(texts):
        for b, y in texts[i + 1:]:
            if abs(len(x) - len(y)) < 60 and difflib.SequenceMatcher(None, x, y, autojunk=False).quick_ratio() > 0.93 and difflib.SequenceMatcher(None, x, y).ratio() > 0.7:
                notes.append(f"{a} and {b} are nearly the same")
    quoted = sum('"' in t for _, t in texts)
    if quoted > 0.6 * len(texts) and len(texts) > 9:
        notes.append("too many quotes: about half of Cameron's scenes have one")
    ends = sum(t.endswith('"') for _, t in texts)
    if ends > 0.3 * len(texts) and len(texts) > 9:
        notes.append(f"{ends} results end on a quotation")
    asking = sum(bool(re.search(r"\b(asks?|asking|like to know|want to know|wants to know|wonders?)\b", re.split(r'(?<=[.?!"]) (?=[A-Z"{])', t)[-1])) for _, t in texts)
    if asking > 0.15 * len(texts) and len(texts) > 9:
        notes.append(f"{asking} results end with somebody asking or wondering: end some on what a person does")
    print("\n".join(notes))
    print(f"{len(texts)} results, median {sorted(len(t.split()) for _, t in texts)[len(texts) // 2] if texts else 0} words, {quoted} quote someone")
    return not any("!!" in n for n in notes)


def apply(batch):
    from wbx import WB
    book = WB(str(ROOT / "design" / "Game_Workbook.xlsx"))
    events = {r["A"]: n for n, r in book.rows("Events").items() if r.get("A")}
    choices = {(r["A"], r.get("B")): (n, r) for n, r in book.rows("Event Choices").items() if r.get("A")}
    lines = {r["A"]: n for n, r in book.rows("Text").items() if r.get("A")}
    edits = collections.defaultdict(list)
    for eid, part, text in batch:
        if part in ("T", "S", "N"):
            edits["Events"].append((events[eid], {"T": "B", "S": "C", "N": "S"}[part], text))
            continue
        number, row = choices[(eid, part.strip("P ?"))]
        column = "T" if part.startswith("P") else "C" if part.endswith("?") else "D"
        now = str(row.get(column) or "")
        if now.startswith("@"):   # the cell reads a Text row, so that row changes
            edits["Text"].append((lines[now[1:]], "C", text))
        else:
            edits["Event Choices"].append((number, column, text))
    for tab, cells in edits.items():
        book.set_cells(tab, cells)
    book.save()
    print({tab: len(cells) for tab, cells in edits.items()}, "cells written")


def left(word=""):
    done = {eid for path in WAVES.glob("*.txt") for eid, _, _ in read(path)}
    kept = WAVES / "LEAVE.md"  # events whose text stays as it is, with the reason
    done |= set(re.findall(r"EV\d+", kept.read_text(encoding="utf-8"))) if kept.exists() else set()
    rest = [eid for eid in EVENTS if eid not in done and (not word or word in ("scene" if eid in SCENES else EVENTS[eid]["trigger"]))]
    print(len(done), "done,", len(rest), "left:", " ".join(rest))


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "show":
        show(sys.argv[2:])
    elif len(sys.argv) == 3 and sys.argv[1] in ("check", "apply"):
        rows = read(sys.argv[2])
        if check(rows) and sys.argv[1] == "apply":
            apply(rows)
    elif len(sys.argv) > 1 and sys.argv[1] == "left":
        left(*sys.argv[2:3])
    else:
        print(__doc__)

#!/usr/bin/env python3
"""Voice and Tone audit (2026-12-08): the checklist of design/VOICE_AND_TONE_GUIDE.md, run over the data.

Reads only. It checks the spoken content the guide covers:
  floor     opponent and player cue rows tied to a Floor Debate stage
  whip      transition dialogue lines of Floor Debate stages (the whips and their replies)
  flavor    the card flavor cues (C01 to C54)
and prints one count per problem and scope, with a few examples. Every hit is only a
candidate: a reviewer reads it in context. Cameron's own edits are never "wrong"; this
lists where his text and the guide disagree so that he can decide (memory note
feedback_cameron_edits_override_claude_gates).

    python3 tools/voice_audit.py                 # counts and three examples each
    python3 tools/voice_audit.py --show NEAR     # every hit of one code
    python3 tools/voice_audit.py --csv out.csv   # every hit, as CSV
    python3 tools/voice_audit.py --bill BI12     # only one bill's floor rows
    python3 tools/voice_audit.py --by-bill       # counts per bill and code (where a problem started)

Rules follow design/VOICE_AND_TONE_GUIDE.md v1.1: "points" only as a game or tax word, "room" only as a place,
gendered pronouns for unnamed people, no invented ministry or committee names, staff replies two to six words.
"""
import csv
import difflib
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

DATA = Path(__file__).resolve().parent.parent / "data"
LINES = ["cue_1", "cue_2", "cue_3", "cue_4", "cue_5"]


def load(name):
    return json.load(open(DATA / f"{name}.json", encoding="utf-8"))


stages = load("stages")
FLOOR_STAGES = {s["stage_id"] for s in stages if s.get("stage_type") == "Floor Debate"}
GENERIC_STAGES = {"ST02", "ST291"}  # the shared rooms: rows there carry no Bill ID
suit_of_card = {c["card_id"]: c.get("suit") for c in load("cards")}
party_names = [p.get("name_en") or p.get("name") or "" for p in load("parties")]

# --- the rules, as the guide writes them (section 2 and section 6) -------------------------------
RULES = {
    # v1.1 (2026-12-08): "points" is banned as a game or tax reference but "talking points" is fine; "room" is
    # banned as a place word (the room, back room) but fine as space ("room at the table").
    "GAMEWORD": re.compile(r"\b(win|won(?!['’]t)|turns?|levels?|stages?|energy|threshold|(?<!talking )points(?! of tax)|"
                           r"(?:the|this|that|a|back|interview|press|hearing|committee|news|conference|board|war|throne|waiting|living) rooms?)\b", re.I),
    "GOVNAME": re.compile(r"\b(finance|trade|defen[sc]e|health|education|transport|interior|justice|economy|fisher(?:y|ies)|welfare|"
                          r"labou?r|treasury|energy|industry|tourism|culture|customs|agriculture|foreign|war|environment|budget|ethics) "
                          r"(ministry|committee)\b", re.I),
    "VAGUE": re.compile(r"\b(someone|somebody)\b", re.I),
    "TIME": re.compile(r"\b(tomorrow|tonight|this morning)\b", re.I),
    "CHAMBER": re.compile(r"\b(the house|benches|bench)\b", re.I),
    "PARTYNAME": re.compile(r"\b(FP|KJT|CI)\b"),
    # v1.1: gendered words are banned only when they point to a specific character, so general kin words
    # ("your own mother") are no longer flagged; pronouns for unnamed people still are.
    "GENDER": re.compile(r"\b(he|she|his|her|hers|him|himself|herself)\b", re.I),
    "ELLIPSIS": re.compile(r"\.\.\.|…"),
    # The Oxford comma (2026-12-27, Cameron): "clean water, sewers and safety" lacks one. A guess from the shape of the sentence: an opening
    # such as "Friends," before a pair, or a second clause, also looks like a list.
    "OXFORD": re.compile(r"\b(?!(?:Friends|Neighbors|Colleagues),)[\w'’-]+, [\w'’-]+(?: [\w'’-]+){0,3} (?:and|or) [\w'’-]+"),
}
FLAVOR_TIME = re.compile(r"\b(now|today|again|already|still|before|always|never|tomorrow|tonight|this morning)\b", re.I)
FLAVOR_SETTING = re.compile(r"\b(minister|colleagues|floor|cameras?|show of hands)\b", re.I)

hits = []  # (scope, code, row id, field, text, bill)


def add(scope, code, rid, field, text, bill=""):
    hits.append((scope, code, rid, field, text, bill))


def norm(t):
    return re.sub(r"\s+", " ", re.sub(r"[^a-z0-9' ]", " ", t.lower())).strip()


corpus = []  # (scope, id, field, text, bill) for the duplicate passes


def check_line(scope, rid, field, text, suit, bill, trans=False, staff=False):
    if not text:
        return
    for code, pat in RULES.items():
        if code == "ELLIPSIS":
            continue
        if pat.search(text):
            add(scope, code, rid, field, text, bill)
    if RULES["ELLIPSIS"].search(text):
        add(scope, "ELLIPSIS", rid, field, text, bill)
    if "!" in text and suit != "Emotional":
        add(scope, "EXCLAIM", rid, field, text, bill)
    # v1.2 (2026-12-17, Cameron): Appeal opens "Friends," on most lines, not all, so no per-line flag.
    words = len(text.split())
    if trans and re.search(r"\d", text):
        add(scope, "DIGIT", rid, field, text, bill)
    if scope == "floor" and words > 32:
        add(scope, "LONG", rid, field, text, bill)
    if trans and words > 26:
        add(scope, "LONG", rid, field, text, bill)
    if staff and field == "player_reply_en" and words > 6:
        add(scope, "STAFFREPLY", rid, field, text, bill)
    corpus.append((scope, rid, field, text, bill))


only_bill = sys.argv[sys.argv.index("--bill") + 1] if "--bill" in sys.argv else None

# --- floor rows -----------------------------------------------------------------------------------
for fname, key in (("opponent_cues", "cue_id"), ("player_cues", "cue_id")):
    for r in load(fname):
        sids = set(r.get("stage_ids") or []) & FLOOR_STAGES
        if not sids:
            continue
        bills = r.get("bill_ids") or []
        bill = ",".join(bills)
        if only_bill and only_bill not in bills:
            continue
        if not bills and not (sids & GENERIC_STAGES):
            add("floor", "KEYING", r[key], "bill_ids", "a Floor Debate row has a Stage ID but no Bill ID", bill)
        for f in LINES:
            check_line("floor", r[key], f, r.get(f), r.get("suit"), bill)

# --- whip transitions -----------------------------------------------------------------------------
for r in load("transition_dialogue"):
    if r.get("stage_id") not in FLOOR_STAGES:
        continue
    if only_bill and r.get("bill_id") != only_bill:
        continue
    for f in ("character_line_en", "player_reply_en"):
        check_line("whip", r["transition_dialogue_id"], f, r.get(f), None, r.get("bill_id") or "", trans=True,
                   staff=r.get("character_id") in ("SF01", "SF08"))

# --- flavor cues (card faces) -----------------------------------------------------------------------
if not only_bill:
    for r in load("card_cues"):
        cid = r["card_id"]
        if not re.fullmatch(r"C(0[1-9]|[1-4]\d|5[0-4])", cid):
            continue
        suit = suit_of_card.get(cid)
        for f in LINES:
            t = r.get(f)
            if not t:
                continue
            check_line("flavor", cid, f, t, suit, "")
            if len(t.split()) > 9:
                add("flavor", "LONG9", cid, f, t)
            if FLAVOR_TIME.search(t):
                add("flavor", "FLAVORTIME", cid, f, t)
            if FLAVOR_SETTING.search(t):
                add("flavor", "FLAVORSETTING", cid, f, t)
            if t.rstrip().endswith(("...", "…")) and suit != "Duplicitous":
                add("flavor", "TRAILINGDOTS", cid, f, t)

# --- id continuity ------------------------------------------------------------------------------------
if not only_bill:
    for fname, key, pre in (("opponent_cues", "cue_id", "OC"), ("player_cues", "cue_id", "PL"),
                            ("transition_cast", "transition_cast_id", "TC"), ("transition_dialogue", "transition_dialogue_id", "TD")):
        nums = sorted(int(re.sub(r"\D", "", r[key])) for r in load(fname) if str(r[key]).startswith(pre))
        gaps = [n for a, b in zip(nums, nums[1:]) for n in range(a + 1, b)]
        if gaps:
            add("ids", "IDGAP", pre, "", f"{len(gaps)} missing, first {pre}{gaps[0]}")

# --- exact duplicates and near duplicates (85%) across the floor scope ----------------------------------
seen = defaultdict(list)
for i, (scope, rid, field, text, bill) in enumerate(corpus):
    if scope in ("floor", "whip"):
        seen[norm(text)].append(i)
for n, idx in seen.items():
    if len(idx) > 1 and len(n.split()) >= 2:
        for i in idx[1:]:
            s, rid, field, text, bill = corpus[i]
            first = corpus[idx[0]]
            add(s, "EXACT", rid, field, f"{text}  == {first[1]}", bill)

grams = defaultdict(list)
cand = [(i, norm(t)) for i, (s, _, _, t, _) in enumerate(corpus) if s in ("floor", "whip") and len(t.split()) >= 6]
tokens = {i: n.split() for i, n in cand}
for i, toks in tokens.items():
    for k in range(len(toks) - 3):
        grams[" ".join(toks[k:k + 4])].append(i)
shared = Counter()
for g, idx in grams.items():
    if 1 < len(idx) <= 150:
        for a in range(len(idx)):
            for b in range(a + 1, len(idx)):
                shared[(idx[a], idx[b])] += 1
reported = set()
for (a, b), c in shared.items():
    ta, tb = tokens[a], tokens[b]
    need = 0.5 * min(len(ta), len(tb)) - 3
    if c < need or norm(corpus[a][3]) == norm(corpus[b][3]):
        continue
    if difflib.SequenceMatcher(None, " ".join(ta), " ".join(tb)).ratio() >= 0.85:
        s, rid, field, text, bill = corpus[b]
        o = corpus[a]
        add(s, "NEAR", rid, field, f"{text}  ~ {o[1]}: {o[3]}", bill)

# --- report ---------------------------------------------------------------------------------------------------
if "--csv" in sys.argv:
    with open(sys.argv[sys.argv.index("--csv") + 1], "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["scope", "code", "id", "field", "text", "bill"])
        w.writerows(hits)
if "--by-bill" in sys.argv:
    per = Counter((h[5] or "(no bill)", h[1]) for h in hits if h[1] in ("ELLIPSIS", "NEAR", "GAMEWORD", "APPEAL", "CHAMBER", "EXACT"))
    for (b, c), n in sorted(per.items()):
        print(f"  {b:12} {c:10} {n}")
show = sys.argv[sys.argv.index("--show") + 1] if "--show" in sys.argv else None
counts = Counter((s, c) for s, c, *_ in hits)
print(f"{len(corpus)} lines read; {len(hits)} candidate findings")
for (s, c), n in sorted(counts.items()):
    print(f"  {s:7} {c:14} {n}")
    shown = [h for h in hits if h[0] == s and h[1] == c]
    for h in (shown if show == c else shown[:3]):
        print(f"      {h[2]} {h[3]}: {h[4][:150]}")

#!/usr/bin/env python3
"""Bill voice and consistency audit (2026-12-16). Reads only; every hit is a candidate for Cameron.

Gathers all spoken text tied to each bill (player cues, opponent cues, transition lines, visitor questions)
and reports, per bill: volume, style measures, banned words, pronouns, near-duplicates and Support/Oppose symmetry.

    python3 tools/bill_voice_audit.py BI53 BI68            # table for a range of bills
    python3 tools/bill_voice_audit.py BI61 BI61 --show     # every hit for one bill
    python3 tools/bill_voice_audit.py BI53 BI68 --csv out.csv
"""
import csv, difflib, json, re, sys
from collections import defaultdict
from pathlib import Path

DATA = Path(__file__).resolve().parent.parent / "data"
load = lambda n: json.load(open(DATA / f"{n}.json", encoding="utf-8"))
BANNED = re.compile(r"\b(win|won|turn|turns|turned|level|stage|energy|threshold|someone|somebody|tomorrow|tonight|today|house|bench|benches|he|she|his|hers|her|him|man|woman|boy|girl|FP|KJT|CI|YHP|FPI|BU)\b", re.I)
PRON = re.compile(r"\b(he|she|his|hers|her|him)\b", re.I)


def lines_of(row, keys):
    return [(k, row[k]) for k in keys if row.get(k)]


def gather(lo, hi):
    ids = {f"BI{n}" for n in range(int(lo[2:]), int(hi[2:]) + 1)}
    stage_bill = {}
    for lv in load("levels"):
        bills = [lv.get(f"stage_{i}") for i in range(1, 11)]
        b = next((x for x in bills if x in ids), None)
        if b:
            for s in bills:
                if s and not str(s).startswith("BI"):
                    stage_bill[s] = b
    out = defaultdict(list)  # bill -> [(source, id, lean, suit, text)]
    cues = [f"cue_{i}" for i in range(1, 6)]
    for r in load("player_cues"):
        for b in (r.get("bill_ids") or []):
            if b in ids:
                kind = "PC-bill" if not r.get("stage_ids") else "PC-room"
                for k, t in lines_of(r, cues): out[b].append((kind, r["cue_id"], r.get("stance"), r.get("suit"), t))
    for r in load("opponent_cues"):
        for b in (r.get("bill_ids") or []):
            if b in ids:
                for k, t in lines_of(r, cues): out[b].append(("OC", r["cue_id"], None, r.get("suit"), t))
    for r in load("transition_dialogue"):
        b = r.get("bill_id") or stage_bill.get(r.get("stage_id"))
        if b in ids:
            for k in ("character_line_en", "player_reply_en"):
                if r.get(k): out[b].append(("TD", r["transition_dialogue_id"], r.get("stance"), None, r[k]))
    for r in load("visitor_questions"):
        for b in (r.get("bill_ids") or []):
            if b in ids: out[b].append(("VQ", r["question_id"], None, None, r["question_text"]))
    return out


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    lo, hi = (args + args)[:2] if len(args) < 2 else args[:2]
    show = "--show" in sys.argv
    gathered = gather(lo, hi)
    every = [(b, x) for b, v in gathered.items() for x in v]
    seen = defaultdict(list)
    srcs = defaultdict(set)
    for b, x in every: seen[x[4].lower()].append((b, x[1])); srcs[x[4].lower()].add(x[0])
    rows, hits = [], []
    for b in sorted(gathered):
        L = gathered[b]
        words = [len(x[4].split()) for x in L]
        flags = defaultdict(int)
        for src, cid, lean, suit, t in L:
            def hit(code, flags=flags, b=b, src=src, cid=cid, t=t):
                flags[code] += 1; hits.append((b, code, src, cid, t))
            m = BANNED.search(t)
            if m and not (m.group(0).lower() in ("her", "his", "him", "he", "she", "man", "woman") and src in ("TD", "VQ")):
                hit("BANNED:" + m.group(0).lower())
            if src != "VQ" and re.search(r"\d", t): hit("DIGIT")
            if " still " in f" {t.lower()} ": hit("STILL")
            if len(t.split()) > 30 and src.startswith(("PC", "OC")): hit("LONG")  # v1.2: uneven length, up to about 30 words
            if "..." in t or "…" in t: hit("ELLIPSIS")
            # v1.2 (2026-12-17, Cameron): Appeal opens "Friends," on most lines, not all, so no per-line flag.
            if "!" in t and suit not in ("Emotional", None) and src.startswith("PC"): hit("EXCL-OUTSIDE-EMOTIONAL")
            if src == "PC-bill" and suit == "Emotional" and "!" not in t: hit("NO-EXCL-EMOTIONAL")
            if src != "TD":
                kinds = {k for k in (srcs[t.lower()]) }
                if len(seen[t.lower()]) > 1 and kinds != {"PC-bill", "PC-room"}: hit("EXACT-REPEAT")
                elif kinds == {"PC-bill", "PC-room"} and src == "PC-bill": hit("SEEDED-FROM-ROOM (by design)")
        # near-duplicates inside the bill's own lines
        texts = [(x[1], x[4]) for x in L if x[0].startswith(("PC", "OC"))]
        near = 0
        for i, (ia, a) in enumerate(texts):
            ta = set(re.findall(r"[a-zō']+", a.lower()))
            for ib, c in texts[i + 1:]:
                if a.lower() == c.lower(): continue
                tb = set(re.findall(r"[a-zō']+", c.lower()))
                if ta and tb and len(ta & tb) / len(ta | tb) > .6 and difflib.SequenceMatcher(None, a.lower(), c.lower()).ratio() > .8:
                    near += 1; hits.append((b, "NEAR", "PC/OC", f"{ia}~{ib}", f"{a} | {c}"))
        # support/oppose symmetry on bill-wide cues
        sym = {}
        for lean in ("Support", "Oppose"):
            w = [len(x[4].split()) for x in L if x[0] == "PC-bill" and x[2] == lean]
            sym[lean] = sum(w) / len(w) if w else 0
        q = sum(1 for x in L if "?" in x[4]) / len(L)
        ex = sum(1 for x in L if "!" in x[4]) / len(L)
        rows.append((b, len(L), round(sum(words) / len(words), 1), round(q, 2), round(ex, 2), round(sym["Support"], 1), round(sym["Oppose"], 1), near, sum(flags.values())))
    print(f"{'bill':5}{'lines':>6}{'avg w':>7}{'?rate':>7}{'!rate':>7}{'S avg':>7}{'O avg':>7}{'near':>6}{'flags':>7}")
    for r in rows: print(f"{r[0]:5}{r[1]:>6}{r[2]:>7}{r[3]:>7}{r[4]:>7}{r[5]:>7}{r[6]:>7}{r[7]:>6}{r[8]:>7}")
    by = defaultdict(lambda: defaultdict(int))
    for b, code, *_ in hits: by[code][b] += 1
    print("\nHits by code (bill: count)")
    for code in sorted(by): print(f"  {code:24}", ", ".join(f"{b}:{n}" for b, n in sorted(by[code].items())))
    if "--csv" in sys.argv:
        path = sys.argv[sys.argv.index("--csv") + 1]
        with open(path, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f); w.writerow(["bill", "code", "source", "id", "text"]); w.writerows(hits)
    if show:
        for h in hits: print(*h, sep=" | ")


main()

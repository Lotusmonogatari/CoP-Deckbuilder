#!/usr/bin/env python3
"""Tone triage (2026-12-17): ranks non-combat and combat text by how far it sits from Voice and Tone Guide 1.2.

Read-only. It only counts markers the guide names, to decide what to rewrite first:
  VQ   visitor replies that restate the choice or say almost nothing (guide 2B)
  EV   event results that tell the player's feelings or a moral, and flavor with winking asides
  OC/PC  combat lines with invented anecdotes, aphorism closers, or a question frame repeated everywhere

    python3 tools/tone_triage.py            # counts
    python3 tools/tone_triage.py --list VQ  # the worst items of a group
"""
import json, re, sys
from pathlib import Path
D = Path(__file__).resolve().parent.parent / "data"
load = lambda n: json.loads((D / n).read_text())
words = lambda t: re.findall(r"[a-z']+", (t or "").lower())

def overlap(a, b):
    a, b = set(words(a)), set(words(b))
    return len(a & b) / max(1, min(len(a), len(b)))

def vq_hits():
    out = []
    for q in load("visitor_questions.json"):
        for L in "abcd":
            ch, rs = q.get(f"choice_{L}") or "", q.get(f"response_{L}") or ""
            if not rs: continue
            n = len(words(rs))
            why = []
            if n <= 6: why.append("very short")
            if overlap(ch, rs) >= 0.6 and n <= 12: why.append("restates the choice")
            if why: out.append((q["question_id"], L, ch, rs, "; ".join(why)))
    return out

ANECDOTE = re.compile(r"\bI (walked|stood|visited|met|saw|watched|grew up|spoke with|sat with|toured|drove|asked) ", re.I)
APHORISM = re.compile(r"\b(does not|do not|will not|cannot|is not|are not)\b[^.!?]{3,60}\b(and|but) (neither|nor|so|that is|it is)\b", re.I)
def combat_hits():
    out = []
    for f, tag in (("opponent_cues.json", "OC"), ("player_cues.json", "PC")):
        for r in load(f):
            for i in range(1, 6):
                t = r.get(f"cue_{i}")
                if not t: continue
                why = []
                if ANECDOTE.search(t): why.append("invented anecdote")
                if APHORISM.search(t): why.append("aphorism closer")
                if why: out.append((r["cue_id"], i, "", t, "; ".join(why)))
    return out

if __name__ == "__main__":
    groups = {"VQ": vq_hits(), "COMBAT": combat_hits()}
    if "--list" in sys.argv:
        g = sys.argv[sys.argv.index("--list") + 1]
        for h in groups[g][: int(sys.argv[-1]) if sys.argv[-1].isdigit() else 40]: print(h)
    else:
        for g, h in groups.items(): print(g, len(h))

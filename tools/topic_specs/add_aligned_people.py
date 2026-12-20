"""Cameron, 2026-12-20: two people for each of four organizations that had nobody listed (Rural Revitalization Council, Urban Neighborhood
Alliance, Consumer Advocacy Network, Innovation Society): one of the organization itself, one of an aligned outside group. NAMES ARE DRAFTS
for Cameron to replace. Run once."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "workbook"))
import topic_series as T
import wbx

PEOPLE = [  # name, gender, title, affiliation, role, suits
    ("Tsuyoshi Nakahara", "M", "Member, Rural Revitalization Council", "BO30", "Rural Revitalization Council Member", ("Earnest", "Appeal", "Emotional")),
    ("Satomi Akaishi", "F", "Member, Neighbors of Lake Akan", "BO30", "Neighbors of Lake Akan Member", ("Emotional", "Earnest", "Appeal")),
    ("Naoki Hamasaki", "M", "Advocate, Urban Neighborhood Alliance", "BO27", "Urban Neighborhood Alliance Advocate", ("Appeal", "Data Driven", "Earnest")),
    ("Mayumi Okuda", "F", "Advocate, Kokumin of the City", "BO27", "Kokumin of the City Advocate", ("Divisive", "Emotional", "Appeal")),
    ("Eriko Tsunoda", "F", "Member, Consumer Advocacy Network", "BO26", "Consumer Advocacy Network Member", ("Data Driven", "Earnest", "Divisive")),
    ("Ryo Sakaguchi", "M", "Member, Financial Fraud Busters", "BO26", "Financial Fraud Busters Member", ("Divisive", "Data Driven", "Duplicitous")),
    ("Kenji Inamura", "M", "Member, Innovation Society", "BO16", "Innovation Society Member", ("Data Driven", "Appeal", "Earnest")),
    ("Aiko Fujikawa", "F", "Academic, Technology Research Consortium", "BO16", "Technology Research Consortium Academic", ("Data Driven", "Earnest", "Emotional")),
]
BEARS = ["ST443", "ST444", "ST445", "ST446"]
MINISTER = ["ST447", "ST448", "ST449", "ST450"]
SERIES_OF = {"BO30": BEARS, "BO27": BEARS + MINISTER, "BO26": BEARS + MINISTER, "BO16": MINISTER}

w = wbx.WB(T.WB_PATH)
top = T._next_num(w, "Opponents", "A", "OP")
made = []
for name, g, title, org, role, suits in PEOPLE:
    if any(v.get("B") == name for k, v in w.rows("Opponents").items() if k > 1):
        continue
    top += 1
    w.append_row("Opponents", {"A": "OP%d" % top, "B": name, "C": title, "D": g, "E": "N/A", "F": "N/A", "G": org, "H": role,
                               "I": "; ".join(SERIES_OF[org]), "J": suits[0], "K": suits[1], "L": suits[2], "M": "1-3", "N": "2-4", "O": "1-3"})
    made.append("OP%d %s" % (top, name))
w.save()
print("\n".join(made))

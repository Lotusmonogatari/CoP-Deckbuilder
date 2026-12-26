"""Cameron's rulings on the second list of art flags (2026-12-26). Matched by ID and header; refuses unexpected old text."""
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB  # noqa: E402

LOOK_32 = "short curly black hair, strong eyebrows, a black suit with an open black shirt, black shoes, holding a phone in both hands, confident smile"
CHANGES = [
    # VI32 is the Party Elder again, as Cameron titled him on 2026-11-10 with this picture
    ("Visitors", "VI32", "Role", "Youth Wing Officer", "Party Elder"),
    ("Visitors", "VI32", "Look", "Twenties, " + LOOK_32, "An older man drawn young, " + LOOK_32),
    ("Visitor Questions", "VQ71", "Question text", "The older members have seen a dozen leaders come and go. What lasts?",
     "I've seen a dozen leaders come and go. What lasts?"),
    ("Visitor Questions", "VQ71", "Reaction - Right", "Nods slowly.", "Pats your hand."),
    ("Visitor Questions", "VQ757", "Response B", "The young interviewing the old. I would like to be in that room.",
     "The young interviewing the old. Lovely."),
    ("Visitor Questions", "VQ758", "Reaction A", "Smiles.", "Pats your hand, smiling."),
    ("Area Characters", "VEN17", "Title", "Wire Reporter", "Wine Reporter"),
]
PART = [  # one phrase inside a longer cell
    ("Opponents", "OP79", "Look", "a black patterned mask over the mouth", "a black patterned Ainu tattoo around the mouth"),
    ("Area Characters", "VEN28", "Note", "a backpack, a small crocodile", "a backpack with a kangaroo emblem, a small crocodile"),
]
GENDER = {
    "Visitors": {"VI41": "F", "VI52": "F", "VI60": "F", "VI32": "M", "VI58": "M", "VI78": "M", "VI116": "M"},
    "Area Characters": {"CB05": "F", "CB38": "F", "DI08": "F", "CB53": "M", "DI26": "M"},  # DI02 stays blank: they
}

book = WB("design/Game_Workbook.xlsx")


def cell(tab, who, header):
    rows = book.rows(tab)
    col = next(c for c, text in rows[1].items() if text.strip() == header)
    row = next(r for r, cells in rows.items() if r > 1 and cells.get("A") == who)
    return row, col, rows[row].get(col) or ""


for tab, who, header, old, new in CHANGES:
    row, col, now = cell(tab, who, header)
    assert now in (old, new), (tab, who, header, now)
    book.set_cells(tab, [(row, col, new)])
for tab, who, header, old, new in PART:
    row, col, now = cell(tab, who, header)
    assert now.count(old) == 1 or new in now, (tab, who, now)
    book.set_cells(tab, [(row, col, now if new in now else now.replace(old, new))])
for tab, people in GENDER.items():
    for who, value in people.items():
        row, col, now = cell(tab, who, "Gender")
        assert now in ("", value), (who, now)
        book.set_cells(tab, [(row, col, value)])
book.save()
print("done")

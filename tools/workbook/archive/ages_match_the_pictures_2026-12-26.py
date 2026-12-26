"""Three people whose words made them much older than their picture (Cameron, 2026-12-26: match the written age to the image).
Drafts for Cameron. Matched by ID and header; refuses when the old text is not what it expects."""
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB  # noqa: E402

CHANGES = [
    ("Visitors", "VI32", "Role", "Party Elder", "Youth Wing Officer"),
    ("Visitor Questions", "VQ71", "Question text", "I've seen a dozen leaders come and go. What lasts?",
     "The older members have seen a dozen leaders come and go. What lasts?"),
    ("Visitor Questions", "VQ71", "Reaction - Right", "Pats your hand.", "Nods slowly."),
    ("Visitor Questions", "VQ757", "Response B", "The young interviewing the old. Lovely.",
     "The young interviewing the old. I would like to be in that room."),
    ("Visitor Questions", "VQ758", "Reaction A", "Pats your hand, smiling.", "Smiles."),
    ("Staff", "SF20", "Biography",
     "Haruka managed three mayoral campaigns in Otaru and won all three; the Kōenkai treasurer calls her before every fundraiser.",
     "Haruka went straight from school into a mayoral campaign in Otaru and helped win it; the Kōenkai treasurer calls her before every fundraiser."),
    ("Staff", "SF21", "Biography",
     "Ari ran her family’s Obihiro bakery for a decade and recruited forty shop owners into the Small Business Association.",
     "Ari grew up behind the counter of her family’s Obihiro bakery and recruited forty shop owners into the Small Business Association."),
]

book = WB("design/Game_Workbook.xlsx")
for tab, who, header, old, new in CHANGES:
    rows = book.rows(tab)
    col = next(c for c, text in rows[1].items() if text.strip() == header)
    row = next(r for r, cells in rows.items() if r > 1 and cells.get("A") == who)
    now = rows[row].get(col)
    assert now in (old, new), (tab, who, header, now)
    book.set_cells(tab, [(row, col, new)])
    print(tab, who, header, "ok")
book.save()

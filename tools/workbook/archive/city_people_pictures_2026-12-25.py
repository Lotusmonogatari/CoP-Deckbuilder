"""Four city people follow the pictures Cameron uploaded (his popup answers, 2026-12-25): Lin Yuxuan is a woman; Singapore's liaison is a man,
Yū Teo; the gallery regular is Nobuo Tadokoro; the tea person is Mitsuo Iwasa, Tea Delivery Driver. Run once from the repository root."""
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB  # noqa: E402

book = WB("design/Game_Workbook.xlsx")


def put(sheet, key, cells):
    book.set_cells(sheet, [(book.find_row(sheet, key), col, value) for col, value in cells.items()])


put("Opponents", "OP164", {"D": "F"})
put("Visitors", "VI203", {"J": "F"})
put("Area Characters", "VEN14", {"J": "F"})
put("Opponents", "OP165", {"B": "Yū Teo", "D": "M"})
TEO = {"B": "Yū Teo", "C": "ユウ・テオ", "D": "Yū Teo", "J": "M"}
put("Visitors", "VI204", TEO)
put("Area Characters", "VEN15", TEO)
put("Area Characters", "VEN16", {"B": "Nobuo Tadokoro", "C": "田所信夫", "D": "Tadokoro Nobuo", "J": "M",
    "G": "Name and picture: Cameron, 2026-12-25. Look: seventies, stern, sunglasses, a flowered shirt"})
put("Area Characters", "VEN20", {"B": "Mitsuo Iwasa", "C": "岩佐光夫", "D": "Iwasa Mitsuo", "E": "Tea Delivery Driver", "J": "M",
    "G": "Name and picture: Cameron, 2026-12-25. Look: a young man in a cap, carrying cases of bottled tea"})
CHANGES = [("Adeline writes down own calendar.", "Yū writes the date down in his own calendar."), ("She asks, pleasantly,", "He asks, pleasantly,"),
           ("but she moves the list", "but he moves the list"), ("Adeline adds you to her list", "Yū adds you to his list"),
           ("After some thought she writes", "After some thought he writes"), ("It is, she admits,", "It is, he admits,"),
           ("Adeline Teo", "Yū Teo"), ("Adeline", "Yū")]
for sheet in ("Events", "Event Choices"):
    edits = []
    for r, row in book.rows(sheet).items():
        for col, text in row.items():
            if "Adeline" in str(text):
                new = str(text)
                for old, better in CHANGES:
                    new = new.replace(old, better)
                edits.append((r, col, new))
    book.set_cells(sheet, edits)
    print(sheet, len(edits))
book.save()

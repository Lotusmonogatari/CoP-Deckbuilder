"""Cameron's popup answers on the 2026-12-25 import: "craftspeople" and not "makers" (a named trade, such as a jam maker, keeps its name), and
the European Standards Act exempts workshops with fewer than five employees. Run once from the repository root."""
import re
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB  # noqa: E402

book = WB("design/Game_Workbook.xlsx")
CHANGES = [
    # the act's exemption
    ("exempts workshops below a set size", "exempts workshops with fewer than five employees"),
    ("exempt workshops below a set size", "exempt workshops with fewer than five employees"),
    ("Will a shop avoid hiring a sixth worker because of this?", "Will a shop avoid hiring a fifth worker because of this?"),
    # craftspeople
    ("Introduce the jam maker to a maker who exports.", "Introduce the jam maker to a craftsperson who exports."),
    ("Give small makers help before any deadline", "Give craftspeople help before any deadline"),
    ("Send a helper to every small maker", "Send a helper to every small workshop"),
    ("Small makers, consumer groups and offices", "Craftspeople, consumer groups and offices"),
    ("Small makers who sell at home, and offices", "Craftspeople who sell at home, and offices"),
    ("Exporters to Europe, craft makers and", "Exporters to Europe, craftspeople and"),
    ("Makers who sell in both places would", "Craftspeople who sell in both places would"),
    ("give its makers one set of rules", "give its craftspeople one set of rules"),
    ("consumer groups, small makers and members", "consumer groups, craftspeople and members"),
    ("Small makers and members who want Yezo", "Craftspeople and members who want Yezo"),
    ("Makers who export may follow", "Craftspeople who export may follow"),
    ("A maker who sells in two countries", "A craftsperson who sells in two countries"),
    ("Let us invite the smallest makers to write", "Let us invite the smallest workshops to write"),
    ("If the cost to small makers is modest", "If the cost to craftspeople is modest"),
    ("Could a small maker say no", "Could a craftsperson say no"),
    ("real help for the small makers in our towns", "real help for the craftspeople in our towns"),
    ("Offer to sit with the small makers yourself", "Offer to sit with the craftspeople yourself"),
    ("We might give every small maker a season's", "We might give every craftsperson a season's"),
    ("Four of our makers in five never", "Four of our craftspeople in five never"),
    ("Could we send a helper to every maker with fewer", "Could we send a helper to every workshop with fewer"),
    ("You will send our makers to Rome", "You will send our craftspeople to Rome"),
    ("may the smallest maker in the hall", "may the smallest workshop in the hall"),
    ("One maker in five exports. The plan leaves that maker alone.", "One craftsperson in five exports. The plan leaves that one alone."),
    ("You've chosen the maker who shouts", "You've chosen the craftsperson who shouts"),
    ("I would give a small maker two years", "I would give a craftsperson two years"),
    ("A maker in Eniwa filled", "A craftsperson in Eniwa filled"),
    ("We could ask the smallest makers to sit", "We could ask the smallest workshops to sit"),
    ("Let us pair each small maker with", "Let us pair each craftsperson with"),
    ("the maker or the stamp?", "the craftsperson or the stamp?"),
    ("The small makers worry me too", "The craftspeople worry me too"),
    ("A small maker reads this bill", "A craftsperson reads this bill"),
    ("The small makers are not afraid", "The craftspeople are not afraid"),
    ("a committee of small makers", "a committee of craftspeople"),
    ("How many small makers sell", "How many craftspeople sell"),
    ("to help the small makers retool", "to help the craftspeople retool"),
    ("You love the small maker in", "You love the craftsperson in"),
    ("I hear the small makers are delighted", "I hear the craftspeople are delighted"),
    ("The help for small makers can", "The help for craftspeople can"),
    ("I'd ask small makers which", "I'd ask craftspeople which"),
    ("Our makers worked for years", "Our craftspeople worked for years"),
    ("Shall we ask three small makers to", "Shall we ask three craftspeople to"),
    ("Let us send each small maker a helper", "Let us send each craftsperson a helper"),
    ("How many of our makers sell only", "How many of our craftspeople sell only"),
    ("Shall we time three makers with", "Shall we time three craftspeople with"),
    ("Let a small maker walk", "Let a craftsperson walk"),
    ("Why not let our makers write", "Why not let our craftspeople write"),
    ("Four makers in five gain time. The fifth", "Four craftspeople in five gain time. The fifth"),
    ("Choose the careful maker.", "Choose the careful craftsperson."),
    ("Let our makers walk into", "Let our craftspeople walk into"),
    ("What happens to a maker who sells both", "What happens to a craftsperson who sells both"),
    ("How would you help the maker who sells", "How would you help the craftsperson who sells"),
    ("Small makers who must retool", "Craftspeople who must retool"),
    ("Yezo's makers follow European", "Yezo's craftspeople follow European"),
    ("and Yezo's makers would lose", "and Yezo's craftspeople would lose"),
    ("Small makers who sell only at home", "Craftspeople who sell only at home"),
    ("Our makers sign their work", "Our craftspeople sign their work"),
    ("You're one maker in five.", "You're one craftsperson in five."),
]
used = set()
for sheet in ("Topics", "Levels", "Level Intro Cues", "Level Intro Thoughts", "Floor Vote Bills", "Library Documents", "Event Choices", "Event Options",
              "Opponent Cues", "Player Cues", "Stage Questions", "Visitor Questions", "Transition Dialogue"):
    edits = []
    for r, row in book.rows(sheet).items():
        for col, text in row.items():
            new = str(text)
            for old, better in CHANGES:
                if old in new:
                    new = new.replace(old, better)
                    used.add(old)
            if new != str(text):
                edits.append((r, col, new))
    if edits:
        book.set_cells(sheet, edits)
        print(sheet, len(edits))
# Six folder scenes took numbers that the content team holds for China and Singapore: DS114 to DS119 become DS170 to DS175.
edits = []
for r, row in book.rows("Decision Scenes").items():
    for col, text in row.items():
        new = re.sub(r"\bDS11([4-9])\b", lambda m: "DS%d" % (166 + int(m[1])), str(text))
        if new != str(text):
            edits.append((r, col, new))
if edits:
    book.set_cells("Decision Scenes", edits)
    print("Decision Scenes", len(edits))
print("not found:", [old for old, _ in CHANGES if old not in used])
book.save()

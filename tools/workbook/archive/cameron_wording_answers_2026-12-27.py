"""Cameron's answers of 2026-12-27 on the drafts: short names of moods for the cities' looks, an earned look is a surprise (nothing tells of it
before), and his own two cases for LV272 and LV273, with the lines that disagreed with them. Run once."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "workbook"))
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))


def put(tab, key, **cells):
    row = book.find_row(tab, key)
    book.set_cells(tab, [(row, column, value) for column, value in cells.items()])


for package, mood in [("CP10", "Neon and rain."), ("CP11", "Green ink and fine lines."), ("CP12", "Woven cloth and sunset."), ("CP13", "Stone and vines."),
        ("CP14", "Red walls and gold."), ("CP15", "Pastels and tiles.")]:
    put("Cosmetic Packages", package, D=mood)
put("Text", "office.trigger.city_look.entered", C="{name}'s look is yours to use. Activate it in the Market's Office Styles menu.")
put("Text", "bars.look_owned", C="{name}'s look is yours to use. Activate it in the Market's Office Styles menu.", D="name")
put("Text", "shop.styles_city_blurb", C="Looks from abroad. While you visit a city, its own look always takes over.", D="")
for key in ["shop.style_city_locked", "bars.look_waits"]:   # Claude's rows of the same day: they told of a surprise
    book.delete_row("Text", book.find_row("Text", key))

put("Topics", "TP113",
    F="Boats flying no flag and hiding their ship's name cut about three hundred fishing nets a season. Each loss is food off our table and money stolen from our fishing families. A nightly patrol can stop these bandits in the act.",
    G="Nightly patrols for black ships on the dark seas are too costly. Surely, there is another solution. Furthermore, we know which giant will beat their chest and cry injustice if we apprehend these ships without due diligence.")
put("Topics", "TP114",
    C="Yezo's currency reserves are held primarily in US dollars. Whether at least half of them should be held in yen, the money that wages and prices here are counted in, or whether they should stay in dollars.",
    F="Wages, rents, and farm loans are often taken out in yen. Yet, a reserve held primarily in dollars chains Yezo to decisions made in Washington.",
    G="Digital services, fuel, and grain from abroad are paid for in dollars. A reserve that is already in dollars is ready for our citizens on the day it is needed should the yen drop.")
put("Levels", "LV273", BK="Yezo's reserves are mostly in dollars. A proposal would put at least half in yen. Farms and shops like it; lenders do not. Pick a side, then take it to the hearing.")
put("Opponent Cues", "OC18414", E="Harbors report about three hundred cut nets a season. What does a letter to Beijing do for the next one?",
    H="We could accuse a very large neighbor over the wrong boat. Why would you start with a boarding party?",
    I="Start with the nets. Three hundred a season is a figure every harbor will vouch for.")
put("Opponent Cues", "OC18423", E="About three hundred nets are cut each season. How many of those losses has a letter recovered?",
    H="Three hundred nets have a price. Is it larger or smaller than a season of ships at sea?",
    I="Ask them what three hundred nets cost the families who lost them.")
put("Opponent Cues", "OC18432", E="Remind them that a claim made with proof is harder to answer with outrage. Proof takes patience, not a chase.")
put("Opponent Cues", "OC18443", E="Ask how the three hundred were counted. It is a fair question about a fair figure.")
put("Player Cues", "PL17325", E="About three hundred nets a season. How would you grade the method we have now?")
put("Player Cues", "PL17334", G="Whose boat is it, and who sent it out? Why is due diligence not where we begin?")
put("Player Cues", "PL17344", G="Collect the proof first. A case with a photograph is hard to shout down.")
trip = [(row, cells) for row, cells in book.rows("Event Choices").items() if str(cells.get("A")) in ("EV224", "EV228")]
for row, cells in trip:
    for column in ("C", "D"):
        text = str(cells.get(column) or "")
        new = text.replace("thirty torn nets", "three hundred torn nets").replace("The number thirty is", "The number three hundred is")
        if new != text:
            book.set_cells("Event Choices", [(row, column, new)])
book.save()

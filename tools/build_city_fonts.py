#!/usr/bin/env python3
"""Cuts the fonts of the city looks down to what the game shows, and gives them their long vowels (2026-12-25, Cameron).

A city's look brings its own title and text fonts. Two things are done to each before it ships:
  - The Zen fonts have no ā ē ī ō ū (Yū, Hokkaidō), so each is built here from the font's OWN letter and its OWN macron: the
    letters match their sentence, instead of being borrowed from another font. Capitals and small letters each get the bar at
    the right height and width.
  - Only the characters the game can show are kept (Latin, punctuation, 円 and the signs; Zen Maru Gothic, the neon-sign face,
    also keeps the characters of the cities' Japanese and Chinese place names).
Whatever a font still lacks falls back to the game's existing fonts (UiStyleTheme.face).

All are under the SIL Open Font License (assets/fonts/city/OFL-*.txt), which allows commercial use. Two of them reserve their names
(Playfair Display, Righteous): a changed copy may not carry the name, so theirs are cut under names of our own (RENAMED).
The full fonts live in tools/fonts/city/ (not shipped); one that is not there is fetched from Google Fonts' own repository. The two
largest are not kept in Git (.gitignore).

    python3 tools/build_city_fonts.py
"""
import json
import urllib.request
from pathlib import Path

from fontTools import subset
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = Path(__file__).resolve().parent.parent
FULL = ROOT / "tools/fonts/city"
OUT = ROOT / "assets/fonts/city"

LATIN = "".join(chr(c) for c in list(range(0x20, 0x7F)) + list(range(0xA0, 0x180))) + "–—‘’“”„•…‹›−×÷←↑→↓≈≤≥★☆○●△▲▼円"
LONG_VOWELS = {"ā": "a", "ē": "e", "ī": "ı", "ō": "o", "ū": "u", "Ā": "A", "Ē": "E", "Ī": "I", "Ō": "O", "Ū": "U"}

# How far above the letter the bar sits, and how wide it is beside the letter (shares of the em and of the letter).
GAP_SMALL, GAP_CAPITAL = 0.095, 0.080
BAR_SHARE_SMALL, BAR_SHARE_CAPITAL = 0.66, 0.56


def bounds(glyphs, name):
    pen = BoundsPen(glyphs)
    glyphs[name].draw(pen)
    return pen.bounds


def add_long_vowels(font: TTFont) -> list:
    """Draws each missing long vowel from the font's own letter and macron. Returns the letters added."""
    cmap = font.getBestCmap()
    glyphs = font.getGlyphSet()
    em = font["head"].unitsPerEm
    bar = cmap[0xAF]
    bx0, by0, bx1, _ = bounds(glyphs, bar)
    order, added = font.getGlyphOrder(), []
    for letter, base_letter in LONG_VOWELS.items():
        if ord(letter) in cmap:
            continue
        base = cmap[ord(base_letter)]
        x0, _, x1, top = bounds(glyphs, base)
        small = letter.islower()
        # The bar keeps its own thickness; only its length follows the letter, never past the letter's sides by much.
        wanted = max((x1 - x0) * (BAR_SHARE_SMALL if small else BAR_SHARE_CAPITAL), (bx1 - bx0) * 0.95)
        stretch = wanted / (bx1 - bx0)
        middle = (x0 + x1) / 2
        lift = top + em * (GAP_SMALL if small else GAP_CAPITAL) - by0
        pen = TTGlyphPen(None)
        glyphs[base].draw(pen)
        glyphs[bar].draw(TransformPen(pen, (stretch, 0, 0, 1, middle - stretch * (bx0 + bx1) / 2, lift)))
        name = "longvowel_%04X" % ord(letter)
        advance, side = font["hmtx"][base]
        # A bar wider than a thin letter (ī) needs a little more room.
        font["glyf"][name] = pen.glyph()
        font["glyf"][name].recalcBounds(font["glyf"])
        font["hmtx"][name] = (max(advance, int(wanted) + int(em * 0.02)), side)
        order.append(name) if name not in order else None
        for table in font["cmap"].tables:
            if table.isUnicode():
                table.cmap[ord(letter)] = name
        added.append(letter)
    font.setGlyphOrder(order)
    if "vmtx" in font:
        del font["vmtx"], font["vhea"]   # the game writes sideways only through its own labels
    return added


SOURCE = "https://raw.githubusercontent.com/google/fonts/main/ofl/"
# What is cut: the shipped name, the full font it comes from, where that is fetched from, its weight, whether it draws signs too, and
# the family name it ships under when its own is reserved.
CUTS = [
    ("ZenKakuGothicNew-Medium", "ZenKakuGothicNew-Medium", "zenkakugothicnew/ZenKakuGothicNew-Medium.ttf", None, False, None),
    ("ZenKakuGothicNew-Bold", "ZenKakuGothicNew-Bold", "zenkakugothicnew/ZenKakuGothicNew-Bold.ttf", None, False, None),
    ("ZenMaruGothic-Bold", "ZenMaruGothic-Bold", "zenmarugothic/ZenMaruGothic-Bold.ttf", None, True, None),
    ("TiltNeon", "TiltNeon", "tiltneon/TiltNeon%5BXROT,YROT%5D.ttf", None, False, None),
    ("ShipporiMinchoB1-Medium", "ShipporiMinchoB1-Medium", "shipporiminchob1/ShipporiMinchoB1-Medium.ttf", None, False, None),
    ("ShipporiMinchoB1-Bold", "ShipporiMinchoB1-Bold", "shipporiminchob1/ShipporiMinchoB1-Bold.ttf", None, False, None),
    ("Cinzel-Bold", "Cinzel", "cinzel/Cinzel%5Bwght%5D.ttf", {"wght": 700}, False, None),
    ("CityEngraved-Black", "PlayfairDisplaySC-Black", "playfairdisplaysc/PlayfairDisplaySC-Black.ttf", None, False, "City Engraved"),
    ("Bungee", "Bungee", "bungee/Bungee-Regular.ttf", None, False, None),
    ("NotoSerifSC-Black", "NotoSerifSC", "notoserifsc/NotoSerifSC%5Bwght%5D.ttf", {"wght": 900}, True, None),
    ("NotoSerifSC-Bold", "NotoSerifSC", "notoserifsc/NotoSerifSC%5Bwght%5D.ttf", {"wght": 700}, False, None),
    ("CityShophouse", "Righteous", "righteous/Righteous-Regular.ttf", None, False, "City Shophouse"),
]


def full_font(name: str, address: str) -> TTFont:
    path = FULL / (name + ".full.ttf")
    if not path.exists():
        print("fetching", name)
        path.write_bytes(urllib.request.urlopen(SOURCE + address, timeout=120).read())
    return TTFont(path)


def rename(font: TTFont, family: str) -> None:
    """Takes a reserved name off a changed font (the licence asks for it); the copyright line and the licence stay."""
    file_name = family.replace(" ", "")
    for record in list(font["name"].names):
        if record.nameID in (1, 4, 16):
            record.string = family
        elif record.nameID in (3, 6):
            record.string = file_name
        elif record.nameID in (7, 17, 18, 21, 22):
            font["name"].names.remove(record)


def sign_characters() -> str:
    """The Japanese and Chinese on the cities' signs: every place and city name abroad."""
    out = set()
    regions = json.loads((ROOT / "data/regions.json").read_text(encoding="utf-8"))
    zones = {row["zone"] for row in regions}
    for venue in json.loads((ROOT / "data/venues.json").read_text(encoding="utf-8")):
        if venue.get("zone") in zones:
            out.update(venue.get("name_jp") or "")
    for row in json.loads((ROOT / "data/ui_styles.json").read_text(encoding="utf-8")):
        if str(row.get("style", "")).startswith("city_") and row.get("token") == "sign" and row.get("group") == "art":
            out.update(row.get("value") or "")
    return "".join(sorted(out))


# A font of small capitals whose joined "fi" is still a small letter ("BRIEfiNG HALL"): it is cut without its joined letters.
NO_JOINED_LETTERS = ["CityEngraved-Black"]


def cut(font: TTFont, text: str, out: Path) -> None:
    options = subset.Options()
    options.layout_features = ["kern", "liga", "mark", "mkmk", "ccmp", "palt"]
    if out.stem in NO_JOINED_LETTERS:
        options.layout_features.remove("liga")
    options.hinting = False
    options.notdef_outline = True
    options.name_IDs = [0, 1, 2, 3, 4, 5, 6, 13, 14]
    cutter = subset.Subsetter(options)
    cutter.populate(text=text)
    cutter.subset(font)
    out.parent.mkdir(parents=True, exist_ok=True)
    font.save(out)


def main() -> None:
    signs = sign_characters()
    for out_name, full_name, address, weight, has_signs, family in CUTS:
        font = full_font(full_name, address)
        text = LATIN + (signs if has_signs else "")
        if "fvar" in font:
            # Only the letters that ship are worth instancing: a whole Chinese font takes minutes.
            smaller = subset.Subsetter(subset.Options(layout_features=["*"], notdef_outline=True))
            smaller.populate(text=text)
            smaller.subset(font)
            font = instancer.instantiateVariableFont(font, {axis.axisTag: (weight or {}).get(axis.axisTag, axis.defaultValue) for axis in font["fvar"].axes})
        added = add_long_vowels(font)
        if family:
            rename(font, family)
        out = OUT / (out_name + ".ttf")
        cut(font, text, out)
        print("%-28s %4d KB   long vowels drawn: %s" % (out.name, out.stat().st_size // 1024, "".join(added) or "already had them"))


if __name__ == "__main__":
    main()

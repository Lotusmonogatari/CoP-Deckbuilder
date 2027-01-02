#!/usr/bin/env python3
"""Trims character pictures to the figure, and keeps people who crouch, kneel, or sit at the size they are when they stand.

    python3 tools/fit_figures.py                          list pictures with a blank strip under the feet
    python3 tools/fit_figures.py OP99_neutral.png         trim this one
    python3 tools/fit_figures.py OP99_defeated.png=0.62   trim it and give the pose 62% of a standing person's height

The game fits every picture to one height, so a crouching figure that fills its file is drawn as tall as somebody standing. Empty space above
it puts that right. Shares used on 2027-01-02: kneeling 0.58 to 0.70, squatting 0.55 to 0.64, bent over 0.80 to 0.88, in a wheelchair 0.76.
Nothing in the figure is changed. Run tools/clean_images.py afterwards (a saved picture loses its Creator note), then open the project once.
"""
import glob
import os
import sys

from PIL import Image, ImageFilter

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "characters")
SEEN = 24      # fainter than this is the dust an upload carries out to its edges
MARGIN = 3
BORDER = 0.03  # a strip under the feet over this share of the height is listed (space above may be meant)


def figure_box(picture):
    """Where the figure is, a few pixels of room included. Single specks do not count."""
    seen = picture.getchannel("A").point(lambda value: 255 if value > SEEN else 0).filter(ImageFilter.MedianFilter(3))
    left, top, right, bottom = seen.getbbox()
    return (max(0, left - MARGIN), max(0, top - MARGIN), min(picture.width, right + MARGIN), min(picture.height, bottom + MARGIN))


def fit(path, share=1.0):
    picture = Image.open(path).convert("RGBA")
    figure = picture.crop(figure_box(picture))
    tall = max(figure.height, round(figure.height / share))
    fitted = Image.new("RGBA", (figure.width, tall), (0, 0, 0, 0))
    fitted.paste(figure, (0, tall - figure.height))
    fitted.save(path, "PNG", optimize=True)
    print(f"{os.path.basename(path)}: {picture.size} -> {fitted.size}")


def main():
    files = sorted(glob.glob(os.path.join(ROOT, "**", "*.png"), recursive=True))
    if len(sys.argv) == 1:
        for path in files:
            picture = Image.open(path).convert("RGBA")
            below = 1 - figure_box(picture)[3] / picture.height
            if below > BORDER:
                print(f"{os.path.relpath(path, ROOT)}: {below:.0%} empty below")
        return
    for ask in sys.argv[1:]:
        name, _, share = ask.partition("=")
        found = [path for path in files if os.path.basename(path) == name]
        if not found:
            sys.exit(f"no character picture is called {name}")
        if share and not 0.3 <= float(share) <= 1.0:
            sys.exit(f"{ask}: the share is a number from 0.3 to 1")
        for path in found:
            fit(path, float(share or 1))


if __name__ == "__main__":
    main()

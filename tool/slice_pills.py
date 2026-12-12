"""Cuts the 14 pill pictures out of docs/design/pills/pill_sheet.jpg.

The sheet is a 4 x 4 grid (last row: 2 pills) of generic, AI-generated pills
on a flat grey background, one pill per cell, in the order of NAMES below.
Each pill is cut out (background and its shadow removed), centred on a
transparent 384 x 384 square and saved to app/assets/pills/<name>.png. The
app adds one soft shadow of its own so every picture matches.

Run from the repository root:  python tool/slice_pills.py
Needs Pillow, NumPy, SciPy and OpenCV (opencv-python).
"""

from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
SHEET = ROOT / "docs/design/pills/pill_sheet.jpg"
OUT = ROOT / "app/assets/pills"

# Reading order on the sheet. Must match PillLook in health_models.dart.
NAMES = [
    "white_long", "white_round", "white_oval", "white_hexagon",
    "yellow_round", "yellow_oval", "pink_round", "red_round",
    "orange_round", "blue_long", "green_long", "purple_oval",
    "brown_round", "red_yellow_capsule",
]

SIZE = 384  # sharp up to a 128 dp tile on a 3x screen
FILL = 0.86  # the pill's longer side, as a share of the square


def cut(cell: Image.Image) -> Image.Image:
    rgb = np.asarray(cell.convert("RGB")).astype(np.int16)
    chroma = rgb.max(axis=2) - rgb.min(axis=2)
    light = rgb.mean(axis=2)
    # The grey background and the pill's shadow: no colour, not bright.
    grey = (chroma < 22) & (light < 147)
    labels, _ = ndimage.label(grey)
    edge = np.unique(np.concatenate(
        [labels[0], labels[-1], labels[:, 0], labels[:, -1]]))
    background = np.isin(labels, edge[edge > 0])
    pill = ndimage.binary_fill_holes(~background)
    # Keep the largest piece only (drops specks of noise).
    pieces, count = ndimage.label(pill)
    if count > 1:
        sizes = ndimage.sum(pill, pieces, range(1, count + 1))
        pill = pieces == (int(np.argmax(sizes)) + 1)
    # A shaded side of a white pill is the same grey as the background, so
    # parts of it are lost above. Every pill here is convex, so its outline
    # is the convex hull of what was found.
    points = cv2.findNonZero(pill.astype(np.uint8))
    hull = np.zeros(pill.shape, np.uint8)
    cv2.fillPoly(hull, [cv2.convexHull(points)], 1)
    pill = ndimage.binary_erosion(hull.astype(bool), iterations=1)
    alpha = ndimage.gaussian_filter(pill.astype(float), 0.8)
    alpha = (np.clip(alpha * 1.15, 0, 1) * 255).astype(np.uint8)

    rgba = np.dstack([rgb.astype(np.uint8), alpha])
    ys, xs = np.nonzero(alpha > 8)
    crop = Image.fromarray(rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1])
    scale = SIZE * FILL / max(crop.size)
    crop = crop.resize(
        (round(crop.width * scale), round(crop.height * scale)),
        Image.LANCZOS)
    square = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    square.alpha_composite(
        crop, ((SIZE - crop.width) // 2, (SIZE - crop.height) // 2))
    return square


def main() -> None:
    sheet = Image.open(SHEET)
    cw, ch = sheet.width // 4, sheet.height // 4
    OUT.mkdir(parents=True, exist_ok=True)
    for i, name in enumerate(NAMES):
        col, row = i % 4, i // 4
        cell = sheet.crop((col * cw, row * ch, (col + 1) * cw, (row + 1) * ch))
        cut(cell).save(OUT / f"{name}.png", optimize=True)
        print(f"{name}.png")


if __name__ == "__main__":
    main()

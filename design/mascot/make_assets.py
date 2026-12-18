"""Turn Kuro's generated poses into the app's transparent WebP files.

Run from the repository root:  python design/mascot/make_assets.py
Needs Python 3 with Pillow, NumPy and SciPy.

Reads   design/mascot/raw/<pose>.png      (2048 x 2048, white background)
Writes  design/mascot/cutout/<pose>.png   (transparent, full size; not committed)
        app/assets/mascot/[2.0x/|3.0x/]<pose>.webp   (128 / 256 / 384 px)
"""

import os

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

RAW = 'design/mascot/raw/'
CUT = 'design/mascot/cutout/'
OUT = 'app/assets/mascot/'

# White areas enclosed by the cat that are background (between a paw or the
# tail and the body), as (row, column) points in the 2048px image. Every other
# enclosed white area is part of the drawing (eye whites, book pages).
HOLES = {
    'idle': [(1816, 558)],
    'listening': [(1067, 574)],
    'happy': [(1328, 1565)],
    'teaching': [(1653, 557)],
}
BODY = ['idle', 'wave', 'listening', 'thinking', 'happy', 'encourage', 'teaching']
POSES = ['base', *BODY, 'avatar']
SIZES = [('', 128), ('2.0x/', 256), ('3.0x/', 384)]


def cut_out(name):
    a = np.asarray(Image.open(RAW + name + '.png').convert('RGB')).astype(float)
    light = a.mean(2)
    chroma = a.max(2) - a.min(2)
    white = (light >= 242) & (chroma < 10)
    labels, count = ndi.label(white)
    edges = np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]])
    background = set(np.unique(edges)) - {0}
    centres = ndi.center_of_mass(white, labels, range(1, count + 1))
    for r, c in HOLES.get(name, []):
        nearest = min(range(count),
                      key=lambda i: (centres[i][0] - r) ** 2 + (centres[i][1] - c) ** 2)
        background.add(nearest + 1)
    bg = np.isin(labels, list(background))

    # Smooth edges: in a 3px band, work out how much of each pixel is the
    # nearest solid colour and how much is white paper.
    band = ndi.binary_dilation(bg, iterations=3) & ~bg
    core = ~bg & ~band
    _, idx = ndi.distance_transform_edt(~core, return_indices=True)
    solid = a[idx[0], idx[1]]
    d = 255 - solid
    num = ((255 - a) * d).sum(2)
    den = (d * d).sum(2)
    edge_alpha = np.where(den > 300, np.clip(num / np.maximum(den, 1), 0, 1), 1.0)
    alpha = np.where(bg, 0.0, np.where(band, edge_alpha, 1.0))
    rgb = np.where(band[..., None], solid, a)
    rgba = np.dstack([rgb, alpha * 255]).round().clip(0, 255).astype(np.uint8)
    image = Image.fromarray(rgba)
    image.save(CUT + name + '.png', optimize=True)
    return image


def main():
    os.makedirs(CUT, exist_ok=True)
    for folder, _ in SIZES:
        os.makedirs(OUT + folder, exist_ok=True)
    images = {name: cut_out(name) for name in POSES}

    # One shared square crop for every full-body pose, so changing pose in
    # the app never makes Kuro jump or change size.
    boxes = [images[n].getchannel('A').point(lambda v: 255 if v > 8 else 0).getbbox()
             for n in BODY]
    left, top = min(b[0] for b in boxes), min(b[1] for b in boxes)
    right, bottom = max(b[2] for b in boxes), max(b[3] for b in boxes)
    side = max(right - left, bottom - top) + 40
    cx, cy = (left + right) // 2, (top + bottom) // 2
    box = (cx - side // 2, cy - side // 2, cx + side // 2, cy + side // 2)

    for name in [*BODY, 'avatar']:
        source = images[name] if name == 'avatar' else images[name].crop(box)
        for folder, px in SIZES:
            source.resize((px, px), Image.LANCZOS).save(
                OUT + folder + name + '.webp', 'WEBP', quality=88, method=6)
        print('made', name)


if __name__ == '__main__':
    main()

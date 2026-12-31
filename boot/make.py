#!/usr/bin/env python3
"""Draws the pictures of the boot screen (needs Pillow). Usage: make.py [bg text accent], colours like 161618 f2f2f2 a978ff"""
import pathlib, re, sys
from PIL import Image, ImageDraw
out = pathlib.Path(__file__).parent; X = 8   # drawn 8 times larger, then shrunk
rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
BG, INK, ACC = map(rgb, sys.argv[1:4] if len(sys.argv) > 3 else ("161618", "f2f2f2", "a978ff"))
mix = lambda a, b, t: tuple(round(x + (y - x) * t) for x, y in zip(a, b))
grey = lambda k: mix(BG, INK, k)
P, ROWS = 14, 110


def dots(w, h, spots, ground=None):
    im = Image.new("RGBA", (w * X, h * X), (*(ground or BG), 255 if ground else 0)); d = ImageDraw.Draw(im)
    for x, y, r, c in spots: d.ellipse([(x - r) * X, (y - r) * X, (x + r) * X, (y + r) * X], fill=(*c, 255))
    return im.resize((w, h), Image.LANCZOS)


# The same sizes and greys as wall.frag. One column of each hill, its lit dot on top.
dots(P * 32, P * 32, [(P * (x + .5), P * (y + .5), 1.1, grey(.10)) for x in range(32) for y in range(32)], BG).save(out / "grid.png")
dots(P, P * ROWS, [(P / 2, P * (y + .5), 4.2 if y == 0 else max(1.1, 4 - y * .16), ACC if y == 0 else grey(.148)) for y in range(ROWS)], BG).save(out / "front.png")
dots(P, P * ROWS, [(P / 2, P * (y + .5), 2.6 if y == 0 else max(1.1, 2.4 - y * .13), grey(.39) if y == 0 else grey(.115)) for y in range(ROWS)], BG).save(out / "back.png")
dots(14, 14, [(7, 7, 4.5, INK)]).save(out / "bullet.png")
# The name in the clock's dot letters, once unlit and once lit
font = {k: [int(n) for n in v.split(",")] for k, v in re.findall(r'"([A-Z])":\[([\d,]+)\]', (out.parent / "quickshell/tay/DotText.qml").read_text())}
q = 9
for i, c in enumerate("SCREENTONE"):
    cols = font[c]
    for name, col in (("off", grey(.13)), ("on", INK)):
        dots((len(cols) + 1) * q, 7 * q, [(q * (x + .5), q * (y + .5), q * .38, col) for x, b in enumerate(cols) for y in range(7) if b >> y & 1]).save(out / f"{name}{i}.png")

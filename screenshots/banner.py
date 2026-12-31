#!/usr/bin/env python3
# Draws the readme's header and section banners, dark and light: python3 screenshots/banner.py
import math, pathlib
P, W, H = 12, 100, 30
L = dict(A=[126,17,17,17,126], C=[62,65,65,65,34], D=[127,65,65,34,28], E=[127,73,73,73,65], F=[127,9,9,9,1], H=[127,8,8,8,127], I=[65,127,65], K=[127,8,20,34,65],
         L=[127,64,64,64,64], M=[127,2,12,2,127], N=[127,4,8,16,127], O=[62,65,65,65,62], R=[127,9,25,41,70], S=[70,73,73,73,49], T=[1,1,127,1,1], W=[63,64,56,64,63], Y=[7,8,112,8,7])
L[" "] = [0, 0]
cols = [b for l in "SCREENTONE" for b in L[l] + [0]][:-1]
name = {(x + (W - len(cols)) // 2, y + 4) for x, b in enumerate(cols) for y in range(7) if b >> y & 1}
MODES = (("dark", "#161618", "#f2f2f2", "#a978ff", "#6c6c6e", "#37373a", "#2c2c2e"), ("light", "#f3f2f5", "#1b1b1f", "#8b46ff", "#9f9ea1", "#d3d2d5", "#dddce0"))
dot = lambda x, y, r: f"M{x * P + P / 2 - r:.1f} {y * P + P / 2:.1f}a{r:.1f} {r:.1f} 0 1 0 {2 * r:.1f} 0a{r:.1f} {r:.1f} 0 1 0 {-2 * r:.1f} 0"
for mode, bg, ink, accent, far, near, grid in MODES:
    dots = {k: [] for k in "grid back near far edge".split()}
    for x in range(W):
        u = x / W
        a = round(H * (0.76 + 0.12 * math.sin(u * 5.1 + 0.6) + 0.06 * math.sin(u * 11.3 + 2.1)))
        b = round(H * (0.66 + 0.09 * math.sin(u * 3.7 + 3.4) + 0.05 * math.sin(u * 9.1)))
        for y in range(H):
            if (x, y) in name: continue
            if y == a: dots["edge"].append(dot(x, y, 3.7))
            elif y > a: dots["near"].append(dot(x, y, max(1, 3.5 - (y - a) * 0.2)))
            elif y == b: dots["far"].append(dot(x, y, 2.3))
            elif y > b: dots["back"].append(dot(x, y, max(1, 2 - (y - b) * 0.12)))
            else: dots["grid"].append(dot(x, y, 0.9))
    fill = dict(grid=grid, back=grid, near=near, far=far, edge=accent)
    letters = "".join(f'<path style="animation-delay:{(x - 20) * 18}ms" d="{"".join(dot(x, y, 4.7) for y in range(H) if (x, y) in name)}"/>' for x in sorted({x for x, _ in name}))
    pathlib.Path(__file__).with_name(f"banner-{mode}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W * P} {H * P}" role="img" aria-label="Screentone"><style>.n path{{animation:on .5s both}}@keyframes on{{from{{opacity:.12}}}}@media(prefers-reduced-motion:reduce){{.n path{{animation:none}}}}</style>'
        f'<rect width="100%" height="100%" rx="14" fill="{bg}"/>' + "".join(f'<path fill="{fill[k]}" d="{"".join(v)}"/>' for k, v in dots.items()) + f'<g class="n" fill="{ink}">{letters}</g></svg>\n')

# One low strip per section: its name on the left, a piece of the hills on the right. Each has its own stretch of hill.
SH = 11
for n, title in enumerate(("What it does", "Install", "Keys", "Memory", "Files", "Made with AI", "Licence")):
    cols = [b for l in title.upper() for b in L[l] + [0]][:-1]
    name = {(x + 3, y + 2) for x, b in enumerate(cols) for y in range(7) if b >> y & 1}
    for mode, bg, ink, accent, far, near, grid in MODES:
        dots = {k: [] for k in "grid near edge name".split()}
        for x in range(W):
            t = min(1, max(0, (x - len(cols) - 6) / 14)); t = t * t * (3 - 2 * t)   # the hill starts after the name
            top = round(SH + 1 - t * (5.2 + 2.6 * math.sin(x * 0.085 + n * 1.7) + 1.2 * math.sin(x * 0.19 + n)))
            for y in range(SH):
                if (x, y) in name: dots["name"].append(dot(x, y, 4.7))
                elif y == top: dots["edge"].append(dot(x, y, 3.7))
                elif y > top: dots["near"].append(dot(x, y, max(1.4, 3.5 - (y - top) * 0.3)))
                else: dots["grid"].append(dot(x, y, 0.9))
        fill = dict(grid=grid, near=near, edge=accent, name=ink)
        pathlib.Path(__file__).with_name(f"{title.lower().replace(' ', '-')}-{mode}.svg").write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W * P} {SH * P}" role="img" aria-label="{title}"><rect width="100%" height="100%" rx="14" fill="{bg}"/>' + "".join(f'<path fill="{fill[k]}" d="{"".join(v)}"/>' for k, v in dots.items()) + "</svg>\n")

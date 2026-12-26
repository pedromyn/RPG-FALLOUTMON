"""Sculpts the Concord's academy of magic into godot/showcase/academy.glb: islands that float above the clouds, libraries under roofs that are open books, towers of light, houses in wizards' hats.

Everything faces +Z and stands on y = 0. The owner asked for an academy of magic in the clouds, with towers of light, bridges and libraries on floating islands, where students and monsters live together. The rest is Claude's, open to change.
Usage: python tools/sculpt/academy.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A
from whitecity import ball, ring
TAU = 2 * np.pi

# ---- shapes that come back everywhere
def ogive(x, w, y, n=5):
    """A pointed arch from left to right."""
    t = np.linspace(np.pi, np.pi * 2 / 3, n + 1); l = [(w + 2 * w * np.cos(a), 2 * w * np.sin(a)) for a in t]; return [(x + a, y + b) for a, b in l] + [(x - a, y + b) for a, b in l[-2::-1]]
def arch(m, part, x, y, w, h, z0, z1, thick=.2): lo = [(x - w, y)] + ogive(x, w, y + h) + [(x + w, y)]; hi = [(x - w - thick, y)] + ogive(x, w + thick, y + h) + [(x + w + thick, y)]; m.slab(part, lo, hi, z0, z1)
def pane(m, part, x, y, w, h, z): m.face(part, (x - w, y, z), *[(a, b, z) for a, b in ogive(x, w, y + h)], (x + w, y, z), out=(0, 0, 1))
def window(m, x, y, w, h, z, seed=0):
    arch(m, "gold", x, y, w, h, z - .1, z + .14, .16); pane(m, "lit" if seed % 5 < 3 else "glass", x, y, w, h, z + .03); m.box("", x - w - .25, x + w + .25, y - .22, y, z - .1, z + .26, "b"); m.box("gold", x - .04, x + .04, y, y + h + w * 1.7, z + .03, z + .09, "b"); m.box("gold", x - w, x + w, y + h - .04, y + h + .04, z + .03, z + .09, "b")
def star(m, part, x, y, z, r, thin=.16, turn=0.):
    """Their sign: a star of four points."""
    with m.at(x, y, z, turn):
        q = [((r if i % 2 == 0 else r * .24) * np.sin(i * TAU / 8), (r if i % 2 == 0 else r * .24) * np.cos(i * TAU / 8)) for i in range(8)]
        for (a, b), (c, d) in zip(q, q[1:] + q[:1]): [m.face(part, (a, b, 0), (c, d, 0), (0, 0, s * r * thin), out=(a + c, b + d, s * r)) for s in (-1, 1)]
def jewel(m, part, x, y, z, r): star(m, part, x, y, z, r, .2); star(m, part, x, y, z, r, .2, np.pi / 2)
def arcs(m, r, thick, parts=((-2.7, -1.1), (-.8, .3), (.55, .8), (1.05, 2.5)), glow=True, step=.12):
    """A halo that has broken, standing upright round the middle."""
    for a0, a1 in parts:
        n = max(2, round((a1 - a0) / step)); t = np.linspace(a0, a1, n + 1)
        for part, q, k in (("gold", r, thick), ("glow", r - thick * 2.6, thick * .34))[:1 + glow]: m.tube(part, [(q * np.sin(a), q * np.cos(a), 0) for a in t], k, 8); [m.grid(part, [[(q * np.sin(a), q * np.cos(a), 0)] * 8, [(q * np.sin(a) + k * (np.cos(b) * np.sin(a)), q * np.cos(a) + k * np.cos(b) * np.cos(a), k * np.sin(b)) for b in np.arange(8) * TAU / 8]], True, True, s < 0) for a, s in ((t[0], 1), (t[-1], -1))]
def hat(m, part, r, h, bend=.35, turn=0., n=18, band=True, y=0.):
    """A wizard's hat for a roof: a brim, a gold band, and a tip that has given up."""
    prof = [(r * 1.42, -.30 * r), (r * 1.46, -.24 * r), (r * 1.22, -.04 * r), (r * .98, .12 * r), (r * .90, .16 * h), (r * .66, .38 * h), (r * .42, .62 * h), (r * .22, .82 * h), (r * .09, .95 * h), (0, h)]; t = np.arange(n) * TAU / n; rows = []
    for q, v in prof: k = max(v / h, 0); o = bend * h * k ** 2.4; w = 1 + (.05 * np.sin(t * 3 + 1) if q > r else 0); rows.append(np.stack([q * w * np.sin(t) + o * np.sin(turn), t * 0 + y + v - .22 * h * bend * k ** 5 + (.07 * r * np.sin(t * 2) if q > r * 1.1 else 0), q * w * np.cos(t) + o * np.cos(turn)], 1))
    m.grid(part, rows, True); m.grid("gold", [rows[0] * A(1.012, 1, 1.012) - A(0, .05, 0), rows[1] * A(1.02, 1, 1.02) + A(0, .06, 0)], True); m.grid("roof2", [rows[2] * A(.7, 1, .7), rows[0]], True, False, True)
    if band: a, b = rows[3], rows[4]; m.grid("gold", [a + (b - a) * u + (a - a.mean(0)) * .025 for u in (.15, .55)], True)
    p = rows[-1][0]; m.tube("gold", [p, p + A(.05, -.12 * h, .05)], .03 * r, 4); star(m, "glow", p[0], p[1] - .12 * h - .22 * r, p[2], .24 * r); return p
def shelf(m, x0, x1, y0, y1, z, g, row=1.5, big=.34):
    """Books from wall to wall."""
    m.box("wood", x0, x1, y0, y1, z - .6, z - .5, "bdulr"); n = max(1, round((y1 - y0) / row)); h = (y1 - y0) / n
    for k in range(n + 1): m.box("wood", x0, x1, y0 + k * h - .06, y0 + k * h + .06, z - .5, z + .06, "b")
    for k in range(n):
        x = x0 + .05
        while x < x1 - .1:
            w = min(big * g.uniform(.5, 1.2), x1 - x)
            if g.random() < .93: m.box("b%d" % g.integers(1, 6), x, x + w * .92, y0 + k * h + .06, y0 + k * h + h * g.uniform(.62, .86), z - .45, z - .06 * g.random(), "bd")
            x += w

# ---- the islands
def island(r, seed):
    """Land torn out of the ground, its top flat, with crystals that keep it up."""
    m = Facets(); g = np.random.default_rng(seed); n = 56; edge = lambda t: 1 + .035 * np.sin(3 * t + seed) + .022 * np.sin(7 * t + 2 * seed) + .012 * np.sin(12 * t + seed); m.turned("deck", [(r, 0), (r * .5, 0), (0, 0)], n, wave=lambda t, i: edge(t))
    m.turned("grass", [(r * .955, -2.6), (r * .995, -1.7), (r * 1.012, -.6), (r, 0)], n, wave=lambda t, i: edge(t) * (1 + (.012 * np.sin(23 * t) if i == 0 else 0)))
    prof = [(.0, -1.18), (.07, -1.02), (.13, -.86), (.25, -.72), (.30, -.56), (.47, -.43), (.54, -.30), (.74, -.21), (.83, -.12), (.95, -.055), (.97, -.02)]; bump = g.uniform(-1, 1, (len(prof), n)); bump = (bump + np.roll(bump, 1, 1)) / 2
    m.turned("rock", [(r * a, r * b) for a, b in prof], n, True, wave=lambda t, i: edge(t) * (1 + .12 * bump[i] * (1 if 0 < i < 9 else .3)))
    for i in range(20):                              # crystals under it
        a, k = g.uniform(0, TAU), g.uniform(.12, .80); y = -r * np.interp(k, [.13, .25, .47, .74, .95], [.86, .66, .40, .19, .04]); s = r * g.uniform(.022, .055)
        with m.at(r * k * np.sin(a), y + s, r * k * np.cos(a), a, g.uniform(-.35, .1), g.uniform(-.2, .2)): m.turned("crystal" if i % 3 else "gem", [(0, -s * 6.5), (s, -s * 4.4), (s * .9, 0)], 6, True)
    for i in range(44):                              # ivy over the edge
        a = g.uniform(0, TAU); q = r * edge(a); l = g.uniform(3, 9); p = [(q * f * np.sin(a + .012 * j), -y, q * f * np.cos(a + .012 * j)) for j, (f, y) in enumerate(((.99, .2), (1.02, 1.2), (1.0, 1.2 + l * .5), (.99, 1.2 + l)))]; m.tube("leaf", p, [.10, .17, .13, .03], 5)
    return m
def islet(seed):
    m = island(5, seed); return m

# ---- houses
def round_wall(m, r0, r1, y0, y1, n=20, part=""): m.turned(part, [(r0, y0), (r1, y1)], n)
def cottage(seed, r=3.1, h=4.2):
    """Where students sleep: a round house under a wizard's hat."""
    m = Facets(); round_wall(m, r * .94, r, 0, h); m.turned("stone", [(r * 1.08, 0), (r * 1.08, .5), (r * .9, .5)], 20); m.turned("gold", [(r * 1.0, h * .62), (r * 1.03, h * .62), (r * 1.03, h * .66), (r * 1.0, h * .66)], 20)
    arch(m, "gold", 0, .3, .72, 1.4, r - .35, r + .22, .22); pane(m, "wood", 0, .3, .72, 1.4, r + .06); m.box("stone", -1.0, 1.0, 0, .28, r - .2, r + 1.3, "d"); star(m, "glow", 0, 2.0, r + .10, .3)
    for i, a in enumerate((1.05, -1.05, 2.1, -2.1, np.pi)):
        with m.at(turn=a): window(m, 0, 1.3, .52, .8, r - .06, seed + i); m.box("wood", -.8, .8, .85, 1.1, r, r + .45, "b"); [ball(m, "blossom" if k % 2 else "leaf", -.55 + .37 * k, 1.22, r + .25, .22, 6) for k in range(4)]
    hat(m, "roof" if seed % 2 else "roof3", r, h * 1.75, .40 if seed % 3 else .30, seed * 1.9, y=h + .5); return m
def hall(seed, w=9., d=5.2, floors=2):
    """Classrooms: pointed windows, a steep roof, and a round tower at one corner."""
    m = Facets(); f = 4.6; y = .6; m.box("stone", -w - .3, w + .3, 0, y, -d - .3, d + .5, "d"); top = y + f * floors; m.box("", -w, w, y, top, -d, d, "du"); n = 5
    for s, k in ((0, 0), (np.pi, 1)):
        with m.at(turn=s):
            for q in range(floors):
                for i in range(n):
                    x = -w + (i + .5) * 2 * w / n
                    if q == 0 and i == n // 2 and k == 0: arch(m, "gold", x, y, 1.05, 1.9, d - .1, d + .5, .35); pane(m, "wood", x, y, 1.05, 1.9, d + .08); star(m, "glow", x, y + 2.9, d + .12, .4); m.box("stone", x - 1.8, x + 1.8, 0, .3, d, d + 2.0, "d"); continue
                    window(m, x, y + f * q + 1.0, .82, 1.3, d, seed + i * 3 + q)
            [m.box("stone", x - .28, x + .28, 0, top + .3, d, d + .5, "bd") for x in np.linspace(-w, w, n + 1)]; m.box("gold", -w, w, y + f - .12, y + f + .1, d, d + .2, "b")
    h = d * 1.75
    for s in (-1, 1): m.face("roof", (-w - .7, top - .5, s * (d + .9)), (w + .7, top - .5, s * (d + .9)), (w + .7, top + h, 0), (-w - .7, top + h, 0), out=(0, 1, s)); m.face("roof2", (-w - .7, top - .56, s * (d + .9)), (w + .7, top - .56, s * (d + .9)), (w + .7, top + h - .2, 0), (-w - .7, top + h - .2, 0), out=(0, -1, -s)); m.box("gold", -w - .75, w + .75, top - .62, top - .42, *sorted((s * (d + .85), s * (d + 1.0)))); m.face("", (s * w, top, -d), (s * w, top, d), (s * w, top + h * .93, 0), out=(s, 0, 0)); m.tube("gold", [(s * (w + .7), top - .5, d + .9), (s * (w + .7), top + h, 0), (s * (w + .7), top - .5, -d - .9)], .14, 5)
    for x in np.linspace(-w * .8, w * .8, 7): star(m, "gold", x, top + h + .45, 0, .55)
    for s in (-1, 1):
        with m.at(s * w, 0, 0, s * np.pi / 2): [window(m, x, y + f * q + 1.0, .82, 1.3, 0, seed + q) for q in range(floors) for x in ((-d * .5, d * .5) if s < 0 else (d * .5,))]; m.face("lit", *[(1.15 * np.cos(b), top + 2.4 + 1.15 * np.sin(b), .04) for b in np.arange(20) * TAU / 20], out=(0, 0, 1)); star(m, "gold", 0, top + 2.4, .06, 1.1, .1); m.tube("gold", [(1.25 * np.sin(b), top + 2.4 + 1.25 * np.cos(b), .06) for b in np.linspace(0, TAU, 21)], .13, 6)
    with m.at(w, 0, d): cx = 2.5; m.turned("", [(cx, 0), (cx, top + 3.5)], 18); m.turned("gold", [(cx, top - .2), (cx + .12, top - .2), (cx + .12, top + .1), (cx, top + .1)], 18); [turret_window(m, a, yy, cx, seed + i) for i, (a, yy) in enumerate(((.8, 2.2), (.8, 6.6), (.8, top + .9), (-.4, top + .9), (2.0, top + .9), (2.0, 4.4)))]; hat(m, "roof", cx, 8.5, .32, .9, y=top + 3.9)
    return m
def turret_window(m, a, y, r, seed):
    with m.at(turn=a): window(m, 0, y, .5, 1.1, r, seed)
def light_tower(h, r, seed):
    """A tower of light: high up a star burns in the open, and the roof floats above it."""
    m = Facets(); rr = lambda y: r * (1 - .32 * (y / h) ** .8); ys = np.linspace(0, h, 12); m.turned("stone", [(r * 1.35, 0), (r * 1.35, 1.0), (r * 1.18, 1.5), (r * 1.1, 3)], 24); m.turned("", [(rr(y), y) for y in ys], 24); arch(m, "gold", 0, 1.0, 1.0, 1.8, r * .9, r * 1.36, .4); pane(m, "wood", 0, 1.0, 1.0, 1.8, r * 1.36 - .2); m.box("stone", -1.7, 1.7, 0, 1.0, r, r * 1.35 + 1.2, "d")
    k = 0; y = 6.0
    while y < h - 6:
        for i in range(5):
            a = i * TAU / 5 + k * .55
            with m.at(turn=a): window(m, 0, y, r * .13, r * .34, rr(y + 1) - .02, seed + k * 2 + i)
        q = rr(y + 5); m.turned("gold" if k % 2 else "roof", [(q, y + 4.6), (q + .16, y + 4.6), (q + .16, y + 5.2), (q, y + 5.2)], 24); y += 7.5; k += 1
    q = rr(h); m.turned("", [(q, h - 2.2), (q * 1.55, h - .3), (q * 1.6, h), (q * 1.6, h + .3), (0, h + .3)], 24); m.turned("gold", [(q * 1.61, h - .2), (q * 1.66, h - .1), (q * 1.66, h + .25), (q * 1.6, h + .32)], 24)
    for i in range(10): a = (i + .5) * TAU / 10; x, z = q * 1.5 * np.sin(a), q * 1.5 * np.cos(a); m.tube("gold", [(x, h + .3, z), (x, h + 1.4, z)], .06, 4)
    m.turned("gold", [(q * 1.47, h + 1.35), (q * 1.53, h + 1.35), (q * 1.53, h + 1.5), (q * 1.47, h + 1.5), (q * 1.47, h + 1.35)], 24)
    for i in range(6): a = i * TAU / 6; x, z = q * 1.05 * np.sin(a), q * 1.05 * np.cos(a); m.tube("", [(x, h + .3, z), (x, h + 5.4, z)], [.26, .20], 7); ball(m, "gold", x, h + 5.6, z, .34, 8)
    jewel(m, "glow", 0, h + 4.4, 0, q * 1.25); hat(m, "roof", q * 1.15, h * .30, .22, seed * 1.3, y=h + 8.4)
    with m.at(0, h + 4.4, 0, 0, 1.25): arcs(m, q * 2.3, .20, glow=False)
    return m
def library():
    """The great library. Its roof is a book somebody has laid down open to keep the page."""
    m = Facets(); g = np.random.default_rng(3); w, d, y, top = 17., 11., 2.4, 15.
    for k in range(5): m.box("stone", -w - 2.6 + k * .1, w + 2.6 - k * .1, k * .48, (k + 1) * .48, -d - 1.2, d + 6.4 - k * 1.05, "d")
    m.box("", -w, w, y, top, -d, -d + .6, "d"); [m.box("", *sorted((s * w, s * (w - .7))), y, top, -d, d, "d") for s in (-1, 1)]; m.box("wood", -w, w, y, y + .05, -d, d, "bdlr"); xs = np.linspace(-12.8, 12.8, 5)
    m.face("lit", (-w + .7, y + 8.6, -d + 1.05), (w - .7, y + 8.6, -d + 1.05), (w - .7, top, -d + 1.05), (-w + .7, top, -d + 1.05), out=(0, 0, 1)); shelf(m, -w + .8, w - .8, y, y + 8.5, -d + 1.7, g, 1.7, .42)      # inside
    for s in (-1, 1):
        with m.at(s * (w - .7), 0, 0, -s * np.pi / 2): shelf(m, -d + 1, d - 1.5, y, y + 8.5, .7, g, 1.7, .42)
        for z in (-5.2, 0, 5.2):
            with m.at(s * w, 0, 0, s * np.pi / 2): window(m, -s * z, y + 1.6, 1.3, 5.2, 0, int(z) + 6)
    for x in (-8.5, 0, 8.5): m.box("wood", x - 2.4, x + 2.4, y + .8, y + .98, -3, 1); [m.box("wood", x + a * 2.1 - .1, x + a * 2.1 + .1, y, y + .8, b - .1, b + .1) for a in (-1, 1) for b in (-2.7, .7)]; [m.box("b%d" % (1 + i % 5), x - 1.6 + i * .8, x - 1.1 + i * .8, y + .98, y + 1.15 + .1 * (i % 3), -1.6 + .5 * (i % 2), -.9 + .5 * (i % 2)) for i in range(5)]; ball(m, "glow", x, y + 5.6, -1, .5, 8)
    # the front: five pointed doorways, open
    for i, x in enumerate(xs):
        a = 2.15; m.slab("", [(x - a, y)] + ogive(x, a, y + 5.6) + [(x + a, y)], [(x - 3.21, y)] + [(x - 3.21 + 6.42 * t, top) for t in np.linspace(0, 1, 11)] + [(x + 3.21, y)], d - .9, d); arch(m, "gold", x, y, a - .02, 5.6, d - .95, d + .22, .30)
    for x in np.linspace(-16, 16, 6):
        with m.at(x, y, d + .75): m.turned("", [(.85, 0), (.85, .5), (.6, .8), (.52, 9.6), (.9, 10.4), (.95, 11), (0, 11)], 12); m.turned("gold", [(.62, .8), (.68, .9), (.62, 1.0)], 12); m.turned("gold", [(.56, 9.3), (.66, 9.5), (.56, 9.7)], 12); star(m, "gold", 0, 7.2, .60, .42)
    m.box("", -w - .8, w + .8, top - 1.4, top, d - .9, d + 1.9); m.box("gold", -w - .9, w + .9, top - .25, top + .05, d - .9, d + 2.05)
    W, H = 22.5, 11.; f = lambda x: H * (1 - (abs(x) / W) ** 1.45); u = np.linspace(-1, 1, 25); z0, z1 = -d - 1.6, d + 3.2; low = [(x * W * .955, top + .05 + max(f(x * W * .955) - 3.0, 0) * .98) for x in u]; high = [(x * W * .955, top + .2 + f(x * W * .955)) for x in u]
    m.slab("page", low, high, z0, z1); cov = [(x * W, top + .2 + f(x * W)) for x in u]; m.slab("roof", cov, [(a, b + .55) for a, b in cov], z0 - 1.1, z1 + 1.1); m.slab("gold", [(a, b + .12) for a, b in cov], [(a, b + .68) for a, b in cov], z1 + .85, z1 + 1.25); m.slab("gold", [(a, b + .12) for a, b in cov], [(a, b + .68) for a, b in cov], z0 - 1.25, z0 - .85)
    for k in range(1, 8): q = k / 8; l = [(a[0], a[1] + (b[1] - a[1]) * q) for a, b in zip(low, high)]; m.slab("line", l, [(a, b + .07) for a, b in l], z1, z1 + .04, False)
    m.tube("gold", [(0, top + H + .55, z0 - 1.3), (0, top + H + .55, z1 + 1.3)], .62, 10)
    for s in (-1, 1):                                # the cover's ornament
        for z in (-9.5, 11.0):
            q = [(x, f(x) + top + .80) for x in np.linspace(s * 2.5, s * 20.5, 10)]; m.grid("gold", [[(a, b, z + e) for a, b in q[::s]] for e in (.22, -.22)])
        for x in (2.5, 20.5): b = f(x) + top + .82; m.box("gold", *sorted((s * x - .22, s * x + .22)), b - .12, b + .03, -9.5, 11)
        x = 11.5; k = (f(x + .5) - f(x - .5)); c = A(s * x, f(x) + top + .95, .7); e1 = A(s, k, 0) / np.hypot(1, k); e2 = A(0, 0, 1); q = [c + e1 * (4.2 if i % 4 == 0 else 3.0 if i % 2 == 0 else 1.0) * np.sin(i * TAU / 8) + e2 * (4.2 if i % 2 == 0 else 1.0) * np.cos(i * TAU / 8) for i in range(8)]; [m.face("gold", a, b, c + A(0, .3, 0), out=(0, 1, 0)) for a, b in zip(q, q[1:] + q[:1])]
    G = [(x, max(0, f(x) - 2.9) * .985 + top) for x in np.linspace(-W * .9, W * .9, 25)]; G = [q for q in G if q[1] > top + .02]; m.face("", (G[0][0] - .8, top, d + 1.2), *[(a, b, d + 1.2) for a, b in G], (G[-1][0] + .8, top, d + 1.2), out=(0, 0, 1))      # the gable, with a window like a star in a halo
    with m.at(0, top + 4.0, d + 1.25): m.face("glass", *[(2.9 * np.cos(b), 2.9 * np.sin(b), .02) for b in np.arange(28) * TAU / 28], out=(0, 0, 1)); star(m, "glow", 0, 0, .04, 2.7, .10); star(m, "glow", 0, 0, .04, 1.3, .16, 0); ring_up(m, "gold", 3.0, .22); [m.tube("gold", [(1.0 * np.cos(b), 1.0 * np.sin(b), .1), (2.9 * np.cos(b), 2.9 * np.sin(b), .1)], .07, 4) for b in np.arange(8) * TAU / 8 + TAU / 16]
    for s in (-1, 1): [star(m, "gold", s * x, top + y, d + 1.3, q, .2) for x, y, q in ((5.6, 3.1, 1.1), (8.8, 2.0, .8), (11.4, 1.2, .5))]
    rx = lambda b: -9.2 + .3 * np.sin(b * .5); rt = top + f(9.2) - .6
    for z, back in ((z1 + .55, False), (z1 + .50, True)): m.grid("ribbon", [[(rx(b) + x, b, z + .25 * np.sin(b * .9)) for x in (-.9, .9)] for b in np.linspace(top - 6.0, rt, 14)], turn=back)
    star(m, "gold", rx(top - 6), top - 6.6, z1 + .5, 1.1)
    return m
def stacks(h=44, r=6.6):
    """A tower that is one long shelf: it winds up from the first book to the last."""
    m = Facets(); g = np.random.default_rng(9); m.turned("stone", [(r * 1.4, 0), (r * 1.4, 1), (r * 1.15, 1.4)], 28); m.turned("wood", [(r - .5, 1), (r - .5, h)], 28); lev = 11; hh = (h - 1.4) / lev; n = 14
    for k in range(lev):
        y = 1.4 + k * hh; m.turned("" if k % 3 else "gold", [(r - .5, y - .2), (r + .35, y - .2), (r + .35, y + .12), (r - .5, y + .12)], 28)
        for i in range(n):
            a = i * TAU / n; hw = r * np.sin(np.pi / n)
            with m.at(turn=a):
                z = r * np.cos(np.pi / n)
                if (i + k * 4) % n in (0, 1): (window(m, 0, y + .9, hw * .45, 1.1, z - .3, i + k)); m.box("", -hw, hw, y, y + hh, z - .5, z - .32, "bdu")
                else:
                    for q in range(2):
                        x = -hw + .12; b = y + .12 + q * hh * .48; m.box("wood", -hw, hw, b + hh * .44, b + hh * .48, z - .5, z + .02, "blr")
                        while x < hw - .15: w = min(g.uniform(.18, .46), hw - x - .05); m.box("b%d" % g.integers(1, 6), x, x + w * .9, b, b + hh * g.uniform(.30, .43), z - .5, z - .05 * g.random(), "bd"); x += w
                m.box("", hw - .16, hw + .16, y, y + hh, z - .4, z + .16, "bdu")
    t = np.linspace(0, TAU * 3.4, 150); path = lambda q, up: [(q * np.sin(a), 1.2 + (h - 5) * i / 149 + up, q * np.cos(a)) for i, a in enumerate(t)]      # the ramp
    for part, a, b, u, v, k in (("stone", r + .3, r + 2.3, .0, .0, 0), ("stone", r + .3, r + 2.3, -.4, -.4, 1), ("gold", r + 2.3, r + 2.3, -.45, .1, 0)): m.grid(part, [path(a, u), path(b, v)], turn=(k == 1) if part == "stone" else True)
    m.tube("gold", path(r + 2.25, 1.05)[::2], .07, 5); [m.tube("gold", [p, (p[0], p[1] + 1.05, p[2])], .04, 4) for p in path(r + 2.25, 0)[::3]]
    m.turned("", [(r, h), (r * 1.3, h + .8), (r * 1.3, h + 1.2), (0, h + 1.2)], 28); hat(m, "roof3", r * 1.02, 17, .30, 2.2, 24, y=h + 2.4); return m
def observatory():
    m = Facets(); r = 8.; m.turned("stone", [(r * 1.25, 0), (r * 1.25, .7), (r * 1.12, .7), (r * 1.12, 1.4), (r, 1.4)], 32); m.turned("", [(r, 1.2), (r, 9.5)], 32); m.turned("gold", [(r, 9.2), (r + .5, 9.4), (r + .5, 9.9), (r, 10.1)], 32)
    for i in range(12):
        with m.at(turn=i * TAU / 12):
            if i: window(m, 0, 3.0, .85, 2.6, r - .02, i)
            else: arch(m, "gold", 0, 1.2, 1.2, 2.4, r - .3, r + .5, .4); pane(m, "wood", 0, 1.2, 1.2, 2.4, r + .1); m.box("stone", -2, 2, 0, 1.2, r, r + 2.8, "d")
    P = [(r * 1.02 * np.cos(t), 10 + r * 1.02 * np.sin(t)) for t in np.linspace(0, np.pi / 2, 10)]; m.turned("roof", P, 32)
    for i in range(12): a = i * TAU / 12; m.tube("gold", [(q * 1.01 * np.sin(a), y, q * 1.01 * np.cos(a)) for q, y in P], .13, 5)
    g = np.random.default_rng(4)
    for i in range(46): a, t = g.uniform(0, TAU), g.uniform(.12, 1.35); q = r * 1.035; p = A(q * np.cos(t) * np.sin(a), 10 + q * np.sin(t), q * np.cos(t) * np.cos(a)); s = g.uniform(.12, .34); n = (p - A(0, 10, 0)) / q; e = np.cross(A(0, 1, 0), n); e /= np.linalg.norm(e); f = np.cross(n, e); w = [p + (e * np.sin(j * TAU / 8) + f * np.cos(j * TAU / 8)) * s * (1 if j % 2 == 0 else .25) for j in range(8)]; m.face("glow", *w, out=n)
    return m
def sphere(r=6.):                                    # rings of gold round a star: the sky as they think it is
    m = Facets(); jewel(m, "glow", 0, 0, 0, r * .42)
    for k, (a, b, q) in enumerate(((0, 0, 1), (1.2, .3, .92), (.5, 1.2, .84), (2.2, .7, .74))):
        with m.at(0, 0, 0, b, a): ring(m, "gold", r * q - .16, r * q + .16, -.12, .12, 48); [ball(m, ["b1", "b2", "b3", "glow"][k], r * q * np.sin(c), 0, r * q * np.cos(c), .5 - .06 * k, 10) for c in (k * 1.7,)]
    return m
def choir():
    """Rows of seats for those who sing the magic together, before an organ as high as a house."""
    m = Facets(); n = 24; t = np.linspace(-1.75, 1.75, n + 1)
    for k in range(6):
        r0, r1, y = 8 + k * 1.9, 9.9 + k * 1.9, .55 * (k + 1); P = lambda r, h: [(r * np.sin(a), h, -r * np.cos(a)) for a in t]
        m.grid("", [P(r0, 0 if k == 0 else y - .55), P(r0, y)], flat=True); m.grid("stone", [P(r0, y), P(r1 + .02, y)], flat=True); m.grid("gold", [P(r0 - .02, y - .12), P(r0 - .02, y + .01)], flat=True)
    R = 19.4; m.grid("", [[(R * np.sin(a), 0, -R * np.cos(a)) for a in t], [(R * np.sin(a), 5.2, -R * np.cos(a)) for a in t]], flat=True, turn=True); m.grid("", [[((R - .18) * np.sin(a), 3.3, -(R - .18) * np.cos(a)) for a in t], [((R - .18) * np.sin(a), 5.2, -(R - .18) * np.cos(a)) for a in t]], flat=True); m.grid("gold", [[((R - .2) * np.sin(a), 5.2, -(R - .2) * np.cos(a)) for a in t], [((R + .3) * np.sin(a), 5.2, -(R + .3) * np.cos(a)) for a in t]], flat=True)
    for i in range(27):                              # the pipes
        a = (i - 13) * .088; h = 9 + 15 * (1 - abs(i - 13) / 13) ** 1.3 + 2.0 * (i % 2); q = .62 if i % 2 == 0 else .48; x, z = 20.4 * np.sin(a), -20.4 * np.cos(a)
        with m.at(x, 0, z, -a): m.turned("gold" if i % 2 == 0 else "pipe", [(q * .4, 2), (q, 4.2), (q, h), (q * 1.12, h + .1), (q * 1.12, h + .35), (q * .8, h + .35)], 12); m.box("dark", -q * .55, q * .55, 4.6, 5.3, q * .84, q * 1.02, "b")
    m.turned("stone", [(3.0, 0), (3.0, .5), (0, .5)], 24); m.turned("gold", [(3.02, .3), (3.08, .3), (3.08, .5), (2.8, .52)], 24); m.box("", -.5, .5, .5, 1.6, .9, 1.4); m.face("page", (-.8, 1.55, 1.6), (.8, 1.55, 1.6), (.8, 1.95, .8), (-.8, 1.95, .8), out=(0, 1, .5)); return m
def gate():                                          # where boats land: a pointed arch with a star over it
    m = Facets(); arch(m, "", 0, 0, 5.2, 9.5, -1.6, 1.6, 2.4); arch(m, "gold", 0, 0, 5.0, 9.5, -1.75, 1.75, .35); arch(m, "gold", 0, 0, 7.6, 7.6, -1.72, 1.72, .25)
    for s in (-1, 1): m.box("stone", s * 6.4 - 2, s * 6.4 + 2, 0, 1.6, -2.3, 2.3, "d"); m.box("gold", s * 6.4 - 1.6, s * 6.4 + 1.6, 8.9, 9.3, -1.9, 1.9); star(m, "gold", s * 6.4, 5.4, 1.62, 1.0); star(m, "gold", s * 6.4, 5.4, -1.62, 1.0)
    jewel(m, "glow", 0, 26.5, 0, 2.3)
    with m.at(0, 26.5, 0): arcs(m, 4.4, .28)
    return m
def halo(r=84):
    """What the whole academy stands before: a halo as high as a mountain, broken long ago."""
    P = ((-2.62, -1.50), (-1.36, -.42), (-.16, .10), (.36, 1.30), (1.52, 1.78), (1.98, 2.70)); m = Facets(); arcs(m, r, 1.9, P, step=.05)
    for a0, a1 in P:
        for a in np.arange(np.ceil(a0 / .131) * .131, a1, .131):
            k = 13 if round(a / .131) % 3 == 0 else 7
            with m.at(r * np.sin(a), r * np.cos(a), 0, 0, 0, -a): m.turned("gold", [(0, 3.6), (1.15, 5.6), (0, 5.6 + k)], 8)
            if k > 8: star(m, "glow", (r - 9) * np.sin(a), (r - 9) * np.cos(a), 0, 2.2)
    return m

# ---- small things
def lamp():                                          # a mage's staff, stuck in the ground
    m = Facets(); t = np.linspace(-1.2, 3.6, 14); m.tube("wood", [(0, 0, 0), (.05, 1.4, 0), (-.03, 2.8, 0)] + [(-.42 * np.cos(a + 1.2) + .40, 3.35 + .42 * np.sin(a + 1.2) + .04 * a, 0) for a in t], [.10, .08, .08] + list(np.linspace(.08, .04, 14)), 6); m.turned("gold", [(.13, 2.5), (.16, 2.6), (.13, 2.7)], 8); m.turned("stone", [(.4, 0), (.4, .25), (.12, .4)], 8); jewel(m, "glow", .40, 3.38, 0, .30); return m
def bench(): m = Facets(); m.box("wood", -1.1, 1.1, .42, .52, -.28, .28); [m.box("", s * .85 - .12, s * .85 + .12, 0, .42, -.25, .25, "d") for s in (-1, 1)]; m.box("wood", -1.1, 1.1, .75, 1.05, -.34, -.27); [m.box("gold", s * .85 - .04, s * .85 + .04, .5, 1.0, -.33, -.26) for s in (-1, 1)]; return m
def tree(seed, k=1.):
    m = Facets(); g = np.random.default_rng(seed); h = 3.4 * k; m.tube("bark", [(0, 0, 0), (.2 * k, h * .5, .1 * k), (-.1 * k, h, 0), (.2 * k, h * 1.4, .1)], [.34 * k, .24 * k, .20 * k, .08 * k], 8); part = "blossom" if seed % 2 else "leaf"
    for i in range(9): a = i * 2.4; q = (.5 + .9 * (i % 3) / 2) * k * (i > 0); ball(m, part if i % 3 else part + "2", q * np.sin(a) * 1.25, h * 1.35 + .85 * k * np.cos(i * 1.7) + .3 * k, q * np.cos(a) * 1.25, (1.35 - .06 * i) * k, 13, .82)
    return m
def great_tree():
    """The oldest tree, with rooms in it for whoever has wings."""
    m = Facets(); g = np.random.default_rng(6); m.tube("bark", [(0, -.5, 0), (.4, 5, .3), (-.5, 11, 0), (.3, 17, .4), (0, 22, 0)], [3.4, 2.1, 1.8, 1.4, .5], 14); [m.tube("bark", [(.6 * np.sin(a), 2.8, .6 * np.cos(a)), (3.0 * np.sin(a), 1.0, 3.0 * np.cos(a)), (6.5 * np.sin(a + .2), -.2, 6.5 * np.cos(a + .2))], [1.2, .8, .2], 8) for a in np.arange(7) * .9]; tips = []
    for i, (a, y, l) in enumerate(((.3, 10, 9), (1.5, 12, 8), (2.7, 9.5, 10), (3.9, 13, 8), (5.0, 11, 9), (.9, 16, 6), (3.2, 17, 6), (5.6, 16.5, 6))): p = A(l * np.sin(a), y + l * .55, l * np.cos(a)); m.tube("bark", [(0, y, 0), (p[0] * .5, y + l * .18, p[2] * .5), p], [1.0, .65, .25], 8); tips.append(p)
    for i, p in enumerate(tips + [A(0, 24, 0)]):
        for j in range(7): q = p + A(*g.uniform(-3.0, 3.0, 3)) * A(1, .55, 1); ball(m, ["blossom", "blossom2", "leaf"][(i + j) % 3 if j else 0], *q, g.uniform(1.9, 3.3), 10, .8)
        star(m, "glow", p[0], p[1] - 3.6, p[2], .5); m.tube("gold", [p - A(0, 1.5, 0), p - A(0, 3.2, 0)], .03, 4)
    for a, y in ((.2, 5.5), (2.2, 7.5), (4.3, 6.2)):
        r = 1.95
        with m.at(r * np.sin(a), y, r * np.cos(a), a): ring_up(m, "gold", .95, .16); m.face("lit", *[(.86 * np.cos(b), .86 * np.sin(b), .12) for b in np.arange(16) * TAU / 16], out=(0, 0, 1)); m.box("wood", -1.1, 1.1, -1.25, -1.1, -.4, 1.5)
    return m
def ring_up(m, part, r, t): m.tube(part, [(r * np.sin(a), r * np.cos(a), .12) for a in np.linspace(0, TAU, 21)], t, 6)
def book():
    """An open book in flight; its pages are its wings."""
    m = Facets(); u = np.linspace(0, 1, 6)
    for s in (-1, 1): c = [(s * x * 1.0, .34 * np.sin(x * 2.4)) for x in u]; hi = [(x * .95, y + .10 * (1 - abs(x) * .4)) for x, y in c]; q, w = (c, hi) if s > 0 else (c[::-1], hi[::-1]); m.slab("page", q, w, -.62, .62); m.slab("cover", [(x * 1.05, y - .05) for x, y in q], [(x * 1.05, y - .005) for x, y in q], -.70, .70); [m.face("line", *[(x, np.interp(abs(x), [abs(a) for a, _ in hi], [b for _, b in hi]) + .012, z + e) for x, e in ((s * .15, 0), (s * .8, 0), (s * .8, .035), (s * .15, .035))], out=(0, 1, 0)) for z in (-.4, -.2, 0, .2, .4)]
    m.box("cover", -.07, .07, -.09, .02, -.70, .70); return m
def tome(seed):
    """A shut book, big enough to walk on: a step of the bridge of books."""
    m = Facets(); w, l, h = 3.6, 1.45, .62; m.box("page", -w + .1, w - .12, -h + .1, -.1, -l + .12, l - .12); m.box("cover", -w, w, -.1, 0, -l, l); m.box("cover", -w, w, -h, -h + .1, -l, l); m.box("cover", -w - .1, -w + .12, -h, 0, -l, l); [m.box("line", -w + .1, w - .1, -h + .1 + k * .1, -h + .115 + k * .1, l - .13, l - .11, "b") for k in range(1, 5)]
    for s in (-1, 1): m.box("gold", -w + .2, w - .2, 0, .02, *sorted((s * (l - .28), s * (l - .18)))); m.box("gold", *sorted((s * (w - .28), s * (w - .18))), 0, .02, -l + .2, l - .2)
    q = [((.85 if i % 2 == 0 else .2) * np.sin(i * TAU / 8), .035, (.85 if i % 2 == 0 else .2) * np.cos(i * TAU / 8)) for i in range(8)]; [m.face("gold", (0, .035, 0), a, b, out=(0, 1, 0)) for a, b in zip(q, q[1:] + q[:1])]; return m
def step(): m = Facets(); m.box("glow", -2.2, 2.2, -.16, 0, -.62, .62); [m.box("gold", *sorted((s * 2.2, s * 2.4)), -.20, .05, -.72, .72) for s in (-1, 1)]; return m
def boat():
    """A boat folded from a page: with it you come over the clouds."""
    m = Facets(); L_, w, h = 5.2, 1.7, 1.5
    for s in (-1, 1):
        a, b, c, d = (-L_, h * 1.25, 0), (L_, h * 1.25, 0), (2.6, -.3, 0), (-2.6, -.3, 0); e, f = (-1.9, h, s * w), (1.9, h, s * w)
        for q in ((a, e, d), (e, f, c, d), (f, b, c)): m.face("page", *q, out=(0, -.3, s)); m.face("page", *q, out=(0, .3, -s))
        for q in (((-3.1, h * .7, s * .1), (3.1, h * .7, s * .1), (0, 5.0, 0)),): m.face("page", *q, out=(0, 0, s))
        for k in range(4): y = 1.5 + k * .55; x = (5 - y) / 3.9 * 2.3; m.box("line", -x, x, y, y + .06, *sorted((s * .10, s * .13)))
    m.box("wood", -2.0, 2.0, .35, .45, -1.0, 1.0); star(m, "glow", 0, 5.5, 0, .5); return m
def fountain():
    m = Facets(); m.turned("", [(4.2, 0), (4.4, .3), (4.3, .9), (3.8, .9), (3.7, .4)], 24); m.turned("gold", [(4.32, .82), (4.40, .86), (4.3, .95)], 24); m.turned("water", [(3.75, .7), (0, .7)], 24); m.turned("", [(.7, .4), (.4, 1.0), (.35, 2.2), (1.7, 2.7), (1.8, 2.95), (0, 2.8)], 14); m.turned("water", [(1.7, 2.92), (0, 2.92)], 14); jewel(m, "glow", 0, 4.6, 0, 1.0); return m
def nest(): m = Facets(); g = np.random.default_rng(2); [m.tube("wood", [(r * np.sin(a), y, r * np.cos(a)), (r * 1.04 * np.sin(a + .5), y + g.uniform(-.1, .2), r * 1.04 * np.cos(a + .5)), (r * np.sin(a + 1.0), y, r * np.cos(a + 1.0))], .09, 4) for a, y, r in zip(g.uniform(0, 6.3, 60), g.uniform(.1, .7, 60), g.uniform(1.35, 1.8, 60))]; m.turned("page", [(1.3, .3), (0, .25)], 14); [ball(m, ["b2", "b4", "b1"][k], .5 * np.sin(k * 2.1), .55, .5 * np.cos(k * 2.1), .36, 8, 1.25) for k in range(3)]; return m
def flowers(seed): m = Facets(); g = np.random.default_rng(seed); [(m.tube("leaf", [(x, 0, z), (x, h, z)], .03, 3), (ball(m, "glow", x, h + .1, z, .10, 6), [ball(m, ["blossom", "b2", "blossom2"][i % 3], x + .17 * np.sin(q), h + .08, z + .17 * np.cos(q), .13, 5, .6) for q in np.arange(5) * TAU / 5])) for i, (x, z, h) in enumerate(zip(g.uniform(-1.6, 1.6, 9), g.uniform(-1.6, 1.6, 9), g.uniform(.25, .6, 9)))]; return m
def cloud(seed):
    m = Facets(); g = np.random.default_rng(seed); ball(m, "", 0, 0, 0, 5.5, 16, .72)
    for i in range(15): a, q = i * 2.4 + g.uniform(-.3, .3), 11 * (i / 15) ** .6; ball(m, "", q * 1.25 * np.sin(a), g.uniform(-1.2, 1.6) * (1 - q / 14), q * .8 * np.cos(a), 4.9 * (1 - q / 17) * g.uniform(.8, 1.15), 14, .74)
    return m
BUILT = {"isle_a": lambda: island(46, 1), "isle_b": lambda: island(46, 5), "isle_c": lambda: island(30, 8), "islet_a": lambda: islet(3), "islet_b": lambda: islet(7), "cottage_a": lambda: cottage(1), "cottage_b": lambda: cottage(2, 3.5, 4.8), "cottage_c": lambda: cottage(3, 2.8, 5.6), "hall_a": lambda: hall(1), "hall_b": lambda: hall(4, 7.5, 4.8, 3), "beacon_a": lambda: light_tower(46, 5.2, 1), "beacon_b": lambda: light_tower(33, 4.2, 4),
         "library": library, "stacks": stacks, "observatory": observatory, "sphere": sphere, "choir": choir, "gate": gate, "halo": halo, "lamp": lamp, "bench": bench, "tree_a": lambda: tree(1), "tree_b": lambda: tree(2, 1.15), "oldtree": great_tree, "book": book, "tome": lambda: tome(1), "step": step, "boat": boat, "fountain": fountain, "nest": nest, "flowers_a": lambda: flowers(1), "flowers_b": lambda: flowers(2), "cloud_a": lambda: cloud(1), "cloud_b": lambda: cloud(2), "cloud_c": lambda: cloud(5)}
def one(job): return BUILT[job]().done("con_" + job)
if __name__ == "__main__":
    path = OUT / "academy.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    of = lambda k: max((j for j in BUILT if k == "con_" + j or k.startswith("con_" + j + "_")), key=len); count = {}
    for k, v in made.items(): count[of(k)] = count.get(of(k), 0) + len(v[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if of(k) not in jobs}; write_scenery(path, {**old, **made})
    print(sorted({k[len("con_" + of(k)):] for k in {**old, **made}}))

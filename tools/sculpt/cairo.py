"""Sculpts Cairo, the ninth city, into godot/showcase/cairo.glb: houses of sand and carved wood, towers, a gate, a market, and the library itself: an open book 200 m high, loose pages, and closed books as large as hills.

Everything faces +Z and stands on y = 0; houses go down to y = -3, for the sand. The writing on the pages is in `cai_page.gdshader`.
Usage: python tools/sculpt/cairo.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A
TAU = 2 * np.pi
HIGH, WIDE = 196., 134.                              # one page of the open book

def point(cx, w, y, rise, n=8):                      # a pointed arch, from left to right
    t = np.linspace(0, 1, n // 2 + 1); left = [(cx - w * np.cos(a * np.pi / 2) ** 1.25, y + rise * np.sin(a * np.pi / 2) ** .92) for a in t]; return left + [(2 * cx - x, h) for x, h in left[-2::-1]]
def holes(m, part, x0, x1, y0, y1, hs, z0, z1):      # a wall with pointed openings [(cx, w, foot, arch start, rise)]
    x = x0
    for cx, w, a, b, rise in sorted(hs) + [(x1, 0, y0, y0, 0)]:
        if cx - w > x + 1e-6: m.box(part, x, cx - w, y0, y1, z0, z1, "bdu")
        if w:
            if a > y0: m.box(part, cx - w, cx + w, y0, a, z0, z1, "bdlr")
            q = point(cx, w, b, rise); m.slab(part, q, [(u, y1) for u, _ in q], z0, z1, False)
        x = cx + w

# ---- the town
def lattice(m, x, y, w, h, z, d):                    # a carved wooden bay with light behind it
    m.box("lit", x - w + .1, x + w - .1, y + .55, y + h - .3, z, z + d - .1, "bud"); m.box("wood", x - w - .08, x + w + .08, y - .12, y + .6, z, z + d + .06, "b"); m.box("wood", x - w - .16, x + w + .16, y + h - .35, y + h, z, z + d + .16, "b"); n = max(3, round(w * 2 / .42))
    [m.box("wood", u - .06, u + .06, y + .6, y + h - .35, z + d - .1, z + d + .02, "bud") for u in np.linspace(x - w + .02, x + w - .02, n + 1)]; [m.box("wood", x - w, x + w, v - .06, v + .06, z + d - .1, z + d + .04, "b") for v in np.linspace(y + .6, y + h - .35, 5)[1:-1]]
    [m.box("wood", s * w + x - .05, s * w + x + .05, y + .6, y + h - .35, z + k * d - .08, z + k * d + .08, "ud") for s in (-1, 1) for k in (.1, .5)]; [m.face("wood", (x + s * w * .8 - .1, y - .9, z), (x + s * w * .8 + .1, y - .9, z), (x + s * w * .8 + .1, y - .1, z + d), (x + s * w * .8 - .1, y - .1, z + d), out=(0, -1, 1)) for s in (-1, 1)]
def bayt(seed, w, floors, top):                      # top: 0 a terrace with an awning, 1 a dome, 2 a tower that catches the wind
    m = Facets(); g = np.random.default_rng(seed); H = 1 + 3.8 * floors; m.box("", -w, w, -3, H, -4, 4, "du"); [m.box("stripe", -w - .05, w + .05, y, y + .5, -4.05, 4.06, "bud") for y in np.arange(.1, 4, 1.0)]; m.box("trim", -w - .1, w + .1, 4.2, 4.5, -4.1, 4.2)
    dx = g.uniform(-.5, .5) * w; q = point(dx, 1.0, 2.3, 1.2); m.slab("trim", [(x, -.2) for x, _ in point(dx, 1.5, 2.4, 1.7)], point(dx, 1.5, 2.4, 1.7), 4, 4.16); m.slab("wood", [(x, -.2) for x, _ in q], q, 4.1, 4.22); [m.box("gold", dx - .8, dx + .8, y, y + .09, 4.2, 4.27) for y in (.6, 1.5, 2.4)]
    for x in (dx - 2.7, dx + 2.7):
        if abs(x) < w - .8: m.box("trim", x - .65, x + .65, 1.3, 3.2, 4, 4.14, "b"); m.box("lit", x - .45, x + .45, 1.5, 3, 4.1, 4.16, "b"); [m.box("wood", u - .04, u + .04, 1.5, 3, 4.15, 4.2, "bud") for u in (x - .22, x, x + .22)]
    for f in range(1, floors):
        y = 1.4 + 3.8 * f; k = max(1, round(w / 2.4)); xs = [-w + 2 * w * (i + .5) / k for i in range(k)]
        for i, x in enumerate(xs):
            if (i + f + seed) % 2 == 0: lattice(m, x, y, min(1.5, w / k - .5), 2.9, 4, 1.15)
            else: q = point(x, .62, y + 1.5, .8); m.slab("trim", [(u, y + .1) for u, _ in point(x, .85, y + 1.5, 1.1)], point(x, .85, y + 1.5, 1.1), 4, 4.12); m.slab("lit" if g.random() < .5 else "dark", [(u, y + .3) for u, _ in q], q, 4.08, 4.15)
        if f > 1: m.box("trim", -w - .04, w + .04, y - .75, y - .5, 4, 4.12, "b")
    with m.at(turn=np.pi): [m.box("lit" if g.random() < .3 else "dark", x - .4, x + .4, 2.2 + 3.8 * f, 3.6 + 3.8 * f, 4, 4.06, "b") for f in range(floors) for x in np.linspace(-w + 1.3, w - 1.3, max(2, round(w / 1.8)))]
    for t in (1, -1):
        with m.at(turn=t * np.pi / 2): [(m.box("trim", z - .62, z + .62, 1.7 + 3.8 * f, 3.7 + 3.8 * f, w, w + .1, "b"), m.box("lit" if g.random() < .4 else "dark", z - .42, z + .42, 1.9 + 3.8 * f, 3.5 + 3.8 * f, w + .06, w + .14, "b")) for f in range(floors) for z in (-2, 1.7) if g.random() < .75]
    m.box("roof", -w + .3, w - .3, H - .1, H, -3.7, 3.7, "d"); m.box("trim", -w - .12, w + .12, H - .5, H - .1, -4.12, 4.2, "")
    for z0, z1 in ((3.7, 4), (-4, -3.7)): m.box("", -w, w, H - .1, H + .6, z0, z1, "d"); [m.box("", x - .32, x + .32, H + .6, H + 1.15, z0, z1, "d") for x in np.linspace(-w + .4, w - .4, max(4, round(w * 1.7)))]
    [m.box("", *sorted((s * w, s * (w - .3))), H - .1, H + .6, -3.7, 3.7, "d") for s in (-1, 1)]
    if top == 0: [m.box("wood", x - .08, x + .08, H, H + 2.8, z - .08, z + .08) for x in (-w * .6, w * .5) for z in (-2.4, 2)]; m.face("cloth", (-w * .7, H + 2.5, 2.5), (w * .6, H + 2.5, 2.5), (w * .6, H + 3.0, -2.8), (-w * .7, H + 3.0, -2.8), out=(0, 1, 0)); m.face("cloth", (-w * .7, H + 2.48, 2.5), (w * .6, H + 2.48, 2.5), (w * .6, H + 2.98, -2.8), (-w * .7, H + 2.98, -2.8), out=(0, -1, 0))
    if top == 1: r = min(w, 4) * .72; m.turned("", [(r * 1.05, H - .1), (r * 1.05, H + 1.6)], 8, True, off=np.pi / 8); m.turned("trim", [(r * 1.05, H + 1.4), (r * 1.14, H + 1.6), (r * 1.1, H + 1.85), (r, H + 1.9)], 16); m.turned("dome", [(r, H + 1.85), (r * 1.04, H + 2.7), (r * .92, H + 3.9), (r * .62, H + 5.0), (r * .25, H + 5.8), (.12, H + 6.3)], 20, wave=lambda a, i: 1 + .03 * np.cos(10 * a)); m.turned("gold", [(.1, H + 6.2), (.3, H + 6.6), (.1, H + 6.9), (.2, H + 7.2), (0, H + 7.9)], 8)
    if top == 2: m.box("", -1.4, 1.4, H, H + 5, -2.8, 0, "d"); m.box("trim", -1.6, 1.6, H + 5, H + 5.35, -3, .2); [m.box("dark", x - .22, x + .22, H + 2, H + 4.5, -.02, .05, "b") for x in (-.9, -.3, .3, .9)]
    return m
def tower(kind):                                     # 62 or 48 m
    m = Facets(); k = 1.0 if kind == 0 else .8
    with m.at(size=k):
        m.box("", -4.2, 4.2, -4, 24, -4.2, 4.2, "du"); [m.box("stripe", -4.26, 4.26, y, y + .8, -4.26, 4.26, "ud") for y in np.arange(1, 22, 3.2)]
        for t in range(4):
            with m.at(turn=t * np.pi / 2): q = point(0, 1.3, 16.5, 2.2); m.slab("trim", [(x, 9.5) for x, _ in point(0, 1.9, 16.7, 3)], point(0, 1.9, 16.7, 3), 4.2, 4.42); m.slab("dark", [(x, 10.2) for x, _ in q], q, 4.36, 4.48); lattice(m, 0, 11, 1.2, 3.2, 4.4, .7)
        shelf = lambda y, a, b: (m.turned("trim", [(a, y - 2.4), (a + (b - a) * .35, y - 1.6), (a + (b - a) * .4, y - 1.4), (a + (b - a) * .75, y - .7), (b, y - .5), (b, y), (a - .5, y)], 16, True), m.turned("wood", [(b - .1, y), (b - .1, y + 1.1), (b - .3, y + 1.1)], 16, True))
        shelf(24, 5.4, 6.6); n = 8 if kind == 0 else 16; m.turned("", [(3.5, 24), (3.3, 41)], n, True); [m.turned("stripe", [(3.6 - y * .008, 24 + y), (3.6 - y * .008, 24.8 + y)], n, True) for y in np.arange(2, 14, 3)]; shelf(41, 3.3, 5.0)
        [m.tube("trim", [(2.2 * np.sin(a), 41, 2.2 * np.cos(a)), (2.2 * np.sin(a), 47, 2.2 * np.cos(a))], .3, 6) for a in np.arange(8) * TAU / 8]; m.turned("lit", [(1.5, 41.2), (1.5, 46.6)], 10); m.turned("trim", [(2.0, 46.6), (3.0, 47.4), (3.0, 48), (2, 48.1)], 16); m.turned("dome", [(2.0, 48), (2.5, 49.4), (2.4, 51), (1.4, 53), (.4, 54.4), (.25, 55.4)], 16); m.turned("gold", [(.2, 55.2), (.7, 56), (.2, 56.8), (.45, 57.5), (.1, 58.2), (0, 60)], 8)
    return m
def hall():                                          # a reading hall with a ribbed dome, 44 m high
    m = Facets(); m.box("", -11, 11, -4, 15, -11, 11, "du"); [m.box("stripe", -11.06, 11.06, y, y + .9, -11.06, 11.06, "ud") for y in np.arange(.4, 14, 2.4)]; m.box("trim", -11.5, 11.5, 14.6, 15.4, -11.5, 11.5)
    for t in range(4):
        with m.at(turn=t * np.pi / 2): q = point(0, 3.0, 7.5, 4.0, 12); r = point(0, 4.0, 7.6, 5.4, 12); m.slab("trim", [(x, -.5) for x, _ in r], r, 11, 11.7); m.slab("dark" if t == 0 else "lit", [(x, -.5) for x, _ in q], q, 11.6, 11.8); [lattice(m, x, 5.5, 1.5, 4.5, 11, 1.2) for x in (-7.4, 7.4)]; [m.box("", x - .55, x + .55, 15.4, 17.2, 10.6, 11.2, "d") for x in np.linspace(-10.4, 10.4, 11)]
    m.turned("", [(9.4, 15), (9.0, 21.5)], 16, True)
    for a in np.arange(16) * TAU / 16 + TAU / 32:
        with m.at(0, 0, 0, turn=a): q = point(0, .8, 19, 1.1, 6); m.slab("lit", [(x, 16.6) for x, _ in q], q, 9.0, 9.2)
    m.turned("trim", [(9.0, 21), (9.9, 21.8), (9.9, 22.6), (9.0, 22.8)], 24); m.turned("dome", [(9.0, 22.6), (9.4, 25), (9.1, 28), (7.8, 31.6), (5.6, 34.8), (3, 37.2), (.8, 38.8), (.4, 39.4)], 48, wave=lambda a, i: 1 + .035 * np.cos(24 * a)); m.turned("gold", [(.4, 39.2), (1.1, 40.3), (.4, 41.3), (.7, 42.1), (.2, 42.9), (0, 44.6)], 10); return m
def bab():                                           # the gate across street and canal, 34 m wide and 30 m high
    m = Facets(); holes(m, "", -13, 13, -3, 22, [(0, 4.6, -3, 9, 6), (-8.3, 2.3, -3, 6, 3.4), (8.3, 2.3, -3, 6, 3.4)], -3, 3)
    with m.at(turn=np.pi): holes(m, "", -13, 13, -3, 22, [(0, 4.6, -3, 9, 6), (-8.3, 2.3, -3, 6, 3.4), (8.3, 2.3, -3, 6, 3.4)], 2.99, 3.0)
    for z in (3.0, -3.3): [m.slab("trim", point(x, w, y, r, 12), point(x, w + .8, y, r + 1.1, 12), z, z + .3) for x, w, y, r in ((0, 4.6, 9, 6), (-8.3, 2.3, 6, 3.4), (8.3, 2.3, 6, 3.4))]; m.box("gold", -12, 12, 17.6, 19.6, z, z + .3)
    m.box("trim", -13, 13, 21.4, 22.2, -3.5, 3.5); [m.box("", x - .7, x + .7, 22.2, 24.2, z - .3, z + .3) for x in np.linspace(-12, 12, 11) for z in (-3, 3)]
    for s in (-1, 1):
        with m.at(s * 16.4, 0, 0): m.turned("", [(4.9, -3), (4.6, 24)], 20); [m.turned("stripe", [(4.96 - y * .011, y), (4.96 - y * .011, y + 1.1)], 20) for y in np.arange(1, 20, 3.6)]; m.turned("trim", [(4.6, 23), (5.6, 24.4), (5.6, 25.4), (4.6, 25.5)], 20); m.turned("dome", [(4.7, 25.4), (4.9, 27), (4.3, 29.4), (2.6, 31.8), (.8, 33.2), (.3, 33.8)], 24); m.turned("gold", [(.3, 33.6), (.8, 34.4), (.2, 35.2), (0, 36.4)], 8)
    return m
def bridge():                                        # over the ink, along X
    m = Facets(); n = 12; xs = np.linspace(-7.4, 7.4, n + 1); top = 2.3 * (1 - (xs / 7.4) ** 2); low = [(x, -1.6 + 3.0 * max(0, 1 - (x / 5.2) ** 2) ** .5) for x in xs]; m.slab("", low, list(zip(xs, top)), -2.2, 2.2); [m.slab("trim", list(zip(xs, top - .1)), list(zip(xs, top + .9)), z - .2, z + .2) for z in (-2.2, 2.2)]; return m
def stall(k):                                        # a table of books and jars under an awning
    m = Facets(); g = np.random.default_rng(k); m.box("wood", -1.8, 1.8, 0, 1.0, -.7, .7, "d"); [m.box("wood", x - .06, x + .06, 0, 3.2 if z < 0 else 2.6, z - .06, z + .06) for x in (-1.9, 1.9) for z in (-.9, 1.3)]; m.face("cloth", (-2.2, 2.4, 1.7), (2.2, 2.4, 1.7), (2.2, 3.3, -1), (-2.2, 3.3, -1), out=(0, 1, 0)); m.face("cloth", (-2.2, 2.38, 1.7), (2.2, 2.38, 1.7), (2.2, 3.28, -1), (-2.2, 3.28, -1), out=(0, -1, 0)); x = -1.6
    while x < 1.5:
        w = g.uniform(.10, .2); h = g.uniform(.4, .62); c = ["dome", "red", "stripe", "gold"][g.integers(0, 4)]
        if g.random() < .7: m.box(c, x, x + w, 1, 1 + h, -.4, .1, "d")
        else: [m.box(["red", "dome", "gold"][j], x, x + .5, 1 + .12 * j, 1.11 + .12 * j, -.3, .3) for j in range(3)]; w = .55
        x += w + .02
    return m
def lamp():                                          # hangs down 1.6 m
    m = Facets(); m.tube("wood", [(0, 0, 0), (0, -.7, 0)], .025, 4); m.turned("gold", [(.05, -.6), (.2, -.72), (.12, -.62), (0, -.6)][::-1], 8); m.turned("lit", [(.10, -1.45), (.34, -1.15), (.30, -.88), (.14, -.7)], 8); m.turned("gold", [(0, -1.7), (.08, -1.5), (.14, -1.42)], 6); return m
def palm():
    m = Facets(); bend = [(.9 * (t / 9) ** 2, t, 0) for t in np.linspace(0, 9, 7)]; m.tube("wood", bend, [.34, .28, .25, .23, .22, .22, .26], 7); c = A(*bend[-1])
    for i in range(11):
        a = i * TAU / 11 + .2 * (i % 2); d = A(np.cos(a), 0, np.sin(a)); s = A(-np.sin(a), 0, np.cos(a)); L = 3.6 - .5 * (i % 3); rib = [c + d * L * t + A(0, 1.0 * t * (1 - t) * 4 * (.4 + .4 * (i % 3)) - 1.5 * t * t * (1 + .5 * ((i + 1) % 3)), 0) for t in np.linspace(0, 1, 6)]
        for j in range(5):
            w0, w1 = [.62 * np.sin(np.pi * min(.97, t * .85 + .15)) for t in (j / 5, (j + 1) / 5)]
            for q in (-1, 1): e0, e1 = rib[j] + s * q * w0 - A(0, .28 * w0, 0), rib[j + 1] + s * q * w1 - A(0, .28 * w1, 0); m.face("leaf", rib[j], rib[j + 1], e1, e0, out=(0, 1, 0)); m.face("leaf", rib[j], rib[j + 1], e1, e0, out=(0, -1, 0))
    return m

# ---- the library
def bend(u): return A(WIDE * u, 34 * (1 - (1 - min(u * 1.15, 1)) ** 3.2) * (1 - .45 * u) + 40 * u ** 2.2)      # where a page stands: x and z, u from the spine to its edge
def both(m, part, s, P, **k): m.grid(part, [[(s * x, y, z) for x, y, z in r] for r in P], turn=s < 0, **k)
def book():
    """Stands open on its foot; its spine is at the origin. Pages: `page`; the edges of the leaves, where people live: `edge` and what is on it."""
    m = Facets(); U = np.linspace(0, 1, 33); g = np.random.default_rng(4)
    for s in (-1, 1):
        c = [bend(u) for u in U]; both(m, "page", s, [[(x, y, z) for x, z in c] for y in np.linspace(-12, HIGH, 14)])
        T = lambda u: 4 + 24 * min(1, u * 3) ** .6; back = [(x, z - T(u)) for (x, z), u in zip(c, U)]
        for k in range(8):                           # the leaves from above, in steps
            a, b = k / 8, (k + 1) / 8; at = lambda i, v: (s * c[i][0], c[i][1] + (back[i][1] - c[i][1]) * v)
            for i in range(32): h = HIGH - (0 if k % 2 == 0 else 1.6); p, q, r, t = at(i, a), at(i + 1, a), at(i + 1, b), at(i, b); m.face("edge", (p[0], h, p[1]), (q[0], h, q[1]), (r[0], h, r[1]), (t[0], h, t[1]), out=(0, 1, 0))
        x, z = c[-1]
        for f in range(30):                          # the edge at the side: 30 shelves, with windows, balconies and books
            y = 4 + f * 6.4; d = .8 if f % 2 else 0; m.box("edge", *sorted((s * (x - 1), s * (x + d))), y - 4 if f else -12, y + 5.2, z - 28, z, "b"); m.box("shelf", *sorted((s * (x - 1), s * (x + 2.4))), y + 5.2, y + 6.4, z - 28, z + .2)
            for j in range(9): w = z - 27 + 3 * j; k = g.random(); m.box("lit" if k < .45 else "dark", *sorted((s * (x + d), s * (x + d + .1))), y + .6, y + 4.2, w + .3, w + 2.2, "l" if s > 0 else "r")
        both(m, "cover", s, [[(x + 6 * u, y, z - T(u) - 5) for (x, z), u in zip(c, U)] for y in (-14, HIGH + 7)])
        for i in range(32):
            (a, za), (b, zb) = [(bend(u)[0] + 6 * u, bend(u)[1] - T(u)) for u in U[i:i + 2]]; m.face("cover", (s * a, HIGH + 7, za + 1), (s * b, HIGH + 7, zb + 1), (s * b, HIGH + 7, zb - 5), (s * a, HIGH + 7, za - 5), out=(0, 1, 0)); m.face("inside", (s * a, HIGH - 6, za + 1), (s * b, HIGH - 6, zb + 1), (s * b, HIGH + 7, zb + 1), (s * a, HIGH + 7, za + 1), out=(0, 0, 1)); m.face("cover", (s * a, -14, za - 5), (s * b, -14, zb - 5), (s * b, HIGH + 7, zb - 5), (s * a, HIGH + 7, za - 5), out=(0, 0, -1))
        e = c[-1]; X = s * (e[0] + 6); Z = e[1] - 28; m.box("gold", *sorted((X - s * 5, X + s * 1.2)), -14, HIGH + 8, Z - 5.6, Z + 1.6); m.box("gold", *sorted((X - s * 26, X + s * 1.6)), HIGH - 14, HIGH + 8.4, Z - 6.2, Z - 2)
    m.tube("cover", [(0, -14, -12), (0, HIGH + 7, -12)], 13, 14); return m
def leaf(seed):                                      # a loose page, 20 by 28 m, lying in the plane of X and Z
    m = Facets(); g = np.random.default_rng(seed); U = np.linspace(-1, 1, 13); V = np.linspace(-1, 1, 15); a, b, c = g.uniform(1.2, 3.2, 3); r = 1 - .13 * g.random(15); P = [[(10 * u * (r[j] if u > 0 else 1), a * np.sin(1.9 * u + v) + b * np.sin(2.2 * v + seed) + c * .5 * u * v + 1.6 * max(0, u * v) ** 2 * 3, -14 * v) for u in U] for j, v in enumerate(V)]; m.grid("", P); m.grid("", P, turn=True); return m
def drape():                                         # one that fell over a house 8 m deep, whose roof is at y = 0
    m = Facets(); g = np.random.default_rng(3); U = np.linspace(-1, 1, 11); V = np.linspace(-1, 1, 25)
    def at(u, v): L = 14 * abs(v); e = 4.7; z = min(L, e + .10 * max(0, L - e)); y = 1.4 - max(0, L - e) * .97; return (7.5 * u + .5 * np.sin(v * 5), y + .25 * np.sin(5 * u + 3 * v) + (1.0 * u * u if L < e else 0), -np.sign(v) * (z + (.5 * (1 + np.sin(4.4 * u + v)) if L > e else 0)))
    P = [[at(u, v) for u in U] for v in V]; m.grid("", P); m.grid("", P, turn=True); return m
def tome():                                          # a closed book, 60 by 44 m and 12 high, lying down; its back is at -X
    m = Facets(); [m.box("", -30, 30, y, y + 1.4, -22, 22) for y in (0, 10.6)]; q = [(-30 - 3.2 * np.sin(a), 6 - 6 * np.cos(a)) for a in np.linspace(0, np.pi, 9)]; m.slab("", [(-28, y) for _, y in q], q, -22, 22); [m.slab("gold", [(-28, y) for _, y in q], [(x - .5, y) for x, y in q], z - 1.1, z + 1.1) for z in (-15, -5, 5, 15)]
    for i in range(5): d = .7 * (i % 2); m.box("edge", -28, 28.4 - d, 1.4 + 1.84 * i, 3.24 + 1.84 * i, -20.6 + d, 20.6 - d)
    [m.box("gold", sx * 30.2 - 3.4 * (sx > 0) - .2 * (sx < 0), sx * 30.2 + 3.4 * (sx < 0) + .2 * (sx > 0), y - .2, y + 1.6, *sorted((s * 22.2, s * 18.6))) for sx in (-1, 1) for s in (-1, 1) for y in (0, 10.6)]
    [m.box("lit" if i % 3 else "dark", x, x + 1.6, 5, 7, s * 19.9 - .8, s * 19.9 + .8) for s in (-1, 1) for i, x in enumerate(np.linspace(-24, 24, 13))]; return m
def cradle():                                        # a platform on ropes, from which people write
    m = Facets(); m.box("wood", -6, 6, -.4, 0, -1.6, 1.6); [m.box("wood", -6, 6, h, h + .15, z - .06, z + .06) for h in (.6, 1.2) for z in (-1.5, 1.5)]; [m.box("wood", x - .1, x + .1, 0, 1.3, z - .1, z + .1) for x in np.linspace(-5.8, 5.8, 6) for z in (-1.5, 1.5)]; [m.tube("wood", [(x, 0, 0), (x * .9, 60, -1)], .14, 4) for x in (-5.4, 5.4)]; m.turned("dark", [(.9, 0), (1.1, .7), (.7, 1.5), (.8, 1.7)], 10); m.turned("lit", [(.2, 1.9), (.5, 2.3), (.2, 2.9)], 8); return m

BUILT = {"bayt_a": lambda: bayt(1, 4.6, 3, 0), "bayt_b": lambda: bayt(2, 3.6, 4, 2), "bayt_c": lambda: bayt(3, 5.2, 2, 1), "bayt_d": lambda: bayt(4, 4.0, 3, 1), "bayt_e": lambda: bayt(5, 5.0, 4, 0), "spire_a": lambda: tower(0), "spire_b": lambda: tower(1), "hall": hall, "bab": bab, "qantara": bridge, "souk_a": lambda: stall(1), "souk_b": lambda: stall(2), "fanoos": lamp, "datepalm": palm, "library": book, "loose_a": lambda: leaf(1), "loose_b": lambda: leaf(2), "loose_c": lambda: leaf(5), "drape": drape, "tome": tome, "cradle": cradle}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "cairo.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

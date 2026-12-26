"""Sculpts Berlin, the sixth city, into godot/showcase/berlin.glb: old town houses, a gate with columns, a cathedral, and a judge of concrete 230 m high who weighs whole blocks of the city.

Everything faces +Z and stands on y = 0; the judge's hands are at HANDS.
Usage: python tools/sculpt/berlin.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A, bow
TAU = 2 * np.pi
HANDS = ((-92, 190, 14), (92, 166, 14))              # where the chains hang; the right side is the heavier one

# ---- houses, five floors high. Their fronts are at z = half their depth
F = 3.5
def window(m, x, y, z, w=.62, h=1.9, top=0, lit=False):
    m.face("lit" if lit else "glass", (x - w, y, z + .03), (x + w, y, z + .03), (x + w, y + h, z + .03), (x - w, y + h, z + .03), out=(0, 0, 1)); m.box("trim", x - .05, x + .05, y, y + h, z, z + .1, "bud"); m.box("trim", x - w, x + w, y + h * .64, y + h * .64 + .1, z, z + .1, "blr")
    for s in (-1, 1): m.box("trim", *sorted((x + s * w, x + s * (w + .2))), y, y + h, z, z + .16, "bud")
    m.box("trim", x - w - .32, x + w + .32, y - .22, y, z, z + .32, "b"); m.box("trim", x - w - .25, x + w + .25, y + h, y + h + .26, z, z + .24, "b")
    if top == 1: m.slab("trim", [(x - w - .4, y + h + .26), (x, y + h + .3), (x + w + .4, y + h + .26)], [(x - w - .4, y + h + .34), (x, y + h + .85), (x + w + .4, y + h + .34)], z, z + .34)
    if top == 2: q = bow(x, w + .3, y + h + .24, .5, 6); m.slab("trim", [(a, y + h + .24) for a, _ in q], q, z, z + .3)
def front(m, w, z, floors, g, n, bay=False, door=True):
    """One side of a house, w to each side of the middle, with n windows in a row."""
    xs = [-w + 2 * w * (i + .5) / n for i in range(n)]; top = 4.2 + F * floors
    for k in range(5): m.box("stone", -w, w, .2 + .8 * k, .2 + .8 * k + .68, z, z + .14, "b")
    for x in xs:
        if door and abs(x) < 2 * w / n * .5: m.box("door", x - .95, x + .95, 0, 2.7, z + .1, z + .2, "bd"); m.slab("trim", bow(x, .95, 2.7, .8, 6), bow(x, 1.25, 2.7, 1.1, 6), z + .1, z + .4); m.slab("lit", [(a, 2.7) for a, _ in bow(x, .95, 2.7, .8, 6)], bow(x, .95, 2.7, .8, 6), z + .1, z + .18)
        else: window(m, x, 1.3, z + .14, .72, 1.9, 0, g.random() < .4)
    m.box("trim", -w - .1, w + .1, 4.1, 4.5, z, z + .42, "b")
    for f in range(floors):
        for x in xs: window(m, x, 5.2 + F * f, z, .62, 2.0 if f < floors - 1 else 1.5, (1 if (f + round(x)) % 2 else 2) if f == 0 else 0, g.random() < .22)
        if f in (1, 2) and n > 2: x = xs[n // 2] if f == 1 else xs[0]; m.box("trim", x - 1.1, x + 1.1, 4.85 + F * f, 5.0 + F * f, z, z + 1, "b"); m.rail(x - 1.05, x + 1.05, 5.0 + F * f, z, z + .95, .95, .3)
    m.box("trim", -w - .1, w + .1, top - .1, top + .3, z, z + .5, "b"); m.box("trim", -w - .15, w + .15, top + .3, top + .65, z - .1, z + .85, "b"); [m.box("trim", x - .12, x + .12, top - .5, top - .05, z, z + .5, "bu") for x in np.linspace(-w + .3, w - .3, int(w * 2.2))]
    if bay: b = w * .30; m.box("", -b, b, 5, top - F + .6, z, z + 1.3, "b"); [window(m, s * b * .5, 5.2 + F * f, z + 1.3, .5, 2, 0, g.random() < .3) for f in range(floors - 1) for s in (-1, 1)]; m.box("trim", -b - .15, b + .15, top - F + .6, top - F + .95, z, z + 1.5, "b"); m.box("trim", -b - .1, b + .1, 4.7, 5, z, z + 1.45, "b")
def mansard(m, w, d, y, h=3.6, inn=1.5, sides=False):
    q = lambda k, Y: [(-w + (k if sides else 0), Y, d - k), (w - (k if sides else 0), Y, d - k), (w - (k if sides else 0), Y, -d + k), (-w + (k if sides else 0), Y, -d + k)]
    a, b = q(0, y), q(inn, y + h)
    for i in range(4): j = (i + 1) % 4; c = (A(*a[i]) + A(*a[j])) / 2 * A(1, 0, 1); m.face("roof" if sides or i % 2 == 0 else "", a[i], a[j], b[j], b[i], out=tuple(c + A(0, 1, 0)))
    m.face("roof2", *b, out=(0, 1, 0))
def dormer(m, x, y, z):
    m.box("trim", x - .8, x + .8, y, y + 1.9, z - 1.6, z, "bd"); m.face("lit", (x - .5, y + .3, z + .02), (x + .5, y + .3, z + .02), (x + .5, y + 1.6, z + .02), (x - .5, y + 1.6, z + .02), out=(0, 0, 1)); q = bow(x, .95, y + 1.9, .6, 6); m.slab("roof2", [(a, y + 1.9) for a, _ in q], q, z - 1.8, z + .15)
def terrace(seed, floors, bay, brick=False):         # 12 m wide, between two others
    m = Facets(); g = np.random.default_rng(seed); w, d = 6., 5.; top = 4.2 + F * floors; m.box("", -w, w, 0, top + .6, -d, d, "du"); front(m, w - .05, d, floors, g, 5, bay)
    with m.at(turn=np.pi): [window(m, x, 1.6 + F * f, d, .6, 1.7, 0, g.random() < .25) for x in (-3.6, 0, 3.6) for f in range(floors + 1)]
    if brick:                                        # with a gable that goes up in steps
        for i in range(5): u = w - .6 - 1.15 * i; m.box("", -u, u, top + .6 + 1.5 * i, top + 2.1 + 1.5 * i, d - .9, d + .1); m.box("trim", -u - .1, u + .1, top + 2.0 + 1.5 * i, top + 2.25 + 1.5 * i, d - 1, d + .25)
        window(m, 0, top + 2.4, d + .1, .6, 2, 2, True); m.face("roof", (-w, top + .6, d - .9), (0, top + 7.6, d - .9), (0, top + 7.6, -d), (-w, top + .6, -d), out=(-1, 1, 0)); m.face("roof", (w, top + .6, d - .9), (0, top + 7.6, d - .9), (0, top + 7.6, -d), (w, top + .6, -d), out=(1, 1, 0)); m.face("", (-w, top + .6, -d), (w, top + .6, -d), (0, top + 7.6, -d), out=(0, 0, -1))
    else: mansard(m, w, d, top + .6); [dormer(m, x, top + 1.1, d - .3) for x in (-3.6, 0, 3.6)]; [m.box("stone", x - .5, x + .5, top + 3, top + 6, -1.2, -.2, "d") for x in (-4.6, 4.2)]
    return m
def corner(seed, floors):                            # 10 by 10 m, with fronts to +Z and to +X and a round tower between them
    m = Facets(); g = np.random.default_rng(seed); w = 5.; top = 4.2 + F * floors; m.box("", -w, w, 0, top + .6, -w, w, "du")
    for t in (0, np.pi / 2):
        with m.at(turn=t): front(m, w - .05, w, floors, g, 3, False, t == 0)
    mansard(m, w, w, top + .6, sides=True)
    with m.at(w - .4, 0, w - .4):
        m.turned("", [(2.1, 4.6), (2.1, top + 3)], 14); m.turned("trim", [(.4, 3.0), (2.0, 4.4), (2.35, 4.7), (2.15, 4.9)], 14); [m.turned("trim", [(2.1, y), (2.4, y + .1), (2.4, y + .35), (2.1, y + .45)], 14) for y in (top + .1, top + 2.7)]
        m.turned("copper", [(2.5, top + 3.1), (2.5, top + 3.6), (2.0, top + 5), (1.0, top + 6.2), (.5, top + 6.6), (.5, top + 7.6), (.7, top + 7.8), (.1, top + 9.6), (0, top + 11.5)], 14)
        for f in range(floors):
            for a in (-.35, .785, 1.92):
                with m.at(turn=a): window(m, 0, 5.3 + F * f, 2.08, .42, 1.8, 0, g.random() < .35)
    return m

# ---- the large things of the town
def column(m, x, z, y0, h, r):
    with m.at(x, y0, z): m.box("trim", -r * 1.4, r * 1.4, 0, r * .4, -r * 1.4, r * 1.4); m.turned("trim", [(r * 1.2, r * .4), (r, r * .8), (r * .84, h - r), (r * 1.2, h - r * .5)], 14, False, lambda a, i: 1 + .035 * np.cos(a * 7)); m.box("trim", -r * 1.35, r * 1.35, h - r * .5, h, -r * 1.35, r * 1.35)
def gate():                                          # over the avenue; the road runs along Z. On its top stands a pair of scales
    m = Facets(); X = (-13.5, -8.6, -3.7, 3.7, 8.6, 13.5); [column(m, x, z, .2, 13, 1.0) for x in X for z in (-4.4, 4.4)]; [m.box("", x - .7, x + .7, .2, 13.2, -3.4, 3.4, "ud") for x in X]; m.box("stone", -15.4, 15.4, -1, .2, -6.4, 6.4)
    m.box("trim", -15.2, 15.2, 13.2, 14.4, -5.9, 5.9); m.box("", -14.9, 14.9, 14.4, 16.2, -5.6, 5.6); [m.box("trim", x - .3, x + .3, 14.4, 16.2, s * 5.6 - .15, s * 5.6 + .15) for x in np.linspace(-14.4, 14.4, 15) for s in (-1, 1)]; m.box("trim", -15.8, 15.8, 16.2, 17.1, -6.4, 6.4); m.box("", -10, 10, 17.1, 20, -4.4, 4.4); m.box("trim", -10.6, 10.6, 20, 20.7, -4.9, 4.9)
    m.turned("copper", [(2.2, 20.7), (1.4, 21.6), (.5, 22.2), (.4, 28.6), (.9, 29), (.7, 29.8), (0, 30.4)], 10); m.tube("copper", [(-6, 27, 0), (-3, 28.2, 0), (0, 28.4, 0), (3, 28.6, 0), (6, 28.2, 0)], [.18, .3, .4, .3, .18], 6)
    for s, y in ((-1, 27), (1, 28.2)): [m.tube("copper", [(s * 6, y, 0), (s * 6 + 1.6 * np.sin(a), y - 4, 1.6 * np.cos(a))], .05, 4) for a in (0, 2.1, 4.2)]
    for s, y in ((-1, 27), (1, 28.2)):
        with m.at(s * 6, y - 4.6, 0): m.turned("copper", [(.3, 0), (1.2, .15), (1.8, .6), (1.75, .7), (0, .5)], 12)
    return m
def cathedral():                                     # 34 m wide, its green dome 50 m high
    m = Facets(); m.box("stone", -17.5, 17.5, -1, 1.5, -15.5, 17); m.box("", -15.5, 15.5, 1.5, 17, -13.5, 13.5, "d"); m.box("trim", -16, 16, 16.6, 18, -14, 14); g = np.random.default_rng(4)
    for x in (-13, -8.6, 8.6, 13): column(m, x, 14.4, 1.5, 15, .8)
    q = bow(0, 4.5, 8.5, 4.5, 10); m.slab("trim", q, bow(0, 5.6, 8.5, 5.6, 10), 13.5, 15); [m.box("trim", *sorted((s * 4.5, s * 5.6)), 1.5, 8.5, 13.5, 15) for s in (-1, 1)]; m.box("door", -4.5, 4.5, 1.5, 8.5, 13.5, 13.7); m.slab("lit", [(a, 8.5) for a, _ in q], q, 13.5, 13.75)
    for t in range(4):
        with m.at(turn=t * np.pi / 2): [window(m, x, 5, 13.5 if t % 2 == 0 else 15.5, 1.1, 7, 2, True) for x in ((-10.8, 10.8) if t == 0 else (-8, 0, 8))]
    for x in (-13, 13):
        for z in (-11, 11):
            with m.at(x, 18, z): m.turned("", [(3, 0), (3, 8)], 8, True); m.turned("trim", [(3, 7.6), (3.5, 8), (3.5, 8.6)], 8, True); m.turned("copper", [(3.4, 8.6), (3.1, 10.5), (1.9, 12.6), (.6, 13.4), (.6, 14.8), (0, 17.5)], 12); m.box("dark", -.7, .7, 2, 6, 2.6, 2.9)
    m.turned("", [(11, 18), (11, 28)], 20); m.turned("trim", [(11, 27), (12, 27.6), (12, 28.6), (11, 28.8)], 20)
    for i in range(16):
        with m.at(turn=i * TAU / 16): m.box("trim", -.35, .35, 18, 27.5, 10.8, 11.7)
        with m.at(turn=(i + .5) * TAU / 16): window(m, 0, 20.5, 10.95, .8, 4.6, 0, True)
    m.turned("copper", [(11.6, 28.6), (11.4, 32), (10, 36.4), (7.2, 40.2), (3.4, 42.8), (2.2, 43.2)], 24, False, lambda a, i: 1 + .03 * np.cos(a * 12)); m.turned("trim", [(2.2, 43), (2.2, 47), (2.7, 47.3)], 10); m.turned("copper", [(2.7, 47.3), (1.8, 49.2), (.3, 50.2), (.2, 54), (0, 54)], 10); return m
def tram():
    m = Facets()
    for z in (-6.4, 6.4):
        m.box("", -1.25, 1.25, .5, 1.75, z - 5.9, z + 5.9); m.box("dark", -1.2, 1.2, 1.75, 2.8, z - 5.8, z + 5.8); [m.box("", s * 1.22 - .04, s * 1.22 + .04, 1.7, 2.9, z + u - .12, z + u + .12) for u in np.linspace(-5.8, 5.8, 8) for s in (-1, 1)]; m.box("trim", -1.25, 1.25, 2.8, 3.15, z - 5.9, z + 5.9); m.box("dark", -.7, .7, 3.15, 3.5, z - 3, z + 3); [m.box("dark", s * .75 - .1, s * .75 + .1, 0, .7, z + u - .45, z + u + .45) for u in (-4, 4) for s in (-1, 1)]
        for s in (-1, 1): m.box("lit", -.9, .9, 1.8, 2.7, z + s * 5.9 - .03, z + s * 5.9 + .03)
    m.box("dark", -.9, .9, .6, 2.8, -.6, .6); return m
def lamp(): m = Facets(); m.turned("iron", [(.32, 0), (.28, .5), (.12, .8), (.08, 4.6)], 8); m.box("iron", -.9, .9, 4.55, 4.65, -.05, .05); [m.box("iron", x - .22, x + .22, 5.25, 5.4, -.22, .22) for x in (-.8, .8)]; [m.box("glow", x - .17, x + .17, 4.7, 5.25, -.17, .17) for x in (-.8, .8)]; return m
def pillar(): m = Facets(); m.turned("", [(.85, 0), (.8, .2), (.75, 3.2)], 14); m.turned("copper", [(.95, 3.2), (.95, 3.4), (.7, 3.9), (.2, 4.2), (0, 4.7)], 14); m.turned("bill", [(.77, .7), (.77, 2.8)], 14); return m

def farblock():                                     # a whole block for the distance
    m = Facets(); m.box("", -16, 16, 0, 18.8, -16, 16, "du"); mansard(m, 16, 16, 18.8, 3.6, 2, True); g = np.random.default_rng(1)
    for t in range(4):
        with m.at(turn=t * np.pi / 2): [m.face("lit" if g.random() < .25 else "glass", (x - .7, y, 16.05), (x + .7, y, 16.05), (x + .7, y + 1.9, 16.05), (x - .7, y + 1.9, 16.05), out=(0, 0, 1)) for x in np.linspace(-14, 14, 9) for y in (1.3, 5.2, 8.7, 12.2, 15.7)]; m.box("trim", -16.3, 16.3, 18.3, 19, 16, 16.5, "b"); m.box("stone", -16.1, 16.1, 0, 4.3, 16, 16.03, "b")
    return m

# ---- the judge
def judge():
    m = Facets(); n = 84; an = np.arange(n) * TAU / n
    prof = [(0, 64), (6, 61), (16, 56), (30, 50), (48, 44), (68, 39), (90, 35), (112, 33), (132, 33), (150, 35), (163, 35), (172, 30), (179, 20), (185, 12)]
    rows = []
    for y, r in prof:
        k = 1 - y / 190; f = 1 + (.03 + .10 * k) * np.sin(an * 14 + 1.2 * np.sin(y * .02)) + .04 * k * np.sin(an * 5 + 1); sx = 1.0 + .22 * np.exp(-((y - 160) / 22) ** 2); rows.append(np.stack([r * f * sx * np.sin(an), an * 0 + y, r * f * .78 * np.cos(an)], 1))
    m.grid("", rows, True, True); m.box("plinth", -78, 78, -6, 3, -64, 62); m.box("plinth", -72, 72, 3, 7, -60, 58)
    with m.at(0, 200, 6, size=1.32):                             # the hood: turned round the way it looks, and drawn up to a point
        def lathe(part, prof):
            a = np.arange(28) * TAU / 28; m.grid(part, [np.stack([r * np.sin(a), r * np.cos(a) * np.where(np.cos(a) > 0, 1.32, 1.12) + 6 * np.clip(np.cos(a), 0, 1) ** 6 * (r / 22), a * 0 + z - 7 * np.clip(-np.cos(a), 0, 1) * (r / 22)], 1) for r, z in prof], True, True)
        lathe("", [(.1, -26), (11, -24), (19, -15), (22.5, -2), (21.5, 10), (18.5, 18)]); lathe("", [(18.5, 18), (15.5, 15)]); lathe("dark", [(15.5, 15), (13, 4), (.1, -2)])
        t = np.linspace(-1, 1, 13); x = 17.2 * t; z = 9 + 5 * (1 - t * t); lo = np.stack([x, -1.5 + 1.2 * t, z], 1); hi = np.stack([x, 4.6 + 1.2 * t, z], 1); m.grid("gold", [lo, hi], flat=True)
        a = np.linspace(1.28, TAU - 1.28, 22); m.grid("gold", [np.stack([23.8 * np.sin(a), a * 0 + v, 23.5 * np.cos(a) * 1.05 - 1], 1) for v in (-3, 5.4)], flat=True)
        [m.grid("gold", [[(s * 2 + s * 5 * k / 6 - w, 1 - 9 * k, -26 - 3 * np.sin(k * .9)) for w in (2.6, -2.6)] for k in range(7)], flat=True, turn=True) for s in (-1, 1)]
    for s, (hx, hy, hz) in zip((-1, 1), HANDS):       # the arms: wide sleeves that hang down, and a hand that holds a ring
        rows = []; p0, p1 = A(s * 24, 160, 0), A(hx - s * 15, hy + 5, hz - 4); a = np.arange(26) * TAU / 26
        for t in np.linspace(0, 1, 11): c = p0 + (p1 - p0) * t + A(0, 6 * np.sin(t * np.pi), 0); up = 16 - 4 * t; low = 19 + 20 * t ** 1.6; r = 17 - 2.0 * t; y = np.cos(a); rows.append(np.stack([a * 0 + c[0] + s * 6 * t * (y < 0) * (-y), c[1] + np.where(y > 0, y * up, y * low) * (1 + .03 * np.sin(a * 9)), c[2] + r * np.sin(a) * (1 - .15 * t * np.clip(-y, 0, 1)) * (1 + .06 * np.sin(a * 11 + t * 3))], 1))
        m.grid("", rows, True, True, turn=s > 0); end = np.array(rows[-1]); c = end.mean(0) - A(s * 9, 0, 0); [m.face("dark", end[i], end[(i + 1) % 26], c) for i in range(26)]; [m.face("dark", end[(i + 1) % 26], end[i], c) for i in range(26)]
        w = p1 + A(0, 1, 0); m.tube("skin", [w - A(s * 14, 0, 0), w, A(hx - s * 4, hy + 4.5, hz)], [6.4, 5.4, 4.6], 10); m.box("skin", hx - 6, hx + 6, hy - .5, hy + 8.5, hz - 5.5, hz + 4)
        for k in range(4): x = hx - 4.8 + 3.2 * k; m.tube("skin", [(x, hy + 7.5, hz + 3), (x, hy + 6, hz + 7), (x, hy + .5, hz + 7.6), (x, hy - 3, hz + 4.4), (x, hy - 2.4, hz + 1)], [1.7, 1.8, 1.7, 1.5, 1.1], 7)
        m.tube("skin", [(hx - s * 5, hy + 4, hz + 4), (hx - s * 7.4, hy, hz + 7), (hx - s * 4, hy - 3.6, hz + 8.6)], [2, 1.9, 1.3], 7); q = np.arange(17) * TAU / 16; m.tube("gold", [(hx + 7 * np.sin(b), hy - 5 + 7 * np.cos(b), hz + 1) for b in q], 1.2, 7)
    m.slab("trim", bow(0, 9, 26, 12, 12), bow(0, 13, 26, 17, 12), 40, 60)      # the door between the folds, as high as a house
    for s in (-1, 1): m.box("trim", *sorted((s * 9, s * 13)), 7, 26, 40, 60)
    m.box("dark", -9, 9, 7, 26, 56, 57); q = bow(0, 9, 26, 12, 12); m.slab("dark", [(x, 26) for x, _ in q], q, 56, 57)
    for i in range(14): m.box("plinth", -16 - .6 * i, 16 + .6 * i, -2, 7 - .5 * i, 58 + 1.3 * i, 59.3 + 1.3 * i, "bd")
    return m
def pan(): m = Facets(); n = 48; m.turned("", [(0, -13), (14, -12), (28, -8), (38, -2), (43, 3)], n); m.turned("rim", [(43, 3), (45, 3.4), (45, 5.4), (42.4, 5.4), (41.6, 3)], n); m.turned("in", [(41.8, 3.6), (37, -.4), (27, -5), (0, -7)][::-1], n); [m.turned("rim", [(r, y), (r + .8, y - .2), (r + 1, y + .9)], n) for r, y in ((14, -12), (28, -8))]; return m
def link(): q = np.arange(13) * TAU / 12; m = Facets(); m.tube("", [(1.5 * np.sin(a), 2.9 * np.cos(a) + (.7 if np.cos(a) > 0 else -.7), 0) for a in q], .55, 6); return m

BUILT = {"row_a": lambda: terrace(1, 4, False), "row_b": lambda: terrace(2, 4, True), "row_c": lambda: terrace(3, 3, False, True), "row_d": lambda: terrace(5, 5, True), "nook_a": lambda: corner(6, 4), "nook_b": lambda: corner(7, 5), "colgate": gate, "dom": cathedral, "tram": tram, "gaslamp": lamp, "poster": pillar, "farblock": farblock, "judge": judge, "pan": pan, "bigchain": link}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "berlin.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

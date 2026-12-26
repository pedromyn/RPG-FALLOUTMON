"""Sculpts the city of Mercy into godot/showcase/mercy.glb: round houses with curled hats, sweet-shop trees, bell lamps, moon boats, and the parts of a carousel 200 m high that gives out joy: one storey (merry, 1 across its radius and 1 high, stretched by the town), the beasts that ride on it, the bowl on its top and the laughing pearl.

Everything faces +Z and stands on y = 0. Usage: python tools/sculpt/mercy.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery, ell, cap, smin, mesh
from railtown import OUT, read
from facets import Facets, A
TAU = 2 * np.pi

# ---- houses. The names of their parts: "" wall, hat, swirl, trim, lit, glass, door, dark
def radius(prof, y): return float(np.interp(y, [p[1] for p in prof], [p[0] for p in prof]))
def port(m, prof, a, y, r, part="lit"):                 # a round window in a round wall
    R = radius(prof, y); s = (radius(prof, y + .3) - radius(prof, y - .3)) / .6
    with m.at(turn=a):
        with m.at(0, y, R - .12, lean=np.pi / 2 + np.arctan(s) * .8): m.turned("trim", [(r + .3, -.2), (r + .3, .34), (r, .34), (r, .1)], 12); m.turned(part, [(r, .18), (0, .18)], 12); m.box("trim", -.05, .05, .18, .28, -r, r, "d"); m.box("trim", -r, r, .18, .28, -.05, .05, "d")
def door(m, prof, a, w=1.0, h=2.6):
    R = radius(prof, 1.2)
    with m.at(turn=a):
        for part, k, z in (("trim", .32, .30), ("door", 0, .42)): q = [(x, y) for x, y in zip((w + k) * np.cos(np.linspace(np.pi, 0, 11)), h - w + (w + k) * np.sin(np.linspace(np.pi, 0, 11)))]; m.slab(part, [(x, 0) for x, _ in q], q, R - 1.0, R + z)
        with m.at(w * .55, 1.2, R + .5): m.turned("trim", [(0, -.14), (.14, 0), (0, .14)], 6)
        m.box("trim", -w - .7, w + .7, -.2, .22, R - 1, R + 1.3, "d")
def hat(m, y, r, h, bend, a=0., turns=2.4):
    """A pointed roof whose tip curls over; a second colour winds up around it."""
    n = 14; t = np.linspace(0, 1, n); lean = bend * t ** 2.2; R = r * (1 - t) ** .85 * (1 + .10 * np.sin(t * 9)) + .16
    pts = [A(np.sin(a) * l, y + h * u, np.cos(a) * l) for u, l in zip(t, lean)]
    curl = [pts[-1] + A(np.sin(a) * c * np.sin(q), c * (np.cos(q) - 1) * 1.0 + .0, np.cos(a) * c * np.sin(q)) for c, q in ((r * .22, k) for k in (.8, 1.7, 2.6, 3.5))]
    m.turned("hat", [(r * .92, y - .5), (r * 1.10, y - .35), (r * 1.10, y - .05), (r + .1, y + .1)], 16); m.tube("hat", pts + curl, list(R) + [.16, .15, .13, .10], 14)
    with m.at(*(curl[-1])): m.turned("trim", [(0, -.42), (.38, -.18), (.38, .18), (0, .42)], 8)
    sp = []; T = np.linspace(.02, .93, 40)
    for u in T: q = u * turns * TAU; c = np.interp(u, t, lean); k = np.interp(u, t, R) + .02; sp.append((np.sin(a) * c + k * np.cos(q), y + h * u, np.cos(a) * c + k * np.sin(q)))
    m.tube("swirl", sp, [.34 * (1 - .7 * u) * r / 4 for u in T], 5)
def bulb(r, h, waist=.80): return [(r * waist, -.3), (r * waist, 0), (r * .97, h * .22), (r * 1.03, h * .45), (r * .97, h * .70), (r * .78, h * .93), (r * .66, h)]
def puff(seed, r, h, hh, bend, wing=False):
    m = Facets(); g = np.random.default_rng(seed); p = bulb(r, h); m.turned("", p, 16); door(m, p, 0); hat(m, h, r * .92, hh, bend, g.uniform(-1, 1)); m.turned("trim", [(r * .84, -.2), (r * .86, .5), (r * .80, .5)], 16)
    for a, y, w in ((.62, .5, .62), (-.62, .5, .62), (1.5, .4, .7), (-1.5, .4, .7), (2.7, .5, .6), (0, .70, .62)): port(m, p, a + g.uniform(-.06, .06), h * y, w, "lit" if g.random() < .6 else "glass")
    if wing:                                             # a small round room on a bracket
        with m.at(r * 1.05, h * .52, .6): q = [(0, -1.6), (1.0, -1.0), (1.7, 0), (1.8, 1.2), (1.4, 2.3), (1.1, 2.6)]; m.turned("", q, 12); port(m, q, .5, .9, .5); hat(m, 2.6, 1.6, 3.2, .6, 1.2, 1.6)
    return m
def tower():                                             # three rooms on top of each other, 22 m
    m = Facets(); y = 0
    for i, (r, h, x) in enumerate(((3.9, 6.6, 0), (3.1, 5.4, .7), (2.4, 4.4, -.2))):
        with m.at(x, y, 0):
            p = bulb(r, h); m.turned("" if i % 2 == 0 else "swirl", p, 14); [port(m, p, a, h * .5, .58, "lit") for a in ((.7, -.7) if i == 0 else (0, 1.1, -1.1, 2.6))]
            if i == 0: door(m, p, 0)
            m.turned("trim", [(r * .66, h - .3), (r * .92, h - .1), (r * .92, h + .25), (r * .6, h + .3)], 14)
        y += h
    with m.at(-.2, y, 0): hat(m, .2, 2.3, 7.0, 1.6, .7)
    return m
def shell():                                             # a snail's shell to live in
    m = Facets(); q = np.linspace(0, TAU * 1.85, 34); r = 4.0 * np.exp(-q * .155); c = [(-r_ * 1.05 * np.sin(k) * .96, 4.1 + r_ * 1.05 * np.cos(k + np.pi), 1.3 * (1 - np.exp(-k * .22))) for k, r_ in zip(q, r)]
    m.tube("", c, list(r * .98), 12)
    for k in range(3, 32, 3): p = A(*c[k]); n = 13; d = A(*c[k + 1]) - A(*c[k - 1]); d /= np.linalg.norm(d); u = np.cross(d, A(0, 0, 1)); u /= np.linalg.norm(u); w = np.cross(d, u); m.tube("swirl", [p + r[k] * 1.0 * (np.cos(a) * u + np.sin(a) * w) for a in np.linspace(0, TAU, n)], .22 * r[k] / 3 + .05, 4)
    p = [(2.7, -.3), (2.8, 0), (3.0, 2.0), (2.6, 4.2), (1.8, 5.4)]
    with m.at(0, 0, 1.6): m.turned("", p, 14); door(m, p, 0); port(m, p, 0, 4.0, .5); [port(m, p, a, 2.2, .5) for a in (1.0, -1.0)]
    return m
def tree(seed):                                          # leaves like spun sugar
    m = Facets(); g = np.random.default_rng(seed); m.tube("wood", [(0, -.4, 0), (.25, 2, 0), (-.1, 4.2, .1)], [.55, .36, .26], 7); [m.tube("wood", [(0, 2.6, 0), (s * 1.0, 3.6, .3 * s), (s * 1.8, 4.6, .3 * s)], [.2, .16, .1], 5) for s in (-1, 1)]
    for x, y, z, r in ((0, 6.0, 0, 2.3), (1.9, 4.9, .4, 1.6), (-1.9, 5.0, -.3, 1.7), (.3, 5.0, 1.5, 1.5), (-.2, 7.7, -.2, 1.5)):
        k = 1 + g.uniform(-.05, .05, (6, 11))
        with m.at(x, y, z): m.turned("leaf", [(r * np.sin(a), -r * .82 * np.cos(a)) for a in np.linspace(.02, np.pi - .02, 6)], 11, False, lambda t, i: k[i])
    return m
def lamp():                                              # a stem that bows, and a bell flower with a light in it
    m = Facets(); m.tube("stem", [(0, 0, 0), (0, 3.2, 0), (.1, 4.6, 0), (.6, 5.5, 0), (1.3, 5.6, 0), (1.7, 5.1, 0)], [.16, .12, .10, .09, .08, .06], 6); m.turned("stem", [(.45, 0), (.4, .25), (.16, .5)], 8)
    with m.at(1.7, 4.0, 0): m.turned("bell", [(.75, -.1), (.55, .25), (.46, .7), (.22, 1.05), (0, 1.15)], 10, False, lambda t, i: 1 + (.16 * np.cos(5 * t) if i == 0 else 0)); m.turned("bell", [(.42, .7), (.50, .25), (.72, -.1)], 10); m.turned("glow", [(0, -.35), (.30, -.05), (.30, .2), (0, .45)], 8)
    for a in (.6, 2.8): m.tube("leaf", [(0, .3, 0), (.6 * np.cos(a), 1.0, .6 * np.sin(a)), (1.2 * np.cos(a), 1.0, 1.2 * np.sin(a))], [.05, .22, .02], 4)
    return m
def boat():                                              # a crescent, 11 m along Z
    m = Facets(); t = np.linspace(-1, 1, 17); rows = []; rim = []
    for k in t:
        w = 1.75 * np.sqrt(max(0, 1 - abs(k) ** 2.4)) + .05; a = k * 1.45; z = 5.4 * np.sin(a); keel = 4.7 - 5.4 * np.cos(a); top = 5.6 - 4.6 * np.cos(a * .93); c = [(w * np.sin(q), (keel + top) / 2 - (top - keel) / 2 * np.cos(q), z * (1 + .0 * q)) for q in np.linspace(-np.pi * .78, np.pi * .78, 11)]; rows.append(c); rim.append((c[0], c[-1]))
    m.grid("", rows); m.grid("door", rows, turn=True); [m.tube("trim", [r[i] for r in rim], .16, 5) for i in (0, 1)]; [m.box("trim", -1.5, 1.5, .9, 1.15, z - .35, z + .35) for z in (-1.8, 0, 1.8)]
    m.tube("trim", [(0, 3.2, 5.2), (0, 4.4, 4.9), (0, 4.7, 4.2)], .08, 5)
    with m.at(0, 4.0, 4.1): m.turned("glow", [(0, -.5), (.42, -.2), (.42, .2), (0, .5)], 8)
    return m
def stall():
    m = Facets(); m.turned("wood", [(1.7, 0), (1.8, 1.0), (1.9, 1.15), (0, 1.15)], 10); m.tube("wood", [(0, 0, 0), (0, 3.4, 0)], .16, 6); n = 14
    for i in range(n):
        a, b = i * TAU / n, (i + 1) * TAU / n; P = lambda r, y: [[r * np.sin(a), y, r * np.cos(a)], [r * np.sin(b), y, r * np.cos(b)]]; m.grid("roof" if i % 2 else "trim", [P(2.4, 2.3), P(2.7, 2.6), P(2.2, 3.4), P(1.2, 4.0), P(.05, 4.3)])
    for i in range(9): a = i * 2.4; x = .5 + .13 * i; m.box("fruit" if i % 2 else "glow", x * np.sin(a) - .2, x * np.sin(a) + .2, 1.15, 1.55, x * np.cos(a) - .2, x * np.cos(a) + .2, "d")
    return m
def turf():                                              # the lump of ground that came along with a house that floats
    m = Facets(); g = np.random.default_rng(4); k = 1 + g.uniform(-.10, .10, (6, 14)); m.turned("soil", [(0, -6.4), (1.6, -5.2), (3.6, -3.0), (5.6, -1.0), (6.2, -.4)], 14, False, lambda t, i: k[i]); m.turned("grass", [(6.2, -.6), (6.6, -.2), (6.2, .05), (0, .08)], 14, False, lambda t, i: k[4]); return m
def blooms():                                            # a bed of round flowers, 6 m across
    m = Facets(); g = np.random.default_rng(8)
    for i in range(20):
        a = i * 2.4; r = .62 * np.sqrt(i); h = g.uniform(.5, 1.3); x, z = r * np.sin(a), r * np.cos(a); m.tube("stem", [(x, 0, z), (x, h, z)], .045, 4)
        with m.at(x, h, z, lean=.4): m.turned(["petal", "petal2", "petal3"][i % 3], [(0, -.05), (.34, .10), (.40, .24), (.12, .20), (0, .2)], 8, False, lambda t, j: 1 + .22 * np.cos(4 * t)); m.turned("glow", [(.12, .18), (0, .32)], 6)
    return m

# ---- the carousel
def merry():
    """One storey: radius 1, height 1, the next one stands on it. The poles and beasts are placed by the town."""
    m = Facets(); n = 32; t = np.arange(n + 1) * TAU / n; ring = lambda r, y, i: [[r * np.sin(a), y, r * np.cos(a)] for a in t[i:i + 2]]
    m.turned("deck", [(1.0, 0), (1.02, .02), (1.02, .06), (.99, .075)], 48); m.turned("floor", [(.99, .075), (0, .075)], 48); m.turned("gold", [(1.02, .035), (1.035, .045), (1.02, .055)], 48)
    for i in range(n):
        p = "roof" if i % 2 else "roof2"; m.grid(p, [ring(1.04, .66, i), ring(1.03, .72, i), ring(.95, .80, i), ring(.84, .92, i), ring(.76, 1.0, i)]); a = (t[i] + t[i + 1]) / 2
        q = np.linspace(t[i], t[i + 1], 7); m.grid(p, [[[1.04 * np.sin(k), .66 - .075 * np.sin((k - t[i]) / (t[1]) * np.pi), 1.04 * np.cos(k)] for k in q], [[1.04 * np.sin(k), .67, 1.04 * np.cos(k)] for k in q]])
        with m.at(1.05 * np.sin(a), .575, 1.05 * np.cos(a)): m.turned("glow", [(0, -.016), (.016, 0), (0, .016)], 6)
    m.turned("under", [(1.03, .665), (.3, .72)][::-1], 32); m.turned("gold", [(1.04, .655), (1.055, .665), (1.055, .685), (1.04, .69)], 48)
    m.turned("wall", [(.40, .07), (.40, .72)], 16, True); m.turned("gold", [(.42, .07), (.42, .11), (.40, .12)], 16, True); m.turned("gold", [(.40, .60), (.43, .62), (.43, .66), (.40, .68)], 16, True)
    for i in range(16):
        with m.at(turn=(i + .5) * TAU / 16): R = .40 * np.cos(np.pi / 16); q = [(.052 * np.cos(k), .40 + .10 * np.sin(k)) for k in np.linspace(np.pi, 0, 9)]; m.slab("gold", [(x * 1.18, .16) for x, _ in q], [(x * 1.18, .40 + (y - .40) * 1.14) for x, y in q], R - .01, R + .008); m.slab("mirror", [(x, .18) for x, _ in q], q, R - .01, R + .012)
    return m
def smooth(f, lo, hi, h):
    v = mesh(f, lo, hi, h); return v[0], v[1], v[2]
def beast(kind):
    """Leaping beasts, about 16 m long along Z, their pole at the middle. Smooth bodies out of distances."""
    m = Facets()
    if kind == "hare":
        f = lambda p: smin(smin(smin(ell(p, (0, 8, -1), (2.3, 2.6, 4.6)), ell(p, (0, 10.6, 4.6), (1.7, 1.8, 2.1)), 1.6), cap(p, (0, 8.6, 2), (0, 10, 4), 1.6), 1.0), np.minimum(np.minimum(cap(p, (-1.3, 7, 2), (-1.4, 5.2, 6.8), 1.0, .55), cap(p, (1.3, 7, 2), (1.4, 5.8, 7.2), 1.0, .55)), np.minimum(cap(p, (-1.5, 7.2, -4), (-1.6, 4.2, -8.4), 1.5, .6), cap(p, (1.5, 7.2, -4), (1.6, 4.8, -8.8), 1.5, .6))), .8)
        g = lambda p: np.minimum(cap(p, (-.7, 12, 4), (-1.3, 16, .6), .62, .42), cap(p, (.7, 12, 4), (1.3, 16.4, 1.2), .62, .42)); m.add("", *smooth(lambda p: smin(f(p), g(p), .4), (-4, 2.5, -10), (4, 18, 9), .42)); eyes = (1.45, 11.0, 5.6)
        with m.at(0, 8.6, -5.6): m.turned("trim", [(1.2 * np.sin(a), -1.2 * np.cos(a)) for a in np.linspace(.01, np.pi - .01, 7)], 10)
    elif kind == "whale":
        f = lambda p: smin(smin(ell(p, (0, 8.6, 1.4), (3.4, 3.1, 5.8)), cap(p, (0, 9, -3), (0, 12, -8), 1.8, .6), 1.6), np.minimum(np.minimum(ell(p, (-1.7, 12.8, -8.8), (2.1, .45, 1.2)), ell(p, (1.7, 12.8, -8.8), (2.1, .45, 1.2))), np.minimum(ell(p, (-4.2, 7.4, 1.4), (2.0, .45, 1.2)), ell(p, (4.2, 7.4, 1.4), (2.0, .45, 1.2)))), .5); m.add("", *smooth(f, (-7, 4.5, -11), (7, 14.5, 8), .42)); eyes = (3.0, 8.9, 4.2); m.add("trim", *smooth(lambda p: ell(p, (0, 7.7, 1.8), (3.15, 2.5, 5.6)), (-4, 4.8, -5), (4, 11, 8), .5))
    else:
        f = lambda p: smin(smin(ell(p, (0, 8.6, 0), (2.1, 2.3, 3.7)), cap(p, (0, 9.4, 2), (0, 12.6, 4.4), 1.3, 1.0), 1.0), np.minimum(np.minimum(cap(p, (-1.4, 9.4, .4), (-7.0, 12.0, -2.6), 1.1, .35), cap(p, (1.4, 9.4, .4), (7.0, 12.0, -2.6), 1.1, .35)), cap(p, (0, 8.6, -3), (0, 10.4, -8.6), 1.0, .5)), .9); m.add("", *smooth(f, (-8, 5.5, -10), (8, 15, 7), .42)); eyes = (.92, 13.0, 4.8); m.tube("gold", [(0, 12.5, 5.0), (0, 12.2, 7.0)], [.5, .05], 6)
        for s in (-1, 1): [m.tube("trim", [(s * (2.2 + 1.5 * k), 9.6 + .7 * k, -.2 - .8 * k), (s * (2.8 + 1.7 * k), 8.0 + .8 * k, -2.6 - 1.2 * k)], [.6, .12], 5) for k in range(4)]
    for s in (-1, 1):
        with m.at(s * eyes[0], eyes[1], eyes[2]): m.turned("dark", [(0, -.42), (.36, -.2), (.36, .2), (0, .42)], 8)
    m.turned("gold", [(2.0 if kind != "whale" else 2.6, 10.3), (1.6, 11.1), (.4, 11.3)], 12); m.tube("pole", [(0, -2, 0), (0, 36, 0)], .42, 8); [m.turned("pole", [(.42, y), (.75, y + .5), (.42, y + 1)], 8) for y in (3, 20, 27)]; return m
def bowl():                                              # a cup of petals, 60 m across; it stands on the last storey
    m = Facets(); m.turned("gold", [(15, 0), (10, 2), (8, 5), (12, 8)], 24)
    for k, (r, h, n) in enumerate(((30, 20, 12), (24, 26, 12))):
        for i in range(n):
            a = (i + .5 * k) * TAU / n; rows = []
            for t in np.linspace(0, 1, 9): w = .34 * np.sin(np.pi * (.12 + .82 * t) ** 1.1) + .02; R = 9 + (r - 9) * np.sin(t * 1.75); y = 6 + h * t ** 1.5; rows.append([[R * np.sin(a + w * q) * (1 + .05 * abs(q)), y + 1.2 * abs(q) ** 2, R * np.cos(a + w * q) * (1 + .05 * abs(q))] for q in np.linspace(-1, 1, 7)])
            m.grid("petal" if k == 0 else "petal2", rows); m.grid("inner", rows, turn=True)
    return m
def pearl():                                             # it laughs. 22 m in radius, its middle at y = 0
    m = Facets(); R = 22.0; m.turned("", [(R * np.sin(a), -R * np.cos(a)) for a in np.linspace(.004, np.pi - .004, 26)], 44); on = lambda x, y, k=1.004: (lambda v: v / np.linalg.norm(v) * R * k)(A(np.sin(x) * np.cos(y), np.sin(y), np.cos(x) * np.cos(y)))
    for s in (-1, 1): m.tube("dark", [on(s * .36 + .17 * np.cos(k), .16 + .15 * np.sin(k)) for k in np.linspace(.1, np.pi - .1, 11)], [.35, .8, 1, 1.1, 1.1, 1.1, 1.1, 1.1, 1, .8, .35], 7); [m.grid("blush", [[on(s * .60 + .13 * r * np.cos(k), -.10 + .08 * r * np.sin(k), 1.006) for k in np.linspace(0, TAU, 17)[::-1]] for r in (0.01, .5, 1)][::-1])]
    n = 15; x = np.linspace(-1, 1, n); m.grid("dark", [[on(.36 * k, -.14 - q * .30 * np.sqrt(max(0, 1 - k * k)), 1.008) for k in x] for q in (1, .75, .5, .25, 0)]); m.grid("tongue", [[on(.20 * k, -.44 + .14 * q * np.sqrt(max(0, 1 - k * k)) + .03 * k * k, 1.012) for k in x] for q in (0, .5, 1)])
    return m

BUILT = {"puff_a": lambda: puff(1, 4.2, 7.4, 7.6, 1.6), "puff_b": lambda: puff(2, 4.7, 6.2, 6.2, -1.8, True), "puff_c": lambda: puff(3, 3.6, 9.4, 8.6, 2.2), "stack": tower, "shell": shell, "sugar_a": lambda: tree(1), "sugar_b": lambda: tree(5), "belllamp": lamp, "moonboat": boat, "stall": stall, "turf": turf, "blooms": blooms, "merry": merry, "hare": lambda: beast("hare"), "whale": lambda: beast("whale"), "swan": lambda: beast("swan"), "petals": bowl, "pearl": pearl}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "mercy.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

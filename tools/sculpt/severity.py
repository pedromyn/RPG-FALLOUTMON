"""Sculpts the city of Severity into godot/showcase/severity.glb: buildings in the shape of hooded giants, some with a sword before them, some that hold their robe open so that you see the house inside the house, and what stands between their feet.

Everything faces +Z and stands on y = 0. A giant is 122 m high; the game makes them smaller and larger.
Usage: python tools/sculpt/severity.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A
TAU = 2 * np.pi
PROF = [(0, 30), (5, 28.5), (13, 26.5), (24, 24), (36, 21.8), (48, 20.2), (60, 19.4), (70, 19.6), (78, 19.8), (85, 17.6), (91, 13), (96, 8)]

def robe(m, seed, wide):                             # wide: how far it is open at its foot, as an angle; 0 is shut
    g = np.random.default_rng(seed); n = 61; ph = g.uniform(0, 6, 3); rows = []
    for y, r in PROF:
        gap = wide * max(0, 1 - y / 70) ** .8; a = np.linspace(gap, TAU - gap, n); k = 1 - y / 100; near = np.exp(-(np.minimum(a, TAU - a) - gap) / .28) if wide else a * 0
        f = 1 + (.02 + .10 * k) * np.sin(a * 13 + ph[0] + 1.1 * np.sin(y * .03)) + .05 * k * np.sin(a * 5 + ph[1]) + .22 * near * k; sx = 1 + .20 * np.exp(-((y - 78) / 12) ** 2); rows.append(np.stack([r * f * sx * np.sin(a), a * 0 + y, r * f * .82 * np.cos(a)], 1))
    m.grid("", rows, False, True)
    if wide:
        for c in (0, -1): m.tube("trim", [r[c] for r in rows[:9]], [.9] * 7 + [.6, .3], 5)
    else: [m.grid("trim", [np.stack([rows[i][:, 0] * 1.02, rows[i][:, 1] + d, rows[i][:, 2] * 1.02], 1) for d in (0, 1.3)], False, True) for i in (2, 6)]
def hood(m, crest, seed=0):
    with m.at(0, 104, 3, size=.80):
        def lathe(part, prof):
            a = np.arange(26) * TAU / 26; m.grid(part, [np.stack([r * 1.12 * np.sin(a), r * np.cos(a) * np.where(np.cos(a) > 0, 1.18, 1.05), a * 0 + z - 6 * np.clip(-np.cos(a), 0, 1) * (r / 22)], 1) for r, z in prof], True, True)
        lathe("", [(.1, -25), (11, -23.5), (19, -15), (22.5, -2), (21.5, 10), (18.5, 18)]); lathe("", [(18.5, 18), (15.5, 15)]); lathe("dark", [(15.5, 15), (13, 4), (.1, -2)])
        t = np.linspace(-1, 1, 13); x = 18.6 * t; z = 9 + 5 * (1 - t * t); m.grid("slit", [np.stack([x, -1.0 + .6 * np.abs(t) + d * (1 - .5 * np.abs(t)), z], 1) for d in (-1.7, 1.7)], flat=True)
        if crest == 1:                               # horns
            for s in (-1, 1): m.tube("iron", [(s * 17, 15, -4), (s * 28, 23, -5), (s * 34, 36, -2), (s * 31, 50, 6), (s * 25, 58, 13)], [5.4, 5, 4, 2.4, .1], 8); m.tube("iron", [(s * 31, 26, -4), (s * 43, 31, 2), (s * 49, 40, 9)], [3.2, 2.2, .1], 7)
        if crest == 2:                               # a crown of blades
            for k in range(9):
                a = (k - 4) * .52; h = 30 - 3.6 * abs(k - 4); p = A(21 * np.sin(a), 17 * np.cos(a) * 1.15, -3); q = A(np.sin(a), np.cos(a), 0); u = A(np.cos(a), -np.sin(a), 0) * 3.4
                for z in (-3.6, 0): m.face("iron", p - u + A(0, 0, z), p + u + A(0, 0, z), p + q * h + A(0, 0, -2), out=(0, 0, 1 if z == 0 else -1))
                for s in (-1, 1): m.face("iron", p + s * u + A(0, 0, -3.6), p + s * u, p + q * h + A(0, 0, -2), out=tuple(s * u))
def sleeve(m, pts, r):
    pts = [A(*p) for p in pts]; m.tube("", pts, r, 14); d = pts[-1] - pts[-2]; d /= np.linalg.norm(d); m.tube("dark", [pts[-1] - d * .6, pts[-1] + d * .05], [r[-1] * .96, .1], 14); return pts[-1], d
def fist(m, p, turn=0.):
    with m.at(*p, turn=turn): m.box("skin", -3, 3, -2.6, 3, -2.6, 2.4); [m.box("skin", -2.9 + 1.5 * k, -1.6 + 1.5 * k, -2.9, 2.2, 2.2, 4.4) for k in range(4)]
def sword(m, x, z, top=62., low=-4., k=1.):          # stands on its point; its lit groove is a street of houses
    with m.at(x, 0, z):
        w = 4.6 * k; t = 1.3 * k
        for s in (-1, 1): m.face("steel", (0, top, s * t), (s * w, top, 0), (s * w, low + 9, 0), (0, low, s * t * .2), out=(s, 0, s)); m.face("steel", (0, top, s * t), (-s * w, top, 0), (-s * w, low + 9, 0), (0, low, s * t * .2), out=(-s, 0, s)); [m.box("lit", -.7 * k, .7 * k, y, y + 2.3, *sorted((s * t * .9, s * (t + .12)))) for y in np.arange(low + 16, top - 4, 3.4)]
        m.slab("iron", [(-13 * k, top + 3.4), (-6 * k, top + .4), (0, top - 1.6), (6 * k, top + .4), (13 * k, top + 3.4)], [(-14 * k, top + 6.4), (-6 * k, top + 3.6), (0, top + 3.4), (6 * k, top + 3.6), (14 * k, top + 6.4)], -2 * k, 2 * k); m.tube("dark", [(0, top + 3, 0), (0, top + 18 * k, 0)], 1.5 * k, 8); m.turned("iron", [(.1, top + 17 * k), (3 * k, top + 19 * k), (3 * k, top + 21.6 * k), (.1, top + 24 * k)], 8, True)
def guard(seed, crest):                              # shut, with both hands on a sword
    m = Facets(); robe(m, seed, 0); hood(m, crest); sword(m, 0, 33, 50.)
    for s in (-1, 1): sleeve(m, [(s * 17, 81, 2), (s * 27, 70, 11), (s * 25, 61, 21), (s * 10, 60, 30)], [8, 8.6, 9, 9.6]); fist(m, (s * 3.2, 61 + s, 33), -s * .5)
    return m
def keeper(seed, crest):                             # holds its robe open
    m = Facets(); robe(m, seed, 1.12); hood(m, crest)
    for s in (-1, 1): p, d = sleeve(m, [(s * 17, 81, 2), (s * 32, 70, 8), (s * 36, 57, 16), (s * 32, 45, 23)], [8, 8.6, 8.4, 9]); fist(m, (s * 30.5, 41, 24.5), s * .3)
    m.turned("floor", [(.1, .4), (24, .4)][::-1], 28); [m.turned("trim", [(19.2, y), (18, y + .2)], 28) for y in (24, 48)]; return m
def far(crest): m = Facets(); robe(m, 3, 0); hood(m, crest); return m

# ---- between their feet
def nest(seed, w, h, deep=4):                        # a house in a house in a house
    m = Facets(); g = np.random.default_rng(seed); z = 4.; shape = lambda a, b, c: [(-a, 0), (-a, b), (0, b + c), (a, b), (a, 0)]
    m.box("", -w, w, 0, h, -4, -2.6); [m.box("", *sorted((s * w, s * (w - .7))), 0, h, -2.6, 4, "f") for s in (-1, 1)]; [m.face("roof", (s * (w + .6), h - .5, 4.5), (0, h + w * .8 + .4, 4.5), (0, h + w * .8 + .4, -4.3), (s * (w + .6), h - .5, -4.3), out=(s, 1, 0)) for s in (-1, 1)]; m.face("", (-w, h, -4), (w, h, -4), (0, h + w * .8, -4), out=(0, 0, -1))
    a, b, c = w, h, w * .8
    for k in range(deep):
        q = .70 if k < deep - 1 else .45; a1, b1 = a * q, b * (q + .03); m.slab(["", "wall2", "wall3", ""][k % 4], shape(a1, b1, a1 * .8), shape(a, b, c), z - 1.0, z); m.slab("trim", shape(a1 - .01, b1, a1 * .8), shape(a1 + .22, b1 + .1, a1 * .8 + .2), z, z + .2); u = (a + a1) / 2; j = (a - a1)
        if j > 1.0:
            for s in (-1, 1): [m.box("lit" if g.random() < .62 else "dark", s * u - j * .22, s * u + j * .22, y, y + min(1.5, j), z, z + .06, "b") for y in np.arange(1.4, b1 - 1, 2.9)]
        [m.box("lit" if g.random() < .7 else "dark", x - .28, x + .28, b1 + a1 * .8 * (1 - abs(x) / a1) + (b - b1) * .42, b1 + a1 * .8 * (1 - abs(x) / a1) + (b - b1) * .42 + 1.0, z, z + .06, "b") for x in np.linspace(-a1 * .7, a1 * .7, max(1, int(a1)))] if b - b1 > 2 else None
        if k: m.slab("roof", shape(a + .05, b, c), shape(a + .4, b + .15, c + .35), z - 1.2, z + .35)
        a, b, c = a1 * .97, b1 * .97, a1 * .78; z -= 1.55
    m.box("glow", -a, a, 0, b + c, z + .4, z + .5, "b"); m.box("stone", -w * .7, w * .7, 0, .16, 4, 5.4, "b"); return m
def cage():                                          # 8 m wide, its floor at y = 0, its hook at y = 12
    m = Facets(); m.turned("", [(.1, -.5), (3.8, -.5), (4.1, 0), (3.8, .2), (.1, .2)], 16, True); [m.tube("", [(3.9 * np.sin(a), 0, 3.9 * np.cos(a)), (4.0 * np.sin(a), 5.6, 4.0 * np.cos(a)), (3.0 * np.sin(a), 8.4, 3.0 * np.cos(a)), (.3 * np.sin(a), 10.2, .3 * np.cos(a))], .15, 4) for a in np.arange(12) * TAU / 12]
    [m.turned("", [(r, y - .2), (r + .3, y), (r, y + .2)], 16, True) for y, r in ((3, 4), (5.7, 4), (8.3, 3))]; m.turned("", [(.2, 9.8), (.9, 10.4), (.5, 11.2), (.1, 12.2)], 8); [m.tube("", [(4 * np.sin(a), -.3, 4 * np.cos(a)), (4.9 * np.sin(a), -1.9, 4.9 * np.cos(a))], [.35, .02], 5) for a in np.arange(8) * TAU / 8]; return m
def pit():                                           # sunk in the ground: steps from 38 m down to a floor 31 m from the middle, at y = -4.8
    m = Facets(); p = [(31, -4.8)]; [p.extend([(31 + 1.6 * k, -4.8 + 1.2 * (k + 1)), (32.6 + 1.6 * k, -4.8 + 1.2 * (k + 1))]) for k in range(4)]; m.turned("", p, 64, True, None)
    for k in range(16):
        a = k * TAU / 16 + TAU / 32
        with m.at(39 * np.sin(a), 0, 39 * np.cos(a), a): m.box("iron", -.8, .8, -1, 2.2, -.8, .8); [m.face("iron", *q, out=o) for q, o in ((((-.8, 2.2, .8), (.8, 2.2, .8), (0, 7, -2.4)), (0, 0, 1)), (((-.8, 2.2, -.8), (.8, 2.2, -.8), (0, 7, -2.4)), (0, 0, -1)), (((-.8, 2.2, -.8), (-.8, 2.2, .8), (0, 7, -2.4)), (-1, 0, 0)), (((.8, 2.2, -.8), (.8, 2.2, .8), (0, 7, -2.4)), (1, 0, 0)))]
    return m
def brazier(): m = Facets(); [m.tube("iron", [(1.0 * np.sin(a), 0, np.cos(a)), (.35 * np.sin(a), 1.4, .35 * np.cos(a)), (1.1 * np.sin(a), 2.9, 1.1 * np.cos(a))], .12, 5) for a in (0, TAU / 3, 2 * TAU / 3)]; m.turned("iron", [(.4, 1.9), (1.0, 2.3), (1.2, 2.8), (1.0, 2.7)], 10); [m.turned(p, [(.8 * k, 2.6), (.75 * k, 3.1), (.35 * k, 3.9), (0, 2.4 + 2.4 * k)], 7, True, None, k) for p, k in (("fire", 1.), ("glow", .6))]; return m
def banner():                                        # 5 by 24 m, hangs from y = 0; three cuts of a claw are its sign
    m = Facets(); ys = np.linspace(0, -22, 9); f = lambda x, y: (x, y, .35 * np.sin(y * .5) * (-y / 22))
    for a, b in zip(ys, ys[1:]): m.face("", f(-2.5, b), f(2.5, b), f(2.5, a), f(-2.5, a), out=(0, 0, 1)); m.face("", f(-2.5, b), f(2.5, b), f(2.5, a), f(-2.5, a), out=(0, 0, -1))
    m.face("", (-2.5, -22, 0), (0, -22, 0), (-1.6, -25, 0), out=(0, 0, 1)); m.face("", (0, -22, 0), (2.5, -22, 0), (1.4, -24, 0), out=(0, 0, 1)); m.box("iron", -3, 3, -.2, .2, -.2, .2)
    for k in range(3): x = -1.2 + 1.2 * k; m.face("mark", (x - .15, -12.5 + .6 * k, .75), (x + .55, -9 + .5 * k, .75), (x + .9, -5 + .4 * k, .75), (x + .2, -9 + .5 * k, .75), out=(0, 0, 1))
    return m
def spike():                                         # what bars a street
    m = Facets()
    for a, l in ((0, .9), (2.1, .8), (4.2, .95)): d = A(np.sin(a) * np.sin(l), np.cos(l), np.cos(a) * np.sin(l)); m.tube("", [d * -1.4 + A(0, .9, 0), d * 3.2 + A(0, .9, 0)], [.42, .02], 4)
    return m

BUILT = {"guard_a": lambda: guard(1, 0), "guard_b": lambda: guard(2, 1), "guard_c": lambda: guard(5, 2), "keeper_a": lambda: keeper(3, 1), "keeper_b": lambda: keeper(4, 2), "keeper_c": lambda: keeper(6, 0), "farone_a": lambda: far(0), "farone_b": lambda: far(1), "farone_c": lambda: far(2), "nest_a": lambda: nest(1, 6, 10), "nest_b": lambda: nest(2, 5, 14), "nest_c": lambda: nest(3, 7.5, 13), "nest_d": lambda: nest(4, 4, 8, 3), "cage": cage, "pit": pit, "brazier": brazier, "warflag": banner, "spike": spike}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "severity.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

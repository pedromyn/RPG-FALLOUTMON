"""Sculpts Hong Kong, the eighth city, into godot/showcase/hongkong.glb: fronts of flats, 40 by 40 m, of which a cube 200 m wide is put together like a puzzle, with bamboo scaffolding; and a harbour village on stilts with its junks.

Everything faces +Z and stands on y = 0; fronts have their middle at x = 0 and their foot at y = 0.
Usage: python tools/sculpt/hongkong.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A, bow
from kyoto import hip, gable
TAU = 2 * np.pi
S = 40.                                              # one piece of the cube

# ---- the cube
def flats(seed):
    """8 floors with 5 flats each, all of them built on to by the people in them."""
    m = Facets(); g = np.random.default_rng(seed); w, h = 7.2, 4.5; col = [["", "wall2", "wall3"][g.integers(0, 3)] for _ in range(5)]
    for i in range(5):
        x = (i - 2) * w; m.box(col[i], x - w / 2, x + w / 2, 2, 38, 0, .5, "bud"); m.box("dark", x + w / 2 - .12, x + w / 2 + .12, 2, 38, .5, .9, "bud")
        for f in range(8):
            y = 2 + h * f; kind = g.integers(0, 6); m.box("trim", x - w / 2, x + w / 2, y - .15, y + .2, .5, .95, "blr")
            if kind < 2:                             # a balcony, with washing or plants
                m.box("dark", x - 2.7, x + 2.7, y + .3, y + 3.7, .5, .55, "bdulr"); m.face("lit" if g.random() < .45 else "glass", (x - 2.4, y + .4, .6), (x - .3, y + .4, .6), (x - .3, y + 3.2, .6), (x - 2.4, y + 3.2, .6), out=(0, 0, 1)); m.box("trim", x - 3, x + 3, y, y + .3, .5, 2.6, "b"); m.box("rail", x - 3, x + 3, y + .3, y + 1.35, 2.45, 2.6); [m.box("rail", x + s * 2.95 - .07, x + s * 2.95 + .07, y + .3, y + 1.35, .6, 2.5, "bf") for s in (-1, 1)]
                if kind: [m.box(["cloth", "cloth2", "cloth3"][g.integers(0, 3)], x - 2.6 + 1.05 * k, x - 1.8 + 1.05 * k, y + 3.6 - g.uniform(1.2, 1.9), y + 3.6, 2.9, 2.96) for k in range(5)]; m.box("bamboo", x - 2.9, x + 2.9, y + 3.6, y + 3.7, 2.86, 2.98)
                else: [m.box("leaf", x - 2.5 + 1.2 * k, x - 1.6 + 1.2 * k, y + 1.3, y + 1.8 + g.uniform(0, .7), 2.0, 2.9) for k in range(5)]
            elif kind < 4:                           # a cage of windows that sticks out, under a sheet of tin
                d = 1.5 + .5 * g.random(); m.box(["wall2", "wall3", ""][g.integers(0, 3)], x - 2.5, x + 2.5, y + .5, y + 1.6, .5, d, "b"); m.box("lit" if g.random() < .5 else "glass", x - 2.4, x + 2.4, y + 1.6, y + 3.3, .5, d - .08, "bud"); [m.box("rail", x - 2.5 + 1.25 * k - .08, x - 2.5 + 1.25 * k + .08, y + 1.6, y + 3.3, d - .12, d + .02, "bud") for k in range(5)]; m.face("tin" if kind == 2 else "tin2", (x - 2.9, y + 3.2, d + .9), (x + 2.9, y + 3.2, d + .9), (x + 2.9, y + 3.9, .5), (x - 2.9, y + 3.9, .5), out=(0, 1, 1))
            else:                                    # two windows and a box
                for u in (-1.6, 1.4): m.box("trim", x + u - .95, x + u + .95, y + .95, y + 3.05, .5, .68, "b"); m.face("lit" if g.random() < .35 else "glass", (x + u - .78, y + 1.1, .7), (x + u + .78, y + 1.1, .7), (x + u + .78, y + 2.9, .7), (x + u - .78, y + 2.9, .7), out=(0, 0, 1)); m.box("trim", x + u - .06, x + u + .06, y + 1.1, y + 2.9, .68, .78, "bud")
                m.box("rail", x - 2.4, x - 1.2, y + .2, y + .85, .5, 1.3, "b") if kind == 4 else m.face("tin", (x - 2.8, y + 3.2, 1.7), (x + 2.6, y + 3.2, 1.7), (x + 2.6, y + 3.7, .5), (x - 2.8, y + 3.7, .5), out=(0, 1, 1))
    for i in range(4): x = (i - 1.5) * w + .5; m.box("dark", x - .14, x + .14, 2, 38, .5, .85, "bud") if g.random() < .7 else None
    return m
def frame():                                         # the edges of a piece, by which you see that it is one; its middle is at the origin
    m = Facets(); h = S / 2; t = 1.15
    for a in (-1, 1):
        for b in (-1, 1): p, q = sorted((a * h, a * (h - 2 * t))); r, s = sorted((b * h, b * (h - 2 * t))); m.box("", p, q, -h, h, r, s, "ud"); m.box("", -h, h, p, q, r, s, "lr"); m.box("", p, q, r, s, -h, h, "bf")
    for a in (-1, 1):
        for b in (-1, 1):
            for c in (-1, 1): m.box("gold", *sorted((a * (h + .25), a * (h - 3.4))), *sorted((b * (h + .25), b * (h - 3.4))), *sorted((c * (h + .25), c * (h - 3.4))))
    return m
def core(): m = Facets(); h = S / 2 - .1; m.box("", -h, h, -h, h, -h, h); return m
def under():                                         # the bare side of a piece that is seen from below: beams, and the groove in which it slides
    m = Facets(); [m.box("", -17.5, 17.5, -.8, 0, z - .6, z + .6, "u") for z in np.linspace(-16, 16, 9)]; [m.box("gold", x - .9, x + .9, -1.3, 0, -17.5, 17.5, "u") for x in (-8, 8)]; return m
def bamboo():                                        # scaffolding in front of a piece
    m = Facets(); g = np.random.default_rng(9)
    for z in (3.4, 5.2): [m.tube("", [(x + g.uniform(-.2, .2), -2, z), (x + g.uniform(-.3, .3), 42 + g.uniform(-1, 3), z)], .16, 4) for x in np.linspace(-20, 20, 9)]
    for y in np.arange(1, 42, 4.5): m.tube("", [(-21.5, y + g.uniform(-.2, .2), 5.35), (21.5, y + g.uniform(-.2, .2), 5.35)], .15, 4); [m.tube("", [(x, y, 2.8), (x, y, 6)], .11, 4) for x in np.linspace(-20, 20, 9)[::2]]
    [m.tube("", [(-20 + 10 * k, 1 + 9 * k, 5.5), (-10 + 10 * k, 10 + 9 * k, 5.5)], .14, 4) for k in range(4)]; [m.tube("", [(20 - 10 * k, 1 + 9 * k, 5.6), (10 - 10 * k, 10 + 9 * k, 5.6)], .14, 4) for k in range(4)]; [m.box("plank", x, x + 9.6, y + .1, y + .25, 3.4, 5.2) for x, y in ((-20, 5.5), (0, 10), (10, 14.5), (-10, 19), (0, 23.5), (-20, 28), (10, 32.5))]; [m.box("net", x, x + 9.9, y, y + 8.9, 5.6, 5.64) for x, y in ((-10, 10), (10, 23.5), (-20, 28))]; return m
def skybridge():                                     # 40 m long along X, with a roof
    m = Facets(); m.box("wood", -20, 20, -.4, 0, -2, 2); [m.box("red", x - .16, x + .16, 0, 3.4, s * 1.85 - .16, s * 1.85 + .16) for x in np.linspace(-19.5, 19.5, 10) for s in (-1, 1)]; [m.box("red", -20, 20, h, h + .14, s * 1.85 - .07, s * 1.85 + .07) for s in (-1, 1) for h in (.6, 1.1)]
    for t in (0, np.pi):
        with m.at(turn=t): m.tiled("roof", (-20, 3.2, 2.8), (20, 3.2, 2.8), (0, 1.3, -2.8), .8, 1.5, .10)
    m.box("roof2", -20.1, 20.1, 4.45, 4.75, -.2, .2); [m.tube("red", [(x, -.4, 0), (x * .62, -5.5, 0)], .25, 5) for x in (-15, 15)]; return m

# ---- old houses
def shrine(w, d, floors, red=True):                  # a hall with a green roof that swings up
    m = Facets(); p = "red" if red else "wood"; m.box("stone", -w - 1, w + 1, -1, .5, -d - 1, d + 1); y = .5
    for f in range(floors):
        k = 1 - .16 * f; a, b = w * k, d * k; m.box("", -a, a, y, y + 4, -b, b, "du")
        for t in range(4):
            u, v = (a, b) if t % 2 == 0 else (b, a)
            with m.at(turn=t * np.pi / 2):
                c = max(2, round(u / 1.4)); xs = np.linspace(-u, u, c + 1); [m.box(p, x - .2, x + .2, y, y + 4, v - .1, v + .25, "bud") for x in xs]; m.box(p, -u - .2, u + .2, y + 3.6, y + 4.1, v - .1, v + .35, "b")
                for i in range(c):
                    x0, x1 = xs[i] + .35, xs[i + 1] - .35
                    if t == 0 and i == c // 2 and f == 0: m.box("dark", x0, x1, y, y + 3.2, v, v + .06, "bd"); continue
                    m.face("lit", (x0, y + .9, v + .05), (x1, y + .9, v + .05), (x1, y + 3.2, v + .05), (x0, y + 3.2, v + .05), out=(0, 0, 1)); [m.box(p, x - .05, x + .05, y + .9, y + 3.2, v + .04, v + .16, "bud") for x in np.linspace(x0, x1, 4)]
        last = f == floors - 1; hip(m, a + 1.9, b + 1.9, y + 4.1, a * .72 if last else a * .8, .15 if last else b * .8, y + (4.1 + .62 * b + 1.2 if last else 5.6), 1.15, (a, b), .62, 4, .2, p); y += 5.1
    top = y - 5.1 + 4.1 + .62 * b + 1.2; m.box("roof2", -a * .74, a * .74, top - .1, top + .55, -.24, .24); [m.tube("gold", [(s * a * .72, top + .3, 0), (s * a * .84, top + 1.2, 0), (s * a * .74, top + 2, 0)], [.3, .24, .04], 5) for s in (-1, 1)]; m.turned("gold", [(.3, top + .5), (.42, top + .9), (.16, top + 1.3), (0, top + 1.9)], 8); return m
def stilt(w, seed):                                  # a wooden house over the water
    m = Facets(); g = np.random.default_rng(seed); [m.box("pole", x - .14, x + .14, -5, 1.2, z - .14, z + .14, "ud") for x in np.linspace(-w, w, 4) for z in (-3, 0, 3, 4.6)]; m.box("wood", -w - .4, w + .4, .9, 1.2, -3.4, 5); m.box("", -w, w, 1.2, 4.3, -3.2, 3, "du"); [m.box("wood", x - .1, x + .1, 1.2, 4.3, s * 3.1 - .1 - .05 * (s < 0), s * 3.1, "ud") for x in np.linspace(-w, w, max(3, int(w * 1.1))) for s in (-1, 1)]
    dx = g.uniform(-.4, .4) * w; m.box("dark", dx - .8, dx + .8, 1.2, 3.5, 3, 3.08, "bd"); [(m.face("lit", (a, 2.0, 3.05), (b, 2.0, 3.05), (b, 3.5, 3.05), (a, 3.5, 3.05), out=(0, 0, 1)), [m.box("wood", x - .04, x + .04, 2, 3.5, 3.04, 3.14, "bud") for x in np.linspace(a, b, 5)]) for a, b in ((-w + .5, dx - 1.2), (dx + 1.2, w - .5)) if b - a > .8]
    [m.box("wood", -w - .3, w + .3, h, h + .1, 4.8, 4.9) for h in (1.7, 2.1)] if seed % 2 else [m.box("cloth" if k % 2 else "cloth2", -w + .3 + 1.1 * k, -w + 1.1 + 1.1 * k, 2.4, 3.8, 4.6, 4.65) for k in range(int(w * 1.6))]
    with m.at(0, 0, -.1): gable(m, w, 3.1, 4.3, 1.9, .9, .5)
    for u in (-w + .5, w - .5):
        with m.at(u, 3.1, 4.2): m.turned("lamp", [(.12, -.36), (.32, -.2), (.36, 0), (.32, .2), (.12, .36)], 8)
    return m
def junk():                                          # 26 m long along Z, with three red sails of cloth and battens
    m = Facets(); n = 11; rows = []; z = np.linspace(-12, 13, n)
    for i, k in enumerate(np.linspace(-1, 1, n)):
        w = 3.3 * (1 - .75 * max(k, 0) ** 2.6 - .2 * max(-k, 0) ** 3); top = 2.2 + 2.3 * max(-k, 0) ** 2 + 1.9 * max(k, 0) ** 2.4; bot = -1.6 + 2.0 * abs(k) ** 3; rows.append([(-w, top, z[i]), (-w * .96, top * .4, z[i]), (-w * .55, bot, z[i]), (w * .55, bot, z[i]), (w * .96, top * .4, z[i]), (w, top, z[i])])
    R = np.array(rows, float)
    for i in range(n - 1):
        for j in range(5): m.face("band" if j in (0, 4) else "", *[tuple(v) for v in (R[i, j], R[i + 1, j], R[i + 1, j + 1], R[i, j + 1])], out=(np.sign(j - 2) * 1., -.6 if j == 2 else 0, 0))
        m.face("deck", *[tuple(v) for v in (R[i, 0] - A(0, .5, 0), R[i + 1, 0] - A(0, .5, 0), R[i + 1, 5] - A(0, .5, 0), R[i, 5] - A(0, .5, 0))], out=(0, 1, 0)); [m.tube("trim", [R[i, j], R[i + 1, j]], .16, 5) for j in (0, 5)]
    for i, o in ((0, -1), (n - 1, 1)): m.face("band", *[tuple(v) for v in R[i]], out=(0, 0, o))
    m.box("cabin", -2.1, 2.1, 2.4, 5.4, -10.4, -5.6); m.box("lit", -1.5, 1.5, 3.4, 4.6, -10.5, -5.5); m.face("tile", (-2.7, 5.2, -11), (-2.7, 5.2, -5), (0, 6.4, -5), (0, 6.4, -11), out=(-1, 1, 0)); m.face("tile", (2.7, 5.2, -11), (2.7, 5.2, -5), (0, 6.4, -5), (0, 6.4, -11), out=(1, 1, 0))
    for mz, H, W in ((8.4, 12, 3.6), (.6, 18, 5.4), (-8, 10, 3)):
        m.tube("trim", [(0, 1, mz), (0, H + 3, mz + .4)], [.3, .12], 7); k = 7; e = lambda t: (-W * .42 - .25 * np.sin(t * 3.1), W * (1.0 + .16 * np.sin(t * np.pi)) * (1 - .42 * max(0, t - .55) / .45))
        for i in range(k):
            t0, t1 = i / k, (i + 1) / k; (a0, b0), (a1, b1) = e(t0), e(t1); y0, y1 = 3.2 + H * t0, 3.2 + H * t1; d = lambda u, y: (.35 + .1 * u, y + .34 * u * .6, mz + u)
            for o in (1, -1): m.face("sail", d(a0, y0), d(b0, y0), d(b1, y1 - .08), d(a1, y1 - .08), out=(o, 0, 0))
            m.tube("trim", [d(a1 - .2, y1), d(b1 + .2, y1)], .09, 4)
    return m
def sampan():
    m = Facets(); z = np.linspace(-4, 4, 9); lift = .7 * np.abs(z / 4) ** 2.5
    with m.at(turn=-np.pi / 2): m.slab("", list(zip(z, -.35 + lift)), list(zip(z, .5 + lift)), -.85, .85); m.slab("deck", list(zip(z, .42 + lift)), list(zip(z, .54 + lift)), -.75, .75)
    q = bow(0, .95, .5, 1.25, 8); m.slab("mat", q, [(x * 1.06, y + .08) for x, y in q], -1.9, 1.3); m.tube("deck", [(.3, 3.2, -4.6), (.6, -.6, -3)], .05, 4); return m
def paifang():                                       # the gate to the harbour, 18 m wide
    m = Facets()
    for x in (-8.4, -4, 4, 8.4): m.box("stone", x - .8, x + .8, 0, 1.4, -1.1, 1.1); m.box("red", x - .42, x + .42, 1.4, 10.5 if abs(x) < 5 else 8, -.42, .42, "ud")
    m.box("green", -4, 4, 7.4, 8.4, -.3, .3); m.box("gold", -2, 2, 8.6, 10.2, -.2, .35); m.box("red", -4, 4, 10.2, 10.8, -.4, .4); [m.box("green", *sorted((s * 4, s * 8.4)), 5.6, 6.5, -.3, .3) for s in (-1, 1)]; hip(m, 5.6, 1.9, 10.8, 4.2, .1, 13.2, 1.1, (4, .5), .6, 3, .18, "red")
    for s in (-1, 1):
        with m.at(s * 6.4): hip(m, 3.2, 1.7, 8, 2.2, .1, 9.9, .8, (2.2, .5), .6, 3, .16, "red")
    m.box("roof2", -4.3, 4.3, 13.1, 13.7, -.2, .2); return m
def lamps(): m = Facets(); [m.turned("lamp", [(.12, -k - .42), (.36, -k - .26), (.42, -k), (.36, -k + .26), (.12, -k + .42)], 8) for k in range(3)]; m.tube("dark", [(0, .9, 0), (0, -2.9, 0)], .03, 4); return m
def pier(): m = Facets(); [m.box("", -4 + .8 * i + .03, -3.23 + .8 * i, .9, 1.1, -2.4, 2.4) for i in range(10)]; [m.box("pole", x - .16, x + .16, -5, 1.0, z - .16, z + .16) for x in (-3.4, 3.4) for z in (-2.1, 2.1)]; return m

BUILT = {**{"flats_" + k: (lambda i=i: flats(i + 1)) for i, k in enumerate("abcd")}, "frame": frame, "core": core, "belly": under, "scaffold": bamboo, "skybridge": skybridge, "shrine_a": lambda: shrine(4.6, 3.6, 1), "shrine_b": lambda: shrine(5.4, 4.6, 2, False), "crownhall": lambda: shrine(9, 8, 4), "stilt_a": lambda: stilt(3.4, 1), "stilt_b": lambda: stilt(4.8, 2), "stilt_c": lambda: stilt(4.0, 3), "junk": junk, "sampan": sampan, "paifang": paifang, "redlamps": lamps, "pier8": pier}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "hongkong.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

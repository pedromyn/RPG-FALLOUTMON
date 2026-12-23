"""Sculpts the two ruined ages of Istanbul into godot/showcase/eras.glb: the old city in carved stone, the city that is still to come in white shells, and things that are both at once.

Everything faces +Z and stands on y = 0. Names: old_* and new_* for the two ages, mix_* for what is torn between them (old at -X, new at +X).
Usage: python tools/sculpt/eras.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, bow, A
from frost import torn
TAU = 2 * np.pi
SIDES = lambda W, D: ((0, W, D), (TAU / 2, W, D), (TAU / 4, D, W), (-TAU / 4, D, W))
def ragged(p, k=1.): return k * (.55 * np.sin(p[..., 0] * 1.3 / k + p[..., 2] * 1.1 / k) + .4 * np.sin(p[..., 0] * 2.9 / k - p[..., 2] * 2.3 / k + p[..., 1] / k) + .25 * np.sin(p[..., 2] * 5.7 / k + p[..., 0] * 4.1 / k))

# ---- the old age
def ivy(m, x, y, z, long, wide, g, out=(0, 0, 1)):
    """Leaves that hang down a wall from (x, y, z)."""
    n = max(4, int(long * wide * 1.6)); o = A(*out); s = np.cross(A(0, 1, 0), o)
    for i in range(n):
        t = g.uniform() ** .8; c = A(x, y, z) + s * g.uniform(-wide, wide) * (1 - .7 * t) - A(0, long * t, 0) + o * g.uniform(.08, .35); r = g.uniform(.35, .75); a = g.uniform(0, 6)
        m.face("ivy", *[c + s * r * np.cos(b + a) + A(0, 1, 0) * r * np.sin(b + a) * 1.2 + o * .28 * np.cos(2 * (b + a)) for b in (0, 1.26, 2.5, 3.8, 5.0)], out=out)
def rubble(m, part, n, R, g, size=.8, hole=0.):
    for i in range(n):
        a = g.uniform(0, TAU); r = hole + (R - hole) * np.sqrt(g.uniform()); k = size * g.uniform(.4, 1.2)
        with m.at(r * np.sin(a), k * .25, r * np.cos(a), g.uniform(0, 6), g.uniform(-.5, .5), g.uniform(-.5, .5)): m.box(part, -k * .7, k * .7, -k * .4, k * .4, -k * .5, k * .5)
def oldhouse(W, D, floors, tall, seed, whole=False):
    m = Facets(); g = np.random.default_rng(seed); H = floors * tall
    for t, a, c in SIDES(W, D):
        with m.at(turn=t):
            n = max(1, round(a / 1.25)); xs = np.linspace(-a, a, n * 2 + 1)[1::2]
            for i in range(floors):
                y = i * tall; door = i == 0 and t == 0; m.pierced("", -a, a, y - (3 if i == 0 else 0), y + tall, [(x, .62 if not (door and x == xs[len(xs) // 2]) else .85, y + (0 if door and x == xs[len(xs) // 2] else .9), y + tall * .58, .5) for x in xs], c - .55, c)
                m.box("trim", -a - .14, a + .14, y + tall - .22, y + tall + .06, c - .1, c + .18, "")
                for x in xs: m.slab("trim", bow(x, .62, y + tall * .58, .5, 6), bow(x, .84, y + tall * .58, .74, 6), c - .02, c + .10, False)
            for k in (-1, 1): m.box("trim", *sorted((k * a, k * (a - .5))), -3, H, c - .02, c + .12)
    for i in range(1, floors): m.box("in", -W + .5, W - .5, i * tall - .2, i * tall, -D + .5, D - .5)
    m.box("in", -W + .5, W - .5, -.1, .02, -D + .5, D - .5)
    if whole: m.turned("tile", [(W * 1.0, H), (W * .96, H + W * .4), (W * .74, H + W * .78), (W * .4, H + W * 1.0), (.1, H + W * 1.08)], 16, True); m.turned("trim", [(W * 1.06, H - .1), (W * 1.06, H + .35), (W * .96, H + .4)], 16, True)
    b = g.uniform(-.5, .5, 2); top = H * .74 if not whole else H + W * .55; f = lambda p: top + 1.4 * (b[0] * p[..., 0] + b[1] * p[..., 2]) + 1.5 * ragged(p) - p[..., 1]; m = torn(m, f)
    for t, a, c in SIDES(W, D):
        for q in range(2):
            x = g.uniform(-a, a) * .8; d, s = np.cos(t), np.sin(t); px, pz = x * d + c * s, -x * s + c * d; y = min(top + 1.4 * (b[0] * px + b[1] * pz) - .3, H + .2); ivy(m, px, y, pz, g.uniform(2, max(2.5, y * .8)), g.uniform(.6, 1.3), g, (s, 0, d))
    rubble(m, "", 12, W + 2.6, g, .9, W * .6); return m
def column(h=11, broke=.7, seed=1):
    m = Facets(); g = np.random.default_rng(seed); m.box("trim", -1.3, 1.3, -2, .6, -1.3, 1.3); m.turned("trim", [(1.15, .6), (1.2, .9), (.95, 1.2)], 14, True); m.turned("", [(.92, 1.2), (.90, h * .5), (.78, h)], 14, True, lambda a, i: 1 - .07 * (np.arange(14) % 2)); m.turned("trim", [(.8, h), (1.25, h + .9)], 14, True); m.box("trim", -1.35, 1.35, h + .9, h + 1.4, -1.35, 1.35)
    if broke < 1: m = torn(m, lambda p: h * broke + .8 * p[..., 0] + .5 * ragged(p) - p[..., 1], .5)
    ivy(m, 0, h * min(broke, .95), .8, h * .4, .7, g); return m
def aqueduct(seed):                                  # 12 m along X, two storeys, 30 m to its top; it carries the old half of the great bridge
    m = Facets(); g = np.random.default_rng(seed)
    for y0, y1, w, r, d in ((-14, 21, 4.1, 4.1, 2.6), (21, 35.2, 4.3, 4.2, 2.3)):
        q = bow(0, w, y1 - r - 1.4, r, 10); m.slab("", q, [(x, y1) for x, _ in q], -d, d, False); m.slab("trim", q, bow(0, w + .7, y1 - r - 1.4, r + .75, 10), -d - .12, d + .12, False)
        for k in (-1, 1): m.box("", *sorted((k * w, k * 6)), y0, y1, -d, d, "du"); m.box("trim", *sorted((k * (w - .3), k * 6)), y1 - r - 2.0, y1 - r - 1.4, -d - .25, d + .25)
        m.box("trim", -6, 6, y1 - .5, y1 + .1, -d - .4, d + .4)
    m.box("", -6, 6, 35.2, 38, -4.6, 4.6); m.box("trim", -6, 6, 37.6, 38.05, -5, 5)
    for k in (-1, 1): [m.box("", x - .55, x + .55, 38, 39.5, *sorted((k * 4.3, k * 5.0))) for x in np.arange(-5.2, 5.3, 2.08)]
    for i in range(4): k = g.choice((-1, 1)); ivy(m, g.uniform(-4, 4), 38, k * 5.0, g.uniform(4, 13), g.uniform(.8, 2), g, (0, 0, k))
    return m
def stump():                                         # where the old half of the bridge breaks off: the arch that no longer closes, at +X
    m = aqueduct(5); return torn(m, lambda p: 1.5 + .16 * (p[..., 1] - 20) + 1.6 * ragged(p, 1.8) - p[..., 0])
def gatetower():                                     # the old tower of the bridge, 96 m; the road passes through it along X
    m = Facets(); g = np.random.default_rng(8); y = -10
    for i, (W, y1) in enumerate(((9.5, 36), (9.0, 58), (8.2, 77), (7.2, 96))):
        for t, a, c in SIDES(W, W):
            with m.at(turn=t):
                o = i == 1 and abs(np.sin(t)) > .5; holes = [(0, 3.6, 38, 45, 3.4)] if o else [(x, 1.15, y1 - (y1 - max(y, 0)) * .62, y1 - 6, 1.1) for x in ((-a * .55, 0, a * .55))]; m.pierced("", -a, a, y, y1, holes, c - 1.6, c); m.box("trim", -a - .6, a + .6, y1 - 1, y1 + .4, c - .4, c + .7)
                for h in holes: m.slab("trim", bow(h[0], h[1], h[3], h[4], 8), bow(h[0], h[1] + .6, h[3], h[4] + .7, 8), c - .1, c + .25, False)
                for k in (-1, 1): m.box("trim", *sorted((k * a, k * (a - 1.3))), y, y1, c - .05, c + .3)
        m.box("in", -W + 1.6, W - 1.6, y1 - 1.6, y1 - .6, -W + 1.6, W - 1.6); y = y1
    m.box("in", -8, 8, 36.8, 38, -8, 8); m = torn(m, lambda p: 87 + .9 * p[..., 0] - .5 * p[..., 2] + 5 * ragged(p, 4) - p[..., 1], 2.4)
    for i in range(12): t = int(g.integers(0, 4)) * TAU / 4; d, s = np.cos(t), np.sin(t); x = g.uniform(-7, 7); c = 8.7; ivy(m, x * d + c * s, g.uniform(30, 74), -x * s + c * d, g.uniform(8, 24), g.uniform(1, 2.6), g, (s, 0, d))
    rubble(m, "", 26, 17, g, 2.0, 9); return m
def minaret():                                       # a thin watch tower, 74 m, broken near its top
    m = Facets(); g = np.random.default_rng(4); m.box("", -4, 4, -6, 9, -4, 4); m.turned("trim", [(4.3, 9), (4.4, 10), (3.0, 12)], 12, True); y = 12
    for i, (r, h) in enumerate(((2.8, 20), (2.4, 18), (2.0, 14))): m.turned("", [(r, y), (r * .95, y + h)], 12, True); m.turned("trim", [(r * .95, y + h - 1.6), (r * 1.7, y + h), (r * 1.7, y + h + 1.3), (r * 1.5, y + h + 1.3), (r * 1.5, y + h + .2), (0, y + h + .2)], 12, True); y += h
    m.turned("tile", [(2.0, y + 1), (2.3, y + 4), (.1, y + 15)], 12, True); m = torn(m, lambda p: 63 + 1.2 * p[..., 0] + 1.5 * ragged(p) - p[..., 1]); ivy(m, 0, 40, 2.6, 18, 1.4, g); ivy(m, 2.6, 22, 0, 12, 1.2, g, (1, 0, 0)); rubble(m, "", 10, 8, g, 1.4, 4); return m

# ---- the age to come
def ring(W, D, y, turn=0., n=24, k=3.4):
    """A level of a tower with soft corners."""
    a = np.arange(n) * TAU / n; c, s = np.cos(a), np.sin(a); r = (np.abs(s) ** k + np.abs(c) ** k) ** (-1 / k); x, z = W * r * s, D * r * c; u, v = np.cos(turn), np.sin(turn); return np.stack([x * u + z * v, 0 * x + y, z * u - x * v], 1)
def newtower(W, D, floors, twist, cut, seed, tall=3.4):
    """White shells round dark glass. Above `cut` (a part of its height) only its ribs are left."""
    m = Facets(); g = np.random.default_rng(seed); H = floors * tall; b = g.uniform(-.45, .45, 2); k = lambda i: 1 - .22 * (i / floors) ** 2; tw = lambda i: twist * i / floors
    for i in range(floors):
        y = i * tall; q = [ring(W * k(i + u) * f, D * k(i + u) * f, y + tall * u, tw(i + u)) for u, f in ((-3 / tall if i == 0 else 0, 1.0), (.30, 1.04), (.36, 1.0))]; m.grid("", q, True); lo, hi = [ring(W * k(i + u) * .95, D * k(i + u) * .95, y + tall * u, tw(i + u)) for u in (.32, 1.0)]; lo2, hi2 = [ring(W * k(i + u) * 1.03, D * k(i + u) * 1.03, y + tall * u, tw(i + u)) for u in (.28, 1.02)]
        for j in range(24):                          # plates three floors high close much of the glass
            e = (j + 1) % 24; shut = (j // 2 * 2 + (i // 3) * 5 + seed) % 8 < 4; m.face("" if shut else "dark", *((lo2[j], lo2[e], hi2[e], hi2[j]) if shut else (lo[j], lo[e], hi[e], hi[j])))
        m.face("floor", *ring(W * k(i + .1) * .97, D * k(i + .1) * .97, y + .15, tw(i)), out=(0, 1, 0)); m.face("floor", *ring(W * k(i + .1) * .97, D * k(i + .1) * .97, y - .1, tw(i)), out=(0, -1, 0))
    m.turned("rib", [(W * .28, -2), (W * .24, H * .98)], 8, True)
    f = lambda e, r=1.: (lambda p: H * cut + e + H * .10 * (b[0] * p[..., 0] + b[1] * p[..., 2]) / W * 2.4 + r * 2.2 * ragged(p, 1.7) - p[..., 1]); m = torn(m, f(0), 1.1); ribs = Facets()
    for j in range(0, 24, 3): ribs.tube("rib", [ring(W * k(i) * .98, D * k(i) * .98, i * tall, tw(i))[j] for i in range(floors + 1)], .22, 5)
    for i in range(int(floors * cut), floors + 1, 1): q = ring(W * k(i) * .97, D * k(i) * .97, i * tall, tw(i)); ribs.tube("rib", [*q, q[0]], .12, 4)
    ribs = torn(ribs, f(H * .17, 2.2), 1.1)
    for q, v in ribs.p.items():
        for V, N, T in zip(*v[:3]): m.add(q, V, N, T - T.min())
    rubble(m, "", 9, W + 3, g, 1.1, W * .8); return m
def pod(seed=3):                                     # a home like a shell on one leg
    m = Facets(); g = np.random.default_rng(seed); m.turned("rib", [(1.6, -3), (.9, .6), (.75, 3.4), (1.8, 4.6)], 10, True); m.turned("", [(1.6, 4.4), (4.4, 5.4), (5.0, 6.6)], 20); m.turned("dark", [(4.85, 6.6), (4.7, 8.2)], 20, True); m.turned("", [(5.05, 8.2), (4.6, 9.6), (3.1, 10.8), (.05, 11.3)], 20); m.turned("floor", [(4.8, 6.6), (0, 6.6)], 20, True); m = torn(m, lambda p: 4.5 + ragged(p) - .8 * p[..., 0] - .35 * (p[..., 1] - 8) - .4 * p[..., 2]); [m.tube("rib", [(4.9 * np.sin(a), 6.4, 4.9 * np.cos(a)), (4.6 * np.sin(a), 9.6, 4.6 * np.cos(a)), (2.4 * np.sin(a), 11.1, 2.4 * np.cos(a))], .10, 4) for a in np.arange(12) * TAU / 12]; return m
def hoop(seed=2):                                    # a ring that once floated round a tower, 1 m to its side; a piece is missing
    m = Facets(); t = np.linspace(.35, TAU - .5, 40); P = lambda r, y: [(r * np.sin(a), y, r * np.cos(a)) for a in t]; rows = [P(.92, -.035), P(1.0, -.05), P(1.05, 0), P(1.0, .05), P(.92, .035), P(.92, -.035)]; m.grid("", rows, turn=False); m.grid("dark", [P(1.056, -.012), P(1.056, .012)])
    return torn(m, lambda p: .9 - .10 * ragged(p, .16) + p[..., 0] * .35 + p[..., 2] * .6 + .3, .06)
def newdeck():                                       # 12 m of the new half of the bridge, along X, its road at y = 38
    m = Facets(); q = [(-5, 38), (-5.6, 37.2), (-3.2, 35.4), (3.2, 35.4), (5.6, 37.2), (5, 38)]
    for a, b in zip(q, q[1:]): m.face("", (-5.9, a[1], a[0]), (5.9, a[1], a[0]), (5.9, b[1], b[0]), (-5.9, b[1], b[0]), out=(0, (a[1] + b[1]) / 2 - 37, (a[0] + b[0]) / 2))
    m.face("floor", (-5.9, 38, -5), (-5.9, 38, 5), (5.9, 38, 5), (5.9, 38, -5), out=(0, 1, 0)); m.box("dark", -5.9, 5.9, 37.99, 38.04, -.5, .5); [m.box("rib", x - .2, x + .2, 35.2, 38.2, -5.3, 5.3) for x in (-5.8, 5.8)]
    for k in (-1, 1): m.box("dark", -5.6, 5.6, 38.2, 39.2, *sorted((k * 4.9, k * 5.0))); m.box("", -5.9, 5.9, 39.2, 39.4, *sorted((k * 4.8, k * 5.1)))
    return m
def needle():                                        # the new tower of the bridge: two white blades that lean together, 150 m
    m = Facets(); H = 150
    for k in (-1, 1):
        y = np.linspace(-12, H, 16); z = lambda v: k * (11 * (1 - max(0, v) / H) ** .8 + 1.4); w = lambda v: 4.6 * (1 - .75 * max(0, v) / H); d = lambda v: 2.6 * (1 - .6 * max(0, v) / H); rows = [[(x * w(v), v, z(v) + e * d(v)) for x, e in ((-1, 0), (-.3, 1), (.3, 1), (1, 0), (.3, -1), (-.3, -1))] for v in y]; m.grid("", rows, True, True)
        m.grid("dark", [[(x * w(v), v, z(v) + k * d(v) * 1.03) for x in (-.16, .16)] for v in y[1:]], turn=k < 0)
    for v in (30, 64, 92): r = 11 * (1 - v / H) ** .8 + 1.4; m.box("rib", -1.4, 1.4, v - 1, v + 1, -r, r)
    return torn(m, lambda p: 128 + 1.7 * p[..., 2] + 6 * ragged(p, 3) - p[..., 1], 3)

# ---- both at once
def both(a, b, lean=.2, gap=.35, k=1.):
    m = Facets(); f = lambda p: p[..., 0] + lean * (p[..., 1] - 5) + .7 * ragged(p, k)
    for o, s in ((torn(a, lambda p: -f(p) - gap), "old"), (torn(b, lambda p: f(p) - gap), "new")):
        for q, v in o.p.items():
            for V, N, T in zip(*v[:3]): m.add(s + ("_" + q if q else ""), V, N, T - T.min())
    return m
def bays(m, part, R, n, y0, y1, holes, thick, some):
    """A round wall of flat pieces, each with its openings. some(angle) tells which stand."""
    w = R * np.tan(np.pi / n)
    for i in range(n):
        a = (i + .5) * TAU / n
        if some(a):
            with m.at(turn=a): m.pierced(part, -w, w, y0, y1, holes, R - thick, R); [m.slab("trim", bow(h[0], h[1], h[3], h[4], 8), bow(h[0], h[1] + .6, h[3], h[4] + .7, 8), R - .1, R + .3, False) for h in holes]
def dome_old():
    """The left half of the great dome as it was: 62 m to its side, 112 m high. Its middle is at x = 0."""
    m = Facets(); g = np.random.default_rng(6); R = 62; half = lambda a: np.sin(a) < .05; n = 36
    bays(m, "", R, n, -8, 26, [(0, 3.3, 2, 14, 3.3)], 3, half); bays(m, "", R - 3, n, 26, 46, [(-2.4, 1.4, 30, 38, 1.4), (2.4, 1.4, 30, 38, 1.4)], 2.4, half)
    t = np.linspace(np.pi, TAU, 37); arc = lambda r, y: [(r * np.sin(a), y, r * np.cos(a)) for a in t]
    for r, y in ((R, 25), (R - 3, 45)): m.grid("trim", [arc(r, y), arc(r + 1.8, y + .4), arc(r + 1.8, y + 1.8), arc(r - 3.2, y + 2)], flat=True)
    for a in t[::4]:
        with m.at(turn=a): m.box("", -2, 2, -8, 34, R - 1, R + 5); m.box("trim", -2.4, 2.4, 33, 35, R - 1, R + 5.6); m.slab("", [(-1.6, 35), (1.6, 35)], [(-1.6, 44), (1.6, 44)], R - 3, R)
    S = 58; el = np.linspace(0, np.pi / 2 * .985, 13); P = [arc(S * np.cos(e), 47 + 66 * np.sin(e)) for e in el]; dead = set()
    for _ in range(9): i, j = int(g.integers(4, 11)), int(g.integers(0, 35)); dead |= {(i, j), (i, j + 1), (i + 1, j)} if g.uniform() < .6 else {(i, j)}
    for i in range(12):
        for j in range(36):
            if (i, j) in dead: continue
            q = [P[i][j], P[i][j + 1], P[i + 1][j + 1], P[i + 1][j]]; c = np.mean(q, 0) - A(0, 47, 0); m.face("tile", *q, out=c); m.face("in", *[A(*v) - c / np.linalg.norm(c) * 1.2 for v in q], out=-c)
    for j in range(0, 37, 3): m.tube("trim", [P[i][j] for i in range(13)], .75, 5)
    m = torn(m, lambda p: -4 - .22 * (p[..., 1] - 40) + 7 * ragged(p, 6) - p[..., 0], 2.6)
    for i in range(24): a = g.uniform(np.pi + .3, TAU - .3); ivy(m, (R + .4) * np.sin(a), g.choice((26, 46)), (R + .4) * np.cos(a), g.uniform(8, 20), g.uniform(1.6, 4), g, (np.sin(a), 0, np.cos(a)))
    m.face("in", *[(66 * np.sin(a), .1, 66 * np.cos(a)) for a in t], out=(0, 1, 0)); return m
def dome_new():
    """Its right half as it will be: ribs, dark glass, and white plates that come loose."""
    m = Facets(); g = np.random.default_rng(7); R = 62; n = 32; t = np.linspace(0, np.pi, 19)
    for i in range(18):
        a = (t[i] + t[i + 1]) / 2; w = R * np.tan((t[1] - t[0]) / 2)
        with m.at(turn=a):
            if i % 6 != 2: m.box("dark", -w * .86, w * .86, 6, 44, R - 1.6, R - 1.4)
            q = [(-w, -8), (-w, 47)]; m.slab("", [(-w * 1.02, -8), (-w * .72, 14), (-w * .92, 47)], [(-w * .62, -8), (-w * .5, 14), (-w * .74, 47)], R - 3, R + 2.4); m.slab("", [(w * .62, -8), (w * .5, 14), (w * .74, 47)], [(w * 1.02, -8), (w * .72, 14), (w * .92, 47)], R - 3, R + 2.4)
            for y in (16, 30): m.box("rib", -w, w, y, y + .8, R - 2, R - .6)
    arc = lambda r, y: [(r * np.sin(a), y, r * np.cos(a)) for a in t]; m.grid("", [arc(R - 4, 46.5), arc(R + 2.4, 46), arc(R + 3.4, 47.6), arc(R + 2.2, 49.2), arc(R - 6, 49)], flat=False)
    S = 58; rows = 9; P = lambda i, j: (lambda e, a: A(S * np.cos(e) * np.sin(a), 49 + 66 * np.sin(e), S * np.cos(e) * np.cos(a)))(min(i, rows) * np.pi / 2 / rows * .99, j * np.pi / 18)
    for j in range(0, 19, 2): m.tube("rib", [P(i, j) for i in range(rows + 1)], .55, 5)
    for i in range(1, rows, 2): m.tube("rib", [P(i, j) for j in range(19)], .4, 5)
    for i in range(rows):
        for j in range(18):
            q = np.array([P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j)]); c = q.mean(0); o = c - A(0, 49, 0); o /= np.linalg.norm(o); loose = g.uniform() < .20 + .55 * max(0, 1 - c[0] / 26); f = .90
            if g.uniform() < .13: continue
            far = g.uniform(3, 13) if loose else 1.0; r = c + (q - c) * f; e = g.uniform(-.35, .35) if loose else 0; u = q[1] - q[0]; u /= np.linalg.norm(u); r = np.array([c + (v - c) @ u * u + ((v - c) - (v - c) @ u * u) * np.cos(e) + o * np.sin(e) * ((v - c) @ np.cross(o, u)) for v in r]) + o * far; r0 = r - o * .9; part = "dark" if (i * 7 + j * 3) % 11 == 0 else ""
            m.face(part, *r, out=o); m.face(part, *r0, out=-o); [m.face(part, r[x], r[(x + 1) % 4], r0[(x + 1) % 4], r0[x], out=(r[x] + r[(x + 1) % 4]) / 2 - r.mean(0)) for x in range(4)]
    m = torn(m, lambda p: p[..., 0] - 3 + .10 * (p[..., 1] - 50) - 4 * ragged(p, 6), 2.6); m.face("floor", *[(66 * np.sin(a), .1, 66 * np.cos(a)) for a in t], out=(0, 1, 0)); return m
def block(): m = Facets(); g = np.random.default_rng(2); k = 1 + g.uniform(-.16, .16, (4, 7)); m.turned("", [(0, -.5), (.62, -.44), (.7, .4), (0, .5)], 7, True, lambda a, i: k[i]); return m
def plate(): m = Facets(); m.turned("", [(0, -.09), (.9, -.09), (1, 0), (.9, .09), (0, .09)], 6, True); return m

BUILT = {"old_a": lambda: oldhouse(3.4, 3.2, 3, 3.7, 1), "old_b": lambda: oldhouse(4.4, 3.4, 4, 3.7, 2), "old_c": lambda: oldhouse(3.0, 3.0, 2, 4.0, 3, True), "old_d": lambda: oldhouse(4.0, 3.6, 5, 3.6, 5), "old_column": lambda: column(11, .97, 1), "old_stub": lambda: column(11, .5, 2), "old_arches": lambda: aqueduct(3), "old_stump": stump, "old_gate": gatetower, "old_spire": minaret,
         "new_a": lambda: newtower(3.6, 3.2, 6, .0, .72, 1), "new_b": lambda: newtower(4.0, 3.4, 10, .5, .78, 2), "new_c": lambda: newtower(4.6, 4.2, 17, 1.2, .80, 3), "new_d": lambda: newtower(3.2, 3.2, 4, .0, .85, 4), "new_big": lambda: newtower(9, 8, 26, 1.6, .74, 6), "new_pod": pod, "new_hoop": hoop, "new_deck": newdeck, "new_needle": needle,
         "mix_a": lambda: both(oldhouse(3.4, 3.2, 3, 3.7, 1, True), newtower(3.6, 3.2, 5, 0, .9, 1)), "mix_b": lambda: both(oldhouse(4.4, 3.4, 4, 3.7, 2), newtower(4.2, 3.4, 7, .3, .85, 2), .12), "mix_dome_l": dome_old, "mix_dome_r": dome_new, "old_block": block, "new_plate": plate}
def one(job):
    m = BUILT[job]()
    if job == "mix_dome_l": m.p = {"old" + ("_" + k if k else ""): v for k, v in m.p.items()}
    if job == "mix_dome_r": m.p = {"new" + ("_" + k if k else ""): v for k, v in m.p.items()}
    return m.done(job)
if __name__ == "__main__":
    path = OUT / "eras.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

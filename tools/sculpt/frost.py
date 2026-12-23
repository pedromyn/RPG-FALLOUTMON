"""Sculpts Svalbard, the fourth city of Act 2, into godot/showcase/frost.glb: plank houses under snow, a stave church, ships, and the wave that froze while it broke over the harbour, with a cave inside.

Everything faces +Z and stands on y = 0, but the wave and its cave stand where they belong in the world: the village is at the origin and the wave comes from -Z.
Usage: python tools/sculpt/frost.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, bow, A
from castle import finial
TAU = 2 * np.pi

# ---- the wave
KEYS = A((20, -.02), (7, .05), (-4, .18), (-9, .38), (-3, .58), (15, .75), (44, .86), (78, .85), (102, .75), (109, .70), (106, .80), (82, .94), (50, 1.03), (14, 1.0), (-20, .86), (-52, .60), (-84, .30), (-112, .08), (-130, -.02))      # its section: metres towards the village, and parts of its height
def spline(P, k):
    P = np.concatenate([[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]); t = np.arange(k)[:, None] / k; out = [.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3) for a, b, c, d in zip(P, P[1:], P[2:], P[3:])]
    return np.concatenate(out + [P[-2][None]])
def wave_at(a, S, g=None):
    """The section S at the angle a round the bay: points in the world."""
    u = abs(a) / 1.25; H = 165 * (1 - .58 * u ** 2.6) * (1 + .035 * np.sin(a * 9 + 1)); k = .42 + .58 * (1 - u ** 2.6); d = S[:, 0] * k; y = S[:, 1] * H; o = A(-.6 * np.sin(a), np.cos(a) + .25); o = o / np.hypot(*o)
    return np.stack([122 * np.sin(a) + d * o[0], y, 12 - 122 * np.cos(a) + d * o[1]], 1)
def wave():
    m = Facets(); S = spline(KEYS, 3); n = 100; g = np.random.default_rng(7); P = []; j = np.arange(len(S)); jag = np.convolve(g.uniform(-1, 1, n + 7), np.ones(3) / 3, "same")[3:-4]
    for i, a in enumerate(np.linspace(-1.25, 1.25, n)):
        q = S.copy(); tip = np.exp(-((j - 27) / 5.0) ** 2); q[:, 0] += tip * 11 * jag[i] + 2.4 * np.sin(a * 58 + j * .12) * (j < 26) + g.uniform(-1.3, 1.3, len(S)); q[:, 1] += tip * .05 * jag[i] + g.uniform(-.006, .006, len(S)); P.append(wave_at(a, q))
    P = np.array(P).transpose(1, 0, 2); hole = lambda q: abs(np.mean([p[0] for p in q])) < 5.5 and np.mean([p[1] for p in q]) < 13 and np.mean([p[2] for p in q]) > -110
    for i in range(len(P) - 1):
        for k in range(n - 1):
            q = [P[i, k], P[i, k + 1], P[i + 1, k + 1], P[i + 1, k]]
            if not hole(q): m.face("", *q[:3]); m.face("", q[0], q[2], q[3])
    for i in range(120):                              # claws of foam and icicles along the lip
        a = -1.2 + 2.4 * (i + g.uniform(0, .8)) / 120; k = np.exp(-(a / .8) ** 2); p = wave_at(a, np.array([[g.uniform(84, 107), g.uniform(.735, .79)]]))[0]; L = g.uniform(5, 13) + 17 * k * g.uniform(0, 1) ** 3; o = A(-np.sin(a), 0, np.cos(a)); w = g.uniform(.7, 1.7) + L * .05
        m.tube("fang", [p + A(0, 3, 0), p - A(0, L * .3, 0) + o * L * .10, p - A(0, L * .7, 0) + o * L * .10, p - A(0, L, 0)], [w, w * .72, w * .32, .04], 6)
    return m
def cave():
    """The way into the wave and the hall in its heart, 60 m wide. Its floor is at y = -1.5."""
    m = Facets(); g = np.random.default_rng(3); Z = -152; n = 40; Y = -1.5
    q = [(5.2, Y), (5.6, 3)] + [(5.6 * np.cos(a), 3 + 6.6 * np.sin(a)) for a in np.linspace(.3, np.pi - .3, 7)] + [(-5.6, 3), (-5.2, Y)]; zs = np.linspace(-86, Z + 28, 10); rows = [[(x * (1 + g.uniform(-.06, .06)), y if y < 0 else y * (1 + g.uniform(-.05, .05)), z) for x, y in q] for z in zs]; m.grid("tunnel", rows, flat=True)
    for z in zs[1:-1:2]: m.slab("rib", [(x * .97, y) for x, y in q[::-1]], [(x * 1.04, y + .3) for x, y in q[::-1]], z - .3, z + .3, False)
    m.slab("rib", [(x, y) for x, y in q[::-1]], [(x * 1.22, y * 1.12 + .6) for x, y in q[::-1]], -90, -84)
    t = np.linspace(0, 1, 9); prof = [(31 * np.cos(u * 1.5) ** .75, Y + 41 * np.sin(u * 1.571) ** .9) for u in t]; prof[-1] = (.1, Y + 41); w = 1 + g.uniform(-.07, .07, (9, n)); pts = [[(r * w[i, j % n] * np.sin(b), y + (w[i, j % n] - 1) * 20 * (0 < i), Z + r * w[i, j % n] * np.cos(b)) for j, b in enumerate(np.arange(n + 1) % n * TAU / n)] for i, (r, y) in enumerate(prof)]
    for i in range(8):
        for j in range(n):
            q4 = [pts[i][j], pts[i][j + 1], pts[i + 1][j + 1], pts[i + 1][j]]; c = np.mean(q4, 0)
            if abs(c[0]) < 5.6 and c[2] > Z and c[1] < 9: continue
            for tri in ((q4[0], q4[1], q4[2]), (q4[0], q4[2], q4[3])): m.face("wall", *tri, out=(-c[0], 10 - c[1], Z - c[2]))
    m.face("floor", *[(33 * np.sin(b), Y, Z + 33 * np.cos(b)) for b in np.arange(48) * TAU / 48], out=(0, 1, 0)); m.box("floor", -5.6, 5.6, Y - .2, Y - .02, Z + 27, -72, "d")
    for i in range(70):                               # icicles in the vault
        b = g.uniform(0, TAU); r = 25 * np.sqrt(g.uniform()); y = Y + 41 * np.sqrt(max(0, 1 - (r / 32) ** 2)) - 1; L = g.uniform(2, 11) * (1.15 - r / 32); m.tube("fang", [(r * np.sin(b), y + 1, Z + r * np.cos(b)), (r * np.sin(b), y - L * .5, Z + r * np.cos(b)), (r * np.sin(b), y - L, Z + r * np.cos(b))], [.35 + L * .08, .2 + L * .04, .03], 5)
    for i in range(9):                                # pillars where ice ran down
        b = TAU * (i + 1) / 10; x, z = 25.5 * np.sin(b), Z + 25.5 * np.cos(b); k = 1 + g.uniform(-.15, .15, (6, 8))
        with m.at(x, Y, z): m.turned("rib", [(3.0, 0), (1.5, 3), (1.0, 9), (1.1, 15), (2.0, 21), (4.0, 27)], 8, True, lambda a, i: k[i])
    return m
def berg():                                          # a block that broke off, 24 m wide and 20 m high
    m = Facets(); g = np.random.default_rng(9); k = 1 + g.uniform(-.2, .2, (6, 9)); m.turned("", [(11, -4), (12.5, 3), (11, 9), (7.5, 15), (3.5, 19), (.2, 20.5)], 9, True, lambda a, i: k[i]); return m
def shard(): m = Facets(); m.turned("", [(0, -1), (.32, -.25), (.26, .3), (0, 1.1)], 5, True); return m
def case():                                          # a block of clear ice that keeps a plant, on a foot of stone
    m = Facets(); m.turned("foot", [(1.9, 0), (1.9, .4), (1.5, .6), (1.4, 1.1), (1.7, 1.3), (0, 1.3)], 8, True, None, TAU / 16); m.turned("gold", [(1.72, 1.1), (1.78, 1.2), (1.72, 1.32)], 8, True, None, TAU / 16); m.turned("ice", [(1.45, 1.3), (1.6, 3.4), (1.25, 5.2), (0, 6.2)], 6, True); return m

# ---- the village
def snowroof(m, W, D, y0, y1, up, over=.7, thick=.42, parts=("roof", "snow", "ice"), seed=1):
    """A steep roof along Z under a thick blanket of snow that hangs over its eaves."""
    g = np.random.default_rng(seed); a = W + over; s = up / W; y = y1 - over * s; n = max(4, round(D * 1.6)); z = np.linspace(-D - over - .1, D + over + .1, n + 1); drop = np.convolve(g.uniform(0, .38, n + 3), np.ones(2) / 2, "same")[:n + 1]
    for k in (-1, 1):
        m.face(parts[0], (k * a, y - .16, -D - over), (k * a, y - .16, D + over), (0, y1 + up - .16, D + over), (0, y1 + up - .16, -D - over), out=(-k, -.5, 0)); d = A(k * s, 1, 0) / np.hypot(s, 1) * thick
        for i in range(n):
            e, f = [(k * (a + .12), y - .12 * s - drop[i + q], z[i + q]) for q in (0, 1)]; h, j = [(p[0] + d[0] * .7, p[1] + d[1] + drop[i + q] * .5, p[2]) for q, p in ((0, e), (1, f))]; t = [(k * W * .5, y1 + up * .5 + thick * 1.15 + .08 * np.sin(z[i + q] * 2 + k), z[i + q]) for q in (0, 1)]; r = [(0, y1 + up + thick * 1.1 + .10 * np.sin(z[i + q] * 1.3), z[i + q]) for q in (0, 1)]
            m.face(parts[1], e, f, j, h, out=(k, 0, 0)); m.face(parts[1], h, j, t[1], t[0], out=(k, 1, 0)); m.face(parts[1], t[0], t[1], r[1], r[0], out=(k, 1, 0))
            if i % 2 == 0: L = g.uniform(.3, 1.2); m.tube(parts[2], [(e[0] - k * .1, e[1] + .1, (e[2] + f[2]) / 2), (e[0] - k * .1, e[1] - L, (e[2] + f[2]) / 2)], [.09, .01], 4)
        for q in (-1, 1): e = q * (D + over); m.slab("trim", [(k * a, y - .42), (0, y1 + up - .42)], [(k * a, y + .06), (0, y1 + up + .06)], *sorted((e, e + q * .14))); m.slab(parts[1], [(k * (a + .1), y + .0), (0, y1 + up)], [(k * (a + .2), y + thick * .9), (0, y1 + up + thick * 1.12)], *sorted((q * (D + over - .5), e + q * .12)))
def window(m, x, y, w, h, z):
    m.box("glass", x - w, x + w, y, y + h, z, z + .03, "bdulr")
    for a, b, c, d in ((x - w - .13, x - w, y, y + h), (x + w, x + w + .13, y, y + h), (x - .04, x + .04, y, y + h), (x - w - .2, x + w + .2, y + h, y + h + .16), (x - w - .2, x + w + .2, y - .14, y), (x - w, x + w, y + h * .5 - .03, y + h * .5 + .03)): m.box("trim", a, b, c, d, z, z + .13, "b")
    m.box("snow", x - w - .18, x + w + .18, y, y + .10, z + .02, z + .24, "bd")
def planks(m, W, y0, y1, z, step=.42):
    for x in np.arange(-W + step, W - .1, step): m.box("line", x - .03, x + .03, y0, y1, z, z + .035, "bdu")
def cabin(W, D, floors, up, door=0., porch=True, seed=1):
    m = Facets(); f0 = .9; H = f0 + 2.8 * floors; m.box("stone", -W + .1, W - .1, -4, f0, -D + .1, D - .1, "du"); m.box("", -W, W, f0, H, -D, D, "u")
    for z in (-1, 1): m.face("", (-W, H, z * D), (W, H, z * D), (0, H + up, z * D), out=(0, 0, z))
    for t, a, b in ((0, W, D), (TAU / 2, W, D), (TAU / 4, D, W), (-TAU / 4, D, W)):
        with m.at(turn=t):
            planks(m, a, f0, H, b); [m.box("trim", *sorted((k * a - k * .16, k * a + k * .05)), f0, H, b - .16, b + .05, "d") for k in (-1, 1)]; m.box("trim", -a, a, f0 - .05, f0 + .16, b, b + .08, "b"); m.box("trim", -a, a, H - .14, H + .06, b, b + .08, "b") if abs(a - W) < .01 else None
            for i in range(floors):
                y = f0 + 2.8 * i + .85; xs = np.linspace(-a, a, max(2, round(a * 2 / 2.1)) + 1); xs = (xs[1:] + xs[:-1]) / 2
                for x in xs:
                    if t == 0 and i == 0 and abs(x - door * W) < 1.0: continue
                    if t == TAU / 2 and i == 0 and len(xs) > 2 and x == xs[1]: continue
                    window(m, x, y, .46, 1.25, b)
    window(m, 0, H + .5, .38, min(1.1, up * .4), D); x = door * W
    m.box("door", x - .5, x + .5, f0, f0 + 2.1, D, D + .07, "b"); [m.box("trim", *sorted((x + k * .5, x + k * .66)), f0, f0 + 2.1, D, D + .13, "b") for k in (-1, 1)]; m.box("trim", x - .7, x + .7, f0 + 2.1, f0 + 2.28, D, D + .2, "b"); m.box("line", x + .3, x + .38, f0 + 1.0, f0 + 1.1, D + .07, D + .15)
    if porch:
        m.box("wood", x - 1.3, x + 1.3, f0 - .16, f0, D, D + 1.5); [m.box("wood", x + k * 1.2 - .07, x + k * 1.2 + .07, -2, f0 + 2.4, D + 1.3, D + 1.44) for k in (-1, 1)]; [m.box("wood", x - .8, x + .8, f0 - .16 - .28 * (i + 1), f0 - .28 * (i + 1), D + 1.5 + .32 * i, D + 1.85 + .32 * i) for i in range(3)]
        with m.at(x, 0, D + .75): snowroof(m, 1.35, .7, 0, f0 + 2.4, .9, .2, .24, seed=seed + 5)
    snowroof(m, W, D, 0, H, up, seed=seed); c = W * .45; m.box("stone", c - .4, c + .4, H + up * .3, H + up + 1.0, -D * .4 - .4, -D * .4 + .4, "d"); m.box("snow", c - .5, c + .5, H + up + 1.0, H + up + 1.25, -D * .4 - .5, -D * .4 + .5)
    return m
def stave():
    """A church of dark wood in five steps, each with its own steep roof, 44 m high."""
    m = Facets(); y = 0
    for i, (W, D, h, up) in enumerate(((7.2, 10.5, 4.6, 3.6), (5.0, 8.2, 9.6, 5.6), (2.9, 3.0, 17.0, 3.4), (2.1, 2.1, 22.4, 3.0), (1.35, 1.35, 27.4, 10.5))):
        m.box("stone", -W + .1, W - .1, -4, .8, -D + .1, D - .1, "du") if i == 0 else None; b = 0 if i == 0 else (4.4, 11, 19, 24)[i - 1]; m.box("", -W, W, max(b, .8), h, -D, D, "ud"); [m.face("", (-W, h, z * D), (W, h, z * D), (0, h + up, z * D), out=(0, 0, z)) for z in (-1, 1)]
        for t, a, c in ((0, W, D), (TAU / 2, W, D), (TAU / 4, D, W), (-TAU / 4, D, W)):
            with m.at(turn=t):
                n = max(2, round(a * 2 / 1.5)); [m.box("trim", x - .09, x + .09, max(b, .8), h, c, c + .10, "bdu") for x in np.linspace(-a + .09, a - .09, n + 1)]
                for x in (np.linspace(-a, a, n + 1)[1:] + np.linspace(-a, a, n + 1)[:-1]) / 2:
                    if (i, t) == (0, 0) and abs(x) < 1.6: continue
                    y0 = max(b, .8) + (1.0 if i == 0 else .3 * (h - b)); q = bow(x, .32, y0 + (h - y0) * .5, .32, 6); m.face("glass", (x - .32, y0, c + .03), (x + .32, y0, c + .03), *[(u, v, c + .03) for u, v in q[::-1]], out=(0, 0, 1))
        if i < 4: snowroof(m, W, D, 0, h, up, .8, .4, seed=i)
        else:
            for k in range(4):
                with m.at(turn=k * TAU / 4): r = W + .5; m.face("snow", (-r, h - .4, r), (r, h - .4, r), (0, h + up, 0), out=(0, .3, 1)); m.face("roof", (-r, h - .4, r), (r, h - .4, r), (0, h - .4, 0), out=(0, -1, 0))
            finial(m, 0, h + up - .3, 0, .7)
        if i in (0, 1, 2): [m.tube("gold", [(0, h + up, z * (D + .7)), (0, h + up + 1.0, z * (D + 1.4)), (0, h + up + 1.9, z * (D + 1.2)), (0, h + up + 2.2, z * (D + .6))], [.18, .15, .11, .03], 6) for z in (-1, 1)]
    q = bow(0, 1.0, 2.6, 1.0, 8); m.slab("door", [(u, .8) for u, _ in q], q, 10.5, 10.62, False); m.slab("gold", q, bow(0, 1.35, 2.6, 1.35, 8), 10.5, 10.8, False); [m.box("gold", *sorted((k, k * 1.35)), .8, 2.6, 10.5, 10.8, "b") for k in (-1, 1)]; [m.box("wood", -1.8, 1.8, .55 - .27 * i, .8 - .27 * i, 10.5, 11.6 + .4 * i) for i in range(4)]
    return m
def ship():
    """A three-master, 40 m long; its bow looks along +Z and y = 0 is the water."""
    m = Facets(); zs = np.linspace(-18, 18, 13); w = lambda z: 5.0 * (1 - max(0, (z + 2) / 20.2) ** 2.4) * (1 - .25 * max(0, (-z - 8) / 10)); top = lambda z: 4.6 + 2.6 * (z / 18) ** 2 + (1.6 if z < -10 else 0); keel = lambda z: -3.6 + 3.2 * max(0, (z - 8) / 10) ** 2
    for k in (-1, 1):
        rows = [[(k * w(z) * f, keel(z) + (top(z) - keel(z)) * h, z + (2.4 * h if z > 15 else 0)) for f, h in ((.05, 0), (.55, .12), (.92, .42), (1.0, .72), (.95, 1.0))] for z in zs]
        for a, b in zip(rows, rows[1:]):
            for i in range(4): c = np.mean([a[i], b[i]], 0); m.face("band" if i == 2 else "", a[i], b[i], b[i + 1], a[i + 1], out=(k, -.3 if i < 2 else 0, 0))
        m.tube("trim", [r[-1] for r in rows], .22, 5); m.tube("trim", [r[2] for r in rows], .12, 5); [m.box("glass", *sorted((k * (w(z) * .97), k * (w(z) * .97 + .12))), 4.6, 5.4, z - .4, z + .4) for z in (-16, -14, -12)]
    m.face("", *[(x, y, -18) for x, y in ((-w(-18) * .95, top(-18)), (-w(-18), 2.5), (-w(-18) * .5, -2.5), (w(-18) * .5, -2.5), (w(-18), 2.5), (w(-18) * .95, top(-18)))], out=(0, 0, -1)); [m.box("glass", x - .5, x + .5, 4.4, 6.0, -18.1, -18.0) for x in (-2, 0, 2)]
    for a, b in zip(zs, zs[1:]): m.face("deck", (-w(a) * .93, 4.0, a), (w(a) * .93, 4.0, a), (w(b) * .93, 4.0, b), (-w(b) * .93, 4.0, b), out=(0, 1, 0))
    m.tube("trim", [(0, 7, 18), (0, 10.5, 28)], [.35, .12], 6)
    for z, h in ((9, 25), (-1, 30), (-11, 21)):
        m.tube("trim", [(0, 0, z), (0, h, z)], [.42, .14], 7)
        for i, (y, L) in enumerate(((h * .36, 7.4), (h * .62, 5.6), (h * .84, 3.8))):
            m.tube("trim", [(-L, y, z + .4), (L, y, z + .4)], .15, 5)
            if i: pr = ((h * .36, 7.4), (h * .62, 5.6))[i - 1]; q = [[(x * (pr[1] + (L - pr[1]) * v) * .93, pr[0] + .4 + (y - pr[0] - .6) * v, z + .5 + 1.5 * np.sin(np.pi * (.15 + .75 * v)) * (1 - .4 * x * x)) for x in np.linspace(-1, 1, 5)] for v in np.linspace(0, 1, 5)]; m.grid("sail", q)
        for k in (-1, 1): [m.tube("rope", [(k * 4.7, 4.6, z + s), (0, h * .84, z)], .05, 4) for s in (-1.6, 0, 1.6)]
    return m
def beacon():                                        # the lighthouse on the mole, 30 m
    m = Facets(); m.turned("stone", [(6, -5), (5.4, 2.0), (4.4, 2.2)], 14, True)
    for i in range(6): a, b = 4.2 - i * .28, 4.2 - (i + 1) * .28; m.turned("band" if i % 2 else "", [(a, 2 + i * 3.6), (b, 5.6 + i * 3.6)], 20)
    m.turned("trim", [(2.5, 23.4), (3.7, 24), (3.7, 24.5), (0, 24.5)], 20, True); m.turned("lamp", [(1.7, 24.6), (1.7, 27.4)], 12, True); [m.at(turn=i * TAU / 8).__enter__() is m and (m.box("trim", -.08, .08, 24.5, 27.5, 1.7, 1.86), m.__exit__()) for i in range(8)]; m.turned("trim", [(3.6, 25.5), (3.7, 25.6), (3.6, 25.7)], 20)
    m.turned("band", [(2.4, 27.3), (1.4, 29), (.2, 30.2)], 12, True); m.turned("snow", [(2.5, 27.5), (1.5, 29.3), (.1, 30.6)], 12, True); finial(m, 0, 30.4, 0, .5)
    for y in (6, 13, 20): window(m, 0, y, .4, 1.3, 4.25 - (y - 2) * .078)
    return m
def pier():                                          # 8 m of landing stage, 5 m wide, along Z
    m = Facets(); [m.box("" if i % 3 else "line", -2.5, 2.5, -.18, 0, z + .04, z + .62) for i, z in enumerate(np.arange(-4, 3.9, .667))]; [m.box("line", x - .2, x + .2, -6, .7, z - .2, z + .2) for x in (-2.5, 2.5) for z in (-3, 3)]; [m.box("snow", x - .26, x + .26, .7, .95, z - .26, z + .26) for x in (-2.5, 2.5) for z in (-3, 3)]; return m
def rack():                                          # fish that hang to dry
    m = Facets(); [m.tube("wood", [(x, -.3, s * 1.1), (x, 3.0, -s * .12)], .08, 5) for x in (-2.4, 2.4) for s in (-1, 1)]; [m.tube("wood", [(-2.7, y, z), (2.7, y, z)], .06, 5) for y, z in ((2.8, 0), (1.9, .4), (1.9, -.4))]
    for i, x in enumerate(np.arange(-2.2, 2.3, .34)): y, z = ((2.8, 0), (1.9, .4), (1.9, -.4))[i % 3]; m.tube("fish", [(x, y, z), (x, y - .3, z), (x, y - .7, z), (x, y - .86, z), (x, y - 1.0, z)], [.02, .12, .09, .03, .12], 5)
    m.box("snow", -2.6, 2.6, 2.86, 2.98, -.1, .1); return m
def sledge(): m = Facets(); [m.tube("wood", [(x, .1, -1.2), (x, .1, 1.0), (x, .5, 1.5)], .05, 5) for x in (-.4, .4)]; m.box("wood", -.5, .5, .4, .48, -1.2, 1.1); m.box("pack", -.42, .42, .48, 1.0, -1.0, .2); m.box("pack2", -.36, .36, .48, .85, .25, .9); m.box("snow", -.44, .44, 1.0, 1.08, -1.0, .2); return m
def fire():
    m = Facets(); g = np.random.default_rng(2); [m.tube("wood", [(1.9 * np.sin(a), .1, 1.9 * np.cos(a)), (.1 * np.sin(a), 2.6, .1 * np.cos(a))], .20, 6) for a in np.arange(9) * TAU / 9]; m.turned("stone", [(2.7, -.3), (2.7, .4), (2.2, .5), (2.1, 0)], 12, True)
    for i in range(9): a = i * 2.4; r = .9 * (i % 3) / 2; h = 5.2 - r * 2.6; m.tube("core" if i % 3 == 0 else "flame", [(r * np.sin(a), .4, r * np.cos(a)), (r * 1.3 * np.sin(a), h * .4, r * 1.3 * np.cos(a)), (r * .8 * np.sin(a + .5), h * .7, r * .8 * np.cos(a + .5)), (r * .4 * np.sin(a), h, r * .4 * np.cos(a))], [.5, .62, .34, .02], 6)
    return m
def pinewood():                                       # a fir under snow
    m = Facets(); g = np.random.default_rng(4); m.tube("wood", [(0, -1, 0), (0, 2, 0)], .28, 6)
    for i in range(5): r = 2.5 - i * .44; y = 1.2 + i * 1.35; k = 1 + g.uniform(-.12, .12, (2, 9)); m.turned("leaf", [(r, y), (.15, y + 2.3)], 9, True, lambda a, j: k[j]); m.turned("snow", [(r * .86, y + .42), (.1, y + 2.55)], 9, True, lambda a, j: k[j]); m.turned("leaf", [(.2, y + .35), (r, y)], 9, True)
    return m
def arch():                                          # the gate: a steep roof on six posts, wide enough for sledges
    m = Facets()
    for x in (-5.4, 5.4):
        m.box("stone", x - .8, x + .8, -3, 1.0, -1.9, 1.9)
        for z in (-1.3, 0, 1.3): m.box("wood", x - .28, x + .28, 1.0, 7.4, z - .28, z + .28)
        k = -np.sign(x); [m.beam("wood", (x, 5.0, z), (x + k * 2.6, 7.4, z), .3) if hasattr(m, "beam") else m.tube("wood", [(x, 5.0, z), (x + k * 2.6, 7.4, z)], .2, 6) for z in (-1.3, 1.3)]
    for z in (-1.3, 1.3): m.box("wood", -6.2, 6.2, 7.2, 7.8, z - .25, z + .25); m.box("wood", -.25, .25, 7.8, 12.4, z - .2, z + .2)
    snowroof(m, 6.2, 1.7, 0, 7.8, 5.2, .9, .6, seed=3); return m

BUILT = {"wave": wave, "cave": cave, "berg": berg, "shard": shard, "case": case, "cabin_a": lambda: cabin(2.6, 3.0, 1, 3.2, -.35, seed=1), "cabin_b": lambda: cabin(3.0, 3.4, 2, 3.6, .4, seed=2), "cabin_c": lambda: cabin(3.8, 3.2, 1, 3.9, 0, seed=3), "cabin_d": lambda: cabin(2.4, 3.0, 2, 3.4, -.3, seed=4), "stave": stave, "ship": ship, "beacon": beacon, "pier": pier, "rack": rack, "sledge": sledge, "fire": fire, "fir": pinewood, "arch": arch}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "frost.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

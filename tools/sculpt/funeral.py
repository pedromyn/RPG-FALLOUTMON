"""Sculpts the impossible city, the funeral of the old world, into godot/showcase/funeral.glb: the parts of a grey temple 400 m long, and what lies in it: the old world's towers under one sheet, its cars and buses turned to stone, its street lamps for candles.

Everything faces +Z and stands on y = 0. Usage: python tools/sculpt/funeral.py [name ...]
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A
from cairo import point
TAU = 2 * np.pi
BAY = 36.                                            # from pillar to pillar

def arch(m, part, cx, w, y0, y1, rise, z0, z1, frame=1.0, n=8):      # the raised rim of a pointed opening
    q, r = point(cx, w, y1, rise, n), point(cx, w + frame, y1, rise + frame * 1.3, n); m.slab(part, q, r, z0, z1, False); [m.box(part, *sorted((cx + s * w, cx + s * (w + frame))), y0, y1, z0, z1, "d") for s in (-1, 1)]
def wall(m, part, x0, x1, y0, y1, hs, z0, z1, n=8):  # hs: pointed openings (cx, w, foot, arch start, rise)
    x = x0
    for cx, w, a, b, rise in sorted(hs) + [(x1, 0, y0, y0, 0)]:
        if cx - w > x + 1e-6: m.box(part, x, cx - w, y0, y1, z0, z1, "d")
        if w:
            if a > y0: m.box(part, cx - w, cx + w, y0, a, z0, z1, "dlr")
            q = point(cx, w, b, rise, n); m.slab(part, q, [(u, y1) for u, _ in q], z0, z1, False)
        x = cx + w
def pillar():                                        # 100 m; its nave side is +Z
    m = Facets(); m.box("", -7, 7, -3, 3, -7, 7, "d"); m.box("", -6, 6, 3, 6, -6, 6, "d"); m.turned("", [(4.6, 6), (4.0, 12), (3.7, 60), (3.5, 100)], 8, True)
    for i in range(8): a = (i + .5) * TAU / 8; m.tube("trim", [(4.4 * np.sin(a), 6, 4.4 * np.cos(a)), (4.0 * np.sin(a), 50, 4.0 * np.cos(a)), (3.8 * np.sin(a), 100, 3.8 * np.cos(a))], [.8, .62, .6], 6)
    for y in (25, 53, 98): m.turned("trim", [(4.6, y), (5.6, y + .8), (5.6, y + 2), (4.6, y + 2.8)], 8, True)
    return m
def ribs():                                          # from a pillar's top to the ridge, 40 m in and 38 m up, one straight and two across
    m = Facets()
    for dz in (-BAY / 2, 0, BAY / 2):
        t = np.linspace(0, 1, 10); m.tube("" if dz else "trim", [(dz * u, 99 + 37 * np.sin(u * np.pi / 2) ** .9, 40 * (1 - np.cos(u * np.pi / 2)) ** 1.0) for u in t], [1.5 if dz == 0 else 1.0] * 10, 6)
    m.tube("", [(-BAY / 2, 136, 40), (BAY / 2, 136, 40)], 1.0, 6); return m
def bay():                                           # the side aisle with its two galleries: 36 m along X, from Z = 0 (the nave) back to -44
    m = Facets(); h = BAY / 2
    wall(m, "", -h, h, 0, 25, [(0, 12.5, 0, 11, 11)], -2.4, 0); arch(m, "trim", 0, 12.5, 0, 11, 11, -.4, .7, 1.1)
    wall(m, "", -h, h, 26, 53, [(c, 4.0, 28, 40, 7) for c in (-10.6, 0, 10.6)], -2, -.2); [arch(m, "trim", c, 4.0, 28, 40, 7, -.6, .4, .7) for c in (-10.6, 0, 10.6)]
    wall(m, "", -h, h, 54, 78, [(c, 2.5, 56, 66, 5) for c in (-14, -7, 0, 7, 14)], -2, -.2); [arch(m, "trim", c, 2.5, 56, 66, 5, -.6, .3, .5) for c in (-14, -7, 0, 7, 14)]
    for y in (25, 53, 78): m.box("trim", -h, h, y, y + 1.4, -44, .9, "bd"); m.face("", (-h, y, -44), (h, y, -44), (h, y, .9), (-h, y, .9), out=(0, -1, 0))
    for y in (27.6, 55.6): m.box("trim", -h, h, y, y + .4, -.9, -.3); [m.box("trim", x - .16, x + .16, y - 1.4, y, -.8, -.4, "ud") for x in np.arange(-h + .9, h, 1.8)]
    for y, n, w, top in ((3, 3, 2.6, 12), (31, 3, 2.6, 11), (58, 4, 1.7, 9)):          # the outer wall and its windows, behind which it is day
        cs = np.linspace(-h, h, 2 * n + 1)[1::2]; hs = [(c, w, y, y + top - 3, 5) for c in cs]; lo = {3: 0, 31: 26.4, 58: 54.4}[y]; hi = {3: 25, 31: 53, 58: 78}[y]; wall(m, "", -h, h, lo, hi, hs, -44, -42)
        for c in cs: q = point(c, w, y + top - 3, 5, 6); m.slab("pale", [(x, y) for x, _ in q], q, -43.6, -43.2, False); m.box("trim", c - .16, c + .16, y, y + top + 1.4, -43.2, -42.6); [m.box("trim", c - w, c + w, y + k - .12, y + k + .12, -43.2, -42.7) for k in (3, 6)]
    return m
def stair():                                         # up from floor to gallery: 28 m high, 42 long along X, 9 wide
    m = Facets(); n = 32
    for i in range(n): x = -21 + 42 * i / n; y = 28 * (i + 1) / n; m.box("", x, x + 42 / n, max(-1, y - 4.5), y, -4.5, 4.5)
    for s in (-1, 1): m.tube("trim", [(-21, 1.6, s * 4.5), (21, 29.6, s * 4.5)], .34, 5); [m.box("trim", -21 + 5.25 * k - .2, -21 + 5.25 * k + .2, 3.5 * k - .5, 3.5 * k + 1.6, s * 4.5 - .2, s * 4.5 + .2) for k in range(9)]
    return m
def front():                                         # the outside: 200 m wide, 210 high, with a door of 76 m
    m = Facets(); wall(m, "", -46, 46, 0, 170, [(0, 19, 0, 46, 30)], -12, 0, 12)
    for k in range(5): w = 19 + 4.6 * k; arch(m, "trim" if k % 2 else "", 0, w, 0, 46 + 1.0 * k, 30 + 3 * k, -2 + 3.4 * k, 1.4 + 3.4 * k, 4.6, 12)
    q = [(9.0 * np.cos(a), 128 + 9.0 * np.sin(a)) for a in np.linspace(0, TAU, 25)]; r = [(15 * np.cos(a), 128 + 15 * np.sin(a)) for a in np.linspace(0, TAU, 25)]; m.slab("dark", [(0, 128)] * 25, q, 0, .3, False); m.slab("trim", q, r, 0, 3, False)
    for i in range(10): a = i * TAU / 10 + .1; m.box("trim", 12 * np.cos(a) - 1.6, 12 * np.cos(a) + 1.6, 128 + 12 * np.sin(a) - 1.6, 128 + 12 * np.sin(a) + 1.6, 3, 4.4)
    m.box("trim", -46, 46, 168, 173, -14, 3); g = [(-46, 173), (0, 210), (46, 173)]; m.slab("", [(-46, 173), (0, 173), (46, 173)], g, -10, -2)
    for s in (-1, 1):
        for i, (x, w, d, h) in enumerate(((58, 13, 16, 206), (80, 10, 10, 158), (96, 7, 5, 112))):
            m.box("", s * x - w, s * x + w, 0, h, -30, d, "d"); m.box("trim", s * x - w - 1, s * x + w + 1, h - 3, h, -31, d + 1); [arch(m, "trim", s * x + o * w * .48, w * .26, h * a, h * b, w * .5, d, d + 1.2, 1.0) for o in (-1, 1) for a, b in ((.10, .36), (.44, .62), (.70, .88))]; [m.slab("dark", [(u, h * a) for u, _ in point(s * x + o * w * .48, w * .26, h * b, w * .5, 6)], point(s * x + o * w * .48, w * .26, h * b, w * .5, 6), d, d + .3, False) for o in (-1, 1) for a, b in ((.10, .36), (.44, .62), (.70, .88))]
            m.slab("", [(s * x - w * .8, h), (s * x, h), (s * x + w * .8, h)], [(s * x - w * .8, h + .1), (s * x, h + 34 - 8 * i), (s * x + w * .8, h + .1)], d - w * 1.6, d - w * .6)
    for i in range(8): m.box("", -40 - 3 * i, 40 + 3 * i, -1.2 * i - 1.2, -1.2 * i, -6, 20 + 3.4 * i, "db")
    return m
def buttress():                                      # stands outside the wall
    m = Facets(); m.box("", -4, 4, -4, 74, -10, 0, "d"); m.box("", -4, 4, -4, 52, -22, -10, "d"); m.slab("trim", [(-4, 74), (0, 74), (4, 74)], [(-4, 74.1), (0, 92), (4, 74.1)], -9, -1); m.slab("trim", [(-4, 52), (0, 52), (4, 52)], [(-4, 52.1), (0, 66), (4, 52.1)], -21, -13); return m
def mourner(seed):                                   # someone under a veil that hides all of them, 14 m high, head bowed, candle in hand
    m = Facets(); g = np.random.default_rng(seed); n = 30; a = np.arange(n) * TAU / n; f = g.uniform(0, TAU, 3); rows = []
    for y, rx, rz, dz in ((-.2, 4.6, 5.6, -.8), (.6, 4.1, 5.0, -.7), (2.5, 3.4, 4.0, -.6), (5, 2.7, 3.0, -.6), (7.6, 2.4, 2.3, -.4), (9.4, 2.45, 1.9, .1), (10.4, 1.9, 1.7, .6), (11.2, 1.25, 1.45, 1.4), (12.2, 1.35, 1.6, 2.0), (13.2, 1.1, 1.35, 2.2), (13.8, .5, .7, 2.1), (13.95, .02, .02, 2.0)):
        k = np.clip((10.6 - y) / 10, 0, 1); w = 1 + k * (.09 * np.sin(9 * a + f[0]) + .05 * np.sin(14 * a + f[1])); rows.append(np.stack([rx * w * np.sin(a), a * 0 + y, dz + rz * w * np.cos(a)], 1))
    m.grid("", rows, True); m.tube("", [(-1.9, 8.8, 1), (-1.2, 7.4, 2.8), (0, 7.0, 3.6)], [1.0, .8, .55], 7); m.tube("", [(1.9, 8.8, 1), (1.2, 7.4, 2.8), (0, 7.0, 3.6)], [1.0, .8, .55], 7); m.box("pale", -.32, .32, 6.6, 9.2, 3.5, 4.1); return m
def shroud():                                        # the towers of the old world under one sheet; 120 m wide, 84 deep, 88 high
    m = Facets(); g = np.random.default_rng(12); nx, nz = 121, 85; x = np.linspace(-60, 60, nx); z = np.linspace(-42, 42, nz); X, Z = np.meshgrid(x, z); H = 1.2 + .4 * np.sin(X * .5 + Z * .3)
    T = [(-3, -6, 7, 7, 86), (14, 2, 6, 5, 64), (-20, 3, 6, 7, 58), (27, -9, 7, 6, 74), (-34, -8, 6, 6, 46), (41, 4, 5, 6, 36), (-46, 6, 5, 5, 26), (4, 18, 7, 5, 40), (-12, 20, 5, 5, 30), (22, 20, 6, 5, 28), (-30, 19, 5, 5, 20), (50, -10, 4, 6, 24), (-10, -22, 6, 5, 52), (12, -20, 6, 5, 48), (38, 20, 5, 4, 14)]
    for cx, cz, w, d, h in T:
        w, d, h = w * 1.05, d * 1.05, h * (.70 if abs(cx) < 18 else 1.0); u = np.maximum(np.abs(X - cx) - w, 0); v = np.maximum(np.abs(Z - cz) - d, 0); r = np.hypot(u, v); an = np.arctan2(Z - cz, X - cx)
        H = np.maximum(H, h * np.exp(-r / ((1.0 + .050 * h) * (1 + .20 * np.sin(an * 7 + cx) + .12 * np.sin(an * 13 + cz)))))
    K = np.array([1, 2, 1]) / 4.
    H = np.apply_along_axis(lambda q: np.convolve(np.pad(q, 1, "edge"), K, "valid"), 0, H); H = np.apply_along_axis(lambda q: np.convolve(np.pad(q, 1, "edge"), K, "valid"), 1, H)
    e = np.minimum(np.minimum(60 - np.abs(X), 42 - np.abs(Z)) / 5, 1); H = H * e - 13 * (1 - e) ** 1.2; X2 = X * (1 + .04 * (1 - e)) + (1 - e) * 1.4 * np.sin(Z * 1.1); Z2 = Z * (1 + .05 * (1 - e)) + (1 - e) * 1.4 * np.sin(X * 1.1)
    m.grid("", np.stack([X2, H, Z2], -1)[::-1]); return m
def highrise(seed, w, d, h):                         # a tower of the old world that the sheet no longer covers; its windows are out
    m = Facets(); m.box("", -w, w, -14, h, -d, d); m.box("trim", -w * .6, w * .6, h, h + 4, -d * .6, d * .6); g = np.random.default_rng(seed)
    for y in np.arange(4, h - 3, 4.2):
        m.box("trim", -w - .25, w + .25, y - .9, y - .4, -d - .25, d + .25, "")
        for x in np.arange(-w + 1.6, w - 1, 3.0): m.box("dark" if g.random() > .12 else "pale", x - .9, x + .9, y, y + 2.4, d, d + .12)
        for s in (-1, 1): [m.box("dark", *sorted((s * w, s * (w + .12))), y, y + 2.4, z - .9, z + .9) for z in np.arange(-d + 1.6, d - 1, 3.0)]
    return m
def vigil():                                         # a tent of those who keep the candles burning, open to +Z, with a table of wares; 6 m wide
    m = Facets()
    for z in (-3, 3): [m.tube("trim", [(s * 3.2, 0, z), (0, 4.5, z)], .09, 5) for s in (-1, 1)]
    m.tube("trim", [(0, 4.45, -3.3), (0, 4.45, 3.3)], .09, 5); k = np.linspace(0, 1, 6); q = [(-3.5 * (1 - t), .15 + 4.35 * t - .35 * np.sin(t * np.pi)) for t in k] + [(3.5 * t, 4.5 - 4.35 * t - .35 * np.sin(t * np.pi)) for t in k[1:]]; m.slab("", [(x, y - .06) for x, y in q], q, -3.2, 3.0, False)
    m.slab("dark", [(-3.3, .1), (0, .1), (3.3, .1)], [(-3.3, .15), (0, 4.3), (3.3, .15)], -3.0, -2.9); m.box("trim", -1.9, 1.9, .95, 1.1, 2.2, 3.4); [m.box("trim", x - .08, x + .08, 0, .95, z - .08, z + .08) for x in (-1.8, 1.8) for z in (2.3, 3.3)]
    [m.box("pale" if i % 2 else "dark", -1.6 + .55 * i, -1.35 + .55 * i, 1.1, 1.4 + .1 * (i % 3), 2.6, 2.9) for i in range(6)]; m.turned("glow", [(.02, 2.9), (.34, 3.2), (.3, 3.6), (.02, 3.85)], 8); return m
def shard(i):                                        # a tenth of the crown: a ring of 46 m in radius, standing in the plane of X and Y, middle at the origin
    m = Facets(); a = np.linspace((i + .07) * TAU / 10, (i + .93) * TAU / 10, 9); R = lambda r: [(r * np.sin(k), r * np.cos(k)) for k in a]; m.slab("", R(42)[::1], R(50), -3.5, 3.5); m.slab("trim", R(40.6), R(42.4), -4.4, 4.4); m.slab("trim", R(49.4), R(51.4), -4.4, 4.4)
    for k, h in ((a[1], 8), (a[4], 21), (a[7], 8)):
        t = A(np.cos(k), -np.sin(k)); o = A(np.sin(k), np.cos(k)); p = [o * 51 - t * 3.2, o * (51 + h) , o * 51 + t * 3.2]; m.slab("", [tuple(p[0]), tuple(o * 51), tuple(p[2])], [tuple(p[0] + o * .1), tuple(p[1]), tuple(p[2] + o * .1)], -1.6, 1.6)
    q = [(46 * np.sin(a[4]) + 2.6 * np.cos(b), 46 * np.cos(a[4]) + 2.6 * np.sin(b)) for b in np.linspace(0, TAU, 13)]; m.slab("dark", [(46 * np.sin(a[4]), 46 * np.cos(a[4]))] * 13, q, -3.8, 3.8, False); return m
def car(kind):                                       # turned to stone with the rest
    m = Facets(); L, w = (2.3, .95) if kind == 0 else (5.6, 1.35)
    if kind == 0: m.box("", -.95, .95, .4, 1.0, -2.3, 2.3); prof = [(-1.9, 1.0), (-1.3, 1.62), (.5, 1.62), (1.2, 1.0)]
    else: m.box("", -1.35, 1.35, .5, 1.6, -5.6, 5.6); prof = [(-5.6, 1.6), (-5.5, 3.3), (5.3, 3.3), (5.6, 1.6)]
    with m.at(turn=-np.pi / 2): m.slab("", [(x, 1.0 if kind == 0 else 1.6) for x, _ in prof], prof, -w * .9, w * .9)
    if kind: [m.box("dark", s * w * .9 - .03, s * w * .9 + .03, 2.0, 2.95, z - .75, z + .75) for s in (-1, 1) for z in np.linspace(-4.4, 4.4, 6)]
    else: [m.box("dark", s * w * .9 - .03, s * w * .9 + .03, 1.1, 1.5, z - .5, z + .45) for s in (-1, 1) for z in (-.9, .2)]
    m.box("pale", -w * .8, -w * .4, .7, .95, L - .02, L + .06); m.box("pale", w * .4, w * .8, .7, .95, L - .02, L + .06)
    for z in (-L * .62, L * .62):
        for s in (-1, 1):
            with m.at(s * w, .42, z, roll=np.pi / 2): m.turned("dark", [(.42, -.14), (.42, .14), (0, .14)] if s < 0 else [(0, -.14), (.42, -.14), (.42, .14)], 10)
    return m
def lamp():                                          # a street lamp, 9 m, burning like a candle
    m = Facets(); m.turned("", [(.5, -1), (.42, .6), (.2, .9), (.14, 8)], 8); m.tube("", [(0, 7.6, 0), (0, 8.8, .3), (0, 9.2, 1.2), (0, 9.1, 2.0)], .12, 5); m.box("", -.35, .35, 8.95, 9.2, 1.5, 2.9); m.turned("glow", [(.02, 8.2), (.26, 8.5), (.2, 8.8), (.02, 8.95)], 7)
    return m
def bell():                                          # 26 m wide, 30 high; hangs from its top at the origin
    m = Facets(); p = [(13, -30), (12.2, -28), (10.4, -22), (8.6, -13), (7.8, -6), (6, -2.6), (2, -1.4), (0, -1.2)]; m.turned("", p, 28); m.turned("dark", [(r * .93, y) for r, y in p[::-1]][1:], 28); [m.turned("trim", [(r, y), (r + .6, y + .5), (r, y + 1)], 28) for r, y in ((12.4, -28), (9.9, -20), (8.1, -8))]; m.tube("trim", [(0, -2, 0), (0, 3, 0)], 1.2, 7); m.tube("dark", [(0, -6, 0), (0, -29, 0)], .6, 6); m.turned("dark", [(0, -33), (2.4, -31), (2.4, -29), (0, -27)], 10); return m
def clock():                                         # stopped, all at the same minute; 9 m across, lies in X and Y
    m = Facets(); q = lambda r: [(r * np.cos(a), r * np.sin(a)) for a in np.linspace(0, TAU, 21)]; m.slab("trim", q(4.0), q(4.7), 0, 1.0, False); m.slab("pale", [(0, 0)] * 21, q(4.0), 0, .4, False); [m.box("dark", 3.3 * np.cos(a) - .16, 3.3 * np.cos(a) + .16, 3.3 * np.sin(a) - .16, 3.3 * np.sin(a) + .16, .4, .55) for a in np.arange(12) * TAU / 12]
    for a, l in ((1.2, 2.0), (2.0, 3.0)):
        with m.at(0, 0, 0, roll=a): m.box("dark", -.3, l, -.14, .14, .5, .7)
    return m
def bier():                                          # the steps under the sheet
    m = Facets(); [m.box("", -58 - 2.2 * i, 58 + 2.2 * i, 13 - 1.4 * (i + 1), 13 - 1.4 * i, -44 - 1.5 * i, 44 + 2.2 * i, "db") for i in range(10)]; [m.box("trim", s * 58 - 1.5, s * 58 + 1.5, 13, 15, z - 1.5, z + 1.5) for s in (-1, 1) for z in (-30, 0, 30)]; return m

BUILT = {"pillar": pillar, "ribs": ribs, "bay": bay, "stair": stair, "front": front, "buttress": buttress, "mourner_a": lambda: mourner(1), "mourner_b": lambda: mourner(7), "shroud": shroud, **{"shard%d" % i: (lambda i=i: shard(i)) for i in range(10)}, "oldcar": lambda: car(0), "oldbus": lambda: car(1), "votive": lamp, "bell": bell, "clock": clock, "bier": bier, "vigil": vigil, "highrise_a": lambda: highrise(1, 7, 6, 78), "highrise_b": lambda: highrise(5, 9, 7, 52)}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "funeral.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

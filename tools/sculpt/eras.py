"""Sculpts the two cities that meet in Istanbul into godot/showcase/eras.glb: ruins of a medieval town, a dark town of steel and signs, and the great tower that is half of each.

Everything faces +Z and stands on y = 0. Names: med_* and neo_* for the two sides. The whole timber houses of the medieval side come from castle.glb.
Usage: python tools/sculpt/eras.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, bow, A
from castle import house, church, tower, rampart, hall, win, rose, cone, finial
from frost import torn as rough
TAU = 2 * np.pi
SIDES = lambda W, D: ((0, W, D), (TAU / 2, W, D), (TAU / 4, D, W), (-TAU / 4, D, W))
def ragged(p, k=1.): return k * (.55 * np.sin(p[..., 0] * 1.3 / k + p[..., 2] * 1.1 / k) + .4 * np.sin(p[..., 0] * 2.9 / k - p[..., 2] * 2.3 / k + p[..., 1] / k) + .25 * np.sin(p[..., 2] * 5.7 / k + p[..., 0] * 4.1 / k))

def torn(m, f, long=1.):
    """What is left of a thing where f(points) > 0. The edge follows f exactly, with no loose teeth."""
    m = rough(m, lambda p: f(p) + long * 1.3, long); out = Facets()
    for part, (V, N, T, _) in m.p.items():
        V = np.concatenate(V); N = np.concatenate(N); T = np.concatenate(T); v = V[T]; n = N[T]; d = f(v); up = d > 0; whole = up.all(1); tv, tn = [v[whole]], [n[whole]]
        for q, r, e, u in zip(v[~whole], n[~whole], d[~whole], up[~whole]):
            if not u.any(): continue
            pts = []
            for i in range(3):
                j = (i + 1) % 3
                if u[i]: pts.append((q[i], r[i]))
                if u[i] != u[j]: t = e[i] / (e[i] - e[j]); pts.append((q[i] + (q[j] - q[i]) * t, r[i] + (r[j] - r[i]) * t))
            for i in range(1, len(pts) - 1): tv.append(np.array([[pts[0][0], pts[i][0], pts[i + 1][0]]])); tn.append(np.array([[pts[0][1], pts[i][1], pts[i + 1][1]]]))
        v = np.concatenate(tv); n = np.concatenate(tn)
        if len(v): out.add(part, v.reshape(-1, 3), n.reshape(-1, 3), np.arange(len(v) * 3))
    return out

# ---- the medieval side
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
def wreck(m, W, D, top, seed, lean=.6):
    """What the years left of a house: its upper corner is gone, and leaves grow over the edge."""
    g = np.random.default_rng(seed); b = g.uniform(-1, 1, 2) * lean; m.box("wood", -W + .1, W - .1, 2.8, 2.95, -D + .1, D - .1); m = torn(m, lambda p: top + b[0] * p[..., 0] + b[1] * p[..., 2] + 1.1 * ragged(p) - p[..., 1], .9)
    for t, a, c in SIDES(W, D):
        x = g.uniform(-a, a) * .7; d, s = np.cos(t), np.sin(t); px, pz = x * d + (c + .4) * s, -x * s + (c + .4) * d; ivy(m, px, top + b[0] * px + b[1] * pz - .4, pz, g.uniform(1.8, 4), g.uniform(.6, 1.2), g, (s, 0, d))
    rubble(m, "stone", 9, W + 2.2, g, .8, W * .8); return m
def viaduct():                                       # 12 m along X of the old bridge; its road is at y = 25.5
    m = Facets(); g = np.random.default_rng(3); q = [(-4.2, 12), (-3.6, 16), (-2.2, 19.4), (0, 21.6), (2.2, 19.4), (3.6, 16), (4.2, 12)]      # pointed arches
    m.slab("", q, [(x, 24.6) for x, _ in q], -3.4, 3.4, False); m.slab("trim", q, [(x * 1.16, y + .75) for x, y in q], -3.6, 3.6, False)
    for k in (-1, 1): m.box("", *sorted((k * 4.2, k * 6)), -24, 24.6, -3.4, 3.4, "du"); m.box("trim", *sorted((k * 4.0, k * 6)), 11.4, 12, -3.7, 3.7); m.box("", *sorted((k * 5.0, k * 6)), -24, 20, -4.6, 4.6, "d")
    m.box("trim", -6, 6, 24.4, 25.5, -4.4, 4.4)
    for k in (-1, 1): m.box("", -6, 6, 25.5, 26.4, *sorted((k * 3.9, k * 4.4)), "d"); [m.box("", x - .6, x + .6, 26.4, 27.4, *sorted((k * 3.9, k * 4.4)), "d") for x in (-4.5, -1.5, 1.5, 4.5)]
    for i in range(3): k = g.choice((-1, 1)); ivy(m, g.uniform(-4, 4), 25.4, k * 4.4, g.uniform(4, 11), g.uniform(.8, 1.7), g, (0, 0, k))
    return m
def viaduct_end(): return torn(viaduct(), lambda p: .5 + .22 * (p[..., 1] - 16) + 1.3 * ragged(p, 1.6) - p[..., 0], 1.2)
def gatehouse():                                     # two round towers with the road between them, along X
    m = Facets(); [tower(m, 0, z, 0, h, 5.0, 17, 18, 5, 16, 6) for z, h in ((-10.2, 52), (10.2, 45))]
    with m.at(turn=TAU / 4): m.pierced("", -6, 6, 20, 42, [(0, 3.6, 25.5, 31, 3.6)], -4, 4); m.slab("trim", bow(0, 3.6, 31, 3.6), bow(0, 4.3, 31, 4.3), -4.3, 4.3, False); [m.box("", x - .7, x + .7, 42, 43.8, -4, 4, "d") for x in (-4.6, -1.5, 1.5, 4.6)]; m.box("trim", -6, 6, 41.4, 42, -4.4, 4.4)
    return m
def keep_tower(h, r, top, broke, seed):
    m = Facets(); g = np.random.default_rng(seed); tower(m, 0, 0, 0, h, r, top, 18, 4, 14, 5); m = torn(m, lambda p: broke + .9 * p[..., 0] + 1.6 * ragged(p, 1.6) - p[..., 1], 1.4) if broke else m; ivy(m, 0, min(broke or h, h) * .8, r, h * .4, 1.6, g); ivy(m, r, h * .5, 0, h * .3, 1.3, g, (1, 0, 0)); rubble(m, "", 9, r + 5, g, 1.6, r) if broke else None; return m
def wall(): m = Facets(); g = np.random.default_rng(5); rampart(m, (-6, 0), (6, 0), 0, 9, 2.0, 9); ivy(m, 1.5, 9, .2, 6, 1.6, g); return m
def wall_broken(): return torn(wall(), lambda p: 5.5 - .75 * p[..., 0] + 1.0 * ragged(p) - p[..., 1], 1.2)

# ---- the side of steel
def pipes(m, W, D, H, g):
    for i in range(int(g.integers(2, 5))):
        x = g.uniform(-W * .85, W * .85); y1 = H * g.uniform(.4, .98); k = g.choice((-1, 1)); m.tube("pipe", [(x, -2, D + .35), (x, y1 * .6, D + .35), (x + k * 1.2, y1 * .6 + 1.2, D + .35), (x + k * 1.2, y1, D + .35), (x + k * 1.2, y1 + .4, D - .4)], .22, 5)
def roofstuff(m, W, D, y, g, mast=True):
    m.box("trim", -W - .2, W + .2, y - .3, y + .9, -D - .2, D + .2, "d"); a = g.uniform(-.5, .5, 4)
    with m.at(a[0] * W, y + .9, a[1] * D): m.turned("unit", [(1.3, 0), (1.3, 2.6), (.2, 3.4)], 10, True)
    m.box("unit", a[2] * W - 1.1, a[2] * W + 1.1, y + .9, y + 2.6, a[3] * D - .9, a[3] * D + .9, "d")
    if mast: x, z = a[1] * W, a[0] * D; h = g.uniform(5, 13); m.tube("pipe", [(x, y, z), (x, y + h, z)], [.16, .06], 4); [m.box("pipe", x - .8 + .2 * j, x + .8 - .2 * j, y + h * (.5 + .16 * j), y + h * (.5 + .16 * j) + .08, z - .05, z + .05) for j in range(3)]
def block(W, D, H, seed, sign=None, edge=None, broke=0.):
    """A tower of stacked boxes. Its windows are painted by a shader. sign: how high its upright sign is; edge: a strip of light down one corner."""
    m = Facets(); g = np.random.default_rng(seed); n = max(2, round(H / 13)); cuts = np.linspace(0, H, n + 1); cuts[1:-1] += g.uniform(-2, 2, n - 1); w0 = []
    for i in range(n):
        f = 1 - .10 * i / n; w, d = W * f * (1 + .10 * (i % 2)), D * f * (1 + .10 * ((i + seed) % 2)); x, z = (g.uniform(-.06, .06, 2) * W) if i else (0, 0); w0.append((w, d, x, z)); y0, y1 = cuts[i], cuts[i + 1]
        m.box("", x - w, x + w, y0 - (6 if i == 0 else 0), y1, z - d, z + d); m.box("trim", x - w - .3, x + w + .3, y1 - .5, y1 + .2, z - d - .3, z + d + .3)
        for k in (-1, 1): m.box("trim", x + k * w - .3, x + k * w + .3, y0 - (6 if i == 0 else 0), y1, z + d - .3, z + d + .25, "d")
        if broke: [m.box("floor", x - w + .1, x + w - .1, y - .25, y, z - d + .1, z + d - .1) for y in np.arange(y0 + 3.2, y1, 3.2)]
        for _ in range(int(H / 14)):                 # boxes that hum on the walls
            t = int(g.integers(0, 3)); y = g.uniform(y0 + 1, max(y0 + 1.5, y1 - 2)); a, c = (w, z + d) if t == 0 else (d, w)
            with m.at(x if t else 0, 0, 0, (0, TAU / 4, -TAU / 4)[t]): u = g.uniform(-a, a) * .8; m.box("unit", u - .6, u + .6, y, y + .9, c - .1, c + .65)
        if i and g.uniform() < .5: y = y0 + g.uniform(1, 4); m.box("trim", x - w * .7, x + w * .7, y, y + .2, z + d, z + d + 1.5); m.box("pipe", x - w * .7, x + w * .7, y + 1.0, y + 1.1, z + d + 1.4, z + d + 1.5)
    w, d, x, z = w0[0]; pipes(m, w, d, cuts[1], g); m.box("trim", -w - .1, w + .1, 3.4, 3.9, d, d + 1.6); m.box("shop", -w * .75, w * .75, .5, 3.0, d + .02, d + .06, "b")
    if sign: y = 5 + g.uniform(0, 3); u = g.choice((-1, 1)) * w * .82; m.box("trim", u - .22, u + .22, y - .3, y + sign + .3, d + .3, d + 3.5); [m.box("sign", u + k * .24 - .03, u + k * .24 + .03, y, y + sign, d + .5, d + 3.3) for k in (-1, 1)]; [m.box("pipe", u - .08, u + .08, v, v + .16, d - .5, d + .5) for v in (y + 1, y + sign - 1)]
    if sign and seed % 2 == 0: y = cuts[1] + 2; m.box("trim", -w * .62, w * .62, y - .3, y + 6.3, d + .3, d + .8); m.box("sign", -w * .58, w * .58, y, y + 6, d + .8, d + .86, "b")
    if edge: k = edge; m.box("edge", *sorted((k * (w + .34), k * (w + .50))), 4, cuts[1] - 1, d - .1, d + .1); m.box("edge", -w - .3, w + .3, H + .2, H + .36, w0[-1][3] + w0[-1][1] + .3, w0[-1][3] + w0[-1][1] + .42)
    if broke: b = g.uniform(-.5, .5, 2); return torn(m, lambda p: H * broke + 1.6 * (b[0] * p[..., 0] + b[1] * p[..., 2]) + 2.0 * ragged(p, 1.8) - p[..., 1], 1.6)
    w, d, x, z = w0[-1]
    with m.at(x, 0, z): roofstuff(m, w, d, H, g)
    return m
def skydeck():                                       # 12 m along X of the new bridge; its road is at y = 25.5
    m = Facets(); q = [(-4.6, 25.5), (-4.6, 24.4), (-2.6, 22.8), (2.6, 22.8), (4.6, 24.4), (4.6, 25.5)]
    for a, b in zip(q, q[1:]): m.face("", (-6, a[1], a[0]), (6, a[1], a[0]), (6, b[1], b[0]), (-6, b[1], b[0]), out=(0, (a[1] + b[1]) / 2 - 24.6, (a[0] + b[0]) / 2))
    m.face("road", (-6, 25.5, -4.6), (-6, 25.5, 4.6), (6, 25.5, 4.6), (6, 25.5, -4.6), out=(0, 1, 0)); [m.box("floor", x - .3, x + .3, 22.6, 25.4, -4.4, 4.4) for x in (-5.7, 5.7)]
    for k in (-1, 1): m.box("trim", -6, 6, 25.5, 26.5, *sorted((k * 4.2, k * 4.6)), "d"); m.box("edge", -6, 6, 25.0, 25.16, *sorted((k * 4.62, k * 4.72)))
    return m
def skydeck_end(): return torn(skydeck(), lambda p: p[..., 0] + 1.5 + .5 * ragged(p, 1.4) - .4 * (p[..., 1] - 24), 1.0)
def pillar(): m = Facets(); m.box("", -1.6, 1.6, -30, 21, -1.6, 1.6, "d"); m.slab("", [(-1.8, 17), (1.8, 17)], [(-4.4, 22.8), (4.4, 22.8)], -1.4, 1.4); m.box("trim", -1.9, 1.9, 8, 8.8, -1.9, 1.9); return m
def gantry():                                        # stands over the new road as the gatehouse does over the old one
    m = Facets(); [m.box("", -2.2, 2.2, -8, 52, *sorted((k * 5.4, k * 9.2)), "d") for k in (-1, 1)]; [m.box("trim", -2.5, 2.5, y, y + .8, *sorted((k * 5.2, k * 9.5))) for k in (-1, 1) for y in (12, 25, 38, 51.4)]; m.box("", -2.6, 2.6, 36, 46, -5.6, 5.6); [m.box("sign", x - .05, x + .05, 37, 45, -5, 5) for x in (-2.66, 2.66)]; [m.box("edge", -2.32, -2.2, 0, 50, *sorted((k * 5.3, k * 5.42))) for k in (-1, 1)]
    [m.tube("pipe", [(0, 52, k * 7.3), (0, 70, k * 7.3)], [.4, .1], 5) for k in (-1, 1)]; return m
def pole(): m = Facets(); m.tube("", [(0, -1, 0), (0, 5.4, 0), (0, 6.0, .5), (0, 6.1, 1.8)], .10, 5); m.box("edge", -.10, .10, 5.95, 6.03, .8, 1.9); m.box("", -.3, .3, -.5, .7, -.3, .3); return m
def crate(): m = Facets(); m.box("", -3, 3, 0, 2.6, -1.25, 1.25, "d"); [m.box("trim", x - .06, x + .06, .1, 2.5, -1.32, 1.32, "du") for x in np.arange(-2.7, 2.8, .6)]; return m

# ---- the tower that is both. In half its size: 36 m wide, 118 m high; the tear is at x = 0
def tear(p): return .10 * np.sin(p[..., 1] * .11) * 26 + 1.5 * ragged(p, 3.0)
def half_med():
    m = Facets(); g = np.random.default_rng(9)
    for i, (W, y0, y1) in enumerate(((17, -6, 26), (15.5, 26, 50), (13.5, 50, 72), (11, 72, 90))):
        for t, a, c in SIDES(W, W):
            with m.at(turn=t):
                m.box("", -a, a, y0, y1, c - 1.2, c, "bud"); n = (3, 3, 2, 2)[i]; m.box("trim", -a - .5, a + .5, y1 - .9, y1 + .3, c - .3, c + .6); m.box("trim", -a - .1, a + .1, max(y0, 0) + 1, max(y0, 0) + 1.5, c, c + .3)
                for j in range(n): x = (-a + (j + .5) * 2 * a / n) * .92; win(m, x, max(y0, 0) + 4, a / n * .42, (y1 - max(y0, 0)) * .66, c, "glass", .5)
                for j in range(n + 1): x = -a + j * 2 * a / n; m.box("", x - .9, x + .9, y0, y1 - 4, c, c + 1.8, "d"); m.box("trim", x - 1.1, x + 1.1, y1 - 4, y1 - 3.4, c, c + 2.0)
                k = round(a * 2 / 2.4); [m.box("", x - .7, x + .7, y1 + .3, y1 + 2.0, c - .8, c + .3, "d") for x in np.linspace(-a + 1, a - 1, k)]
        m.box("floor", -W + 1, W - 1, y1 - 1, y1 - .2, -W + 1, W - 1); [m.box("floor", -W + 1, W - 1, y - .5, y, -W + 1, W - 1) for y in np.arange(max(y0, 0) + 8, y1 - 3, 8)]
    for x, z, y, h, r, top in ((-17, 17, 0, 52, 4.4, 20), (-17, -17, 0, 60, 4.4, 20), (-13.5, 13.5, 48, 40, 3.0, 16), (-13.5, -13.5, 48, 44, 3.0, 16), (-4, 17.5, 0, 34, 3.4, 14)): tower(m, x, z, y, h, r, top, 14, 4, 8, 5)
    m.box("floor", -11, 11, 89, 90, -11, 11); cone(m, 12.5, 90, 34, 8); rose(m, -8.5, 38, 15.5, 3.6)
    m = torn(m, lambda p: -1.2 - tear(p) - p[..., 0], 1.6)
    for i in range(16): z = g.uniform(-14, 14); ivy(m, -17.3, g.uniform(8, 46), z, g.uniform(4, 11), g.uniform(1, 2), g, (-1, 0, 0)); ivy(m, g.uniform(-16, -3), g.uniform(8, 50), 17.4 if i % 2 else 15.8, g.uniform(4, 12), g.uniform(1, 2), g)
    return m
def half_neo():
    m = Facets(); g = np.random.default_rng(10); T = ((17, 17, 0, -6, 30), (15, 16, 1, 30, 54), (16, 14, -.5, 54, 76), (12, 12.5, 0, 76, 98), (8, 9, 1, 98, 112))
    for i, (W, D, x, y0, y1) in enumerate(T):
        m.box("", x - W, x + W, y0, y1, -D, D); m.box("trim", x - W - .5, x + W + .5, y1 - 1.0, y1 + .4, -D - .5, D + .5); [m.box("floor", x - W + .2, x + W - .2, y - .35, y, -D + .2, D - .2) for y in np.arange(max(y0, 0) + 4, y1 - 1, 4)]
        for z in np.linspace(-D, D, 4): m.box("trim", x + W - .2, x + W + .7, y0, y1, z - .5, z + .5, "d")
        m.box("trim", x + W - 1, x + W + .4, y0, y1, D - .5, D + .5, "d"); m.box("trim", 5.6, 6.6, y0, y1, D - .2, D + .5, "d"); m.box("edge", x + W + .1, x + W + .45, max(y0, 1) + .5, y1 - 1.4, D + .5, D + .62)
        for _ in range(10): u, y = g.uniform(1, W - 2), g.uniform(max(y0, 0) + 2, y1 - 3); m.box("unit", u - .9, u + .9, y, y + 1.2, D - .1, D + .9)
    m.box("trim", 8.6, 14.0, 9, 49.6, 17, 17.8); m.box("sign", 9.0, 13.6, 9.6, 49, 17.8, 17.9, "b"); m.box("trim", 16, 17.6, 60, 74, -9, 9); m.box("sign", 17.6, 17.7, 61, 73, -8.4, 8.4, "l")
    for x, z, h in ((4, 3, 24), (6, -3, 15), (3, -5, 10)): m.tube("pipe", [(x, 112, z), (x, 112 + h, z)], [.5, .08], 5)
    [m.tube("pipe", [(u, -4, 17.6), (u, 28, 17.6), (u + 1.5, 32, 17.2), (u + 1.5, 52, 16.8)], .4, 6) for u in (3.2, 4.4)]
    return torn(m, lambda p: p[..., 0] - 1.2 + tear(p), 1.6)

BUILT = {"med_a": lambda: wreck(house(2.5, 3.0, 2, 4.0, door=.5), 2.5, 3.0, 7.6, 1), "med_b": lambda: wreck(house(3.2, 3.4, 2, 5.0, door=.55), 3.2, 3.4, 6.4, 2), "med_c": lambda: wreck(house(2.4, 2.8, 3, 4.2, door=-.45), 2.4, 2.8, 10.5, 3, .9), "med_church": lambda: wreck(church(), 6, 13, 27, 4, .5), "med_viaduct": viaduct, "med_end": viaduct_end, "med_gate": gatehouse, "med_tower": lambda: keep_tower(34, 4.6, 14, 0, 6), "med_stump": lambda: keep_tower(34, 5.0, 14, 25, 7), "med_wall": wall, "med_gap": wall_broken, "med_half": half_med,
         "neo_a": lambda: block(4.2, 3.8, 24, 1, 11, 1), "neo_b": lambda: block(4.8, 4.0, 36, 2, 16), "neo_c": lambda: block(4.0, 3.8, 50, 3, 18, -1), "neo_d": lambda: block(4.4, 4.0, 18, 4, 8), "neo_e": lambda: block(4.8, 4.0, 40, 5, 14, None, .72), "neo_f": lambda: block(4.4, 4.0, 26, 6, None, None, .7), "neo_big": lambda: block(9, 9, 92, 7, 34, 1), "neo_tall": lambda: block(8, 8, 118, 8, 30, -1), "neo_deck": skydeck, "neo_end": skydeck_end, "neo_pillar": pillar, "neo_gate": gantry, "neo_pole": pole, "neo_crate": crate, "neo_half": half_neo}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "eras.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

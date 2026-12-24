"""Sculpts Istanbul, the second city of Act 2, into godot/showcase/istanbul.glb: wooden houses with bays, a stone tower, a great domed hall torn in two, ferries, the broken suspension bridge and the lamp of coloured glass that hangs from it.

Everything faces +Z and stands on y = 0. The hall is one half of it, on the side of -X; its open side looks towards +X. The bridge's deck lies along X.
Usage: python tools/sculpt/istanbul.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, bow, A
TAU = 2 * np.pi

def ev(W, D, floors, cols, bays, door=0, up=.55):
    """A wooden town house. Its upper floors lean out over the street: bays = [(left, right, how far)]. floors: heights, cols: where the windows are."""
    m = Facets(); H = sum(floors); t = .2; lip = .75; m.box("stone", -W - .08, W + .08, -5, .5, -D - .08, D + .08, "du"); y = floors[0]
    m.box("", -W, W, .5, y, -D, D - t, "fdu"); low = [(c, .52, .0 if i == door else 1.0, 2.35, .14 if i != door else .3) for i, c in enumerate(cols)]; m.pierced("", -W, W, .0, y, low, D - t, D)
    for i, (c, w, a, b, r) in enumerate(low): m.opening(c, w, a, b, r, D, t, "door" if i == door else "glass", .11, i != door)
    m.box("stone", cols[door] - .9, cols[door] + .9, -5, .02, D, D + .6, "bd")
    m.box("", -W, W, y, H, -D, D, "d"); m.box("trim", -W - .06, W + .06, y - .10, y + .10, -D - .06, D + .06)
    for a, b, far in bays:                          # the closed balconies, with windows on three sides
        z = D + far; m.box("", a, b, y, H - .12, D, z, "b"); n = max(1, round((b - a) / 1.15)); yy = y
        for x in np.linspace(a + .2, b - .2, max(2, n)): m.slab("trim", [(x - .08, y - .75), (x + .08, y - .75)], [(x - .08, y), (x + .08, y)], D, D + .16); m.face("trim", (x - .08, y - .75, D + .16), (x + .08, y - .75, D + .16), (x + .08, y, z - .1), (x - .08, y, z - .1), out=(0, -1, 1)); [m.face("trim", (x + k * .08, y - .75, D + .16), (x + k * .08, y, z - .1), (x + k * .08, y, D), out=(k, 0, 0)) for k in (-1, 1)]
        for h in floors[1:]:
            for i in range(n): c = a + (b - a) * (i + .5) / n; w = min(.40, (b - a) / n / 2 - .12); m.box("glass", c - w, c + w, yy + .75, yy + h * .82, z, z + .03, "b"); frame(m, c, w, yy + .75, yy + h * .82, z)
            for k, x in ((-1, a), (1, b)):
                with m.at(x, 0, D + far / 2, k * np.pi / 2): w = far / 2 - .16; m.box("glass", -w, w, yy + .75, yy + h * .82, 0, .03, "b"); frame(m, 0, w, yy + .75, yy + h * .82, 0)
            m.box("trim", a - .05, b + .05, yy - .06, yy + .10, D, z + .06, "b"); yy += h
        for x in (a, b): m.box("trim", x - .07, x + .07, y, H, z - .07, z + .06)
    yy = y
    for h in floors[1:]:
        for c in cols:
            if not any(a - .3 < c < b + .3 for a, b, _ in bays): m.box("glass", c - .42, c + .42, yy + .75, yy + h * .82, D, D + .03, "b"); frame(m, c, .42, yy + .75, yy + h * .82, D)
        for k in (-1, 1):
            with m.at(k * W, 0, 0, k * np.pi / 2): [(m.box("glass", c - .36, c + .36, yy + .8, yy + h * .8, 0, .03, "b"), frame(m, c, .36, yy + .8, yy + h * .8, 0)) for c in (-D * .5, D * .5)]
        with m.at(0, 0, -D, np.pi): [(m.box("glass", c - .36, c + .36, yy + .8, yy + h * .8, 0, .03, "b"), frame(m, c, .36, yy + .8, yy + h * .8, 0)) for c in cols]
        yy += h
    for a in (-1, 1): [m.box("trim", *sorted((a * (W - .14), a * (W + .06))), .5, H, *sorted((b * (D - .14), b * (D + .06))), "d") for b in (-1, 1)]
    out = max([f for *_, f in bays] + [0]); hip(m, W + lip, -D - lip, D + out + lip, H, up); return m
def frame(m, c, w, a, b, z):
    """A flat frame with bars round a window."""
    for x0, x1 in ((c - w - .09, c - w), (c + w, c + w + .09), (c - .025, c + .025)): m.box("trim", x0, x1, a - .05, b + .09, z, z + .08, "b")
    for y0, y1 in ((a - .12, a), (b, b + .10), ((a + b * 2) / 3 - .03, (a + b * 2) / 3 + .03)): m.box("trim", c - w - .09, c + w + .09, y0, y1, z, z + (.13 if y0 < a else .08), "b")
def hip(m, W, z0, z1, H, up, rows=7):
    """A low roof with four slopes and wide eaves, in rows of tiles like steps."""
    d = (z1 - z0) / 2; c = (z0 + z1) / 2; m.box("trim", -W, W, H - .02, H + .12, z0, z1); s = min(W, d); f = lambda k: (W - s * k, d - s * k, H + .12 + s * k * up)
    for i in range(rows):
        a, b, y = f(i / rows); a2, b2, y2 = f((i + 1) / rows); y += .10; P = lambda a, b, y: [(-a, y, c + b), (a, y, c + b), (a, y, c - b), (-a, y, c - b)]; p, q, r = P(a, b, y), P(a2, b2, y2), P(a, b, y - .14)
        for k in range(4):
            n = [(0, 1, 1), (1, 1, 0), (0, 1, -1), (-1, 1, 0)][k]; j = (k + 1) % 4; e = [p[k], p[j], q[j], q[k]]; e = [x for i_, x in enumerate(e) if np.linalg.norm(A(*x) - A(*e[i_ - 1])) > 1e-6]
            if len(e) > 2: m.face("roof", *e, out=n)
            m.face("ridge" if i % 3 == 0 else "roof", r[k], r[j], p[j], p[k], out=(n[0], 0, n[2]))
    a, b, y = f(1); m.tube("ridge", [(-a - .1, y + .06, c - b), (a + .1, y + .06, c + b)] if W > d else [(0, y + .06, c - b - .1), (0, y + .06, c + b + .1)], .14, 6)
    for i, j in ((-1, -1), (1, -1), (-1, 1), (1, 1)): m.tube("ridge", [(i * W, H + .22, c + j * d), (i * a, y + .10, c + j * b)], .10, 5)
EVS = {"a": lambda: ev(2.5, 2.7, (3.1, 2.9), (-1.3, 1.3), [(-1.9, 1.9, 1.0)]), "b": lambda: ev(3.3, 2.8, (3.2, 2.9, 2.7), (-2.2, 0, 2.2), [(-2.9, -.7, .9), (.7, 2.9, .9)], 1), "c": lambda: ev(2.2, 2.6, (3.0, 2.8, 2.7), (-1.1, 1.1), [(-1.5, 1.5, 1.1)], 1), "d": lambda: ev(4.6, 3.2, (3.4, 3.2, 2.8), (-3.4, -1.2, 1.2, 3.4), [(-1.9, 1.9, 1.3)], 1, .5)}

def tower():                                         # a round watch tower with a pointed hat, 46 m
    m = Facets(); m.turned("", [(7.4, -12), (7.0, 1.0), (6.4, 4), (6.1, 28.5)], 28); m.turned("trim", [(6.1, 28.2), (7.3, 29.0), (7.3, 29.7), (0, 29.7)], 28, True); m.turned("", [(5.3, 29.6), (5.2, 35.5)], 24); m.turned("trim", [(5.2, 35.2), (6.0, 35.6), (6.0, 36.0), (5, 36.1)], 28, True)
    for y in (4.0, 12.0, 20.0): m.turned("trim", [(6.42, y), (6.55, y + .15), (6.5, y + .5), (6.2, y + .55)], 28)
    m.turned("roof", [(6.5, 35.9), (5.2, 37.4), (3.6, 40.2), (1.9, 43.6), (.5, 46.4)], 24, True); m.turned("gold", [(.55, 46.2), (.8, 46.9), (.3, 47.5), (.55, 48.1), (.12, 48.7), (0, 50.5)], 10)
    for i in range(28):
        a = i * TAU / 28; m.tube("iron", [(7.1 * np.sin(a), 29.7, 7.1 * np.cos(a)), (7.1 * np.sin(a), 30.8, 7.1 * np.cos(a))], .04, 4)
    for y in (30.2, 30.8): m.tube("iron", [(7.1 * np.sin(a), y, 7.1 * np.cos(a)) for a in np.linspace(0, TAU, 41)], .05, 4)
    for i in range(12):
        with m.at(0, 0, 0, i * TAU / 12):
            m.opening(0, .72, 30.6, 33.0, .72, 5.24, .1, "glass", .2)
            for y in ((22.6, 6.15), (14.4, 6.2), (6.6, 6.3)) if i % 2 else (): m.opening(0, .55, y[0], y[0] + 2.0, .55, y[1], .1, "glass", .2)
    with m.at(0, 0, 0): m.opening(0, 1.2, 0, 2.8, 1.0, 7.0, .2, "door", .3, sill=False)
    return m
def hall():
    """Half of a round hall, 21 m to its wall and 38 m high, cut open where the city tore. Inside: galleries, shops under arches and a floor of tiles."""
    m = Facets(); R = 21.; n = 24; T = np.linspace(np.pi, TAU, n + 1); at = lambda r, y, a: (r * np.sin(a), y, r * np.cos(a))
    def shell(part, prof, turn=False): m.grid(part, [[at(r, y, a) for a in T] for r, y in prof], turn=turn)
    def cut(part, prof):                             # the broken face of a wall, at both ends
        for a, k in ((T[0], 1), (T[-1], 1)): [m.face(part, at(p[0], p[2], a), at(p[1], p[2], a), at(q[1], q[2], a), at(q[0], q[2], a), out=(1, 0, 0)) for p, q in zip(prof, prof[1:])]
    shell("stone", [(R + 1.2, -14), (R + 1.0, .6), (R, .9)]); shell("", [(R, .8), (R, 11.0)]); shell("trim", [(R, 10.8), (R + .7, 11.3), (R + .7, 11.9), (R - 4, 12.6)]); shell("in", [(R - 1.4, .3), (R - 1.4, 11.8)], True); cut("cut", [(R - 1.4, R, y) for y in (.3, 6, 11.8)])
    shell("", [(R - 3.6, 12.2), (R - 3.6, 17.6)]); shell("trim", [(R - 3.6, 17.4), (R - 3.1, 17.8), (R - 3.1, 18.2), (R - 4.4, 18.5)]); shell("in", [(R - 5, 11.6), (R - 5, 18.4)], True); cut("cut", [(R - 5, R - 3.6, y) for y in (11.8, 18.4)]); shell("in", [(R - 1.4, 11.8), (R - 5, 11.7)], True)
    U = np.linspace(0, np.pi / 2, 10); r0, h0 = R - 4.2, 15.0; dome = [(r0 * np.cos(u), 18.3 + h0 * np.sin(u)) for u in U]; ins = [((r0 - .9) * np.cos(u), 18.3 + (h0 - .9) * np.sin(u)) for u in U]; shell("dome", dome); shell("azul", ins, True); cut("cut", [(a[0], b[0], (a[1] + b[1]) / 2) for a, b in zip(ins, dome)])
    for i in range(0, n + 1, 3): m.tube("rib", [at(r * 1.005, y + .05, T[i]) for r, y in dome], .16, 5)
    m.turned("gold", [(1.4, 33.1), (.9, 33.8), (1.3, 34.6), (.4, 35.6), (.7, 36.3), (.1, 37.0), (0, 39)], 12)
    m.face("floor", *[at(R - 1.3, .3, a) for a in T][::-1], out=(0, 1, 0))
    for y in np.arange(-13, 0, 1.6): m.face("cut", (0, y, -R - 1), (0, y + 1.6, -R - 1), (0, y + 1.6, R + 1), (0, y, R + 1), out=(1, 0, 0))
    for i in range(1, n, 2):
        a = T[i]
        with m.at(0, 0, 0, a):
            window(m, 1.0, 3.2, 7.4, R + .05); window(m, .8, 13.4, 15.8, R - 3.55)
            with m.at(0, 0, R - 1.45, np.pi): window(m, 1.5, .4, 3.6, 0, "shop"); window(m, .9, 7.2, 9.2, 0)
            with m.at(0, 0, R - 5.05, np.pi): window(m, .8, 13.4, 15.8, 0)
    for i in range(0, n + 1, 4):                     # small domes round the foot of the great one, and pillars that hold the gallery
        x, _, z = at(R - 1.4, 0, T[i]); m.tube("trim", [at(R - 3.4, .3, T[i]), at(R - 3.4, 5.6, T[i])], .42, 10)
        if 0 < i < n:
            with m.at(x, 12.0, z): m.turned("trim", [(1.7, 0), (1.7, .5), (1.5, .6)], 12); m.turned("dome", [(1.5, .55), (1.45, 1.1), (1.0, 2.0), (0, 2.5)], 14); m.turned("gold", [(.2, 2.4), (.3, 2.8), (0, 3.6)], 8)
    m.grid("trim", [[at(R - 1.3, 5.6, a) for a in T], [at(R - 4.2, 5.6, a) for a in T], [at(R - 4.2, 6.1, a) for a in T], [at(R - 1.3, 6.1, a) for a in T]], flat=True, turn=True); m.tube("gold", [at(R - 4.1, 7.0, a) for a in T], .07, 5); [m.tube("gold", [at(R - 4.1, 6.1, a), at(R - 4.1, 7.0, a)], .04, 4) for a in np.linspace(np.pi, TAU, 49)]
    return m
def window(m, w, a, b, z, part="glass"):
    q = bow(0, w, b, w * 1.15, 8); m.face(part, (-w, a, z), (w, a, z), *[(x, y, z) for x, y in q[::-1]], out=(0, 0, 1)); m.slab("trim", q, bow(0, w + .28, b, w * 1.15 + .32, 8), z - .1, z + .16, False); [m.box("trim", *sorted((k * w, k * (w + .28))), a, b, z - .1, z + .16, "b") for k in (-1, 1)]; m.box("trim", -.05, .05, a, b + w, z, z + .08, "b") if part == "glass" else None

def ferry():                                         # 17 m, white, with a tall funnel; its bow points to +Z
    m = Facets(); L_ = 8.5; rows = []
    for s in np.linspace(-1, 1, 13):
        b = 2.5 * (1 - abs(s) ** 3.4) ** .8 + .12; top = 1.1 + .7 * max(0, s) ** 2 + .3 * max(0, -s) ** 3; rows.append([(b * np.interp(t, [-1, -.5, 0, .5, 1], [-1, -.82, 0, .82, 1]), -1.3 + (top + 1.3) * np.interp(abs(t), [0, .4, 1], [0, .12, 1]), s * L_) for t in np.linspace(-1, 1, 9)])
    m.grid("hull", rows, turn=True); R_ = A(*rows); [m.tube("trim", R_[:, k], .12, 6) for k in (0, -1)]; m.grid("deck", [[(r[0][0] * .96, .8, r[0][2]), (r[-1][0] * .96, .8, r[0][2])] for r in rows], turn=True); [m.grid("band", R_[:, c] * A(1.02, 1, 1), turn=True) for c in ([6, 7], [1, 2])]
    for y, w, l, h in ((.8, 2.15, 6.0, 2.3), (3.2, 1.9, 4.6, 2.1)):
        m.box("", -w, w, y, y + h, -l, l, "d"); m.box("trim", -w - .35, w + .35, y + h, y + h + .16, -l - .6, l + .6); n = int(l * 2 / 1.0)
        for i in range(n):
            z = -l + (i + .5) * 2 * l / n
            for k in (-1, 1): m.box("glass", *sorted((k * w, k * (w + .03))), y + .8, y + h - .35, z - .36, z + .36, "l" if k > 0 else "r")
        for k in (-1, 1): m.box("glass", -w + .3, w - .3, y + .8, y + h - .35, *sorted((k * l, k * (l + .03))), "b" if k > 0 else "f")
        for k in (-1, 1): m.tube("iron", [(k * (w + .3), y + h + 1.0, -l - .5), (k * (w + .3), y + h + 1.0, l + .5)], .035, 4); [m.tube("iron", [(k * (w + .3), y + h + .1, z), (k * (w + .3), y + h + 1.0, z)], .03, 4) for z in np.linspace(-l - .5, l + .5, 10)]
    m.box("", -1.2, 1.2, 5.45, 7.2, 1.8, 3.6, "d"); m.box("glass", -1.05, 1.05, 6.0, 6.9, 3.6, 3.64, "b"); m.box("trim", -1.4, 1.4, 7.2, 7.35, 1.6, 3.9)
    with m.at(0, 5.4, -.8, lean=-.12): m.turned("funnel", [(.95, 0), (.88, 2.6)], 14); m.turned("band", [(.90, 1.5), (.90, 2.1)], 14); m.turned("iron", [(.88, 2.6), (.98, 2.7), (.95, 3.1), (.6, 3.1), (.6, 2.4)], 14)
    m.tube("iron", [(0, 7.3, 2.6), (0, 10.4, 2.5)], [.07, .03], 5)
    for k in (-1, 1): 
        with m.at(k * 2.55, 4.1, -3.2, roll=np.pi / 2): m.turned("ring", [(.42, -.06), (.55, 0), (.42, .08), (.30, 0), (.42, -.06)], 14)
    for z in (-5.2, 5.2): m.tube("iron", [(-2.1, 1.0, z), (-1.5, 9.0, z), (0, 11.5, z), (1.5, 9.0, z), (2.1, 1.0, z)], .07, 5); m.tube("iron", [(0, 11.4, z), (0, 13.0, z)], .16, 6)      # what it hangs from
    return m
def pylon():                                         # one tower of the great bridge, 128 m above its foot; the road passes through it along X
    m = Facets(); f = lambda y: 9.0 - 3.2 * y / 128
    for k in (-1, 1):
        for i in range(8): a, b = i * 16., (i + 1) * 16.; za, zb = k * f(a), k * f(b); w, v = 2.6 - .09 * i, 2.6 - .09 * (i + 1); lo = [(-w, a, za - w), (w, a, za - w), (w, a, za + w), (-w, a, za + w)]; hi = [(-v, b, zb - v), (v, b, zb - v), (v, b, zb + v), (-v, b, zb + v)]; [m.face("", lo[j], lo[(j + 1) % 4], hi[(j + 1) % 4], hi[j], out=((0, 0, -1), (1, 0, 0), (0, 0, 1), (-1, 0, 0))[j]) for j in range(4)]; m.box("trim", -v - .25, v + .25, b - .5, b + .1, zb - v - .25, zb + v + .25)
        m.box("stone", -5, 5, -16, 1.5, k * 9 - 5, k * 9 + 5); m.box("trim", -5.4, 5.4, 1.5, 2.2, k * 9 - 5.4, k * 9 + 5.4)
        with m.at(0, 128, k * f(128)): m.box("gold", -2.4, 2.4, 0, 1.2, -1.6, 1.6); m.turned("gold", [(1.6, 1.2), (1.9, 2.6), (.6, 4.2), (.9, 5.0), (0, 8.5)], 12)
        for y in np.arange(6, 126, 5.0): m.box("lit", 2.4 - .0028 * y * 5, 2.62 - .0028 * y * 5, y, y + 2.2, k * f(y) - .5, k * f(y) + .5, "l"); m.box("lit", -2.62 + .0028 * y * 5, -2.4 + .0028 * y * 5, y, y + 2.2, k * f(y) - .5, k * f(y) + .5, "r")
    for a, b in ((44, 68), (68, 92), (92, 116)):
        for s in (-1, 1): m.tube("", [(0, a, s * (f(a) - 1)), (0, b, -s * (f(b) - 1))], .75, 6)
    for y in (30, 44, 68, 92, 118): z = f(y) - 1.5; m.box("", -1.8, 1.8, y - 1.6, y + 1.6, -z, z, "bf"); m.box("trim", -2.1, 2.1, y + 1.6, y + 2.1, -z, z, "bf")
    return m
def deck():                                          # 6 m of the bridge's road, along X, 10 m wide
    m = Facets(); m.box("road", -3, 3, -.25, 0, -4.2, 4.2); m.box("", -3, 3, -1.1, -.25, -5.2, 5.2); [m.box("line", -1.4, 1.4, 0, .03, z - .12, z + .12, "d") for z in (0,)]; [m.box("line", -3, 3, 0, .03, z - .08, z + .08, "d") for z in (-3.9, 3.9)]
    for k in (-1, 1):
        m.box("trim", -3, 3, -.25, .25, *sorted((k * 4.2, k * 5.2))); [m.box("iron", x - .05, x + .05, .25, 1.4, k * 5.0 - .05, k * 5.0 + .05, "d") for x in (-2.5, -1.5, -.5, .5, 1.5, 2.5)]; m.box("iron", -3, 3, 1.35, 1.5, k * 5.0 - .08, k * 5.0 + .08); m.box("iron", -3, 3, -3.6, -3.3, k * 4.6 - .2, k * 4.6 + .2)
        m.tube("iron", [(-3, -1.1, k * 4.6), (0, -3.4, k * 4.6), (3, -1.1, k * 4.6)], .14, 4)
    m.box("iron", -.15, .15, -3.5, -3.2, -4.6, 4.6); return m
LAMP = [(0.10, -1.02), (.30, -.98), (.58, -.82), (.82, -.56), (.96, -.24), (1.0, .06), (.93, .36), (.76, .62), (.52, .80), (.36, .88)]
def lantern(fine=False):                             # a lamp of coloured glass, 1 m to its side. Its shader paints the tiles
    m = Facets(); n = 64 if fine else 20; h = np.linspace(0, len(LAMP) - 1, 40 if fine else 12); k = np.arange(len(LAMP)); prof = [(np.interp(x, k, [a for a, _ in LAMP]), np.interp(x, k, [b for _, b in LAMP])) for x in h]
    m.turned("glass", prof, n); s = 40 if fine else 14
    m.turned("brass", [(.34, .86), (.46, .90), (.46, .95), (.30, 1.0), (.27, 1.14), (.38, 1.22), (.38, 1.27), (.16, 1.36), (.10, 1.52), (.06, 1.60)], s); m.turned("brass", [(0, -1.38), (.05, -1.30), (.03, -1.22), (.10, -1.14), (.07, -1.08), (.20, -1.02), (.34, -.95), (.33, -.90)], s)
    m.tube("brass", [(.10 * np.cos(a), 1.66 + .10 * np.sin(a), 0) for a in np.linspace(0, TAU, 13)], .025, 6)
    if fine:
        for i in range(12): a = i * TAU / 12; m.tube("brass", [(r * 1.004 * np.sin(a), y, r * 1.004 * np.cos(a)) for r, y in LAMP], .012, 5); m.tube("brass", [(.44 * np.sin(a), .92, .44 * np.cos(a)), (.56 * np.sin(a), .98, .56 * np.cos(a)), (.60 * np.sin(a), 1.10, .60 * np.cos(a)), (.52 * np.sin(a), 1.12, .52 * np.cos(a))], [.02, .02, .015, .006], 5)
        for y, r in ((-.24, .962), (.36, .932)): m.tube("brass", [(r * np.sin(a), y, r * np.cos(a)) for a in np.linspace(0, TAU, 65)], .016, 5)
        m.turned("core", [(0, -.42), (.22, -.32), (.34, -.04), (.26, .22), (0, .36)], 20)
    return m
def isle():                                          # a piece of ground that came along: flat on top, 5 m to its side, pointed below
    m = Facets(); g = np.random.default_rng(5); n = 12; t = np.arange(n) * TAU / n; r = lambda k, q: k * (1 + q * g.uniform(-1, 1, n)); P = [(r(5.4, .06), 0 * t), (r(5.2, .08), t * 0 - .9), (r(4.2, .15), -2.6 + g.uniform(-.5, .5, n)), (r(2.7, .22), -5.0 + g.uniform(-.7, .7, n)), (r(1.2, .3), -7.6 + g.uniform(-.8, .8, n)), (t * 0 + .05, t * 0 - 9.6)]
    rows = [np.stack([a * np.sin(t), b, a * np.cos(t)], 1) for a, b in P[::-1]]; m.grid("", rows, True, True); m.face("top", *rows[-1], out=(0, 1, 0)); return m
def arch():                                          # one arch of the old stone bridge, 9 m along X, its road at y = 0
    m = Facets(); W = 4.5; q = bow(0, 3.5, -6.0, 3.6, 10)
    m.slab("", q, [(x, -.5) for x, _ in q], -3, 3, False); [m.box("", *sorted((k * 3.5, k * W)), -16, -.5, -3, 3, "d") for k in (-1, 1)]; m.box("trim", -W, W, -.6, 0, -3.3, 3.3); m.slab("trim", q, bow(0, 3.95, -6.0, 4.05, 10), -3.12, 3.12, False)
    for k in (-1, 1): m.box("", -W, W, 0, .95, *sorted((k * 2.9, k * 3.3))); m.box("trim", -W, W, .95, 1.1, *sorted((k * 2.8, k * 3.4)))
    return m
def cypress():
    m = Facets(); g = np.random.default_rng(3); m.turned("wood", [(.22, -.6), (.16, 1.4)], 7); n = 9; t = np.arange(n); prof = [(.55, .9), (1.05, 2.0), (1.15, 3.6), (.95, 5.6), (.65, 7.4), (.3, 9.0), (0, 10.2)]; m.turned("", prof, n, True, wave=lambda a, i: 1 + .16 * g.uniform(-1, 1, n)); return m
def plank():                                         # one board of the hanging footbridge, laid across the way; the way runs along X
    m = Facets(); m.box("", -.42, .42, -.12, 0, -1.6, 1.6); [m.box("iron", -.06, .06, -.16, 1.1, k * 1.5 - .05, k * 1.5 + .05) for k in (-1, 1)]; return m

BUILT = {**{"ev_" + k: v for k, v in EVS.items()}, "watch": tower, "hall": hall, "ferry": ferry, "pylon": pylon, "deck": deck, "lantern": lantern, "greatlamp": lambda: lantern(True), "isle": isle, "arch": arch, "cypress": cypress, "plank": plank}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "istanbul.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

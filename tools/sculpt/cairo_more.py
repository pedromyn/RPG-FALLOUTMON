"""Sculpts the four landmarks that Cairo got when it grew, into godot/showcase/cairo_more.glb: an hourglass with a village on its sand (hours), an inkwell with a quill 150 m high (well, quill), a lantern that keeps a star (starlamp), and a book out of which a palace of paper folds up (popup).

Everything faces +Z and stands on y = 0. Usage: python tools/sculpt/cairo_more.py [name ...]
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A
from cairo import point
TAU = 2 * np.pi

GLASS = [(22, 12), (25.5, 20), (26, 29), (22, 38), (12, 46), (3.4, 51), (3.4, 53), (12, 58), (22, 66), (26, 75), (25.5, 84), (22, 92)]
def hours():                                         # 104 m
    m = Facets(); r = lambda y: float(np.interp(y, [p[1] for p in GLASS], [p[0] for p in GLASS]))
    for y, s in ((0, 1), (104, -1)):
        q = [(31, 0), (32, 2), (32, 4), (29, 5), (29, 9), (27, 10), (25, 12)]; q = [(a, y + s * b) for a, b in q]; q = q if s > 0 else q[::-1]; m.turned("", q, 16, True); m.turned("gold", [(32.6, y + s * 2.2 - .7), (33, y + s * 2.2), (32.6, y + s * 2.2 + .7)], 16, True); m.turned("stripe", [(29.3, y + s * 7 - .9), (29.3, y + s * 7 + .9)], 16, True)
        m.turned("", [(25, y + s * 11.9), (0, y + s * 11.9)] if s > 0 else [(0, y + s * 11.9), (25, y + s * 11.9)], 16)
    m.turned("gold", [(32, 104), (20, 107), (9, 109), (6, 113), (0, 121)], 16)
    for k in range(6):
        a = k * TAU / 6 + .5; m.tube("gold" if k % 2 else "dome", [(28.4 * np.sin(a), 9 + 86 * t, 28.4 * np.cos(a)) for t in np.linspace(0, 1, 9)], [1.7, 1.2, 1.5, 1.1, 1.8, 1.1, 1.5, 1.2, 1.7], 8)
        for y in (30, 52, 74):
            with m.at(28.4 * np.sin(a), y, 28.4 * np.cos(a)): m.turned("gold", [(1.4, -1.2), (2.3, 0), (1.4, 1.2)], 8)
    m.turned("glass", GLASS, 28)
    m.turned("sand", [(r(13) - .8, 12.6), (r(20) - .8, 20), (r(25) - .8, 25), (15, 27.5), (7, 31.5), (1.2, 35)], 24); m.turned("sand", [(3, 52), (r(58) - .8, 58), (r(66) - .8, 66), (r(72) - .8, 72), (14, 70), (5, 65), (0, 62)], 24); m.turned("fall", [(1.0, 33), (.8, 62)], 8)
    return m
def well():                                          # a pot of cut glass, 44 m, with ink that runs over
    m = Facets(); m.turned("cover", [(25, -2), (28, 2), (30, 12), (29, 23), (21, 31), (14, 34), (13, 38)], 10, True); m.turned("gold", [(13, 37), (18, 38.5), (18.6, 41), (18, 43.5), (15.5, 44), (14.5, 42)], 20); m.turned("gold", [(28.6, 1), (30.4, 3), (29.6, 5)], 10, True); m.turned("ink", [(15.2, 42.6), (0, 42.9)], 20)
    for i in range(10):
        with m.at(turn=(i + .5) * TAU / 10): R = 29.4 * np.cos(np.pi / 10); q = point(0, 3.6, 14, 4.4, 4); m.slab("gold", [(x * 1.12, 7.6) for x, _ in q], [(x * 1.12, y + .5) for x, y in q], R - .6, R + .5); m.slab("lit", [(x, 8.2) for x, _ in q], q, R - .6, R + .75)
    return m
def quill():                                         # it stands in the pot and leans; its foot is at the origin
    m = Facets(); n = 41; t = np.linspace(0, 1, n); spine = lambda u: A(34 * u ** 1.7, 150 * u, -10 * u ** 2); m.tube("trim", [spine(u) for u in t], list(1.7 * (1 - .8 * t)), 8)
    for s in (-1, 1):
        for i in range(24):                          # barbs, some of them parted
            u0 = .26 + .73 * i / 24; u1 = u0 + .73 / 24 * (1.0 if (i * 7 + s) % 5 else .72); w = lambda u: (17 if s < 0 else 12) * np.sin(np.pi * min(1, (u - .20) / .80) ** .72) + .4; rows = []
            for u in (u0, u1): p = spine(u); rows.append([p + A(s * w(u) * k, 9.5 * k ** 1.4 + .5, 3.2 * np.sin(k * 2.2) + s * .4) for k in (0, .33, .66, 1)])
            m.grid("feather2" if u0 > .78 or i % 6 == 2 else "feather", rows, turn=s < 0); m.grid("feather2" if u0 > .78 or i % 6 == 2 else "feather", rows, turn=s > 0)
    return m
def starlamp():                                      # 84 m; you can walk in under it
    m = Facets(); n = 8; f = np.pi / n
    for i in range(n):
        a = (i + .5) * TAU / n; m.tube("gold", [(27 * np.sin(a), 0, 27 * np.cos(a)), (26 * np.sin(a), 8, 26 * np.cos(a)), (20 * np.sin(a), 17, 20 * np.cos(a)), (17 * np.sin(a), 22, 17 * np.cos(a))], [1.5, 1.2, 1.4, 1.8], 8); m.box("trim", 27 * np.sin(a) - 2, 27 * np.sin(a) + 2, -1, 1.4, 27 * np.cos(a) - 2, 27 * np.cos(a) + 2)
        m.tube("gold", [(17 * np.sin(a), 22, 17 * np.cos(a)), (24 * np.sin(a), 38, 24 * np.cos(a)), (19 * np.sin(a), 56, 19 * np.cos(a))], 1.0, 6)
        for y, r0, r1, h in ((22, 17, 24, 16), (38, 24, 19, 18)):             # a pane in two tones and its lattice
            P = lambda b, k, d=0.: A((r0 + (r1 - r0) * k - .3 + d) * np.sin(b), y + h * k, (r0 + (r1 - r0) * k - .3 + d) * np.cos(b)); a0, a1 = a, a + TAU / n; L = lambda s, k, d=0.: P(a0, k, d) * (1 - s) + P(a1, k, d) * s
            m.face(["pane", "pane2"][(i + (y > 30)) % 2], L(0, 0), L(1, 0), L(1, 1), L(0, 1), out=tuple((L(.5, .5) * A(1, 0, 1)))); [m.tube("gold", [L(s0, k0, .4), L(s1, k1, .4)], .32, 4) for s0, k0, s1, k1 in ((0, .5, .5, 1), (.5, 1, 1, .5), (1, .5, .5, 0), (.5, 0, 0, .5), (.25, .25, .75, .75), (.75, .25, .25, .75))]
    for y, r in ((21.6, 18), (37.6, 25), (55.4, 20)): m.turned("gold", [(r - 1, y - 1), (r + .8, y - .2), (r + .8, y + 1), (r - 1, y + 1.8)], 8, True, None, f)
    m.turned("trim", [(3, 19), (12, 20.5), (17, 22)], 8, True, None, f); m.turned("dome", [(20, 56), (20.5, 61), (17, 67.5), (10, 73), (4, 76.5), (2, 79)], 16); m.turned("gold", [(2, 78), (3.4, 80), (2, 82), (.6, 84), (0, 90)], 10)
    for i in range(16):
        a = i * TAU / 16
        with m.at(20.6 * np.sin(a), 57.6, 20.6 * np.cos(a)): m.turned("lit", [(0, -1.1), (1.1, 0), (0, 1.1)], 6)
    return m
def paper(m, part, prof, z, hs=(), thick=.8):        # a sheet standing up: prof is its upper edge from left to right; hs: pointed holes (cx, w, start, rise)
    xs = sorted(set([x for x, _ in prof] + [q for h in hs for q in np.linspace(h[0] - h[1], h[0] + h[1], 9)])); top = lambda x: float(np.interp(x, [p[0] for p in prof], [p[1] for p in prof]))
    def low(x):
        for cx, w, y, rise in hs:
            if abs(x - cx) < w - 1e-6: return y + rise * (1 - (abs(x - cx) / w) ** 1.7)
        return 0.
    for a, b in zip(xs, xs[1:]): c = (a + b) / 2; e = (b - a) * 1e-3; la, lb = low(a + e), low(b - e); m.slab(part, [(a, la), (b, lb)], [(a, max(top(a + e), la + .2)), (b, max(top(b - e), lb + .2))], z - thick / 2, z + thick / 2)
def edge(m, prof, z, k=1.0):                          # a painted line along the upper edge, on both sides
    for a, b in zip(prof, prof[1:]):
        if abs(a[0] - b[0]) + abs(a[1] - b[1]) > .05 and max(a[1], b[1]) > 1: [m.slab("gold", [(a[0], max(0, a[1] - k)), (b[0] + 1e-3, max(0, b[1] - k))], [a, (b[0] + 1e-3, b[1])], *sorted((z + o * .42, z + o * .62)), False) for o in (-1, 1)]
def panes(m, x0, x1, y, n, z, w=.8, h=2.6):
    for x in np.linspace(x0, x1, n): q = point(x, w, y + h * .55, h * .45, 4); [m.slab("lit", [(a, y) for a, _ in q], q, *sorted((z + o * .42, z + o * .58))) for o in (-1, 1)]
def dome(cx, r, y, h): q = [(1, 0), (.985, .34), (.87, .60), (.62, .82), (.32, .97), (.10, 1.13), (.03, 1.30)]; return [(cx - r - .01, y)] + [(cx - r * u, y + h * v) for u, v in q] + [(cx, y + h * 1.52)] + [(cx + r * u, y + h * v) for u, v in q[::-1]] + [(cx + r + .01, y)]
def spire(cx, w, y): return [(cx - w - .01, 0), (cx - w, y), (cx - w * 1.7, y + .1), (cx - w * 1.7, y + 2), (cx - w * .8, y + 2.1), (cx - w * .8, y + 8), (cx, y + 15), (cx + w * .8, y + 8), (cx + w * .8, y + 2.1), (cx + w * 1.7, y + 2), (cx + w * 1.7, y + .1), (cx + w, y), (cx + w + .01, 0)]
def popup():                                         # a book that lies open, 130 by 96 m, 5 high at its back; the palace stands on it
    m = Facets()
    for s in (-1, 1):
        q = [(s * 66 * u, 1.2 + 3.4 * np.sin(np.pi * min(1, .12 + u * .95)) * (1 - .4 * u)) for u in np.linspace(0, 1, 12)]; q = q if s > 0 else q[::-1]; m.slab("cover", [(x, -1.5) for x, _ in q], [(x, .4) for x, _ in q], -50, 50); m.slab("edge", [(x, .4) for x, _ in q], q, -48, 48); m.grid("page", [[(x, y + .06, z) for x, y in q] for z in np.linspace(48, -48, 5)])
    P = [(-58, 26)] + dome(-44, 9, 26, 15) + dome(-16, 13, 32, 24) + dome(16, 13, 32, 24) + dome(44, 9, 26, 15) + [(58, 26)]; paper(m, "blue", P, -34, [(-44, 6, 10, 9), (-16, 8, 14, 12), (16, 8, 14, 12), (44, 6, 10, 9)]); edge(m, P, -34); [panes(m, c - 5, c + 5, 29.5 if abs(c) < 20 else 22, 5, -34) for c in (-44, -16, 16, 44)]
    P = [(-17, 48)] + dome(0, 16, 48, 32) + [(17, 48)]; paper(m, "blue", P, -40); edge(m, P, -40, 1.4); panes(m, -10, 10, 41, 7, -40, 1.0, 4)
    for x, h, z in ((-54, 58, -30), (54, 58, -30), (-30, 74, -38), (30, 74, -38)): P = spire(x, 2.6, h); paper(m, "coral", P, z); [m.box("gold", x - 2.7, x + 2.7, y, y + 1.1, z - .6, z + .6) for y in np.arange(12, h, 11)]; panes(m, x, x, h - 6, 1, z, .8, 3.6)
    P = [(-46, 20)] + dome(-30, 9, 20, 13) + [(-14, 22)] + dome(0, 12, 26, 20) + [(14, 22)] + dome(30, 9, 20, 13) + [(46, 20)]; paper(m, "coral", P, -14, [(-30, 6, 7, 8), (0, 8, 12, 11), (30, 6, 7, 8), (-42, 2.4, 6, 4), (42, 2.4, 6, 4)]); edge(m, P, -14); [panes(m, c - 5, c + 5, 17.4 if c else 26, 5, -14, .7, 2.2) for c in (-30, 0, 30)]
    P = [(-36, 13), (-36, 16), (-30, 16), (-30, 13), (-24, 13), (-24, 16), (-18, 16), (-18, 13), (-12, 14)] + dome(0, 8.4, 16, 9) + [(12, 14), (18, 13), (18, 16), (24, 16), (24, 13), (30, 13), (30, 16), (36, 16), (36, 13)]; P = [(x + 1e-3 * i, y) for i, (x, y) in enumerate(P)]; paper(m, "cream", P, 8, [(-27, 4, 5, 5), (0, 6, 9, 6), (27, 4, 5, 5)]); panes(m, -34, -20, 10.8, 4, 8, .6, 1.8); panes(m, 20, 34, 10.8, 4, 8, .6, 1.8)
    for x, z, h in ((-50, 16, 13), (-42, 28, 10), (48, 18, 14), (40, 30, 9), (-20, 30, 7), (22, 33, 7), (-58, 2, 16), (58, 0, 15)): paper(m, "leaf", [(x - h * .4, .5), (x - h * .46, h * .5), (x - h * .3, h * .8), (x, h), (x + h * .3, h * .8), (x + h * .46, h * .5), (x + h * .4, .5)], z, (), .6)
    a = np.linspace(0, TAU, 25); m.slab("gold", [(26, 85) for k in a], [(26 + (10 if i % 3 else 13) * np.cos(k), 85 + (10 if i % 3 else 13) * np.sin(k)) for i, k in enumerate(a)], -40.4, -39.6, False); m.tube("trim", [(26, 0, -40), (26, 76, -40)], .5, 5)
    for x, z0, z1, y in ((-56, -34, -14, 18), (56, -34, -14, 18), (-44, -14, 8, 11), (44, -14, 8, 11), (-12, -34, -14, 20), (12, -34, -14, 20)): m.box("fold", x - .3, x + .3, 0, y, z0 + .5, z1 - .5)
    return m

BUILT = {"hours": hours, "well": well, "quill": quill, "starlamp": starlamp, "popup": popup}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "cairo_more.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

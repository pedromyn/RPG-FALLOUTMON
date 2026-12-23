"""Sculpts Mexico City, the seventh city, into godot/showcase/mexico.glb: painted houses that stand in a lake, flower boats, floating gardens, a church, and a stepped pyramid 200 m high with a bowl on its top that runs over.

Everything faces +Z. y = 0 is the water; houses and the church go down to y = -4.
Usage: python tools/sculpt/mexico.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A, bow
TAU = 2 * np.pi

# ---- houses
def pane(m, x, y, z, w, h, g, balcony=False):
    m.face("lit" if g.random() < .2 else "glass", (x - w, y, z + .02), (x + w, y, z + .02), (x + w, y + h, z + .02), (x - w, y + h, z + .02), out=(0, 0, 1)); m.box("wood", x - .05, x + .05, y, y + h, z, z + .1, "bud"); [m.box("wood", x - w, x + w, y + h * k - .04, y + h * k + .04, z, z + .1, "blr") for k in (.33, .66)]
    [m.box("trim", *sorted((x + s * w, x + s * (w + .24))), y - .05, y + h, z, z + .14, "bd") for s in (-1, 1)]; m.box("trim", x - w - .34, x + w + .34, y + h, y + h + .34, z, z + .2, "b"); m.box("trim", x - w - .3, x + w + .3, y - .2, y, z, z + .22, "b")
    if balcony: m.box("trim", x - w - .45, x + w + .45, y - .2, y - .02, z, z + 1, "b"); m.rail(x - w - .4, x + w + .4, y - .02, z, z + .95, 1, .24); [m.box("bloom", x + u - .2, x + u + .2, y + .72, y + 1.12, z + .82, z + 1.2) for u in (-.7, -.1, .5)]
def casa(seed, w, floors, arcade=False, top=0):
    """w: half its width; its front is at z = 4. arcade: open arches at the water; top: 0 a parapet, 1 a curved gable."""
    m = Facets(); g = np.random.default_rng(seed); H = 1.2 + 3.7 * floors; n = max(2, round(w / 1.25)); xs = [-w + 2 * w * (i + .5) / n for i in range(n)]
    if arcade:
        k = max(2, round(w / 1.7)); r = w / k - .42; hs = [(-w + 2 * w * (i + .5) / k, r, -4, 2.7, r * .95) for i in range(k)]; m.pierced("", -w, w, -4, 4.7, hs, 3.4, 4); m.box("dark", -w, w, -4, 4.7, -4, 1.6, "du"); [m.box("", s * w - .3 if s > 0 else -w, w if s > 0 else -w + .3, -4, 4.7, 1.6, 3.4, "du") for s in (-1, 1)]; m.box("", -w, w, 4.5, H, -4, 4, "u"); [m.slab("trim", bow(h[0], h[1], h[3], h[4], 6), bow(h[0], h[1] + .26, h[3], h[4] + .26, 6), 4, 4.12, False) for h in hs]; lo = 1
    else:
        m.box("", -w, w, -4, H, -4, 4, "du"); lo = 0; m.box("base", -w - .06, w + .06, -4, 1.5, -4.06, 4.08, "du")
    for f in range(lo, floors):
        for i, x in enumerate(xs):
            y = 1.7 + 3.7 * f if f else 1.8
            if f == 0 and i == n // 2: m.box("wood", x - .8, x + .8, .9, 3.8, 4, 4.14, "b"); m.box("trim", x - 1.05, x + 1.05, 3.8, 4.1, 4, 4.24, "b"); [m.box("trim", *sorted((x + s * .8, x + s * 1.05)), .9, 3.8, 4, 4.24, "b") for s in (-1, 1)]
            else: pane(m, x, y, 4, .62, 2.1 if f else 1.7, g, f == 1 and i % 2 == 0)
        if f: m.box("trim", -w - .05, w + .05, 1.0 + 3.7 * f, 1.25 + 3.7 * f, 4, 4.16, "b")
    with m.at(turn=np.pi): [pane(m, x, 1.9 + 3.7 * f, 4, .6, 1.6, g) for x in xs[::2] for f in range(floors)]
    m.box("trim", -w - .1, w + .1, H - .1, H + .15, -4.1, 4.2, "d"); m.box("roof", -w + .3, w - .3, H + .1, H + .18, -3.7, 3.7, "d"); [m.box("", *q, H + .15, H + .95, *z, "d") for q, z in (((-w, w), (3.7, 4)), ((-w, w), (-4, -3.7)), ((-w, -w + .3), (-3.7, 3.7)), ((w - .3, w), (-3.7, 3.7)))]; m.box("trim", -w - .08, w + .08, H + .95, H + 1.12, 3.6, 4.1, "")
    if top: q = bow(0, w * .62, H + 1.0, w * .42, 10); m.slab("", [(x, H + .9) for x, _ in q], q, 3.7, 4); m.slab("trim", q, bow(0, w * .62 + .2, H + 1.0, w * .42 + .22, 10), 3.62, 4.1)
    for i in range(3): x, z = g.uniform(-w + 1, w - 1), g.uniform(-3, 2); a = g.integers(0, 3); (m.box("base", x - .6, x + .6, H + .15, H + 1.7, z - .6, z + .6, "d") if a == 0 else m.box("bloom", x - .7, x + .7, H + .15, H + 1.0, z - .4, z + .4, "d") if a == 1 else m.box("leaf", x - .5, x + .5, H + .15, H + 1.8, z - .5, z + .5, "d"))
    return m
def church():                                        # two towers and a tiled dome, 30 m high
    m = Facets(); m.box("", -5.5, 5.5, -4, 15, -14, 9, "d"); m.box("", -10, -5.5, -4, 16.5, 3.5, 9.3, "d"); m.box("", 5.5, 10, -4, 16.5, 3.5, 9.3, "d"); m.box("trim", -10.3, 10.3, 14.8, 15.6, 3.2, 9.7)
    q = bow(0, 1.9, 4.6, 1.9, 8); m.slab("wood", [(x, -4) for x, _ in q], q, 9, 9.15); m.slab("trim", q, bow(0, 2.5, 4.6, 2.5, 8), 9, 9.5); [m.box("trim", *sorted((s * 1.9, s * 2.5)), -4, 4.6, 9, 9.5) for s in (-1, 1)]; [m.box("trim", s * 4.2 - .4, s * 4.2 + .4, -4, 14.8, 9, 9.7) for s in (-1, 1)]
    ring = lambda r: [(r * np.cos(a), 10.4 + r * np.sin(a)) for a in np.linspace(0, TAU, 17)]; m.slab("trim", ring(1.35), ring(1.9), 9, 9.4, False); m.slab("lit", [(0, 10.4)] * 17, ring(1.35), 9, 9.1, False); q = bow(0, 5.5, 15.6, 3.4, 12); m.slab("", [(x, 15.6) for x, _ in q], q, 8.4, 9.2); m.slab("trim", q, bow(0, 5.9, 15.6, 3.8, 12), 8.2, 9.5)
    for s in (-1, 1):
        for i, (y, r, h) in enumerate(((16.5, 2.6, 5.6), (22.8, 2.0, 4.4))):
            with m.at(s * 7.75, y, 6.4):
                for t in range(4):
                    with m.at(turn=t * np.pi / 2): m.pierced("", -r, r, 0, h, [(0, r * .42, .6, h * .55, r * .42)], r - .4, r); m.box("trim", -r - .3, r + .3, h - .1, h + .5, r - .5, r + .4); m.box("trim", r - .35, r + .25, 0, h, r - .35, r + .25)
                m.box("dark", -.5, .5, h * .35, h * .75, -.5, .5); m.turned("gold", [(.9, h * .30), (.7, h * .42), (.45, h * .62), (0, h * .7)], 10)
        with m.at(s * 7.75, 27.6, 6.4): m.turned("tile", [(2.1, 0), (2.0, 1), (1.4, 2.1), (.4, 2.7), (.35, 3.6), (0, 4.4)], 12)
    with m.at(0, 15, -6): m.turned("", [(4.6, 0), (4.6, 3.6)], 8, True); m.turned("trim", [(4.6, 3.3), (5.1, 3.6), (5.1, 4.1), (4.6, 4.2)], 8, True); m.turned("tile", [(4.8, 4.1), (4.7, 5.6), (3.9, 7.4), (2.5, 8.7), (.9, 9.3)], 16); m.turned("trim", [(.9, 9.2), (.9, 10.8), (1.2, 11)], 8); m.turned("gold", [(1.2, 11), (.7, 11.9), (0, 13)], 8)
    [m.box("lit", s * 5.5 - .03, s * 5.5 + .03, 6, 10, z - .8, z + .8) for s in (-1, 1) for z in (-11, -6, -1)]; return m

# ---- on the water
def boat():                                          # a flat flower boat, 11 m long along Z, with a painted arch in front
    m = Facets(); z = np.linspace(-5.6, 5.6, 9); lift = .9 * np.abs(z / 5.6) ** 3
    with m.at(turn=-np.pi / 2): m.slab("", list(zip(z, -.35 + lift)), list(zip(z, .55 + lift)), -1.35, 1.35); m.slab("band", list(zip(z, .35 + lift)), list(zip(z, .6 + lift)), -1.42, 1.42); m.slab("deck", list(zip(z, .5 + lift)), list(zip(z, .62 + lift)), -1.25, 1.25)
    for x in (-1.2, 1.2): [m.box("post", x - .06, x + .06, .5, 3.1, k - .06, k + .06) for k in (-3.2, 0, 3.2)]
    q = bow(0, 1.55, 3.0, .7, 8); m.slab("roof", q, [(x, y + .12) for x, y in q], -3.7, 3.7); [m.box("bench", *sorted((s * .55, s * 1.05)), .62, 1.1, -3, 3) for s in (-1, 1)]; m.box("table", -.32, .32, .62, 1.35, -2.6, 2.6)
    q = bow(0, 1.65, 2.5, 1.5, 12); r = bow(0, 1.2, 2.6, .85, 12); m.slab("arch", r, q, 3.75, 3.95)
    for i, (x, y) in enumerate(q + bow(0, 1.42, 2.6, 1.2, 9)):
        with m.at(x, y, 3.98, lean=np.pi / 2): m.turned(["bloom", "bloom2", "bloom3"][i % 3], [(.26, 0), (.20, .16), (0, .22)], 7)
    return m
def garden():                                        # a floating bed, 14 by 6 m, with rows of flowers
    m = Facets(); g = np.random.default_rng(4); m.box("soil", -7, 7, -1, .55, -3, 3, "d"); [m.tube("wood", [(-7.1, .1 + .3 * k, s * 3.02), (7.1, .1 + .3 * k, s * 3.02)], .13, 5) for k in (0, 1) for s in (-1, 1)]; [m.box("wood", x - .08, x + .08, -1, .9, s * 3.1 - .08, s * 3.1 + .08) for x in np.linspace(-6.8, 6.8, 8) for s in (-1, 1)]
    for j, z in enumerate((-2.2, -1.1, 0, 1.1, 2.2)):
        for i in range(17):
            with m.at(-6.4 + .8 * i, .5, z + g.uniform(-.1, .1), g.uniform(0, 6), size=g.uniform(.8, 1.2)): m.turned("leaf", [(.12, 0), (.34, .16), (.14, .34)], 5, True); m.turned("bloom" if (j + i // 6) % 3 else "bloom2", [(.10, .3), (.33, .38), (.30, .58), (.05, .68)], 6, True)
    return m
def willow(): m = Facets(); g = np.random.default_rng(6); k = 1 + g.uniform(-.13, .13, (8, 9)); m.tube("wood", [(0, -1.5, 0), (.1, 3, 0)], [.3, .2], 6); m.turned("leaf", [(.3, 1.2), (1.1, 2.4), (1.45, 4.4), (1.3, 6.6), (1.0, 8.6), (.6, 10.2), (.25, 11.4), (0, 12)], 9, False, lambda a, i: k[i]); return m
def bridge():                                        # stone, 12 m along X, over a canal; its road is at 1.2 at both ends
    m = Facets(); x = np.linspace(-7, 7, 15); y = 1.2 + 2.3 * np.cos(x / 14 * np.pi) ** 1.2; low = np.where(np.abs(x) < 5, .2 + 2.6 * np.sqrt(np.clip(1 - (x / 5) ** 2, 0, 1)), -3.); m.slab("", list(zip(x, low)), list(zip(x, y)), -2, 2); [m.slab("trim", list(zip(x, y - .1)), list(zip(x, y + .75)), *sorted((s * 1.75, s * 2.1))) for s in (-1, 1)]; [m.box("trim", u - .3, u + .3, 0, 3.0, s * 1.95 - .3, s * 1.95 + .3) for u in (-6.8, 6.8) for s in (-1, 1)]; return m
def dock(): m = Facets(); [m.box("", -3 + .5 * i + .02, -2.52 + .5 * i, .74, .88, -1.4, 1.4, "") for i in range(12)]; [m.box("wood", x - .14, x + .14, -3.5, 1.5, 1.2, 1.48) for x in (-2.6, .4)]; m.box("wood", -3, 3, .5, .74, 1.0, 1.2); return m
def stand():                                         # a market stall with an awning
    m = Facets(); m.box("wood", -1.5, 1.5, 0, 1, -.5, .6); m.box("table", -1.65, 1.65, 1, 1.1, -.6, .75); [m.box("wood", x - .05, x + .05, 0, 2.9, z - .05, z + .05) for x in (-1.5, 1.5) for z in (-.7, .9)]
    for i in range(6): m.face("roof" if i % 2 else "band", (-1.8 + .6 * i, 2.5, 1.5), (-1.2 + .6 * i, 2.5, 1.5), (-1.2 + .6 * i, 3.1, -.9), (-1.8 + .6 * i, 3.1, -.9), out=(0, 1, 0)); m.face("roof" if i % 2 else "band", (-1.8 + .6 * i, 2.2, 1.55), (-1.2 + .6 * i, 2.2, 1.55), (-1.2 + .6 * i, 2.5, 1.5), (-1.8 + .6 * i, 2.5, 1.5), out=(0, 0, 1))
    g = np.random.default_rng(3)
    for i in range(24):
        with m.at(-1.4 + .4 * (i % 8), 1.1, -.35 + .42 * (i // 8), g.uniform(0, 6)): m.turned(["bloom", "bloom2", "bloom3", "leaf"][(i % 8) // 2], [(.05, 0), (.19, .1), (.17, .25), (0, .34)], 6)
    return m

# ---- the pyramid
STEPS = [(82 - 9.5 * i, 20. * i, 20. * (i + 1)) for i in range(7)]     # half width at the foot, foot, top
def pyramid():
    m = Facets()
    for i, (r, y0, y1) in enumerate(STEPS):
        h = y1 - y0; top = r - 4
        for t in range(4):
            with m.at(turn=t * np.pi / 2):
                m.face("", (-r, y0 - (8 if i == 0 else 0), r), (r, y0 - (8 if i == 0 else 0), r), (top, y0 + h * .5, top), (-top, y0 + h * .5, top), out=(0, 0, 1)); m.box("trim", -top - 1.4, top + 1.4, y0 + h * .5, y0 + h * .58, top - 2, top + 1.4, "b"); m.box("trim", -top - 1.4, top + 1.4, y1 - 1.6, y1, top - 2, top + 1.4, "b"); m.box("panel", -top, top, y0 + h * .58, y1 - 1.6, top - 2, top, "b")
                n = int(top / 5); w = top / n                      # the frieze: a stepped key pattern
                for j in range(-n, n):
                    x = (j + .5) * w
                    if abs(x) < 15: continue
                    b = y0 + h * .60; k = (h * .42 - 1.9) / 4; [m.box("trim", x - w * .42 + w * .2 * a, x - w * .42 + w * .2 * (a + 1), b, b + k * (a + 1), top - .2, top + .7, "bd") for a in range(4)]
                for s in (-1, 1):                    # the walls beside the water stairs
                    x0, x1 = sorted((s * 11.5, s * 15)); q = [(x0, y0, r + 5.5), (x1, y0, r + 5.5), (x1, y1 + 1.5, top + 1), (x0, y1 + 1.5, top + 1)]; m.face("trim", *q, out=(0, 1, 1)); [m.face("trim", (x, y0 - (8 if i == 0 else 0), r + 5.5), (x, y1 + 1.5, top + 1), (x, y1 - 4, top - 4), (x, y0 - (8 if i == 0 else 0), r - 4), out=(o, 0, 0)) for x, o in ((x0, -1), (x1, 1))]; m.box("trim", x0 - .7, x1 + .7, y1 - .5, y1 + 4.5, top - 3.5, top + 1.8); m.box("gold", x0 + .4, x1 - .4, y1 + 4.5, y1 + 6, top - 2.6, top + .9)
                for k in range(10): m.box("stair", -11.5, 11.5, y0 + 2 * k - (8 if i == 0 and k == 0 else 0), y0 + 2 * k + 2, top - 3, r + 4 - .9 * k, "b")
        m.box("floor", -top - 1, top + 1, y1 - .2, y1 + .02, -top - 1, top + 1, "d")
    m.box("", -14, 14, 140, 158, -14, 14, "d"); m.box("trim", -16, 16, 157, 160, -16, 16)      # the shrine, and on it the bowl
    for t in range(4):
        with m.at(turn=t * np.pi / 2): m.box("dark", -5, 5, 140, 152, 14, 14.2, "bd"); m.box("gold", -6.6, 6.6, 152, 154, 14, 15.4); [m.box("trim", *sorted((s * 5, s * 6.6)), 140, 152, 14, 15.2) for s in (-1, 1)]
        for x in (-13, 13):
            with m.at(turn=t * np.pi / 2): m.box("trim", x - 1.6, x + 1.6, 140, 158, 13, 15.6)
    m.turned("trim", [(12, 160), (8, 163), (7, 167), (12, 171)], 24); m.turned("gold", [(12, 170), (22, 173), (31, 179), (36, 187), (38, 194), (39.5, 194.6), (39.5, 196), (37, 196), (35, 189)], 40); [m.turned("trim", [(r, y), (r + 1, y + .2), (r + 1, y + 1.6), (r + .6, y + 1.8)], 40) for r, y in ((22.6, 173.4), (34.6, 185))]
    for i in range(20):
        with m.at(turn=i * TAU / 20): m.box("jade", -1.8, 1.8, 178.6, 182.6, 31.2, 34.2)
    m.turned("water", [(37.5, 194.8), (0, 196)], 40); return m

BUILT = {"mex_a": lambda: casa(1, 4.6, 2, True), "mex_b": lambda: casa(2, 3.6, 2, False, 1), "mex_c": lambda: casa(3, 5.2, 3, True, 1), "mex_d": lambda: casa(4, 4.0, 3), "mex_e": lambda: casa(5, 3.2, 1), "templo": church, "punt": boat, "bed": garden, "willow": willow, "arco": bridge, "dock": dock, "stand": stand, "pyramid": pyramid}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "mexico.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

"""Sculpts Salvador, the first city outside the dome, into godot/showcase/salvador.glb: old town houses, a church, a market, what is left of the great lift, boats, a sea fort, the Concord's garden and the jungle that sings.

Everything faces +Z and stands on y = 0; houses have foundations that reach down, for steep streets. A name like "casa_a_roof" is one part of "casa_a". The buildings are made of flat faces (facets.py), only the great tree and the crowns are cut from distances.
Usage: python tools/sculpt/salvador.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys
from railtown import *
from facets import Facets, bow, A, unit

DEEP = -4.5                                         # how far the foundations go down
def scroll(W, y, h, n=26):
    """The curling top of a front, from left to right."""
    xs = np.linspace(-W, W, n * 2 + 1); a = np.abs(xs) / W
    return [(x, y + h * np.interp(t, [0, .10, .22, .30, .34, .50, .62, .68, .84, 1.], [1., .985, .90, .74, .58, .50, .36, .20, .10, .08])) for x, t in zip(xs, a)]
def house(W, D, floors, cols, doors, top="eave", balcony="each", rise=.30, crest=1.9, w=.50, back=True):
    """W and D: half its width and depth. floors: their heights. cols: where the openings are, doors: which of them are doors on the ground floor."""
    m = Facets(); H = sum(floors); t = .28; Z = D; m.box("stone", -W - .10, W + .10, DEEP, .45, -D - .10, D + .10, "du"); m.box("stone", -W - .10, W + .10, .45, .52, -D - .10, D + .10, "d")
    m.box("", -W, W, .5, H, -D, D - t, "fd"); m.face("", (-W, .5, D - t), (W, .5, D - t), (W, H, D - t), (-W, H, D - t), out=(0, 0, 1)); y = 0.
    for f, h in enumerate(floors):
        holes = []
        for i, cx in enumerate(cols):
            if f == 0: d = i in doors; o = (cx, w * (1.12 if d else 1.), .0 if d else 1.05, 2.25, w * .9)
            else: d = False; o = (cx, w, y + .14, y + h * .70, rise)
            holes.append(o); m.opening(o[0], o[1], o[2] if o[2] else 0., o[3], o[4], Z, t, "door" if d else "glass", shutters=f > 0 and w * 4.2 < (cols[1] - cols[0] if len(cols) > 1 else 9), sill=not d)
        m.pierced("", -W, W, y, y + h, holes, D - t, D)
        for i in doors if f == 0 else []: m.box("stone", cols[i] - w - .35, cols[i] + w + .35, DEEP, .02, D, D + .55, "bd"); m.box("stone", cols[i] - w - .35, cols[i] + w + .35, DEEP, -.22, D + .55, D + .95, "bd")
        if f:                                       # balconies
            spans = [(cols[0] - w - .45, cols[-1] + w + .45)] if balcony == "long" and f == 1 else [(c - w - .42, c + w + .42) for c in cols] if balcony in ("each", "long") else []
            for a, b in spans:
                m.box("trim", a - .06, b + .06, y - .02, y + .12, Z, Z + .82, "b"); m.rail(a, b, y + .12, Z + .02, Z + .74, .92, .21)
                for x in (a + .15, b - .15): m.slab("trim", [(x - .07, y - .42), (x + .07, y - .42)], [(x - .07, y - .02), (x + .07, y - .02)], Z, Z + .28); m.box("trim", x - .07, x + .07, y - .2, y - .02, Z + .28, Z + .52, "bu")
            m.box("trim", -W - .06, W + .06, y - .16, y + .02, Z, Z + .10, "b")
        y += h
    for k in (-1, 1): m.box("trim", *sorted((k * (W - .30), k * (W + .07))), .52, H, Z - .30, Z + .07, "d"); m.box("trim", *sorted((k * (W - .30), k * (W + .07))), .52, H, -D - .07, -D + .30, "d")
    for side in (-1, 1):                              # simple windows on the sides and at the back
        y = floors[0] if len(floors) > 1 else 0
        with m.at(side * (W - .24), 0, 0, side * np.pi / 2):
            for h in floors[1:]:
                for c in ([-D * .45, D * .45] if D > 2 else [0]): m.opening(c, .42, y + .95, y + h * .70, .22, .27, .05, "glass")
                y += h
    if back:
        with m.at(0, 0, -(D - .24), np.pi):
            y = 0
            for h in floors:
                for c in cols: m.opening(c, .42, y + 1.0, y + h * .70, .22, .27, .05, "glass")
                y += h
    P = .52; R = (D + .55) * P; o = .55
    for k, (e, a, b) in enumerate(((.10, -.34, -.18), (.22, -.18, -.02), (.34, -.02, .10))): m.box("trim", -W - e * .6, W + e * .6, H + a, H + b, -D - e, D + e)
    for k in (-1, 1): m.face("", (k * W, H, -D), (k * W, H, D), (k * W, H + D * P + .12, 0), out=(k, 0, 0))
    if top == "eave":
        m.tiled("roof", (-W - .30, H + .10, D + o), (W + .30, H + .10, D + o), (0, R + .02, -D - o)); m.tiled("roof", (W + .30, H + .10, -D - o), (-W - .30, H + .10, -D - o), (0, R + .02, D + o)); m.tube("ridge", [(-W - .36, H + R + .20, 0), (W + .36, H + R + .20, 0)], .16, 8)
        for k in (-1, 1): m.tube("ridge", [(k * (W + .28), H + .20, D + o - .02), (k * (W + .28), H + R + .22, 0), (k * (W + .28), H + .20, -D - o + .02)], .12, 6)
    else:
        q = scroll(W + .05, H + .08, crest) if top == "crest" else [(-W - .05, H + .95), (W + .05, H + .95)]; base = [(x, H + .06) for x, _ in q]
        if top == "crest": m.slab("", base, q, D - .30, D + .02); m.slab("trim", [(x, y - .02) for x, y in q], [(x * 1.02, y + .13) for x, y in q], D - .40, D + .14)
        else:
            m.box("trim", -W - .10, W + .10, H + .80, H + .95, D - .32, D + .12); n = round(W * 2 / .34)
            for i in range(n):
                with m.at(-W + (i + .5) * 2 * W / n, H + .08, D - .10): m.turned("trim", [(.07, 0), (.05, .10), (.10, .30), (.05, .52), (.07, .72)], 6)
        for k in (-1, 1): m.box("trim", *sorted((k * (W - .34), k * (W + .08))), H + .06, H + (.72 if top == "crest" else 1.02), D - .40, D + .14); m.urn("trim", k * (W - .13), H + (.72 if top == "crest" else 1.02), D - .13, 1.05)
        if top == "crest": m.urn("trim", 0, H + .08 + crest + .10, D - .13, 1.)
        if top == "crest":
            with m.at(0, H + crest * .52, D + .02, lean=np.pi / 2): m.turned("trim", [(.46, 0), (.46, .10), (.32, .12), (.32, .02)], 14); m.turned("glass", [(.32, .03), (0, .03)], 14)
        L_ = D - .34; m.tiled("roof", (W + .25, H + .10, -D - o), (-W - .25, H + .10, -D - o), (0, R, D + o)); m.tiled("roof", (-W - .25, H + .10 + R - L_ * P, L_), (W + .25, H + .10 + R - L_ * P, L_), (0, L_ * P, -L_)); m.tube("ridge", [(-W - .3, H + R + .18, 0), (W + .3, H + R + .18, 0)], .15, 8)
    return m
def casa(k):
    return {"a": lambda: house(2.5, 3.0, (3.5, 3.2), (-1.15, 1.15), (0,)), "b": lambda: house(3.6, 3.2, (3.7, 3.4, 3.1), (-2.3, 0, 2.3), (0, 1), balcony="long"), "c": lambda: house(3.1, 3.0, (3.6, 3.4), (-1.95, 0, 1.95), (1,), "crest"),
        "d": lambda: house(3.2, 3.1, (3.7, 3.3, 3.0), (-2.05, 0, 2.05), (1,), "rail", "long"), "e": lambda: house(2.2, 2.6, (3.3,), (-.95, .95), (0,)), "f": lambda: house(2.6, 3.0, (3.5, 3.1, 2.9), (-1.2, 1.2), (1,), "crest", crest=1.6)}[k]()

def church():
    m = Facets(); W, D, H = 4.4, 9.0, 11.0; t = .5
    m.box("stone", -8.6, 8.6, -3, .5, -2 * D - .2, .35, "d"); m.box("", -W, W, .5, H, -2 * D, -t, "d"); m.box("", -7.4, 7.4, .5, 6.5, -2 * D + .5, -3.4, "d")
    for i in range(6): m.box("stone", -7.6, 7.6, -3, .5 - (i + 1) * .083, .35 + i * .38, .35 + (i + 1) * .38, "db")
    rows = [(0.5, 5.2, [(-2.85, .62, .5, 3.1, .62), (0, .95, .5, 3.7, .95), (2.85, .62, .5, 3.1, .62)], "door"), (5.2, 9.6, [(-2.85, .60, 6.1, 7.9, .60), (0, .60, 6.1, 7.9, .60), (2.85, .60, 6.1, 7.9, .60)], "glass"), (9.6, H, [], "")]
    for y0, y1, hs, what in rows:
        m.pierced("", -W, W, y0, y1, hs, -t, 0)
        for cx, w, a, b, r in hs: m.opening(cx, w, a, b, r, 0, t, what, .20, sill=what == "glass"); m.slab("trim", [(cx - w - .30, b + r + .30), (cx, b + r + .30), (cx + w + .30, b + r + .30)], [(cx - w - .30, b + r + .42), (cx, b + r + .85), (cx + w + .30, b + r + .42)], 0, .22)
    for y, e in ((5.05, .22), (5.25, .14), (9.75, .22), (9.95, .30), (H - .05, .20)): m.box("trim", -W, W, y, y + .18, 0, e, "b")
    for x in (-W + .25, -1.75, 1.75, W - .25): m.box("trim", x - .22, x + .22, .5, H, 0, .13, "b"); m.box("gold", x - .30, x + .30, 4.72, 5.05, 0, .20, "b"); m.box("gold", x - .30, x + .30, 9.40, 9.75, 0, .20, "b")
    q = scroll(W, H + .12, 5.2, 20); m.slab("", [(x, H) for x, _ in q], q, -t, 0); m.slab("trim", [(x, y - .05) for x, y in q], [(x * 1.02, y + .24) for x, y in q], -t - .12, .22)
    with m.at(0, H + 1.95, .0, lean=np.pi / 2): m.turned("trim", [(1.05, 0), (1.05, .20), (.78, .24), (.78, .02)], 20); m.turned("glass", [(.78, .06), (0, .06)], 20); [m.box("trim", -.04 if k else -.78, .04 if k else .78, .06, .14, -.78 if k else -.04, .78 if k else .04, "d") for k in (0, 1)]
    for k in (-1, 1): m.urn("trim", k * 3.2, H + 1.55, -.2, 1.5)
    with m.at(0, H + 5.5, -.2): m.turned("gold", [(.34, 0), (.20, .25), (.42, .75), (.30, 1.15), (0, 1.35)], 10); [m.tube("gold", [(0, .75, 0), (1.05 * np.cos(a), .75 + 1.05 * np.sin(a), 0)], [.05, .005], 4) for a in np.arange(12) * np.pi / 6]      # a sun
    m.tiled("roof", (W + .5, H - .4, -t), (W + .5, H - .4, -2 * D - .4), (-W - .5, 3.0, 0)); m.tiled("roof", (-W - .5, H - .4, -2 * D - .4), (-W - .5, H - .4, -t), (W + .5, 3.0, 0)); m.tube("ridge", [(0, H + 2.75, -t), (0, H + 2.75, -2 * D - .4)], .2, 8)
    m.face("", (-W, H, -2 * D), (W, H, -2 * D), (0, H + 2.5, -2 * D), out=(0, 0, -1))
    for k in (-1, 1): m.tiled("roof", *(((7.9, 6.3, -3.2), (7.9, 6.3, -2 * D + .2)) if k > 0 else ((-7.9, 6.3, -2 * D + .2), (-7.9, 6.3, -3.2))), (-k * 3.5, 1.8, 0)); [m.at(k * 7.2, 0, z, k * np.pi / 2).__enter__() and (m.opening(0, .6, 2.4, 4.3, .6, .2, .2, "glass", .18), m.__exit__()) for z in (-6, -9.5, -13)]
    for k in (-1, 1):                                 # the two towers
        with m.at(k * 6.3, 0, -1.9):
            w = 1.9; m.box("", -w, w, .5, 13.2, -w, w, "du")
            for y, e in ((5.05, .20), (9.75, .22), (13.05, .24), (13.3, .36), (17.3, .20), (17.5, .36)): m.box("trim", -w - e, w + e, y, y + .22, -w - e, w + e)
            for a in (-1, 1): [m.box("trim", *sorted((a * (w - .30), a * (w + .08))), .5, 17.3, *sorted((b * (w - .30), b * (w + .08))), "d") for b in (-1, 1)]
            m.box("dark", -w + .5, w - .5, 13.5, 17.3, -w + .5, w - .5, "du")
            for q in range(4):
                with m.at(0, 0, 0, q * np.pi / 2):
                    m.pierced("", -w, w, 13.4, 17.3, [(0, .78, 14.3, 15.7, .78)], w - .5, w); m.slab("trim", bow(0, .78, 15.7, .78, 6), bow(0, .96, 15.7, .96, 6), w - .02, w + .08, False); m.box("trim", -1.1, 1.1, 14.1, 14.3, w - .4, w + .16)
                    if q != 2: m.opening(0, .5, 6.2, 7.8, .5, w + .02, .06, "glass", .17); m.opening(0, .42, 1.8, 3.2, .42, w + .02, .06, "glass", .16)
                    m.urn("trim", w + .02, 17.7, w + .02, 1.25)
            with m.at(0, 14.35, 1.15): m.turned("gold", [(.62, 0), (.55, .12), (.42, .55), (.36, .95), (0, 1.15)], 12)
            m.turned("azul", [(w + .1, 17.7), (w + .02, 18.3), (w * .80, 19.5), (w * .48, 20.4), (w * .30, 20.9), (w * .36, 21.2)], 8, True, off=np.pi / 8); m.turned("azul", [(w * .36, 21.2), (w * .30, 21.9), (.12, 22.9), (0, 23.2)], 8, True, off=np.pi / 8); m.turned("gold", [(.10, 23.0), (.24, 23.3), (.10, 23.6), (.04, 24.6), (0, 24.7)], 8)
    return m
def market():
    m = Facets(); W, D = 12.0, 5.5; t = .4; cols = [-10, -7.5, -5, -2.5, 0, 2.5, 5, 7.5, 10]; F = [(0, 5.0), (5.0, 9.2)]
    m.box("stone", -W - .12, W + .12, -2, .4, -D - .12, D + .12, "d"); m.box("dark", -W + .5, W - .5, .4, 4.6, -D + .5, D - 2.6, "d"); m.box("", -W + t, W - t, 4.6, 9.2, -D + t, D - t); m.box("", -W + .5, W - .5, .4, 4.7, -D + .4, -D + .5)
    for q, (w2, d2, cs) in enumerate(((W, D, cols), (D, W, [-3.4, 0, 3.4]), (W, D, cols), (D, W, [-3.4, 0, 3.4]))):
        with m.at(0, 0, 0, q * np.pi / 2):
            low = [(c, .85 if c else 1.0, .4, 2.9, .85 if c else 1.0) for c in cs]; m.pierced("", -w2, w2, .4, 4.8, low, d2 - t, d2)
            for c, w, a, b, r in low: m.slab("trim", bow(c, w, b, r, 8), bow(c, w + .17, b, r + .17, 8), d2 - .02, d2 + .09, False); [m.box("trim", *sorted((c + k * w, c + k * (w + .17))), .4, b, d2 - .02, d2 + .09, "b") for k in (-1, 1)]; m.box("trim", c - .14, c + .14, b + r, b + r + .42, d2, d2 + .17, "b")
            high = [(c, .55, 5.7, 7.5, .55) for c in cs]; m.pierced("", -w2, w2, 4.8, 9.2, high, d2 - t, d2); [m.opening(c, w, a, b, r, d2, t, "glass") for c, w, a, b, r in high]
            for y, e in ((4.75, .16), (4.95, .28), (8.85, .16), (9.05, .32), (9.25, .48)): m.box("trim", -w2 - e, w2 + e, y, y + .20, d2 - .1, d2 + e, "b")
            for x in (-w2 + .2, w2 - .2): m.box("trim", x - .30, x + .30, .4, 9.0, d2, d2 + .10, "b")
    for s in (1, -1): m.tiled("roof", *(((-W - .5, 9.4, D + .5), (W + .5, 9.4, D + .5)) if s > 0 else ((W + .5, 9.4, -D - .5), (-W - .5, 9.4, -D - .5))), (0, 3.0, -s * (D + .5)))
    m.tube("ridge", [(-W - .5, 12.5, 0), (W + .5, 12.5, 0)], .2, 8); [m.face("", (k * W, 9.2, -D), (k * W, 9.2, D), (k * W, 12.3, 0), out=(k, 0, 0)) for k in (-1, 1)]
    q = [(x, y) for x, y in scroll(4.2, 9.4, 4.2, 18)]; m.slab("", [(x, 9.2) for x, _ in q], q, D - .4, D + .10); m.slab("trim", [(x, y - .04) for x, y in q], [(x * 1.02, y + .20) for x, y in q], D - .5, D + .30)
    with m.at(0, 11.1, D + .10, lean=np.pi / 2): m.turned("trim", [(.95, 0), (.95, .18), (.78, .22), (.78, .04)], 20); m.turned("dark", [(.78, .05), (0, .05)], 20); [m.at(x, .10, -z, 0).__enter__() and (m.turned("gold", [(r, 0), (r * .9, .06), (0, .08)], 10), m.__exit__()) for x, z, r in ((0, -.16, .30), (-.34, .16, .13), (-.13, .36, .13), (.13, .36, .13), (.34, .16, .13))]      # a paw
    for k in (-1, 1): m.urn("trim", k * 3.9, 9.9, D, 1.4); m.urn("trim", k * (W + .1), 9.45, D + .1, 1.6)
    m.urn("trim", 0, 13.7, D, 1.5)
    for c in cols[1:-1:2]:                            # striped awnings over the arches
        n = 8; [m.face("awn" if i % 2 else "awn2", (c - 1.15 + 2.3 * i / n, 3.95, D + .1), (c - 1.15 + 2.3 * (i + 1) / n, 3.95, D + .1), (c - 1.15 + 2.3 * (i + 1) / n, 3.25, D + 1.7), (c - 1.15 + 2.3 * i / n, 3.25, D + 1.7), out=(0, 1, .3)) for i in range(n)]; [m.slab("awn" if i % 2 else "awn2", bow(c - 1.15 + 2.3 * (i + .5) / n, 1.15 / n, 3.25, -.22, 4), [(x, 3.25) for x, _ in bow(c - 1.15 + 2.3 * (i + .5) / n, 1.15 / n, 0, 0, 4)], D + 1.68, D + 1.70, False) for i in range(n)]
        [m.tube("iron", [(c + k * 1.1, 2.6, D + .1), (c + k * 1.1, 3.25, D + 1.65)], .03, 5) for k in (-1, 1)]
    return m
# ---- the great lift: Ladeira wears it as a tusk now -----------------------------
def ribs(m, w, y0, tops, part="rib"):
    """The ribbed skin of the old tower; tops gives the height of each rib."""
    n = len(tops) // 4
    for q in range(4):
        with m.at(0, 0, 0, q * np.pi / 2):
            for i in range(n): x = -w + (i + .5) * 2 * w / n; m.box(part, x - .20, x + .20, y0, tops[q * n + i], w - .05, w + .24, "bd")
def stump():
    m = Facets(); w = 2.5; g = np.random.default_rng(3); tops = 6.6 + 1.6 * np.sin(np.arange(20) * .9) + g.uniform(-.9, .9, 20); m.box("stone", -w - .6, w + .6, -2, .9, -w - .6, w + .6, "d"); m.box("", -w - .35, w + .35, .9, 1.5, -w - .35, w + .35, "d"); ribs(m, w, 1.5, tops)
    for q in range(4):                                # walls with a ragged edge, open inside
        with m.at(0, 0, 0, q * np.pi / 2):
            xs = np.linspace(-w, w, 11); e = [np.interp(x, np.linspace(-w, w, 5), tops[q * 5:q * 5 + 5]) - .5 + .45 * (-1) ** i for i, x in enumerate(xs)]; e[0] = tops[q * 5] - .3; e[-1] = tops[(q * 5 + 5) % 20] - .3
            if q == 0: m.slab("", [(x, 4.3 if abs(x) < 1.1 else 1.5) for x in xs], list(zip(xs, e)), w - .5, w); m.opening(0, 1.0, 1.0, 3.4, .5, w + .02, .3, "door", .22, sill=False)
            else: m.slab("", [(x, 1.5) for x in xs], list(zip(xs, e)), w - .5, w)
            for x in (-1.0, 0, 1.0) if q else (): m.box("glass", x - .24, x + .24, 2.4, 3.6, w, w + .05, "b")
    m.box("dark", -w + .45, w - .45, 1.4, 1.7, -w + .45, w - .45)
    for i in range(9): a = i * 2.4; r = 1.6 * np.sqrt((i + .5) / 9); m.tube("iron", [(r * np.cos(a), 1.5, r * np.sin(a)), (r * np.cos(a) * 1.05, 6.5 + g.uniform(0, 2.6), r * np.sin(a)), (r * np.cos(a) * 1.5, 7.6 + g.uniform(0, 2.4), r * np.sin(a) * 1.5)], .05, 5)
    return m
def shard():                                         # a piece of the shaft that fell; it lies along X
    m = Facets(); g = np.random.default_rng(6)
    with m.at(0, 2.3, 0, roll=-np.pi / 2):
        w = 2.3; ribs(m, w, -3.2, 2.6 + g.uniform(-1.3, .8, 20)); m.box("dark", -w + .4, w - .4, -.6, -.4, -w + .4, w - .4); [m.box("", *sorted((k * (w - .4), k * w)), -3.0, 1.8, -w, w) for k in (-1, 1)]; [m.box("", -w + .4, w - .4, -3.0, 1.8 - .5 * (k > 0), *sorted((k * (w - .4), k * w))) for k in (-1, 1)]
        for i in range(7): x, z = 1.5 * np.cos(i * 2.4), 1.5 * np.sin(i * 2.4); m.tube("iron", [(x, -.5, z), (x * 1.02, 2.0, z), (x * 1.15 + .2, 2.9 + .4 * (i % 3), z * 1.1 - .3)], .05, 5); m.tube("iron", [(x, -.5, z), (x, -3.2 - .4 * (i % 3), z)], .05, 5)
        for q in range(4):
            with m.at(0, 0, 0, q * np.pi / 2): [m.box("glass", x - .24, x + .24, y, y + 1.2, w, w + .05, "b") for x in (-1, 0, 1) for y in (-2.4, -.4)]
    return m
def footbridge():                                    # from the cliff out to where the lift was: runs from z = 0 to +Z, its floor at y = 0; the end is torn off
    m = Facets(); g = np.random.default_rng(9); n = 9; s = 1.25
    for i in range(n):
        z = i * s; last = i >= n - 2; m.box("", -1.7, 1.7, -.45, 0, z, z + s * (.55 if i == n - 1 else 1))
        for k in (-1, 1):
            if not (last and k > 0): m.box("", *sorted((k * 1.5, k * 1.7)), 0, 1.05, z, z + s); m.box("rib", *sorted((k * 1.44, k * 1.78)), -.6, 3.0 if i < n - 2 else 1.6 + g.uniform(0, 1), z - .11, z + .11); m.box("rib", *sorted((k * 1.42, k * 1.80)), 1.0, 1.15, z, z + s)
    m.box("rib", -1.85, 1.85, 2.9, 3.12, -.1, s * (n - 3)); m.tiled("roof", (-2.1, 3.1, -.2), (-2.1, 3.1, s * (n - 3.3)), (2.1, .75, 0)); m.tiled("roof", (2.1, 3.1, s * (n - 3.3)), (2.1, 3.1, -.2), (-2.1, .75, 0))
    for k in range(3): m.box("rib", -1.2, 1.2, -1.9 + k * .5, -1.4 + k * .5 + .01, -1, 1.2 + k * 1.3)
    for x in (-1.1, -.3, .5, 1.2): e = n * s - .5; m.tube("iron", [(x, -.2, e), (x * 1.05, -.3, e + 1.0), (x * 1.3 + .1, -1.2 - abs(x), e + 1.5)], .04, 5)
    return m
def fort():
    m = Facets(); m.turned("", [(13.2, -4), (12.2, 3.2), (12.0, 3.6)], 28, True); m.turned("trim", [(12.0, 3.6), (12.35, 3.7), (12.35, 4.0), (12.0, 4.1)], 28, True); m.turned("", [(12.0, 4.0), (11.9, 5.2), (11.1, 5.2), (11.1, 3.7)], 28, True); m.turned("floor", [(11.2, 3.75), (0, 3.75)], 28)
    m.turned("", [(5.4, 3.7), (5.1, 8.6)], 20, True); m.turned("trim", [(5.1, 8.5), (5.5, 8.6), (5.5, 8.9), (5.1, 9.0)], 20, True); m.turned("floor", [(5.2, 9.0), (0, 9.0)], 20); m.turned("", [(1.7, 9.0), (1.6, 12.6)], 10, True); m.turned("trim", [(1.6, 12.5), (2.1, 12.6), (2.1, 12.9), (1.5, 13.0)], 10, True); m.turned("lamp", [(1.1, 12.95), (1.1, 14.3)], 10, True); m.turned("azul", [(1.5, 14.3), (1.2, 15.0), (.5, 15.6), (0, 15.8)], 10, True)
    for i in range(10): a = i * TAU / 10; m.tube("trim", [(1.2 * np.sin(a), 12.95, 1.2 * np.cos(a)), (1.2 * np.sin(a), 14.35, 1.2 * np.cos(a))], .06, 4)
    for i in range(28):
        with m.at(0, 0, 0, (i + .5) * TAU / 28): m.box("", -.75, .75, 5.1, 5.9, 11.1, 11.88, "d")
    for i in range(7):
        with m.at(0, 0, 0, i * TAU / 7): m.opening(0, .7, 4.0, 5.6, .7, 5.25, .1, "door" if i % 3 == 0 else "glass", .2, sill=False)
    return m
# ---- in the squares ------------------------------------------------------------------
def bandstand():
    m = Facets(); o = np.pi / 8; R = 3.6; m.turned("stone", [(R + .7, -.6), (R + .7, .35), (R + .35, .35), (R + .35, .7), (0, .7)], 8, True, off=o)
    P = lambda i, r: (r * np.sin(o + i * TAU / 8), r * np.cos(o + i * TAU / 8))
    for i in range(8):
        x, z = P(i, R); m.tube("iron", [(x, .7, z), (x, 1.2, z), (x, 1.25, z), (x, 4.2, z)], [.14, .11, .07, .06], 8); u, w = P(i + 1, R)
        if i != 7: [m.tube("iron", [(x, y, z), (u, y, w)], .03, 4) for y in (.85, 1.65)]; [m.tube("iron", [(x + (u - x) * k, .85, z + (w - z) * k), (x + (u - x) * k, 1.65, z + (w - z) * k)], .018, 4) for k in np.linspace(.1, .9, 9)]
        q = [(x + (u - x) * k, 4.2 - .55 * (1 - np.sin(np.pi * k) ** .6), z + (w - z) * k) for k in np.linspace(0, 1, 9)]; m.tube("trim", q, .05, 5); m.tube("trim", [(x, 4.25, z), (u, 4.25, w)], .09, 5)
    m.turned("roof", [(R + .7, 4.15), (R * .82, 4.9), (R * .50, 5.7), (R * .32, 6.0)], 8, True, off=o); m.turned("trim", [(R * .32, 5.95), (R * .32, 6.7)], 8, True, off=o); m.turned("roof", [(R * .46, 6.65), (R * .22, 7.2), (0, 7.6)], 8, True, off=o); m.turned("gold", [(.10, 7.4), (.2, 7.7), (.08, 7.9), (0, 8.7)], 8)
    return m
def fountain():
    m = Facets(); m.turned("", [(2.7, -.4), (2.7, .15), (2.35, .2), (2.45, .75), (2.6, .8), (2.6, .95), (2.2, .95), (2.15, .45)], 16, True); m.turned("water", [(2.2, .72), (0, .74)], 16); m.turned("", [(.55, .4), (.35, .8), (.28, 1.5), (.5, 1.75), (1.25, 2.05), (1.35, 2.2), (1.2, 2.22), (.2, 2.0)], 14); m.turned("water", [(1.2, 2.14), (0, 2.2)], 14); m.turned("", [(.22, 2.0), (.16, 2.6), (.3, 2.75), (.62, 2.95), (.66, 3.05), (.1, 2.95), (.12, 3.3), (0, 3.4)], 12)
    for i in range(8): a = i * TAU / 8 + .2; m.tube("water", [(1.28 * np.sin(a), 2.18, 1.28 * np.cos(a)), (1.55 * np.sin(a), 1.9, 1.55 * np.cos(a)), (1.65 * np.sin(a), .75, 1.65 * np.cos(a))], [.05, .06, .09], 5)
    return m
def drum():
    m = Facets(); m.turned("", [(.40, 0), (.46, .5), (.44, 1.0)], 14); m.turned("skin", [(.44, 1.0), (.42, 1.05), (0, 1.05)], 14); m.turned("iron", [(.47, .90), (.48, .98), (.45, 1.03)], 14); m.turned("iron", [(.40, -.01), (.43, .06), (.42, .10)], 14)
    for i in range(8):
        a, b = i * TAU / 8, (i + .5) * TAU / 8; m.tube("band", [(.47 * np.sin(a), .92, .47 * np.cos(a)), (.475 * np.sin(b), .5, .475 * np.cos(b)), (.43 * np.sin(a), .10, .43 * np.cos(a))], .035, 4); m.tube("band", [(.47 * np.sin(a), .92, .47 * np.cos(a)), (.475 * np.sin(2 * a - b), .5, .475 * np.cos(2 * a - b)), (.43 * np.sin(a), .10, .43 * np.cos(a))], .035, 4)
    return m
def lamp():
    m = Facets(); m.turned("", [(.26, -.3), (.26, .12), (.16, .3), (.13, .9), (.07, 1.0), (.055, 3.3), (.12, 3.4), (.05, 3.5)], 10)
    for k in (-1, 0, 1): 
        x, y = k * .62, 3.55 + .35 * (k == 0); m.tube("", [(0, 3.2, 0), (x * .5, 3.05 if k else 3.4, 0), (x, 3.2 if k else 3.6, 0), (x, y, 0)], .032, 5)
        with m.at(x, y, 0): m.turned("", [(.05, 0), (.15, .04)], 6, True); m.turned("glow", [(.13, .05), (.19, .38)], 6, True); m.turned("", [(.24, .38), (.10, .54), (.03, .60), (0, .70)], 6, True)
    return m
def boat():
    m = Facets(); L_ = 4.6; S_ = np.linspace(-1, 1, 11); rows = []
    for s in S_:
        b = 1.25 * (1 - abs(s) ** 2.6) + .10; keel = -.75 + .55 * max(0, s) ** 3 + .15 * abs(s) ** 2; top = .75 + .75 * max(0, s) ** 2.2 + .30 * max(0, -s) ** 2; z = s * L_ + .5 * max(0, s) ** 2
        rows.append([(b * np.interp(t, [-1, -.55, 0, .55, 1], [-1, -.86, 0, .86, 1]), keel + (top - keel) * np.interp(abs(t), [0, .3, .6, 1], [0, .10, .42, 1]), z) for t in np.linspace(-1, 1, 9)])
    m.grid("", rows, turn=True); R_ = A(*rows)
    for k in (0, -1): m.tube("rim", R_[:, k], .09, 6)
    m.grid("band", R_[:, [6, 7]].transpose(0, 1, 2) * A(1.03, 1, 1), turn=True); m.grid("band", R_[:, [1, 2]] * A(1.03, 1, 1), turn=True); m.grid("deck", [[(r[0][0] * .95, .35, r[0][2]), (r[-1][0] * .95, .35, r[0][2])] for r in rows[1:-1]], turn=True); m.box("rim", -1.2, 1.2, .5, .62, -1.6, -1.2); m.box("rim", -1.2, 1.2, .5, .62, -3.0, -2.6)
    m.tube("mast", [(0, -.2, 1.2), (0, 8.8, .9)], [.11, .06], 7); m.tube("mast", [(0, 1.9, 1.05), (.5, 1.75, -3.6)], [.07, .05], 6); m.tube("mast", [(0, 5.4, .95), (.7, 9.6, -2.5)], [.06, .03], 6)
    U = np.linspace(0, 1, 9); a, b, c, d = A(0, 2.05, .95), A(.5, 1.95, -3.5), A(.7, 9.4, -2.4), A(0, 5.6, .9); m.grid("sail", [[(a * (1 - u) + b * u) * (1 - v) + (d * (1 - u) + c * u) * v + A(.75 * np.sin(np.pi * u) * np.sin(np.pi * (v * .8 + .1)), 0, 0) for u in U] for v in U]); a, b, c = A(0, 1.5, 5.3), A(.1, 1.7, 1.35), A(0, 7.9, .95); m.grid("jib", [[a * (1 - v) * (1 - u) + b * (1 - v) * u + c * v + A(.4 * np.sin(np.pi * u) * (1 - v) * v * 3, 0, 0) for u in U] for v in U]); m.tube("mast", [(0, 1.4, 5.35), (0, 8.4, .9)], .015, 3)
    return m
def tramcar():                                       # the slope's little train: three compartments like steps, climbing towards -Z; the slope is 1 in 4
    m = Facets()
    for i in range(3):
        with m.at(0, .55 + .55 * i, 2.2 - 2.2 * i):
            m.box("", -1.15, 1.15, 0, 1.0, -1.08, 1.08); m.box("band", -1.18, 1.18, .35, .60, -1.06, 1.06); m.box("glass", -1.08, 1.08, 1.0, 2.15, -1.02, 1.02); [m.box("trim", x - .07, x + .07, 1.0, 2.2, z - .07, z + .07, "du") for x in (-1.10, 0, 1.10) for z in (-1.03, 0, 1.03) if x or z]; m.box("trim", -1.2, 1.2, 2.12, 2.26, -1.12, 1.12); m.slab("roof", [(-1.35, 2.26), (0, 2.26), (1.35, 2.26)], [(-1.35, 2.32), (0, 2.62), (1.35, 2.32)], -1.2, 1.2)
    [m.tube("iron", [(k * .85, .42, 3.2), (k * .85, 2.0, -3.2)], .14, 6) for k in (-1, 1)]; return m
# ---- the Concord's garden -------------------------------------------------------------------
def arcade():                                        # one arch, 3.4 m wide; the walk behind it is 3 m deep
    m = Facets(); w = 1.7; m.box("stone", -w, w, -2, .30, -3.2, .5, "d"); m.pierced("", -w, w, .3, 4.3, [(0, 1.28, .3, 2.7, 1.28)], -.4, .0); m.box("", -w, w, .3, 4.3, -3.2, -3.0, "d"); m.slab("trim", bow(0, 1.28, 2.7, 1.28, 8), bow(0, 1.45, 2.7, 1.45, 8), -.02, .08, False); m.box("trim", -w, w, 4.15, 4.35, -.1, .22)
    for k in (-1, 1): m.box("trim", *sorted((k * 1.22, k * 1.7)), 2.55, 2.74, -.46, .08); m.box("trim", *sorted((k * 1.22, k * 1.7)), .3, .62, -.46, .08)
    m.tiled("roof", (-w, 4.35, .55), (w, 4.35, .55), (0, 1.15, -3.9)); m.box("azul", -w, w, .3, 1.6, -3.0, -2.96, "b"); return m
def aviary():                                        # a golden cage as big as a house, with a garden in it
    m = Facets(); R, n = 6.2, 20; m.turned("stone", [(R + 1.2, -.8), (R + 1.2, .25), (R + .6, .25), (R + .6, .55), (0, .55)], 32, True); m.turned("grass", [(R - .9, .56), (R - .95, .72), (0, .85)], 24)
    prof = [(R, .55), (R, 5.2), (R * .985, 6.4), (R * .90, 7.9), (R * .72, 9.3), (R * .46, 10.3), (R * .20, 10.9), (.5, 11.15)]
    for i in range(n):
        a = i * TAU / n
        if i != 0: m.tube("", [(r * np.sin(a), y, r * np.cos(a)) for r, y in prof], [.075] * 7 + [.05], 5)
        for y, h in ((5.2, .9), (1.6, .55)): 
            if y > 2 or i not in (0, n - 1): q = [(R * np.sin(a + k * TAU / n), y - h * (1 - np.sin(np.pi * k) ** .7), R * np.cos(a + k * TAU / n)) for k in np.linspace(0, 1, 7)]; m.tube("", q, .045, 4)
    for k in (-1, 1): a = k * TAU / n; m.tube("", [(R * np.sin(a), .55, R * np.cos(a)), (R * np.sin(a), 5.2, R * np.cos(a))], .16, 8)
    for y, r in ((5.25, R), (7.9, R * .90), (9.3, R * .72), (10.3, R * .46)): m.tube("", [(r * np.sin(a), y, r * np.cos(a)) for a in np.linspace(0, TAU, 41)], .07, 5)
    with m.at(0, 11.1, 0):
        m.turned("", [(.55, 0), (.35, .3), (.65, .8), (.2, 1.3), (.1, 1.9)], 12); m.tube("", [(1.0 * np.cos(a), 2.7 + 1.0 * np.sin(a), 0) for a in np.linspace(0, TAU, 25)], .07, 5)
        for k in range(10): a = k * TAU / 10; m.at(1.0 * np.cos(a), 2.7 + 1.0 * np.sin(a), 0).__enter__(); m.turned("lamp", [(0, -.14), (.13, 0), (0, .14)], 8); m.__exit__()      # the Concord's sign: ten lights in a ring
    return m
# ---- what grows --------------------------------------------------------------------------------
def horn():
    """The flower that sings: a trumpet as tall as a man, on a stalk that bends."""
    m = Facets(); q = [A(0, -.3, 0), A(.05, .8, -.1), A(0, 1.9, -.25), A(0, 2.75, -.1), A(0, 3.1, .35)]; m.tube("stem", q, [.13, .11, .10, .12, .16], 9); n = 42; t = np.arange(n) * TAU / n; rows, d = [], []
    for i, (s, r) in enumerate(((0, .16), (.35, .22), (.8, .30), (1.2, .44), (1.5, .72), (1.68, 1.10), (1.70, 1.42), (1.58, 1.60))):
        c = A(0, 3.1 + .10 * np.sin(s * 1.6) - .10 * s, .35 + s); lob = 1 + (.10 * max(0, i - 3) / 4) * np.cos(t * 6); rows.append(np.stack([r * lob * np.cos(t), c[1] + r * lob * np.sin(t), c[2] + (.12 * max(0, i - 4) / 3) * np.cos(t * 6 + np.pi)], 1))
    m.grid("", rows, True); inner = [r * A(1, 1, 1) for r in rows]; inner = [(r - r.mean(0)) * .97 + r.mean(0) + A(0, 0, .09) for r in rows]; m.grid("in", inner[3:], True, turn=True); m.grid("throat", [inner[1] * 0 + inner[1].mean(0), *inner[1:4]], True, turn=True); c = inner[2].mean(0)
    for k in range(5): a = k * TAU / 5; e = A(.34 * np.cos(a), 3.0 + .34 * np.sin(a), 2.25 + .1 * (k % 2)); m.tube("glow", [c, (c + e) / 2 + A(0, .05, 0), e], [.03, .03, .04], 5); m.at(*e).__enter__(); m.turned("glow", [(0, -.09), (.09, 0), (0, .09)], 6); m.__exit__()
    for k in range(7): blade(m, "leaf", A(0, .1, 0), k * TAU / 7 + .3, 1.7 + .3 * (k % 2), .32, .9, 1.1)
    return m
def petal(l, w, rise, tip, cup, ruffle=.0, nu=22, nv=14):
    """One petal of the great white flower, on its own: it starts at 0 and grows along +Z, l long and up to w to each side. rise and tip: how steep it is at its foot and at its end."""
    u = np.linspace(0, 1, nu); a = rise + (tip - rise) * u ** 1.3; step = l / (nu - 1); z = np.concatenate([[0], np.cumsum(np.cos(a[:-1]) * step)]); y = np.concatenate([[0], np.cumsum(np.sin(a[:-1]) * step)])
    half = w * np.sin(np.pi * np.clip(u, 0, 1) ** .72) ** .62 * (1 - .12 * u); half[0] = w * .22; half[-1] = .02; v = np.linspace(-1, 1, nv); rows = []
    for i in range(nu):
        up = A(0, np.cos(a[i]), -np.sin(a[i])); lift = cup * half[i] * v ** 2 - .10 * w * np.exp(-(v / .12) ** 2) * (1 - u[i]) + ruffle * np.abs(v) ** 3 * np.sin(u[i] * 23 + (v > 0) * 1.7) * np.sin(np.pi * u[i])
        rows.append([A(half[i] * k * (1 - .16 * cup * k * k), y[i], z[i]) + up * q for k, q in zip(v, lift)])
    m = Facets(); m.grid("", rows, turn=True); return m
def bloom():
    """The heart of the great white flower, 9 m wide, and the green leaves under it. Its axis is +Y."""
    m = Facets(); g = np.random.default_rng(8); m.turned("cup", [(2.6, -4.5), (3.4, -3.2), (5.2, -1.6), (5.6, 0), (4.6, .5)], 24); m.turned("heart", [(4.9, .2), (4.6, 1.6), (3.6, 3.0), (2.0, 3.9), (0, 4.2)], 28, wave=lambda a, i: 1 + .05 * np.cos(a * 14 + i * np.pi))
    for k in range(64):
        a = k * 2.39996; r = 3.0 + 2.2 * (k % 4) / 3; h = 6.5 + 2.4 * ((k * 7) % 5) / 4; o = r + 3.4 + g.uniform(0, 1.4); c, d = np.sin(a), np.cos(a); m.tube("thread", [(r * c, .8, r * d), (r * 1.15 * c, h * .55, r * 1.15 * d), (o * .85 * c, h * .92, o * .85 * d), (o * c, h, o * d)], [.17, .13, .11, .10], 5)
        with m.at(o * c, h, o * d, turn=a): m.turned("glow", [(0, -.5), (.36, -.2), (.40, .2), (0, .55)], 8)
    m.turned("glow", [(.9, 3.6), (.6, 6.5), (.55, 9.0), (1.1, 9.6), (.9, 10.3), (0, 10.6)], 12)
    for k in range(9): blade(m, "leaf", A(0, -2.2, 0), k * TAU / 9 + .2, 17 + 3 * (k % 2), 4.6, 3.0, 9 + 3 * (k % 3), 12)
    return m
def blade(m, part, o, a, l, w, up, drop, n=7):
    """A long leaf with a fold along its middle."""
    d, s = A(np.sin(a), 0, np.cos(a)), A(np.cos(a), 0, -np.sin(a)); T = np.linspace(0, 1, n); P = [o + d * l * t + A(0, up * np.sin(t * 2.4) * 1.1 - drop * t * t, 0) for t in T]; W = [w * np.sin(np.pi * min(.98, .08 + t * .92)) ** .7 for t in T]
    for k in (-1, 1): q = [[p, p + s * k * b + A(0, .18 * b, 0)] for p, b in zip(P, W)]; m.grid(part, q, turn=k < 0)
def banana():
    m = Facets(); g = np.random.default_rng(2); m.tube("stem", [(0, -.3, 0), (.05, 1.2, 0), (.0, 2.5, .05)], [.20, .16, .11], 8); [blade(m, "leaf", A(0, 2.35, 0), k * 2.4, 2.4 + g.uniform(-.3, .4), .44, 1.25 + g.uniform(0, .5), 1.2) for k in range(9)]; return m
def fern():
    m = Facets(); g = np.random.default_rng(5); [blade(m, "", A(0, 0, 0), k * 2.4 + g.uniform(-.2, .2), g.uniform(.8, 1.3), .13, g.uniform(.4, .8), g.uniform(.4, .7), 5) for k in range(13)]; return m
def lily():
    m = Facets(); t = np.linspace(.25, TAU - .25, 15); m.grid("", [[(r * np.sin(a), y, r * np.cos(a)) for a in t] for r, y in ((1.05, .10), (.98, .03), (0, .0))])
    for k in range(8): a = k * TAU / 8; m.at(.25, .1, 0).__enter__(); blade(m, "bloom", A(0, 0, 0), a, .42, .11, .34, .05, 4); m.__exit__()
    return m
def ivy():
    """Creepers that hang 5 m down a wall, 3 m wide; the wall is at z = 0."""
    m = Facets(); g = np.random.default_rng(12)
    for i in range(11):
        x = -1.4 + i * .28; l = g.uniform(1.6, 5.0); m.tube("stem", [(x, 0, .05), (x + .1 * np.sin(i), -l * .5, .10), (x + .15 * np.sin(i * 2), -l, .08)], .018, 3)
        for k in range(int(l / .15)): y = -k * .15; s = .20 * g.uniform(.8, 1.3); c = A(x + g.normal(0, .13), y, .10 + g.uniform(0, .14)); a = g.uniform(-.7, .7); u = A(np.cos(a), np.sin(a), .3) * s; v = A(-np.sin(a), np.cos(a), -.5) * s * -1.2; m.face("", c - u * .8 + v * .2, c + v, c + u * .8 + v * .2, c - v * .5, out=(0, .3, 1))
    for i in range(12): c = A(g.uniform(-1.4, 1.4), -g.uniform(.1, 3.2), .28); m.face("bloom", *[c + A(.13 * np.cos(a), .13 * np.sin(a), .03) for a in np.arange(5) * TAU / 5], out=(0, 0, 1))
    return m
# The great tree. Its trunk is a bundle of roots, and more roots hang from its limbs
G_ = np.random.default_rng(21); LIMBS = [(a, r, h) for a, r, h in zip(np.arange(7) * TAU / 7 + G_.normal(0, .15, 7), G_.uniform(6.5, 9.5, 7), G_.uniform(13.5, 17.5, 7))]
def giant(p):
    d = FAR(p) * 3
    for i in range(12): a = i * TAU / 12; c = lambda r, t: (r * np.cos(a + t), 0, r * np.sin(a + t)); f = 4.6 + 1.6 * np.sin(i * 2.1); d = smin(d, rope(p, [(f * np.cos(a - .2), -1.0, f * np.sin(a - .2)), (2.6 * np.cos(a - .1), .7, 2.6 * np.sin(a - .1)), (1.7 * np.cos(a), 3.2, 1.7 * np.sin(a)), (1.35 * np.cos(a + .5), 7.0, 1.35 * np.sin(a + .5)), (1.2 * np.cos(a + .9), 10.5, 1.2 * np.sin(a + .9))], [.30, .55, .62, .55, .60], .1, 4), .22)
    for i, (a, r, h) in enumerate(LIMBS):
        d = smin(d, rope(p, [(.7 * np.cos(a), 9.0, .7 * np.sin(a)), (r * .4 * np.cos(a), h * .82, r * .4 * np.sin(a)), (r * np.cos(a + .15), h, r * np.sin(a + .15))], [1.0, .62, .25], .1, 5), .3)
        for k in range(3): u = .35 + .25 * k; b = a + .12 * k; x, z = r * u * np.cos(b), r * u * np.sin(b); d = np.minimum(d, rope(p, [(x, h * .90, z), (x + .3 * np.sin(i + k), h * .5, z + .3 * np.cos(i)), (x + .2, -.6 if (i + k) % 3 else h * .28, z)], [.16, .12, .15 if (i + k) % 3 else .02], .05, 4))
    return d + .05 * np.sin(p[..., 1] * 1.3 + np.arctan2(p[..., 0], p[..., 2]) * 9)
def giant_leaf(p):
    bs = [(r * k * np.cos(a + .15 + .3 * j), h + 1.4 - .8 * k + .5 * j, r * k * np.sin(a + .15 + .3 * j), 3.2 - .5 * k) for a, r, h in LIMBS for j, k in enumerate((1.05, .62))] + [(0, 18.8, 0, 4.0), (2.5, 19.4, 1.0, 3.0), (-2.4, 19.0, -1.6, 3.1)]; d = FAR(p) * 3
    for x, y, z, r in bs: q = (p - V(x, y, z)) * V(1, 1.35, 1); d = np.minimum(d, L(q) - r)
    return (np.maximum(d, -(p[..., 1] - 12.2)) - lumps(p, .55, 1.5) - lumps(p, .22, 3.7)) * .7
JB = [(0, 7.4, 0, 1.9), (1.7, 6.7, .5, 1.45), (-1.6, 6.8, -.4, 1.5), (.3, 6.6, -1.6, 1.4), (-.4, 6.5, 1.6, 1.45), (1.0, 7.9, -.9, 1.1)]
def jungle_leaf(p):
    d = FAR(p)
    for x, y, z, r in JB: d = np.minimum(d, L((p - V(x, y, z)) * V(1, 1.5, 1)) - r)
    return (d - lumps(p, .26, 3.1)) * .75
jungle = lambda p: least(rope(p, [(0, -.6, 0), (.25, 2.5, .1), (0, 5.8, 0)], [.42, .26, .20], .05, 5), *[rope(p, [(0, 4.2 + .3 * i, 0), (.7 * np.cos(a), 5.6, .7 * np.sin(a)), (1.4 * np.cos(a), 6.5, 1.4 * np.sin(a))], [.14, .11, .05], .03, 4) for i, a in enumerate(np.arange(4) * 1.7)], *[rope(p, [(.25 * np.cos(a), 1.2, .25 * np.sin(a)), (.8 * np.cos(a), .1, .8 * np.sin(a)), (1.2 * np.cos(a), -.4, 1.2 * np.sin(a))], [.16, .13, .05], .03, 4) for a in np.arange(5) * 1.26])

BUILT = {**{"casa_" + k: (lambda k=k: casa(k)) for k in "abcdef"}, "solar": lambda: house(8.6, 3.4, (4.2, 3.8), [-7, -4.67, -2.33, 0, 2.33, 4.67, 7], (1, 3, 5), "crest", "long", crest=3.0, w=.62), "church": church, "market": market, "stump": stump, "shard": shard, "footbridge": footbridge, "fort": fort,
    "bandstand": bandstand, "fountain": fountain, "drum": drum, "lamp3": lamp, "saveiro": boat, "tramcar": tramcar, "arcade": arcade, "aviary": aviary, "horn": horn, "petal1": lambda: petal(31, 8.6, .42, -.62, .20, 1.5), "petal2": lambda: petal(25, 7.6, .95, -.10, .34, 1.0), "petal3": lambda: petal(15, 5.6, 1.30, .55, .50, .6), "bloom": bloom, "banana": banana, "fern": fern, "ivy": ivy, "lily": lily}
CUT = {"giant": (giant, (-10, -1.4, -10), (10, 18.5, 10), .15, .16), "giant_leaf": (giant_leaf, (-14, 11.5, -14), (14, 23.5, 14), .20, .10), "jungle": (jungle, (-1.6, -.7, -1.6), (1.6, 6.9, 1.6), .07, .12), "jungle_leaf": (jungle_leaf, (-3.6, 4.6, -3.6), (3.6, 9.6, 3.6), .11, .12)}
def one(job):
    if job in BUILT: return BUILT[job]().done(job)
    f, lo, hi, h, keep = CUT[job]; g = lambda p: f(p).astype(np.float32); return {job: thin(g, sculpt.mesh(g, lo, hi, h), keep)}
if __name__ == "__main__":
    import multiprocessing as mp
    path = OUT / "salvador.glb"; only = sys.argv[1:]; jobs = [n for n in [*CUT, *BUILT] if not only or n in only or n.split("_")[0] in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k == j or k.startswith(j + "_")), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count); old = {k: v for k, v in (read(path) if only else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

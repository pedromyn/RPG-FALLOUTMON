"""Sculpts Las Vegas, the third city of Act 2, into godot/showcase/vegas.glb: hotels shaped like what people come to play with, the roulette wheel that is the arena, signs, coins and what stands round the pools.

Everything faces +Z and stands on y = 0. The walls are plain: tower.gdshader draws their lit windows. The wheel lies flat, its axis is +Y.
Usage: python tools/sculpt/vegas.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, bow, A
TAU = 2 * np.pi

def prism(m, part, plan, y0, y1, top=None, cap="roof"):
    """A wall round a plan [(x, z)], counter-clockwise seen from above when z points down; top: another plan for its upper edge."""
    top = top or plan; c = np.mean(plan, 0)
    for (a, b), (d, e) in zip(zip(plan, plan[1:] + plan[:1]), zip(top, top[1:] + top[:1])): n = ((a[0] + b[0]) / 2 - c[0], 0, (a[1] + b[1]) / 2 - c[1]); m.face(part, (a[0], y0, a[1]), (b[0], y0, b[1]), (e[0], y1, e[1]), (d[0], y1, d[1]), out=n)
    if cap: m.face(cap, *[(x, y1, z) for x, z in top], out=(0, 1, 0))
def curve():                                         # a tall curved hotel, 92 m high and 52 m wide
    m = Facets(); H = 92; t = np.linspace(-.62, .62, 13); R = 42
    out = [(R * np.sin(a), 34 - R * np.cos(a) - 6) for a in t]; inn = [((R - 13) * np.sin(a) * 1.28, 34 - (R - 13) * np.cos(a) - 6) for a in t]
    for i in range(12):
        for q, o in ((inn, 1), (out, -1)): a, b = q[i], q[i + 1]; m.face("", (a[0], 0, a[1]), (b[0], 0, b[1]), (b[0], H, b[1]), (a[0], H, a[1]), out=(0, 0, o))
        m.face("roof", (*[inn[i][0], H, inn[i][1]],), (inn[i + 1][0], H, inn[i + 1][1]), (out[i + 1][0], H, out[i + 1][1]), (out[i][0], H, out[i][1]), out=(0, 1, 0))
    for k in (0, -1): a, b = inn[k], out[k]; m.face("trim", (a[0], 0, a[1]), (b[0], 0, b[1]), (b[0], H, b[1]), (a[0], H, a[1]), out=(1 if k else -1, 0, 0))
    for y in (0.6, 30, 61, H + .6): m.tube("neon", [(x, y, z + .5) for x, z in inn], .7 if y < 90 else 1.1, 6)
    return m
def twist(y0, y1, rag=0):                            # a tower that turns as it climbs; from y0 to y1, with a torn end if rag
    m = Facets(); f = lambda y: [(11.5 * (1 - y / 260) * np.sin(a + y * .017) * 1.35, 11.5 * (1 - y / 260) * np.cos(a + y * .017) * 1.35) for a in np.arange(8) * TAU / 8 + .39]; ys = np.arange(y0, y1 + .1, 4.0)
    for a, b in zip(ys, ys[1:]): prism(m, "", f(a), a, b, f(b), None)
    g = np.random.default_rng(3)
    for y, part, s in ((ys[0], "torn", -1), (ys[-1], "torn" if rag else "roof", 1)): m.face(part, *[(x, y, z) for x, z in f(y)], out=(0, s, 0))
    for y in ([y0, y1] if rag else [y0]) if y0 else ([y1] if rag else []):
        s = 1 if y == y1 else -1
        for i in range(26): r = 14 * np.sqrt(g.uniform()); a = g.uniform(0, TAU); m.tube("iron", [(r * np.sin(a), y, r * np.cos(a)), (r * np.sin(a) * 1.05, y + s * g.uniform(1, 4), r * np.cos(a)), (r * np.sin(a) * 1.2, y + s * g.uniform(3, 6), r * np.cos(a) * 1.2)], .14, 4)
        for i in range(8): x, z = f(y)[i]; m.box("torn", x - 1.4, x + 1.4, *sorted((y - s, y + s * g.uniform(1, 5))), z - 1.4, z + 1.4)
    for k in range(0, 8, 2): m.tube("neon", [(f(y)[k][0] * 1.02, y, f(y)[k][1] * 1.02) for y in ys], .45, 5)
    if not rag or y0: m.turned("neon", [(0, y1), (1.0, y1 + 1), (.2, y1 + 16), (0, y1 + 17)], 8) if y0 else None
    return m
def pyramid():
    m = Facets(); W, H = 34, 52; q = [(-W, W), (W, W), (W, -W), (-W, -W)]
    for i in range(4): a, b = q[i], q[(i + 1) % 4]; m.face("", (a[0], 0, a[1]), (b[0], 0, b[1]), (0, H, 0), out=((a[0] + b[0]), W * .6, (a[1] + b[1]))); m.tube("neon", [(a[0], 0, a[1]), (0, H, 0)], .6, 6); m.tube("neon", [(a[0], .4, a[1]), (b[0], .4, b[1])], .5, 5)
    m.box("trim", -9, 9, 0, 14, W - 12, W + 1); m.slab("gold", bow(0, 6, 5, 6, 10), bow(0, 7.2, 5, 7.2, 10), W + 1, W + 2.2); [m.box("gold", *sorted((k * 6, k * 7.2)), 0, 5, W + 1, W + 2.2) for k in (-1, 1)]; m.face("door", (-6, 0, W + 1.1), (6, 0, W + 1.1), *[(x, y, W + 1.1) for x, y in bow(0, 6, 5, 6, 10)[::-1]], out=(0, 0, 1)); return m
def cocktail():                                      # a hotel like a cocktail glass, 86 m to its rim; there is a pool in the glass
    m = Facets(); n = 32; m.turned("trim", [(19, 0), (19, 1.2), (15, 3), (7, 6), (4.6, 10)], n); m.turned("", [(4.6, 10), (4.2, 44)], 12, True); m.turned("gold", [(4.2, 43), (6, 44), (6, 46), (4.4, 47)], n); m.turned("glass", [(4.0, 46.5), (33, 84), (34, 86)], n, True); m.turned("rim", [(33.6, 85.6), (34.8, 86), (34.8, 87), (33, 87), (32.4, 85)], n); m.turned("in", [(32.8, 86), (30, 81.5)][::-1], n); m.turned("water", [(31.8, 84.6), (0, 84.6)], n)
    for y in (1.6, 45): m.tube("neon", [((19.3 if y < 9 else 6.3) * np.sin(a), y, (19.3 if y < 9 else 6.3) * np.cos(a)) for a in np.linspace(0, TAU, 41)], .5, 5)
    m.tube("neon", [(34.9 * np.sin(a), 86.5, 34.9 * np.cos(a)) for a in np.linspace(0, TAU, 65)], .5, 5)
    m.tube("straw", [(-6, 66, 4), (14, 104, -6), (24, 107, -9)], 1.5, 10)
    with m.at(-12, 86.5, 6): m.turned("cherry", [(0, -5.4), (3.6, -4), (5.4, 0), (4.2, 3.6), (1.6, 4.9), (0, 4.4)], 18); m.tube("stem", [(0, 4.2, 0), (-1, 9, 1), (-5, 14, 2)], .3, 5)
    with m.at(8, 84, 12, lean=.35, roll=.2):         # a paper umbrella
        m.tube("straw", [(0, -4, 0), (0, 17, 0)], .3, 5)
        for i in range(12): a, b = i * TAU / 12, (i + 1) * TAU / 12; m.face("paper" if i % 2 else "cherry", (12 * np.sin(a), 12, 12 * np.cos(a)), (12 * np.sin(b), 12, 12 * np.cos(b)), (0, 17, 0), out=(np.sin(a), 1, np.cos(a))); m.face("paper" if i % 2 else "cherry", (12 * np.sin(a), 12, 12 * np.cos(a)), (12 * np.sin(b), 12, 12 * np.cos(b)), (0, 16.8, 0), out=(0, -1, 0))
    return m
def dice():                                          # one die, 24 m; its spots are lit rooms
    m = Facets(); W, c = 12, 2.0; P = {0: [(0, 0)], 1: [(-1, -1), (1, 1), (0, 0)], 2: [(-1, -1), (1, 1), (-1, 1), (1, -1), (0, 0)], 3: [(-1, -1), (1, 1)], 4: [(-1, -1), (1, 1), (-1, 1), (1, -1)], 5: [(-1, -1), (1, 1), (-1, 1), (1, -1), (-1, 0), (1, 0)]}; k = W - c
    F = [m.at(0, 0, 0, q * np.pi / 2).M[-1] @ m.next for q in range(4)] + [(m.at(0, 0, 0, lean=s * np.pi / 2), m.next)[1] for s in (-1, 1)]
    for i, M in enumerate(F):
        m.M.append(M); m.face("", (-k, -k, W), (k, -k, W), (k, k, W), (-k, k, W), out=(0, 0, 1))
        for x, y in P[i]:
            with m.at(x * 5.6, y * 5.6, W, lean=np.pi / 2): m.turned("rim", [(2.35, -.1), (2.35, .3), (1.9, .3), (1.9, -.05)], 16); m.turned("pip", [(1.9, .02), (0, .02)], 16)
        m.M.pop()
    s = (-1, 1)
    for a in s:
        for b in s:
            m.face("", (a * k, -k, b * W), (a * W, -k, b * k), (a * W, k, b * k), (a * k, k, b * W), out=(a, 0, b)); m.face("", (-k, a * k, b * W), (k, a * k, b * W), (k, a * W, b * k), (-k, a * W, b * k), out=(0, a, b)); m.face("", (a * k, b * W, -k), (a * W, b * k, -k), (a * W, b * k, k), (a * k, b * W, k), out=(a, b, 0))
            for d in s: m.face("", (a * k, b * k, d * W), (a * W, b * k, d * k), (a * k, b * W, d * k), out=(a, b, d))
    return m
HEART = [(0, -5), (-3.4, -1.2), (-4.4, 1.2), (-3.6, 3.4), (-1.8, 3.8), (0, 2.2), (1.8, 3.8), (3.6, 3.4), (4.4, 1.2), (3.4, -1.2)]
DIAMOND = [(0, -5.4), (-3.6, 0), (0, 5.4), (3.6, 0)]
CROWN = [(-4.6, -3.6), (-5, 3), (-2.4, .2), (0, 4.4), (2.4, .2), (5, 3), (4.6, -3.6)]
STAR = [((5 if i % 2 == 0 else 2.1) * np.sin(i * TAU / 10), (5 if i % 2 == 0 else 2.1) * np.cos(i * TAU / 10)) for i in range(10)]
def sign_flat(m, part, q, z, k=1., x=0., y=0., back=False):
    c = np.mean(q, 0) if q is not CROWN else (0, -2.4); 
    for a, b in zip(q, q[1:] + q[:1]): m.face(part, *[(x + u * k, y + v * k, z) for u, v in (c, a, b)], out=(0, 0, -1 if back else 1))
def card(shape):                                     # a playing card, 26 m by 38 m, standing on its edge
    m = Facets(); W, H, t = 13, 38, .8; m.box("", -W, W, 0, H, -t, t); q = {"h": HEART, "d": DIAMOND, "c": CROWN}[shape]
    for s in (1, -1):
        z = s * (t + .06); sign_flat(m, "sign", q, z, 1.7, 0, H / 2, s < 0); [sign_flat(m, "sign", q, z, .42, a * (W - 3.2), H / 2 + a * s * 0 + b * (H / 2 - 4), s < 0) for a, b in ((-1, 1), (1, -1))]
        m.tube("neon", [(-W + .9, .9, z), (W - .9, .9, z), (W - .9, H - .9, z), (-W + .9, H - .9, z), (-W + .9, .9, z)], .22, 4)
    return m
def slots():                                         # a hotel like a slot machine, 50 m wide, 78 m high
    m = Facets(); W, D = 23, 12; m.box("", -W, W, 0, 58, -D, D, "f"); m.box("front", -W, W, 0, 26, D - .1, D, "b"); m.box("front", -W, W, 46, 58, D - .1, D, "b"); [m.box("front", *sorted((k * W, k * 18.5)), 26, 46, D - .1, D, "b") for k in (-1, 1)]; m.box("dark", -18.5, 18.5, 26, 46, D - 7, D - 6, "b")
    for k in (-1, 1): m.box("trim", *sorted((k * W, k * (W + 1.6))), 0, 60, D - 3, D + 1.6)
    for y, h in ((24.4, 1.6), (46, 1.6), (58, 2.0), (0, 1.0)): m.box("trim", -W - 1.6, W + 1.6, y, y + h, -D - .4, D + 1.8)
    for i in range(3):
        x = (i - 1) * 12.2
        with m.at(x, 36, D - 6.5, roll=np.pi / 2): m.turned("reel", [(9.6, -5.4), (9.6, 5.4)], 24)
        with m.at(x, 36, D - 6.5): sign_flat(m, "red", [HEART, STAR, HEART][i], 9.9, .95); sign_flat(m, "win", STAR, 9.95, .0001); [m.box("trim", s * 5.6 - .5, s * 5.6 + .5, -10, 10, 4, 8.5) for s in (-1, 1)]
    m.box("win", -20, 20, 35.7, 36.3, D + 1.0, D + 1.3)
    q = bow(0, W + 1.6, 60, 17, 18); m.slab("front", [(x, 60) for x, _ in q], q, -D + 2, D); m.slab("trim", q, bow(0, W + 3.6, 60, 19, 18), -D + 1, D + 1.8); m.slab("bulbs", bow(0, W + 2.2, 60, 17.6, 18), bow(0, W + 3.0, 60, 18.4, 18), D + 1.8, D + 2.0); sign_flat(m, "win", CROWN, D + .3, 1.35, 0, 67.5)
    for x0, x1, y0, y1 in ((-W - 1.2, W + 1.2, 24.8, 25.6), (-W - 1.2, W + 1.2, 46.4, 47.2), (-W - 1.2, W + 1.2, 58.6, 59.4)): m.box("bulbs", x0, x1, y0, y1, D + 1.8, D + 2.0, "b")
    m.tube("trim", [(W + 1.6, 30, 0), (W + 6, 30, 0), (W + 7.5, 33, 1), (W + 8, 56, 3)], [2.2, 1.8, 1.4, 1.0], 10)
    with m.at(W + 8, 58, 3.2): m.turned("red", [(0, -4), (2.8, -2.8), (4, 0), (2.8, 2.8), (0, 4)], 16)
    for i in range(5): x = (i - 2) * 8.6; m.slab("gold", bow(x, 3, 7, 3, 8), bow(x, 3.7, 7, 3.7, 8), D, D + .8); [m.box("gold", *sorted((x + k * 3, x + k * 3.7)), 0, 7, D, D + .8) for k in (-1, 1)]; m.face("door", (x - 3, 0, D + .1), (x + 3, 0, D + .1), *[(a, b, D + .1) for a, b in bow(x, 3, 7, 3, 8)[::-1]], out=(0, 0, 1))
    m.box("trim", -20, 20, 13.5, 16, D, D + 11); m.box("bulbs", -20.1, 20.1, 14.2, 15.3, D + 11, D + 11.2, "b"); [m.tube("gold", [(x, 0, D + 9.5), (x, 13.5, D + 9.5)], .6, 10) for x in (-18, -7, 7, 18)]; return m
def front():                                         # a casino's low front with a canopy over its doors, 26 m wide
    m = Facets(); m.box("", -13, 13, 0, 11, -8, 6, "d"); m.box("trim", -13.4, 13.4, 11, 12.2, -8.4, 6.4); m.box("trim", -9, 9, 6.4, 8.4, 6, 15); m.box("bulbs", -9.1, 9.1, 6.9, 7.9, 15, 15.2, "b"); [m.box("bulbs", *sorted((k * 9, k * 9.2)), 6.9, 7.9, 6, 15, "l" if k > 0 else "r") for k in (-1, 1)]; m.box("lit", -8.4, 8.4, 6.3, 6.4, 6.6, 14.4, "u")
    for x in (-8, 8): m.tube("gold", [(x, 0, 14), (x, 6.4, 14)], .4, 8)
    for x in (-9.5, -4.8, 0, 4.8, 9.5): m.box("door", x - 1.7, x + 1.7, 0, 5, 6, 6.06, "b"); m.box("gold", x - 2, x + 2, 5, 5.4, 6, 6.3, "b"); [m.box("gold", x + k * 1.85 - .15, x + k * 1.85 + .15, 0, 5, 6, 6.3, "b") for k in (-1, 1)]
    return m
def blade(shape):                                    # a street sign, 27 m high; it looks along +Z and -Z
    m = Facets(); q = {"star": STAR, "crown": CROWN, "heart": HEART}[shape]; m.box("iron", -.7, .7, 0, 25, -.5, .5); m.box("", -3.6, 3.6, 8, 20, -.9, .9); m.slab("trim", bow(0, 5.6, 19, 5.6, 12), bow(0, 6.4, 19, 6.4, 12), -1.1, 1.1); m.slab("", [(x, 18.9) for x, _ in bow(0, 5.6, 19, 5.6, 12)], bow(0, 5.6, 19, 5.6, 12), -.9, .9)
    for s in (1, -1):
        sign_flat(m, "sign", q, s * 1.0, .66, 0, 20.6, s < 0); z = s * .95; [m.box("bulbs", *sorted((k * 3.6, k * 2.9)), 8, 18.8, *sorted((z, z + s * .1))) for k in (-1, 1)]; [m.box("bar", -2.3, 2.3, y, y + 1.1, *sorted((z, z + s * .1))) for y in (10, 12.4, 14.8)]
        m.face("bulbs", (-5, 7.6, z), (5, 7.6, z), (0, 3.4, z), out=(0, 0, s))
    return m
def wheel():
    """The roulette wheel, 48 m to its edge, 14 m deep: rows of seats, a track for the ball, 37 pockets and a golden hub."""
    m = Facets(); n = 74; R = 48
    m.turned("under", [(0, -9), (14, -9), (34, -6), (46, 0), (R, 4)], n); m.turned("trim", [(R, 4), (R + 1.2, 5), (R + 1.2, 7), (R - 1, 7.4)], n); m.turned("bulbs", [(R + 1.22, 5.3), (R + 1.22, 6.7)], n)
    p = []; [p.extend([(R - 1.5 - i * 1.7, 7.0 - i * 1.0), (R - 1.5 - i * 1.7, 6.0 - i * 1.0)]) for i in range(5)]; m.turned("seats", p, n, True); m.turned("track", [(39.8, 2.2), (35.5, 1.2), (32, .5)], n)
    m.turned("gold", [(32.6, .6), (31.8, 1.4), (31, .1)], n); m.turned("pocket", [(31, -.4), (17.4, -1.8)], n); m.turned("gold", [(17.6, -1.6), (17.0, -.8), (16.6, -1.2)], n); m.turned("cone", [(5, 2.6), (16.8, -1.2)][::-1], n)
    for i in range(37):
        with m.at(0, 0, 0, i * TAU / 37): m.box("gold", -.22, .22, -1.9, -.1, 17.2, 31.2, "d")
    m.turned("gold", [(5.4, 2.2), (5.0, 3.6), (3.0, 4.4), (2.2, 7.0), (3.4, 9.0), (3.0, 11), (1.2, 12), (1.6, 13.4), (0, 15)], 20)
    for i in range(4):
        with m.at(0, 8.8, 0, i * TAU / 4): m.tube("gold", [(0, 0, 2), (0, .6, 10)], [.9, .6], 8); m.at(0, .7, 11).__enter__(); m.turned("ball", [(0, -1.6), (1.6, 0), (0, 1.6)], 10); m.__exit__()
    return m
def ball(): m = Facets(); m.turned("", [(4.5 * np.sin(a), -4.5 * np.cos(a)) for a in np.linspace(0, np.pi, 13)], 24); return m
def coin(): m = Facets(); m.turned("", [(0, -.09), (.62, -.09), (.70, -.06), (.70, .06), (.62, .09), (0, .09)], 12, True); return m
def jackpot():                                       # a coin as big as a house, 14 m across; it stands on its edge, with its middle at y = 0
    m = Facets()
    with m.at(lean=TAU / 4): m.turned("", [(0, -.5), (5.6, -.5), (5.9, -.9), (6.8, -.9), (7, -.7), (7, .7), (6.8, .9), (5.9, .9), (5.6, .5), (0, .5)], 40)
    for s in (1, -1): sign_flat(m, "sign", CROWN, s * .56, .82, 0, 0, s < 0)
    return m
def lounger():
    m = Facets(); m.box("", -.4, .4, .32, .42, -.3, 1.2); m.face("", (-.4, .42, -.3), (.4, .42, -.3), (.4, .95, -.9), (-.4, .95, -.9), out=(0, 1, 1)); m.face("", (-.4, .36, -.3), (.4, .36, -.3), (.4, .89, -.94), (-.4, .89, -.94), out=(0, -1, -1)); [m.box("leg", x - .03, x + .03, 0, .34, z - .03, z + .03) for x in (-.36, .36) for z in (-.3, 1.1)]; return m
def parasol():
    m = Facets(); m.tube("leg", [(0, 0, 0), (0, 2.6, 0)], .04, 5)
    for i in range(10): a, b = i * TAU / 10, (i + 1) * TAU / 10; q = [(1.7 * np.sin(a), 2.2, 1.7 * np.cos(a)), (1.7 * np.sin(b), 2.2, 1.7 * np.cos(b)), (0, 2.8, 0)]; [m.face("stripe" if i % 2 else "", *q, out=(np.sin(a) * s, s, np.cos(a) * s)) for s in (1, -1)]
    return m
def cactus():
    m = Facets(); f = lambda q, r: m.tube("", q, r, 8); f([(0, -.5, 0), (0, 4.6, 0), (0, 5.0, 0)], [.5, .46, .1]); f([(0, 2.0, 0), (1.3, 2.1, 0), (1.5, 2.6, 0), (1.5, 4.0, 0), (1.5, 4.2, 0)], [.3, .3, .32, .28, .05]); f([(0, 1.4, 0), (-1.1, 1.5, 0), (-1.3, 2.0, 0), (-1.3, 3.0, 0), (-1.3, 3.2, 0)], [.28, .28, .3, .26, .05]); return m

BUILT = {"curve": curve, "twist": lambda: twist(0, 60, 1), "twisttop": lambda: twist(60, 112, 1), "pyramid": pyramid, "cocktail": cocktail, "dice": dice, "card_h": lambda: card("h"), "card_d": lambda: card("d"), "card_c": lambda: card("c"), "slots": slots, "front": front, "blade_star": lambda: blade("star"), "blade_crown": lambda: blade("crown"), "blade_heart": lambda: blade("heart"), "wheel": wheel, "ball": ball, "coin": coin, "jackpot": jackpot, "lounger": lounger, "parasol": parasol, "cactus": cactus}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "vegas.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

"""Sculpts the third city of Act 2 into godot/showcase/castle.glb: a village of timber houses, and the great castle on a floating rock that hangs above it on chains.

Everything faces +Z and stands on y = 0. The castle's y = 0 is the top of its rock; the rock reaches 42 m down.
Usage: python tools/sculpt/castle.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, bow, A
TAU = 2 * np.pi

# ---- the castle's pieces
def win(m, x, y, w, h, z, part="glass", frame=.22, bars=True):
    """A tall window with a round top on a wall at z. y is its sill."""
    q = bow(x, w, y + h - w, w, 6); m.face(part, (x - w, y, z + .04), (x + w, y, z + .04), *[(a, b, z + .04) for a, b in q[::-1]], out=(0, 0, 1)); m.slab("trim", q, bow(x, w + frame, y + h - w, w + frame, 6), z, z + .20, False)
    for k in (-1, 1): m.box("trim", *sorted((x + k * w, x + k * (w + frame))), y, y + h - w, z, z + .20, "bdu")
    m.box("trim", x - w - frame - .1, x + w + frame + .1, y - .25, y, z, z + .34, "b")
    if bars: m.box("trim", x - .05, x + .05, y, y + h - .1, z + .04, z + .12, "bdu"); m.box("trim", x - w, x + w, y + h * .5, y + h * .5 + .1, z + .04, z + .12, "blr")
def finial(m, x, y, z, k=1.):
    with m.at(x, y, z, size=k): m.turned("gold", [(.42, -.5), (.62, 0), (.30, .5), (.50, 1.0), (.62, 1.4), (.30, 1.9), (.10, 2.3), (0, 5.2)], 8)
def cone(m, r, y, h, n=14):                          # a pointed roof that flares at its foot, in rows of slates
    f = lambda t: (r * (1 - t) ** 1.18, y + h * t); k = max(7, int(h / 2.6))
    for i in range(k): (a, b), (c, d) = f(i / k), f((i + 1) / k); m.turned("roof2" if i % 3 == 0 else "roof", [(a + .14, b), (max(c, .05), d + .05)], n, True); m.turned("roof2", [(a - .1, b), (a + .14, b)], n, True) if i else None
    m.turned("gold", [(r + .05, y - .10), (r + .22, y + .05), (r + .10, y + .30)], n)
def tower(m, x, z, y0, h, r, top, n=20, rows=3, foot=8., around=5, off=0.):
    """A round tower. top: the height of its pointed roof, or 0 for battlements."""
    with m.at(x, 0, z):
        H = y0 + h; m.turned("", [(r * 1.18, y0 - foot), (r * 1.03, y0 + 2), (r * .97, H - 3.4)], n); R = r * 1.24
        for t in np.linspace(0, 1, rows + 1)[:-1]: y = y0 + 1.6 + (h - 5) * t; m.turned("trim", [(r * 1.0, y), (r * 1.07, y + .2), (r * 1.07, y + .7), (r * .97, y + 1.0)], n)
        m.turned("trim", [(r * .96, H - 3.8), (R, H - 1.6), (R + .12, H - 1.3), (R, H - 1.0)], n); m.turned("", [(R, H - 1.1), (R, H + 1.4)], n); c = round(TAU * R / 1.7)
        for j in range(c):
            with m.at(turn=j * TAU / c): m.box("dark", -.34, .34, H - .5, H + .8, R - .1, R + .05, "bdu")
        for i in range(rows):
            y = y0 + 3.6 + (h - 5) * i / rows; e = (h - 5) / rows - 3.4
            for j in range(around):
                with m.at(turn=off + (j + .5 * (i % 2)) * TAU / around): win(m, 0, y, min(.85, r * .17), min(e, 5.2), r * (1.02 - .04 * i / rows) + .02)
        if top: m.turned("trim", [(R, H + 1.3), (R + .9, H + 1.5), (R + 1.0, H + 1.9)], n); cone(m, R + 1.0, H + 1.8, top); finial(m, 0, H + 1.8 + top - .6, 0, min(1.5, r / 4 + .3))
        else:
            m.turned("trim", [(R + .1, H + 1.3), (R + .1, H + 1.6), (0, H + 1.6)], n, True); c = round(TAU * R / 2.3)
            for j in range(c):
                with m.at(turn=j * TAU / c): m.box("", -.62, .62, H + 1.5, H + 3.1, R - .75, R + .06, "d"); m.box("trim", -.7, .7, H + 3.1, H + 3.35, R - .85, R + .14)
def rampart(m, a, b, y0, h, t=2.2, foot=9.):          # a wall from a to b (x, z), with battlements; its outer side is on the left hand from a to b
    d = np.subtract(b, a); L = np.hypot(*d)
    with m.at(a[0], 0, a[1], np.arctan2(-d[1], d[0])):
        m.box("", 0, L, y0 - foot, y0 + h, -t, 0, "d"); m.box("trim", 0, L, y0 + h - 1.1, y0 + h - .7, 0, .4, "b"); m.box("trim", 0, L, y0 + 1.6, y0 + 2.2, 0, .3, "b"); k = max(1, round(L / 2.4))
        for i in range(k): x = L * (i + .5) / k; m.box("", x - .7, x + .7, y0 + h, y0 + h + 1.6, -.7, .1, "d"); m.box("trim", x - .8, x + .8, y0 + h + 1.6, y0 + h + 1.85, -.8, .2)
        k = max(1, round(L / 6.5))
        for i in range(k): x = L * (i + .5) / k; m.slab("dark", [(u, y0 + 3.4) for u, _ in bow(x, 1.3, 0, 1, 6)], bow(x, 1.3, y0 + h - 5.0, 1.3, 6), .02, .05, False); m.slab("trim", bow(x, 1.3, y0 + h - 5, 1.3, 6), bow(x, 1.7, y0 + h - 5, 1.7, 6), 0, .25, False)
        for i in range(k + 1): x = L * i / k; m.slab("trim", [(x - .6, y0 - foot), (x + .6, y0 - foot)], [(x - .6, y0 + h - 1), (x + .6, y0 + h - 1)], 0, .55)
def gabled(m, W, D, y0, y1, up, over=.9, rows=9, parts=("roof", "roof2"), crest=True):
    """A steep roof whose ridge runs along Z, W and D from the middle."""
    a = W + over; s = up / W; y = y1 - over * s; H = up + over * s
    for k in (-1, 1):
        for i in range(rows):
            t, u = i / rows, (i + 1) / rows; p, q = (k * a * (1 - t), y + H * t + .14), (k * a * (1 - u), y + H * u + .02); m.face(parts[1] if i % 3 == 0 else parts[0], (p[0], p[1], -D - over), (p[0], p[1], D + over), (q[0], q[1], D + over), (q[0], q[1], -D - over), out=(k, .5, 0)); m.face(parts[1], (p[0], p[1], -D - over), (p[0], p[1], D + over), (p[0], p[1] - .22, D + over), (p[0], p[1] - .22, -D - over), out=(k, 0, 0))
        m.face("trim", (k * a, y - .1, -D - over), (k * a, y - .1, D + over), (0, y + H - .2, D + over), (0, y + H - .2, -D - over), out=(-k, -.5, 0))
        for z in (-1, 1): e = z * (D + over); m.slab("trim", [(k * a, y - .35), (0, y + H - .45)], [(k * a, y + .16), (0, y + H + .16)], *sorted((e, e + z * .18)))
    if crest: m.box("gold", -.12, .12, y + H, y + H + .45, -D - over, D + over, "d"); [m.box("gold", -.10, .10, y + H + .4, y + H + 1.3, z - .12, z + .12) for z in np.arange(-D, D + .1, 1.6)]
def hall(m, W, D, y0, H, up, bays=4, door=None):
    """A long hall with tall windows between buttresses; its gables look along Z. door: (half width, where its arch starts, how far that rises), for a hall one can enter."""
    y1 = y0 + H; m.box("", -W, W, y0 - 6, y1, -D, D, "udf" if door else "ud")
    if door: m.pierced("", -W, W, y0 - .1, y1, [(0, door[0], y0, door[1], door[2])], D - 1.2, D); m.box("trim", -W - .3, W + .3, y1 - .6, y1, -D - .3, D + .3)
    for z in (-1, 1): m.face("", (-W, y1, z * D), (W, y1, z * D), (0, y1 + up, z * D), out=(0, 0, z))
    for k in (-1, 1):
        with m.at(k * W, 0, 0, k * TAU / 4):
            for i in range(bays): win(m, -D + (i + .5) * 2 * D / bays, y0 + H * .20, D / bays * .42, H * .66, 0)
            for i in range(bays + 1): x = -D + i * 2 * D / bays; m.box("", x - .55, x + .55, y0 - 6, y0 + H * .72, 0, 1.7, "bd"); m.face("trim", (x - .6, y0 + H * .72, 1.75), (x + .6, y0 + H * .72, 1.75), (x + .6, y0 + H * .9, 0), (x - .6, y0 + H * .9, 0), out=(0, 1, 1)); [m.face("", (x + s * .55, y0 + H * .72, 0), (x + s * .55, y0 + H * .72, 1.7), (x + s * .55, y0 + H * .9, 0), out=(s, 0, 0)) for s in (-1, 1)]; m.box("", x - .4, x + .4, y0 + H * .72, y0 + H * .92, 1.0, 1.7, "d")
    gabled(m, W, D, y0, y1, up)
    for k in (-1, 1):                                 # dormers
        for i in range(max(1, bays // 2)):
            with m.at(k * W * .62, y1 + up * .30, -D + (i + .5) * 4 * D / bays if bays > 1 else 0, k * TAU / 4): m.box("", -1.0, 1.0, -1.2, 1.4, -2.5, .8, "bd"); win(m, 0, -.6, .5, 1.8, .8, "glass", .14, False); gabled(m, 1.0, 1.7, 0, 1.4, 1.7, .25, 3, crest=False)
def rose(m, x, y, z, r):                             # a round window with petals
    m.slab("trim", [(x + r * np.cos(a), y + r * np.sin(a)) for a in np.linspace(0, TAU, 25)][::-1], [(x + (r + .6) * np.cos(a), y + (r + .6) * np.sin(a)) for a in np.linspace(0, TAU, 25)][::-1], z, z + .5, False); m.face("glass", *[(x + r * np.cos(a), y + r * np.sin(a), z + .06) for a in np.arange(24) * TAU / 24], out=(0, 0, 1))
    for i in range(8):
        with m.at(x, y, z, roll=i * TAU / 8): m.box("gold", -.12, .12, r * .25, r, .05, .22, "b"); q = [(r * .62 + r * .2 * np.cos(a), r * .2 * np.sin(a)) for a in np.linspace(0, TAU, 9)][::-1]; m.slab("gold", q, [(r * .62 + (u - r * .62) * 1.35, v * 1.35) for u, v in q], .05, .22, False)
    m.slab("gold", [(x + r * .17 * np.cos(a), y + r * .17 * np.sin(a)) for a in np.linspace(0, TAU, 13)][::-1], [(x + r * .27 * np.cos(a), y + r * .27 * np.sin(a)) for a in np.linspace(0, TAU, 13)][::-1], z + .05, z + .3, False)
def span(m, a, b, y, w=1.6, rise=5.):                 # a covered bridge between two towers
    d = np.subtract(b, a); L = np.hypot(*d)
    with m.at(a[0], y, a[1], np.arctan2(-d[1], d[0])):
        q = bow(L / 2, L / 2, -rise, rise, 10); m.slab("", q, [(u, 1.2) for u, _ in q], -w, w, False); m.box("trim", 0, L, .2, .6, -w - .2, w + .2); m.box("trim", 0, L, 1.2, 1.5, -w - .15, w + .15); k = max(2, round(L / 2.6))
        for i in range(k + 1): x = L * i / k; [m.box("", x - .22, x + .22, 1.5, 4.2, s * w - .22, s * w + .22, "ud") for s in (-1, 1)]
        with m.at(L / 2, 0, 0, TAU / 4): gabled(m, w, L / 2 - .5, 0, 4.2, 2.2, .4, 3, crest=False)
def stairs(m, cz, r0, r1, a0, a1, y0, y1):
    """Two flights that climb a round wall from both sides and meet on a balcony in its front."""
    n = round((y1 - y0) / .13); P = lambda r, a, y, k: (k * r * np.sin(a), y, cz + r * np.cos(a))
    for k in (-1, 1):
        t = np.linspace(a0, a1, n + 1); y = np.linspace(y0, y1, n + 1)
        for i in range(n):
            a, b, h, g = t[i], t[i + 1], y[i + 1], y[i]; m.face("step", P(r0, a, h, k), P(r1, a, h, k), P(r1, b, h, k), P(r0, b, h, k), out=(0, 1, 0)); m.face("trim", P(r0, a, g, k), P(r1, a, g, k), P(r1, a, h, k), P(r0, a, h, k), out=(k * np.cos(a), 0, -np.sin(a)))
        c = 14; t = np.linspace(a0, a1, c + 1); y = np.linspace(y0, y1, c + 1)
        for i in range(c):                            # its outer wall and the parapet on it
            a, b = t[i], t[i + 1]; o = (k * np.sin(a), 0, np.cos(a)); m.face("", P(r1 + .5, a, y0 - .5, k), P(r1 + .5, b, y0 - .5, k), P(r1 + .5, b, y[i + 1] + .55, k), P(r1 + .5, a, y[i] + .55, k), out=o); m.face("", P(r1, a, y[i], k), P(r1, b, y[i + 1], k), P(r1, b, y[i + 1] + .55, k), P(r1, a, y[i] + .55, k), out=(-o[0], 0, -o[2])); m.face("trim", P(r1 - .1, a, y[i] + .56, k), P(r1 + .65, a, y[i] + .56, k), P(r1 + .65, b, y[i + 1] + .56, k), P(r1 - .1, b, y[i + 1] + .56, k), out=(0, 1, 0))
        for i in range(c):                            # lit windows under the flight, taller as it climbs
            a = (t[i] + t[i + 1]) / 2; H = y[i] - y0
            with m.at(0, 0, cz, k * a):
                if H > 3.4: win(m, 0, y0 + 1.6, .62, H - 2.6, r1 + .52, "glass" if i % 2 else "dark", .24)
                m.box("trim", -.9, .9, y0 - .5, y0 + .5, r1 + .4, r1 + .75, "bd")
        for i in range(2, c + 1, 2):
            with m.at(0, 0, cz, k * t[i]): m.box("trim", -.32, .32, y0 - .5, y[i] - .2, r1 + .4, r1 + .95, "bd")
        for i in range(0, c + 1, 2):
            with m.at(*P(r1 + .28, t[i], y[i], k)): m.box("", -.42, .42, -.3, 1.0, -.42, .42, "d"); m.turned("gold", [(.12, 1.0), (.40, 1.3), (.30, 1.7), (0, 2.0)], 8)
    with m.at(0, 0, cz):                              # under the balcony: a niche with the sign of the Ascendants
        R = r1 + .62; H = y1 - y0; q = bow(0, 2.6, y0 + H * .55, 2.6, 10); m.slab("dark", [(u, y0) for u, _ in q], q, R, R + .02, False); m.slab("trim", q, bow(0, 3.3, y0 + H * .55, 3.3, 10), R - .8, R + .5, False); [m.box("trim", *sorted((k * 2.6, k * 3.3)), y0 - .5, y0 + H * .55, R - .8, R + .5, "bd") for k in (-1, 1)]
        for i in range(9):
            with m.at(0, y0 + H * .46, R + .1, roll=(i - 4) * .36): m.face("gold", (-.16, .9, 0), (.16, .9, 0), (0, 2.5 - (i % 2) * .6, 0), out=(0, 0, 1))
        sign_ = [(-.85, -.7), (-1.0, .55), (-.45, .05), (0, .8), (.45, .05), (1.0, .55), (.85, -.7)]; [m.face("gold", (0, y0 + H * .46 - .3, R + .14), *[(u, y0 + H * .46 + v, R + .14) for u, v in (p, q_)], out=(0, 0, 1)) for p, q_ in zip(sign_, sign_[1:] + sign_[:1])]
    for k in (-1, 1):
        with m.at(0, 0, cz, k * a1 * .82): m.face("banner", (-.9, y1 - 1.2, r1 + .75), (.9, y1 - 1.2, r1 + .75), (.9, y1 - 8.6, r1 + .75), (0, y1 - 9.8, r1 + .75), (-.9, y1 - 8.6, r1 + .75), out=(0, 0, 1)); m.box("gold", -1.1, 1.1, y1 - 1.25, y1 - 1.0, r1 + .5, r1 + .9)
    t = np.linspace(-a1, a1, 9)
    for a, b in zip(t, t[1:]):
        m.face("step", P(r0 - .6, a, y1 + .02, 1), P(r1 + .5, a, y1 + .02, 1), P(r1 + .5, b, y1 + .02, 1), P(r0 - .6, b, y1 + .02, 1), out=(0, 1, 0)); o = (np.sin(a), 0, np.cos(a)); m.face("", P(r1 + .5, a, y0 - .5, 1), P(r1 + .5, b, y0 - .5, 1), P(r1 + .5, b, y1 + .6, 1), P(r1 + .5, a, y1 + .6, 1), out=o); m.face("", P(r1, a, y1, 1), P(r1, b, y1, 1), P(r1, b, y1 + .6, 1), P(r1, a, y1 + .6, 1), out=(-o[0], 0, -o[2])); m.face("trim", P(r1 - .1, a, y1 + .61, 1), P(r1 + .65, a, y1 + .61, 1), P(r1 + .65, b, y1 + .61, 1), P(r1 - .1, b, y1 + .61, 1), out=(0, 1, 0))
def throne():
    """The great hall from inside, in the castle's own metres: an arena 19 wide and 26 long, with aisles, a vault and the throne at its far end."""
    m = Facets(); W, D, Y, C, T = 9.3, 12.9, 36.0, 5.7, 53.0
    with m.at(0, 0, -4):
        m.box("floor", -W, W, Y - .2, Y + .06, -D, D + .1, "d"); m.box("carpet", -1.5, 1.5, Y + .06, Y + .10, -7, D + .2, "d"); [m.box("gold", *sorted((k * 1.5, k * 1.62)), Y + .06, Y + .11, -7, D + .2, "d") for k in (-1, 1)]
        zs = np.linspace(-D + 1.6, D - 1.6, 6)
        for k in (-1, 1):
            with m.at(k * W, 0, 0, -k * TAU / 4):      # the outer walls with their windows
                m.box("wall", -D, D, Y, T, -.05, 0, "b")
                for i in range(4): win(m, -D + (i + .5) * 2 * D / 4, Y + 5, D / 4 * .46, 11, 0, "pane", .26); m.box("wall", -D + i * D / 2 - .4, -D + i * D / 2 + .4, Y, T, 0, .5, "bd")
                m.box("trim", -D, D, Y, Y + 1.0, 0, .22, "bd"); m.box("trim", -D, D, Y + 3.6, Y + 3.9, 0, .25, "b")
            for z in zs:                              # the pillars
                with m.at(k * C, 0, z): m.turned("trim", [(1.05, Y), (1.05, Y + .5), (.80, Y + .8), (.70, Y + 1.1)], 12); m.turned("pillar", [(.62, Y + 1), (.56, Y + 13)], 14); m.turned("gold", [(.58, Y + 12.4), (.72, Y + 12.6), (.58, Y + 12.8)], 12); m.turned("trim", [(.56, Y + 12.9), (1.05, Y + 14.2), (1.05, Y + 14.7), (.2, Y + 14.7)], 12); [m.at(turn=a).__enter__() is m and (m.tube("pillar", [(0, Y + 1, .60), (0, Y + 13, .56)], .16, 5), m.__exit__()) for a in np.arange(4) * TAU / 4 + TAU / 8]
            for a, b in zip(zs, zs[1:]):              # arches from pillar to pillar
                with m.at(k * C, 0, (a + b) / 2, TAU / 4): w = (b - a) / 2 - .35; q = bow(0, w, Y + 14.6, 2.6, 8); m.slab("wall", q, [(u, T + 4.6) for u, _ in q], -.45, .45, False); [m.box("wall", *sorted((s * w, s * (w + .4))), Y + 14.6, T + 4.6, -.45, .45, "d") for s in (-1, 1)]; m.slab("trim", q, bow(0, w + .22, Y + 14.6, 2.8, 8), -.55, .55, False)
                with m.at(k * C, 0, (a + b) / 2, -k * TAU / 4): m.face("banner", (-.95, Y + 14.4, .5), (.95, Y + 14.4, .5), (.95, Y + 7.6, .5), (0, Y + 6.4, .5), (-.95, Y + 7.6, .5), out=(0, 0, 1)); m.box("gold", -1.15, 1.15, Y + 14.35, Y + 14.55, .4, .6); sign = [(-.55, 0), (-.62, .8), (-.28, .4), (0, 1.0), (.28, .4), (.62, .8), (.55, 0)]; [m.face("gold", (0, Y + 10.4, .54), *[(u, Y + 10.2 + v, .54) for u, v in (p, q_)], out=(0, 0, 1)) for p, q_ in zip(sign, sign[1:] + sign[:1])]
            m.box("vault", *sorted((k * C, k * W)), T, T + .1, -D, D)
        q = [(C * np.cos(a), T + 4.6 + 6.5 * np.sin(a) ** .8) for a in np.linspace(np.pi, 0, 15)]; [m.face("vault", (*a, -D), (*b, -D), (*b, D), (*a, D), out=(-(a[0] + b[0]), -1, 0)) for a, b in zip(q, q[1:])]
        for z in zs: m.slab("trim", [(u * .93, v - .5) for u, v in q], q, z - .3, z + .3, False); [m.box("trim", *sorted((k * C * .93, k * C)), Y + 14.7, T + 4.6, z - .3, z + .3, "d") for k in (-1, 1)]
        m.tube("gold", [(0, T + 11.0, -D), (0, T + 11.0, D)], .16, 6)
        for z in (-D, D):                             # the walls at both ends
            s = -np.sign(z)
            m.pierced("wall", -W, W, Y - .05, T + 12, [(0, 3, Y, 45, 3)] if z > 0 else [], *sorted((z, z + s * .1)))
        with m.at(0, 0, -D + .1): rose(m, 0, Y + 15.4, 0, 4.4); [win(m, x, Y + 4, .9, 13, 0, "pane") for x in (-7.4, 7.4)]
        for i, r in enumerate((6.2, 5.4, 4.6, 3.8)):   # the throne on its steps
            with m.at(0, 0, -9.6): m.turned("step", [(r, Y), (r, Y + .3 + i * .3), (0, Y + .3 + i * .3)], 28, True); m.turned("gold", [(r + .02, Y + .2 + i * .3), (r + .06, Y + .25 + i * .3), (r, Y + .32 + i * .3)], 28)
        with m.at(0, Y + 1.2, -10.4):
            m.box("wall", -1.0, 1.0, 0, .8, -.8, .8, "d"); m.box("carpet", -.8, .8, .8, .95, -.6, .8); m.box("wall", -1.0, 1.0, .8, 4.2, -.9, -.6); m.box("carpet", -.75, .75, 1.0, 3.8, -.6, -.52); [m.box("wall", *sorted((k * .8, k * 1.1)), .8, 1.6, -.8, .8) for k in (-1, 1)]; [m.turned("gold", [(0, 1), (.01, 1)], 4) for _ in ()]
            for i in range(15):                       # rays behind it
                a = (i - 7) * .20
                with m.at(0, 3.0, -1.0, roll=-a): L = 6.8 - abs(i - 7) * .32 - (i % 2) * 1.3; m.face("gold", (-.26, 1.2, 0), (.26, 1.2, 0), (0, L, 0), out=(0, 0, 1)); m.face("gold", (-.26, 1.2, -.1), (.26, 1.2, -.1), (0, L, -.1), out=(0, 0, -1))
        for z in (-5, 0.4, 5.8):                       # great rings of candles
            with m.at(0, Y + 11.2, z):
                m.turned("gold", [(2.5, 0), (2.7, .1), (2.7, .3), (2.5, .35), (2.5, 0)], 24); [m.tube("gold", [(2.6 * np.sin(a), .3, 2.6 * np.cos(a)), (0, 5, 0)], .04, 4) for a in np.arange(4) * TAU / 4]; m.tube("gold", [(0, 5, 0), (0, 16.5, 0)], .07, 4)
                for i in range(12): a = i * TAU / 12; m.at(2.6 * np.sin(a), .3, 2.6 * np.cos(a)).__enter__(); m.box("trim", -.08, .08, 0, .5, -.08, .08, "d"); m.turned("flame", [(.02, .5), (.13, .68), (0, 1.1)], 6); m.__exit__()
    return m
def lift():                                           # the golden cage that rides from the square up to the castle; its floor is at y = 0, 3.4 m from its middle to its edge
    m = Facets(); m.turned("wood", [(3.4, .05), (0, .05)], 24, True); m.turned("gold", [(0, -.9), (1.4, -.8), (3.2, -.3), (3.6, -.2), (3.6, .12), (3.3, .12)], 24)
    for i in range(16):
        a = i * TAU / 16
        if min(i, 16 - i) > 1: m.tube("gold", [(3.45 * np.sin(a), .1, 3.45 * np.cos(a)), (3.45 * np.sin(a), 4.2, 3.45 * np.cos(a))], .06, 5)
        m.tube("gold", [(3.45 * np.sin(a), 4.2, 3.45 * np.cos(a)), (2.9 * np.sin(a), 5.6, 2.9 * np.cos(a)), (1.5 * np.sin(a), 6.7, 1.5 * np.cos(a)), (.2 * np.sin(a), 7.1, .2 * np.cos(a))], .06, 5)
    for y, r in ((4.2, 3.45), (1.2, 3.45)): t = np.linspace(.42, TAU - .42, 25) if y < 2 else np.linspace(0, TAU, 25); m.tube("gold", [(r * np.sin(a), y, r * np.cos(a)) for a in t], .10, 5)
    finial(m, 0, 7.3, 0, .9); return m
def castle():
    m = Facets(); E = [(56 * np.sin(a) * (1 + .04 * np.sin(3 * a)), 50 * np.cos(a)) for a in (np.arange(11) + .5) * TAU / 11]; n = len(E)
    for i in range(n):                                # the outer wall
        a, b = E[i], E[(i + 1) % n]
        if i == n - 1:                                # the gate is in its front
            rampart(m, a, (-9.5, 51), 0, 15); rampart(m, (9.5, 51), b, 0, 15)
        else: rampart(m, a, b, 0, 15)
        tower(m, *a, 0, 24 + 5 * (i % 3), 4.8 + .5 * (i % 2), 19 + 3 * (i % 3), rows=3, foot=11)
    for k in (-1, 1): tower(m, k * 10.5, 51, 0, 36, 5.6, 25, rows=4, foot=12)
    q = bow(0, 4.2, 9, 4.2, 8); m.slab("", q, [(u, 26) for u, _ in q], 47.5, 53, False); m.slab("trim", q, bow(0, 5.0, 9, 5.0, 8), 52.8, 53.4, False); [m.box("", *sorted((k * 4.2, k * 6)), -6, 26, 47.5, 53, "d") for k in (-1, 1)]
    for x in np.arange(-3.6, 3.7, .9): m.box("gold", x - .10, x + .10, 9.6, 13.2, 51.6, 51.8)
    for y in (10.4, 12): m.box("gold", -4.1, 4.1, y - .1, y + .1, 51.6, 51.8)
    rose(m, 0, 20.4, 53, 2.6); [(m.box("", x - .7, x + .7, 26, 28, 51.6, 53.1, "d")) for x in np.arange(-5, 5.1, 2.5)]
    m.box("trim", -4.6, 4.6, -1.0, .1, 50, 67.4); [m.box("", *sorted((k * 4.2, k * 4.8)), .1, 1.1, 53, 67.4) for k in (-1, 1)]      # the landing where the lift comes up
    for k in (-1, 1): m.box("", *sorted((k * 3.6, k * 5.0)), -1.4, 9, 63.6, 65.4); m.box("trim", *sorted((k * 3.4, k * 5.2)), 9, 9.6, 63.4, 65.6); m.tube("gold", [(k * 4.3, 9.4, 64.5), (k * 3.2, 12.2, 67), (0, 13.2, 70.4)], [.5, .42, .34], 8)
    with m.at(0, 13.0, 70.4): [m.slab("gold", [(1.5 * np.cos(a), 1.5 * np.sin(a)) for a in np.linspace(TAU, 0, 21)], [(1.9 * np.cos(a), 1.9 * np.sin(a)) for a in np.linspace(TAU, 0, 21)], -.25, .25, False)]; [m.at(roll=i * TAU / 6).__enter__() is m and (m.box("gold", 0, 1.6, -.08, .08, -.1, .1), m.__exit__()) for i in range(6)]
    # second ward, 16 m up
    def ring(r, y0, y1, cz, k, t=0.):
        with m.at(0, 0, cz): m.turned("", [(r * 1.05, y0 - 4), (r, y1 - 1)], k); m.turned("trim", [(r, y1 - 1.6), (r + .7, y1 - 1.1), (r + .7, y1 - .5), (r, y1 - .2)], k); m.turned("yard", [(r, y1 - .2), (0, y1 - .1)], k, True)
        c = round(TAU * r / 2.6)
        for i in range(c):
            if min(i, c - i) * TAU / c < .30: continue
            with m.at(0, 0, cz, i * TAU / c): m.box("", -.7, .7, y1 - .3, y1 + 1.5, r - .6, r + .2, "d"); m.box("trim", -.8, .8, y1 + 1.5, y1 + 1.75, r - .7, r + .3)
        c = round(TAU * r / 7)
        for i in range(c):
            with m.at(0, 0, cz, (i + .5) * TAU / c): m.slab("trim", [(-.7, y0 - 4), (.7, y0 - 4)], [(-.7, y1 - 1.4), (.7, y1 - 1.4)], r, r + 1.2); win(m, 3.4, y0 + 3, 1.0, (y1 - y0) * .55, r + .02)
    ring(37, 0, 17, -5, 36); ring(25, 17, 36, -10, 30)
    for cz, r0, r1, a0, a1, y0, y1 in ((-5, 36.8, 41.6, .98, .17, 0, 17), (-10, 24.8, 29.2, 1.16, .22, 16.9, 36)): stairs(m, cz, r0, r1, a0, a1, y0, y1 - .1)
    for i, (a, h, c) in enumerate(((1.16, 34, 26), (-1.16, 38, 29), (1.72, 42, 32), (-1.72, 38, 30), (2.4, 34, 25), (-2.4, 42, 28))): tower(m, 37 * np.sin(a), -5 + 37 * np.cos(a), 6, h, 4.3, c, 18, 3)
    for i, (a, h, c) in enumerate(((1.42, 44, 32), (-1.42, 48, 35), (2.1, 36, 27), (-2.1, 42, 31))): tower(m, 25 * np.sin(a), -10 + 25 * np.cos(a), 22, h, 3.7, c, 16, 4)
    for x, z, t, W, D, y, H, u in ((46, -2, .1, 4.0, 9, 0, 14, 11), (-47, -4, -.1, 4.0, 9, 0, 13, 11), (24, -46, 2.6, 4.4, 8, 0, 14, 11), (-24, -46, -2.6, 4.4, 8, 0, 14, 11)):
        with m.at(x, 0, z, t): hall(m, W, D, y, H, u, 3)
    # the great hall and the towers over it
    with m.at(0, 0, -4): hall(m, 9.5, 13, 36, 30, 24, 4, (3, 45, 3))
    rose(m, 0, 63, 9.0, 5.0); q = bow(0, 3.0, 45, 3.0, 8); m.slab("trim", q, bow(0, 4.2, 45, 4.2, 8), 9, 10.6, False); [win(m, x, 39, 1.3, 14, 9.0) for x in (-6.4, 6.4)]; [m.box("trim", *sorted((k * 3, k * 4.2)), 36, 45, 9, 10.6, "b") for k in (-1, 1)]
    for k in (-1, 1): tower(m, k * 11, 9, 36, 48, 3.2, 38, 16, 5); tower(m, k * 21, -21, 30, 70 + 8 * k, 5.2, 46, 20, 6); span(m, (k * 8.5, -24), (k * 16, -22), 78, 1.6, 4); tower(m, k * 12, -17, 36, 60, 3.0, 34, 14, 5)
    tower(m, 0, -26, 36, 92, 9.6, 0, 26, 7, around=8); tower(m, 0, -26, 129, 28, 6.6, 66, 22, 2, 1, 7)
    for i in range(4): a = i * TAU / 4 + TAU / 8; tower(m, 9.6 * np.sin(a), -26 + 9.6 * np.cos(a), 116, 24, 2.2, 26, 12, 2, 5, 3)      # turrets that hang from its corners
    for i in range(4): a = i * TAU / 4 + TAU / 8; m.at(9.6 * np.sin(a), 0, -26 + 9.6 * np.cos(a)).__enter__(); m.turned("trim", [(.1, 105), (1.3, 108), (2.7, 111.6)], 12); m.__exit__()
    return m
def crag(m, part, r, deep, n, seed, top=0., rows=9):   # a lump of rock that hangs down to a point
    g = np.random.default_rng(seed); t = np.linspace(0, 1, rows); prof = [(max(r * u ** .62, .3), top - deep * (1 - u) ** 1.0) for u in t]; k = 1 + g.uniform(-.22, .20, (rows, n)); k = (k + np.roll(k, 1, 1) * .6) / 1.6; k[-1] = 1 + (k[-1] - 1) * .5
    m.turned(part, prof, n, True, lambda a, i: k[i])
def rock():
    m = Facets(); crag(m, "", 64, 30, 44, 4, -12.0, 12); m.turned("", [(61, -13), (66, -7), (65, -.6)], 44, True, lambda a, i: 1 + (.04 * np.sin(a * 7) + .03 * np.sin(a * 13 + i)) * (i < 2)); m.turned("green", [(65, -.6), (63, .9), (0, 1.0)], 44, True); g = np.random.default_rng(8)
    for i in range(15):
        a = i * 2.4; r = g.uniform(16, 52)
        with m.at(r * np.sin(a), 0, r * np.cos(a)): crag(m, "", g.uniform(7, 14), g.uniform(20, 34) * (1.35 - r / 64), 9, i, -12 - 30 * (1 - (r / 64) ** 1.6) + 9, 5)
    return m

# ---- the village's pieces
def beam(m, x0, y0, x1, y1, z, w=.11):
    L = np.hypot(x1 - x0, y1 - y0)
    with m.at(x0, y0, z, roll=np.arctan2(y1 - y0, x1 - x0)): m.box("wood", 0, L, -w, w, -.02, .09, "blr")
def pane(m, x, y, w, h, z, shutters=True):
    m.box("glass", x - w, x + w, y, y + h, z, z + .03, "bdulr")
    for a, b, c, d in ((x - w - .1, x - w, y, y + h), (x + w, x + w + .1, y, y + h), (x - .04, x + .04, y, y + h), (x - w - .1, x + w + .1, y + h, y + h + .12), (x - w - .16, x + w + .16, y - .14, y), (x - w, x + w, y + h * .5 - .03, y + h * .5 + .04)): m.box("wood", a, b, c, d, z, z + .12, "b")
    if shutters: [m.box("door", *sorted((x + k * (w + .12), x + k * (w * 2 + .05))), y, y + h, z + .01, z + .09, "b") for k in (-1, 1)]
    if shutters and w > .4: m.box("wood", x - w - .1, x + w + .1, y - .42, y - .14, z + .05, z + .42, "b"); [m.box("bloom" if i % 2 else "leaf", x + u - .16, x + u + .16, y - .16, y + .08 + .06 * (i % 3), z + .08, z + .42, "d") for i, u in enumerate(np.linspace(-w + .05, w - .05, 5))]
def side(m, W, floors, z, front):                    # one timbered face of a house. floors: [(foot, head, half width, how far out)]
    for f, (a, b, w, o) in enumerate(floors):
        w = W + o; zz = z + o; k = max(2, round(w * 2 / 1.55)); xs = np.linspace(-w + .1, w - .1, k + 1)
        for x in xs: m.box("wood", x - .10, x + .10, a, b, zz, zz + .08, "bdu")
        for y in (a + .10, b - .10): m.box("wood", -w, w, y - .11, y + .11, zz, zz + .10, "b")
        for i in range(k):
            c = (xs[i] + xs[i + 1]) / 2; e = (xs[i + 1] - xs[i]) / 2 - .1
            if (i + f) % 2 == (0 if k % 2 else 1) if front else i == k // 2: pane(m, c, a + .95, min(.5, e - .04), 1.25, zz, front and e > .55); continue
            s = 1 if i < k / 2 else -1; beam(m, *((c - e, a + .2, c + e, b - .2) if s > 0 else (c - e, b - .2, c + e, a + .2)), zz)
            if k <= 3 or i in (0, k - 1): beam(m, *((c - e, b - .2, c + e, a + .2) if s > 0 else (c - e, a + .2, c + e, b - .2)), zz)
def house(W, D, floors, up, jet=.32, door=0., shop=False, flank=False):
    """A timber house whose gable looks at the street. Its lowest floor is stone, the ones above lean out. flank: the ridge runs along the street."""
    m = Facets(); h0 = 2.9; m.box("stone", -W, W, 0, h0, -D, D, "du"); m.box("stone", -W - .12, W + .12, 0, .5, -D - .12, D + .12, "d"); m.box("foot", -W - .12, W + .12, -5, 0, -D - .12, D + .12, "du"); rows = []; y = h0
    for i in range(floors): o = jet * (i + 1); m.box("", -W - o, W + o, y, y + 2.7, -D - o, D + o, "u"); rows.append((y, y + 2.7, 0, o)); y += 2.7
    if True:
        x = door * W; q = bow(x, .55, 1.7, .55, 6); m.face("door", (x - .55, 0, D + .05), (x + .55, 0, D + .05), *[(a, b, D + .05) for a, b in q[::-1]], out=(0, 0, 1)); m.slab("trim", q, bow(x, .8, 1.7, .8, 6), D, D + .16, False); [m.box("trim", *sorted((x + k * .55, x + k * .8)), 0, 1.7, D, D + .16, "b") for k in (-1, 1)]; m.box("stone", x - .9, x + .9, -2, .14, D, D + .8, "b"); m.box("wood", x + .32, x + .40, .9, 1.0, D + .05, D + .12)
        for u in ([-.55] if door > 0 else [.55] if door < 0 else [-.62, .62]): pane(m, u * W, .95, min(.62, W * .24), 1.2, D, not shop)
        if shop: u = (-.45 if door > 0 else .45) * W; m.face("awn", (u - 1.3, 2.55, D + .1), (u + 1.3, 2.55, D + .1), (u + 1.3, 2.0, D + 1.4), (u - 1.3, 2.0, D + 1.4), out=(0, 1, .4)); m.face("awn", (u - 1.3, 2.53, D + .1), (u + 1.3, 2.53, D + .1), (u + 1.3, 1.98, D + 1.4), (u - 1.3, 1.98, D + 1.4), out=(0, -1, -.4)); [m.box("wood", u + k * 1.25 - .05, u + k * 1.25 + .05, 0, 2.0, D + 1.3, D + 1.4) for k in (-1, 1)]; m.box("wood", u - 1.2, u + 1.2, .7, .85, D + .1, D + 1.1); [m.box("bloom" if i % 2 else "leaf", u - 1 + i * .5, u - .65 + i * .5, .85, 1.1, D + .4, D + .9, "d") for i in range(5)]
        for k in (-1, 1): m.box("trim", *sorted((k * (W - .3), k * (W + .06))), .5, h0, D - .3, D + .06, "d")
    for x in np.arange(-W + .3, W, .9): m.box("wood", x - .10, x + .10, h0 - .22, h0 + .02, D, D + jet + .1)
    for t, a, b in ((0, W, D), (TAU / 2, W, D), (TAU / 4, D, W), (-TAU / 4, D, W)):
        with m.at(turn=t): side(m, a, rows, b, t == 0)
    o = jet * floors; a, b = (W + o, D + o)
    if flank: a, b = b, a
    with m.at(turn=TAU / 4 if flank else 0):
        for z in (-1, 1): m.face("", (-a, y, z * b), (a, y, z * b), (0, y + up, z * b), out=(0, 0, z))
        for t in (0, TAU / 2):
            with m.at(turn=t):
                m.box("wood", -a, a, y - .12, y + .12, b, b + .12, "b"); m.box("wood", -.10, .10, y, y + up - .3, b, b + .08, "b"); c = up * .45; e = a * .55; m.box("wood", -e, e, y + c - .1, y + c + .1, b, b + .10, "b"); [(beam(m, k * a * .86, y + .1, k * .1, y + c, b), m.box("wood", *sorted((k * e - .1 * k, k * e + .1 * k)), y, y + c, b, b + .08, "b")) for k in (-1, 1)]
                if not flank and t == 0: pane(m, 0, y + .55, .42, min(1.1, c - .2), b + .08, False)
        gabled(m, a, b, 0, y, up, .7, 7, crest=False); m.box("roof2", -.16, .16, y + up - .05, y + up + .28, -b - .75, b + .75)
        x = a * .5; m.box("stone", x - .42, x + .42, y + up * .2, y + up + 1.1, -b * .4 - .42, -b * .4 + .42, "d"); m.box("trim", x - .54, x + .54, y + up + 1.1, y + up + 1.3, -b * .4 - .54, -b * .4 + .54); [m.box("door", x + k - .13, x + k + .13, y + up + 1.3, y + up + 1.75, -b * .4 - .13, -b * .4 + .13) for k in (-.22, .22)]
        if flank:                                     # a gable of its own over the street
            with m.at(0, 0, 0, -TAU / 4):
                m.box("", -1.3, 1.3, y, y + 1.6, 0, a + .1, "d"); m.face("", (-1.3, y + 1.6, a + .1), (1.3, y + 1.6, a + .1), (0, y + 3.2, a + .1), out=(0, 0, 1)); pane(m, 0, y + .3, .5, 1.2, a + .1, False); [m.box("wood", x - .1, x + .1, y, y + 1.6, a + .1, a + .2) for x in (-1.2, 1.2)]; m.box("wood", -1.3, 1.3, y + 1.55, y + 1.75, a + .1, a + .22)
                with m.at(0, 0, a * .5): gabled(m, 1.3, a * .5 + .1, 0, y + 1.6, 1.6, .4, 4, crest=False)
    return m
def church():
    m = Facets()
    with m.at(0, 0, -6): hall(m, 6, 13, 0, 11, 10, 5)
    m.box("", -3.6, 3.6, -5, 25, 6, 13.2, "d"); win(m, 0, 15, .9, 6, 13.2, "dark"); rose(m, 0, 10.4, 13.2, 1.7); q = bow(0, 1.5, 3.4, 1.5, 8); m.slab("trim", q, bow(0, 2.2, 3.4, 2.2, 8), 13.2, 13.9, False); m.slab("door", [(u, 0) for u, _ in q], q, 13.2, 13.3, False); [m.box("trim", *sorted((k * 1.5, k * 2.2)), 0, 3.4, 13.2, 13.9, "b") for k in (-1, 1)]
    for k in (-1, 1):
        with m.at(k * 3.6, 0, 9.6, k * TAU / 4): win(m, 0, 15, .9, 6, 0, "dark")
        for z in (6, 13.2): m.box("", k * 3.6 - .7, k * 3.6 + .7, -5, 26.5, z - .7, z + .7, "d"); m.at(k * 3.6, 26.5, z).__enter__(); m.turned("roof", [(1.0, 0), (0, 3.6)], 4, True, None, TAU / 8); m.__exit__()
    for y in (8, 14, 24.6): m.box("trim", -3.9, 3.9, y, y + .5, 5.7, 13.5)
    with m.at(0, 0, 9.6): cone(m, 4.6, 25.2, 21, 8); finial(m, 0, 45.4, 0, .9)
    return m
def windmill():
    m = Facets(); m.turned("stone", [(4.6, -5), (4.2, 3.4)], 10, True); m.turned("", [(4.2, 3.4), (2.9, 14)], 10, True); m.turned("wood", [(4.3, 3.2), (5.6, 3.3), (5.6, 3.6), (4.1, 3.7)], 10, True); cone(m, 3.6, 13.9, 5.0, 10); m.box("wood", -.3, .3, 14.2, 14.8, 0, 4.4)
    for i in range(20):
        with m.at(turn=i * TAU / 20): m.box("wood", -.06, .06, 3.6, 4.6, 5.4, 5.5)
    m.turned("wood", [(5.42, 4.55), (5.6, 4.6), (5.42, 4.7)], 20)
    for y, w in ((5.5, 3.95), (9, 3.55)): pane(m, 0, y, .5, 1.3, w, False)
    pane(m, 0, .3, .7, 2.0, 4.3, False); return m
def sails():
    m = Facets(); m.box("wood", -.35, .35, -.35, .35, -.3, .5)
    for i in range(4):
        with m.at(roll=i * TAU / 4): m.box("wood", -.10, .10, 0, 11, 0, .16); [m.box("wood", 0, 1.9, y - .05, y + .05, .02, .10) for y in np.arange(2, 11.1, .9)]; m.box("wood", 1.85, 1.95, 2, 11, .02, .1); [m.face("", (.1, 2, .05), (1.9, 2, .05), (1.9, 11, .05), (.1, 11, .05), out=(0, 0, s)) for s in (1, -1)]
    return m
def waterwheel():                                     # it turns about Z
    m = Facets()
    for z in (-.8, .8): q = [(3.3 * np.cos(a), 3.3 * np.sin(a)) for a in np.linspace(0, TAU, 21)][::-1]; m.slab("wood", q, [(u * 1.12, v * 1.12) for u, v in q], z - .1, z + .1, False)
    for i in range(10):
        with m.at(roll=i * TAU / 10): m.box("wood", 2.9, 4.0, -.06, .06, -.8, .8); [m.box("wood", 0, 3.4, -.09, .09, z - .08, z + .08) for z in (-.8, .8)]
    m.box("wood", -.25, .25, -.25, .25, -2, 1.3); return m
def link():                                          # one link of the castle's chain, 6 m long, along Y
    m = Facets(); t = np.linspace(0, TAU, 21)[:-1]; P = [(1.35 * np.cos(a), 2.4 * np.sin(a) + np.sign(np.sin(a)) * .5) for a in t]; rows = []
    for i, p in enumerate(P):
        d = A(*P[(i + 1) % 20]) - A(*P[i - 1]); d /= np.hypot(*d); rows.append([(p[0] + .42 * np.cos(b) * d[1], p[1] - .42 * np.cos(b) * d[0], .42 * np.sin(b)) for b in np.arange(8) * TAU / 8])
    m.grid("", rows + rows[:1], True); return m
def stake():                                         # what holds a chain to the ground
    m = Facets(); tower(m, 0, 0, 0, 13, 5, 0, 16, 1, 5, 4); m.turned("gold", [(1.8, 14.5), (1.8, 16.5), (1.0, 17), (0, 17)], 12); return m
def townwall(): m = Facets(); rampart(m, (-5, 0), (5, 0), 0, 7, 1.6, 5); return m
def walltower(): m = Facets(); tower(m, 0, 0, 0, 12, 3.2, 8, 16, 1, 5, 4); return m
def towngate():
    m = Facets(); q = bow(0, 3, 4.6, 3, 8); m.slab("", q, [(u, 13) for u, _ in q], -2.2, 2.2, False); [m.box("", *sorted((k * 3, k * 5)), -5, 13, -2.2, 2.2, "d") for k in (-1, 1)]; [m.slab("trim", q, bow(0, 3.6, 4.6, 3.6, 8), *sorted((s * 2.2, s * 2.5)), False) for s in (-1, 1)]; m.box("trim", -5, 5, 12.6, 13.1, -2.5, 2.5)
    with m.at(turn=TAU / 4): gabled(m, 2.4, 4.4, 0, 13, 4.5, .5, 5)
    for x in (-1.6, 1.6): win(m, x, 9, .6, 2.6, 2.2)
    for k in (-1, 1): tower(m, k * 6.8, 0, 0, 15, 3.0, 11, 16, 2, 5)
    return m
def bridge(): m = Facets(); q = bow(0, 4.2, -2.0, 2.0, 8); m.slab("", q, [(u, .25 + .6 * np.cos(u / 5)) for u, _ in q], -2.6, 2.6, False); [m.slab("trim", [(x, .25 + .6 * np.cos(x / 5)) for x in np.linspace(-6, 6, 9)], [(x, 1.05 + .6 * np.cos(x / 5)) for x in np.linspace(-6, 6, 9)], s * 2.6 - .2, s * 2.6 + .2) for s in (-1, 1)]; [m.slab("", [(k * u, -4) for u in (4.2, 6.4)][::k], [(k * u, .4) for u in (4.2, 6.4)][::k], -2.6, 2.6) for k in (-1, 1)]; return m
def oak():
    m = Facets(); g = np.random.default_rng(5); m.tube("wood", [(0, -1, 0), (.1, 1.5, 0), (0, 3.4, .1), (.2, 5, 0)], [.55, .36, .30, .1], 7); [m.tube("wood", [(0, 2.6, 0), (1.3 * np.sin(a), 4, 1.3 * np.cos(a))], [.2, .1], 5) for a in (0, 2, 4)]
    for x, y, z, r in ((0, 6.2, 0, 2.3), (1.6, 5, .6, 1.7), (-1.5, 4.9, .7, 1.8), (.3, 4.7, -1.6, 1.7), (.4, 4.6, 1.8, 1.5)):
        with m.at(x, y, z, g.uniform(0, 6)): k = 1 + g.uniform(-.10, .12, (6, 10)); m.turned("leaf", [(r * np.sin(a) + .02, -r * .85 * np.cos(a)) for a in np.linspace(0, np.pi, 6)], 10, False, lambda a, i: k[i])
    return m
def lens():                                          # the window in the castle's rock that lets the light down; it looks along -Y
    m = Facets(); m.turned("gold", [(8.6, .3), (8.6, -1.2), (10.2, -1.6), (11, -.4), (10.6, 1.4)], 32); m.turned("glass", [(0, -.3), (8.7, -.3)], 32, True)
    for i in range(12):
        with m.at(turn=i * TAU / 12): m.box("gold", -.18, .18, -.7, -.3, 2, 8.7); m.box("gold", -.5, .5, -1.4, .4, 10.4, 13.5 if i % 2 else 12)
    m.turned("gold", [(1.6, -.3), (1.6, -.9), (2.3, -.9), (2.3, -.3)], 24); return m
def clod(): m = Facets(); crag(m, "", 13, 15, 18, 3, .2, 7); m.turned("green", [(13.6, -.5), (13, .1), (0, .1)], 18, True); return m

BUILT = {"castle": castle, "rock": rock, "throne": throne, "lift": lift, "home_a": lambda: house(2.5, 3.0, 2, 4.0, door=.5), "home_b": lambda: house(3.2, 3.4, 2, 5.0, shop=True, door=.55), "home_c": lambda: house(2.4, 2.8, 3, 4.2, door=-.45), "home_d": lambda: house(4.2, 3.0, 2, 4.4, flank=True), "home_e": lambda: house(3.0, 3.0, 1, 4.6, door=-.5), "church": church, "windmill": windmill, "sails": sails, "waterwheel": waterwheel, "chain": link, "stake": stake, "townwall": townwall, "walltower": walltower, "towngate": towngate, "bridge": bridge, "oak": oak, "lens": lens, "clod": clod}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "castle.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

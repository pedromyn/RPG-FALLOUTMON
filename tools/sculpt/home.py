"""Sculpts the hero's home village into godot/showcase/home.glb: Poco Fundo, a village of jars inside a giant well that is running dry.

Houses are clay jars with lids of patched tin, because everything here is made to keep water. In one street an explosion of magic has stood still for years: its jars hang in pieces in the air.
Everything faces +Z and stands on y = 0. Usage: python tools/sculpt/home.py [name ...]
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets
TAU = 2 * np.pi

# ---- the jars: (radius, height) from the bottom up -------------------------------------------------------
JARS = {"a": [(2.3, -.6), (2.6, 0), (3.35, 1.3), (3.6, 2.6), (3.3, 3.8), (2.4, 4.8), (1.85, 5.2), (1.85, 5.7), (2.1, 5.9)],
        "b": [(2.0, -.6), (2.2, 0), (2.9, 1.2), (3.0, 2.3), (2.5, 3.4), (1.75, 4.0), (1.7, 4.3), (2.2, 5.0), (2.4, 5.8), (2.0, 6.7), (1.35, 7.2), (1.35, 7.5), (1.6, 7.7)],
        "c": [(3.6, -.6), (3.9, 0), (4.5, 1.0), (4.5, 1.9), (3.8, 2.9), (2.7, 3.5), (2.3, 3.8), (2.3, 4.1), (2.6, 4.3)],
        "d": [(1.7, -.6), (1.9, 0), (2.5, 1.1), (2.7, 2.4), (2.3, 3.9), (1.6, 5.1), (1.15, 6.1), (1.1, 6.9), (1.35, 7.1)]}
def smooth(prof, n=4):
    P = np.array([prof[0], *prof, prof[-1]], float); out = []
    for a, b, c, d in zip(P, P[1:], P[2:], P[3:]):
        for t in np.linspace(0, 1, n, endpoint=False): out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return [tuple(q) for q in out] + [tuple(prof[-1])]
def width(prof, y): return float(np.interp(y, [q[1] for q in prof], [q[0] for q in prof]))
def port(m, prof, y, a, r, what="lit", tall=0.):     # a round opening with a thick clay collar; tall: how far its sides run down below the round part
    R = width(prof, y); t = np.linspace(0, TAU, 21)[:-1]; ring = lambda k, z: [(k * np.sin(u), y + k * np.cos(u) - (tall if np.cos(u) < -.01 else 0), z) for u in t]
    with m.at(turn=a):
        z = R + .16; m.grid("trim", [ring(r + .20, R - .9), ring(r + .24, z), ring(r + .02, z), ring(r - .02, R - .5)], True, turn=True); m.face(what, *ring(r, R - .05 if tall else R + .02), out=(0, 0, 1))
        if what == "lit": m.box("bar", -.05, .05, y - r, y + r, R + .03, R + .10, "b"); m.box("bar", -r, r, y - .05, y + .05, R + .03, R + .10, "b")
        else: [m.box("bar", x - .035, x + .035, y - r * .9 - tall, y + r * .8, R - .04, R + .02, "b") for x in (-.45, 0, .45)]; m.box("bar", .5, .62, y - .5, y - .3, R - .03, R + .10, "b")
def lid(m, r, y, seed):                              # a roof of patched tin, with a rim, a knob and a crooked pipe
    g = np.random.default_rng(seed); w = lambda t, i: 1 + .018 * np.cos(28 * t); m.turned("roof", [(r + 1.05, y - .42), (r + 1.10, y - .30), (r * .92, y + .50), (r * .45, y + 1.15), (.34, y + 1.50)], 56, False, w); m.turned("roof", [(.1, y - .1), (r + 1.0, y - .46)], 24)
    m.turned("trim", [(.36, y + 1.42), (.44, y + 1.55), (.26, y + 1.72), (.40, y + 1.95), (.30, y + 2.2), (.02, y + 2.3)], 12)
    for k in range(4):                               # patches of other tin
        a = g.uniform(0, TAU); u = g.uniform(.25, .7); s = g.uniform(.35, .6)
        with m.at(turn=a): p = lambda x, v: (x, y - .30 + (v) * 1.0 * .80 + .06, (r + 1.10) - v * (1.10 + r * .08) + .03); q = [p(-s, u - .28), p(s, u - .28), p(s * .9, u + .28), p(-s * .9, u + .28)]; m.face("patch", *q, out=(0, 1, 1))
    a = g.uniform(1.5, 4.5); x, z = (r * .5) * np.sin(a), (r * .5) * np.cos(a); m.tube("pipe", [(x, y + .4, z), (x, y + 1.9, z), (x * 1.5, y + 2.4, z * 1.5), (x * 1.5, y + 2.9, z * 1.5)], .17, 8)
def jar(kind, seed):
    m = Facets(); g = np.random.default_rng(seed); base = JARS[kind]; prof = smooth(base); f = g.uniform(0, TAU, 2); wob = lambda t, i: 1 + .018 * np.sin(2 * t + f[0]) + .012 * np.sin(5 * t + f[1] + i * .2); m.turned("", prof, 36, False, wob); top = base[-1][1]; r = base[-1][0]
    for y, h in ((width_at(base), .16), (width_at(base) + .42, .07), (width_at(base) - .36, .07)): m.turned("band", [(width(prof, y - h) + .035, y - h), (width(prof, y) + .055, y), (width(prof, y + h) + .035, y + h)], 36, False, lambda t, i: wob(t, i) + .004)
    n = 12
    for i in range(n):                               # drops painted between the bands and the door
        a = TAU * (i + .5) / n; y = width_at(base) + .95; R = width(prof, y) + .06
        if y < top - .9 and min(a, TAU - a) > .5:
            with m.at(turn=a): m.face("band", (0, y + .30, width(prof, y + .30) + .06), (-.13, y - .02, R), (0, y - .18, width(prof, y - .18) + .06), (.13, y - .02, R), out=(0, 0, 1))
    port(m, prof, 1.55, 0, .82, "door", .72); m.turned("step", [(width(base, 0) + 1.5, -.5), (width(base, 0) + 1.45, .14), (.1, .16)], 24, True)
    spots = {"a": ((.95, 2.7, .42), (-.95, 2.7, .42), (2.4, 2.2, .42), (-2.5, 2.4, .36)), "b": ((1.0, 2.3, .40), (-1.05, 2.3, .40), (0, 5.8, .42), (1.3, 5.7, .32), (-1.3, 5.7, .32), (2.6, 2.1, .4)), "c": ((.85, 1.6, .44), (-.85, 1.6, .44), (1.6, 1.6, .44), (-1.6, 1.6, .44), (2.6, 1.7, .4)), "d": ((.0, 3.9, .34), (1.1, 2.6, .36), (-1.1, 2.6, .36), (2.6, 3.0, .34))}[kind]
    for a, y, q in spots: port(m, prof, y, a, q)
    for s in (-1, 1):                                # handles, big enough to hang washing on
        with m.at(turn=s * np.pi / 2 + .35): y1, y0 = top - .45, top - 2.1; R1, R0 = width(prof, y1), width(prof, y0); m.tube("trim", [(0, y1, R1 - .1), (0, y1 + .25, R1 + .7), (0, (y0 + y1) / 2 + .2, max(R0, R1) + 1.0), (0, y0, R0 + .35), (0, y0 - .3, R0 - .1)], [.20, .22, .22, .20, .16], 8)
    lid(m, r, top + .15, seed); return m
def width_at(base): return max(base, key=lambda q: q[0])[1] + .35
# ---- the street that stands still ----------------------------------------------------------------------
def burst(kind, seed, force):
    """A jar in the middle of its explosion: thick shards on their way outwards, and the flame inside."""
    m = Facets(); g = np.random.default_rng(seed); prof = smooth(JARS[kind], 3); H = prof[-1][1]; rows = np.linspace(0, len(prof) - 1, 8).astype(int); mid = np.array([.3, H * .38, -.2])
    for i, (a, b) in enumerate(zip(rows, rows[1:])):
        n = 9; off = g.uniform(0, TAU)
        for k in range(n):
            a0, a1 = off + TAU * k / n, off + TAU * (k + 1) / n; am = (a0 + a1) / 2; y = (prof[a][1] + prof[b][1]) / 2; R = width(prof, y); c = np.array([R * np.sin(am), y, R * np.cos(am)]); go = c - mid; far = force * (.15 + .95 * max(y / H, 0) ** 1.3) * g.uniform(.5, 1.35)
            if y < H * .16: far = 0
            move = go / np.linalg.norm(go) * far + np.array([0, far * .35, 0]); t = np.linspace(a0 + .02, a1 - .02, 5); P = lambda d: [[((prof[j][0] + d) * np.sin(u), prof[j][1], (prof[j][0] + d) * np.cos(u)) for u in t] for j in range(a, b + 1)]
            out, inn = np.array(P(0.)) - c, np.array(P(-.22)) - c; w = far * .16
            with m.at(*(c + move), turn=g.uniform(-w, w), lean=g.uniform(-w, w), roll=g.uniform(-w, w)):
                m.grid("", out); m.grid("hot", inn, turn=True)
                for e, f, s in ((out[0], inn[0], True), (out[-1], inn[-1], False)): m.grid("hot", [e, f], turn=not s)
                for e, f, s in ((out[:, 0], inn[:, 0], False), (out[:, -1], inn[:, -1], True)): m.grid("hot", [e, f], turn=not s)
    for k in range(5):                               # the lid is thrown the highest, in five pieces
        a = TAU * k / 5; r = JARS[kind][-1][0]
        with m.at(1.4 * np.sin(a) * force * .5, H + force * (1.4 + .3 * g.random()), 1.4 * np.cos(a) * force * .5, lean=g.uniform(-.7, .7), roll=g.uniform(-.7, .7)):
            t = np.linspace(a, a + 1.1, 5); m.grid("roof", [[(q * np.sin(u), y, q * np.cos(u)) for u in t] for q, y in ((r + 1.1, -.4), (r * .5, .5), (.2, .9))]); m.grid("roof", [[(q * np.sin(u), y - .06, q * np.cos(u)) for u in t] for q, y in ((r + 1.1, -.4), (r * .5, .5), (.2, .9))], turn=True)
    return m
def ruin(kind, seed):
    """The same jar once time runs on again: what is left of it stands, burnt out, and its shards have come down round it."""
    m = Facets(); g = np.random.default_rng(seed); prof = smooth(JARS[kind], 3); H = prof[-1][1]; rows = np.linspace(0, len(prof) - 1, 8).astype(int)
    for i, (a, b) in enumerate(zip(rows, rows[1:])):
        n = 9; off = seed * .7
        for k in range(n):
            a0, a1 = off + TAU * k / n, off + TAU * (k + 1) / n; am = (a0 + a1) / 2; y = (prof[a][1] + prof[b][1]) / 2; R = width(prof, y); c = np.array([R * np.sin(am), y, R * np.cos(am)]); stands = y < H * (.50 + .30 * np.sin(am * 2 + seed) + .10 * np.sin(am * 5)); t = np.linspace(a0, a1, 5) if stands else np.linspace(a0 + .02, a1 - .02, 5)
            if not stands and g.random() < .35: continue
            P = lambda d: [[((prof[j][0] + d) * np.sin(u), prof[j][1], (prof[j][0] + d) * np.cos(u)) for u in t] for j in range(a, b + 1)]
            out, inn = np.array(P(0.)) - c, np.array(P(-.22)) - c; r = R + g.uniform(.8, 3.6); at_ = m.at(*c) if stands else m.at(r * np.sin(am), .22, r * np.cos(am), turn=g.uniform(-.8, .8), lean=g.uniform(-1.5, 1.5), roll=g.uniform(-1.5, 1.5), size=.8)
            with at_:
                m.grid("", out); m.grid("hot", inn, turn=True)
                for e, f, s in ((out[0], inn[0], True), (out[-1], inn[-1], False)): m.grid("hot", [e, f], turn=not s)
                for e, f, s in ((out[:, 0], inn[:, 0], False), (out[:, -1], inn[:, -1], True)): m.grid("hot", [e, f], turn=not s)
    r = JARS[kind][-1][0]                            # the lid, bent, on the ground
    with m.at(width(prof, 0) + 2.6, .35, -1.2, lean=.2, roll=-.28, size=.8): t = np.linspace(.4, TAU, 26); q = ((r + 1.1, -.4), (r * .5, .5), (.2, .9)); [m.grid("roof", [[(k_ * np.sin(u), y - d, k_ * np.cos(u)) for u in t] for k_, y in q], turn=s) for d, s in ((0, False), (.06, True))]
    return m
def flame(seed, tall, wide, tongues):                # fire that has become hard, like amber: leaning tongues with sharp edges
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(tongues):
        a = TAU * k / tongues + g.uniform(-.3, .3); out = wide * (.0 if k == 0 else g.uniform(.45, 1.)); h = tall * (1. if k == 0 else g.uniform(.4, .85)); r = wide * (.62 if k == 0 else g.uniform(.25, .42)); n = 6; rows = []; tw = g.uniform(-1.4, 1.4); bend = g.uniform(.1, .35) * h
        for t in np.linspace(0, 1, 7): q = r * (np.sin(np.pi * min(1, t * .85 + .22)) ** .8) * (1 - t) ** .45 + .01; u = np.arange(n) * TAU / n + tw * t; lean = out + bend * np.sin(t * 2.6) * (1 if k else .3); rows.append(np.stack([np.sin(a) * lean + q * np.sin(u), 0 * u + h * t, np.cos(a) * lean + q * np.cos(u)], 1))
        m.grid("", rows, True, True)
    return m
def shards(seed):                                    # small pieces and sparks that hang in the air, in a ball 6 m across
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(46):
        d = g.normal(size=3); d /= np.linalg.norm(d); p = d * g.uniform(1, 6); s = g.uniform(.06, .30) * (1.3 - np.linalg.norm(p) / 9)
        with m.at(p[0], p[1] + 3, p[2], turn=g.uniform(0, 6), lean=g.uniform(0, 6)): part = "spark" if k % 3 else ""; q = [(-s, 0, 0), (0, 0, s * .8), (s, 0, 0), (0, 0, -s * .8)]; [m.face(part, q[i], q[(i + 1) % 4], (0, y, 0), out=np.add(q[i], q[(i + 1) % 4]) + np.array([0, y, 0])) for i in range(4) for y in (s * 1.5, -s * 1.5)]
    return m
# ---- what stands about ----------------------------------------------------------------------------------
def pots(seed):                                      # a heap of empty jars
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(7):
        a = k * 2.4; r = .3 + .22 * k; s = g.uniform(.26, .5); fall = k % 3 == 2; prof = smooth([(q * .28, y * .28) for q, y in JARS["abd"[k % 3]][1:]], 2)
        with m.at(r * np.sin(a), s * .85 if fall else 0, r * np.cos(a), turn=a, lean=1.45 if fall else 0, size=s * 1.6): m.turned("" if k % 2 else "b", prof, 14); m.turned("dark", [(prof[-1][0] * .9, prof[-1][1] - .02), (.01, prof[-1][1] - .06)], 14)
    return m
def lamp():                                          # a hook with a jar of light
    m = Facets(); m.tube("wood", [(0, -.3, 0), (0, 2.6, 0), (0, 3.5, .15), (0, 3.75, .7), (0, 3.45, 1.05)], [.11, .10, .08, .06, .04], 7); m.turned("trim", [(.34, 0), (.30, .25), (.14, .4)], 9)
    with m.at(0, 0, 1.05): m.tube("wood", [(0, 3.45, 0), (0, 3.2, 0)], .02, 4); m.turned("lit", [(.10, 2.42), (.27, 2.6), (.30, 2.8), (.18, 3.0)], 10); m.turned("trim", [(.20, 2.98), (.24, 3.06), (.10, 3.22), (.01, 3.24)], 10); m.turned("trim", [(.02, 2.36), (.14, 2.38), (.18, 2.48)], 10)
    return m
def gate():                                          # the way in: an arch of the well's own stones, 7 m wide, that carries a walk with a parapet; the houses on and beside it are ordinary jars, see home_town.gd
    m = Facets(); g = np.random.default_rng(12); W, S, T = 3.5, 2.9, 8.8; half = lambda y: W if y < S else W * np.sqrt(max(0., 1 - ((y - S) / 3.3) ** 2)); y = -.5; row = 0
    while y < T - .01:                               # courses of uneven stones, each leg with its own ends
        h = .84 if y > -.4 else .5; mid = y + h / 2; a, b = half(y) + .45 if y < S + 3.3 else 0., 7.4 - .10 * max(y, 0); off = .55 * (row % 2)
        for s in (-1, 1):
            x = a
            while x < b - .05:
                e = min(b, x + 1.15 + g.uniform(-.2, .25) - (off if x == a else 0)); e = b if b - e < .4 else e; d = g.uniform(-.07, .07); m.box(("", "b", "", "c", "")[int(g.integers(5))], *(sorted((s * (x + .025), s * (e - .025)))), y + .02, y + h - .02, -1.75 + d, 1.75 + d); x = e
        y += h; row += 1
    m.box("dark", -7.0, 7.0, 6.7, T - .1, -1.55, 1.55); [m.box("dark", *sorted((s * 4.1, s * 6.6)), -.5, 7, -1.55, 1.55) for s in (-1, 1)]
    t = np.linspace(0, np.pi, 16)                    # wedges round the opening, every third one glazed
    for k, (u, v) in enumerate(zip(t, t[1:])): u, v = u + .012, v - .012; m.slab("wedge" if k % 3 else "band", [(W * np.cos(q), S + 3.3 * np.sin(q)) for q in (v, u)], [((W + .85) * np.cos(q), S + 4.15 * np.sin(q)) for q in (v, u)], -2.0, 2.0)
    for s in (-1, 1):
        for k in range(3): m.box("wedge" if k != 1 else "band", *sorted((s * W, s * (W + .8 + .15 * (k % 2)))), -.5 if k == 0 else k * .95 + .02, (k + 1) * .95 - .0, -2.0, 2.0)
    for s in (-1, 1):                                # the line of the years, as on the walls of the well
        for z, o in ((1.86, 1), (-1.86, -1)):
            for yy in (7.45, 7.75): x = np.linspace(-6.4, 6.4, 40); w = lambda q: yy + .07 * np.sin(q * 3.1); [m.face("line", (a, w(a) - .045, z), (b, w(b) - .045, z), (b, w(b) + .045, z), (a, w(a) + .045, z), out=(0, 0, o)) for a, b in zip(x, x[1:])] if s == 1 else None
    m.box("wedge", -7.1, 7.1, T, T + .22, -2.15, 2.15)
    for z in (-1.9, 1.9): [m.box("band" if k % 4 == 1 else "", -6.9 + k * 1.16, -6.9 + k * 1.16 + 1.04, T + .22, T + .85 + .10 * (k % 2), z - .2, z + .2) for k in range(12)]
    for x, l in ((-1.7, .7), (0, 1.2), (1.7, .7)):   # three clay bells in the opening
        top = S + 3.3 * np.sqrt(1 - (x / W) ** 2); m.tube("wood", [(x, top + .1, 0), (x, top - l, 0)], .03, 5)
        with m.at(x, top - l - .55, 0): m.turned("bell", smooth([(.36, 0), (.30, .14), (.22, .40), (.06, .58)], 3), 14); m.turned("trim", [(.01, -.26), (.09, -.14), (.06, 0), (.01, .1)], 8)
    return m
def wheel():                                         # the great wheel that lifted water, 9 m high; it has stood still since the water sank below it
    m = Facets(); n = 16
    for z in (-.7, .7): t = np.linspace(0, TAU, 33)[:-1]; [m.grid("wood", [[(q * np.sin(u), 4.8 + q * np.cos(u), z + d) for u in t] for q, d in ((r - .14, -.08), (r + .14, -.08), (r + .14, .08), (r - .14, .08), (r - .14, -.08))], True) for r in (4.2, 2.4)]; [m.tube("wood", [(0, 4.8, z), (4.2 * np.sin(u), 4.8 + 4.2 * np.cos(u), z)], .10, 5) for u in np.arange(8) * TAU / 8]
    for k in range(n):
        u = TAU * k / n
        with m.at(4.35 * np.sin(u), 4.8 + 4.35 * np.cos(u), 0, size=.20): m.turned("", smooth(JARS["a"], 2), 14)
    m.tube("wood", [(0, 4.8, -1.8), (0, 4.8, 1.8)], .24, 9)
    for z in (-1.5, 1.5): [m.tube("wood", [(s * 2.3, -.4, z), (0, 5.2, z)], .20, 6) for s in (-1, 1)]
    m.box("wood", -5.4, -1.0, 8.6, 8.8, -.5, .5); m.box("wood", -5.4, -1.0, 8.8, 9.1, -.5, -.4); m.box("wood", -5.4, -1.0, 8.8, 9.1, .4, .5); [m.tube("wood", [(-4.8, -.4, z), (-4.8, 8.6, z)], .12, 5) for z in (-.4, .4)]; return m
def bucket():                                        # hangs from y = 0
    m = Facets(); m.tube("wood", [(-.42, -.95, 0), (0, 0, 0), (.42, -.95, 0)], .03, 4); m.turned("wood", [(.32, -1.6), (.45, -.9)], 12, True); m.turned("trim", [(.36, -1.45), (.39, -1.42), (.40, -1.33)], 12); m.turned("trim", [(.43, -1.05), (.46, -1.02), (.46, -.93)], 12); m.turned("dark", [(.44, -.95), (.01, -.97)], 12); return m
def stalks(seed):                                    # a bed of dried plants in half a jar, 2 m long
    m = Facets(); g = np.random.default_rng(seed); m.turned("", [(.9, -.2), (1.15, .2), (1.2, .55), (1.05, .6), (.95, .45)], 18); m.turned("earth", [(1.1, .45), (.01, .52)], 16)
    for k in range(13): a = g.uniform(0, TAU); r = g.uniform(.1, .85); h = g.uniform(.5, 1.5); b = g.uniform(-.5, .5, 2); x, z = r * np.sin(a), r * np.cos(a); m.tube("dry", [(x, .4, z), (x + b[0] * .2, .4 + h * .7, z + b[1] * .2), (x + b[0], .4 + h * .8, z + b[1])], [.03, .025, .01], 4); m.face("dry", (x + b[0], .4 + h * .82, z + b[1]), (x + b[0] + .16, .3 + h * .6, z + b[1] + .1), (x + b[0] + .02, .1 + h * .5, z + b[1] + .06), out=(1, .2, 1)); m.face("dry", (x + b[0], .4 + h * .82, z + b[1]), (x + b[0] + .02, .1 + h * .5, z + b[1] + .06), (x + b[0] + .16, .3 + h * .6, z + b[1] + .1), out=(-1, -.2, -1))
    return m
def mast():                                          # holds the corner of a sail that catches dew, 9 m
    m = Facets(); m.tube("wood", [(0, -.6, 0), (.05, 4, 0), (0, 9, 0)], [.22, .17, .10], 7); [m.tube("trim", [(0, y, 0), (0, y + .35, 0)], .23 - .012 * y, 8) for y in (1.2, 4.2, 8.4)]; [m.tube("wood", [(0, 7.6, 0), (2.6 * np.sin(a), 0, 2.6 * np.cos(a))], .025, 4) for a in (1.0, 2.6, 4.3)]; return m
def cistern():                                       # the biggest jar, where the last water is shared out: a tap, a ladder and a long wooden trough
    m = Facets(); prof = smooth([(q * 1.15, y * 1.25) for q, y in JARS["c"]]); m.turned("", prof, 40); m.turned("band", [(width(prof, 3) + .03, 3), (width(prof, 3.3) + .06, 3.3), (width(prof, 3.6) + .03, 3.6)], 40); m.turned("dark", [(2.5, 5.3), (.01, 5.2)], 20)
    for k in range(10): m.box("wood", -4.9 - .0, -4.4, .5 * k, .5 * k + .08, 1.6, 2.3)
    [m.tube("wood", [(-4.65, -.2, z), (-4.65, 5.6, z)], .06, 5) for z in (1.6, 2.3)]; R = width(prof, 1.6); m.tube("trim", [(0, 1.6, R - .3), (0, 1.6, R + .7), (0, 1.35, R + .8)], .14, 8); m.box("trim", -.35, .35, 1.86, 1.96, R + .35, R + .45); m.box("wood", -.45, .45, .0, .1, R + .2, R + 6); [m.box("wood", *sorted((s * .45, s * .37)), .1, .6, R + .2, R + 6) for s in (-1, 1)]; m.box("dark", -.37, .37, .1, .16, R + .3, R + 5.9); return m
def rock(seed):                                      # a worn stone, 2 m across at size 1
    m = Facets(); g = np.random.default_rng(seed); f = g.uniform(0, TAU, 5); m.turned("", [(.9, -.5), (1.05, .1), (.95, .55), (.6, .95), (.02, 1.1)], 11, True, lambda t, i: 1 + .16 * np.sin(2 * t + f[0] + i * .7) + .10 * np.sin(5 * t + f[1] - i)); return m

def beam(): m = Facets(); m.box("", -.5, .5, -.5, .5, -.5, .5); return m      # 1 m each way; townkit.gd stretches it

BUILT = {"beam": beam, **{f"jar_{k}{i}": (lambda k=k, i=i: jar(k, 11 * i + ord(k))) for k in "abcd" for i in (1, 2)}, "burst_a": lambda: burst("a", 3, 4.6), "burst_b": lambda: burst("b", 8, 5.6), "burst_c": lambda: burst("c", 5, 3.2), "burst_d": lambda: burst("d", 6, 4.2), **{f"ruin_{k}": (lambda k=k, i=i: ruin(k, i)) for i, k in enumerate("abcd", 1)}, "flame_a": lambda: flame(1, 9, 2.3, 8), "flame_b": lambda: flame(2, 5, 1.7, 7), "flame_c": lambda: flame(5, 14, 3.4, 11),
         "shards": lambda: shards(4), "pots_a": lambda: pots(1), "pots_b": lambda: pots(2), "jarlamp": lamp, "gatering": gate, "liftwheel": wheel, "bucket": bucket, "stalks": lambda: stalks(3), "mast": mast, "cistern": cistern, "boulder_a": lambda: rock(1), "boulder_b": lambda: rock(2)}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "home.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

"""Sculpts the small posts of the three factions into godot/showcase/outposts.glb: a hut for the guard, a mast and a wall bracket for the flag, a barrier and a light, each in the faction's own way of building.

Everything faces +Z and stands on y = 0; a bracket hangs on a wall at z = 0. The cloth itself is flag.gdshader, see outposts.gd. The owner asked for flags, guards and small posts in the cities; what they look like is Claude's, open to change.
Usage: python tools/sculpt/outposts.py
"""
import multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT
from facets import Facets, A, bow
from whitecity import ball, door, ring
from academy import arch, pane, star, jewel, arcs, hat, window
TAU = 2 * np.pi

def lintel(m, part, r, w, y0, rise, y1, sharp=False, n=16):
    """The round wall over a doorway: from its arch up to y1."""
    x = w * np.cos(np.linspace(np.pi, 0, n + 1)); low = y0 + (np.sqrt(np.maximum(4 * w * w - (np.abs(x) + w) ** 2, 0)) if sharp else rise * np.sqrt(np.maximum(1 - (x / w) ** 2, 0))); z = np.sqrt(r * r - x * x)
    m.grid(part, [np.stack([x, low, z], 1), np.stack([x, x * 0 + y1, z], 1)])
# ---- the Ascendants: grey steel that grew like a beast, with something hot inside
def claw(m, part, base, tip, r, bend=(0, 0, 0), n=6, rows=8):
    """A horn, fang or spike: thick at its base, pointed at its tip, bent on the way."""
    a, b, c = A(*base), A(*tip), A(*bend); t = np.linspace(0, 1, rows); m.tube(part, [a + (b - a) * u + c * 4 * u * (1 - u) for u in t], [r * (1 - u ** 1.6) + .004 for u in t], n)
def asc_hut():
    """The head of a beast of steel with its mouth open: the guard stands in it."""
    m = Facets(); t = np.linspace(0, 1, 17); span = lambda w, h, z, k=0.: np.stack([-w * np.cos(np.pi * t) * (1 + .10 * np.sin(np.pi * t)), h * np.sin(np.pi * t) ** .72 + k * np.exp(-((t - .5) / .10) ** 2), t * 0 + z], 1)
    bands = [(1.95, 3.30, 1.95), (2.10, 3.42, 1.15), (2.06, 3.25, .30), (1.92, 2.95, -.55), (1.66, 2.50, -1.35), (1.28, 1.90, -2.05)]
    for i, (w, h, z) in enumerate(bands):           # plates over each other, a hot line under each
        f = span(w + .20, h + .24, z + .16, .24); b = span(w - .10, h - .06, z - 1.0, .10); lip = span(w + .02, h + .06, z + .14, .16)
        m.grid("" if i % 2 == 0 else "wall2", [f, (f * .45 + b * .55) + A(0, .05, 0), b], False); m.grid("trim", [lip, f], False, True); m.grid("dark", [b, lip], False)
        if i: g = span(w + .06, h + .07, z + .30, .15); q = span(w + .10, h + .11, z + .44, .17); m.grid("seam", [g, q], False)
    m.grid("", [span(1.42, 2.06, -1.95, .2), span(1.05, 1.55, -2.75, .1), span(.01, .9, -3.25)], False); m.grid("dark", [span(1.24, 1.86, -2.0), span(.01, .9, -2.7)], False)
    # brow, eyes, fangs, horns, spines
    for s in (-1, 1):
        brow = [(s * .16, 3.62, 2.24), (s * .75, 3.66, 2.34), (s * 1.42, 3.22, 2.28), (s * 2.02, 2.42, 2.02)]; t2 = np.linspace(0, 1, 11); q = np.array(brow); k = np.linspace(0, 1, 4); m.tube("trim", np.stack([np.interp(t2, k, q[:, j]) for j in range(3)], 1) + np.stack([0 * t2, .07 * np.sin(t2 * TAU / 2 * 3) ** 2, 0 * t2], 1), .06 + .20 * np.sin(np.pi * np.clip(t2 * .9 + .12, 0, 1)) ** .8, 7)
        for x, y, w in ((.60, 3.36, .34), (1.18, 3.00, .27), (1.62, 2.50, .19)): m.face("seam", (s * (x - w), y + .05, 2.30), (s * x, y + .13, 2.36), (s * (x + w), y - .12, 2.24), (s * x, y - .06, 2.34), out=(0, 0, 1))
        for x, y, l in ((.32, 3.22, .66), (.80, 3.06, .50), (1.24, 2.70, .42), (1.62, 2.18, .34)): claw(m, "bone", (s * x, y, 2.04), (s * x * .98, y - l, 2.20), .11, (0, 0, .05))
        claw(m, "", (s * 1.10, 3.40, 1.2), (s * 2.75, 5.35, -.9), .34, (s * .75, -.25, .1), 7, 12); claw(m, "wall2", (s * 1.85, 2.35, .7), (s * 3.05, 3.05, -.9), .22, (s * .35, -.20, 0), 6)
        claw(m, "trim", (s * 2.05, .0, 2.0), (s * 1.62, .10, 3.35), .34, (s * .30, .40, 0), 6); claw(m, "trim", (s * 2.25, .0, 1.4), (s * 2.75, .05, 2.75), .28, (s * .25, .34, 0), 6)
        m.tube("cord", [(s * 1.5, 2.5, 1.6), (s * 1.9, 1.7, 1.75), (s * 1.75, .9, 1.7), (s * 2.0, .1, 1.5)], .05, 5)
    for i, z in enumerate((1.9, 1.1, .3, -.5, -1.2)): y = (3.70, 3.78, 3.60, 3.28, 2.84)[i]; claw(m, "bone" if i % 2 else "trim", (0, y - .12, z), (0, y + .95 - .1 * i, z - .75), .15, (0, .12, 0), 5)
    ball(m, "core", 0, 1.55, -1.95, .42, 14, 1.2); [claw(m, "wall2", (s * 1.2, y0, -1.9), (s * .42, y1, -1.35), .16, (0, 0, .12)) for s in (-1, 1) for y0, y1 in ((2.3, 2.0), (1.2, 1.5))]
    m.box("dark", -1.95, 1.95, 0, .10, -2.6, 2.0, "d"); return m
def asc_mast():
    """A backbone of steel that stands on four claws, with horns that carry the cloth."""
    m = Facets()
    for i in range(4):
        a = (i + .5) * TAU / 4; claw(m, "trim", (.1 * np.sin(a), .55, .1 * np.cos(a)), (1.05 * np.sin(a), 0, 1.05 * np.cos(a)), .20, (.12 * np.sin(a), .22, .12 * np.cos(a)))
    for i in range(24): y = .4 + i * .30; r = .19 - .0035 * i; m.turned("" if i % 2 else "wall2", [(r * .6, y), (r * 1.15, y + .05), (r * 1.2, y + .15), (r * .6, y + .24)], 7, True); claw(m, "wall2", (0, y + .1, -.1), (0, y + .22, -.42 + .008 * i), .06, rows=3, n=4)
    m.tube("seam", [(0, .4, 0), (0, 7.6, 0)], .10, 6)
    for s in (-1, 1): claw(m, "", (0, 7.15, .12), (s * 1.95, 7.65, .22), .17, (s * .10, -.22, .02), 6, 12); claw(m, "bone", (0, 7.5, 0), (s * .62, 8.75, -.1), .13, (s * .28, -.05, 0))
    ball(m, "core", 0, 7.55, .05, .20, 10); [m.tube("cord", [(x, 7.02 + .10 * abs(x), .2), (x * 1.02, 6.72, .26)], .035, 4) for x in (-1.15, -.6, 0, .6, 1.15)]
    for s in (-1, 1): m.tube("cord", [(s * 1.62, 7.36, .2), (s * 1.66, 6.6, .22)], .025, 4); claw(m, "bone", (s * 1.66, 6.65, .22), (s * 1.70, 6.05, .24), .07)
    return m
def asc_bracket():
    m = Facets(); claw(m, "wall2", (0, -.7, 0), (0, .55, .62), .20, (0, 0, .2)); ball(m, "core", 0, .02, .34, .16, 8)
    for s in (-1, 1): claw(m, "", (0, .05, .3), (s * 1.95, .50, .42), .17, (s * .1, -.2, .02), 6, 12); claw(m, "bone", (0, .3, .3), (s * .62, 1.45, .3), .12, (s * .28, -.05, 0)); claw(m, "trim", (s * .25, -.1, .05), (s * .75, -.75, .1), .12, (s * .1, .1, .1))
    [m.tube("cord", [(x, -.05 + .10 * abs(x), .40), (x * 1.02, -.36, .46)], .035, 4) for x in (-1.15, -.6, 0, .6, 1.15)]; return m
def asc_barrier():
    """Claws set crosswise, chained to each other."""
    m = Facets(); m.tube("wall2", [(-1.7, .62, 0), (1.7, .62, 0)], .10, 6)
    for i, x in enumerate((-1.3, -.65, 0, .65, 1.3)):
        for s in (-1, 1): claw(m, "" if (i + s) % 2 else "trim", (x, 0, -s * .70), (x + .05 * s, 1.55 - .15 * (i % 2), s * .95), .13, (0, .10, 0))
        ball(m, "seam", x + .33 if i < 4 else x, .62, 0, .13, 6)
    return m
def asc_light():
    """A coal held by three claws."""
    m = Facets(); m.turned("dark", [(.42, 0), (.30, .12), (.12, .30), (.10, 1.1), (.22, 1.25), (0, 1.3)], 7, True); ball(m, "core", 0, 1.72, 0, .27, 8, 1.15)
    for i in range(3): a = i * TAU / 3 + .3; u = A(np.sin(a), 0, np.cos(a)); claw(m, "trim", u * .12 + A(0, 1.15, 0), u * .10 + A(0, 2.35, 0), .10, tuple(u * .42)); claw(m, "wall2", u * .1 + A(0, .5, 0), u * .75, .10, tuple(u * .05 + A(0, .15, 0)))
    return m

# ---- the Restorers: white, exact, lit by a doorway of light
def res_hut():
    m = Facets(); n = 32; m.turned("trim", [(2.0, 0), (2.0, .14), (1.86, .14), (1.86, .28), (0, .28)], n); a0 = .62; t = np.linspace(a0, TAU - a0, 29); wall = lambda r, y0, y1, part, turn=False: m.grid(part, [[(r * np.sin(a), y, r * np.cos(a)) for a in t] for y in (y0, y1)], turn=turn)
    wall(1.55, .28, 3.0, ""); wall(1.42, .28, 3.0, "glass", True); wall(1.60, .28, .50, "trim"); wall(1.60, 1.18, 1.24, "line"); m.turned("", [(0, 3.0), (1.62, 3.0), (1.78, 3.08), (1.78, 3.28), (1.62, 3.36)], n); m.turned("glow", [(1.66, 3.34), (1.66, 3.50)], n)
    m.turned("", [(1.66, 3.46), (1.60, 3.74), (1.30, 4.20), (.85, 4.50), (.30, 4.64), (.30, 4.72)], n); m.turned("trim", [(.34, 4.70), (.34, 4.80), (.10, 4.86), (.05, 5.5), (0, 5.52)], 12)
    door(m, "trim", 0, .28, .92, 1.62, 1.12, 1.66, .20, None); door(m, "glow", 0, .28, .60, 1.55, -1.16, -1.10, .10, "sky"); lintel(m, "", 1.56, .92, 1.90, .92, 3.0)      # you see the light at the back of it
    for s in (-1, 1):
        for a in (1.18, 2.05):
            with m.at(turn=s * a): door(m, "trim", 0, 1.35, .30, .75, 1.5, 1.64, .09, None); m.face("glass", *[(x, y, 1.57) for x, y in [(-.3, 1.35)] + bow(0, .3, 2.10, .3, 8) + [(.3, 1.35)]], out=(0, 0, 1))
        m.box("trim", s * 1.9 - .22, s * 1.9 + .22, .0, .62, 1.0, 1.44, "d"); ball(m, "leaf", s * 1.9, .92, 1.22, .36, 10); ball(m, "flower", s * 1.9 + .2, 1.08, 1.46, .07, 5); ball(m, "flower", s * 1.9 - .14, .92, 1.56, .07, 5)
    ring(m, "glow", 1.02, 1.12, 5.06, 5.12, 40); ring(m, "trim", 1.10, 1.24, 5.02, 5.16, 40); return m
def res_mast():
    m = Facets(); m.turned("trim", [(.62, 0), (.62, .16), (.46, .22), (.46, .50), (.20, .62)], 24); m.turned("glow", [(.47, .30), (.48, .33), (.47, .36)], 24); m.turned("", [(.085, .6), (.065, 7.9)], 12); m.turned("trim", [(.12, 3.2), (.12, 3.3)], 12)
    m.box("trim", -1.42, 1.42, 7.20, 7.32, .10, .22); m.box("glow", -1.42, 1.42, 7.16, 7.20, .13, .19); [ball(m, "trim", s * 1.46, 7.26, .16, .10, 8) for s in (-1, 1)]; door(m, "trim", 0, 7.86, .17, .36, -.05, .05, .07); return m
def res_bracket():
    m = Facets(); m.box("trim", -.16, .16, -.55, .35, 0, .10); m.box("", -.06, .06, -.02, .10, .1, .46); m.box("trim", -1.42, 1.42, -.02, .10, .38, .50); m.box("glow", -1.42, 1.42, -.06, -.02, .41, .47); [ball(m, "trim", s * 1.46, .04, .44, .10, 8) for s in (-1, 1)]; door(m, "trim", 0, .20, .15, .30, .12, .22, .06); return m
def res_barrier():
    """Two posts with a wall of light between them."""
    m = Facets(); [_post(m, x) for x in (-1.6, 1.6)]
    [m.box("glow", -1.38, 1.38, y, y + .07, -.035, .035) for y in (.36, .90)]; m.face("veil", (-1.38, .38, 0), (1.38, .38, 0), (1.38, .92, 0), (-1.38, .92, 0), out=(0, 0, 1)); return m
def _post(m, x):
    with m.at(x): m.turned("trim", [(.30, 0), (.30, .10), (.21, .16)], 18); m.turned("", [(.20, .14), (.20, .98)], 18); m.turned("glow", [(.21, .98), (.21, 1.04)], 18); m.turned("trim", [(.22, 1.04), (.20, 1.14), (.12, 1.22), (0, 1.25)], 18)
def res_light():
    m = Facets(); m.turned("trim", [(.32, 0), (.32, .12), (.16, .22), (.07, .34), (.06, 2.7), (.13, 2.78)], 16); door(m, "trim", 0, 2.78, .22, .42, -.10, .10, .08); return m

# ---- the Concord: a small tower under a wizard's hat, light on loan from the stars
def con_hut():
    m = Facets(); m.turned("stone", [(1.95, 0), (1.95, .16), (1.75, .16), (1.75, .32), (0, .32)], 24); a0 = .60; t = np.linspace(a0, TAU - a0, 27)
    for r, y0, y1, part, turn in ((1.45, .32, 3.1, "", False), (1.32, .32, 3.1, "wood", True), (1.50, 1.05, 1.13, "gold", False), (1.52, .32, .56, "stone", False)): m.grid(part, [[(r * (1 + .06 * (y > 3)) * np.sin(a), y, r * (1 + .06 * (y > 3)) * np.cos(a)) for a in t] for y in (y0, y1)], turn=turn)
    arch(m, "gold", 0, .32, .86, 1.20, 1.02, 1.62, .16); m.turned("gold", [(1.50, 3.02), (1.62, 3.10), (1.62, 3.20), (1.50, 3.24)], 24); arch(m, "glow", 0, .32, .5, 1.25, -1.12, -1.06, .07); pane(m, "sky", 0, .32, .5, 1.25, -1.09); lintel(m, "", 1.46, .86, 1.52, 0, 3.1, True)
    for a in (1.25, -1.25, 2.2, -2.2):
        with m.at(turn=a): arch(m, "gold", 0, 1.45, .26, .50, 1.38, 1.56, .08); pane(m, "lit", 0, 1.45, .26, .50, 1.49)
    hat(m, "roof", 1.62, 3.5, .36, .9, y=3.45); jewel(m, "glow", 0, 3.42, 1.95, .34)
    g = np.random.default_rng(4)                    # books that nobody put back
    for s in (-1, 1):
        y = 0
        for k in range(5 if s > 0 else 3): h = g.uniform(.13, .20); w = g.uniform(.30, .40); _tome(m, s * 2.15 + g.uniform(-.05, .05), y, 1.15, g.uniform(-.5, .5), w, h, "b%d" % (1 + (k * 2 + (s > 0)) % 5)); y += h
        m.tube("cord", [(s * 2.15, y, 1.15), (s * 2.15, y + .16, 1.15)], .06, 6); ball(m, "glow", s * 2.15, y + .25, 1.15, .07, 6, 1.6)
    return m
def _tome(m, x, y, z, turn, w, h, part):
    with m.at(x, y, z, turn): m.box(part, -w, w, 0, h * .18, -w * .72, w * .72); m.box(part, -w, w, h * .82, h, -w * .72, w * .72); m.box(part, -w, -w * .92, 0, h, -w * .72, w * .72); m.box("page", -w * .92, w * .94, h * .18, h * .82, -w * .66, w * .66)
def con_mast():
    """A mage's staff, taller than a house: a broken halo on top, and the star in it."""
    m = Facets(); m.turned("stone", [(.62, 0), (.62, .16), (.44, .20), (.40, .46), (.18, .60)], 8, True); m.turned("wood", [(.10, .55), (.085, 3.6), (.075, 7.4)], 10); [m.turned("gold", [(.10, y), (.17, y + .05), (.17, y + .11), (.10, y + .16)], 10) for y in (.7, 3.3, 6.7, 7.35)]
    with m.at(0, 8.35, 0): arcs(m, .82, .055); star(m, "glow", 0, 0, 0, .52, .2)
    m.tube("gold", [(-1.52, 7.42, .16), (-.8, 7.18, .16), (0, 7.10, .16), (.8, 7.18, .16), (1.52, 7.42, .16)], [.03, .055, .07, .055, .03], 8); [star(m, "gold", s * 1.56, 7.50, .16, .16, .3) for s in (-1, 1)]; [m.tube("gold", [(x, 7.12 + .10 * abs(x) ** 2, .16), (x, 7.0, .16)], .02, 4) for x in (-1.2, -.6, 0, .6, 1.2)]
    [m.tube("cord", [(s * 1.44, 7.36, .16), (s * 1.44, 6.5, .16)], .018, 4) for s in (-1, 1)]; [star(m, "glow", s * 1.44, 6.36, .16, .16) for s in (-1, 1)]; return m
def con_bracket():
    m = Facets(); m.tube("gold", [(0, -.6, .02), (0, -.35, .3), (0, .05, .42)], [.03, .06, .06], 8); m.tube("gold", [(-1.52, .42, .44), (-.8, .18, .44), (0, .10, .44), (.8, .18, .44), (1.52, .42, .44)], [.03, .055, .07, .055, .03], 8); [star(m, "gold", s * 1.56, .50, .44, .16, .3) for s in (-1, 1)]
    with m.at(0, .85, .44): arcs(m, .52, .04); star(m, "glow", 0, 0, 0, .34, .2)
    [m.tube("cord", [(s * 1.44, .36, .44), (s * 1.44, -.5, .44)], .018, 4) for s in (-1, 1)]; [star(m, "glow", s * 1.44, -.64, .44, .16) for s in (-1, 1)]; return m
def con_barrier():
    """An open book that floats, with a chain of stars to each side: it asks who you are."""
    m = Facets()
    for s in (-1, 1):
        x = s * 1.65
        with m.at(x): m.turned("stone", [(.30, 0), (.30, .12), (.16, .18)], 8, True); m.turned("wood", [(.06, .15), (.05, 1.25)], 8); star(m, "gold", 0, 1.42, 0, .20, .3)
        p = [(x * (1 - u) + s * .52 * u, 1.18 - .34 * 4 * u * (1 - u) * .8 - .06 * u, .0) for u in np.linspace(0, 1, 9)]; m.tube("gold", p, .014, 4); [star(m, "glow", *q, .09, .3) for q in p[1:-1:2]]
        page = lambda d, o: [[(s * u * .60, 1.02 + .16 * np.sin(u * 2.6) + d - v * .42, o + v * .50 - .25) for u in np.linspace(0, 1, 7)] for v in (1, 0)]
        for q, part, k in ((page(.05, 0), "page", 1), (page(-.01, 0), "b2", 1), (page(.0, 0), "b2", -1)): m.grid(part, q, turn=(s * k) < 0)
        for r in range(5): v = .16 + r * .16; m.grid("line", [[(s * u * .60, 1.056 + .16 * np.sin(u * 2.6) + .012 - w * .42, w * .50 - .25) for u in np.linspace(.16, .80 - .12 * (r % 2), 5)] for w in (v + .045, v)], turn=s < 0)
    star(m, "glow", 0, 1.62, 0, .17, .3); return m
def con_light():
    """A star in a lantern without a lamp post: it floats over a stack of books."""
    m = Facets(); y = 0
    for k in range(4): _tome(m, .03 * (-1) ** k, y, 0, .5 * k, .36 - .03 * k, .17, "b%d" % (1 + k)); y += .17
    with m.at(0, 1.85, 0): arcs(m, .40, .03); jewel(m, "glow", 0, 0, 0, .27)
    [star(m, "gold", .30 * np.sin(a), 1.1 + .1 * i, .30 * np.cos(a), .07, .3) for i, a in enumerate((0, 2.1, 4.2))]; return m

BUILT = {f.__name__: f for f in (asc_hut, asc_mast, asc_bracket, asc_barrier, asc_light, res_hut, res_mast, res_bracket, res_barrier, res_light, con_hut, con_mast, con_bracket, con_barrier, con_light)}
def one(job): return BUILT[job]().done("post_" + job)
if __name__ == "__main__":
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap(one, BUILT) for k, v in d.items()}
    print({j: sum(len(v[2]) for k, v in made.items() if k == "post_" + j or k.startswith("post_" + j + "_")) for j in BUILT}); write_scenery(OUT / "outposts.glb", made); print(sorted({k.split("_", 3)[-1] if k.count("_") > 2 else "" for k in made}))

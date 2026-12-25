"""Sculpts the Restorers' city into godot/showcase/whitecity.glb: neighbourhoods of the old world, spotless, on round plates that walk on giant legs; and the ruins they tread on.

Everything faces +Z and stands on y = 0. The owner asked on 24 December 2026 for "a white city that walks": perfect streets and gardens on legs that crush what lies below. The rest is Claude's, open to change.
Usage: python tools/sculpt/whitecity.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A, bow
TAU = 2 * np.pi

def ring(m, part, r0, r1, y0, y1, n, off=0.): m.turned(part, [(r0, y0), (r1, y0), (r1, y1), (r0, y1), (r0, y0)], n, True, off=off)
def ball(m, part, x, y, z, r, n=10, k=1.):
    with m.at(x, y, z): m.turned(part, [(r * np.sin(t), -r * k * np.cos(t)) for t in np.linspace(0, np.pi, n // 2 + 2)], n)
def door(m, part, x, y, w, h, z0, z1, thick=.3, back="glow"):
    """Their mark: a doorway, w half as wide as it, with a light in it."""
    lo = [(x - w, y)] + bow(x, w, y + h, w, 8) + [(x + w, y)]; hi = [(x - w - thick, y)] + bow(x, w + thick, y + h, w + thick, 8) + [(x + w + thick, y)]; m.slab(part, lo, hi, z0, z1)
    if back: m.face(back, *[(a, b, (z0 + z1) / 2) for a, b in lo], out=(0, 0, 1)); m.face(back, *[(a, b, (z0 + z1) / 2 - .05) for a, b in lo], out=(0, 0, -1))

# ---- what carries it
def deck(r, n=48):
    """A plate: streets on y = 0, an arcade of lit gates round its edge, and the machine under it."""
    m = Facets(); m.turned("deck", [(r, 0), (0, 0)], n); m.turned("", [(r * .93, -8.6), (r * .985, -8.2), (r, -7.4)], n); m.turned("", [(r, -1.9), (r + .9, -1.5), (r + .9, .0), (r + .5, .35), (r - .7, .35), (r - .7, 0)], n, True); m.turned("dark", [(r * .95, -7.6), (r * .95, -1.7)], n)
    k = round(TAU * r / 6.4)
    for i in range(k):
        with m.at(turn=i * TAU / k): w = TAU * r / k / 2 - .02; q = [(-1.9, -7.5)] + bow(0, 1.9, -4.9, 1.9, 6) + [(1.9, -7.5)]; o = [(-w, -7.5), (-w, -4.0)] + [(-w + 2 * w * t, -1.8) for t in np.linspace(.12, .88, 5)] + [(w, -4.0), (w, -7.5)]; m.slab("", q, o, r - .7, r, False); m.box("glow", -1.4, 1.4, -7.4, -3.6, r * .95 + .02, r * .95 + .1, "bdulr") if i % 3 else m.box("lamp", -1.4, 1.4, -7.4, -3.6, r * .95 + .02, r * .95 + .1, "bdulr")
    # below: a bowl of plates, bands of light, a ring of teeth and the eye it sees the ground with
    m.turned("", [(r * .60, -r * .30), (r * .80, -r * .21), (r * .93, -8.6)], n); m.turned("glow", [(r * .57, -r * .305), (r * .60, -r * .30)], n); m.turned("dark", [(r * .40, -r * .34), (r * .57, -r * .29)], n); m.turned("", [(r * .20, -r * .44), (r * .34, -r * .40), (r * .42, -r * .33)], n); m.turned("line", [(r * .805, -r * .2115), (r * .82, -r * .2055)], n)
    for i in range(24):
        with m.at(turn=i * TAU / 24): m.box("metal", -r * .030, r * .030, -r * .36, -r * .27, r * .40, r * .50, "u")
        if i % 2 == 0:
            with m.at(turn=(i + .5) * TAU / 24): m.grid("line", [[(x, y, z) for x in (-r * .006, r * .006)] for y, z in ((-r * .303, r * .61), (-r * .213, r * .81), (-9.0, r * .935))])
    m.turned("dark", [(0, -r * .47), (r * .12, -r * .47), (r * .20, -r * .44)], n); m.turned("glow", [(0, -r * .53), (r * .06, -r * .51), (r * .10, -r * .47)], 24); return m
def spindle(m, l, r0, r1, r2, part="", n=10):
    q = np.linspace(0, 1, 9); w = np.interp(q, (0, .28, 1), (r0, r1, r2)); m.turned(part, [(0, l * .02)] + [(a, l * (.02 + .96 * t)) for a, t in zip(w, q)] + [(0, l * .98)], n)
def thigh():                                         # 60 m from the hip up to the knee
    m = Facets(); spindle(m, 60, 3.0, 4.4, 2.8); m.turned("metal", [(1.6, -2), (1.6, 62)], 8); ball(m, "metal", 0, 0, 0, 4.6, 14); [ring(m, "line", 2, r, y, y + .7, 10) for y, r in ((8, 4.15), (50, 3.55))]; [m.box("glow", *sorted((s * 3.4, s * 4.5)), 12, 28, -.4, .4) for s in (-1, 1)]; return m
def shin():                                          # 150 m from the knee down to the foot, drawn upwards
    m = Facets(); ball(m, "metal", 0, 0, 0, 4.8, 14)
    with m.at(0, 3, 0): spindle(m, 72, 2.4, 5.6, 2.6)
    with m.at(0, 82, 0): spindle(m, 50, 2.2, 3.7, 2.0)
    m.turned("metal", [(1.5, 0), (1.5, 132)], 8); m.turned("glow", [(1.7, 75), (1.7, 82)], 8); [ring(m, "line", 1.5, r, y, y + .9, 10) for y, r in ((12, 4.6), (66, 3.5), (88, 3.3), (124, 2.7))]; [m.box("glow", *sorted((s * 4.2, s * 5.7)), 16, 36, -.5, .5) for s in (-1, 1)]
    m.tube("", [(0, -2, 0), (0, -14, 1.5), (0, -34, 6)], [3.6, 2.8, .1], 8); return m
def foot():                                          # a round shoe; its sole is y = 0
    m = Facets(); m.turned("", [(10.5, 0), (10.8, 1.8), (9.6, 2.4), (8.4, 6.5), (5.0, 11.5), (3.4, 13), (2.6, 20)], 20); m.turned("glow", [(9.5, 2.45), (9.2, 3.1)], 20); ball(m, "metal", 0, 20, 0, 3.6, 14)
    m.turned("metal", [(0, .5), (7.4, .5), (8.2, .02), (10.5, .02)], 20); m.turned("glow", [(0, .3), (3.0, .3), (3.0, .5)], 20)      # the sole
    for i in range(12):                                # toes, like the keys of a piano
        with m.at(turn=i * TAU / 12): m.box("metal" if i % 3 else "glow", -.9, .9, .5, 2.9, 9.7, 11.6 if i % 3 else 11.2)
    ring(m, "line", 3, 7.0, 8.6, 9.3, 20); ring(m, "line", 2, 4.4, 12.6, 13.2, 20)
    return m

# ---- the streets: every house the same, every hedge cut
def front(m, w, y, h, z, n, seed=0, box=True, arch=False):
    for i in range(n):
        x = -w + (i + .5) * 2 * w / n; a = min(.62, w / n * .55); y0 = y + h * .24; y1 = y + h * .80
        if arch: door(m, "trim", x, y0, a, y1 - y0 - a, z - .1, z + .14, .16, None); m.face("lit" if (i * 7 + seed * 3) % 5 < 2 else "glass", *([(x - a, y0, z + .03)] + [(p, q, z + .03) for p, q in bow(x, a, y1 - a, a, 6)] + [(x + a, y0, z + .03)]), out=(0, 0, 1))
        else: m.box("trim", x - a - .15, x + a + .15, y0 - .15, y1 + .18, z, z + .12, "b"); m.box("lit" if (i * 7 + seed * 3) % 5 < 2 else "glass", x - a, x + a, y0, y1, z + .12, z + .15, "bdulr"); m.box("trim", x - .04, x + .04, y0, y1, z + .15, z + .19, "b"); m.box("trim", x - a, x + a, (y0 + y1) / 2 - .04, (y0 + y1) / 2 + .04, z + .15, z + .19, "b"); [m.box("shut", *sorted((x + s * (a + .17), x + s * (a * 1.75 + .15))), y0 - .05, y1 + .08, z, z + .10, "b") for s in (-1, 1)]
        if box: m.box("trim", x - a, x + a, y0 - .45, y0 - .15, z + .1, z + .52, "b"); [ball(m, "flower" if k % 2 else "leaf", x + (k - 1) * a * .62, y0 - .04, z + .32, .24, 6) for k in range(3)]
def house(seed, w=4.2, d=5.0, floors=3, roof="mansard"):
    """A town house of the old world, whiter than it ever was."""
    m = Facets(); f = 3.5; y = .5; m.box("trim", -w, w, 0, y, -d, d + .08, "d"); m.box("", -w, w, y, y + f * floors, -d, d, "d"); [m.box("trim", s * w - .28, s * w + .28, y, y + f * floors, d - .3, d + .14, "bd") for s in (-1, 1)]
    dx = (-w * .5, 0, w * .5)[seed % 3]; m.box("trim", dx - 1.2, dx + 1.2, 0, .32, d, d + 1.5, "bd"); m.box("trim", dx - 1.2, dx + 1.2, .32, .5, d, d + .9, "bd"); door(m, "trim", dx, y, .72, 1.55, d - .1, d + .30, .24, None); m.face("shut", *([(dx - .72, y, d + .06)] + [(p, q, d + .06) for p, q in bow(dx, .72, y + 1.55, .72, 6)] + [(dx + .72, y, d + .06)]), out=(0, 0, 1)); ball(m, "glow", dx, y + 1.72, d + .10, .20, 8)
    for x in [x for x in (-w * .58, 0, w * .58) if abs(x - dx) > 1.6]: m.box("trim", x - .95, x + .95, y + .75, y + 2.85, d, d + .14, "b"); m.box("lit", x - .78, x + .78, y + .92, y + 2.68, d + .14, d + .17, "bdulr"); m.box("trim", x - .04, x + .04, y + .9, y + 2.7, d + .17, d + .21, "b"); m.box("trim", x - .9, x + .9, y + .3, y + .75, d, d + .5, "b"); [ball(m, "leaf" if k % 2 else "flower", x - .6 + k * .4, y + .85, d + .3, .24, 6) for k in range(4)]
    for k in range(1, floors): m.box("trim", -w - .06, w + .06, y + f * k - .14, y + f * k + .10, d - .1, d + .24, "b"); front(m, w - .5, y + f * k, f, d, 3, seed + k, k == 1, k == floors - 1 and seed % 2)
    m.box("trim", -w - .3, w + .3, y + f * floors, y + f * floors + .45, -d - .3, d + .42); top = y + f * floors + .45
    if roof == "mansard":
        P = [[(sx * (w + .1 - i), top + yy, sz * (d + .2 - i)) for sx, sz in ((-1, 1), (1, 1), (1, -1), (-1, -1))] for i, yy in ((0, 0), (.9, 3.0), (1.3, 3.25))]; m.grid("roof", P, True, True); m.face("roof", *P[-1], out=(0, 1, 0))
        for x in (-w * .5, w * .5): door(m, "trim", x, top + .5, .55, .9, d - .7, d + .05, .22, None); m.face("lit", (x - .55, top + .5, d - .1), (x + .55, top + .5, d - .1), *[(p, q, d - .1) for p, q in bow(x, .55, top + 1.4, .55, 6)[::-1]], out=(0, 0, 1))
    else:
        h = w * 1.05; m.face("", (-w, top, d), (w, top, d), (0, top + h, d), out=(0, 0, 1)); m.face("", (-w, top, -d), (w, top, -d), (0, top + h, -d), out=(0, 0, -1)); [m.face("roof", (s * (w + .4), top - .4, d + .5), (s * (w + .4), top - .4, -d - .5), (0, top + h + .1, -d - .5), (0, top + h + .1, d + .5), out=(s, 1, 0)) for s in (-1, 1)]; door(m, "trim", 0, top + h * .22, .5, .7, d - .1, d + .12, .2, "lit")
    for s in (-1, 1): m.box("", s * (w - .8) - .4, s * (w - .8) + .4, top + 1, top + 4.6, -d * .3 - .4, -d * .3 + .4, "d"); m.box("trim", s * (w - .8) - .52, s * (w - .8) + .52, top + 4.6, top + 4.9, -d * .3 - .52, -d * .3 + .52)
    return m
def villa():
    """A house with a garden, a hedge and a white fence: there are dozens, and each is this one."""
    m = house(1, 4.0, 3.6, 2, "gable"); m.box("lawn", -7.4, 7.4, 0, .16, -5.4, 10.4, "d"); m.box("path", -.9, .9, .1, .2, 3.6, 10.4, "db"); y = .16
    for x in np.arange(-7.2, 7.3, .6):
        if abs(x) > 1.0: m.box("trim", x - .11, x + .11, y, y + 1.05, 10.1, 10.2, "d")
    for a, b in ((-7.3, -1.0), (1.0, 7.3)): [m.box("trim", a, b, y + h, y + h + .1, 10.05, 10.12) for h in (.3, .75)]
    for s in (-1, 1): m.box("leaf", *sorted((s * 7.4, s * 6.7)), 0, 1.5, -5.4, 9.9, "d"); tree(m, s * 4.8, 7.2, .8); ball(m, "leaf", s * 2.2, .7, 4.7, .75, 8)
    return m
def tree(m, x=0, z=0, k=1.):
    with m.at(x, 0, z, size=k): m.turned("trim", [(.95, 0), (1.05, .7), (.9, .75), (.0, .7)], 10); m.turned("bark", [(.17, .6), (.13, 3.1)], 6); ball(m, "leaf", 0, 4.3, 0, 1.55, 12); ball(m, "leaf", 0, 6.35, 0, .95, 10)
def topiary(kind):
    m = Facets()
    if kind == "a": tree(m)
    elif kind == "b": m.turned("trim", [(1.1, 0), (1.1, .5), (0, .5)], 10); m.turned("leaf", [(1.2, .5), (1.35, 1.2), (.9, 4.5), (.35, 8.0), (0, 9)], 10)
    else:                                            # a hedge cut into their mark
        door(m, "leaf", 0, 0, 1.5, 2.6, -.7, .7, 1.0, None); m.box("trim", -2.7, 2.7, 0, .35, -.9, .9, "d"); ball(m, "glow", 0, 2.9, 0, .35, 8)
    return m
def hedge(): m = Facets(); m.box("leaf", -2, 2, 0, 1.5, -.55, .55, "d"); m.box("leaf", -2.05, 2.05, 1.5, 1.75, -.65, .65, "d"); return m
def lamp():
    m = Facets(); m.turned("metal", [(.36, 0), (.36, .3), (.16, .6), (.09, 1.2), (.08, 4.3), (.2, 4.4), (0, 4.45)], 8); door(m, "trim", 0, 4.4, .36, .45, -.12, .12, .13, None); ball(m, "glow", 0, 4.85, 0, .24, 8); return m
def bench(): m = Facets(); m.box("trim", -1.1, 1.1, .45, .55, -.28, .28); m.box("trim", -1.1, 1.1, .7, 1.1, -.34, -.27); [m.box("metal", s * .9 - .06, s * .9 + .06, 0, .7, -.28, .24, "d") for s in (-1, 1)]; return m
def fountain():
    m = Facets(); m.turned("", [(5.4, 0), (5.7, .3), (5.5, 1.0), (4.9, 1.0), (4.8, .5)], 24); m.turned("water", [(4.85, .75), (0, .75)], 24); m.turned("", [(.9, .5), (.5, 1.2), (.45, 2.6), (2.3, 3.1), (2.5, 3.4), (2.2, 3.35), (0, 3.2)], 16); m.turned("water", [(2.2, 3.38), (0, 3.38)], 16); m.turned("", [(.35, 3.3), (.25, 4.6), (1.1, 5.0), (1.15, 5.2), (0, 5.1)], 12); m.turned("fall", [(3.0, .8), (2.75, 2.6), (2.45, 3.42)], 16); m.turned("fall", [(1.5, 3.4), (1.3, 4.7), (1.1, 5.24)], 12); ball(m, "glow", 0, 5.9, 0, .5, 10); return m
def tram():
    m = Facets(); w, l = 1.35, 5.6; P = lambda k, y: [(x * k, y, z * k) for x, z in ((-w, -l + 1), (-w * .6, -l), (w * .6, -l), (w, -l + 1), (w, l - 1), (w * .6, l), (-w * .6, l), (-w, l - 1))]
    m.grid("", [P(.96, .5), P(1, .8), P(1, 1.7)][::1], True, True, True); m.grid("lit", [P(.99, 1.7), P(.99, 2.9)], True, True, True); m.grid("", [P(1, 2.9), P(1.02, 3.2), P(.8, 3.6)], True, True, True); m.face("", *P(.8, 3.6), out=(0, 1, 0)); m.box("line", -w - .03, w + .03, 1.25, 1.4, -l + 1, l - 1); [m.box("trim", s * w - .05, s * w + .05, 1.7, 2.9, z - .1, z + .1) for s in (-1, 1) for z in np.linspace(-l + 1, l - 1, 7)]; m.box("glow", -w * .8, w * .8, .25, .42, -l + .8, l - .8); ball(m, "glow", 0, 2.2, l + .02, .22, 8); return m
def arcade():                                        # 8 m wide: a piece of the colonnade round the square
    m = Facets(); door(m, "", 0, 0, 2.7, 4.6, -.8, .8, .6, None); m.box("trim", -4, 4, 8.3, 8.9, -1.1, 1.1); m.box("", -4, 4, 7.4, 8.3, -.8, .8, "du"); [m.slab("", [(s * 3.3, 4.6), (s * 3.3, 7.0)][::s], [(s * 4, 4.6), (s * 4, 7.4)][::s], -.8, .8, False) for s in ()]
    for s in (-1, 1): m.box("", *sorted((s * 3.3, s * 4)), 0, 7.4, -.8, .8, "d"); m.box("trim", s * 3.35 - .75, s * 3.35 + .75, 0, .6, -1.05, 1.05, "d"); m.box("trim", s * 3.35 - .7, s * 3.35 + .7, 4.4, 4.75, -1.0, 1.0)
    m.turned("", [(.5, 8.9), (.3, 9.4), (.7, 9.9), (.7, 10.4), (0, 10.9)], 8); q = bow(0, 3.3, 4.6, 3.3, 8); m.slab("", q, [(x, 7.95) for x, _ in q], -.7, .7, False); return m
def spire(h, w, seed):
    """A tower: doorways upon doorways, each narrower than the one below."""
    m = Facets(); y = 0; k = 0; r = w
    while y < h * .80:
        t = max(5.0, r * 1.5); m.box("", -r, r, y, y + t, -r * .8, r * .8, "d"); m.box("trim", -r - .35, r + .35, y + t - .5, y + t, -r * .8 - .35, r * .8 + .35)
        for a, z, u in ((0, r * .8, r), (np.pi, r * .8, r), (np.pi / 2, r, r * .8), (-np.pi / 2, r, r * .8)):
            with m.at(turn=a):
                n = 3 if u > 4 else 2
                for i in range(n): x = -u + (i + .5) * 2 * u / n; b = u / n * .56; door(m, "trim", x, y + .9, b, max(.6, t - 2.4 - b), z - .05, z + .16, .22, None); m.face(["lit", "glass", "glass", "glow"][(i * 5 + k * 3 + seed + int(a * 2)) % 4], *([(x - b, y + .9, z + .03)] + [(p, q, z + .03) for p, q in bow(x, b, y + .9 + max(.6, t - 2.4 - b), b, 6)] + [(x + b, y + .9, z + .03)]), out=(0, 0, 1))
        y += t; r *= .90; k += 1
    door(m, "", 0, y, r * .62, h * .10, -r * .4, r * .4, r * .34, None); ball(m, "glow", 0, y + h * .075, 0, r * .42, 12); m.turned("metal", [(.25, y + h * .10 + r), (.04, y + h * .10 + r + h * .16)], 6); return m
def gate():                                          # the doorway into the city, 40 m high
    m = Facets(); door(m, "", 0, 0, 9, 18, -2.6, 2.6, 4.2, None); door(m, "line", 0, 0, 13.2, 18, -2.0, 2.0, .5, None); door(m, "glow", 0, 0, 8.75, 18, -.25, .25, .25, None)
    for s in (-1, 1): m.box("trim", s * 11.1 - 3, s * 11.1 + 3, 0, 2, -3.6, 3.6, "d"); m.box("trim", s * 11.1 - 2.6, s * 11.1 + 2.6, 17, 18.2, -3.1, 3.1); [m.box("line", s * 11.1 - 1.3, s * 11.1 + 1.3, y, y + 2.4, 2.6, 2.75, "b") for y in (4, 8, 12)]
    m.turned("", [(1.6, 31), (1.0, 33), (2.4, 34.5), (0, 36)], 10); ball(m, "glow", 0, 38, 0, 1.7, 12); m.turned("metal", [(.4, 36), (.2, 46)], 6); return m
def halo(r=70, n=24):                                # a ring of gates that keeps the weather fine
    m = Facets(); ring(m, "", r - 3.2, r + 3.2, -.9, .9, 72); ring(m, "glow", r - 3.6, r - 3.2, -.5, .5, 72); ring(m, "line", r + 3.2, r + 3.5, -.3, .3, 72)
    for i in range(n):
        k = 1.6 if i % 6 == 0 else 1.
        with m.at(r * np.sin(i * TAU / n), .8, r * np.cos(i * TAU / n), i * TAU / n, size=k): door(m, "", 0, 0, 2.2, 4.2, -.7, .7, .9, None); ball(m, "glow", 0, 3.4, 0, .9, 10)
    return m

# ---- the one house that has its colours
def home():
    """The general's own house, as it was on the day the children left."""
    m = Facets(); w, d = 4.6, 3.8; m.box("stone", -w - .2, w + .2, 0, .5, -d - .2, d + .2, "d"); m.box("cream", -w, w, .5, 7, -d, d, "d"); h = 4.6
    for s in (1, -1): m.face("cream", (-w, 7, s * d), (w, 7, s * d), (0, 7 + h, s * d), out=(0, 0, s)); m.tiled("red", (s * -(w + .7) if s < 0 else w + .7, 6.5, d + .7) if s > 0 else (-w - .7, 6.5, -d - .7), (w + .7, 6.5, -d - .7) if s > 0 else (-w - .7, 6.5, d + .7), (-s * (w + .7), h + .7, 0), .55, .8, .10)
    m.box("wood", -1, 1, .5, 3.0, d, d + .1, "bd"); m.box("stone", -1.4, 1.4, 0, .3, d, d + 1.8, "d"); m.box("gold", .55, .75, 1.6, 1.8, d + .1, d + .25)
    for x, y in ((-2.9, 1.5), (2.9, 1.5), (-2.4, 4.6), (2.4, 4.6)): m.box("green", x - 1.0, x + 1.0, y - .1, y + 1.7, d, d + .1, "b"); m.box("warm", x - .62, x + .62, y, y + 1.6, d + .1, d + .14, "b"); m.box("cream", x - .04, x + .04, y, y + 1.6, d + .14, d + .2); m.box("cream", x - .62, x + .62, y + .75, y + .83, d + .14, d + .2); m.box("wood", x - .8, x + .8, y - .5, y - .1, d, d + .5, "b"); [ball(m, "red" if k % 2 else "gold", x - .6 + .4 * k, y, d + .28, .22, 6) for k in range(4)]
    for s in (-1, 1):
        with m.at(turn=s * np.pi / 2): [(m.box("green", x - .95, x + .95, y - .1, y + 1.6, w, w + .1, "b"), m.box("warm", x - .6, x + .6, y, y + 1.5, w + .1, w + .14, "b")) for x in (-1.7, 1.7) for y in (1.5, 4.6)]
    m.box("brick", 2.2, 3.3, 8, 12.4, -1.4, -.3, "d"); m.box("stone", 2.05, 3.45, 12.4, 12.8, -1.55, -.15)
    m.turned("grass", [(15.5, 0), (15.2, .12), (0, .14)], 32); m.box("dirt", -1.0, 1.0, .1, .2, 3.8, 15.2, "d")
    m.tube("wood", [(-9.5, 0, 3), (-9.3, 3, 3.1), (-9.7, 5.6, 2.8), (-9.4, 8, 3)], [.75, .5, .42, .2], 8); m.tube("wood", [(-9.6, 5, 2.9), (-7.6, 5.9, 4.0), (-5.6, 6.1, 5.0)], [.34, .24, .12], 6); [ball(m, "tree" if i % 3 else "tree2", -9.4 + x, y, 3 + z, r, 10) for i, (x, y, z, r) in enumerate(((0, 9.2, 0, 2.6), (2.0, 8.0, 1.0, 1.9), (-2.1, 8.2, .4, 2.0), (.3, 8.0, -2.0, 2.0), (.2, 7.6, 2.2, 1.7), (.6, 10.8, -.3, 1.7)))]
    for x in (-7.2, -6.2): m.tube("rope", [(x, 5.95, 4.5), (x, 1.0, 4.6)], .04, 4)      # the swing
    m.box("red", -7.45, -5.95, .9, 1.02, 4.3, 4.9); ball(m, "red", 4.6, .62, 8.4, .5, 12); ring_at(m, "cream", 4.6, .62, 8.4, .505)
    with m.at(7.6, .15, 6.2, .5): m.box("gold", -.55, .55, .35, .8, -.9, .9); [m.box("red", *sorted((s * .55, s * .75)), .0, .5, z - .25, z + .25) for s in (-1, 1) for z in (-.6, .6)]; m.tube("wood", [(0, .5, .9), (0, 1.1, 1.9)], .05, 4)      # a cart
    for k in range(9): x = -7.5 + 1.0 * (k % 5) + (10.4 if k > 4 else 0); m.tube("green", [(x, 0, 11.5), (x, 1.0, 11.5)], .06, 4); ball(m, ["gold", "red", "flowerc"][k % 3], x, 1.15, 11.5, .3, 8)
    [m.tube("rope", [(8.5, 0, z), (8.5, 2.6, z)], .07, 5) for z in (-5, 1)]; m.tube("rope", [(8.5, 2.5, -5), (8.5, 2.3, -2), (8.5, 2.5, 1)], .03, 4); [m.box(p, 8.48, 8.54, 2.35 - l, 2.38, z - .45, z + .45) for p, z, l in (("red", -4.0, 1.0), ("sky", -2.6, .8), ("gold", -1.4, .8), ("green", -.2, 1.1))]; return m
def ring_at(m, part, x, y, z, r):
    with m.at(x, y, z, roll=.5): ring(m, part, r * .9, r * 1.02, -.09, .09, 12)
def dome(r=17):                                      # glass over it, on ribs
    m = Facets(); P = [(r * np.cos(t), .2 + r * np.sin(t)) for t in np.linspace(0, np.pi / 2, 9)]; m.turned("pane", P, 32); m.turned("", [(r + 1.0, -.2), (r + 1.0, .7), (r - .3, .9), (r - .3, 0)], 32, True); m.turned("glow", [(r + 1.02, .2), (r + 1.02, .4)], 32)
    for i in range(12): a = i * TAU / 12; m.tube("metal", [(q * np.sin(a), y, q * np.cos(a)) for q, y in P], .14, 5)
    ring(m, "metal", r * .70, r * .73, r * .705, r * .725, 32); m.turned("", [(1.6, r - .1), (1.4, r + .7), (.4, r + 1.2), (.5, r + 1.8), (0, r + 2.2)], 12); return m

# ---- below: what is left of the world, and what a foot leaves behind
def ruin(seed, w, d, h):
    """An empty block of the old world, broken off on top, its floors open to the wind."""
    m = Facets(); g = np.random.default_rng(seed); n = round(h / 3.6); cut = lambda x, z: h * (.70 + .30 * np.sin(x * .5 + seed) * np.cos(z * .4 + seed * 2)) + g.uniform(-2, 2)
    for y in range(n):
        k = 1 if y < n * .62 else 1 - .55 * (y - n * .62) / (n * .38 + .01); a = -w; b = -w + 2 * w * k; m.box("floor", a, b, y * 3.6 + 3.2, y * 3.6 + 3.6, -d, d)
        for x in np.arange(-w, b - .5, 3.0):
            for s in (-1, 1):
                if g.random() < .86: m.box("", x, x + .9, y * 3.6, y * 3.6 + 3.2, s * d - .25, s * d + .25, "ud")
                if g.random() < .55: m.box("", x + .9, min(x + 3.0, b), y * 3.6, y * 3.6 + g.uniform(.8, 1.5), s * d - .2, s * d + .2, "d")
        for z in np.arange(-d, d - .5, 3.0):
            for x in (a, b):
                if g.random() < .8: m.box("", x - .25, x + .25, y * 3.6, y * 3.6 + 3.2, z, z + .9, "ud")
        m.box("dark", a + .6, b - .6, y * 3.6, y * 3.6 + 3.2, -d + 1.6, d - 1.6, "ud")
    for _ in range(9): x, z = g.uniform(-w, w), g.choice([-d, d]); m.tube("rust", [(x, n * 3.6 * g.uniform(.6, .95), z), (x + g.uniform(-2, 2), n * 3.6 + g.uniform(0, 3), z + g.uniform(-2, 2))], .10, 4)
    for _ in range(14):
        with m.at(g.uniform(-w - 6, w + 6), g.uniform(-.6, .8), g.choice([-1, 1]) * (d + g.uniform(1, 6)), g.uniform(0, 6), g.uniform(-.6, .6), g.uniform(-.6, .6)): m.box("", -g.uniform(.6, 2.6), g.uniform(.6, 2.6), -.4, .5, -g.uniform(.5, 1.8), g.uniform(.5, 1.8))
    return m
def rubble(seed):
    m = Facets(); g = np.random.default_rng(seed)
    for _ in range(26):
        a, q = g.uniform(0, 6.28), 11 * g.uniform(.2, 1) ** .7
        with m.at(q * np.sin(a), g.uniform(-.4, 1.4), q * np.cos(a), g.uniform(0, 6), g.uniform(-.9, .9), g.uniform(-.9, .9)): m.box("" if g.random() < .7 else "floor", -g.uniform(.6, 3.2), g.uniform(.6, 3.2), -.4, .4, -g.uniform(.5, 2.2), g.uniform(.5, 2.2))
    for _ in range(7): a, q = g.uniform(0, 6.28), g.uniform(3, 10); m.tube("rust", [(q * np.sin(a), 0, q * np.cos(a)), (q * np.sin(a) + g.uniform(-2, 2), g.uniform(2, 5), q * np.cos(a) + g.uniform(-2, 2))], .12, 4)
    return m
def patch():                                         # where a foot stood, the ground is as it was: white stone, lawn, a lamp, a bench
    m = Facets(); m.turned("", [(11.0, -.5), (11.0, .35), (10.2, .45)], 28, True); m.turned("deck", [(10.2, .40), (0, .42)], 28); m.turned("lawn", [(8.6, .42), (8.6, .60), (3.6, .62)], 28)
    m.box("deck", -1.2, 1.2, .5, .68, -9, 9, "d"); tree(m, -5.6, 0, .9); tree(m, 5.6, 0, .9)
    for k, (part, v, n, t) in enumerate((p[8:] if p != "lampost" else p, *q) for p, q in lamp().done("lampost").items()): m.add(["metal", "trim", "glow"][k], v + A(2.4, .6, 2.4), n, t)
    return m

BUILT = {"deck": lambda: deck(50), "thigh": thigh, "shin": shin, "foot": foot, "house_a": lambda: house(0), "house_b": lambda: house(1, 4.2, 5, 4), "house_c": lambda: house(2, 4.2, 5, 3, "gable"), "villa": villa, "topiary_a": lambda: topiary("a"), "topiary_b": lambda: topiary("b"), "topiary_c": lambda: topiary("c"), "hedge": hedge, "lamp": lamp, "bench": bench, "fountain": fountain, "tram": tram,
         "arcade": arcade, "spire_a": lambda: spire(74, 7.5, 1), "spire_b": lambda: spire(52, 6.0, 2), "spire_c": lambda: spire(96, 8.5, 5), "gate": gate, "halo": halo, "home": home, "dome": dome, "ruin_a": lambda: ruin(1, 9, 7, 34), "ruin_b": lambda: ruin(2, 13, 6, 22), "ruin_c": lambda: ruin(3, 7, 7, 52), "rubble": lambda: rubble(4), "patch": patch}
def one(job): return BUILT[job]().done("res_" + job)
if __name__ == "__main__":
    path = OUT / "whitecity.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    of = lambda k: max((j for j in BUILT if k == "res_" + j or k.startswith("res_" + j + "_")), key=len); count = {}
    for k, v in made.items(): count[of(k)] = count.get(of(k), 0) + len(v[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if of(k) not in jobs}; write_scenery(path, {**old, **made})
    print(sorted({k[len("res_" + of(k)):] for k in {**old, **made}}))

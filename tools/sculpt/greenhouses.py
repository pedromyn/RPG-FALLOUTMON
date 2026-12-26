"""Sculpts the hollow of the greenhouses into godot/showcase/greens.glb: glass bells as big as hills, each with a weather of its own, plants that grow downwards, rain that hangs in the air, and the Seed.

What the owner decided: the Seed gives the hero magic, and the hero fetches it for the home village. The rest is Claude's proposal.
Everything faces +Z and stands on y = 0; what grows from a ceiling hangs below y = 0. Usage: python tools/sculpt/greenhouses.py [name ...]
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, unit
from home import smooth, width
TAU = 2 * np.pi
BELL = smooth([(24, 0), (24.4, 6), (23.6, 13), (20.6, 20), (14.6, 26), (7.4, 29.4), (1.6, 30.4)], 4)
DOOR = .19                                           # half the angle of the way in, 8 m high

def leaf(m, part, base, go, long, wide, droop=.3, up=(0, 1, 0), n=5):
    """A leaf with a fold down its middle, seen from both sides."""
    go = unit(np.array(go, float)); side = unit(np.cross(go, up)); top = np.cross(side, go); base = np.array(base, float); t = np.linspace(0, 1, n); mid = [base + go * long * k - np.array(up, float) * droop * long * k * k for k in t]; w = wide * np.sin(np.pi * np.clip(t * .92 + .06, 0, 1)) ** .8
    L_, R_ = [p - side * a + top * a * .35 for p, a in zip(mid, w)], [p + side * a + top * a * .35 for p, a in zip(mid, w)]
    for turn in (False, True): m.grid(part, np.stack([np.array(L_), np.array(mid), np.array(R_)], 1), turn=turn)
def ball(m, part, c, r, flat=.7, n=11, seed=0):      # a mass of leaves: lumpy, with a jagged skirt
    g = np.random.default_rng(seed); f = g.uniform(0, TAU, 3); wave = lambda t, i: 1 + .10 * np.sin(5 * t + f[0] + i * 1.3) + .07 * np.sin(9 * t + f[1])
    with m.at(*c): m.turned(part, [(r * np.sin(a) + .001, -r * flat * np.cos(a)) for a in np.linspace(.02, np.pi - .02, 8)], n * 2, False, wave)

# ---- the bells ------------------------------------------------------------------------------------------
def cloche(broken=False, out=0):
    """out: at which twelfth of the ring there is a second door, through which the path goes on. 0: none."""
    m = Facets(); n = 48; P = np.array([[(r * np.sin(a), y, r * np.cos(a)) for a in np.arange(n + 1) * TAU / n] for r, y in BELL]); at_ = lambda a, y: (width(BELL, y) * np.sin(a), y, width(BELL, y) * np.cos(a)); doors = [0.] + ([out * TAU / 12] if out else [])
    for i in range(len(P) - 1):
        for j in range(n):
            a = (j + .5) * TAU / n; y = (BELL[i][1] + BELL[i + 1][1]) / 2
            if y < 8.2 and any(abs((a - d + np.pi) % TAU - np.pi) < DOOR + .02 for d in doors) or broken and y > 24 and (j * 7 + i * 3) % 48 < 26: continue
            m.grid("glass", P[i:i + 2, j:j + 2])
    for k in range(12):
        a = (k + .5) * TAU / 12; m.tube("rib", [at_(a, y) for y in np.r_[np.linspace(-.6, 26, 12), 29, 30.2]], [.34] * 8 + [.30, .27, .24, .22, .20, .18], 7)
    for y, r in ((8.4, .26), (17., .24), (25., .20)): m.tube("rib", [at_(a, y) for a in np.linspace(0, TAU, 61)], r, 6)
    for d, e in zip(doors, doors[1:] + [TAU]): ring = np.linspace(d + DOOR + .02, e - DOOR - .02, 49 if not out else 27); m.grid("foot", [[(q * np.sin(a), y, q * np.cos(a)) for a in ring] for q, y in ((25.6, -.8), (25.6, .9), (25.1, 1.2), (23.6, 1.2), (23.2, .8), (23.2, -.8))])
    arch = [at_(-DOOR, 0)] + [(24.7 * np.sin(DOOR * np.sin(b)), 5.2 + 3.4 * np.cos(b), 24.7 * np.cos(DOOR * np.sin(b))) for b in np.linspace(-np.pi / 2, np.pi / 2, 13)] + [at_(DOOR, 0)]
    for d in doors:
        c, s = np.cos(d), np.sin(d); turn = lambda p: (p[0] * c + p[2] * s, p[1], p[2] * c - p[0] * s)
        m.tube("foot", [turn((p[0], p[1], p[2] + .1)) for p in arch], .62, 9); m.tube("rib", [turn((p[0] * 1.13, p[1] * 1.05, p[2] + .5)) for p in arch], .16, 6)
    if not broken: m.turned("rib", smooth([(2.6, 29.9), (2.9, 30.5), (1.5, 31.1), (1.0, 32.0), (1.9, 33.2), (2.1, 34.2), (1.3, 35.3), (.05, 35.7)], 3), 20)
    return m
# ---- what grows downwards -------------------------------------------------------------------------------
def hanging(seed, long=8.):                          # a stem from the ceiling with pairs of leaves, and a flower like a bell that opens towards the ground
    m = Facets(); g = np.random.default_rng(seed); w = lambda y: np.array([.5 * np.sin(y * .7 + seed), -y, .5 * np.cos(y * .55 + seed)]) - np.array([.5 * np.sin(seed), 0, .5 * np.cos(seed)]); m.tube("", [w(y) for y in np.linspace(0, long, 10)], np.linspace(.17, .07, 10), 6)
    for k in range(8): y = .5 + (long - 1.4) * k / 8; a = k * 2.0 + seed; [leaf(m, "leaf", w(y), (np.sin(a + s), -.15, np.cos(a + s)), 1.7 - .10 * k, .42 - .02 * k, .42) for s in (0, np.pi)]
    e = w(long)
    with m.at(*e):
        m.turned("leaf", [(.42, -.35), (.30, -.05), (.05, .12)], 10)
        for k in range(6): a = k * TAU / 6; t = np.linspace(0, 1, 6); r = .26 + .95 * t ** 1.8; y = -.15 - 1.5 * np.sin(t * 1.9) / np.sin(1.9) * .95 ; W = np.array([.16, .42, .52, .46, .26, .02]); q = [[((r_ * np.sin(a) + s * w_ * np.cos(a)), y_, r_ * np.cos(a) - s * w_ * np.sin(a)) for s in (-1, 0, 1)] for r_, y_, w_ in zip(r, y, W)]; m.grid("bloom", q); m.grid("bloom", q, turn=True)
        m.tube("heart", [(0, -.2, 0), (0, -1.7, 0)], [.05, .05], 5); m.turned("heart", [(.01, -2.1), (.20, -1.9), (.16, -1.7), (.01, -1.55)], 9)
    return m
def curtain(seed):                                   # strings of round leaves
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(7):
        x, z = g.uniform(-1.6, 1.6, 2); l = g.uniform(4, 10); m.tube("", [(x, 0, z), (x + .2, -l / 2, z), (x, -l, z)], .035, 4)
        for y in np.arange(.5, l, .46): a = g.uniform(0, TAU); leaf(m, "leaf", (x, -y, z), (np.sin(a), -.6, np.cos(a)), .52, .23, .1, n=4)
    return m
def tree(seed, long, grand=False):                   # a tree upside down: its roots hold the ceiling, its crown hangs above the ground
    m = Facets(); g = np.random.default_rng(seed); k = long / 14.; r = (1.9 if grand else 1.0) * k; at_ = lambda y: np.array([.5 * k * np.sin(y / long * 3.0 + seed), -y, .5 * k * np.cos(y / long * 2.4)]); m.tube("", [at_(y) for y in np.linspace(-.6, long * .8, 9)], [r * 1.5, r * 1.15, r, r * .95, r * .9, r * .86, r * .8, r * .7, r * .55], 14)
    for i in range(11 if grand else 7):              # roots along the glass
        a = TAU * i / (11 if grand else 7) + g.uniform(-.2, .2); l = g.uniform(4.5, 7.5) * k; q = [(np.sin(a + .25 * np.sin(t * 5 + i)) * l * t, -1.2 * r * (1 - t) ** 2 - (.055 * (l * t) ** 2 / k if grand else .03 * (l * t) ** 2 / k), np.cos(a + .25 * np.sin(t * 5 + i)) * l * t) for t in np.linspace(.04, 1, 8)]; m.tube("", q, np.linspace(r * .55, r * .05, 8), 7)
    for i in range(12 if grand else 8):              # branches, and what hangs on them
        a = i * 2.4 + seed; y0 = long * (.38 + .44 * i / 12 if grand else .42 + .38 * i / 8); l = (g.uniform(5.0, 7.5) if i % 2 else g.uniform(3.4, 5.)) * k * (1.1 - .3 * y0 / long); p = at_(y0); d = np.array([np.sin(a), 0, np.cos(a)]); q = [p, p + d * l * .45 + (0, .3 * k, 0), p + d * l * .85 + (0, -.4 * k, 0), p + d * l + (0, -1.5 * k, 0)]; m.tube("", q, [r * .42, r * .30, r * .20, r * .08], 7)
        for u, s in ((q[2], 1.0), (q[3], 1.25), ((q[1] + q[2]) / 2, .8)): ball(m, "crown" if i % 3 else "crown2", u - np.array([0, .7 * k * s, 0]), g.uniform(1.25, 1.75) * k * s, .62, 9, i * 7 + int(s * 10))
        for j in range(5): v = q[3] + np.array([g.uniform(-1, 1), -1.4, g.uniform(-1, 1)]) * k; m.tube("leaf", [v, v - np.array([0, g.uniform(1.2, 3.) * k, 0])], .035 * k, 4); [leaf(m, "crown2", v - np.array([0, t * k, 0]), (np.sin(t * 9), -.8, np.cos(t * 9)), .55 * k, .20 * k, .1, n=4) for t in np.arange(.3, 1.8, .4)]
    ball(m, "crown", at_(long * .86), 2.0 * k, .8, 11, 99) if not grand else None; return m
# ---- what stands on the ground ---------------------------------------------------------------------------
def curl(seed, high):                                # a fern as high as a house, still rolled up
    m = Facets(); t = np.linspace(0, 1, 26); s = np.clip((t - .50) / .50, 0, 1); a = s * 4.1 * np.pi; r = high * .19 * (1 - s) ** 1.0; c = np.array([high * .19, high * .78]); pts = [((c[0] - r_ * np.cos(a_), c[1] + r_ * np.sin(a_), 0) if s_ > 0 else (.5 * np.sin(k * 2 * np.pi) * high * .06, high * .78 * k / .5, 0)) for k, s_, a_, r_ in zip(t, s, a, r)]; m.tube("", pts, np.linspace(high * .040, high * .013, 26), 8)
    for i in range(3, 21):
        p = np.array(pts[i]); o = p - np.array([*c, 0]) if i > 13 else np.array([-1., .2, 0]); [leaf(m, "leaf", p, unit(o) * .55 + np.array([0, .1, z]), high * (.15 - .004 * i), high * .034, .25, n=4) for z in (-1, 1)]
    return m
def bush(seed):
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(6): a = k * 2.4; r = .55 * np.sqrt(k); s = g.uniform(.75, 1.2); ball(m, "" if k % 2 else "b", (r * 1.2 * np.sin(a), s * .55, r * 1.2 * np.cos(a)), s, .8, 8, seed * 10 + k)
    for k in range(7): a = g.uniform(0, TAU); q = (1.5 * np.sin(a), g.uniform(.5, 1.4), 1.5 * np.cos(a)); [leaf(m, "dot", q, (np.sin(a + u), .5, np.cos(a + u)), .30, .12, .2, n=3) for u in np.arange(5) * TAU / 5]
    return m
def grass(seed):
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(16): a, r = g.uniform(0, TAU), g.uniform(0, 1.3); b = g.uniform(0, TAU); leaf(m, "" if k % 3 else "b", (r * np.sin(a), 0, r * np.cos(a)), (.35 * np.sin(b), 1, .35 * np.cos(b)), g.uniform(.6, 1.3), .07, .3, (np.sin(b), 0, np.cos(b)), 4)
    return m
def shroom(seed):                                    # they give light where it is always night
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(4):
        a = k * 2.2; r = 1.5 * k ** .6; h = (4.6, 2.9, 2.0, 1.3)[k]; w = h * .42; x, z = r * np.sin(a), r * np.cos(a); m.tube("", [(x, -.2, z), (x + .15 * h, h * .5, z), (x, h, z)], [h * .075, h * .055, h * .06], 9)
        with m.at(x, h, z, lean=.12): m.turned("cap", smooth([(w * 1.02, -.16 * h), (w * .92, .02 * h), (w * .5, .20 * h), (.02, .25 * h)], 3), 18); m.turned("glow", [(w * .15, -.01 * h), (w * .97, -.155 * h)], 18)
    return m
# ---- weather that stands still ----------------------------------------------------------------------------
def drops(seed):                                     # rain that falls so slowly that it seems to hang: 34 drops in a room of 9 x 12 x 9 m
    m = Facets(); g = np.random.default_rng(seed)
    for _ in range(34):
        s = g.uniform(.07, .19); p = (g.uniform(-4.5, 4.5), g.uniform(.6, 12.5), g.uniform(-4.5, 4.5))
        with m.at(*p): m.turned("", [(.01, -1. * s), (.75 * s, -.6 * s), (.95 * s, 0), (.5 * s, 1.0 * s), (.01, 2.3 * s)], 8)
    return m
def splash(seed):                                    # a drop that has just struck: a crown of water and its rings
    m = Facets(); n = 24; up = lambda t, i: 1 + 0 * t; rows = [[((r + b) * np.sin(a), y * (1 + .55 * np.sin(8 * a) * (y > .3)), (r + b) * np.cos(a)) for a in np.arange(n) * TAU / n] for r, y, b in ((.55, .0, 0), (.50, .25, 0), (.62, .55, .05))]; m.grid("", rows, True); m.grid("", rows, True, turn=True)
    for a in np.arange(8) * TAU / 8 + .2: p = (.78 * np.sin(a), .95 + .12 * np.sin(a * 3), .78 * np.cos(a)); m.tube("", [(p[0], p[1] - .06, p[2]), p, (p[0], p[1] + .06, p[2])], [.02, .055, .02], 5)
    for r in (1.0, 1.5): m.turned("", [(r, .02), (r + .05, .06), (r + .12, .02)], 32)
    return m
def leaves(seed):                                    # leaves on their way from the ground up to the tree
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(30): a, b = g.uniform(0, TAU, 2); leaf(m, "" if k % 3 else "b", g.uniform((-4.5, .2, -4.5), (4.5, 11, 4.5)), (np.sin(a), g.uniform(-.8, .8), np.cos(a)), g.uniform(.35, .62), .15, .3, (np.sin(b) * .5, 1, np.cos(b) * .5), 4)
    return m
def moon():
    m = Facets(); m.turned("", [(2.6 * np.sin(a) + .001, -2.6 * np.cos(a)) for a in np.linspace(.02, np.pi - .02, 14)], 28); return m
# ---- the Seed ---------------------------------------------------------------------------------------------
def seed_():
    """3 m high: a dark husk that has split along seven seams, and the light of something very old inside. Two first leaves already show."""
    m = Facets(); body = smooth([(.02, -1.75), (.42, -1.45), (1.02, -.70), (1.22, .10), (1.0, .85), (.52, 1.42), (.16, 1.75), (.03, 2.0)], 4); m.turned("light", [(r * .93, y) for r, y in body], 40, False, lambda t, i: 1 + .03 * np.sin(6 * t + i * .3))
    for k in range(7):                                # plates of the husk, wound round it like the scales of a bud
        for sgn, lift in ((False, 1.0), (True, .94)):
            rows = []
            for i, (r, y) in enumerate(body):
                t = i / (len(body) - 1); tw = 1.5 * t; half = TAU / 14 * (.54 + .28 * np.sin(np.pi * t)) * (1 if t < .97 else .4); open_ = 1.03 + .16 * np.sin(np.pi * t) ** 3; rows.append([((r * open_ * lift + .03) * np.sin(k * TAU / 7 + tw + u * half) * (1 + .05 * (1 - u * u)), y, (r * open_ * lift + .03) * np.cos(k * TAU / 7 + tw + u * half) * (1 + .05 * (1 - u * u))) for u in np.linspace(-1, 1, 7)])
            m.grid("", rows, turn=sgn)
            if not sgn: m.tube("line", [(p[3][0] * 1.015, p[3][1], p[3][2] * 1.015) for p in rows[3:-3]], .022, 4)
    for s in (-1, 1): leaf(m, "leaf", (0, -1.7, 0), (s, -.9, .25), 1.5, .42, -.35); leaf(m, "leaf", (0, -1.7, 0), (s * .3, -1., -.5), .8, .22, -.2)
    for r, tilt in ((2.3, .35), (2.9, -.25)):         # rings of light that turn round it, one broken
        with m.at(lean=tilt, roll=tilt * .8): m.tube("halo", [(r * np.sin(a), 0, r * np.cos(a)) for a in np.linspace(.3, TAU - (.0 if r < 2.5 else .8), 50)], .05, 6)
    return m
def nest(seed):                                      # reeds pressed flat in a ring by something as big as a house that sleeps here
    m = Facets(); g = np.random.default_rng(seed)
    for k in range(230): a = g.uniform(0, TAU); r = 9 + g.normal() * .9; h = .9 * np.exp(-((r - 9) / 1.1) ** 2); leaf(m, "" if k % 3 else "b", (r * np.sin(a), h * g.uniform(.3, 1), r * np.cos(a)), (np.cos(a) + g.normal() * .25, .12, -np.sin(a) + g.normal() * .25), g.uniform(2, 3.6), .16, .10, n=4)
    m.turned("", [(10.6, -.1), (9.8, .55), (9.0, .75), (8.2, .5), (7.6, -.1)], 48, False, lambda t, i: 1 + .02 * np.sin(17 * t + i)); return m
def beam(): m = Facets(); m.box("", -.5, .5, -.5, .5, -.5, .5); return m

OUT_AT = (3, 10, 2, 10)                               # where the four bells on the path have their second door; green_town.gd knows it too
BUILT = {"beam": beam, "cloche": cloche, **{f"bell{i}": lambda k=k: cloche(False, k) for i, k in enumerate(OUT_AT)}, "clochebig": lambda: cloche(True), "hang_a": lambda: hanging(1), "hang_b": lambda: hanging(2, 6.), "hang_c": lambda: hanging(4, 11.), "curtain": lambda: curtain(1), "tree": lambda: tree(1, 14.), "treebig": lambda: tree(2, 30., True), "curl_a": lambda: curl(1, 8.), "curl_b": lambda: curl(2, 4.5),
         "bush_a": lambda: bush(1), "bush_b": lambda: bush(2), "grass": lambda: grass(1), "shroom": lambda: shroom(1), "drops": lambda: drops(1), "splash": lambda: splash(1), "leaves": lambda: leaves(1), "moon": moon, "seed": seed_, "nest": lambda: nest(1)}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "greens.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, v in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(v[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

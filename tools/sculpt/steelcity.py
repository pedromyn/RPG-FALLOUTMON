"""Sculpts the Ascendants' city into godot/showcase/steelcity.glb: districts that hang in the air on armour plates, towers like claws, stacks and pods, houses for the streets, a gate, horns, lifts and ships.

Everything faces +Z and stands on y = 0. Windows and seams of the steel are drawn by asc_steel.gdshader, so the shapes stay light.
Usage: python tools/sculpt/steelcity.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A
TAU = 2 * np.pi

def ring(m, part, r0, r1, y0, y1, n, off=0.): m.turned(part, [(r0, y0), (r1, y0), (r1, y1), (r0, y1)], n, True, off=off)
def lame(m, part, r, y, a, wide, long, out, thick=.8, keel=1.2):
    """One plate of the armour: it starts at the edge of something round and ends below it in a point, bent outwards like a claw."""
    c, s = np.cos(a), np.sin(a); at = lambda u, d, h: (s * (r + d) + c * u, y + h, c * (r + d) - s * u); rows = []
    for t in np.linspace(0, 1, 6):
        w = wide * (1 - t ** 1.7) * .5 + .02; d = out * np.sin(t * 2.2) ; h = -long * t; rows.append([at(-w, d, h), at(-w * .5, d + keel * .6 * (1 - t), h), at(0, d + keel * (1 - t), h), at(w * .5, d + keel * .6 * (1 - t), h), at(w, d, h), at(0, d - thick, h)])
    m.grid(part, rows[::-1], True, True)

# ---- the districts
def plate(r, n, lames, seed):
    """A district's ground: an armoured shell with a hot core underneath. Its street level is y = 0."""
    m = Facets(); o = np.pi / n
    m.turned("dark", [(0, -r * .42), (r * .20, -r * .40), (r * .34, -r * .30), (r * .60, -r * .20), (r * .86, -r * .09), (r * .97, -1.6)], n, True, off=o)
    ring(m, "", r * .90, r + .4, -3.4, -1.5, n, o); ring(m, "seam", r * .9, r - .1, -1.5, -1.05, n, o); m.turned("", [(r - .2, -1.05), (r + .7, -1.05), (r + .7, .75), (r - .5, .75), (r - .5, 0)], n, True, off=o); m.turned("deck", [(r - .4, 0), (0, 0)], n, True, off=o)
    for k, (q, y, l) in enumerate(((1.0, -2.2, .40), (.80, -r * .11, .34), (.54, -r * .22, .30))):
        c = lames - 4 * k; [lame(m, "" if (i + k) % 3 else "trim", r * q, y, (i + .5 * k) * TAU / c, TAU * r * q / c * 1.12, r * l, r * .10) for i in range(c)]
    m.turned("core", [(0, -r * .47), (r * .13, -r * .45), (r * .16, -r * .39)], n, True, off=o); ring(m, "trim", r * .14, r * .22, -r * .42, -r * .38, n, o)
    return m

# ---- towers, some 60 m high and 14 m wide
def claw(seed, bend=7., h=74.):
    """A blade that bends to its point, with a second one behind it, and a hot line between the two."""
    m = Facets()
    for k, (w, d, top, side, z) in enumerate(((7.2, 3.4, h, 1, 1.9), (5.8, 3.0, h * .76, -1, -2.6))):
        rows = []
        for t in np.linspace(0, 1, 13):
            f = (1 - t ** 2.4) * (1 + .22 * np.sin(t * 3)) + .015; x = side * bend * t ** 2.2; rows.append([(x + w * f * u, top * t, z + d * f * v) for u, v in ((-1, 0), (-.45, -.8), (.45, -.8), (1, 0), (.45, .8), (-.45, .8))])
        m.grid("" if k == 0 else "wall2", rows, True, True, True)
    m.box("seam", -4.4, 4.4, 0, h * .60, -.75, -.25); m.box("dark", -8, 8, 0, 3.2, -5.6, 5.8, "d"); m.box("trim", -8.3, 8.3, 3.2, 3.8, -5.9, 6.1); m.box("lit", -5, 5, .5, 2.8, 5.8, 5.9, "b"); return m
def drums(seed, floors=6):
    """Drums of different width on one neck, each turned a little."""
    m = Facets(); g = np.random.default_rng(seed); y = 0; m.turned("dark", [(3.2, 0), (3.2, floors * 10.)], 8, True)
    for i in range(floors):
        r = g.uniform(5.2, 8.6) * (1 - .05 * i); h = g.uniform(6.5, 10.5); o = g.uniform(0, 1); m.turned("" if i % 2 else "wall2", [(3, y + .9), (r - .9, y + .9), (r, y + 1.8), (r, y + h - .9), (r - 1.2, y + h), (0, y + h)], 8, True, off=o); ring(m, "seam", 3.0, r * .82, y + .25, y + .65, 8, o)
        if i % 2 == 0: ring(m, "trim", r - .5, r + 1.5, y + h * .5 - .3, y + h * .5 + .3, 8, o)
        y += h
    m.turned("trim", [(2.2, y), (1.2, y + 5), (.5, y + 6), (.12, y + 17)], 6, True); return m
def twist(seed, floors=15):
    """Floors like a hand of cards, each turned further than the one below."""
    m = Facets(); m.turned("dark", [(3.4, 0), (3.4, floors * 4.0)], 8, True); m.box("seam", -3.7, -3.3, 0, floors * 4., -.5, .5); m.box("seam", 3.3, 3.7, 0, floors * 4., -.5, .5)
    for i in range(floors):
        w = 7.6 - .22 * i
        with m.at(0, i * 4., 0, i * .115 + seed): m.box("" if i % 3 else "wall2", -w, w, .7, 3.7, -w * .62, w * .62); m.box("trim", -w - .5, w + .5, 3.7, 4.0, -w * .62 - .5, w * .62 + .5)
    with m.at(0, floors * 4., 0, floors * .115 + seed): m.box("dark", -2.4, 2.4, 0, 3, -2, 2, "d"); m.tube("trim", [(1.6, 2, 0), (1.9, 15, 0)], [.35, .06], 5)
    return m
def pods(seed, h=13, w=3):
    """Hundreds of rooms like shells, stuck to one shaft wherever there was space: how most people here live."""
    m = Facets(); g = np.random.default_rng(seed); s = 3.3; m.box("dark", -w * s * .5 - .3, w * s * .5 + .3, 0, h * s + 4, -w * s * .5 - .3, w * s * .5 + .3, "d")
    for t in range(4):
        with m.at(turn=t * TAU / 4):
            for j in range(h):
                for i in range(w):
                    if g.random() < .13: continue
                    x = (i - (w - 1) / 2) * s; y = 3 + j * s; d = w * s * .5 + g.choice([1.6, 2.4, 3.2, 4.4], p=[.3, .3, .25, .15]); z0 = w * s * .5; a, b, c = 1.46, 1.42, .42; part = ["", "", "wall2", "trim", "plum"][g.choice(5, p=[.4, .2, .25, .1, .05])]
                    P = lambda k, z: [(x + k * u, y + k * v, z) for u, v in ((-a, -b + c), (-a + c, -b), (a - c, -b), (a, -b + c), (a, b - c), (a - c, b), (-a + c, b), (-a, b - c))]
                    m.grid(part, [P(1, z0), P(1, d - .4), P(.80, d)], True, True); m.face("dark", *P(.80, d - .02), out=(0, 0, 1)); m.box("lit" if g.random() < .52 else "glass", x - .8, x + .8, y - .55, y + .62, d - .02, d + .05, "b")
                    if g.random() < .16: m.box("trim", x - 1.2, x + 1.2, y - 1.42, y - 1.28, d, d + 1.2, "b"); m.box("rail", x - 1.2, x + 1.2, y - .6, y - .5, d + 1.12, d + 1.2)
    [m.tube("rail", [(g.uniform(-3, 3), h * s + 4, g.uniform(-3, 3))] + [(g.uniform(-3, 3), h * s + g.uniform(8, 15), g.uniform(-3, 3))], .14, 4) for _ in range(4)]; return m
def slabs(seed):
    """Two slabs that lean on each other, with bridges in the gap."""
    m = Facets()
    for s, h, part in ((-1, 66, ""), (1, 52, "wall2")):
        q = lambda y: s * (6.2 - 4.4 * y / 66); r = 2.6; rows = [[(q(y) + u * r, y, v * k) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, k in ((0, 7.5), (h - 9, 6.6), (h, 3.0))]; m.grid(part, rows, True, True, True); m.face(part, *[A(*p) for p in rows[-1]], out=(0, 1, 0)); m.box("trim", s * 6.2 - 3.3, s * 6.2 + 3.3, 0, 1.2, -8.2, 8.2, "d")
        m.box("seam", *sorted((q(h) + s * 2.62, q(h) + s * 2.3)), h - 14, h - 4, -1, 1)
    for y in (12, 23, 33, 42): m.box("trim", -5, 5, y, y + 1.6, -2.4, 2.4); m.box("lit", -4.6, 4.6, y + 1.6, y + 3.6, -2, 2, "ud"); m.box("trim", -5, 5, y + 3.6, y + 4, -2.4, 2.4)
    return m

# ---- streets
def house(seed, w, d, floors):
    """A shop below an awning of armour plates, and rooms stacked on it so that they hang over the street."""
    m = Facets(); g = np.random.default_rng(seed); m.box("wall2", -w, w, 0, 4.6, -d, d - 1.2, "d"); z = d - 1.2
    for k in range(3):
        x0, x1 = -w + .5 + k * (2 * w - 1) / 3 + .25, -w + .5 + (k + 1) * (2 * w - 1) / 3 - .25
        if k == seed % 3: m.box("dark", x0, x1, 0, 3.3, z, z + .1, "bd"); m.box("seam", x0, x1, 3.3, 3.45, z, z + .2, "b")
        else: m.box("lit", x0, x1, 1.0, 3.3, z, z + .1, "bd"); m.box("trim", x0 - .1, x1 + .1, .7, 1.0, z, z + .7, "b"); [m.box("dark", x, x + .4, 1.0, 1.0 + g.uniform(.4, 1.5), z + .1, z + .5, "bd") for x in np.linspace(x0 + .1, x1 - .5, 4)]
    n = max(3, round(w / 1.1))
    for i in range(n):                               # the awning: plates that overlap
        x = -w + (i + .5) * 2 * w / n; b = w / n * 1.15; m.grid("" if i % 2 else "trim", [[(x - b, 4.5, z), (x, 4.9, z), (x + b, 4.5, z)], [(x - b, 3.9, z + 1.7), (x, 4.3, z + 1.8), (x + b, 3.9, z + 1.7)], [(x - .1, 3.2, z + 2.5), (x, 3.3, z + 2.5), (x + .1, 3.2, z + 2.5)]][::-1], flat=True)
    y = 4.6
    for f in range(floors):
        h = 3.6; o = g.uniform(-.8, .8); q = d + g.choice([-.6, .2, .9]); a = w * g.uniform(.80, 1.02); m.box("dark", -w + .6, w - .6, y, y + .4, -d + .3, d - .8); part = ["", "wall2", "", "trim", "plum"][g.choice(5, p=[.35, .3, .2, .1, .05])]; y0, y1, c = y + .4, y + h, .7
        P = lambda k, zz: [(o + u * k, yy, zz) for u, yy in ((-a, y0 + c), (-a + c, y0), (a - c, y0), (a, y0 + c), (a, y1 - c), (a - c, y1), (-a + c, y1), (-a, y1 - c))]
        m.grid(part, [P(1, -d), P(1, q)], True, True); m.face(part, *P(1, q), out=(0, 0, 1)); m.face(part, *P(1, -d), out=(0, 0, -1)); k = max(2, round(a / 1.4))
        for i in range(k): x = o - a + (i + .5) * 2 * a / k; m.box("trim", x - a / k * .72, x + a / k * .72, y0 + .75, y1 - .55, q, q + .16, "b"); m.box("lit" if g.random() < .55 else "glass", x - a / k * .60, x + a / k * .60, y0 + .95, y1 - .75, q + .16, q + .2, "b")
        if g.random() < .5: m.box("rail", o - a * .9, o + a * .9, y0 + .1, y0 + .3, q, q + 1.1, "b"); m.box("rail", o - a * .9, o + a * .9, y0 + 1.1, y0 + 1.2, q + 1.0, q + 1.1)
        y += h
    m.box("dark", -w * .5, w * .2, y, y + 1.6, -d * .5, d * .2, "d"); m.box("rail", w * .4, w * .5, y, y + 4, 0, .1, "d"); m.turned("trim", [(.1, y), (1.1, y + .1), (1.1, y + 1.9), (.7, y + 2.3), (0, y + 2.3)], 8, True); return m
def gate():
    """Ribs of armour over the road, with horns, as if you walked in through a jaw."""
    m = Facets()
    for s in (-1, 1):
        for k in range(4): z = 5 - k * 3.4; e = 1 - .07 * k; m.tube("" if k % 2 else "trim", [(s * 10.5 * e, 0, z), (s * 12.5 * e, 8, z), (s * 11.4 * e, 17, z - .6), (s * 6 * e, 23, z - 1.2), (s * .6, 24.5 * e, z - 1.5)], [2.0, 2.2, 1.9, 1.4, .5], 6); m.tube("seam", [(s * 9.6 * e, 1, z - 1.7), (s * 11.4 * e, 8, z - 1.7), (s * 10.4 * e, 16, z - 2.0), (s * 5.4 * e, 21.6, z - 2.6)], .28, 4)
        m.tube("bone", [(s * 9.4, 20.5, 4.6), (s * 16, 26, 5), (s * 19, 34, 7), (s * 17, 41, 10)], [2.0, 1.8, 1.1, .05], 7); m.tube("bone", [(s * 13.6, 11, 5), (s * 19, 13, 6), (s * 22, 18, 8)], [1.5, 1.1, .05], 6)
        for k in range(5): x = s * (1.2 + 1.9 * k); y = 23 - .16 * (1.2 + 1.9 * k) ** 1.75; m.tube("bone", [(x, y, 5.2), (x, y - 1.8, 5.7), (x * .98, y - 3.6 + .25 * k, 5.4)], [.62, .5, .03], 5)
        m.box("dark", *sorted((s * 8.2, s * 13)), 0, 1.6, -7.5, 7.2, "d")
    return m
def horn():                                          # 40 m, bends towards -Z
    m = Facets(); m.tube("", [(0, -2, 0), (0, 10, 2.2), (0, 22, 1.8), (0, 33, -3), (0, 41, -11)], [3.6, 3.2, 2.4, 1.3, .05], 7); [ring_at(m, y, z, r) for y, z, r in ((4, 1, 3.8), (9, 2, 3.5), (15, 2.3, 3.1))]; return m
def ring_at(m, y, z, r):
    with m.at(0, y, z): ring(m, "trim", r - .8, r + .3, -.5, .5, 7); ring(m, "seam", r - .8, r, .5, .75, 7)
def lamp():
    m = Facets(); m.tube("", [(0, 0, 0), (0, 3.4, -.25), (0, 5.6, .1), (0, 6.6, 1.3)], [.30, .20, .15, .05], 5); m.tube("glow", [(0, 5.5, .35), (0, 6.35, 1.35)], .13, 4); m.box("dark", -.5, .5, 0, .5, -.5, .5, "d"); return m
def lift():                                          # a cabin that climbs in the air
    m = Facets(); m.turned("", [(0, -2.6), (1.5, -1.7), (2.2, -.6), (2.2, -.2)], 8, True); m.turned("lit", [(2.05, -.2), (2.05, 1.5)], 8, True); m.turned("trim", [(2.2, 1.5), (2.3, 1.9), (1.3, 3.0), (.2, 3.5), (0, 5.4)], 8, True); [m.tube("trim", [(2.2 * np.sin(a), -.3, 2.2 * np.cos(a)), (2.2 * np.sin(a), 1.6, 2.2 * np.cos(a))], .10, 4) for a in np.arange(8) * TAU / 8]; ring(m, "seam", .3, 1.2, -2.9, -2.5, 8); return m
def ship():                                          # 22 m long: a shell with wings like jaws
    m = Facets(); rows = [[(w * u, h * v + y, z) for u, v in ((-1, 0), (-.55, .7), (0, 1), (.55, .7), (1, 0), (.5, -.6), (-.5, -.6))] for z, w, h, y in ((-9, 1.0, .7, .3), (-6, 2.7, 1.7, .2), (0, 3.5, 2.2, 0), (6, 2.4, 1.5, -.2), (11, .1, .1, -.7))]; m.grid("", rows, True, True); m.face("seam", *rows[0], out=(0, 0, -1)); m.box("lit", -1.2, 1.2, .9, 1.5, 3.4, 5.4, "bd")
    for s in (-1, 1): m.tube("trim", [(s * 3, 0, -4), (s * 7.4, -.6, -2), (s * 8.6, -1, 5), (s * 5.4, -1.4, 12)], [1.0, 1.1, .8, .04], 5); m.tube("seam", [(s * 6.8, -.5, -3.6), (s * 7.2, -.5, -5.4)], [.5, .3], 5)
    return m
def sign(w, h): m = Facets(); m.box("dark", -w - .15, w + .15, -.15, h + .15, -.18, .0); m.face("holo", (-w, 0, .06), (w, 0, .06), (w, h, .06), (-w, h, .06), out=(0, 0, 1)); m.face("holo", (-w, 0, -.24), (w, 0, -.24), (w, h, -.24), (-w, h, -.24), out=(0, 0, -1)); return m
def shard():                                         # scrap of plate that hangs in the shaft of light and waits to be built in
    m = Facets(); m.turned("", [(0, -1.4), (2.6, -.5), (3.2, .3), (1.4, 1.1), (0, 1.2)], 5, True); return m

BUILT = {"plate_a": lambda: plate(30, 10, 20, 1), "plate_b": lambda: plate(22, 8, 16, 2), "claw_a": lambda: claw(1), "claw_b": lambda: claw(2, -10, 92), "drums_a": lambda: drums(3), "drums_b": lambda: drums(8, 5), "twist_a": lambda: twist(0), "twist_b": lambda: twist(.8, 11), "pods_a": lambda: pods(4), "pods_b": lambda: pods(5, 9, 4), "slabs_a": lambda: slabs(1),
         "house_a": lambda: house(1, 5.2, 4.6, 3), "house_b": lambda: house(2, 6.4, 4.8, 4), "house_c": lambda: house(3, 4.2, 4.4, 5), "house_d": lambda: house(7, 5.8, 5.0, 2), "gate": gate, "horn": horn, "lamp": lamp, "lift": lift, "ship": ship, "holo_a": lambda: sign(1.1, 6), "holo_b": lambda: sign(3.2, 2.2), "shard": shard}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "steelcity.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, v in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(v[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

"""Sculpts Kyoto, the fifth city, into godot/showcase/kyoto.glb: wooden town houses with tiled roofs, red gates, and a pagoda 200 m high that broke in two and was mended with gold.

Everything faces +Z and stands on y = 0.
Usage: python tools/sculpt/kyoto.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A
from frost import torn
TAU = 2 * np.pi

# ---- roofs
def hip(m, w0, d0, y0, w1, d1, y1, lift, wall, col=1., rows=5, ridge=.3, under="wood"):
    """A roof with four sides that swing up at the corners. w, d: half its size, at the eave (0) and at the top (1); wall: how far out the walls below it stand."""
    span = lambda t, a, b: a + (b - a) * t
    def side(w, d, W, D, turn):
        n = max(4, round(2 * w / col)) * 2; u = np.linspace(-1, 1, n + 1); out = []
        for t in np.linspace(0, 1, rows + 1):
            up = np.abs(u) ** 5 * (1 - t) ** 2; x = u * span(t, w, W) * (1 + .05 * up); z = span(t, d, D) * (1 + .05 * up); y = y0 + (y1 - y0) * (.5 * t + .5 * t * t) + lift * up + (np.arange(n + 1) % 2) * col * .16; out.append(np.stack([x, y, z], 1))
        with m.at(turn=turn):
            m.grid("roof", out); e = out[0]; m.grid("roof2", [e - A(0, col * .45, 0), e]); q = e - A(0, col * .45, 0); f = q.copy(); f[:, 0] = u * wall[0 if turn in (0, np.pi) else 1]; f[:, 2] = wall[1 if turn in (0, np.pi) else 0]; f[:, 1] = y0 + (y1 - y0) * .08; m.grid(under, [f, q])
            c = [o[-1] + A(0, ridge * .5, 0) for o in out]; m.tube("roof2", c, [ridge * 1.2] + [ridge] * rows, 6); m.box("gold", c[0][0] - ridge * 1.3, c[0][0] + ridge * 1.3, c[0][1] - ridge * .6, c[0][1] + ridge * 2.2, c[0][2] - ridge * 1.3, c[0][2] + ridge * 1.3)
    side(w0, d0, w1, d1, 0); side(w0, d0, w1, d1, np.pi); side(d0, w0, d1, w1, np.pi / 2); side(d0, w0, d1, w1, -np.pi / 2)
def gable(m, w, d, y, rise, over=.7, side=.45):
    """A roof with two sides, its ridge along X."""
    for t in (0, np.pi):
        with m.at(turn=t): m.tiled("roof", (-w - side, y - rise * over / d, d + over), (w + side, y - rise * over / d, d + over), (0, rise * (1 + over / d), -d - over), .62, 1.3, .12)
    for s in (-1, 1): m.face("", (s * w, y, -d), (s * w, y, d), (s * w, y + rise, 0), out=(s, 0, 0)); [m.face("wood", (s * (w + side), y - rise * over / d - .22, k * (d + over)), (s * (w + side), y - rise * over / d + .05, k * (d + over)), (s * (w + side), y + rise + .05, 0), (s * (w + side), y + rise - .25, 0), out=(s, 0, 0)) for k in (-1, 1)]
    m.box("roof2", -w - side - .1, w + side + .1, y + rise - .05, y + rise + .42, -.2, .2); [m.box("roof2", s * (w + side) - .16, s * (w + side) + .16, y + rise, y + rise + .75, -.3, .3) for s in (-1, 1)]

# ---- houses
def lattice(m, x0, x1, y0, y1, z, gap=.22):
    m.face("glass", (x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z), out=(0, 0, 1)); n = max(2, round((x1 - x0) / gap)); [m.box("wood", x0 + (x1 - x0) * i / n - .035, x0 + (x1 - x0) * i / n + .035, y0, y1, z, z + .09, "bud") for i in range(n + 1)]
    for y in (y0, (y0 + y1) / 2, y1): m.box("wood", x0 - .06, x1 + .06, y - .06, y + .06, z, z + .13, "b")
def machiya(w, d, floors, door, balcony=False, cloth=True):
    m = Facets(); h = 2.9; top = h * floors + .5; m.box("stone", -w - .1, w + .1, -1.5, .3, -d - .1, d + .3); m.box("", -w, w, .3, top, -d, d, "du"); z = d
    for x in np.linspace(-w, w, max(3, round(2 * w / 2.2) + 1)): [m.box("wood", x - .11, x + .11, .3, top, s * d - .1, s * d + .1, "ud") for s in (-1, 1)]
    for y in [.3 + h * i for i in range(1, floors)] + [top]: m.box("wood", -w - .06, w + .06, y - .16, y + .08, -d - .08, d + .08, "ud")
    dx = door * w; m.box("dark", dx - .85, dx + .85, .3, 2.5, z + .01, z + .05, "bd")
    if cloth: [m.face("cloth", (dx - .8 + .56 * i, 1.55, z + .62), (dx - .32 + .56 * i, 1.55, z + .62), (dx - .32 + .56 * i, 2.5, z + .55), (dx - .8 + .56 * i, 2.5, z + .55), out=(0, 0, 1)) for i in range(3)]
    for a, b in ((-w + .15, dx - 1.05), (dx + 1.05, w - .15)):
        if b - a > .6: lattice(m, a, b, .75, 2.5, z + .06)
    m.tiled("roof", (-w - .3, 2.75, d + 1.35), (w + .3, 2.75, d + 1.35), (0, .75, -1.4), .62, .8, .10); [m.box("wood", x - .05, x + .05, 2.62, 2.78, d, d + 1.3) for x in np.linspace(-w, w, 5)]
    for f in range(1, floors):
        y = .3 + h * f + .75
        if balcony: m.box("wood", -w, w, y - .5, y - .36, d, d + 1.0); m.rail(-w + .05, w - .05, y - .36, d, d + .95, .85, .35, "wood"); lattice(m, -w + .3, w - .3, y - .2, y + 1.5, z + .05, .6)
        else: lattice(m, -w * .82, -w * .08, y, y + 1.25, z + .05); lattice(m, w * .08, w * .82, y, y + 1.25, z + .05)
    with m.at(dx + 1.0, 2.05, d + 1.0): m.turned("lamp", [(.10, -.36), (.24, -.22), (.27, 0), (.24, .22), (.10, .36)], 8); m.box("wood", -.10, .10, .34, .42, -.10, .10)
    gable(m, w, d, top, 2.3 + .12 * d); return m
def store():                                         # a white storehouse
    m = Facets(); m.box("stone", -3.2, 3.2, -1.5, .9, -3.7, 3.7); m.box("", -3, 3, .9, 7, -3.5, 3.5, "du"); m.box("dark", -3.05, 3.05, .9, 2.9, -3.55, 3.55, "du"); [m.box("", -3.1, 3.1, 1.3 + .5 * i, 1.38 + .5 * i, -3.6, 3.6, "ud") for i in range(4)]
    m.box("wood", -.9, .9, .9, 3.4, 3.5, 3.72); m.box("", -.6, .6, 4.6, 5.8, 3.5, 3.75); m.box("dark", -.4, .4, 4.75, 5.65, 3.75, 3.8); gable(m, 3, 3.5, 7, 2.6); return m
def sanmon():                                        # the great gate at the end of the street; its road runs along Z
    m = Facets(); m.box("stone", -13, 13, -2, .15, -5, 5)
    for x in (-10.5, -4.6, 4.6, 10.5):
        for z in (-3.4, 0, 3.4):
            with m.at(x, .15, z): m.turned("stone", [(1, 0), (.8, .4), (.0, .4)], 10); m.turned("red", [(.62, .3), (.58, 9)], 10)
    for s in (-1, 1): m.box("", *sorted((s * 5.1, s * 10)), .15, 6.6, -.2, .2); m.box("red", *sorted((s * 4.8, s * 10.4)), 3.2, 3.6, -.3, .3)
    m.box("red", -11.4, 11.4, 6.6, 7.4, -3.8, 3.8); m.box("red", -11.8, 11.8, 8.6, 9.3, -4.4, 4.4); hip(m, 14.5, 7.6, 10, 9.6, 3.2, 12.4, 1.2, (11, 3.8), .8, 3, .22, "red")
    m.box("", -9.6, 9.6, 11.6, 16.6, -3.2, 3.2, "du"); [m.box("red", x - .25, x + .25, 11.6, 16.6, s * 3.2 - .2, s * 3.2 + .2) for x in np.linspace(-9.6, 9.6, 8) for s in (-1, 1)]; [lattice(m, x - 1, x + 1, 13, 15.6, 3.25, .4) for x in np.linspace(-8.2, 8.2, 7)[1::2]]
    m.box("red", -11, 11, 12.1, 12.4, -4.6, 4.6); m.rail(-10.9, 10.9, 12.4, -4.5, 4.5, 1.1, .7, "red"); m.box("red", -10, 10, 16.4, 17.1, -3.6, 3.6); m.box("gold", -1.7, 1.7, 8, 9.9, 4.5, 4.7); hip(m, 15.5, 9, 17.6, 9, .2, 23.4, 1.8, (9.8, 3.4), .8, 5, .3, "red")
    m.box("roof2", -9.6, 9.6, 23.2, 24.2, -.45, .45); [m.tube("gold", [(s * 9.4, 23.6, 0), (s * 10.2, 25, 0), (s * 9.5, 26.2, 0)], [.5, .4, .05], 6) for s in (-1, 1)]; return m
def torii():                                         # 10 m high; the game makes it larger
    m = Facets()
    for s in (-1, 1): m.tube("red", [(s * 3.9, 0, 0), (s * 3.5, 9, 0)], [.52, .42], 12); m.tube("dark", [(s * 3.93, -.6, 0), (s * 3.87, 1.3, 0)], [.62, .58], 12); m.box("red", s * 4.9 - .5, s * 4.9 + .5, 6.75, 7.35, -.2, .2)
    m.box("red", -4.6, 4.6, 6.7, 7.4, -.26, .26); x = np.linspace(-6, 6, 13); y = 8.9 + .75 * np.abs(x / 6) ** 2.6; m.slab("red", list(zip(x * .95, y - .0)), list(zip(x * .97, y + .55)), -.42, .42); m.slab("dark", list(zip(x * .97, y + .55)), list(zip(x * 1.02, y + 1.0)), -.62, .62)
    m.box("dark", -.75, .75, 7.3, 9.0, -.34, .34); m.box("gold", -.55, .55, 7.5, 8.8, -.40, .40); return m
def lantern():
    m = Facets(); m.turned("", [(.62, 0), (.62, .25), (.40, .38), (.24, .5), (.22, 1.5), (.50, 1.72), (.52, 1.9)], 6, True); m.turned("lamp", [(.34, 1.9), (.34, 2.4)], 6, True); [m.box("", .33 * np.sin(a) - .06, .33 * np.sin(a) + .06, 1.88, 2.42, .33 * np.cos(a) - .06, .33 * np.cos(a) + .06) for a in np.arange(6) * TAU / 6]; m.turned("", [(.4, 2.38), (.86, 2.44), (.80, 2.58), (.3, 2.86), (.12, 2.9), (.2, 3.08), (0, 3.32)], 6, True); return m
def bridge():                                        # over a canal 9 m wide, its road along Z
    m = Facets(); z = np.linspace(-7, 7, 15); y = 1.7 * np.cos(z / 7 * np.pi / 2) ** 1.0
    with m.at(turn=np.pi / 2): m.slab("deck", list(zip(z, y - .1)), list(zip(z, y + .12)), -3, 3); [m.slab("red", list(zip(z, y - .5)), list(zip(z, y + .0)), s * 3 - .2, s * 3 + .2) for s in (-1, 1)]; [m.slab("red", list(zip(z, y + h)), list(zip(z, y + h + .16)), s * 3 - .1, s * 3 + .1) for s in (-1, 1) for h in (.55, 1.0)]
    for i in range(0, 15, 2):
        for s in (-1, 1): m.box("red", s * 3 - .14, s * 3 + .14, y[i] - .3, y[i] + 1.3, z[i] - .14, z[i] + .14); m.box("gold", s * 3 - .18, s * 3 + .18, y[i] + 1.3, y[i] + 1.5, z[i] - .18, z[i] + .18)
    return m
def pine():                                          # clipped into clouds
    m = Facets(); g = np.random.default_rng(3); m.tube("wood", [(0, -1, 0), (.5, 1.4, .1), (-.4, 3, 0), (.5, 4.6, -.1), (.1, 6.4, 0)], [.5, .38, .3, .2, .08], 7)
    for x, y, z, r in ((2.4, 2.9, .3, 1.6), (-2.3, 3.8, -.2, 1.7), (.4, 3.9, 1.9, 1.3), (1.9, 5.1, -.6, 1.4), (-1.1, 5.6, .5, 1.3), (.1, 6.8, 0, 1.5)):
        m.tube("wood", [(0, y - 1.1, 0), (x * .7, y - .3, z * .7)], [.16, .08], 5)
        with m.at(x, y, z, g.uniform(0, 6)): k = 1 + g.uniform(-.1, .12, (5, 10)); m.turned("leaf", [(r * .5, -.25), (r, 0), (r * .92, .4), (r * .5, .8), (.02, .92)], 10, False, lambda a, i: k[i])
    return m
def rock(seed):                                      # a stone of the garden, 5 m high
    m = Facets(); g = np.random.default_rng(seed); n = 8; prof = [(2.6, -1), (2.5, .8), (2.1, 2.5), (1.3, 4.3), (.0, 5)]; k = 1 + g.uniform(-.25, .25, (5, n)); k[:, ::3] *= 1.12; sx = g.uniform(.6, .9); lean = g.uniform(-.25, .25)
    rows = [[(r * k[i, j] * np.sin(j * TAU / n) + y * lean, y * (1 + .1 * np.sin(j * 1.7 + seed)) if r else y, r * k[i, j] * sx * np.cos(j * TAU / n)) for j in range(n)] for i, (r, y) in enumerate(prof)]; m.grid("", rows, True, True); m.turned("moss", [(3.4, -.1), (3.1, .35), (2.3, .5)], 14, False, lambda a, i: 1 + .14 * np.sin(a * 3 + seed)); return m
def umbrella(): m = Facets(); m.turned("red", [(2.5, 2.7), (1.3, 3.15), (0, 3.5)], 16, True); m.turned("red", [(0, 3.35), (2.5, 2.62)], 16, True); m.turned("wood", [(.06, 0), (.05, 3.6)], 6); m.box("wood", -1.6, 1.6, .45, .58, .3, 1.5); [m.box("wood", x - .06, x + .06, 0, .45, .4, 1.4) for x in (-1.4, 1.4)]; m.box("cloth", -1.62, 1.62, .58, .62, .5, 1.3); return m
def fence():
    m = Facets(); m.box("stone", -3, 3, -1, .5, -.35, .35); m.box("", -3, 3, .5, 2.3, -.22, .22, "du"); m.box("roof2", -3, 3, 2.76, 2.98, -.12, .12)
    for t in (0, np.pi):
        with m.at(turn=t): m.tiled("roof", (-3, 2.3, .62), (3, 2.3, .62), (0, .5, -.62), .5, .7, .08)
    return m

# ---- the pagoda
TIERS = 5
def tiers():
    y, k = 15., 1.
    for i in range(TIERS): yield i, y, k; y += 37 * k; k *= .86
def great():
    m = Facets()
    for i, (r, y0, y1) in enumerate(((44, -6, 4), (39, 4, 9.5), (34, 9.5, 15))):
        m.box("stone", -r, r, y0, y1, -r, r); m.box("trim", -r - .5, r + .5, y1 - .9, y1 + .15, -r - .5, r + .5)
        for t in range(4):
            with m.at(turn=t * np.pi / 2): m.rail(-r + .5, r - .5, y1, r - .6, r - .5, 1.8, 3.2, "red") if i else None
    for t in range(4):                                # stairs, and the great doors
        with m.at(turn=t * np.pi / 2):
            for i in range(24): m.box("trim", -8, 8, -6, 15 - .625 * i, 34 + .75 * i, 34.8 + .75 * i, "bd")
            [m.box("red", s * 8.6 - .7, s * 8.6 + .7, -4, 16.8 - 15.5 * i / 5, 34 + 3.4 * i, 37.4 + 3.4 * i) for i in range(5) for s in (-1, 1)]
    for i, y, k in tiers():
        b, h = 26 * k, 24 * k; m.box("", -b, b, y, y + h, -b, b, "du"); n = 8 - i // 2
        for t in range(4):
            with m.at(turn=t * np.pi / 2):
                for j in range(n + 1): x = -b + 2 * b * j / n; m.box("red", x - .62 * k, x + .62 * k, y, y + h, b - .3, b + .75 * k, "bud")
                for q in (.0, .32, .62, .90): m.box("red", -b - .8 * k, b + .8 * k, y + h * q, y + h * q + 1.0 * k, b - .2, b + 1.0 * k, "b")
                for f in range(3):
                    for j in range(n):
                        x = -b + 2 * b * (j + .5) / n; u = b / n * .66; y0 = y + h * (.085 + .31 * f); y1 = y0 + h * .175
                        if f == 0 and i == 0 and j in (n // 2 - 1, n // 2): continue
                        m.face("glass", (x - u, y0, b + .06), (x + u, y0, b + .06), (x + u, y1, b + .06), (x - u, y1, b + .06), out=(0, 0, 1)); [m.box("wood", x + u * v - .13, x + u * v + .13, y0, y1, b + .05, b + .3, "bud") for v in (-1, -.5, 0, .5, 1)]; m.box("wood", x - u, x + u, (y0 + y1) / 2 - .13, (y0 + y1) / 2 + .13, b + .05, b + .3, "blr")
                if i == 0: m.box("dark", -5.4, 5.4, y, y + 11, b, b + .3, "bd"); m.box("gold", -6.4, 6.4, y + 11, y + 12.6, b, b + 1.6); [m.box("gold", s * 5.9 - .6, s * 5.9 + .6, y, y + 11, b, b + 1.4) for s in (-1, 1)]
                w = b + 3.6 * k; m.box("red", -w, w, y + h * .30, y + h * .33, b, w); m.rail(-w, w, y + h * .33, w - .3, w - .2, 1.7, 1.7, "red") if i < 4 else None
                for j in range(2 * n + 1): x = -b + b * j / n; m.box("red", x - .5 * k, x + .5 * k, y + h * .93, y + h * 1.02, b, b + 7 * k, "bu"); m.box("gold", x - .55 * k, x + .55 * k, y + h * .925, y + h * 1.025, b + 7 * k, b + 7.4 * k)
                m.box("red", -b - 4 * k, b + 4 * k, y + h * .97, y + h * 1.03, b, b + 4 * k)
        e, top = 43 * k, 17 * k if i < 4 else .8; hip(m, e, e, y + h, top + 6 * k if i < 4 else top, top + 6 * k if i < 4 else top, y + h + (13.5 if i < 4 else 20) * k, 6.5 * k, (b, b), 1.7 * k, 7, .85 * k, "red")
    y += 24 * k + 19 * k                             # the golden spire with its nine rings
    m.turned("gold", [(3.4, y - 1), (3.4, y + 1.2), (2.4, y + 2.6), (.6, y + 4), (.45, y + 30), (0, y + 31)], 12); [m.turned("gold", [(1.9 - .11 * j, y + 6 + 2.1 * j), (2.5 - .13 * j, y + 6.5 + 2.1 * j), (1.9 - .11 * j, y + 7 + 2.1 * j)], 14) for j in range(9)]; m.turned("gold", [(.3, y + 27), (1.6, y + 28.4), (1.1, y + 30), (0, y + 32.5)], 10); return m
def split(p):
    """Where the pagoda broke: above 0 is the piece that slid off."""
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; return .80 * x + .50 * (y - 104) + .18 * z + 5 * np.sin(y * .10 + z * .13) + 2.2 * np.sin(y * .33 + x * .2) + 1.3 * np.sin(z * .5 + y * .6)
def pagoda(): return torn(great(), lambda p: -split(p), 2.2)
def pagodb(): return torn(great(), split, 2.2)
def mend():                                          # the gold between the pieces: the same tower, a little thinner
    m = Facets()
    for i, y, k in tiers():
        for u, a, b in ((24.6, 0, 24), (35, 25.2, 26.4), (28, 26.4, 31), (22, 31, 37)): m.box("", -u * k, u * k, y + a * k, y + b * k, -u * k, u * k)
    return torn(m, lambda p: 11 - np.abs(split(p) - 2), 2.5)

BUILT = {"machi_a": lambda: machiya(2.9, 4, 2, -.45), "machi_b": lambda: machiya(4.4, 4.4, 2, .5), "machi_c": lambda: machiya(3.6, 4.2, 3, 0, True), "machi_d": lambda: machiya(3.4, 3.6, 1, .4, False, False), "store": store, "sanmon": sanmon, "torii": torii, "lantern": lantern, "redbridge": bridge, "pine": pine, "umbrella": umbrella, "fence": fence, "pagoda": pagoda, "pagodb": pagodb, "mend": mend, **{"rock" + c: (lambda i=i: rock(i + 2)) for i, c in enumerate("abc")}}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "kyoto.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

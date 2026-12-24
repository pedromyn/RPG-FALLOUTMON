"""Sculpts the second city of Mercy into godot/showcase/willow.glb: a willow of light 240 m high, the tall timber houses of the lake town that lives among its roots, bridges, boats, and the animals its drops of light turn into.

Everything faces +Z and stands on y = 0. Usage: python tools/sculpt/willow.py [name ...]
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A
TAU = 2 * np.pi

def window(m, x, y, z, w=.55, h=1.3):                # lit, with a frame, a bar and a pointed top
    q = [(x - w, y + h), (x, y + h + w * .9), (x + w, y + h)]; m.slab("lit", [(x - w, y), (x, y), (x + w, y)], q, z, z + .05, False); m.box("trim", x - w - .14, x + w + .14, y - .16, y, z, z + .22, "b"); m.box("trim", x - .05, x + .05, y, y + h + w * .7, z + .04, z + .10, "bud"); m.box("trim", x - w, x + w, y + h * .5, y + h * .5 + .08, z + .04, z + .10, "blr")
    for s in (-1, 1): m.box("trim", *sorted((x + s * w, x + s * (w + .13))), y, y + h, z, z + .14, "bd"); m.slab("trim", [q[0], q[1]] if s < 0 else [q[1], q[2]], [(q[0][0] - .13, q[0][1]), (x, q[1][1] + .16)] if s < 0 else [(x, q[1][1] + .16), (q[2][0] + .13, q[2][1])], z, z + .14, False)
def swept(w, y, h, n=7, lip=.75):                    # a steep gable whose feet curl out: from left to right
    t = np.linspace(-1, 1, 2 * n + 1); a = np.abs(t); return [(k * (w + lip), y + h * (1 - u) ** 1.35 + .30 * max(0, u - .82) * lip * 4) for k, u in zip(t, a)]
def house(seed, w, d, floors, h, cross=False):       # half width, half depth
    m = Facets(); g = np.random.default_rng(seed); y = 0; m.box("stone", -w - .2, w + .2, -3, .6, -d - .2, d + .2, "d"); W, D = w, d
    for f in range(floors):
        y0, y1 = .6 + 3.5 * f, .6 + 3.5 * (f + 1); W, D = w + .38 * f, d + .38 * f; m.box("", -W, W, y0, y1, -D, D, "" if f else "d")
        if f: m.box("trim", -W - .1, W + .1, y0 - .16, y0 + .16, -D - .1, D + .1, "")
        for s in (-1, 1): m.box("trim", *sorted((s * W + s * .08, s * (W - .3))), y0, y1, D - .3, D + .08, "bud"); m.box("trim", *sorted((s * W + s * .08, s * (W - .3))), y0, y1, -D - .08, -D + .3, "ud")
        xs = np.linspace(-W, W, 2 * max(2, round(W / 1.25)) + 1)[1::2]; door = g.integers(len(xs)) if f == 0 else -1
        for i, x in enumerate(xs):
            if i == door: m.slab("door", [(x - .7, .6), (x, .6), (x + .7, .6)], [(x - .7, 2.5), (x, 3.2), (x + .7, 2.5)], D, D + .06, False); [m.box("trim", x + s * .8 - .1, x + s * .8 + .1, .6, 2.6, D, D + .2, "bd") for s in (-1, 1)]; m.box("stone", x - 1.1, x + 1.1, 0, .6, D, D + 1.1, "bd"); continue
            if g.random() < .85: window(m, x, y0 + .95, D)
            if i and i != door + 1: u = (xs[i - 1] + x) / 2; m.box("trim", u - .1, u + .1, y0, y1, D, D + .08, "bud")
        for z in np.linspace(-D, D, 2 * max(1, round(D / 1.6)) + 1)[1::2]:
            for s in (-1, 1):
                if g.random() < .7:
                    with m.at(turn=s * np.pi / 2): window(m, -s * z, y0 + .95, W)
        if f == floors - 1 and g.random() < .7: m.box("trim", -W * .7, W * .7, y0 - .1, y0 + .1, D, D + 1.3); m.box("trim", -W * .7, W * .7, y0 + 1.0, y0 + 1.12, D + 1.2, D + 1.3); [m.box("trim", x - .05, x + .05, y0, y0 + 1.0, D + 1.2, D + 1.3, "ud") for x in np.linspace(-W * .7 + .05, W * .7 - .05, 7)]
    y = .6 + 3.5 * floors; q = swept(W, y - .3, h); low = [(x, v - .34) for x, v in q]; m.slab("roof", low, q, -D - .7, D + .8); k = [(x, v) for x, v in q if abs(x) <= W]; m.slab("", [(x, y - .4) for x, _ in k], [(x, v - .3) for x, v in k], D - .3, D, False); m.slab("", [(x, y - .4) for x, _ in k], [(x, v - .3) for x, v in k], -D, -D + .3, False)
    r = [(x, v + .1) for x, v in q]; m.slab("trim", low, r, D + .8, D + 1.0); window(m, 0, y + .7, D, .6, 1.3); m.box("trim", -.14, .14, y + h - .5, y + h + .9, D + .7, D + 1.0); m.box("trim", -.12, .12, y + h - .42, y + h - .1, -D - .8, D + 1)
    if cross:                                        # a second gable across the first
        with m.at(turn=np.pi / 2): q = swept(D * .55, y - .2, h * .72, 5, .5); m.slab("roof", [(x, v - .3) for x, v in q], q, 0, W + .9); m.slab("", [(x, y - .4) for x, _ in q[2:-2]], [(x, v - .3) for x, v in q[2:-2]], W - .1, W + .25, False); window(m, 0, y + .3, W + .25, .5, 1.1)
    x = (-1 if seed % 2 else 1) * W * .5; m.box("stone", x - .45, x + .45, y + h * .2, y + h + .4, -D * .5 - .45, -D * .5 + .45, "d"); m.box("trim", x - .6, x + .6, y + h + .4, y + h + .65, -D * .5 - .6, -D * .5 + .6); return m
def trunk():                                         # 140 m; twisted, with a hollow in front from which the light comes
    m = Facets(); n = 72; a = np.arange(n) * TAU / n; rows = []
    for y in np.linspace(-6, 146, 46):
        r = 13.5 + 27 * np.exp(-max(y, 0) / 15) + 5.0 * np.clip((y - 105) / 40, 0, 1) ** 2; t = a + y * .012; f = 1 + .13 * np.sin(7 * t) + .08 * np.sin(12 * t + 1.3) + .05 * np.sin(19 * t - y * .03); u = np.angle(np.exp(1j * a)); hole = np.exp(-(u / .30) ** 4) * np.exp(-((y - 15) / 19) ** 4); rr = r * f * (1 - .42 * hole)
        rows.append(np.stack([rr * np.sin(a) + 4 * np.sin(y * .025), a * 0 + y, rr * np.cos(a) + 3 * np.sin(y * .03)], 1))
    m.grid("", rows, True); q = [(-6.4, 4), (-6.8, 14), (-5.0, 23), (0, 33), (5.0, 23), (6.8, 14), (6.4, 4)]; m.slab("glow", [(x, 3) for x, _ in q], q, 14.2, 21.0, False); return m
def clump(seed):                                     # leaves in the crown, 2 m across at size 1
    m = Facets(); g = np.random.default_rng(seed); f = g.uniform(0, TAU, 4); n = 14; m.turned("", [(.02, -.55), (.62, -.50), (.95, -.18), (1, .15), (.78, .55), (.42, .80), (.02, .88)], n, False, lambda t, i: 1 + .12 * np.sin(3 * t + f[0] + i) + .08 * np.sin(5 * t + f[1] - i)); return m
def strand():                                        # one hanging branch, 1 m wide and 1 m long downwards; the shader cuts the leaves. x of UV across, y down
    m = Facets(); t = np.linspace(0, 1, 9); m.grid("", [[(-.5, -y, 0), (.5, -y, 0)] for y in t]); m.grid("", [[(0, -y, -.5), (0, -y, .5)] for y in t]); return m
def bridge():                                        # 24 m along Z, 7 wide, over the canal
    m = Facets(); t = np.linspace(-12, 12, 13); y = lambda z: 2.6 * (1 - (z / 12) ** 2)
    with m.at(turn=-np.pi / 2):
        m.slab("stone", [(z, min(y(z) - .7, 3.6 * (1 - (z / 9.5) ** 2) ** .5 - 1.6 if abs(z) < 9 else -3)) for z in t], [(z, y(z)) for z in t], -3.5, 3.5)
        for s in (-1, 1): m.slab("trim", [(z, y(z) + 1.0) for z in t], [(z, y(z) + 1.2) for z in t], s * 3.4 - .14, s * 3.4 + .14); [m.box("trim", z - .12, z + .12, y(z), y(z) + 1.0, s * 3.4 - .1, s * 3.4 + .1, "ud") for z in np.arange(-11.5, 12, 1.15)]
    return m
def boat():
    m = Facets(); t = np.linspace(-1, 1, 11); rows = []
    for u in t: w = 1.25 * (1 - abs(u) ** 2.4) + .03; y = .55 + 1.1 * abs(u) ** 3; rows.append([(-w, y, 4 * u), (-w * .8, y - .5 * (1 - abs(u) ** 3), 4 * u), (0, y - .85 * (1 - abs(u) ** 3), 4 * u), (w * .8, y - .5 * (1 - abs(u) ** 3), 4 * u), (w, y, 4 * u)])
    m.grid("", rows); m.grid("", rows, turn=True); [m.box("trim", -1.05, 1.05, .45, .55, z - .25, z + .25) for z in (-1.6, .2)]; m.tube("trim", [(0, 1.2, -3.6), (0, 3.4, -3.4), (0, 3.6, -2.4)], .06, 5)
    with m.at(0, 0, -2.4): m.turned("glow", [(.02, 2.55), (.28, 2.75), (.28, 3.2), (.02, 3.45)], 8)
    return m
def lamp():                                          # a bent stem with a bud of light, 5.5 m
    m = Facets(); m.tube("", [(0, 0, 0), (0, 3, -.1), (0, 5.0, .2), (0, 5.5, 1.0), (0, 5.0, 1.6)], [.16, .11, .09, .07, .05], 6); m.turned("stone", [(.4, 0), (.4, .4), (.2, .6)], 8)
    with m.at(0, 0, 1.6): m.turned("glow", [(.02, 3.7), (.30, 4.05), (.36, 4.5), (.10, 5.0)], 8); m.turned("", [(.42, 4.62), (.30, 4.9), (.04, 5.1)], 8)
    return m
def koi():                                           # 10 m long, swims towards +Z
    m = Facets(); n = 14; a = np.arange(n) * TAU / n; rows = []
    for z, rx, ry in ((-3.6, .12, .30), (-2.6, .34, .62), (-1.2, .80, 1.12), (.6, 1.18, 1.42), (2.4, 1.16, 1.28), (3.8, .84, .90), (4.7, .42, .46), (5.0, .03, .03)): x = .35 * np.sin(z * .55); rows.append(np.stack([x + rx * np.cos(a), ry * np.sin(a), a * 0 + z], 1))
    m.grid("", rows, True, turn=False); fin = lambda *q: (m.face("fin", *q), m.face("fin", *q[::-1]))
    fin((-.6, 0, -3.4), (-1.6, 2.4, -6.2), (-1.2, .7, -6.6), (-1.0, .1, -5.0)); fin((-.6, 0, -3.4), (-1.0, .1, -5.0), (-1.4, -.9, -7.2), (-1.4, -2.3, -6.4)); fin((0, 1.3, 1.8), (0, 2.7, .2), (-.3, 2.3, -2.2), (-.2, .8, -1.8))
    for s in (-1, 1): fin((s * 1.0, -.4, 2.6), (s * 3.2, -1.4, 1.2), (s * 3.0, -1.7, -.4), (s * 1.0, -.7, 1.2)); m.box("eye", *sorted((s * .72 + .3, s * .86 + .3)), .25, .55, 3.7, 4.0)
    [m.tube("fin", [(s * .3 + .1, -.3, 4.7), (s * .9 + .1, -.9, 5.3), (s * 1.1, -1.7, 4.9)], [.07, .05, .01], 5) for s in (-1, 1)]; return m
def ray():                                           # a great ray, 40 m from tip to tip, flies towards +Z
    m = Facets(); u = np.linspace(-1, 1, 25); top, low = [], []
    for v in np.linspace(0, 1, 13): a = np.abs(u); front = 9 - 13 * a ** 2.3 - 1.5 * np.exp(-((a - .13) / .05) ** 2); back = -7 + 2.4 * a ** 1.1 - 4.0 * np.exp(-(a / .10) ** 2); back = np.minimum(back, front - .02); z = back + (front - back) * v; th = 2.1 * (1 - a) ** 1.3 * np.sin(np.pi * v) ** .7; lift = 5.5 * a ** 2.2; top.append(np.stack([20 * u, lift + th, z], 1)); low.append(np.stack([20 * u, lift - th * .6, z], 1))
    m.grid("", top[::-1]); m.grid("belly", low); m.tube("", [(0, .2, -10), (1.5, .4, -16), (-1, 1.4, -23), (1, 3, -30)], [.6, .4, .22, .03], 7); [m.box("eye", *sorted((s * 2.6, s * 3.1)), 1.2, 1.8, 6.0, 6.8) for s in (-1, 1)]; return m
def shop():                                          # a stall under a swept roof, 5 m wide, wares in front
    m = Facets(); [m.box("trim", s * 2.3 - .1, s * 2.3 + .1, 0, 3, z - .1, z + .1, "d") for s in (-1, 1) for z in (-1.2, 1.2)]; q = swept(2.3, 2.9, 1.7, 5, .6); m.slab("roof", [(x, y - .16) for x, y in q], q, -1.8, 1.9); m.box("trim", -2.3, 2.3, .9, 1.05, .5, 1.6); m.box("door", -2.2, 2.2, 0, .9, .7, 1.4, "d"); g = np.random.default_rng(4)
    for i in range(8):
        with m.at(-1.9 + .54 * i, 1.05, 1.0): m.turned("glow" if i % 3 == 1 else "wares", [(.10, 0), (.20, .14), (.17, .34), (.04, .42 + .1 * (i % 3))], 7)
    for s in (-1, 1):
        with m.at(s * 1.6, 0, 1.7): m.turned("glow", [(.02, 2.1), (.2, 2.25), (.2, 2.55), (.02, 2.7)], 7)
    return m
def reeds():                                         # lake plants with buds of light, 3 m
    m = Facets(); g = np.random.default_rng(3)
    for i in range(11): x, z = g.uniform(-1.4, 1.4, 2); h = g.uniform(1.4, 3.2); b = g.uniform(-.5, .5, 2); m.tube("", [(x, -.4, z), (x + b[0] * .4, h * .6, z + b[1] * .4), (x + b[0], h, z + b[1])], [.07, .05, .02], 4)
    for i in range(5):
        x, z = g.uniform(-1.6, 1.6, 2); y = g.uniform(1.4, 2.8)
        with m.at(x, y, z): m.turned("glow", [(.02, -.2), (.17, 0), (.02, .4)], 6)
        m.tube("", [(x, -.4, z), (x, y, z)], .03, 4)
    return m

BUILT = {"home_a": lambda: house(1, 3.4, 3.6, 3, 5.6), "home_b": lambda: house(2, 4.4, 3.8, 2, 6.2, True), "home_c": lambda: house(3, 2.8, 3.4, 4, 5.4), "home_d": lambda: house(4, 4.0, 4.0, 4, 6.8, True), "home_e": lambda: house(5, 3.2, 3.2, 5, 7.0), "trunk": trunk, "clump_a": lambda: clump(1), "clump_b": lambda: clump(2), "strand": strand, "bridge": bridge, "boat": boat, "budlamp": lamp, "koi": koi, "ray": ray, "shop": shop, "reeds": reeds}
def one(job): return BUILT[job]().done(job)
if __name__ == "__main__":
    path = OUT / "willow.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    count = {}
    for k, m in made.items(): n = max((j for j in jobs if k.startswith(j + "_") or k == j), key=len); count[n] = count.get(n, 0) + len(m[2])
    print(count, sum(count.values())); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})

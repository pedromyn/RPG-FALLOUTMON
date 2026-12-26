"""Sculpts the broken, mossy ruins behind the look test: godot/showcase/ruins.glb."""
import pathlib
import numpy as np
from sculpt import *
OUT = pathlib.Path(__file__).resolve().parents[2] / "godot/showcase/ruins.glb"
rng = np.random.default_rng(7)
WAVES = [(rng.normal(size=3) * f, rng.uniform(0, 6.3), 1 / f) for f in (1.7, 3.1, 5.3, 9., 15.) for _ in range(3)]
def noise(p): return sum(np.sin(p @ V(*w) + a) * g for w, a, g in WAVES) * .35
def box(p, c, h, r=.03):
    q = np.abs(p - V(*c)) - V(*h) + r
    return np.minimum(q.max(-1), 0) + L(np.maximum(q, 0)) - r
def wall(p):
    n = noise(p); d = box(p, (0, 1.7, 0), (3.2, 1.8, .20))
    d = np.maximum(d, p[..., 1] - (2.75 + .55 * np.sin(p[..., 0] * 1.1 + 2.2) - .45 * np.abs(((p[..., 0] * 1.4 + n) % 1) - .5) + n * .7))
    for x in (-1.75, .15, 2.05):
        w = np.minimum(np.maximum(np.abs(p[..., 0] - x) - .50, np.abs(p[..., 1] - 1.35) - .62), np.hypot(p[..., 0] - x, p[..., 1] - 1.95) - .50)
        d = smax(d, -w, .03)
        f = np.maximum(np.minimum(np.abs(w - .06) - .06, np.maximum(np.abs(p[..., 1] - .70) - .06, np.abs(p[..., 0] - x) - .66)), np.abs(p[..., 2]) - .27)
        d = np.minimum(d, np.maximum(f, p[..., 1] - 2.55 - n))
    d = np.minimum(d, box(p, (0, .12, 0), (3.3, .18, .28)))
    return d + n * .035
def column(p):
    r = np.hypot(p[..., 0], p[..., 2]); th = np.arctan2(p[..., 0], p[..., 2]); n = noise(p + 3)
    d = np.maximum(r - .30 + .018 * np.abs(np.sin(th * 7)), np.maximum(-p[..., 1], p[..., 1] - 2.2 - .5 * p[..., 0] / .3 * .5 - n * .8))
    d = np.minimum(d, box(p, (0, .14, 0), (.42, .16, .42))); d = np.minimum(d, np.maximum(np.hypot(r - .33, p[..., 1] - .36) - .06, -9))
    return d + n * .02
def rubble(p):
    d = np.full(p.shape[:-1], 9., np.float32); g = np.random.default_rng(3)
    for _ in range(9):
        c = g.uniform((-1, 0, -.5), (1, .12, .5)); s = g.uniform(.10, .26, 3); a = g.uniform(-.5, .5); q = p - V(*c); ca, sa = np.cos(a), np.sin(a)
        q = np.stack([q[..., 0] * ca - q[..., 1] * sa, q[..., 0] * sa + q[..., 1] * ca, q[..., 2]], -1); d = np.minimum(d, box(q, (0, 0, 0), s, .05))
    return d + noise(p * 1.7) * .03
one = lambda _, v: (np.zeros((len(v), 4), np.uint8), np.tile(V(1, 0, 0, 0), (len(v), 1)))
if __name__ == "__main__": write_glb(OUT, "Ruins", {"wall": mesh(wall, (-3.5, -.1, -.4), (3.5, 3.7, .4), .024), "column": mesh(column, (-.6, -.05, -.6), (.6, 3.2, .6), .022),
                         "rubble": mesh(rubble, (-1.5, -.2, -1), (1.5, .6, 1), .03)}, [("root", None, (0, 0, 0))], one)

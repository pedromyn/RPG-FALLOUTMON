"""Sculpts the scenery of the action test: trees, bushes, an old car, pipes, a chest and a camp."""
import pathlib
import numpy as np
from sculpt import *
import ruins
OUT = pathlib.Path(__file__).resolve().parents[2] / "godot/showcase/props.glb"
rng = np.random.default_rng(4)
WAVES = [(rng.normal(size=3) * f, rng.uniform(0, 6.3), 1 / f) for f in (2.1, 4.3, 8.) for _ in range(3)]
def noise(p): return sum(np.sin(p @ V(*w) + a) * g for w, a, g in WAVES) * .4
def box(p, c, h, r=.03):
    q = np.abs(p - V(*c)) - V(*h) + r
    return np.minimum(q.max(-1), 0) + L(np.maximum(q, 0)) - r
def blobs(p, balls, k):
    d = np.full(p.shape[:-1], 9., np.float32)
    for x, y, z, r in balls: d = smin(d, L(p - V(x, y, z)) - r, k)
    return d
def trunk(p):
    d = smin(cap(p, (0, -.1, 0), (.12, 1.7, .05), .24, .16), cap(p, (.12, 1.7, .05), (-.35, 3.0, .1), .15, .08), .1)
    d = smin(d, cap(p, (.12, 1.7, .05), (.75, 2.8, -.2), .12, .06), .1)
    for a in range(5): d = smin(d, cap(p, (0, .28, 0), (np.cos(a * 1.26) * .55, -.05, np.sin(a * 1.26) * .55), .12, .05), .12)
    th = np.arctan2(p[..., 0], p[..., 2]); return d + .012 * np.sin(th * 9 + p[..., 1] * 3)
CROWN = [(-.55, 3.35, .15, .85), (.75, 3.15, -.25, .80), (.10, 3.95, 0, .95), (.05, 3.25, .75, .70), (0, 3.2, -.80, .72), (-1.15, 3.0, -.25, .52), (1.25, 2.85, .30, .48)]
lumps = lambda p, a, f: a * np.abs(np.sin(p[..., 0] * f + 1) * np.sin(p[..., 1] * f) * np.sin(p[..., 2] * f + 2))
def crown(p): return blobs(p, CROWN, .10) - lumps(p, .13, 5.5) + noise(p) * .05
def bush(p): return np.maximum(blobs(p, [(-.55, .35, 0, .55), (.45, .42, .1, .62), (0, .62, -.1, .60), (1.0, .28, -.05, .42), (-1.0, .25, .1, .40)], .08) - lumps(p, .11, 7.) + noise(p) * .04, -p[..., 1])
def berries(p):
    d = np.full(p.shape[:-1], 9., np.float32); g = np.random.default_rng(2)
    for _ in range(14):
        a, e = g.uniform(0, 6.3), g.uniform(.2, 1.2); o = V(np.cos(a) * np.cos(e), np.sin(e), np.sin(a) * np.cos(e)); q = V(g.uniform(-.7, .7), .35, 0)
        for r in np.arange(1.3, .1, -.03):
            if bush((q + o * r)[None])[0] < 0: d = np.minimum(d, L(p - q - o * (r + .02)) - .055); break
    return d
# A round little car from before the collapse, nose towards +X, sunk into the ground.
def car_shell(p):
    q = p - V(0, .52, 0); x = q[..., 0]
    low = ell(q, (0, 0, 0), (1.95, .46, .84)); low = smin(low, box(q, (0, -.05, 0), (1.55, .30, .74), .22), .12)
    cab = ell(q, (-.20, .42, 0), (1.02, .56, .66)); d = smin(low, cab, .16)
    for s in (-1.05, 1.12):
        for z in (-.72, .72): d = smin(d, ell(q, (s, -.10, z), (.52, .36, .22)), .06)
    fin = np.maximum(np.maximum(np.abs(np.abs(q[..., 2]) - .52) - .035, np.abs(x + 1.45) - .45), q[..., 1] - .30 - (-x - 1.2) * .5); return smin(d, fin, .05)
def windows(p):
    q = p - V(0, .52, 0); x, y, z = q[..., 0], q[..., 1], q[..., 2]; r = L(q[..., :2] - V(-.2, .50))
    side = np.maximum(np.maximum(np.abs(x + .20) - .70, np.abs(y - .58) - .19), .30 - np.abs(z)); side = np.maximum(side, .05 - np.abs(x + .15))
    front = np.maximum(np.maximum(.35 - np.abs(x + .20) , np.abs(y - .56) - .20), np.abs(z) - .40); return np.minimum(side, front)
def car(p): return np.maximum(smax(car_shell(p), -windows(p) , .02) , .0 - p[..., 1] - .05) + noise(p * 1.4) * .008
def car_glass(p): return np.maximum(car_shell(p) + .035, windows(p) - .05)
def car_trim(p):
    q = p - V(0, .52, 0); d = np.full(p.shape[:-1], 9., np.float32)
    for s in (-1.05, 1.12): d = np.minimum(d, np.maximum(np.abs(np.hypot(q[..., 0] - s, q[..., 1] + .24) - .22) - .10, np.abs(np.abs(q[..., 2]) - .70) - .11))
    for s in (-1, 1): d = np.minimum(d, cap(sx(q * V(1, 1, 1)) if 0 else q, (s * 1.82, -.12, -.55), (s * 1.82, -.12, .55), .065))
    a = np.stack([q[..., 0], q[..., 1], np.abs(q[..., 2])], -1); d = np.minimum(d, np.abs(ell(a, (1.62, .12, .42), (.16, .17, .17))) - .02)
    return np.maximum(d, -p[..., 1] - .05)
def pipe(p):   # lies along x
    r = np.hypot(p[..., 1] - .72, p[..., 2]); d = smax(np.abs(r - .72) - .075, np.abs(p[..., 0]) - 1.35, .03)
    d = np.minimum(d, smax(np.abs(r - .78) - .08, np.abs(p[..., 0] - 1.2) - .17, .03)); return np.maximum(d, -p[..., 1] - .06) + noise(p) * .015
def crate(p):
    d = box(p, (0, .42, 0), (.40, .42, .40), .02); a = np.abs(p - V(0, .42, 0)); s = np.sort(a, -1)
    inset = np.maximum(s[..., 1] - .30, .37 - s[..., 2]); return np.maximum(d, -np.maximum(inset, -9)) + .006 * np.sin(p[..., 0] * 40 + p[..., 1] * 40)
# The chest is an old tool trunk; the lid turns about its hinge, which is its own origin.
HX, HY, HZ = .52, .24, .32
def chest(p): return np.maximum(box(p, (0, HY, 0), (HX, HY, HZ), .05), -box(p, (0, HY + .12, 0), (HX - .06, HY, HZ - .06), .03))
def lid_shape(p, g=0.): return smax(np.hypot((p[..., 1]) * 1.25, p[..., 2] - HZ) - HZ - g, np.abs(p[..., 0]) - HX - g, .04)
def lid(p): return np.maximum(np.maximum(lid_shape(p), -lid_shape(p, -.05)), -p[..., 1])
def bands(p): return np.maximum(np.maximum(box(p, (0, HY, 0), (HX + .015, HY + .004, HZ + .015), .05), -box(p, (0, HY + .12, 0), (HX - .06, HY, HZ - .06), .03)), np.minimum(np.abs(np.abs(p[..., 0]) - .33) - .045, np.abs(p[..., 1] - .045) - .04))
def lid_bands(p): return np.maximum(np.maximum(lid_shape(p, .014), -lid_shape(p, -.05)), np.maximum(np.minimum(np.abs(np.abs(p[..., 0]) - .33) - .045, np.abs(p[..., 1] - .03) - .03), -p[..., 1]))
def lock(p): return np.minimum(box(p, (0, .0, 2 * HZ + .02), (.075, .085, .028), .02), np.hypot(p[..., 0], p[..., 1] - .01) * 9)
def stones(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for i in range(9): a = i * TAU9; d = np.minimum(d, ell(p, (np.cos(a) * .55, .07, np.sin(a) * .55), (.17, .13 + .03 * (i % 3), .15)))
    return d + noise(p * 2) * .02
TAU9 = 2 * np.pi / 9
def logs(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for i in range(4): a = i * 1.57 + .4; d = np.minimum(d, cap(p, (np.cos(a) * .42, .05, np.sin(a) * .42), (-np.cos(a) * .05, .34, -np.sin(a) * .05), .055))
    return np.minimum(d, cap(p, (-.75, .16, 1.25), (.75, .16, 1.25), .17)) + .008 * np.sin(p[..., 0] * 30)
def campfire(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for x, z, s in ((0, 0, 1.), (.16, .06, .62), (-.15, .08, .55), (.02, -.16, .60)):
        q = (p - V(x, .10, z)) / s; y = q[..., 1]; r = .26 * np.sqrt(np.clip(y / .16 + .35, 0, 1)) * np.clip(1 - y / .95, 0, 1) ** .8
        d = smin(d, (np.hypot(q[..., 0] - .10 * np.sin(y * 5) * np.clip(y, 0, 1), q[..., 2]) - r) * .6 * s, .04)
    return d
if __name__ == "__main__":
    car_box = ((-2.2, -.1, -1.1), (2.2, 1.7, 1.1)); c = ((-.62, -.03, -.42), (.62, .56, .42)); l = ((-.62, -.03, -.08), (.62, .36, .74))
    f = mesh(campfire, (-.45, .0, -.45), (.45, 1.1, .45), .022); f += (np.column_stack([f[0][:, 0] * .4, (f[0][:, 1] - .05) * .30]),)
    write_scenery(OUT, {"wall": mesh(ruins.wall, (-3.5, -.1, -.4), (3.5, 3.7, .4), .030), "column": mesh(ruins.column, (-.6, -.05, -.6), (.6, 3.2, .6), .026), "rubble": mesh(ruins.rubble, (-1.5, -.2, -1), (1.5, .6, 1), .03),
        "trunk": mesh(trunk, (-.9, -.2, -.9), (1.1, 3.2, .9), .035), "crown": mesh(crown, (-2.0, 1.9, -1.9), (2.1, 5.2, 1.9), .085), "bush": mesh(bush, (-1.7, -.05, -1.), (1.7, 1.5, 1.), .045), "berries": mesh(berries, (-1.7, -.05, -1.), (1.7, 1.6, 1.), .025),
        "car": mesh(car, *car_box, .032), "car_glass": mesh(car_glass, *car_box, .032), "car_trim": mesh(car_trim, *car_box, .03), "pipe": mesh(pipe, (-1.5, -.1, -1.), (1.5, 1.7, 1.), .035), "crate": mesh(crate, (-.46, -.04, -.46), (.46, .9, .46), .02),
        "chest": mesh(chest, *c, .014), "bands": mesh(bands, *c, .013), "lid": mesh(lid, *l, .014), "lid_bands": mesh(lid_bands, *l, .013), "lock": mesh(lambda p: box(p, (0, -.01, 2 * HZ + .02), (.075, .085, .028), .02), (-.12, -.13, .56), (.12, .12, .72), .009),
        "stones": mesh(stones, (-.85, -.08, -.85), (.85, .35, .85), .022), "fire": f, "logs": mesh(logs, (-1., -.05, -.6), (1., .5, 1.5), .02)})

"""Sculpts Ocaso, the end that you have called: a whale a kilometre long whose body is the universe itself, galaxies upon galaxies.
It breaks icons and worlds. The halos of all that was ever prayed to hang broken on its brow, and the pieces of the last worlds drift along beside it. In its eye stands an eclipse. When it opens, its throat unfolds and the last sun hangs in it.
In units of forty-five metres, with the ground at 0. Writes godot/showcase/ocaso.glb. Usage: python tools/sculpt/ocaso.py
"""
from finals import *

a = Aspect("ocaso"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(9)
SP = [V(0, 8.0, .6), V(0, 8.5, -3.6), V(0, 8.3, -7.6), V(0, 9.0, -11.4), V(0, 11.4, -15.2), V(0, 14.0, -17.4)]; w = a.limb(["head", "body0", "body1", "body2", "tail"], "root", [at(c) for c in SP]); flow = w
upper0 = lambda p: rope(p, [at(c) for c in SP], [2.25, 2.55, 2.15, 1.45, .72, .30], .1, 16)
brow = lambda z: 7.35 + .05 * np.clip(z - .5, 0, 9) ** 1.6
def upper(p): d = smin(upper0(p), smin(ell(p, (0, 7.75, 2.6), (2.15, 1.75, 3.7)), ell(p, (0, 7.6, 5.0), (1.45, 1.05, 1.9)), .5), .6); return smax(d, (brow(p[..., 2]) - p[..., 1]) - 9. * (p[..., 2] < -.6), .10)
B = ((-3.0, 5.4, -18.4), (3.0, 14.8, 7.2))
a.shape("cosmos", upper, *B, .085, flow, .35)
# ---- the jaw and the throat in long folds --------------------------------------------------------------------------------------
JH = V(0, 7.5, -.8); a.bone("jaw", "head", JH)
def bag(p): d = smin(ell(p, (0, 7.05, 2.5), (2.12, 1.75, 4.0)), ell(p, (0, 6.95, -2.4), (2.05, 1.75, 4.4)), .7); return smax(d, p[..., 1] - brow(p[..., 2]) + .06, .10)
pl = lambda p: every_(np.arctan2(p[..., 0], 9.0 - p[..., 1]) + .010 * np.sin(p[..., 2] * 1.5), np.pi / 26); throat = lambda p: bag(p) - .13 * np.clip(np.abs(pl(p)) * 26 / np.pi * 2, 0, 1) ** .5
jw = lambda v: (lambda k: {"jaw": k, "body0": 1 - k})(ss(-3.4, 1.2, v[:, 2])); JB = ((-2.5, 4.6, -7.2), (2.5, 9.0, 7.0))
a.shape("folds", throat, *JB, .066, jw, .4); a.shape("ember", paint(bag, lambda p: np.maximum((np.abs(pl(p)) - .017) * 2, p[..., 1] - 7.0), .085), *JB, .055, jw, .35)
a.shape("gum", lambda p: np.maximum(np.abs(bag(p) + .05) - .12, np.abs(p[..., 1] - brow(p[..., 2]) + .02) - .10) + 9 * (p[..., 2] < -.3), *JB, .046, "jaw", .4)
mu, ml = a.faces("head"), a.faces("jaw")
for i, t in enumerate(np.linspace(-1.40, 1.40, 45)):
    z = 1.1 + 5.1 * np.cos(t); x = 1.95 * np.sin(t) * (1 - .10 * np.cos(t)); y = brow(z); l = 1.0 + .45 * ((i * 5) % 4) / 3; crystal(mu, ("tooth", "tooth_b"), [V(x, y + .30, z - .1), V(x, y - l * .5, z), V(x * .96, y - l, z - .12)], [.10, .075, 0], 5)
    if i % 2 == 0: crystal(ml, ("tooth", "tooth_b"), [V(x * .93, y - .25, z - .22), V(x * .93, y + .50, z - .20)], [.095, 0], 5)
SC = V(0, 7.35, 1.9); a.bone("sun", "head", SC); m = a.faces("sun"); orb(m, "core", SC, .95, 24)
for r, w_ in ((1.3, .05), (1.6, .025)): m.tube("corona", [SC + r * V(np.sin(t), np.cos(t), 0) for t in np.linspace(0, 2 * np.pi, 49)], w_, 5)
for k in range(24): t = k * np.pi / 12; d = V(np.sin(t), np.cos(t), .1); m.tube("corona", [SC + d * 1.05, SC + d * (2.0 if k % 3 == 0 else 1.5)], [.055, .002], 4)
# ---- an eclipse in each eye -----------------------------------------------------------------------------------------------------------
z0, y0 = 1.3, 7.95; x0 = next(x for x in np.linspace(3, 0, 800) if upper(V(x, y0, z0)[None])[0] < 0); n = unit(1., .02, .30); M = frame(n); E = V(x0, y0, z0) - n * .12
for q, f in (("l", at), ("r", flip)): a.bone("eye_" + q, "head", f(E))
m = a.faces("eye_", True); ring = lambda r, u, h: E + M @ V(r * np.sin(u), r * np.cos(u), h); a.shape("void", lambda p: ell((p - E) @ M, (0, 0, 0), (.62, .62, .26)), E - .8, E + .8, .035, "eye_", .4, True)
m.tube("corona", [ring(.52, t, .24) for t in np.linspace(0, 2 * np.pi, 41)], .070, 6)
for k in range(18): t = k * np.pi / 9; m.tube("corona", [ring(.56, t, .24), ring(1.25 if k % 3 == 0 else .82, t, .20)], [.040, .003], 4)
# ---- fins and flukes: arms of a galaxy -------------------------------------------------------------------------------------------------------
FP = [V(1.9, 6.9, -2.6), V(4.2, 6.7, -3.2), V(7.2, 7.3, -4.8), V(10.0, 8.6, -7.4), V(11.8, 10.3, -10.4)]; fw = a.limbs(["fin0_", "fin1_", "fin2_"], "body0", [at(FP[0]), at(FP[1]), at(FP[3]), at(FP[4])])
def sheet(P, W, thick, flat=(0, 1, .1), torn=.18):
    """A flat fin along a line: W is how wide it is at each point."""
    def f(p):
        best = np.full(p.shape[:-1], 9., np.float32)
        for k in range(len(P) - 1):
            A, C = P[k], P[k + 1]; d = C - A; l2 = d @ d; t = np.clip(((p - A) @ d) / l2, 0, 1); q = p - A - t[..., None] * d; b = unit(*(V(*flat) - d * ((V(*flat) @ d) / l2))); c = unit(*np.cross(d, b)); wd = np.interp(k + t, range(len(P)), W); u, v = q @ c, q @ b; wd = wd * (1 + torn * np.abs(np.sin((k + t) * 6.5)) * (u > 0)); e = q @ unit(*d)
            best = np.minimum(best, (np.sqrt((u / wd) ** 2 + (v / (thick * wd + .04)) ** 2 + (e / (wd * .6 + .03)) ** 2) - 1) * (thick * wd + .04))
        return best
    return f
a.shape("cosmos", sheet(FP, [1.1, 1.75, 1.9, 1.35, .14], .13, (0, .75, .65)), *around(FP, 2.5), .072, fw, .35, True)
TP = [V(.0, 13.6, -17.0), V(1.6, 14.9, -18.2), V(3.6, 15.9, -19.6), V(5.6, 16.0, -21.2)]; a.shape("cosmos", sheet(TP, [.85, 1.6, 1.35, .12], .12, (0, .45, .9)), *around(TP, 2.1), .066, "tail", .35, True)
a.shape("cosmos", sheet([V(0, 10.1, -7.6), V(0, 11.6, -8.9), V(0, 12.4, -10.2)], [1.0, .6, .06], .20, (1, 0, 0), .0), (-.7, 9, -11.4), (.7, 13, -6), .060, "body1", .35)
# ---- galaxies that hang on it, and round it --------------------------------------------------------------------------------------------------------
G = [((0, 10.75, -2.2), (.25, 1, .35), 3.1, "body0"), ((2.75, 9.0, -6.0), (1, .5, .1), 1.9, "body1"), ((-2.75, 8.6, -5.0), (-1, .35, .2), 2.2, "body0"), ((2.45, 9.1, -1.4), (1, .55, .3), 1.35, "body0"), ((-1.9, 10.2, -9.8), (-.8, .8, 0), 1.8, "body2"), ((1.4, 11.6, -13.4), (.9, .7, .2), 1.6, "tail"), ((-2.35, 9.3, .9), (-1, .5, .4), 1.25, "head")]
for i, (c, n_, r, up) in enumerate(G): b = f"gal{i}"; a.bone(b, up, c); galaxy(a.faces(b), c, n_, r, (("rose", "peach"), ("blue", "ice"), ("violet", "rose"))[i % 3], "corona", "star", rng, 1 if i % 2 else -1, 2 + i % 2)
for i, (c, n_, r) in enumerate((((8.6, 13.0, -4.0), (-.3, 1, .8), 2.5), ((-9.5, 12.4, -8.0), (.4, .9, .6), 3.0), ((-7.0, 5.0, 1.0), (.2, 1, .7), 1.5))): b = f"far{i}"; a.bone(b, "root", c); galaxy(a.faces(b), c, n_, r, (("blue", "ice"), ("rose", "peach"), ("violet", "rose"))[i], "corona", "star", rng, 1, 3)
# ---- broken halos on its brow: it has beaten them off the heads of gods ------------------------------------------------------------------------------------
for i, (c, n_, r, t0, t1) in enumerate((((0, 9.9, 2.2), (.10, .35, 1), 2.0, .5, 5.2), ((.35, 10.0, .9), (-.25, .5, 1), 2.7, 1.2, 4.4), ((-.3, 9.7, 3.5), (.2, .25, 1), 1.35, -.6, 3.5), ((.2, 10.4, -.6), (.1, .7, 1), 3.3, -.9, 2.1))):
    b = f"icon{i}"; a.bone(b, "head", c); m = a.faces(b); M = frame(n_); T = np.linspace(t0, t1, 30); q = lambda t, r_: V(*c) + M @ V(np.sin(t) * r_, np.cos(t) * r_, 0); m.tube("gold", [q(t, r) for t in T], .10, 7); m.tube("gold", [q(t, r * .86) for t in T[2:-2]], .035, 5)
    for t in np.arange(t0 + .15, t1, .42): crystal(m, ("gold", "gold_b"), [q(t, r + .08), q(t, r + .16), q(t, r + .55 + .2 * np.sin(t * 7))], [.03, .10, 0], 4)
# ---- worlds, broken -----------------------------------------------------------------------------------------------------------------------------------------------
for i, (c, r, land) in enumerate((((6.2, 4.4, 3.0), 1.45, "world"), ((-5.6, 9.8, 4.6), 1.05, "world_b"), ((-4.2, 3.2, -4.5), .85, "world"), ((8.8, 9.2, .8), .70, "world_b"))):
    c = V(*c); S = [c + unit(*rng.normal(size=3)) * r * .7 for _ in range(9)]; cut = cells(S); a.bone(f"w{i}", "root", c); orb(a.faces(f"w{i}"), "hot", c, r * .52, 14)
    for k, s in enumerate(S):
        d = (s - c); go = d * (.10 + (.95 if k < 3 else .12) * (.6 + .5 * rng.random())); n_ = f"w{i}p{k}"; a.bone(n_, f"w{i}", s + go); bx = around([c + go], r * 1.12)
        for part, g in ((land, lambda p, r=r: L(p) - r), ("hot", lambda p, r=r: L(p) - r * .84)): a.shape(part, lambda p, k=k, go=go, g=g, part=part, c=c, r=r, cut=cut, land=land: most(g(p - go - c) + (.018 * r * np.sin(p[..., 0] * 6 / r) * np.sin(p[..., 1] * 5 / r) if part == land else 0), cut(k, .02 if part == land else .05)(p - go), (r * .84 - L(p - go - c)) if part == land else r * .5 - L(p - go - c)), *bx, r * .045, n_, .35)
a.write()

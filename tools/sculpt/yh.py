"""Sculpts YH, the third being behind Alvor's door: the old world as people like to remember it.
An angel of the same family as Olvido and Afã: grey and smooth, with arms of white paper. Where its face was rubbed out, somebody has drawn a new one, too simple and too kind. Its closed wings are the sky over a garden, and the white city that never was stands round its head for a halo. It does not want to hurt anybody. It only never lets anyone out.
In units of twelve metres, with the ground at 0. Writes godot/showcase/yh.glb. Usage: python tools/sculpt/yh.py
"""
from grey import *

a = Aspect("yh"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 2.0, -1.6)); a.bone("chest", "body", (0, 5.4, -1.6)); a.bone("neck", "chest", (0, 7.4, -1.2)); a.bone("head", "neck", (0, 8.3, -.5)); rng = np.random.default_rng(21)
fl = follow(["body", "chest", "neck"], [(0, 1.5, -1.8), (0, 5.0, -1.6), (0, 7.2, -1.2), (0, 8.4, -.6)], .8)
# ---- the body: grey above, a long robe of paper below ----------------------------------------------------------------------------------
def trunk(p):
    q = sx(p); d = smin(ell(p, (0, 6.55, -1.40), (1.50, 1.15, .92)), ell(p, (0, 5.15, -1.50), (.88, 1.45, .68)), .45); d = smin(d, ell(q, (1.42, 6.95, -1.40), (.72, .60, .66)), .35); d = smin(d, cap(p, (0, 7.1, -1.3), (0, 8.3, -.75), .48, .33), .40)
    d = smin(d, rope(p, [(0, 4.6, -1.5), (0, 3.4, -1.55), (0, 1.6, -1.7), (0, .1, -1.8)], [.80, 1.18, 1.75, 2.75], .2, 9), .3); return smax(d, -p[..., 1], .1)
gone = lambda p: np.minimum(np.maximum(torn(p, (.20, 6.35, -.4), (.72, 1.05, 1.2)), -1.4 - p[..., 2]), p[..., 1] - 4.15 + .18 * np.sin(p[..., 0] * 7) + .10 * np.sin(p[..., 0] * 15 + p[..., 2] * 9))
body(a, trunk, (-3.2, -.1, -4.9), (3.2, 8.9, 1.3), fl, gone, (-.6, 1.0, 5.5, 7.3, 15), .070); m = a.faces(fl)
for r in range(12):
    y = 4.15 - r * .345; n_ = 12 + r
    for i in range(n_):
        t = (i + .5 * (r % 2)) * 2 * np.pi / n_; d = V(np.sin(t), 0, np.cos(t))
        if abs(t - np.pi) < .7: continue
        Q = V(0, y, np.interp(y, [0, 4.6], [-1.8, -1.5])) + np.outer(np.linspace(3.8, .2, 120), d); k = (trunk(Q.astype(np.float32)) < 0).argmax(); blade(m, "paper" if (i + r) % 3 else "cream", Q[k] - d * .03, V(0, -1, 0) + d * .30, d, .86 + .012 * r, .27, .10, 4, None, "sky" if r % 4 == 3 else None, .40)
H = V(0, 8.85, -.35); head(a, H, (0, 8.2, -.8), 1.28, "head", True)
# ---- the city that never was, round its head ----------------------------------------------------------------------------------------------
HC = H + V(0, .30, -1.05); a.bone("halo", "head", HC); m = a.faces("halo"); on = lambda t, r, z=0.: HC + V(np.sin(t) * r, np.cos(t) * r, z)
R = 3.05; m.tube("ring", [on(t, R) for t in np.linspace(0, 2 * np.pi, 81)], .085, 7); m.tube("ring", [on(t, R - .22) for t in np.linspace(0, 2 * np.pi, 81)], .025, 5)
for i in range(44):
    t = i * 2 * np.pi / 44; h = .45 + .55 * abs(np.sin(i * 2.4)) + (1.25 if i % 11 == 0 else .55 if i % 11 in (4, 7) else 0); w = .13 + .05 * (i % 3)
    with m.at(*on(t, R + .05), 0, 0, -t):
        kind = i % 4; m.box("tower", -w, w, 0, h, -w, w)
        if kind == 0: m.box("tower", -w * .65, w * .65, h, h * 1.25, -w * .65, w * .65); m.turned("ring", [(.025, h * 1.25), (.0, h * 1.25 + .55)], 5)
        elif kind == 1: m.turned("sky", [(w * 1.05 * np.cos(u), h + w * 1.05 * np.sin(u)) for u in np.linspace(0, np.pi / 2, 5)], 10)
        elif kind == 2: m.turned("cream", [(w * 1.45, h), (0, h + w * 3.4)], 4, True, None, np.pi / 4)
        for y in np.arange(.14, h - .08, .16): m.box("window", -w * .7, w * .7, y, y + .05, w, w + .006)
# ---- arms: long and thin, held out as if to close a door ---------------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)): arm(a, [f"arm0_{q}", f"arm1_{q}", f"hand_{q}"], "chest", [(s * 1.55, 6.95, -1.35), (s * 3.25, 5.15, .15), (s * 2.55, 4.35, 2.35)], (.44, .30, .21), ((-s * .35, .35, .95), (-s * .9, .3, -.4), 1.35, .22, .68, .42), rng, .25, 12, 8, .038)
# ---- the wings: when they are closed, they are the sky. Six of them ------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    P = [V(s * .9, 6.9, -2.1), V(s * 3.2, 9.9, -3.0), V(s * 6.5, 12.0, -2.6), V(s * 10.0, 11.9, -.6), V(s * 12.2, 9.8, 2.2)]; wing(a, [f"wing0_{q}", f"wing1_{q}"], "chest", P, "white", "sky", "cream", 34, [3.2, 6.0, 7.8, 8.4, 7.2], (0, 0, s), (-.10, .95), .56)
    P = [V(s * .8, 5.9, -2.2), V(s * 3.0, 6.6, -3.4), V(s * 5.8, 6.6, -3.2), V(s * 8.2, 5.4, -1.8)]; wing(a, [f"wingb0_{q}", f"wingb1_{q}"], "chest", P, "sky", "dusk", "white", 24, [2.4, 4.4, 5.2, 4.8], (0, 0, s), (.0, 1.0), .48)
    P = [V(s * .5, 7.6, -1.9), V(s * 1.7, 10.2, -2.6), V(s * 3.0, 12.6, -2.7), V(s * 3.8, 14.8, -2.1)]; wing(a, [f"wingc0_{q}", f"wingc1_{q}"], "chest", P, "white", "gold", "cream", 20, [2.0, 3.0, 3.4, 3.0], (0, 0, s), (.10, 1.05), .36)
# ---- the garden, without a way out ------------------------------------------------------------------------------------------------------------------
m = a.faces("root")
for i in range(170):
    t = rng.uniform(-2.4, 2.4); r = rng.uniform(2.6, 6.5); c = V(np.sin(t) * r, 0, -1.6 + np.cos(t) * r); h = rng.uniform(.25, .6); m.tube("leaf", [c, c + V(rng.normal(0, .04), h, 0)], [.016, .010], 3); part = ("white", "gold", "sky")[i % 3]
    for k in range(6): u = k * np.pi / 3; blade(m, part, c + V(0, h, 0), V(np.sin(u), .55, np.cos(u)), V(0, 1, 0), .19, .065, .2, 3)
loose(a, 18, rng, 3.0, 5.6, 1.5, 9.)
a.write()

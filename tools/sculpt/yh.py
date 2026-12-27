"""Sculpts YH, the third being behind Alvor's door: the old world as people like to remember it.
An angel that is more owl than woman, white and without a stain. Its closed wings are the sky over a garden, its eyes are the two moons in it, and the white city that never was stands round its head for a halo. It does not want to hurt anybody. It only never lets anyone out.
In units of twelve metres, with the ground at 0. Writes godot/showcase/yh.glb. Usage: python tools/sculpt/yh.py
"""
from finals import *

a = Aspect("yh"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 2.0, -1.6)); a.bone("chest", "body", (0, 5.4, -1.6)); a.bone("neck", "chest", (0, 7.4, -1.2)); a.bone("head", "neck", (0, 8.3, -.5)); rng = np.random.default_rng(21)
# ---- a body like a pillar, covered in small feathers -------------------------------------------------------------------------------
def trunk(p): d = smin(rope(p, [(0, .2, -1.9), (0, 2.4, -1.8), (0, 4.9, -1.6), (0, 6.6, -1.4), (0, 7.8, -.9)], [2.9, 1.62, 1.35, 1.20, .80], .3, 9), ell(p, (0, 5.2, -1.15), (1.45, 1.35, 1.10)), .5); return smax(d, -p[..., 1], .1)
fl = follow(["body", "chest", "neck"], [(0, 1.5, -1.8), (0, 5.0, -1.6), (0, 7.2, -1.2), (0, 8.4, -.6)], .8)
a.shape("white", trunk, (-3.4, -.1, -5.2), (3.4, 9.0, 1.4), .085, fl, .3); m = a.faces(fl)
for r in range(23):
    y = 7.9 - r * .335; n_ = 13 + r // 2
    for i in range(n_):
        t = (i + .5 * (r % 2)) * 2 * np.pi / n_; d = V(np.sin(t), 0, np.cos(t))
        if abs(t - np.pi) < .9: continue
        zc = np.interp(y, [0, 2.4, 4.9, 6.6, 7.8], [-1.9, -1.8, -1.6, -1.4, -.9]); L_ = np.linspace(3.8, .2, 120); Q = V(0, y, zc) + np.outer(L_, d); v = trunk(Q.astype(np.float32)); k = (v < 0).argmax()
        blade(m, "white" if (i + r) % 3 else "cream", Q[k] - d * .03, V(0, -1, 0) + d * .30, d, .72 + .012 * r, .24, .10, 4, None, "sky" if r % 4 == 3 else None, .45)
# ---- the head: the heart of an owl's face, and two moons --------------------------------------------------------------------------------
H = V(0, 8.75, -.10); hood = lambda p: smin(ell(p, H + V(0, .05, -.35), (1.42, 1.22, 1.10)), ell(p, H + V(0, -.75, -.45), (1.10, .80, .85)), .4)
a.shape("white", hood, H - 2.1, H + 1.9, .045, "head", .4)
def heart(p): q = sx(p) - H; return smin(ell(q, (.50, .14, .42), (.76, .82, .40)), ell(q, (.16, -.48, .40), (.52, .66, .36)), .30)
plate = lambda p: smax(heart(p), -ell(sx(p) - H, (.54, .12, .98), (.52, .58, .34)), .08)
a.shape("cream", plate, H - 1.6, H + 1.6, .032, "head", .45)
def rim(t):                                            # the edge of the heart, seen from the front
    d = V(np.sin(t), np.cos(t), 0); L_ = np.linspace(1.9, .1, 120); Q = H + V(0, 0, .42) + np.outer(L_, d); v = heart(Q.astype(np.float32)); return Q[(v < 0).argmax()], d
m = a.faces("head")
for i in range(40):
    q, d = rim((i + .5) * 2 * np.pi / 40); blade(m, "white" if i % 2 else "cream", q + V(0, 0, -.16), d + V(0, 0, .10), V(0, 0, 1), .56 + .20 * abs(d[0]) + .1 * (i % 2), .17, .12, 5, None, "sky" if i % 4 == 0 else None, .5)
for s, q in ((1, "l"), (-1, "r")):
    E = H + V(s * .53, .12, .60); a.bone("eye_" + q, "head", E); me = a.faces("eye_" + q)
    moon = lambda p, E=E: L(p - E) - .40 + .035 * np.exp(-((L(p - E - V(.12, .10, .36)) - .0) / .10) ** 2) + .03 * np.exp(-(L(p - E - V(-.15, -.12, .33)) / .13) ** 2) + .02 * np.exp(-(L(p - E - V(.02, -.24, .30)) / .07) ** 2)
    a.shape("moon", moon, E - .55, E + .55, .024, "eye_" + q, .5); [me.face("crater", *[E + unit(x + r * np.sin(u), y + r * np.cos(u), 1.) * .405 for u in np.linspace(2 * np.pi, 0, 12, False)], out=(0, 0, 1)) for x, y, r in ((.32, .28, .20), (-.36, -.30, .26), (.06, -.62, .13), (-.30, .42, .12), (.52, -.22, .10))]; me.tube("ring", [E + V(.47 * np.sin(t), .47 * np.cos(t), .02) for t in np.linspace(0, 2 * np.pi, 33)], .022, 5)
crystal(m, ("beak", "beak"), [H + V(0, .10, .66), H + V(0, -.20, .98), H + V(0, -.66, .90)], [.08, .15, 0], 6)
for s in (1, -1):                                      # two long crests, like brows
    for i in range(4): blade(m, "white" if i % 2 else "cream", H + V(s * (.25 + .20 * i), .95 - .10 * i, .20), V(s * (.55 + .28 * i), 1.0 - .26 * i, -.25), V(0, .2, 1), 1.55 - .22 * i, .20, .16, 7, "ring", None)
# ---- the city that never was, round its head ----------------------------------------------------------------------------------------------
HC = H + V(0, .55, -1.05); a.bone("halo", "head", HC); m = a.faces("halo"); on = lambda t, r, z=0.: HC + V(np.sin(t) * r, np.cos(t) * r, z)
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
for q, s in (("l", 1), ("r", -1)):
    A = [V(s * 1.15, 6.55, -1.1), V(s * 2.95, 5.2, .35), V(s * 2.05, 4.6, 2.35)]; w = a.limb([f"arm0_{q}", f"arm1_{q}"], "chest", A); a.shape("cream", lambda p, A=A: rope(p, [at(c) for c in A], [.46, .30, .21], .06, 8), *around(A, .6), .036, w, .4)
    f, bx = hand_of(A[2] + V(-s * .10, .05, .30), V(-s * .35, .55, .85), V(-s * .9, .3, -.4), 1.25, .22, .62); a.bone(f"hand_{q}", f"arm1_{q}", A[2]); a.shape("cream", f, *bx, .024, f"hand_{q}", .42); m = a.faces(w)
    for i in range(12): t = .08 + .78 * i / 11; p, d = along(A, t); blade(m, "white" if i % 2 else "cream", p, V(s * .25, -1, -.1) + d * .5, V(0, 0, 1), 1.35 - .5 * abs(t - .4), .22, .10, 5, None, "sky")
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
a.write()

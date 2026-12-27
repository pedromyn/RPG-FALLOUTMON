"""Sculpts Depois, whom Sachi lets out of the dead General: hatred of everything that is new.
Nearly all of it is darkness, a wave as tall as a mountain that has stopped before it breaks, with too many arms. It wears the General's machine, whose white plates have come apart and hang in it where they would sit on a giant five times as large: a helmet with a door for a face, a breastplate with another, one arm, the plates of a long coat. What it swallows burns behind the doors, and under them it has a mouth of its own, as wide as a street, with teeth like the bars of a gate.
In units of eighteen metres, with the ground at 0. Writes godot/showcase/depois.glb. Usage: python tools/sculpt/depois.py
"""
from finals import *

a = Aspect("depois"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(29)
SP = [(0, .6, -2.2), (0, 4.0, -2.0), (0, 7.4, -1.3), (0, 10.2, -.6), (0, 12.3, .5)]; w = a.limb(["foot", "belly", "chest", "neck"], "root", SP); a.bone("head", "neck", (0, 11.3, .0))
X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2]); door = lambda x, y, r: np.where(y > 0, np.hypot(x, y) - r, np.maximum(np.abs(x) - r, -1.9 * r - y))
# ---- the darkness: a wave that stands -------------------------------------------------------------------------------------------------
def swirl(p): an = np.arctan2(p[..., 0], p[..., 2] + 2.0); return .20 * np.sin(an * 4 + p[..., 1] * .8) + .11 * np.sin(an * 9 - p[..., 1] * 1.5 + 1) + .05 * np.sin(p[..., 1] * 4 + an * 3)
WAVE = [(0, .8, -2.6), (0, 5.0, -4.6), (0, 10.0, -5.4), (0, 14.4, -4.2), (0, 16.6, -1.6), (0, 16.9, .9)]            # it rises behind and hangs over the head
def dark(p):
    q = p * V(.62, 1, 1); d = rope(q, WAVE, [3.6, 2.5, 1.9, 1.35, .80, .10], .5, 14); d = smin(d, ell(p, (0, .3, -1.8), (8.6, 1.6, 5.4)), 1.8); d = smin(d, rope(p, SP, [3.0, 1.75, 1.55, .95, .70], .3, 10), .8)
    d = smin(d, ell(p, (0, 3.1, -.9), (5.4, 3.3, 3.9)), 1.0)
    return smax((d - swirl(p) * ss(17, 9, p[..., 1])) * .75, -maw(p), .12)
lips = lambda x: (2.75 + .085 * x * x, 1.75 * np.sqrt(np.clip(1 - (x / 5.0) ** 2, 0, 1)))                         # the mouth grins: its middle and half its height, at x
def maw(p): c, h = lips(p[..., 0]); return most((np.abs(p[..., 1] - c) - h) * .75, np.abs(p[..., 0]) - 4.9, .25 - p[..., 2])
a.shape("dark", lambda p: smax(dark(p), -p[..., 1] - .2, .05), (-9.6, -.25, -9.2), (9.6, 18.6, 4.8), .13, w, .32); m = a.faces(w)
def onto(c, d, f=dark):
    c, d = V(*c), unit(*d); L_ = np.linspace(10, 0, 400); v = f((c + np.outer(L_, d)).astype(np.float32)); return (c + d * L_[(v < 0).argmax()]) if (v < 0).any() else None
a.shape("heart", lambda p: most(np.abs(p[..., 2] - .30 + .10 * p[..., 0] ** 2 * .3) - .12, (np.abs(p[..., 1] - lips(p[..., 0])[0]) - lips(p[..., 0])[1]) * .8 - .2, np.abs(p[..., 0]) - 4.8), (-5.2, 1., -1.6), (5.2, 6.6, .8), .09, "belly", .3)
def front(x, y): Q = V(x, y, 0) + np.outer(np.linspace(6, 0, 260), V(0, 0, 1)); Q0 = Q.astype(np.float32); d = smin(ell(Q0, (0, 3.1, -.9), (5.4, 3.3, 3.9)), ell(Q0, (0, .3, -1.8), (8.6, 1.6, 5.4)), 1.); k = (d < 0).argmax(); return Q[k][2] if d[k] < 0 else 1.
for i in range(21):                                    # its teeth, no two alike
    x = -4.55 + 9.1 * i / 20; c, h = lips(x); mt_ = a.faces("belly")
    for sg, f in ((1, .95 + .35 * np.sin(i * 2.7)), (-1, .80 + .40 * np.sin(i * 1.9 + 1))):
        y = c + sg * (h - .02); z = front(x, y) - .62; l = h * f * 1.15 + .15; crystal(mt_, ("shell", "edge"), [V(x, y + sg * .10, z - .1), V(x * .99, y - sg * l * .35, z + .12), V(x * .96, y - sg * l, z - .05)], [.24, .25, 0], 5)
for i, (x, y, r) in enumerate(((-1.9, 14.6, .30), (1.5, 15.2, .24), (-.7, 15.9, .19), (2.6, 13.7, .34), (-2.9, 13.1, .22), (.6, 14.3, .16))):      # eyes in the hood of the wave, one for every door that it has shut
    q = onto((x, y, -6), (0, -.12, 1.))
    if q is None: continue
    F = frame((.0, -.25, 1.)); O = [q + F @ V(np.sin(u) * r * .75, np.cos(u) * r * 1.5, .07) for u in np.linspace(2 * np.pi, 0, 14, False)]; m.face("heart", *O, out=F[:, 2])
for i in range(46):                                    # its edge comes apart into long tongues, that all stream the same way
    s = 1 if i % 2 else -1; t = .10 + .88 * (i // 2) / 22; p, d = along(WAVE, t); q = onto(p, (s, .15, rng.uniform(-.3, .3)))
    if q is None: continue
    l = rng.uniform(1.6, 3.6) * (1.15 - .5 * t); P = [q - V(s * .5, 0, 0), q + V(s * .35 * l, .28 * l, 0) + d * .1, q + V(s * .55 * l, .75 * l, .15 * l), q + V(s * .40 * l, 1.25 * l, .30 * l)]; m.tube("dark", smooth([at(c) for c in P], 5), np.linspace(.42 * (1.2 - .6 * t), .01, 16), 6)
for i in range(9): x = (i - 4) * .33; q = V(x, 16.6 - .2 * abs(x), 1.0); m.tube("dark", smooth([at(q - V(0, 0, .8)), at(q), at(q + V(x * .15, -.7 - .3 * (i % 3), .75)), at(q + V(x * .2, -1.7 - .5 * (i % 3), .8))], 5), np.linspace(.40, .01, 16), 6)      # the crest, about to fall
# ---- two hands of it that lean on the ground, too large for anything ---------------------------------------------------------------------------
for q, s, AR in (("r", -1, [(-1.8, 7.9, -1.6), (-6.6, 8.6, -.4), (-7.4, 3.0, 3.4)]), ("b", 1, [(2.6, 5.0, -3.6), (8.2, 6.4, -3.6), (9.4, 2.0, .2)]), ("c", -1, [(-1.6, 11.6, -4.6), (-7.6, 15.6, -4.2), (-10.6, 10.6, -.2)]), ("d", 1, [(1.6, 12.6, -4.4), (7.4, 17.4, -4.0), (11.2, 13.2, .4)]), ("e", -1, [(-2.6, 4.6, -4.4), (-9.6, 7.4, -5.4), (-12.6, 2.2, -2.4)])):
    k = {"r": 1., "b": .82, "c": .86, "d": .86, "e": .8}[q]; air = q in "cd"; aw = a.limb([f"arm0_{q}", f"arm1_{q}"], "chest" if q in "rcd" else "belly", AR); a.shape("dark", lambda p, AR=AR, k=k: rope(p, AR, [1.35 * k, .90 * k, .62 * k], .3, 11) - .09 * np.sin(p[..., 1] * 2.6 + p[..., 0] * 2), *around(AR, 1.7), .085, aw, .36); W = V(*AR[2]); a.bone(f"hand_{q}", f"arm1_{q}", AR[2])
    FG = [[W, W + V(np.sin(t) * 1.5, .25, np.cos(t) * 1.6) * k, W + V(np.sin(t) * 2.7, -.7 if air else -.7 * W[1] / 3, np.cos(t) * 2.9) * k, W + (V(np.sin(t) * 2.9, -2.9, np.cos(t) * 3.1) * k if air else V(np.sin(t) * 3.1 * k, -W[1] + .05, np.cos(t) * 3.5 * k))] for t in np.linspace(-1.2, 1.2, 6)]; a.shape("dark", lambda p, FG=FG, W=W, k=k: smin(least(*[rope(p, [at(c) for c in g], [.55 * k, .36 * k, .25 * k, .03], .05, 8) for g in FG]), ell(p, at(W + V(0, -.05, .5) * k), (1.0 * k, .55 * k, 1.05 * k)), .3), W - V(3.8, 3.4, 1.4), W + V(3.8, 1.2, 4.4), .068, f"hand_{q}", .38)
# ---- the General's machine, come apart --------------------------------------------------------------------------------------------------------------
def worn(name, up, c, d, upv=(0, 1, 0), k=1.): a.bone(name, up, c); M = frame(d, upv); c = V(*c); return (lambda p: (p - c) @ M / k), c, M, k
def glow_(name, q_, box, h, f, k): a.shape("heart", lambda p: f(q_(p)) * k, *box, h, name, .35)
torso = lambda q: smin(ell(q, (0, -.1, -.45), (1.55, 1.45, 1.15)), ell(sx(q), (.68, .45, .15), (.78, .72, .55)), .3); seam = lambda q: least(np.abs(Y(q) + .75 - .18 * np.abs(X(q))), np.abs(np.abs(X(q)) - 1.0 - .1 * Y(q)) + 9. * (Y(q) < -.7), np.abs(Y(q) - .92 + .25 * np.abs(X(q)))) - .026; dr = lambda q, g=0.: door(X(q), Y(q) + .05, .46 + g)
crack = lambda q: np.abs(X(q) - 1.05 + .5 * Y(q) + .12 * np.sin(Y(q) * 9)) - .06
q_, c, M, k = worn("plate", "chest", (0, 7.55, -.35), (.05, -.04, 1.), (.07, 1, 0), 1.75); bx = (c - 3.4, c + 3.4)
a.shape("shell", lambda p, q_=q_: (lambda q: most(np.abs(torso(q)) - .06, -.55 - Z(q), -seam(q), -crack(q), -np.maximum(dr(q), -Z(q))) * 1.75)(q_(p)), *bx, .055, "plate", .4); a.shape("edge", lambda p, q_=q_: (lambda q: most(np.abs(torso(q) - .05) - .10, np.abs(dr(q, .09)) - .075, -Z(q)) * 1.75)(q_(p)), *bx, .050, "plate", .4); glow_("plate", q_, bx, .07, lambda q: most(np.abs(torso(q) + .20) - .05, dr(q, .12), -Z(q)), k)
# the helmet: no face, a door
hel = lambda q: smin(ell(q, (0, 0, 0), (.62, .78, .70)), ell(q, (0, -.42, .14), (.42, .42, .50)), .16); fd = lambda q, g=0.: door(X(q), Y(q) + .02, .25 + g)
q_, c, M, k = worn("helm", "head", (0, 12.35, .75), (.06, -.22, 1.), (-.16, 1, 0), 1.55); HC, HM_, HK = c, M, k; bx = (c - 2.1, c + 2.1)
a.shape("shell", lambda p, q_=q_: (lambda q: most(np.abs(hel(q)) - .05, -np.maximum(fd(q), -Z(q)), -(np.abs(np.abs(X(q)) - .42) - .018) - 9. * (Z(q) < 0), -(np.abs(Y(q) - .42 - .3 * np.abs(X(q))) - .018)) * 1.55)(q_(p)), *bx, .040, "helm", .42); a.shape("edge", lambda p, q_=q_: (lambda q: most(np.abs(hel(q) - .02) - .05, np.abs(fd(q, .05)) - .04, -Z(q)) * 1.55)(q_(p)), *bx, .034, "helm", .4); glow_("helm", q_, bx, .045, lambda q: most(np.abs(hel(q) + .15) - .04, fd(q, .07), -Z(q)), k); m = a.faces("helm")
crown = lambda q: least(*[smax(np.maximum(np.abs(Z(q) + .10) - .045, door(X(q) - x, Y(q) - .92 + .30 * abs(x), .22)), -door(X(q) - x, Y(q) - .92 + .30 * abs(x), .11), .01) for x in (-.44, 0, .44)]); a.shape("edge", lambda p, q_=q_: crown(q_(p)) * 1.55, *bx, .036, "helm", .4)
for i in range(13): x = (i - 6) / 6; b = HC + HM_ @ V(x * .55, .30, -.45) * HK; m.tube("cable", smooth([at(b), at(b + V(x * .9, -.2, -.7)), at(b + V(x * 1.9, -2.2, -.9)), at(b + V(x * 2.6, -4.6 + .9 * abs(x) + .5 * np.sin(i * 2), -.4 + .4 * np.cos(i)))], 5), np.linspace(.17, .03, 16), 6)
# the two leaves of a gate on its shoulders, one of them hanging
for s, tilt_, y0 in ((1, .18, 9.7), (-1, -.55, 9.1)):
    n = "leaf_l" if s > 0 else "leaf_r"; q_, c, M, k = worn(n, "chest", (s * 3.35, y0, -.15), (s * .55, .30, .85), (tilt_, 1, 0), 1.55); bx = (c - 3.3, c + 3.3); lf = lambda q: np.maximum(door(X(q), Y(q) - .35, 1.05), np.abs(Z(q) + .10 * X(q) ** 2) - .085)
    a.shape("shell", lambda p, q_=q_, s=s: (lambda q: most(lf(q), np.where(Z(q) > -.02 - .10 * X(q) ** 2, .03 - np.abs(np.abs(X(q)) - .38), -9.), np.where(s < 0, .05 - np.abs(Y(q) + .35 + .4 * X(q) + .1 * np.sin(X(q) * 8)), -9.)) * 1.55)(q_(p)), *bx, .055, n, .4); a.shape("edge", lambda p, q_=q_: (lambda q: np.maximum(np.abs(door(X(q), Y(q) - .35, 1.05)) - .08, np.abs(Z(q) + .10 * X(q) ** 2) - .14) * 1.55)(q_(p)), *bx, .055, n, .4)
# its left arm, whole, hanging from the darkness by its cables
AL = [(3.7, 8.4, .2), (6.1, 6.4, 1.9), (5.6, 3.6, 4.4)]; lw = a.limb(["arm0_l", "arm1_l"], "chest", AL); P_ = [V(*c) for c in AL]; a.shape("cable", lambda p: rope(p, [(1.0, 8.6, -1.0)] + AL, [.5, .52, .40, .34], .05, 9) - .04 * np.sin(p[..., 1] * 13), *around([(1., 8.6, -1.)] + AL, .9), .055, lw, .36)
def sleeve(c0, c1, r0, r1):
    d = c1 - c0; ln = L(d); u = d / ln; return lambda p: (lambda t, r: most(np.abs(r - np.interp(t, [0, .3, 1], [r0 * .85, r0, r1])) - .08, -t * ln, (t - 1) * ln, .05 - np.abs(t - .42) * ln))(((p - c0) @ u) / ln, L(p - c0 - ((p - c0) @ u)[..., None] * u))
lerp = lambda c, d, t: c * (1 - t) + d * t
a.shape("shell", sleeve(lerp(P_[0], P_[1], .22), lerp(P_[0], P_[1], .88), .86, .66), *around(AL[:2], 1.3), .055, "arm0_l", .4); a.shape("shell", sleeve(lerp(P_[1], P_[2], .14), lerp(P_[1], P_[2], .92), .92, .56), *around(AL[1:], 1.3), .055, "arm1_l", .4); a.shape("edge", lambda p: ell(p, at(P_[1]), (.60, .60, .60)), P_[1] - .9, P_[1] + .9, .06, "arm1_l", .35)
f, bx = hand_of(P_[2] + V(-.12, -.42, .35), (-.15, -.75, .55), (.8, .4, .4), 1.5, .5, 1.1); a.bone("hand_l", "arm1_l", AL[2]); a.shape("shell", f, *bx, .044, "hand_l", .42)
# the plates of her long coat, far apart
for i, (x, y, z, tw_, k) in enumerate(((2.1, 5.9, 1.55, .20, .95), (-2.0, 5.8, 1.55, -.26, .95), (6.2, 2.4, 2.0, .45, 1.25), (-6.1, 2.3, 1.9, -.5, 1.25), (0, 5.65, 1.9, .05, .75))):
    b = f"coat{i}"; d = V(x * .22, .22, 1.); q_, c, M, k = worn(b, "belly" if i in (0, 1, 4) else "foot", (x, y, z), d, (tw_, 1, 0), k); pl = lambda q: np.maximum(np.maximum(np.abs(X(q)) - .62 + .16 * Y(q), np.abs(Y(q)) - 1.45 + .3 * np.abs(X(q))), np.abs(Z(q) + .18 * X(q) ** 2) - .08)
    a.shape("shell", lambda p, q_=q_, k=k: (lambda q: np.maximum(pl(q), np.where(Z(q) > -.03 - .18 * X(q) ** 2, .035 - np.abs(Y(q) + .5), -9.)) * k)(q_(p)), c - 2.6, c + 2.6, .055, b, .4); q0 = c + M @ V(0, 1.2, -.05) * k; a.faces(b).tube("cable", smooth([at(q0), at(q0 + V(-x * .1, .5, -.6)), at(q0 + V(-x * .3, 1.2, -1.6))], 4), [.09] * 9, 6)
a.write()

"""Sculpts Sachi as she really is, the last of the spectres that you have to beat: the one who made this world, because she was alone.
There is nobody in the wedding dress. It hangs open like a bell, and in it is the night she comes from. Where her face was stands a small black sun under a veil, with her coral hair streaming from it. Her wings are tears in the world, each with an eye that is a sunset, and the books in which everything here is written go round her, while four long arms of night turn their pages.
In units of ten metres, with the ground at 0. Writes godot/showcase/sachi.glb. Usage: python tools/sculpt/sachi.py
"""
from finals import *

a = Aspect("sachi"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 6.6, 0)); a.bone("chest", "body", (0, 7.4, 0)); a.bone("head", "chest", (0, 9.6, .05)); rng = np.random.default_rng(14)
# ---- the dress: a bell of petals, open in front, and night in it ----------------------------------------------------------------------------
rad = lambda y: np.interp(y, [.9, 2.0, 3.6, 5.2, 6.4, 6.9, 7.6, 8.5, 9.1], [4.1, 3.35, 2.35, 1.45, .74, .62, .78, .98, .60]).astype(np.float32)
def bell(p): an = np.arctan2(p[..., 0], p[..., 2]); y = p[..., 1]; return (np.hypot(p[..., 0], p[..., 2] / .92) - rad(y) - (.16 * np.sin(an * 11 + .8 * np.sin(y)) + .05 * np.sin(an * 23)) * ss(6.4, 3, y)) * .70
hem = lambda p: .95 + .42 * np.abs(np.sin(np.arctan2(p[..., 0], p[..., 2]) * 5.5)) - p[..., 1]; gap = lambda p: .02 + .30 * np.clip(6.3 - p[..., 1], 0, 6) - np.abs(p[..., 0]) - 9. * (p[..., 2] < 0)
a.shape("silk", lambda p: most(np.abs(bell(p)) - .055, hem(p), gap(p), p[..., 1] - 6.75), (-4.7, .6, -4.5), (4.7, 6.9, 4.5), .066, "body", .4); a.shape("silk", lambda p: np.maximum(bell(p), np.maximum(6.6 - p[..., 1], p[..., 1] - 8.72 - .30 * np.abs(p[..., 0]))), (-1.4, 6.4, -1.3), (1.4, 9.3, 1.3), .044, "chest", .4)
a.shape("night", lambda p: most(np.abs(bell(p) + .12) - .04, hem(p) - .2, gap(p) + .02, p[..., 1] - 6.6), (-4.6, .5, -4.4), (4.6, 6.8, 4.4), .085, "body", .32); a.shape("night", lambda p: rope(p, [(0, 6.6, 0), (0, 4.6, 0), (.3, 2.6, .2), (-.1, .8, .1), (.5, .05, .8)], [.52, .74, .56, .34, .04], .2, 8) - .06 * np.sin(p[..., 1] * 4), (-1.4, -.1, -1.4), (1.6, 7.2, 1.8), .055, "body", .34)
m = a.faces("body")
for r, (y, n_, l, w_) in enumerate(((6.55, 9, 1.9, .62), (5.6, 11, 2.0, .72), (4.4, 13, 2.1, .80))):       # rows of petals over it
    for i in range(n_):
        t = (i + .5 * (r % 2)) * 2 * np.pi / n_; d = V(np.sin(t), 0, np.cos(t)); rr = rad(y); g = .30 * (6.3 - y)
        if d[2] > 0 and abs(d[0] * rr) < g + .35: continue
        blade(m, "petal" if (i + r) % 3 else "petal_b", d * rr * V(1, 1, .92) + V(0, y, 0) + d * .10, V(0, -1, 0) + d * (.40 + .10 * r), d + V(0, .3, 0), l, w_, .10, 6, "gold" if i % 2 else None, None, .45)
for i in range(34): t = .35 + i * (2 * np.pi - .7) / 33; d = V(np.sin(t), 0, np.cos(t)); b = d * rad(1.1) * V(1, 1, .92) + V(0, 1.15, 0); blade(m, "down", b, d * .5 + V(0, -.55, 0), d + V(0, 1, 0), .95 + .25 * (i % 3), .26, .25, 5, blunt=.5)
m.tube("gold", [V(.66 * np.sin(t), 6.72, .62 * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 33)], .075, 6); mc = a.faces("chest")
for i in range(22): t = i * 2 * np.pi / 22; d = V(np.sin(t), 0, np.cos(t)); blade(mc, "down", V(0, 8.78 + .10 * np.cos(t * 2), 0) + d * V(1.0, 1, .82), d + V(0, .55 - .5 * (i % 2), 0), V(0, 1, 0) - d * .3, .72, .22, -.2, 5, blunt=.5)
# ---- a black sun for a head, a veil, and her hair -------------------------------------------------------------------------------------------------
H = V(0, 10.55, .10); a.shape("night", lambda p: cap(p, (0, 8.6, 0), (0, 10.0, .05), .30, .20), (-.5, 8.3, -.5), (.5, 10.3, .6), .034, "chest", .35); a.bone("sun", "head", at(H)); ms = a.faces("sun"); a.shape("void", lambda p: L(p - H) - .70, H - .85, H + .85, .034, "head", .4)
ms.tube("sun", [H + V(.80 * np.sin(t), .80 * np.cos(t), .05) for t in np.linspace(0, 2 * np.pi, 49)], .085, 6)
for k in range(24): t = k * np.pi / 12; d = V(np.sin(t), np.cos(t), .05); ms.tube("sun", [H + d * .82, H + d * (1.75 if k % 6 == 0 else 1.35 if k % 2 == 0 else 1.10)], [.055, .003], 5)
mh = a.faces("head")
for i in range(9): x = (i - 4) / 4; blade(mh, "coral" if i % 2 else "coral_b", H + V(x * .40, .60 - .10 * abs(x), .30), V(x * .9, -.45 - .3 * abs(x), .8), V(x * .3, .6, 1), 1.05 + .12 * (i % 3), .20, .28, 6)
for i in range(16):
    x = (i - 7.5) / 7.5; n = f"hair{i}"; l = 5.2 + 1.6 * np.cos(i * 2.3); P = [H + V(x * .45, .45 - .3 * abs(x), -.35), H + V(x * 1.7, .6 - .4 * abs(x), -1.3), H + V(x * 3.0, -.6 + .5 * np.sin(i * 1.7), -2.4), H + V(x * 4.2 + .5 * np.sin(i), -l * .55, -2.7), H + V(x * 4.8, -l, -2.2 + .7 * np.cos(i * 1.3))]; wt = a.limb([n + "a", n + "b"], "head", [at(P[0]), at(P[2]), at(P[4])]); a.faces(wt).tube("coral" if i % 2 else "coral_b", smooth([at(c) for c in P], 5), np.interp(np.linspace(0, 1, 21), [0, .25, .7, 1], [.12, .30, .20, .01]), 6)
for s in (1, -1):                                      # feelers, and the veil that falls from them
    P = [H + V(s * .25, .62, .15), H + V(s * .9, 1.9, .35), H + V(s * 2.1, 2.7, .3), H + V(s * 3.0, 2.4, .5)]; mh.tube("gold", smooth([at(c) for c in P], 6), np.linspace(.09, .025, 19), 6); [blade(mh, "down", along(P, t)[0], V(s * .25 * z, 1 * (1 - abs(z) * .3), z), V(s, 0, 0), .85 * np.sin(np.pi * min(1, t + .15)) + .2, .09, .1, 4, blunt=.4) for t in np.linspace(.25, .98, 12) for z in (-.6, .6)]
# ---- wings: tears in the world ------------------------------------------------------------------------------------------------------------------------
def tear(mm, R_, out, hub, n_, edge="rim"):
    """A flat piece of night with this outline, standing out a little round its middle, and its rim on fire."""
    O = [V(*c) for c in smooth([at(c) for c in out] , 4)]; hub = V(*hub) + n_ * .25; mids = [hub + (c - hub) * .55 + n_ * .10 for c in O]
    for i in range(len(O) - 1):
        for q in ((hub, mids[i], mids[i + 1]), (mids[i], O[i], O[i + 1], mids[i + 1])): [mm.face("cosmos", *[c + n_ * .02 * sg for c in q], out=n_ * sg) for sg in (1, -1)]
    mm.tube(edge, O, .085, 5)
def eye_(mm, c, n_, r):
    F = frame(n_); g = lambda r_, z: [c + n_ * z + F @ V(np.sin(t) * r_ * r, np.cos(t) * r_ * r * 1.15, 0) for t in np.linspace(2 * np.pi, 0, 28, False)]
    for sg in (1, -1): [mm.face(part, *g(r_, sg * z), out=n_ * sg) for r_, z, part in ((1.0, .62, "gold"), (.86, .645, "sun"), (.62, .67, "coral"), (.40, .695, "void"))]
for q, s in (("l", 1), ("r", -1)):
    f_ = lambda x, y, z: V(s * x, y, z); n_ = unit(s * -.18, .05, 1.)
    a.bone(f"wing0_{q}", "chest", at(f_(.5, 8.3, -.6))); mm = a.faces(f"wing0_{q}"); tear(mm, None, [f_(.5, 8.4, -.6), f_(2.2, 12.2, -1.0), f_(5.2, 16.6, -1.4), f_(8.6, 18.6, -1.8), f_(11.6, 18.0, -2.0), f_(11.0, 15.8, -1.9), f_(12.2, 14.0, -2.0), f_(10.2, 12.4, -1.8), f_(10.4, 10.4, -1.8), f_(7.8, 9.6, -1.5), f_(6.0, 8.2, -1.2), f_(3.0, 7.9, -.9), f_(.5, 8.0, -.6)], f_(6.6, 13.0, -1.4), n_)
    eye_(mm, f_(8.0, 14.6, -1.5), n_, 1.45); [mm.tube("vein", smooth([at(f_(.6, 8.3, -.45)), at((f_(.6, 8.3, -.4) + V(*e)) / 2 + V(0, .5, .16)), e], 5), np.linspace(.12, .02, 11), 5) for e in (at(f_(8.4, 18.2, -1.6)), at(f_(11.2, 15.9, -1.75)), at(f_(10.1, 12.5, -1.65)), at(f_(7.7, 9.8, -1.35)))]
    a.bone(f"wing1_{q}", "chest", at(f_(.5, 7.6, -.8))); mm = a.faces(f"wing1_{q}"); tear(mm, None, [f_(.5, 7.8, -.8), f_(3.4, 8.0, -1.4), f_(6.4, 7.7, -1.8), f_(8.2, 6.0, -2.0), f_(7.6, 4.2, -2.0), f_(8.4, 2.6, -2.1), f_(7.4, .9, -2.2), f_(6.6, 2.4, -2.0), f_(5.4, 2.6, -1.8), f_(4.6, 4.2, -1.6), f_(2.8, 5.2, -1.3), f_(.5, 7.2, -.8)], f_(5.0, 5.8, -1.6), n_); eye_(mm, f_(5.9, 5.7, -1.7), n_, .95)
    for i in range(12): t = i / 11; b = f_(7.4 + .9 * np.sin(t * 9), 17.9 - 9.5 * t, -2.0) if False else f_(9.8 + 2.2 * np.sin(t * 5 + 1), 18.2 - 8.4 * t, -1.9); k = rng.uniform(.10, .26); c = b + V(s * rng.uniform(.6, 2.4), rng.uniform(-.4, .8), rng.uniform(-.3, .3)); crystal(a.faces(f"wing0_{q}"), ("cosmos", "cosmos"), [c - V(k, k, 0), c, c + V(k * s, k * 1.6, 0)], [.01, k, 0], 4)
# ---- four arms of night, that turn the pages from afar ------------------------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    for k, A in enumerate(([V(s * .90, 8.55, .05), V(s * 2.95, 7.75, 1.0), V(s * 4.05, 9.15, 2.5)], [V(s * .75, 7.9, -.05), V(s * 2.75, 5.9, .7), V(s * 3.55, 5.55, 3.0)])):
        w = a.limb([f"arm{k}0_{q}", f"arm{k}1_{q}"], "chest", [at(c) for c in A]); a.shape("night", lambda p, A=A: rope(p, [at(c) for c in A], [.30, .20, .15], .05, 9), *around(A, .6), .036, w, .38); mm = a.faces(w); d = unit(*(A[2] - A[1])); [blade(mm, "down", A[2] - d * .35, d * -.55 + frame(d) @ V(np.sin(t), np.cos(t), 0), d, .62, .19, .1, 4, blunt=.5) for t in np.linspace(0, 2 * np.pi, 9)[:-1]]
        f, bx = hand_of(A[2] + d * .18, d * .6 + (V(s * .1, .7, .3) if k == 0 else V(s * .2, .1, .8)), (-s * .4, .2, -.9) if k == 0 else (0, 1, -.2), 1.05, .28, .62); a.bone(f"hand{k}_{q}", f"arm{k}1_{q}", at(A[2])); a.shape("night", f, *bx, .026, f"hand{k}_{q}", .42)
# ---- the books in which everything here is written: they go round her, some open and some shut -----------------------------------------------------------
def book(b, c, n, up, k, wide):
    """A book at c that shows its writing towards n. `wide`: how far it is open, 0 to 1. Boards, two blocks of pages with an arched top, and lines on them."""
    a.bone(b, "root", at(c)); mm = a.faces(b); F = frame(n, up); W, H_, T = 1.05, 1.45, .30; tilt = (1 - wide) * 1.45; o = lambda x, y, z: V(*c) + F @ V(x, y, z) * k
    for s in (1, -1):
        e, u = V(np.cos(tilt) * s, 0, np.sin(tilt)), V(-np.sin(tilt) * s, 0, np.cos(tilt)); g = lambda x, y, z: o(*(e * x + u * z + V(0, y, 0)))      # x from the spine out, z off the board
        X_ = np.linspace(0, 1, 8); top = lambda x: T * (.30 + .70 * np.sin(np.pi * min(1., x * .72 + .16)) ** .6)
        def slab_(part, w, h, z0, z1, dz=0.):
            q = [g(0, -h, z0), g(w, -h, z0), g(w, h, z0), g(0, h, z0), g(0, -h, z1), g(w, -h, z1), g(w, h, z1), g(0, h, z1)]
            for f_ in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (3, 0, 4, 7)): v = [q[i] for i in f_]; mm.face(part, *v, out=sum(v) / 4 - sum(q) / 8)
        slab_("cosmos", W + .10, H_ + .10, -.09, .0)
        for x0, x1 in zip(X_, X_[1:]):                 # the pages, solid from the board up to the arch
            z0, z1 = top(x0), top(x1); mm.face("page", g(x0 * W, -H_, z0), g(x1 * W, -H_, z1), g(x1 * W, H_, z1), g(x0 * W, H_, z0), out=F @ u)
            for h in (-H_, H_): mm.face("page_b", g(x0 * W, h, .0), g(x1 * W, h, .0), g(x1 * W, h, z1), g(x0 * W, h, z0), out=F @ V(0, h, 0))
        mm.face("page_b", g(W, -H_, 0), g(W, H_, 0), g(W, H_, top(1)), g(W, -H_, top(1)), out=F @ e)
        if wide > .4:
            for r in range(9): y = 1.12 - r * .27; mm.tube("ink", [g(x * W, y, top(x) + .012) for x in np.linspace(.14, .90 - .28 * ((r * 7) % 4 == 0), 7)], .020 * k, 4)
        for h in (-H_ - .10, H_ + .10): mm.tube("gold", [g(0, h, -.045), g(W + .10, h, -.045)], .045 * k, 5)
        mm.tube("gold", [g(W + .10, -H_ - .10, -.045), g(W + .10, H_ + .10, -.045)], .045 * k, 5)
        if wide <= .4: orb(mm, "sun", g(W * .55, 0, -.10), .20 * k, 10)
    mm.tube("gold", [o(0, -H_ - .12, -.10), o(0, H_ + .12, -.10)], .10 * k, 6)
    if wide > .4: mm.tube("coral", smooth([at(o(.02, H_ * .9, .30)), at(o(.10, -H_, .42)), at(o(.18, -H_ - .55, .22)), at(o(.05, -H_ - 1.05, .10))], 4), [.028 * k] * 13, 4)      # a ribbon to mark the place
N_ = 13
for i in range(N_):                                    # they stand on two slanting rings, low before her and high behind her; `sachi.gd` moves them on
    t = i * 2 * np.pi / N_; r = 6.2 if i % 2 else 7.6; c = V(np.sin(t) * r, 7.4 - 3.6 * np.cos(t) + (.7 if i % 2 else -.7), np.cos(t) * r * .75 + .3); book(f"book{i}", c, unit(np.sin(t) * .75, -.12, .85 + .55 * np.cos(t)), (.22 * np.sin(i * 2.1), 1, 0), .80 + .22 * (i % 3 == 0) - .12 * (i % 4 == 1), 1.0 if i % 3 != 2 else (.12 if i % 2 else .62))
for i in range(15):                                    # pages that have come loose
    t = i * .9; r = 3.0 + .28 * i; c = V(np.sin(t) * r * .9, 5.0 + i * .62, 1.6 + np.cos(t) * r * .45); b = f"page{i}"; a.bone(b, "root", at(c)); mm = a.faces(b); F = frame(rng.normal(size=3)); g = lambda u, v: c + F @ V(u * .34, v * .46, .12 * u * u); [mm.face("page", *[g(x, y) + F[:, 2] * .008 * sg for x, y in ((u0, -1), (u0 + 1, -1), (u0 + 1, 1), (u0, 1))], out=F[:, 2] * sg) for u0 in (-1, 0) for sg in (1, -1)]; [mm.tube("ink", [g(-.75, y) + F[:, 2] * .02, g(.7, y) + F[:, 2] * .02], .014, 3) for y in (-.5, -.1, .3, .65)]
a.write()

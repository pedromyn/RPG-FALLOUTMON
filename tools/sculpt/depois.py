"""Sculpts Depois, whom Sachi lets out of the dead General: hatred of everything that is new.
Her machine, whole again and black, as slender as a drawn line and as tall as a mountain: the last guard before a gate that nobody may pass. Its shoulders are the two leaves of that gate. Where its face should be the gate is shut, and only one streak of fire shows between them. Out of its back falls the darkness, a cloak so wide that there is no horizon left behind it.
In units of eighteen metres, with the ground at 0. Writes godot/showcase/depois.glb. Usage: python tools/sculpt/depois.py
"""
from finals import *

a = Aspect("depois"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(29)
SP = [(0, 8.3, -.1), (0, 9.9, .0), (0, 12.3, -.1), (0, 13.5, .1)]; w = a.limb(["hip", "chest", "neck"], "root", SP); H = V(0, 14.35, .25); a.bone("head", "neck", at(H))
X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2]); door = lambda x, y, r: np.where(y > 0, np.hypot(x, y) - r, np.maximum(np.abs(x) - r, -1.9 * r - y)); lerp = lambda c, d, t: V(*c) * (1 - t) + V(*d) * t
m, mc, mh = a.faces("hip"), a.faces("chest"), a.faces("head")
# ---- the body: a waist like a wasp's, a breast like a keel ------------------------------------------------------------------------------------
a.shape("cable", lambda p: smin(rope(p, SP, [.62, .40, .62, .30], .1, 9), ell(p, (0, 8.15, -.1), (.80, .55, .55)), .2) - .035 * np.sin(p[..., 1] * 15), (-1.2, 7.2, -1.2), (1.2, 14.2, 1.2), .050, w, .38)
def keel(p): q = sx(p); d = smin(ell(q, (.55, 11.85, .0), (1.10, .95, .85)), ell(p, (0, 11.2, .10), (.95, 1.25, .78)), .25); return smax(d, (np.abs(p[..., 0]) * .62 + p[..., 2] - 1.02) * .85, .05)      # drawn to an edge in front
seams = lambda p: least(np.abs(p[..., 1] - 11.35 - .55 * np.abs(p[..., 0])), np.abs(p[..., 1] - 12.15 + .30 * np.abs(p[..., 0])), np.abs(p[..., 0]) + 9. * (p[..., 2] < 0)) - .022
a.shape("shell", lambda p: smax(keel(p), -np.maximum(seams(p), -(keel(p) + .08)), .01), (-2.0, 9.7, -1.2), (2.0, 13.1, 1.4), .038, "chest", .42); a.shape("edge", lambda p: np.maximum(keel(p) - .03, np.abs(p[..., 1] - 12.72 + .22 * np.abs(p[..., 0])) - .05), (-1.9, 12, -1.2), (1.9, 13.1, 1.4), .036, "chest", .4)
for i in range(4): y = 9.55 + .36 * i; r = .50 + .05 * i; mc.tube("edge" if i % 2 else "shell", [V(np.sin(t) * r * 1.12, y - .10 * np.cos(t), np.cos(t) * r * .92) for t in np.linspace(0, 2 * np.pi, 25)], .10, 6)
# ---- the head: a narrow helm, and one streak ----------------------------------------------------------------------------------------------------------
helm = lambda q: smax(smin(ell(q, (0, .05, -.02), (.40, .72, .56)), cap(q, (0, -.30, .12), (0, -.66, .30), .26, .10), .15), (np.abs(q[..., 0]) * .75 + q[..., 2] - .52) * .8, .04)
K = 1.30; hq = lambda p: (p - H) / K; fire = lambda q: np.maximum(np.abs(q[..., 0]) - .040 - .035 * np.clip(.2 - np.abs(q[..., 1] - .02), 0, 1), np.abs(q[..., 1] - .02) - .60)
a.shape("shell", lambda p: smax(helm(hq(p)), -np.maximum(fire(hq(p)), -hq(p)[..., 2]), .01) * K, H - 1.5, H + 1.5, .026, "head", .42); a.shape("heart", lambda p: most(helm(hq(p)) + .035, fire(hq(p)) - .02, -hq(p)[..., 2]) * K, H - 1.4, H + 1.4, .024, "head", .4)
ho = lambda x, y, z: H + V(x, y, z) * K
for s in (1, -1):                                      # the frame of the gate round it, and two long fins swept back
    mh.tube("edge", smooth([at(ho(s * .20, -.62, .30)), at(ho(s * .36, -.10, .34)), at(ho(s * .30, .52, .28)), at(ho(0, .84, .22))], 5), np.interp(np.linspace(0, 1, 16), [0, .5, 1], [.03, .065, .05]), 6)
    for k, (y, l, u) in enumerate(((.42, 3.4, .62), (.10, 2.3, .25), (-.20, 1.5, -.05))): blade(mh, "shell", ho(s * .32, y, -.05), V(s * .30, u, -.85), V(s * 1., .3, .2), l, .20 - .03 * k, .10, 7, "edge", None, .55)
crystal(mh, ("shell", "edge"), [ho(0, .62, .10), ho(0, 1.05, -.12), ho(0, 2.15, -.75)], [.15, .13, 0], 4)
for i in range(11): x = (i - 5) / 5; b = ho(x * .30, .20 - .25 * abs(x), -.42); mh.tube("cable", smooth([at(b), at(b + V(x * .5, -.4, -.7)), at(b + V(x * 1.2, -1.9, -1.0)), at(b + V(x * 1.5, -3.6, -.9 - .3 * np.cos(i)))], 5), np.linspace(.09, .02, 16), 5)
# ---- the leaves of the gate, for shoulders ----------------------------------------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    n = f"leaf_{q}"; c = V(s * 2.55, 12.35, .05); a.bone(n, "chest", at(c)); M = frame((s * .92, .16, .42), (s * -.34, 1, 0)); into = lambda p, c=c, M=M: (p - c) @ M / 1.25; bx = (c - 3.4, c + 3.4); bow_ = lambda r: Z(r) + .16 * X(r) ** 2 + .03 * Y(r) ** 2
    out = lambda r: np.maximum(np.where(Y(r) > 0, np.hypot(X(r), Y(r) * .80) - .92, np.maximum(np.abs(X(r)) - .92 - .16 * Y(r) * 1.3, -2.5 + 1.4 * np.abs(X(r)) - Y(r))), np.abs(bow_(r)) - .075)       # an arch above, a point below
    a.shape("shell", lambda p, into=into: (lambda r: most(out(r), np.where(bow_(r) > .02, .028 - np.abs(np.abs(X(r)) - .34), -9.), np.where(bow_(r) > .02, .028 - np.abs(Y(r) + .15), -9.)) * 1.25)(into(p)), *bx, .046, n, .4)
    a.shape("edge", lambda p, into=into: (lambda r: np.maximum(np.abs(np.where(Y(r) > 0, np.hypot(X(r), Y(r) * .80) - .92, np.maximum(np.abs(X(r)) - .92 - .16 * Y(r) * 1.3, -2.5 + 1.4 * np.abs(X(r)) - Y(r)))) - .055, np.abs(bow_(r)) - .12) * 1.25)(into(p)), *bx, .044, n, .4)
# ---- limbs: cable inside, narrow plates outside -------------------------------------------------------------------------------------------------------------------
def plate(name, A, B, r0, r1, t0=.08, t1=.92, flare=.0, front=V(0, 0, 1)):
    """A long plate round a limb, drawn to an edge in front, with a point that stands over the joint above."""
    c0, c1 = lerp(A, B, t0), lerp(A, B, t1); F = frame(unit(*(c1 - c0)), at(front)); ln = L(c1 - c0); g = lambda p: (p - c0) @ F
    def f(p): q = g(p); u = np.clip(q[..., 2] / ln, 0, 1); r = r0 + (r1 - r0) * u + flare * np.exp(-((u - .22) / .20) ** 2); d = np.hypot(q[..., 0], q[..., 1]) - r; d = smax(d, (np.abs(q[..., 0]) * .8 + q[..., 1] - r * 1.12) * .8, .03); return most(d, -q[..., 2] - .55 * np.clip(q[..., 1] / r0, 0, 1) * r0 * 1.6, q[..., 2] - ln) * .85
    a.shape("shell", f, *around([at(c0), at(c1)], r0 + flare + .7), .040, name, .42); a.shape("edge", lambda p: np.maximum(np.abs(g(p)[..., 2] - ln + .06) - .045, np.hypot(g(p)[..., 0], g(p)[..., 1]) - r1 - .045), *around([at(c1)], r1 + .3), .036, name, .4)
AR = dict(l=[(1.85, 12.35, -.05), (3.15, 9.95, -.25), (3.35, 7.45, .85)], r=[(-1.85, 12.35, -.05), (-3.55, 10.55, .15), (-4.15, 9.15, 1.95)])
for q, s in (("l", 1), ("r", -1)):
    A = AR[q]; aw = a.limb([f"arm0_{q}", f"arm1_{q}"], "chest", A); a.shape("cable", lambda p, A=A: rope(p, A, [.34, .24, .18], .05, 8) - .02 * np.sin(p[..., 1] * 17), *around(A, .6), .040, aw, .38); plate(f"arm0_{q}", A[0], A[1], .44, .32, .22, .88); plate(f"arm1_{q}", A[1], A[2], .46, .25, .06, .94, .06); ma = a.faces(f"arm1_{q}"); e = V(*A[1]); d = unit(*(V(*A[2]) - e)); crystal(ma, ("shell", "edge"), [e + V(0, 0, -.15) + d * .3, e + V(s * .08, .05, -.42) - d * .1, e + V(s * .2, .35, -.75) - d * 1.3], [.18, .15, 0], 4)
    a.bone(f"hand_{q}", f"arm1_{q}", A[2]); W = V(*A[2]); f, bx = hand_of(W + d * .22, (.10, -1., .35), (1., .1, .2), 1.05, .30, .72) if s > 0 else hand_of(W + V(-.05, .0, .20), (-.35, -.10, .9), (.3, 1., .2), .95, 1.25, .80); a.shape("edge", f, *bx, .026, f"hand_{q}", .42)
LG = dict(l=[(.62, 8.05, -.1), (1.05, 4.75, .75), (1.35, 1.15, .15)], r=[(-.62, 8.05, -.1), (-.95, 4.65, .25), (-1.15, 1.15, -.95)])
for q, s in (("l", 1), ("r", -1)):
    G = LG[q]; lw = a.limb([f"leg0_{q}", f"leg1_{q}"], "hip", G); a.shape("cable", lambda p, G=G: rope(p, G, [.46, .30, .20], .05, 9), *around(G, .8), .046, lw, .38); plate(f"leg0_{q}", G[0], G[1], .60, .38, .10, .90); plate(f"leg1_{q}", G[1], G[2], .52, .24, .05, .96, .08); ml = a.faces(f"leg1_{q}"); k = V(*G[1]); crystal(ml, ("shell", "edge"), [k + V(0, -.5, .28), k + V(0, .05, .48), k + V(0, 1.15, .62)], [.20, .20, 0], 4)
    f_ = V(*G[2]); a.bone(f"foot_{q}", f"leg1_{q}", G[2]); toe = V(f_[0] + s * .12, .10, f_[2] + 1.55); heel = V(f_[0], .08, f_[2] - .55); a.shape("shell", lambda p, f_=f_, toe=toe, heel=heel: smax(smin(smin(cap(p, at(f_), at(lerp(f_, toe, .55)), .27, .26), cap(p, at(lerp(f_, toe, .5)), at(toe), .26, .07), .1), cap(p, at(f_), at(heel), .22, .07), .1), -p[..., 1], .03), f_ - V(1., 1.3, 1.1), f_ + V(1., .6, 2.1), .036, f"foot_{q}", .42)
# ---- a long coat of plates, open in front -----------------------------------------------------------------------------------------------------------------------------
for i in range(10):
    t = .62 + i * (2 * np.pi - 1.24) / 9; b = f"coat{i}"; d = V(np.sin(t), 0, np.cos(t)); p = V(0, 8.55, -.1) + d * V(.78, 0, .58); a.bone(b, "hip", at(p)); l = 4.6 + 1.6 * (i in (0, 9)) + .9 * (i % 2) + 1.4 * (d[2] < -.3); mm = a.faces(b); blade(mm, "shell", p, V(0, -1, 0) + d * (.20 + .06 * (i % 2)), d + V(0, .15, 0), l, .50, .05, 9, "edge", None, .32)
m.tube("edge", [V(.84 * np.sin(t), 8.60 - .12 * np.cos(t), -.1 + .64 * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 33)], .11, 6)
# ---- the bar of the gate, which it carries for a glaive ------------------------------------------------------------------------------------------------------------------
G0 = V(-4.42, 9.10, 2.45); a.bone("bar", "hand_r", at(G0)); mb = a.faces("bar"); U = unit(-.045, 1., .03); g = lambda y, x=0., z=0.: G0 + U * y + V(x, 0, z); mb.tube("cable", [g(-9.0), g(-8.6), g(5.6)], [.02, .115, .115], 8)
for y in (-6.5, -2.2, 1.4, 4.9): mb.tube("edge", [g(y - .16), g(y - .12), g(y + .12), g(y + .16)], [.12, .19, .19, .12], 8)
O = [(-.10, 5.1), (-.62, 5.9), (-.95, 7.4), (-.80, 9.2), (-.10, 11.2), (.02, 9.4), (.16, 7.6), (.34, 6.4), (.16, 5.4)]; Q = [V(*c, 0) for c in smooth([(x, y, 0) for x, y in O], 3)]; hub = V(-.32, 7.6, 0)
for c0, c1 in zip(Q, Q[1:] + Q[:1]):
    for sg in (1, -1): mb.face("shell", *[g(c[1], c[0] , c[2]) for c in (hub + V(0, 0, .16 * sg), c0, c1)], out=V(0, 0, sg))
mb.tube("edge", [g(c[1], c[0]) for c in Q + Q[:1]], .040, 4)
# ---- the cloak: from its shoulders to both ends of the horizon ---------------------------------------------------------------------------------------------------------------------
W_, R_ = 60., 14; CB = np.linspace(-1, 1, 11)
for i, u in enumerate(CB): a.bone(f"cape{i}", "chest" if i == 5 else "root", (u * W_, 12.0 if i == 5 else 5., -2. if i == 5 else -9.))
def cw(v): x = np.clip((v[..., 0] / W_ + 1) * 5, 0, 10); return {f"cape{i}": np.clip(1 - np.abs(x - i), 0, 1) for i in range(11)}
mk = a.faces(cw)
def sheet(part, seed, z0, high, far, wide, lean, own=False):
    """One layer of the darkness: tongues as wide as houses that all lean outwards, solid from their tips to the ground."""
    r_ = np.random.default_rng(seed); x = 0.; F_ = []
    while x < W_:
        w_ = wide * r_.uniform(.65, 1.35); F_.append((x, w_, r_.uniform(.55, 1.25))); x += w_ * .62
    for s in (1, -1):
        for k, (x0, w_, h_) in enumerate(F_):
            c = x0 + (w_ * .5 if x0 > 0 else 0); base = far + (high - far) * np.exp(-(c / 13.) ** 2); tip = base * (.78 + .30 * h_) + r_.uniform(0, .8); side = 1 if k % 4 else -.6; g = lambda q, v: V(s * (c + q * w_ * (.16 * v ** .5 + .85 * v ** 1.5) * (1 if v > 0 else 0) + side * lean * tip * (.62 * (1 - v) ** 2.6 - .16 * np.sin(np.pi * v ** 1.3))), tip * (1 - v) * (1 - .16 * (1 - v) ** 5), z0 - .10 * c - .0045 * c * c - 1.1 * (1 - q * q) * -1 * v - .02 * k)
            Q_ = np.linspace(-1, 1, 7); V_ = np.linspace(0, 1, R_ + 1) ** 1.6
            for v0, v1 in zip(V_, V_[1:]):
                for q0, q1 in zip(Q_, Q_[1:]):
                    C = [g(q0, v0), g(q0, v1), g(q1, v1), g(q1, v0)]; C = C[:3] if v0 == 0 else C
                    for sg in (1, -1): mk.face(part, *C, out=V(0, 0, sg))
sheet("dark2", 3, -9.0, 22.0, 11.5, 9.0, .9); sheet("dark1", 7, -6.2, 15.0, 8.2, 7.4, .9); sheet("dark0", 11, -3.6, 8.5, 5.0, 6.0, .8)
Q_ = np.linspace(-1, 1, 41); V_ = np.linspace(0, 1, 15)            # and the cloak itself, from its shoulders down into it
def mantle(q, v): spread = 1.55 + 7.2 * v ** 1.7; f = np.sin(q * 19) * (.05 + .34 * v); return V(q * spread + .3 * f, 12.75 - .35 * abs(q) - 12.8 * v ** .92 + (.25 * np.sin(q * 19) * v), -1.05 + .45 * abs(q) ** 2 * (1 - v) - 2.6 * v + f)
for v0, v1 in zip(V_, V_[1:]):
    for q0, q1 in zip(Q_, Q_[1:]):
        C = [mantle(q0, v0), mantle(q0, v1), mantle(q1, v1), mantle(q1, v0)]
        for sg in (1, -1): mk.face("dark1" if np.cos((q0 + q1) * 9.5) > .25 else "dark0", *C, out=V(0, 0, sg))
a.write()

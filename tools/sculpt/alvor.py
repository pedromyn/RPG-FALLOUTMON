"""Sculpts Alvor as he really is, whom you have to fight before the Source: a being with one direction more than this world has room for.
What we see is only where he passes through our space. So he comes in slices that do not quite lie above each other, white outside, and on every cut stands the morning of another place. His arms are there several times, one for each moment. Behind him the cube of the fourth dimension turns through itself.
In units of ten metres, with the ground at 0. Writes godot/showcase/alvor.glb. Usage: python tools/sculpt/alvor.py
"""
from finals import *

a = Aspect("alvor"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 6, 0)); rng = np.random.default_rng(4)
# ---- the whole figure, before it is cut ---------------------------------------------------------------------------------------------
def coat(p):                                           # a long white coat that opens downwards
    an = np.arctan2(p[..., 0], p[..., 2]); y = p[..., 1]; r = np.interp(y, [0, 1.2, 4.2, 6.4, 7.8, 8.9, 9.5, 9.9], [3.5, 2.85, 1.55, .92, 1.18, 1.38, .95, .42]).astype(np.float32); fold = (.13 * np.sin(an * 9 + 1.5 * np.sin(y * .7)) + .06 * np.sin(an * 19 + y)) * ss(7, 2.5, y) * np.clip(r / 2.2, .3, 1.3)
    return smax((np.hypot(p[..., 0] / 1.12, p[..., 2] / .86) - r - fold) * .72, np.maximum(-y, y - 10.0), .08)
split = lambda p: .10 + .42 * np.clip(6.6 - p[..., 1], 0, 6) * .42 - np.abs(p[..., 0] - .10 * np.sin(p[..., 1])) - 9. * (p[..., 2] < 0)      # the coat stands open below
inner = lambda p: coat(p) + .16
CUT = [(0.02, 1.35), (1.62, 2.75), (2.98, 4.05), (4.22, 5.30), (5.42, 6.55), (6.66, 7.72), (7.84, 8.80), (8.90, 9.95)]; OFF = [(.0, 0), (-.42, .10), (.34, -.08), (-.18, .16), (.30, .02), (-.24, -.12), (.20, .10), (-.06, 0)]
for i, ((y0, y1), (ox, oz)) in enumerate(zip(CUT, OFF)):
    b = f"slice{i}"; o = V(ox, 0, oz); a.bone(b, "body", (ox, (y0 + y1) / 2, oz)); R = 4.7 if i < 2 else 3.6 if i < 3 else 2.2; box = ((-R + ox, y0 - .1, -R + oz), (R + ox, y1 + .1, R + oz)); band = lambda p, y0=y0, y1=y1: np.maximum(y0 - p[..., 1], p[..., 1] - y1)
    a.shape("coat", lambda p, o=o, band=band, i=i: most(coat(p - o), band(p), split(p - o) if i < 5 else p[..., 0] * 0 - 9.), *box, .062, b, .36)
    a.shape("dawn", lambda p, o=o, band=band, i=i: most(coat(p - o) + .10, band(p) - .012, split(p - o) + .02 if i < 5 else p[..., 0] * 0 - 9.), *box, .085, b, .3)
    a.shape("mint", lambda p, o=o, band=band: np.maximum(np.abs(coat(p - o) + .02) - .055, np.abs(band(p)) - .045), *box, .050, b, .34)
m = a.faces("slice6")
for s in (1, -1): m.tube("line", smooth([(s * .20 + .2, 8.75, 1.18), (s * .55 + .2, 8.35, 1.10), (s * .42 + .2, 7.9, 1.06)], 5), [.05] * 11, 5)
# ---- his head: one face from the front, and beside it the two that we should not see at the same time ----------------------------------------
H = V(0, 10.95, .10); a.bone("head", "body", at(H - V(0, .9, 0))); skull = lambda q: smin(ell(q, (0, .10, -.05), (.62, .74, .68)), ell(q, (0, -.40, .16), (.42, .46, .46)), .16)
for i, (yaw, off) in enumerate(((0, (0, 0, .10)), (.95, (.58, .06, -.22)), (-.95, (-.58, -.05, -.22)))):
    c_, s_ = np.cos(yaw), np.sin(yaw); RY = V(c_, 0, -s_, 0, 1, 0, s_, 0, c_).reshape(3, 3).T; c = H + V(*off); n = f"face{i}"; a.bone(n, "head", at(c)); into = lambda p, c=c, RY=RY: (p - c) @ RY; o = lambda x, y, z, c=c, RY=RY: c + RY @ V(x, y, z)
    side = (lambda p, i=i: np.abs(p[..., 0] - H[0]) - .30) if i == 0 else (lambda p, i=i: .34 - (p[..., 0] - H[0]) * (1 if i == 1 else -1))
    box = (H - V(1.6, 1.3, 1.3), H + V(1.6, 1.4, 1.3)); a.shape("skin", lambda p, f=into, g=side: np.maximum(skull(f(p)), g(p)), *box, .030, n, .42); a.shape("mint", lambda p, f=into, g=side: np.maximum(np.abs(skull(f(p)) + .01) - .035, np.abs(g(p)) - .026), *box, .028, n, .35); mm = a.faces(n)
    for s in ((1, -1) if i == 0 else (0,)):            # eyes, closed to a line of light
        P = [o(s * .24 + x, .02 - .05 * (1 - (x / .14) ** 2), 0) for x in np.linspace(-.14, .14, 7)]; Q_ = []
        for q in P: d = RY @ V(0, 0, 1); L_ = np.linspace(1.3, 0, 150); v = skull(into((q + np.outer(L_, d)).astype(np.float32))); Q_.append(q + d * (L_[(v < 0).argmax()] + .012))
        mm.tube("mint", Q_, [.006, .022, .030, .032, .030, .022, .006], 5)
mh = a.faces("head")
for i in range(70):                                    # white hair that has no weight
    t = rng.uniform(-2.5, 2.5) + np.pi; y = rng.uniform(.15, .80); r = np.sqrt(max(.05, 1 - (y / .95) ** 2)); b = H + V(np.sin(t) * .62 * r, y, np.cos(t) * .64 * r); d = V(np.sin(t) * .8, .75 + y * .8, np.cos(t) * .6 - .15); blade(mh, "hair" if i % 3 else "hair_b", b - unit(*d) * .1, d, unit(np.sin(t), .3, np.cos(t)), rng.uniform(1.0, 2.0), rng.uniform(.18, .30), .22, 5, None, "mint" if i % 6 == 0 else None, .55)
for i in range(9): x = (i - 4) / 4; blade(mh, "hair" if i % 2 else "hair_b", H + V(x * .72, .80 - .16 * abs(x), .36), V(x * .7, -.45 - .2 * abs(x), .75), V(x * .3, .6, 1), .78 + .1 * (i % 3), .20, .22, 5)
# ---- his arms: the same pair at four moments. Between the elbow and the hand there is nothing -----------------------------------------------------
for k, (up_, fw) in enumerate(((-.95, .55), (-.30, .95), (.32, .70), (.86, .05))):
    for q, s in (("l", 1), ("r", -1)):
        S = V(s * 1.18, 9.05 + .12 * k, -.05 - .22 * k); d0 = unit(s * np.cos(up_), np.sin(up_), fw * .55); E_ = S + d0 * 2.35; d1 = unit(s * np.cos(up_ + .25) * .75, np.sin(up_ + .32), fw * 1.1 + .15); W = E_ + d1 * 2.4; n = f"arm{k}_{q}"; a.bone(n, "body", at(S)); a.bone(f"hand{k}_{q}", n, at(W + d1 * .8))
        sl = lambda p, S=S, E_=E_, W=W: rope(p, [at(S), at(E_), at(E_ + (W - E_) * .52)], [.46, .50, .72], .10, 8) - .03 * np.sin(p[..., 1] * 6 + p[..., 0] * 5); cut_ = lambda p, E_=E_, d1=d1: (p - E_) @ d1 - 1.05
        box = around([S, E_, E_ + d1 * 1.4], .95); a.shape("coat", lambda p, sl=sl, c=cut_: np.maximum(sl(p), c(p)), *box, .046, n, .36); a.shape("mint", lambda p, sl=sl, c=cut_: np.maximum(np.abs(sl(p) + .02) - .05, np.abs(c(p)) - .04), *box, .040, n, .34); a.shape("dawn", lambda p, sl=sl, c=cut_: np.maximum(sl(p) + .07, np.abs(c(p)) - .03), *box, .055, n, .3)
        HW = W + d1 * .85; f, bx = hand_of(HW, d1, (s * .3, .5, 1.) if k < 3 else (0, -.3, 1.), 1.05, .30, .80); wc = lambda p, HW=HW, d1=d1: -((p - HW) @ d1) - .42; a.shape("skin", lambda p, f=f, c=wc: np.maximum(f(p), c(p)), *bx, .032, f"hand{k}_{q}", .42); a.shape("mint", lambda p, f=f, c=wc: np.maximum(np.abs(f(p) + .01) - .035, np.abs(c(p)) - .03), *bx, .028, f"hand{k}_{q}", .35)
        ms = a.faces(n); [ms.box("bit", *[v for c, h in zip(E_ + d1 * (1.2 + .22 * j) + rng.normal(0, .22, 3), [rng.uniform(.03, .08)] * 3) for v in (c - h, c + h)]) for j in range(6)]
# ---- the cube of the fourth dimension: an outer and an inner one, joined corner to corner -------------------------------------------------------------
C = V(0, 10.4, -4.4); a.bone("outer", "body", at(C)); a.bone("inner", "body", at(C)); cor = [V(*c) for c in np.ndindex(2, 2, 2)]; cor = [(c * 2 - 1) for c in cor]; mo, mi = a.faces("outer"), a.faces("inner"); K0, K1 = 3.7, 1.8
for i in range(8):
    for j in range(i + 1, 8):
        if L(cor[i] - cor[j]) == 2.: mo.tube("mint", [C + cor[i] * K0, C + cor[j] * K0], .075, 5); mi.tube("mint", [C + cor[i] * K1, C + cor[j] * K1], .055, 5)
    p0, p1 = C + cor[i] * K0, C + cor[i] * K1; orb(mo, "node", p0, .20, 10); orb(mi, "node", p1, .14, 10); mm = a.faces(lambda v, p0=p0, p1=p1: (lambda u: {"outer": 1 - u, "inner": u})(np.clip(((v - p0) @ (p1 - p0)) / ((p1 - p0) @ (p1 - p0)), 0, 1))); mm.tube("mint", [p0 + (p1 - p0) * u for u in np.linspace(0, 1, 9)], .040, 5)
# ---- pieces of him that have come out elsewhere -------------------------------------------------------------------------------------------------------------
for i in range(22):
    t = rng.uniform(0, 2 * np.pi); r = rng.uniform(3.6, 6.4); c = V(np.sin(t) * r, rng.uniform(.8, 12.5), np.cos(t) * r * .7 - .8); k = rng.uniform(.12, .42); b = f"piece{i}"; a.bone(b, "root", at(c)); mm = a.faces(b); F = frame(rng.normal(size=3))
    for ax in range(3):
        for s in (1, -1): e = [F[:, (ax + 1) % 3] * k * .8, F[:, (ax + 2) % 3] * k * .5]; o_ = c + F[:, ax] * (k, k * .8, k * .5)[ax] * s; e = [F[:, j] * (k, k * .8, k * .5)[j] for j in range(3) if j != ax]; mm.face("dawn" if ax == 0 and s > 0 else "coat", o_ - e[0] - e[1], o_ + e[0] - e[1], o_ + e[0] + e[1], o_ - e[0] + e[1], out=F[:, ax] * s)
a.write()

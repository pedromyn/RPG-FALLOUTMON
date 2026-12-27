"""Sculpts Unissono, the last form of the founder of the Concord, after he has taken the twelve holy children into himself: every life in one voice, his.
His whole halo has grown as large as a town square and the children sleep in it, each in a light. He has six hands, because he wants to hold everybody, and a face of porcelain that no longer opens its eyes. When he opens, the halo comes apart in twelve and the face parts in the middle: behind it there is nobody, only light.
In units of ten metres, with the ground at 0. Writes godot/showcase/unissono.glb. Usage: python tools/sculpt/unissono.py
"""
from aspect import *
from mapinguard import xyz

a = Aspect("unissono", scale=.25, light=.3); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 2.0, 0)); a.bone("chest", "body", (0, 4.6, 0)); a.bone("neck", "chest", (0, 5.75, .05)); a.bone("head", "neck", (0, 6.2, .15))
# ---- the robe: a bell that ends in the air ------------------------------------------------------------------------
wide = lambda y: np.interp(y, [.5, 1.5, 3.0, 4.4, 5.2, 5.8], [1.95, 1.50, 1.05, .82, .86, .38])
def robe(p, o=0.):
    x, y, z = xyz(p); an = np.arctan2(x, z); low = ss(4.6, 1.2, y); r = np.hypot(x, z * 1.18); return (r - wide(y) - o - low * (.10 * np.sin(an * 14 + .5 * np.sin(y * 2)) + .05 * np.sin(an * 5 + y))) * .8
edge = lambda p: .62 + .16 * np.sin(np.arctan2(p[..., 0], p[..., 2]) * 7 + 1)
flow = follow(["body", "chest"], [(0, .5, 0), (0, 3.6, 0), (0, 5.8, 0)], .8)
gap = lambda p: np.abs(p[..., 0]) - (.20 + .34 * ss(4.9, .8, p[..., 1])) + 9 * (p[..., 2] < 0)                  # open in front, over the dark gown
RB = ((-2.4, .3, -2.2), (2.4, 5.95, 2.2))
a.shape("cream", lambda p: smax(most(np.abs(robe(p)) - .05, edge(p) - p[..., 1], p[..., 1] - 5.85), -gap(p), .03), *RB, .042, flow, .4)
a.shape("gold", lambda p: np.maximum(np.abs(robe(p, .02)) - .070, np.minimum(np.maximum(np.abs(edge(p) + .07 - p[..., 1]) - .06, -gap(p)), most(np.abs(gap(p) - .03) - .05, edge(p) - p[..., 1], p[..., 1] - 5.3, -p[..., 2]))), *RB, .034, flow, .35)
a.shape("deep", lambda p: most(np.abs(robe(p, -.14)) - .05, edge(p) - .1 - p[..., 1], p[..., 1] - 5.8), *RB, .050, flow, .3)
mantle = lambda p: (lambda x, y, z, an: most(np.abs(np.hypot(x, z * 1.15) - np.interp(y, [4.75, 5.2, 5.6, 6.0], [1.42, 1.18, .74, .40])) - .06, 4.98 + .16 * np.cos(an * 8) - y, y - 5.95))(p[..., 0], p[..., 1], p[..., 2], np.arctan2(p[..., 0], p[..., 2]))
a.shape("gold", mantle, (-1.7, 4.7, -1.5), (1.7, 6.0, 1.5), .030, "chest", .4)
m = a.faces("chest")
star = lambda m, part, c, r, z=.03: [m.face(part, *[V(*c) + V((r if k % 2 == 0 else r * .28) * np.sin(k * np.pi / 4), (r if k % 2 == 0 else r * .28) * np.cos(k * np.pi / 4), 0) for k in ks], out=(0, 0, s)) for s, ks in ((1, (0, 1, 2, 3, 4, 5, 6, 7)), (-1, (7, 6, 5, 4, 3, 2, 1, 0)))]
for s in (-1, 1):                                    # two long stoles with stars, down to the floor
    m = a.faces(flow); P = [V(s * np.interp(y, [.2, 5.4], [.62, .34]), y, wide(max(y, .6)) / 1.18 + .20 + .10 * np.sin(y * 1.4 + s)) for y in np.linspace(5.35, .2, 15)]
    for i, (p, q) in enumerate(zip(P, P[1:])):
        for part, w, dz in (("gold", .235, 0), ("deep", .19, .02)):
            for f in (1, -1): m.face(part, p + V(-w, 0, dz * f), p + V(w, 0, dz * f), q + V(w, 0, dz * f), q + V(-w, 0, dz * f), out=(0, 0, f))
        if i % 2 == 1: star(m, "gold", (p + q) / 2 + V(0, 0, .05), .17)
# ---- the face, in two halves -------------------------------------------------------------------------------------
HC = V(0, 7.05, .25); HK = 1.02
def loc(p): return (p - HC) / HK
def mask(q):
    r = sx(q); d = smin(ell(q, (0, .22, -.02), (.80, .88, .74)), ell(q, (0, -.38, .16), (.50, .62, .54)), .30); d = smin(d, cap(q, (0, .20, .66), (0, -.16, .84), .055, .085), .10)      # brow, cheeks, nose
    d = smin(d, ell(r, (.30, -.20, .42), (.24, .20, .22)), .16); return smax(d, -ell(r, (.33, .07, .86), (.24, .13, .17)), .12)
for k, s in (("l", 1), ("r", -1)): a.bone("face_" + k, "head", (s * .75, 7.05, .0))
B = (HC - V(1.1, 1.2, 1.1), HC + V(1.1, 1.2, 1.15)); half = lambda q: np.maximum(.006 - q[..., 0], -.10 - q[..., 2])
a.shape("skin", lambda p: (lambda q: most(np.maximum(mask(q), -(mask(q) + .07)), half(q)) * HK)(loc(p)), *B, .018, "face_", .5, True)
def lids(q): x, y = q[..., 0] - .33, q[..., 1] - .035; return np.maximum(np.abs(y + .075 - 1.55 * x * x) - (.024 - .04 * np.abs(x)), np.abs(x) - .235)
def lash(q): x, y = q[..., 0] - .33, q[..., 1] - .035; return least(*[np.maximum(np.abs((x - u) - (y + .075 - 1.55 * u * u) * u * -3.) - .010, np.maximum(y + .075 - 1.55 * u * u, -(y + .165 - 1.55 * u * u))) for u in (-.12, -.03, .06, .14, .21)])
a.shape("line", lambda p: (lambda q: np.maximum(paint(mask, lambda q: np.minimum(lids(q), lash(q)), .022)(q), .1 - q[..., 2]) * HK)(loc(p)), *B, .010, "face_", .5, True)
a.shape("lip", lambda p: (lambda q: np.maximum(paint(mask, lambda q: ell(q * V(1, 1, 0), (0, -.545, 0), (.135, .050, 1)) , .014)(q), np.maximum(.004 - q[..., 0], .1 - q[..., 2])) * HK)(loc(p)), *B, .010, "face_", .5, True)
a.shape("gold", lambda p: (lambda q: np.maximum(paint(mask, lambda q: np.minimum(np.hypot(q[..., 0], q[..., 1] - .55) - .075, np.maximum(np.abs(q[..., 0]) - .012, .60 - q[..., 1])), .030)(q), np.maximum(.004 - q[..., 0], -q[..., 2])) * HK)(loc(p)), *B, .012, "face_", .5, True)
a.shape("inner", lambda p: (mask(loc(p)) + .10) * HK, *B, .040, "head", .3)
m = a.faces("head"); orb(m, "core", HC + V(0, 0, .10), .40, 16)
for k in range(16): t = k * np.pi / 8; d = V(np.sin(t), np.cos(t), 0); m.tube("core", [HC + V(0, .02, .32) + d * .30, HC + V(0, .02, .45) + d * (1.9 if k % 2 == 0 else 1.2)], [.030, .002], 4)
a.shape("skin", lambda p: cap(p, (0, 5.7, .02), (0, 6.45, .15), .30, .27), (-.5, 5.5, -.4), (.5, 6.7, .6), .03, "neck", .4)
# ---- hair, down to the ground and as light as smoke ------------------------------------------------------------------
cap_ = lambda p: (lambda q: most(ell(q, (0, .27, -.10), (.90, .93, .84)), (.40 + .10 * np.abs(np.sin(q[..., 0] * 9)) - q[..., 1]) * ss(.0, .25, q[..., 2]) - .2 * ss(.25, .0, q[..., 2])))(loc(p)) * HK + .012 * np.sin(np.arctan2(p[..., 0], p[..., 2] - .1) * 30)
a.shape("hair", cap_, HC + V(-1.2, -1.3, -1.2), HC + V(1.2, 1.4, 1.1), .026, "head", .4)
top = HC + V(0, .95 * HK, .10)
for i, (x0, y0, x1, y1, x2, y2, r) in enumerate(((.10, .86, .34, .60, .52, .34, .13), (.16, .84, .52, .52, .74, .02, .14), (.24, .80, .68, .36, .86, -.42, .13), (.34, .74, .82, .10, .88, -.85, .12))):      # the fringe parts in the middle and leaves the face free
    z = lambda x, y: .80 * np.sqrt(max(.02, 1 - (x / .98) ** 2 * .9 - (max(y - .2, 0) / .98) ** 2 * .8)) + .02
    P = [HC + V(x, y, z(x, y)) * HK for x, y in ((x0 * .3, y0 + .16), (x0, y0), (x1, y1), (x2, y2))]
    a.shape("hair", lambda p, P=P, r=r: rope(p, [at(c) for c in P], [.09, r, r * .9, .015], .04, 8) * .9, *around(P, .28), .020, "head", .45, True)
rng = np.random.default_rng(8)
for i in range(9):
    k = i / 8; x0 = .78 * np.sin(.35 + k * 2.4); z0 = .74 * np.cos(.35 + k * 2.4) * .8 - .15; out = 1.2 + 1.7 * np.sin(k * 2.2 + .3) ** 2 + .3 * (i % 2); back = -.35 - 1.6 * k
    P = [HC + V(x0 * .75, .35, z0), V(.95 + .22 * k, 5.9 - .1 * (i % 2), z0 * .8 + back * .3), V(.6 + out * .62, 4.4, back * .7), V(.5 + out * .80, 2.9 - .2 * (i % 3), back), V(.9 + out * 1.05, 1.5 - .25 * (i % 3), back * 1.1 + .2), V(1.4 + out * 1.12, .75 + .35 * (i % 3), back * 1.05 + .5)]
    names = [f"h{i}{j}_" for j in range(3)]; w = a.limbs(names, "head", [P[0], P[2], P[3], P[5]]); r = .19 - .03 * (i % 2)
    a.shape("hair", lambda p, P=P, r=r: (rope(p, [at(c) for c in P], [r * .8, r * 1.05, r * 1.15, r * .85, r * .42, .008], .05, 9) - .022 * np.sin(p[..., 0] * 17 + p[..., 2] * 13)) * .9, *around(P, .45), .036, w, .35, True)
# ---- the whole halo, in twelve pieces, and the children asleep in it -------------------------------------------------
RC = V(0, 6.95, -.55); R = 2.95; a.bone("ring", "head", RC); a.bone("rays", "ring", RC); mr = a.faces("rays")
for k in range(12):
    t = k * np.pi / 6; d = V(np.sin(t), np.cos(t), 0); n = f"arc{k}"; a.bone(n, "ring", RC + d * R); m = a.faces(n); T = np.linspace(t - np.pi / 12 + .012, t + np.pi / 12 - .012, 9)
    m.tube("gold", [RC + R * V(np.sin(u), np.cos(u), 0) for u in T], .155, 9); m.tube("gold_b", [RC + (R + .20) * V(np.sin(u), np.cos(u), 0) for u in T], .055, 6); m.tube("lamp", [RC + (R - .27) * V(np.sin(u), np.cos(u), 0) for u in T], .030, 5)
    c = RC + d * R + V(0, 0, .10); m.tube("gold_b", [c + .43 * V(np.sin(u), np.cos(u), 0) for u in np.linspace(0, 2 * np.pi, 25)], .060, 6)
    m.face("sleep", *[c + V(0, 0, -.06) + .42 * V(np.sin(u), np.cos(u), 0) for u in np.arange(24)[::-1] * np.pi / 12]); m.face("sleep", *[c + V(0, 0, -.07) + .42 * V(np.sin(u), np.cos(u), 0) for u in np.arange(24) * np.pi / 12])
    a.shape("child", lambda p, c=c: least(L(p - c - V(-.09, .13, .06)) - .125, smin(ell(p, c + V(.05, -.07, .04), (.20, .15, .12)), cap(p, c + V(.17, -.10, .08), c + V(-.06, -.17, .14), .070, .050), .06), cap(p, c + V(-.02, .02, .13), c + V(-.15, .00, .16), .040, .034)), c - .45, c + .45, .013, n, .4)
    for j, l in ((0, 1.15), (.5, .62)): u = t + j * np.pi / 6; e = V(np.sin(u), np.cos(u), 0); b = RC + e * (R + (.62 if j == 0 else .40)); crystal(mr, ("gold", "gold_b"), [b, b + e * l * .22, b + e * l], [.02, .12 if j == 0 else .08, 0], 6)
# ---- six hands, with sleeves and without arms -------------------------------------------------------------------------
def hand(n, wrist, d, up, k, curl):
    """d is where the fingers point, up the back of the hand; made for the left side and mirrored."""
    d = unit(*d); up = V(*up); up = unit(*(up - d * (up @ d))); s = np.cross(up, d); W = V(*wrist); M = np.stack([s, up, d], 1); o = lambda x, y, z: W + M @ V(x, y, z) * k; into = lambda p: (p - W) @ M / k; [a.bone(n + q, "chest", f(W)) for q, f in (("l", at), ("r", flip))]
    palm = lambda p: (lambda q: smin(ell(q, (0, 0, .48), (.40, .17, .46)), cap(q, (0, .02, -.55), (0, .02, .25), .20, .24), .15))(into(p)) * k
    F = [([o(x, .02, .80), o(x * 1.18, .06 - .1 * curl, 1.18), o(x * 1.26, .0 - .42 * curl, 1.50), o(x * 1.28, -.05 - .95 * curl, 1.68)], .105) for x in (-.30, -.10, .11, .30)] + [([o(-.30, -.02, .25), o(-.62, -.06, .50), o(-.70, -.12 - .2 * curl, .86)], .11)]
    f = lambda p: smin(palm(p), least(*[rope(p, [at(c) for c in P], list(np.linspace(r, r * .55, len(P)) * k), .03, 6) for P, r in F]), .06 * k)
    a.shape("skin", f, *around([o(-.8, -1, -.6), o(.8, .4, 1.8), o(-.8, .4, 1.8), o(.8, -1, -.6), W], .15), .026, n, .4, True)
    sl = lambda q, o_=0.: np.hypot(q[..., 0], q[..., 1] * 1.1) - np.interp(q[..., 2], [-2.3, -1.4, -.1], [.02, .42, .74]) - o_ - .035 * np.sin(np.arctan2(q[..., 0], q[..., 1]) * 9) * ss(-2., 0, q[..., 2])
    bx = around([o(x, y, z) for x in (-.9, .9) for y in (-.9, .9) for z in (-2.4, .1)], .1)
    a.shape("cream", lambda p: (lambda q: most(np.abs(sl(q)) - .05, q[..., 2] + .06, -2.25 - q[..., 2]))(into(p)) * k * .8, *bx, .034, n, .35, True); a.shape("gold", lambda p: (lambda q: np.maximum(np.abs(sl(q, .02)) - .08, np.abs(q[..., 2] + .10) - .075))(into(p)) * k * .8, *bx, .030, n, .35, True)
    a.shape("deep", lambda p: (lambda q: np.maximum(np.abs(sl(q, -.12)) - .045, np.maximum(q[..., 2] + .10, -2. - q[..., 2])))(into(p)) * k * .8, *bx, .044, n, .3, True)
hand("up_", (2.75, 5.35, .9), (.35, 1., .15), (-.3, .1, -1), .92, .12)
hand("mid_", (3.35, 3.55, 1.7), (.55, .10, 1.), (.1, 1, -.1), 1.12, .05)
hand("low_", (1.75, 1.95, 2.35), (-.45, -.35, 1.), (.25, 1, .3), 1.00, .25)
a.write()

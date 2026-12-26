"""Sculpts Avessa, what guards the way to something new: the old Tree itself, torn out and turned upside down, and in it everything that has ever lived and died, grown into one being.
Its roots are in the air and its crown is on the ground, where its branches have become legs and arms. On its left side the beasts still live and it still blossoms; on its right side the same beasts are bones. Above them all it carries a face, half of it asleep and half a skull, and its rings look at you out of its belly. When it opens, the sawn end splits along its cracks, and all its years burn inside.
In units of twelve metres, with the ground at 0. Writes godot/showcase/avessa.glb. Usage: python tools/sculpt/avessa.py
"""
from finals import *

a = Aspect("avessa"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 5.0, 0)); a.bone("chest", "body", (0, 7.4, 0)); rng = np.random.default_rng(11)
SIDE = (("l", 1), ("r", -1)); mir = lambda s, c: V(c[0] * s, c[1], c[2]); fl = follow(["body", "chest"], [(0, 3, 0), (0, 7, 0), (0, 10, 0)], .8)
# ---- the trunk, upside down: wide above, where the roots begin ------------------------------------------------------------
def bark(p): an = np.arctan2(p[..., 0], p[..., 2]); u = an * 10 + .9 * np.sin(p[..., 1] * 1.6 + an * 2) + .4 * np.sin(p[..., 1] * 4); return .17 * np.abs(np.sin(u * .5)) ** .6 + .03 * np.sin(an * 31 + p[..., 1] * 4)
def trunk0(p): d = rope(p, [(0, 3.3, 0), (.15, 5.2, .1), (-.1, 7.4, 0), (0, 9.4, -.2)], [1.25, 1.55, 1.65, 2.2], .1, 9); return smin(d, ell(sx(p), (1.5, 8.7, .0), (1.5, 1.0, 1.15)), .6)
FC = V(0, 5.75, 1.95); FD = unit(0, -.06, 1.); FU = unit(0, 1., .06); s_ = np.cross(FU, FD); EC = V(.10, .08); O = FC + s_ * EC[0] + FU * EC[1]
trunk = lambda p: smin(trunk0(p) - bark(p) + .10, smax(cap(p, at(FC - FD * 1.6), at(FC + FD * .4), 1.75, 1.58) - .6 * bark(p), (p - FC) @ FD, .05), .25)
split = lambda p: p[..., 0] + .30 * np.sin(p[..., 1] * 1.3) + .14 * np.sin(p[..., 1] * 4 + p[..., 2] * 2); TB = ((-3.3, 1.8, -2.7), (3.3, 11.6, 2.2))
a.shape("bark", lambda p: np.maximum(trunk(p), -split(p)), *TB, .056, fl, .4); a.shape("ash", lambda p: np.maximum(trunk(p), split(p)), *TB, .056, fl, .4)
# ---- the sawn end in its belly: seven wedges that open like petals ------------------------------------------------------------------
N = 7; WA = np.cumsum([0, .95, .80, 1.0, .85, .95, .80])
def flat(p): q = p - FC; return q @ s_, q @ FU, q @ FD
def rings(p): x, y, z = flat(p); x, y = x - EC[0] * .9, y - EC[1] * .9; t = np.arctan2(x, y); return np.hypot(x, y) * (1 + .035 * np.sin(t * 3 + 1) + .02 * np.sin(t * 7))
def wedge(k, g):
    a0, a1 = WA[k], WA[(k + 1) % N] + (2 * np.pi if k == N - 1 else 0)
    def f(p): x, y, z = flat(p); x, y = x - EC[0], y - EC[1]; r = np.hypot(x, y); t = np.arctan2(x, y) + .07 * np.sin(r * 9); e = np.abs((t - (a0 + a1) / 2 + np.pi) % (2 * np.pi) - np.pi) - (a1 - a0) / 2; return np.where(np.abs(e) < 1.3, np.sin(np.clip(e, -1.3, 1.3)) * r, r) + g
    return f, (a0 + a1) / 2
FB = around([FC + s_ * i * 1.75 + FU * j * 1.75 + FD * k for i in (-1, 1) for j in (-1, 1) for k in (-.4, .4)], .05)
for k in range(N):
    f, mid = wedge(k, .018); d = s_ * np.sin(mid) + FU * np.cos(mid); n = f"petal{k}"; a.bone(n, "body", FC + d * 1.42)
    a.shape("wood", lambda p, f=f: most(rings(p) - 1.48, np.abs(flat(p)[2] - .06 - .02 * np.sin(rings(p) * 44)) - .14, f(p), .40 - rings(p)), *FB, .028, n, .4)
    a.shape("ring", lambda p, f=f: most(np.abs(flat(p)[2] - .20) - .035, np.abs(every_(rings(p) - .56, .19)) - .022 - .014 * np.sin(np.arctan2(flat(p)[0], flat(p)[1]) * 5), rings(p) - 1.40, f(p) + .02, .46 - rings(p)), *FB, .021, n, .4)
a.bone("eye", "body", FC); m = a.faces("eye"); orb(m, "iris", O + FD * .02, .34, 16); m.tube("pupil", [O + FD * .30 - FU * .23, O + FD * .37, O + FD * .30 + FU * .23], [.004, .08, .004], 6)
a.shape("pit", lambda p: most(np.abs(rings(p) - .42) - .05, np.abs(flat(p)[2] - .02) - .24), *FB, .024, "eye", .4); a.shape("pit", lambda p: most(rings(p) - 1.44, np.abs(flat(p)[2] + .30) - .05), *FB, .04, "body", .3)
m = a.faces("body")
for k in range(5): r = .50 + k * .21; m.tube("fire", [O - FD * .22 + (s_ * np.sin(t) + FU * np.cos(t)) * r for t in np.linspace(0, 2 * np.pi, 41)], .05, 5)
knot = lambda p, b=.05: b * np.sin(p[..., 1] * 5.3 + p[..., 0] * 4.1) * np.sin(p[..., 2] * 4.7 + p[..., 1] * 2.2) + .022 * np.sin((p[..., 0] + p[..., 2]) * 15)
def limb(part, names, up, P, R, h=.040, keep=.34): f = a.limb(names, up, [at(c) for c in P]); a.shape(part, lambda p: rope(p, [at(c) for c in P], R, .05, 8) - knot(p, .04), *around(P, max(R) + .12), h, f, keep); return f
def leaves(m, pts, n, r, big=.34):
    """What still grows on the living side."""
    for _ in range(n): c = V(*pts[rng.integers(len(pts))]) + rng.normal(0, r, 3); d = unit(*rng.normal(size=3)) + V(0, -.5, 0); blade(m, ("leaf", "leaf_b", "leaf")[rng.integers(3)], c, d, rng.normal(size=3), big * rng.uniform(.7, 1.3), big * .34, .15, 3)
def blossom(m, c, n, r): M = frame(n); [blade(m, "bloom", c, M @ V(np.cos(t), np.sin(t), .45), M[:, 2], r, r * .36, .1, 4) for t in np.arange(6) * np.pi / 3]; orb(m, "iris", V(*c) + M[:, 2] * r * .15, r * .22, 8)
# ---- legs: the crown of the Tree, on the ground. No two of them belong to the same creature --------------------------------------------
LEG = [((1.1, 3.9, .7), (3.3, 4.3, 2.5), (3.2, 1.9, 3.5), (4.1, .35, 4.6)), ((1.2, 3.8, -.2), (4.5, 5.0, .2), (5.6, 2.3, .6), (6.4, .30, 1.0)), ((.9, 3.8, -.9), (3.1, 4.8, -2.9), (4.0, 2.2, -3.7), (4.6, .30, -4.6))]
for q, s in SIDE:
    skin, bone = ("bark", "wood") if s > 0 else ("ash", "bone")
    for i, L_ in enumerate(LEG):
        P = [mir(s, c) for c in L_]; k = 1. if s > 0 else .78; w = limb(skin, [f"leg{i}a_{q}", f"leg{i}b_{q}", f"leg{i}c_{q}"], "body", P, [.60 * k, .46 * k, .34 * k, .27 * k]); foot = f"leg{i}c_{q}"; F = P[3]; d = unit(*((P[3] - P[2]) * V(1, 0, 1)))
        if i == 0: f, bx = hand_of(F + V(0, .1, 0), d + V(0, -.08, 0), (0, 1, 0), 1.0, .22, 1.15 if s > 0 else .62); a.shape(skin if s > 0 else bone, f, *bx, .034, foot, .4)
        elif i == 1:
            for t in (-.55, 0, .55, np.pi): M = frame(d); e = M @ V(np.sin(t), 0, np.cos(t)); crystal(a.faces(foot), (bone, bone) if s < 0 else ("bark_b", "bark"), [F, F + e * .55 + V(0, .16, 0), F + e * 1.15 + V(0, -.28, 0)], [.20 * k, .16 * k, 0], 6)
        else: a.shape(skin, lambda p, F=F: smax(smin(cap(p, at(F + V(0, .5, 0)), at(F + V(0, .05, 0)), .30, .46), cap(p, at(F), at(F + d * .3), .42, .34), .1), -.22 - p[..., 1], .04), *around([F], .95), .036, foot, .4)
        if s > 0: leaves(a.faces(w), [P[0] * (1 - t) + P[1] * t + V(0, .4, 0) for t in (.4, .6, .8, 1)] + [P[1] * (1 - t) + P[2] * t for t in (.2, .4)], 26, .34)
        else:
            for t in (.35, .65, .95): c = P[0] * (1 - t) + P[1] * t; e = unit(*(rng.normal(size=3) * .4 + V(0, 1, 0))); crystal(a.faces(w), ("ash", "bone"), [c, c + e * .6, c + e * 1.15 + V(.2 * s, 0, .1)], [.14, .09, 0], 5)
# ---- the beasts that grow out of it: alive on one side, bones on the other --------------------------------------------------------------------
BEAST = [("stag", (1.7, 8.9, .5), (3.0, 9.6, 1.5), (3.7, 10.5, 2.3), (.55, -.10, 1.), 1.35), ("bird", (1.6, 6.9, .6), (3.2, 7.1, 1.3), (4.3, 7.5, 2.0), (.75, -.08, .8), 1.25), ("hare", (1.0, 3.9, .9), (1.7, 3.0, 2.0), (1.75, 2.75, 2.9), (.25, -.05, 1.), 1.10), ("fish", (1.7, 7.8, -.4), (3.6, 8.4, -1.0), (5.0, 8.9, -.9), (1., .05, .35), 1.45), ("stag", (1.2, 4.6, 1.0), (2.4, 4.9, 2.3), (2.75, 5.3, 3.1), (.45, -.15, 1.), .85)]
for q, s in SIDE:
    skin, dead = ("bark", False) if s > 0 else ("ash", True)
    for i, (kind, p0, p1, p2, d, k) in enumerate(BEAST):
        n = f"beast{i}_{q}"; P = [mir(s, c) for c in (p0, p1, p2)]; e = P[2] - unit(*mir(s, d)) * .28 * k; w = limb(skin, [f"neck{i}a_{q}", f"neck{i}b_{q}"], "chest" if p0[1] > 6 else "body", [P[0], P[1], e], [.62 * k, .42 * k, .34 * k] if s > 0 else [.42 * k, .24 * k, .17 * k])
        o, M = beast(a, n, f"neck{i}b_{q}", kind, P[2], mir(s, d), k, dead, ("fawn", "iris", "pupil", "wood") if s > 0 else ("bone", "iris", "pupil", "bone_b")); m = a.faces(n)
        if s < 0:
            for t in np.linspace(.25, .95, 6): c, dd = along([P[0], P[1], e], t); crystal(a.faces(w), ("bone", "bone_b"), [c, c + V(0, .30 * k, -.05), c + V(0, .55 * k, -.18)], [.13 * k, .09 * k, 0], 4)
        else: leaves(a.faces(w), [along([P[0], P[1], e], t)[0] + V(0, .2, 0) for t in np.linspace(.1, .8, 6)], 24, .30)
        if kind == "stag":
            for u in (-1, 1):                            # antlers that branch, green or bare
                Q = [o(u * .16, .30, -.06), o(u * .50, .85, -.25), o(u * .55, 1.45, -.15), o(u * .30, 1.95, .10)]; m.tube("wood" if s > 0 else "bone", [along(Q, t)[0] for t in np.linspace(0, 1, 9)], np.linspace(.085, .02, 9) * k, 6)
                for t, e_ in ((.35, (u * .5, .25, .5)), (.60, (u * .7, .45, -.1)), (.80, (u * -.2, .5, .35))): c = along(Q, t)[0]; v = M @ V(*e_) * k; m.tube("wood" if s > 0 else "bone", [c, c + v * .6, c + v], [.05 * k, .035 * k, .006], 5)
                if s > 0: leaves(m, [along(Q, t)[0] for t in (.45, .7, .9, 1)], 12, .16 * k, .28); blossom(m, Q[3], M[:, 2] + V(0, .4, 0), .30 * k)
# ---- arms that reach out of the heap --------------------------------------------------------------------------------------------------------------
ARM = [((1.9, 9.2, -.2), (4.4, 10.8, .2), (6.6, 10.4, 1.3), (.9, .15, .5), .95), ((1.9, 8.2, -.5), (5.3, 6.9, -.6), (7.6, 7.0, .6), (.9, .25, .4), .90), ((1.5, 5.6, .4), (3.9, 5.9, 1.4), (5.6, 4.9, 2.4), (.7, -.1, .8), .75)]
for q, s in SIDE:
    for i, (p0, p1, p2, d, k) in enumerate(ARM):
        P = [mir(s, c) for c in (p0, p1, p2)]; w = limb("bark" if s > 0 else "ash", [f"arm{i}a_{q}", f"arm{i}b_{q}"], "chest" if i < 2 else "body", P, [.48, .30, .20] if s > 0 else [.34, .19, .12]); n = f"palm{i}_{q}"; a.bone(n, f"arm{i}b_{q}", P[2]); f, bx = hand_of(P[2] + unit(*mir(s, d)) * .30, mir(s, d), mir(s, (-.3, 1, -.2)), k, .30, 1. if s > 0 else .52); a.shape("fawn" if s > 0 else "bone", f, *bx, .028, n, .4)
        if s > 0: leaves(a.faces(w), [along(P, t)[0] for t in np.linspace(.3, .95, 7)], 26, .22); blossom(a.faces(w), along(P, .55)[0] + V(0, .32, .1), (0, 1, .6), .42)
# ---- the neck and the face above them all, half asleep and half a skull -----------------------------------------------------------------------------------
NP = [(0, 9.3, .9), (.12, 10.6, 1.6), (0, 12.0, 1.75)]; w = a.limb(["neckc0", "neckc1"], "chest", NP); nk = lambda p: rope(p, NP, [.62, .36, .27], .05, 8) - knot(p, .02)
a.shape("fawn", lambda p: np.maximum(nk(p), -p[..., 0]), *around(NP, .8), .030, w, .4); a.shape("bone", lambda p: np.maximum(nk(p) + .05 + .05 * np.sin(p[..., 1] * 16), p[..., 0]), *around(NP, .8), .026, w, .4)
HC = V(0, 12.75, 1.95); a.bone("face", "neckc1", (0, 12.1, 1.8)); FK = 1.02; loc = lambda p: (p - HC) / FK
def mask(q): d = smin(ell(q, (0, .22, -.02), (.74, .84, .70)), ell(q, (0, -.40, .16), (.46, .60, .50)), .30); d = smin(d, cap(q, (0, .20, .62), (0, -.16, .80), .055, .085), .10); r = sx(q); d = smin(d, ell(r, (.30, -.22, .40), (.22, .18, .20)), .16); return smax(d, -ell(r, (.32, .07, .84), (.22, .13, .17)), .12)
def bones_(q): r = sx(q); d = smin(ell(q, (0, .24, -.04), (.72, .82, .70)), ell(q, (0, -.42, .14), (.36, .50, .44)), .22); d = smin(d, cap(r, (.30, -.10, .52), (.60, -.02, .20), .10, .09), .08); return smax(smax(smax(d, -ell(r, (.29, .06, .66), (.20, .22, .24)), .04), -ell(r, (.06, -.20, .66), (.07, .13, .16)), .03), -most(np.abs(q[..., 1] + .60) - .012, .1 - q[..., 2]), .01)
FBX = (HC - 1.15, HC + 1.15); sp = lambda q: q[..., 0] + .05 * np.sin(q[..., 1] * 7)
a.shape("fawn", lambda p: (lambda q: np.maximum(mask(q), .012 - sp(q)) * FK)(loc(p)), *FBX, .020, "face", .5); a.shape("bone", lambda p: (lambda q: np.maximum(bones_(q), sp(q) + .012) * FK)(loc(p)), *FBX, .020, "face", .5); a.shape("fire", lambda p: (lambda q: np.maximum(bones_(q) + .035, np.abs(sp(q)) - .03) * FK)(loc(p)), *FBX, .030, "face", .4)
def lids(q): x, y = q[..., 0] - .32, q[..., 1] - .035; return np.maximum(np.abs(y + .075 - 1.55 * x * x) - (.026 - .04 * np.abs(x)), np.abs(x) - .23)
a.shape("pupil", lambda p: (lambda q: np.maximum(paint(mask, lids, .022)(q), .1 - q[..., 2]) * FK)(loc(p)), *FBX, .011, "face", .5); a.shape("ring", lambda p: (lambda q: np.maximum(paint(mask, lambda q: ell(q * V(1, 1, 0), (0, -.555, 0), (.13, .045, 1)), .014)(q), np.maximum(.02 - sp(q), .1 - q[..., 2])) * FK)(loc(p)), *FBX, .011, "face", .5)
m = a.faces("face"); orb(m, "pupil", HC + V(-.29, .06, .46) * FK, .21, 12); orb(m, "iris", HC + V(-.29, .06, .62) * FK, .085, 10)
for i in range(5): x = -.05 - .075 * i; z = .60 - .5 * x * x; m.box("bone_b", HC[0] + x - .030, HC[0] + x + .030, HC[1] - .72, HC[1] - .50, HC[2] + z - .10, HC[2] + z - .02)
for i in range(9): t = -.2 + i * .30; c = HC + V(np.sin(t) * .62, .45 + np.cos(t) * .42, .10 - .1 * (i % 2)); (blossom(m, c + V(.05, 0, .25), V(np.sin(t), .5, .8), .34 - .02 * i) if i % 3 == 0 else leaves(m, [c], 5, .10, .34)) if t > -.1 else None
# ---- the roots, high in the air: a crown behind the face ------------------------------------------------------------------------------------------------------------
BASE = V(0, 9.6, -.5)
for i in range(16):
    k = (i + .5) / 16; t = -1.45 + 2.9 * k; z = -.5 - .9 * (i % 3); l = 5.2 + 1.0 * np.cos(t * 1.4) + .7 * np.sin(i * 2.3); d = V(np.sin(t), np.cos(t) * .95 + .12, 0); n_ = V(np.cos(t), -np.sin(t), 0) * (.6 if i % 2 else -.6); r = .46
    P = [BASE + V(np.sin(t) * 1.3, -.3, 0), BASE + d * l * .35 + V(0, 0, z * .4) + n_ * .3, BASE + d * l * .62 + V(0, 0, z) - n_ * .5, BASE + d * l * .85 + V(0, 0, z * 1.1) + n_ * .4, BASE + d * l * 1.12 + V(0, 0, z * 1.2) - n_ * .3]; w = a.limb([f"r{i}a", f"r{i}b"], "chest", [P[0], P[2], P[4]])
    T = [[P[j], P[j] + d * .5 + n_ * u, P[j] + d * 1.15 + n_ * u * 1.5 + V(0, .15, .1)] for j, u in ((2, .8), (3, -.9), (3, .5))]
    a.shape("root" if t > 0 else "bone", lambda p, P=P, T=T, r=r: smin(rope(p, [at(c) for c in P], [r * 1.25, r, r * .68, r * .42, .02], .06, 8) - knot(p, .03), least(*[rope(p, [at(c) for c in q], [r * .34, r * .22, .012], .03, 5) for q in T]), .08), *around(P + [c for q in T for c in q], .45), .046, w, .30)
# ---- the ten husks where the aspects used to be ------------------------------------------------------------------------------------------------------------------------------
for i, c in enumerate([(3.9, 4.6, .6), (-3.9, 4.6, .6), (5.0, 9.9, .2), (-5.0, 9.9, .2), (6.3, 6.6, .0), (-6.3, 6.6, .0), (2.6, 3.9, -2.2), (-2.6, 3.9, -2.2), (2.6, 3.9, 1.9), (-2.6, 3.9, 1.9)]):
    c = V(*c); l = .7 + .6 * ((i * 7) % 5) / 5; b = c - V(0, l + .30, 0); n = f"husk{i}"; a.bone(n, "chest" if c[1] > 6 else "body", c); m = a.faces(n); m.tube("root", [c + V(0, .3, 0), c - V(0, l * .5, -.05), c - V(0, l, 0)], [.05, .035, .03], 5)
    a.shape("husk", lambda p, b=b, t=i: smax(np.abs(ell(p, b, (.28, .34, .28)) - .02 * np.sin(np.arctan2(p[..., 0] - b[0], p[..., 2] - b[2]) * 8)) - .030, -ell(p, b + V(.14 * np.sin(t), -.10, .22), (.18, .22, .20)), .015), b - .45, b + .45, .022, n, .4); orb(m, "iris", b - V(0, .03, 0), .10, 8)
a.write()

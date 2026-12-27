"""Sculpts Afã, the second being behind Alvor's door: a king of nothing, who can never stop.
He is of the same grey stuff as Olvido, and his face is rubbed out as well. The crown is what lives: it burns, as wide as his shoulders, and carries him on threads of gold. Two arms of paper reach up to take it off, and cannot. It has pulled him onwards for so long that his cloak is worn to white ribbons. His whole kingdom is a planet that he can walk round in a minute, with one throne on it, in which he has never sat.
In units of ten metres, with the ground at 0. Writes godot/showcase/afa.glb and afa_world.glb. Usage: python tools/sculpt/afa.py
"""
from grey import *

a = Aspect("afa"); a.bone("root", None, (0, 0, 0)); a.bone("hip", "root", (0, 4.6, 0)); a.bone("chest", "hip", (0, 5.6, .05)); a.bone("head", "chest", (0, 7.7, .45)); a.bone("crown", "root", (0, 9.6, .35)); rng = np.random.default_rng(8)
fl = follow(["hip", "chest"], [(0, 4.2, 0), (0, 5.6, 0), (0, 7.6, .2)])
def trunk(p):                                          # broad above and drawn in below: starved, and upright
    q = sx(p); d = smin(ell(p, (0, 6.75, -.05), (1.75, 1.30, 1.02)), ell(p, (0, 5.35, -.05), (.92, 1.30, .68)), .45); d = smin(d, ell(p, (0, 4.45, -.05), (1.02, .62, .74)), .3); d = smin(d, ell(q, (1.72, 7.35, -.05), (.92, .74, .82)), .35); d = smin(d, cap(p, (0, 7.5, .05), (0, 8.2, .50), .55, .36), .45)
    d = smax(d, -cap(q, (.18, 5.95, .75), (1.10, 5.45, .25), .08, .15), .30); return d + .030 * np.sin((p[..., 1] + .35 * np.abs(p[..., 0])) * 13) * ss(.1, .6, p[..., 2]) * ss(7.0, 6.3, p[..., 1]) * ss(5.4, 5.9, p[..., 1])
gone = lambda p: np.maximum(torn(p, (-.55, 6.35, .9), (.85, 1.45, 1.5)), -.1 - p[..., 2])
body(a, trunk, (-3.0, 3.5, -1.6), (3.0, 8.7, 1.7), fl, gone, (-1.6, .6, 5.0, 7.7, 19), .050); head(a, (0, 8.45, .72), (0, 7.9, .35), .98)
A = [(1.95, 7.35, -.05), (2.75, 5.30, -.15), (2.35, 3.55, 1.05)]; P2 = V(*A[2])
for q, s in (("l", 1), ("r", -1)):
    d = V(.1 * s, -.85, .45) if s > 0 else V(.86, -.35, .38); arm(a, [f"arm0_{q}", f"arm1_{q}", f"hand_{q}"], "chest", [(x * s, y, z) for x, y, z in A], (.56, .36, .24), (d, (s, .2, .4) if s > 0 else (.2, 1, .2), 1.0 if s > 0 else .82, .50 if s > 0 else 1.15, .85, .40), rng, sheets=12)
    arm(a, [f"reach0_{q}", f"reach1_{q}", f"grip_{q}"], "chest", [(s * .95, 7.25, -.45), (s * 3.05, 7.95, -.95), (s * 2.42, 9.55, .05)], (.34, .20, .15), ((-s * .45, 1., .1), (s, .3, .2), .80, .75, .70, .22), rng, .15, 6, 6, .034)
for q, s, G in (("l", 1, [(.52, 4.35, .0), (.78, 2.60, 1.05), (.66, .42, .60)]), ("r", -1, [(-.52, 4.35, .0), (-.74, 2.45, -.15), (-.62, .95, -1.75)])): leg(a, [f"leg0_{q}", f"leg1_{q}", f"foot_{q}"], "hip", G, (.55, .34, .24), (0, -.05, 1.) if s > 0 else (0, -.75, .8))
# ---- the crown: it lives, and it holds all the rest --------------------------------------------------------------------------------------------
C = V(0, 10.0, .40); m = a.faces("crown"); CM = frame((.0, 1., .18)); on = lambda t, r, h: C + CM @ V(np.sin(t) * r, -np.cos(t) * r, h)
T = np.linspace(0, 2 * np.pi, 61); R = 1.95
for r, h, w_, part in ((R, 0, .15, "gold"), (R + .03, .34, .075, "gold"), (R - .16, .17, .06, "flame")): m.tube(part, [on(t, r, h) for t in T], w_, 7)
for i in range(18):
    t = i * 2 * np.pi / 18; big = i % 3 == 0; l = (3.0 if i % 6 == 0 else 2.35) if big else 1.15 + .25 * (i % 2); lean_ = .50 if big else .30
    crystal(m, ("gold", "gold_b"), [on(t, R, .05), on(t, R + lean_ * .35, l * .30), on(t, R + lean_ * .62, l * .62), on(t, R + lean_, l)], [.13, .30 if big else .17, .15 if big else .08, 0], 4, t)
    if big: orb(m, "flame", on(t, R + .13, .20), .19, 10); crystal(m, ("flame", "flame"), [on(t, R + lean_ + .02, l + .10), on(t, R + lean_ + .04, l + .28), on(t, R + lean_ + .08, l + .66)], [.02, .11, 0], 6)
for k in range(7): t = k * 2 * np.pi / 7 + .3; crystal(m, ("flame", "flame"), [on(t, R * .55, -.35), on(t, R * .50, .30), on(t + .1, R * .28, 1.4 + .5 * (k % 3))], [.02, .20, 0], 6)
# threads of gold from the crown to every plate
ENDS = [("chest", (.55, 7.45, .35)), ("chest", (-.55, 7.45, .35)), ("chest", (0, 7.35, -.7)), ("head", (.45, 8.95, .75)), ("head", (-.45, 8.95, .75)), ("arm0_l", (1.95, 8.1, .1)), ("arm0_r", (-1.95, 8.1, .1)), ("arm1_l", (2.72, 5.45, -.2)), ("arm1_r", (-2.72, 5.45, -.2)), ("hand_l", (2.42, 3.6, 1.0)), ("hand_r", (-2.42, 3.6, 1.0)), ("hip", (.85, 5.0, -.3)), ("hip", (-.85, 5.0, -.3)), ("leg1_l", (.8, 2.95, 1.35)), ("leg1_r", (-.8, 2.75, .15))]
for i, (b, e) in enumerate(ENDS):
    e = V(*e); t = np.arctan2(e[0], e[2] - .35) if L(e * V(1, 0, 1)) > .3 else np.pi; t = np.arctan2(e[0], -(-(e[2] - .35))); s_ = on(np.pi - t, R - .05, -.12); mm = a.faces(lambda v, b=b, s_=s_, e=e: (lambda k: {"crown": 1 - k, b: k})(np.clip(((v - s_) @ (e - s_)) / ((e - s_) @ (e - s_)), 0, 1)))
    mm.tube("flame", [s_ + (e - s_) * u for u in np.linspace(0, 1, 9)], .036, 5); orb(a.faces(b), "gold", e, .075, 8)
# ---- the cloak, worn to ribbons, blown back by a run without an end -----------------------------------------------------------------------------
for i in range(13):
    x = -1.75 + 3.5 * i / 12; n = [f"cloak{i}a", f"cloak{i}b", f"cloak{i}c"]; l = 1. + .22 * np.sin(i * 2.3); P = [V(x * .80, 7.75 - .25 * abs(x) / 1.7, -.62), V(x * 1.05, 6.3, -1.75), V(x * 1.35 + .2 * np.sin(i), 4.6 - .3 * l, -3.2 * l), V(x * 1.7 + .5 * np.sin(i * 1.7), 3.3 + .8 * np.sin(i * 1.3), -5.2 * l)]; wt = a.limb(n, "chest", P); m = a.faces(wt); S = [along(P, t)[0] for t in np.linspace(0, 1, 17)]
    for j in range(16):
        u0, u1 = j / 16, (j + 1) / 16; wd = lambda u: (.40 - .30 * u ** 2) * (1 + .22 * np.sin(u * 21 + i * 2)) * (u < .999)
        q = [S[j] - V(wd(u0), 0, 0), S[j] + V(wd(u0), 0, 0), S[j + 1] + V(wd(u1), 0, 0), S[j + 1] - V(wd(u1), 0, 0)]
        if wd(u1) == 0: q = q[:2] + [S[j + 1]]
        [m.face("paper" if i % 3 else "grey_b", *[c + V(0, .02, -.02) * f for c in q], out=V(0, .8, -.6) * f) for f in (1, -1)]
# ---- the sword, as long as he is tall, notched by everything he has run past ---------------------------------------------------------------------
G = P2 * V(-1, 1, 1) + V(.62, -.62, .30); a.bone("sword", "hand_r", G); m = a.faces("sword"); D = unit(-.42, -.10, .95); U = unit(*(V(0, 1, 0) - D * D[1])); S_ = np.cross(U, D); o = lambda x, y, z: G + S_ * x + U * y + D * z
m.tube("grey_b", [o(0, 0, -1.0), o(0, 0, .55)], .085, 8); orb(m, "gold", o(0, 0, -1.08), .16, 10); m.tube("gold", [o(0, -.85, .62), o(0, -.3, .50), o(0, .3, .50), o(0, .85, .62)], [.05, .10, .10, .05], 6)
cut_ = lambda z, at_: min([1.] + [.45 + 5 * abs(z - c) for c in at_]); Z = np.unique(np.concatenate([np.linspace(.55, 7.0, 24)] + [[c - .11, c, c + .11] for c in (2.1, 3.3, 3.75, 5.2, 1.6, 4.4, 5.9)] + [[8.0]])); up = [.40 * (1 - .035 * z) * cut_(z, (2.1, 3.75, 5.2)) for z in Z]; dn_ = [.40 * (1 - .035 * z) * cut_(z, (1.6, 3.3, 4.4, 5.9)) for z in Z]; up[-1] = dn_[-1] = .02
for i in range(len(Z) - 1):
    for sg in (1, -1):
        for v, arr in ((1, up), (-1, dn_)): m.face("paper" if (v > 0) == (sg > 0) else "grey", o(.09 * sg * (i < len(Z) - 2), 0, Z[i]), o(0, v * arr[i], Z[i]), o(0, v * arr[i + 1], Z[i + 1]), o(.09 * sg * (i + 1 < len(Z) - 2), 0, Z[i + 1]), out=S_ * sg)
loose(a, 18, rng, 2.8, 5.4, 2., 9.)
a.write()
# ---- his kingdom ------------------------------------------------------------------------------------------------------------------------------------
b = Aspect("afa_world"); b.bone("root", None, (0, 0, 0)); [b.bone(n, "root", (0, 0, 0)) for n in ("a", "b", "c")]; R_ = 6.0; O = V(0, -R_, 0); craters = [(unit(*rng.normal(size=3)), rng.uniform(.4, 1.3)) for _ in range(46)]
def planet(p):
    q = p - O; r = L(q); n = q / np.maximum(r, 1e-6)[..., None]; h = .05 * np.sin(n[..., 0] * 9 + 2 * np.sin(n[..., 1] * 5)) + .03 * np.sin(n[..., 2] * 17 + n[..., 0] * 11)
    for c, k in craters:
        if c[1] > .90: continue
        d = np.arccos(np.clip(n @ c, -1, 1)) * R_ / k; h = h - .16 * k * np.exp(-(d * 1.35) ** 4) + .07 * k * np.exp(-((d - 1) * 5) ** 2)
    path = np.abs(n[..., 0] + .03 * np.sin(n[..., 1] * 6)); return (r - R_ - h + .10 * np.exp(-(path * R_ / .75) ** 4)) * .8        # the way that he has worn into it, all round
b.shape("dust", planet, O - R_ - .4, O + R_ + .4, .10, "root", .4)
m = b.faces("root")
with m.at(1.9, -.18, -.4, -.5):
    for k in range(4): m.box("stone", -1.25 + .16 * k, 1.25 - .16 * k, .16 * k - .3, .16 * (k + 1), -1.0 + .10 * k, 1.35 - .26 * k)
    m.box("stone_b", -.62, .62, .64, 1.22, -.62, .32); m.slab("stone_b", [(-.66, .64), (-.66, 1.6), (0, 1.6), (.66, 1.6), (.66, .64)], [(-.66, .66), (-.60, 3.5), (0, 4.25), (.60, 3.5), (.66, .66)], -.78, -.55); m.box("cloth", -.50, .50, 1.22, 1.29, -.54, .30)
    for s in (-1, 1): m.box("stone_b", s * .66 - .11, s * .66 + .11, .64, 1.72, -.60, .36); crystal(m, ("stone", "stone_b"), [(s * .66, 3.3, -.66), (s * .72, 3.9, -.66), (s * .74, 4.7, -.70)], [.12, .13, 0], 4)
    crystal(m, ("gold", "gold_b"), [(0, 4.0, -.66), (0, 4.45, -.66), (0, 5.2, -.68)], [.12, .16, 0], 4)
b.write()

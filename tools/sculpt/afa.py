"""Sculpts Afã, the second being behind Alvor's door: a king of nothing, who can never stop.
There is nobody in the armour. The crown is what lives: it burns, as wide as his shoulders, and the empty grey giant hangs from it on threads of gold, helmet, plates, sword and all. It has pulled him onwards for so long that his cloak is worn to ribbons. His whole kingdom is a planet that he can walk round in a minute, with one throne on it, in which he has never sat.
In units of ten metres, with the ground at 0. Writes godot/showcase/afa.glb and afa_world.glb. Usage: python tools/sculpt/afa.py
"""
from finals import *

a = Aspect("afa"); a.bone("root", None, (0, 0, 0)); a.bone("hip", "root", (0, 4.6, 0)); a.bone("chest", "hip", (0, 5.6, .05)); a.bone("head", "chest", (0, 7.7, .45)); a.bone("crown", "root", (0, 9.6, .35)); rng = np.random.default_rng(8)
# ---- what the plates hang on: nearly nothing, dark --------------------------------------------------------------------------------
fl = follow(["hip", "chest"], [(0, 4.2, 0), (0, 5.6, 0), (0, 7.6, .2)]); a.shape("void", lambda p: smin(rope(p, [(0, 4.3, 0), (0, 5.5, .0), (0, 6.9, .1), (0, 7.5, .35)], [.42, .30, .75, .22], .1, 6), ell(p, (0, 4.35, 0), (.62, .35, .42)), .2), (-1.1, 3.8, -1), (1.1, 8.1, 1.1), .045, fl, .35)
# ---- breastplate: ribs of iron over a hollow ---------------------------------------------------------------------------------------
torso = lambda p: smin(ell(p, (0, 6.65, .05), (1.35, 1.15, .92)), ell(p, (0, 5.75, .10), (.82, .75, .66)), .35)
def shell(p):
    d = np.abs(torso(p)) - .055; gap = most(.13 - np.abs(p[..., 0]) * .55 - .35 * np.clip(6.4 - p[..., 1], 0, 1.2) * 0, -p[..., 2]); slots = most(np.abs(every_(p[..., 1] - 5.95, .36)) - .055, np.abs(np.abs(p[..., 0]) - .62) - .36, p[..., 1] - 6.65, 5.40 - p[..., 1], .1 - p[..., 2])
    return most(d, -slots, 5.05 - p[..., 1] + .20 * np.sin(p[..., 0] * 9), p[..., 1] - 7.45)
a.shape("iron", shell, (-1.6, 4.7, -1.2), (1.6, 7.8, 1.2), .038, fl, .42)
a.shape("iron_b", lambda p: np.maximum(np.abs(torso(p) - .07) - .035, most(np.abs(p[..., 0]) - .13, .1 - p[..., 2], 5.2 - p[..., 1], p[..., 1] - 7.3)), (-.4, 5, 0), (.4, 7.6, 1.3), .030, fl, .4)
# ---- skirt of plates ------------------------------------------------------------------------------------------------------------------
m = a.faces("hip")
for i in range(11):
    t = i * 2 * np.pi / 11; d = V(np.sin(t), 0, np.cos(t)); b = V(0, 4.95, 0) + d * V(.62, 0, .48); blade(m, "iron" if i % 2 else "iron_b", b, d * .42 + V(0, -1, 0), d + V(0, .3, 0), 1.55 + .3 * (i % 3), .38, .06, 6, blunt=.4)
m.tube("iron_b", [(.70 * np.sin(t), 4.98, .55 * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 25)], .10, 6)
# ---- shoulders like the towers of a castle -----------------------------------------------------------------------------------------------
def pauldron(p):
    q = p - V(1.72, 7.30, .02); d = np.abs(ell(q, (0, 0, 0), (.92, .80, .88))) - .06; return most(d, -.22 - q[..., 1] - .35 * q[..., 0] + .08 * np.sin(q[..., 2] * 9), -q[..., 0] - .62)
A = [(1.60, 7.15, .0), (2.45, 5.35, -.15), (2.30, 3.55, 1.05)]; w = a.limbs(["arm0_", "arm1_"], "chest", A)
a.shape("iron", pauldron, (.7, 6.2, -1.2), (2.9, 8.4, 1.2), .038, "arm0_", .42, True)
a.shape("iron_b", lambda p: (lambda q: np.maximum(np.abs(ell(q, (.10, -.38, 0), (.86, .70, .82))) - .05, most(-.30 - q[..., 1] - .5 * q[..., 0], q[..., 1] + .12, -q[..., 0] - .3)))(p - V(1.72, 7.30, .02)), (.9, 6.0, -1.2), (2.9, 7.6, 1.2), .038, "arm0_", .42, True)
m = a.faces("arm0_", True)
for i, (x, z, l) in enumerate(((1.35, 0, 1.0), (1.95, .1, 1.55), (2.45, 0, .85))): crystal(m, ("iron_b", "iron"), [(x, 7.85 - .22 * (i == 2) + .1 * (i == 1), z), (x + .10 * i, 8.1 - .2 * (i == 2) + .1 * (i == 1) + l * .3, z - .05), (x + .28 * i - .08, 8.0 + l, z - .22)], [.20, .17, 0], 6)
a.shape("void", lambda p: rope(p, A, [.30, .20, .15], .05, 8), *around(A, .5), .040, w, .35, True)
P0, P1, P2 = [V(*c) for c in A]
def cuff(c0, c1, r0, r1, flare=.0):
    c0, c1 = V(*c0), V(*c1); d = c1 - c0; l2 = d @ d; ln = np.sqrt(l2)
    def f(p): t = ((p - c0) @ d) / l2; r = L(p - c0 - np.clip(t, 0, 1)[..., None] * d); R = r0 + (r1 - r0) * np.clip(t, 0, 1) + flare * np.clip(.25 - t, 0, 1) * 1.6; return most(np.abs(r - R) - .05, -t * ln, (t - 1) * ln) * .85
    return f
lerp = lambda c, d, t: V(*c) * (1 - t) + V(*d) * t
a.shape("iron", cuff(lerp(P0, P1, .45), lerp(P0, P1, .92), .42, .34), *around([P0, P1], .7), .036, "arm0_", .42, True); a.shape("iron", cuff(lerp(P1, P2, .12), lerp(P1, P2, .92), .44, .29, .25), *around([P1, P2], .8), .036, "arm1_", .42, True); a.shape("iron_b", lambda p: ell(p, P1 + V(.12, .02, -.10), (.36, .36, .36)), P1 - .6, P1 + .7, .036, "arm1_", .4, True)
for q, s in (("l", 1), ("r", -1)):
    W = P2 * V(s, 1, 1); a.bone(f"hand_{q}", f"arm1_{q}", W); d = V(.1 * s, -.85, .45) if s > 0 else V(.86, -.35, .38); f, bx = hand_of(W + unit(*d) * .22, d, (s, .2, .4) if s > 0 else (.2, 1, .2), .74, .55 if s > 0 else 1.15, 1.0); a.shape("iron_b", f, *bx, .026, f"hand_{q}", .4)
# ---- two more arms, thin and black: they reach for the crown, to take it off, and cannot -----------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    U_ = [V(s * .95, 7.25, -.45), V(s * 2.75, 7.70, -.95), V(s * 2.42, 9.35, .05)]; w = a.limb([f"reach0_{q}", f"reach1_{q}"], "chest", U_); a.shape("void", lambda p, U_=U_: rope(p, [at(c) for c in U_], [.24, .16, .12], .05, 8), *around(U_, .5), .036, w, .38)
    a.shape("iron_b", cuff(lerp(U_[1], U_[2], .15), lerp(U_[1], U_[2], .80), .27, .19, .12), *around([U_[1], U_[2]], .6), .032, f"reach1_{q}", .42); f, bx = hand_of(U_[2] + V(-s * .03, .16, .02), V(-s * .45, 1., .1), (s, .3, .2), .66, .75, .62); a.bone(f"grip_{q}", f"reach1_{q}", U_[2]); a.shape("void", f, *bx, .022, f"grip_{q}", .42)
# ---- legs in greaves, in the middle of a step that never ends ------------------------------------------------------------------------------
for q, s, G in (("l", 1, [(.50, 4.45, .0), (.72, 2.65, 1.05), (.66, .62, .85)]), ("r", -1, [(-.50, 4.45, .0), (-.70, 2.45, -.15), (-.62, .95, -1.55)])):
    w = a.limb([f"leg0_{q}", f"leg1_{q}"], "hip", G); a.shape("void", lambda p, G=G: rope(p, G, [.30, .22, .16], .05, 8), *around(G, .5), .042, w, .35); g0, g1, g2 = [V(*c) for c in G]
    a.shape("iron", cuff(lerp(g0, g1, .28), lerp(g0, g1, .92), .52, .38), *around([g0, g1], .8), .038, f"leg0_{q}", .42); a.shape("iron", cuff(lerp(g1, g2, .10), lerp(g1, g2, .98), .50, .30, .22), *around([g1, g2], .9), .038, f"leg1_{q}", .42)
    m = a.faces(f"leg1_{q}"); kd = unit(0, .25, 1.) if s > 0 else unit(0, -.1, 1.); crystal(m, ("iron_b", "iron"), [g1 + kd * .12 - V(0, .3, 0), g1 + kd * .42, g1 + kd * .75 + V(0, .55, 0)], [.22, .26, 0], 6); a.bone(f"foot_{q}", f"leg1_{q}", g2)
    F = frame((0, -.05, 1.) if s > 0 else (0, -.75, .8)); fo = lambda p, F=F, g2=g2: (lambda r: smax(smin(ell(r, (0, -.30, .28), (.36, .27, .72)), ell(r, (0, -.05, -.05), (.34, .34, .36)), .15), -.52 - r[..., 1], .04))((p - g2) @ F); a.shape("iron_b", fo, g2 - 1.15, g2 + 1.25, .036, f"foot_{q}", .42)
# ---- the helmet: a slit, and nobody ------------------------------------------------------------------------------------------------------
H = V(0, 8.15, .55); hel = lambda p: smin(ell(p, H, (.56, .66, .64)), cap(p, H + V(0, -.25, .20), H + V(0, -.62, .52), .36, .16), .15)
slit = lambda p: least(most(np.abs(p[..., 1] - H[1] - .06 - .10 * np.abs(p[..., 0] - H[0])) - .055, np.abs(p[..., 0]) - .44, H[2] - p[..., 2]), most(np.abs(p[..., 0]) - .040, np.abs(p[..., 1] - H[1] + .35) - .36, H[2] - p[..., 2]))
a.shape("iron", lambda p: most(np.abs(hel(p)) - .05, -slit(p), H[1] - .95 - p[..., 1]), H - 1.3, H + 1.3, .028, "head", .45); a.shape("void", lambda p: hel(p) + .14, H - 1.2, H + 1.2, .045, "head", .3); m = a.faces("head")
crystal(m, ("iron_b", "iron"), [H + V(0, .50, -.10), H + V(0, .85, -.42), H + V(0, .70, -1.25)], [.18, .16, 0], 6)
# ---- the crown: it lives, and it holds all the rest --------------------------------------------------------------------------------------------
C = V(0, 9.75, .35); m = a.faces("crown"); CM = frame((.0, 1., .18)); on = lambda t, r, h: C + CM @ V(np.sin(t) * r, -np.cos(t) * r, h)
T = np.linspace(0, 2 * np.pi, 61); R = 1.95
for r, h, w_, part in ((R, 0, .15, "gold"), (R + .03, .34, .075, "gold"), (R - .16, .17, .06, "flame")): m.tube(part, [on(t, r, h) for t in T], w_, 7)
for i in range(18):
    t = i * 2 * np.pi / 18; big = i % 3 == 0; l = (3.0 if i % 6 == 0 else 2.35) if big else 1.15 + .25 * (i % 2); lean_ = .50 if big else .30
    crystal(m, ("gold", "gold_b"), [on(t, R, .05), on(t, R + lean_ * .35, l * .30), on(t, R + lean_ * .62, l * .62), on(t, R + lean_, l)], [.13, .30 if big else .17, .15 if big else .08, 0], 4, t)
    if big: orb(m, "flame", on(t, R + .13, .20), .19, 10); crystal(m, ("flame", "flame"), [on(t, R + lean_ + .02, l + .10), on(t, R + lean_ + .04, l + .28), on(t, R + lean_ + .08, l + .66)], [.02, .11, 0], 6)
for k in range(7): t = k * 2 * np.pi / 7 + .3; crystal(m, ("flame", "flame"), [on(t, R * .55, -.35), on(t, R * .50, .30), on(t + .1, R * .28, 1.4 + .5 * (k % 3))], [.02, .20, 0], 6)
# threads of gold from the crown to every plate
ENDS = [("chest", (.55, 7.45, .35)), ("chest", (-.55, 7.45, .35)), ("chest", (0, 7.35, -.7)), ("head", (.42, 8.55, .55)), ("head", (-.42, 8.55, .55)), ("arm0_l", (1.95, 8.1, .1)), ("arm0_r", (-1.95, 8.1, .1)), ("arm1_l", (2.72, 5.45, -.2)), ("arm1_r", (-2.72, 5.45, -.2)), ("hand_l", (2.42, 3.6, 1.0)), ("hand_r", (-2.42, 3.6, 1.0)), ("hip", (.85, 5.0, -.3)), ("hip", (-.85, 5.0, -.3)), ("leg1_l", (.8, 2.95, 1.35)), ("leg1_r", (-.8, 2.75, .15))]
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
        [m.face("cloth" if i % 2 else "cloth_b", *[c + V(0, .02, -.02) * f for c in q], out=V(0, .8, -.6) * f) for f in (1, -1)]
# ---- the sword, as long as he is tall, notched by everything he has run past ---------------------------------------------------------------------
G = P2 * V(-1, 1, 1) + V(.42, -.52, .22); a.bone("sword", "hand_r", G); m = a.faces("sword"); D = unit(-.42, -.10, .95); U = unit(*(V(0, 1, 0) - D * D[1])); S_ = np.cross(U, D); o = lambda x, y, z: G + S_ * x + U * y + D * z
m.tube("iron_b", [o(0, 0, -1.0), o(0, 0, .55)], .085, 8); orb(m, "gold", o(0, 0, -1.08), .16, 10); m.tube("gold", [o(0, -.85, .62), o(0, -.3, .50), o(0, .3, .50), o(0, .85, .62)], [.05, .10, .10, .05], 6)
cut_ = lambda z, at_: min([1.] + [.45 + 5 * abs(z - c) for c in at_]); Z = np.unique(np.concatenate([np.linspace(.55, 7.0, 24)] + [[c - .11, c, c + .11] for c in (2.1, 3.3, 3.75, 5.2, 1.6, 4.4, 5.9)] + [[8.0]])); up = [.40 * (1 - .035 * z) * cut_(z, (2.1, 3.75, 5.2)) for z in Z]; dn_ = [.40 * (1 - .035 * z) * cut_(z, (1.6, 3.3, 4.4, 5.9)) for z in Z]; up[-1] = dn_[-1] = .02
for i in range(len(Z) - 1):
    for sg in (1, -1):
        for v, arr in ((1, up), (-1, dn_)): m.face("steel" if (v > 0) == (sg > 0) else "iron", o(.09 * sg * (i < len(Z) - 2), 0, Z[i]), o(0, v * arr[i], Z[i]), o(0, v * arr[i + 1], Z[i + 1]), o(.09 * sg * (i + 1 < len(Z) - 2), 0, Z[i + 1]), out=S_ * sg)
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

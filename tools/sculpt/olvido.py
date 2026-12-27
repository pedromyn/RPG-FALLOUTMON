"""Sculpts Olvido, the first being behind Alvor's door: the shape that forgetting took in a house with too many rooms.
A grey giant as tall as a block of flats, bent as if a ceiling hung over it. It has no face, only the place where one was rubbed out. Its body stands open, and in it lie the rooms of one house, with the lamps still on; the higher they lie, the less is left in them. From the elbows down its arms are white paper, and what they touch becomes paper too.
In units of ten metres, with the ground at 0. Writes godot/showcase/olvido.glb. Usage: python tools/sculpt/olvido.py
"""
from finals import *

a = Aspect("olvido"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(3)
SP = [(0, 3.6, -.5), (0, 5.3, -.75), (0, 7.2, -.35), (0, 8.35, .75), (0, 8.75, 1.75)]; fl = a.limb(["hip", "belly", "chest", "neck"], "root", SP); a.bone("head", "neck", (0, 8.6, 1.7))
# ---- the body: heavy above, thin below -------------------------------------------------------------------------------------------
def trunk(p):
    q = sx(p); d = smin(ell(p, (0, 6.6, -.35), (2.15, 1.70, 1.35)), ell(p, (0, 4.7, -.55), (1.52, 1.85, 1.10)), .7); d = smin(d, ell(p, (0, 3.6, -.45), (1.45, .85, 1.0)), .4)
    d = smin(d, ell(q, (1.75, 7.45, -.25), (1.05, .85, .90)), .45); d = smin(d, cap(p, (0, 7.6, .15), (0, 8.5, 1.35), .85, .50), .55)
    return d - .035 * np.sin(p[..., 1] * 5 + np.sin(p[..., 0] * 2)) * ss(-.2, -1.2, p[..., 2])
X0, X1, Y0, Y1, Z0 = -1.30, 1.30, 3.75, 7.55, -.95
hole = lambda p: block(p, (0, (Y0 + Y1) / 2, 1.05), (1.30, (Y1 - Y0) / 2, 2.0), .02) + .05 * np.sin(p[..., 1] * 7 + 1) * np.sin(p[..., 0] * 6)      # its edge is torn
B = ((-3.1, 2.5, -2.3), (3.1, 9.4, 2.3)); a.shape("grey", lambda p: most(smax(trunk(p), -hole(p), .05), .95 - L(p - V(-2.15, 7.75, -.1)) + .07 * np.sin(p[..., 1] * 9) * np.sin(p[..., 2] * 8 + 1)), *B, .055, fl, .4)
a.shape("paper", lambda p: np.maximum(np.abs(trunk(p) + .02) - .07, np.minimum(np.abs(hole(p) - .05) - .06, np.maximum(np.abs(L(p - V(-2.15, 7.75, -.1)) - 1.0) - .09, .3 - hole(p)))), *B, .040, fl, .35)
# ---- the rooms -----------------------------------------------------------------------------------------------------------------
m = a.faces("belly"); ny, nx = 4, 2; dy, dx = (Y1 - Y0) / ny, (X1 - X0) / nx; deep = lambda y: .95 if 4.0 < y < 7.2 else .60
for r in range(ny):
    y = Y0 + r * dy; z1 = deep(y + dy / 2) - .15 * ((r * 2) % 3) + .1
    m.box("wall", X0, X1, y - .035, y + .035, Z0, z1); m.box("wall_b", X0 - .02, X0 + .01, y, y + dy, Z0, z1 - .3); m.box("wall_b", X1 - .01, X1 + .02, y, y + dy, Z0, z1 - .3)
    for c in range(nx):
        x = X0 + c * dx; k = (r * 3 + c * 2) % 5; lit = not (r, c) in ((3, 0), (1, 1)); W = "lamp" if lit else "dark"
        m.face(W, (x + .03, y + .035, Z0 + .16), (x + dx - .03, y + .035, Z0 + .16), (x + dx - .03, y + dy - .035, Z0 + .16), (x + .03, y + dy - .035, Z0 + .16), out=(0, 0, 1))
        if c: m.box("wall", x - .025, x + .025, y, y + dy, Z0, z1 - .12)
        left = 4 - r - (r == 3)                                    # how much is still in the room
        with m.at(x + dx / 2, y + .035, Z0 + .55, 0, 0, 0, 1.55):
            if left >= 1: m.box("wood", -.22, .22, .20, .24, -.12, .14); [m.box("wood", sx_ - .02, sx_ + .02, 0, .20, sz - .02, sz + .02) for sx_ in (-.19, .19) for sz in (-.09, .11)]
            if left >= 2: m.box("wood", .26, .36, .12, .15, -.05, .08); m.box("wood", .34, .37, 0, .34, -.05, .08); m.box("wood", .26, .29, 0, .12, -.05, .08)
            if left >= 3 and k % 2: m.box("blue", -.40, -.28, 0, .42, -.35, -.10); m.box("wood", -.405, -.275, .20, .22, -.36, -.09)
            if left >= 1 and lit: m.tube("wood", [(0, dy / 1.55 - .04, 0), (0, dy / 1.55 - .16, 0)], .010, 4); m.turned("shade", [(.11, dy / 1.55 - .24), (.04, dy / 1.55 - .15)], 8)
            if left >= 2: m.box("frame", -.12 + .1 * (k - 2) / 2, .12 + .1 * (k - 2) / 2, .38, .58, -.30, -.28)      # the pictures: whoever was in them is gone
            if left >= 4: m.box("blue", -.13, .13, .24, .245, -.06, .08)
for x, y, z, k in ((-1.75, 7.25, .53, 0), (1.98, 6.75, .62, 1), (-1.62, 5.75, .70, 0)):                           # single windows elsewhere in it
    z = next((q for q in np.linspace(2, -.5, 300) if trunk(V(x, y, q)[None])[0] < .0), z); a.shape("lamp", lambda p, x=x, y=y, z=z: block(p, (x, y, z - .06), (.17, .24, .10), .01), (x - .3, y - .4, z - .4), (x + .3, y + .4, z + .2), .03, "belly", .3); m.box("wall", x - .02, x + .02, y - .25, y + .25, z - .02, z + .07); m.box("wall", x - .18, x + .18, y - .02, y + .02, z - .02, z + .07)
# ---- the head: rubbed out ---------------------------------------------------------------------------------------------------------
HC = V(0, 8.70, 2.02)
def skull(p): d = smin(ell(p, HC, (.60, .80, .66)), cap(p, (0, 8.4, 1.3), HC, .40, .34), .25); return d
rub = lambda p: ell(p, HC + V(.03, .02, .52), (.66, .78, .60)) + .05 * np.sin((p[..., 0] + p[..., 1] * .8) * 26) * ss(.0, .3, p[..., 2] - HC[2])
a.shape("grey", lambda p: np.maximum(skull(p), -rub(p)), HC - 1.3, HC + 1.2, .034, "head", .45); a.shape("paper", lambda p: np.maximum(skull(p) + .015, rub(p)), HC - 1.3, HC + 1.2, .034, "head", .45)
m = a.faces("head")
for i in range(11):                                    # strokes of whoever tried to draw it again
    y = -.44 + .085 * i; w_ = .42 * np.sqrt(max(.05, 1 - (y / .62) ** 2)); P = []
    for t in np.linspace(-1, 1, 9):
        x = HC[0] + .03 + w_ * t; yy = HC[1] + y + .10 * t + .02 * np.sin(i * 3 + t * 5); z = next((q for q in np.linspace(HC[2] + 1.1, HC[2], 130) if skull(V(x, yy, q)[None])[0] < 0), HC[2]); P.append((x, yy, z + .008))
    if i % 4 != 2: m.tube("line", P, [.004, .012, .015, .012, .015, .017, .012, .010, .003], 4)
# ---- arms longer than itself, that turn into paper ----------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    f_ = lambda x, y, z: V(x * s, y, z); A = [f_(2.15, 7.55, -.15), f_(3.55, 4.75, -.35), f_(3.25, 1.75, 1.45)] if s > 0 else [f_(2.15, 7.55, -.15), f_(3.80, 5.15, .15), f_(3.05, 2.55, 2.55)]
    w = a.limb([f"arm0_{q}", f"arm1_{q}"], "chest", A); arm = lambda p, A=A: rope(p, [at(c) for c in A], [.62, .40, .30], .10, 9); E_ = A[1]; D_ = unit(*(A[2] - A[1]))
    edge = lambda p, E_=E_, D_=D_: (p - E_) @ D_ - .35 + .16 * np.sin(p[..., 0] * 7 + p[..., 1] * 3) + .10 * np.sin(p[..., 2] * 11)
    a.shape("grey", lambda p, arm=arm, e=edge: np.maximum(arm(p), e(p)), *around(A, .9), .045, w, .4); a.shape("paper", lambda p, arm=arm, e=edge: np.maximum(arm(p) + .01, -e(p)), *around(A, .9), .045, w, .4)
    dn = unit(*(A[2] - A[1])) * .4 + (V(.05 * s, -1., .35) if s > 0 else V(.10 * s, -.45, 1.)); f, bx = hand_of(A[2] + unit(*dn) * .75, dn, (s * .25, .35, 1.) if s > 0 else (s * .2, 1., .4), 1.42, .42, .78); a.bone(f"hand_{q}", f"arm1_{q}", A[2]); a.shape("paper", f, *bx, .034, f"hand_{q}", .4)
    m = a.faces(f"arm1_{q}")
    for i in range(9):
        n = unit(*(V(np.sin(i * .7), .2, np.cos(i * .7)) - D_ * (V(np.sin(i * .7), .2, np.cos(i * .7)) @ D_))); P = []
        for t in np.linspace(.32 + .05 * (i % 3), .97 - .06 * (i % 4), 12): c = E_ + (A[2] - E_) * t; L_ = np.linspace(.9, .05, 90); Q = c + np.outer(L_, n + .25 * np.cross(D_, n) * np.sin(t * 6 + i)); k = (arm(Q.astype(np.float32)) < 0).argmax(); P.append(Q[k] + n * .008)
        m.tube("line", P, np.concatenate([np.linspace(.004, .020, 6), np.linspace(.020, .004, 6)]), 4)
    for i in range(16):                                # its paper comes off in sheets
        t = .30 + .68 * i / 15; p = E_ + (A[2] - E_) * t; n = unit(*(rng.normal(size=3) * V(1, .5, 1))); n = unit(*(n - D_ * (n @ D_))); r = .50 - .16 * t; e = unit(*(n * .8 + D_ * rng.uniform(-.9, .2) + rng.normal(0, .25, 3))); blade(m, "paper", p + n * (r - .05), e, np.cross(e, D_) + n * .1, rng.uniform(.30, .62), rng.uniform(.10, .19), rng.uniform(-.25, .3), 4, blunt=.35)
# ---- what it has already forgotten of itself: bites out of its side, drawn again with a pencil ----------------------------------------------------
m = a.faces("chest"); C0 = V(-2.15, 7.75, -.1)
for r in (1.05, 1.22, 1.40):
    for ax in ((1, .2, .1), (.1, .3, 1), (-.2, 1, .2)): F = frame(ax); m.tube("line", [C0 + F @ V(np.sin(t) * r, np.cos(t) * r, .1 * np.sin(t * 3)) for t in np.linspace(r * 2, r * 2 + 4.6, 34)], np.concatenate([np.linspace(.004, .022, 17), np.linspace(.022, .004, 17)]), 4)
# ---- legs, thin and bent --------------------------------------------------------------------------------------------------------------
LG = [(.85, 3.55, -.45), (1.45, 1.95, .55), (1.25, .35, -.35)]; w = a.limbs(["leg0_", "leg1_"], "hip", LG); a.shape("grey", lambda p: rope(p, LG, [.60, .36, .30], .10, 8), *around(LG, .8), .045, w, .4, True)
a.limb(["foot_l"], "leg1_l", [LG[2], LG[2]]) if False else [a.bone(f"foot_{q}", f"leg1_{q}", (s * 1.25, .35, -.35)) for q, s in (("l", 1), ("r", -1))]
def foot(p): d = smin(ell(p, (1.28, .24, .15), (.44, .30, .82)), cap(p, (1.25, .5, -.35), (1.28, .22, .1), .34, .28), .2); return smax(d, .02 - p[..., 1], .05)
a.shape("grey", foot, (.6, -.05, -.9), (2.0, .95, 1.2), .040, "foot_", .4, True)
# ---- sheets that have come off and hang in the air round it, and more of the house on its back ------------------------------------------------
for i in range(26):
    t = rng.uniform(0, 2 * np.pi); r = rng.uniform(2.6, 5.4); c = V(r * np.sin(t), rng.uniform(.6, 9.6), r * np.cos(t) * .7 + .6); b = f"sheet{i}"; a.bone(b, "root", c); m = a.faces(b); M = frame(rng.normal(size=3)); h, w_ = rng.uniform(.12, .24, 2); g = lambda u, v, c=c, M=M, h=h, w_=w_: c + M @ V(u * w_, v * h * 1.3, .10 * u * u + .05 * v)
    for u in range(3):
        for sg in (1, -1): m.face("paper", *[g(x, y) + M[:, 2] * .004 * sg for x, y in ((-1 + u * 2 / 3, -1), (-1 + (u + 1) * 2 / 3, -1), (-1 + (u + 1) * 2 / 3, 1), (-1 + u * 2 / 3, 1))], out=M[:, 2] * sg)
RF = [(-.95, 8.35, -.95, .72, -.15), (.55, 8.45, -1.05, .95, .12), (1.75, 8.05, -.75, .55, .30), (-2.05, 7.95, -.65, .5, -.35)]; m = a.faces("chest")
for x, y, z, k, tw in RF:                              # roofs of the same house, sunk into its back
    with m.at(x, y - .35 * k, z, tw, -.30, -tw * .7, k):
        m.box("grey_b", -.62, .62, -.6, .55, -.55, .55); m.slab("roof", [(-.78, .48), (0, 1.12), (.78, .48)], [(-.78, .58), (0, 1.24), (.78, .58)], -.70, .70); m.slab("grey_b", [(-.62, .5), (0, .5), (.62, .5)], [(-.62, .52), (0, 1.14), (.62, .52)], -.55, .55); m.box("wall", .28, .44, .8, 1.42, -.2, .0)
        for xx in (-.30, .30): m.box("lamp" if k > .6 else "dark", xx - .13, xx + .13, .02, .36, .55, .565)
a.write()

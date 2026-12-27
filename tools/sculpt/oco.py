"""Sculpts Oco, whom Sachi lets out of the dead Champion: the end of the world in its plainest form, which is hunger.
A tyrannosaur as tall as a tower block of raw flesh without a skin and without a face. It has no eyes in its head: they hang round it in the air, all of them open. Its breast has opened from the throat to the belly into a second mouth, with the ribs for teeth. Out of its back grow the arms of all that it has eaten, and they still reach for something. Where a small foreleg should be, the Champion's own arm has grown as large as the rest of it, and it walks on that.
In units of seventeen metres, with the ground at 0. Writes godot/showcase/oco.glb. Usage: python tools/sculpt/oco.py
"""
from finals import *

a = Aspect("oco"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(17)
SP = [(0, 5.2, -1.4), (0, 5.9, .9), (0, 6.9, 2.9), (0, 8.1, 4.3)]; w = a.limb(["hip", "chest", "neck"], "root", SP); TL = [(0, 5.2, -1.4), (.1, 5.3, -3.9), (.5, 5.0, -6.6), (1.4, 5.3, -9.4), (2.8, 6.4, -11.6)]; tw = a.limb(["tail0", "tail1", "tail2", "tail3"], "hip", TL)
HB_ = V(0, 8.35, 4.25); a.bone("head", "neck", HB_)
strands = lambda p, f=9., k=.07: k * (np.abs(np.sin(p[..., 1] * f * .55 + 1.7 * np.sin(p[..., 2] * .9) + p[..., 0] * 2.2)) ** .6 - .5) + k * .45 * np.sin(p[..., 1] * f * 1.9 + p[..., 2] * 3. + 2 * np.sin(p[..., 0] * 3))
def fibres(p, u, f=9., k=.07): t = p @ unit(*u); v = (p @ unit(u[1], -u[0], .2)); return k * (np.abs(np.sin(t * f * .62 + .8 * np.sin(v * 1.1))) ** .6 - .5) + k * .4 * np.sin(t * f * 2.1 + 1.3 * np.sin(v * 1.7) + 1)      # muscle, which runs along a limb: u goes across it
# ---- the trunk, hollow under the ribs ---------------------------------------------------------------------------------------------------
def bulk(p): d = smin(ell(p, (0, 5.35, -.9), (1.45, 1.70, 1.95)), ell(p, (0, 6.0, 1.35), (1.62, 1.85, 1.95)), .8); d = smin(d, rope(p, [(0, 6.6, 2.2), (0, 7.5, 3.3), (0, 8.2, 4.4)], [1.35, 1.0, .85], .2, 8), .7); d = smin(d, ell(p, (0, 7.2, .9), (1.75, 1.35, 2.1)), .7); return smin(d, ell(p, (.75, 6.9, -.9), (1.1, 1.0, 1.1)), .4)
cave = lambda p: ell(p, (0, 5.25, 2.35), (1.30, 2.05, 1.95))
B = ((-2.3, 2.9, -3.4), (2.3, 9.6, 5.8)); a.shape("flesh", lambda p: smax(bulk(p) - strands(p), -cave(p), .12), *B, .060, w, .36); a.shape("void", lambda p: np.maximum(np.abs(cave(p) + .06) - .05, bulk(p) + .05), *B, .075, w, .3)
m = a.faces(w)
for i in range(7):                                     # the ribs do not close
    y = 3.75 + i * .52; w_ = np.interp(y, [3.7, 5.2, 7.0], [.95, 1.42, 1.0]); L_ = np.linspace(4.6, 0, 200)
    for s in (1, -1):
        Q = V(s * w_, y, 0) + np.outer(L_, V(0, 0, 1)); v = bulk(Q.astype(np.float32)); z = Q[(v < 0).argmax()][2] if (v < 0).any() else 2.; z = max(z, 1.9); l = 1.05 + .35 * ((i * 3 + (s > 0)) % 3); P = [V(s * (w_ + .15), y, z - .9), V(s * (w_ + .10), y + .05, z + .1), V(s * w_ * .75, y - .05, z + .55 * l), V(s * w_ * .18, y - .25, z + .85 * l)]; m.tube("bone", smooth([at(c) for c in P], 5), np.interp(np.linspace(0, 1, 16), [0, .35, .7, 1], [.16, .20, .13, .004]), 6)
    for s in (1, -1): crystal(m, ("bone", "bone_b"), [V(s * w_ * .62, y + .2, 1.0), V(s * w_ * .45, y + .2, 1.5), V(s * w_ * .15, y + .1, 2.1)], [.15, .11, 0], 5)      # and a second row, farther in
for i in range(16):                                    # its spine stands out
    p, d = along(SP, i / 15); y = next(q for q in np.linspace(3.2, 0, 160) if bulk((p + V(0, q, 0))[None].astype(np.float32))[0] < 0); b = p + V(0, y - .12, 0); l = 1.0 + 1.5 * np.sin(np.pi * i / 15) * (.7 + .3 * (i % 2)); crystal(m, ("bone", "bone_b"), [b, b + V(.1 * (-1) ** i, l * .55, -.2), b + V(.3 * (-1) ** i, l, -.9)], [.26, .17, 0], 5)
# ---- the tail ---------------------------------------------------------------------------------------------------------------------------
tail = lambda p: rope(p, TL, [1.35, .95, .60, .32, .06], .15, 10); a.shape("flesh", lambda p: tail(p) - strands(p, 11., .055), *around(TL, 1.6), .060, tw, .34); m = a.faces(tw)
for i in range(17): p, d = along(TL, .06 + .84 * i / 16); r = np.interp(i / 16, [0, 1], [1.2, .28]); crystal(m, ("bone", "bone_b"), [p + V(0, r * .8, 0), p + V(0, r + .22, -.1), p + V(0, r + .55 * (1 - i / 22), -.45)], [.14, .10, 0], 5)
# ---- the head: jaws, and smooth where its eyes should be ------------------------------------------------------------------------------------
up = lambda p: smin(smin(ell(p, (0, 8.65, 5.0), (1.02, .92, 1.20)), ell(p, (0, 8.62, 6.6), (.80, .58, 1.55)), .4), ell(p, (0, 8.75, 7.7), (.52, .42, .60)), .3)
bite = lambda z: 8.30 + .05 * np.sin(z * 2.1) - .05 * np.clip(z - 5, 0, 3)
a.shape("flesh", lambda p: smax(up(p) - strands(p, 13., .045), bite(p[..., 2]) - p[..., 1], .06), (-1.5, 7.9, 3.5), (1.5, 10.0, 8.7), .046, "head", .4)
JH = V(0, 8.15, 4.6); a.bone("jaw", "head", JH); M = frame((0, -.46, 1.)); ji = lambda p: (p - JH) @ M
low = lambda q: smin(ell(q, (0, -.22, .3), (.90, .52, .95)), ell(q, (0, -.20, 1.9), (.66, .38, 1.55)), .35)
a.shape("flesh", lambda p: smax(low(ji(p)) - strands(p, 13., .040), ji(p)[..., 1] - .05, .06), (-1.3, 5.7, 3.4), (1.3, 8.8, 8.2), .046, "jaw", .4)
a.shape("gum", lambda p: np.maximum(np.abs(up(p) + .10) - .10, np.abs(p[..., 1] - bite(p[..., 2])) - .07), (-1.4, 7.9, 3.9), (1.4, 8.8, 8.6), .038, "head", .35); a.shape("void", lambda p: np.maximum(up(p) + .16, np.abs(p[..., 1] - bite(p[..., 2]) - .10) - .06), (-1.3, 7.9, 3.8), (1.3, 8.8, 8.6), .05, "head", .3); a.shape("gum", lambda p: (lambda q: np.maximum(low(q) + .14, np.abs(q[..., 1] + .0) - .07))(ji(p)), (-1.3, 5.7, 3.4), (1.3, 8.8, 8.2), .045, "jaw", .35)
a.shape("tongue", lambda p: rope(ji(p), [(0, .02, .4), (.05, .16, 1.4), (.12, .10, 2.4), (.42, -.35, 3.3), (.45, -1.1, 3.6)], [.34, .32, .25, .17, .04], .05, 7), (-1, 4.6, 4.2), (1.3, 8.9, 8.9), .042, "jaw", .35)
mu, ml = a.faces("head"), a.faces("jaw")
for i in range(15):
    t = i / 14; z = 5.0 + 3.1 * t; x = np.interp(t, [0, .3, .75, 1], [.90, .78, .58, .20]); l = .70 + .75 * ((i * 5) % 4) / 3
    for s in (1, -1):
        y = bite(z); crystal(mu, ("bone", "bone_b"), [V(s * x, y + .12, z), V(s * x * 1.02, y - l * .45, z + .03), V(s * x * .92, y - l, z - .12)], [.13, .10, 0], 5)
        zz = .75 + 2.45 * t; xx = np.interp(t, [0, .3, .75, 1], [.76, .66, .48, .15]); o = lambda x_, y_, z_: JH + M @ V(x_, y_, z_); crystal(ml, ("bone", "bone_b"), [o(s * xx, -.08, zz), o(s * xx, l * .4, zz), o(s * xx * .9, l * .82, zz - .10)], [.12, .09, 0], 5)
for s in (1, -1):                                      # sinews across the gape
    for k in range(3): p0 = V(s * (.92 - .05 * k), 8.35, 4.85 + .28 * k); p1 = JH + M @ V(s * (.78 - .04 * k), -.05, .45 + .30 * k); mm = a.faces(lambda v, p0=p0, p1=p1: (lambda u: {"head": 1 - u, "jaw": u})(np.clip(((v - p0) @ (p1 - p0)) / ((p1 - p0) @ (p1 - p0)), 0, 1))); mm.tube("gum", [p0 + (p1 - p0) * u for u in np.linspace(0, 1, 7)], [.13, .09, .06, .05, .06, .09, .13], 6)
    for k in range(4): crystal(mu, ("bone", "bone_b"), [V(s * (.55 + .06 * k), 9.25 - .08 * k, 4.55 + .5 * k), V(s * (.75 + .06 * k), 9.62 - .10 * k, 4.35 + .5 * k), V(s * (.85 + .05 * k), 10.15 - .28 * k, 3.75 + .5 * k)], [.24 - .03 * k, .17 - .02 * k, 0], 6)
# ---- a gullet behind the jaws, and spittle ---------------------------------------------------------------------------------------------------------
for i in range(9): t = i / 8; s = 1 if i % 2 else -1; b = JH + M @ V(s * .55 * (1 - .6 * t), -.45, .8 + 2.5 * t); l = .8 + 1.5 * abs(np.sin(i * 2.3)); ml.tube("gum", [b, b - V(0, l * .5, 0), b - V(0, l * .9, 0), b - V(0, l, 0)], [.07, .025, .055, .004], 5)
# ---- the arms of what it has eaten ----------------------------------------------------------------------------------------------------------------------
for i, (x, y, z, dx, dy, dz, l) in enumerate(((.9, 7.9, 1.6, .9, 1., .5, 3.2), (-.8, 8.0, .9, -.5, 1.2, .1, 3.6), (1.3, 7.4, -.1, 1.2, .8, -.3, 2.8), (-1.2, 7.3, -.6, -1.1, .9, -.6, 2.9), (.5, 7.8, -.6, .3, 1.3, -.7, 3.4), (1.5, 6.4, 1.6, 1.4, .2, .7, 2.4), (.7, 6.7, -2.0, .8, 1., -.9, 2.6), (-.7, 6.5, -2.3, -.6, 1., -1., 2.3))):
    b = V(x, y, z); d = unit(dx, dy, dz); e = b + d * l * .55 + V(np.sin(i * 2.) * .35, 0, .2); d2 = unit(*(d * .7 + V(-.5 * np.sign(x) * (i % 2), .45, .75))); G = [b - d * .5, e, e + d2 * l * .60]; gw = a.limb([f"lost{i}a", f"lost{i}b"], "chest" if z > -1.5 else "hip", [at(c) for c in G]); a.shape("flesh", lambda p, G=G: rope(p, [at(c) for c in G], [.46, .25, .17], .06, 8) - fibres(p, (.7, .2, .7), 13., .035), *around([at(c) for c in G], .7), .046, gw, .4)
    a.bone(f"lost{i}h", f"lost{i}b", at(G[2])); f_, bx = hand_of(G[2] + d2 * .25, d2, (np.sign(x), .3, .4), .95, .35 + .3 * (i % 3), .80); a.shape("flesh", f_, *bx, .034, f"lost{i}h", .42)
# ---- hind legs --------------------------------------------------------------------------------------------------------------------------------
for q, s, G in (("l", 1, [(1.05, 5.1, -1.1), (1.85, 3.45, .75), (1.75, 1.85, -1.15), (1.80, .55, -.05)]), ("r", -1, [(-1.05, 5.1, -1.1), (-1.80, 3.30, .15), (-1.75, 1.80, -1.85), (-1.80, .55, -.95)])):
    lw = a.limb([f"leg0_{q}", f"leg1_{q}", f"leg2_{q}"], "hip", G); a.shape("flesh", lambda p, G=G: rope(p, G, [1.15, .74, .42, .36], .12, 10) - fibres(p, (.75, .05, .65), 11., .075), *around(G, 1.4), .056, lw, .36); a.bone(f"foot_{q}", f"leg2_{q}", G[3]); f = V(*G[3]); mf = a.faces(f"foot_{q}")
    toes = [[f, f + V(dx * .5, -.12, .75), f + V(dx, -.38, 1.35)] for dx in (-.62, .02, .66)] + [[f, f + V(-.25 * s, -.25, -.65)]]; a.shape("flesh", lambda p, T_=toes: smax(least(*[rope(p, [at(c) for c in t], [.42, .33, .22][:len(t)], .05, 5) for t in T_]) - strands(p, 12., .03), .03 - p[..., 1], .05), f - V(1.3, .6, 1.2), f + V(1.3, .8, 1.9), .046, f"foot_{q}", .4)
    for t in toes[:3]: e = t[-1]; crystal(mf, ("bone", "bone_b"), [e + V(0, .06, -.05), e + V(0, .06, .28), e + V(0, -.14, .72)], [.19, .16, 0], 6)
# ---- one foreleg as small as they are ... ----------------------------------------------------------------------------------------------------------
SA = [(1.35, 6.0, 2.6), (1.85, 5.35, 3.0), (1.65, 5.25, 3.75)]; sw = a.limb(["small0", "small1"], "chest", SA); a.shape("flesh", lambda p: rope(p, SA, [.36, .22, .13], .05, 6) - strands(p, 14., .025), *around(SA, .6), .036, sw, .4); [crystal(a.faces("small1"), ("bone", "bone_b"), [V(1.65 + dx, 5.25, 3.8), V(1.65 + dx * 1.6, 5.15, 4.1), V(1.65 + dx * 1.7, 4.85, 4.25)], [.09, .06, 0], 5) for dx in (-.1, .12)]
# ---- ... and the Champion's arm ---------------------------------------------------------------------------------------------------------------------------
AR = [(-1.35, 6.75, 2.0), (-4.35, 6.15, 2.2), (-4.65, 2.35, 4.7)]; aw = a.limb(["arm0", "arm1"], "chest", AR); a.bone("hand", "arm1", AR[2]); P_ = [V(*c) for c in AR]
def arm(p):
    d = rope(p, [(-1.0, 6.5, 1.6), (-2.3, 7.05, 1.9), (-4.35, 6.15, 2.2), (-4.75, 4.3, 3.5), (-4.65, 2.35, 4.7)], [1.05, 1.42, .95, 1.12, .66], .25, 12); return smin(d, ell(p, (-3.05, 6.35, 2.35), (1.15, .85, .85)), .3)
a.shape("flesh", lambda p: arm(p) - fibres(p, (.10, .62, .78), 9., .10), (-6.3, 1.4, -.3), (.3, 8.9, 6.0), .062, aw, .36)
f, bx = hand_of(P_[2] + V(.05, -.45, .35), V(.12, -.62, .85), (-.3, .8, .55), 1.75, .62, 1.35); a.shape("flesh", lambda p: f(p) - strands(p, 12., .035), *bx, .046, "hand", .4)
m = a.faces(aw)
for t0, t1, r in ((.36, .44, 1.32), (.60, .72, 1.27), (.80, .88, 1.02)):          # what is left of his armour: bands that have become too small
    p0, d0 = along([(-2.3, 7.05, 1.9), (-4.35, 6.15, 2.2), (-4.75, 4.3, 3.5), (-4.65, 2.35, 4.7)], (t0 + t1) / 2); F = frame(d0, (.2, .1, 1)); T = np.linspace(.35, 5.9, 32)
    for sg, rr in ((1, r), (-1, r - .10)):
        for u0, u1 in zip(T, T[1:]): q = lambda u, h: p0 + F @ V(np.sin(u) * rr, np.cos(u) * rr, h * (.30 + .05 * np.sin(u * 9))); m.face("steel", q(u0, -1), q(u1, -1), q(u1, 1), q(u0, 1), out=(F @ V(np.sin(u0), np.cos(u0), 0)) * sg)
    for h in (-.31, .31): m.tube("steel_b", [p0 + F @ V(np.sin(u) * r, np.cos(u) * r, h) for u in T], .06, 5)
    m.tube("light", [p0 + F @ V(np.sin(u) * (r + .02), np.cos(u) * (r + .02), 0) for u in T], .045, 5)
# ---- its eyes, in the air round it ------------------------------------------------------------------------------------------------------------------------------
a.bone("ring", "root", (0, 6.2, .8)); n_ = 0
for r, y, k, off in ((7.2, 7.6, 8, .2), (5.6, 10.6, 5, .7), (8.2, 3.6, 6, 1.0)):
    for i in range(k):
        t = off + i * 2 * np.pi / k; c = V(np.sin(t) * r, y + .8 * np.sin(i * 2.4), .8 + np.cos(t) * r * .92); d = unit(*((c - V(0, 6, .8)) * V(1, .35, 1))); R = .42 + .30 * ((i * 3 + n_) % 4) / 3; b = f"eye{n_}"; n_ += 1; a.bone(b, "ring", c); mm = a.faces(b); F = frame(d); o = lambda x, y_, z: c + F @ V(x, y_, z) * R; orb(mm, "eye", c, R, 16)
        orb(mm, "iris", c + d * R * .42, R * .665, 16); orb(mm, "void", c + d * R * .66, R * .455, 14)
        a.shape("flesh", lambda p, c=c, F=F, R=R: (lambda q: smax(np.abs(L(q) - 1.10) - .13, .74 - np.abs(q[..., 1]) + .35 * q[..., 0] ** 2 - 9 * (q[..., 2] < -.1), .06) * R)((p - c) @ F / R), c - R * 1.4, c + R * 1.4, R * .11, b, .4)
        mm.tube("gum", smooth([o(0, 0, -.95), o(.25, .1, -1.8), o(-.2, -.3, -2.6), o(.1, -.9, -3.2)], 4), np.linspace(.20, .02, 13) * R, 5)
for i, (z, y, s) in enumerate(((.4, 6.6, 1), (-1.0, 6.3, 1), (1.6, 7.2, 1), (.2, 6.9, -1), (-1.3, 6.1, -1), (3.0, 7.7, 1), (3.1, 7.6, -1))):        # and some in its flanks
    x = next(q for q in np.linspace(3, 0, 300) if bulk(V(s * q, y, z)[None])[0] < 0); c = V(s * (x - .10), y, z); R = .26 + .07 * (i % 3); b = f"eye{n_}"; n_ += 1; a.bone(b, "neck" if z > 2.8 else "chest", c); mm = a.faces(b); d = unit(s, .15, .15); F = frame(d); o = lambda x_, y_, z_: c + F @ V(x_, y_, z_) * R; orb(mm, "eye", c, R, 14); orb(mm, "iris", c + d * R * .42, R * .665, 14); orb(mm, "void", c + d * R * .66, R * .455, 12)
for i, (x, y, z, R) in enumerate(((.05, 5.3, .75, .46), (-.55, 4.5, .8, .28), (.60, 6.2, .9, .30))):        # and three down its second throat, that look out
    c = V(x, y, z); b = f"eye{n_}"; n_ += 1; a.bone(b, "chest", c); mm = a.faces(b); d = unit(x * .2, 0, 1.); orb(mm, "eye", c, R, 14); orb(mm, "iris", c + d * R * .42, R * .665, 14); orb(mm, "void", c + d * R * .66, R * .455, 12)
print("eyes", n_); a.write()

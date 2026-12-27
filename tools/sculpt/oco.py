"""Sculpts Oco, whom Sachi lets out of the dead Champion: the end of the world in its plainest form, which is hunger.
The bare skeleton of a tyrannosaur, white, as tall as a tower block, with a few threads of flesh left on it. Its skull is empty. What looks at you sits in its breast: dozens of red eyes, pressed against its ribs like animals in a cage. One small foreleg still wears the Champion's band of steel.
In units of seventeen metres, with the ground at 0. Writes godot/showcase/oco.glb. Usage: python tools/sculpt/oco.py
"""
from finals import *

a = Aspect("oco"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(17)
SP = [(0, 7.0, -2.0), (0, 7.9, .4), (0, 8.5, 2.8), (0, 9.7, 4.5), (0, 11.0, 5.0)]; w = a.limb(["hip", "chest", "neck0", "neck1"], "root", SP)
TL = [(0, 7.0, -2.0), (0, 7.0, -5.0), (.6, 6.5, -8.4), (2.2, 6.6, -11.6), (4.8, 7.8, -13.8)]; tw = a.limb(["tail0", "tail1", "tail2", "tail3"], "hip", TL); H = V(0, 11.25, 5.35); a.bone("head", "neck1", at(H)); m, mt = a.faces(w), a.faces(tw)
def spool(mm, p, d, r, l): mm.tube("bone", [p - d * l, p - d * l * .82, p - d * l * .3, p + d * l * .3, p + d * l * .82, p + d * l], [r * .7, r, r * .70, r * .70, r, r * .7], 10)
def spine_(mm, p, d, h, side, r, lean=.45):
    up = unit(*(V(0, 1, 0) - d * d[1])); s = np.cross(up, d); crystal(mm, ("bone", "bone_b"), [p + up * r * .5, p + up * (r * .6 + h * .55) - d * h * lean * .4, p + up * (r + h) - d * h * lean], [r * .55, r * .42, r * .10], 5)
    for q in (1, -1): crystal(mm, ("bone", "bone_b"), [p + s * q * r * .5, p + s * q * (r + side * .5) + up * side * .15, p + s * q * (r + side) - d * side * .4], [r * .38, r * .28, r * .06], 5)
# ---- backbone, neck and tail ------------------------------------------------------------------------------------------------------------
for i in range(21): t = .02 + .96 * i / 20; p, d = along(SP, t); r = np.interp(t, [0, .5, 1], [.56, .52, .40]); spool(m, p, d, r, .27); spine_(m, p, d, .55 + 1.35 * np.sin(np.pi * min(1, t * 1.25)) ** 2, .5 if t < .55 else .35, r)
for i in range(27): t = .03 + .95 * i / 26; p, d = along(TL, t); r = np.interp(t, [0, 1], [.52, .09]); spool(mt, p, d, r, .28 - .10 * t); spine_(mt, p, d, 1.0 * (1 - t) ** 1.2 + .05, .75 * (1 - t) + .05, r, .8); crystal(mt, ("bone", "bone_b"), [p - V(0, r * .5, 0), p - V(0, r + .8 * (1 - t), 0) - d * -.3], [r * .4, .01], 4)
# ---- the cage: ribs that do not meet ------------------------------------------------------------------------------------------------------
CG, CR = V(0, 5.95, 1.35), V(2.15, 2.15, 2.75)
for i in range(9):
    z = -1.0 + .60 * i; k = np.sqrt(max(.12, 1 - ((z - CG[2]) / 3.35) ** 2)); top = along(SP, np.interp(z, [-2, .4, 2.8, 4.5], [0, .25, .5, .75]))[0]
    for s in (1, -1): P = [top + V(s * .25, -.1, 0)] + [V(s * CR[0] * 1.10 * k * np.sin(u), CG[1] - CR[1] * 1.06 * k * np.cos(u) * -1 if u < 0 else CG[1] + CR[1] * 1.10 * k * np.cos(u), z + .55 * (u / 2.7) ** 2) for u in np.linspace(.42, 2.62 + .14 * ((i * 3 + (s > 0)) % 3 - 1), 9)]; Q = smooth([at(c) for c in P], 3); m.tube("bone", Q, np.interp(np.linspace(0, 1, len(Q)), [0, .15, .6, 1], [.20, .24, .19, .03]), 7)
for s in (1, -1):                                      # shoulder blades, thin
    a.shape("bone", lambda p, s=s: np.maximum(ell(p, (s * 1.85, 7.55, 2.6), (.55, 1.30, .36)), -ell(p, (s * 1.55, 7.50, 2.55), (.55, 1.5, .55))), V(s * 1.75, 7.9, 2.5) - 1.6, V(s * 1.75, 7.9, 2.5) + 1.6, .055, "chest", .4)
# ---- what lives in the cage ---------------------------------------------------------------------------------------------------------------------
a.shape("void", lambda p: ell(p, CG, CR * .70) + .12 * np.sin(p[..., 0] * 4) * np.sin(p[..., 1] * 4 + p[..., 2] * 3), CG - 3.2, CG + 3.2, .10, "chest", .3)
E_, tries = [], 0
while len(E_) < 46 and tries < 9000:                   # large ones first; the smaller squeeze in between
    tries += 1; R = np.interp(tries, [0, 700, 5000], [.60, .42, .22]) * rng.uniform(.85, 1.1); d = unit(*(rng.normal(size=3) * V(1, .95, 1) + V(0, -.05, .35))); c = CG + d * (CR * .93 - R * .55)
    if c[1] > 7.5 or any(L(c - q) < (R + r) * .93 for q, r, _ in E_): continue
    E_.append((c, R, d))
for n_, (c, R, d) in enumerate(E_):
    b = f"eye{n_}"; a.bone(b, "chest", at(c)); mm = a.faces(b); d = unit(*(d + V(0, .05, 1.3))); orb(mm, "eye", c, R, 18); F = frame(d); o = lambda x, y, z: c + F @ V(x, y, z) * R
    on = lambda x, y, k: o(x * k, y * k, np.sqrt(max(0, 1 - x * x - y * y)) * k); T_ = np.linspace(0, 2 * np.pi, 19)
    for r0, r1 in ((.0, .28), (.28, .46), (.46, .60)):
        for t0, t1 in zip(T_, T_[1:]): C = [on(r * np.sin(t), r * np.cos(t), 1.025) for r, t in ((r0, t0), (r1, t0), (r1, t1), (r0, t1))]; mm.face("iris", *(C if r0 else C[:3]), out=d)
    S_ = np.linspace(-.46, .46, 9); wd = lambda y: .12 * np.sqrt(max(0, 1 - (y / .46) ** 2)) + .004
    for y0, y1 in zip(S_, S_[1:]): mm.face("void", on(-wd(y0), y0, 1.05), on(wd(y0), y0, 1.05), on(wd(y1), y1, 1.05), on(-wd(y1), y1, 1.05), out=d)
print("eyes", len(E_))
# ---- the skull --------------------------------------------------------------------------------------------------------------------------------------
K = 1.75; M = frame((0, -.16, 1.)); into = lambda p: (p - H) @ M / K; o = lambda x, y, z: H + M @ V(x, y, z) * K
base = lambda q: smin(smin(smin(ell(q, (0, .10, -.05), (.70, .70, .72)), ell(q, (0, .02, 1.0), (.44, .62, 1.30)), .25), ell(q, (0, -.10, 1.95), (.36, .44, .62)), .2), ell(sx(q), (.46, .60, .22), (.15, .17, .38)), .12)
holes = lambda q: least(ell(q, (.75, .22, .22), (.60, .27, .21)), ell(q, (.75, .06, .88), (.62, .27, .34)), ell(q, (.75, .00, 1.42), (.62, .15, .14)), ell(q, (.75, .05, -.36), (.55, .36, .16)), ell(q, (.30, .16, 2.22), (.26, .11, .17)))
def cranium(q): u = sx(q); d = smax(base(q), -(base(q) + .13), .02); return smax(smax(d, -holes(u), .05), -.40 + .05 * np.sin(q[..., 2] * 3) - q[..., 1], .05)
a.shape("bone", lambda p: cranium(into(p)) * K, H - 2.6, H + 5.2, .050, "head", .42); a.shape("void", lambda p: np.maximum(base(into(p)) + .20, -.28 - into(p)[..., 1]) * K, H - 2.4, H + 5.0, .09, "head", .3)
JP = o(0, -.30, -.25); a.bone("jaw", "head", at(JP)); JM = frame((0, -.62, 1.)); ji = lambda p: (p - JP) @ JM / K; j_ = lambda x, y, z: JP + JM @ V(x, y, z) * K
ramus = lambda q: (lambda u: smax(smax(smin(ell(u, (.38, -.16, .55), (.13, .34, .95)), ell(u, (.22, -.14, 1.60), (.17, .24, .85)), .15), -ell(u, (.4, -.12, .30), (.4, .12, .26)), .04), -q[..., 0] * 0 - .12 - 2 + 0 * q[..., 0], .01))(sx(q)); chin = lambda q: smin(ramus(q), ell(q, (0, -.18, 2.15), (.24, .22, .24)), .1)
a.shape("bone", lambda p: chin(ji(p)) * K, JP - 4.6, JP + 4.8, .056, "jaw", .42); mh, mj = a.faces("head"), a.faces("jaw")
for i in range(13):
    t = i / 12; z = .22 + 2.18 * t; x = np.interp(t, [0, .4, .8, 1], [.44, .40, .28, .09]); l = .30 + .40 * ((i * 5) % 7) / 6
    for s in (1, -1):
        crystal(mh, ("bone", "bone_b"), [o(s * x, -.30, z), o(s * x * 1.05, -.42 - l * .5, z + .03), o(s * x * .96, -.42 - l, z - .10)], [.095 * K * .8, .070 * K, 0], 6); zz = .30 + 2.0 * t; xx = np.interp(t, [0, .4, .8, 1], [.36, .31, .20, .07]); crystal(mj, ("bone", "bone_b"), [j_(s * xx, -.05, zz), j_(s * xx, .06 + l * .4, zz + .02), j_(s * xx * .92, .06 + l * .85, zz - .08)], [.085 * K * .8, .060 * K, 0], 6)
# ---- pelvis, legs -------------------------------------------------------------------------------------------------------------------------------------------
a.shape("bone", lambda p: (lambda q: smin(np.maximum(ell(q, (.80, 7.25, -2.0), (.30, .95, 1.75)), -ell(q, (.8, 6.95, -1.9), (.6, .34, .42))), cap(q, (.55, 6.6, -1.6), (.16, 4.75, -.25), .24, .30), .2))(sx(p)), (-1.8, 4.0, -4.2), (1.8, 8.6, .4), .060, "hip", .4)
def long_(A, B, r0, r1, mid=.55): A, B = V(*A), V(*B); d = unit(*(B - A)); return lambda p: smin(smin(rope(p, [at(A), at(A + (B - A) * .22), at(A + (B - A) * .5), at(A + (B - A) * .8), at(B)], [r0, r0 * mid, r0 * mid * .9, r1 * mid, r1], .03, 10), ell(p, at(A + V(.16, 0, .12)), (r0 * .95,) * 3), .1), ell(p, at(B + V(-.12, 0, .10)), (r1 * .95,) * 3), .1)
for q, s, G in (("l", 1, [(1.05, 6.85, -1.9), (1.75, 4.75, .55), (1.60, 2.35, -1.65), (1.65, .62, -.45)]), ("r", -1, [(-1.05, 6.85, -1.9), (-1.70, 4.55, -.25), (-1.60, 2.25, -2.75), (-1.65, .62, -1.75)])):
    lw = a.limb([f"leg0_{q}", f"leg1_{q}", f"leg2_{q}"], "hip", G); mm = a.faces(lw)
    for k, (r0, r1) in enumerate(((.60, .56), (.50, .36), (.36, .36))): a.shape("bone", long_(G[k], G[k + 1], r0, r1), *around([G[k], G[k + 1]], 1.), .055, f"leg{k}_{q}", .42)
    mm.tube("bone", smooth([at(V(*G[1]) + V(s * .42, -.2, -.1)), at((V(*G[1]) + V(*G[2])) / 2 + V(s * .40, 0, -.15)), at(V(*G[2]) + V(s * .25, .2, 0))], 4), [.13, .11, .09, .08, .08, .09, .10, .11, .12], 6)
    for k in range(3):                                 # threads of flesh from joint to joint
        for j in range(4 - k): u = j * 1.9 + k; n = V(np.cos(u), 0, np.sin(u)) * (.52 - .10 * k); A, B = V(*G[k]), V(*G[k + 1]); mm.tube("flesh", smooth([at(A + n * .8), at((A + B) / 2 + n * .75 + V(0, 0, .1 * np.sin(u))), at(B + n * .75)], 5), np.interp(np.linspace(0, 1, 11), [0, .3, .7, 1], [.13, .04, .035, .11]), 5)
    a.bone(f"foot_{q}", f"leg2_{q}", G[3]); f = V(*G[3]); mf = a.faces(f"foot_{q}")
    for dx, l in ((-.75, 1.55), (.0, 1.95), (.78, 1.55)):
        J = [f + V(0, -.12, .1), f + V(dx * .5, -.16, l * .42), f + V(dx * .85, -.36, l * .75), f + V(dx, -.42, l)]
        for c0, c1, r in zip(J, J[1:], (.24, .20, .16)): d = c1 - c0; mf.tube("bone", [c0, c0 + d * .18, c0 + d * .5, c0 + d * .82, c1], [r * .8, r, r * .62, r * .9, r * .7], 8)
        crystal(mf, ("bone_b", "bone"), [J[3] + V(0, .06, -.05), J[3] + V(dx * .1, .10, .32), J[3] + V(dx * .2, -.18, .85)], [.18, .15, 0], 6)
    crystal(mf, ("bone_b", "bone"), [f + V(-.25 * s, -.05, -.2), f + V(-.35 * s, -.2, -.55), f + V(-.4 * s, -.5, -.9)], [.14, .11, 0], 5)
# ---- two forelegs, too small for anything; one wears the Champion's band ----------------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    A = [V(s * 1.85, 7.0, 3.3), V(s * 2.45, 5.75, 3.5), V(s * 2.15, 5.45, 4.75)]; sw = a.limb([f"small0_{q}", f"small1_{q}"], "chest", [at(c) for c in A]); mm = a.faces(f"small1_{q}"); a.shape("bone", long_(A[0], A[1], .27, .22), *around([at(c) for c in A[:2]], .5), .036, f"small0_{q}", .42); a.shape("bone", long_(A[1], A[2], .21, .18), *around([at(c) for c in A[1:]], .5), .034, f"small1_{q}", .42)
    for dx in (-.16, .16): c = A[2]; mm.tube("bone", [c, c + V(dx, .02, .34), c + V(dx * 1.5, -.12, .62)], [.10, .08, .09], 6); crystal(mm, ("bone_b", "bone"), [c + V(dx * 1.5, -.12, .60), c + V(dx * 1.7, -.18, .86), c + V(dx * 1.7, -.52, 1.08)], [.09, .07, 0], 5)
    if s < 0: p, d = (A[1] + A[2]) / 2, unit(*(A[2] - A[1])); mm.tube("steel", [p - d * .34, p - d * .30, p + d * .30, p + d * .34], [.24, .32, .32, .24], 14); [mm.tube("steel_b", [p + d * (h - .035), p + d * (h + .035)], .35, 14) for h in (-.28, .28)]; mm.tube("light", [p - d * .03, p + d * .03], .345, 14)
# ---- what is left of the flesh --------------------------------------------------------------------------------------------------------------------------------------
def strand(mm, P, r=.09): Q = smooth([at(c) for c in P], 5); u = np.linspace(0, 1, len(Q)); mm.tube("flesh", Q, r * (.45 + 1.1 * np.abs(u - .5) * 2 ** .5), 5)
for i in range(13):                                    # from rib to rib, sagging
    s = 1 if i % 2 else -1; z = -.8 + .36 * i; u = .75 + 1.5 * ((i * 5) % 7) / 6; k = lambda z: np.sqrt(max(.12, 1 - ((z - CG[2]) / 3.35) ** 2)); on = lambda z, u: V(s * CR[0] * 1.13 * k(z) * np.sin(u), CG[1] + CR[1] * 1.13 * k(z) * np.cos(u), z + .55 * (u / 2.7) ** 2); strand(m, [on(z, u), (on(z, u) + on(z + 1.2, u + .5)) / 2 - V(0, .18, 0) + V(s * .1, 0, 0), on(z + 1.2, u + .5)])
for i in range(9): t = .05 + .8 * i / 8; p, d = along(SP, t); q, e = along(SP, min(1, t + .16)); s = 1 if i % 2 else -1; strand(m, [p + V(s * .5, -.1, 0), (p + q) / 2 + V(s * .62, -.25, 0), q + V(s * .4, -.1, 0)], .12)
for i in range(6): t = .05 + .13 * i; p, d = along(TL, t); q, e = along(TL, t + .12); s = 1 if i % 2 else -1; strand(mt, [p + V(s * .4, -.2, 0), (p + q) / 2 + V(s * .45, -.6 + .06 * i, 0), q + V(s * .25, -.2, 0)], .10)
for i in range(8): z = -.6 + .55 * i; b = V((1 if i % 2 else -1) * (.5 + .12 * i % 1), CG[1] - 2.15, z); l = .7 + 1.1 * abs(np.sin(i * 2.2)); m.tube("flesh", [b + V(0, .5, 0), b, b - V(0, l * .6, 0), b - V(.05, l * .92, 0), b - V(.05, l, 0)], [.10, .06, .03, .07, .005], 5)
for s in (1, -1):                                      # the sinews that still hold its jaw
    for k in range(3): p0 = o(s * (.55 - .04 * k), -.25, -.10 + .20 * k); p1 = j_(s * (.40 - .02 * k), .02, .30 + .24 * k); mm = a.faces(lambda v, p0=p0, p1=p1: (lambda u: {"head": 1 - u, "jaw": u})(np.clip(((v - p0) @ (p1 - p0)) / ((p1 - p0) @ (p1 - p0)), 0, 1))); mm.tube("flesh", [p0 + (p1 - p0) * u for u in np.linspace(0, 1, 7)], np.array([.15, .10, .06, .045, .06, .10, .15]), 6)
a.write()

"""Sculpts Zênite, whom Sachi lets out of the dead Archmage: every magic there is, in one animal.
A dragon as slender as a line of ink, the colour of the night before the first star. Its horns close behind its head into a broken ring. Its wings are cut like stones, and take the colour of the magic that it will use next. Over its breast lies a shell of ivory; behind it is the light that they all come from.
In units of ten metres, with the ground at 0. Writes godot/showcase/zenite.glb. Usage: python tools/sculpt/zenite.py
"""
from finals import *

a = Aspect("zenite"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 5.6, -.6)); rng = np.random.default_rng(41)
# ---- body, neck and tail in one stroke ---------------------------------------------------------------------------------------------------
NK = [(0, 5.6, -.6), (0, 7.3, .35), (0, 9.2, -.35), (0, 10.7, .05), (0, 11.4, 1.35)]; nw = a.limb(["chest", "neck0", "neck1", "neck2"], "body", NK); a.bone("head", "neck2", NK[-1])
TL = [(0, 5.6, -.6), (0, 3.6, -1.7), (.3, 1.7, -4.0), (1.6, 1.0, -6.8), (4.2, 1.8, -8.6), (6.6, 3.9, -7.6), (6.2, 5.9, -5.8)]; tw = a.limb([f"tail{i}" for i in range(6)], "body", TL)
def scales(p, c=.05): an = np.arctan2(p[..., 0], p[..., 2] + 1); u = p[..., 1] * 5.; return c * (np.abs(np.sin(u + 1.2 * np.abs(np.sin(an * 5)))) - .5)
neck = lambda p: smin(rope(p, NK, [1.15, 1.35, .98, .78, .66], .1, 14), ell(p, (0, 6.75, .10), (1.75, 1.75, 1.40)), .5); tail = lambda p: rope(p, TL, [1.05, .98, .72, .50, .34, .22, .10], .1, 18)
a.shape("night", lambda p: neck(p) - scales(p, .035), (-2.2, 4.2, -2.4), (2.2, 12.6, 2.6), .050, nw, .36); a.shape("night", lambda p: tail(p) - scales(p, .03), *around(TL, 1.4), .056, tw, .34); m, mt = a.faces(nw), a.faces(tw)
def rim_(f, c, d):
    L_ = np.linspace(2.6, 0, 200); v = f((c + np.outer(L_, d)).astype(np.float32)); return c + d * L_[(v < 0).argmax()]
for i in range(26):                                    # a line of gold blades down its back
    p, d = along(NK[1:], i / 25); n = unit(*(V(0, .15, -1) - d * (V(0, .15, -1) @ d))); b = rim_(neck, p, n); l = .55 + .75 * np.sin(np.pi * i / 25) ** 1.5; blade(m, "gold" if i % 3 == 0 else "indigo", b - n * .1, n * .8 - d * .75, d + n * .2, l * 1.25, .17, -.15, 5, None, "gold")
for i in range(44):
    t = .02 + .93 * i / 43; p, d = along(TL, t); n = unit(*(V(0, .4, -1) - d * (V(0, .4, -1) @ d))); r = np.interp(t, np.linspace(0, 1, 7), [1.05, .98, .72, .50, .34, .22, .10]); blade(mt, "gold" if i % 3 == 0 else "indigo", p + n * r * .8, n * .8 + d * .9, d - n * .2, .8 * (1 - .4 * t), .15, .15, 5, None, "gold")
for i in range(20):                                    # plates on its throat
    p, d = along(NK[1:], .10 + .86 * i / 19); n = unit(*(V(0, 0, 1.) - d * d[2])); b = rim_(neck, p, n); s_ = np.cross(n, d); m.tube("ivory", [b + s_ * x * .42 - n * abs(x) ** 2 * .20 - d * .08 * (1 - abs(x)) for x in np.linspace(-1, 1, 7)], [.02, .07, .10, .11, .10, .07, .02], 6)
# ---- the shell over its breast, and the light behind it -----------------------------------------------------------------------------------------
CC = V(0, 6.80, .95); a.bone("core", "chest", CC); orb(a.faces("core"), "light", CC, .62, 16)
breast = lambda p: smin(ell(p, (0, 6.75, .10), (1.92, 1.95, 1.62)), ell(p, (0, 7.6, .55), (1.30, 1.00, 1.10)), .3)
cuts = [(0, 7.75, 1), (.72, 7.05, 1), (-.72, 7.05, 1), (.62, 6.0, 1), (-.62, 6.0, 1), (0, 6.75, 1), (0, 5.35, 1)]; cl = cells(cuts)
for i, c in enumerate(cuts):
    b = f"shell{i}"; a.bone(b, "chest", (c[0], c[1], 1.5)); own = cl(i, .035); a.shape("ivory", lambda p, own=own: most(np.abs(breast(p)) - .09, own(p * V(1, 1, 0) + V(0, 0, 1)), .55 - p[..., 2] + .35 * np.abs(p[..., 0])), (-2.1, 4.6, .3), (2.1, 9.0, 2.2), .040, b, .42)
    a.shape("gold", lambda p, own=own: most(np.abs(breast(p) - .05) - .05, np.abs(own(p * V(1, 1, 0) + V(0, 0, 1)) + .05) - .045, .60 - p[..., 2] + .35 * np.abs(p[..., 0])), (-2.1, 4.6, .3), (2.1, 9.0, 2.2), .034, b, .42)
# ---- the head: long, narrow, and a ring for a brim ------------------------------------------------------------------------------------------------
H = V(0, 11.75, 1.75); HM = frame((0, -.30, 1.)) * 1.45; HI = np.linalg.inv(HM.T); hi_ = lambda p: (p - H) @ HI; o = lambda x, y, z: H + HM @ V(x, y, z)
def skull(q): d = smin(ell(q, (0, .05, -.05), (.58, .52, .78)), ell(q, (0, -.08, 1.05), (.33, .26, 1.05)), .3); d = smin(d, ell(sx(q), (.36, .20, .25), (.22, .18, .46)), .12); return d
a.shape("night", lambda p: smax(skull(hi_(p)), -(hi_(p)[..., 1] + .20 + 9. * (hi_(p)[..., 2] < .05)), .03), H - 2.6, H + 3.6, .044, "head", .42); a.bone("jaw", "head", at(o(0, -.22, .1)))
JM = frame((0, -.56, 1.)) * 1.45; JI = np.linalg.inv(JM.T); jo = lambda p: (p - o(0, -.24, .05)) @ JI; a.shape("night", lambda p: smin(ell(jo(p), (0, -.08, .15), (.40, .20, .50)), ell(jo(p), (0, -.05, .95), (.25, .13, .90)), .2), H - 3.2, H + 3.6, .044, "jaw", .42); m = a.faces("head"); mj = a.faces("jaw")
for i in range(9):
    z = .55 + 1.45 * i / 8; x = np.interp(i / 8, [0, 1], [.30, .10]); l = .20 + .12 * (i % 2)
    for s in (1, -1): crystal(m, ("ivory", "ivory"), [o(s * x, -.16, z), o(s * x, -.20 - l, z - .03)], [.05, 0], 4); b = V(*at(o(0, -.24, .05))); crystal(mj, ("ivory", "ivory"), [b + JM @ V(s * x * .85, .04, z - .1), b + JM @ V(s * x * .85, .06 + l * .7, z - .12)], [.04, 0], 4)
for s in (1, -1):
    e = o(s * .47, .20, .42); F = frame(unit(s * .85, .25, .45)) * 1.45; m.face("eye", *[e + F @ V(.23 * np.cos(u), .085 * np.sin(u) + .06 * np.cos(u) * s, .10) for u in np.linspace(0, 2 * np.pi, 14, False)], out=F[:, 2]); m.face("night", *[e + F @ V(.035 * np.cos(u) - .02 * s, .085 * np.sin(u), .115) for u in np.linspace(0, 2 * np.pi, 10, False)], out=F[:, 2]); m.tube("night", [e + F @ V(x, .115 - .25 * x * x + .06 * x * s / .23, .10) for x in np.linspace(-.27, .27, 7)], .05, 5)
    for k in range(3): blade(m, "indigo", o(s * .45, -.05 - .15 * k, -.25), HM @ V(s * .9, -.25 - .3 * k, -.9), HM @ V(0, 1, 0), 1.2 - .2 * k, .15, .1, 5, None, "gold")
for s in (1, -1):                                      # two pairs of horns, that nearly close into a ring behind the head
    for (r, z0, t1, th, y0) in ((2.55, -.35, 2.72, .27, .42), (1.55, -.15, 2.2, .17, .30)):
        C_ = o(0, y0 + r * .93, z0 - .45); P = [o(s * .26, y0 - .15, z0 + .25)] + [C_ + HM @ V(s * np.sin(u) * r, -np.cos(u) * r, -.18 * np.sin(u)) for u in np.linspace(.26, t1, 14)]; Q_ = smooth([at(c) for c in P], 3); m.tube("indigo", Q_, np.interp(np.linspace(0, 1, len(Q_)), [0, .15, .6, 1], [th * .8, th, th * .72, .01]), 8)
        for u in np.linspace(.8, t1 - .5, 5): p = C_ + HM @ V(s * np.sin(u) * r, -np.cos(u) * r, -.18 * np.sin(u)); d_ = HM @ V(s * np.cos(u), np.sin(u), 0); rr = np.interp(u, [.6, t1], [th, th * .3]); m.tube("gold", [p - d_ * .05, p + d_ * .05], rr * 1.22, 10)
    for k in range(5): blade(m, "indigo" if k % 2 else "night", o(s * (.30 + .05 * k), .30 - .16 * k, -.45), HM @ V(s * (.45 + .1 * k), .20 - .22 * k, -1.), HM @ V(s * .4, 1, 0), 1.75 - .16 * k, .19, .16, 6, None, "gold")
# ---- wings, cut like stones -----------------------------------------------------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    f_ = lambda x, y, z: V(s * x, y, z); A = [f_(1.0, 7.9, -.95), f_(3.1, 10.9, -2.3), f_(5.0, 13.2, -2.5)]; ww = a.limb([f"wing0_{q}", f"wing1_{q}"], "chest", A); a.shape("night", lambda p, A=A: rope(p, [at(c) for c in A], [.66, .40, .30], .08, 8), *around(A, .9), .048, ww, .38); R_ = A[2]
    a.bone(f"fan_{q}", f"wing1_{q}", at(R_)); mf = a.faces(f"fan_{q}"); m1 = a.faces(ww)
    TIP = [f_(6.6, 19.0, -3.6), f_(11.2, 17.6, -3.9), f_(14.0, 13.6, -3.9), f_(13.6, 9.0, -3.5), f_(10.4, 5.4, -2.9), f_(6.2, 3.4, -2.2)]
    for k, T_ in enumerate(TIP): mid = (R_ + T_) / 2 + V(0, .35, .35); mf.tube("gold", [at(c) for c in smooth([at(R_), at(mid), at(T_)], 6)], np.linspace(.20, .015, 13), 6); crystal(mf, ("gold", "gold"), [T_, T_ + unit(*(T_ - mid)) * .5], [.05, 0], 4)
    def pane(mm, k, P0, P1, P2, up):                    # between two fingers: facets round a point that stands out
        C_ = (P0 + P1 + P2) / 3; e = (P1 + P2) / 2 + (P0 - (P1 + P2) / 2) * .20; n_ = unit(*np.cross(P1 - P0, P2 - P0)); n_ = n_ if n_[2] > 0 else -n_; g = lambda u, v: P0 * (1 - u) + (P1 * (1 - v) + P2 * v) * u; hub = g(.62, .5) + n_ * .30; low = g(.30, .5) + n_ * .16
        ring_ = [g(.30, 0), g(.66, 0), P1, g(.985, .16) * .86 + e * .14, e, g(.985, .84) * .86 + e * .14, P2, g(.66, 1), g(.30, 1)]
        tri = [(P0, g(.30, 0), low), (P0, low, g(.30, 1)), (low, g(.30, 0), hub), (g(.30, 1), low, hub)] + [(ring_[i], ring_[i + 1], hub) for i in range(8)]
        for i, (a_, b_, c_) in enumerate(tri): part = f"pane{(i * 5 + k * 2) % 3}"; [mm.face(part, a_ + n_ * .012 * sg, b_ + n_ * .012 * sg, c_ + n_ * .012 * sg, out=n_ * sg) for sg in (1, -1)]
        mm.tube("rim", [ring_[j] for j in range(2, 7)], .035, 5)
    for k in range(5): pane(mf, k, R_, TIP[k], TIP[k + 1], None)
    pane(m1, 5, A[1], TIP[5], f_(1.1, 5.6, -1.4), None); pane(m1, 6, A[1], R_, TIP[5], None)
    crystal(a.faces(f"wing1_{q}"), ("ivory", "ivory"), [R_, R_ + f_(.1, .55, .7), R_ + f_(.1, .45, 1.5)], [.20, .16, 0], 6)
# ---- legs, drawn up, and claws ------------------------------------------------------------------------------------------------------------------------------------
for nm, G, r in (("fore", [(1.05, 7.2, .35), (1.95, 5.9, .55), (1.45, 5.0, 1.75)], (.40, .27, .17)), ("hind", [(.85, 4.5, -1.1), (2.05, 3.7, .1), (1.75, 2.1, -.75)], (.72, .42, .22))):
    lw = a.limbs([nm + "0_", nm + "1_"], "chest" if nm == "fore" else "body", G); a.shape("night", lambda p, G=G, r=r: rope(p, G, list(r), .08, 8), *around(G, .9), .044, lw, .38, True); mm = a.faces(nm + "1_", True); e = V(*G[2]); d = unit(*(e - V(*G[1])))
    for k in range(4): t = (k - 1.5) * .5; v = unit(*(d * .7 + V(np.sin(t), -.25, np.cos(t) * .8))); mm.tube("night", [e, e + v * .45, e + v * .80 + V(0, -.12, 0)], [r[2], .11, .08], 6); crystal(mm, ("gold", "ivory"), [e + v * .78 + V(0, -.12, 0), e + v * 1.0 + V(0, -.22, 0), e + v * 1.15 + V(0, -.52, 0)], [.085, .07, 0], 5)
# ---- the end of its tail: a staff's stone -------------------------------------------------------------------------------------------------------------------------------
E_ = V(*TL[-1]); a.bone("stone", "tail5", TL[-1]); mm = a.faces("stone"); C = E_ + V(-.25, .95, .4); crystal(mm, ("light", "ivory"), [C - V(0, .75, 0), C, C + V(0, .85, 0)], [.02, .42, 0], 6)
for k in range(3): t = k * 2 * np.pi / 3; mm.tube("gold", [E_, C + V(np.sin(t) * .62, -.45, np.cos(t) * .62), C + V(np.sin(t) * .70, .2, np.cos(t) * .70), C + V(np.sin(t) * .30, 1.0, np.cos(t) * .30)], [.09, .08, .06, .01], 6)
a.write()

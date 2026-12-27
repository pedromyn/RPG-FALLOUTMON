"""Sculpts Zênite, whom Sachi lets out of the dead Archmage: every magic there is, in one animal, which cannot hold it.
A black dragon as large as a mountain ridge, that leans on its forelegs with its head low, like something about to run. Its skull is a wedge with six burning slits. Stones of raw magic have broken out of its back, its shoulders and its arms from within, its breast has cracked over the light that they come from, and the skin of its wings hangs in rags. Black, bone, and one light: the colour of the magic that it will use next.
In units of sixteen metres, with the ground at 0. Writes godot/showcase/zenite.glb. Usage: python tools/sculpt/zenite.py
"""
from finals import *

a = Aspect("zenite"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 4.6, -3.0)); rng = np.random.default_rng(41)
NK = [(0, 4.6, -3.0), (0, 5.9, -.4), (0, 6.9, 2.0), (0, 7.5, 4.0), (0, 7.3, 5.8)]; nw = a.limb(["belly", "chest", "neck0", "neck1"], "body", NK); H = V(0, 7.15, 6.5); a.bone("head", "neck1", at(H))
TL = [(0, 4.5, -3.2), (.2, 3.6, -6.0), (1.8, 2.3, -8.8), (5.0, 1.7, -10.6), (8.8, 2.8, -10.4), (11.2, 5.8, -8.8)]; tw = a.limb([f"tail{i}" for i in range(5)], "body", TL)
plates = lambda p, c=.06: c * (np.abs(((p[..., 2] - .35 * p[..., 1]) * 1.5 + .22 * np.abs(np.sin(np.arctan2(p[..., 0], p[..., 1] - 4) * 6))) % 1. - .5) * 2 - .5)      # overlapping scales, as large as doors
trunk = lambda p: smin(smin(rope(p, NK, [1.35, 1.75, 1.45, 1.02, .82], .15, 16), ell(p, (0, 6.15, .85), (2.15, 2.05, 2.20)), .5), ell(sx(p), (1.35, 7.15, .55), (1.15, 1.05, 1.45)), .5)
tail = lambda p: rope(p, TL, [1.25, .95, .66, .42, .26, .08], .15, 18)
breast = lambda p: smin(ell(p, (0, 5.75, 1.75), (1.55, 1.90, 1.55)), ell(p, (0, 7.0, 2.7), (1.05, .95, 1.10)), .4)
a.shape("night", lambda p: smax(trunk(p) - plates(p), -(breast(p) - .02) - 9. * (p[..., 2] < 1.4), .05), (-3.2, 2.6, -5.0), (3.2, 9.3, 7.0), .068, nw, .36); a.shape("night", lambda p: tail(p) - plates(p, .04), *around(TL, 1.6), .070, tw, .34); m, mt = a.faces(nw), a.faces(tw)
# ---- the breast: cracked, with the light behind it ------------------------------------------------------------------------------------------
CC = V(0, 5.9, 1.9); a.bone("core", "chest", at(CC)); orb(a.faces("core"), "light", CC, .95, 16); a.shape("pane0", lambda p: breast(p) + .20, (-2.2, 3.4, 0), (2.2, 8.4, 4.4), .070, "chest", .35)
cuts = [(0, 7.45, 1), (.80, 6.75, 1), (-.72, 6.60, 1), (.95, 5.45, 1), (-.98, 5.60, 1), (.05, 5.95, 1), (.10, 4.70, 1)]; cl = cells(cuts)
for i, c in enumerate(cuts):
    b = f"shell{i}"; a.bone(b, "chest", (c[0], c[1], 2.8)); own = cl(i, .11); a.shape("night", lambda p, own=own: most(np.abs(breast(p)) - .11, own(p * V(1, 1, 0) + V(.09 * 0, 0, 1)) + .05 * np.sin(p[..., 0] * 11 + p[..., 1] * 7), .9 - p[..., 2]), (-2.2, 3.3, .8), (2.2, 8.5, 4.4), .046, b, .42)
# ---- stones of raw magic, which broke out of it ------------------------------------------------------------------------------------------------
def shard(mm, b, d, l, w, k=0): d = unit(*d); b = V(*b); n = 5; crystal(mm, (f"pane{k % 3}", f"pane{(k + 1) % 3}"), [b - d * .4, b + d * l * .28, b + d * l * .62, b + d * l], [w * .7, w, w * .62, 0], n, rng.uniform(0, 3))
def surf(f, c, d, L0=4.): L_ = np.linspace(L0, 0, 220); d = unit(*d); v = f((V(*c) + np.outer(L_, d)).astype(np.float32)); return V(*c) + d * L_[(v < 0).argmax()]
for i in range(20):                                    # along its back, highest over the shoulders
    t = i / 19; p, d = along(NK, .04 + .86 * t); up = unit(*(V(0, 1, 0) - d * d[1])); h = 1.5 + 4.6 * np.exp(-((t - .42) / .20) ** 2)
    for x in ((0,) if i % 3 else (-.45, .5)): b = surf(trunk, p, up + V(x, 0, 0)); shard(m, b, up * .9 - d * .75 + V(x * .9 + rng.normal(0, .10), 0, 0), h * rng.uniform(.8, 1.15), .24 + .12 * h, i)
for i in range(16): p, d = along(TL, .05 + .80 * i / 15); r = np.interp(i / 15, [0, .4, 1], [1.1, .6, .25]); shard(mt, p + V(0, r * .8, 0), V(rng.normal(0, .15), 1, 0) + d * .7, 2.2 - .10 * i, .34 - .012 * i, i)
for k in range(7): u = k * 2 * np.pi / 7; e = V(*TL[-1]); shard(mt, e - V(0, .2, 0), V(np.sin(u) * .7, 1., np.cos(u) * .7) + (V(0, 1.5, 0) if k == 0 else V(0, 0, 0)), 2.6 if k == 0 else 1.5, .30, k)
for s, n_ in ((1, 9), (-1, 5)):                        # one shoulder is nearly all stone
    for k in range(n_): u = k * 2.4; d = V(s * (.75 + .3 * np.sin(u)), .75 + .45 * np.cos(u), .35 * np.sin(u * 1.7)); shard(m, surf(trunk, (s * 1.35, 7.0, .6), d), d, (3.4 if s > 0 else 1.7) * rng.uniform(.7, 1.2), .50 if s > 0 else .28, k)
# ---- the skull: a wedge, six slits, and jaws like a trap ----------------------------------------------------------------------------------------------
K = 1.75; HM = frame((0, -.20, 1.)) * K; HI = np.linalg.inv(HM.T); hi_ = lambda p: (p - H) @ HI; o = lambda x, y, z: H + HM @ V(x, y, z)
def skull(q):
    d = smin(ell(q, (0, .06, -.10), (.66, .46, .82)), ell(q, (0, -.02, 1.05), (.36, .27, 1.25)), .28); d = smin(d, ell(sx(q), (.44, .24, .40), (.17, .15, .78)), .10); d = smin(d, ell(sx(q), (.62, -.12, -.25), (.22, .32, .45)), .12)
    d = smax(d, -cap(sx(q), (.44, .02, .20), (.26, .00, 1.35), .13, .05), .05); return smax(d, -.22 - q[..., 1] - 9. * (q[..., 2] < -.35), .04) - .014 * np.sin(q[..., 2] * 17 + np.abs(q[..., 0]) * 9)      # hollow cheeks; its gums end here
a.shape("night", lambda p: skull(hi_(p)) * K, H - 2.4, H + 5.0, .062, "head", .42); JP = o(0, -.24, -.25); a.bone("jaw", "head", at(JP)); JM = frame((0, -.62, 1.)) * K; JI = np.linalg.inv(JM.T); jo = lambda p: (p - JP) @ JI; j_ = lambda x, y, z: JP + JM @ V(x, y, z)
a.shape("night", lambda p: smax(smin(smin(ell(jo(p), (0, -.12, .45), (.52, .24, .62)), ell(jo(p), (0, -.08, 1.35), (.30, .17, 1.15)), .2), ell(jo(p), (0, -.28, 2.25), (.10, .26, .16)), .12), jo(p)[..., 1] - .05, .04) * K, JP - 4.6, JP + 4.8, .062, "jaw", .42); mh, mj = a.faces("head"), a.faces("jaw")
a.shape("pane0", lambda p: rope(jo(p), [(0, -.08, -.25), (0, .06, .5), (0, .02, 1.2)], [.26, .24, .05], .05, 7) * K, JP - 3, JP + 4, .06, "jaw", .35)      # the light stands in its throat
for i in range(12):
    t = i / 11; z = .22 + 1.95 * t; x = np.interp(t, [0, .5, .9, 1], [.40, .31, .17, .08]); l = (.24 + .30 * ((i * 5) % 7) / 6) * (1.25 if i in (9, 10) else 1)
    for s in (1, -1): crystal(mh, ("ivory", "ivory"), [o(s * x, -.14, z), o(s * x * 1.08, -.22 - l * .5, z + .03), o(s * x, -.20 - l, z - .10)], [.085, .055, 0], 5); crystal(mj, ("ivory", "ivory"), [j_(s * x * .88, -.02, z + .05), j_(s * x * .96, .06 + l * .45, z + .08), j_(s * x * .88, .06 + l * .85, z - .02)], [.080, .05, 0], 5)
for s in (1, -1):
    for k, (x, y, z, w_) in enumerate(((.47, .13, .62, .30), (.53, .16, .08, .20), (.36, .10, 1.10, .16))):       # slits, set deep under the brow
        d = unit(s * 1., .10, .55); F = frame(d); L_ = np.linspace(1.2, 0, 260); c0 = V(s * x * .5, y, z - .1); v = skull((c0 + np.outer(L_, d)).astype(np.float32)); e = c0 + d * (L_[(v < 0).argmax()] + .012); q_ = w_ / .3; P = [e + F @ V(-s * w_ * 1.1, .02 + .15 * q_, .01), e + F @ V(-s * w_ * .1, .11 * q_, .04), e + F @ V(s * w_ * 1.1, -.12 * q_, .01), e + F @ V(s * w_ * .1, -.13 * q_, .04)]
        mh.face("eye", *[o(*c) for c in P], out=HM @ d)
    for k, (P, r) in enumerate((([(.38, .30, -.35), (.95, .85, -1.25), (1.35, 1.75, -1.75), (1.30, 2.95, -1.55)], .23), ([(.55, .12, -.45), (1.35, .30, -1.35), (2.10, .85, -2.05), (2.55, 1.85, -2.25)], .20), ([(.62, -.12, -.40), (1.40, -.25, -1.15), (2.10, -.15, -1.85), (2.65, .35, -2.35)], .15), ([(.18, .42, -.30), (.32, 1.0, -1.10), (.42, 1.45, -1.95), (.45, 1.65, -2.9)], .16))):       # horns like broken lances, all swept back
        Q = smooth([at(o(s * x, y, z)) for x, y, z in P], 5); mh.tube("horn", Q, np.linspace(1, .0, len(Q)) ** .7 * r * K + .004, 6)
        for u in (.30, .52, .72): p, d = along([o(s * x, y, z) for x, y, z in P], u); crystal(mh, ("horn", "horn"), [p, p + (V(0, .8, -.2) + d * .8) * .42 * (1.2 - u)], [r * K * (1 - u) * .8, 0], 4)
        shard(mh, along([o(s * x, y, z) for x, y, z in P], .93)[0], along([o(s * x, y, z) for x, y, z in P], .97)[1], .75, .11, k)
    for k in range(4): q = (.70, -.30 - .10 * k, .05 - .22 * k); crystal(mh, ("horn", "horn"), [o(s * .55, q[1] + .1, q[2]), o(s * (.95 + .08 * k), q[1] - .10, q[2] - .5), o(s * (1.10 + .1 * k), q[1] - .15, q[2] - 1.0)], [.16, .09, 0], 5)
# ---- wings: two hands of a ruin, with rags between their fingers ------------------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    f_ = lambda x, y, z: V(s * x, y, z); A = [f_(1.3, 7.7, -.5), f_(5.2, 11.6, -2.4), f_(9.0, 16.2, -1.6)]; ww = a.limb([f"wing0_{q}", f"wing1_{q}"], "chest", A); a.shape("night", lambda p, A=A: rope(p, [at(c) for c in A], [.92, .58, .40], .12, 10) - .05 * np.sin(p[..., 1] * 5 + p[..., 0] * 2), *around(A, 1.3), .070, ww, .38); R_ = A[2]
    a.bone(f"fan_{q}", f"wing1_{q}", at(R_)); mf, m1 = a.faces(f"fan_{q}"), a.faces(ww); TIP = [f_(15.5, 24.0, -4.6), f_(21.0, 18.5, -5.4), f_(22.0, 11.6, -5.2), f_(18.2, 5.6, -4.6), f_(12.4, 2.6, -3.8)]
    FG = [smooth([at(R_), at((R_ * .55 + T_ * .45) + V(s * .6, 1.5 - .25 * k, 1.0)), at(T_)], 8) for k, T_ in enumerate(TIP)]
    for k, P in enumerate(FG): mf.tube("horn", P, np.linspace(.34, .02, len(P)), 6); [crystal(mf, ("horn", "horn"), [along(P, u)[0], along(P, u)[0] + along(P, u)[1] * .5 + V(0, .5, .35)], [.13, 0], 4) for u in (.25, .5, .75)]
    def rag(mm, E0, E1, seed, base=0.):                # the skin between two edges: hanging in tatters, with holes burnt through it, and light along what is torn
        N, W = 16, 9; g = lambda u, v: along(E0, u)[0] * (1 - v) + along(E1, u)[0] * v; end = [1. - .30 * np.sin(np.pi * j / W) - (.13 + .16 * ((j * 7 + seed) % 5) / 4) * (j % 2) * (0 < j < W) for j in range(W + 1)]; r_ = np.random.default_rng(seed); hole = [(r_.uniform(.45, .85), r_.uniform(.2, .8), r_.uniform(.06, .12)) for _ in range(3)]
        G = [[g(base + (e - base) * i / N, j / W) + V(0, 0, .55 * np.sin(np.pi * j / W) * np.sin(np.pi * .8 * i / N)) for j, e in enumerate(end)] for i in range(N + 1)]; out_ = lambda i, j: any(np.hypot((i + .5) / N - x, (j + .5) / W - y) < r for x, y, r in hole)
        for i in range(N):
            for j in range(W):
                if out_(i, j): continue
                c = [G[i][j], G[i][j + 1], G[i + 1][j + 1], G[i + 1][j]]; n_ = np.cross(c[2] - c[0], c[3] - c[1]); n_ = n_ / (L(n_) + 1e-9)
                for sg in (1, -1): mm.face("web_b" if i > N * .62 and (i + j) % 2 else "web", *[x + n_ * .02 * sg for x in c], out=n_ * sg)
                for di, dj, x, y in ((-1, 0, 0, 1), (1, 0, 3, 2), (0, -1, 0, 3), (0, 1, 1, 2)):
                    if 0 <= i + di < N and 0 <= j + dj < W and out_(i + di, j + dj): mm.tube("rim", [c[x], c[y]], .05, 4)
        mm.tube("rim", [G[N][j] for j in range(W + 1)], .06, 4); [mm.tube("rim", [G[i][j] + V(0, 0, .05) for i in range(2, int(N * .7))], np.linspace(.05, .01, int(N * .7) - 2), 4) for j in (3, 6)]
    for k in range(4): rag(mf, FG[k], FG[k + 1], 7 * k + (s > 0) * 3)
    rag(m1, smooth([at(A[1]), at((A[1] + TIP[4]) / 2 + V(0, .6, .5)), at(TIP[4])], 8), smooth([at(A[0]), at(f_(2.6, 6.0, -2.4)), at(f_(3.6, 3.4, -4.4))], 8), 31 + (s > 0)); rag(m1, FG[4], smooth([at(A[1] + V(0, 0, .02)), at((A[1] + TIP[4]) / 2 + V(0, .6, .5)), at(TIP[4])], 8), 17 + (s > 0))
    crystal(mf, ("ivory", "ivory"), [R_, R_ + f_(-.2, 1.1, 1.2), R_ + f_(.1, 1.3, 2.9)], [.42, .30, 0], 6)
    for k in range(9 if s > 0 else 6): u = .18 + .78 * k / 8; p, d = along(A, u); shard(m1, p + V(0, .3, 0), V(s * -.35, .9, .25) + d * .5 + V(rng.normal(0, .15), 0, 0), 1.4 + 2.4 * abs(np.sin(k * 2.1)), .36, k)
# ---- four legs, bent, and claws as long as houses --------------------------------------------------------------------------------------------------------------
for q, s in (("l", 1), ("r", -1)):
    for nm, G, R, up in (("fore", [(s * 1.75, 6.5, 1.2), (s * 3.9, 4.3, .1), (s * 3.5, 1.9, 2.4), (s * 3.55, .55, 2.9)], (1.25, .80, .62, .50), "chest"), ("hind", [(s * 1.25, 4.7, -3.0), (s * 3.0, 3.4, -1.7), (s * 2.7, 1.7, -4.1), (s * 2.75, .50, -3.5)], (1.45, .88, .52, .42), "body")):
        lw = a.limb([f"{nm}0_{q}", f"{nm}1_{q}", f"{nm}2_{q}"], up, G); a.shape("night", lambda p, G=G, R=R: rope(p, G, list(R), .14, 9) - plates(p * V(1, 1, 1), .05), *around(G, 1.6), .068, lw, .36); e = V(*G[3]); mm = a.faces(f"{nm}2_{q}"); big = 1. if nm == "fore" else .75
        T_ = [[at(e), at(e + V(np.sin(t) * .9, .15, np.cos(t) * .95) * big), at(V(e[0] + np.sin(t) * 1.65 * big, .26, e[2] + np.cos(t) * 1.75 * big))] for t in (-.85, -.28, .30, .88)] + [[at(e), at(e + V(0, 0, -.6)), at(V(e[0], .25, e[2] - 1.15 * big))]]; a.shape("night", lambda p, T_=T_, big=big: smax(least(*[rope(p, t, [.46 * big, .36 * big, .27 * big], .06, 6) for t in T_]), .02 - p[..., 1], .05), e - V(2.2, .7, 2.0), e + V(2.2, .9, 2.5), .058, f"{nm}2_{q}", .4)
        for t in T_: c = V(*t[2]); d = unit(*((c - e) * V(1, 0, 1))); crystal(mm, ("ivory", "ivory"), [c + V(0, .08, 0), c + d * .55 * big + V(0, .30, 0), c + d * 1.35 * big - V(0, .24, 0)], [.24 * big, .20 * big, 0], 6)
        for k in range(5 if s > 0 else 3): t = .30 + .12 * k; p, d = along(G, t); shard(a.faces(lw), p + V(s * R[1] * .6, .1, -.2), V(s * 1., .55, -.5) - d * .5, 1.0 + .7 * (k % 2), .22, k)
a.write()

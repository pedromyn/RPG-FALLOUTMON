"""Sculpts Alvorada, who stands between you and the end of everything: the last sunrise, in the shape of a white moth whose wings are the sky of that morning.
All that is still alive has sent her. She does not hate you; she only does not move out of the way. When she opens, the suns on her wings turn out to be eyes, and the whole day stands behind her.
In units of ten metres, with the ground at 0. Writes godot/showcase/alvorada.glb. Usage: python tools/sculpt/alvorada.py
"""
from aspect import *

a = Aspect("alvorada", scale=.18, light=.45); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 5.2, 0)); a.bone("abdomen", "body", (0, 4.5, -.15)); a.bone("tip", "abdomen", (0, 2.9, .05)); a.bone("head", "body", (0, 6.35, .35)); rng = np.random.default_rng(6)
# ---- the body: all down --------------------------------------------------------------------------------------------------
AB = [(0, 4.9, -.05), (0, 3.7, -.25), (0, 2.5, .10), (0, 1.65, .85)]
def belly(p): t = p[..., 1] + .35 * p[..., 2]; return rope(p, AB, [.80, .84, .60, .16], .08, 9) - .10 * np.abs(np.sin(t * 5.2)) ** .6 - fur(turn_(p, 0, 0, .8), p[..., 1], .22, .60, .07)
w = follow(["body", "abdomen", "tip"], [(0, 5.4, 0), (0, 4.5, -.1), (0, 2.9, 0), (0, 1.6, .8)], .5)
a.shape("down", belly, (-1.2, 1.2, -1.4), (1.2, 5.9, 1.5), .034, w, .4)
a.shape("dawn", paint(belly, lambda p: np.abs(every_(p[..., 1] + .35 * p[..., 2] - .1, 1.208)) - .10 + 9 * (p[..., 1] > 4.4), .028), (-1.2, 1.2, -1.4), (1.2, 5.0, 1.5), .030, w, .35)
def ruff(p): d = smin(ell(p, (0, 5.35, .10), (1.02, .98, .92)), ell(sx(p), (.70, 5.75, -.05), (.55, .48, .52)), .25); return d - fur(turn_(p, 0, 0, 1.0), p[..., 1] + .2 * np.abs(p[..., 0]), .30, .62, .20)
a.shape("down", ruff, (-1.7, 3.9, -1.4), (1.7, 6.7, 1.6), .036, "body", .4)
HC = V(0, 6.55, .62); skull = lambda p: smin(ell(p, HC, (.66, .58, .56)), ell(p, HC + V(0, -.22, .30), (.36, .26, .30)), .2) - fur(turn_(p, 0, .4, .6), p[..., 1], .22, .34, .06) * ss(.75, .45, p[..., 2])
HB = (HC - 1.1, HC + 1.1)
a.shape("down", skull, *HB, .022, "head", .45)
E0 = HC + V(.44, .06, .30); lens = lambda p, g=0.: (lambda q: ell(q, (0, 0, 0), (.27 + g, .34 + g, .26 + g)))(p - E0)
a.shape("night", lens, E0 - .5, E0 + .5, .016, "head", .4, True); a.shape("gold", lambda p: smax(lens(p, .035), -(lens(p, -.03)) - 9 * (p[..., 2] < E0[2] + .10 * np.sign(p[..., 0])), .01) + 9 * ((p[..., 0] - E0[0]) * .7 + (p[..., 2] - E0[2]) > .10), E0 - .5, E0 + .5, .016, "head", .4, True)
m = a.faces("head", True)                       # in her eyes, the same morning
n = unit(.55, .1, .83); s = unit(*np.cross(V(0, 1, 0), n)); u = np.cross(n, s)
for part, cx, cy, r in (("rose", 0, -.12, .13), ("sun", 0, -.12, .075), ("sun", -.05, .13, .05)):
    q = []
    for t in np.arange(16) * np.pi / 8:
        o = E0 + s * (cx + r * np.sin(t)) + u * (cy + r * np.cos(t)); z = next((z for z in np.linspace(.5, -.1, 240) if lens((o + n * z)[None])[0] < 0), .1); q.append(o + n * (z + (.006 if part == "rose" else .012)))
    m.face(part, *q, out=n)
a.shape("night", paint(skull, lambda p: (lambda x, y: np.maximum(np.abs(y + .37 - .9 * x * x) - .013, np.abs(x) - .13))(p[..., 0], p[..., 1] - HC[1]) + 9 * (p[..., 2] < HC[2]), .020), *HB, .012, "head", .4)
# ---- antennae like two feathers ---------------------------------------------------------------------------------------------
AN = [V(.22, 7.02, .72), V(.60, 7.75, 1.05), V(1.30, 8.45, 1.05), V(2.05, 8.80, .75), V(2.65, 8.75, .35)]; w = a.limbs(["ant0_", "ant1_"], "head", [AN[0], AN[2], AN[4]])
m = a.faces(w, True); m.tube("gold", AN, [.060, .055, .045, .032, .015], 6)
for i, k in enumerate(np.linspace(.15, 1, 24)):
    v_ = k * 3.999; j = int(v_); p = AN[j] + (AN[j + 1] - AN[j]) * (v_ - j); d = unit(*(AN[j + 1] - AN[j])); nn = unit(*np.cross(d, V(0, 0, 1))); l = .62 * np.sin(np.pi * min(1, k * .85 + .12)) ** .8
    for sg in (-1, 1): e = p + (nn * sg + d * .55) * l; m.tube("down", [p, (p + e) / 2 + d * -.03, e], [.030, .024, .006], 4)
# ---- legs, folded before her like hands ----------------------------------------------------------------------------------------
for i, P in enumerate(([(.45, 5.25, .75), (1.05, 4.75, 1.45), (.40, 4.45, 1.95), (.14, 4.75, 2.15)], [(.55, 4.85, .60), (1.45, 4.05, 1.30), (.95, 3.35, 1.85), (.60, 3.05, 2.10)], [(.50, 4.55, .35), (1.35, 3.30, .75), (1.05, 2.25, 1.30), (.80, 1.85, 1.65)])):
    w = a.limbs([f"leg{i}a_", f"leg{i}b_"], "body", [P[0], P[1], P[3]]); a.shape("down", lambda p, P=P: rope(p, P[:3], [.20, .15, .11], .03, 6) - fur(turn_(p, P[1][0], P[1][2], .3), p[..., 1], .16, .3, .06), *around(P, .4), .024, w, .4, True); a.shape("gold", lambda p, P=P: rope(p, P[2:], [.09, .035], .02, 4), *around(P[2:], .2), .014, w, .4, True)
# ---- the wings. A sky, in bands that end in long torn clouds: night outside, then dusk, rose, gold and the white of day at the root ------------------
def outline(pts, n=150):
    P = np.array(pts, float); t = np.linspace(0, len(P) - 1, n); i = np.clip(t.astype(int), 0, len(P) - 2); f = (t - i)[:, None]; g = lambda j: P[np.clip(j, 0, len(P) - 1)]
    return .5 * (2 * g(i) + (g(i + 1) - g(i - 1)) * f + (2 * g(i - 1) - 5 * g(i) + 4 * g(i + 1) - g(i + 2)) * f ** 2 + (3 * g(i) - g(i - 1) - 3 * g(i + 1) + g(i + 2)) * f ** 3)
def wing(name, root, edge_, sun, sr, z0, back):
    """A fan of rays from the root to the edge; the colour of each patch comes from how far out it lies."""
    [a.bone(name + q, "body", f(root)) for q, f in (("l", at), ("r", flip))]; m = a.faces(name, True); E = outline(edge_); C = V(*root)[:2]; S = V(*sun)
    at_ = lambda i, k: (lambda q: V(q[0], q[1], z0 - back * (L((q - C)[None])[0] / 6) ** 1.6 + .10 * np.sin(i * .33) * k))(C + (E[i] - C) * k)
    cut = [(.0, "day"), (.26, "dawn"), (.42, "peach"), (.56, "rose"), (.70, "dusk"), (.86, "night"), (1., "")]
    def rim(j, i): return cut[j][0] if j in (0, 6) else cut[j][0] + .030 * np.sin(i * .45) + .024 * np.sin(i * 1.15 + j)      # where a band begins on this ray
    for i in range(len(E) - 1):
        for j in range(6):
            N = 4
            for r in range(N):
                k = lambda i_, t: max(.03, rim(j, i_) + (rim(j + 1, i_) - rim(j, i_)) * t / N); q = [at_(i, k(i, r)), at_(i, k(i, r + 1)), at_(i + 1, k(i + 1, r + 1)), at_(i + 1, k(i + 1, r))]
                for f in (1, -1): m.face(cut[j][1], *[c + V(0, 0, .022 * f) for c in q], out=(0, 0, f))
    deep = lambda q: z0 - back * (np.hypot(*(q - C)) / 6) ** 1.6
    for j, (part, r0, r1) in enumerate((("sun_b", .92, 1.10), ("night", .74, .92), ("dawn", .50, .74), ("sun", 0, .50))):                 # the sun, in rings, on both sides
        for t in np.arange(48) * np.pi / 24:
            q = [S + sr * r_ * V(np.sin(u), np.cos(u)) for r_, u in ((r0, t), (r1, t), (r1, t + np.pi / 24), (r0, t + np.pi / 24))]
            for f in (1, -1): m.face(part, *[V(c[0], c[1], deep(c) + .13 * f) for c in (q if r0 else q[1:])], out=(0, 0, f))
    for i in range(6, len(E) - 1, 15): m.tube("vein", [at_(i, k) + V(0, 0, .03) for k in np.linspace(.03, .97, 8)], np.linspace(.065, .015, 8), 4)
    m.tube("vein", [at_(i, 1.) for i in range(len(E))], .040, 5)
    for i in range(4, len(E) - 1, 8):                       # the last stars, along the rim
        c = at_(i, .93) + V(0, 0, .06); m.face("sun_b", *[c + V((.11 if j % 2 == 0 else .035) * np.sin(j * np.pi / 4), (.11 if j % 2 == 0 else .035) * np.cos(j * np.pi / 4), 0) for j in range(8)], out=(0, 0, 1))
    c = V(sun[0], sun[1], z0 - back * (np.hypot(*(S - C)) / 6) ** 1.6 + .17); [a.bone(name.replace("_", "eye_") + q, name + q, f(c)) for q, f in (("l", at), ("r", flip))]; m = a.faces(name.replace("_", "eye_"), True)     # what the sun really is
    m.face("night", *[c + V(sr * .16 * np.sin(t), sr * .46 * np.cos(t), 0) for t in np.arange(20) * np.pi / 10], out=(0, 0, 1)); m.face("sun", *[c + V(-sr * .02 + sr * .05 * np.sin(t), sr * .24 + sr * .08 * np.cos(t), .02) for t in np.arange(12) * np.pi / 6], out=(0, 0, 1))
wing("fore_", (.55, 5.75, -.30), [(1.0, 6.3), (2.6, 8.6), (5.0, 10.9), (7.6, 12.0), (9.0, 11.4), (8.75, 9.9), (8.1, 8.6), (7.9, 7.3), (6.9, 6.3), (5.2, 5.6), (3.0, 5.1), (1.0, 5.2)], (5.75, 8.75), 1.20, -.30, 1.0)
wing("hind_", (.50, 5.10, -.45), [(1.2, 5.5), (3.4, 5.6), (5.6, 5.5), (6.9, 4.4), (6.6, 3.0), (5.5, 2.1), (4.9, .9), (4.3, -.0), (3.7, .75), (3.2, 1.7), (2.1, 2.3), (1.1, 3.6), (.7, 4.6)], (4.25, 3.75), .92, -.62, .8)
# ---- the day behind her --------------------------------------------------------------------------------------------------------
a.bone("halo", "body", (0, 7.2, -2.2)); SC = V(0, 7.2, -2.2); m = a.faces("halo"); m.face("orb", *[SC + V(2.6 * np.sin(t), 2.6 * np.cos(t), -.1) for t in np.arange(64)[::-1] * np.pi / 32], out=(0, 0, 1))
for k in range(28): t = k * np.pi / 14; d = V(np.sin(t), np.cos(t), 0); s = V(np.cos(t), -np.sin(t), 0); l = 7.5 if k % 2 == 0 else 5.2; m.face("ray", SC + d * 2.95 - s * .13, SC + d * 2.95 + s * .13, SC + d * l, out=(0, 0, 1))
a.write()

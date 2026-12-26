"""Design for Hod: Estilhaco, a fox of broken mirror. There is no fox: only the pieces, each showing a bit of one from another side, and the light that they agree on.
In units of ten metres, ground at 0. Writes godot/showcase/estilhaco.glb."""
from canids import *
a = Aspect("estilhaco"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 3.4, 0)); rng = np.random.default_rng(8); HC, HK, HR = V(0, 5.35, 2.75), 1.25, axes(0, .22)
TL = [V(*c) for c in smooth([(0, 3.8, -1.9), (0, 4.0, -3.0), (0, 5.2, -4.0), (0, 6.9, -4.1), (0, 8.4, -3.2)], 5)]; TR = np.interp(np.linspace(0, 1, len(TL)), [0, .3, .65, 1], [.25, .62, .85, .05]); Lf = [(.55, 3.2, 1.3), (.68, 1.75, 1.05), (.66, .22, 1.35)]; Lh = [(.50, 3.4, -1.45), (.78, 2.2, -1.0), (.70, 1.2, -1.9), (.70, .22, -1.5)]
def head(q): s = sx(q); d = ell(q, (0, 0, 0), (.50, .42, .48)); d = smin(d, cap(q, (0, -.08, .3), (0, -.16, 1.1), .27, .10), .12); d = smin(d, ell(s, (.36, -.12, .02), (.28, .27, .26)), .08); return d
def fox(p):
    d = smin(ell(p, (0, 3.45, .95), (.86, 1.02, 1.12)), ell(p, (0, 3.6, -1.35), (.72, .82, .98)), .6); d = smin(d, cap(p, (0, 3.55, .9), (0, 3.7, -1.3), .74, .66), .3); d = smin(d, cap(p, (0, 3.9, 1.2), (0, 5.1, 2.5), .78, .50), .3); q = sx(p); d = np.minimum(d, least(*[cap(q, x, y, r0, r1) for x, y, r0, r1 in ((Lf[0], Lf[1], .46, .26), (Lf[1], Lf[2], .25, .20), (Lh[0], Lh[1], .58, .32), (Lh[1], Lh[2], .28, .18), (Lh[2], Lh[3], .18, .19))]))
    d = np.minimum(d, least(*[cap(p, x, y, r0, r1) for x, y, r0, r1 in zip(TL, TL[1:], TR, TR[1:])])); return np.minimum(d, head((p - HC) @ HR / HK) * HK)
def grad(p, e=.01): g = np.stack([fox(p + V(*(e * (np.arange(3) == i)))) - fox(p - V(*(e * (np.arange(3) == i)))) for i in range(3)], -1); return g / np.maximum(L(g)[:, None], 1e-6)
X = rng.uniform((-1.6, 0, -5.2), (1.6, 9, 4.6), (260000, 3)).astype(np.float32); X = X[np.abs(fox(X)) < .25]
for _ in range(4): X = X - grad(X) * fox(X)[:, None]
X = X[np.abs(fox(X)) < .02]; near = (L(X - HC) < 1.75 * HK) | ((X[:, 1] < 2.6) & (X[:, 2] > -2.4)); gap = np.where(near, .34, .62) * np.where(L((X - HC)) < 1.75 * HK, .85, 1); d = np.full(len(X), 1e9); S = []; i = 0
while len(S) < 420:                                  # seeds spread evenly, closer where the shape is fine
    S.append(i); d = np.minimum(d, L(X - X[i]) / gap); i = int(np.argmax(d))
    if d[i] < 1: break
GP = gap[S]; S = X[S]; N = grad(S); print(len(S), "pieces"); GR = 48
a.shape("core", lambda p: fox(p) + .13, (-1.6, 0, -5.2), (1.6, 9.2, 4.6), .060, "body", .3)
for g in range(GR): a.bone(f"bit{g}", "body", (0, 3.4, 0))
M = [a.faces(f"bit{g}") for g in range(GR)]; TINT = ["mir_a", "mir_b", "mir_c", "mir_d", "mir_e", "mir_f"]
for i, (c, n) in enumerate(zip(S, N)):
    u = unit(*np.cross(n, V(0, 1, .01) if abs(n[1]) < .9 else V(1, 0, 0))); w = np.cross(n, u); R = GP[i] * .95; poly = [c + (u * np.cos(t) + w * np.sin(t)) * R for t in np.arange(10) * np.pi / 5]
    for j in np.argsort(L(S - c))[1:26]:
        if N[j] @ n < -.45: continue
        b = S[j] - c; b = b - n * (b @ n)
        if np.linalg.norm(b) < .05: continue
        b = unit(*b); e = c + (S[j] - c) / 2; k = (e - c) @ b - .016; out = []
        for p, q in zip(poly, poly[1:] + poly[:1]):
            x, y = (p - c) @ b - k, (q - c) @ b - k
            if x <= 0: out.append(p)
            if x * y < 0: out.append(p + (q - p) * x / (x - y))
        poly = out
        if len(poly) < 3: break
    if len(poly) < 3: continue
    # each sits a little askew, as glued
    ax = unit(*rng.normal(size=3)); l = rng.normal(0, .10); poly = [p + np.cross(ax, p - c) * l + n * .03 for p in poly]; back = [c + (p - c) * .82 - n * .13 for p in poly]; g = int((np.arctan2(c[0], c[1] - 3.4) + np.pi) / (2 * np.pi) * 6) % 6 + 6 * min(7, int((c[2] + 4.6) / 1.12)); part = TINT[int(rng.integers(0, 6))]; M[g].face(part, *poly, out=n)
    for (p, q), (r_, t_) in zip(zip(poly, poly[1:] + poly[:1]), zip(back, back[1:] + back[:1])): M[g].face("rim", p, q, t_, r_, out=(p + q) / 2 - c)
H = Head.__new__(Head); H.c, H.k, H.R = HC, HK, HR; a.bone("head", "body", HC); m = a.faces("head")
for s in (-1, 1):
    for part, z, g in (("void", 0, 1.35), ("eye", .025, 1.), ("pupil", .05, .0)):
        q = [(.13, .00), (.27, .015), (.42, .20), (.25, .16)] if g else [(.25, .015), (.29, .03), (.285, .165), (.25, .15)]; mid = np.mean(q, 0); q = [mid + (np.array(x) - mid) * (g or 1) for x in q]; m.face(part, *[H.out((s * x, y, .62 + z - .75 * (x - .13))) for x, y in q], out=HR @ V(s * .5, .2, 1))
for s in (-1, 1):                                    # ears: three blades each
    for part, q in (("mir_a", ((.10, .28), (.30, .36), (.46, 1.42))), ("mir_c", ((.33, .36), (.54, .22), (.49, 1.38))), ("core", ((.20, .36), (.44, .32), (.45, 1.05)))):
        A_ = [V(*H.out((s * x, y, -.02 + .05 * (part == "core")))) for x, y in q]; B_ = [p - HR @ V(0, 0, .16) for p in A_]; m.face(part, *A_, out=HR @ V(0, 0, 1)); m.face("mir_d", *B_, out=HR @ V(0, 0, -1)); [m.face("rim", A_[i], A_[j], B_[j], B_[i], out=(A_[i] + A_[j]) / 2 - np.mean(A_, 0)) for i, j in ((0, 1), (1, 2), (2, 0))]
crystal(m, ("void",), [H.out((0, -.05, 1.12)), H.out((0, -.06, 1.24))], [.14, .02], 5)
a.bone("void", "body", (0, 3.6, 1.0)); m = a.faces("void")                                        # inside: one eye that is everywhere
for k in range(3): m.tube("web", [V(0, 3.6, .4) + V((1.9 + .5 * k) * np.sin(t), (1.9 + .5 * k) * np.cos(t), 0) for t in np.linspace(0, 2 * np.pi, 7 + 0 * k)], .030, 4)
a.bone("halo", "body", (0, 5.6, -1.2)); halo(a.faces("halo"), (0, 5.6, -1.2), 3.0, 8); a.write()

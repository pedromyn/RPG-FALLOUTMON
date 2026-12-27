"""What the three beings behind Alvor's door have in common: Olvido, Afã and YH are one family. A grey smooth body, a white place where the face was rubbed out, arms that turn into white paper from the elbows down, and sheets that come off them."""
from finals import *

def head(a, C, neck, k=1., name="head", drawn=False):
    """The head: rubbed out, with the strokes of whoever tried to draw it again. `drawn`: they managed one, too simple and too kind."""
    C = V(*C); sk = lambda p: smin(ell(p, C, (.60 * k, .80 * k, .66 * k)), cap(p, neck, C, .40 * k, .34 * k), .25 * k)
    rub = lambda p: ell(p, C + V(.03, .02, .52) * k, (.66 * k, .78 * k, .60 * k)) + .05 * k * np.sin((p[..., 0] + p[..., 1] * .8) * 26 / k) * ss(.0, .3 * k, p[..., 2] - C[2])
    lo, hi = C - 1.4 * k, C + 1.3 * k; a.shape("grey", lambda p: np.maximum(sk(p), -rub(p)), lo, hi, .034 * k, name, .45); a.shape("paper", lambda p: np.maximum(sk(p) + .015, rub(p)), lo, hi, .034 * k, name, .45); m = a.faces(name)
    def on(x, y, out=.008): L_ = np.linspace(1.1 * k, 0, 160); Q = C + V(x * k, y * k, 0) + np.outer(L_, V(0, 0, 1)); v = sk(Q.astype(np.float32)); return Q[(v < 0).argmax()] + V(0, 0, out * k)
    if drawn:
        for s in (1, -1): m.tube("line", [on(s * (.23 + .15 * u), .10 - .085 * (1 - u * u)) for u in np.linspace(-1, 1, 11)], np.array([.4, .8, 1, 1.2, 1.3, 1.3, 1.3, 1.2, 1, .8, .4]) * .026 * k, 5)
        m.tube("line", [on(.27 * u, -.36 - .10 * (1 - u * u)) for u in np.linspace(-1, 1, 13)], np.interp(np.linspace(-1, 1, 13), [-1, 0, 1], [.008, .028, .008]) * k, 5)
    else:
        for i in range(11):
            y = -.44 + .085 * i; w = .42 * np.sqrt(max(.05, 1 - (y / .62) ** 2))
            if i % 4 != 2: m.tube("line", [on(.03 + w * t, y + .10 * t + .02 * np.sin(i * 3 + t * 5)) for t in np.linspace(-1, 1, 9)], np.array([.004, .012, .015, .012, .015, .017, .012, .010, .003]) * k, 4)
    return sk
def body(a, f, lo, hi, fl, gone, hatch=None, h=.055):
    """The trunk, grey, and white where `gone` is negative; `hatch` = (x0, x1, y0, y1, count): pencil strokes over that white place."""
    a.shape("grey", lambda p: np.maximum(f(p), -gone(p)), lo, hi, h, fl, .4); a.shape("paper", lambda p: np.maximum(f(p) + .03, gone(p)), lo, hi, h * .85, fl, .4)
    if not hatch: return
    x0, x1, y0, y1, n = hatch; m = a.faces(fl)
    for i in range(n):
        y = y0 + (y1 - y0) * i / (n - 1); P = []
        for t in np.linspace(0, 1, 26):
            x = x0 + (x1 - x0) * t; Q = V(x, y + .30 * (t - .5) + .05 * np.sin(i * 3 + t * 7), 0) + np.outer(np.linspace(3, -1, 260), V(0, 0, 1)); v = f(Q.astype(np.float32)); k = (v < 0).argmax()
            if v[k] < 0 and gone(Q[k][None].astype(np.float32))[0] < -.05: P.append(Q[k] + V(0, 0, -.018))
        if len(P) > 3 and i % 5 != 3: m.tube("line", P, .022 * np.sin(np.pi * np.linspace(.08, .95, len(P))) + .003, 4)
def arm(a, names, up, A, R, hand, rng, edge=.35, sheets=16, lines=9, h=.045):
    """An arm through the points A that turns into paper a little below its elbow. `hand`: direction, up, size, curl, thinness, how far beyond the wrist."""
    A = [V(*c) for c in A]; w = a.limb(names[:2], up, [at(c) for c in A]); f = lambda p: rope(p, [at(c) for c in A], list(R), .10, 9); E = A[1]; D = unit(*(A[2] - E)); ln = L(A[2] - E)
    e = lambda p: (p - E) @ D - edge + .16 * np.sin(p[..., 0] * 7 + p[..., 1] * 3) + .10 * np.sin(p[..., 2] * 11)
    a.shape("grey", lambda p: np.maximum(f(p), e(p)), *around(A, .9), h, w, .4); a.shape("paper", lambda p: np.maximum(f(p) + .01, -e(p)), *around(A, .9), h, w, .4)
    d, u, k, curl, thin, beyond = hand; g, bx = hand_of(A[2] + unit(*d) * beyond, d, u, k, curl, thin); a.bone(names[2], names[1], at(A[2])); a.shape("paper", g, *bx, .024 * k, names[2], .4); m = a.faces(names[1])
    for i in range(lines):
        n = V(np.sin(i * .7), .2, np.cos(i * .7)); n = unit(*(n - D * (n @ D))); P = []
        for t in np.linspace(.32 + .05 * (i % 3), .97 - .06 * (i % 4), 12): c = E + (A[2] - E) * t; Q = c + np.outer(np.linspace(.9, .05, 90), n + .25 * np.cross(D, n) * np.sin(t * 6 + i)); j = (f(Q.astype(np.float32)) < 0).argmax(); P.append(Q[j] + n * .008)
        m.tube("line", P, np.concatenate([np.linspace(.004, .020, 6), np.linspace(.020, .004, 6)]) * R[1] / .4, 4)
    for i in range(sheets):
        t = .30 + .68 * i / max(1, sheets - 1); p = E + (A[2] - E) * t; n = unit(*(rng.normal(size=3) * V(1, .5, 1))); n = unit(*(n - D * (n @ D))); r = np.interp(t, [0, 1], R[1:]) * 1.12; b = unit(*(n * .8 + D * rng.uniform(-.9, .2) + rng.normal(0, .25, 3))); blade(m, "paper", p + n * (r - .05), b, np.cross(b, D) + n * .1, rng.uniform(.30, .62) * ln / 3.3, rng.uniform(.10, .19) * ln / 3.3, rng.uniform(-.25, .3), 4, blunt=.35)
def leg(a, names, up, G, R, look, h=.045):
    """A thin leg through the points G with a plain foot that looks along `look`."""
    w = a.limb(names[:2], up, G); a.shape("grey", lambda p: rope(p, G, list(R), .10, 8), *around(G, .9), h, w, .4); g = V(*G[2]); a.bone(names[2], names[1], G[2]); F = frame(look); k = R[2] / .30
    a.shape("grey", lambda p: (lambda r: smax(smin(ell(r, (0, -.14, .50), (.44, .28, .84)), cap(r, (0, .12, 0), (0, -.10, .42), .33, .28), .2), -.34 - r[..., 1], .05) * k)((p - g) @ F / k), g - 1.6 * k, g + 1.6 * k, .040, names[2], .4)
def loose(a, n, rng, lo, hi, y0, y1, deep=.7, k=1.):
    """Sheets that have come off and hang in the air round it."""
    for i in range(n):
        t = rng.uniform(0, 2 * np.pi); r = rng.uniform(lo, hi); c = V(r * np.sin(t), rng.uniform(y0, y1), r * np.cos(t) * deep); b = f"sheet{i}"; a.bone(b, "root", at(c)); m = a.faces(b); M = frame(rng.normal(size=3)); h, w = rng.uniform(.12, .24, 2) * k; g = lambda u, v: c + M @ V(u * w, v * h * 1.3, .10 * u * u + .05 * v)
        for u in range(3):
            for s in (1, -1): m.face("paper", *[g(x, y) + M[:, 2] * .004 * s for x, y in ((-1 + u * 2 / 3, -1), (-1 + (u + 1) * 2 / 3, -1), (-1 + (u + 1) * 2 / 3, 1), (-1 + u * 2 / 3, 1))], out=M[:, 2] * s)
def torn(p, c, r, f=5.): """Distance to a blob with a hatched, torn edge."""; return ell(p, c, r) + .08 * np.sin((p[..., 0] + p[..., 1] * .7) * f * 2.2) + .05 * np.sin(p[..., 1] * f * 1.7 - p[..., 0] * f)

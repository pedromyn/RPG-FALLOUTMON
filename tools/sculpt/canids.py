"""Heads and tails of foxes and coyotes, for the designs of the aspect of Splendour (Hod: knowledge, communication, illusion)."""
from aspect import *

def axes(yaw=0., pitch=0., roll=0.):
    """The three directions of a head, as columns: its left, its top and where it looks. Pitch above 0 looks down."""
    cy, sy, cp, sp, cr, sr = np.cos(yaw), np.sin(yaw), np.cos(pitch), np.sin(pitch), np.cos(roll), np.sin(roll)
    Y = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]); X = np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]]); Z = np.array([[cr, -sr, 0], [sr, cr, 0], [0, 0, 1]]); return (Y @ X @ Z).astype(np.float32)

class Head:
    """A head at c, k units for each unit it is written in. Its shapes are written with the middle of the skull at 0, looking along +z."""
    def __init__(s, a, name, up, c, k, R, long=1., ear=.85, wide=1., wool=1., gape=.0, h=.030, parts=None):
        s.a, s.name, s.c, s.k, s.R, s.long, s.ear, s.wide, s.wool, s.h = a, name, V(*c), k, R, long, ear, wide, wool, h; s.parts = parts or {}
        a.bone(name, up, c); a.bone(name + "_jaw", name, s.out((0, -.24, .10))); [a.bone(name + e, name, s.out((m * .30, .28, -.05))) for e, m in (("_earl", 1), ("_earr", -1))]
        s.jawtip = V(0, -.27, .90 * long)
    def out(s, q): return at(s.c + s.R @ V(*q) * s.k)
    def into(s, p): return (p - s.c) @ s.R / s.k
    def put(s, part, f, lo, hi, bone=None, h=1., keep=.35):
        q = np.array([s.out((x, y, z)) for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]); s.a.shape(s.parts.get(part, part), lambda p: f(s.into(p)) * s.k, at(q.min(0) - .02), at(q.max(0) + .02), s.h * s.k * h, bone or s.name, keep)
    def bare(s, q):
        r = sx(q); l = s.long; d = ell(q, (0, 0, 0), (.48 * s.wide, .42, .50)); d = smin(d, cap(q, (0, -.05, .30), (0, -.135, 1.05 * l), .27, .115), .16); d = smin(d, ell(r, (.30 * s.wide, -.14, .08), (.28, .27, .32)), .12)
        return smin(d, cap(r, (.13, .20, .40), (.36, .29, .20), .07, .05), .08)
    def skull(s, q):
        r = sx(q); ruff = ss(.30, -.05, q[..., 2]) * ss(.12, .34, r[..., 0] - .15 * q[..., 1]); d = s.bare(q) - fur(turn_(q[..., [0, 2, 1]], 0, 0, .55), q[..., 2] * -1, .20, .30, .10 * s.wool) * ruff
        return smax(d, -(q[..., 1] + .215 + .05 * np.sin(np.clip(q[..., 2], 0, 9) * 3.0 / s.long)) + -9 * ((q[..., 2] < .22) | (r[..., 0] > .27)), .03)
    def make(s, eye=("eye", "pupil"), slant=.45, shut=False, teeth=True):
        l = s.long; B = ((-1, -.9, -.75), (1, .75, 1.3 * l)); r = sx
        s.put("fur", s.skull, *B)
        cream = lambda q: np.minimum(q[..., 1] + .06 + .10 * np.sin(q[..., 2] * 3) - .35 * np.clip(r(q)[..., 0] - .20, 0, 1) + .02 * np.sin(q[..., 2] * 40), 9)
        s.put("cream", paint(s.skull, lambda q: np.maximum(cream(q), .05 - q[..., 2]), .016), *B)
        def u(q): x, y = r(q)[..., 0] - .265 * s.wide, q[..., 1] - .085; c_, s_ = np.cos(slant), np.sin(slant); return x * c_ + y * s_, y * c_ - x * s_
        def almond(q, g=0.): a_, b_ = u(q); return np.maximum((np.abs(b_ + .010) - (.085 + g) * np.clip(1 - (np.abs(a_) / (.185 + g * 1.6)) ** 1.6, -1, 1)), .12 - q[..., 2])
        if shut: s.put("dark", paint(s.skull, lambda q: (lambda a_, b_: most(np.abs(b_ - .06 + 2.6 * a_ * a_) - .020, np.abs(a_) - .17, .1 - q[..., 2]))(*u(q)), .030), (-.7, -.3, 0), (.7, .5, .8), h=.55)
        else:
            s.put("dark", paint(s.skull, lambda q: almond(q, .035), .022), (-.7, -.3, 0), (.7, .5, .8), h=.6); s.put(eye[0], paint(s.skull, almond, .034), (-.7, -.3, 0), (.7, .5, .8), h=.5)
            s.put(eye[1], paint(s.skull, lambda q: np.maximum(np.hypot((u(q)[0] + .01) / .028, u(q)[1] / .075) * .028 - .028, .12 - q[..., 2]), .044), (-.7, -.3, 0), (.7, .5, .8), h=.4)
        s.put("dark", lambda q: ell(q, (0, -.075, 1.08 * l + .04), (.095, .075, .085)), (-.2, -.25, l * .85), (.2, .1, l * 1.3 + .1), h=.6)
        jaw = lambda q: smax(smin(cap(q, (0, -.32, .12), s.jawtip, .19, .080), ell(q, (0, -.32, .0), (.30, .16, .22)), .1), q[..., 1] + .235, .02)
        s.put("cream", jaw, (-.45, -.65, -.3), (.45, -.15, l * 1.15), s.name + "_jaw"); s.put("mouth", lambda q: np.maximum(ell(q, (0, -.17, .42 * l), (.15, .065, .55 * l)), -9 + 0 * q[..., 0]), (-.4, -.35, -.3), (.4, 0, l * 1.1), s.name + "_jaw", .8)
        if teeth:
            up = [(.095 - .010 * i + .045 * (i > 0) * i * .6, .92 * l - .13 * i, .15 if i == 1 else .075) for i in range(5)]
            s.put("teeth", lambda q: least(*[cap(r(q), (x, -.20, z), (x, -.215 - h_, z + .01), .030, .004) for x, z, h_ in up]), (-.4, -.45, .1), (.4, -.1, l * 1.1), h=.45); s.put("teeth", lambda q: least(*[cap(r(q), (x * .85, -.25, z - .06), (x * .85, -.235 + h_ * .8, z - .06), .026, .004) for x, z, h_ in up]), (-.4, -.4, .05), (.4, 0, l * 1.1), s.name + "_jaw", .45)
        H = s.ear
        def ear(q, g=0., m=1):
            x, y, z = q[..., 0] * m - .27 * s.wide, q[..., 1] - .24, q[..., 2] + .04; x, y = x * np.cos(.30) - y * np.sin(.30), x * np.sin(.30) + y * np.cos(.30); w = (.25 - g) * np.clip(1 - (y + g) / H, 0, 1) ** .72
            return smax(smax(np.abs(x) - w, np.abs(z + 1.3 * x * x - (.022 if g else 0)) - .042, .02), np.abs(y - H / 2 + g) - H / 2, .02) * .85
        for e, m in (("_earl", 1), ("_earr", -1)):
            lo, hi = (sorted((m * -.05, m * 1.0))[0], .1, -.45), (sorted((m * -.05, m * 1.0))[1], .35 + H * 1.05, .25)
            tip = lambda q: q[..., 1] - .24 - H * .52 - .03 * np.sin(q[..., 0] * 40)
            s.put("fur", lambda q, m=m: np.maximum(ear(q, 0, m), tip(q)), lo, hi, s.name + e, .75); s.put("dark", lambda q, m=m: np.maximum(ear(q, 0, m), -tip(q)), lo, hi, s.name + e, .75); s.put("inner", lambda q, m=m: ear(q, .055, m), lo, hi, s.name + e, .75)
        return s
    def tuft(s, m, part, pts, r):      # flat locks, in the head's own units
        crystal(m, part, [s.out(p) for p in pts], [x * s.k for x in r], 4)

def brush(a, pts, r, names=None, up="body", part="fur", tip="cream", h=.045, deep=.16, cut=.72):
    """A bushy tail along a line of points, r its thickness at each. The end has another colour."""
    pts = [at(p) for p in pts]; P = [V(*p) for p in smooth(pts, 5)]; n = len(P); R = np.interp(np.linspace(0, len(r) - 1, n), range(len(r)), r); w = a.limb(names, up, pts[:len(names)] + [pts[-1]]) if names else up
    def along(p):
        d, u = np.full(p.shape[:-1], 1e9, np.float32), np.zeros(p.shape[:-1], np.float32)
        for i, (x, y) in enumerate(zip(P, P[1:])): t = np.clip(((p - x) @ (y - x)) / ((y - x) @ (y - x)), 0, 1); e = L(p - x - t[..., None] * (y - x)) - (R[i] + (R[i + 1] - R[i]) * t); m_ = e < d; d = np.where(m_, e, d); u = np.where(m_, i + t, u)
        return d, u / (n - 1)
    ln = sum(np.linalg.norm(y - x) for x, y in zip(P, P[1:])); q0 = V(0, 0, 1)
    def side(p, u): i = np.clip((u * (n - 1)).astype(int), 0, n - 2); A_ = np.array(P); c = A_[i] + (A_[i + 1] - A_[i]) * (u * (n - 1) - i)[..., None]; d = p - c; return np.arctan2(d[..., 0], d[..., 2] + .7 * d[..., 1]) * np.interp(u, np.linspace(0, 1, n), R)
    def f(p): d, u = along(p); near = d < deep * 2.5; k = np.zeros_like(d); k[near] = fur(side(p[near], u[near]), -u[near] * ln, max(R) * .62, max(R) * 1.1, deep); return d - k
    bound = around(P, max(R) + deep * 1.3); edge = lambda p: (lambda d, u: (cut - u) * ln + .12 * np.sin(p[..., 0] * 9 / max(R) * .5 + p[..., 1] * 7 / max(R) * .5))(*along(p))
    a.shape(part, (lambda p: np.maximum(f(p), -edge(p))) if tip else f, *bound, h, w, .35)
    if tip: a.shape(tip, lambda p: np.maximum(f(p), edge(p)), *bound, h, w, .35)
    return w

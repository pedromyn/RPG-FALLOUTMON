"""Long dragons of the classic kind, for the designs of the aspect of Understanding (Binah): one line that has a shape and a limit.

    d = Dragon("trovoada", WAY, R=.5, head=(0, 7, 2), pitch=.2, k=1.5); d.body(); d.crest(...); d.legs(...); d.head(); d.mane(...); d.done()

WAY runs from the tail to the neck; the ground is at 0, a unit is eight metres, and the dragon looks along +z.
"""
from canids import axes
from aspect import *

class Dragon:
    def __init__(s, name, way, R=.5, head=(0, 7, 2), pitch=.15, yaw=0., k=1.45, nb=26, thick=(.10, .45, .85, 1, .92, .74), fine=24, seed=3):
        s.a = a = Aspect(name); a.bone("root", None, (0, 0, 0)); s.rng = np.random.default_rng(seed); s.R, s.k, s.HC, s.Q = R, k, V(*head), axes(yaw, pitch); s.thick = thick
        s.LINE = np.array(smooth([at(c) for c in way], fine) if fine > 1 else [at(c) for c in way], np.float32); s.cum = np.concatenate([[0], np.cumsum(L(s.LINE[1:] - s.LINE[:-1]))]); s.LEN = s.cum[-1]
        s.SS = np.linspace(0, s.LEN, 500); fr = []; up = V(0, 1, 0)
        for x in s.SS: t = s.tan(x); up = up - t * (up @ t); up = unit(*(up + .10 * (V(0, 1, 0) - t * t[1]))); fr.append(up)
        s.fr = np.array(fr); s.names = [f"spine{i}" for i in range(nb)]; s.nb = nb; s.flow = a.limb(s.names, "root", [at(s.pos(s.LEN * (1 - i / nb))) for i in range(nb + 1)]); a.bone("head", "spine0", at(s.pos(s.LEN))); a.bone("jaw", "head", s.H((0, -.25, .1)))
    def pos(s, x): return V(*[np.interp(x, s.cum, s.LINE[:, i]) for i in range(3)])
    def tan(s, x): return unit(*(s.pos(min(x + .2, s.LEN)) - s.pos(max(x - .2, 0))))
    def frame(s, x): t = s.tan(x); u = V(*[np.interp(x, s.SS, s.fr[:, i]) for i in range(3)]); u = unit(*(u - t * (u @ t))); return s.pos(x), t, u, np.cross(u, t)      # point, forward, back, left
    def rad(s, x): return s.R * np.interp(x / s.LEN, [0, .10, .30, .62, .86, 1], s.thick)
    def on(s, x, ang, out=0.): p, t, u, l = s.frame(x); return p + (u * np.cos(ang) + l * np.sin(ang)) * (s.rad(x) + out)
    def H(s, c): return at(s.HC + s.Q @ V(*c) * s.k)
    def W(s, c): return s.Q @ V(*c)
    def body(s, parts=("scale", "scale_b"), belly=("belly", "belly_b"), K=8, step=.34, wide=2.0, every=None):
        """Rows of scales, each over the next, and plates below."""
        m = s.a.faces(s.flow); x = .3; row = 0; LEN = s.LEN
        while x < LEN - .05:
            st = step * (.45 + .75 * s.rad(x) / s.R)
            for j in range(-K, K + 1):
                ang = (j + .5 * (row % 2)) * wide / K
                if abs(ang) > wide + .02: continue
                w = wide / K * .60; f = .075 * s.rad(x); root, tip, mid = min(x + st * .95, LEN), max(x - st * .62, 0), x + st * .10
                q = [s.on(root, ang - w * .8), s.on(root, ang + w * .8), s.on(mid, ang + w, f * .8), s.on(tip, ang, f * 1.7), s.on(mid, ang - w, f * .8)]; m.face(parts[int(abs(ang) > wide * .72 or bool(every and row % every == 0))], *q, out=np.mean(q, 0) - s.pos(x))
            a0 = wide - .10; T = np.linspace(a0, 2 * np.pi - a0, 7); nx = min(x + st * 1.5, LEN)
            for y, z in zip(T, T[1:]): q = [s.on(nx, y, -.01), s.on(nx, z, -.01), s.on(x, z, .05), s.on(x, y, .05)]; m.face(belly[row % 2], *q, out=np.mean(q, 0) - s.pos(x))
            x += st; row += 1
        X = np.linspace(.1, LEN, 160); m.tube("under", [s.pos(x) for x in X], [s.rad(x) * .965 for x in X], 12)
    def lock(s, m, part, p, d, l, r, rise=.35, curl=.25, sag=0.):
        """A lock of hair, or a tongue of fire: thick near its root, bent, and sharp at the end."""
        p, d = V(*p), unit(*d); c = unit(*np.cross(d, V(.2, 1, .1))); f = s.rng.uniform(0, 6); P = [p + d * l * t + V(0, 1, 0) * l * (rise * t * t - sag * t * t) + c * l * curl * np.sin(f + t * 4.2) * t * .5 for t in np.linspace(0, 1, 9)]; m.tube(part, P, list(r * np.array([.62, .92, 1, .96, .84, .66, .44, .22, .0])), 6)
    def crest(s, parts=("mane", "mane_b"), h=.9, r=.13, gap=.26, a=.6, b=None, side=.4, lie=1.0):
        m = s.a.faces(s.flow); x = a; i = 0
        while x < (b or s.LEN - .2):
            p, t, u, l = s.frame(x); z = .35 + .65 * s.rad(x) / s.R; s.lock(m, parts[i % len(parts)], p + u * s.rad(x) * .85, u - t * lie + l * side * [0, .8, -.8][i % 3], h * z * (1 + .22 * np.sin(i * 1.7)), r * z, .18, .3); x += gap * z; i += 1
    def tail(s, parts=("mane", "mane_b"), n=9, l_=2.4, r=.15):
        p, t, u, l = s.frame(.25); m = s.a.faces(s.flow)
        for i in range(n): z = (i - (n - 1) / 2) / ((n - 1) / 2); g = i * 2.4; s.lock(m, parts[i % len(parts)], p, -t + u * z * .55 + l * .25 * np.sin(g), l_ * (1 - .35 * abs(z)), r, .2, .35)
    def leg(s, nm, frac, sd, d0, d1, foot=(0, 1, 0), look=(0, 0, 1), fire=("mane", "mane_b"), k=1.):
        x = s.LEN * frac; p, t, u, l = s.frame(x); A_ = p + l * sd * s.rad(x) * .72 - u * .12; B_ = A_ + V(*d0) * k; C_ = B_ + V(*d1) * k; up_ = s.names[int(np.clip((1 - frac) * s.nb, 0, s.nb - 1))]; w = s.a.limb([nm + "0", nm + "1", nm + "2"], up_, [at(A_), at(B_), at(C_), at(C_ + V(*look) * .5)]); f = unit(*look); o = V(*foot); r_ = unit(*np.cross(o, f)); o = np.cross(f, r_)
        s.a.shape("skin", lambda q: smin(cap(q, at(A_), at(B_), .36 * k, .21 * k), cap(q, at(B_), at(C_), .22 * k, .13 * k), .12), *around([A_, B_, C_], .5), .030, w, .35)
        toes = [(f * np.cos(g) + r_ * np.sin(g)) for g in (-.6, 0., .6)] + [-f * .75]
        s.a.shape("skin", lambda q: smin(ell(q, at(C_ + f * .08), (.21 * k, .16 * k, .21 * k)), least(*[rope(q, [at(C_ + e * .08), at(C_ + e * .36 * k + o * .12), at(C_ + e * .62 * k)], [.11 * k, .095 * k, .07 * k], .03, 5) for e in toes]), .06), *around([C_], 1.0), .024, w, .4); m = s.a.faces(w)
        for e in toes: b = C_ + e * .58 * k; crystal(m, ("claw",), [b, b + e * .24 * k + o * .04, b + e * .44 * k - o * .24 * k], [.075 * k, .06 * k, 0], 6)
        e = unit(*(B_ - (A_ + C_) / 2)); s.C = C_
        for i in range(6): s.lock(m, fire[i % len(fire)], B_ + (C_ - B_) * .06 * i, e - (C_ - B_) * .10 * i - V(0, .1 * i, 0), (1.05 - .10 * i) * k, .10 * k, .25, .3)
        return C_
    def head(s, eye="eye", horn=("horn", "horn_b"), teeth="claw", skin="skin", under="belly", whisk="whisk", horns="stag", long=1., wh=1., glowhorn=0):
        k = s.k; a = s.a; q0 = lambda p: (p - s.HC) @ s.Q / k; sz = long; m0 = lambda q: np.stack([q[..., 0], q[..., 1], np.where(q[..., 2] > .4, .4 + (q[..., 2] - .4) / sz, q[..., 2])], -1); z_ = lambda z: z if z <= .4 else .4 + (z - .4) * sz; H = lambda c: s.H((c[0], c[1], z_(c[2]))); VH = lambda c: V(*H(c))
        def put(part, f, lo, hi, h, bone="head"):
            q = np.array([H((x, y, z)) for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]); a.shape(part, lambda p: f(m0(q0(p))) * k * .9, at(q.min(0) - .02), at(q.max(0) + .02), h * k, bone, .4)
        def face_(q):
            r = sx(q); z = q[..., 2]; d = ell(q, (0, .06, -.05), (.48, .43, .56)); d = smin(d, cap(q, (0, .04, .30), (0, .0, 1.35), .34, .225), .16); d = smin(d, ell(q, (0, .05, 1.42), (.29, .185, .21)), .08)
            d = smin(d, ell(r, (.19, .18, 1.46), (.115, .11, .15)), .06); d = smin(d, cap(r, (.11, .27, .84), (.45, .46, .10), .055, .120), .11); d = smin(d, ell(r, (.42, -.06, .10), (.16, .24, .34)), .12)
            d = smax(d, -ell(r, (.225, .17, 1.60), (.055, .050, .12)), .02); return smax(d, np.where(z > .10, -.115 - q[..., 1] - .045 * np.sin((z - .1) * 3.6), -9), .03)
        A_, B_ = (-.85, -.55, -.75), (.85, .80, 1.85); put(skin, face_, A_, B_, .022); put(under, paint(face_, lambda q: np.maximum(q[..., 1] + .03 - .03 * np.sin(q[..., 2] * 5), .40 - q[..., 2]), .018), A_, B_, .022)
        def eye_(q, g=0.): x, y = q[..., 2] - .52, q[..., 1] - .245; c_, s_ = np.cos(-.40), np.sin(-.40); u, v = x * c_ - y * s_, x * s_ + y * c_; return np.maximum((np.hypot(u / (.165 + g), v / (.088 + g)) - 1) * .08, v - .038 - g * .6)
        side = lambda f: lambda q: np.maximum(f(q), .10 - np.abs(q[..., 0])); put("void", side(paint(face_, lambda p: eye_(p, .034), .028)), (-.7, 0, .1), (.7, .6, .95), .013); put(eye, side(paint(face_, eye_, .046)), (-.7, 0, .1), (.7, .6, .95), .012); put("pupil", side(paint(face_, lambda p: np.hypot((p[..., 2] - .56) / .026, (p[..., 1] - .215) / .062) * .03 - .03, .060)), (-.7, 0, .2), (.7, .5, .95), .010)
        jaw = lambda q: smax(smin(smin(cap(q, (0, -.30, .10), (0, -.35, 1.18), .31, .175), ell(q, (0, -.33, 1.20), (.205, .12, .16)), .08), cap(sx(q), (.36, -.18, .0), (.20, -.33, .8), .12, .08), .06), q[..., 1] + .235, .03)
        put(skin, jaw, (-.65, -.85, -.35), (.65, -.15, 1.55), .023, "jaw"); put(under, paint(jaw, lambda q: q[..., 1] + .42, .016), (-.65, -.85, -.35), (.65, -.3, 1.55), .023, "jaw")
        put("tongue", lambda q: least(rope(q, [(0, -.24, .2), (0, -.19, .8), (0, -.13, 1.25), (0, -.20, 1.58)], [.15, .13, .10, .02], .02, 6)), (-.3, -.45, 0), (.3, .1, 1.8), .020, "jaw"); put("mouth", lambda q: ell(q, (0, -.20, .55), (.26, .06, .62)), (-.4, -.3, -.2), (.4, -.1, 1.3), .022, "jaw")
        hm, jm = a.faces("head"), a.faces("jaw")
        for sd in (-1, 1):
            for i in range(8): z = 1.50 - .135 * i; x = .15 + .13 * min(i, 4) / 4; l_ = (.30 if i == 1 else .13 + .03 * (i % 2)); b = VH((sd * x, -.12, z)); crystal(hm, (teeth,), [b, b - s.W((0, l_ * .5, -.02)) * k, b - s.W((0, l_, -.01)) * k], [.050 * k, .038 * k, 0], 6); b = VH((sd * (x - .03), -.27, z - .07)); l_ = .28 if i == 0 else .11; crystal(jm, (teeth,), [b, b + s.W((0, l_, .02)) * k], [.044 * k, 0], 6)
            if horns == "stag":
                B = [H((sd * x, y, z)) for x, y, z in ((.24, .38, -.02), (.34, .85, -.36), (.60, 1.22, -.74), (.70, 1.70, -1.06), (.98, 2.05, -1.46))]; C = smooth(B, 5); r = np.interp(np.linspace(0, 4, len(C)), range(5), [.115, .105, .09, .07, .0]) * k; n = len(C); g = max(1, round(n * (1 - glowhorn))); hm.tube(horn[0], C[:g + 1] if glowhorn else C, list(r[:g + 1] if glowhorn else r), 8)
                if glowhorn: hm.tube(horn[1], C[g:], list(r[g:]), 8)
                for i, d, l_ in ((1, (sd * .35, .75, .55), .50), (2, (sd * .9, .45, .15), .62), (3, (-sd * .35, .9, .2), .50)): c = V(*B[i]); d = s.W(unit(*d)) * l_ * k; e = smooth([at(c), at(c + d * .5 + V(0, .03, 0)), at(c + d + V(0, .16, 0))], 4); hm.tube(horn[1] if glowhorn else horn[0], e, list(np.linspace(.070 * k, 0, len(e))), 7)
            elif horns == "swept": C = smooth([H((sd * x, y, z)) for x, y, z in ((.26, .40, -.05), (.48, .78, -.60), (.66, .92, -1.35), (.74, 1.35, -2.10))], 7); hm.tube(horn[0], C, list(np.linspace(.15 * k, 0, len(C)) ** .8), 9)
            w = [H((sd * x, y, z)) for x, y, z in ((.24, .02, 1.44), (.80 * wh, -.42, 1.72), (1.45 * wh, -.50, 1.35), (2.0 * wh, .25, .70), (2.9 * wh, .35, -.2))]; W_ = a.limb([f"whisk{i}_{'l' if sd > 0 else 'r'}" for i in range(4)], "head", w); wm = a.faces(W_); Z = smooth(w, 9); wm.tube(whisk, Z, list(np.linspace(.036 * k, .004, len(Z))), 6)
            c = VH((sd * .44, .30, -.14)); d = s.W((sd * .9, .30, -.55)); crystal(hm, (skin,), [c, c + d * .30 * k, c + d * .72 * k + V(0, .1, 0)], [.07 * k, .13 * k, 0], 6)
    def mane(s, parts=("mane", "mane_b"), n=60, l_=1.5, r=.15, rise=.2, sag=0., beard=9, brows=True, back=.75, rows=4, curl=.25):
        """A wreath of locks round the back of the head and over the first of the neck."""
        k = s.k; hm, jm = s.a.faces("head"), s.a.faces("jaw")
        for i in range(n):
            j = i % rows; g = (i // rows + j / rows) / (n / rows) * 2 * np.pi; d = V(np.sin(g), np.cos(g), 0); b = s.H((d[0] * (.42 - .03 * j), .04 + d[1] * .38, -.10 - .17 * j)); e = s.W((d[0] * .75, d[1] * .62 + .10, -back - .10 * j)); s.lock(hm, parts[(i + j) % len(parts)], b, e, l_ * k * (.85 + .22 * np.sin(i * 2.7) + .10 * j), r * k, rise, curl, sag)
        for i in range(beard): x = (i - (beard - 1) / 2) / ((beard - 1) / 2); s.lock(jm, parts[i % len(parts)], s.H((x * .22, -.44, 1.10 - .45 * abs(x))), s.W((x * .25, -1, -.12)), (.85 - .30 * abs(x)) * k, .075 * k, 0, curl)
        if brows:
            for sd in (-1, 1):
                for i in range(3): s.lock(hm, parts[i % len(parts)], s.H((sd * (.38 + .03 * i), .42 + .03 * i, .38 - .20 * i)), s.W((sd * .55, .55, -.55)), .62 * k, .065 * k, .3, curl)
    def bolt(s, m, part, p, q, n, amp, r, r1=None):
        p, q = V(*p), V(*q); d = unit(*(q - p)); x = unit(*np.cross(d, V(.3, .9, .2))); y = np.cross(d, x); u = s.rng.uniform; P = [p + (q - p) * i / n + (x * u(.5, 1) * (-1) ** i + y * u(-.7, .7)) * amp * (0 < i < n) for i in range(n + 1)]; m.tube(part, P, list(np.linspace(r, r1 if r1 is not None else r, n + 1)), 4); return P
    def current(s, n=34, r=.04):
        """What leaps over it when it opens."""
        m = s.a.faces(s.flow)
        for x in np.linspace(1.5, s.LEN - 1, n): g = s.rng.uniform(-1.9, 1.9); p = s.on(x, g, .05); s.bolt(m, "leap", p, s.on(min(x + s.rng.uniform(1.0, 2.2), s.LEN), g + s.rng.uniform(-1, 1), .7), 6, .22, r, .008)
    def pearl(s, up, c, r=.42, arcs=14):
        c = V(*c); s.a.bone("pearl", up, c); m = s.a.faces("pearl"); orb(m, "pearl", c, r, 20)
        for i in range(arcs): y = 1 - 2 * (i + .5) / arcs; g = i * 2.39996; e = np.sqrt(1 - y * y); s.bolt(m, "arc", c, c + V(e * np.sin(g), y, e * np.cos(g)) * r * 2.3, 5, r * .22, r * .07, .006)
    def done(s, up=(0, 1.2, -1.2), r=2.6): c = s.H(up); s.a.bone("halo", "head", c); halo(s.a.faces("halo"), c, r, 3); s.a.write()

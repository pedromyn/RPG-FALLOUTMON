"""Sculpts six creatures of the Act 3 and 4 cities into godot/showcase/<name>.glb. The first four take up two ideas again, a gorilla with a smaller one in its
chest and a snake of flats, which the owner did not like (last in da066e1). Somebody inside somebody: Ursotao (a bear roofed with slate, with a bear in its mouth and another in that one's) and Tatoca (an
armadillo of hoods that slide into each other). Down is somewhere else: Escorpredio (a scorpion whose tail is a string of small worlds, houses
all round) and Polvielas (an octopus with stairs on its arms and lit portholes for suckers). Two for cities that had none: Cacotouro (a
porcelain bull mended with gold, the pieces in the wrong places) and Tubalanca (a hammerhead that weighs things).
Usage: python tools/sculpt/folds.py [name ...]      (needs numpy, scipy, pillow and fast-simplification)
"""
from halls import *
from scipy.spatial import cKDTree

def fan(n, seed=0.):
    """n directions spread evenly over a ball."""
    i = np.arange(n) + .5; y = 1 - 2 * i / n; a = i * 2.39996 + seed; r = np.sqrt(1 - y * y); return np.stack([r * np.cos(a), y, r * np.sin(a)], -1)
def box_mesh(lo, hi, h=0, r=0):
    """A plain box of twelve triangles: there are hundreds of houses."""
    lo, hi = V(*lo), V(*hi); vs, ns, ts = [], [], []
    for a in range(3):
        for s in (-1, 1):
            b, c = (a + 1) % 3, (a + 2) % 3; q = np.zeros((4, 3), np.float32); q[:, a] = hi[a] if s > 0 else lo[a]; q[:, b] = [lo[b], hi[b], hi[b], lo[b]]; q[:, c] = [lo[c], lo[c], hi[c], hi[c]]
            ts += [[len(vs) * 4 + i for i in (t if s > 0 else t[::-1])] for t in ((0, 1, 2), (0, 2, 3))]; vs.append(q); ns.append(np.tile(V(*(s * (np.arange(3) == a))), (4, 1)))
    return np.concatenate(vs).astype(np.float32), np.concatenate(ns).astype(np.float32), np.array(ts, np.int64)
def merge(*ms): return inst_all([(m, V(0, 0, 0), np.eye(3, dtype=np.float32)) for m in ms])
def inst_all(xs):
    parts = [inst(m, [(c, R)]) for m, c, R in xs]; n = np.cumsum([0] + [len(q[0]) for q in parts])
    return np.concatenate([q[0] for q in parts]), np.concatenate([q[1] for q in parts]), np.concatenate([q[2] + k for q, k in zip(parts, n)])
def homes():
    """Three small buildings, one unit wide, that stand on y = 0: wall, roof and lit windows of each."""
    out = []
    for h, kind in ((1.35, 0), (2.3, 1), (1.1, 2)):
        wall = box_mesh((-.5, -.5, -.5), (.5, h, .5), .07, .03)
        if kind == 0: roof = solid(lambda p: np.maximum(np.maximum((np.abs(p[..., 0]) * .75 + p[..., 1] - h - .52) * .8, h - .02 - p[..., 1]), np.abs(p[..., 2]) - .62), (-.8, h - .1, -.7), (.8, h + .7, .7), .06, .35)
        elif kind == 1: roof = merge(box_mesh((-.58, h, -.58), (.58, h + .13, .58), .05), box_mesh((-.30, h, -.25), (.10, h + .42, .20), .06))
        else: roof = solid(lambda p: np.minimum(np.maximum(ell(p, (0, h, 0), (.56, .62, .56)), h - .02 - p[..., 1]), cap(p, (0, h + .5, 0), (0, h + .95, 0), .06, .02)), (-.7, h - .1, -.7), (.7, h + 1.05, .7), .055, .4)
        pane = box_mesh((-.13, -.16, -.03), (.13, .16, .03)); W = []
        for d in ((0, 0, 1), (1, 0, 0), (0, 0, -1), (-1, 0, 0)):
            F = frame(d)
            for y in np.arange(.35, h - .15, .50):
                for x in (-.22, .22): W.append((F @ V(x, y, .505), F))
        out.append((wall, roof, inst(pane, W)))
    return out
def settle(P, name, places, bone, H=None):
    """Puts buildings on places (point, matrix, which building) as the parts <name>_wall, _roof and _pane."""
    H = H or homes()
    for i, k in enumerate(("wall", "roof", "pane")): P[f"{name}_{k}"] = (inst_all([(H[n][i], c, M.astype(np.float32)) for c, M, n in places]), 0, 0, 0, bone)

# ---- Ursotao: something in the attic opens its mouth, and something in that mouth does too
def ursotao():
    R = np.random.RandomState(3); FL = [(.340, 1.150, .340), (.470, .640, .420), (.450, .140, .500)]; BL = [(.320, 1.020, -.780), (.450, .580, -.600), (.420, .130, -.740)]
    trunk = lambda p: smin(smin(ell(p, (0, 1.260, .180), (.560, .600, .520)), ell(p, (0, 1.120, -.560), (.520, .520, .620)), .16), cap(p, (0, 1.380, .420), (0, 1.420, .800), .470, .400), .14)
    leg = lambda p: np.minimum(smin(chain(sx(p), FL, [.270, .200, .175], .05), ell(sx(p), (.460, .110, .600), (.200, .115, .230)), .05), smin(chain(sx(p), BL, [.290, .190, .160], .05), ell(sx(p), (.430, .100, -.620), (.185, .105, .220)), .05))
    HC = V(0, 1.400, 1.000)
    # one head, three times
    hole = lambda q: ell(q, (0, -.050, .420), (.290, .330, .560))
    skull = lambda q: smin(smin(smin(ell(q, (0, .020, .0), (.430, .410, .400)), cap(q, (0, .290, .160), (0, .400, .560), .190, .125), .10), rope(sx(q), [(.330, -.120, .100), (.270, -.390, .280), (.0, -.440, .560)], [.130, .120, .105], .05, 6), .09), ell(sx(q), (.330, .350, -.060), (.150, .165, .080)), .05)
    face = lambda q: smax(smax(skull(q), -hole(q), .03), -ell(sx(q), (.330, .370, .010), (.095, .110, .060)), .02)
    gum = lambda q: np.maximum(np.maximum(np.abs(hole(q)) - .020, skull(q) - .004), .0 - q[..., 2]); throat = lambda q: np.maximum(np.abs(hole(q) + .004) - .016, skull(q) + .016)
    eye = lambda q: ell(sx(q), (.165, .375, .290), (.050, .036, .040)); brow = lambda q: cap(sx(q), (.080, .400, .350), (.260, .455, .260), .034, .026); nose = lambda q: ell(q, (0, .440, .660), (.105, .070, .060))
    teeth = []
    for a in np.linspace(-1.25, 1.25, 9):                   # above, then below: the long ones stand at the corners
        for up in (1, -1):
            l = .080 + .110 * (abs(abs(a) - .62) < .2); d = V(np.sin(a), np.cos(a) * up, 0); c = V(np.sin(a) * .245, -.050 + np.cos(a) * up * .285, .0); z = .600 - .300 * (np.abs(np.sin(a)) ** 1.5); c = c + V(0, 0, z)
            teeth.append((c + d * .035, aim(tuple(-d + V(0, 0, .28)), l, l * .70 + .09)))
    tooth = inst(spine(), teeth); put = lambda s, o: lambda f: nest(f, s, o); mv = lambda m, s, o: (m[0] * s + V(*o), m[1], m[2])
    O = [(1.0, HC), (.500, HC + V(0, -.060, .270))]; O.append((.500 * .480, O[1][1] + V(0, -.050, .240) * .5)); names = ("head", "kid_1", "kid_2")
    hide = lambda p: smin(trunk(p), leg(p), .08); mane = [(v - n * .05, aim(tuple(n * .55 + V(0, -.45 if abs(v[0]) > .2 else -.1, -.75)), l, 1.0 * l)) for (v, n), l in zip(zip(*spots(trunk, (0, 1.38, .60), [(np.sin(a), np.cos(a), z) for z in (-.1, .25) for a in np.linspace(-2.6, 2.6, 17)])), R.uniform(.30, .46, 34))]
    tufts = [(v - n * .04, aim(tuple(n * .5 + V(0, -.8, -.4)), l, 1.0 * l)) for o in ((.470, .640, .420), (.450, .560, -.600)) for s in (-1, 1) for (v, n), l in zip(zip(*spots(hide, tuple(V(*o) * V(s, 1, 1)), [(np.sin(a), e, np.cos(a)) for e in (.25, -.35) for a in np.arange(7) * .9])), R.uniform(.22, .32, 14)) if abs(v[0]) > .30]
    # the roof: slates in rows, from the ridge down
    tile = solid(lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .078, np.maximum(-p[..., 1] - .100, np.hypot(p[..., 0], np.minimum(p[..., 1] - .020, 0) * 1.0 + np.maximum(p[..., 1] - .020, 0)) - .10)), np.abs(p[..., 2]) - .011), (-.10, -.13, -.03), (.10, .15, .03), .011, .3); T = ([], [])
    rows = np.linspace(-1.16, .52, 17)
    for i, z in enumerate(rows):
        o = (0, float(np.interp(z, [-1.1, -.5, .2, .6], [1.10, 1.14, 1.32, 1.42])), float(np.clip(z, -.85, .45))); dz = (z - o[2]) * 2.2
        for j, a in enumerate(np.linspace(-1.85, 1.85, 21) + (.09 if i % 2 else 0)):
            v, n = spots(trunk, o, [(np.sin(a), np.cos(a), dz)]); v, n = v[0], n[0]; fall = V(0, -.35, -1.); fall = fall - n * (fall @ n); fall /= np.linalg.norm(fall); nn = norm(*(n - fall * .22 * -1)); y = fall - nn * (fall @ nn); y /= np.linalg.norm(y)
            T[int(R.rand() < .30)].append((v + n * .016, np.stack([np.cross(y, nn), y, nn], 1) * np.float32(R.uniform(.95, 1.10))))
    P = {"hide": (hide, (-.76, -.01, -1.26), (.76, 1.94, 1.10), .0165, None), "mane": (inst(spine(), mane + tufts), 0, 0, 0, None), "tile": (inst(tile, T[0]), 0, 0, 0, "body"), "tile_b": (inst(tile, T[1]), 0, 0, 0, "body")}
    # dormers, a chimney, claws
    D = []
    for s in (-1, 1):
        for z, a, k in ((-.72, .80, .20), (-.20, .78, .24)): v, n = spots(trunk, (0, 1.20, z), [(s * np.sin(a), np.cos(a), 0)]); D.append((v[0] - n[0] * .02 - V(0, .12, 0), frame((s, .0, .0)) * np.float32(k), 0))
    settle(P, "dormer", D, "body"); P["stack"] = (lambda p: (lambda q: np.maximum(np.minimum(block(q, (0, .16, 0), (.095, .30, .095), .01), block(q, (0, .44, 0), (.125, .04, .125), .01)), -block(q, (0, .5, 0), (.065, .2, .065), .004)))(tilt(p, (.10, 1.660, -.480), -.10, -.12)), (-.20, 1.40, -.80), (.40, 2.30, -.20), .012, "body")
    P["coal"] = (lambda p: ell(p, (.155, 2.030, -.525), (.060, .030, .060)), (0, 1.95, -.65), (.30, 2.10, -.40), .012, "body")
    claw = [(V(s * (x + d), .085, z), aim((s * d * 1.2, -.30, 1.), l, .24 + .3 * l)) for s in (-1, 1) for x, z, l in ((.460, .770, .24), (.430, -.450, .17)) for d in (-.135, -.045, .045, .135)]
    P["claw"] = (inst(spine(), claw), 0, 0, 0, lambda v: {f"limb_{i}": ((v[..., 0] > 0) == (i % 2 == 0)) * ((v[..., 2] > .1) == (i < 2)) * 1. for i in range(4)}); P["hide"] = P["hide"][:4] + (corners(.62, 1.02, .52, .94, -.12),); P["mane"] = P["mane"][:4] + (corners(.62, 1.02, .52, .94, -.12),)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, 1.05, -.30)), ("head", 1, (0, 1.40, .62)), *limbs(FL[0], BL[0]), ("kid_1", 2, tuple(map(float, O[1][1]))), ("kid_2", 7, tuple(map(float, O[2][1])))]
    for (s, o), b, h in zip(O, names, (.0145, .0085, .0052)):
        bx = (tuple(V(-.56, -.62, -.44) * s + o), tuple(V(.56, .62, .78) * s + o)); i = names.index(b); g = put(s, o)
        P.update({f"face_{i}": (g(face), *bx, h, b), f"gum_{i}": (g(gum), *bx, h * .8, b), f"throat_{i}": (g(throat), *bx, h * .8, b), f"eye_{i}": (g(eye), *bx, h * .55, b), f"brow_{i}": (g(brow), *bx, h * .7, b), f"nose_{i}": (g(nose), *bx, h * .7, b), f"tooth_{i}": (mv(tooth, s, o), 0, 0, 0, b)})
    s, o = O[2]; P["hearth"] = (lambda p: (lambda q: np.maximum(np.maximum(arch(q[..., 0], q[..., 1] + .27, .125, .40), -.27 - q[..., 1]), np.abs(q[..., 2] - .22) - .08))((p - o) / s) * s, tuple(o - .12), tuple(o + V(.12, .12, .2)), .007, "kid_2")
    make("ursotao", B, P, None, .24, lambda v, k: v * 1.10)

# ---- Tatoca: a hood, and under the hood a hood ---------------------------
def tatoca():
    R = np.random.RandomState(4); BASE = .170                                             # hoods: half width, height, where it begins and where it opens
    HF = [(.640, 1.260, -.520, .120), (.540, 1.080, -.120, .400), (.440, .890, .180, .650), (.345, .710, .440, .880), (.250, .530, .680, 1.080)]; HB = [(.530, 1.050, .160, -.780), (.410, .820, -.540, -1.030), (.290, .600, -.800, -1.250)]
    def hood(w, h, z0, z1, t=.024):
        s = 1. if z1 > z0 else -1.; l = abs(z1 - z0)
        def f(p): u = (p[..., 2] - z0) * s / l; k = .80 + .20 * np.sqrt(np.clip(1 - (1 - np.clip(u, 0, 1)) ** 2, 0, 1)) + .05 * ss(.80, 1., u); d = (np.hypot((np.abs(p[..., 0]) + .30 * w) / (w * (k + .30)), np.maximum(p[..., 1] - BASE, 0) / (h * k)) - 1) * w * .92; return d, u * l, l
        shell_ = lambda p: (lambda d, u, l: smax(np.maximum(np.abs(d) - t, np.maximum(-u, u - l)), BASE - .02 + .03 * np.abs(np.sin(p[..., 2] * 26)) - p[..., 1], .01))(*f(p))
        rim = lambda p: (lambda d, u, l: np.maximum(np.hypot(d, u - l) - .034, BASE - .02 - p[..., 1]))(*f(p)); cloth = lambda p: (lambda d, u, l: np.maximum(np.maximum(np.abs(d - t) - .008, np.abs(((u / .085) % 1) - .5) * .085 - .006), np.maximum(np.maximum(.03 - u, u - l + .05), BASE + .03 - p[..., 1])))(*f(p))
        dark = lambda p: (lambda d, u, l: np.maximum(np.maximum(d + t * .6, np.abs(u - l * .72) - .020), BASE + .01 - p[..., 1]))(*f(p)); return shell_, rim, cloth, dark, f
    P = {}; panes = {}; blind = []; H = [(f"hood_{i}" if i else "body", q) for i, q in enumerate(HF)] + [(f"rear_{i + 1}", q) for i, q in enumerate(HB)]; crest = {}
    for n, (b, q) in enumerate(H):
        w, h, z0, z1 = q; sh, rim, cl, dk, f = hood(*q); lo, hi = (-w * 1.12, BASE - .04, min(z0, z1) - .06), (w * 1.12, BASE + h * 1.12, max(z0, z1) + .06); st = max(.0105, w * .024)
        P[f"hood_{n}"] = (sh, lo, hi, st, b); P[f"rim_{n}"] = (rim, lo, hi, st * .85, b); P[f"dark_{n}"] = (dk, lo, hi, .012, b); s = 1 if z1 > z0 else -1; L0 = abs(z1 - z0); W, X = [], []
        for u in np.arange(L0 * .52, L0 - .05, .125):
            z = z0 + s * u
            for a in np.linspace(-1.22, 1.22, max(6, int(w * 24))):
                if abs(a) < .12: continue
                d = np.array([[np.sin(a) * w, np.cos(a) * h, 0]], np.float32); r = np.linspace(.4, 1.3, 240)[:, None]; pts = d * r + V(0, BASE, z); v = pts[np.argmin(np.abs(f(pts)[0] - .026))]; e = .004; nn = V(*[float(f((v + V(*(e * (np.arange(3) == i))))[None])[0][0] - f((v - V(*(e * (np.arange(3) == i))))[None])[0][0]) for i in range(3)])
                (W if R.rand() < .55 else X).append((v, frame(tuple(nn))))
        k = .7 + .5 * w; P[f"pane_{n}"] = (inst(slab(.022 * k, .034 * k, .008), W), 0, 0, 0, b); P[f"blind_{n}"] = (inst(slab(.022 * k, .034 * k, .008), X), 0, 0, 0, b)
        P[f"crest_{n}"] = (inst(spine(), [(V(0, BASE + h * (1.03 if u > .8 else .985) - .03, z0 + s * L0 * u), aim((0, 1, .35 * -s), l * h, .9 * l * h)) for u, l in ((.55, .13), (.78, .17), (1., .26))]), 0, 0, 0, b)
        # who lives there looks out of the gap: small eyes under each hood, a large one in the last
        if n < 4:
            at = [V(np.sin(a) * w * k, BASE + np.cos(a) * h * k, z1 - .09) for a in (-1.05, -.88, .50, .66, 1.25, 1.38) for k in [next(k for k in np.linspace(1.2, .3, 200) if f(V(np.sin(a) * w * k, BASE + np.cos(a) * h * k, z1 - .09)[None])[0][0] < -.052 * w / .5)]]
            P[f"gaze_{n}"] = (lambda p, at=at: np.minimum.reduce([L(p - c) - .021 for c in at]), lo, (hi[0], hi[1], z1), .0075, b)
    w, h, _, z1 = HF[4]; EC = V(0, BASE + .225, z1 - .100); P["ball"] = (lambda p: L(p - EC) - .150, *near(EC, .17), .010, "eye"); P["iris"] = (lambda p: np.maximum(np.abs(L(p - EC) - .152) - .006, np.hypot(p[..., 0], p[..., 1] - EC[1]) - .085) + 9 * (p[..., 2] < EC[2]), *near(EC, .18), .0055, "eye")
    P["pupil"] = (lambda p: np.maximum(np.abs(L(p - EC) - .157) - .006, np.maximum(arch(p[..., 0], p[..., 1] - EC[1] + .055, .024, .110), EC[1] - .055 - p[..., 1])) + 9 * (p[..., 2] < EC[2]), *near(EC, .19), .0045, "eye")
    # paws that dig, and a tail of smaller and smaller sleeves
    FL = [(.400, .420, .220), (.560, .280, .420), (.560, .100, .520)]; BL = [(.360, .420, -.560), (.500, .260, -.480), (.500, .085, -.500)]; belly = lambda p: ell(p, (0, .360, -.150), (.430, .210, .800))
    P["belly"] = (belly, (-.46, .12, -1.0), (.46, .60, .68), .016, "body"); legs_ = lambda p: np.minimum(smin(chain(sx(p), FL, [.170, .135, .110], .04), ell(sx(p), (.560, .095, .580), (.140, .090, .150)), .04), smin(chain(sx(p), BL, [.160, .120, .095], .04), ell(sx(p), (.500, .075, -.440), (.115, .072, .150)), .04)); four = lambda v: {f"limb_{i}": ((v[..., 0] > 0) == (i % 2 == 0)) * ((v[..., 2] > -.12) == (i < 2)) * 1. for i in range(4)}
    P["leg"] = (legs_, (-.74, -.01, -.76), (.74, .62, .78), .0125, four); P["claw"] = (inst(spine(), [(V(s * (.560 + d), .100, .680), aim((s * d * 1.6, -.24, 1.), l, .30 + .3 * l)) for s in (-1, 1) for d, l in ((-.095, .26), (-.035, .38), (.035, .40), (.095, .28))] + [(V(s * (.500 + d), .065, -.310), aim((s * d, -.2, 1.), .17, .26)) for s in (-1, 1) for d in (-.07, 0, .07)]), 0, 0, 0, four)
    TP = smooth([(0, .420, -1.120), (0, .330, -1.420), (0, .240, -1.720), (0, .290, -2.010), (0, .520, -2.200), (0, .800, -2.200)], 3); TR = np.linspace(.170, .050, len(TP)); cones = lambda p: np.minimum.reduce([cap(p, a, tuple(V(*a) + (V(*b) - V(*a)) * .92), r * .72, r) for a, b, r in zip(TP, TP[1:], TR)]); tw = lambda v: (lambda k: {"tail_1": 1 - k, "tail_2": k})(ss(-1.55, -1.80, v[..., 2]))
    P["tail"] = (cones, (-.20, .04, -2.32), (.20, .94, -.98), .0105, tw); P["tailrim"] = (lambda p: bands(p, [tuple(V(*a) + (V(*b) - V(*a)) * .92) for a, b in zip(TP, TP[1:])], TR[:-1] + .006, .013), (-.21, .04, -2.32), (.21, .94, -.98), .0085, tw); P["lamp"] = (lambda p: L(p - V(0, .900, -2.170)) - .070, *near((0, .90, -2.17), .09), .010, "tail_2")
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .50, -.15))] + [(f"hood_{i}", i, (0, .50, HF[i][2])) for i in range(1, 5)] + [("eye", 5, tuple(map(float, EC))), ("rear_1", 1, (0, .5, -.4)), ("rear_2", 7, (0, .5, -.7)), ("rear_3", 8, (0, .5, -.95))] + [(f"limb_{i}", 1, (s * S[0], S[1], S[2])) for i, (S, s) in enumerate(((FL[0], 1), (FL[0], -1), (BL[0], 1), (BL[0], -1)))] + [("tail_1", 9, TP[0]), ("tail_2", 14, (0, .260, -1.660))]
    make("tatoca", B, P, None, .24, lambda v, k: v * 1.12)

# ---- Escorpredio: on every joint of its tail, down is the middle ----------
def escorpredio():
    R = np.random.RandomState(6); P = {}; H = homes()
    carap = lambda p: smin(ell(p, (0, .560, .400), (.420, .190, .420)), ell(p, (0, .540, .700), (.300, .130, .200)), .06); belt = [(-.080, .400), (-.270, .380), (-.450, .340), (-.620, .280)]; ab = lambda p: np.minimum.reduce([ell(p, (0, .570, z), (r, .200, .145)) for z, r in belt]); under = lambda p: ell(p, (0, .490, -.050), (.330, .130, .720))
    P["shell"] = (lambda p: np.minimum(carap(p), ab(p)), (-.46, .34, -.80), (.46, .80, .94), .0130, "body"); P["under"] = (under, (-.36, .34, -.80), (.36, .64, .70), .015, "body")
    P["trim"] = (lambda p: np.minimum(paint(ab, lambda q: np.minimum.reduce([np.abs(q[..., 2] - z + .070) for z, _ in belt]) - .017, .009)(p), paint(carap, lambda q: np.minimum(np.abs(np.abs(q[..., 0]) - .10 - .35 * (q[..., 2] - .2) ** 2) - .011, np.abs(q[..., 1] - .555) - .012), .008)(p)), (-.46, .36, -.80), (.46, .80, .94), .0085, "body")
    # legs of steel, four on each side
    LEG = [[(.340, .520, .500), (.760, .860, .640), (.980, .420, .800), (1.080, .010, .900)], [(.370, .520, .320), (.860, .900, .300), (1.140, .420, .340), (1.260, .010, .380)], [(.370, .520, .120), (.860, .880, -.080), (1.120, .420, -.180), (1.240, .010, -.240)], [(.340, .520, -.080), (.760, .820, -.420), (.960, .420, -.660), (1.060, .010, -.820)]]
    lw = lambda v: (lambda k: {f"limb_{2 * i + (0 if s > 0 else 1)}": ((v[..., 0] > 0) == (s > 0)) * (k == i) * 1. for i in range(4) for s in (1, -1)})(np.argmin(np.stack([np.minimum.reduce([cap(sx(v), a, b, .01) for a, b in zip(l, l[1:])]) for l in LEG]), 0))
    P["leg"] = (lambda p: np.minimum.reduce([chain(sx(p), l, [.070, .062, .044, .010], .006) for l in LEG]), (-1.32, -.01, -.90), (1.32, 1.00, 1.00), .0140, lw); P["knee"] = (lambda p: np.minimum.reduce([L(sx(p) - V(*l[i])) - r for l in LEG for i, r in ((1, .085), (2, .062))]), (-1.26, .32, -.76), (1.26, 1.02, .92), .0125, lw)
    # pincers
    AR = [(.300, .540, .720), (.700, .620, .940), (.640, .700, 1.300)]; hand = lambda p: smin(ell(p, (.640, .720, 1.460), (.200, .175, .260)), chain(p, AR, [.085, .080, .110], .03), .04)
    f1 = tube([(.660, .820, 1.560), (.700, .960, 1.820), (.640, .800, 2.140)], [.110, .085, .010], .02, 6); f2 = tube([(.640, .640, 1.560), (.620, .530, 1.800), (.630, .640, 2.060)], [.095, .070, .010], .02, 6); side = lambda p: sx(p); aw = lambda v: {"claw_l": (v[..., 0] > 0) * 1., "claw_r": (v[..., 0] <= 0) * 1.}; J = ((-1.0, .40, .62), (1.0, 1.10, 2.20))
    P["arm"] = (lambda p: hand(side(p)), *J, .0135, aw); P["finger"] = (lambda p: f1(side(p)), *J, .0125, aw); P["thumb"] = (lambda p: f2(side(p)), *J, .0125, lambda v: {"nip_l": (v[..., 0] > 0) * 1., "nip_r": (v[..., 0] <= 0) * 1.})
    P["nick"] = (inst(spine(), [(V(s * .675, .885 - .05 * (z > 1.9), z), aim((0, -1, .2), .10, .24)) for s in (-1, 1) for z in (1.70, 1.80, 1.90, 1.99)]), 0, 0, 0, aw)
    P["nick_b"] = (inst(spine(), [(V(s * .625, .590, z), aim((0, 1, .2), .09, .22)) for s in (-1, 1) for z in (1.75, 1.85, 1.94)]), 0, 0, 0, lambda v: {"nip_l": (v[..., 0] > 0) * 1., "nip_r": (v[..., 0] <= 0) * 1.})
    # the tail: worlds on a string
    TP = [(0, .640, -.860), (0, .860, -1.270), (0, 1.300, -1.560), (0, 1.860, -1.560), (0, 2.330, -1.230), (0, 2.520, -.690)]; TR = [.200, .215, .230, .240, .235, .270]; ST = V(0, 2.300, -.140); ends = [(0, .570, -.620)] + TP + [tuple(map(float, ST))]
    P["cord"] = (lambda p: np.minimum.reduce([cap(p, a, b, .070) for a, b in zip(ends[:-1], ends[1:-1])]), (-.10, .46, -1.70), (.10, 2.64, -.50), .014, lambda v: (lambda k: {f"tail_{i}": (k == i) * 1. for i in range(6)})(np.argmin(np.stack([L(v - V(*c)) for c in TP]), 0)))
    for i, (c, r) in enumerate(zip(TP, TR)):
        C = V(*c); t = norm(*(V(*ends[i + 2]) - V(*ends[i]))); lump = lambda p, C=C, r=r, i=i: L(p - C) - r - .010 * np.sin(p[..., 0] * 21 + i) * np.sin(p[..., 1] * 19) * np.sin(p[..., 2] * 23 + i)
        P[f"world_{i}"] = (lump, *near(c, r + .03), .0115, f"tail_{i}"); lane = norm(*np.cross(t, V(1, .2 * i, 0))); P[f"lane_{i}"] = (paint(lump, lambda p, C=C, a=lane, b=norm(1, .3, .2): np.minimum(np.abs((p - C) @ a), np.abs((p - C) @ b)) - .022, .007), *near(c, r + .03), .0085, f"tail_{i}")
        pl, tr = [], []
        for d in fan(32, i):
            if abs(d @ t) > .80: continue
            if min(abs(d @ lane), abs(d @ norm(1, .3, .2))) * r < .042: continue
            k = .076 * R.uniform(.85, 1.2) * (1.15 if i == 5 else 1); n = int(R.choice([0, 0, 1, 1, 2]))
            if R.rand() < .16: tr.append((C + V(*d) * (r - .01), upright(tuple(d)) * np.float32(R.uniform(.9, 1.3)))); continue
            pl.append((C + V(*d) * (r - .004), upright(tuple(d), R.uniform(0, 6)) * V(k, k * R.uniform(.9, 1.45), k), n))
        settle(P, f"home{i}", pl, f"tail_{i}", H)
        if tr: P[f"tree_{i}"] = (inst(small(lambda q: np.minimum(ell(q, (0, .085, 0), (.042, .055, .042)), cap(q, (0, 0, 0), (0, .06, 0), .010)), .06, .010, -.01, .16, .4), tr), 0, 0, 0, f"tail_{i}")
    # the last tower has come loose at the bottom, and points at you
    d = norm(0, -.42, .80); base = V(*TP[5]) + d * .235; M = upright(tuple(d)); q_ = lambda p: (p - base) @ M; P["tower"] = (lambda p: (lambda q: np.minimum.reduce([block(q, (0, y, 0), (w, h, w), .006) for y, h, w in ((.060, .080, .105), (.190, .070, .080), (.300, .060, .058))]))(q_(p)), *near(base + d * .18, .30), .0095, "tail_5")
    P["needle"] = (lambda p: (lambda q: np.maximum(np.maximum(np.abs(q[..., 0]), np.abs(q[..., 2])) - lerp(q[..., 1], [.34, .80], [.044, .003]), np.maximum(.34 - q[..., 1], q[..., 1] - .80)))(q_(p)), *near(base + d * .57, .32), .0075, "tail_5"); P["ledge"] = (lambda p: (lambda q: np.minimum.reduce([block(q, (0, y, 0), (w, .012, w), .003) for y, w in ((.140, .120), (.262, .094), (.362, .070))]))(q_(p)), *near(base + d * .2, .30), .0085, "tail_5")
    F = [(np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]], np.float32)) for a in np.arange(4) * np.pi / 2]; P["towerpane"] = (inst(slab(.014, .020, .005, .002), [(base + M @ (f @ V(x, y, w)), M @ f) for f in F for y, w, xs in ((.030, .106, (-.06, 0, .06)), (.095, .106, (-.06, 0, .06)), (.180, .081, (-.04, .04)), (.225, .081, (-.04, .04)), (.300, .059, (-.025, .025))) for x in xs]), 0, 0, 0, "tail_5"); P["beacon"] = (lambda p: L(p - base - d * .815) - .026, *near(base + d * .815, .04), .006, "tail_5")
    # eyes on the front, small mouthparts, and a hamlet on the back that has not noticed anything
    v, n = spots(carap, (0, .560, .560), [(x, y, 1) for x, y in ((-.26, .62), (.26, .62), (-.72, .50), (.72, .50), (-1.25, .46), (1.25, .46))]); P["eye"] = (lambda p: np.minimum.reduce([L(p - c) - r for c, r in zip(v, (.046, .046, .034, .034, .026, .026))]), (-.46, .54, .40), (.46, .84, .98), .0080, "body")
    P["fang"] = (lambda p: rope(sx(p), [(.090, .540, .840), (.130, .500, .980), (.050, .440, 1.040)], [.062, .050, .008], .01, 5), (-.22, .38, .74), (.22, .64, 1.10), .009, "body")
    settle(P, "back", [(c - m * .01, upright(tuple(m), a) * V(k, k * 1.1, k), h) for (c, m), a, k, h in zip(zip(*spots(lambda p: np.minimum(carap(p), ab(p)), (0, .52, .10), [(.25, 1, .55), (-.35, 1, .30), (.05, 1, .20), (-.20, 1, -.45), (.40, 1, -.20), (.15, 1, -.95)])), (0, .5, 1, 1.4, 2, .3), (.095, .085, .080, .085, .075, .080), (0, 2, 1, 0, 1, 0))], "body", H)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .55, 0))] + [(f"tail_{i}", 1 if i == 0 else 1 + i, tuple(map(float, V(*(ends[i])) * .5 + V(*TP[i]) * .5))) for i in range(6)] + [(f"limb_{2 * i + j}", 1, (s * l[0][0], l[0][1], l[0][2])) for i, l in enumerate(LEG) for j, s in enumerate((1, -1))] + [("claw_l", 1, AR[0]), ("claw_r", 1, (-AR[0][0], *AR[0][1:])), ("nip_l", 16, (.640, .640, 1.480)), ("nip_r", 17, (-.640, .640, 1.480))]
    make("escorpredio", B, P, None, .26, lambda v, k: v * 1.02)

# ---- Polvielas: eight alleys, and each one thinks it is the ground --------
def polvielas():
    R = np.random.RandomState(7); MC = V(0, 1.900, -.330); mant = lambda p: (lambda q: ell(q, (0, 0, 0), (.520, .660, .560)))(tilt(p, tuple(MC), -.42, 0)); head = lambda p: smin(mant(p), ell(p, (0, 1.260, .020), (.380, .340, .380)), .20)
    PA = [  # paths of the arms on one side: along the floor, up into the air, round a corner that is not there
        [(.140, 1.000, .220), (.360, .620, .620), (.420, .180, 1.000), (.760, .110, 1.260), (1.060, .260, 1.160), (1.120, .560, 1.000), (.950, .640, .860)],
        [(.240, 1.020, .100), (.760, .900, .400), (1.180, 1.200, .520), (1.320, 1.720, .420), (1.120, 2.120, .320), (.800, 2.060, .340), (.780, 1.780, .400)],
        [(.240, 1.000, -.060), (.760, .560, -.120), (1.080, .140, -.160), (1.500, .110, -.060), (1.720, .340, .120), (1.640, .620, .220), (1.440, .560, .260)],
        [(.140, 1.000, -.180), (.420, .560, -.560), (.640, .140, -.900), (1.040, .110, -1.120), (1.360, .320, -1.080), (1.420, .640, -.940), (1.220, .720, -.840)]]
    mir_ = lambda c, s: (s * c[0], c[1], c[2]); ARM = [[mir_(c, s) for c in a] for s in (1, -1) for a in PA]; ARM[5] = [(-.240, 1.020, .100), (-.700, .760, .420), (-1.040, .860, .820), (-1.080, 1.260, 1.060), (-.860, 1.560, 1.060), (-.620, 1.440, 1.000), (-.680, 1.200, 1.000)]; RD = [.185, .165, .135, .105, .080, .058, .030]
    fine = [smooth(a, 7) for a in ARM]; rad = [np.interp(np.linspace(0, 1, len(f)), np.linspace(0, 1, 7), RD) for f in fine]
    skirt = lambda p: ell(p, (0, .980, .020), (.420, .200, .420)); mid = 14
    def who(v):
        d = np.stack([L(v[:, None, :] - np.array(f, np.float32)[None]).argmin(1) for f in fine]); e = np.stack([L(v[:, None, :] - np.array(f, np.float32)[None]).min(1) for f in fine]); k = e.argmin(0); i = d[k, np.arange(len(v))]; b = 1 - ss(2., 6., i); t = ss(mid - 3., mid + 3., i)
        return {"body": b, **{f"tent_{j}": (k == j) * (1 - b) * (1 - t) for j in range(8)}, **{f"tip_{j}": (k == j) * (1 - b) * t for j in range(8)}}
    P = {}; steps_, rails, rim, port, dark = [[] for _ in range(8)], [], [], [], []
    for j, (f, r) in enumerate(zip(fine, rad)):
        A = np.array(f, np.float32); lo, hi = tuple(A.min(0) - .22), tuple(A.max(0) + .22); P[f"arm_{j}"] = ((lambda f, r: lambda p: chain(p, f, r.tolist(), .02))(f, r), lo, hi, .0150, who)
        # which way is up, handed on from point to point. Stairs on that side, portholes on the other
        T = np.gradient(A, axis=0); T /= L(T)[:, None]; n = V(0, 1, 0); N_ = []
        for t in T: n = n - t * (n @ t); n = n / np.linalg.norm(n); N_.append(n)
        S = np.concatenate([[0], np.cumsum(L(A[1:] - A[:-1]))]); at = lambda s, X: np.array([np.interp(s, S, X[:, k]) for k in range(X.shape[1])], np.float32); N_ = np.array(N_); rr_ = r[:, None]
        for s in np.arange(.34, S[-1] - .10, .072):
            c, t, n, q = at(s, A), at(s, T), at(s, N_), float(at(s, rr_)[0]); t /= np.linalg.norm(t); x = np.cross(n, t); x /= np.linalg.norm(x); M = np.stack([x, np.cross(t, x), t], 1); steps_[j].append((c + M[:, 1] * (q + .008), (M @ np.array([[1, 0, 0], [0, .91, -.41], [0, .41, .91]], np.float32)) * V(q * .78, .75 + q, 1.15)))
        for s in np.arange(.50, S[-1] - .06, .150):
            c, t, n, q = at(s, A), at(s, T), at(s, N_), float(at(s, rr_)[0]); t /= np.linalg.norm(t); x = np.cross(n, t); x /= np.linalg.norm(x); y = np.cross(t, x)
            for sd in (-1, 1):
                o = norm(*(-y * .62 + x * sd * .78)); M = frame(tuple(o), tuple(t)) * np.float32(q / .135); (port if R.rand() < .8 else dark).append((c + o * (q + .004), M)); rim.append((c + o * (q + .004), M))
    step = box_mesh((-1, -.034, -.036), (1, .034, .030), .017, .003); P.update({k: (inst(step, [m for s in steps_ for m in s[o::2]]), 0, 0, 0, who) for o, k in enumerate(("step", "step_b"))})
    ring_ = solid(lambda p: np.hypot(np.hypot(p[..., 0], p[..., 1]) - .058, p[..., 2]) - .017, (-.09, -.09, -.03), (.09, .09, .03), .0085, .3); disc_ = solid(lambda p: np.maximum(np.hypot(p[..., 0], p[..., 1]) - .054, np.abs(p[..., 2]) - .012), (-.07, -.07, -.03), (.07, .07, .03), .009, .25)
    P["rim"] = (inst(ring_, rim), 0, 0, 0, who); P["port"] = (inst(disc_, port), 0, 0, 0, who); P["shut"] = (inst(disc_, dark), 0, 0, 0, who)
    whole = lambda p: smin(head(p), skirt(p), .14); hw = lambda v: (lambda k: {"body": 1 - k, "head": k})(ss(1.02, 1.30, v[..., 1])); G = ((-.62, .74, -1.10), (.62, 2.62, .56)); P["skin"] = (whole, *G, .0165, hw)
    # a floor laid over its head, in two colours
    qm = lambda p: tilt(p, tuple(MC), -.42, 0); chk = lambda p: (lambda q: np.maximum(-np.sin(np.arctan2(q[..., 0], q[..., 2]) * 7) * np.sin(np.arcsin(np.clip(q[..., 1] / np.maximum(L(q / V(.52, .66, .56)), .01) / .66, -1, 1)) * 9) * .06, .02 - q[..., 1]))(qm(p)); P["tile"] = (paint(whole, chk, .010), *G, .0098, "head")
    # eyes: a bar for a pupil, and lids
    EC = V(.340, 1.420, .230); sq = lambda p: (lambda q: np.stack([turn(q[..., 0], q[..., 2], .62)[0], q[..., 1], turn(q[..., 0], q[..., 2], .62)[1]], -1))(sx(p) - EC); E = ((-.62, 1.18, -.04), (.62, 1.68, .54))
    P["ball"] = (lambda p: L(sq(p)) - .150, *E, .0110, "head"); P["slot"] = (lambda p: (lambda q: np.maximum(np.abs(L(q) - .152) - .008, np.maximum(np.abs(q[..., 0]) - .100, np.abs(q[..., 1] - .020 + 1.8 * q[..., 0] ** 2) - .026)) + 9 * (q[..., 2] < 0))(sq(p)), *E, .0056, "head")
    P["lid"] = (lambda p: (lambda q: np.maximum(np.abs(L(q) - .162) - .020, np.minimum(np.maximum(.055 - q[..., 1] + .25 * q[..., 0], -9), q[..., 1] + .085)))(sq(p)), *E, .0100, "head")
    # on top, where nobody looks up: a door, a lamp, a small house that stands on the back of its head
    pl = [(v - n * .01, upright(tuple(n), a) * V(k, k * 1.15, k), h) for (v, n), a, k, h in zip(zip(*spots(whole, tuple(map(float, MC)), [(0, .95, -.30), (.42, .85, -.10), (-.45, .75, -.35), (.55, .15, -.80), (-.60, .10, -.70), (0, .25, -1.)])), (0, 1, 2, .4, 1.5, 0), (.17, .13, .14, .13, .12, .16), (2, 0, 1, 0, 2, 0))]; settle(P, "home", pl, "head")
    P["funnel"] = (lambda p: (lambda q: np.maximum(np.abs(np.hypot(q[..., 0], q[..., 2]) - .060 - .10 * q[..., 1]) - .018, np.abs(q[..., 1] - .09) - .12))(tilt(p, (.0, 1.130, .360), 1.05, 0)), (-.14, 1.0, .24), (.14, 1.40, .64), .0095, "head")
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, 1.00, 0)), ("head", 1, (0, 1.150, .0))] + [(f"tent_{j}", 1, tuple(map(float, fine[j][3]))) for j in range(8)] + [(f"tip_{j}", 3 + j, tuple(map(float, fine[j][mid]))) for j in range(8)]
    make("polvielas", B, P, None, .24, lambda v, k: v * 1.02)

# ---- Cacotouro: they mended it with gold, in the wrong order --------------
def cacotouro():
    R = np.random.RandomState(12); FL = [(.300, 1.150, .340), (.340, .640, .400), (.320, .330, .340), (.330, .110, .390)]; BL = [(.270, 1.120, -.860), (.350, .720, -.780), (.310, .400, -.980), (.320, .110, -.920)]
    body = lambda p: smin(smin(smin(ell(p, (0, 1.450, .300), (.470, .560, .480)), ell(p, (0, 1.260, -.320), (.410, .420, .660)), .14), ell(p, (0, 1.300, -.840), (.350, .380, .300)), .10), cap(p, (0, 1.440, .620), (0, 1.280, .960), .360, .250), .12)
    legs_ = lambda p: np.minimum(chain(sx(p), FL, [.230, .135, .095, .100], .04), chain(sx(p), BL, [.260, .160, .090, .095], .04)); skull = lambda p: smin(smin(ell(p, (0, 1.260, 1.120), (.235, .240, .240)), cap(p, (0, 1.180, 1.180), (0, .930, 1.420), .180, .135), .07), ell(p, (0, .900, 1.440), (.165, .120, .120)), .05)
    whole = lambda p: smin(smin(body(p), legs_(p), .07), skull(p), .08)
    # the break: seeds on the surface, each piece a little too far in or out, five of them never found
    dirs = np.concatenate([fan(34, .3), fan(34, 1.7)]); sd = np.concatenate([spots(whole, (0, 1.40, .30), fan(26, .4))[0], spots(whole, (0, 1.27, -.45), fan(26, 1.2))[0], spots(whole, (0, 1.20, 1.10), fan(14, 2.))[0], np.array([(s * a, b, c) for s in (-1, 1) for a, b, c in ((.40, .78, .44), (.34, .50, .36), (.36, .20, .40), (.42, .84, -.74), (.34, .54, -.92), (.33, .22, -.94))], np.float32)]); sd = np.array([c for i, c in enumerate(sd) if i == 0 or L(sd[:i] - c).min() > .10], np.float32)
    tree = cKDTree(sd); N = len(sd); off = R.uniform(-.012, .014, N); ang = R.uniform(0, np.pi, N); ph = R.uniform(0, 6, N)
    want = [(.42, 1.62, .32), (-.38, 1.35, -.42), (.36, 1.32, -.72), (-.40, 1.20, .42), (.0, 1.66, -.42)]; gone = np.zeros(N, bool); gone[[int(tree.query(w)[1]) for w in want]] = True
    def cell(p): s = p.shape[:-1]; d, i = tree.query(p.reshape(-1, 3), k=2); return d[:, 0].reshape(s).astype(np.float32), d[:, 1].reshape(s).astype(np.float32), i[:, 0].reshape(s)
    def ware(p): a, b, i = cell(p); w = whole(p); return smax(w - off[i] * ss(0, .03, b - a), np.where(gone[i], (b - a) * .5 - .018, -1.), .006) * .85
    def gold(p): a, b, i = cell(p); return np.maximum(np.abs(whole(p) + .001) - .013, (b - a) * .55 - .0085)
    def stroke(p):
        a, b, i = cell(p); u = p[..., 2] * np.cos(ang[i]) + p[..., 1] * np.sin(ang[i]); v = -p[..., 2] * np.sin(ang[i]) + p[..., 1] * np.cos(ang[i]); g = np.abs(((v + .022 * np.sin(u * 26 + ph[i])) / .085) % 1 - .5) * .085
        return np.maximum(np.maximum(np.abs(whole(p) - off[i] * ss(0, .03, b - a)) - .0085, g - .013 - .007 * np.sin(u * 13 + ph[i])), np.maximum(.030 - (b - a), np.where(gone[i] | (ph[i] > 3.6), 1., -1.)))
    A = ((-.60, -.01, -1.26), (.60, 2.10, 1.64)); four = corners(.72, 1.02, .74, 1.02, -.22)
    def wt(v): h = ss(.72, 1.00, v[..., 2]) * (v[..., 1] > .60); w = four(v); return {k: x * (1 - h) for k, x in w.items()} | {"head": h}
    P = {"ware": (ware, *A, .0140, wt), "gold": (gold, *A, .0110, wt), "stroke": (stroke, *A, .0105, wt), "core": (lambda p: whole(p) + .055, *A, .022, wt)}
    # horns: one as it was, one put on upside down
    h1 = [(.170, 1.440, 1.080), (.470, 1.560, 1.060), (.700, 1.800, 1.160), (.700, 2.120, 1.340)]; h2 = [(-.170, 1.440, 1.080), (-.480, 1.420, 1.040), (-.740, 1.200, 1.120), (-.760, .900, 1.340)]; hf = lambda p: np.minimum(rope(p, h1, [.110, .092, .062, .006], .01, 7), rope(p, h2, [.110, .092, .062, .006], .01, 7))
    P["horn"] = (hf, (-.92, .80, .90), (.86, 2.20, 1.46), .0115, "head"); P["ring"] = (lambda p: np.minimum(bands(p, [h1[1], h1[2]], [.094, .064], .014), bands(p, [h2[1], h2[2]], [.094, .064], .014)), (-.92, .80, .90), (.86, 2.20, 1.46), .0090, "head"); P["hoof"] = (lambda p: np.minimum.reduce([smax(cap(sx(p), (x, .100, z), (x, .0, z + .03), .105, .135), np.maximum(p[..., 1] - .130, .002 - p[..., 1]), .01) for x, z in ((.330, .390), (.320, -.920))]), (-.50, -.01, -1.10), (.50, .16, .58), .0115, four)
    # eyes: only one is where an eye belongs
    g = lambda c, o=(0, 0, 0): (lambda v, n: (v[0], n[0]))(*spots(whole, o, [tuple(V(*c) - V(*o))])); EY = [(*g((.30, 1.330, 1.200), (0, 1.27, 1.10)), .085, .2), (*g((-.50, 1.66, .46), (0, 1.45, .30)), .125, -.5), (*g((.50, 1.20, -.36), (0, 1.26, -.36)), .105, 1.2), (*g((-.36, 1.36, -.95), (0, 1.30, -.80)), .080, 2.4)]
    def lens(grow, z1, th): return lambda p: np.minimum.reduce([(lambda q, r: (lambda x, y: np.maximum(np.maximum((np.hypot(np.abs(y) + .75 * r, x) - (1.25 + grow) * r) * .9, np.abs(q[..., 2] - z1 * r + .30 * (x * x + y * y) / r) - th), L(q) - 1.6 * r))(*turn(q[..., 0], q[..., 1], a)))((p - c) @ frame(tuple(n)), r) for c, n, r, a in EY])
    P["ball"] = (lens(0., .16, .016), *A, .0100, wt); P["lid"] = (lambda p: np.maximum(lens(.16, .10, .024)(p), -lens(-.02, .16, .10)(p)), *A, .0100, wt); P["pupil"] = (lambda p: np.minimum.reduce([(lambda q: np.maximum(np.hypot(q[..., 0], q[..., 1]) - .27 * r, np.abs(q[..., 2] - .19 * r) - .016))((p - c) @ frame(tuple(n))) for c, n, r, a in EY]), *A, .0080, wt)
    # the mouth went on the shoulder. It has teeth, which a bull's should not
    mc, mn = g((.60, 1.36, .30), (0, 1.40, .30)); MF = frame(tuple(mn)); mq = lambda p: (lambda q: (*turn(q[..., 0], q[..., 1], -.35), q[..., 2]))((p - mc) @ MF); gap = lambda x, y: (np.hypot(np.abs(y) + .16, x) - .235) * .9; Q = near(mc, .30); P["maw"] = (lambda p: (lambda x, y, z: np.maximum(np.maximum(gap(x, y), np.abs(whole(p) - .004) - .016), L(p - mc) - .28))(*mq(p)), *Q, .0080, "body"); P["lip"] = (lambda p: (lambda x, y, z: np.maximum(np.hypot(gap(x, y), whole(p) - .010) - .018, L(p - mc) - .29))(*mq(p)), *Q, .0080, "body")
    r0 = np.array([[np.cos(-.35), np.sin(-.35), 0], [-np.sin(-.35), np.cos(-.35), 0], [0, 0, 1]], np.float32); TT = []
    for x in np.linspace(-.135, .135, 8):
        for s in (-1, 1): y = s * (np.sqrt(.235 ** 2 - x * x) - .16); w = MF @ (np.linalg.inv(r0) @ V(x, y, 0)); c, n_ = spots(whole, (0, 1.40, .30), [tuple(mc + w - V(0, 1.40, .30))]); TT.append((c[0] + n_[0] * .016, aim(tuple(MF @ (np.linalg.inv(r0) @ V(0, -s, .25))), .080 if abs(x) < .1 else .050, .11)))
    P["tooth"] = (inst(spine(), TT), 0, 0, 0, "body"); P["nostril"] = (lambda p: ell(sx(p), (.075, .950, 1.545), (.032, .024, .030)), (-.14, .88, 1.46), (.14, 1.02, 1.62), .0070, "head"); P["nosering"] = (lambda p: np.hypot(np.hypot(p[..., 0], p[..., 1] - .800) - .085, p[..., 2] - 1.560) - .018, (-.13, .68, 1.50), (.13, .92, 1.62), .0080, "head")
    # a wave of folded paper for a mane: it breaks over the shoulders and never comes down
    CR = []; crest_ = lambda k: (0, float(np.interp(k, [0, .5, 1], [1.62, 1.98, 1.56])), float(np.interp(k, [0, .5, 1], [-.36, .22, .86])))
    for k in np.linspace(0, 1, 9):
        for s in (-1, 0, 1): x, y, z = crest_(k); m = .55 + .75 * np.sin(np.pi * k); y -= .06 * abs(s) + .10; CR.append([(s * .16, y, z), (s * .20, y + .26 * m, z - .10 * m), (s * .22, y + .44 * m, z + .06 * m), (s * .22, y + .40 * m, z + .26 * m), (s * .21, y + .25 * m, z + .28 * m), (s * .21, y + .22 * m, z + .17 * m)])
    wave = lambda p: np.minimum.reduce([tape(p, smooth(c, 3), np.interp(np.linspace(0, 1, 16), [0, .5, 1], [.105, .080, .012]).tolist()) for c in CR]) - .013; P["wave"] = (wave, (-.36, 1.34, -.62), (.36, 2.66, 1.36), .0125, wt); P["foam"] = (lambda p: np.minimum.reduce([rope(p, [tuple(V(*c[i]) + V(e * w, 0, 0)) for i, w in ((2, .092), (3, .072), (4, .045), (5, .015))], [.014, .016, .016, .020], .002, 4) for c in CR for e in (-1, 1)]), (-.36, 1.34, -.62), (.36, 2.66, 1.36), .0095, wt)
    # what is left over
    chip = small(lambda q: np.maximum.reduce([np.abs(q @ norm(*n)) - w for n, w in (((1, .2, 0), .11), ((.2, 1, 0), .085), ((1, -1, 0), .11), ((0, 0, 1), .018))]), .18, .012, -.18, .18, .4); SH = [(V(x, y, z), frame((np.sin(a), b, np.cos(a))) * np.float32(k)) for x, y, z, a, b, k in ((.74, 1.86, .30, 1.2, .4, .9), (-.72, 1.56, -.50, 4.5, .2, .8), (.66, 1.58, -.86, 1.8, .5, .8), (.16, 2.02, -.66, .4, 1.2, .9), (-.74, 1.06, .62, 5., -.3, .7), (-.28, 1.94, -.98, 3.4, .8, .55))]
    P["shard"] = (inst(chip, SH), 0, 0, 0, "shards"); P["shardgold"] = (inst(small(lambda q: np.maximum(np.maximum.reduce([np.abs(q @ norm(*n)) - w for n, w in (((1, .2, 0), .121), ((.2, 1, 0), .096), ((1, -1, 0), .121))]), np.abs(q[..., 2]) - .010), .18, .010, -.18, .18, .4), SH), 0, 0, 0, "shards")
    TL = [(0, 1.500, -1.100), (0, 1.420, -1.300), (.04, 1.000, -1.380), (.02, .700, -1.340)]; P["tail"] = (lambda p: rope(p, TL, [.050, .036, .028, .026], .01, 6), (-.08, .62, -1.46), (.12, 1.60, -1.0), .0100, "tail_1"); P["tuft"] = (inst(spine(), [(V(.02, .74, -1.34), aim((np.sin(a) * .35, -1, np.cos(a) * .35), .30, .34)) for a in np.arange(6) * 1.05]), 0, 0, 0, "tail_1")
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, 1.20, -.20)), ("head", 1, (0, 1.420, .720)), *limbs(FL[0], BL[0]), ("tail_1", 1, TL[0]), ("shards", 1, (0, 1.50, -.10))]; make("cacotouro", B, P, None, .24, lambda v, k: v * 1.12)

# ---- Tubalanca: the empty pan is the heavy one ----------------------------
def tubalanca():
    R = np.random.RandomState(15); YB = 1.760; TI = .13                                        # how far the beam leans
    Z = [-1.900, -1.500, -.900, -.300, .250, .650, .950]; W = [.030, .090, .230, .360, .370, .290, .200]; H = [.050, .120, .270, .410, .420, .310, .160]; sway_ = lambda z: YB + .05 * np.cos(z * 1.3)
    hull = lambda p: (lambda w, h: (np.hypot(p[..., 0] / w, (p[..., 1] - sway_(p[..., 2])) / h) - 1) * np.minimum(w, h) * .85)(lerp(p[..., 2], Z, W), lerp(p[..., 2], Z, H)); trunk = lambda p: smax(hull(p), np.maximum(-1.88 - p[..., 2], p[..., 2] - .94), .03)
    bq = lambda p: tilt(p, (0, YB, 1.000), 0, TI); beam = lambda p: (lambda q: smin(ell(q, (0, 0, -.02), (.330, .170, .300)), (lambda x: smax((np.hypot((q[..., 2] - .060 + .16 * np.minimum(x, 1.1) ** 2) / (.200 + .05 * ss(.75, 1.05, x)), q[..., 1] / (.092 + .055 * ss(.80, 1.08, x))) - 1) * .085, x - 1.100, .05))(np.abs(q[..., 0])), .07))(bq(p))
    MU = lambda p: ell(p, (0, YB - .300, .700), (.270, .190, .340)); whole = lambda p: smin(trunk(p), beam(p), .10); hide = lambda p: smax(whole(p), -MU(p), .018)
    fin = lambda p, pts, t: smax(poly(p[..., 2], p[..., 1], pts), np.abs(p[..., 0]) - t, .012)
    dors = lambda p: smax(poly(p[..., 2], p[..., 1], [(-.58, YB + .26), (.16, YB + .30), (-.20, YB + .72), (-.52, YB + 1.02)]), np.abs(p[..., 0]) - .045 * (1 - .75 * ss(YB + .3, YB + 1.0, p[..., 1])), .012); caud = lambda p: np.minimum(smax(poly(p[..., 2], p[..., 1], [(-1.90, YB - .02), (-1.62, YB + .02), (-1.98, YB + .52), (-2.32, YB + .86)]), np.abs(p[..., 0]) - .028, .01), smax(poly(p[..., 2], p[..., 1], [(-2.14, YB - .46), (-1.62, YB + .02), (-1.90, YB + .08), (-1.98, YB - .10)]), np.abs(p[..., 0]) - .028, .01))
    def pect(p): q = sx(p) - V(.300, YB - .200, .260); u = q[..., 0] * .80 - q[..., 1] * .60; n = q[..., 0] * .60 + q[..., 1] * .80; return smax(poly(q[..., 2], u, [(-.34, -.06), (.20, -.06), (-.16, .56), (-.58, .92)][::1]), np.abs(n) - .040 * (1 - .7 * ss(.1, .9, u)), .012)
    A = ((-.62, 1.04, -1.96), (.62, 2.30, 1.30)); HB = ((-1.20, 1.36, .58), (1.20, 2.16, 1.36)); bw = lambda v: (lambda k, t, u: {"head": k, "body": (1 - k) * (1 - t), "tail_1": (1 - k) * (t - u), "tail_2": (1 - k) * u})(ss(.70, .92, v[..., 2]), ss(-.30, -.80, v[..., 2]), ss(-1.10, -1.60, v[..., 2]))
    P = {"skin": (hide, (-1.20, 1.04, -1.96), (1.20, 2.30, 1.36), .0155, bw), "belly": (paint(hide, lambda p: np.maximum(p[..., 1] - sway_(p[..., 2]) + .14 + .03 * np.sin(p[..., 2] * 9), p[..., 2] - .80), .010), *A, .0110, bw), "dorsal": (dors, (-.10, 1.90, -.70), (.10, 2.86, .24), .0120, "body"), "caudal": (caud, (-.10, 1.20, -2.40), (.10, 2.70, -1.54), .0115, "tail_2"), "pec": (pect, (-1.20, .70, -.50), (1.20, 1.80, .60), .0130, "pec_")}
    # the visor of the judge, all the way across, and windows in the flanks
    P["visor"] = (lambda p: (lambda q: np.maximum(np.maximum(np.abs(beam(p) - .002) - .012, np.abs(q[..., 1] - .030) - .044), np.maximum(np.abs(q[..., 0]) - 1.02, .02 - q[..., 2] - .10 * np.abs(q[..., 0]))))(bq(p)), *HB, .0090, "head"); P["glare"] = (lambda p: (lambda q: np.maximum(np.maximum(np.abs(beam(p) - .010) - .012, np.abs(q[..., 1] - .030) - .015), np.maximum(np.abs(q[..., 0]) - .96, .04 - q[..., 2] - .10 * np.abs(q[..., 0]))))(bq(p)), *HB, .0068, "head")
    P["gum"] = (lambda p: np.maximum(np.abs(MU(p)) - .014, whole(p) - .004), (-.34, 1.20, .30), (.34, 1.70, 1.12), .0085, "head"); TH = []
    for a in np.arange(20) * 2 * np.pi / 20:
        d = V(np.sin(a), 0, np.cos(a)); c = V(0, YB - .300, .700) + d * V(.245, 0, .312); ys = np.linspace(-.25, .22, 200)[:, None] * V(0, 1, 0) + c; e = whole(ys); i = int(np.argmin(np.abs(e) + 9 * (ys[:, 1] > YB - .15))); TH.append((ys[i] + V(0, .02, 0), aim(tuple(-d * .15 + V(0, -1, 0)), .13 + .08 * (np.cos(a) > .3), .27)))
    P["tooth"] = (inst(spine(), TH), 0, 0, 0, "head"); WN, BD = [], []
    for z in np.arange(-1.10, .34, .110):
        for e in (-.10, .14, .40, .66):
            for s in (-1, 1):
                v, n = spots(trunk, (0, float(sway_(z)), z), [(s * np.cos(e), np.sin(e), 0)])
                if .22 < z + .02 or (abs(z + .2) < .36 and e > .6): continue
                (WN if R.rand() < .62 else BD).append((v[0], frame(tuple(n[0]))))
    P["pane"] = (inst(slab(.022, .034, .008), WN), 0, 0, 0, bw); P["blind"] = (inst(slab(.022, .034, .008), BD), 0, 0, 0, bw); P["gill"] = (paint(trunk, lambda p: np.maximum(np.minimum.reduce([np.abs(p[..., 2] - z - .25 * (p[..., 1] - YB)) for z in (.38, .47, .56, .65)]) - .013, np.abs(p[..., 1] - YB - .02) - .150), .014), (-.42, 1.54, .28), (.42, 1.98, .78), .0085, "body")
    # turrets where a shark has nothing
    pl = [(v - n * .02, upright(tuple(norm(0, 1, -.35)), .0) * V(k, k * m, k), h) for (z, k, m, h) in ((.44, .150, 1.0, 2), (.24, .105, 1.1, 0), (-.70, .150, 1.15, 2), (-.90, .105, 1., 0), (-1.08, .100, 1.1, 2), (-1.26, .070, 1., 2)) for v, n in [tuple(x[0] for x in spots(trunk, (0, float(sway_(z)), z), [(0, 1, 0)]))]]; settle(P, "tower", pl, bw)
    # the scales: hooks at the ends of the beam, three rods, a pan
    ends = [(lambda c: V(c[0], c[1], c[2]))(V(0, YB, 1.0) + V(s * 1.000 * np.cos(TI), s * 1.000 * np.sin(TI), -.100)) for s in (1, -1)]
    for j, (e, drop) in enumerate(zip(ends, (.820, .820))):
        pc = e - V(0, .100 + drop, 0); r = .360; bowl = lambda p, c=pc: smax(np.abs(ell(p, tuple(c + V(0, .14, 0)), (r, .220, r))) - .017, p[..., 1] - c[1] - .055, .006); lo, hi = tuple(pc - V(.42, .16, .42)), tuple(pc + V(.42, drop + .20, .42)); q = pc + V(0, .055, 0); A3 = np.arange(3) * 2 * np.pi / 3 + .5
        P[f"pan_{j}"] = (bowl, tuple(pc - V(.40, .14, .40)), tuple(pc + V(.40, .10, .40)), .0115, f"scale_{j}"); P[f"panrim_{j}"] = (lambda p, q=q: np.hypot(rr(p, (q[0], q[2])) - r * .925, p[..., 1] - q[1]) - .026, tuple(q - V(.40, .05, .40)), tuple(q + V(.40, .05, .40)), .0100, f"scale_{j}")
        P[f"rod_{j}"] = (lambda p, e=e, q=q: np.minimum.reduce([cap(p, tuple(e - V(0, .140, 0)), tuple(q + V(np.sin(a) * r * .92, 0, np.cos(a) * r * .92)), .0125) for a in A3] + [L(p - e + V(0, .140, 0)) - .042, np.hypot(np.hypot(p[..., 0] - e[0], p[..., 1] - e[1] + .080) - .050, p[..., 2] - e[2]) - .015]), lo, hi, .0095, f"scale_{j}")
        if j == 0: pcA = pc
    settle(P, "load", [(pcA + V(x, -.055 + .5 * k + 1.2 * (x * x + z * z), z), frame((np.sin(a), 0, np.cos(a))) * V(k, k * m, k), h) for x, z, a, k, m, h in ((0, .02, .3, .150, 1.5, 2), (.150, .06, .9, .110, 1.3, 0), (-.150, .03, -.5, .120, 1.2, 0), (.03, .190, .1, .105, 1.0, 0), (-.04, -.170, .2, .120, 1.35, 1), (.150, -.130, 1.2, .100, 1.2, 1), (-.170, -.140, .4, .095, 1., 2), (.180, .200, .5, .070, 1., 0), (-.160, .180, .8, .080, 1., 0))], "scale_0")
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, YB, 0)), ("head", 1, (0, YB, .800)), ("tail_1", 1, (0, YB, -.560)), ("tail_2", 3, (0, YB, -1.340)), ("pec_l", 1, (.300, YB - .20, .20)), ("pec_r", 1, (-.300, YB - .20, .20))] + [(f"scale_{j}", 2, tuple(map(float, e - V(0, .06, 0)))) for j, e in enumerate(ends)]
    make("tubalanca", B, P, None, .24, lambda v, k: v * 1.04)

if __name__ == "__main__":
    ALL = {f.__name__: f for f in (ursotao, tatoca, escorpredio, polvielas, cacotouro, tubalanca)}
    for n in sys.argv[1:] or ALL: ALL[n]()

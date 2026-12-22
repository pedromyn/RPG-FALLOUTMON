"""Sculpts the monsters of the old theatre into godot/showcase/<name>.glb: Candelhart (with a face sheet) and Reeleon.
Usage: python tools/sculpt/theatre.py [name ...]
"""
from seaside import *

def gem(q, s): a = np.arctan2(q[..., 0], q[..., 2]); f = np.hypot(q[..., 0], q[..., 2]) * np.cos(((a / (np.pi / 3) + .5) % 1 - .5) * np.pi / 3); return np.maximum(f * .9 + q[..., 1] * .38, f * .75 - q[..., 1] * .75) - s * .42      # a cut drop, point up

# ---- Candelhart: a stag that wears the theatre's chandelier -------------
def candelhart():
    head = lambda p: smin(smin(ell(p, (0, 1.500, .390), (.150, .140, .150)), ell(p, (0, 1.445, .530), (.082, .072, .115)), .06), ell(p, (0, 1.440, .600), (.064, .052, .050)), .03)
    neck = lambda p: chain(p, [(0, .98, .16), (0, 1.20, .27), (0, 1.43, .34)], [.165, .112, .090], .06); torso = lambda p: smin(smin(ell(p, (0, .90, .12), (.180, .205, .190)), ell(p, (0, .93, -.30), (.165, .170, .185)), .12), cap(p, (0, .92, .10), (0, .93, -.30), .150), .08)
    fore = lambda p: smin(chain(sx(p), [(.105, .86, .14), (.112, .60, .165), (.115, .50, .155), (.118, .10, .165)], [.082, .050, .046, .032], .03), ell(sx(p), (.115, .505, .165), (.044, .050, .046)), .02)
    hind = lambda p: smin(ell(tilt(sx(p), (.120, .800, -.350), -.25), (0, 0, 0), (.082, .175, .125)), chain(sx(p), [(.125, .68, -.36), (.128, .47, -.475), (.128, .42, -.480), (.128, .10, -.400)], [.070, .044, .042, .031], .03), .05)
    core = lambda p: smin(torso(p), neck(p), .10); body = lambda p: smin(smin(smin(core(p), head(p), .05), fore(p), .05), hind(p), .05)
    hoof = lambda p: np.minimum.reduce([smax(smax(cap(sx(p), (x, .125, z), (x, .030, z + .030), .034, .056), .004 - p[..., 1], .006), -np.maximum(np.abs(sx(p)[..., 0] - x) - .007, z + .02 - p[..., 2]), .004) for x, z in ((.118, .165), (.128, -.400))]); cuffs = lambda p: np.minimum.reduce([ring(sx(p), .140, .036, .013, (x, z)) for x, z in ((.118, .167), (.128, -.405))])
    ears = lambda p: (lambda q: smax(ell(q, (.105, 0, 0), (.120, .050, .030)), -ell(q, (.115, .0, .030), (.090, .032, .022)), .008))(tilt(sx(p), (.105, 1.575, .335), 0, .42)); inner = lambda p: (lambda q: ell(q, (.112, 0, .006), (.088, .031, .017)))(tilt(sx(p), (.105, 1.575, .335), 0, .42))
    def front(x, y):                               # how far forward the chest is at this point
        lo, hi = .05, .8
        for _ in range(24): m = (lo + hi) / 2; lo, hi = (m, hi) if core(V(x, y, m)[None])[0] < 0 else (lo, m)
        return lo
    RF = [(x * (.62 + .13 * k), 1.335 - .070 * k - .25 * abs(x), .085 + .010 * k) for k in range(6) for x in ((-.088, 0, .088) if k % 2 == 0 else (-.120, -.044, .044, .120))]; RF = [(x, y, front(x, y), front(x * 1.05, y - l), l) for x, y, l in RF]
    def ruff(p):                                   # a bib of soft locks that overlap like feathers
        d = FAR(p)
        for x, y, z, z2, l in RF: d = smin(d, chain(p, [(x, y, z - .012), (x * 1.04, y - l * .7, (z + z2) / 2 + .012), (x * 1.06, y - l * 1.55, z2 + .016)], [.036, .038, .004], .01), .008)
        return d
    nose = lambda p: ell(p, (0, 1.468, .640), (.036, .024, .020))
    # antlers: brass arms that curl like the branches of a chandelier
    A = [[(.070, 1.615, .355), (.155, 1.745, .300), (.310, 1.800, .230), (.455, 1.900, .180), (.500, 2.080, .170), (.445, 2.245, .180)], [(.180, 1.758, .290), (.190, 1.840, .400), (.235, 1.870, .500), (.265, 1.960, .530)], [(.330, 1.812, .225), (.450, 1.780, .270), (.580, 1.800, .290), (.640, 1.900, .285)], [(.200, 1.768, .285), (.190, 1.890, .235), (.215, 2.020, .200), (.205, 2.130, .205)], [(.470, 1.930, .178), (.565, 2.000, .080), (.655, 2.050, .040), (.690, 2.140, .035)]]
    W_ = [[.040, .036, .031, .028, .024, .018], [.026, .020, .018, .016], [.026, .020, .018, .016], [.026, .020, .018, .016], [.024, .019, .017, .015]]
    E = [np.array(a[-1]) for a in A]
    def antlers(p):
        q = sx(p); d = FAR(p)
        for a, w in zip(A, W_): d = smin(d, rope(q, a, w, .01, 6), .012)
        for e in E: r = np.hypot(q[..., 0] - e[0], q[..., 2] - e[2]); y = q[..., 1] - e[1]; d = np.minimum(d, np.maximum(r - .058 + .035 * np.cos(np.clip(y * 60, -1.5, 1.5)), np.abs(y - .010) - .017)); d = np.minimum(d, np.hypot(r - .052, y - .022) - .008)
        for c, r0, s in (((.095, 1.800, .300), .045, 1), ((.390, 1.945, .195), .050, -1), ((.330, 1.725, .235), .050, 1)):            # scrolls
            u = q - V(*c); a = np.arctan2(u[..., 1], u[..., 0] * s); h = np.hypot(u[..., 0], u[..., 1]); d = np.minimum(d, np.hypot(np.minimum(np.abs(h - r0 * (.70 + .30 * a / np.pi)), h), u[..., 2]) - .0105)
        return np.minimum(d, smax(np.hypot(q[..., 0] - .070, q[..., 2] - .355) - .052, np.abs(q[..., 1] - 1.625) - .018, .008))
    wax = lambda p: np.minimum.reduce([smin(cyl(sx(p) - V(e[0], 0, e[2]), e[1] + .02, e[1] + .125 + .02 * (i % 2), .029, .008), cap(sx(p), (e[0] + .026, e[1] + .115, e[2] + .012), (e[0] + .028, e[1] + .060, e[2] + .014), .009, .011), .01) for i, e in enumerate(E)])
    flame = lambda p: np.minimum.reduce([smin(ell(sx(p), (e[0], e[1] + .172 + .02 * (i % 2), e[2]), (.034, .044, .034)), cap(sx(p), (e[0], e[1] + .19 + .02 * (i % 2), e[2]), (e[0] + .006, e[1] + .285 + .02 * (i % 2), e[2]), .024, .003), .018) for i, e in enumerate(E)])
    # strings of crystal swung from arm to arm, and one long drop under each bend
    G = []
    def swing(a, b, sag, n):
        a, b = np.array(a), np.array(b)
        for t in np.linspace(0, 1, n): G.append((a * (1 - t) + b * t - np.array([0, sag * 4 * t * (1 - t), 0]), .034 if t in (0, 1) else .027))
    swing((.235, 1.850, .490), (.560, 1.785, .285), .150, 11); swing((.600, 1.800, .285), (.640, 2.030, .050), .170, 11); swing((.205, 1.990, .205), (.485, 2.030, .170), .120, 9)
    for c, n in (((.250, 1.765, .255), 4), ((.420, 1.850, .195), 5), ((.590, 1.785, .288), 4), ((.258, 1.920, .520), 4), ((.660, 2.035, .040), 4)):
        for k in range(n): G.append((np.array(c) - np.array([0, .050 + .054 * k, 0]), .026 if k < n - 1 else .058))
    def gems(k):
        def f(p):
            q = sx(p); d = FAR(p)
            for i, (c, s) in enumerate(G):
                if i % 3 == 2 and k == 1 or i % 3 != 2 and k == 0: d = np.minimum(d, gem(q - np.asarray(c, np.float32), s))
            return d
        return f
    # a cape cut from the stage curtain, gathered at the shoulders, with a scalloped swag and gold tassels
    wrap = core
    hang = lambda z, x: .640 + .055 * np.abs(np.sin(z * 11.5)) - .10 * np.clip((-z - .30) / .3, 0, 1)
    def drape(p):
        y, z = p[..., 1], p[..., 2]; x = np.abs(p[..., 0]); k = np.clip((.95 - y) / .32, 0, 1); d = np.where(y > .93, wrap(p) - .030, x - .212 - .060 * k + .35 * np.clip(-z - .44, 0, 1)); fold = .013 * np.sin(z * 52) * (.25 + k)
        return smax(np.abs(d + fold) * .85 - .012, np.maximum(hang(z, x) - y, np.maximum(z - .075 - .10 * np.clip(y - .9, 0, 1), -.520 - z)), .008)
    trim = lambda p: np.maximum(np.abs(drape(p)) - .010, p[..., 1] - hang(p[..., 2], 0) - .030)
    def swag(p): y, z = p[..., 1], p[..., 2]; x = np.abs(p[..., 0]); low = .800 + .070 * np.abs(np.sin((z + .02) * 8.6)) - .02 * (z > 0); d = np.where(y > .93, wrap(p) - .050, x - .240 - .030 * np.clip((.95 - y) / .32, 0, 1) + .35 * np.clip(-z - .44, 0, 1)); return smax(np.abs(d + .010 * np.sin(y * 70 + np.abs(np.sin((z + .02) * 8.6)) * 5)) * .85 - .013, np.maximum(low - y, np.maximum(z - .095 - .10 * np.clip(y - .9, 0, 1), -.500 - z)), .008)
    TS = [(.262, .800, z) for z in (-.020, -.385)] + [(.262, .800, .062)]
    tassel = lambda p: np.minimum.reduce([np.minimum(L(sx(p) - V(*c)) - .024, smax(cap(sx(p), (c[0], c[1] - .03, c[2]), (c[0] + .004, c[1] - .135, c[2]), .017, .032) - .004 * np.sin(np.arctan2(sx(p)[..., 0] - c[0], p[..., 2] - c[2]) * 9), c[1] - .13 - p[..., 1], .004)) for c in TS])
    clasp = lambda p: (lambda q: np.minimum(ell(q, (0, 0, 0), (.050, .060, .024)), ring(np.stack([q[..., 0], q[..., 2], q[..., 1]], -1), 0, .058, .010)))(p - V(0, 1.075, .345)); cord = lambda p: rope(sx(p), [(.0, 1.075, .345), (.090, 1.060, .300), (.170, 1.035, .180), (.185, 1.030, .070)], [.017] * 4, .005, 5) + .003 * np.sin(p[..., 0] * 120 + p[..., 1] * 90)
    hq = lambda p, w: np.maximum(np.abs(body(p)) - .0055, w(p))
    def inlay(p):                                  # gold filigree set into the hide
        x, y, z = np.abs(p[..., 0]), p[..., 1], p[..., 2]; d = np.minimum.reduce([np.abs(y - .335 - i * .045) - .006 for i in range(3)]); d = np.where(y < .5, d, 9.); star = np.maximum(np.hypot(x * 1.0, (y - 1.560) * .55) - .024 + .35 * np.abs(y - 1.560) * .55, .42 - z); line_ = np.where((y > 1.27) & (y < 1.40) & (z < .36), np.abs(np.hypot(y - 1.335, z - .245) - .035) - .006, 9.); return np.minimum(np.minimum(d, star), line_)
    spots = lambda p: np.maximum(np.abs(body(p)) - .0055, np.minimum.reduce([L(sx(p) - V(*c)) - r for c, r in (((.168, .97, -.47), .020), ((.150, .86, -.50), .015), ((.090, 1.34, .22), .013), ((.095, 1.26, .20), .010))]))
    TL = V(0, .985, -.470); tail = lambda p: rope(p, [tuple(TL), (0, 1.03, -.545), (0, .97, -.610)], [.040, .028, .016], .01, 4); G2 = [(V(0, .955 - .052 * i, -.612), .030 + .004 * i) for i in range(4)] + [(V(m * .040, .930 - .050 * i, -.608), .026) for m in (-1, 1) for i in range(3)] + [(V(0, .730, -.612), .075)]; tdrop = lambda p: np.minimum.reduce([gem(p - c, s) for c, s in G2])
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .85, 0)), ("head", 1, (0, 1.36, .32)), ("leg_l", 0, (.115, .84, -.1)), ("leg_r", 0, (-.115, .84, -.1)), ("ear_l", 2, (.105, 1.575, .335)), ("ear_r", 2, (-.105, 1.575, .335)), ("gems_l", 2, (.40, 1.88, .22)), ("gems_r", 2, (-.40, 1.88, .22)), ("tail_1", 1, (0, 1.0, -.50))]
    def skin(v): h = ss(1.28, 1.44, v[:, 1]); l = np.clip((.70 - v[:, 1]) / .20, 0, 1); s = ss(-.02, .02, v[:, 0]) * (v[:, 2] > -.1) + (1 - ss(-.02, .02, v[:, 0])) * (v[:, 2] <= -.1); return {"head": h, "leg_l": l * s, "leg_r": l * (1 - s), "body": 1 - h - l}      # a trot: legs in crossed pairs
    AN = ((-.75, 1.55, -.02), (.75, 2.44, .62)); C = ((-.33, .50, -.56), (.33, 1.14, .16)); P = {"hide": (lambda p: smin(body(p), tail(p), .03), (-.23, .06, -.64), (.23, 1.66, .67), .0088, skin), "chest": (ruff, (-.26, .76, .02), (.26, 1.40, .47), .0075, rise(1.24, 1.40)), "ear": (ears, (-.36, 1.52, .28), (.36, 1.75, .39), .0055, "ear_"), "inner": (inner, (-.33, 1.54, .30), (.33, 1.73, .38), .0050, "ear_"), "nose": (nose, (-.05, 1.43, .60), (.05, 1.50, .67), .0042, "head"), "hoof": (hoof, (-.20, .0, -.48), (.20, .17, .27), .0058, skin), "brass": (antlers, *AN, .0066, "head"), "fringe": (lambda p: union(p, trim, tassel, clasp, cord), (-.34, .52, -.56), (.34, 1.16, .40), .0062, "body"), "inlay": (lambda p: hq(p, inlay), (-.20, .28, -.52), (.20, 1.62, .60), .0052, skin),
         "wax": (wax, *AN, .0066, "head"), "flame": (flame, (-.76, 1.95, -.03), (.76, 2.58, .60), .0066, "head"), "gem": (gems(0), (-.72, 1.40, -.02), (.72, 2.06, .58), .0062, "gems_"), "gem_b": (gems(1), (-.72, 1.40, -.02), (.72, 2.06, .58), .0062, "gems_"), "velvet": (drape, *C, .0078, "body"), "swag": (swag, *C, .0078, "body"), "drop": (tdrop, (-.08, .62, -.68), (.08, 1.0, -.55), .0055, "tail_1"), "spot": (spots, (-.20, .82, -.56), (.20, 1.38, .30), .0050, skin)}
    look = dict(eye=(.088, 1.525, .036, .048), iris=((150, 80, 20), (255, 226, 120)), ink=(20, 14, 36), lash=2, cheek=(.112, 1.462, (214, 110, 150)), mouth=(1.40, "none"), depth=(.36, .70))
    make("candelhart", B, P, (head, (-.142, .142), (1.435, 1.600), look, "head", .003))

# ---- Reeleon: a chameleon whose tail is a film reel and whose eyes are projectors
def reeleon():
    head = lambda p: smin(smin(ell(p, (0, .720, .420), (.185, .170, .215)), ell(p, (0, .660, .580), (.135, .098, .135)), .07), chain(p, [(0, .82, .36), (0, .98, .16)], [.095, .040], .03), .07)
    trunk = lambda p: smin(ell(p, (0, .570, -.02), (.170, .245, .360)), cap(p, (0, .62, .18), (0, .69, .36), .135, .130), .10)
    RC = V(0, .640, -.800); T = [(0, .520, -.30), (0, .405, -.50), (0, .330, -.700), (0, .330, -.860)]; tail = lambda p: rope(p, T, [.130, .090, .060, .040], .05, 5)
    L4 = [(.120, .47, .22, .275, .40, .30, .245, .10, .33), (.125, .47, -.24, .290, .42, -.27, .255, .10, -.20)]
    limbs = lambda p: np.minimum.reduce([chain(sx(p), [l[:3], l[3:6], l[6:]], [.068, .050, .040], .03) for l in L4])
    feet = lambda p: np.minimum.reduce([smin(smin(ell(sx(p), (x, .060, z), (.050, .048, .050)), smin(cap(sx(p), (x + .02, .050, z + .02), (x + .040, .030, z + .115), .034, .028), cap(sx(p), (x - .03, .050, z + .02), (x - .050, .030, z + .105), .034, .028), .008), .02), cap(sx(p), (x, .050, z), (x + .005, .030, z - .095), .036, .028), .02) for x, z in ((.245, .34), (.255, -.19))])
    claws = lambda p: np.minimum.reduce([cap(sx(p), (x + dx, .030, z + dz), (x + dx * 1.15, .012, z + dz * 1.42), .020, .004) for x, z in ((.245, .34), (.255, -.19)) for dx, dz in ((.042, .128), (-.052, .118), (.005, -.108))])
    base = lambda p: smin(smin(smin(trunk(p), head(p), .08), tail(p), .08), smin(limbs(p), feet(p), .03), .05)
    lipy = lambda p: .652 + .050 * np.clip((.60 - p[..., 2]) / .25, 0, 1) ** 1.5 + .010 * np.cos(p[..., 0] * 22); mouth = lambda p: np.maximum(np.abs(p[..., 1] - lipy(p)) - .0075, .365 - p[..., 2])
    body = lambda p: smax(base(p), -np.maximum(mouth(p), -(head(p) + .025)), .005); lip = lambda p: np.maximum(mouth(p) - .004, np.abs(head(p) + .020) - .008)
    # eyes: two turrets that end in a projector's lens
    EN = V(.80, .12, .58); EN = EN / np.linalg.norm(EN); EC = V(.135, .765, .470); eq = lambda p: (lambda q: ((q @ EN), np.sqrt(np.maximum((q * q).sum(-1) - (q @ EN) ** 2, 0))))(sx(p) - EC)
    turret = lambda p: (lambda u, r: smax(np.hypot(np.maximum(u, 0) * .85, r) - .108 - .003 * np.sin(u * 150), np.maximum(u - .085, -.05 - u), .010))(*eq(p)); barrel = lambda p: (lambda u, r: np.minimum(smax(np.abs(r - .062) - .010, np.abs(u - .105) - .034, .004), smax(np.abs(r - .068) - .012, np.abs(u - .138) - .010, .004)))(*eq(p)); lens = lambda p: (lambda u, r: smax(np.hypot(u - .060, r) - .070, r - .054, .004))(*eq(p)); pupil = lambda p: (lambda u, r: np.maximum(np.abs(np.hypot(u - .060, r) - .071) - .005, np.minimum(r - .022, np.abs(r - .040) - .0045)))(*eq(p))
    # the crest is a clapperboard: a fixed stick on the head and a loose one that snaps
    CB = V(0, .985, .115); cq = lambda p: (lambda q: np.stack([q[..., 0], *turn(q[..., 1], q[..., 2], .30)], -1))(p - CB)
    fixed = lambda p: block(cq(p), (0, -.010, .250), (.034, .034, .275), .006); loose = lambda p: block(cq(p), (0, .066, .250), (.034, .034, .275), .006)
    stripes = lambda f, s: (lambda p: (lambda q: np.maximum(np.abs(f(p)) - .0045, np.maximum(np.abs((((q[..., 2] + s * q[..., 1]) / .125) % 1) - .5) * .125 - .031, np.maximum(q[..., 2] - .505, .035 - q[..., 2]))))(cq(p))); bolts = lambda p: (lambda q: smax(np.hypot(q[..., 1] - .028, q[..., 2] - .012) - .028, np.abs(q[..., 0]) - .046, .006))(cq(p))
    # the reel the tail winds up into
    def rq(p): q = p - RC; return np.abs(q[..., 0]), np.hypot(q[..., 1], q[..., 2]), np.arctan2(q[..., 1], q[..., 2])
    def reel(p): x, r, a = rq(p); k = ((a / (2 * np.pi / 5) + .5) % 1 - .5) * 2 * np.pi / 5; hole = np.hypot(r * np.cos(k) - .185, r * np.sin(k)) - .070; return np.minimum(smax(np.maximum(r - .325, -hole), np.abs(x - .088) - .009, .005), np.minimum(np.hypot(r - .325, x - .088) - .014, np.maximum(np.abs(r - .070) - .012, np.abs(x - .098) - .010)))
    def hub(p): x, r, a = rq(p); return np.maximum(r - .048, x - .112)
    def film(p): x, r, a = rq(p); return np.maximum(np.maximum(r - .275 - .008 * a / np.pi - .003 * np.sin(r * 400), .06 - r), x - .076)
    TP = smooth([(0, .905, -.690), (0, .955, -.560), (0, .905, -.400), (0, .955, -.220), (0, .915, -.060), (0, .985, .070)], 6)      # the loose end runs along its back
    LT = smooth([(0, .335, -.960), (.02, .200, -1.060), (-.01, .090, -1.150), (.05, .030, -1.300), (-.01, .055, -1.440)], 6)
    def strip(part):
        def f(p):
            out = FAR(p)
            for pts in (TP, LT):
                best, U, S_ = FAR(p) * 9, FAR(p), FAR(p); run = 0.
                for a, b in zip(pts, pts[1:]):
                    a, b = V(*a), V(*b); t = b - a; l = np.linalg.norm(t); t = t / l; u = V(1, 0, 0); u = u - t * (u @ t); u /= np.linalg.norm(u); q = p - a; s = q @ t; c = np.clip(s, 0, l); w = q @ u; e = np.sqrt((s - c) ** 2 + (q @ np.cross(t, u)) ** 2 + np.maximum(np.abs(w) - .084, 0) ** 2); m = e < best; best = np.where(m, e, best); U = np.where(m, w, U); S_ = np.where(m, run + c, S_); run += l
                if part == 1: best = np.maximum(best - .003, np.maximum(np.abs(np.abs(U) - .068) - .0085, np.abs(((S_ / .050) % 1) - .5) * .050 - .0130))
                if part == 2: best = np.maximum(best - .003, np.maximum(np.abs(U) - .046, np.abs(((S_ / .115) % 1) - .5) * .115 - .044))
                out = np.minimum(out, best - .0075)
            return out
        return f
    belly = paint(base, lambda p: smax(p[..., 1] - .455 - .28 * np.clip(p[..., 2] - .10, 0, .5) - .05 * np.cos(p[..., 2] * 5), np.maximum(np.abs(p[..., 0]) - .125, np.maximum(-.42 - p[..., 2], np.where(p[..., 2] > .36, p[..., 1] - lipy(p) + .012, -9.))), .01), .0065)
    band = paint(base, lambda p: np.maximum((np.abs((((p[..., 2] + .16 * np.sin(p[..., 1] * 7)) / .150) % 1) - .5) - .5 + .20 * np.clip((p[..., 1] - .38) / .4, 0, 1)) * .150, np.maximum(p[..., 2] - .20, np.maximum(-.62 - p[..., 2], .40 - p[..., 1]))), .0060)
    def rim_(y, z):                                # where the flank is at this height
        lo, hi = 0., .5
        for _ in range(22): m = (lo + hi) / 2; lo, hi = (m, hi) if trunk(V(m, y, z)[None])[0] < 0 else (lo, m)
        return lo
    BL = [(rim_(y, z), y, z) for z, y in ((.17, .640), (.075, .670), (-.02, .680), (-.115, .668), (-.205, .632), (-.285, .575))]; bulbs = lambda p: np.minimum.reduce([L(sx(p) - V(x + .006, y, z)) - .024 for x, y, z in BL]); sockets = lambda p: np.minimum.reduce([smax(L(sx(p) - V(x, y, z)) - .036, sx(p)[..., 0] - x - .008, .004) for x, y, z in BL])
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .45, 0)), ("head", 1, (0, .66, .26)), ("leg_l", 0, (.12, .46, 0)), ("leg_r", 0, (-.12, .46, 0)), ("tail_1", 1, (0, .44, -.40)), ("reel", 5, tuple(map(float, RC))), ("clap", 2, tuple(map(float, CB + V(0, .040, .0)))), ("eye_l", 2, (.135, .765, .47)), ("eye_r", 2, (-.135, .765, .47))]
    def skin(v): h = ss(.20, .36, v[:, 2]) * (v[:, 1] > .46) * (np.abs(v[:, 0]) < .20); g = np.clip(.5 + (trunk(v) - np.minimum(limbs(v), feet(v)) - .02) / .06, 0, 1) * (1 - h) * (v[:, 2] > -.42); s = ss(-.02, .02, v[:, 0]) * (v[:, 2] > 0) + (1 - ss(-.02, .02, v[:, 0])) * (v[:, 2] <= 0); t = ss(.34, .52, -v[:, 2]) * (1 - g); return {"head": h * 1., "leg_l": g * s, "leg_r": g * (1 - s), "tail_1": t, "body": np.clip(1 - h - g - t, 0, 1)}
    R = ((-.13, .28, -1.16), (.13, 1.0, -.44)); EB = ((-.31, .62, .36), (.31, .90, .66)); ST = ((-.05, .92, .06), (.05, 1.32, .68)); FS = ((-.12, .0, -1.48), (.13, 1.02, .10)); follow = lambda v: (lambda t: {"tail_1": t, "body": 1 - t})(ss(.34, .60, -v[:, 2]))
    P = {"skin": (body, (-.37, -.01, -.92), (.37, 1.05, .74), .0092, skin), "belly": (belly, (-.16, .28, -.46), (.16, .70, .74), .0075, skin), "band": (band, (-.20, .38, -.64), (.20, .86, .24), .0070, skin), "bulb": (bulbs, (-.22, .52, -.34), (.22, .73, .22), .0050, "body"), "socket": (sockets, (-.23, .51, -.35), (.23, .74, .24), .0055, "body"), "lip": (lip, (-.20, .62, .35), (.20, .74, .72), .0052, "head"), "claw": (claws, (-.35, .0, -.36), (.35, .06, .54), .0050, skin),
         "turret": (turret, *EB, .0062, "eye_"), "barrel": (barrel, *EB, .0052, "eye_"), "lens": (lens, *EB, .0055, "eye_"), "pupil": (pupil, *EB, .0042, "eye_"), "stripe": (stripes(fixed, .9), *ST, .0050, "head"), "stick": (fixed, *ST, .0062, "head"), "stick_b": (loose, *ST, .0062, "clap"), "stripe_b": (stripes(loose, -.9), *ST, .0050, "clap"), "bolt": (bolts, *ST, .0052, "head"),
         "reel": (reel, *R, .0062, "reel"), "hub": (hub, *R, .0060, "reel"), "film": (film, *R, .0075, "reel"), "film_b": (strip(0), *FS, .0068, follow), "hole": (strip(1), *FS, .0052, follow), "frame": (strip(2), *FS, .0058, follow)}
    make("reeleon", B, P)

if __name__ == "__main__":
    for n in sys.argv[1:] or ("candelhart", "reeleon"): globals()[n]()

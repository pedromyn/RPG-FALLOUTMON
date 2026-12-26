"""Sculpts the monsters of the old theatre into godot/showcase/<name>.glb: Candelhart and Reeleon, with a face sheet each.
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

# ---- Reeleon: a chameleon that still shows people to their seats --------
def reeleon():
    dome = lambda p: ell(sx(p), (.142, 1.060, .140), (.104, .104, .112)); muzzle = lambda p: ell(p, (0, .925, .185), (.172, .108, .160))
    skull = lambda p: smin(smin(ell(p, (0, 1.000, .010), (.225, .185, .205)), muzzle(p), .06), chain(p, [(0, 1.08, -.06), (0, 1.22, -.19), (0, 1.29, -.29)], [.135, .070, .016], .04), .07)
    head = lambda p: smin(skull(p), dome(p), .025); torso = lambda p: smin(ell(p, (0, .550, -.01), (.160, .205, .142)), cap(p, (0, .66, -.01), (0, .90, -.01), .112, .105), .06)
    lipy = lambda p: .902 + .055 * np.clip((.24 - p[..., 2]) / .22, 0, 1) ** 1.5 + .007 * np.cos(p[..., 0] * 24); gap = lambda p: np.maximum(np.abs(p[..., 1] - lipy(p)) - .0075, .045 - p[..., 2])
    whole = lambda p: smin(torso(p), head(p), .05); body = lambda p: smax(whole(p), -np.maximum(gap(p), -(head(p) + .025)), .005); lip = lambda p: np.maximum(gap(p) - .004, np.abs(head(p) + .020) - .008)
    throat = paint(whole, lambda p: np.maximum(p[..., 1] - lipy(p) + .012, np.maximum(np.abs(p[..., 0]) - .15, .02 - p[..., 2])), .006); belly = paint(torso, lambda p: np.maximum(np.abs(p[..., 0]) - .105, -p[..., 2]), .006)
    EN = V(.42, .05, .90); EN = EN / np.linalg.norm(EN); along = lambda p: (sx(p) - V(.142, 1.060, .140)) @ EN; turret = lambda p: np.maximum(np.abs(dome(p) - .002 - .003 * np.sin(along(p) * 210)) - .007, np.maximum(along(p) - .050, skull(p) * -1 - .01))
    stripe_h = paint(whole, lambda p: np.maximum(np.abs(((p[..., 2] + .55 * p[..., 1]) / .078) % 1 - .5) * .078 - .017, np.maximum.reduce([p[..., 2] + .02 - .25 * np.abs(p[..., 0]), .93 - p[..., 1], dome(p) * -1 + .012])), .0055)
    legs = lambda p: smin(chain(sx(p), [(.095, .42, -.01), (.135, .245, .045), (.128, .075, -.005)], [.088, .058, .043], .03), np.minimum.reduce([cap(sx(p), (.128, .050, .0), (.128 + x, .032, z), .046, r) for x, z, r in ((.045, .135, .034), (-.042, .135, .034), (0, -.105, .030))]), .02)
    claws = lambda p: np.minimum.reduce([cap(sx(p), (.128 + x, .032, z), (.128 + x * 1.2, .012, z * 1.36), .021, .003) for x, z in ((.046, .150), (-.043, .150), (0, -.115))]); stripe_l = paint(legs, lambda p: np.maximum(np.abs((p[..., 1] / .070) % 1 - .5) * .070 - .015, np.maximum(p[..., 1] - .36, .09 - p[..., 1])), .0055)
    # the tail winds up into a reel, and the end of the film has come loose
    RC = V(-.455, .610, -.33); tail = lambda p: rope(p, [(0, .46, -.07), (-.05, .285, -.25), (-.22, .165, -.33), (-.40, .210, -.335), (-.452, .37, -.33)], [.120, .092, .066, .050, .036], .03, 6); stripe_t = paint(tail, lambda p: np.maximum(np.abs(((p[..., 0] + .5 * p[..., 1]) / .080) % 1 - .5) * .080 - .017, np.maximum(p[..., 2] + .12, p[..., 1] - .36)), .0055)
    def rq(p): q = p - RC; return np.abs(q[..., 2]), np.hypot(q[..., 1], q[..., 0]), np.arctan2(q[..., 1], q[..., 0])
    def reel(p): x, r, a = rq(p); k = ((a / (2 * np.pi / 5) + .5) % 1 - .5) * 2 * np.pi / 5; hole = np.hypot(r * np.cos(k) - .158, r * np.sin(k)) - .060; return np.minimum(smax(np.maximum(r - .275, -hole), np.abs(x - .070) - .009, .005), np.minimum(np.hypot(r - .275, x - .070) - .013, np.maximum(np.abs(r - .060) - .011, np.abs(x - .080) - .010)))
    def hub(p): x, r, a = rq(p); return np.maximum(r - .042, x - .092)
    def film(p): x, r, a = rq(p); return np.maximum(np.maximum(r - .235 - .003 * np.sin(r * 400), .05 - r), x - .060)
    LT = smooth([(-.688, .640, -.33), (-.705, .470, -.33), (-.665, .300, -.33), (-.735, .140, -.33), (-.850, .040, -.33), (-.970, .050, -.33), (-1.035, .140, -.33)], 6)
    def strip(part):
        def f(p):
            best, U, S_ = FAR(p) * 9, FAR(p), FAR(p); run = 0.
            for a, b in zip(LT, LT[1:]):
                a, b = V(*a), V(*b); t = b - a; l = np.linalg.norm(t); t = t / l; q = p - a; s = q @ t; c = np.clip(s, 0, l); w = q[..., 2]; e = np.sqrt((s - c) ** 2 + (q @ np.cross(t, V(0, 0, 1))) ** 2 + np.maximum(np.abs(w) - .068, 0) ** 2); m = e < best; best = np.where(m, e, best); U = np.where(m, w, U); S_ = np.where(m, run + c, S_); run += l
            if part == 1: best = np.maximum(best - .003, np.maximum(np.abs(np.abs(U) - .055) - .0075, np.abs(((S_ / .044) % 1) - .5) * .044 - .0115))
            if part == 2: best = np.maximum(best - .003, np.maximum(np.abs(U) - .037, np.abs(((S_ / .098) % 1) - .5) * .098 - .037))
            return best - .0075
        return f
    # the usher's jacket: open collar, two rows of buttons, longer at the back
    neckline = lambda p: np.where(p[..., 2] > 0, np.abs(p[..., 0]) - .46 * (p[..., 1] - .560), 9.); hem = lambda p: .425 - .085 * np.clip(-p[..., 2] / .15, -.2, 1)
    cloth = lambda p, t: smax(torso(p) - t, np.maximum(hem(p) - p[..., 1], p[..., 1] - .775), .010); jacket = lambda p: smax(cloth(p, .026), -neckline(p), .006)
    shirt = lambda p: np.maximum(cloth(p, .012), neckline(p) - .02); trim = lambda p: np.maximum(np.abs(cloth(p, .026)) - .0085, np.minimum(np.maximum(np.abs(neckline(p) - .010) - .009, .43 - p[..., 1]), np.maximum(np.abs(p[..., 1] - hem(p) - .012) - .011, -neckline(p))))
    front = lambda x, y: next(z for z in np.linspace(.35, 0, 500) if torso(V(x, y, z)[None])[0] < .026)
    buttons = lambda p: union(p, *[lambda q, x=x, y=y: ell(q, (x, y, front(x, y)), (.0165, .0165, .011)) for y in (.555, .505, .455) for x in (-.052, .052)])
    bow = lambda p: smin(np.minimum.reduce([smax(ell(p, (m * .046, .760, .152), (.046, .046, .026)), np.abs(p[..., 1] - .760) - .012 - .60 * np.abs(p[..., 0]), .008) for m in (-1, 1)]), ell(p, (0, .760, .166), (.017, .019, .017)), .004)
    AL, AR = [(.140, .690, -.01), (.290, .560, .020), (.318, .500, .180)], [(-.140, .690, -.01), (-.290, .545, .020), (-.300, .555, .175)]; both = lambda p, f: np.minimum(f(p, AL), f(p, AR))
    sleeve = lambda p: both(p, lambda p, a: smax(chain(p, a, [.082, .068, .064], .02), (p - V(*a[2])) @ ((V(*a[2]) - V(*a[1])) / np.linalg.norm(V(*a[2]) - V(*a[1]))) + .035, .006))
    def cuff_(p, a): t = V(*a[2]) - V(*a[1]); t = t / np.linalg.norm(t); q = p - V(*a[2]); u = q @ t; return smax(np.sqrt(np.maximum((q * q).sum(-1) - u * u, 0)) - .073, np.abs(u + .048) - .017, .008)
    pads = lambda p: ell(tilt(sx(p), (.158, .748, -.01), 0, -.45), (0, 0, 0), (.078, .020, .066))
    hand = lambda p: np.minimum.reduce([chain(p, [AL[1], AL[2]], [.044, .046]), smin(ell(p, (.312, .498, .215), (.050, .058, .060)), np.minimum(cap(p, (.305, .520, .245), (.225, .530, .388), .030, .026), cap(p, (.305, .470, .245), (.220, .468, .378), .030, .026)), .015),
        chain(p, [AR[1], AR[2]], [.044, .046]), smin(ell(p, (-.300, .560, .225), (.052, .058, .058)), np.minimum(cap(p, (-.335, .585, .235), (-.275, .610, .275), .029, .025), cap(p, (-.335, .545, .245), (-.270, .528, .280), .029, .025)), .015)])
    KC = V(.208, 0, .285); kr = lambda y: .072 + .16 * np.clip(y - .385, 0, 1); kq = lambda p: (np.hypot(p[..., 0] - KC[0], p[..., 2] - KC[2]), np.arctan2(p[..., 0] - KC[0], p[..., 2] - KC[2]))
    tub = lambda p: smax(kq(p)[0] - kr(p[..., 1]), np.abs(p[..., 1] - .490) - .105, .004); tub_s = lambda p: np.maximum(np.maximum(np.abs(kq(p)[0] - kr(p[..., 1])) - .0055, np.abs(p[..., 1] - .490) - .104), (np.abs(((kq(p)[1] / (2 * np.pi / 9)) % 1) - .5) - .25) * .06)
    rng = np.random.default_rng(4); PC = [(KC[0] + r * np.sin(a), .598 + .050 * (1 - (r / .10) ** 2) + rng.uniform(-.006, .012), KC[2] + r * np.cos(a)) for r, n in ((0, 1), (.045, 6), (.088, 11)) for a in np.arange(n) * 2 * np.pi / n + r * 9] + [(.120, .690, .330), (.262, .720, .270)]
    puffs = [(c, [tuple(V(*c) + rng.uniform(-.018, .018, 3).astype(np.float32)) for _ in range(3)]) for c in PC]
    def corn(p): d = FAR(p); return np.minimum.reduce([d] + [L(p - V(*b)) - .0205 for _, bs in puffs for b in bs])
    TD = V(-.16, .10, 1.); TD = TD / np.linalg.norm(TD); TO = V(-.292, .568, .255); tq = lambda p: (lambda q: (q @ TD, np.sqrt(np.maximum((q * q).sum(-1) - (q @ TD) ** 2, 0))))(p - TO)
    torch = lambda p: (lambda u, r: smax(r - np.interp(u, [-.10, .085, .125, .20], [.029, .029, .056, .060]).astype(np.float32), np.abs(u - .05) - .15, .006))(*tq(p)); tring = lambda p: (lambda u, r: np.minimum(np.hypot(r - .060, u - .196) - .011, np.hypot(r - .030, u + .092) - .008))(*tq(p)); lens = lambda p: (lambda u, r: smax(np.hypot(u - .165, r) - .062, r - .052, .004))(*tq(p))
    # a clapperboard for a hat
    CB = V(0, 1.232, .035); cq = lambda p: tilt(p, CB, .10, .10); fixed = lambda p: block(cq(p), (0, 0, 0), (.235, .036, .034), .006); loose = lambda p: block(cq(p), (0, .075, 0), (.235, .036, .034), .006)
    stripes = lambda f, s, y: (lambda p: (lambda q: np.maximum(np.abs(f(p)) - .0045, np.maximum(np.abs((((q[..., 0] + s * (q[..., 1] - y)) / .118) % 1) - .5) * .118 - .029, np.abs(q[..., 0]) - .225)))(cq(p))); bolts = lambda p: (lambda q: smax(np.hypot(q[..., 0] + .212, q[..., 1] - .036) - .026, np.abs(q[..., 2]) - .046, .006))(cq(p))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .40, 0)), ("head", 1, (0, .80, 0)), ("arm_l", 1, AL[0]), ("arm_r", 1, AR[0]), ("leg_l", 0, (.095, .42, -.01)), ("leg_r", 0, (-.095, .42, -.01)), ("tail_1", 1, (0, .44, -.10)), ("reel", 7, tuple(map(float, RC))), ("clap", 2, (-.212, 1.247, .035))]
    up = rise(.78, .90); E = ((-.27, .94, .0), (.27, 1.18, .28)); A = ((-.42, .40, -.12), (.42, .80, .42)); R = ((-.76, .30, -.45), (-.15, .92, -.21)); K = ((-.24, .30, -.22), (.24, .82, .22)); ST = ((-.28, 1.14, -.03), (.28, 1.39, .11)); FS = ((-1.07, .0, -.41), (-.62, .68, -.25)); T_ = ((-.54, .08, -.42), (.14, .60, .08)); G = ((-.24, -.01, -.17), (.24, .53, .22)); H = ((-.27, .70, -.33), (.27, 1.34, .36)); U = ((.09, .37, .16), (.33, .74, .41)); F = ((-.42, .50, .13), (-.22, .69, .48))
    P = {"skin": (body, (-.27, .31, -.33), (.27, 1.34, .36), .0090, up), "skin_b": (hand, A[0], (.42, .70, .42), .0068, "arm_"), "skin_c": (legs, *G, .0080, "leg_"), "skin_d": (tail, *T_, .0085, "tail_1"), "band": (stripe_h, *H, .0065, up), "band_b": (stripe_l, *G, .0060, "leg_"), "band_c": (stripe_t, *T_, .0062, "tail_1"), "throat": (throat, *H, .0065, up), "belly": (belly, (-.13, .33, .0), (.13, .47, .16), .0065, "body"), "lip": (lip, (-.23, .85, .02), (.23, 1.0, .36), .0052, "head"), "claw": (claws, (-.23, .0, -.19), (.23, .06, .23), .0048, "leg_"), "turret": (turret, *E, .0050, "head"),
         "jacket": (jacket, *K, .0072, "body"), "shirt": (shirt, *K, .0070, "body"), "trim": (trim, *K, .0052, "body"), "button": (buttons, (-.08, .43, .05), (.08, .58, .20), .0045, "body"), "bow": (bow, (-.10, .70, .11), (.10, .82, .20), .0048, "body"), "sleeve": (sleeve, *A, .0070, "arm_"), "cuff": (lambda p: both(p, cuff_), *A, .0060, "arm_"), "pad": (pads, (-.26, .68, -.10), (.26, .82, .08), .0055, "body"),
         "tub": (tub, *U, .0060, "arm_l"), "tub_s": (tub_s, *U, .0045, "arm_l"), "corn": (corn, *U, .0058, "arm_l"), "torch": (torch, *F, .0055, "arm_r"), "torch_b": (tring, *F, .0045, "arm_r"), "lens": (lens, *F, .0050, "arm_r"),
         "stripe": (stripes(fixed, .9, 0), *ST, .0050, "head"), "stick": (fixed, *ST, .0062, "head"), "stick_b": (loose, *ST, .0062, "clap"), "stripe_b": (stripes(loose, -.9, .075), *ST, .0050, "clap"), "bolt": (bolts, *ST, .0052, "head"),
         "reel": (reel, *R, .0060, "reel"), "hub": (hub, *R, .0060, "reel"), "film": (film, *R, .0075, "reel"), "film_b": (strip(0), *FS, .0065, "tail_1"), "hole": (strip(1), *FS, .0048, "tail_1"), "frame": (strip(2), *FS, .0055, "tail_1")}
    look = dict(eye=(.146, 1.066, .062, .070), iris=((206, 70, 24), (255, 222, 84)), ink=(48, 20, 44), mouth=(1., "none"), depth=(.02, .40))
    make("reeleon", B, P, (head, (-.238, .238), (.948, 1.158), look, "head", .004))

if __name__ == "__main__":
    for n in sys.argv[1:] or ("candelhart", "reeleon"): globals()[n]()

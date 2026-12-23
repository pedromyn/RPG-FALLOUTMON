"""Proposals for new looks of the two male raiders. None of them is in the game: the owner picks from pictures first.

The stag, who loves Candelhart (a stag with a chandelier for antlers)
  stag_a     the chandelier: a wine-red coat, a mantle of dripping wax and brass antlers with burning candles
  stag_b     the forest wanderer: a spotted haori like a fawn's back, wide trousers, a ponytail, antlers with leaves
  stag_c     the neon rider: a black flight jacket with a fleece collar and antlers bent from neon tubes
The peacock, who loves Lamperon (a stained-glass bird that is a street lamp)
  peacock_a  the glass duellist: a tailcoat and an open wheel of stained-glass feathers
  peacock_b  the shadow: sleeveless, a high collar, a long scarf that ends in two feathers
  peacock_c  the white peacock: long silver hair and a white coat under a cape of feathers

The peacock keeps the plain cloth mask the owner asked for. Usage: python tools/sculpt/raider_options.py <folder with the samples> [names]
Needs what trainers.py needs. Colours are in godot/showcase/raider_options.gd.
"""
from scipy.spatial import cKDTree
import trainers as T
from trainers import *
from raiders import cloth_mask, cloth_hem

TAU = 2 * np.pi
def strand(p, pts, w, t, face, n=5):
    """A lock of hair: a lens-shaped band through the points, w wide and t thick from root to tip."""
    q = curve(pts, n); s = np.linspace(0, 1, len(q)); at_ = lambda a: np.interp(s, np.linspace(0, 1, len(a)), a); W, H = at_(w), at_(t); F = np.stack([at_([f[i] for f in face]) for i in range(3)], 1); d = np.full(p.shape[:-1], 9., np.float32)
    for i in range(len(q) - 1):
        a, ab = q[i], q[i + 1] - q[i]; k = clip(((p - a) @ ab) / (ab @ ab), 0, 1); e = p - a - k[..., None] * ab; u = ab / L(ab); f = F[i] - (F[i] @ u) * u; f = (f / L(f)).astype(np.float32); ww, hh = W[i] + (W[i + 1] - W[i]) * k, H[i] + (H[i + 1] - H[i]) * k
        r = np.sqrt((e @ np.cross(u, f) / ww) ** 2 + (e @ f / hh) ** 2 + (e @ u / hh) ** 2); d = np.minimum(d, (r - 1) * np.minimum(ww, hh))
    return d
def leaf(p, c, n, up, l, w, thick=.004):
    """A pointed leaf that starts at c and grows along up."""
    q = frame(p, c, n, up); v = clip(Y(q) / l, 0, 1); return smax(both(np.abs(X(q)) - w * sin(np.pi * v ** .8) - .0005, -Y(q), Y(q) - l) * .8, np.abs(Z(q) - .25 * X(q) ** 2 / w) - thick, .002)

# ---- clothes that several of them share, in the measures of any body -----------------------------------
def boots(P, s, top, cuff=None, sole=.0):
    fx, _, fz = s.at["R_Foot"]; q = lambda p: at(p, fx, 0, fz - .008)
    def boot(p):
        o = q(p); foot = smin(ell(o, (0, .042, -.082), (.044, .038, .094)), cap(o, (0, .062, .012), (0, .20, .006), .048, .048), .045); leg = both(np.abs(s.leg(p) - .012 - .010 * clip((Y(p) - .30) / .15, 0, 1)) - .0065, .15 - Y(p)); return smax(smin(foot, leg, .022), both(.012 - Y(p), Y(p) - top(p)), .004)
    pair(P, "boot", boot, *LEG(.0, .56), .0056)
    pair(P, "boot_sole", lambda p: (lambda o: low(smax(np.hypot(X(o) / .046, (Z(o) + .045) / .126) * .046 - .046, np.abs(Y(p) - .010 - sole) - .012 - sole, .005), smax(np.hypot(X(o), Z(o) - .020) - .042, np.abs(Y(p) - .022) - .024, .005)))(q(p)), *LEG(-.02, .09), .0046, .28)
    if cuff: pair(P, "boot_cuff", cuff, *LEG(.24, .58), .0044, .3)
def slacks(P, s, low_, out=.008, wide=0.):
    pair(P, "trouser", lambda p: s.on_leg(p, out + wide * clip((s.at["C_Hips"][1] - Y(p)) / .3, 0, 1), low_, s.at["C_Hips"][1] - .10), *LEG(low_, s.at["C_Hips"][1] - .10), .0064); hip = s.at["C_Hips"][1]
    P["trousers"] = Part(lambda p: trunk(s, p, out + .002, hip - .16, hip + .07, .25), (-.24, hip - .19, -.22), (.24, hip + .09, .21), .0062, "skirt")
def belt_(P, s, y, h=.022, out=.026, name="belt"): P[name] = Part(lambda p: trunk(s, p, out, y - h, y + h, .26, .0075), (-.24, y - h - .02, -.24), (.24, y + h + .02, .22), .0050, "C_Hips", .3)
def stand(P, s, name="collar", r=.074, y0=-.030, y1=.045, flare=.35, open_=.30, on="C_Neck", t=.0070):
    n = s.at["C_Neck"]; P[name] = Part(lambda p: smax(np.abs(np.hypot(X(p), (Z(p) - n[2]) * .92) - r - flare * clip(Y(p) - n[1], -.03, .2)) - t, both(n[1] + y0 - Y(p), Y(p) - n[1] - y1 + .30 * clip(-Z(p), 0, .1), open_ - np.abs(around(p, n[2]))), .005), (-.17, n[1] + y0 - .02, -.17), (.17, n[1] + y1 + .02, .19), .0050, on, .28)
class Coat:
    """A fitted jacket with sleeves and, if wanted, tails. gap(p) is half of what it leaves open in front."""
    def __init__(self, P, s, gap, bottom, reach_, out=.016, flare=.030, line=.010, top=None):
        self.s = s; self.gap, self.out = gap, lambda p: out + flare * clip((np.abs(X(p)) - .36) / .2, 0, 1); neck = s.at["C_Neck"][1] if top is None else top; self.edge = edge = lambda p: both(bottom - Y(p) - 9 * (np.abs(X(p)) > .19), np.abs(X(p)) - reach_, Y(p) - neck - 9 * (np.abs(X(p)) > .17), np.where((Z(p) < 0) & (np.abs(X(p)) < .19), gap(p) - np.abs(X(p)), -9.)); B = ((-reach_ - .03, bottom - .03, -.26), (reach_ + .03, neck + .08, .24))
        P["coat"] = Part(lambda p: smax(np.abs(s.skin(p) - self.out(p)) - .0068, edge(p), .005), *B, .0058, "body")
        P["coat_line"] = Part(lambda p: both(np.abs(s.skin(p) - self.out(p)) - .0100, edge(p), low(np.abs(np.abs(X(p)) - reach_ + .016) - .014, np.where((Z(p) < 0) & (np.abs(X(p)) < .19), np.abs(np.abs(X(p)) - gap(p) - line) - line, 9.))), *B, .0044, "body", .3)
def dots(p, spots, r):
    """The distance to round marks at the given places, each with its own size."""
    d = np.full(p.shape[:-1], 9., np.float32)
    for *c, k in spots: d = np.minimum(d, L(p - V(*c)) - r * k)
    return d
def tail_prof(y, k=1.): return [(y, .176, .154), (y - .10, .192, .174), (y - .30, .192 + .034 * k, .176 + .040 * k), (y - .70, .192 + .100 * k, .176 + .125 * k)]

def mask(P, src, s):
    """The plain cloth mask over nose and mouth."""
    h = s.at["C_Head"]; head = V(*h); F = Body(src, ("HAIR", "Eye", "FaceMouth", "FaceBrow", "CLOTH", "AccessoryNeck")); F = F.only((np.abs(F.p[:, 0] - head[0]) < .087) & (F.p[:, 2] < head[2] + .03)); tree = cKDTree(F.p); far = lambda p: tree.query(p)[0].astype(np.float32); F = F.skin(head + V(-.12, -.12, -.17), head + V(.12, .10, .06), fill=.03, h=.0035, soft=2.4); near = (head + V(-.115, -.085, -.165), head + V(.115, .05, .02))
    P["m_cloth"] = Part(lambda p: cloth_mask(p, F, head, far), *near, .0028, "C_Head", .4); P["m_hem"] = Part(lambda p: cloth_hem(p, F, head, far), *near, .0024, "C_Head", .4)

# ---- the stag ---------------------------------------------------------------------------------------------
def tail_of_hair(P, root, locks, name="locks"):
    """Hair bound at root: every lock is (points from the root, width)."""
    root = V(*root); all_ = np.array([q for l, _ in locks for q in l]) + root
    P[name] = Part(lambda p: low(*[strand(p, [root + V(*q) for q in l], (.012, w, w * .95, w * .7, .002), (.012, w * .55, w * .5, w * .35, .002), [(0, .3, 1)] * 2) for l, w in locks]), all_.min(0) - .03, all_.max(0) + .03, .0042, "C_Head", .3, hang=float(root[1]) - .06)
def stag_a(s, src):
    P = {}; hip, neck, h = s.at["C_Hips"][1], s.at["C_Neck"][1], V(*s.at["C_Head"]); w = hip + .035
    # drops of wax: a row of round runs of uneven length
    def runs(a, n, seed): k = a * n / TAU; i = np.floor(k); r = np.modf(np.abs(sin((i % n) * 12.99 + seed) * 437.5))[0]; u = np.abs(k - i - .5) * 2; return (.25 + .75 * r) * np.sqrt(clip(1 - (u / .80) ** 2, 0, 1))
    c = Coat(P, s, lambda p: .0 * X(p) - .02, w - .02, .545, flare=.020)
    P.pop("coat_line"); P["cuff"] = Part(lambda p: both(np.abs(s.skin(p) - c.out(p)) - .0110, low(np.abs(np.abs(X(p)) - .530) - .015, np.abs(np.abs(X(p)) - .500) - .005)), (-.58, neck - .17, -.13), (.58, neck + .06, .10), .0046, "body", .3)
    coat_tails(P, "tail", w, tail_prof(w), points(4, hip - .72, .20), .42, (-.36, hip - .78, -.35), (.36, w + .02, .36), folds=6)
    P["front_line"] = Part(lambda p: both(np.abs(s.skin(p) - .017) - .0095, low(np.abs(X(p) - .052 - .22 * clip(Y(p) - neck + .20, 0, .2)) - .0065), w - .01 - Y(p), Y(p) - neck + .02, Z(p)), (-.02, w - .03, -.24), (.14, neck, .0), .0036, "body", .35)
    b = [(x, y, -s.reach(y, .024), 1.) for y in (w + .075, w + .155, w + .235) for x in (-.022, .030)]; P["buttons"] = Part(lambda p: dots(p, b, .0125), (-.06, w + .04, -.24), (.07, w + .27, -.05), .0034, "body", .45)
    # the mantle of wax over both shoulders, a stand-up collar inside it
    reach_ = lambda p: np.sqrt((X(p) * 1.0) ** 2 + ((neck + .02 - Y(p)) * .92) ** 2 + (Z(p) * .35) ** 2)
    wax = lambda p, o: smax(np.abs(s.skin(p) - o - .010 * clip(reach_(p) / .2, 0, 1)) - .0085, both(reach_(p) - .175 - .115 * runs(around(p) + np.pi, 15, .7), .058 - np.hypot(X(p), Z(p) - .008), Y(p) - neck - .03), .007)
    P["wax"] = Part(lambda p: wax(p, .034), (-.33, neck - .32, -.27), (.33, neck + .06, .25), .0056, "body", .25)
    stand(P, s, r=.080, y1=.062, flare=.45, open_=.42); P["clasp"] = Part(lambda p: (lambda q: low(both(L(q * V(1, 1, 1.6)) - .020), both(np.abs(np.hypot(X(q), Y(q)) - .026) - .005, np.abs(Z(q)) - .008), smin(L(at(q, 0, -.050, 0)) - .012, cap(q, (0, -.045, 0), (0, -.028, 0), .008, .002), .006)))(at(p, 0, neck - .062, -s.reach(neck - .062, .052))), (-.05, neck - .14, -.24), (.05, neck - .01, -.05), .0032, "C_UpperChest", .4)
    belt_(P, s, w + .008); P["buckle"] = Part(lambda p: (lambda q: ring(q, .026, .0075))(at(p, 0, w + .008, -s.reach(w + .008, .036))), (-.05, w - .04, -.24), (.05, w + .06, -.08), .0034, "C_Hips", .4)
    slacks(P, s, .43); boots(P, s, lambda p: .47 + .02 * cos(around(p - V(s.at["R_Foot"][0], 0, 0))), lambda p: both(np.abs(s.leg(p) - .026) - .0085, Y(p) - .492, .455 - .105 * runs(np.arctan2(X(p) - .056, Z(p)) + np.pi, 8, 1.3) - Y(p)))
    # antlers like the arms of a chandelier, on a circlet
    o = h + V(0, .150, -.020); q = lambda p: sx(p - V(h[0], 0, 0)) - V(0, *o[1:])
    arms = [[(.070, -.012, .0), (.105, .050, .010), (.165, .055, .020), (.205, .120, .020)], [(.100, .040, .010), (.110, .110, .015), (.092, .165, .010), (.115, .215, .005)], [(.160, .052, .020), (.185, .015, .030), (.235, .020, .035), (.262, .062, .035)]]; ends = [a[-1] for a in arms]; AB = (o + V(-.31, -.08, -.10), o + V(.31, .36, .12))
    P["antler"] = Part(lambda p: (lambda u: low(*[rope(u, a, (.0125, .0105, .0090, .0080), .004) for a in arms], *[smax(np.hypot(X(u) - e[0], Z(u) - e[2]) - .024, np.abs(Y(u) - e[1]) - .005 + .10 * np.hypot(X(u) - e[0], Z(u) - e[2]), .003) for e in ends]))(q(p)), *AB, .0040, "C_Head", .32)
    P["candle"] = Part(lambda p: (lambda u: low(*[smax(np.hypot(X(u) - e[0], Z(u) - e[2]) - .0125 - .003 * runs(np.arctan2(X(u) - e[0], Z(u) - e[2]) + np.pi, 5, i) * (Y(u) < e[1] + .035), both(e[1] - Y(u), Y(u) - e[1] - .052 + .10 * (X(u) - e[0])), .004) for i, e in enumerate(ends)]))(q(p)), *AB, .0036, "C_Head", .4)
    P["fire"] = Part(lambda p: (lambda u: low(*[smin(ell(at(u, e[0], e[1] + .074, e[2]), (0, 0, 0), (.0110, .0150, .0110)), cap(at(u, *e), (0, .075, 0), (.002, .108, 0), .0085, .0012), .006) for e in ends]))(q(p)), *AB, .0034, "C_Head", .5)
    P["crystal"] = Part(lambda p: (lambda u: low(*[smin(L(at(u, x, y - .020, z)) - .0098, cap(u, (x, y, z), (x, y - .018, z), .0022, .006), .004) for x, y, z in ((.138, .040, .016), (.112, .150, .013), (.205, -.002, .032), (.180, .062, .020))]))(q(p)), *AB, .0030, "C_Head", .45)
    hull = lambda p: ell(p, h + V(0, .106, .004), (.117, .133, .133)); tilt = lambda p: Y(p) - h[1] - .142 + .10 * (Z(p) + .06); P["circlet"] = Part(lambda p: low(both(np.abs(hull(p) - .004) - .0060, np.abs(tilt(p)) - .0085), both(np.abs(hull(p) - .006) - .008, (np.abs(X(p) - h[0]) + np.abs(tilt(p) + .006)) * .707 - .013, Z(p))), h + V(-.16, .07, -.17), h + V(.16, .20, .18), .0040, "C_Head", .35)
    tail_of_hair(P, h + V(0, -.010, .092), [([(0, 0, 0), (x * .5, -.05, .045), (x, -.16, .060), (x * 1.3, -.27, .050 + z), (x * 1.0, -.37 - z, .070)], .026) for x, z in ((-.030, .0), (.002, .02), (.034, .01))]); P["tie"] = Part(lambda p: cap(p, h + V(0, -.018, .105), h + V(0, -.034, .120), .019, .019) - .002 * sin(Y(p) * 500), h + V(-.04, -.07, .07), h + V(.04, .02, .16), .0036, "C_Head", .4)
    return P
def stag_b(s, src):
    P = {}; hip, neck, h = s.at["C_Hips"][1], s.at["C_Neck"][1], V(*s.at["C_Head"]); w = hip + .035; arm = s.at["R_LowerArm"][1]
    P["shirt"] = Part(lambda p: trunk(s, p, .0085, w - .03, neck - .01 - .035 * clip(1 - np.abs(X(p)) / .06, 0, 1), .165, .0055), (-.19, w - .06, -.21), (.19, neck + .02, .19), .0056, "body")
    # a short, wide coat of a fawn's colours
    big = lambda p: .022 + .012 * clip((np.abs(X(p)) - .10) / .1, 0, 1) + .050 * clip((w + .10 - Y(p)) / .25, 0, 1) * (np.abs(X(p)) < .3); gap = lambda p: .070 + .10 * clip(neck - .30 - Y(p), 0, .3) - .20 * clip(Y(p) - neck + .13, 0, .11); drop = lambda x: .24 * clip(x - .2, 0, .3); wide = lambda x: .070 + .22 * clip(x - .14, 0, .4)
    def haori(p, o=0., t=.0075): x = np.abs(X(p)); body = smax(np.abs(s.skin(p) - big(p) - o) - t, both(w - .12 - Y(p) - 9 * (x > .28), Y(p) - neck - .035, np.where((Z(p) < 0) & (x < .3), gap(p) - x, -9.), x - .27), .006); r = np.hypot(Y(p) - arm + drop(x), Z(p) + .005) - wide(x) - o; return smin(body, smax(np.abs(r) - t, both(.165 - x, x - .455), .006), .022)
    HB = ((-.48, w - .16, -.27), (.48, neck + .06, .26)); P["haori"] = Part(haori, *HB, .0066, "coat")
    P["haori_band"] = Part(lambda p: smax(np.abs(s.skin(p) - big(p) - .004) - .0105, both(np.where(Z(p) < .02, np.abs(np.abs(X(p)) - gap(p) - .017) - .018, 9.), w - .125 - Y(p), Y(p) - neck - .030), .004), (-.21, w - .16, -.27), (.21, neck + .05, .05), .0048, "coat", .3)
    P["haori_cuff"] = Part(lambda p: (lambda x: both(np.abs(np.hypot(Y(p) - arm + drop(x), Z(p) + .005) - wide(x)) - .0115, np.abs(x - .440) - .012))(np.abs(X(p))), *HB, .0050, "coat", .3)
    rng = np.random.default_rng(4); spots = [(sin(a) * .2, y, -cos(a) * .17) for y, n, f in ((neck - .13, 9, .2), (neck - .215, 10, .5), (neck - .30, 9, .0), (w + .02, 10, .4), (w - .06, 11, .1)) for a in (np.arange(n) + f) * TAU / n + rng.uniform(-.1, .1, n)]
    def marks(p):                                 # white spots, on the body by angle and height, on the sleeves by their length
        d = np.full(p.shape[:-1], 9., np.float32); th = around(p); x = np.abs(X(p))
        for i, (cx, cy, cz) in enumerate(spots): a = np.arctan2(cx, -cz); d = np.minimum(d, np.hypot(((th - a + np.pi) % TAU - np.pi) * .17, Y(p) - cy) - (.0125 + .005 * (i % 3)) + 9 * (x > .20))
        for i, (cx, a) in enumerate(((.24, 0.), (.27, 1.3), (.29, -.9), (.33, .5), (.36, -.4), (.35, 1.9), (.39, 1.1), (.40, .1), (.31, 2.6), (.38, 2.9), (.27, -2.2))): b = np.arctan2(Z(p) + .005, Y(p) - arm + drop(x)); d = np.minimum(d, np.hypot(((b - a + np.pi) % TAU - np.pi) * wide(x), x - cx) - (.0125 + .004 * (i % 3)))
        return d
    P["spots"] = Part(lambda p: both(haori(p, 0., .0100), marks(p)), *HB, .0042, "coat", .35)
    # a wide sash with a knot, a cord with a bell
    P["obi"] = Part(lambda p: both(np.abs(s.skin(p) - .016 - .003 * sin((Y(p) + .06 * X(p)) * 200)) - .009, np.abs(Y(p) - w - .035) - .052, np.abs(X(p)) - .25), (-.22, w - .04, -.24), (.22, w + .11, .20), .0050, "C_Spine")
    kz = -s.reach(w + .03, .034); P["obi_knot"] = Part(lambda p: low(L(at(p, -.050, w + .025, kz) * V(1, 1.2, 1.2)) - .027, *[ribbon(p, [(-.050, w + .02, kz), (-.050 + x, w - .10, kz - .030), (-.050 + x * 1.5, w - .30 - l, kz - .020)], (.014, .022, .027), [(0, 0, 1)] * 2, .0055) for x, l in ((-.030, .0), (.026, .06))]), (-.15, w - .39, kz - .07), (.03, w + .07, kz + .06), .0046, "C_Hips", .3, hang=w)
    P["cord"] = Part(lambda p: both(np.abs(s.skin(p) - .016) - .0062, np.abs(np.abs(X(p)) - .62 * (Y(p) - neck + .185)) * .85 - .0062, Z(p) - .0, Y(p) - neck + .02), (-.13, neck - .22, -.23), (.13, neck, .02), .0036, "body", .4); by = neck - .205; P["bell"] = Part(lambda p: bell(at(p, 0, by, -s.reach(by, .034)), .023), (-.05, by - .05, -.26), (.05, by + .05, -.05), .0030, "C_UpperChest", .4)
    # wide trousers, bound shins, boots
    full = lambda p: .014 + .058 * (.30 + .70 * clip(X(p) / .07, 0, 1)) * (1 - .55 * clip(Z(p) / .07, 0, 1)) * (clip((hip - .10 - Y(p)) / .45, 0, 1) ** .8 - clip((.42 - Y(p)) / .07, 0, 1)); P["trousers"] = Part(lambda p: trunk(s, p, .014, hip - .14, hip + .05, .25), (-.25, hip - .17, -.23), (.25, hip + .07, .22), .0064, "skirt")
    pair(P, "trouser", lambda p: (lambda a: smax(np.abs(s.leg(p) - full(p) * (1 + .13 * sin(a * 7))) * .85 - .0065, both(.34 - Y(p), Y(p) - hip + .09), .005))(np.arctan2(X(p) - .062, Z(p))), (-.12, .32, -.24), (.28, hip - .05, .22), .0066); pair(P, "wrap", lambda p: s.on_leg(p, .010 + .0028 * sin(Y(p) * 230 + X(p) * 30), .20, .40, .0060), *LEG(.20, .40), .0048, .3)
    boots(P, s, lambda p: .235 + 0 * Y(p)); P["armwrap"] = Part(lambda p: sleeve(s, p, .007 + .0025 * sin(np.abs(X(p)) * 300 + Y(p) * 60), .455, .605, .006), (-.63, arm - .10, -.10), (.63, arm + .08, .08), .0048, "body")
    # antlers of wood with young leaves and berries, and a fawn's ears
    o = h + V(0, .170, -.010); q = lambda p: sx(p - V(h[0], 0, 0)) - V(0, *o[1:]); br = [([(.045, -.030, .0), (.072, .045, .008), (.130, .105, .012), (.152, .190, -.004)], (.0165, .0135, .0105, .0055)), ([(.076, .050, .008), (.062, .110, -.012), (.076, .160, -.030)], (.0115, .009, .0045)), ([(.112, .090, .012), (.170, .098, .020), (.215, .140, .012)], (.0110, .009, .0045)), ([(.144, .145, .004), (.112, .185, .020), (.112, .225, .022)], (.0090, .0075, .004))]; AB = (o + V(-.27, -.07, -.10), o + V(.27, .29, .10))
    P["antler"] = Part(lambda p: (lambda u: low(*[rope(u, a, r, .006) for a, r in br]) - .0012 * sin(Y(u) * 210 + X(u) * 90))(q(p)), *AB, .0040, "C_Head", .32)
    lv = [((.150, .186, -.004), (.2, .1, -1), (.5, 1, 0)), ((.150, .182, -.004), (.2, .2, -1), (-.7, .8, 0)), ((.214, .138, .012), (0, .2, -1), (1, .35, 0)), ((.210, .134, .012), (0, .2, -1), (.4, 1, 0)), ((.110, .222, .022), (0, 0, -1), (-.2, 1, 0)), ((.076, .158, -.030), (0, 0, -1), (-.6, 1, 0)), ((.128, .100, .012), (0, 0, -1), (-.3, -1, 0))]
    P["leaves"] = Part(lambda p: (lambda u: low(*[leaf(u, c, n, g, .062, .018) for c, n, g in lv]))(q(p)), *AB, .0036, "C_Head", .4); P["berries"] = Part(lambda p: (lambda u: dots(u, [(.072, .150, -.044, 1.), (.092, .146, -.038, .85), (.178, .096, .008, 1.), (.190, .108, .002, .8), (.140, .196, -.016, .8)], .0125))(q(p)), *AB, .0034, "C_Head", .45)
    def ear(p, f, g=0.): u = frame(sx(p - V(h[0], 0, 0)), V(.098, h[1] + .088, .020), (.35, .15, -1.), (1., .30, .22)); v = clip(Y(u) / .115, 0, 1); return smax(both(np.abs(X(u)) - (.034 - g) * clip(sin(np.pi * v ** .75), 0, 1) ** .8, g * .8 - Y(u), Y(u) - .115 + g) * .8, np.abs(Z(u) + f - 7 * X(u) ** 2) - .0055, .003)
    P["ear"] = Part(lambda p: ear(p, 0.), h + V(-.24, .04, -.06), h + V(.24, .19, .10), .0040, "C_Head", .35); P["ear_in"] = Part(lambda p: ear(p, -.004, .011), h + V(-.24, .04, -.06), h + V(.24, .19, .10), .0034, "C_Head", .4)
    tail_of_hair(P, h + V(0, .150, .110), [([(0, 0, 0), (x * .4, .045, .060), (x, -.03, .125), (x * 1.5, -.17, .130 + z), (x * 1.3, -.32 - z, .150 + z), (x * 1.9, -.42 - z, .190)], .030) for x, z in ((-.050, .0), (-.018, .03), (.018, .02), (.052, .0), (0., -.03))]); P["tie"] = Part(lambda p: smax(np.hypot(X(p) - h[0], (Y(p) - h[1] - .163) * .8 - (Z(p) - h[2] - .125) * .55) - .021, np.abs((Z(p) - h[2] - .122) * .8 + (Y(p) - h[1] - .160) * .55) - .013, .005), h + V(-.05, .10, .06), h + V(.05, .22, .18), .0036, "C_Head", .4)
    return P
def stag_c(s, src):
    P = {}; hip, neck, h = s.at["C_Hips"][1], s.at["C_Neck"][1], V(*s.at["C_Head"]); w = hip + .035; arm = s.at["R_LowerArm"][1]
    P["shirt"] = Part(lambda p: trunk(s, p, .0085, w - .03, neck + .004, .165, .0055), (-.19, w - .06, -.21), (.19, neck + .02, .19), .0056, "body")
    P["shirt_line"] = Part(lambda p: both(np.abs(s.skin(p) - .012) - .0068, low(*[np.abs(Y(p) - neck + .16 + .055 * k - .55 * np.abs(X(p))) - .0085 for k in range(3)]), Z(p), np.abs(X(p)) - .075), (-.10, neck - .32, -.22), (.10, neck - .05, .0), .0036, "body", .35)
    # a flight jacket, short and puffed, worn open
    puff = lambda p: .026 + .005 * (1 - cos(np.where(np.abs(X(p)) < .20, Y(p), np.abs(X(p))) * TAU / .070)) + .014 * clip((np.abs(X(p)) - .2) / .15, 0, 1); gap = lambda p: .052 + .10 * clip(Y(p) - neck + .16, 0, .1) + .10 * clip(neck - .16 - Y(p), 0, .3)
    edge = lambda p: both(w + .050 - Y(p) - 9 * (np.abs(X(p)) > .22), np.abs(X(p)) - .520, Y(p) - neck - .005 - 9 * (np.abs(X(p)) > .17), np.where((Z(p) < 0) & (np.abs(X(p)) < .2), gap(p) - np.abs(X(p)), -9.)); JB = ((-.55, w + .01, -.27), (.55, neck + .08, .25)); P["coat"] = Part(lambda p: smax(np.abs(s.skin(p) - puff(p)) - .0085, edge(p), .008), *JB, .0060, "body")
    wool = lambda p: .004 * sin(X(p) * 260 + 2 * sin(Y(p) * 190)) * sin(Y(p) * 240 + Z(p) * 170) + .003 * sin(Z(p) * 280 + X(p) * 120)
    P["fleece"] = Part(lambda p: low(both(np.abs(s.skin(p) - .036) - .015, np.abs(Y(p) - w - .055) - .022, np.abs(X(p)) - .24, np.where(Z(p) < 0, gap(p) - .004 - np.abs(X(p)), -9.)), both(np.abs(s.skin(p) - .034) - .016, np.abs(np.abs(X(p)) - .525) - .024), (lambda a, r: np.hypot((r - .102 - .018 * clip(Z(p) * 10, 0, 1)) * .95, (Y(p) - neck - .006 - .30 * (Z(p) + .02)) * .62) - .031 + 9 * (a < .50))(np.abs(around(p, .01)), np.hypot(X(p), (Z(p) - .01) * 1.05))) + wool(p), (-.57, w + .01, -.29), (.57, neck + .13, .27), .0052, "body", .3)
    P["tape"] = Part(lambda p: both(np.abs(s.skin(p) - puff(p) - .001) - .0108, edge(p), low(np.abs(np.abs(X(p)) - .335) - .014, np.abs(np.abs(X(p)) - .372) - .005)), *JB, .0044, "body", .35); P["zip"] = Part(lambda p: both(np.abs(s.skin(p) - puff(p)) - .0115, np.where(Z(p) < 0, np.abs(np.abs(X(p)) - gap(p) - .006) - .006, 9.), w + .075 - Y(p), Y(p) - neck + .03), (-.16, w + .04, -.27), (.16, neck, .0), .0038, "body", .4)
    P["emblem"] = Part(lambda p: (lambda u, v: both(np.abs(s.skin(p) - puff(p) - .002) - .0115, -Z(p), low(*[cap(np.stack([np.abs(u), v, 0 * u], -1), (*a, 0), (*b, 0), .0068) for a, b in (((.0, -.055), (.026, .0)), ((.026, .0), (.062, .032)), ((.062, .032), (.066, .078)), ((.026, .0), (.030, .055)), ((.050, .022), (.092, .038)))])))(X(p), Y(p) - neck + .17), (-.13, neck - .26, .0), (.13, neck - .06, .26), .0036, "body", .35)
    belt_(P, s, w - .005, .018); P["buckle"] = Part(lambda p: box(p, (0, w - .005, -s.reach(w - .005, .034)), (.030, .021, .007), .005), (-.05, w - .05, -.24), (.05, w + .05, -.08), .0036, "C_Hips", .4)
    slacks(P, s, .31, .010, .014); pair(P, "strap", lambda p: both(np.abs(s.leg(p) - .031) - .0060, low(np.abs(Y(p) - hip + .285 - .1 * X(p)), np.abs(Y(p) - hip + .335 - .1 * X(p))) - .009), *LEG(hip - .37, hip - .23), .0042, .35); P["pocket"] = Part(lambda p: box(turn(at(p, .176, hip - .310, -.005), 2, -.06), (0, 0, 0), (.018, .060, .048), .010), (.13, hip - .39, -.07), (.22, hip - .23, .06), .0050, "R_UpperLeg", .3)
    boots(P, s, lambda p: .33 + 0 * Y(p), lambda p: both(np.abs(s.leg(p) - .024) - .015 + wool(p), np.abs(Y(p) - .335) - .022), .012); pair(P, "boot_tape", lambda p: both(np.abs(s.leg(p) - .016) - .0080, low(*[np.abs(Y(p) - y) for y in (.19, .235, .28)]) - .0085, Z(p) - .02), *LEG(.17, .30), .0040, .35)
    P["gloves"] = Part(lambda p: sleeve(s, p, .005, .575, .640, .005), (-.69, arm - .09, -.10), (.69, arm + .07, .08), .0044, "body")
    # goggles pushed up into the hair, with antlers bent from neon tubes
    hull = lambda p: ell(p, h + V(0, .106, .006), (.119, .133, .134)); tilt = lambda p: Y(p) - h[1] - .158 + .20 * (Z(p) + .05); P["goggle_strap"] = Part(lambda p: both(np.abs(hull(p) - .003) - .0060, np.abs(tilt(p)) - .013), h + V(-.17, .09, -.17), h + V(.17, .23, .19), .0044, "C_Head", .3)
    gf = lambda p: frame(sx(p - V(h[0], 0, 0)), (.047, h[1] + .176, -.136), (.22, .42, -.90)); GB = (h + V(-.12, .11, -.20), h + V(.12, .25, -.06)); P["goggles"] = Part(lambda p: low(smax(np.abs(np.hypot(X(gf(p)), Y(gf(p)) * 1.12) - .037) - .0085, np.abs(Z(gf(p))) - .018, .005), cap(p, h + V(-.02, .176, -.146), h + V(.02, .176, -.146), .0075)), *GB, .0036, "C_Head", .35); P["goggle_glass"] = Part(lambda p: (lambda u: smax(np.hypot(X(u), Y(u) * 1.12) - .032, np.abs(Z(u) - .004) - .007, .004))(gf(p)), *GB, .0036, "C_Head", .35)
    o = h + V(0, .190, -.015); q = lambda p: sx(p - V(h[0], 0, 0)) - V(0, *o[1:]); br = [[(.072, -.040, .010), (.088, .040, .010), (.150, .085, .010), (.175, .195, .005)], [(.092, .046, .010), (.082, .105, -.008), (.100, .165, -.014)], [(.150, .088, .010), (.205, .092, .015), (.232, .140, .012)]]; AB = (o + V(-.27, -.08, -.08), o + V(.27, .23, .08))
    P["neon"] = Part(lambda p: (lambda u: low(*[rope(u, a, (.0088, .0088), .003) for a in br]))(q(p)), *AB, .0036, "C_Head", .4); P["neon_ends"] = Part(lambda p: (lambda u: low(cap(u, (.071, -.050, .010), (.077, -.012, .010), .0150, .0135), *[L(at(u, *a[-1])) - .0125 for a in br], *[L(at(u, *c)) - .0125 for c in ((.091, .044, .010), (.150, .087, .010))]))(q(p)), *AB, .0036, "C_Head", .4)
    return P

# ---- the peacock --------------------------------------------------------------------------------------------
def eye_of(r, kind):
    """The rings of a feather's eye, by the distance from its middle (1 at the outer edge)."""
    return {"rim": both(r - 1., .74 - r), "eye": both(r - .76, .42 - r), "dot": r - .44}[kind]
def peacock_a(s, src):
    P = {}; hip, neck, h = s.at["C_Hips"][1], s.at["C_Neck"][1], V(*s.at["C_Head"]); w = hip + .045; mask(P, src, s)
    P["shirt"] = Part(lambda p: trunk(s, p, .0085, w - .03, neck + .004, .165, .0055), (-.19, w - .06, -.21), (.19, neck + .02, .19), .0056, "body")
    gap = lambda p: .030 + .42 * clip(Y(p) - neck + .17, 0, .12) + .30 * clip(w + .09 - Y(p), 0, .2); c = Coat(P, s, gap, w - .02, .560, flare=.016, line=.011)
    coat_tails(P, "tail", w, tail_prof(w, .8), lambda th: hip - .62 + .56 * clip((1.9 - np.abs(th)) / 1.1, 0, 1) ** 1.3 + .10 * clip(.35 - np.abs(np.abs(th) - np.pi), 0, 1), .80, (-.33, hip - .68, -.34), (.33, w + .02, .33), folds=6)
    P["lapel"] = Part(lambda p: both(np.abs(s.skin(p) - .024) - .0080, np.where(Z(p) < 0, both(gap(p) - np.abs(X(p)), np.abs(X(p)) - gap(p) - .062 * clip((Y(p) - neck + .22) / .12, 0, 1) - .008), 9.), neck - .235 - Y(p), Y(p) - neck - .002 + .9 * clip(np.abs(X(p)) - .115, 0, 1)), (-.19, neck - .26, -.24), (.19, neck + .03, .02), .0044, "body", .3)
    P["vest"] = Part(lambda p: both(np.abs(s.skin(p) - .013) - .0062, Z(p) - .02, np.abs(X(p)) - .125, w - .07 + .30 * np.abs(np.abs(X(p)) - .035) - Y(p), Y(p) - neck + .155 - .7 * np.abs(X(p))), (-.15, w - .10, -.22), (.15, neck + .01, .04), .0050, "body"); b = [(0, y, -s.reach(y, .022), 1.) for y in np.linspace(w - .01, neck - .20, 4)]; P["buttons"] = Part(lambda p: dots(p, b, .0105), (-.03, w - .06, -.23), (.03, neck - .14, -.04), .0032, "body", .45)
    stand(P, s, r=.077, y1=.050, flare=.30, open_=.38, on="C_Neck")
    slacks(P, s, .44); boots(P, s, lambda p: .49 + .035 * cos(np.arctan2(X(p) - .058, -Z(p) + .01)), lambda p: both(np.abs(s.leg(p) - .024) - .0088, np.abs(Y(p) - .483 - .035 * cos(np.arctan2(X(p) - .058, -Z(p) + .01))) - .0095))
    P["gloves"] = Part(lambda p: sleeve(s, p, .005, .575, .640, .005), (-.69, neck - .16, -.10), (.69, neck + .02, .08), .0044, "body")
    # the wheel: feathers of leaded glass that stand behind him in a fan
    o = V(0, hip + .045, .175); n = 9; tilt = lambda a: (sin(a) * .22, .0, 1.); ang = np.linspace(-1.62, 1.62, n); long = [.56 + .13 * cos(a) for a in ang]
    def feather(p, i):
        a = ang[i]; q = at(p, *o); q = np.stack([X(q), Y(q), Z(q) - .16 * np.hypot(X(q), Y(q)) - .012 * (i % 2)], -1); u, v = X(q) * cos(a) - Y(q) * sin(a), X(q) * sin(a) + Y(q) * cos(a); k = clip(v / long[i], 0, 1.05); e_ = np.hypot(u, (v - long[i] + .092) * .90) - .078; return smin(both(np.abs(u) - .012 - .062 * clip((k - .12) / .72, 0, 1) ** .9, .03 - v, v - long[i] + .092) * .9, e_, .012), u, v, Z(q), k, np.hypot(u, (v - long[i] + .092) * .86) / .052
    def glass(p, part):
        d = np.full(p.shape[:-1], 9., np.float32)
        for i in range(n):
            f, u, v, z, k, r = feather(p, i); band = np.floor((v - .35 * np.abs(u)) / .088); seam = np.abs((v - .35 * np.abs(u)) / .088 % 1 - .5) * .088; out = r - 1.02
            if part == "lead": g = both(low(np.abs(f + .004) - .0052, both(low(np.abs(u) - .0036, .044 - seam - .0036), -out * .052 - .002, f), both(np.abs(r - 1.) * .052 - .0040, f)), np.abs(z) - .0085)
            elif part in ("rim", "eye", "dot"): g = both(eye_of(r, part) * .052, np.abs(z) - {"rim": .0066, "eye": .0072, "dot": .0080}[part], f + .004)
            else: g = both(f + .003, np.abs(z) - .0042, -out * .052, np.where((band + i) % 2 == (part == "glass_b"), -9., 9.))
            d = np.minimum(d, g)
        return d
    WB = ((-.72, hip - .16, .14), (.72, hip + .78, .36))
    for name, f_, res in (("glass_a", "glass_a", .0056), ("glass_b", "glass_b", .0056), ("lead", "lead", .0048), ("glass_rim", "rim", .0048), ("glass_eye", "eye", .0048), ("glass_dot", "dot", .0048)): P[name] = Part(lambda p, f_=f_: glass(p, f_), *WB, res, "C_Hips", .22)
    P["boss"] = Part(lambda p: low(disc(at(p, *(o + V(0, 0, -.004))), .058, .018, 2, .008), ring(at(p, *(o + V(0, 0, .010))), .050, .010), box(p, o + V(0, 0, -.035), (.035, .022, .030), .008)), o - .10, o + .10, .0046, "C_Hips", .3)
    belt_(P, s, w + .004, .018); P["buckle"] = Part(lambda p: (lambda q: both((np.abs(X(q)) + np.abs(Y(q))) * .707 - .024, np.abs(Z(q)) - .008))(at(p, 0, w + .004, -s.reach(w + .004, .036))), (-.05, w - .05, -.24), (.05, w + .06, -.08), .0034, "C_Hips", .4)
    crest(P, h, 3); return P
def crest(P, h, n, spread=.42, l=.135, back=.55):
    """Thin plumes on the crown, each with a small eye."""
    root = h + V(0, .212, .030); ds = [V(sin(a), cos(a) * .92, back * (.6 + .4 * cos(a))) for a in (np.linspace(-spread, spread, n))]; tips = [root + d / L(d) * l * (1. + .12 * (abs(i - (n - 1) / 2) < .6)) for i, d in enumerate(ds)]; CB = (root + V(-.16, -.05, -.05), root + V(.16, .22, .20))
    P["crest"] = Part(lambda p: low(*[cap(p, root - V(0, .02, 0), t, .0050, .0034) for t in tips]), *CB, .0034, "C_Head", .4)
    drop = lambda p, k, z: low(*[(lambda q: both(np.hypot(X(q), (Y(q) - .010) * .74) - k, np.abs(Z(q)) - z))(frame(p, t, (0, .3, -1.), t - root)) for t in tips]); P["crest_eye"] = Part(lambda p: drop(p, .0225, .0045), *CB, .0034, "C_Head", .45); P["crest_dot"] = Part(lambda p: drop(p, .0115, .0075), *CB, .0030, "C_Head", .45)
def peacock_b(s, src):
    P = {}; hip, neck, h = s.at["C_Hips"][1], s.at["C_Neck"][1], V(*s.at["C_Head"]); w = hip + .045; arm = s.at["R_LowerArm"][1]; mask(P, src, s)
    # a sleeveless wrap that closes on one side, over a tight dark shirt
    P["shirt"] = Part(lambda p: low(trunk(s, p, .0075, w - .03, neck + .006, .178, .0055)), (-.21, w - .06, -.21), (.21, neck + .02, .19), .0056, "body")
    over = lambda p: (Y(p) - neck + .10) * .80 + X(p) * .60; tunic = lambda p, o, t: both(np.abs(s.skin(p) - o) - t, w - .02 - Y(p), Y(p) - neck + .005, np.abs(X(p)) - .152 - .25 * clip(neck - .10 - Y(p), 0, .1), np.where((Z(p) < 0), over(p) - .02, -9.)); TB = ((-.22, w - .05, -.23), (.22, neck + .02, .21)); P["tunic"] = Part(lambda p: smax(tunic(p, .018, .0075), -9. + 0 * X(p), .003), *TB, .0052, "body"); P["tunic_line"] = Part(lambda p: both(tunic(p, .019, .0105), np.where(Z(p) < 0, low(np.abs(over(p) - .008) - .011, np.abs(np.abs(X(p)) - .143 - .25 * clip(neck - .10 - Y(p), 0, .1)) - .008), np.abs(np.abs(X(p)) - .143 - .25 * clip(neck - .10 - Y(p), 0, .1)) - .008)), *TB, .0042, "body", .32)
    f = lambda p: tails(p, w, tail_prof(w, .75), lambda th: hip - .40 + .30 * np.abs((np.abs(th) - .0) / (np.pi / 2) % 1 - .5) * 2 * (np.abs(th) > .3), -9., 8, .03); slit = lambda p: .02 + .10 * clip(w - Y(p), 0, 1) - np.abs(np.abs(around(p)) - 1.45) * .19
    SB = ((-.30, hip - .46, -.30), (.30, w + .02, .30)); P["skirt"] = Part(lambda p: both(f(p)[0], slit(p)), *SB, .0060, "skirt", .25, hang=w - .10); P["skirt_line"] = Part(lambda p: (lambda g: both(np.abs(g[1]) * .9 - .0092, low(np.abs(g[3] + .014) - .009, np.abs(slit(p) + .012) - .007), g[3], slit(p)))(f(p)), *SB, .0046, "skirt", .3, hang=w - .10)
    P["obi"] = Part(lambda p: both(np.abs(s.skin(p) - .028 - .0025 * sin((Y(p) + .05 * X(p)) * 210)) - .009, np.abs(Y(p) - w - .022) - .042, np.abs(X(p)) - .26), (-.24, w - .05, -.25), (.24, w + .09, .22), .0050, "C_Spine"); P["obi_cord"] = Part(lambda p: low(both(np.abs(s.skin(p) - .042) - .0065, np.abs(Y(p) - w - .022) - .0065, np.abs(X(p)) - .27), disc(at(p, .03, w + .022, -s.reach(w + .022, .050)), .022, .008)), (-.26, w - .02, -.27), (.26, w + .06, .24), .0040, "C_Spine", .35)
    # the scarf: two long ends that finish as feathers with an eye
    P["scarf"] = Part(lambda p: smin(np.hypot((np.hypot(X(p) / .098, (Z(p) - .004) / .096) - 1) * .096, (Y(p) - neck - .004 - .12 * (Z(p) + .02)) * .62) - .029 - .004 * sin(around(p) * 6 + Y(p) * 70), L(at(p, .050, neck - .012, .100)) - .030, .02), (-.17, neck - .09, -.17), (.17, neck + .10, .17), .0052, "C_UpperChest")
    z0 = .108; ends = [[(.050, neck - .012, z0), (.10, neck + .010, z0 + .09), (.17, neck - .10, z0 + .17), (.20, neck - .28, z0 + .21), (.29, neck - .44, z0 + .29), (.33, neck - .64, z0 + .33)], [(.045, neck - .020, z0), (.03, neck - .04, z0 + .09), (.04, neck - .19, z0 + .15), (.00, neck - .39, z0 + .19), (.03, neck - .57, z0 + .27), (-.02, neck - .77, z0 + .30)]]; wide = (.016, .034, .040, .040, .062, .004); look = [(0, 1, .4), (.1, .6, 1), (.2, .3, 1), (.3, .2, 1), (.2, .2, 1), (.2, .1, 1)]; EB = ((-.12, neck - .82, .06), (.42, neck + .06, .50)); P["scarf_end"] = Part(lambda p: low(*[ribbon(p, e, wide, look, .0045) for e in ends]), *EB, .0054, "C_UpperChest", .3, hang=neck)
    def eyes(p, part, t): return low(*[(lambda q: both(eye_of(np.hypot(X(q), Y(q) * .72) / .044, part) * .044, np.abs(ribbon(p, e, wide, look, .0)) - t))(frame(p, V(*e[4]) * .62 + V(*e[5]) * .38 + V(0, .015, 0), (.2, .15, 1.), V(*e[4]) - V(*e[5]))) for e in ends])
    for k, t in (("rim", .0072), ("eye", .0072), ("dot", .0084)): P["scarf_" + k] = Part(lambda p, k=k, t=t: eyes(p, k, t), *EB, .0040, "C_UpperChest", .35, hang=neck)
    P["armlet"] = Part(lambda p: sleeve(s, p, .0065, .350, .600, .0052), (-.63, arm - .10, -.10), (.63, arm + .10, .10), .0050, "body"); P["guard"] = Part(lambda p: smax(np.abs(s.skin(p) - .017) - .0060, both(np.abs(np.abs(X(p)) - .490) - .068, arm - .012 - Y(p) + .4 * np.abs(np.abs(X(p)) - .49)), .004), (-.60, arm - .05, -.12), (.60, arm + .10, .10), .0044, "body", .3); P["guard_line"] = Part(lambda p: both(np.abs(s.skin(p) - .016) - .0085, low(np.abs(np.abs(X(p)) - .425), np.abs(np.abs(X(p)) - .555)) - .0065), (-.60, arm - .10, -.12), (.60, arm + .10, .10), .0040, "body", .35)
    slacks(P, s, .47, .009, .006); pair(P, "wrap", lambda p: s.on_leg(p, .012 + .0028 * sin(Y(p) * 220 + X(p) * 40), .24, .50, .0060), *LEG(.24, .50), .0048, .3); boots(P, s, lambda p: .27 + 0 * Y(p))
    tail_of_hair(P, h + V(0, .150, .100), [([(0, 0, 0), (x * .4, .055, .055), (x, .0, .130), (x * 1.6, -.15, .150 + z), (x * 1.4, -.31 - z, .165 + z), (x * 2.1, -.45 - z, .210)], .027) for x, z in ((-.050, .0), (-.018, .03), (.020, .01), (.052, .02), (0., -.03))]); P["tie"] = Part(lambda p: smax(np.hypot(X(p) - h[0], (Y(p) - h[1] - .163) * .8 - (Z(p) - h[2] - .115) * .55) - .021, np.abs((Z(p) - h[2] - .112) * .8 + (Y(p) - h[1] - .160) * .55) - .013, .005), h + V(-.05, .10, .05), h + V(.05, .22, .17), .0036, "C_Head", .4)
    return P
def peacock_c(s, src):
    P = {}; hip, neck, h = s.at["C_Hips"][1], s.at["C_Neck"][1], V(*s.at["C_Head"]); w = hip + .035; mask(P, src, s)
    P["shirt"] = Part(lambda p: trunk(s, p, .0085, w - .03, neck + .004, .165, .0055), (-.19, w - .06, -.21), (.19, neck + .02, .19), .0056, "body")
    gap = lambda p: .018 + .40 * clip(Y(p) - neck + .20, 0, .14); Coat(P, s, gap, w - .02, .555, flare=.034, line=.009); coat_tails(P, "tail", w, tail_prof(w, .85), points(4, hip - .80, .16), .36, (-.35, hip - .86, -.35), (.35, w + .02, .35), folds=6)
    stand(P, s, r=.080, y1=.066, flare=.45, open_=.48)
    P["sash"] = Part(lambda p: both(np.abs(s.skin(p) - .024 - .0025 * sin((Y(p) + .05 * X(p)) * 200)) - .009, np.abs(Y(p) - w - .022) - .036, np.abs(X(p)) - .26), (-.24, w - .04, -.25), (.24, w + .08, .22), .0050, "C_Spine"); gy = w + .022; gz = -s.reach(gy, .044); P["gem_rim"] = Part(lambda p: low(ring(at(p, 0, gy, gz), .025, .0065), ring(at(p, 0, neck - .075, -s.reach(neck - .075, .030)), .021, .0060)), (-.05, gy - .05, -.26), (.05, neck - .02, -.04), .0032, lambda v: {"C_Spine": (v[:, 1] < neck - .2) * 1., "C_UpperChest": (v[:, 1] >= neck - .2) * 1.}, .4); P["gem"] = Part(lambda p: low(ell(p, (0, gy, gz), (.022, .022, .013)), ell(p, (0, neck - .075, -s.reach(neck - .075, .030)), (.018, .018, .011))), (-.05, gy - .05, -.26), (.05, neck - .02, -.04), .0034, lambda v: {"C_Spine": (v[:, 1] < neck - .2) * 1., "C_UpperChest": (v[:, 1] >= neck - .2) * 1.}, .4)
    slacks(P, s, .41); boots(P, s, lambda p: .46 + .03 * cos(np.arctan2(X(p) - .058, -Z(p) + .01)), lambda p: both(np.abs(s.leg(p) - .024) - .0088, np.abs(Y(p) - .453 - .03 * cos(np.arctan2(X(p) - .058, -Z(p) + .01))) - .0095)); P["gloves"] = Part(lambda p: sleeve(s, p, .005, .575, .640, .005), (-.69, neck - .16, -.10), (.69, neck + .02, .08), .0044, "body")
    # a short mantle of overlapping feathers on the shoulders, longer on his left, and long plumes with an eye behind
    r_ = lambda p: np.sqrt(X(p) ** 2 + ((neck + .02 - Y(p)) * .95) ** 2 + (Z(p) * .3) ** 2); full = lambda p: .235 + .10 * clip(-X(p) * 4, 0, 1)
    def scale(p):                                 # rows of rounded feathers: (how far down its row, distance to its edge)
        th = around(p) + np.pi; best = np.full(p.shape[:-1], 9., np.float32); lift = np.zeros(p.shape[:-1], np.float32); row = .062; k = r_(p) / row; i = np.floor(k); d = np.full(p.shape[:-1], 9., np.float32)
        for j in (0, 1): m = i - j; n = 16; u = ((th * n / TAU + .5 * (m % 2)) % 1 - .5) * TAU / n * np.maximum(r_(p), .05); t = (k - m) * row; e = both(np.abs(u) - .032 * np.sqrt(clip(1.75 - t / row, 0, 1)), t - row * 1.72 + 6 * u * u); hit = (e < 0) & (best > 0); lift = np.where(hit, t / row, lift); d = np.where(hit, e, d); best = np.where(hit, e, best)
        return lift, d
    def mantle(p, o=.026): lift, e = scale(p); return smax((np.abs(s.skin(p) - o - .008 * lift) - .0085) * .8, both(r_(p) - full(p) - .022 * np.abs(sin((around(p) + np.pi) * 8)), .068 - np.hypot(X(p), Z(p) - .008), Y(p) - neck - .03), .004)
    MB = ((-.38, neck - .40, -.29), (.30, neck + .06, .28)); P["feathers"] = Part(mantle, *MB, .0050, "body", .3); P["feather_line"] = Part(lambda p: (lambda l: both(np.abs(s.skin(p) - .026 - .008 * l[0]) - .0135, np.abs(l[1] + .003) - .0036, r_(p) - full(p) - .01, .085 - np.hypot(X(p), Z(p) - .008), Y(p) - neck - .02))(scale(p)), *MB, .0040, "body", .35)
    o = [(-.13, .60, 0.), (.13, .60, 0.), (-.065, .74, .016), (.065, .74, .016), (0., .86, .032)]
    def plume(p, i, g=0.): x0, l, z0 = o[i]; t = clip(neck - .10 - Y(p), 0, 1.2); k = clip(t / l, 0, 1.2); u = X(p) - x0 * (1 + 1.1 * t); f = smin(both(np.abs(u) - .026 - .030 * k, t - l + .085, Y(p) - neck + .10) * .8, np.hypot(u, (t - l + .085) * .80) - .066, .02); return f - g, np.abs(Z(p) - .150 - z0 - .19 * t + 1.1 * X(p) ** 2 * clip(1 - t, .3, 1)) * .95, u, np.hypot(u, (t - l + .085) * .74) / .040, k
    PB = ((-.38, neck - 1.0, .06), (.38, neck - .06, .46)); P["plume"] = Part(lambda p: low(*[smax(f, z - .0065, .003) for f, z, *_ in [plume(p, i) for i in range(5)]]), *PB, .0056, "C_UpperChest", .25, hang=neck - .14)
    P["plume_line"] = Part(lambda p: low(*[both(low(np.abs(f + .006) - .0050, both(np.abs(u) - .0036, k - .80)), f, z - .0098) for f, z, u, r, k in [plume(p, i) for i in range(5)]]), *PB, .0044, "C_UpperChest", .3, hang=neck - .14)
    for name in ("rim", "eye", "dot"): P["plume_" + name] = Part(lambda p, name=name: low(*[both(eye_of(r, name) * .040, f, z - .0104 - .001 * (name == "dot")) for f, z, u, r, k in [plume(p, i) for i in range(5)]]), *PB, .0042, "C_UpperChest", .35, hang=neck - .14)
    crest(P, h, 5, .75, .115)
    # hair that falls to the middle of the back
    P["locks"] = Part(lambda p: low(*[strand(p, [h + V(x * .60, .060, .060 - abs(x) * .35), h + V(x * 1.02, -.03, .092 - abs(x) * .55), h + V(x * 1.35, -.15, .150 - abs(x) * .30 + z), h + V(x * 1.45, -.28, .185 - abs(x) * .2 + z), h + V(x * 1.5 + .01, -.42 - z * 2, .200 + z)], (.018, .024, .025, .020, .002), (.012, .013, .012, .010, .002), [(x * 3, .2, 1)] * 2) for x, z in ((-.092, .0), (-.062, .012), (-.030, .0), (.0, .014), (.030, .0), (.062, .012), (.092, .0))]), h + V(-.19, -.52, -.04), h + V(.19, .11, .26), .0042, "C_Head", .3, hang=float(h[1]) - .12)
    return P

off = ("Tops", "Bottoms", "Shoes", "AccessoryNeck"); bare = lambda y, x=0.: rule(off, legs=lambda c: (c[:, 1] > y) & ~((np.abs(c[:, 0]) > .19) & (np.abs(c[:, 0]) < x)))
CAST = {"stag_a": ("Sakurada_Fumiriya", stag_a, bare(.35, .52), ((110, 44, 10), (255, 206, 96))), "stag_b": ("Sakurada_Fumiriya", stag_b, bare(.30), ((40, 60, 20), (190, 230, 110))), "stag_c": ("Sakurada_Fumiriya", stag_c, bare(.28, .52), ((96, 10, 50), (255, 130, 180))),
        "peacock_a": ("HairSample_Male", peacock_a, bare(.35, .54), ((80, 48, 8), (255, 224, 110))), "peacock_b": ("HairSample_Male", peacock_b, bare(.25), ((6, 74, 80), (120, 255, 236))), "peacock_c": ("Sakurada_Fumiriya", peacock_c, bare(.35, .53), ((10, 70, 110), (140, 240, 255)))}
if __name__ == "__main__":
    folder = pathlib.Path(sys.argv[1])
    T.CAST.update({n: (sample, "HairSample_Male", functools.partial(f, src=folder / f"{sample}.vrm"), keep, eyes, off) for n, (sample, f, keep, eyes) in CAST.items()}); T.main(folder, sys.argv[2:] or list(CAST))

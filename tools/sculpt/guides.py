"""The two guides of the last stories: the saviour (a new world, against Pranto) and the small fairy (no world at all, with Ocaso).

The owner asked for both on 27 December 2026: the saviour is a being of the fourth dimension in a human shape, the fairy comes from
outside this dimension. How they look is Claude's pick and waits for the owner's yes; the game does not use them yet.

saviour  a calm wanderer with parts missing where he does not cross our space: his forearms, the hem of his coat. A cube of the
         fourth dimension turns behind his head, and another morning shines through the inside of his coat
fairy    as long as a forearm, dressed in petals; her wings are tears in the world through which the universe of Ocaso shows

Usage: python tools/sculpt/guides.py <folder with the samples> [names]. Needs what trainers.py needs.
Colours are in godot/showcase/guides.gd.
"""
import itertools
import trainers as T
from trainers import *
from act2_trainers import sizes, off
from anime_hair import TAU
from wild_raiders import Coat, belt_, boots, slacks, stand
from ascendants import surf
from restorers import Cape, bald, FOLDER
from raiders import hair as raiders_hair

CORNERS = np.array(list(itertools.product((-1, 1), repeat=4)), float)
EDGES = [(i, j) for i in range(16) for j in range(i + 1, 16) if np.abs(CORNERS[i] - CORNERS[j]).sum() == 2]
def least(p, shapes, each):
    """The nearest of many shapes, worked out one after the other to spare memory."""
    d = np.full(p.shape[:-1], 9., np.float32)
    for a in shapes: d = np.minimum(d, each(p, a))
    return d
def box(p, c, r, a=0.): q = turn(turn(at(p, *c), 1, a), 0, a * .7); return both(np.abs(X(q)) - r, np.abs(Y(q)) - r, np.abs(Z(q)) - r)
def tesseract(P, c, r, on, t=.0052):
    """A cube of four dimensions as it looks from three: a cube in a cube, joined at the corners."""
    c = V(*c); q = CORNERS[:, :3] * (r * np.where(CORNERS[:, 3:] > 0, 1., .46)); a, b = .62, .50; q = q @ np.array([[cos(a), 0, sin(a)], [0, 1, 0], [-sin(a), 0, cos(a)]]) @ np.array([[1, 0, 0], [0, cos(b), -sin(b)], [0, sin(b), cos(b)]]); q = (q + c).astype(np.float32); B = (c - r * 1.8, c + r * 1.8)
    P["cube"] = Part(lambda p: least(p, EDGES, lambda p, e: cap(p, q[e[0]], q[e[1]], t, t)), *B, .0040, on, .3)
    P["cube_node"] = Part(lambda p: least(p, q, lambda p, v: L(p - v) - t * 2.3), *B, .0040, on, .35)
def sigil(r):
    """The same cube seen along its longest line: a star of eight points. Gives its lines as pairs of points."""
    k = np.arange(4) * np.pi / 4; q = CORNERS @ np.stack([cos(k + np.pi / 8), sin(k + np.pi / 8)], 1); q *= r / np.abs(q).max(); return [(q[i], q[j]) for i, j in EDGES]
def line2(x, y, a, b, w): d = b - a; t = clip(((x - a[0]) * d[0] + (y - a[1]) * d[1]) / (d @ d), 0, 1); return np.hypot(x - a[0] - d[0] * t, y - a[1] - d[1] * t) - w

def steps(y, tall, n=26, seed=4):
    """A hem that breaks off in blocks."""
    k = np.random.default_rng(seed).random(n); return lambda th: y + tall * np.round(k[(np.floor((th / TAU + .5) * n).astype(int)) % n] * 4) / 4

def saviour(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .055; cut = .455
    slacks(P, s, .10); boots(P, s, lambda p: .30 + 0 * Y(p)); T_ = lambda p: trunk(s, p, .0085, w - .05, neck + .035, .17, .0055); P["shirt"] = Part(T_, (-.21, w - .1, -.22), (.21, neck + .08, .20), .0056, "body")
    Coat(P, s, lambda p: .030 + .075 * clip((Y(p) - w) / (neck - w), 0, 1) ** 1.3, w - .010, cut, out=.018, flare=.010, line=.006); stand(P, s, open_=.62, y1=.085, r=.072, flare=.45, on="C_UpperChest"); belt_(P, s, w - .005, .017, .030)
    prof = [(w, .176, .154), (w - .10, .202, .182), (w - .34, .242, .240), (w - .85, .315, .345)]; hem = steps(.16, .20); B = ((-.40, .08, -.40), (.40, w + .02, .41)); f = lambda p: T.tails(p, w, prof, hem, .32, folds=6, deep=.03)
    P["tail"] = Part(lambda p: f(p)[0], *B, .0062, "skirt", .25, hang=w - .12); P["lining"] = Part(lambda p: (lambda g: both(np.abs(g[1] + .0100) * .9 - .0042, g[3] + .006, Y(p) - w + .02))(f(p)), *B, .0062, "skirt", .25, hang=w - .12)
    P["tail_line"] = Part(lambda p: (lambda g: both(np.abs(g[1]) * .9 - .0092, np.abs(g[3] + .008) - .0050, Y(p) - w + .004))(f(p)), *B, .0048, "skirt", .3, hang=w - .12)
    # what has come off the hem and has not fallen
    R = np.random.default_rng(12); bits = [(a := R.uniform(.5, TAU - .5), y := R.uniform(.03, .30), V(np.sin(a) * (.33 + .10 * R.random()), y, -cos(a) * (.35 + .10 * R.random())), R.uniform(.010, .024), R.random() * 3) for _ in range(26)]
    BB = ((-.52, -.02, -.52), (.52, .36, .52)); P["bit"] = Part(lambda p: least(p, bits[::2], lambda p, b: box(p, b[2], b[3], b[4])), *BB, .0050, "skirt", .4); P["bit_light"] = Part(lambda p: least(p, bits[1::2], lambda p, b: box(p, b[2], b[3] * .7, b[4])), *BB, .0050, "skirt", .4)
    # the arms: they stop, and the hands go on further out. The cuts shine
    a = s.at["R_LowerArm"]; H = s.at["R_Hand"]; cy = lambda x: a + (H - a) * (x - a[0]) / (H[0] - a[0]); XB = ((-.66, arm - .10, -.10), (.66, arm + .10, .10))
    def slab(x0, x1, r, t): c = cy((x0 + x1) / 2); return lambda p: (lambda k: both(x0 - np.abs(X(p)), np.abs(X(p)) - x1, r - k if t else k - r))(np.hypot(Y(p) - c[1], Z(p) - c[2]))
    g0, g1 = slab(cut - .012, cut - .004, .040, 0), slab(.533, .541, .033, 0); P["cut_light"] = Part(lambda p: low(g0(p), g1(p)), *XB, .0036, "body", .4)
    P["cuff"] = Part(lambda p: (lambda k: both(np.abs(k - .0365) - .0050, .536 - np.abs(X(p)), np.abs(X(p)) - .590))(np.hypot(Y(p) - cy(.56)[1], Z(p) - cy(.56)[2])), *XB, .0042, "body", .3)
    thin_ = [slab(x, x + .0045, r, 0) for x, r in ((.474, .037), (.494, .033), (.514, .030))]; P["slice"] = Part(lambda p: low(*[both(t(p), .72 * r - np.hypot(Y(p) - arm, Z(p) - H[2])) for t, r in zip(thin_, (.037, .033, .030))]), *XB, .0034, "body", .4)
    # on the back: a window into the other morning, and the cube seen from its corner
    C = Cape(P, s, hip - .22, .150, .085, out=.140, back=.10, folds=24., deep=.008, bow=1.6, inner=(.0110, .0040)); o = V(0, arm - .235); lines = sigil(.118); flat = lambda p: np.abs((Z(p) - C.z(p)) * .82 - .0085); SB = ((-.17, arm - .40, .05), (.17, arm - .07, .30))
    P["window"] = Part(lambda p: both(flat(p) - .0036, np.hypot(X(p) - o[0], Y(p) - o[1]) - .137), *SB, .0050, C.on, .3, hang=C.hang); P["sigil"] = Part(lambda p: both(flat(p) - .0062, low(least(p, lines, lambda p, e: line2(X(p) - o[0], Y(p) - o[1], e[0], e[1], .0021)), np.abs(np.hypot(X(p) - o[0], Y(p) - o[1]) - .137) - .0052)), *SB, .0034, C.on, .4, hang=C.hang)
    c = surf(s, 0, neck - .165, .026); P["clasp"] = Part(lambda p: low(cap(p, c + V(-.050, 0, .004), c + V(.050, 0, .004), .0045, .0045), box(p, c, .017, .78)), c - .09, c + .09, .0032, "C_UpperChest", .4)
    tesseract(P, h + V(0, .150, .270), .150, "C_UpperChest")
    sample = FOLDER / "Sakurada_Fumiriya.vrm"; wide = ((1.03, 1.02, 1.04), (0, .002, -.001)); P["fringe"] = T.Ready(raiders_hair(sample, h, ("HairBack_00_HAIR",), lambda k, v: k != 82)(*wide), "C_Head")      # without the lock that stands up in front
    P["nape"] = T.Ready(raiders_hair(sample, h, ("_01", "_02", "_03"))(*wide), "C_Head"); return P

# ---- the fairy ----------------------------------------------------------------------------------------
WINGS = [((.050, .015), (.250, .235), (.450, .500), .035, .165), ((.050, -.020), (.215, -.080), (.330, -.300), .030, .115)]      # root, middle, tip (from between the shoulders), and how wide
def wing(p, y0, grow=0.):
    """The distance to the edge of the tears, seen from behind."""
    x, y = np.abs(X(p)), Y(p) - y0; sx = np.sign(X(p)); d = np.full(x.shape, 9., np.float32)
    for k, (a, m, b, r0, r1) in enumerate(WINGS):
        q = curve([(*a, 0), (*m, 0), (*b, 0)], 8)[:, :2]; R = np.interp(np.linspace(0, 1, len(q)), (0, .35, .62, .85, 1), (r0, r1 * .72, r1, r1 * .58, .010)); d = np.minimum(d, low(*[line2(x, y, q[i], q[i + 1], (R[i] + R[i + 1]) / 2) for i in range(len(q) - 1)]))
    t = np.arctan2(y, x) * 9 + np.hypot(x, y) * 14 + sx * .4; tear = np.abs((t / 1.35) % 1 - .5) * .042 + np.abs((t * 1.17 + .3) % 1 - .5) * .020; return (d + tear * clip(np.hypot(x, y) * 5 - .3, 0, 1) - .012 - grow) * .72
class Grown:
    """A small body seen as if it were 1 / k as large, so that clothes can be cut in the measures of a larger one."""
    def __init__(self, s, k): self.s, self.k, self.at = s, k, {n: v / k for n, v in s.at.items()}
    def skin(self, p): return self.s.skin(p * self.k) / self.k
    def leg(self, p): return self.s.leg(p * self.k) / self.k
    def reach(self, y, out): return self.s.reach(y * self.k, out * self.k) / self.k
    def layer(self, p, out, t=.006): return np.abs(self.skin(p) - out) - t
    def on_leg(self, p, out, y0, y1, t=.006): return smax(np.abs(self.leg(p) - out) - t, both(y0 - Y(p), Y(p) - y1), .004)
def shrink(P, k):
    for a in P.values(): a.f, a.lo, a.hi, a.h, a.hang = (lambda p, f=a.f: f(p / np.float32(k)) * k), V(*a.lo) * k, V(*a.hi) * k, a.h * k, a.hang if a.hang is None else a.hang * k
CHILD = .83
def fairy(small):
    s = Grown(small, CHILD)
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .095
    # arms and legs of night
    pair(P, "leg", lambda p: s.on_leg(p, .0060, .17, hip - .10), *T.LEG(.17, hip - .10), .0060); boots(P, s, lambda p: .22 + .05 * np.abs(sin(np.arctan2(X(p) - s.at["R_Foot"][0], -Z(p)) * 2.5)))
    P["sleeve"] = Part(lambda p: T.sleeve(s, p, .0060, .26, .585, .0050), (-.62, arm - .10, -.12), (.62, arm + .10, .10), .0048, "body")
    # a flower turned over: three rounds of petals
    fx = float(s.reach(w, .010)); neck_ = neck - .012; bust = [(neck_, .062, .060), (neck_ - .035, .100, .082), (neck_ - .080, .136, .112), (neck_ - .150, .146, .134), (w + .06, .138, .128), (w - .02, fx + .012, fx + .004)]      # a loose blouse, wider than the body
    P["coat"] = Part(lambda p: T.shell(p, neck_, w - .02, bust, 9, .015, hem=.0)[0], (-.20, w - .05, -.20), (.20, neck + .02, .20), .0054, "body", .25)
    P["puff"] = Part(lambda p: (lambda q: smin(ell(q, (.185, arm - .012, .004), (.076, .074, .074)), ell(q, (.135, arm - .020, .004), (.050, .070, .070)), .02) + .0030 * sin(np.arctan2(Y(q) - arm, Z(q)) * 9))(np.stack([np.abs(X(p)), Y(p), Z(p)], -1)), (-.29, arm - .12, -.11), (.29, arm + .10, .12), .0050, "body", .25)
    for name, top, n, y, tall, f, turn_ in (("petal_a", w + .012, 7, w - .235, .13, 1.0, 0.), ("petal_b", w - .010, 7, w - .315, .13, .95, .5), ("petal_c", w - .030, 9, w - .385, .11, .88, .25)):
        prof = [(top, fx + .010, fx + .002), (top - .06, (fx + .055) * f, (fx + .045) * f), (top - .16, (fx + .125) * f, (fx + .115) * f), (top - .40, (fx + .185) * f, (fx + .180) * f)]; B = ((-.36, y - .05, -.36), (.36, top + .02, .36))
        def sheet(p, prof=prof, top=top, n=n, y=y, tall=tall, turn_=turn_): 
            u = ((around(p, -.008) / TAU * n + turn_) % 1 - .5) * 2; g = T.tails(p, top, prof, lambda th: 0 * th - 1., -9., folds=n, deep=.02)[1]; k = 1 - np.abs(u); return g - .012 * k, y + tall * (1 - np.sqrt(np.maximum(1 - u ** 2, 0))) * 1.15 - Y(p), u, top
        P[name] = Part(lambda p, q=sheet: (lambda g: smax(np.abs(g[0]) * .85 - .0060, both(g[1], Y(p) - g[3]), .004))(q(p)), *B, .0058, "skirt", .25, hang=top - .06); P[name + "_line"] = Part(lambda p, q=sheet: (lambda g: both(np.abs(g[0]) * .85 - .0088, np.abs(g[1] + .010) - .0060, Y(p) - g[3]))(q(p)), *B, .0046, "skirt", .3, hang=top - .06)
    P["sash"] = Part(lambda p: T.shell(p, w + .026, w - .008, [(w + .026, fx + .024, fx + .016), (w - .008, fx + .026, fx + .018)], 5, 0., .0075, 0.)[0], (-.24, w - .05, -.24), (.24, w + .06, .24), .0048, "C_Hips", .3)
    # the ruff: small petals round the neck
    n0 = s.at["C_Neck"]; ruff = [(a, V(np.sin(a) * .120, -.030, -cos(a) * .105)) for a in np.arange(9) * TAU / 9 + .35]
    def leaf(p, e): a, to = e; n = V(np.sin(a) * .8, 1.1, -cos(a) * .8); q = frame(p, V(n0[0], n0[1] - .012, n0[2]) + V(np.sin(a), 0, -cos(a)) * .092 + V(0, -.004, 0), n / L(n)); return ell(q, (0, 0, 0), (.050, .064, .0115))
    P["ruff"] = Part(lambda p: least(p, ruff, leaf), V(*n0) - V(.22, .16, .22), V(*n0) + V(.22, .09, .22), .0044, "C_UpperChest", .3)
    # the wings: tears in the world, with light at their edges, and pieces that broke out of it
    y0 = arm - .03; z = lambda p: .165 + .22 * np.abs(X(p)) - .10 * np.abs(X(p)) ** 2; B = ((-.66, y0 - .46, .10), (.66, y0 + .66, .36)); fl = lambda p: np.abs(Z(p) - z(p)) * .95
    P["wing"] = Part(lambda p: both(fl(p) - .0040, wing(p, y0) + .003), *B, .0058, "C_UpperChest", .3); P["wing_rim"] = Part(lambda p: both(fl(p) - .0066, np.abs(wing(p, y0) + .003) - .0052), *B, .0046, "C_UpperChest", .35)
    G = np.random.default_rng(6); shards = [(V(sx * x, y0 + y, 0), G.uniform(.010, .022), G.random() * 3) for x, y in ((.56, .36), (.52, .52), (.40, .62), (.60, .25), (.42, -.12), (.46, -.26), (.36, -.38), (.24, .50)) for sx in (-1, 1)]
    P["shard"] = Part(lambda p: both(fl(p) - .0050, least(p, shards, lambda p, e: (lambda q: both(-Y(q) - e[1] * .6, .86 * np.abs(X(q)) * 1.5 + .5 * Y(q) - e[1] * .7))(turn(p - e[0] - V(0, 0, 1) * Z(p)[..., None], 2, e[2])))), *B, .0044, "C_UpperChest", .45)
    shrink(P, CHILD); h = V(*small.at["C_Head"])
    # feelers with a drop of light, and a sun that is setting. The hair is that of the sample, with longer locks before the ears and down the back
    P["strands"] = T.Ready(raiders_hair(FOLDER / "Sendagaya_Shino.vrm", h, ("_02", "HairBack_00_HAIR"), lambda k, v: k in (12, 14, 16, *range(19, 30)))((1.12, 1.0, 1.10), (0, -.004, .002)), "C_Head")
    top = h + V(0, .205, -.045)
    feel = [[top + V(x * .030, -.012, 0), top + V(x * .055, .085, -.010), top + V(x * .105, .150, -.045), top + V(x * .165, .150, -.085)] for x in (-1, 1)]; FB = (top + V(-.21, -.04, -.14), top + V(.21, .20, .05)); P["feeler"] = Part(lambda p: low(*[rope(p, f, (.0062, .0045, .0040, .0036)) for f in feel]), *FB, .0036, "C_Head", .4); P["feeler_light"] = Part(lambda p: low(*[L(p - f[-1]) - .0165 for f in feel]), *FB, .0040, "C_Head", .4)
    c = h + V(.082, .146, -.074); n = V(.66, .36, -.66); n /= L(n); q = lambda p: frame(p, c, n); SB = (c - .11, c + .11)
    P["sun"] = Part(lambda p: (lambda a: both(np.hypot(X(a), Y(a)) - .034, np.abs(Z(a)) - .008, -Y(a)))(q(p)), *SB, .0032, "C_Head", .4); P["sun_ray"] = Part(lambda p: (lambda a: low(both(np.abs(Y(a) + .007) - .0045, np.abs(X(a)) - .056, np.abs(Z(a)) - .009), *[cap(a, V(np.sin(k) * .045, cos(k) * .045, 0), V(np.sin(k) * .062, cos(k) * .062, 0), .0048, .0030) for k in np.linspace(-1.25, 1.25, 5)]))(q(p)), *SB, .0032, "C_Head", .4)
    return P
CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours
    "saviour": ("Sakurada_Fumiriya", "HairSample_Male", saviour, rule(off, bald, lambda c: (np.abs(c[:, 0]) > .541) | (c[:, 1] > 1.40) & (np.abs(c[:, 0]) < .20)), ((14, 84, 96), (196, 255, 240))),
    "fairy": ("Vivi", "Vivi", fairy, rule((*off, "HAIR_03"), legs=lambda c: (np.abs(c[:, 0]) > .575 * CHILD) | (c[:, 1] > 1.325 * CHILD) & (np.abs(c[:, 0]) < .12 * CHILD)), ((110, 14, 40), (255, 178, 120)))}
if __name__ == "__main__": T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(FOLDER, sys.argv[2:] or list(CAST))

"""The two guides of the last stories: the saviour (a new world, against Pranto) and the small fairy (no world at all, with Ocaso).

The owner asked for both on 27 December 2026: the saviour is a being of the fourth dimension in a human shape, the fairy comes from
outside this dimension. How they look is Claude's pick and waits for the owner's yes; the game does not use them yet.

saviour  a calm wanderer with parts missing where he does not cross our space: his forearms, the hem of his coat. A cube of the
         fourth dimension turns behind his head, and another morning shines through the inside of his coat
fairy    as long as a forearm, a creature in human shape: a body of night, a moth's down and feelers, petals for hair; her wings are
         tears in the world through which the universe of Ocaso shows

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
# Nothing of her comes from the sample but the skeleton and the hands. The owner wanted no doll, but a creature in human shape,
# in the family of Alvorada, the white moth with the last sunrise on her wings: she is the sunset that follows.
def smooth(pts, n):
    P = np.array(pts, float); t = np.linspace(0, len(P) - 1, n); i = np.clip(t.astype(int), 0, len(P) - 2); f = (t - i)[:, None]; g = lambda j: P[np.clip(j, 0, len(P) - 1)]
    return .5 * (2 * g(i) + (g(i + 1) - g(i - 1)) * f + (2 * g(i - 1) - 5 * g(i) + 4 * g(i + 1) - g(i + 2)) * f ** 2 + (3 * g(i) - g(i - 1) - 3 * g(i + 1) + g(i + 2)) * f ** 3)
class Sheets:
    """Flat faces and thin tubes for the wings, by part, on both sides of the body at once."""
    def __init__(self): self.all = {}
    def quads(self, part, a, both_=True):
        """a: a net of points, rows by columns."""
        a = np.asarray(a, float); r, c = a.shape[:2]; i = (np.arange(r - 1)[:, None] * c + np.arange(c - 1)[None]).ravel(); t = np.concatenate([np.stack([i, i + 1, i + c], 1), np.stack([i + 1, i + c + 1, i + c], 1)])
        for s in (1, -1):
            v = a.reshape(-1, 3) * V(s, 1, 1); k = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]); n = np.zeros_like(v); [np.add.at(n, t[:, q], k) for q in range(3)]; n /= np.maximum(L(n), 1e-12)[:, None]
            self.all.setdefault(part, []).append((v, n, t)); both_ and self.all[part].append((v, -n, t[:, ::-1]))
    def tube(self, part, pts, r):
        pts = np.asarray(pts, float); r = np.broadcast_to(np.asarray(r, float), len(pts)); go = np.gradient(pts, axis=0); go /= np.maximum(L(go), 1e-9)[:, None]; u = np.cross(go, V(0, 0, 1)); u /= np.maximum(L(u), 1e-9)[:, None]; w = np.cross(u, go); a = np.linspace(0, TAU, 7)
        self.quads(part, pts[:, None] + r[:, None, None] * (cos(a)[None, :, None] * u[:, None] + sin(a)[None, :, None] * w[:, None]))
    def put(self, P, on):
        for part, m in self.all.items():
            k = np.cumsum([0] + [len(v) for v, *_ in m]); v, n = (np.concatenate([q[i] for q in m]).astype(np.float32) for i in (0, 1)); P[part] = T.Ready((v, n, np.concatenate([q[2] + b for q, b in zip(m, k)]).astype(np.int64), np.zeros((len(v), 2), np.float32)), on)
FORE = [(.03, .06), (.10, .20), (.24, .40), (.43, .56), (.64, .64), (.78, .60), (.74, .50), (.67, .41), (.65, .30), (.56, .22), (.52, .13), (.40, .08), (.24, .02), (.05, -.02)]
HIND = [(.03, .02), (.18, .05), (.36, .03), (.47, -.06), (.47, -.18), (.40, -.27), (.37, -.36), (.39, -.50), (.46, -.66), (.55, -.76), (.60, -.86), (.52, -.83), (.42, -.75), (.32, -.60), (.27, -.44), (.21, -.32), (.12, -.20), (.04, -.07)]
def wings(P, c, k=1.):
    """c: between the shoulders. A tear in the world in the shape of a moth's wings: the sunset near the body, then the night with its galaxies, and an eye like an eclipse on each."""
    M = Sheets(); G = np.random.default_rng(6)
    for edge, eye, r, z0, back in ((FORE, (.52, .42), .066, 0., .20), (HIND, (.33, -.10), .050, .030, .30)):
        E = smooth(edge, 170) * k; n = len(E); tear = .010 * np.abs((np.arange(n) / 6.5) % 1 - .5) * np.interp(np.arange(n) / n, (0, .3, .4, .9, 1), (0, 0, 1.6, 1.6, 0)); C = V(.035, .02) * k; out = (E - C) / np.maximum(L(E - C), 1e-6)[:, None]; E = E + out * tear[:, None]
        deep = lambda q: z0 + back * L(q) ** 1.5 + .012 * sin(np.arctan2(q[..., 1], q[..., 0]) * 9) * L(q); to3 = lambda q, o=0.: np.concatenate([q + V(*c)[:2], (V(*c)[2] + deep(q) + o)[..., None]], -1); ray = lambda f: C + (E - C) * np.asarray(f)[..., None]
        w1 = .30 + .030 * sin(np.arange(n) * .16) + .015 * sin(np.arange(n) * .37); w2 = w1 + .12 + .02 * sin(np.arange(n) * .21 + 1); net = lambda a, b, m=7: np.stack([to3(ray(a + (b - a) * q)) for q in np.linspace(0, 1, m)])
        M.quads("wing_day", net(np.full(n, .02), w1, 4)); M.quads("wing_dusk", net(w1, w2, 3)); M.quads("wing", net(w2, np.ones(n), 9)); M.tube("wing_rim", to3(ray(np.ones(n))), .0052 * k)
        for i in range(9, n - 6, 13): M.tube("vein", to3(C + (E[i] - C) * np.linspace(.04, .97, 12)[:, None], .001), np.linspace(.0036, .0010, 12) * k)
        a = np.linspace(0, TAU, 41); e = V(*eye) * k; R = r * k
        for part, r0, r1, o in (("eye_glow", .84, 1.04, .006), ("eye_dark", .0, .84, .006), ("eye_glow", .36, .50, .009)):
            for sd in (1, -1): q = np.stack([e + R * f * np.stack([sin(a), cos(a)], -1) * V(.86, 1.) for f in (r0, r1)]); M.quads(part, to3(q, o * sd))
        for sd in (1, -1): q = np.stack([e + R * np.stack([f * .15 * sin(a), .36 * cos(a)], -1) for f in (0, 1)]); M.quads("eye_glow", to3(q, .009 * sd))      # a pupil like a cat's
        for i in G.integers(int(n * .28), int(n * .80), 7):                 # splinters that broke out along the edge
            q = E[i] + out[i] * G.uniform(.025, .075); z = G.uniform(.007, .017); b = G.random() * TAU; tri = np.stack([q + z * V(np.sin(b + f), cos(b + f)) * g for f, g in ((0, 1.7), (2.3, .8), (4.0, .9))]); M.quads("shard", to3(np.stack([tri[:2], tri[[2, 2]]])))
    M.put(P, "C_UpperChest")
def tufts(p, rows):
    """Down in points. rows: (middle, radius x, radius z, height, how many, length, how far it stands out, thickness, turn)."""
    d = np.full(p.shape[:-1], 9., np.float32)
    for c, rx, rz, y, n, l, out, r, ph in rows:
        for a in np.arange(n) * TAU / n + ph: u = V(np.sin(a), 0, -cos(a)); b = V(c[0] + rx * u[0], y, c[1] + rz * u[2]); l_ = l * (1 + .18 * np.sin(a * 5 + ph)); d = np.minimum(d, low(cap(p, b - u * r, b + u * out * .55 + V(0, -l_ * .5, 0), r, r * .82), cap(p, b + u * out * .55 + V(0, -l_ * .5, 0), b + u * out + V(0, -l_, 0), r * .82, .0012)))
    return d
def fairy(s):
    P = {}; hip, neck, h, arm = sizes(s); at_ = s.at; H = h + V(0, .098, -.004); w = hip + .070
    # a body like an insect's: slim, all of night
    chest = lambda p: smin(ell(p, (0, arm - .055, .002), (.074, .078, .052)), smin(cap(p, (0, arm - .10, .0), (0, w, -.004), .046, .033), ell(p, (0, hip + .005, -.002), (.064, .060, .052)), .05), .04); throat = lambda p: cap(p, (0, arm - .01, .008), V(*h) + V(0, .03, .004), .024, .021)
    P["night"] = Part(lambda p: smin(chest(p), throat(p), .03), (-.12, hip - .09, -.10), (.12, h[1] + .06, .10), .0050, "body", .3)
    hp, kn, ft = at_["R_UpperLeg"], at_["R_LowerLeg"], at_["R_Foot"]; B = T.LEG(-.06, hip + .02)
    pair(P, "leg", lambda p: smin(low(cap(p, hp + V(-.018, -.005, 0), kn, .036, .0205), smin(cap(p, kn, kn + (ft - kn) * .42 + V(0, 0, .010), .0205, .0235), cap(p, kn + (ft - kn) * .42 + V(0, 0, .010), ft, .0235, .0115), .02)), rope(p, [ft, ft + V(.001, -.030, -.022), ft + V(.003, -.062, -.052), ft + V(.004, -.080, -.085)], (.0125, .0150, .0105, .0015), .006), .012), *B, .0046, .3)
    pair(P, "cuff", lambda p: tufts(p, [((ft[0], ft[2]), .010, .010, ft[1] + .085, 9, .060, .026, .0085, 0.), ((ft[0], ft[2]), .010, .010, ft[1] + .105, 8, .050, .020, .0085, .3)]), (ft[0] - .06, ft[1] - .01, ft[2] - .06), (ft[0] + .06, ft[1] + .14, ft[2] + .06), .0036, .35)
    sh, el, ha = at_["R_UpperArm"], at_["R_LowerArm"], at_["R_Hand"]; ab = lambda p: np.stack([np.abs(X(p)), Y(p), Z(p)], -1)
    P["arm"] = Part(lambda p: (lambda q: low(cap(q, sh + V(-.030, -.012, 0), el, .0225, .0150), cap(q, el, ha + V(.006, 0, 0), .0155, .0110)))(ab(p)), (-ha[0] - .03, arm - .06, -.06), (ha[0] + .03, arm + .05, .06), .0044, "body", .3)
    def wrist(p):                                                                       # down at the wrists, opening towards the hand
        q = ab(p); d = np.full(p.shape[:-1], 9., np.float32)
        for x0, n, l, out, ph in ((ha[0] - .085, 9, .066, .026, 0.), (ha[0] - .105, 8, .056, .020, .35)):
            for a in np.arange(n) * TAU / n + ph: u = V(0, np.sin(a), cos(a)); b = V(x0, ha[1], ha[2] + .004); d = np.minimum(d, low(cap(q, b, b + u * out * .7 + V(l * .5, 0, 0), .0085, .0075), cap(q, b + u * out * .7 + V(l * .5, 0, 0), b + u * out * 1.1 + V(l, 0, 0), .0075, .0012)))
        return d
    P["down_arm"] = Part(wrist, (-ha[0] - .02, arm - .07, -.08), (ha[0] + .02, arm + .06, .07), .0036, "body", .35)
    # down over the shoulders and the chest, like a moth's
    n0 = at_["C_Neck"]; cz = (0., float(n0[2]) - .006); P["down"] = Part(lambda p: smin(ell(p, (0, arm + .006, .004), (.092, .050, .062)), tufts(p, [(cz, .030, .026, arm + .062, 13, .075, .062, .0150, .1), (cz, .058, .040, arm + .040, 15, .090, .062, .0165, .3), (cz, .072, .046, arm + .010, 15, .110, .048, .0165, 0.), (cz, .062, .040, arm - .025, 13, .125, .022, .0150, .2)]), .010), (-.19, arm - .20, -.17), (.19, arm + .11, .17), .0044, "C_UpperChest", .3)
    # her dress is what is left of a flower and of a wing: long leaves, night within
    for name, top, n, hem, tall, rx, rz, g, k_ in (("leaf", w + .004, 7, w - .245, .19, .043, .037, 1.0, 0.), ("leaf2", w - .004, 7, w - .345, .24, .038, .032, .90, .5)):
        prof = [(top, rx, rz), (top - .05, rx + .040 * g, rz + .040 * g), (top - .16, rx + .092 * g, rz + .092 * g), (top - .40, rx + .150 * g, rz + .155 * g)]; LB = ((-.27, hem - .03, -.27), (.27, top + .02, .27))
        def sheet(p, prof=prof, top=top, n=n, hem=hem, tall=tall, k_=k_): u = ((around(p, -.004) / TAU * n + k_) % 1 - .5) * 2; e = T.tails(p, top, prof, lambda th: 0 * th - 1., -9., folds=n, deep=.0)[1]; v = clip((top - Y(p)) / (top - hem), 0, 1.2); return e + .020 * v * (np.abs(u) ** 1.5) - .014 * v ** 3, (np.abs(u) - 1.06 * (1 - clip((v - .22) / .78, 0, 1.1) ** 2.0)) * .055, u
        P[name] = Part(lambda p, q=sheet, top=top, hem=hem: (lambda a: smax(np.abs(a[0]) * .85 - .0050, both(a[1], Y(p) - top, hem - Y(p)), .003))(q(p)), *LB, .0046, "skirt", .25, hang=top - .05); P[name + "_line"] = Part(lambda p, q=sheet, top=top, hem=hem: (lambda a: both(np.abs(a[0]) * .85 - .0066, a[1], hem - Y(p), low(np.abs(a[1] + .0055) - .0036, np.abs(a[2]) * .06 - .0020), Y(p) - top + .02))(q(p)), *LB, .0038, "skirt", .3, hang=top - .05)
    P["belt"] = Part(lambda p: smax(np.abs(ell(p, (0, w, -.002), (.044, .5, .038))) - .009, np.abs(Y(p) - w) - .011, .006), (-.09, w - .03, -.08), (.09, w + .03, .08), .0036, "C_Hips", .3)
    # the head: a smooth pale face with wide eyes in which the sun goes down
    skull = lambda p: smin(ell(p, H, (.098, .106, .098)), ell(p, H + V(0, -.074, -.040), (.040, .042, .042)), .070); HB = (H - .16, H + .16); P["pale"] = Part(skull, *HB, .0040, "C_Head", .4)
    fx, fy = (lambda p: np.abs(X(p) - H[0])), (lambda p: Y(p) - H[1]); front = lambda p, o: both(np.abs(skull(p)) - o, Z(p) - H[2])
    def eye(p, g=0.): x, y = fx(p) - .043, fy(p) + .014; a = .30; u, v = x * cos(a) + y * sin(a), -x * sin(a) + y * cos(a); return np.hypot(u, np.abs(v) + .0185) - .0440 - g + .35 * np.maximum(-u - .020, 0), u, v
    P["lid"] = Part(lambda p: both(front(p, .0034), low(eye(p, .0042)[0], (lambda e: both(np.abs(e[2] - .010 - .25 * (e[1] - .025)) - .0040 * clip((.064 - e[1]) / .035, 0, 1), .020 - e[1], e[1] - .064))(eye(p)))), *HB, .0026, "C_Head", .5); P["eye"] = Part(lambda p: both(front(p, .0050), eye(p)[0]), *HB, .0028, "C_Head", .5)
    P["eye_sun"] = Part(lambda p: (lambda x, y: both(front(p, .0062), eye(p, -.0020)[0], np.hypot(x, y) - .0205, -y - .0005))(fx(p) - .041, fy(p) + .0250), *HB, .0022, "C_Head", .6); P["eye_sea"] = Part(lambda p: (lambda x, y: both(front(p, .0062), eye(p, -.0025)[0], low(*[both(np.abs(y + .0045 + k * .0048) - .0012, np.abs(x) - .0170 + k * .0045) for k in range(3)])))(fx(p) - .041, fy(p) + .0250), *HB, .0020, "C_Head", .6)
    P["spark"] = Part(lambda p: both(front(p, .0072), low(np.hypot(fx(p) - .050, fy(p) - .003) - .0062, np.hypot(fx(p) - .0325, fy(p) + .0010) - .0032)), *HB, .0018, "C_Head", .7)
    P["mark"] = Part(lambda p: both(front(p, .0036), low(both(np.abs(fy(p) + .0700 - 5. * fx(p) ** 2) - .0015, fx(p) - .0125), *[both(np.abs(fx(p) - x) * 1.9 + np.abs(fy(p) + y) - r) for x, y, r in ((.050, .050, .0078), (.064, .042, .0058))], both(np.abs(fx(p)) * 2.0 + np.abs(fy(p) - .050) - .0125))), *HB, .0022, "C_Head", .6)
    # petals instead of hair
    c = H + V(0, .006, .008); P["petal"] = Part(lambda p: petals(p, c, 0), H + V(-.24, -.36, -.17), H + V(.24, .19, .30), .0046, "C_Head", .3); P["petal2"] = Part(lambda p: petals(p, c, 1), H + V(-.24, -.40, -.17), H + V(.24, .19, .30), .0046, "C_Head", .3)
    for k, n in enumerate(("petal", "petal2")): P[n + "_line"] = Part(lambda p, k=k: petals(p, c, k, True), P[n].lo, P[n].hi, .0036, "C_Head", .4)
    # feelers like two feathers
    F = [H + V(.030, .088, -.050), H + V(.062, .165, -.075), H + V(.125, .215, -.070), H + V(.205, .215, -.040), H + V(.262, .175, -.010)]; q = curve(F, 6); FB = (H + V(-.32, .05, -.16), H + V(.32, .29, .08)); barbs = []
    for k in np.linspace(.18, 1, 15): j = min(int(k * (len(q) - 1)), len(q) - 2); d = q[j + 1] - q[j]; d /= L(d); m = np.cross(d, V(0, 0, 1)); m /= L(m); l = .062 * np.sin(np.pi * min(1., k * .84 + .12)) ** .8; barbs += [(q[j], q[j] + (m * sg + d * .75) * l) for sg in (-1, 1)]
    P["feeler"] = Part(lambda p: (lambda o: rope(o, F, (.0068, .0060, .0050, .0040, .0020)))(ab(p)), *FB, .0034, "C_Head", .4); P["barb"] = Part(lambda p: (lambda o: least(o, barbs, lambda o, b: cap(o, b[0], b[1], .0056, .0022)))(ab(p)), *FB, .0030, "C_Head", .5)
    wings(P, V(0, arm - .02, .062), .92); return P
def petals(p, c, layer, rib=False):
    """Broad leaves that grow from the brow over the head and fall like hair. layer 0 lies on top. rib: only the lines down their middle."""
    wide = (lambda w: tuple(.0016 * (k > 0) for k in w)) if rib else (lambda w: w); thick = .0070 if rib else .0050
    d = np.full(p.shape[:-1], 9., np.float32); S = V(.106, .110, .108)
    if layer and not rib: d = smax(ell(p, c + V(0, .002, .006), (.103, .108, .104)), both(-(Z(p) - c[2] + .045) - .9 * (Y(p) - c[1] - .045)), .006)
    # where it leaves the head (degrees from the face), how long, how far off the skull, half as wide, how far its tip goes back and out
    rows = [(64, .17, .024, .030, .02, .02), (92, .25, .022, .036, .09, .07), (122, .32, .020, .040, .17, .09), (154, .37, .018, .042, .25, .07)] if not layer else [(78, .22, .006, .036, .05, .06), (107, .31, .004, .042, .14, .11), (138, .38, .003, .044, .22, .10), (180, .43, .002, .050, .30, 0.)]
    for phi, long_, lift, w, back, side in rows:
        for sd in ((1, -1) if phi != 180 else (1,)):
            r = np.radians(phi) * sd; u = V(np.sin(r), 0, -cos(r)); g = 1 + lift / .1; top = V(.05 * sd, 1., -.46 + .004 * phi); top /= L(top); pts = [c + top * S * g]
            for k in (.38, .72): m = top * (1 - k) + (u * .98 + V(0, .16, 0)) * k; pts.append(c + m / L(m) * S * g)
            b = c + u * S * g; o = lambda f, y: b + V(side * sd * f, -long_ * y, back * f); pts += [o(.05, .22), o(.24, .52), o(.62, .80), o(1.15, .97)]
            n = [top] + [u + V(0, .35, 0)] * 2 + [u] * 2 + [u + V(0, .4, 0)] * 2; d = np.minimum(d, ribbon(p, pts, wide((w * .30, w * .85, w, w * .98, w * .74, w * .34, .0)), [v / L(v) for v in n], thick, 7))
    if not layer:                                                                        # over the brow: small ones that part in the middle, and one that stands up
        for a0, a1, y0, y1, w in ((4, 58, .74, .30, .026), (-4, -58, .74, .30, .026), (10, 34, .95, .52, .020), (-10, -34, .95, .52, .020)):
            q = [(lambda m, l: c + m / L(m) * S * (1.20 + l))(V(np.sin(np.radians(a0 + (a1 - a0) * k)), 1.5 * (y0 + (y1 - y0) * k), -cos(np.radians(a0 + (a1 - a0) * k))), .05 * sin(k * np.pi) + .10 * k ** 3) for k in np.linspace(0, 1, 5)]; d = np.minimum(d, ribbon(p, q, wide((w * .35, w, w * .92, w * .50, .0)), [(v - c) / L(v - c) for v in q], thick, 7))
    return d

CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours
    "saviour": ("Sakurada_Fumiriya", "HairSample_Male", saviour, rule(off, bald, lambda c: (np.abs(c[:, 0]) > .541) | (c[:, 1] > 1.40) & (np.abs(c[:, 0]) < .20)), ((14, 84, 96), (196, 255, 240))),
    "fairy": ("Vivi", "Vivi", fairy, rule(off + ("Face", "Eye"), bald, lambda c: np.abs(c[:, 0]) > .455), ((110, 14, 40), (255, 178, 120)))}
if __name__ == "__main__": T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(FOLDER, sys.argv[2:] or list(CAST))

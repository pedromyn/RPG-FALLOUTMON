"""The two guides of the last stories: the saviour (a new world, against Pranto) and the small fairy (no world at all, with Ocaso).

The owner asked for both on 27 December 2026: the saviour is a being of the fourth dimension in a human shape, the fairy comes from
outside this dimension. How they look is Claude's pick and waits for the owner's yes; the game does not use them yet.

saviour  a calm wanderer with parts missing where he does not cross our space: his forearms, the hem of his coat. A cube of the
         fourth dimension turns behind his head, and another morning shines through the inside of his coat
fairy    a grown woman and a bride: a long white gown whose torn hem is night, and a book she never puts down. Her wings are tears in
         the world through which the universe of Ocaso shows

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
BOOK = (0, 1.135, -.285)      # its spine, before her chest. The hands find it by HOLDS in godot/showcase/guides.gd
def open_book(P, c, w=.118, h=.082):
    """An open book that looks up at her: a cover of night with a rim of gold, one page written and one empty."""
    n = V(0, .80, .60); on = "C_UpperChest"; B = (c - .19, c + .19); S = lambda p: (lambda q: (np.abs(X(q)), Y(q), Z(q), X(q)))(np.stack([(p - c)[..., 0], (p - c) @ V(0, .60, -.80), (p - c) @ n], -1).astype(np.float32))      # across, up the page, out of the page
    cover = lambda x: .20 * x; page = lambda x: .20 * x + .006 + .017 * np.sqrt(np.maximum(sin(np.pi * clip(x / w, 0, 1) ** .55), 0))
    def lie(f): return lambda p: f(*S(p))
    P["book"] = Part(lie(lambda x, y, z, s: smax(np.abs(z - cover(x) + .004) - .0042, both(x - w - .008, np.abs(y) - h - .008), .002)), *B, .0040, on, .3)
    P["book_rim"] = Part(lie(lambda x, y, z, s: both(np.abs(z - cover(x) + .004) - .0062, np.abs(both(x - w - .008, np.abs(y) - h - .008) + .003) - .0040)), *B, .0032, on, .35)
    P["book_page"] = Part(lie(lambda x, y, z, s: both(z - page(x), cover(x) - z, x - w, np.abs(y) - h)), *B, .0036, on, .3)
    rows = lambda y: np.abs((y / .0135) % 1 - .5) * .0135 - .0016
    P["book_ink"] = Part(lie(lambda x, y, z, s: both(np.abs(z - page(x)) - .0016, rows(y), np.abs(y) - h + .016, .020 - x, x - w + .016 + .014 * np.abs(sin(np.floor(y / .0135) * 2.3)), s)), *B, .0022, on, .5)
    P["ribbon"] = Part(lambda p: rope(p, [c + n * .012 + V(.004, .040, -.055), c + n * .010 + V(.006, -.052, .070), c + V(.012, -.105, .072), c + V(.006, -.165, .060)], (.0048, .0048)), *B, .0032, on, .4)
def fairy(s):
    P = {}; hip, neck, h, arm = sizes(s); at_ = s.at; w = hip + .095; ab = lambda p: np.stack([np.abs(X(p)), Y(p), Z(p)], -1); ha = at_["R_Hand"]
    # night covers her from the throat to the wrists. Below the gown there are no legs, only night: they would come through it when she runs
    P["night"] = Part(lambda p: trunk(s, p, .0060, w - .05, neck + .035, .20, .0050), (-.23, w - .08, -.20), (.23, neck + .07, .18), .0050, "body", .25); P["arm"] = Part(lambda p: T.sleeve(s, p, .0060, .15, ha[0] - .012, .0050), (-ha[0] - .02, arm - .10, -.11), (ha[0] + .02, arm + .10, .11), .0046, "body", .25)
    P["choker"] = Part(lambda p: (lambda e: both(np.abs(e) - .0098, np.abs(Y(p) - neck - .030) - .0055))(s.skin(p) - .006), (-.09, neck, -.09), (.09, neck + .06, .12), .0032, "C_Neck", .35)
    # the bodice, cut like a heart, with a band of gold
    edge = lambda p: np.where(Z(p) < 0, neck - .150 + .042 * np.sqrt(np.maximum(1 - ((np.abs(X(p)) - .066) / .066) ** 2, 0)) - .10 * clip(np.abs(X(p)) - .115, 0, 1), neck - .190); BB = ((-.24, w - .06, -.22), (.24, neck, .20)); lay = lambda p: s.skin(p) - .0155
    P["bodice"] = Part(lambda p: smax(np.abs(lay(p)) - .0065, both(w - .030 - Y(p), Y(p) - edge(p), np.abs(X(p)) - .19), .004), *BB, .0050, "body", .25)
    P["bodice_line"] = Part(lambda p: both(np.abs(lay(p)) - .0095, np.abs(X(p)) - .19, w - Y(p), np.abs(Y(p) - edge(p) + .006) - .0046), *BB, .0038, "body", .3); P["bodice_rib"] = Part(lambda p: both(np.abs(lay(p)) - .0085, np.abs(X(p)) - .19, w - Y(p), Y(p) - edge(p) + .010, low(*[np.abs(np.abs(X(p)) - a - .30 * (Y(p) - w)) - .0018 for a in (.022, .058)])), *BB, .0034, "body", .35)
    P["belt"] = Part(lambda p: trunk(s, p, .021, w - .022, w + .014, .24, .0110), (-.22, w - .05, -.22), (.22, w + .04, .20), .0044, "C_Hips", .3)
    def calm(v): k = .34 * clip((hip - v[:, 1]) / .45, 0, 1); r = clip(.5 + v[:, 0] / .30, 0, 1); return {"C_Hips": 1 - k, "L_UpperLeg": k * (1 - r), "R_UpperLeg": k * r}      # so wide a skirt hardly follows the legs
    # the skirt: long and full, with a train. Its hem is torn, and what is below the tear is night
    fx = float(max(x for x in np.arange(.06, .20, .002) if s.skin(np.array([[[x, w, -.01]]], np.float32))[0, 0] < .010)); fz = float(s.reach(w, .010)); hem = .015
    bias = lambda p: .30 * clip((w - Y(p)) / w, 0, 1.2) ** 2.2 * clip(Z(p) / .20 + .5, 0, 1); pull = lambda p: np.stack([X(p), Y(p), Z(p) - bias(p)], -1).astype(np.float32); prof = [(w, fx - .002, fz - .002), (w - .06, fx + .034, fz + .034), (w - .20, fx + .085, fz + .088), (w - .55, fx + .165, fz + .165), (w - 1.05, fx + .275, fz + .275)]
    def skirt(p, r=0., n=11, deep=.035): q = pull(p); _, e, th = T.shell(q, w - .008, hem, [(a, x + r * (.35 if a == w else 1.), z + r * (.35 if a == w else 1.)) for a, x, z in prof], n, deep, hem=0.); return e, th
    tear = lambda th: .235 + .050 * np.abs((th * 2.55) % 1 - .5) + .10 * np.abs((th * 1.114) % 1 - .5) + .025 * np.abs((th * 6.0) % 1 - .5) + .05 * cos(th); SB = ((-.52, -.02, -.52), (.52, w + .02, .86))
    P["gown"] = Part(lambda p: (lambda e, th: smax(np.abs(e) * .85 - .0060, both(tear(th) - Y(p), Y(p) - w + .008), .004))(*skirt(p)), *SB, .0064, calm, .25, hang=w - .15)
    P["gown_night"] = Part(lambda p: (lambda e, th: both(np.abs(e + .004) * .85 - .0052, Y(p) - tear(th) - .012, hem - Y(p)))(*skirt(p)), *SB, .0064, calm, .25, hang=w - .15)
    P["gown_line"] = Part(lambda p: (lambda e, th: both(np.abs(e) * .85 - .0092, low(np.abs(Y(p) - tear(th)) - .0065, np.abs(Y(p) - hem - .006) - .0055)))(*skirt(p)), *SB, .0052, calm, .3, hang=w - .15)
    # over it long petals, open before her
    n, tip = 9, w - .62
    def leaf(p): e, th = skirt(p, .016, 9, .0); v = clip((w - Y(p)) / (w - tip), 0, 1.2); u = ((th / TAU * n) % 1 - .5) * 2; f = np.abs(u) - 1.04 * (1 - clip((v - .30) / .70, 0, 1.1) ** 2.2); return e - .016 * v * (1 - np.abs(u)) * 1.4, f * (.05 + .06 * v), u, v
    P["leaf"] = Part(lambda p: (lambda a: smax(np.abs(a[0]) * .85 - .0052, both(a[1], Y(p) - w + .010, tip - Y(p)), .003))(leaf(p)), *SB, .0058, calm, .25, hang=w - .15); P["leaf_line"] = Part(lambda p: (lambda a: both(np.abs(a[0]) * .85 - .0074, a[1], tip - Y(p), Y(p) - w + .03, low(np.abs(a[1] + .0070) - .0046 + 9. * (a[3] < .30), np.abs(a[2]) * (.05 + .06 * a[3]) - .0022)))(leaf(p)), *SB, .0046, calm, .3, hang=w - .15)
    # a stole of moth's down round the shoulders, and at the wrists
    n0 = at_["C_Neck"]; cz = (0., float(n0[2]) - .010); P["down"] = Part(lambda p: tufts(p, [(cz, .128, .082, arm + .018, 26, .085, .040, .0170, 0.), (cz, .118, .076, arm + .032, 24, .075, .036, .0170, .13), (cz, .104, .068, arm + .040, 20, .060, .030, .0160, 0.)]), (-.23, arm - .13, -.19), (.23, arm + .08, .17), .0046, "body", .3)
    def wrist(p):
        q = ab(p); d = np.full(p.shape[:-1], 9., np.float32)
        for x0, m, l, out, ph in ((ha[0] - .070, 11, .062, .036, 0.), (ha[0] - .092, 10, .054, .030, .3)):
            for a in np.arange(m) * TAU / m + ph: u = V(0, np.sin(a), cos(a)); b = V(x0, ha[1], ha[2] + .006) + u * .018; d = np.minimum(d, low(cap(q, b - u * .010, b + u * out * .6 + V(l * .5, 0, 0), .0110, .0090), cap(q, b + u * out * .6 + V(l * .5, 0, 0), b + u * out + V(l, 0, 0), .0090, .0012)))
        return d
    P["down_arm"] = Part(wrist, (-ha[0] - .02, arm - .09, -.10), (ha[0] + .02, arm + .08, .08), .0040, "body", .35)
    # her hair: a fringe and a round cut from one sample, long locks before the ears and down the back from another
    vivi, wide = FOLDER / "Vivi.vrm", ((1.02, 1.0, 1.02), (0, 0, 0))
    for name, skip in (("bob", ("_02", "_03", "HairBack_00_HAIR")), ("fringe", ("_01", "_03", "HairBack_00_HAIR")), ("nape", ("_01", "_02", "_03"))): P[name] = T.Ready(raiders_hair(vivi, h, skip)(*wide), "C_Head")
    P["strands"] = T.Ready(raiders_hair(FOLDER / "Sendagaya_Shino.vrm", h, ("_02", "HairBack_00_HAIR"), lambda k, v: k in (12, 14, 16, *range(19, 30)))((1.14, 1.15, 1.12), (0, -.020, .002)), "C_Head")
    # feelers like two small feathers, and a sun that is setting
    H = h + V(0, .098, -.004); F = [H + V(.030, .108, -.050), H + V(.050, .165, -.072), H + V(.095, .205, -.072), H + V(.155, .205, -.050), H + V(.198, .175, -.028)]; q = curve(F, 6); FB = (H + V(-.26, .07, -.15), H + V(.26, .28, .05)); barbs = []
    for k in np.linspace(.22, 1, 14): j = min(int(k * (len(q) - 1)), len(q) - 2); d = q[j + 1] - q[j]; d /= L(d); m = np.cross(d, V(0, 0, 1)); m /= L(m); l = .042 * np.sin(np.pi * min(1., k * .84 + .12)) ** .8; barbs += [(q[j], q[j] + (m * sg + d * .75) * l) for sg in (-1, 1)]
    P["feeler"] = Part(lambda p: (lambda o: rope(o, F, (.0058, .0052, .0044, .0034, .0018)))(ab(p)), *FB, .0030, "C_Head", .4); P["barb"] = Part(lambda p: (lambda o: least(o, barbs, lambda o, b: cap(o, b[0], b[1], .0042, .0016)))(ab(p)), *FB, .0028, "C_Head", .5)
    c = h + V(.084, .146, -.076); n_ = V(.66, .36, -.66); n_ /= L(n_); q_ = lambda p: frame(p, c, n_); CB = (c - .11, c + .11)
    P["sun"] = Part(lambda p: (lambda a: both(np.hypot(X(a), Y(a)) - .034, np.abs(Z(a)) - .008, -Y(a)))(q_(p)), *CB, .0032, "C_Head", .4); P["sun_ray"] = Part(lambda p: (lambda a: low(both(np.abs(Y(a) + .007) - .0045, np.abs(X(a)) - .056, np.abs(Z(a)) - .009), *[cap(a, V(np.sin(k) * .045, cos(k) * .045, 0), V(np.sin(k) * .062, cos(k) * .062, 0), .0048, .0030) for k in np.linspace(-1.25, 1.25, 5)]))(q_(p)), *CB, .0032, "C_Head", .4)
    open_book(P, V(*BOOK)); wings(P, V(0, arm - .03, .115), 1.08); return P

CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours
    "saviour": ("Sakurada_Fumiriya", "HairSample_Male", saviour, rule(off, bald, lambda c: (np.abs(c[:, 0]) > .541) | (c[:, 1] > 1.40) & (np.abs(c[:, 0]) < .20)), ((14, 84, 96), (196, 255, 240))),
    "fairy": ("Sendagaya_Shino", "Sendagaya_Shino", fairy, rule(off, bald, lambda c: (np.abs(c[:, 0]) > .525) | (c[:, 1] > 1.335) & (np.abs(c[:, 0]) < .10)), ((110, 14, 40), (255, 178, 120)))}
if __name__ == "__main__": T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(FOLDER, sys.argv[2:] or list(CAST))

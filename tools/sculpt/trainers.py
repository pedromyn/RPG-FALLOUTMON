"""Dresses five wandering trainers, each with a job and gear made from old-world scrap.

Nilo    a parcel courier: a spring for a leg, an electric fan on his back to blow him along
Lian    a racer on roller skates: a skirt of number plates, a bicycle wheel, a chequered flag for a scarf
Teru    a weather forecaster: a raincoat worn open, and an umbrella with a wind gauge on its tip
Goro    a street cook: his wok is a satellite dish, his ladle as long as a spear
Yara    a night singer: a coat-tailed dress edged with piano keys, headphones, records at her hips

They are made to stand beside the hero and Rook: faces and hair in full view, fitted clothes, one thing each to know them by.
Their bodies are CC0 VRoid samples. Usage: python tools/sculpt/trainers.py <folder with the samples> [nilo] [lian] [teru] [goro] [yara]
Needs `pip install scipy fast-simplification`. Colours are in godot/showcase/trainers.gd.
"""
import functools
import multiprocessing as mp
import people, sculpt
from people import *
from fitted import Body, four
from soldiers import bones as rig

X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
clip, sin, cos = np.clip, np.sin, np.cos
low = lambda *d: functools.reduce(np.minimum, d)
both = lambda *d: functools.reduce(np.maximum, d)
at = lambda p, *c: p - V(*c)
around = lambda p, z=0.: np.arctan2(X(p), -(Z(p) - z))       # 0 in front, + to the character's right

# ---- every shape is only noted down first, then all of them are worked out side by side ----
JOBS = []
class Part:
    """A mesh to make, and what it hangs on: a bone, "body" (the clothes beneath it), "skirt" or a function of the points."""
    def __init__(self, f, lo, hi, h, on, keep=.22, hang=None, flip=False): self.f, self.lo, self.hi, self.h, self.on, self.keep, self.hang, self.flip = f, lo, hi, h, on, keep, hang, flip
def snug(f, lo, hi, h):
    """A box close around the shape. The given one may cut a little off it, so the search goes 4 cm further."""
    lo, hi, g = V(*lo) - .04, V(*hi) + .04, max(h * 2.5, .011); ax = [np.arange(lo[i], hi[i] + g, g, dtype=np.float32) for i in range(3)]; p = np.stack(np.meshgrid(*ax, indexing="ij"), -1); near = np.argwhere(np.concatenate([f(p[i:i + 16]) for i in range(0, len(p), 16)]) < g * 1.3)
    return lo + g * (near.min(0) - 1), lo + g * (near.max(0) + 1)
class Ready:
    """A mesh that is made already, with its own picture places."""
    def __init__(self, mesh, on): self.mesh, self.on = mesh, on
def work(i):
    a = JOBS[i]
    if isinstance(a, Ready): return a.mesh
    m = thin(a.f, sculpt.mesh(a.f, *snug(a.f, a.lo, a.hi, a.h), a.h), a.keep); assert len(m[2]), i
    if a.flip: m = mirror(m)
    if a.hang is not None: m = (*m, np.column_stack([m[0][:, 0], np.maximum(a.hang - m[0][:, 1], 0)]).astype(np.float32))      # how far each point hangs, for the wind
    return m

# ---- shapes -------------------------------------------------------------------
def turn(p, axis, a):
    c, s = np.cos(a), np.sin(a); i, k = [(1, 2), (2, 0), (0, 1)][axis]; q = p.copy(); q[..., i] = c * p[..., i] + s * p[..., k]; q[..., k] = c * p[..., k] - s * p[..., i]; return q
def ring(p, r, w, axis=2): i, k = [(1, 2), (0, 2), (0, 1)][axis]; return np.hypot(np.hypot(p[..., i], p[..., k]) - r, p[..., axis]) - w
def disc(p, r, h, axis=2, rnd=.004): i, k = [(1, 2), (0, 2), (0, 1)][axis]; return smax(np.hypot(p[..., i], p[..., k]) - r, np.abs(p[..., axis]) - h, rnd)
def curve(pts, n=6):
    """A smooth line through the points."""
    P = np.array([pts[0], *pts, pts[-1]], float); out = []
    for a, b, c, d in zip(P, P[1:], P[2:], P[3:]):
        for t in np.linspace(0, 1, n, endpoint=False): out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(out + [P[-1]], np.float32)
def rope(p, pts, r, k=.0, n=4):
    """A tube through the points; r gives its radius from start to end."""
    q = curve(pts, n); R = np.interp(np.linspace(0, 1, len(q)), np.linspace(0, 1, len(r)), r); d = None
    for i in range(len(q) - 1): c = cap(p, q[i], q[i + 1], R[i], R[i + 1]); d = c if d is None else smin(d, c, k) if k else np.minimum(d, c)
    return d
def ribbon(p, pts, w, face, thick=.004, n=5):
    """A flat band through the points. w is its half width from start to end, face the direction its flat side looks at each point."""
    q = curve(pts, n); s = np.linspace(0, 1, len(q)); W = np.interp(s, np.linspace(0, 1, len(w)), w); F = np.stack([np.interp(s, np.linspace(0, 1, len(face)), [f[i] for f in face]) for i in range(3)], 1); d = np.full(p.shape[:-1], 9., np.float32)
    for i in range(len(q) - 1):
        a, ab = q[i], q[i + 1] - q[i]; t = clip(((p - a) @ ab) / (ab @ ab), 0, 1); e = p - a - t[..., None] * ab; u = ab / L(ab); f = F[i] - (F[i] @ u) * u; f = (f / L(f)).astype(np.float32); side = np.cross(u, f)
        d = np.minimum(d, np.sqrt(np.maximum(np.abs(e @ side) - W[i] - (W[i + 1] - W[i]) * t, 0) ** 2 + (e @ f) ** 2 + (e @ u) ** 2) - thick)
    return d
def bell(p, r): return np.minimum(both(np.abs(L(p) - r) - r * .14, -both(np.abs(X(p)) - r * .16, Y(p) + r * .1)), low(ring(p, r * 1.0, r * .14, 1), np.hypot(np.hypot(X(p), Y(p) - r * 1.15) - r * .30, Z(p)) - r * .12))

def pair(P, name, f, lo, hi, h, keep=.22):
    """Something for each leg: sculpted for the right one and mirrored, because the legs almost touch in the T-pose."""
    P[name + "_r"], P[name + "_l"] = Part(f, lo, hi, h, "R", keep), Part(f, lo, hi, h, "L", keep, flip=True)
LEG = lambda y0, y1: ((-.06, y0 - .02, -.17), (.21, y1 + .02, .15))

class Fit:
    """The measures of one body, and clothes that lie at a small distance from it."""
    def __init__(self, src, skip, keep):
        j, blob, self.img = read_vrm(src); self.j, self.blob = j, blob; self.B = rig(j); names = [b[0] for b in self.B]; up = {c: i for i, x in enumerate(j["nodes"]) for c in x.get("children", [])}
        for s, parent in (("L", 5), ("R", 6)):
            i = next(k for k, n in enumerate(j["nodes"]) if n.get("name") == f"J_Bip_{s}_Foot"); t, k = np.zeros(3), i
            while k is not None: t += j["nodes"][k].get("translation", [0, 0, 0]); k = up.get(k)
            self.B.append((f"J_Bip_{s}_Foot", parent, tuple(t)))
        self.at = {b[0][6:]: np.array(b[2]) for b in self.B}; self.body = Body(src, skip, True); b = self.body; hands = b.weight("Hand", "Thumb", "Index", "Middle", "Ring", "Little"); b = b.only((hands < .6) & (b.weight("Head") < .5) & keep(b.p)); self.dressed = b
        top = self.at["C_Neck"][1] + .06; self.skin = b.skin((-.60, .05, -.22), (.60, top, .22), fill=.035, h=.0085, soft=1.8)
        one = b.only(b.weight("J_Bip_R_UpperLeg", "J_Bip_R_LowerLeg", "J_Bip_R_Foot", "J_Bip_R_Toe") > .5); self.leg = one.skin((-.04, .03, -.16), (.20, self.at["C_Hips"][1], .14), fill=.02, h=.0075, soft=1.6)      # the right leg alone
    def reach(self, y, out):
        """How far in front of the origin a point at this height lies, `out` above the clothes."""
        z = np.linspace(0, -.21, 211, dtype=np.float32); d = self.skin(np.stack([0 * z, 0 * z + y, z], -1)[:, None])[:, 0]; return -float(z[np.argmax(d > out)])
    def layer(self, p, out, t=.006): return np.abs(self.skin(p) - out) - t
    def on_leg(self, p, out, y0, y1, t=.006): return smax(np.abs(self.leg(p) - out) - t, both(y0 - Y(p), Y(p) - y1), .004)
    def front(self, p, out): return np.where(Z(p) < 0, self.skin(p) - out, 9.)
    def weights(self, on, v):
        names = [b[0][6:] for b in self.B]; W = np.zeros((len(v), len(names)), np.float32); x, y, _ = v.T; hip, knee = self.at["C_Hips"][1], self.at["L_LowerLeg"][1]
        if on == "body": W = self.dressed.follow(v, self.B, 40)
        elif on == "skirt": t = clip((hip - y) / (hip - knee), 0, 1) * .55; r = clip(.5 + x / .10, 0, 1); W[:, names.index("C_Hips")] = 1 - t; W[:, names.index("L_UpperLeg")] = t * (1 - r); W[:, names.index("R_UpperLeg")] = t * r
        elif on == "coat":       # a dress that starts at the shoulders
            W = self.dressed.follow(v, self.B, 220); s = self.weights("skirt", v)[2]; k = clip((hip + .16 - y) / .16, 0, 1)[:, None]; W = W * (1 - k) + s * k
        elif on in ("L", "R"):    # one leg from hip to toe, its foot last
            k, f = clip((knee + .05 - y) / .10, 0, 1), clip((.14 - y) / .06, 0, 1); h = clip((y - hip + .10) / .12, 0, 1); W[:, names.index("C_Hips")] = h
            for n, w in (("UpperLeg", (1 - k) * (1 - h)), ("LowerLeg", k * (1 - f)), ("Foot", k * f)): W[:, names.index(f"{on}_{n}")] = w
        elif on == "gown":        # follows both thighs closely, so that they stay inside
            t = clip((hip - y) / .22, 0, 1) * .86; r = clip(.5 + x / .19, 0, 1); W[:, names.index("C_Hips")] = 1 - t; W[:, names.index("L_UpperLeg")] = t * (1 - r); W[:, names.index("R_UpperLeg")] = t * r
        elif isinstance(on, str): W[:, names.index(on)] = 1
        else:
            for n, w in on(v).items(): W[:, names.index(n)] += w
        return (*four(W), W)

def sleeve(s, p, out, x0, x1, t=.006): x = np.abs(X(p)); return smax(s.layer(p, out, t), both(x0 - x, x - x1), .004)
def trunk(s, p, out, y0, y1, wide=.30, t=.006): return smax(s.layer(p, out, t), both(y0 - Y(p), Y(p) - y1, np.abs(X(p)) - wide), .005)
def shell(p, y1, y0, prof, folds, deep, t=.0065, hem=.012, z=-.008):
    """A skirt whose half width and depth follow prof = [(height, x, z), ...], from the top down."""
    ys = [a[0] for a in prof][::-1]; y = Y(p); rx = np.interp(y, ys, [a[1] for a in prof][::-1]); rz = np.interp(y, ys, [a[2] for a in prof][::-1]); th = around(p, z); k = clip((y1 - y) / (y1 - y0), 0, 1.1); f = 1 + deep * k ** 1.4 * sin(th * folds + 1.1 * sin(th * 2)); e, _ = ering(p, 0, rx * f, rz * f, z)
    e = e.astype(np.float32); return smax(np.abs(e) * .9 - t, both(y0 + hem * sin(th * folds) - y, y - y1), .005), e, th
def tails(p, y1, prof, hem, start, folds=7, deep=.05, t=.0062, z=-.008):
    """Coat tails: cloth from the waist down, open at the front from the angle start on, with a hem that runs at the height hem(angle)."""
    ys = [a[0] for a in prof][::-1]; y = Y(p); rx = np.interp(y, ys, [a[1] for a in prof][::-1]); rz = np.interp(y, ys, [a[2] for a in prof][::-1]); th = around(p, z); k = clip(y1 - y, 0, 1); f = 1 + deep * clip(k * 2.5, 0, 1) * sin(th * folds); e, _ = ering(p, 0, rx * f, rz * f, z); edge = both((start + .25 * k - np.abs(th)) * .17, hem(th) - y); return smax(np.abs(e) * .9 - t, both(edge, y - y1), .004).astype(np.float32), e.astype(np.float32), th, edge
def points(n, y, tall, torn=0.):
    """A hem with n long points round the body."""
    return lambda th: y + tall * np.abs((th / (2 * np.pi / n)) % 1 - .5) * 2 + torn * (np.abs((th * 5.3) % 1 - .5) + .5 * np.abs((th * 11.7) % 1 - .5))
def coat_tails(P, name, y1, prof, hem, start, lo, hi, line=.013, **k):
    f = lambda p: tails(p, y1, prof, hem, start, **k); P[name] = Part(lambda p: f(p)[0], lo, hi, .0062, "skirt", .25, hang=y1 - .12)
    if line: P[name + "_line"] = Part(lambda p: (lambda g: both(np.abs(g[1]) * .9 - .0092, np.abs(g[3] + .014) - line, Y(p) - y1 + .004))(f(p)), lo, hi, .0046, "skirt", .3, hang=y1 - .12)
def dirs(v, up=(0, 1, 0)): n = np.array(v, float) / L(np.array(v, float)); u = np.cross(up, n); u /= L(u); return n.astype(np.float32), u.astype(np.float32), np.cross(n, u).astype(np.float32)
def frame(p, c, n, up=(0, 1, 0)):
    """Coordinates seen from c with the third axis along n."""
    n, u, v = dirs(n, up); q = p - V(*c); return np.stack([q @ u, q @ v, q @ n], -1)

# ---- Nilo -----------------------------------------------------------------------
def nilo(s):
    P = {}; hull = lambda p: ell(p, (0, 1.688, -.004), (.137, .128, .146)); tilt = lambda p: Y(p) - 1.716 + .16 * (Z(p) + .02)
    gf = lambda p: frame(sx(p), (.047, 1.740, -.143), (.20, .34, -.92))
    P["goggles"] = Part(lambda p: low(disc(gf(p), .038, .017, 2, .006), cap(p, (-.02, 1.742, -.150), (.02, 1.742, -.150), .007)), (-.10, 1.68, -.20), (.10, 1.81, -.08), .0036, "C_Head", .35)
    P["goggle_glass"] = Part(lambda p: disc(gf(p), .029, .021, 2, .004), (-.10, 1.68, -.20), (.10, 1.81, -.08), .0036, "C_Head", .35)
    P["goggle_strap"] = Part(lambda p: both(np.abs(hull(p) - .003) - .0055, np.abs(tilt(p) - .004) - .012), (-.17, 1.70, -.18), (.17, 1.84, .19), .0044, "C_Head", .3)
    # a puffy vest with a stand-up collar
    puff = lambda p: .030 + .011 * np.abs(sin((Y(p) - .05 * np.abs(X(p))) * np.pi / .062)) ** .6
    def vest(p):
        x = np.abs(X(p)); d = smax(np.abs(s.skin(p) - puff(p)) - .009, both(1.045 - Y(p), Y(p) - 1.478, x - .150 - .16 * clip(1.36 - Y(p), 0, .1), np.where(Z(p) < 0, .034 + .16 * clip(Y(p) - 1.28, 0, .2) - x, -9.)), .008); return d
    P["vest"] = Part(vest, (-.26, 1.02, -.24), (.26, 1.50, .24), .0060, "body")
    P["vest_edge"] = Part(lambda p: both(np.abs(s.skin(p) - puff(p)) - .012, np.where(Z(p) < 0, np.abs(np.abs(X(p)) - .040 - .16 * clip(Y(p) - 1.28, 0, .2)) - .008, 9.), 1.05 - Y(p), Y(p) - 1.46), (-.12, 1.03, -.26), (.12, 1.48, .0), .0040, "body", .35)
    P["badge"] = Part(lambda p: (lambda q: both(np.hypot(X(q), Y(q)) - .030, np.abs(np.where(Z(p) < 0, s.skin(p) - .047, 9.)) - .007))(at(p, -.105, 1.345, 0)), (-.15, 1.30, -.24), (-.06, 1.39, -.02), .0030, "body", .5)
    P["badge_ink"] = Part(lambda p: (lambda q: both(low(np.abs(np.hypot(X(q), Y(q)) - .024) - .0022, np.where(L(q[..., :2]) < .021, np.abs(np.hypot(X(q), Y(q)) - .0165 - .0052 * ((np.arctan2(Y(q), X(q)) * 1.5 / np.pi) % 1 * 2 - 1) * 2) - .0032, 9.)), np.abs(np.where(Z(p) < 0, s.skin(p) - .049, 9.)) - .008))(at(p, -.105, 1.345, 0)), (-.15, 1.30, -.24), (-.06, 1.39, -.02), .0024, "body", .6)
    coat_tails(P, "tail", 1.095, [(1.095, .196, .176), (.90, .216, .200), (.55, .262, .262)], points(4, .600, .13, .06), 1.05, (-.32, .55, -.30), (.32, 1.11, .32), 0, folds=6)
    P["guard"] = Part(lambda p: smax(np.abs(s.skin(p) - .012) - .0060, both(np.abs(np.abs(X(p)) - .495) - .070, X(p)), .005), (-.59, 1.30, -.12), (-.40, 1.50, .12), .0050, "body", .3)
    P["guard_band"] = Part(lambda p: both(np.abs(s.skin(p) - .017) - .0065, low(np.abs(-X(p) - .440), np.abs(-X(p) - .550)) - .009), (-.59, 1.30, -.12), (-.40, 1.50, .12), .0042, "body", .35)
    # shorts with rolled ends and a rope for a belt
    legs = lambda p, out, y0, y1, t=.0065: smax(s.layer(p, out + .045 * clip((.95 - Y(p)) / .3, 0, 1), t), both(y0 - Y(p), Y(p) - y1, .004 - np.abs(X(p)) - 9 * (Y(p) > .86), np.abs(X(p)) - .3), .005)
    P["shorts"] = Part(lambda p: legs(p, .013, .640, 1.055), (-.24, .62, -.22), (.24, 1.07, .22), .0062, "body")
    P["shorts_roll"] = Part(lambda p: legs(p, .020, .632, .678, .012), (-.26, .60, -.24), (.26, .70, .24), .0055, "body")
    P["shorts_patch"] = Part(lambda p: both(np.abs(s.skin(p) - .013 - .045 * clip((.95 - Y(p)) / .3, 0, 1)) - .010, np.abs(X(p) - .105 + .2 * (Y(p) - .78)) - .034, np.abs(Y(p) - .79 + .2 * X(p)) - .040, Z(p)), (.04, .72, -.24), (.18, .85, .0), .0040, "body", .4)
    P["cord"] = Part(lambda p: low(both(np.abs(s.skin(p) - .024) - .010, np.abs(Y(p) - 1.030 - .004 * sin(around(p) * 30)) - .012), rope(p, [(.0, 1.03, -.170), (.045, 1.005, -.182), (.055, .930, -.186)], (.009, .008, .009)), rope(p, [(.0, 1.03, -.170), (-.035, 1.0, -.182), (-.030, .945, -.184)], (.009, .008, .009)), L(at(p, 0, 1.03, -.172)) - .018), (-.22, .90, -.22), (.22, 1.07, .20), .0048, "C_Hips", .3)
    # the spring leg: a car's suspension spring in a brass cup, with a rubber foot
    lx, lz = -.066, .008; lq = lambda p: at(p, lx, 0, lz); hyp = lambda p: np.hypot(X(p) - lx, Z(p) - lz)
    def spring(p): pitch = .062; q = lq(p); a = np.arctan2(Z(q), X(q)) / (2 * np.pi); dy = ((Y(p) - a * pitch) / pitch % 1 - .5) * pitch; return both(np.hypot(hyp(p) - .044, dy) * .85 - .0105, np.abs(Y(p) - .27) - .165)
    P["spring"] = Part(spring, (-.14, .09, -.07), (.01, .45, .09), .0040, "L_LowerLeg", .3)
    P["piston"] = Part(lambda p: low(both(hyp(p) - .0135, np.abs(Y(p) - .27) - .20), both(hyp(p) - .021, np.abs(Y(p) - .37) - .07)), (-.10, .06, -.03), (-.03, .48, .05), .0040, "L_LowerLeg", .3)
    P["cup"] = Part(lambda p: low(smax(hyp(p) - .058 - .10 * clip(Y(p) - .47, -.02, .2), np.abs(Y(p) - .485) - .055, .010), np.hypot(hyp(p) - .066, Y(p) - .538) - .009, smax(hyp(p) - .060, np.abs(Y(p) - .112) - .014, .006)), (-.17, .08, -.10), (.04, .56, .12), .0050, "L_LowerLeg", .3)
    P["rubber"] = Part(lambda p: smax(low(ell(p, (lx, .030, lz - .012), (.072, .070, .088)), np.hypot(hyp(p) - .066, (Y(p) - .016)) - .013), .001 - Y(p), .004), (-.16, -.01, -.11), (.03, .12, .12), .0050, "L_LowerLeg", .3)
    P["boot"] = Part(lambda p: low(people.boot(p), 9.), (-.06, .06, -.08), (.17, .44, .17), .0060, "R_LowerLeg")
    # an old electric fan, worn like a rucksack, that blows him along
    fc = (0, 1.285, .285); fq = lambda p: at(p, *fc); R = .225; dome = lambda q: np.sqrt(np.maximum(.42 ** 2 - X(q) ** 2 - Y(q) ** 2, 0)) - .42 + .070
    def cage(p):
        q = fq(p); r = np.hypot(X(q), Y(q)); a = np.arctan2(Y(q), X(q)); z = np.abs(np.abs(Z(q)) - dome(q)); n = 18; spoke = np.hypot((((a / (2 * np.pi / n)) % 1) - .5) * 2 * np.pi / n * r, z) - .0042; spoke = both(spoke, r - R, .045 - r)
        return low(spoke, np.hypot(r - R, np.abs(Z(q)) - .014) - .0085, *[np.hypot(r - k, z) - .0045 for k in (.075, .150)])
    P["cage"] = Part(cage, (-.25, 1.04, .19), (.25, 1.53, .38), .0040, "C_UpperChest", .28)
    def fan(p):
        q = fq(p); r = np.hypot(X(q), Y(q)); a = np.arctan2(Y(q), X(q)); w = ((a - 2.2 * (r - .1)) / (2 * np.pi / 3) % 1 - .5) * (2 * np.pi / 3); return smax(np.abs(Z(q) - .35 * w * r) - .0045, both((np.abs(w) - .72) * r * .8, r - .195, .03 - r), .003)
    P["fan"] = Part(fan, (-.21, 1.07, .22), (.21, 1.50, .35), .0048, "C_UpperChest", .3)
    P["hub"] = Part(lambda p: (lambda q: low(smax(np.hypot(X(q), Y(q)) - .048, np.abs(Z(q)) - .076, .012), smax(np.hypot(X(q), Y(q)) - .062, np.abs(Z(q) + .085) - .035, .012), box(p, (0, 1.285, .180), (.090, .120, .012), .008)))(fq(p)), (-.11, 1.15, .14), (.11, 1.42, .38), .0050, "C_UpperChest", .3)
    P["hub_cap"] = Part(lambda p: disc(at(p, 0, 1.285, .363), .032, .007), (-.05, 1.24, .345), (.05, 1.33, .38), .0035, "C_UpperChest", .4)
    for k, x in enumerate((-1, 1)):
        P[f"streamer_{k}"] = Part(lambda p, x=x: ribbon(p, [(x * .16, 1.445, .30), (x * .24, 1.46, .37), (x * .30, 1.36, .43), (x * .29, 1.23, .44), (x * .35, 1.12, .49), (x * .36, 1.01, .50)], (.013, .017, .018, .017, .015, .002), [(0, 1, .5), (0, .8, 1), (.4 * x, .4, 1), (.8 * x, 0, 1), (.4 * x, .3, 1), (.8 * x, 0, 1)], .0042), (min(x * .13, x * .41), .97, .27), (max(x * .13, x * .41), 1.50, .54), .0045, "C_UpperChest", .3, hang=1.45)
    # his bag of parcels, on a strap over the vest
    def strap(p): a, b = V(-.125, 1.45, 0), V(.185, 1.03, 0); u = (b - a) / L(b - a); n = V(-u[1], u[0], 0); return both(np.abs(s.skin(p) - .053) - .006, np.abs((p - a) @ n) - .020, np.abs(X(p)) - .24, 1.01 - Y(p), Y(p) - 1.475)
    P["strap"] = Part(strap, (-.25, .99, -.25), (.26, 1.50, .27), .0050, "body")
    P["bag"] = Part(lambda p: low(smin(box(p, (.268, .905, .0), (.044, .090, .118), .026), box(p, (.282, .955, .0), (.046, .050, .124), .024), .004), rope(p, [(.20, 1.03, -.09), (.25, 1.0, -.09)], (.014, .014)), rope(p, [(.20, 1.03, .09), (.25, 1.0, .09)], (.014, .014))), (.18, .79, -.15), (.35, 1.06, .15), .0056, "C_Hips", .25)
    P["bag_clip"] = Part(lambda p: low(*[box(p, (.330, .905, z), (.007, .020, .013), .004) for z in (-.055, .055)]), (.31, .87, -.08), (.35, .94, .08), .0035, "C_Hips", .4)
    boxes = [((.262, 1.035, -.050), (.036, .046, .040), .25), ((.268, 1.050, .042), (.034, .060, .034), -.18)]; parcel = lambda p, g=0.: low(*[box(turn(at(p, *c), 2, a), (0, 0, 0), V(*h) + g, .005) for c, h, a in boxes])
    P["parcel"] = Part(parcel, (.20, .97, -.12), (.33, 1.13, .10), .0042, "C_Hips", .3)
    P["parcel_string"] = Part(lambda p: low(*[both(box(turn(at(p, *c), 2, a), (0, 0, 0), V(*h) + .0035, .005), np.minimum(np.abs(X(turn(at(p, *c), 2, a))), np.abs(Z(p) - c[2])) - .0045) for c, h, a in boxes]), (.20, .97, -.12), (.33, 1.13, .10), .0034, "C_Hips", .4)
    P["wrap"] = Part(lambda p: sleeve(s, p, .004 + .0025 * sin(np.abs(X(p)) * 330), .555, .605, .0055), (-.62, 1.33, -.09), (.62, 1.47, .07), .0045, "body")
    return P

# ---- Lian -----------------------------------------------------------------------
def lian(s):
    P = {}
    def buns(p):
        q = sx(p) - V(.086, 1.652, .030); a = np.arctan2(Y(q) - .1 * X(q), X(q) + .2 * Z(q)); return L(q * V(1, 1.05, 1)) - .050 - .0035 * sin(a * 2 + L(q - V(.02, .02, -.03)) * 120)
    P["buns"] = Part(buns, (-.16, 1.58, -.05), (.16, 1.73, .11), .0045, "C_Head")
    tie = lambda p: frame(sx(p), (.064, 1.618, .024), (.55, .83, .05))
    P["ties"] = Part(lambda p: low(ring(tie(p), .040, .0085), *[ribbon(sx(p), [(.105, 1.625, .050), (.150, 1.60, .080), (.160, 1.52, .095), (.150 + k * .035, 1.44, .10 + k * .02), (.165 + k * .04, 1.37, .11 + k * .03)], (.010, .013, .014, .013, .002), [(0, .3, 1), (.5, 0, 1), (1, 0, .5), (.8, 0, 1), (1, 0, .5)], .0038) for k in (0, 1)]), (-.23, 1.34, -.05), (.23, 1.69, .17), .0042, "C_Head", .3, hang=1.62)
    P["studs"] = Part(lambda p: L(sx(p) - V(.105, 1.622, .052)) - .014, (-.13, 1.59, .02), (.13, 1.65, .08), .0030, "C_Head", .4)
    # a short racing jacket over black
    P["under"] = Part(lambda p: low(trunk(s, p, .0085, .82, 1.345, .125, .0050), 9.), (-.18, .76, -.18), (.18, 1.36, .16), .0055, "body")
    cut = lambda p: both(1.112 + .02 * cos(around(p) * 2) - Y(p) - 9 * (np.abs(X(p)) > .16), np.abs(X(p)) - .500, Y(p) - 1.362)
    P["jacket"] = Part(lambda p: smax(s.layer(p, .015 + .006 * clip((np.abs(X(p)) - .15) / .2, 0, 1), .0065), both(cut(p), np.where(Z(p) < 0, .014 + .30 * clip(Y(p) - 1.24, 0, .2) - np.abs(X(p)), -9.)), .005), (-.52, 1.09, -.22), (.52, 1.38, .17), .0056, "body")
    P["jacket_line"] = Part(lambda p: both(s.layer(p, .019 + .006 * clip((np.abs(X(p)) - .15) / .2, 0, 1), .0070), low(np.abs(np.abs(X(p)) - .482) - .012, both(np.abs(1.127 + .02 * cos(around(p) * 2) - Y(p)) - .011, np.abs(X(p)) - .17), both(np.abs(Y(p) - 1.337 + .05 * clip(np.abs(X(p)) - .12, 0, .5)) - .007, .10 - np.abs(X(p))), np.where(Z(p) < 0, np.abs(np.abs(X(p)) - .020 - .30 * clip(Y(p) - 1.24, 0, .2)) - .0065, 9.)), cut(p)), (-.52, 1.09, -.23), (.52, 1.38, .18), .0042, "body", .25)
    P["collar"] = Part(lambda p: smax(np.abs(np.hypot(X(p), (Z(p) - .012) * .95) - .062 - .35 * clip(Y(p) - 1.35, -.02, .06)) - .0065, both(1.335 - Y(p), Y(p) - 1.398, .40 - np.abs(around(p, .012))), .005), (-.12, 1.32, -.10), (.12, 1.41, .11), .0045, "C_Neck", .3)
    # a race number on her back, and a skirt of number plates
    P["emblem"] = Part(lambda p: both(np.hypot(X(p), Y(p) - 1.235) - .062, np.abs(s.skin(p) - .022) - .0065, -Z(p)), (-.10, 1.16, .02), (.10, 1.31, .20), .0034, "body", .4)
    P["number"] = Part(lambda p: both(low(cap(p * V(1, 1, 0), (-.022, 1.270, 0), (.022, 1.270, 0), .0075), cap(p * V(1, 1, 0), (.022, 1.270, 0), (.002, 1.200, 0), .0075)), np.abs(s.skin(p) - .024) - .0075, -Z(p)), (-.05, 1.18, .02), (.05, 1.29, .20), .0030, "body", .5)      # a 7, seen from behind
    def plates(p, first, grow):
        """Pressed plates in two rows, hung from the belt like scales. Gives (plate, its raised rim and signs)."""
        d, e = np.full(p.shape[:-1], 9., np.float32), np.full(p.shape[:-1], 9., np.float32); n = 7
        for i in range(n):
            a = (i + .5 * first) * 2 * np.pi / n; o = V(sin(a) * (.158 + .020 * grow), 0, -cos(a) * (.138 + .020 * grow) - .008); q = frame(p, o + V(0, .885 - .062 * first, 0) + .5 * V(sin(a), 0, -cos(a)) * (.055 + .030 * first), (sin(a), .42, -cos(a))); w, h = .072, .046 + .014 * first
            u, v, t = np.abs(X(q)), np.abs(Y(q)), Z(q); m = smax(u - w, v - h, .012); d = np.minimum(d, smax(m, np.abs(t) - .0045, .003)); sign = low(np.abs(m + .009) - .0035, *[both(np.abs(X(q) - x) - b, np.abs(Y(q)) - .016) for x, b in ((-.044, .0055), (-.026, .0035), (-.006, .0065), (.018, .0035), (.036, .0070))]); e = np.minimum(e, both(sign, np.abs(t - .002) - .0060))
        return d, e
    SB = ((-.32, .72, -.30), (.32, 1.0, .29))
    P["plates_low"] = Part(lambda p: plates(p, 1, 0)[0], *SB, .0056, "skirt", .3); P["plates_low_ink"] = Part(lambda p: plates(p, 1, 0)[1], *SB, .0040, "skirt", .3)
    P["plates"] = Part(lambda p: plates(p, 0, 1)[0], *SB, .0056, "skirt", .3); P["plates_ink"] = Part(lambda p: plates(p, 0, 1)[1], *SB, .0040, "skirt", .3)
    P["belt"] = Part(lambda p: low(trunk(s, p, .020, .965, 1.005, .25, .0075), 9.), (-.20, .94, -.20), (.20, 1.02, .19), .0050, "C_Hips")
    P["buckle"] = Part(lambda p: (lambda q: low(ring(q, .030, .0075), disc(q, .012, .008)))(at(p, 0, .985, -s.reach(.985, .030))), (-.05, .94, -.20), (.05, 1.03, -.06), .0034, "C_Hips", .4)
    P["shorts"] = Part(lambda p: trunk(s, p, .009, .835, .975, .25), (-.21, .81, -.19), (.21, .99, .18), .0056, "C_Hips")
    pair(P, "short", lambda p: s.on_leg(p, .010, .770, .875), *LEG(.77, .88), .0054)
    pair(P, "sock", lambda p: s.on_leg(p, .0045, .10, .665, .0045), *LEG(.10, .67), .0056)
    pair(P, "sock_line", lambda p: both(s.on_leg(p, .0065, .61, .665, .0055), low(np.abs(Y(p) - .650), np.abs(Y(p) - .625)) - .0065), *LEG(.60, .67), .0040, .35)
    pair(P, "knee", lambda p: smax(smax(np.abs(s.leg(p) - .016) - .0075, L((p - V(.060, .540, -.055)) * V(1, .80, .6)) - .056, .006), Z(p) + .01, .005), *LEG(.44, .63), .0044, .35)
    # roller skates with the tail lights of a motorbike
    ft = lambda p: p - V(.058, 0, 0)
    def skate(p):
        q = ft(p); d = ell(q, (0, .070, -.052), (.048, .048, .088)); d = smin(d, cap(q, (0, .080, .020), (0, .235, .010), .047, .054), .030); d = both(d, .030 - Y(p), Y(p) - .215 - .3 * clip(Z(q), -.1, .1)); return low(d, np.hypot(np.hypot(X(q), Z(q) - .012) - .052, Y(p) - .212 - .3 * clip(Z(q), -.1, .1)) - .0095)
    FT = ((-.03, -.07, -.18), (.14, .25, .12))
    pair(P, "skate", skate, *FT, .0050)
    pair(P, "skate_sole", lambda p: (lambda q: low(box(q, (0, .030, -.035), (.040, .011, .102), .010), box(q, (0, .005, -.035), (.012, .022, .085), .006), both(np.hypot(X(q), Z(q) - .012) - .060, np.abs(Y(p) - .150) - .011, -np.hypot(X(q), Z(q) - .012) + .046)))(ft(p)), *FT, .0046, .3)
    whl = lambda p, c, r: (lambda q: smax(np.hypot(Y(q), Z(q)) - r, np.abs(X(q)) - .019, .009))(ft(p) - V(0, *c)); WH = [((-.012, -.112), .048), ((-.012, .038), .048)]
    pair(P, "wheel", lambda p: low(*[np.maximum(whl(p, c, r), -disc(ft(p) - V(0, *c), .030, .05, 0)) for c, r in WH]), *FT, .0045, .3)
    pair(P, "wheel_hub", lambda p: low(*[both(disc(ft(p) - V(0, *c), .031, .022, 0), -both(disc(ft(p) - V(0, *c), .022, .05, 0), .010 - np.hypot(Y(p) - c[0], Z(p) - c[1]), .016 - np.abs(X(ft(p))))) for c, r in WH]), *FT, .0038, .4)
    pair(P, "tail_shell", lambda p: (lambda q: low(disc(at(q, 0, .165, .070), .029, .020, 2, .006), box(q, (0, .115, .062), (.012, .050, .012), .005)))(ft(p)), *FT, .0040, .35)
    pair(P, "tail_light", lambda p: (lambda q: ell(q, (0, .165, .088), (.023, .023, .014)))(ft(p)), *FT, .0036, .4)
    # a spare bicycle wheel on her back and a chequered flag for a scarf
    wq = lambda p: turn(at(p, 0, 1.16, .190), 2, .35); W = .222
    def rim_(p):
        q = wq(p); r = np.hypot(X(q), Y(q)); a = np.arctan2(Y(q), X(q)); n = 16; return low(np.hypot((r - W) * .8, Z(q)) - .0095, both(np.hypot((a / (2 * np.pi / n) % 1 - .5) * 2 * np.pi / n * r, Z(q)) - .0036, r - W, .02 - r), smax(r - .024, np.abs(Z(q)) - .026, .006), disc(q, .040, .005))
    P["rim"] = Part(rim_, (-.27, .90, .14), (.27, 1.44, .24), .0038, "C_UpperChest", .35)
    P["tyre"] = Part(lambda p: (lambda q: (lambda r, a: np.hypot(r - W - .019, Z(q)) - .0165 - .0022 * np.sign(sin(a * 60)))(np.hypot(X(q), Y(q)), np.arctan2(Y(q), X(q))))(wq(p)), (-.28, .88, .15), (.28, 1.45, .23), .0046, "C_UpperChest", .35)
    P["reflector"] = Part(lambda p: low(*[box(wq(p), (.13 * cos(a), .13 * sin(a), 0), (.024, .016, .010), .006) for a in (.6, 3.7)]), (-.18, .98, .15), (.18, 1.34, .23), .0040, "C_UpperChest", .4)
    P["scarf"] = Part(lambda p: smin(np.hypot((np.hypot(X(p) / .090, (Z(p) - .004) / .088) - 1) * .088, (Y(p) - 1.372 - .10 * (Z(p) + .02)) * .75) - .022 - .003 * sin(around(p) * 7 + Y(p) * 60), L(at(p, -.062, 1.362, .078)) - .026, .02), (-.14, 1.32, -.14), (.14, 1.43, .13), .0050, "C_UpperChest")
    tails = [[(-.062, 1.362, .080), (-.13, 1.375, .19), (-.20, 1.32, .30), (-.25, 1.20, .37), (-.33, 1.10, .44), (-.36, .97, .52)], [(-.055, 1.355, .085), (-.09, 1.33, .20), (-.12, 1.20, .30), (-.11, 1.05, .36), (-.15, .91, .43), (-.13, .78, .47)]]; wide = (.016, .038, .046, .050, .052, .050); look = [(0, 1, .4), (.3, .8, .8), (.4, .3, 1), (.7, .3, 1), (.4, .4, 1), (.7, .1, 1)]
    TB = ((-.44, .73, .04), (.0, 1.44, .57))
    P["flag"] = Part(lambda p: low(*[ribbon(p, t, wide, look, .0042) for t in tails]), *TB, .0056, "C_UpperChest", .3, hang=1.36)
    def checks(p):                                # squares along both tails
        d = np.full(p.shape[:-1], 9., np.float32)
        for t in tails:
            q = curve(t, 5); k = np.linspace(0, 1, len(q)); W = np.interp(k, np.linspace(0, 1, len(wide)), wide); F = np.stack([np.interp(k, np.linspace(0, 1, len(look)), [f[i] for f in look]) for i in range(3)], 1); far = np.full(p.shape[:-1], 9., np.float32); run = 0.; mark = far.copy()
            for i in range(len(q) - 1):
                a, ab = q[i], q[i + 1] - q[i]; l = L(ab); f = clip(((p - a) @ ab) / (l * l), 0, 1); e = p - a - f[..., None] * ab; u = ab / l; n = F[i] - (F[i] @ u) * u; n = (n / L(n)).astype(np.float32); v = e @ np.cross(u, n); o = L(e); w = W[i] + (W[i + 1] - W[i]) * f; g = .034; x = (run + f * l) / g; y = v / (w * 2 / 3) + .5; odd = (np.floor(x) + np.floor(y)) % 2; m = np.where(odd > .5, -np.minimum(np.minimum(x % 1, 1 - x % 1) * g, np.minimum(y % 1, 1 - y % 1) * w * 2 / 3), np.minimum(np.minimum(x % 1, 1 - x % 1) * g, np.minimum(y % 1, 1 - y % 1) * w * 2 / 3)); m = both(m, np.abs(v) - w, np.abs(e @ n) - .0062, np.abs(e @ u) - .004); near = o < far; mark = np.where(near, m, mark); far = np.minimum(far, o); run += l
            d = np.minimum(d, mark)
        return d
    P["flag_checks"] = Part(checks, *TB, .0044, "C_UpperChest", .3, hang=1.36)
    P["gloves"] = Part(lambda p: sleeve(s, p, .005, .500, .555, .005), (-.57, 1.24, -.08), (.57, 1.36, .06), .0045, "body")
    return P

# ---- Teru -----------------------------------------------------------------------
def teru(s):
    P = {}
    # a dark, fitted suit under a raincoat worn open
    P["suit"] = Part(lambda p: trunk(s, p, .0080, .84, 1.392, .13, .0055), (-.18, .82, -.20), (.18, 1.40, .18), .0054, "body")
    P["suit_line"] = Part(lambda p: both(s.layer(p, .0105, .0062), low(np.abs(X(p)) - .0055, np.abs(Y(p) - 1.374) - .010), 1.04 - Y(p), Y(p) - 1.386, np.abs(X(p)) - .10, np.where(np.abs(Y(p) - 1.374) < .010, -9., Z(p))), (-.12, 1.02, -.20), (.12, 1.40, .12), .0036, "body", .35)
    pair(P, "legging", lambda p: s.on_leg(p, .007, .24, .95), *LEG(.24, .95), .0060)
    gap = lambda p: .034 + .30 * clip(Y(p) - 1.23, 0, .09) + .10 * clip(1.10 - Y(p), 0, .2)
    out = lambda p: .017 + .030 * clip((np.abs(X(p)) - .30) / .2, 0, 1)
    edge = lambda p: both(.985 - Y(p) - 9 * (np.abs(X(p)) > .16), np.abs(X(p)) - .505, Y(p) - 1.392, np.where((Z(p) < 0) & (np.abs(X(p)) < .16), gap(p) - np.abs(X(p)), -9.))
    P["coat"] = Part(lambda p: smax(np.abs(s.skin(p) - out(p)) - .0065, edge(p), .005), (-.53, .96, -.22), (.53, 1.42, .20), .0058, "body")
    P["coat_line"] = Part(lambda p: both(np.abs(s.skin(p) - out(p)) - .0095, edge(p), low(np.abs(np.abs(X(p)) - .487) - .015, np.where((Z(p) < 0) & (np.abs(X(p)) < .16), np.abs(np.abs(X(p)) - gap(p) - .010) - .010, 9.))), (-.53, .96, -.23), (.53, 1.42, .20), .0044, "body", .3)
    coat_tails(P, "tail", 1.005, [(1.005, .152, .132), (.93, .176, .158), (.75, .212, .196), (.40, .285, .290)], points(5, .400, .17), .52, (-.34, .37, -.33), (.34, 1.02, .34))
    P["belt"] = Part(lambda p: trunk(s, p, .026, .975, 1.012, .25, .0070), (-.22, .95, -.22), (.22, 1.03, .20), .0048, "C_Hips")
    P["buckle"] = Part(lambda p: (lambda q: both(np.maximum(np.abs(X(q)), np.abs(Y(q)) * 1.2) - .032, np.abs(Z(q)) - .008, -(np.maximum(np.abs(X(q)), np.abs(Y(q)) * 1.2) - .019)))(at(p, 0, .993, -s.reach(.993, .036))), (-.05, .95, -.21), (.05, 1.04, -.10), .0034, "C_Hips", .4)
    # the hood lies on the shoulders, tied with a ribbon and a bell
    def hood(p):
        a = np.arctan2(X(p), Z(p) - .010); b = .5 + .5 * cos(a); d = np.hypot(np.hypot(X(p) / 1.08, Z(p) - .010) - .088 - .014 * b, (Y(p) - 1.392 + .045 * (1 - b)) * .75) - .019 - .010 * b - .0025 * sin(a * 6); bag = ell(p, (0, 1.330, .118), (.105, .098, .050)); return smin(d, smax(bag, -ell(p, (0, 1.395, .105), (.082, .080, .034)), .006), .022)
    P["hood"] = Part(hood, (-.15, 1.21, -.13), (.15, 1.46, .19), .0052, "C_UpperChest")
    kz = -.116; P["ribbon"] = Part(lambda p: low(*[rope(p, [(0, 1.318, kz), (x * .040, 1.340, kz - .012), (x * .066, 1.312, kz - .016), (x * .032, 1.300, kz - .010), (0, 1.318, kz)], (.008, .010, .010, .009, .008)) for x in (-1, 1)], *[ribbon(p, [(0, 1.315, kz - .004), (x * .024, 1.255, kz - .036), (x * .034, 1.18, kz - .046)], (.008, .012, .013), [(0, .2, -1)] * 2, .0045) for x in (-1, 1)]), (-.09, 1.16, -.18), (.09, 1.37, -.08), .0040, "C_UpperChest", .3)
    P["bell"] = Part(lambda p: bell(at(p, 0, 1.292, kz - .030), .021), (-.04, 1.25, -.19), (.04, 1.34, -.10), .0028, "C_UpperChest", .4)
    # rubber boots
    ft = lambda p: p - V(.060, 0, 0); BT = ((-.05, -.01, -.19), (.17, .40, .13))
    def boot(p):
        q = ft(p); d = smin(ell(q, (0, .055, -.060), (.052, .054, .088)), cap(q, (0, .07, .016), (0, .38, .020), .054, .071), .035); d = both(d, .010 - Y(p), Y(p) - .345); return smax(d, -both(cap(q, (0, .25, .018), (0, .42, .021), .056, .064), .29 - Y(p)), .004)
    pair(P, "boot", boot, *BT, .0056)
    pair(P, "boot_sole", lambda p: (lambda q: low(smax(np.hypot(X(q) / .060, (Z(q) + .028) / .126) * .060 - .060, np.abs(Y(p) - .010) - .012, .006), np.hypot(np.hypot(X(q), Z(q) - .020) - .069, Y(p) - .342) - .010))(ft(p)), *BT, .0050, .25)
    # the umbrella, furled and slung over the back like a sword, with a wind gauge on its tip
    a, b = V(-.21, .84, .185), V(.235, 1.66, .185); u = (b - a) / L(b - a); n = V(0, 0, 1); along = lambda p: (p - a) @ u; side = np.cross(u, n); ln = float(L(b - a))
    def furled(p):
        h = along(p); e = p - a - h[..., None] * u; x, z = e @ side, e @ n; k = clip((h - .16) / (ln - .24), 0, 1); r_ = .014 + .036 * clip(np.sin(np.pi * clip(k * .92 + .08, 0, 1)), 0, 1) ** .7 * (1 - .35 * k); return smax((np.hypot(x, z) - r_ * (1 + .13 * np.cos(np.arctan2(z, x) * 8 + h * 5))) * .8, both(.15 - h, h - ln + .07), .006)
    P["umbrella"] = Part(furled, (-.25, .85, .11), (.27, 1.66, .26), .0048, "C_UpperChest", .3)
    P["umbrella_line"] = Part(lambda p: both(furled(p) - .0035, low(np.abs(along(p) - .30), np.abs(along(p) - .175)) - .010), (-.25, .85, .11), (.27, 1.66, .26), .0040, "C_UpperChest", .35)
    P["umbrella_rod"] = Part(lambda p: low(cap(p, a + u * .02, b, .0090, .0070), rope(p, [a + u * .03, a - u * .03, a - u * .075 + side * .030, a - u * .055 + side * .070, a - u * .010 + side * .075], (.0135,) * 2)), (-.34, .74, .15), (.27, 1.70, .22), .0046, "C_UpperChest", .3)
    cups = [i * 2 * np.pi / 3 + .4 for i in range(3)]; tip = b + V(0, .004, 0)
    P["wind_arms"] = Part(lambda p: (lambda q: low(L(q) - .014, *[cap(q, (0, 0, 0), (.070 * cos(c), 0, .070 * sin(c)), .0048, .0044) for c in cups]))(at(p, *tip)), tip - V(.09, .03, .09), tip + V(.09, .03, .09), .0036, "C_UpperChest", .35)
    P["wind_cups"] = Part(lambda p: low(*[(lambda q, m: both(np.abs(L(q) - .026) - .0042, -(q @ m)))(at(p, tip[0] + .082 * cos(c), tip[1], tip[2] + .082 * sin(c)), V(-sin(c), 0, cos(c))) for c in cups]), tip - V(.12, .04, .12), tip + V(.12, .04, .12), .0036, "C_UpperChest", .4)
    def strap(p): c, d = V(.135, 1.37, 0), V(-.155, 1.03, 0); w = (d - c) / L(d - c); m = V(-w[1], w[0], 0); return both(np.abs(s.skin(p) - .031) - .0052, np.abs((p - c) @ m) - .014, np.abs(X(p)) - .19, 1.01 - Y(p), Y(p) - 1.40)
    P["strap"] = Part(strap, (-.21, .99, -.22), (.21, 1.42, .20), .0046, "body", .3)
    # sun, cloud and rain hang from the belt: whichever rings first is the forecast
    signs = [V(.150, .885, -.135), V(.185, .870, -.085), V(.112, .870, -.165)]; flat = lambda p, c: (p - c) * V(1, 1, 1)
    P["sun"] = Part(lambda p: (lambda q: both(low(np.hypot(X(q), Y(q)) - .020, np.hypot(X(q), Y(q)) - .034 + .55 * np.abs((np.arctan2(Y(q), X(q)) / (np.pi / 4)) % 1 - .5) * .048 - .003), np.abs(Z(q)) - .007))(flat(p, signs[0])), signs[0] - .05, signs[0] + .05, .0030, "C_Hips", .45)
    P["cloud"] = Part(lambda p: low(*[ell(p, signs[1] + V(x * .3, y, -x), (r_, r_, r_)) for x, y, r_ in ((-.020, -.004, .015), (.002, .006, .020), (.022, -.004, .015))]), signs[1] - .05, signs[1] + .05, .0034, "C_Hips", .45)
    P["rain"] = Part(lambda p: (lambda q: smin(L(q) - .017, cap(q, (0, 0, 0), (0, .032, 0), .012, .002), .008))(at(p, *signs[2])), signs[2] - .05, signs[2] + .05, .0032, "C_Hips", .45)
    P["sign_string"] = Part(lambda p: low(*[cap(p, c + V(0, .018, 0), V(c[0] * .93, .985, c[2] * .97), .0034, .0034) for c in signs]), (.09, .86, -.19), (.21, 1.0, -.06), .0032, "C_Hips", .5)
    return P

# ---- Goro -----------------------------------------------------------------------
def goro(s):
    P = {}; hc = V(0, 1.800, .0); belly = lambda p: .030 * np.exp(-((Y(p) - 1.27) / .13) ** 2) * clip(-Z(p) * 12, 0, 1)
    # a headband tied at the back
    tilt = lambda p: Y(p) - 1.812 + .20 * (Z(p) + .06); hull = lambda p: ell(p, (0, 1.790, .004), (.125, .130, .136))
    P["band"] = Part(lambda p: both(np.abs(hull(p) - .002) - .0075, np.abs(tilt(p)) - .017 - .002 * sin(around(p) * 11)), (-.15, 1.74, -.17), (.15, 1.86, .17), .0044, "C_Head", .3)
    P["band_spot"] = Part(lambda p: both(np.abs(hull(p) - .003) - .0085, np.hypot(X(p), tilt(p)) - .013, Z(p)), (-.03, 1.78, -.17), (.03, 1.85, -.10), .0028, "C_Head", .5)
    P["band_ends"] = Part(lambda p: low(L(at(p, 0, 1.775, .150) * V(1, 1.2, 1)) - .021, *[ribbon(p, [(0, 1.775, .150), (x * .045, 1.765, .215), (x * .060 + .02, 1.690, .265), (x * .085 + .03, 1.630, .320), (x * .080 + .03, 1.545, .345)], (.012, .017, .019, .019, .016), [(0, 1, .3), (0, .9, .6), (x * .5, .4, 1), (0, .7, 1), (x * .6, .2, 1)], .0042) for x in (-1, 1)]), (-.10, 1.50, .11), (.16, 1.83, .38), .0044, "C_Head", .3, hang=1.78)
    a, b = V(.018, 1.681, -.112), V(.105, 1.655, -.222); on = lambda t: a + (b - a) * t
    P["stick"] = Part(lambda p: cap(p, a, on(1.12), .0032, .0032), (.0, 1.63, -.25), (.13, 1.70, -.10), .0026, "C_Head", .5)
    for i, t in enumerate((.42, .70, .98)): P[f"ball_{i}"] = Part(lambda p, t=t: L(p - on(t)) - .0185, on(t) - .025, on(t) + .025, .0040, "C_Head", .5)
    # a festival coat over bandages, a wide sash, wrapped shins
    P["bandage"] = Part(lambda p: smax(np.abs(s.skin(p) - .010 - belly(p) * .8 - .0022 * sin((Y(p) + .10 * X(p)) * 190)) - .0065, both(1.16 - Y(p), Y(p) - 1.468, np.abs(X(p)) - .155), .004), (-.19, 1.14, -.21), (.19, 1.49, .18), .0052, "body")
    big = lambda p: .024 + belly(p) + .018 * clip((np.abs(X(p)) - .10) / .1, 0, 1) + .055 * clip((1.22 - Y(p)) / .25, 0, 1) * (np.abs(X(p)) < .3)
    gap = lambda p: .070 + .22 * clip(1.25 - Y(p), 0, .3) - .16 * clip(Y(p) - 1.45, 0, .1)
    def happi(p):
        x = np.abs(X(p)); body = smax(np.abs(s.skin(p) - big(p)) - .0075, both(1.005 - Y(p) - 9 * (x > .28), Y(p) - 1.640, np.where((Z(p) < 0) & (x < .3), gap(p) - x, -9.), x - .27), .006); r = np.hypot(Y(p) - 1.530 + .22 * clip(x - .2, 0, .3), Z(p) + .005) - .066 - .16 * clip(x - .14, 0, .4); return smin(body, smax(np.abs(r) - .0075, both(.165 - x, x - .435), .006), .022)
    P["happi"] = Part(happi, (-.46, .98, -.26), (.46, 1.66, .24), .0068, "coat")
    P["happi_band"] = Part(lambda p: smax(np.abs(s.skin(p) - big(p) - .004) - .0100, both(np.where(Z(p) < .02, np.abs(np.abs(X(p)) - gap(p) - .020) - .021, 9.), .998 - Y(p), Y(p) - 1.625), .004), (-.21, .98, -.26), (.21, 1.65, .05), .0050, "coat", .3)
    P["happi_cuff"] = Part(lambda p: (lambda x: both(np.abs(np.hypot(Y(p) - 1.530 + .22 * clip(x - .2, 0, .3), Z(p) + .005) - .066 - .16 * clip(x - .14, 0, .4)) - .0115, np.abs(x - .417) - .016))(np.abs(X(p))), (-.46, 1.34, -.15), (.46, 1.62, .14), .0052, "coat", .3)
    coat_tails(P, "tail", 1.03, [(1.03, .205, .185), (.90, .222, .205), (.62, .285, .290)], points(6, .640, .12), .55, (-.34, .60, -.33), (.34, 1.05, .34), folds=6)
    P["happi_hem"] = Part(lambda p: both(np.abs(s.skin(p) - big(p)) - .0100, np.abs(X(p)) - .27, np.where(Z(p) < 0, gap(p) + .035 - np.abs(X(p)), -9.), low(np.abs(Y(p) - 1.030) - .008, np.hypot((around(p) / .42 % 1 - .5) * .42 * .19, Y(p) - 1.075) - .021)), (-.30, .99, -.26), (.30, 1.11, .26), .0042, "coat", .3)
    P["obi"] = Part(lambda p: low(both(np.abs(s.skin(p) - .018 - belly(p) - .003 * sin((Y(p) + .06 * X(p)) * 210)) - .009, np.abs(Y(p) - 1.165) - .058, np.abs(X(p)) - .24)), (-.21, 1.09, -.24), (.21, 1.24, .19), .0052, "C_Spine")
    P["obi_knot"] = Part(lambda p: (lambda p: low(L(at(p, -.045, 1.150, -.185) * V(1, 1.2, 1.2)) - .028, *[ribbon(p, [(-.045, 1.145, -.190), (-.045 + x, 1.08, -.205), (-.045 + x * 1.3, .98, -.200)], (.014, .020, .024), [(0, 0, 1)] * 2, .0060) for x in (-.025, .022)]))(at(p, 0, 0, .185 - s.reach(1.15, .034))), (-.13, .94, -.24), (.04, 1.20, -.08), .0046, "C_Hips", .3)
    P["trousers"] = Part(lambda p: trunk(s, p, .012, .985, 1.16, .25), (-.22, .97, -.20), (.22, 1.18, .19), .0066, "C_Hips")
    pair(P, "trouser", lambda p: smax(np.abs(s.leg(p) - .014 - .022 * clip((1.02 - Y(p)) / .3, 0, 1) + .030 * clip((.50 - Y(p)) / .12, 0, 1)) - .0065, both(.36 - Y(p), Y(p) - 1.03), .005), *LEG(.34, 1.04), .0066)
    P["wraps"] = Part(lambda p: sleeve(s, p, .008 + .0025 * sin(np.abs(X(p)) * 300 + Y(p) * 60), .465, .600, .0065), (-.62, 1.45, -.10), (.62, 1.61, .08), .0050, "body")
    pair(P, "boot", people.boot, (-.06, .06, -.08), (.17, .44, .17), .0060)
    # his wok, once a satellite dish, and a ladle as long as a spear
    wc, wn = V(.015, 1.30, .275), (.10, .16, 1); wq = lambda p: frame(p, wc, wn); WR = .305; bowl_ = lambda q: WR * .36 * (1 - (np.hypot(X(q), Y(q)) / WR) ** 2)
    P["wok"] = Part(lambda p: (lambda q: smax(np.abs(Z(q) - bowl_(q)) * .80 - .0065, np.hypot(X(q), Y(q)) - WR, .005))(wq(p)), (-.32, .97, .18), (.34, 1.64, .44), .0058, "C_UpperChest", .22)
    P["wok_rim"] = Part(lambda p: (lambda q: low(np.hypot(np.hypot(X(q), Y(q)) - WR, Z(q)) - .0115, *[both(np.abs(np.hypot(X(q), Y(q)) - r) - .0035, np.abs(Z(q) - bowl_(q) - .004) - .0065) for r in (.11, .20)], *[rope(q, [(x * WR * .97, -.055, 0), (x * (WR + .055), -.040, .01), (x * (WR + .055), .040, .01), (x * WR * .97, .055, 0)], (.0115,) * 4) for x in (-1, 1)]))(wq(p)), (-.38, .97, .16), (.40, 1.64, .46), .0050, "C_UpperChest", .25)
    P["dish_horn"] = Part(lambda p: (lambda q: low(*[cap(q, (WR * .8 * sin(a), WR * .8 * cos(a), WR * .13), (0, 0, .200), .0060, .0060) for a in (0, 2.1, 4.2)], disc(at(q, 0, 0, .205), .030, .024, 2, .006)))(wq(p)), (-.32, 1.0, .22), (.34, 1.62, .56), .0046, "C_UpperChest", .3)
    m0, m1 = V(-.30, .86, .215), V(.285, 1.98, .215); u = (m1 - m0) / L(m1 - m0); lc = m1 + u * .075 + V(0, 0, -.035); lq = lambda p: frame(p, lc, (-.3, .5, -.85))
    P["ladle_grip"] = Part(lambda p: low(cap(p, m0, m1 + u * .02, .0165, .0150), L(p - m0) - .024), (-.34, .82, .17), (.33, 2.02, .26), .0054, "C_UpperChest", .25)
    P["ladle"] = Part(lambda p: (lambda q: low(both(np.abs(L(q) - .088) - .0055, Z(q) - .020), np.hypot(np.hypot(X(q), Y(q)) - .086, Z(q) - .020) - .0085, cap(p, m1 - u * .03, m1 + u * .03, .0225, .0190)))(lq(p)), (.18, 1.92, .06), (.44, 2.18, .32), .0046, "C_UpperChest", .3)
    # a steamer of dumplings at his hip
    sc = (-.268, 1.030, -.010); sq = lambda p: at(p, *sc); cr = lambda p: np.hypot(X(p) - sc[0], Z(p) - sc[2])
    P["steamer"] = Part(lambda p: low(*[smax(cr(p) - .078, np.abs(Y(p) - sc[1] - y) - .026, .006) for y in (-.030, .028)]), (-.36, .95, -.10), (-.18, 1.10, .08), .0050, "C_Hips", .25)
    P["steamer_rim"] = Part(lambda p: low(*[np.hypot(cr(p) - .079, Y(p) - sc[1] - y) - .0072 for y in (-.052, -.006, .052)]), (-.37, .95, -.11), (-.17, 1.10, .10), .0046, "C_Hips", .3)
    P["cakes"] = Part(lambda p: low(*[ell(p, (sc[0] + .036 * sin(a), sc[1] + .066, sc[2] + .036 * cos(a)), (.032, .028, .032)) for a in (0, 2.1, 4.2)]), (-.35, 1.04, -.09), (-.19, 1.14, .07), .0048, "C_Hips", .3)
    return P

# ---- Yara -----------------------------------------------------------------------
def yara(s):
    P = {}
    # a dress that is short in front and falls into long tails behind, with piano keys along the hem
    prof = [(1.00, .142, .124), (.93, .160, .142), (.82, .190, .176), (.60, .240, .240), (.25, .320, .350)]
    hem = lambda th: .790 - .46 * clip((np.abs(th) - .75) / 2.1, 0, 1) ** 1.25 + .018 * sin(th * 9)
    dress = lambda p: tails(p, .985, prof, hem, -9., 9, .075)
    P["gown"] = Part(lambda p: dress(p)[0], (-.36, .28, -.30), (.36, 1.0, .40), .0066, "skirt", hang=.86)
    P["lining"] = Part(lambda p: (lambda g: both(np.abs(g[1] + .010) * .9 - .0042, g[3] + .006, Y(p) - .93))(dress(p)), (-.35, .28, -.29), (.35, .95, .39), .0062, "skirt", hang=.86)
    neckline = lambda p: 1.300 + .018 * np.exp(-((np.abs(X(p)) - .055) / .035) ** 2) * (Z(p) < 0) - .055 * (Z(p) > .02) * clip(Z(p) * 14, 0, 1)
    P["bodice"] = Part(lambda p: smax(s.layer(p, .0075, .0060), both(.965 - Y(p), Y(p) - neckline(p), np.abs(X(p)) - .150), .005), (-.18, .95, -.19), (.18, 1.35, .15), .0054, "body")
    P["bodice_edge"] = Part(lambda p: both(s.layer(p, .0085, .0095), np.abs(Y(p) - neckline(p) + .004) - .0085, np.abs(X(p)) - .145), (-.18, 1.18, -.20), (.18, 1.35, .16), .0040, "body", .3)
    N = 46; key = lambda p: (lambda g: (g, -g[3], (g[2] / (2 * np.pi / N)) % 1))(dress(p)); KB = ((-.36, .27, -.30), (.36, .90, .40))
    P["keys"] = Part(lambda p: (lambda g, y, k: both(np.abs(g[1] - .003) * .9 - .0085, y - .088, .004 - y, (np.abs(k - .5) - .452) * .035))(*key(p)), *KB, .0048, "skirt", .3, hang=.86)
    P["keys_black"] = Part(lambda p: (lambda g, y, k: both(np.abs(g[1] - .007) * .9 - .0105, y - .088, .038 - y, (.5 - np.abs(k - .5) - .27) * .035, np.where(np.isin(np.floor(g[2] / (2 * np.pi / N) + .5) % 7, (0, 3)), 9., -9.)))(*key(p)), *KB, .0042, "skirt", .3, hang=.86)
    P["hem_line"] = Part(lambda p: (lambda g, y, k: both(np.abs(g[1]) * .9 - .0120, low(np.abs(y - .094) - .0060, np.abs(y - .002) - .0045)))(*key(p)), *KB, .0046, "skirt", .3, hang=.86)
    def rec(p, part):                             # a record at each hip
        q = frame(sx(p), (.176, .905, -.030), (1, .14, -.35)); k = np.hypot(X(q), Y(q)); return {"vinyl": both(smax(k - .078, np.abs(Z(q)) - .0045, .002), .005 - k), "label": both(np.abs(k - .016) - .0120, np.abs(Z(q)) - .0065)}[part]
    RB = ((-.24, .81, -.14), (.24, 1.0, .08))
    P["records"] = Part(lambda p: rec(p, "vinyl"), *RB, .0042, "C_Hips", .35); P["labels"] = Part(lambda p: rec(p, "label"), *RB, .0032, "C_Hips", .4)
    P["waist"] = Part(lambda p: low(trunk(s, p, .013, .955, .995, .25, .0070), 9.), (-.20, .93, -.20), (.20, 1.02, .18), .0048, "C_Hips", .3)
    # a shawl of stage lights: wires from shoulder to shoulder
    drape = lambda p: s.skin(p) - .016 - .10 * clip(1.32 - Y(p), 0, .1) * (np.abs(X(p)) > .16); wires = [(1.330, .075)]
    sag = lambda p, i: Y(p) - wires[i][0] + wires[i][1] * (1 - (clip(np.abs(X(p)), 0, .24) / .24) ** 2) * np.where(Z(p) < 0, .55, .9)
    P["wires"] = Part(lambda p: both(low(*[np.hypot(sag(p, i), drape(p)) for i in range(1)]) - .0048, np.abs(X(p)) - .262), (-.29, 1.13, -.22), (.29, 1.42, .20), .0040, "body", .3)
    lamps = [(x + .021 * (i % 2), i, z) for i in range(1) for z in (-1, 1) for x in np.linspace(-.21, .19, 9)]
    def bulbs(p, r, up):
        d = np.full(p.shape[:-1], 9., np.float32); f = drape(p)
        for x, i, z in lamps: d = np.minimum(d, np.where(Z(p) * z > 0, L(np.stack([X(p) - x, (sag(p, i) + .016 - up) * .85, f - .006], -1)) - r, 9.))
        return d
    P["bulbs"] = Part(lambda p: bulbs(p, .0120, 0.), (-.27, 1.12, -.23), (.27, 1.38, .20), .0036, "body", .4)
    P["sockets"] = Part(lambda p: bulbs(p, .0082, .014), (-.27, 1.12, -.23), (.27, 1.38, .20), .0034, "body", .4)
    # big headphones, a star in her hair
    hq = lambda p: at(p, 0, 1.595, .012)
    P["phones_band"] = Part(lambda p: (lambda q: both(np.hypot((np.hypot(X(q) / .134, Y(q) / .152) - 1) * .142, Z(q)) - .0095 - .004 * (np.abs(X(q)) < .06), -Y(q) - .0))(hq(p)), (-.16, 1.58, -.02), (.16, 1.78, .05), .0044, "C_Head", .3)
    P["phones"] = Part(lambda p: (lambda q: low(disc(q, .050, .013, 0, .008), disc(q - V(.012, 0, 0), .036, .012, 0, .006)))(sx(p) - V(.142, 1.575, .010)), (-.18, 1.50, -.06), (.18, 1.64, .08), .0040, "C_Head", .35)
    P["phones_ring"] = Part(lambda p: (lambda q: low(ring(q, .043, .0050, 0), disc(q, .014, .014, 0, .003)))(sx(p) - V(.156, 1.575, .010)), (-.18, 1.52, -.05), (.18, 1.63, .07), .0034, "C_Head", .4)
    P["phones_pad"] = Part(lambda p: disc(sx(p) - V(.124, 1.575, .010), .040, .013, 0, .008), (-.15, 1.52, -.05), (.15, 1.63, .07), .0045, "C_Head", .3)
    def star(p, c, n, r): q = frame(p, c, n); a = np.arctan2(X(q), Y(q)); k = np.hypot(X(q), Y(q)); w = np.abs(((a / (2 * np.pi / 5) + .5) % 1 - .5) * 2 * np.pi / 5); d = k * sin(w + .0) * .9 + k * cos(w) * .36 - r * .36; return smax(d, np.abs(Z(q)) - .011 + .10 * k, .006)
    P["star"] = Part(lambda p: low(star(p, (.092, 1.672, -.082), (.62, .45, -.65), .036), star(p, (0, 1.262, -.132), (0, .1, -1), .024)), (-.05, 1.22, -.17), (.15, 1.73, -.03), .0032, lambda v: {"C_Head": (v[:, 1] > 1.45) * 1., "C_UpperChest": (v[:, 1] <= 1.45) * 1.}, .4)
    P["gloves"] = Part(lambda p: sleeve(s, p, .005, .275, .545, .0050), (-.56, 1.30, -.08), (.56, 1.44, .07), .0048, "body")
    P["glove_edge"] = Part(lambda p: both(s.layer(p, .009, .0075), np.abs(np.abs(X(p)) - .282 - .006 * sin(np.arctan2(Y(p) - 1.37, Z(p)) * 7)) - .0085), (-.31, 1.29, -.09), (.31, 1.45, .08), .0042, "body", .3)
    pair(P, "stocking", lambda p: s.on_leg(p, .0045, .40, .735, .0045), *LEG(.40, .74), .0056)
    pair(P, "stocking_top", lambda p: s.on_leg(p, .0075, .722, .742, .0060), *LEG(.72, .75), .0040, .35)
    pair(P, "boot", lambda p: smax(np.abs(s.leg(p) - .010 - .012 * clip((Y(p) - .36) / .1, 0, 1)) - .0065, both(.075 - Y(p), Y(p) - .475 - .035 * cos(np.arctan2(X(p) - .055, -Z(p) + .02))), .005), *LEG(.07, .52), .0054)
    pair(P, "boot_trim", lambda p: both(np.abs(s.leg(p) - .012 - .012 * clip((Y(p) - .36) / .1, 0, 1)) - .0085, low(np.abs(Y(p) - .468 - .035 * cos(np.arctan2(X(p) - .055, -Z(p) + .02))) - .008, np.abs(Y(p) - .175) - .008)), *LEG(.15, .53), .0042, .35)
    P["choker"] = Part(lambda p: both(np.abs(np.hypot(X(p), (Z(p) - .014) * .97) - .046) - .0050, np.abs(Y(p) - 1.428 - .25 * (Z(p) - .01)) - .009), (-.07, 1.39, -.06), (.07, 1.47, .09), .0036, "C_Neck", .4)
    # her microphone, in the right hand
    h = s.at["R_Hand"] + np.array([.074, -.021, .029]); mq = lambda p: at(p, *h)
    P["mic"] = Part(lambda p: (lambda q: low(cap(q, (0, 0, .075), (0, 0, -.115), .0150, .0190), disc(at(q, 0, 0, -.130), .030, .012), both(np.abs(np.hypot(X(q), Z(q) + .188) - .046) - .0075, np.abs(Y(q)) - .012), np.maximum(ell(q, (0, 0, -.188), (.049, .037, .058)), (np.abs((Z(q) / .017) % 1 - .5) - .26) * .017)))(mq(p)), h - V(.065, .055, .265), h + V(.065, .055, .10), .0034, "R_Hand", .35)
    P["mic_mesh"] = Part(lambda p: ell(mq(p), (0, 0, -.188), (.044, .032, .053)), h - V(.06, .05, .26), h + V(.06, .05, -.12), .0045, "R_Hand", .3)
    P["mic_cable"] = Part(lambda p: rope(mq(p), [(0, 0, .07), (0, -.01, .12), (.03, -.035, .15), (.05, -.02, .11), (.03, .01, .10), (.0, .0, .15), (-.02, -.04, .20), (.01, -.07, .22)], (.0062, .0062)), h - V(.05, .11, -.04), h + V(.08, .05, .26), .0036, "R_Hand", .35)
    return P

# ---- bodies: which sample, what is left of its own clothes, new colours for its pictures --------------
anything = lambda c: np.ones(len(c), bool)
def cut_mesh(j, blob, rule):
    """Drops the triangles for which rule(material name, middle of the triangle) is false, and keeps the file valid."""
    more = bytearray(blob)
    for node in j["nodes"]:
        if "mesh" not in node: continue
        for prim in j["meshes"][node["mesh"]]["primitives"]:
            t = accessor(j, blob, prim["indices"]).reshape(-1, 3); v = accessor(j, blob, prim["attributes"]["POSITION"]); keep = rule(j["materials"][prim["material"]]["name"], v[t].mean(1))
            if keep.all(): continue
            t = t[keep] if keep.any() else np.zeros((1, 3), t.dtype); more.extend(b"\0" * (-len(more) % 4)); a = j["accessors"][prim["indices"]]; kind = {5123: np.uint16, 5125: np.uint32, 5121: np.uint8}[a["componentType"]]; data = t.astype(kind).tobytes()
            j["bufferViews"].append({"buffer": 0, "byteOffset": len(more), "byteLength": len(data)}); more.extend(data); j["accessors"].append({"bufferView": len(j["bufferViews"]) - 1, "componentType": a["componentType"], "count": t.size, "type": "SCALAR"}); prim["indices"] = len(j["accessors"]) - 1
    return bytes(more)
none = lambda c: np.zeros(len(c), bool)
def rule(hide=(), hair=None, legs=None):
    def f(name, c):
        if any(h in name for h in hide): return none(c)
        if "HAIR" in name and hair: return hair(name, c)
        if legs and any(k in name for k in ("Body", "Shoes")): return legs(c)
        return anything(c)
    return f
CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours, clothes its fit includes
    "nilo": ("HairSample_Male", "HairSample_Male", nilo, rule(("Bottoms",), legs=lambda c: ~((c[:, 0] < .0) & (c[:, 1] < .535))), ((70, 26, 8), (255, 176, 70)), ("Bottoms", "Shoes")),
    "lian": ("Darkness_Shibu", "HairSample_Female", lian, rule(("Tops", "Shoes"), legs=lambda c: c[:, 1] > .13), ((96, 10, 20), (255, 150, 60)), ("Tops", "Shoes")),
    "teru": ("Vita", "HairSample_Female", teru, rule(("Tops", "Shoes", "HAIR_03"), legs=lambda c: c[:, 1] > .29), ((20, 60, 120), (170, 235, 255)), ("Tops", "Shoes")),
    "goro": ("Sakurada_Fumiriya", "HairSample_Male", goro, rule(("Tops", "Bottoms", "AccessoryNeck")), ((40, 22, 14), (200, 130, 80)), ("Tops", "Bottoms", "Shoes", "AccessoryNeck")),
    "yara": ("Victoria_Rubin", "HairSample_Female", yara, rule(("Tops", "HAIR_03"), legs=anything), ((10, 70, 60), (120, 255, 200)), ("Tops", "Shoes")),
}
GLOVES = {}      # who has white gloves painted on the hands: how far from the middle they begin, in the T-pose
def gloved(j, blob, im, x):
    from PIL import ImageDraw
    im = im.convert("RGB"); d = ImageDraw.Draw(im); w, h = im.size
    for m in j["meshes"]:
        for q in m["primitives"]:
            if "Body" not in j["materials"][q["material"]]["name"]: continue
            t = accessor(j, blob, q["indices"]).reshape(-1, 3).astype(int); v = accessor(j, blob, q["attributes"]["POSITION"]); uv = accessor(j, blob, q["attributes"]["TEXCOORD_0"])
            for a in t[np.abs(v[t][:, :, 0]).min(1) > x]: c = [(float(u * w), float(y * h)) for u, y in uv[a]]; d.polygon(c, (252, 253, 255), (252, 253, 255)); d.line([*c, c[0]], (252, 253, 255), 3)
    return im
def png(im): b = io.BytesIO(); im.save(b, "PNG"); return b.getvalue()
def body(folder, who):
    sample, skin, _, keep, eyes, _ = CAST[who]; j, blob, img = read_vrm(folder / f"{sample}.vrm"); blob = cut_mesh(j, blob, keep); donor = read_vrm(folder / f"{skin}.vrm")[2]; one = lambda pics, end: next(v for k, v in pics.items() if k.endswith(end)); key = lambda end: next(k for k in img if k.endswith(end)); painted = {}
    skin_ = one(donor, "Body_00").resize((1024, 1024), Image.LANCZOS); painted[key("Body_00")] = png(gloved(j, blob, skin_, GLOVES[who]) if who in GLOVES else skin_)
    face = one(read_vrm(folder / "HairSample_Female.vrm")[2], "Face_00") if who == "teru" else one(img, "Face_00"); painted[key("Face_00")] = png(face.resize((1024, 1024), Image.LANCZOS))
    for n in [n for n in img if "_Hair" in n and not n.endswith(("nml", "spe"))]:     # hair keeps its strands and loses its colour, so that the game can tint it
        a = np.asarray(img[n].convert("RGBA")).astype(np.float32); g = a[..., :3] @ V(.35, .4, .25); on = a[..., 3] > 9; lo_, hi_ = np.percentile(g[on], (3, 97)) if on.any() else (0, 255); a[..., :3] = (120 + 135 * clip((g - lo_) / max(hi_ - lo_, 1), 0, 1))[..., None]; painted[n] = png(Image.fromarray(a.astype(np.uint8)))
    iris = next(n for n in img if "EyeIris" in n); tint(img[iris], *eyes, 1.9).save(OUT / f"{who}_iris.png"); gone = {iris} | {n for n in img if n.endswith(("Onepiece_01", "Tops_01", "Bottoms_01", "Shoes_01", "Accessory_01"))}
    if who == "nilo": tint(img["M00_006_01_Tops_01"], (28, 74, 74), (150, 222, 200), 1.05).resize((1024, 1024), Image.LANCZOS).save(OUT / "nilo_top.png")
    if who in ("nilo", "goro", "yara"): tint(one(img, "Shoes_01"), *{"nilo": ((60, 32, 24), (206, 132, 78)), "goro": ((34, 26, 30), (132, 104, 104)), "yara": ((26, 22, 48), (110, 104, 170))}[who], 1.6).save(OUT / f"{who}_boots.png")
    slim(j, blob, gone, f"{who}_body.glb", painted)

def main(folder, names):
    folder = pathlib.Path(folder); made = []
    for who in names:
        sample, _, shapes, _, _, off = CAST[who]; src = folder / f"{sample}.vrm"; body(folder, who); s = Fit(src, ("HAIR", "Face", "Eye", "AccessoryNeck", *off), (lambda p: ~((p[:, 0] < 0) & (p[:, 1] < .5))) if who == "nilo" else (lambda p: np.ones(len(p), bool)))
        parts = shapes(s); start = len(JOBS); JOBS.extend(parts.values()); made.append((who, s, parts, start))
    with mp.get_context("fork").Pool(4) as pool: done = pool.map(work, range(len(JOBS)), 1)
    for who, s, parts, start in made:
        meshes = {k: done[start + i] for i, k in enumerate(parts)}; write_glb(OUT / f"{who}_gear.glb", "Gear", meshes, s.B, lambda part, v: s.weights(parts[part].on, v)[:2])
if __name__ == "__main__": main(sys.argv[1], sys.argv[2:] or list(CAST))

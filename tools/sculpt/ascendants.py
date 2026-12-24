"""The Ascendants, the faction that rules with monsters: three grunts who wear living monsters as armour, and their champion.

The owner chose on 24 December 2026: the armour breathes, opens its eyes and bites; the common one and the specialist show
their faces and hair, only the elite covers the face; out of his giant armour the leader is a huge champion full of scars,
bare-chested, in a cloak of monster hide. Names, colours and weapons are Claude's picks, open to change.

After the first pictures the owner asked for the common one and the elite again: something between a tribe and a machine, less
like a cartoon, no usual armour, but beasts that grow together with these people, in the grey of their city.

asc_common    the common one: bare-chested; a grey beast has grown into one side of him, its head on his shoulder, his arm its foreleg
asc_seer      the specialist: a monster with one great eye rides on her back and looks over her shoulders on four necks
asc_brute     the elite: the beast has closed over him; a carved mask, antlers that are half aerial, only his chest is still his own
asc_champion  the leader on foot

Usage: python tools/sculpt/ascendants.py <folder with the samples> [names]. Needs what trainers.py needs.
Colours are in godot/showcase/ascendants.gd.
"""
import trainers as T
from trainers import *
from act2_trainers import sizes, bare, gloves, off
from wild_raiders import TAU, belt_, boots, slacks, strand, tail_of_hair

FOLDER = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else None

# ---- what living armour is made of ---------------------------------------------------------------------
def surf(s, x, y, out, back=False):
    """The point `out` above the body in front of (x, y), or behind it."""
    z = np.linspace(-.32, 0, 321, dtype=np.float32) * (-1 if back else 1); d = s.skin(np.stack([0 * z + x, 0 * z + y, z], -1)[:, None])[:, 0]; hit = np.argmax(d < out); return V(x, y, z[hit] if d[hit] < out else 0)
def almond(q, r, open_=.72):
    """The distance to the outline of an eye, seen from the front, r half as wide as it."""
    w, h = r * 1.25, r * open_; R = (w * w + h * h) / (2 * h); return np.hypot(X(q), np.abs(Y(q)) + R - h) - R
class Eyes:
    """Eyes that look out of the armour: each a place, a direction, a size and a tilt."""
    def __init__(self): self.all = []
    def add(self, c, n, r, tilt=0., open_=.72): self.all.append((V(*c), V(*n), r, tilt, open_)); return self
    def put(self, P, on, name="eye", h=.0038):
        c = np.array([e[0] for e in self.all]); r = max(e[2] for e in self.all) * 1.8; B = (c.min(0) - r, c.max(0) + r)
        def each(p, f):
            d = np.full(p.shape[:-1], 9., np.float32)
            for c, n, r, tilt, o in self.all: d = np.minimum(d, f(turn(frame(p, c, n), 2, tilt), r, o))
            return d
        P[name] = Part(lambda p: each(p, lambda q, r, o: smax(ell(q, (0, 0, -.1 * r), (1.3 * r, 1.1 * r, .52 * r)), almond(q, r, o) - .06 * r, .002)), *B, h, on, .3)
        P[name + "_slit"] = Part(lambda p: each(p, lambda q, r, o: ell(q, (0, 0, .16 * r), (.17 * r, .54 * r * min(o / .72, 1), .42 * r))), *B, h * .85, on, .35)
        P[name + "_lid"] = Part(lambda p: each(p, lambda q, r, o: np.hypot(almond(q, r, o) - .10 * r, Z(q) + .02 * r) - .21 * r - .05 * r * np.abs(X(q)) / r), *B, h, on, .3)
def spikes(p, all_):
    """Teeth, thorns and claws: each a root, a tip and a width."""
    d = np.full(p.shape[:-1], 9., np.float32)
    for a, b, r in all_: d = np.minimum(d, cap(p, a, b, r, .0008))
    return d
def around_all(all_, g=.03): c = np.array([x for a, b, r in all_ for x in (a, b)]); return c.min(0) - g, c.max(0) + g
def teeth(P, all_, on, name="tooth", h=.0034): P[name] = Part(lambda p: spikes(p, all_), *around_all(all_), h, on, .35)
def claws(p, ways, r0, r1): return low(*[rope(p, w, (r0, r0 * .92, r0 * .75, r1), n=6) for w in ways])
def bands(y, step, deep): """Overlapping rings, like the back of a woodlouse."""; k = (y / step) % 1; return deep * (k ** 1.5)

# ---- the suit they all wear beneath, of dark cloth and steel seams -------------------------------------
def suit(P, s, w, arms=.590, out=.0085):
    hip, neck, h, arm = sizes(s)
    P["suit"] = Part(lambda p: smax(np.abs(s.skin(p) - out) - .0055, both(w - .04 - Y(p), Y(p) - neck - .030 - 9 * (np.abs(X(p)) > .13), np.abs(X(p)) - arms), .004), (-arms - .03, w - .07, -.22), (arms + .03, neck + .06, .20), .0060, "body")
    seam = lambda p: low(np.abs(Y(p) - neck - .022), np.abs(np.abs(X(p)) - arms + .008), np.abs(np.abs(X(p)) - .330) , np.where(np.abs(X(p)) > .20, np.abs(Y(p) - arm - .004) + 9 * (Z(p) > 0), 9.))
    P["suit_line"] = Part(lambda p: both(np.abs(s.skin(p) - out) - .0090, seam(p) - .0065), (-arms - .03, arm - .10, -.14), (arms + .03, neck + .06, .14), .0044, "body", .3)
    slacks(P, s, .28, .009, .006)
def tails_(P, w, hem, start, deep, f=1., folds=6): P_ = [(w, .172 * f, .150 * f), (w - .10, .196 * f, .176 * f), (w - .32, .240 * f, .238 * f), (w - .72, .300 * f, .318 * f)]; coat_tails(P, "tail", w, P_, hem, start, (-.38, w - deep, -.38), (.38, w + .02, .39), folds=folds)
def greaves(P, s, top=.44, grow=1., both_=True):
    """Boots with living plates on the shins and claws on the toes."""
    boots(P, s, lambda p: .40 + 0 * Y(p)); fx, _, fz = s.at["R_Foot"]; wrap = lambda p: np.abs(np.arctan2(X(p) - fx - .006, fz - Z(p))); e = lambda p: both((wrap(p) - 1.75) * .05, .115 + .02 * wrap(p) - Y(p), Y(p) - top + .035 * wrap(p) ** 1.5)
    f = lambda p: smax(np.abs(s.leg(p) - .027 - .010 * grow - bands(Y(p), .075, .014 * grow)) - .0085, e(p), .005); thorn = [((fx + .004, y, fz - .060 - .010 * grow), (fx + .010, y + .050 * grow, fz - .115 - .030 * grow), .017 * grow) for y in (.415, .30)]
    toes = [((fx + x, .030, fz - .130 - .010 * (x == 0)), (fx + x * 1.35, .006, fz - .205 - .020 * (x == 0)), .017) for x in (-.032, 0, .032)]
    pair(P, "greave", lambda p: smin(f(p), spikes(p, thorn), .012), *LEG(.08, top + .06), .0054, .28); pair(P, "talon", lambda p: spikes(p, toes), (fx - .10, -.01, fz - .28), (fx + .10, .09, fz - .06), .0040, .35)
# ---- people who grow together with a beast -------------------------------------------------------------
def torso(s):
    """Bare flesh with the muscles of a fighter, as a distance; less a few millimetres it is someone lean."""
    hip, neck, h, arm = sizes(s); top = float(h[1]) - .012
    pec = [V(.080 * x, neck - .130, surf(s, .074 * x, neck - .130, 0)[2] + .004) for x in (-1, 1)]; ab = [surf(s, .036 * x, neck - .238 - .062 * k, 0) for x in (-1, 1) for k in range(3)]
    def flesh(p):
        q = sx(p); d = s.skin(p) - .016
        lump = lambda d, c, r, k: smin(d, ell(q, c, r), k)
        d = lump(d, (.200, arm + .014, 0), (.105, .098, .098), .025); d = smin(d, cap(q, (.030, neck + .020, .012), (.180, arm + .055, .010), .040, .056), .03); d = lump(d, (.140, neck - .21, .025), (.072, .165, .088), .03)
        d = lump(d, (.300, arm + .018, -.008), (.105, .074, .074), .02); d = lump(d, (.295, arm - .026, .008), (.105, .064, .066), .02); d = lump(d, (.430, arm + .002, -.004), (.110, .070, .066), .02); d = lump(d, (.545, arm, -.020), (.085, .047, .046), .02)
        d = smin(d, cap(p, (0, neck - .02, .010), (0, top, -.002), .078, .070), .025)
        for c in pec: d = smin(d, smax(ell(p, c, (.100, .092, .036)), c[1] - .056 - Y(p), .020), .012)
        for c in ab: d = smin(d, ell(p, c + V(0, 0, -.004), (.034, .028, .024)), .007)
        return d
    return flesh
def onto(f, x, y, out=0., back=False):
    """The point `out` above a shape in front of (x, y), or behind it."""
    z = np.linspace(-.34, .06, 401, dtype=np.float32) * (-1 if back else 1); d = f(np.stack([0 * z + x, 0 * z + y, z], -1)[:, None])[:, 0]; hit = np.argmax(d < out); return V(x, y, z[hit] if d[hit] < out else 0)
def vines(p, all_, r0=.017, r1=.0025, n=4): return low(*[rope(p, w, (r0 * k, r0 * k * .8, r0 * k * .5, r1), n=n) for w, k in all_])
def sinew(a, x): return .0085 * np.abs(sin(a * 4 + x * 7 + .8 * sin(x * 19))) ** .6      # strands that run along a limb
def locks(P, roots, on="C_Head"):
    """Hair and cables plaited together, held by steel rings: each a way and a width."""
    P["locks"] = Part(lambda p: low(*[rope(p, w, (r * .8, r, r * .95, r * .75, r * .35), n=5) for w, r in roots]) - .0016 * sin((X(p) + Z(p)) * 160 + Y(p) * 260), *box_of([a for w, _ in roots for a in w], .05), .0044, on, .32); C = [(curve(w, 5), r) for w, r in roots]
    P["lock_ring"] = Part(lambda p: low(*[(lambda q: both(np.hypot(X(q), Y(q)) - r - .0055, np.abs(Z(q)) - .0085))(frame(p, c[i], c[i + 1] - c[i - 1], (.1, .2, 1))) for c, r in C for i in (7, 8, 14)]), *box_of([a for w, _ in roots for a in w], .05), .0038, on, .35)
    P["lock_tip"] = Part(lambda p: low(*[cap(p, c[-3], c[-1], r * .75, r * .45) for c, r in C]), *box_of([a for w, _ in roots for a in w], .05), .0040, on, .35)
def box_of(pts, g): c = np.array(pts); return c.min(0) - g, c.max(0) + g
def cloth_(P, s, w, fall, wide=.105, both_=True):
    """A cloth between the legs with a woven pattern and a fringe of cords, a wrap round the hips, and a rope with beads."""
    prof = [(w, .170, .152), (w - .10, .184, .168), (w - .26, .206, .196), (w - .60, .235, .240)]; L_ = lambda p: tails(p, w, prof, lambda th: w - fall + 0 * th, -9., 5, .02)
    side = lambda p: both(np.abs(X(p)) - wide - .02 * (w - Y(p)), .06 - np.abs(Z(p))); B = ((-.20, w - fall - .13, -.31), (.20, w + .02, .31)); y = lambda p: (w - Y(p)); zig = lambda p: np.abs((X(p) / .058) % 1 - .5) * .058
    P["loin"] = Part(lambda p: both(L_(p)[0], side(p)), *B, .0056, "skirt", .28, hang=w - .10)
    P["weave"] = Part(lambda p: (lambda g: both(np.abs(g[1]) * .9 - .0088, side(p) + .012, .06 - y(p), y(p) - fall + .012, low(np.abs((y(p) + zig(p)) % .125 - .040) - .0052, np.abs((y(p) - zig(p)) % .125 - .075) - .0052, np.abs(y(p) % .125 - .112) - .0036)))(L_(p)), *B, .0040, "skirt", .4, hang=w - .10)
    P["cord"] = Part(lambda p: (lambda g: both(np.abs(g[1]) - .0085, side(p), np.abs((X(p) / .021) % 1 - .5) * .021 - .0062, fall - .012 - y(p), y(p) - fall - .085 - .02 * sin(X(p) * 90)))(tails(p, w, prof, lambda th: w - fall - .2 + 0 * th, -9., 5, .02)), *B, .0044, "skirt", .4, hang=w - .10)
    hipw = lambda p: tails(p, w + .004, [(w, .182, .164), (w - .12, .212, .192), (w - .40, .240, .222)], lambda th: w - .20 - .13 * sin(th * .5 + .6) - .022 * np.abs(sin(th * 4.5)) - .010 * np.abs(sin(th * 13)), -9., 13, .085, .0085); P["wrap"] = Part(lambda p: hipw(p)[0], (-.30, w - .36, -.28), (.30, w + .03, .28), .0060, "skirt", .26, hang=w - .06)
    P["wrap_line"] = Part(lambda p: (lambda g: both(np.abs(g[1]) - .0115, low(np.abs(g[3] + .022) - .0060, np.abs(g[3] + .042) - .0035)))(hipw(p)), (-.30, w - .36, -.28), (.30, w + .03, .28), .0046, "skirt", .32, hang=w - .06)
    rope_y = lambda p: Y(p) - w - .004 - .010 * sin(around(p) * 1. + .5); r_ = lambda p: s.skin(p) - .030
    P["belt"] = Part(lambda p: low(*[np.hypot(r_(p) - .003 * k, rope_y(p) - .012 * k) - .0085 - .0022 * sin(around(p) * 58 + 2 * k) for k in (-1, 1)]), (-.24, w - .06, -.25), (.24, w + .06, .24), .0042, "C_Hips", .32); beads = []
    for a in (-1.05, -.80, -.55, .55, .80, 1.05): c = V(.206 * sin(a), w - .015, -.010 - .190 * cos(a)); beads += [(c + V(.004 * k * np.sign(a), -.030 * k, -.004 * k), .0150 - .0030 * (k % 2)) for k in range(1, 5 if abs(a) > .6 else 4)]
    P["bead"] = Part(lambda p: low(*[ell(p, c, (r, r * 1.15, r)) for c, r in beads]), *box_of([c for c, _ in beads], .03), .0036, "C_Hips", .35)
def feet(P, s, beast="lr", top=.46):
    """Wrapped feet; a beast's shin with a spur behind and long toes on the sides named in `beast`."""
    fx, _, fz = s.at["R_Foot"]; boots(P, s, lambda p: .36 + 0 * Y(p)); an = lambda p: np.arctan2(X(p) - fx, fz - Z(p))
    P_ = {}; pair(P_, "binding", lambda p: both(np.abs(s.leg(p) - .021) - .0065, np.abs((Y(p) + .40 * (X(p) - fx) * np.sign(Z(p) - fz)) / .046 % 1 - .5) * .046 - .0160, np.abs(Y(p) - .24) - .135), *LEG(.09, .40), .0044, .32)
    shin = lambda p: smin(smax(s.leg(p) - .026 - .016 * np.exp(-((Y(p) - .34) / .09) ** 2) - sinew(an(p), Y(p) * .8), both(.045 - Y(p), Y(p) - top - .05 * np.abs(sin(an(p) * 2.5))), .010), rope(p, [(fx, .37, fz + .045), (fx, .33, fz + .110), (fx, .39, fz + .175), (fx, .48, fz + .205)], (.036, .030, .018, .002), n=5), .03)
    toe = lambda p: smin(smax(ell(p, (fx, .040, fz - .075), (.056, .040, .110)), .004 - Y(p), .01), low(*[rope(p, [(fx + x * .7, .036, fz - .120), (fx + x * 1.35, .050, fz - .185), (fx + x * 1.8, .022, fz - .225)], (.022, .020, .014), n=4) for x in (-.034, 0, .034)]), .015); nails = [((fx + x * 1.75, .026, fz - .215), (fx + x * 2.1, .002, fz - .285), .0125) for x in (-.034, 0, .034)]; WB = ((fx - .13, -.01, fz - .32), (fx + .13, top + .10, fz + .25))
    pair(P_, "shin", lambda p: smin(shin(p), toe(p), .03), *WB, .0054, .28); pair(P_, "talon", lambda p: spikes(p, nails), *WB, .0040, .35)
    for k, v in P_.items():
        if (k[-1] in beast) == (not k.startswith("binding")): P[k] = v
def cuffs(P, s, d, xs, out=.012, wide=.017):
    """Steel clamps round the arms, each with a line of light."""
    B = ((min(xs) - .05, s.at["R_LowerArm"][1] - .20, -.20), (max(xs) + .05, s.at["R_LowerArm"][1] + .22, .20)); P["clamp"] = Part(lambda p: both(d(p) - out, -d(p) - .004, low(*[np.abs(X(p) - x) - wide for x in xs])), *B, .0044, "body", .32); P["clamp_light"] = Part(lambda p: both(d(p) - out - .003, -d(p) - .002, low(*[np.abs(X(p) - x) - .0042 for x in xs])), *B, .0036, "body", .4)
def port(P, c, n, r, on):
    """Where the machine goes in: a steel ring with a light in it."""
    q_ = lambda p: frame(p, c, n); P["port"] = Part(lambda p: (lambda q: low(np.hypot(np.hypot(X(q), Y(q)) - r, Z(q)) - r * .24, *[both(np.hypot(X(q) - r * 1.28 * float(cos(a)), Y(q) - r * 1.28 * float(sin(a))) - r * .24, np.abs(Z(q)) - r * .26) for a in np.arange(6) * TAU / 6]))(q_(p)), V(*c) - r * 1.8, V(*c) + r * 1.8, .0036, on, .35); P["port_light"] = Part(lambda p: ell(q_(p), (0, 0, 0), (r * .82, r * .82, r * .30)), V(*c) - r * 1.4, V(*c) + r * 1.4, .0038, on, .4)
def trail(p, f, lines, r=.0032, out=.0022):
    """Thin lines on the skin, drawn from the front."""
    q = np.stack([X(p), Y(p), 0 * X(p)], -1); return both(np.abs(f(p)) - out, low(*[cap(q, (*a, 0), (*b, 0), r, r) for l in lines for a, b in zip(l, l[1:])]), Z(p) - .01)

# ---- the common one ------------------------------------------------------------------------------------
def common(s):
    """A lean fighter, bare to the hips. A grey beast has grown into his right side: his arm is its foreleg, its head lies on his shoulder, and its roots go on under his skin."""
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .030; top = float(h[1]) - .012; big = torso(s); flesh = lambda p: big(p) + .010 - .004 * (Y(p) > neck)
    P["skin"] = Part(lambda p: smax(flesh(p), both(w - .03 - Y(p), Y(p) - top - .02, np.abs(X(p)) - .600), .004), (-.62, w - .06, -.24), (.62, top + .04, .22), .0056, "body", .35)
    ang = lambda p: np.arctan2(Z(p) + .005, Y(p) - arm)
    # the beast: a back that swells behind his shoulder, and a foreleg round his arm
    bulk = lambda p: smin(smin(ell(p, (.205, arm + .035, .030), (.125, .110, .120)), ell(p, (.115, neck - .085, .105), (.105, .150, .070)), .06), smin(cap(p, (.24, arm + .010, .0), (.42, arm + .004, -.005), .092, .070), cap(p, (.44, arm + .004, -.006), (.615, arm - .002, -.012), .088, .062), .03), .05)
    roots = [([(.13, neck - .045), (.075, neck - .060), (.030, neck - .095), (-.020, neck - .100)], 1.), ([(.13, neck - .11), (.085, neck - .135), (.040, neck - .190), (-.030, neck - .205)], 1.15), ([(.145, neck - .17), (.115, neck - .215), (.065, neck - .275), (.020, neck - .285)], 1.05), ([(.150, neck - .22), (.135, neck - .290), (.095, neck - .350), (.050, neck - .400)], .95), ([(.075, neck - .060), (.050, neck - .020), (.040, neck + .030), (.035, neck + .070)], .85), ([(.06, neck - .160), (.035, neck - .150), (.010, neck - .150), (-.012, neck - .165)], .6), ([(.09, neck - .245), (.075, neck - .235), (.040, neck - .240), (.012, neck - .238)], .55), ([(.115, neck - .32), (.095, neck - .30), (.070, neck - .315), (.045, neck - .330)], .5)]
    ways = [([onto(flesh, x, y, .002) for x, y in r], k) for r, k in roots]; bw = [([onto(flesh, x, y, .004, True) for x, y in r], k) for r, k in [([(.10, neck - .10), (.04, neck - .13), (-.03, neck - .15), (-.09, neck - .13)], 1.3), ([(.11, neck - .18), (.05, neck - .23), (-.02, neck - .26), (-.07, neck - .30)], 1.2), ([(.12, neck - .22), (.08, neck - .30), (.05, neck - .37), (.02, neck - .42)], 1.1)]]
    beast = lambda p: smax(smin(bulk(p) - sinew(ang(p), X(p)) * (X(p) > .15), vines(p, ways + bw), .028), np.abs(X(p)) - .640, .01)
    P["beast"] = Part(beast, (-.14, neck - .46, -.24), (.66, arm + .19, .24), .0050, "body", .30)
    # overlapping plates down its back and foreleg, thin as slate
    pl = lambda p: both(np.abs(bulk(p) - .006 - bands(X(p) - .10, .066, .015)) - .0052, np.abs(ang(p) - .55) * .07 - .070 - .012 * np.abs(sin(X(p) * 47)), .13 - X(p), X(p) - .600); P["slate"] = Part(pl, (.10, arm - .06, -.16), (.64, arm + .19, .20), .0046, "body", .32)
    # its head, asleep on his shoulder with one row of eyes open
    c = V(.232, arm + .128, -.060); d = V(.34, -.20, -1.); q_ = lambda p: frame(p, c, d); HB = (c - V(.20, .17, .26), c + V(.22, .20, .22)); n, u, v = dirs(d); world = lambda a: c + u * a[0] + v * a[1] + n * a[2]
    up = lambda q: smin(smin(ell(q, (0, .0, -.02), (.070, .052, .105)), ell(q, (0, -.006, .110), (.040, .030, .105)), .05), low(*[rope(q, [(x * .030, .038, -.07), (x * .046, .044, .02), (x * .030, .024, .10)], (.004, .015, .004), n=4) for x in (-1, 1)]), .012); jaw = lambda q: smin(ell(turn(q, 0, .20), (0, -.050, .060), (.034, .015, .128)), ell(q, (0, -.040, -.03), (.056, .036, .070)), .03)
    P["head"] = Part(lambda p: (lambda q: smin(smin(up(q), jaw(q), .006), rope(p, [world((0, -.01, -.06)), c + V(-.01, -.050, .095), V(.18, arm + .02, .07)], (.055, .070, .080), n=4), .03) - .0016 * sin(Z(q) * 150 + 30 * np.abs(X(q))))(q_(p)), *HB, .0042, "C_UpperChest", .34)
    P["gum"] = Part(lambda p: (lambda q: both(ell(q, (0, -.026, .085), (.034, .026, .105))))(q_(p)), *HB, .0044, "C_UpperChest", .3)
    def lip(z, y, f): x = np.linspace(.075, 0, 151, dtype=np.float32); v_ = f(np.stack([x, 0 * x + y, 0 * x + z], -1)[:, None])[:, 0]; return float(x[np.argmax(v_ < -.0035)]) if (v_ < -.0035).any() else .008
    needles = [(world((x * lip(z, -.016, up), -.016, z)), world((x * lip(z, -.016, up) * 1.02, -.018 - l, z + .008)), .0056) for x in (-1, 1) for z, l in ((.196, .030), (.180, .020), (.156, .022), (.130, .015), (.104, .017), (.078, .015))] + [(world((x * lip(z, y, jaw), y, z)), world((x * lip(z, y, jaw), y + .024, z + .004)), .0045) for x in (-1, 1) for z, y in ((.172, -.082), (.148, -.077), (.122, -.072), (.096, -.067))]; teeth(P, needles, "C_UpperChest", "tooth", .0030)
    slits = lambda q: low(*[ell(turn(at(q, x * a, b, z), 1, 0), (0, 0, 0), (.0085, .0050 * k, .019 * k)) for x in (-1, 1) for a, b, z, k in ((.052, .014, .050, 1.), (.061, .010, .012, .8), (.063, .006, -.022, .65))]); P["eye"] = Part(lambda p: slits(q_(p)), *HB, .0030, "C_UpperChest", .4)
    crest = [(world((x * a, .040, -.06)), world((x * (a + .035), .085, -.15)), world((x * (a + .060) , .110 + .02 * k, -.235 - .03 * k)), k) for x in (-1, 1) for k, a in enumerate((.052, .030, .008))]; P["feather"] = Part(lambda p: low(*[ribbon(p, [a, b, e], (.012, .017, .0015), [u * np.sign(float((a - c) @ u) + 1e-6) * .9 + v * .4] * 3, .0034, 5) for a, b, e, k in crest]), c - V(.22, .10, .10), c + V(.25, .24, .33), .0034, "C_UpperChest", .4)
    # claws longer than his fingers
    tip = [[(.585, arm + .030, z), (.680, arm + .046, z * 1.25 - .004), (.775, arm + .026, z * 1.55 - .006), (.850, arm - .030, z * 1.7 - .008)] for z in (-.052, -.018, .016, .046)]; P["claw"] = Part(lambda p: low(*[rope(p, a, (.0155, .0135, .0095, .001), n=6) for a in tip]), (.56, arm - .07, -.12), (.88, arm + .09, .11), .0038, "R_Hand", .35); P["knuckle"] = Part(lambda p: smin(ell(p, (.615, arm + .018, -.004), (.050, .026, .060)), low(*[ell(p, a[0], (.028, .021, .019)) for a in tip]), .012), (.54, arm - .04, -.09), (.70, arm + .08, .09), .0042, "R_Hand", .32)
    # what the smiths of the city added: clamps, a port over the heart, cables; and lines of light under his own skin
    cuffs(P, s, lambda p: bulk(p) - .016, (.335, .505)); pc = onto(flesh, .052, neck - .155, .006); port(P, pc, (.15, .1, -1), .024, "body")
    cab = [([pc + V(.020, .012, -.006), pc + V(.07, .05, -.030), V(.185, arm + .02, -.125), V(.330, arm - .020, -.092)], 1.), ([pc + V(.022, -.006, -.006), pc + V(.08, .01, -.030), V(.200, arm - .045, -.110), V(.335, arm - .055, -.070)], 1.)]; P["cable"] = Part(lambda p: low(*[rope(p, a, (.0065, .0065), n=7) for a, _ in cab]) - .0010 * sin((X(p) + Y(p)) * 700), *box_of([x for a, _ in cab for x in a], .03), .0034, "body", .35)
    a_ = lambda x, y: (x, arm + y); L_ = [[(.030, neck - .155), (-.010, neck - .155), (-.040, neck - .125), (-.110, neck - .125), (-.150, neck - .090)], [(-.040, neck - .125), (-.060, neck - .160), (-.115, neck - .160)], [(-.010, neck - .155), (-.030, neck - .215), (-.030, neck - .300), (-.060, neck - .335), (-.060, neck - .420)], [(-.030, neck - .260), (-.080, neck - .280), (-.110, neck - .260)]]; P["ink_light"] = Part(lambda p: trail(p, flesh, L_), (-.20, w - .02, -.24), (.06, neck + .02, .0), .0028, "body", .45)
    rings_ = low; P["ink"] = Part(lambda p: both(np.abs(flesh(p)) - .0022, low(*[np.abs(-X(p) - x - .030 * np.abs(((ang(p) / .785) % 1) - .5) * 2) - t for x, t in ((.262, .0055), (.284, .0030), (.300, .0055), (.450, .0055), (.472, .0030))])), (-.52, arm - .11, -.13), (-.24, arm + .12, .12), .0032, "body", .42)
    P["bands"] = Part(lambda p: both(np.abs(flesh(p) - .005 - .0025 * sin((-X(p) + .35 * (Y(p) - arm)) * 260)) - .0065, .500 + X(p), -X(p) - .600), (-.62, arm - .09, -.12), (-.48, arm + .10, .10), .0040, "body", .32); P["armlet"] = Part(lambda p: both(np.abs(flesh(p) - .006) - .0065, np.abs(X(p) + .375) - .012), (-.41, arm - .10, -.12), (-.34, arm + .10, .10), .0040, "body", .32)
    face_paint(P, h, [[(-.052, .034), (-.050, -.010)], [(-.038, .024), (-.036, -.026)], [(.052, .034), (.050, -.010)], [(.038, .024), (.036, -.026)], [(0, -.052), (0, -.070)]])
    string = [(x, y) for x, y in ((-.082, neck + .012), (-.070, neck - .040), (-.035, neck - .085), (.010, neck - .100), (.045, neck - .080))]; sp = [onto(flesh, x, y, .008) for x, y in string]; P["string"] = Part(lambda p: rope(p, sp, (.0040, .0040), n=6), *box_of(sp, .03), .0032, "body", .4); cv = curve(sp, 5); P["tusk"] = Part(lambda p: spikes(p, [(cv[i], cv[i] + V(.004 * (i - 10) * .3, -.040 - .012 * (i % 3), -.006), .0072) for i in range(4, 20, 2)]), *box_of(sp, .08), .0032, "body", .4)
    P["hair"] = T.Ready(long_hair(h), falls(h)); hair_picture(OUT / "asc_hair.png"); locks(P, [([h + V(-x * .098, .115, z), h + V(-x * .124, .040, z - .012), h + V(-x * .134, -.06, z - .040), h + V(-x * .128, -.15 - l * .5, z - .080), h + V(-x * .122, -.18 - l, z - .092)], .0085) for x, z, l in ((1, -.030, .10), (1.02, .000, .17), (-1, -.024, .13))])
    slacks(P, s, .30, .016, .024); cloth_(P, s, w, .50); feet(P, s, "r")
    return P
SCALP = V(.098, .114, .106)
def long_hair(h, seed=3):
    """Long loose hair parted near the middle: pointed locks that run over the skull and then fall. Each point's second picture place says how far it hangs, for the wind."""
    R = np.random.default_rng(seed); c = h + V(0, .090, 0); out = [[], [], [], []]; count = 0
    look = lambda phi, up: V(np.sin(np.radians(phi)) * np.cos(np.radians(up)), np.sin(np.radians(up)), -np.cos(np.radians(phi)) * np.cos(np.radians(up)))      # 0 is the face, 180 the back
    def add(v, n, uv, t):
        nonlocal count; out[0].append(v); out[1].append(n); out[2].append(t + count); out[3].append(uv); count += len(v)
    def lock(root, phi, over, fall, w, lift, n=26, start=0., low_=2.):
        """root: where it leaves the parting (direction); over: how far above the middle of the head it lets go (degrees); fall: points from there on, from the middle of the head."""
        a, b = root / L(root), look(phi, over); pts = [c + (a + (b - a) * k) / L(a + (b - a) * k) * (SCALP + .004 + (lift - .004) * min(1., k * 1.7)) for k in np.linspace(start, 1, 5)]; m = len(pts); pts += [c + V(*q) for q in fall]
        q = curve(pts, 9); s = np.r_[0, np.cumsum(L(np.diff(q, axis=0)))]; free = s[min((m - 1) * 9, len(s) - 1)]; k = np.linspace(0, 1, n) ** .92 * s[-1]; q = np.stack([np.interp(k, s, q[:, i]) for i in range(3)], 1); go = np.gradient(q, axis=0); go /= L(go)[:, None]; e = k / s[-1]
        out_ = (q - c) * V(1, .25, 1) + V(0, .05, 0) * (q[:, 1:2] > c[1]); out_ -= (out_ * go).sum(1)[:, None] * go; out_ /= L(out_)[:, None]; side = np.cross(go, out_)
        W = w * np.interp(e, (0, .12, .45, .75, .92, 1), (.35, .85, 1, .84, .46, .012)); H = np.maximum(W * .34, .0006); th = np.linspace(0, TAU, 9)[:-1]; C, S = cos(th), sin(th)
        v = q[:, None] + side[:, None] * (C * W[:, None])[..., None] + out_[:, None] * ((S - .55 * C * C) * H[:, None])[..., None]; nn = side[:, None] * (C * .55)[None, :, None] + out_[:, None] * S[None, :, None]; nn = nn + out_[:, None] * .35; nn /= L(nn)[..., None]
        u0 = R.random() * 3; hang = np.where(k < free, .10 * k / max(free, 1e-3), .10 + (k - free)); uv = np.stack([u0 + C[None] * W[:, None] * 3.2, np.repeat(hang[:, None], 8, 1)], -1)
        i = np.arange(n - 1)[:, None] * 8; j = np.arange(8)[None]; A, B, D, E = i + j, i + (j + 1) % 8, i + 8 + j, i + 8 + (j + 1) % 8; t = np.stack([A, D, B, B, D, E], -1).reshape(-1, 3)
        if np.einsum("ij,ij->i", np.cross(v.reshape(-1, 3)[t[:, 1]] - v.reshape(-1, 3)[t[:, 0]], v.reshape(-1, 3)[t[:, 2]] - v.reshape(-1, 3)[t[:, 0]]), nn.reshape(-1, 3)[t[:, 0]]).mean() < 0: t = t[:, ::-1]
        add(v.reshape(-1, 3), nn.reshape(-1, 3), uv.reshape(-1, 2), t)
    # the scalp under the locks, down to the hairline
    ph = np.linspace(-180, 180, 73); k = np.linspace(0, 1, 15); low_ = np.interp(np.abs(ph), (0, 40, 62, 78, 95, 130, 180), (40, 36, 24, -8, -22, -34, -38)); g = np.stack([look(ph, 90 + (l - 90) * k_) for k_ in k for l in [low_]], 0).transpose(0, 2, 1); v = c + g * (SCALP + .005); i, j = np.meshgrid(np.arange(14) * 73, np.arange(72), indexing="ij"); a = (i + j).ravel(); t = np.concatenate([np.stack([a, a + 1, a + 73], 1), np.stack([a + 1, a + 74, a + 73], 1)])
    f = v.reshape(-1, 3); t = t if (np.cross(f[t[:, 1]] - f[t[:, 0]], f[t[:, 2]] - f[t[:, 0]]) * g.reshape(-1, 3)[t[:, 0]]).sum(1).mean() > 0 else t[:, ::-1]; add(f, g.reshape(-1, 3), np.stack([np.tile(ph / 60, 15), np.repeat(k * .09, 73)], 1), t)
    part = lambda z, x=.0: V(.10 + x, .95, z)      # the parting, a little to one side
    wob = lambda a: (R.random() - .5) * 2 * a
    # the back: two layers to the waist
    for layer, (lift, long_, w, N) in enumerate(((.016, .64, .034, 13), (.030, .55, .032, 13), (.040, .34, .026, 12))):
        for phi in np.linspace(98, 262, N) + (layer % 2) * 5:
            r = np.radians(phi + wob(3)); x, z = np.sin(r), -np.cos(r); l = long_ * (1 - .10 * abs(x)) + wob(.045); o = .012 * layer + wob(.006); f = .5 * x + wob(.10)
            lock(part(.35 + .5 * R.random(), .05 * np.sign(x)), phi, -4 - 6 * R.random(), [(x * (.112 + o), -.11, .030 + z * (.085 + o)), (x * (.125 + o), -.22, .060 + z * (.095 + o)), (x * (.135 + o) + f * .03, -.11 - l * .45, .075 + z * (.100 + o) + wob(.012)), (x * .140 + f * .05 + wob(.015), -.11 - l * .75, .075 + z * (.105 + o)), (x * .145 + f * .11, -.10 - l, .085 + z * (.125 + o) + abs(wob(.03)))], w, lift, 34)
    # before the ears, down to the chest
    for s in (-1, 1):
        for phi, l, w, lift, out_ in ((86, .40, .022, .018, .010), (74, .46, .022, .024, .004), (66, .36, .018, .030, .016), (92, .26, .018, .034, .030)):
            r = np.radians(phi); x, z = s * np.sin(r), -np.cos(r); l += wob(.03)
            lock(part(-.15 + wob(.1), s * .05), s * phi, 4, [(x * (.118 + out_ * .5), -.055, z * .10 - .012), (x * (.118 + out_), -.12, z * .10 - .022), (x * (.112 + out_), -.06 - l * .55, z * .09 - .055), (x * (.118 + out_), -.06 - l * .8, z * .09 - .085), (x * (.105 + out_), -.06 - l, z * .09 - .080)], w, lift, 30)
        # the fringe: it opens at the parting and curves round the eyes
        for phi, y, x, z, w, lift in ((20, .030, .050, -.130, .0130, .024), (33, -.012, .082, -.120, .0165, .030), (46, -.050, .108, -.100, .0180, .034), (58, -.090, .124, -.078, .0185, .034)):
            lock(part(-.55, s * .04), s * phi, 40, [(s * x * .80, (.075 + y) * .5 + .012, z - .012), (s * x * 1.04, y + .004, z - .004), (s * (x * 1.12 + .012), y - .024, z + .008)], w, lift, 24)
        lock(part(-.55, s * .05), s * (6 if s > 0 else 13), 42, [(s * (.012 if s > 0 else .030), .036, -.134), (s * (.020 if s > 0 else .040), -.004 if s > 0 else .012, -.130)], .0085 if s > 0 else .0070, .026, 20)
        # short loose locks on top, for the ragged outline
        for phi, over, l, w in ((60, 28, .10, .0150), (100, 34, .13, .0170), (135, 30, .15, .0180), (165, 38, .14, .0170)):
            b = look(s * phi, over); lock(part(.1 + .4 * (phi > 90), s * .06), s * phi, over, [b * (SCALP + .046) + V(0, -.030, 0), b * (SCALP + .046) * V(1.10, 0, 1.10) + V(0, b[1] * .10 - l * .75, 0), b * (SCALP + .046) * V(1.28, 0, 1.28) + V(0, b[1] * .10 - l, 0)], w, .036, 20)
    return tuple(np.concatenate(o).astype(np.float32 if i != 2 else np.int64) for i, o in enumerate(out))
def hair_picture(path):
    """Strands with a ragged band of light, in grey: the game gives them their colour."""
    from PIL import Image
    R = np.random.default_rng(5); W, H = 512, 1024; u = np.arange(W); v = np.arange(H)[:, None] / H; line = lambda n, k: sum(np.cos(TAU * (f * u / W + R.random())) * R.random() for f in R.integers(n, n * 4, k)) / k ** .5
    a, b, jag = line(6, 9), line(24, 12), line(9, 10); g = 168 + 24 * np.round(a * 1.5) / 1.5 + 11 * b
    ring = np.maximum(clip(1 - np.abs(v - .066 - .010 * jag) / (.010 + .006 * np.abs(b)), 0, 1), .8 * clip(1 - np.abs(v - .30 - .035 * jag) / (.035 * np.abs(a) + .008), 0, 1)); g = g + 80 * clip(ring * 3, 0, 1) - 34 * clip(1 - v / .035, 0, 1) - 26 * clip((v - .42) / .2, 0, 1)
    Image.fromarray(np.repeat(clip(g, 0, 255).astype(np.uint8)[..., None], 3, 2)).save(path)
def falls(h): return lambda v: (lambda k: {"C_Head": 1 - k, "C_UpperChest": k})(clip((h[1] - .02 - v[:, 1]) / .20, 0, .85))      # above, it goes with the head; below, mostly with the back
def face_paint(P, h, lines, on="C_Head"):
    F = Body(FOLDER / "Sakurada_Fumiriya.vrm", ("HAIR", "Eye", "FaceMouth", "FaceBrow", "CLOTH", "AccessoryNeck")); F = F.only((np.abs(F.p[:, 0] - h[0]) < .087) & (F.p[:, 2] < h[2] + .03) & (F.p[:, 1] > h[1] - .06)); face = F.skin(h + V(-.12, -.10, -.17), h + V(.12, .20, .06), fill=.02, h=.0035, soft=1.2)
    P["paint"] = Part(lambda p: both(trail(p, lambda q: face(q) - .0010, [[(a, float(h[1]) + b) for a, b in l] for l in lines], .0042, .0018), Z(p) - h[2] + .03), h + V(-.10, -.10, -.17), h + V(.10, .16, 0), .0020, on, .6)

# ---- the specialist ------------------------------------------------------------------------------------
def seer(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .035; suit(P, s, w, .465 if s.at["R_Hand"][0] < .58 else .590); belt_(P, s, w - .012, .018, .024)
    # a corset of its ribs, with one great eye below the collarbones
    ey = neck - .185; c = V(0, ey, min(surf(s, 0, ey + d, .050)[2] for d in (-.05, -.025, 0, .025))); rib = lambda p: bands(Y(p) - .22 * np.abs(X(p)), .046, .010)
    edge = lambda p: both(w + .005 - .25 * clip(.12 - np.abs(X(p)), 0, .2) * (Z(p) < 0) - Y(p), Y(p) - neck + .085 - .55 * np.abs(X(p)), np.abs(X(p)) - .122 - 1.6 * clip(neck - .13 - Y(p), 0, .4)); B = ((-.19, w - .06, -.27), (.19, neck + .02, .23)); hole = lambda p: almond(p - c, .056)
    P["shell"] = Part(lambda p: smax(np.abs(s.skin(p) - .024 - rib(p)) - .0085, both(edge(p), np.where(Z(p) < 0, -hole(p), -9.)), .005), *B, .0048, "body", .3)
    P["rim"] = Part(lambda p: both(np.abs(s.skin(p) - .024 - rib(p)) - .0120, np.abs(edge(p) + .005) - .0070), *B, .0042, "body", .3)
    Eyes().add(c, (0, .05, -1), .050, 0).put(P, "body")
    # the monster on her back: a round shell of plates, and four necks that end in eyes
    o = surf(s, 0, neck - .17, .070, True) + V(0, 0, .035); P["hump"] = Part(lambda p: (lambda q: smax(ell(q, (0, 0, 0), (.128, .185, .092)) - bands(Y(q) + .5 * X(q) ** 2, .058, .013), -Z(q) - .050, .01))(p - o), o - V(.17, .23, .11), o + V(.17, .23, .14), .0056, "C_UpperChest", .28)
    grip = [[o + V(.10 * x, .10, .0), V(.135 * x, neck + .015, .075), V(.105 * x, neck + .035, -.030), surf(s, .085 * x, neck - .060, .030), surf(s, .070 * x, neck - .115, .030)] for x in (-1, 1)]; P["leg"] = Part(lambda p: claws(p, grip, .0190, .004), (-.20, neck - .20, -.20), (.20, neck + .09, .24), .0048, "C_UpperChest", .3)
    ends = [(V(-.30, neck + .33, .02), V(-.25, .05, -1)), (V(.33, neck + .27, .0), V(.30, .0, -1)), (V(-.43, neck + .03, -.03), V(-.45, -.05, -1)), (V(.42, neck - .05, -.05), V(.45, -.1, -1))]; necks = []
    for i, (e, n) in enumerate(ends): x = np.sign(e[0]); n /= L(n); up = i < 2; a = o + V(.05 * x, .10 if up else -.02, .05); necks.append([a, a + V(.09 * x, .10 if up else .0, .12), V(e[0] * 1.12, (e[1] + a[1]) / 2 + (.06 if up else .04), .23), e + V(.03 * x, .035, .15), e - n * .035])
    NB = ((-.60, neck - .30, -.02), (.60, neck + .45, .42)); P["neck"] = Part(lambda p: low(*[rope(p, k, (.030, .024, .020, .019, .026), n=7) for k in necks]), *NB, .0052, "C_UpperChest", .28)
    rings_ = [(q[i], q[i + 1] - q[i - 1], .030 - .012 * min(i / len(q) * 2, 1)) for q in [curve(k, 7) for k in necks] for i in range(3, len(q) - 3, 3)]; P["ring"] = Part(lambda p: low(*[(lambda q: np.hypot(np.hypot(X(q), Y(q)) - r + .001, Z(q) * .8) - .0085)(frame(p, a, d, (0, .1, 1))) for a, d, r in rings_]), *NB, .0046, "C_UpperChest", .3)
    e = Eyes(); [e.add(c + n / L(n) * .016, n, .040, .15 * np.sign(c[0]), .80) for c, n in ends]; e.put(P, "C_UpperChest", "stalk")
    petals = []
    for c, n in ends:                             # every eye sits in a flower of thorns
        n = n / L(n); _, u, v = dirs(n)
        for k in range(7): a = k * TAU / 7 + .2; d = u * float(cos(a)) + v * float(sin(a)); petals.append((c - n * .010 + d * .040, c + n * .045 + d * .098, .0165))
    P["petal"] = Part(lambda p: spikes(p, petals), *around_all(petals), .0044, "C_UpperChest", .3)
    # a skirt of long plates, like the wings of a beetle
    n_ = 8; hem = lambda th: hip - .60 + .30 * np.abs(th / (TAU / n_) % 1 - .5) * 2 + .22 * clip(1.5 - np.abs(th), 0, 1.2); tails_(P, w - .01, hem, .35, .74, .92, 8)
    fold = [(sin(a) * k1, w - .015 - y, -.008 - cos(a) * k2) for a in (1,) for k1, k2, y in ((0, 0, 0),)]
    gloves(P, s, .400 if s.at["R_Hand"][0] < .58 else .52, .528 if s.at["R_Hand"][0] < .58 else .640); greaves(P, s, .47, .8)
    # finger claws on one hand
    hx, hy, hz = s.at["R_Hand"]; P["bracer"] = Part(lambda p: smax(np.abs(s.skin(p) - .020 - bands(X(p) - hx, .045, .012)) - .0080, both(hx - .15 - X(p), X(p) - hx + .010), .005), (hx - .19, hy - .11, -.12), (hx + .03, hy + .11, .11), .0046, "R_LowerArm", .3)
    return P

# ---- the elite -----------------------------------------------------------------------------------------
def brute(s):
    """Hardly anyone is left in here: the beast has closed over him, and only his chest is still his own. Its face is a mask like a totem's."""
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .030; flesh = torso(s); top = float(h[1]) - .012; ang = lambda p: np.arctan2(Z(p) + .005, Y(p) - arm); ax = lambda p: np.abs(X(p))
    P["skin"] = Part(lambda p: smax(flesh(p), both(w - .03 - Y(p), Y(p) - neck - .02, ax(p) - .22), .004), (-.25, w - .06, -.24), (.25, neck + .05, .22), .0056, "body", .32)
    # its body: a hump higher than his shoulders, forelegs round his arms, and an edge that frays into roots where he begins
    arm_ = lambda p, g: smin(cap(p, (.20, arm + .015, .0), (.40, arm + .004, -.005), .120 * g, .076 * g), smin(cap(p, (.42, arm + .004, -.006), (.56, arm - .002, -.012), .096 * g, .100 * g), cap(p, (.56, arm, -.012), (.66, arm - .004, -.012), .100 * g, .066 * g), .02), .03)
    bulk = lambda p: smin(smin(low(smin(ell(p, (0, neck + .015, .120), (.215, .165, .125)), ell(p, (0, neck - .20, .110), (.150, .200, .085)), .06)), np.where(X(p) > 0, arm_(p, 1.10), arm_(p * V(-1, 1, 1), .96)), .06), 9. + 0 * X(p), .01)
    hole = lambda p: np.where(Z(p) < .0, np.hypot(X(p) / .110, (Y(p) - neck + .215) / .215) * .110 - .110 + .016 * sin(np.arctan2(X(p), Y(p) - neck + .215) * 9 + 1.) + .008 * sin(np.arctan2(X(p), Y(p) - neck + .215) * 17), -9.); coat = lambda p: smax(flesh(p) - .016 - .004 * np.abs(sin(Y(p) * 46 + 5 * ax(p))), both(np.where(Z(p) < 0, -hole(p), -9.), w - .02 - Y(p), Y(p) - neck - .05), .012)
    P["hide"] = Part(lambda p: smin(coat(p), bulk(p) - sinew(ang(p), ax(p)) * (ax(p) > .17), .035), (-.74, w - .06, -.24), (.74, neck + .24, .30), .0062, "body", .28)
    roots = [([(x * .120, neck - y), (x * .085, neck - y - .012), (x * .055, neck - y - .040 * k), (x * .020, neck - y - .045 * k)], .9) for x in (-1, 1) for y, k in ((.075, .4), (.150, .8), (.235, .5), (.310, 1.), (.370, .3))]; ways = [([onto(flesh, a + .008 * (i % 2), b, .003) for a, b in r], k) for i, (r, k) in enumerate(roots)]; P["root"] = Part(lambda p: vines(p, ways, .0135, .002), *box_of([a for r, _ in ways for a in r], .03), .0040, "body", .34)
    # ribs that hold on to him, from its spine round to his breast
    rib = [([onto(flesh, x * .06, neck - y, .045, True), V(x * .205, neck - y + .005, .06), V(x * .222, neck - y - .015, -.045), onto(flesh, x * .125, neck - y - .040, .030), onto(flesh, x * .062, neck - y - .030, .022)], 1. - .08 * i) for x in (-1, 1) for i, y in enumerate((.150, .225, .300, .370))]; P["rib"] = Part(lambda p: low(*[rope(p, r, (.0155 * k, .0165 * k, .0145 * k, .0110 * k, .0015), n=7) for r, k in rib]), (-.27, neck - .46, -.27), (.27, neck - .08, .25), .0044, "body", .33)
    # small plates of slate down its back and forelegs, and quills on the shoulders
    pl = lambda p: both(np.abs(bulk(p) - .006 - bands(ax(p) - .06, .056, .015)) - .0052, np.abs(ang(p) - .62) * .10 - .088 - .014 * np.abs(sin(ax(p) * 56)), .12 - ax(p), ax(p) - .640); P["slate"] = Part(pl, (-.70, arm - .10, -.20), (.70, arm + .24, .26), .0050, "body", .30); quills = []
    for x in (-1, 1):
        for i, (a, z) in enumerate([(a, z) for z in (-.075, -.020, .040, .095) for a in (.135, .185, .235, .285)]): y = np.linspace(arm + .30, arm, 151, dtype=np.float32); v_ = bulk(np.stack([0 * y + x * a, y, 0 * y + z], -1)[:, None])[:, 0]; q = V(x * a, y[np.argmax(v_ < -.004)], z); l = .150 + .035 * sin(i * 2.3); quills += [(q, q + V(x * .35, .75, .30) * l * .5, q + V(x * .75, .70, .85) * l, V(x * .5, .4, -1.))] if (v_ < -.004).any() else []
    P["quill"] = Part(lambda p: low(*[ribbon(p, [a, b, e], (.0075, .0100, .001), [n_] * 3, .0036, 4) for a, b, e, n_ in quills]), *box_of([a for q in quills for a in q[:3]], .03), .0046, lambda v: (lambda k: {"L_UpperArm": k * (v[:, 0] < 0), "R_UpperArm": k * (v[:, 0] > 0), "C_UpperChest": 1 - k})(clip((np.abs(v[:, 0]) - .5 * (v[:, 1] - arm - .10) - .13) / .10, 0, .8)), .36)
    # spines like the poles of a camp, with rings and cords
    row = [(onto(bulk, 0, neck + .120 - .105 * i, -.010, True), V(.0, .30 - .045 * i, .235 + .02 * i)) for i in range(5)]; row += [(V(x * .120, neck + .110, .150), V(x * .10, .235, .165)) for x in (-1, 1)]; P["pole"] = Part(lambda p: low(*[rope(p, [a, a + b * .5 + V(0, -.02, .02), a + b], (.0200, .0140, .001), n=5) for a, b in row]), *box_of([a for a, b in row] + [a + b for a, b in row], .04), .0050, "C_UpperChest", .32)
    P["pole_ring"] = Part(lambda p: low(*[(lambda q: both(np.hypot(X(q), Y(q)) - .0235 + .10 * (Z(q)), np.abs(np.abs(Z(q)) - .016) - .0065))(frame(p, a + b * .40 + V(0, -.016, .016), b, (0, .1, 1))) for a, b in row]), *box_of([a for a, b in row] + [a + b for a, b in row], .04), .0042, "C_UpperChest", .34)
    # the mask: long and narrow, carved, with three pairs of slits for eyes; four long feelers hang before the mouth
    c = h + V(0, .070, -.020); HB = (c - V(.24, .30, .30), c + V(.24, .26, .24)); m = lambda p: smin(smin(ell(p, c + V(0, .030, .015), (.118, .150, .142)), ell(p, c + V(0, -.020, -.085), (.066, .165, .075)), .05), cap(p, c + V(0, -.03, .06), c + V(0, -.10, .12), .100, .110), .05)
    brow = lambda p: low(*[rope(p, [c + V(x * .008, .026, -.166), c + V(x * .034, .058, -.146), c + V(x * .068, .092, -.108), c + V(x * .078, .136, -.040)], (.008, .017, .019, .006), n=5) for x in (-1, 1)]); keel = lambda p: rope(p, [c + V(0, .165, -.075), c + V(0, .050, -.166), c + V(0, -.060, -.166), c + V(0, -.165, -.125)], (.006, .013, .012, .004), n=5)
    P["mask"] = Part(lambda p: smin(m(p), low(brow(p), keel(p)), .010), *HB, .0044, "C_Head", .34)
    cut = [(x * a, b, z, t, l) for x in (-1, 1) for a, b, z, t, l in ((.040, .026, -.140, -.35 * x, .027), (.050, -.014, -.120, -.45 * x, .021), (.044, -.050, -.122, -.55 * x, .015))]
    def slit(p):
        d = np.full(p.shape[:-1], 9., np.float32)
        for a, b, z, t, l in cut: q = turn(at(p, *(c + V(a, b, 0))), 2, t); d = np.minimum(d, both(np.hypot(X(q) / l, Y(q) / .0085) * .0085 - .0085, np.abs(m(p)) - .0060, Z(p) - c[2]))
        return d
    P["eye"] = Part(slit, *HB, .0028, "C_Head", .5)
    k_ = float(c[1]); M_ = [[(x * a, k_ + b) for a, b in l] for x in (-1, 1) for l in (((.088, .058), (.094, .010), (.074, -.045), (.050, -.090)), ((.026, -.075), (.050, -.070)), ((.022, -.095), (.046, -.090)), ((.018, -.115), (.040, -.110)), ((.020, .130), (.050, .105)), ((.018, .110), (.040, .090)), ((.016, .090), (.030, .075)))]; P["paint"] = Part(lambda p: both(trail(p, m, M_, .0042, .0030), Z(p) - c[2] + .02), *HB, .0030, "C_Head", .45)
    feel = [([c + V(x * a, -.120, z), c + V(x * a * 1.5, -.185, z - .030), c + V(x * a * 1.4, -.255, z - .020), c + V(x * a * .8, -.315 + .3 * a, z - .045)], k) for x in (-1, 1) for a, z, k in ((.022, -.120, 1.), (.056, -.085, 1.15))]; P["feeler"] = Part(lambda p: low(*[rope(p, a, (.0110 * k, .0100 * k, .0075 * k, .001), n=6) for a, k in feel]), c - V(.16, .36, .24), c + V(.16, -.08, .02), .0038, "C_Head", .35)
    # antlers that are half aerial
    A_ = []
    for x in (-1, 1):
        b = [c + V(x * .070, .130, .010), c + V(x * .165, .185, .060), c + V(x * .235, .290, .070), c + V(x * .225, .430, .030)]; A_ += [(b, 1.), ([b[1], c + V(x * .200, .220, -.020), c + V(x * .205, .290, -.075)], .62), ([b[2], c + V(x * .310, .330, .080), c + V(x * .345, .415, .070)], .58), ([c + V(x * .236, .350, .060), c + V(x * .180, .400, .080), c + V(x * .165, .470, .090)], .48)]
    P["antler"] = Part(lambda p: low(*[rope(p, a, (.0230 * k, .0190 * k, .0140 * k, .001), n=5) for a, k in A_]) - .0012 * sin(Y(p) * 240 + X(p) * 90), c + V(-.40, .06, -.13), c + V(.40, .52, .16), .0046, "C_Head", .32); aer = [(c + V(x * a, b, z), r) for x in (-1, 1) for a, b, z, r in ((.200, .238, .065, .026), (.236, .330, .062, .022))]; P["antler_ring"] = Part(lambda p: low(*[(lambda q: both(np.hypot(X(q), Z(q)) - r, np.abs(Y(q)) - .008))(turn(at(p, *a), 2, .35 * np.sign(a[0]))) for a, r in aer]), *box_of([a for a, _ in aer], .05), .0038, "C_Head", .35); P["antler_light"] = Part(lambda p: low(*[ell(p, a, (.0075, .0110, .0075)) for a in (c + V(x * u, v, z) for x in (-1, 1) for u, v, z in ((.205, .292, -.077), (.345, .418, .070), (.165, .473, .090)))]), c + V(-.40, .20, -.13), c + V(.40, .52, .16), .0034, "C_Head", .4)
    locks(P, [([c + V(.095 * float(sin(a)), .060 + .05 * float(cos(a * .5)), .070 + .035 * float(np.cos(a))), c + V(.165 * float(sin(a)), .020, .130 + .045 * float(cos(a))), c + V(.200 * float(sin(a)), -.12, .150 + .050 * float(cos(a))), c + V(.225 * float(sin(a)), -.26 - .05 * (i % 3), .165 + .060 * float(cos(a))), c + V(.240 * float(sin(a)), -.38 - .06 * (i % 3), .170 + .080 * float(cos(a)))], .0165) for i, a in enumerate(np.linspace(-1.75, 1.75, 11))])
    # forelegs that end in three hooks each
    for x, g, n in ((1, 1.10, "R"), (-1, .96, "L")):
        k = [[(x * .640, arm + .035 * g, z), (x * .760, arm + .062 * g, z * 1.35), (x * (.80 + .06 * g), arm + .030, z * 1.6), (x * (.86 + .08 * g), arm - .055, z * 1.7)] for z in (-.058, -.004, .050)]; P["claw_" + n.lower()] = Part(lambda p, k=k, g=g: low(*[rope(p, a, (.0260 * g, .0220 * g, .0150 * g, .001), n=6) for a in k]), *box_of([a for r in k for a in r], .05), .0044, n + "_Hand", .33)
        P["paw_" + n.lower()] = Part(lambda p, k=k, g=g, x=x: smin(ell(p, (x * .655, arm + .004, -.006), (.075, .056, .074)), low(*[ell(p, a[0], (.050, .032, .027)) for a in k]), .02), (min(x * .55, x * .76), arm - .09, -.12), (max(x * .55, x * .76), arm + .12, .12), .0050, n + "_Hand", .30)
    cuffs(P, s, lambda p: bulk(p) - .024, (-.415, .415), .012, .020); pc = onto(flesh, 0, neck - .155, .008); port(P, pc, (0, .1, -1), .036, "body")
    a = lambda *q: [(x_, neck - y_) for x_, y_ in q]; L_ = [r for k in (-1, 1) for r in (a((k * .040, .155), (k * .070, .185), (k * .070, .250), (k * .040, .280), (k * .040, .345)), a((k * .070, .215), (k * .095, .235)), a((k * .025, .125), (k * .060, .095), (k * .095, .095)))] + [a((0, .195), (0, .400))]; P["ink_light"] = Part(lambda p: trail(p, flesh, L_, .0036, .0024), (-.13, w - .02, -.26), (.13, neck + .01, .0), .0030, "body", .45)
    slacks(P, s, .46, .020, .040); cloth_(P, s, w, .62, .125); feet(P, s, "lr", .50)
    return P

# ---- the champion --------------------------------------------------------------------------------------
def champion(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .030; top = float(h[1]) - .012
    flesh = torso(s)
    P["skin"] = Part(lambda p: smax(flesh(p), both(w - .03 - Y(p), Y(p) - top - .02, np.abs(X(p)) - .600), .004), (-.62, w - .06, -.24), (.62, top + .04, .22), .0056, "body", .35)
    # scars: one for every beast he beat with his bare hands
    marks = [[(-.150, neck - .06), (-.05, neck - .16), (.055, neck - .27)], [(-.115, neck - .045), (-.015, neck - .145), (.090, neck - .255)], [(-.080, neck - .030), (.02, neck - .130), (.120, neck - .235)], [(.120, neck - .070), (.085, neck - .125), (.060, neck - .170)], [(-.11, neck - .30), (-.07, neck - .335), (-.02, neck - .345)], [(-.10, neck - .36), (-.06, neck - .385), (.00, neck - .40)]]
    def scar(p, all_, r):
        d = np.full(p.shape[:-1], 9., np.float32)
        for m in all_: q = np.stack([X(p), Y(p), 0 * X(p)], -1); k = curve([(*a, 0) for a in m], 5); d = np.minimum(d, rope(q, [tuple(a) for a in k], (.0015, r, r, .0015), n=1))
        return d
    P["scar"] = Part(lambda p: both(np.abs(flesh(p)) - .0026, scar(p, marks, .0062), Z(p)), (-.20, neck - .44, -.24), (.20, neck + .02, .0), .0032, "body", .45)
    arms_ = [((.235 + .035 * i, .0), i) for i in range(4)]; P["scar_arm"] = Part(lambda p: both(np.abs(flesh(p)) - .0026, low(*[np.abs(X(p) + (.250 + .034 * i) + .25 * (Y(p) - arm)) - .0050 for i in range(4)], *[np.abs(X(p) - (.42 + .030 * i) + .35 * (Y(p) - arm)) - .0045 for i in range(3)]), Z(p) + .015, np.abs(Y(p) - arm - .01) - .035), (-.40, arm - .11, -.14), (.52, arm + .12, .02), .0032, "body", .45)
    head = V(*h); F = Body(FOLDER / "Sakurada_Fumiriya.vrm", ("HAIR", "Eye", "FaceMouth", "FaceBrow", "CLOTH", "AccessoryNeck")); F = F.only((np.abs(F.p[:, 0] - head[0]) < .087) & (F.p[:, 2] < head[2] + .03) & (F.p[:, 1] > head[1] - .06)); face = F.skin(head + V(-.12, -.10, -.17), head + V(.12, .20, .06), fill=.02, h=.0035, soft=1.2); fy = head[1]
    P["scar_face"] = Part(lambda p: both(np.abs(face(p) - .0010) - .0018, low(scar(p, [[(-.058, fy + .118), (-.050, fy + .098)], [(-.046, fy + .030), (-.040, fy - .004), (-.028, fy - .022)]], .0034), scar(p, [[(-.020, fy + .036), (.004, fy + .040), (.030, fy + .033)]], .0028)), Z(p) - head[2] + .03), head + V(-.10, -.06, -.17), head + V(.10, .16, 0), .0020, "C_Head", .6)
    beard = lambda p: both(np.abs(face(p) - .005 - .003 * np.abs(sin(X(p) * 330 + Y(p) * 60))) - .0060, Y(p) - fy + .012 - 5.2 * clip(np.abs(X(p)) - .030, 0, .05) ** 1.0 * .30 , fy - .075 - Y(p), .017 - np.hypot(X(p), (Y(p) - fy + .012) * 1.5), Z(p) - head[2] + .02); P["beard"] = Part(beard, head + V(-.11, -.10, -.17), head + V(.11, .06, .04), .0030, "C_Head", .4)
    # his mane
    P["mane"] = Part(lambda p: low(*[strand(p, [h + V(x * .55, .150, .040), h + V(x * 1.10, .110, .110), h + V(x * 1.7, -.01, .150), h + V(x * 2.3, -.13 - z, .165 + z), h + V(x * 3.0, -.24 - z, .215 + z)], (.018, .034, .036, .028, .002), (.014, .020, .019, .014, .002), [(x * 3, .5, 1)] * 2) for x, z in ((-.084, .0), (-.058, .03), (-.030, .01), (.0, .05), (.030, .02), (.058, .0), (.084, .03))]), h + V(-.29, -.34, .0), h + V(.29, .21, .30), .0046, "C_Head", .3)
    # the cloak: a ruff of fur, and the hide of a striped beast down to his heels, worn behind the shoulders
    ruff_ = [(x, y, z) for x, y, z in ((-.200, arm + .075, -.055), (-.165, arm + .125, .040), (-.085, neck + .045, .105), (0, neck + .050, .130), (.085, neck + .045, .105), (.165, arm + .125, .040), (.200, arm + .075, -.055))]
    fur = lambda p: rope(p, ruff_, (.050, .066, .070, .072, .070, .066, .050), n=5) - .016 * np.abs(sin(X(p) * 74 + Y(p) * 40)) * np.abs(cos(Y(p) * 66 - Z(p) * 58 + X(p) * 20)); P["fur"] = Part(fur, (-.32, neck - .14, -.17), (.32, neck + .19, .24), .0056, "C_UpperChest", .3)
    y1 = arm + .085; prof = [(y1, .225, .140), (y1 - .12, .300, .215), (y1 - .50, .320, .270), (y1 - 1.60, .470, .470)]; hem = lambda th: .10 + .10 * np.abs((th * 2.6) % 1 - .5) + .06 * np.abs((th * 6.1) % 1 - .5); cl = lambda p: tails(p, y1, prof, hem, 1.42, 9, .055, .0075, .02); CB = ((-.60, .04, -.12), (.60, y1 + .03, .62))
    on = lambda v: (lambda k: {"C_UpperChest": 1 - k * .5, "C_Hips": k * .5})(clip((hip + .1 - v[:, 1]) / .3, 0, 1)); P["hide"] = Part(lambda p: cl(p)[0], *CB, .0070, on, .25, hang=y1 - .30)
    stripe = lambda th, y: np.abs(((y * 5.2 + 1.1 * np.abs(sin(th)) + .16 * sin(th * 7)) % 1) - .5) - .16 - .12 * clip(np.abs(np.abs(th) - np.pi) / 1.6, 0, 1) * -1; P["stripe"] = Part(lambda p: (lambda g: both(np.abs(g[1]) * .9 - .0108, (.5 - (stripe(g[2], Y(p)) + .5)) * .19 + .0, g[3] + .02, .28 - np.abs(np.abs(g[2]) - np.pi) * .2 - .28, 9. * (np.abs(np.abs(g[2]) - np.pi) < .10) - 1))(cl(p)), *CB, .0060, on, .25, hang=y1 - .30)
    P["fringe"] = Part(lambda p: (lambda g: both(np.abs(g[1]) * .9 - .0140 - .004 * sin(g[2] * 90 + Y(p) * 120), np.abs(g[3] + .016) - .026, Y(p) - y1 + .02))(cl(p)), *CB, .0060, on, .28, hang=y1 - .30)
    # the skull of the greatest of them on one shoulder
    c = V(-.300, arm + .098, -.015); d = V(-.75, -.12, -1.); K = 1.2; q_ = lambda p: frame(p, c, d) * K; SK = (c - V(.26, .20, .30), c + V(.24, .30, .26)); up = lambda q: smin(ell(q, (0, .012, -.02), (.090, .078, .105)), ell(q, (0, -.012, .110), (.052, .046, .095)), .045)
    socket = lambda q: low(*[ell(q, (x * .058, .026, .052), (.028, .024, .040)) for x in (-1, 1)], *[ell(q, (x * .020, .012, .192), (.011, .014, .024)) for x in (-1, 1)]); P["skull"] = Part(lambda p: (lambda q: 1 / K * smax(smax(up(q) - .005 * np.exp(-(X(q) / .012) ** 2), -.040 - Y(q), .008), -socket(q), .006))(q_(p)), *SK, .0046, "C_UpperChest", .32); P["socket"] = Part(lambda p: (lambda q: both(up(q) + .014, -.030 - Y(q), Z(q) - .16))(q_(p)), *SK, .0056, "C_UpperChest", .3)
    n, u, v = dirs(d); world = lambda a: c + (u * a[0] + v * a[1] + n * a[2]) / K; tk = [(world((x * k, -.036, z)), world((x * k * 1.05, -.036 - l, z + .004)), .0105) for x in (-1, 1) for k, z, l in ((.024, .190, .060), (.042, .160, .078), (.050, .125, .046), (.056, .090, .042), (.066, .055, .036))]; teeth(P, tk, "C_UpperChest", "fang"); hr = [[world(a) for a in ((x * .060, .055, -.03), (x * .130, .110, -.06), (x * .150, .200, -.05), (x * .110, .270, .0))] for x in (-1, 1)]; P["horn"] = Part(lambda p: claws(p, hr, .023, .002) - .0018 * sin(Y(p) * 230), c - V(.24, .05, .22), c + V(.24, .36, .22), .0046, "C_UpperChest", .3)
    # a strap with trophies, the champion's belt, trousers, wraps round his fists
    a, b = V(.150, neck + .02, 0), V(-.175, w + .05, 0); t = (b - a) / L(b - a); m = V(-t[1], t[0], 0); sash = lambda p, o, wd: both(np.abs(flesh(p) - o) - .0055, np.abs((p - a) @ m) - wd, w - Y(p), Y(p) - neck - .03, np.abs(X(p)) - .21)
    P["strap"] = Part(lambda p: sash(p, .008, .019), (-.24, w - .02, -.26), (.24, neck + .06, .24), .0048, "body", .3)
    belt_(P, s, w + .008, .036, .034); gz = -s.reach(w + .008, .046); medal = lambda p: at(p, 0, w + .008, gz - .004); P["plate"] = Part(lambda p: (lambda q: low(disc(q, .066, .010, 2, .006), *[disc(at(q, x * .112, 0, .018 + .0), .034, .010, 2, .005) for x in (-1, 1)]))(medal(p)), (-.17, w - .09, gz - .05), (.17, w + .10, gz + .07), .0038, "C_Hips", .35)
    P["plate_mark"] = Part(lambda p: (lambda q: both(np.abs(Z(q) + .011) - .0050, low(both(np.abs(np.hypot(X(q), Y(q)) - .052) - .0040), *[both(cap(np.stack([X(q), Y(q), 0 * X(q)], -1), (x - .012, .034, 0), (x + .010, -.034, 0), .0060, .0020)) for x in (-.022, 0, .022)])))(medal(p)), (-.09, w - .08, gz - .05), (.09, w + .09, gz + .03), .0030, "C_Hips", .4)
    slacks(P, s, .28, .016, .020); P["loin"] = Part(lambda p: (lambda g: smax(g[0], both(np.abs(X(p)) - .100 + .10 * (w - Y(p)) * .3, Z(p)), .004))(tails(p, w, [(w, .176, .160), (w - .10, .196, .182), (w - .50, .22, .23)], lambda th: hip - .42 + .06 * np.abs((th * 5) % 1 - .5), -9., 5, .03)), (-.14, hip - .46, -.30), (.14, w + .02, 0), .0056, "skirt", .28, hang=w - .10)
    trophies = [(V(x, w - .040, -s.reach(w - .02, .050) * k + .012), V(x * 1.06, w - .040 - l, -s.reach(w - .02, .055) * k), .016) for x, l, k in ((-.150, .090, .55), (-.118, .120, .78), (.118, .110, .78), (.150, .085, .55))]; teeth(P, trophies, "C_Hips", "tusk", .0042)
    fx, _, fz = s.at["R_Foot"]; boots(P, s, lambda p: .40 + .02 * sin(np.arctan2(X(p) - fx, Z(p) - fz) * 5), lambda p: both(np.abs(s.leg(p) - .034 - .008 * np.abs(sin(X(p) * 80 + Y(p) * 30)) * np.abs(cos(Z(p) * 70 + Y(p) * 60))) - .0140, np.abs(Y(p) - .385 + .010 * sin(np.arctan2(X(p) - fx, Z(p) - fz) * 9)) - .036)); pair(P, "binding", lambda p: both(np.abs(s.leg(p) - .024) - .0060, np.abs((Y(p) + .35 * (X(p) - fx)) / .058 % 1 - .5) * .058 - .010, np.abs(Y(p) - .24) - .10), *LEG(.12, .36), .0046, .3)
    P["wraps"] = Part(lambda p: both(np.abs(flesh(p) - .007 - .0030 * sin((np.abs(X(p)) + .3 * (Y(p) - arm)) * 230)) - .0075, .470 - np.abs(X(p)), np.abs(X(p)) - .598), (-.62, arm - .09, -.12), (.62, arm + .10, .10), .0046, "body", .3); P["cuff"] = Part(lambda p: both(np.abs(flesh(p) - .012) - .0110, np.abs(np.abs(X(p)) - .478) - .016), (-.52, arm - .10, -.12), (.52, arm + .10, .10), .0042, "body", .3)
    return P

bald = lambda name, c: none(c)
CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours
    "asc_common": ("Sakurada_Fumiriya", "HairSample_Male", common, rule(off, bald, lambda c: ((c[:, 1] > .32) & (c[:, 1] < 1.10)) | (np.abs(c[:, 0]) > .585) | (c[:, 1] > 1.68)), ((90, 24, 6), (255, 160, 60))),
    "asc_seer": ("Sendagaya_Shino", "Sendagaya_Shino", seer, bare(.32, .16, .44), ((90, 20, 60), (255, 130, 170))),
    "asc_brute": ("Sakurada_Fumiriya", "HairSample_Male", brute, rule(off + ("Face", "Eye"), bald, lambda c: (c[:, 1] > .32) & (c[:, 1] < 1.10)), ((90, 24, 6), (255, 160, 60))),
    "asc_champion": ("Sakurada_Fumiriya", "HairSample_Male", champion, rule(off, None, lambda c: ((c[:, 1] > .32) & (c[:, 1] < 1.10)) | (np.abs(c[:, 0]) > .585) | (c[:, 1] > 1.68)), ((90, 50, 6), (255, 200, 90)))}
if __name__ == "__main__":
    T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(FOLDER, sys.argv[2:] or list(CAST))

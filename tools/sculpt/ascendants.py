"""The Ascendants, the faction that rules with monsters: three grunts who wear living monsters as armour, and their champion.

The owner chose on 24 December 2026: the armour breathes, opens its eyes and bites; the common one and the specialist show
their faces and hair, only the elite covers the face; out of his giant armour the leader is a huge champion full of scars,
bare-chested, in a cloak of monster hide. Names, colours and weapons are Claude's picks, open to change.

asc_common    the common one: a monster clings to his chest, its mouth across his belly; a blade of bone grows from his arm
asc_seer      the specialist: a monster with one great eye rides on her back and looks over her shoulders on four necks
asc_brute     the elite: swallowed whole; the monster's jaw is the helmet, one arm is a crushing claw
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
def spine(P, s, y0, y1, on="body", r=.030, tall=.05):
    """The back of the monster: a row of knuckles, each with a thorn."""
    n = int((y1 - y0) / (r * 1.55)); cs = [surf(s, 0, y0 + (y1 - y0) * (i + .5) / n, .030, True) for i in range(n)]
    P["spine"] = Part(lambda p: low(*[smin(ell(p, c, (r * 1.45, r * .85, r)), cap(p, c, c + V(0, tall * .55, tall), r * .55, .002), .012) for c in cs]), (-.10, y0 - .04, .02), (.10, y1 + .06, .30), .0050, on, .3)

# ---- the common one ------------------------------------------------------------------------------------
def common(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .035; suit(P, s, w); belt_(P, s, w - .012, .020, .024)
    tails_(P, w - .01, lambda th: points(6, hip - .34, .13)(th), .95, .50, .90)
    # the monster on his chest: two eyes, and a mouth from side to side across the ribs
    my = neck - .245; gape = lambda x: .058 * np.sqrt(clip(1 - (x / .135) ** 2, 0, 1)); line = lambda x: my + .012 - 2.6 * x * x
    mouth = lambda p: (np.abs(Y(p) - line(X(p))) - gape(X(p))) * .85 + np.where(np.abs(X(p)) > .135, (np.abs(X(p)) - .135), 0)
    edge = lambda p: both(w + .012 + .35 * np.abs(X(p)) * (Z(p) < 0) - Y(p), Y(p) - neck + .035 + .30 * clip(.10 - np.abs(X(p)), 0, .1), np.abs(X(p)) - .150 - 1.6 * clip(neck - .14 - Y(p), 0, .4))
    out = lambda p: .032 + .016 * np.exp(-(mouth(p) / .022) ** 2) * (Z(p) < .02) + bands(-Y(p), .058, .010) * (np.abs(mouth(p)) > .03) + .014 * np.exp(-((np.abs(X(p)) - .075) ** 2 + (Y(p) - neck + .125) ** 2) / .0022) * (Z(p) < 0)
    B = ((-.21, w - .02, -.27), (.21, neck + .02, .24)); P["shell"] = Part(lambda p: smax(np.abs(s.skin(p) - out(p)) - .0110, both(edge(p), np.where(Z(p) < 0, -mouth(p), -9.)), .008), *B, .0052, "body", .3)
    P["flesh"] = Part(lambda p: both(np.abs(s.skin(p) - .021 - .004 * sin(X(p) * 160)) - .0065, mouth(p) - .012, Z(p) + .01), (-.17, my - .09, -.25), (.17, my + .09, 0), .0048, "body", .3)
    P["rim"] = Part(lambda p: both(np.abs(s.skin(p) - out(p)) - .0150, np.abs(edge(p) + .006) - .0085), *B, .0046, "body", .3)
    fangs = []
    for x in np.linspace(-.112, .112, 9):
        for k in (1, -1): a = surf(s, x, float(line(V(x))[0]) + k * float(gape(V(x))[0]) * 1.05, .044); long = (.074 if abs(abs(x) - .056) < .01 else .050) * (1 - 3.4 * abs(x)) + .012; xx = a + V(.0, -k * long, -.012); fangs.append((a, xx, .0125))
    teeth(P, fangs, "body")
    e = Eyes()
    for x in (-1, 1): c = surf(s, .075 * x, neck - .125, .052); e.add(c, (x * .30, .12, -1), .034, .42 * x, .62); e.add(surf(s, .128 * x, neck - .180, .046), (x * .75, 0, -1), .013, .3 * x); e.add(surf(s, .030 * x, neck - .090, .046), (x * .1, .3, -1), .010, 0)
    e.put(P, "body")
    brow = []
    for x in (-1, 1): brow.append([surf(s, a * x, neck - b, o) for a, b, o in ((.020, .152, .050), (.055, .116, .066), (.098, .088, .060), (.140, .066, .050))])
    P["brow"] = Part(lambda p: claws(p, brow, .0150, .004), (-.18, neck - .20, -.27), (.18, neck - .02, -.02), .0044, "body", .3)
    # its legs hold him round the ribs
    legs = []
    for x in (-1, 1):
        for y, d in ((neck - .30, .05), (neck - .365, .03)): a = surf(s, .10 * x, y, .040, True); m = V(.215 * x, y + .02, -.01); b = surf(s, .125 * x, y - .015, .052); t = surf(s, .070 * x, y - .045 - d * .3, .040); legs.append([a, m + V(0, .02, .05), m, b, t])
    P["leg"] = Part(lambda p: claws(p, legs, .0165, .003), (-.27, w - .05, -.27), (.27, neck - .20, .24), .0050, "body", .3)
    spine(P, s, w + .06, neck - .05)
    # a shoulder plate that grew an eye, and the arm with the blade
    a0 = .118; over = lambda p: np.arctan2(Z(p), Y(p) - arm + .02); x_ = lambda p: -X(p) - a0
    pl = lambda p: smax(np.abs(s.skin(p) - .034 - bands(x_(p), .052, .020)) - .0095, both(-x_(p), x_(p) - .150 + .02 * over(p) ** 2, (np.abs(over(p)) - 1.75) * .06), .006); horn = [((-.165, arm + .085, .0), (-.235, arm + .205, .015), .026), ((-.225, arm + .075, .0), (-.300, arm + .150, .015), .019)]
    P["pauldron"] = Part(lambda p: smin(pl(p), spikes(p, horn), .015), (-.36, arm - .13, -.17), (-.09, arm + .23, .17), .0050, "body", .3)
    blade(P, s, arm)
    gloves(P, s, .575, .640); greaves(P, s)
    return P
def blade(P, s, arm, x0=.400, long=.62):
    """A living bracer, and the blade of bone that grows out of it beyond the hand."""
    x = lambda p: X(p) - x0; br = lambda p: smax(np.abs(s.skin(p) - .024 - bands(-x(p), .062, .016)) - .0095, both(-x(p), x(p) - .188), .005); knob = [((x0 + .02, arm + .055, 0), (x0 - .055, arm + .110, .01), .020), ((x0 + .085, arm + .055, 0), (x0 + .02, arm + .105, .01), .016)]
    P["bracer"] = Part(lambda p: smin(br(p), spikes(p, knob), .012), (x0 - .10, arm - .12, -.12), (x0 + .23, arm + .14, .12), .0048, "R_LowerArm", .3)
    def bone(p):
        t = (X(p) - x0 - .10) / long; c = arm + .058 + .030 * t - .085 * t * t; wide = .036 * np.sqrt(clip(1 - clip(t, 0, 1) ** 2.4, 0, 1)) + .0; v = Y(p) - c; notch = .010 * np.abs(sin(t * 19)) * (v < 0) * (t > .2); return both(np.abs(v + notch * .5) - wide + notch, np.abs(Z(p) + .004) - .0115 * clip(1.15 - np.abs(v) / np.maximum(wide, .004), .1, 1), -t * long) * .8
    P["bone"] = Part(bone, (x0 + .08, arm - .06, -.04), (x0 + long + .14, arm + .13, .04), .0042, "R_LowerArm", .4)
    P["vein"] = Part(lambda p: (lambda t: both(np.abs(Y(p) - arm - .058 - .030 * t + .085 * t * t) - .0065 * (1 - t), np.abs(Z(p) + .004) - .0145, -t, t - .80))((X(p) - x0 - .10) / long), (x0 + .08, arm - .03, -.04), (x0 + long + .14, arm + .13, .04), .0036, "R_LowerArm", .4)
    Eyes().add((x0 + .115, arm + .010, -.082), (0, .15, -1), .021, 1.57).put(P, "R_LowerArm", "arm_eye")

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
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .035; suit(P, s, w); belt_(P, s, w - .012, .026, .034)
    # the head is inside its mouth: a skull with horns above, a jaw below, and two rows of teeth between
    c = h + V(0, .085, -.005); part = lambda p: Y(p) - c[1] + .010 + .30 * clip(-(Z(p) - c[2]) - .02, 0, .3) - .10 * np.abs(X(p))
    skull = lambda p: smin(ell(p, c + V(0, .040, .012), (.128, .142, .150)), ell(p, c + V(0, -.004, -.098), (.088, .082, .100)), .05); jaw = lambda p: smin(ell(p, c + V(0, -.070, .0), (.118, .085, .130)), ell(p, c + V(0, -.095, -.095), (.080, .050, .090)), .05)
    lips = lambda p: clip((c[2] + .10 - Z(p)) / .08, .06, 1)
    ridge = lambda p: .010 * np.exp(-(X(p) / .016) ** 2) + bands(Z(p) - Y(p) * .5, .052, .010) * (Z(p) > c[2] - .03)
    HB = (c - V(.20, .19, .27), c + V(.20, .23, .21)); P["helm"] = Part(lambda p: smax(skull(p) - ridge(p), .020 * lips(p) - part(p), .008), *HB, .0050, "C_Head", .3); P["jaw"] = Part(lambda p: smax(jaw(p) - bands(Z(p), .05, .006), part(p) + .022 * lips(p), .008), *HB, .0050, "C_Head", .3)
    P["flesh"] = Part(lambda p: both(smin(skull(p), jaw(p), .03) + .016, np.abs(part(p)) - .03, Z(p) - c[2] - .06), *HB, .0052, "C_Head", .3); fangs = []
    for a in np.linspace(-1.75, 1.75, 15):       # teeth all along the lips
        d = V(sin(a), 0, -cos(a)).astype(np.float32); ray = np.linspace(.02, .24, 221, dtype=np.float32)
        for k, f in ((1, skull), (-1, jaw)):
            q = c + V(0, -.004, -.03) + ray[:, None] * d; q[:, 1] = c[1] - .010 - .30 * clip(-(q[:, 2] - c[2]) - .02, 0, .3) + .10 * np.abs(q[:, 0]) + k * .024; m = q[np.argmax(f(q[:, None])[:, 0] > -.010)]; big = .058 if abs(abs(a) - .50) < .13 else .040; fangs.append((m, m + V(0, -k * big, 0) + d * .006, .0115 if big < .05 else .0145))
    teeth(P, fangs, "C_Head", "tooth"); e = Eyes()
    for x in (-1, 1): e.add(c + V(.074 * x, .058, -.118), (x * .70, .15, -1), .030, -.42 * x, .60); e.add(c + V(.108 * x, .072, -.052), (x * 1., .15, -.35), .017, -.3 * x, .6); e.add(c + V(.040 * x, .098, -.138), (x * .3, .5, -1), .011, -.3 * x, .6)
    e.put(P, "C_Head")
    horns = [[c + V(.070 * x, .120, .01), c + V(.150 * x, .185, .05), c + V(.215 * x, .260, .040), c + V(.215 * x, .360, -.030)] for x in (-1, 1)]; small = [[c + V(.10 * x, .055, .07), c + V(.170 * x, .075, .13), c + V(.205 * x, .120, .185), c + V(.20 * x, .170, .20)] for x in (-1, 1)]
    P["horn"] = Part(lambda p: low(claws(p, horns, .036, .002), claws(p, small, .024, .002)) - .0022 * sin(Y(p) * 210), c - V(.28, .02, .10), c + V(.28, .42, .25), .0050, "C_Head", .3)
    # the ribs of a chest, open over a heart that glows
    ribs = lambda p: bands(-(Y(p) - .55 * np.abs(X(p))), .064, .020); cy = neck - .205; open_ = lambda p: np.hypot(X(p) / .078, (Y(p) - cy) / .118) * .078 - .078
    edge = lambda p: both(w + .02 - Y(p), Y(p) - neck - .01 - .1 * np.abs(X(p)), np.abs(X(p)) - .160 - .10 * clip(neck - .12 - Y(p), 0, .4)); B = ((-.25, w - .02, -.32), (.25, neck + .07, .29))
    P["shell"] = Part(lambda p: smax(np.abs(s.skin(p) - .052 - ribs(p)) - .0170, both(edge(p), np.where(Z(p) < 0, -open_(p), -9.)), .010), *B, .0060, "body", .28); P["rim"] = Part(lambda p: both(np.abs(s.skin(p) - .052 - ribs(p)) - .0220, np.where(Z(p) < 0, np.abs(open_(p) - .004) - .0085, 9.)), (-.12, cy - .16, -.32), (.12, cy + .16, 0), .0046, "body", .3)
    hc = surf(s, 0, cy, .046); P["heart"] = Part(lambda p: ell(p, hc, (.066, .092, .040)) - .004 * sin(X(p) * 150 + Y(p) * 90), hc - .12, hc + .12, .0048, "body", .3); bars = [((x * .082, cy + y, hc[2] - .040), (x * .004, cy + y - .030, hc[2] - .052), .0155) for x in (-1, 1) for y in (.070, .020, -.030)]; P["bar"] = Part(lambda p: spikes(p, bars), *around_all(bars), .0040, "body", .3)
    belly = lambda p: both(np.abs(s.skin(p) - .040 - bands(Y(p), .050, .012)) - .0110, np.abs(Y(p) - w - .035) - .055, np.abs(X(p)) - .22); P["belly"] = Part(belly, (-.25, w - .04, -.27), (.25, w + .11, .24), .0054, "C_Hips", .3)
    # shoulders as big as heads, each with a mouth of its own
    maws = []; k_ = []
    def shoulder(p, x, g): q = at(p, .215 * x, arm + .045, 0); k = ell(q, (0, 0, 0), (.125 * g, .112 * g, .135 * g)); return smax(k - bands(np.abs(X(q) + .0) + Y(q) * .4, .060, .014) - .006, -k - .020, .004), Y(q) + .045 + .2 * X(q) * x, k
    P["pauldron"] = Part(lambda p: low(*[smax(shoulder(p, x, g)[0], -shoulder(p, x, g)[1], .008) for x, g in ((-1, 1.12), (1, .98))]), (-.41, arm - .10, -.20), (.38, arm + .24, .20), .0056, lambda v: {"L_UpperArm": (v[:, 0] < 0) * .55, "R_UpperArm": (v[:, 0] > 0) * .55, "C_UpperChest": 0 * v[:, 0] + .45}, .28)
    for x, g in ((-1, 1.12), (1, .98)):
        for a in np.linspace(.5, np.pi - .5, 6): d = V(x * sin(a), 0, -cos(a)); b = V(.215 * x, arm - .003 - .0 * g, 0) + d * V(.112, 0, .122) * g; b[1] -= .2 * (b[0] * x - .215); maws.append((b, b + V(0, -.062, 0) + d * .010, .0155))
        for a, l in ((-.55, .12), (.0, .16), (.55, .12)): b = V(.215 * x + .03 * x, arm + .135 * g, a * .11); k_.append((b, b + V(.07 * x, l, a * .10), .026))
    both_ = lambda v: {"L_UpperArm": (v[:, 0] < 0) * .55, "R_UpperArm": (v[:, 0] > 0) * .55, "C_UpperChest": 0 * v[:, 0] + .45}; P["maw"] = Part(lambda p: spikes(p, maws), *around_all(maws), .0042, both_, .3); P["thorn"] = Part(lambda p: spikes(p, k_), *around_all(k_), .0050, both_, .3)
    e = Eyes().add((-.235, arm + .055, -.158), (-.35, .15, -1), .034, .25).add((-.170, arm + .110, -.128), (-.1, .5, -1), .013, .2); e.put(P, "C_UpperChest", "shoulder_eye")
    # one arm is a crab's claw, longer than the arm itself; the other a heavy bracer
    a0 = V(.400, arm, -.01); L_ = "R_LowerArm"; AB = ((.32, arm - .24, -.17), (1.12, arm + .24, .16)); q_ = lambda p: at(p, *a0)
    P["claw"] = Part(lambda p: (lambda q: smin(low(ell(q, (.07, 0, 0), (.120, .085, .085)) - bands(-X(q), .055, .010), smin(ell(q, (.255, .015, 0), (.150, .125, .085)) - bands(-X(q), .070, .010), rope(q, [(.30, .075, 0), (.44, .130, 0), (.58, .100, 0), (.68, .010, 0)], (.062, .056, .038, .003), n=6), .03)), spikes(q, [((.18, .10, 0), (.13, .205, 0), .030), ((.29, .125, 0), (.26, .225, 0), .028), ((.41, .155, 0), (.42, .235, 0), .022)]), .016))(q_(p)), *AB, .0062, L_, .26)
    P["thumb"] = Part(lambda p: (lambda q: rope(q, [(.27, -.070, 0), (.38, -.135, 0), (.52, -.120, 0), (.64, -.030, 0)], (.050, .046, .032, .003), n=6))(q_(p)), *AB, .0054, L_, .28)
    cut = [(a0 + V(x, y, 0), a0 + V(x + .012, y - .040, 0), .013) for x, y in ((.38, .068), (.43, .078), (.48, .074), (.53, .062), (.58, .040))] + [(a0 + V(x, y, 0), a0 + V(x + .012, y + .036, 0), .012) for x, y in ((.39, -.092), (.44, -.090), (.49, -.084), (.54, -.070))]; teeth(P, cut, L_, "cut"); P["joint"] = Part(lambda p: (lambda q: low(ell(q, (.150, 0, 0), (.050, .078, .076)), ell(q, (.285, -.055, 0), (.055, .050, .070))))(q_(p)), *AB, .0056, L_, .28)
    P["bracer"] = Part(lambda p: (lambda x: smin(smax(np.abs(s.skin(p) - .034 - bands(x, .060, .018)) - .0120, both(-x, x - .205), .006), spikes(p, [((-.42 - i * .07, arm + .070, 0), (-.40 - i * .07, arm + .150, .02), .022) for i in range(3)]), .012))(-X(p) - .390), (-.63, arm - .14, -.14), (-.36, arm + .19, .14), .0050, "L_LowerArm", .3); gloves(P, s, .575, .640)
    spine(P, s, w + .06, neck - .02, r=.040, tall=.085)
    tails_(P, w, lambda th: points(5, hip - .62, .24)(th) + .12 * clip(1.8 - np.abs(th), 0, 1), .50, .92, 1.22); greaves(P, s, .50, 1.6)
    fx, _, fz = s.at["R_Foot"]; pair(P, "thigh", lambda p: smax(np.abs(s.leg(p) - .034 - bands(-Y(p), .085, .018)) - .0100, both(.62 - Y(p), Y(p) - hip + .16, .0 - X(p) + .03, Z(p) - .03), .006), *LEG(.60, hip - .10), .0056, .28)
    # the tail of the monster, dragging behind him
    way = [surf(s, 0, w + .03, .02, True), V(.0, hip - .10, .24), V(.05, hip - .42, .40), V(.13, .34, .56), V(.24, .13, .74), V(.40, .09, .88), V(.52, .16, .98)]; P["whip"] = Part(lambda p: rope(p, way, (.062, .058, .050, .040, .030, .020, .010), n=6) - .006 * np.abs(sin((Y(p) - Z(p) * .8) * 42)), (-.10, .0, .04), (.62, w + .10, 1.06), .0066, "C_Hips", .26)
    P["sting"] = Part(lambda p: spikes(p, [(V(.50, .15, .97), V(.60, .36, 1.06), .034), (V(.46, .13, .93), V(.42, .27, 1.03), .018)]), (.36, .08, .86), (.66, .40, 1.12), .0050, "C_Hips", .3)
    return P

# ---- the champion --------------------------------------------------------------------------------------
def champion(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .030; top = float(h[1]) - .012
    front = lambda x, y, o: surf(s, x, y, o)
    pec = [V(.080 * x, neck - .130, front(.074 * x, neck - .130, 0)[2] + .004) for x in (-1, 1)]; ab = [front(.036 * x, neck - .238 - .062 * k, 0) for x in (-1, 1) for k in range(3)]
    def flesh(p):
        q = sx(p); d = s.skin(p) - .016
        lump = lambda d, c, r, k: smin(d, ell(q, c, r), k)
        d = lump(d, (.200, arm + .014, 0), (.105, .098, .098), .025); d = smin(d, cap(q, (.030, neck + .020, .012), (.180, arm + .055, .010), .040, .056), .03); d = lump(d, (.140, neck - .21, .025), (.072, .165, .088), .03)
        d = lump(d, (.300, arm + .018, -.008), (.105, .074, .074), .02); d = lump(d, (.295, arm - .026, .008), (.105, .064, .066), .02); d = lump(d, (.430, arm + .002, -.004), (.110, .070, .066), .02); d = lump(d, (.545, arm, -.020), (.085, .047, .046), .02)
        d = smin(d, cap(p, (0, neck - .02, .010), (0, top, -.002), .078, .070), .025)
        for c in pec: d = smin(d, smax(ell(p, c, (.100, .092, .036)), c[1] - .056 - Y(p), .020), .012)
        for c in ab: d = smin(d, ell(p, c + V(0, 0, -.004), (.034, .028, .024)), .007)
        return d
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
    "asc_common": ("Sakurada_Fumiriya", "HairSample_Male", common, bare(.32, .20, .56), ((90, 24, 6), (255, 160, 60))),
    "asc_seer": ("Sendagaya_Shino", "Sendagaya_Shino", seer, bare(.32, .16, .44), ((90, 20, 60), (255, 130, 170))),
    "asc_brute": ("Sakurada_Fumiriya", "HairSample_Male", brute, rule(off + ("Face", "Eye"), bald, lambda c: (c[:, 1] > .32) & (c[:, 1] < 1.60) & ~((np.abs(c[:, 0]) > .20) & (np.abs(c[:, 0]) < .56)) & ~(c[:, 0] > .3)), ((90, 24, 6), (255, 160, 60))),
    "asc_champion": ("Sakurada_Fumiriya", "HairSample_Male", champion, rule(off, None, lambda c: ((c[:, 1] > .32) & (c[:, 1] < 1.10)) | (np.abs(c[:, 0]) > .585) | (c[:, 1] > 1.68)), ((90, 50, 6), (255, 200, 90)))}
if __name__ == "__main__":
    T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(FOLDER, sys.argv[2:] or list(CAST))

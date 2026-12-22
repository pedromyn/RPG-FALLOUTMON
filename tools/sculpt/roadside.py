"""Sculpts four monsters grown together with something people left behind, one for each region, into godot/showcase/<name>.glb with a face sheet each:
Clucktock (village), a rooster and an alarm clock. Gumbull (road to the seaside), a bullfrog and a gumball machine.
Carousea (seaside town), a seahorse and a carousel. Ramophone (railway town), a ram and a gramophone.
Usage: python tools/sculpt/roadside.py [name ...]      (needs numpy, scipy, pillow and fast-simplification)
"""
import sys
from myths import dots
from seaside import *

def bone_of(*l): return [(n, i, tuple(map(float, c))) for n, i, c in l]
BASE = lambda hip, neck, sh, leg: [("root", None, (0, 0, 0)), ("body", 0, (0, hip, 0)), ("head", 1, (0, neck, 0)), ("arm_l", 1, sh), ("arm_r", 1, (-sh[0], *sh[1:])), ("leg_l", 0, leg), ("leg_r", 0, (-leg[0], *leg[1:]))]
def axis(p, o, d):
    """How far along the line from o in direction d, and how far away from it."""
    d = V(*d) / np.linalg.norm(V(*d)); q = p - V(*o); u = q @ d; return u, np.sqrt(np.maximum((q * q).sum(-1) - u * u, 0))
def bands(p, pts, radii, w):
    """Rings round a tube, one at each point."""
    d = FAR(p)
    for i, c in enumerate(pts): t = V(*pts[min(i + 1, len(pts) - 1)]) - V(*pts[max(i - 1, 0)]); u, r = axis(p, c, t); d = np.minimum(d, np.hypot(r - radii[i], u) - w)
    return d
def sector(a, n): return ((a / (2 * np.pi / n) + .5) % 1 - .5) * 2 * np.pi / n          # the angle inside one of n equal slices
lerp = lambda x, X, Y: np.interp(x, X, Y).astype(np.float32)
flat = lambda q: q * V(1, 1, 0)

# ---- Clucktock: a rooster that wakes everyone, never at the right time ---
def clucktock():
    C = V(0, .600, 0); dq = lambda p: tilt(p, C, -.10); R = lambda q: np.hypot(q[..., 0], q[..., 1])
    drum = lambda p: (lambda q: smax(R(q) - .300, np.abs(q[..., 2]) - .165, .055))(dq(p)); bezel = lambda p: (lambda q: np.hypot(R(q) - .272, np.abs(q[..., 2]) - .160) - .026)(dq(p))
    dial = lambda p: (lambda q: np.maximum(R(q) - .262, np.abs(q[..., 2] - .168) - .010))(dq(p))
    def ticks(p): q = dq(p); a = np.arctan2(q[..., 0], q[..., 1]); k = sector(a, 12); r = R(q); big = np.abs(sector(a, 4)) < .2; return np.maximum(np.maximum(np.abs(r * np.sin(k)) - np.where(big, .013, .007), np.abs(r * np.cos(k) - .214) - np.where(big, .030, .018)), np.abs(q[..., 2] - .180) - .005)
    def hand(pts, r, tip, w):                       # a clock hand with a spade at its end
        def f(p): q = flat(dq(p)); a, b = V(*pts[-1], 0), V(*tip, 0); return np.maximum(np.minimum.reduce([chain(q, [(*c, 0) for c in pts], [r] * len(pts), .003), cap(q, tuple(map(float, a)), tuple(map(float, b)), w, .004)]), np.abs(dq(p)[..., 2] - .188) - .007)
        return f
    hands = lambda p: np.minimum(hand([(.02, -.05), (-.045, .050), (-.030, .072), (-.085, .120)], .010, (-.128, .182), .026)(p), hand([(-.02, -.02), (.070, .062)], .012, (.128, .108), .032)(p)); pin = lambda p: L(dq(p) - V(0, 0, .190)) - .024
    # the feathers of its neck hang over the clock like a cape
    def cape(y0, tooth, t):
        def f(p): z = p[..., 2] * 1.12; r = np.hypot(p[..., 0], z); a = np.arctan2(p[..., 0], z); hem = y0 + tooth * np.abs(np.sin(a * 5.5)); return smax(r - t - lerp(p[..., 1], [.80, .90, 1.0, 1.10, 1.2], [.245, .205, .160, .125, .10]) + .006 * np.abs(np.sin(a * 5.5)), np.maximum(hem - p[..., 1], p[..., 1] - 1.16), .010)
        return f
    cape_a, cape_b = cape(.815, .055, .0), cape(.905, .050, .014)
    head = lambda p: smin(ell(p, (0, 1.190, .015), (.138, .135, .132)), cap(p, (0, 1.05, .0), (0, 1.15, .01), .115, .110), .04)
    beak = lambda p: np.minimum(smax(rope(p, [(0, 1.180, .10), (0, 1.176, .18), (0, 1.146, .245)], [.050, .036, .006], .01), -(p[..., 1] - 1.146), .006), cap(p, (0, 1.132, .11), (0, 1.124, .195), .026, .010)); wattle = lambda p: smin(ell(sx(p), (.026, 1.062, .140), (.026, .056, .022)), ell(sx(p), (.026, 1.098, .128), (.016, .030, .018)), .01)
    # where a rooster has its comb, this one has two bells and a hammer
    bq = lambda p: tilt(sx(p), (.108, 1.372, -.01), 0, -.38); bell = lambda p: (lambda q: np.minimum(smax(np.abs(L(q * V(1, .92, 1)) - .088) - .007, -q[..., 1], .004), np.minimum(np.hypot(np.hypot(q[..., 0], q[..., 2]) - .090, q[..., 1]) - .010, L(q - V(0, .104, 0)) - .017)))(bq(p))
    posts = lambda p: cap(sx(p), (.040, 1.290, .0), (.130, 1.440, -.01), .012, .012); hammer = lambda p: np.minimum(cap(p, (0, 1.29, 0), (0, 1.440, .0), .010, .010), smax(np.hypot(p[..., 1] - 1.448, p[..., 2]) - .026, np.abs(p[..., 0]) - .036, .006)); comb = lambda p: np.minimum.reduce([ell(p, (0, 1.335, .100 - i * .055), (.020, .050 + .012 * (i == 1), .034)) for i in range(3)])
    wing = lambda p: smin(ell(tilt(sx(p), (.315, .640, -.02), .15, .12), (0, 0, 0), (.050, .150, .135)), cap(sx(p), (.24, .74, .0), (.31, .70, -.01), .06, .06), .03)
    F_ = [((.350, .670 - .020 * i, .050 - .045 * i), (.372 - .008 * i, .425 + .048 * i, -.060 - .075 * i)) for i in range(4)]; quills = lambda p: np.minimum.reduce([ell_cap(sx(p), a, b) for a, b in F_])
    def ell_cap(p, a, b): return cap(p, a, b, .040, .031)
    # the tail: sickle feathers, and on each of them a hand that some clock is missing
    def sickle(i):
        f = i * .40; e = V(np.sin(f), np.cos(f), 0); o = V(0, .70, -.13); k = 1. - .07 * abs(i); pts = [tuple(map(float, o + e * a * k + V(.0, -b, -z))) for a, b, z in ((0, 0, 0), (.20, 0, .14), (.42, .0, .22), (.60, .012, .31), (.72, .050, .40), (.79, .115, .49))]; return smooth(pts, 5), (float(np.cos(f)), float(-np.sin(f)), 0.)
    S_ = {i: sickle(i) for i in range(-3, 4)}; at = lambda q, W: np.interp(np.linspace(0, 1, len(q)), np.linspace(0, 1, len(W)), W).tolist()
    def plume(ids): return lambda p: np.minimum.reduce([tape(p, S_[i][0], at(S_[i][0], [.020, .056, .076, .078, .052, .0]), S_[i][1]) for i in ids]) - .011
    needle = lambda p: np.minimum.reduce([tape(p, S_[i][0][:-6], at(S_[i][0][:-6], [.008, .009, .009, .009, .034, .030, .001]), S_[i][1]) for i in S_]) - .018
    legs = lambda p: np.minimum(cap(sx(p), (.115, .30, .0), (.125, .055, .0), .024, .021), np.minimum.reduce([cap(sx(p), (.125, .035, .0), (.125 + a, .020, b), .024, .014) for a, b in ((0, .165), (.075, .125), (-.070, .125), (0, -.095))])); thigh = lambda p: smax(ell(sx(p), (.115, .315, .0), (.080, .095, .082)), -(p[..., 1] - .235 - .022 * np.abs(np.sin(p[..., 0] * 75))), .006)
    claws = lambda p: np.minimum.reduce([cap(sx(p), (.125 + a, .020, b), (.125 + a * 1.35, .010, b * 1.24), .013, .003) for a, b in ((0, .170), (.077, .130), (-.072, .130), (0, -.100))])
    key = lambda p: np.minimum(cap(p, (0, .585, -.15), (0, .585, -.285), .016, .016), np.hypot(np.hypot(np.abs(p[..., 0]) - .062, p[..., 1] - .585) - .046, p[..., 2] + .290) - .017)
    B = BASE(.40, 1.02, (.27, .72, -.01), (.115, .32, 0)) + bone_of(("clap", 2, (0, 1.29, 0)), ("tail_1", 1, (0, .70, -.13)), ("key", 1, (0, .585, -.20)), ("hand", 1, tuple(C)))
    D = ((-.33, .28, -.21), (.33, .92, .25)); T_ = ((-.84, .28, -.70), (.84, 1.46, -.08)); H = ((-.24, 1.26, -.13), (.24, 1.52, .16)); W_ = ((-.46, .38, -.46), (.46, .84, .17)); G = ((-.24, -.005, -.15), (.24, .42, .22))
    P = {"drum": (drum, *D, .0085, "body"), "gold": (bezel, *D, .0060, "body"), "dial": (dial, (-.28, .32, .10), (.28, .89, .25), .0060, "body"), "tick": (ticks, (-.27, .33, .10), (.27, .88, .25), .0040, "body"), "hand": (hands, (-.20, .50, .12), (.20, .82, .25), .0036, "body"), "pin": (pin, (-.03, .56, .15), (.03, .64, .23), .0040, "body"),
         "cape": (cape_a, (-.27, .79, -.25), (.27, 1.18, .25), .0070, rise(.86, 1.02)), "white": (cape_b, (-.27, .88, -.25), (.27, 1.18, .25), .0070, rise(.86, 1.02)), "head": (head, (-.16, 1.02, -.14), (.16, 1.35, .17), .0070, "head"), "beak": (beak, (-.06, 1.09, .06), (.06, 1.24, .27), .0045, "head"), "wattle": (wattle, (-.07, .99, .08), (.07, 1.14, .18), .0045, "head"),
         "bell": (bell, *H, .0052, "head"), "steel": (posts, *H, .0050, "head"), "hammer": (hammer, *H, .0045, "clap"), "comb": (comb, *H, .0050, "head"), "wing": (wing, *W_, .0070, "arm_"), "quill": (quills, *W_, .0065, "arm_"),
         "plume_a": (plume((-3, 0, 3)), *T_, .0085, "tail_1"), "plume_b": (plume((-2, 1)), *T_, .0085, "tail_1"), "plume_c": (plume((-1, 2)), *T_, .0085, "tail_1"), "needle": (needle, *T_, .0065, "tail_1"), "leg": (legs, *G, .0055, "leg_"), "thigh": (thigh, *G, .0065, "leg_"), "claw": (claws, *G, .0042, "leg_"), "key": (key, (-.14, .50, -.32), (.14, .67, -.13), .0055, "key")}
    look = dict(eye=(.069, 1.216, .038, .046), iris=((176, 60, 20), (255, 200, 60)), ink=(52, 26, 36), lid=((255, 246, 228, 255), .34), tilt=.012, brow=((52, 26, 36), 1.276, .010, .013), mouth=(9., "none"), depth=(.02, .30))
    make("clucktock", B, P, (head, (-.126, .126), (1.150, 1.300), look, "head", .004))

# ---- Gumbull: a bullfrog whose throat is full of gumballs ----------------
def gumbull():
    prof = lambda y: lerp(y, [.10, .13, .19, .40, .46, .49], [.200, .232, .222, .172, .205, .205]); rz = lambda p: np.hypot(p[..., 0], p[..., 2]); base = lambda p: smax(rz(p) - prof(p[..., 1]), np.abs(p[..., 1] - .295) - .190, .016)
    trim = lambda p: np.minimum.reduce([ring(p, y, r, w) for y, r, w in ((.125, .226, .018), (.478, .204, .020), (.878, .170, .022))])
    G = V(0, .680, .010); globe = lambda p: smax(L(p - G) - .258, np.abs(p[..., 1] - .680) - .200, .008)
    # the gumballs lie in the globe up to a line, packed like oranges
    rng = np.random.default_rng(7); s = .083; grid = [V((i + .5 * ((j + k) % 2)) * s, k * s * .80, (j * .866 + .29 * (k % 2)) * s) for i in range(-4, 5) for j in range(-4, 5) for k in range(-3, 2)]; balls = [g + G + rng.uniform(-.006, .006, 3).astype(np.float32) for g in grid if .095 < np.linalg.norm(g) < .208 and g[1] < .085 - .25 * g[0] + .02 * np.sin(g[2] * 40)]; col = rng.integers(0, 5, len(balls))
    gum = lambda c: dots([(tuple(map(float, b)), .0405) for b, k in zip(balls, col) if k == c])
    skull = lambda p: smin(ell(p, (0, 1.005, .010), (.292, .150, .245)), ell(p, (0, 1.070, -.06), (.200, .110, .170)), .06); dome = lambda p: L(sx(p) - V(.158, 1.140, .065)) - .097
    head0 = lambda p: smax(smin(skull(p), dome(p), .030), .885 - p[..., 1], .03); lipy = lambda p: .972 + .030 * np.clip(np.abs(p[..., 0]) / .26, 0, 1) ** 2 + .05 * np.clip((.10 - p[..., 2]) / .2, 0, 1); gap = lambda p: np.maximum(np.abs(p[..., 1] - lipy(p)) - .0080, -.02 - p[..., 2])
    head = lambda p: smax(head0(p), -np.maximum(gap(p), -(head0(p) + .024)), .005); lip = lambda p: np.maximum(gap(p) - .004, np.abs(head0(p) + .020) - .008); throat = paint(head0, lambda p: np.maximum(p[..., 1] - lipy(p) + .012, -.03 - p[..., 2]), .0055)
    spots = paint(head0, lambda p: np.minimum.reduce([L((p - V(*c)) * V(1, 1, .8)) - r for c, r in (((.0, 1.17, .04), .034), ((.07, 1.18, -.08), .042), ((-.06, 1.17, -.12), .050), ((.25, 1.07, -.04), .038), ((-.265, 1.05, .02), .034), ((-.23, 1.08, -.12), .040), ((.17, 1.10, -.17), .046), ((.27, 1.01, -.10), .026))]), .0055)
    nares = lambda p: ell(sx(p), (.028, 1.052, .237), (.010, .007, .012)); lid = lambda p: np.minimum(smax(L((p - V(0, 1.145, -.045)) * V(1, 1.6, 1)) - .100, 1.150 - p[..., 1], .006), L(p - V(0, 1.232, -.045)) - .026); lidrim = lambda p: ring(p, 1.158, .098, .012, (0, -.045))
    gumbo = V(-.085, .985, .355); bubble = lambda p: smin(L(p - gumbo) - .118, cap(p, (-.060, .978, .215), (-.072, .980, .26), .020, .030), .025)
    # legs folded the way frogs fold them
    leg = lambda p: smin(chain(sx(p), [(.165, .230, -.050), (.345, .300, .080), (.265, .070, -.020)], [.100, .072, .040], .025), np.minimum.reduce([cap(sx(p), (.265, .045, -.01), (.265 + a, .026, b), .032, .015) for a, b in ((-.075, .190), (.015, .215), (.105, .180))]), .02); pads = lambda p: np.minimum.reduce([ell(sx(p), (.265 + a, .024, b), (.029, .024, .029)) for a, b in ((-.078, .198), (.016, .224), (.110, .188))])
    web = lambda p: np.maximum(np.maximum(np.abs(p[..., 1] - .018) - .007, np.hypot(np.abs(p[..., 0]) - .275, p[..., 2]) - .175), np.maximum(-.02 - p[..., 2] + .0, np.abs(np.abs(p[..., 0]) - .270 - .08 * p[..., 2]) - .030 - .38 * p[..., 2]))
    AL, AR = [(.185, .440, .040), (.335, .385, .120), (.250, .300, .255)], [(-.185, .440, .040), (-.350, .430, .110), (-.400, .600, .190)]
    fing = [((.250, .300, .255), (.185, .325, .290)), ((.250, .300, .255), (.180, .275, .290)), ((.250, .300, .255), (.215, .235, .285)), ((-.400, .600, .190), (-.455, .665, .215)), ((-.400, .600, .190), (-.395, .690, .195)), ((-.400, .600, .190), (-.335, .650, .225))]
    arm = lambda p: np.minimum.reduce([chain(p, AL, [.056, .045, .040], .02), chain(p, AR, [.056, .045, .040], .02)] + [cap(p, a, b, .026, .016) for a, b in fing]); tips = lambda p: np.minimum.reduce([L(p - V(*b)) - .025 for _, b in fing])
    CO = V(-.400, .745, .215); cq = lambda p: tilt(p, CO, .0, .0); coin = lambda p: (lambda q: np.minimum(smax(np.hypot(q[..., 0], q[..., 1]) - .078, np.abs(q[..., 2]) - .011, .004), np.hypot(np.hypot(q[..., 0], q[..., 1]) - .072, np.abs(q[..., 2]) - .008) - .008))(cq(p)); mark = lambda p: (lambda q: np.maximum(np.abs(q[..., 2]) - .016, np.minimum(np.abs(q[..., 0]) - .008, np.abs(np.hypot(q[..., 0], q[..., 1]) - .034) - .007) + 9 * (np.abs(q[..., 1]) > .046)))(cq(p))
    # the works in front: a plate with a slot, a handle to turn, and the flap where the gum comes out
    plate = lambda p: block(p, (0, .345, .175), (.078, .080, .030), .012); slot = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .005, np.abs(p[..., 1] - .398) - .020), np.abs(p[..., 2] - .205) - .006); KO = V(0, .330, .215)
    crank = lambda p: (lambda q: np.minimum(smax(np.hypot(q[..., 0], q[..., 1]) - .040, np.abs(q[..., 2]) - .014, .004), block(tilt(q, (0, 0, .016), 0, .5), (0, 0, 0), (.056, .013, .016), .008)))(p - KO)
    chute = lambda p: smax(block(p, (0, .195, .215), (.072, .052, .050), .016), -block(p, (0, .188, .265), (.050, .032, .040), .008), .004); hole = lambda p: block(p, (0, .188, .222), (.052, .034, .010), .004); prize = lambda p: L(p - V(.012, .184, .250)) - .029
    B = BASE(.14, .90, (.185, .440, .040), (.165, .20, -.03)) + bone_of(("bubble", 2, (-.060, .978, .225)), ("crank", 1, tuple(KO)), ("gum", 1, tuple(G)))
    K = ((-.33, .86, -.27), (.33, 1.27, .29)); Q = ((-.24, .44, -.24), (.24, .82, .26)); F = ((-.42, -.005, -.17), (.42, .42, .27)); A = ((-.49, .20, -.03), (.40, .84, .33)); N = ((-.10, .12, .13), (.10, .45, .29))
    P = {"skin": (head, *K, .0085, "head"), "arm": (arm, *A, .0065, "arm_"), "leg": (leg, *F, .0080, "leg_"), "throat": (throat, *K, .0065, "head"), "spot": (spots, *K, .0062, "head"), "lip": (lip, *K, .0055, "head"), "nares": (nares, (-.05, 1.02, .20), (.05, 1.08, .27), .0035, "head"), "red": (base, (-.25, .09, -.25), (.25, .50, .25), .0085, "body"), "lid": (lid, (-.12, 1.12, -.17), (.12, 1.27, .08), .0055, "head"),
         "chrome": (trim, (-.26, .09, -.26), (.26, .91, .26), .0065, "body"), "chrome_b": (lidrim, (-.13, 1.13, -.17), (.13, 1.19, .08), .0050, "head"), "globe": (globe, (-.27, .46, -.26), (.27, .90, .28), .0090, "body"), **{f"gum_{'abcde'[c]}": (gum(c), *Q, .0070, "gum") for c in range(5)}, "bubble": (bubble, (-.22, .85, .18), (.05, 1.12, .49), .0065, "bubble"),
         "pad": (pads, *F, .0055, "leg_"), "pad_b": (tips, *A, .0050, "arm_"), "web": (web, *F, .0055, "leg_"), "coin": (coin, (-.49, .65, .18), (-.31, .84, .25), .0045, "arm_r"), "mark": (mark, (-.49, .65, .18), (-.31, .84, .25), .0040, "arm_r"), "plate": (plate, *N, .0050, "body"), "slot": (slot, *N, .0030, "body"), "crank": (crank, *N, .0045, "crank"), "chute": (chute, *N, .0050, "body"), "hole": (hole, *N, .0045, "body"), "prize": (prize, *N, .0050, "body")}
    look = dict(eye=(.160, 1.146, .062, .066), iris=((150, 84, 10), (255, 214, 70)), ink=(26, 44, 40), pupil="bar", lid=((104, 178, 78, 255), .42), tilt=-.008, mouth=(9., "none"), depth=(.04, .40))
    make("gumbull", B, P, (head0, (-.250, .250), (1.048, 1.232), look, "head", .004))

# ---- Carousea: a seahorse that still rides its carousel ------------------
def carousea():
    PZ = -.085; Y = [(1.200, .075), (1.080, -.020), (.900, .040), (.720, .065), (.560, .020), (.420, -.050), (.290, -.020), (.215, .085), (.245, .195), (.340, .215), (.375, .140), (.325, .105)]; RR = [.100, .096, .142, .160, .122, .086, .066, .055, .045, .036, .028, .020]
    SP = [(0, *a) for a in Y]; core = lambda p: rope(p, SP, RR, .03, 4); rib = lambda p: .0065 * np.cos(p[..., 1] * 2 * np.pi / .062) * ss(1.10, 1.02, p[..., 1]); horse = lambda p: core(p) - rib(p)
    headb = lambda p: smin(ell(p, (0, 1.225, .085), (.118, .125, .135)), ell(sx(p), (.055, 1.170, .125), (.060, .062, .075)), .03); snout = lambda p: smin(cap(p, (0, 1.180, .16), (0, 1.105, .400), .062, .040), ell(p, (0, 1.098, .418), (.056, .052, .034)), .03); skin = lambda p: smin(smin(horse(p), headb(p), .05), snout(p), .035)
    mouth = lambda p: ell(p, (0, 1.092, .448), (.030, .026, .012)); mid = lambda y: lerp(y, [.42, .56, .72, .90, 1.05], [-.05, .02, .065, .04, -.01]); belly = paint(horse, lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .085 - .02 * np.cos(p[..., 1] * 2 * np.pi / .062), mid(p[..., 1]) - p[..., 2]), np.abs(p[..., 1] - .735) - .285), .010)
    # a mane of coral curls down the back of its neck, and a fin like a fan
    curls = [((0, 1.310, .02), (0, 1.400, -.06), (0, 1.375, -.150), .045), ((0, 1.260, -.02), (0, 1.300, -.15), (0, 1.235, -.225), .045), ((0, 1.170, -.05), (0, 1.170, -.190), (0, 1.095, -.240), .042), ((0, 1.070, -.08), (0, 1.040, -.200), (0, .965, -.235), .038), ((0, .97, -.07), (0, .925, -.175), (0, .855, -.195), .032)]
    mane = lambda p: np.minimum.reduce([rope(p, [(x * .055 + a[0], a[1], a[2]), (x * .085, b[1] - .02 * abs(x), b[2]), (x * .070, c[1], c[2])], [r, r * .85, .006], .01, 4) for a, b, c, r in curls for x in (-1, 0, 1)])
    def fan(p, o, a0, a1, r0, n, plane):
        q = p - V(*o); u, v, w = plane(q); r = np.hypot(u, v); a = np.arctan2(v, u); t = (a - a0) / (a1 - a0); edge = r0 * (1 - .10 * np.abs(np.cos(t * n * np.pi))) * (.80 + .20 * np.sin(np.clip(t, 0, 1) * np.pi)); return smax(np.abs(w) - .010 - .007 * np.cos(t * n * 2 * np.pi), np.maximum(r - edge, np.maximum(a0 - a, a - a1) * r), .006)
    dorsal = lambda p: fan(p, (0, .640, -.06), -.65, .95, .270, 6, lambda q: (-q[..., 2], q[..., 1], q[..., 0])); fins = lambda p: fan(sx(p), (.120, .905, .045), -.75, .80, .215, 5, lambda q: (q[..., 0] * .94 - q[..., 2] * .34, q[..., 1], q[..., 0] * .34 + q[..., 2] * .94))
    # the pole with its winding stripe, the platform and the striped roof
    pr = lambda p: np.hypot(p[..., 0], p[..., 2] - PZ); pa = lambda p: np.arctan2(p[..., 0], p[..., 2] - PZ); pole = lambda p: smax(pr(p) - .026 - .005 * np.cos(pa(p) * 2 - p[..., 1] * 46), np.abs(p[..., 1] - .80) - .78, .004)
    stage = lambda p: smax(pr(p) - lerp(p[..., 1], [0, .035, .05, .09], [.330, .330, .300, .285]), np.abs(p[..., 1] - .045) - .045, .010); rimb = lambda p: np.minimum(np.hypot(pr(p) - .322, p[..., 1] - .020) - .017, np.hypot(pr(p) - .286, p[..., 1] - .090) - .013); fields = lambda p: np.maximum(np.maximum(np.abs(p[..., 1] - .097) - .004, pr(p) - .272), (np.abs(sector(pa(p), 8)) - np.pi / 16) * pr(p))
    top = lambda y: lerp(y, [1.475, 1.500, 1.56, 1.66, 1.76, 1.82], [.445, .440, .330, .190, .070, .020]); roof = lambda p: smax(np.abs(pr(p) * (1 + .012 * np.cos(pa(p) * 12)) - top(p[..., 1])) * .75 - .010, np.maximum(1.485 - p[..., 1], p[..., 1] - 1.81), .006); half = lambda p: (np.abs(sector(pa(p), 6)) - np.pi / 12) * pr(p)
    val = lambda p: np.maximum(np.abs(pr(p) - .446) - .010, np.maximum(p[..., 1] - 1.505, 1.405 + .055 * np.abs(np.sin(pa(p) * 6)) ** .6 * 0 + .050 * (1 - np.abs(np.cos(sector(pa(p), 12) * 6)) ** .7) - p[..., 1])); roof_a = lambda p: np.maximum(np.minimum(roof(p), val(p)), half(p)); roof_b = lambda p: np.maximum(np.minimum(roof(p), val(p)), -half(p))
    crown = lambda p: np.minimum.reduce([np.hypot(pr(p) - .450, p[..., 1] - 1.500) - .014, L(p - V(0, 1.850, PZ)) - .036, cap(p, (0, 1.80, PZ), (0, 1.98, PZ), .009, .009)]); flag = lambda p: np.maximum(np.maximum(np.abs(p[..., 2] - PZ - .014 * np.sin(p[..., 0] * 40)) - .007, np.abs(p[..., 0] - .075) - .075), np.abs(p[..., 1] - 1.945) - .038 * (1 - (p[..., 0]) / .16))
    lamps = dots([((.446 * np.sin(a), 1.395, PZ + .446 * np.cos(a)), .018) for a in (np.arange(12) + .5) * np.pi / 6] + [((.318 * np.sin(a), .055, PZ + .318 * np.cos(a)), .015) for a in (np.arange(16) + .5) * np.pi / 8])
    # its finery: a saddle cloth, a bridle, a collar with a gem and three plumes
    cloth = lambda p: smax(core(p) - .022, np.maximum(np.abs(p[..., 1] - .730 - .10 * (p[..., 2] - .06)) - .105, p[..., 2] - .125), .006); fringe = lambda p: np.maximum(np.abs(core(p) - .022) - .011, np.maximum(np.maximum(np.abs(np.abs(p[..., 1] - .730 - .10 * (p[..., 2] - .06)) - .100) - .013, p[..., 2] - .128), -9.)); edge = lambda p: np.maximum(np.abs(core(p) - .022) - .011, np.maximum(np.abs(p[..., 2] - .118) - .012, np.abs(p[..., 1] - .730 - .10 * (p[..., 2] - .06)) - .108))
    stars = lambda p: np.maximum(np.abs(core(p) - .024) - .006, np.minimum.reduce([(lambda y, z: np.hypot(y, z) - .020 - .012 * np.cos(5 * np.arctan2(z, y)))(p[..., 1] - a, p[..., 2] - b) for a, b in ((.77, .06), (.69, .00), (.77, -.04), (.685, .085))]) + 9 * (np.abs(p[..., 0]) < .05))
    full = lambda p: smin(headb(p), snout(p), .035); sq = lambda p: axis(p, (0, 1.180, .16), (0, -.075, .24)); bridle = lambda p: np.maximum(np.abs(full(p) - .003) - .008, np.minimum(np.abs(sq(p)[0] - .105) - .013, np.maximum(np.abs(p[..., 1] - 1.155 - .32 * (.12 - p[..., 2])) - .012, p[..., 2] - .25))); studs = lambda p: ell(sx(p), (.112, 1.160, .100), (.020, .026, .026))
    collar = lambda p: smax(np.abs(core(p) - .010) - .014, np.abs(p[..., 1] - 1.010 + .42 * p[..., 2]) - .020, .006); gem = lambda p: ell(p, (0, .950, .196), (.034, .042, .024)); setting = lambda p: ell(p, (0, .950, .184), (.047, .055, .018))
    feather = lambda p: np.minimum.reduce([rope(p, [(0, 1.330, .085), (x * .05, 1.385, .105), (x * .125, 1.415 - abs(x) * .022, .120), (x * .165, 1.385 - abs(x) * .03, .165)], [.018, .034, .034, .010], .01, 4) if x else rope(p, [(0, 1.330, .085), (0, 1.395, .110), (0, 1.430, .160), (0, 1.400, .215)], [.018, .036, .036, .010], .01, 4) for x in (-1, 0, 1)]); clasp = lambda p: ell(p, (0, 1.332, .095), (.034, .026, .030))
    B = bone_of(("root", None, (0, 0, 0)), ("body", 0, (0, .10, PZ)), ("ride", 1, (0, .60, 0)), ("head", 2, (0, 1.09, -.02)), ("arm_l", 2, (.12, .905, .045)), ("arm_r", 2, (-.12, .905, .045)), ("leg_l", 0, (.1, .05, 0)), ("leg_r", 0, (-.1, .05, 0)), ("top", 1, (0, 1.50, PZ)), ("tail_1", 2, (0, .42, -.05)))
    def w(v): h = ss(1.02, 1.12, v[:, 1]); t = ss(.46, .38, v[:, 1]); return {"head": h, "tail_1": t, "ride": 1 - h - t}
    X_ = ((-.18, .17, -.24), (.18, 1.38, .48)); T_ = ((-.48, 1.36, -.57), (.48, 1.84, .40)); S_ = ((-.36, -.005, -.45), (.36, .12, .28)); C_ = ((-.20, .60, -.14), (.20, .86, .26)); H = ((-.15, 1.03, -.08), (.15, 1.38, .47))
    P = {"skin": (skin, *X_, .0080, w), "belly": (belly, (-.13, .44, .0), (.13, 1.03, .25), .0065, w), "mouth": (mouth, (-.05, 1.05, .42), (.05, 1.13, .47), .0042, "head"), "mane": (mane, (-.16, .83, -.27), (.16, 1.45, .06), .0065, w), "fin": (dorsal, (-.03, .42, -.36), (.03, .92, -.04), .0050, "ride"), "fin_b": (fins, (-.36, .73, -.10), (.36, 1.08, .16), .0055, "arm_"),
         "pole": (pole, (-.04, .01, -.13), (.04, 1.60, -.04), .0055, "body"), "stage": (stage, *S_, .0085, "root"), "gold": (rimb, *S_, .0060, "root"), "field": (fields, *S_, .0060, "root"), "roof_a": (roof_a, *T_, .0075, "top"), "roof_b": (roof_b, *T_, .0075, "top"), "gold_b": (crown, (-.48, 1.47, -.57), (.48, 2.0, .40), .0065, "top"), "flag": (flag, (-.01, 1.89, -.12), (.16, 2.0, -.05), .0045, "top"),
         "lamp": (lamps, (-.48, .03, -.57), (.48, 1.43, .40), .0070, lambda v: (lambda k: {"top": k, "root": 1 - k})(1. * (v[:, 1] > .7))), "cloth": (cloth, *C_, .0065, "ride"), "gold_c": (lambda p: np.minimum(fringe(p), edge(p)), *C_, .0052, "ride"), "star": (stars, *C_, .0045, "ride"), "strap": (bridle, *H, .0050, "head"), "gold_d": (studs, *H, .0050, "head"), "collar": (collar, (-.16, .88, -.16), (.16, 1.08, .22), .0060, "ride"), "setting": (setting, (-.06, .88, .10), (.06, 1.03, .24), .0045, "ride"), "gem": (gem, (-.06, .88, .10), (.06, 1.03, .24), .0045, "ride"),
         "feather": (feather, (-.22, 1.30, .04), (.22, 1.48, .24), .0055, "head"), "gold_e": (clasp, (-.05, 1.29, .05), (.05, 1.37, .14), .0045, "head")}
    look = dict(eye=(.072, 1.255, .040, .050), iris=((44, 60, 170), (130, 220, 255)), ink=(24, 34, 70), lash=2, cheek=(.092, 1.193, (255, 140, 150, 255)), mouth=(9., "none"), depth=(.0, .30))
    make("carousea", B, P, (headb, (-.114, .114), (1.165, 1.330), look, "head", .004))

# ---- Ramophone: a ram that plays its own horns ---------------------------
def ramophone():
    BX = V(0, .580, 0); case = lambda p: block(p, tuple(BX), (.225, .185, .160), .030); mould = lambda p: np.minimum.reduce([block(p, (0, y, 0), (.246, .024, .181), .014) for y in (.400, .765)]); panel = lambda p: np.maximum(np.abs(block(p, tuple(BX), (.225, .185, .160), .030)) - .006, np.maximum(np.abs(np.maximum(np.abs(p[..., 2]) / .115, np.abs(p[..., 1] - .580) / .125) - 1) * .115 - .007, .15 - np.abs(p[..., 0])))
    rng = np.random.default_rng(3)
    def wool(L_, seed_d, k=.022):                   # curls of wool: many balls that melt a little into each other and into a core
        def f(p):
            d = seed_d(p)
            for c, r in L_: d = smin(d, L(p - V(*c)) - r, k)
            return d
        return f
    ringof = lambda n, y, rx, rz, r, o=0.: [((rx * np.sin(a), y + rng.uniform(-.012, .012), rz * np.cos(a)), r * rng.uniform(.9, 1.12)) for a in (np.arange(n) + o) * 2 * np.pi / n]
    ruff = wool(ringof(11, .815, .185, .160, .066) + ringof(9, .880, .130, .115, .060, .5), lambda p: ell(p, (0, .84, 0), (.17, .07, .15))); breech = wool(ringof(11, .345, .175, .135, .068) + ringof(8, .285, .120, .095, .062, .4), lambda p: ell(p, (0, .33, 0), (.17, .08, .13)))
    face_ = lambda p: smin(ell(p, (0, 1.045, .050), (.138, .150, .145)), ell(p, (0, .975, .165), (.090, .072, .092)), .055); mop = wool([((x, y, z), r) for x, y, z, r in ((0, 1.205, .115, .058), (.070, 1.195, .095, .054), (-.070, 1.195, .095, .054), (.035, 1.245, .055, .060), (-.045, 1.250, .050, .060), (.105, 1.200, .020, .058), (-.105, 1.200, .020, .058), (0, 1.265, -.02, .064), (.070, 1.225, -.06, .064), (-.070, 1.225, -.06, .064), (.110, 1.130, -.06, .062), (-.110, 1.130, -.06, .062), (.095, 1.030, -.075, .066), (-.095, 1.030, -.075, .066), (0, 1.170, -.115, .070), (.05, 1.075, -.120, .068), (-.05, 1.075, -.120, .068), (0, .98, -.10, .070), (.07, .95, -.06, .062), (-.07, .95, -.06, .062))], lambda p: ell(p, (0, 1.12, -.03), (.13, .12, .11)))
    nose = lambda p: smin(ell(p, (0, 1.010, .248), (.034, .017, .016)), cap(p, (0, 1.000, .256), (0, .972, .258), .006, .005), .008); ear = lambda p: ell(tilt(sx(p), (.195, 1.045, -.005), .2, -.22 + np.pi / 2), (0, 0, 0), (.034, .082, .022)); inner = lambda p: ell(tilt(sx(p), (.200, 1.045, .014), .2, -.22 + np.pi / 2), (0, 0, 0), (.020, .058, .012))
    # the horns wind once round and open into the bells of a gramophone
    HP = smooth([(.095, 1.190, .0), (.160, 1.310, -.055), (.280, 1.345, -.130), (.385, 1.250, -.165), (.395, 1.105, -.130), (.325, 1.010, -.055), (.285, 1.030, .045), (.330, 1.105, .105)], 6); HR = np.interp(np.linspace(0, 1, len(HP)), [0, .3, .6, .85, 1], [.064, .060, .050, .040, .036]).tolist(); cut_ = len(HP) * 3 // 5
    horn = lambda p: chain(sx(p), HP[:cut_ + 1], HR[:cut_ + 1], .01); ridge = lambda p: bands(sx(p), HP[2:cut_:2], [r - .002 for r in HR[2:cut_:2]], .010); pipe = lambda p: chain(sx(p), HP[cut_:], HR[cut_:], .01); joint = lambda p: bands(sx(p), [HP[cut_], HP[-1]], [HR[cut_], HR[-1]], .017)
    O, D = HP[-1], V(.62, .50, .60); D = D / np.linalg.norm(D); e1 = np.cross(D, V(0, 1, 0)); e1 /= np.linalg.norm(e1); e2 = np.cross(D, e1)
    def bq(p): q = sx(p) - V(*O); u = q @ D; a_, b_ = q @ e1, q @ e2; return u, np.hypot(a_, b_), np.arctan2(b_, a_)
    flare = lambda u: lerp(u, [-.02, .05, .12, .18, .23, .265], [.034, .046, .070, .108, .165, .235]); petal = lambda a: 1 + .055 * np.abs(np.cos(a * 4)) - .03
    def bell(p): u, r, a = bq(p); return smax((np.abs(r - flare(u) * petal(a)) - .013) * .62, np.maximum(-.02 - u, u - .262), .004)
    def lining(p): u, r, a = bq(p); return np.maximum((np.abs(r - flare(u) * petal(a) + .026) - .010) * .62, np.maximum(-u, u - .258))
    def lip(p): u, r, a = bq(p); return np.hypot(r - .228 * petal(a), u - .260) - .013
    def rays(p): u, r, a = bq(p); return np.maximum(np.maximum((np.abs(r - flare(u) * petal(a) + .032) - .010) * .62, np.maximum(.10 - u, u - .252)), np.abs(sector(a + np.pi / 8, 8)) * r - .10 * r)
    # on the case: a record that turns, its arm, and the crank that winds it up
    RC = V(0, .582, .172); rr = lambda p: np.hypot(p[..., 0] - RC[0], p[..., 1] - RC[1]); record = lambda p: np.maximum(rr(p) - .152 , np.abs(p[..., 2] - RC[2]) - .010 - .0022 * np.sin(rr(p) * 420) * (rr(p) > .06)); label = lambda p: np.maximum(rr(p) - .054, np.abs(p[..., 2] - RC[2]) - .0145); wedge = lambda p: np.maximum(np.maximum(rr(p) - .054, np.abs(p[..., 2] - RC[2]) - .0165), np.abs(np.arctan2(p[..., 1] - RC[1], p[..., 0])) - .8); spindle = lambda p: L(p - V(0, .582, .186)) - .013
    needle = lambda p: np.minimum.reduce([L(p - V(.178, .735, .185)) - .030, rope(p, [(.178, .735, .205), (.165, .690, .222), (.105, .640, .212)], [.013, .012, .012], .01, 4), ell(p, (.094, .632, .203), (.026, .026, .016))]); crank = lambda p: np.minimum(chain(p, [(-.21, .570, -.02), (-.300, .570, -.02), (-.300, .465, .040)], [.014, .014, .014], .004), L(p - V(-.232, .570, -.02)) - .026); knob = lambda p: cap(p, (-.305, .465, .040), (-.365, .465, .040), .022, .026)
    AL, AR = [(.215, .755, .0), (.350, .640, .020), (.345, .520, .150)], [(-.215, .755, .0), (-.385, .690, .070), (-.400, .860, .170)]; arm = lambda p: np.minimum(chain(p, AL, [.056, .048, .044], .02), chain(p, AR, [.056, .048, .044], .02)); hoof = lambda p: np.minimum.reduce([smax(L((p - V(*c)) * V(1, .9, 1)) - .058, .008 - np.abs(p[..., 0] - c[0]), .008) for c in ((.343, .488, .180), (-.402, .905, .190))])
    puff = wool([((s * x, y, z), r) for s in (-1, 1) for x, y, z, r in ((.225, .765, .045, .058), (.240, .770, -.040, .058), (.285, .725, .005, .058), (.270, .700, .055, .048), (.275, .695, -.045, .050))], lambda p: ell(sx(p), (.24, .74, 0), (.06, .06, .06)))
    sleeve = [lambda p, i=i: block(tilt(p, (.268 + .026 * i, .470, .010 - .018 * i), .16 - .12 * i, .04), (0, 0, 0), (.010, .135, .135), .004) for i in range(3)]
    legs = lambda p: cap(sx(p), (.105, .30, .0), (.112, .095, .0), .052, .046); feet = lambda p: smax(smax(cap(sx(p), (.112, .085, .005), (.115, .030, .020), .058, .070), .004 - p[..., 1], .008), .007 - np.abs(sx(p)[..., 0] - .115) - 9 * (p[..., 2] < .035), .006)
    B = BASE(.38, .92, (.215, .755, 0), (.105, .30, 0)) + bone_of(("disc", 1, tuple(RC)), ("crank", 1, (-.232, .570, -.02)), ("horn_l", 2, (.10, 1.20, 0)), ("horn_r", 2, (-.10, 1.20, 0)))
    N = ((-.70, .90, -.24), (.70, 1.55, .46)); K = ((-.26, .36, -.20), (.26, .80, .20)); A = ((-.48, .41, -.10), (.43, .98, .26)); G = ((-.20, -.005, -.09), (.20, .36, .12)); F = ((-.19, .39, .15), (.23, .78, .25))
    P = {"fur": (face_, (-.16, .88, -.12), (.16, 1.21, .28), .0070, "head"), "arm": (arm, *A, .0070, "arm_"), "leg": (legs, *G, .0070, "leg_"), "ear": (ear, (-.30, .97, -.06), (.30, 1.12, .06), .0055, "head"), "inner": (inner, (-.30, .97, -.06), (.30, 1.12, .06), .0050, "head"), "nose": (nose, (-.05, .95, .21), (.05, 1.04, .28), .0038, "head"),
         "wool": (ruff, (-.28, .73, -.26), (.28, .97, .26), .0085, "body"), "wool_b": (breech, (-.27, .19, -.23), (.27, .44, .23), .0085, "body"), "wool_c": (mop, (-.20, .87, -.21), (.20, 1.35, .19), .0080, "head"), "wool_d": (puff, (-.36, .63, -.12), (.36, .85, .13), .0080, "arm_"), "case": (case, *K, .0085, "body"), "mould": (mould, *K, .0070, "body"), "panel": (panel, *K, .0055, "body"),
         "horn": (horn, *N, .0080, "horn_"), "ridge": (ridge, *N, .0065, "horn_"), "gold": (lambda p: np.minimum(np.minimum(bell(p), pipe(p)), joint(p)), *N, .0072, "horn_"), "gold_b": (lip, *N, .0065, "horn_"), "lining": (lining, *N, .0068, "horn_"), "ray": (rays, *N, .0060, "horn_"),
         "record": (record, *F, .0045, "disc"), "label": (label, *F, .0045, "disc"), "wedge": (wedge, *F, .0045, "disc"), "gold_c": (lambda p: np.minimum(needle(p), spindle(p)), *F, .0045, "body"), "gold_d": (crank, (-.33, .44, -.06), (-.19, .61, .07), .0050, "crank"), "knob": (knob, (-.40, .43, .0), (-.28, .50, .08), .0045, "crank"),
         "hoof": (hoof, *A, .0060, "arm_"), "hoof_b": (feet, *G, .0060, "leg_"), **{f"sleeve_{'abc'[i]}": (sleeve[i], (.22, .30, -.17), (.36, .64, .17), .0055, "body") for i in range(3)}}
    look = dict(eye=(.071, 1.080, .037, .046), iris=((120, 62, 20), (250, 186, 74)), ink=(44, 26, 36), pupil="bar", lid=((112, 78, 80, 255), .40), tilt=-.008, mouth=(.944, "cat"), grin=.024, depth=(.05, .34))
    make("ramophone", B, P, (face_, (-.122, .122), (.905, 1.150), look, "head", .004))

ALL_ = dict(clucktock=clucktock, gumbull=gumbull, carousea=carousea, ramophone=ramophone)

if __name__ == "__main__":
    for n in sys.argv[1:] or ALL_: ALL_[n]()

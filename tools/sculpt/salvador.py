"""Sculpts the monsters of Salvador (Act 2) into godot/showcase/<name>.glb, with a face sheet for those that have one:
Berimbico, Tabuleira, Varalti, Azuleju, Trionca and Escadario.
Usage: python tools/sculpt/salvador.py [name ...]      (needs numpy, scipy, pillow and fast-simplification)
"""
from ramophone import *

def leaf(p, c, rx, rz, l, w, bend=0., t=.007):
    """A pointed leaf that grows up from c and bends forward."""
    q = tilt(p, c, rx, rz); k = np.clip(q[..., 1] / l, 0, 1); z = q[..., 2] - bend * k * k
    return smax(np.maximum(np.abs(q[..., 0]) - w * np.sin(np.pi * (k * .88 + .10)) ** .8, np.abs(q[..., 1] - l / 2) - l / 2) * .8, np.abs(z + .3 * np.abs(q[..., 0])) * .85 - t, .004)
def flat(p, c, rz=0., rx=0.): q = tilt(p, c, rx, rz); return q[..., 0], q[..., 1], q[..., 2]
def beads(p, pts, r): return np.minimum.reduce([L(p - V(*c)) - r for c in pts])
def rr(p, c=(0, 0)): return np.hypot(p[..., 0] - c[0], p[..., 2] - c[1])
def hand(p, c, f, r=.046, l=.055):
    """A round paw with three short fingers that point along f."""
    c, f = V(*c), V(*f); f = f / np.linalg.norm(f); s = np.cross(f, V(0, 1, 0)); s = s / max(np.linalg.norm(s), 1e-6); u = np.cross(s, f)
    return smin(L(p - c) - r, np.minimum.reduce([cap(p, c + u * k * r * .62 + f * r * .4, c + u * k * r * .72 + f * (r * .4 + l), r * .44, r * .36) for k in (-1, 0, 1)]), .012)

# ---- Berimbico: a toucan whose beak is a berimbau, dressed for the roda --
def berimbico():
    head = lambda p: ell(p, (0, 1.000, .010), (.192, .172, .182))
    torso = lambda p: smin(ell(p, (0, .565, -.01), (.168, .205, .150)), cap(p, (0, .64, -.01), (0, .90, .0), .125, .112), .06)
    whole = lambda p: smin(torso(p), head(p), .05)
    bib = paint(whole, lambda p: np.maximum(np.maximum(np.hypot(p[..., 0] / .150, (p[..., 1] - .800) / .165) - 1, .02 - p[..., 2]) * .12, -9.), .0065); sash = paint(whole, lambda p: np.maximum(np.abs(np.hypot(p[..., 0] / .150, (p[..., 1] - .800) / .165) - 1.07) * .15 - .012, np.maximum(p[..., 1] - .74, .02 - p[..., 2])), .0068)
    # the beak is the bow: an arch of wood, a steel wire below it and a gourd at the throat
    BP = [(0, .985, .100), (0, 1.075, .270), (0, 1.085, .460), (0, 1.010, .635), (0, .880, .730), (0, .800, .742)]; BR = [.088, .090, .078, .058, .036, .020]
    beak = lambda p: rope(p * V(1.18, 1, 1), BP, BR, .02, 6)
    s_ = lambda p: p[..., 2] - .62 * np.clip(.98 - p[..., 1], 0, 1) * -1            # how far along the arch
    zone = lambda lo, hi: paint(beak, lambda p: np.maximum(lo - s_(p), s_(p) - hi), .0055)
    line = paint(beak, lambda p: np.abs(p[..., 1] - 1.0 + .30 * (p[..., 2] - .33) ** 2 * 2 + .034) - .0045 + 9 * ((p[..., 2] > .56) | (p[..., 2] < .13)), .0060)
    W0, W1 = (0, .792, .738), (0, .868, .110); wire = lambda p: cap(p, W0, W1, .0062); wound = lambda p: np.minimum(bands(p, [(0, .815, .745), (0, .832, .747), (0, .849, .745)], [.030, .032, .034], .0085), L(p - V(*W0)) - .017)
    GC = V(0, .770, .262); GD = V(0, -.35, 1.); GD = GD / np.linalg.norm(GD); gu = lambda p: (p - GC) @ GD
    gourd = lambda p: smax(np.abs(ell(p, tuple(GC), (.128, .118, .118)) + .009) - .009, gu(p) - .058, .006); pulp = lambda p: np.maximum(np.abs(ell(p, tuple(GC), (.128, .118, .118)) + .021) - .005, gu(p) - .050); lip = lambda p: (lambda u, r: np.hypot(u - .057, r - .100) - .0095)(*axis(p, tuple(GC), tuple(GD)))
    carve = paint(lambda p: ell(p, tuple(GC), (.128, .118, .118)), lambda p: np.maximum(np.minimum(np.abs(gu(p) - .020) - .0050, np.maximum(np.abs(np.abs(((np.arctan2(p[..., 0], p[..., 1] - GC[1]) / (2 * np.pi / 14)) % 1) - .5) * .052 - .5 * np.abs(gu(p) + .012) ) - .0045, np.abs(gu(p) + .012) - .026)), gu(p) - .040), .0050)
    loop = lambda p: np.minimum(np.abs(np.hypot(p[..., 1] - .884, (p[..., 2] - .270) * 1.) - .028) * 1. + np.maximum(np.abs(p[..., 0]) - .010, 0) - .008, 9.)
    ring_eye = paint(head, lambda p: np.maximum(np.hypot((np.abs(p[..., 0]) - .125), (p[..., 1] - 1.045) * .92) - .080, -p[..., 2]), .0050)
    LF = [(-.10, 0, .235, .046, .02), (-.42, .45, .215, .042, .02), (-.42, -.45, .215, .042, .02), (-.80, .85, .190, .038, .02), (-.80, -.85, .190, .038, .02), (-.95, .0, .240, .044, .03), (-1.40, .45, .200, .040, .03), (-1.40, -.45, .200, .040, .03)]
    crest = lambda lo: (lambda p: np.minimum.reduce([(lambda d, y: np.maximum(d, (l * .66 - y) if lo else (y - l * .66)))(leaf(p, (0, 1.135, -.055), rx, rz, l, w, b), tilt(p, (0, 1.135, -.055), rx, rz)[..., 1]) for rx, rz, l, w, b in LF]))
    # white trousers, a plaited cord round the waist and bare blue feet
    def slack(p):
        q = sx(p); d = smin(ell(p, (0, .435, -.005), (.178, .100, .158)), smin(cap(q, (.080, .37, .0), (.150, .135, .01), .094, .082), L((q - V(.150, .135, .01)) * V(1, 1.2, 1)) - .086, .02), .05)
        return smax(smax(d + .005 * np.sin(p[..., 1] * 60 + p[..., 0] * 30) * (p[..., 1] < .30), .085 - p[..., 1], .008), p[..., 1] - .500, .008)
    waist = lambda p: np.hypot(np.hypot(p[..., 0] / 1.10, p[..., 2] + .005) - .160, p[..., 1] - .478)
    twist = lambda p: np.sin(np.arctan2(p[..., 0], p[..., 2]) * 13 + np.arctan2(p[..., 1] - .478, np.hypot(p[..., 0] / 1.10, p[..., 2]) - .160) * 1.) ; EN = [[(.070, .470, .165), (.100, .400, .195), (.095, .300, .200), (.115, .225, .215)], [(.070, .470, .165), (.050, .395, .200), (.040, .320, .205), (.020, .270, .215)]]
    cord = lambda p: np.minimum.reduce([waist(p) - .0210 - .004 * np.abs(twist(p)), L(p - V(.072, .472, .172)) - .034] + [rope(p, e, [.016, .015, .015, .021], .004, 5) - .003 * np.sin(p[..., 1] * 170) for e in EN])
    cord_b = lambda p: np.maximum(cord(p) - .0025, np.where(p[..., 1] > .455, .35 - np.abs(twist(p) + .2) * 1., .5 - np.abs(np.sin(p[..., 1] * 42 + p[..., 0] * 30))) * .02)
    feet = lambda p: smin(cap(sx(p), (.150, .13, .005), (.150, .035, .0), .026, .026), np.minimum.reduce([cap(sx(p), (.150, .030, .0), (.150 + x, .022, z), .024, .017) for x, z in ((.050, .125), (-.035, .130), (.045, -.095), (-.040, -.090))]), .015); claws = lambda p: np.minimum.reduce([cap(sx(p), (.150 + x, .022, z), (.150 + x * 1.25, .010, z * 1.28), .013, .003) for x, z in ((.050, .125), (-.035, .130), (.045, -.095), (-.040, -.090))])
    AL, AR = [(.140, .745, -.01), (.300, .640, .100), (.225, .745, .310)], [(-.140, .745, -.01), (-.330, .650, .060), (-.330, .770, .245)]
    def wing(p):
        d = np.minimum(chain(p, AL, [.066, .062, .045], .03), chain(p, AR, [.066, .062, .045], .03)); fe = np.minimum.reduce([ell(tilt(p, (s * (.300 + .012 * i), .625 - .040 * i, .075 - .040 * i), -.5 - .25 * i, s * .35), (0, -.050, 0), (.022, .100, .040)) for s in (1, -1) for i in range(3)]); return smin(d, fe, .02)
    hands = lambda p: np.minimum(hand(p, (.205, .765, .345), (-.75, .35, .35), .040, .045), hand(p, (-.322, .785, .285), (.55, .55, .5), .040, .045))
    SK = (V(-.385, .690, .200), V(-.050, 1.000, .690)); stick = lambda p: cap(p, SK[0], SK[1], .0085, .0065); coin = lambda p: smax(np.hypot(p[..., 1] - .800, p[..., 2] - .395) - .034, np.abs(p[..., 0] - .130) - .008, .003)
    KC = (-.352, .660, .285); kq = lambda p: tilt(p, KC, .15, .25); shaker = lambda p: (lambda q: smax(np.hypot(q[..., 0], q[..., 2]) - (.052 - .32 * np.clip(q[..., 1] + .02, 0, .1)) - .0032 * np.sin(q[..., 1] * 260), np.abs(q[..., 1]) - .060, .006))(kq(p)); shaker_b = lambda p: (lambda q: np.minimum(smax(np.hypot(q[..., 0], q[..., 2]) - .056, np.abs(q[..., 1] + .060) - .009, .003), np.hypot(np.hypot(q[..., 0], q[..., 1] - .085) - .024, q[..., 2]) - .0065))(kq(p))
    tail = lambda p: np.minimum.reduce([ell(tilt(p, (x * .55, .470, -.110), -2.45 - .05 * abs(i), 0), (x, .140, 0), (.044, .185, .014)) for i, x in ((-2, -.080), (-1, -.042), (0, 0), (1, .042), (2, .080))]); rump = lambda p: ell(p, (0, .455, -.140), (.085, .060, .060))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .42, 0)), ("head", 1, (0, .86, 0)), ("arm_l", 1, AL[0]), ("arm_r", 1, AR[0]), ("leg_l", 0, (.090, .42, 0)), ("leg_r", 0, (-.090, .42, 0)), ("tail_1", 1, (0, .47, -.10)), ("ear_l", 2, (0, 1.13, -.05)), ("ear_r", 2, (0, 1.13, -.05))]
    H = ((-.21, .62, -.21), (.21, 1.20, .22)); K = ((-.09, .76, .08), (.09, 1.18, .80)); A = ((-.46, .42, -.16), (.42, .90, .46)); G = ((-.26, -.005, -.17), (.26, .52, .20)); C = ((-.34, 1.08, -.40), (.34, 1.44, .14)); GB = ((-.14, .64, .13), (.14, .90, .39)); CB = ((-.23, .20, -.22), (.23, .52, .26)); S = ((-.44, .56, .18), (-.27, .78, .36))
    P = {"plume": (whole, (-.21, .36, -.21), (.21, 1.20, .21), .0085, rise(.80, .92)), "bib": (bib, *H, .0062, rise(.80, .92)), "sash": (sash, *H, .0055, "body"), "patch": (ring_eye, *H, .0055, "head"), "beak": (beak, *K, .0065, "head"), "beak_b": (zone(.30, .52), *K, .0058, "head"), "beak_c": (zone(.705, 9.), *K, .0055, "head"), "line": (line, *K, .0045, "head"),
         "wire": (wire, (-.02, .77, .09), (.02, .89, .76), .0040, "head"), "wound": (wound, (-.06, .76, .69), (.06, .88, .80), .0042, "head"), "gourd": (gourd, *GB, .0058, "head"), "pulp": (pulp, *GB, .0058, "head"), "lip": (lip, *GB, .0050, "head"), "carve": (carve, *GB, .0045, "head"), "loop": (loop, (-.03, .83, .22), (.03, .93, .32), .0040, "head"),
         "leaf": (crest(False), *C, .0060, "head"), "leaf_b": (crest(True), *C, .0055, "head"), "cloth": (slack, *G, .0078, lambda v: (lambda k, l: {"body": 1 - k, "leg_l": k * l, "leg_r": k * (1 - l)})(1 - ss(.30, .40, v[:, 1]), ss(-.02, .02, v[:, 0]))), "cord": (cord, *CB, .0050, "body"), "cord_b": (cord_b, *CB, .0048, "body"), "foot": (feet, *G, .0062, "leg_"), "claw": (claws, *G, .0048, "leg_"),
         "wing": (wing, *A, .0072, "arm_"), "hand": (hands, *A, .0055, "arm_"), "stick": (stick, (-.40, .67, .18), (-.03, 1.02, .71), .0048, "arm_r"), "coin": (coin, (.11, .75, .35), (.15, .85, .44), .0045, "arm_l"), "basket": (shaker, *S, .0042, "arm_r"), "basket_b": (shaker_b, *S, .0045, "arm_r"), "tail": (tail, (-.16, .05, -.46), (.16, .50, -.06), .0065, "tail_1"), "rump": (rump, (-.10, .38, -.22), (.10, .53, -.07), .0060, "body")}
    look = dict(eye=(.125, 1.045, .046, .054), iris=((60, 32, 20), (214, 128, 48)), ink=(22, 18, 34), brow=((22, 18, 34), 1.126, .014, .014), mouth=(1., "none"), depth=(.02, .30))
    make("berimbico", B, P, (head, (-.182, .182), (.965, 1.160), look, "head", .0085))

# ---- Tabuleira: a cavy who fries, with the whole stall on her head -------
def tabuleira():
    rng = np.random.default_rng(7)
    head = lambda p: smin(ell(p, (0, .850, .030), (.240, .195, .215)), smin(ell(p, (0, .795, .180), (.135, .095, .105)), ell(sx(p), (.120, .775, .110), (.110, .085, .110)), .04), .06)
    torso = lambda p: cap(p, (0, .48, -.01), (0, .66, -.01), .165, .140); ear = lambda p: ell(tilt(sx(p), (.235, .895, -.030), 0, -.9), (0, .02, 0), (.052, .062, .022)); inner = lambda p: ell(tilt(sx(p), (.238, .895, -.012), 0, -.9), (0, .02, 0), (.034, .042, .012))
    blaze = paint(head, lambda p: np.maximum(np.minimum(np.abs(p[..., 0]) - .040 - .35 * np.clip(.86 - p[..., 1], 0, .12), L((p - V(0, .785, .2)) * V(.8, 1, .6)) - .105), .05 - p[..., 2]), .006)
    nose = lambda p: smin(ell(p, (0, .832, .284), (.036, .022, .018)), cap(p, (0, .825, .290), (0, .800, .290), .007), .008); teeth = lambda p: block(sx(p), (.0135, .748, .274), (.0125, .026, .010), .006); whisk = lambda p: union(p, *[lambda q, i=i: cap(sx(q), (.105, .795 + .012 * i, .245), (.270, .800 + .045 * i, .215), .0045, .0018) for i in (-1, 0, 1)])
    # the head cloth, wound and knotted
    def wrap(p):
        x, y, z = p[..., 0], p[..., 1], p[..., 2]; fold = np.abs(np.sin((y + .42 * np.abs(x)) * 46)); d = ell(p, (0, .985, -.025), (.240, .150, .222)) - .013 * fold; return smax(d, .935 - .16 * np.clip(-z, 0, .2) + .22 * np.abs(x) * (z > 0) - y - .035 * (z > 0), .012)
    def knot(p):
        d = ell(p, (0, 1.045, .200), (.040, .036, .034))
        for m in (-1, 1): d = np.minimum(d, leaf(p, (m * .02, 1.045, .195), .30, -m * 1.05, .170, .055, .03, .013)); d = np.minimum(d, leaf(p, (m * .015, 1.040, .195), .55, -m * .20, .115, .036, .02, .012))
        return d
    # a round tray: fritters, a pot of boiling palm oil, peppers
    TY = 1.165; pad = lambda p: ring(p, 1.128, .105, .030, (0, -.02)) - .004 * np.sin(np.arctan2(p[..., 0], p[..., 2] + .02) * 18); tray = lambda p: np.minimum(cyl(p, TY - .014, TY + .010, .405, .006), smax(np.abs(rr(p) - .405 - .25 * (p[..., 1] - TY)) - .012, np.abs(p[..., 1] - TY - .022) - .038, .006)); plank = lambda p: np.maximum(np.abs(rr(p) - .4185 - .25 * (p[..., 1] - TY)) - .004, np.minimum(np.abs(p[..., 1] - TY - .040), np.abs(p[..., 1] - TY - .002)) - .0055)
    cloth = lambda p: (lambda r, a: smax(np.abs(p[..., 1] - TY - .058 + .9 * np.clip(r - .405, 0, 1) - .004 * np.sin(a * 22)) - .0085, np.maximum(r - .445 - .014 * np.abs(np.cos(a * 11)), .360 - r), .004))(rr(p), np.arctan2(p[..., 0], p[..., 2]))
    FR = [((.290 * np.sin(a), TY + .072, .290 * np.cos(a)), a) for a in np.arange(9) * 2 * np.pi / 9 + .15] + [((.195 * np.sin(a), TY + .150, .195 * np.cos(a)), a + .3) for a in (2.4, 3.1, 3.8, 4.5)]; HC = (-.405, 1.035, .335); FR2 = FR + [(HC, -.5)]
    out = lambda a: V(np.sin(a) * .75, .66, np.cos(a) * .75)
    def fritter(p):
        d = FAR(p)
        for c, a in FR2: q = p - V(*c); o = out(a); u = q @ V(-o[0], .75 / .66 * 0 + o[1] * 1.0, -o[2]); d = np.minimum(d, smax(L(q * V(1, 1.1, 1)) - .076, .020 - np.maximum(np.abs(q @ V(np.cos(a), 0, -np.sin(a)) * 0 + q @ np.cross(o, V(np.cos(a), 0, -np.sin(a)))), .052 - q @ o), .008))
        return d + .0035 * np.sin(p[..., 0] * 95) * np.sin(p[..., 1] * 90) * np.sin(p[..., 2] * 92)
    fill = []
    for c, a in FR2:
        o = out(a); t = V(np.cos(a), 0, -np.sin(a))
        for i, k in enumerate((-.040, -.013, .014, .041)): fill.append((V(*c) + o * .060 + t * k + rng.uniform(-.004, .004, 3), i % 2, t, o))
    shrimp = lambda p: np.minimum.reduce([ell(p, tuple(c), (.019, .017, .019)) for c, k, *_ in fill if not k]); green = lambda p: np.minimum.reduce([block(tilt(p, tuple(c), i * .7, i * 1.1), (0, 0, 0), (.013, .013, .013), .003) for i, (c, k, *_) in enumerate(fill) if k])
    pot = lambda p: smax(np.abs(ell(p, (0, TY + .115, 0), (.142, .112, .142)) + .010) - .010, np.maximum(p[..., 1] - TY - .160, TY + .008 - p[..., 1]), .005); potrim = lambda p: np.minimum(ring(p, TY + .162, .133, .013), np.minimum(*[np.hypot(np.hypot(p[..., 0] - m * .155, p[..., 1] - TY - .135) - .025, p[..., 2]) - .009 for m in (-1, 1)])); oil = lambda p: smin(np.maximum(rr(p) - .122, np.abs(p[..., 1] - TY - .158) - .014), np.minimum.reduce([L(p - V(*c)) - r for c, r in (((.05, TY + .180, .05), .034), ((-.055, TY + .176, .03), .028), ((.01, TY + .180, -.06), .030), ((-.02, TY + .172, .085), .022), ((.045, TY + .245, .02), .015), ((-.04, TY + .225, .04), .011))] + [rope(p, [(x, TY + .160, z), (x * 1.13, TY + .150, z * 1.13), (x * 1.17, TY + l, z * 1.17)], [.020, .017, .021], .006, 4) for x, z, l in ((.030, .128, .085), (-.045, .122, .115), (.100, .085, .105))]), .008)
    chili = lambda p: np.minimum.reduce([rope(p, [(x, TY + .165, z), (x * 1.12, TY + .225, z * 1.08), (x * 1.32, TY + .270, z * 1.20)], [.022, .017, .004], .004, 4) for x, z in ((.165, .115), (-.150, .125), (.185, -.02))])
    # blouse, necklaces, a striped shawl over one shoulder, and three tiers of skirt
    blouse = lambda p: smax(torso(p) - .014 - .005 * np.sin(np.arctan2(p[..., 0], p[..., 2]) * 14), p[..., 1] - .70, .01)
    ruff = lambda p: (lambda r, a: smax(np.abs(p[..., 1] - .672 + .62 * (r - .15) - .014 * np.sin(a * 13) * ss(.13, .25, r)) * .8 - .009, np.maximum(r - .262 - .010 * np.abs(np.sin(a * 13)), .10 - r), .005))(rr(p, (0, -.01)), np.arctan2(p[..., 0], p[..., 2] + .01)); ruff_b = lambda p: np.maximum(ruff(p) - .0035, np.abs(rr(p, (0, -.01)) - .240) - .007)
    TI = [(.545, .390, .150, .285), (.415, .220, .255, .375), (.250, .045, .345, .455)]
    def tier(i, grow=0.):
        y1, y0, r1, r0 = TI[i]
        def f(p): y = p[..., 1]; k = np.clip((y1 - y) / (y1 - y0), 0, 1); a = np.arctan2(p[..., 0], p[..., 2]); r = rr(p); return smax((r - r1 - (r0 - r1) * k ** .75 - .016 * k * np.sin(a * (13 + 4 * i) + i) - grow) * .72, np.maximum(y - y1, y0 - y - .010 * np.abs(np.sin(a * (13 + 4 * i) + i))), .008)
        return f
    skirt = lambda p: np.minimum.reduce([tier(i)(p) for i in range(3)]); lace = lambda p: np.minimum.reduce([np.maximum(tier(i, .006)(p), np.minimum(np.abs(p[..., 1] - TI[i][1] - .010) - .013, np.maximum(np.abs(p[..., 1] - TI[i][1] - .046) - .013, np.cos(np.arctan2(p[..., 0], p[..., 2]) * (26 + 8 * i)) * .02))) for i in range(3)])
    shw = lambda p: .78 * p[..., 0] - .62 * (p[..., 1] - .60) + .02; tor2 = lambda p: np.minimum(torso(p) - .034, tier(0, .020)(p)); shawl = lambda p: smax(smax(np.abs(tor2(p)) - .010, np.abs(shw(p) - .060) - .072, .006), np.maximum(.43 - p[..., 1], p[..., 1] - .74), .006); shawl_b = lambda p: np.maximum(np.maximum(np.abs(tor2(p)) - .0125, np.minimum(np.abs(shw(p) - .100), np.abs(shw(p) - .030)) - .010), np.maximum(.432 - p[..., 1], p[..., 1] - .738))
    neck = lambda n, r, y, drop, o=0.: [(r * np.sin(a), y - drop * ((np.cos(a) + 1) / 2) ** 1.5, -.01 + (r + .055 * ((np.cos(a) + 1) / 2) ** 2) * np.cos(a)) for a in (np.arange(n) + o) * 2 * np.pi / n]; N1, N2 = neck(24, .152, .705, .030), neck(28, .165, .690, .095)
    AL, AR = [(.150, .640, .0), (.345, .760, .040), (.372, 1.015, .060)], [(-.150, .640, .0), (-.320, .560, .110), (-.355, .650, .270)]; arm = lambda p: np.minimum(chain(p, AL, [.052, .048, .042], .02), chain(p, AR, [.052, .048, .042], .02)); paws = lambda p: np.minimum(hand(p, (.378, 1.050, .062), (.15, 1, .1), .042, .045), hand(p, (-.360, .672, .300), (.6, .2, .5), .042, .045)); puff = lambda p: np.minimum(ell(p, (.215, .660, .005), (.095, .082, .090)), ell(p, (-.215, .625, .035), (.095, .082, .090))) - .005 * np.sin(p[..., 0] * 70 + p[..., 2] * 50)
    HO = tilt; HA, HB = V(-.345, .530, .315), V(-.408, .968, .334); handle = lambda p: cap(p, HA, HB, .0115, .0100); dq = lambda p: tilt(p, (-.405, .965, .335), .25, .10)
    def skimmer(p): q = dq(p); r = np.hypot(q[..., 0], q[..., 2]); h_ = np.hypot(((q[..., 0] / .036) % 1 - .5) * .036, ((q[..., 2] / .036) % 1 - .5) * .036) - .0085; return np.minimum(smax(np.maximum(np.abs(q[..., 1] - 2.2 * r * r) - .0075, r - .100), -h_ - 9 * (r > .085), .002), np.hypot(r - .100, q[..., 1] - .022) - .0085)
    feet = lambda p: ell(sx(p), (.110, .035, .400), (.062, .036, .085))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .30, 0)), ("head", 1, (0, .72, 0)), ("arm_l", 1, AL[0]), ("arm_r", 1, AR[0]), ("leg_l", 0, (.110, .10, .30)), ("leg_r", 0, (-.110, .10, .30)), ("tray", 2, (0, 1.12, -.02)), ("skirt", 1, (0, .50, 0))]
    H = ((-.31, .66, -.22), (.31, 1.08, .32)); T = ((-.47, 1.09, -.47), (.47, 1.46, .47)); F = ((-.50, .94, -.40), (.40, 1.42, .43)); SK = ((-.50, .02, -.50), (.50, .56, .50)); K = ((-.29, .40, -.29), (.29, .76, .30)); A = ((-.46, .48, -.08), (.46, 1.16, .39)); Z = ((-.53, .50, .22), (-.29, 1.02, .46)); hold = lambda v: (lambda k: {"arm_r": k, "tray": 1 - k})((v[:, 0] < -.325) * (v[:, 1] < 1.12) * (v[:, 2] > .25) * 1.)
    P = {"fur": (head, (-.26, .64, -.20), (.26, 1.06, .30), .0085, "head"), "arm": (arm, *A, .0070, "arm_"), "blaze": (blaze, *H, .0062, "head"), "ear": (ear, *H, .0060, "head"), "inner": (inner, *H, .0055, "head"), "nose": (nose, (-.05, .78, .24), (.05, .87, .32), .0040, "head"), "tooth": (teeth, (-.04, .71, .25), (.04, .79, .30), .0036, "head"), "whisker": (whisk, (-.29, .73, .19), (.29, .87, .27), .0036, "head"),
         "wrap": (wrap, (-.28, .86, -.28), (.28, 1.17, .24), .0072, "head"), "wrap_b": (knot, (-.22, 1.0, .12), (.22, 1.19, .30), .0055, "head"), "wrap_c": (pad, (-.16, 1.08, -.18), (.16, 1.18, .14), .0060, "head"), "tray": (tray, *T, .0080, "tray"), "plank": (plank, *T, .0062, "tray"), "napkin": (cloth, (-.48, 1.16, -.48), (.48, 1.25, .48), .0065, "tray"), "fritter": (fritter, *F, .0072, hold), "shrimp": (shrimp, *F, .0062, hold), "green": (green, *F, .0055, hold),
         "pot": (pot, (-.16, 1.16, -.16), (.16, 1.35, .16), .0062, "tray"), "potrim": (potrim, (-.20, 1.25, -.16), (.20, 1.36, .16), .0052, "tray"), "oil": (oil, (-.16, 1.21, -.16), (.16, 1.44, .18), .0056, "tray"), "chili": (chili, (-.24, 1.30, -.06), (.27, 1.47, .19), .0050, "tray"),
         "blouse": (blouse, *K, .0072, "body"), "ruff": (ruff, (-.29, .56, -.30), (.29, .74, .28), .0065, "body"), "ruff_b": (ruff_b, (-.29, .56, -.30), (.29, .74, .28), .0055, "body"), "skirt": (skirt, *SK, .0085, "skirt"), "lace": (lace, *SK, .0068, "skirt"), "shawl": (shawl, *K, .0065, "body"), "shawl_b": (shawl_b, *K, .0052, "body"), "bead": (lambda p: beads(p, N1, .0165), (-.20, .62, -.20), (.20, .74, .26), .0050, "body"), "bead_b": (lambda p: beads(p, N2, .0150), (-.20, .55, -.20), (.20, .74, .27), .0050, "body"),
         "puff": (puff, (-.33, .52, -.11), (.33, .76, .15), .0070, "arm_"), "paw": (paws, *A, .0058, "arm_"), "handle": (handle, *Z, .0050, "arm_r"), "skimmer": (skimmer, *Z, .0045, "arm_r"), "foot": (feet, (-.19, -.005, .30), (.19, .08, .50), .0060, "leg_")}
    look = dict(eye=(.122, .868, .048, .058), iris=((70, 30, 22), (206, 110, 52)), ink=(52, 26, 26), lash=2, cheek=(.180, .800, (255, 138, 112)), mouth=(.772, "none"), grin=.020, depth=(.02, .34))
    make("tabuleira", B, P, (head, (-.215, .215), (.750, .945), look, "head", .0080), .28)

# ---- Varalti: a coati that hangs the washing on its own tail ------------
def varalti():
    skull = lambda p: smin(ell(p, (0, .880, .000), (.180, .160, .170)), ell(sx(p), (.085, .835, .065), (.095, .080, .090)), .04); snout = lambda p: rope(p, [(0, .845, .10), (0, .830, .24), (0, .845, .355), (0, .880, .430)], [.100, .066, .046, .034], .03, 5); head = lambda p: smin(skull(p), snout(p), .05)
    torso = lambda p: smin(ell(p, (0, .440, -.01), (.165, .195, .145)), cap(p, (0, .55, -.01), (0, .78, -.01), .125, .100), .06); whole = lambda p: smin(torso(p), head(p), .05)
    ear = lambda p: smax(ell(sx(p), (.148, 1.012, -.025), (.056, .060, .026)), -9., .001); inner = lambda p: ell(sx(p), (.148, 1.010, .000), (.036, .040, .012)); nose = lambda p: smin(ell(p, (0, .896, .452), (.034, .026, .024)), ell(p, (0, .880, .458), (.022, .018, .018)), .01)
    dark = paint(head, lambda p: np.minimum(np.hypot((np.abs(p[..., 0]) - .085 - .10 * (p[..., 1] - .90)) * 1.05, (p[..., 1] - .905)) - .070 + 9 * (p[..., 2] < .03), np.maximum(.235 - p[..., 2], .846 + .25 * np.clip(p[..., 2] - .33, 0, 1) - p[..., 1])), .0060); pale = paint(head, lambda p: np.minimum(np.maximum(p[..., 1] - .828 - .22 * np.clip(p[..., 2] - .28, 0, 1), .04 - p[..., 2]), np.maximum(np.hypot((np.abs(p[..., 0]) - .070), (p[..., 1] - 1.000) * 1.8) - .032, .0 - p[..., 2])), .0068); belly = paint(torso, lambda p: np.maximum(np.hypot(p[..., 0] / .110, (p[..., 1] - .50) / .21) - 1, -p[..., 2] * 9) * .1, .0060)
    smile = paint(snout, lambda p: np.abs(p[..., 1] - .812 - .20 * np.clip(p[..., 2] - .25, 0, 1) - 1.6 * np.clip(.24 - p[..., 2], 0, 1) ** 1.5) - .0045 + 9 * ((p[..., 2] < .15) | (p[..., 2] > .42)), .0085)
    legs = lambda p: smin(cap(sx(p), (.100, .33, .0), (.120, .10, .015), .086, .056), ell(sx(p), (.125, .042, .070), (.066, .042, .110)), .03); claws = lambda p: np.minimum.reduce([cap(sx(p), (.125 + x, .034, .160), (.125 + x * 1.1, .012, .205), .014, .003) for x in (-.036, 0, .036)])
    # the tail: the tallest post in the yard
    TP = [(0, .36, -.12), (.10, .235, -.30), (.32, .330, -.40), (.500, .640, -.390), (.560, 1.000, -.330), (.560, 1.340, -.260), (.520, 1.600, -.200)]; TR = [.070, .082, .092, .094, .086, .070, .040]; TS = np.array(smooth(TP, 6)); TA = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(TS, axis=0), axis=1))])
    tail = lambda p: rope(p, TP, TR, .02, 6) - .006 * np.sin(p[..., 0] * 60 + p[..., 1] * 20) * np.sin(p[..., 1] * 70)
    def along(p):
        best, s = FAR(p), FAR(p)
        for i in range(len(TS) - 1): a, b = V(*TS[i]), V(*TS[i + 1]); t = np.clip(((p - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); d = L(p - a - t[..., None] * (b - a)); m = d < best; best = np.where(m, d, best); s = np.where(m, TA[i] + t * (TA[i + 1] - TA[i]), s)
        return s
    LEN = TA[-1]; rings = paint(tail, lambda p: (lambda s: np.maximum(np.abs(((s / .172) % 1) - .5) * .172 - .046, .16 - s))(along(p)), .0068)
    # a bamboo pole, the line between them, and a week of washing
    PA, PB = V(-.480, .0, .180), V(-.560, 1.660, -.170); pu = (PB - PA) / np.linalg.norm(PB - PA); pole = lambda p: cap(p, PA, PB, .021, .017); knots = lambda p: bands(p, [tuple(PA + pu * l) for l in (.06, .34, .62, .90, 1.18, 1.46)], [.016] * 6, .0115); fork = lambda p: np.minimum(cap(p, PB - pu * .03, PB + V(-.035, .075, .0), .015, .010), cap(p, PB - pu * .03, PB + V(.045, .070, .0), .015, .010))
    X0, X1 = -.545, .535; sag = lambda x: 1.615 - .105 * (1 - ((x + .005) / .54) ** 2); lz = lambda x: -.205 + .03 * x / .54; line = lambda p: rope(p, [(x, sag(x), lz(x)) for x in np.linspace(X0, X1, 9)], [.0075] * 9, .001, 2)
    turns = lambda p: np.minimum(bands(p, [tuple(PB - pu * k) for k in (.035, .050, .065)], [.018] * 3, .0075), bands(p, [(.530, 1.545, -.214), (.532, 1.530, -.218)], [.056, .058], .0085))
    def garment(f, x, w):                          # a flat shape that hangs from the line and waves a little; f(u, v): v counts down from the line
        def g(p): u = p[..., 0] - x; v = sag(x) - p[..., 1] + .02; z = p[..., 2] - lz(x) - .022 * np.sin(u * 26 + x * 9) * np.clip(v * 4, 0, 1) - .05 * v * np.sin(x * 7); return smax(f(u, v), np.abs(z) * .85 - w, .005)
        return g
    box2 = lambda u, v, cu, cv, hu, hv, r=.01: (lambda a, b: np.minimum(np.maximum(a, b), 0) + np.hypot(np.maximum(a, 0), np.maximum(b, 0)) - r)(np.abs(u - cu) - hu + r, np.abs(v - cv) - hv + r)
    def shirt2(u, v): x = np.abs(u); a, b = turn(x - .085, v - .045, -.75); d = np.minimum(box2(u, v, 0, .155, .092, .150, .012), box2(a, b, .055, .020, .075, .046, .01)); return np.maximum(d, -(np.hypot(u, v + .008) - .045))
    sock2 = lambda u, v: np.minimum(box2(u, v, 0, .085, .031, .085, .012), box2(*turn(u - .012, v - .172, .35), .022, 0, .058, .032, .03)); short2 = lambda u, v: np.maximum(box2(u, v, 0, .085, .098 + .10 * np.clip(v, 0, .2) * 1., .085, .008), -(np.maximum(np.abs(u) - .010 - .12 * np.clip(v - .09, 0, 1), .090 - v))); towel2 = lambda u, v: box2(u, v, 0, .140, .078, .150, .006)
    XS = dict(shirt=-.330, sock=-.150, sock_b=-.070, towel=.095, shorts=.310); T_ = .0075
    SH, SO, SP, TO, SR = garment(shirt2, XS["shirt"], T_), garment(sock2, XS["sock"], T_), garment(sock2, XS["sock_b"], T_), garment(towel2, XS["towel"], T_), garment(short2, XS["shorts"], T_)
    deco = lambda g, x, r: (lambda p: np.maximum(g(p) - .0030, r(p[..., 0] - x, sag(x) - p[..., 1] + .02)))
    def bloom2(u, v): d = FAR(u[..., None]); return np.minimum.reduce([(lambda r, a: r - .021 - .009 * np.cos(a * 5))(np.hypot(u - a, v - b), np.arctan2(v - b, u - a)) for a, b in ((-.045, .11), (.045, .16), (-.040, .225), (.050, .265), (.130, .075), (-.128, .085), (.040, .075))])
    flowers = deco(SH, XS["shirt"], bloom2); hoops = lambda p: np.minimum(deco(SO, XS["sock"], lambda u, v: np.abs(((v / .052) % 1) - .5) * .052 - .012)(p), deco(SP, XS["sock_b"], lambda u, v: np.abs(((v / .052) % 1) - .5) * .052 - .012)(p)); check = deco(TO, XS["towel"], lambda u, v: np.minimum(np.abs(((v / .060) % 1) - .5) * .060 - .009, np.abs(((u / .052 + .5) % 1) - .5) * .052 - .008)); side = deco(SR, XS["shorts"], lambda u, v: np.minimum(np.abs(np.abs(u) - .083 - .10 * v) - .009, v - .026))
    pegs_at = [-.405, -.255, -.150, -.070, .035, .155, .235, .385]; peg = lambda p: np.minimum.reduce([block(p, (x, sag(x) - .004, lz(x) + m * .013), (.0095, .038, .0085), .004) for x in pegs_at for m in (-1, 1)]); drops = lambda p: np.minimum.reduce([smin(L(p - V(x, y, lz(x) + .02)) - .0155, cap(p, (x, y, lz(x) + .02), (x, y + .036, lz(x) + .02), .010, .002), .006) for x, y in ((-.345, 1.14), (-.27, 1.06), (-.12, 1.22), (.115, 1.16), (.06, 1.09), (.33, 1.26))])
    # apron with a pocket full of pegs, a head scarf, and suds
    apron = lambda p: smax(smax(np.abs(torso(p) - .016) - .008, np.maximum(np.abs(p[..., 0]) - .125 - .10 * np.clip(.50 - p[..., 1], 0, .3), np.maximum(.245 - p[..., 1], p[..., 1] - .655)), .006), .0 - p[..., 2], .006); hem = lambda p: np.maximum(apron(p) - .004, np.minimum(np.abs(p[..., 1] - .262) - .011, np.abs(p[..., 1] - .640) - .010)); strap = lambda p: np.minimum(np.maximum(np.abs(torso(p) - .014) - .009, np.maximum(np.abs(p[..., 1] - .505) - .014, p[..., 2] - .02)), smax(np.abs(whole(p) - .012) - .009, np.maximum(np.abs(np.abs(p[..., 0]) - .085 + .12 * (p[..., 1] - .64)) - .014, np.maximum(.63 - p[..., 1], p[..., 1] - .745)), .004))
    pocket = lambda p: smax(np.abs(torso(p) - .034) - .013, np.maximum(np.maximum(np.abs(p[..., 0]) - .078, np.abs(p[..., 1] - .385) - .050), -p[..., 2]), .008); peg_b = lambda p: np.minimum.reduce([block(tilt(p, (x, .455, .165), .1, a), (0, 0, m * .010), (.0095, .036, .0075), .003) for x, a in ((-.045, .25), (-.010, -.1), (.040, -.3)) for m in (-1, 1)]); 
    scarf = lambda p: smax(smax(np.abs(np.minimum(skull(p), ear(p) + 9) - .012) - .010, 1.005 - 1.05 * np.clip(-p[..., 2] + .02, 0, .4) - .10 * np.abs(p[..., 0]) - p[..., 1], .006), p[..., 2] - .085, .006); tie = lambda p: np.minimum.reduce([ell(p, (0, .815, -.158), (.030, .026, .026)), leaf(p, (0, .815, -.160), -2.75, .5, .15, .040, .02, .009), leaf(p, (0, .815, -.160), -2.9, -.5, .13, .036, .02, .009)])
    AL, AR = [(.125, .690, -.01), (.270, .570, .060), (.255, .590, .230)], [(-.125, .690, -.01), (-.330, .620, .050), (-.482, .720, .085)]; arm = lambda p: np.minimum(chain(p, AL, [.056, .052, .044], .02), chain(p, AR, [.056, .052, .044], .02)); paws = lambda p: np.minimum(hand(p, (.250, .598, .265), (-.5, .1, .8), .043, .045), smin(ell(p, (-.505, .735, .060), (.044, .050, .048)), np.minimum.reduce([ring(tilt(p, (-.515, .710 + .030 * i, .030), -.2, .05), 0, .030, .0135) for i in range(3)]), .01))
    soap = lambda p: block(tilt(p, (.215, .620, .325), .2, -.3), (0, 0, 0), (.062, .030, .040), .016); foam = lambda p: np.minimum.reduce([L(p - V(*c)) - r for c, r in (((.20, .655, .335), .030), ((.245, .650, .315), .024), ((.170, .640, .350), .022), ((.225, .665, .300), .020), ((.265, .620, .345), .021), ((.215, .690, .330), .017), ((.180, .670, .310), .018))]); bubble = lambda p: np.minimum.reduce([L(p - V(*c)) - r for c, r in (((.34, .78, .30), .036), ((.24, .84, .36), .022), ((.40, .90, .24), .026), ((-.30, 1.16, .06), .030), ((-.36, .98, .20), .020))])
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .34, 0)), ("head", 1, (0, .75, 0)), ("arm_l", 1, AL[0]), ("arm_r", 1, AR[0]), ("leg_l", 0, (.100, .33, 0)), ("leg_r", 0, (-.100, .33, 0)), ("tail_1", 1, (0, .34, -.14)), ("wash", 1, (0, 1.56, -.20)), ("wash_a", 8, (XS["shirt"], sag(-.33), lz(-.33))), ("wash_b", 8, (-.11, sag(-.11), lz(-.11))), ("wash_c", 8, (XS["towel"], sag(.095), lz(.095))), ("wash_d", 8, (XS["shorts"], sag(.31), lz(.31))), ("bubble", 1, (.30, .80, .30))]
    def swing(v): x = v[:, 0]; return {"wash_a": (x < -.19) * 1., "wash_b": ((x >= -.19) & (x < -.01)) * 1., "wash_c": ((x >= -.01) & (x < .195)) * 1., "wash_d": (x >= .195) * 1.}
    bent = lambda v: (lambda k: {"tail_1": 1 - k, "wash": k})(ss(.75, 1.35, v[:, 1])); up = rise(.70, .82); H = ((-.22, .68, -.20), (.22, 1.10, .50)); W = ((-.55, .98, -.32), (.52, 1.66, -.10)); TT = ((-.10, .12, -.52), (.67, 1.66, -.03)); A = ((-.60, .48, -.09), (.35, .82, .35)); K = ((-.20, .22, -.19), (.20, .77, .22)); G = ((-.21, -.005, -.10), (.21, .43, .23))
    P = {"fur": (whole, (-.21, .23, -.20), (.21, 1.06, .49), .0085, up), "arm": (arm, *A, .0070, "arm_"), "leg": (legs, *G, .0075, "leg_"), "tail": (tail, *TT, .0095, bent), "ring": (rings, *TT, .0080, bent), "ear": (ear, (-.22, .94, -.06), (.22, 1.09, .02), .0055, "head"), "inner": (inner, (-.20, .95, -.02), (.20, 1.06, .02), .0050, "head"), "nose": (nose, (-.05, .85, .41), (.05, .94, .49), .0040, "head"), "dark": (dark, *H, .0060, "head"), "pale": (pale, *H, .0060, "head"), "belly": (belly, *K, .0065, "body"), "smile": (smile, (-.09, .77, .14), (.09, .90, .44), .0040, "head"), "claw": (claws, *G, .0046, "leg_"), "paw": (paws, *A, .0056, "arm_"),
         "pole": (pole, (-.61, -.03, -.22), (-.44, 1.70, .22), .0062, "wash"), "knot": (lambda p: np.minimum(knots(p), fork(p)), (-.63, .0, -.22), (-.44, 1.77, .22), .0052, "wash"), "line": (line, (-.57, 1.47, -.25), (.56, 1.64, -.17), .0045, "wash"), "turns": (turns, (-.60, 1.48, -.30), (.62, 1.68, -.12), .0050, "wash"),
         "shirt": (SH, *W, .0062, swing), "flower": (flowers, *W, .0055, swing), "sock": (lambda p: np.minimum(SO(p), SP(p)), *W, .0060, swing), "hoop": (hoops, *W, .0052, swing), "towel": (TO, *W, .0062, swing), "check": (check, *W, .0052, swing), "shorts": (SR, *W, .0062, swing), "side": (side, *W, .0052, swing), "peg": (peg, *W, .0044, swing), "drop": (drops, *W, .0046, swing),
         "apron": (apron, *K, .0065, "body"), "hem": (hem, *K, .0052, "body"), "strap": (strap, *K, .0055, "body"), "pocket": (pocket, *K, .0060, "body"), "peg_b": (peg_b, (-.08, .40, .13), (.08, .51, .20), .0042, "body"), "scarf": (scarf, (-.22, .76, -.21), (.22, 1.08, .10), .0062, "head"), "scarf_b": (tie, (-.10, .62, -.32), (.10, .84, -.15), .0055, "head"), "soap": (soap, (.13, .56, .26), (.30, .68, .39), .0050, "arm_l"), "foam": (foam, (.13, .58, .26), (.30, .72, .39), .0050, "arm_l"), "bubble": (bubble, (-.40, .74, .02), (.44, 1.20, .40), .0060, "bubble")}
    look = dict(eye=(.092, .916, .045, .053), iris=((90, 44, 20), (238, 160, 60)), ink=(38, 24, 30), brow=((250, 236, 210), .985, -.004, .001), mouth=(1., "none"), depth=(.02, .30))
    make("varalti", B, P, (head, (-.165, .165), (.850, .990), look, "head", .0105))

# ---- Azuleju: a tegu that lays tiles over its own hide ------------------
def inst(m, places):
    """Copies of one finished mesh. places: (centre, matrix whose columns are the copy's own x, y and z)."""
    vs, ns, ts, n = [], [], [], 0
    for c, R in places: vs.append(m[0] @ R.T + V(*c)); ns.append(m[1] @ R.T); ts.append(m[2] + n); n += len(m[0])
    return np.concatenate(vs).astype(np.float32), np.concatenate(ns).astype(np.float32), np.concatenate(ts)
def frame(z, up=(0, 1, 0)):
    """A matrix that looks along z."""
    z = V(*z) / np.linalg.norm(V(*z)); x = np.cross(V(*up), z); x /= np.linalg.norm(x); return np.stack([x, np.cross(z, x), z], 1).astype(np.float32)
def solid(f, lo, hi, h, keep=.45): return thin(f, mesh(f, lo, hi, h), keep)

def tile_sheet(path):
    """The painted tiles, 4 by 4: a picture of a ship over the first eight, eight patterns on the others."""
    n, k = 256, 3; W = n * 4 * k; im = Image.new("RGB", (W, W), (253, 250, 242)); d = ImageDraw.Draw(im); D, M_, P_, Y = (26, 62, 150), (44, 104, 206), (150, 196, 240), (255, 192, 52); u = n * k
    def disc_(x, y, r, c): d.ellipse([x - r, y - r, x + r, y + r], fill=c)
    # the ship: sky, sun, sails, hull and waves on a panel four tiles wide and two high
    disc_(.62 * u, .52 * u, .30 * u, Y); disc_(.62 * u, .52 * u, .21 * u, (255, 222, 120))
    for a in np.arange(12) * np.pi / 6: d.line([.62 * u + .35 * u * np.cos(a), .52 * u + .35 * u * np.sin(a), .62 * u + .45 * u * np.cos(a), .52 * u + .45 * u * np.sin(a)], fill=Y, width=int(.045 * u))
    for x, y, r in ((3.25, .42, .13), (3.42, .36, .17), (3.60, .43, .13), (1.20, .24, .09), (1.32, .20, .12), (1.46, .25, .09)): disc_(x * u, y * u, r * u, P_)
    d.line([2.05 * u, .16 * u, 2.05 * u, 1.45 * u], fill=D, width=int(.05 * u)); d.line([2.75 * u, .42 * u, 2.75 * u, 1.45 * u], fill=D, width=int(.045 * u)); d.line([1.35 * u, 1.36 * u, .92 * u, 1.10 * u], fill=D, width=int(.04 * u))
    for pts, c in (([(2.12, .20), (2.60, .95), (2.12, 1.10)], M_), ([(1.98, .26), (1.34, 1.02), (1.98, 1.12)], P_), ([(2.82, .48), (3.24, 1.02), (2.82, 1.12)], M_), ([(2.70, .58), (2.36, 1.06), (2.70, 1.14)], P_)): d.polygon([(x * u, y * u) for x, y in pts], fill=c); d.line([(x * u, y * u) for x, y in pts + pts[:1]], fill=D, width=int(.03 * u), joint="curve")
    d.polygon([(x * u, y * u) for x, y in ((1.12, 1.22), (3.38, 1.22), (3.02, 1.66), (1.42, 1.66))], fill=D); d.line([1.26 * u, 1.34 * u, 3.24 * u, 1.34 * u], fill=Y, width=int(.05 * u))
    for x in (1.7, 2.1, 2.5, 2.9): disc_(x * u, 1.48 * u, .05 * u, (253, 250, 242))
    for y, c in ((1.62, M_), (1.80, P_), (1.94, M_)):
        for i in range(-1, 14): x = (i * .32 + (y * 3 % .3)) * u; d.arc([x, (y - .12) * u, x + .34 * u, (y + .16) * u], 200, 340, fill=c, width=int(.06 * u))
    d.rectangle([.03 * u, .03 * u, 3.97 * u, 1.97 * u], outline=D, width=int(.05 * u)); d.rectangle([.10 * u, .10 * u, 3.90 * u, 1.90 * u], outline=Y, width=int(.025 * u))
    for q in range(8):                             # patterns
        x0, y0 = (q % 4) * u, (2 + q // 4) * u; t = Image.new("RGB", (u, u), (253, 250, 242)); g = ImageDraw.Draw(t); c = u / 2
        O_ = lambda x, y, r, f, w=0: g.ellipse([(x - r) * u, (y - r) * u, (x + r) * u, (y + r) * u], **({"outline": f, "width": int(w * u)} if w else {"fill": f}))
        petal = lambda a, l, w, f: g.polygon([(c + u * (r * np.cos(a) - h * np.sin(a)), c + u * (r * np.sin(a) + h * np.cos(a))) for r, h in [(l * m, w * np.sin(np.pi * m) ** .8) for m in np.linspace(0, 1, 16)] + [(l * m, -w * np.sin(np.pi * m) ** .8) for m in np.linspace(1, 0, 16)]], fill=f)
        cor = [(0, 0), (0, 1), (1, 0), (1, 1)]
        if q in (0, 4):
            for x, y in cor: O_(x, y, .36, M_); O_(x, y, .24, (253, 250, 242)); O_(x, y, .13, Y)
            for a in np.arange(4) * np.pi / 2 + (q == 4) * np.pi / 4: petal(a, .44, .10, D)
            O_(.5, .5, .10, Y)
        elif q == 1:
            for a in np.arange(8) * np.pi / 4: petal(a, .46 if round(a / (np.pi / 4)) % 2 else .38, .085, D if round(a / (np.pi / 4)) % 2 else M_)
            O_(.5, .5, .11, Y); [O_(x, y, .16, P_) for x, y in cor]
        elif q == 2:
            g.polygon([(c, .04 * u), (.96 * u, c), (c, .96 * u), (.04 * u, c)], fill=M_); g.polygon([(c, .20 * u), (.80 * u, c), (c, .80 * u), (.20 * u, c)], fill=(253, 250, 242)); [petal(a, .26, .09, D) for a in np.arange(4) * np.pi / 2]; O_(.5, .5, .06, Y); [O_(x, y, .17, D) for x, y in cor]
        elif q == 3:
            g.rectangle([0, 0, u, u], fill=M_); [petal(a, .47, .12, (253, 250, 242)) for a in np.arange(4) * np.pi / 2 + np.pi / 4]; [petal(a, .36, .05, P_) for a in np.arange(4) * np.pi / 2]; O_(.5, .5, .13, Y); O_(.5, .5, .06, D)
        elif q == 5:
            [O_(x, y, .48, D, .07) for x, y in cor]; [O_(x, y, .30, M_, .05) for x, y in cor]; O_(.5, .5, .13, M_); O_(.5, .5, .06, Y)
        elif q == 6:
            g.rectangle([0, 0, u, u], fill=Y); [petal(a, .48, .13, (253, 250, 242)) for a in np.arange(4) * np.pi / 2 + np.pi / 4]; [petal(a, .40, .07, D) for a in np.arange(4) * np.pi / 2]; O_(.5, .5, .12, M_)
        else:
            g.rectangle([0, 0, u, u], fill=(253, 250, 242)); g.arc([-.1 * u, .1 * u, .6 * u, .8 * u], 270, 90, fill=D, width=int(.07 * u)); g.arc([.4 * u, .2 * u, 1.1 * u, .9 * u], 90, 270, fill=M_, width=int(.07 * u)); [O_(x, y, .09, M_) for x, y in ((.2, .2), (.8, .2), (.2, .8), (.8, .8))]; O_(.5, .5, .08, Y)
        im.paste(t, (int(x0), int(y0)))
    im.resize((n * 4, n * 4), Image.LANCZOS).save(path)

def azuleju():
    SP = [(0, .610, .560), (0, .520, .360), (0, .450, .100), (0, .440, -.220), (0, .400, -.500), (.02, .280, -.800), (.12, .165, -1.080), (.32, .105, -1.300), (.55, .130, -1.400), (.735, .245, -1.370)]; SR = [.140, .178, .222, .232, .185, .125, .088, .062, .046, .036]
    Q = np.array(smooth(SP, 5)); R = np.interp(np.linspace(0, 1, len(Q)), np.linspace(0, 1, len(SR)), SR); S = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(Q, axis=0), axis=1))]); trunk = lambda p: chain(p, [tuple(map(float, q)) for q in Q], R.tolist(), .03)
    def way(p):                                    # how far along the back, the angle from the top, and the size of the body there
        best, s, a, r = FAR(p), FAR(p), FAR(p), FAR(p)
        for i in range(len(Q) - 1):
            c = V(*Q[i]); t = V(*Q[i + 1]) - c; l = np.linalg.norm(t); t = t / l; x = np.cross(V(0, 1, 0), t); x /= np.linalg.norm(x); y = np.cross(t, x); q = p - c; u = np.clip(q @ t, 0, l); d = L(q - u[..., None] * t) ; m = d < best
            best = np.where(m, d, best); s = np.where(m, S[i] + u, s); a = np.where(m, np.arctan2(-(q @ x), q @ y), a); r = np.where(m, R[i] + (R[i + 1] - R[i]) * u / l, r)
        return s, a, r
    TS, N = .135, 11                               # tiles: length along the back, and how many go round
    I0 = int((S[-1] - .800) / TS) - 1
    def cells(p):
        s, a, r = way(p); k = (S[-1] - s) / TS; w = 2 * np.pi / N; i, j = np.floor(k), np.floor(a / w + .5); u, v = k - i - .5, a / w + .5 - j - .5; gap = np.minimum((.5 - np.abs(u)) * TS, (.5 - np.abs(v)) * w * (r + .02)); lost = (np.sin(i * 12.98 + j * 78.23) * 43758.5) % 1 < .12; lost = lost & ~((np.abs(j) >= 1) & (np.abs(j) <= 2) & (i >= I0) & (i < I0 + 4))
        far = np.maximum(np.maximum(.060 - s, np.where(lost, .02, -.02)), np.abs(j) - 3.5 + 0 * s); return i, j, u, v, gap, far, s, a, r
    def tile(p): i, j, u, v, gap, far, *_ = cells(p); d = trunk(p); return smax(np.abs(d - .010) - .013, np.maximum(.0055 - gap, np.minimum(far, .02)), .004)
    def onto(col, row, u, v): e = .5 - .035; return np.stack([(col + .5 + np.clip(u, -e, e)) / 4, (row + .5 + np.clip(v, -e, e)) / 4], -1).astype(np.float32)      # a place on the sheet of tiles
    def painted(m):
        i, j, u, v, *_ = cells(m[0]); pic = (np.abs(j) >= 1) & (np.abs(j) <= 2) & (i >= I0) & (i < I0 + 4); q = np.where(j == 0, 3, np.array([0, 1, 5, 2, 4, 1])[((i + 2 * np.abs(j)) % 6).astype(int)]); q = np.where(np.abs(j) == 3, 6, q).astype(int); s_ = np.where(j < 0, -1, 1)
        return (*m, onto(np.where(pic, i - I0, q % 4), np.where(pic, np.abs(j) - 1, 2 + q // 4), u, v * s_))
    def near(f):                                   # works the pattern out only close to the skin, which is most of the time saved
        def g(p): d = np.abs(trunk(p)); m = d < .05; out = np.maximum(d, .03); out[m] = f(p[m]); return out
        return g
    tile = near(tile)
    # head: heavy jowls, a tiled brow, a notched tongue that tastes the plaster
    head = lambda p: smin(smin(ell(p, (0, .760, .680), (.172, .138, .175)), cap(p, (0, .735, .78), (0, .708, .930), .108, .078), .06), ell(sx(p), (.115, .688, .640), (.098, .092, .120)), .05)
    hide = lambda p: smin(trunk(p), head(p), .07); mouth = lambda p: np.maximum(np.abs(p[..., 1] - .688 - .010 * np.cos(p[..., 0] * 40) + .10 * np.clip(.80 - p[..., 2], 0, .2)) - .0048, .70 - p[..., 2]); smile = lambda p: np.maximum(np.abs(head(p)) - .0062, mouth(p)); jaw = paint(head, lambda p: np.maximum(p[..., 1] - .672 + .10 * np.clip(.80 - p[..., 2], 0, .2), .63 + .5 * np.abs(p[..., 0]) + .012 * np.sin(p[..., 0] * 90) - p[..., 2]), .007)
    def cq(p): u = p[..., 0] / .074; v = (p[..., 2] - .60) / .074; i, j = np.floor(u + .5), np.floor(v); return i, j, u + .5 - i - .5, v - j - .5
    def cap_t(p): i, j, u, v = cq(p); return smax(np.abs(head(p) - .009) - .011, np.maximum.reduce([.0045 - (.5 - np.maximum(np.abs(u), np.abs(v))) * .074, np.abs(i) - 1.5 + 0 * u - 9. * ((np.abs(i) + np.maximum(j - 1, 0)) < 2.1), .795 - p[..., 1], p[..., 2] - .80]), .003)
    def crowned(m): i, j, u, v = cq(m[0]); q = np.array([3, 1, 0])[((np.abs(i) + np.abs(j)) % 3).astype(int)]; return (*m, onto(q % 4, 2 + q // 4, u, v))
    SHARDS = np.random.default_rng(31).uniform((.12, .10, -.60), (.50, .48, .36), (60, 3)).astype(np.float32)
    def broken(m): k = np.argmin(np.stack([L(sx(m[0]) - s) for s in SHARDS]), 0); C_ = V((3.04, 3.04), (3.5, 2.97), (3.04, 3.04), (2.5, 3.97), (1.03, 2.03), (3.5, 2.97)) / 4; return (*m, C_[k % 6].astype(np.float32))      # each splinter in one plain colour of the sheet
    nares = lambda p: ell(sx(p), (.034, .738, .992), (.011, .009, .010)); tongue = lambda p: np.minimum(rope(p, [(0, .682, .960), (0, .672, 1.040), (0, .690, 1.085)], [.017, .015, .013], .004, 4), rope(sx(p), [(.002, .690, 1.085), (.020, .712, 1.115), (.036, .745, 1.120)], [.011, .009, .003], .004, 4))
    LF, LH = [(.150, .420, .200), (.345, .345, .190), (.365, .150, .235), (.375, .050, .265)], [(.140, .390, -.420), (.350, .345, -.370), (.385, .170, -.440), (.390, .050, -.420)]; toe = lambda c: [((c[0], .042, c[2]), (c[0] + .125 * np.sin(a), .024, c[2] + .125 * np.cos(a))) for a in (-.35, .1, .55, 1.05)]; TO = toe(LF[-1]) + toe(LH[-1])
    legs = lambda p: smin(np.minimum(rope(sx(p), LF, [.100, .086, .062, .050], .03, 4), rope(sx(p), LH, [.115, .100, .064, .050], .03, 4)), np.minimum.reduce([cap(sx(p), a, b, .030, .022) for a, b in TO]), .025); claws = lambda p: np.minimum.reduce([cap(sx(p), b, tuple(V(*b) + (V(*b) - V(*a)) * .42 + V(0, -.012, 0)), .017, .003) for a, b in TO])
    def cuffs(p):                                  # broken tiles pressed into the shoulders and thighs
        q = sx(p); d = legs(p); S_ = crackle_; return smax(np.abs(d - .006) - .010, np.maximum(.0045 - S_(q), np.maximum(np.minimum(L((q - V(.335, .345, .190)) * V(1, 1, 1)) - .115, L((q - V(.345, .335, -.370)) * V(1, 1, 1)) - .130), trunk(p) * -1 + .012)), .003)
    def crackle_(q): d = np.sort(np.stack([L(q - s) for s in SHARDS]), 0); return (d[1] - d[0]) * .5
    KI = [3, 7, 11, 15, 19, 23]; top = [(V(*Q[i]) + V(0, R[i] + .008, 0), (.085, .105, .110, .100, .080, .060)[n]) for n, i in enumerate(KI)]
    def finial(p):                                 # glazed ceramic cones, like the ones on old rooftops
        d = FAR(p)
        for c, l in top: q = p - c; r = np.hypot(q[..., 0], q[..., 2]); y = q[..., 1] / l; d = np.minimum(d, np.minimum(np.maximum(r - .44 * l * np.sqrt(np.clip(1 - np.abs(y - .55) / .75, 0, 1)) * (y > .2) - .004 * np.abs(np.sin(y * 16)), np.maximum(-.1 - y, y - 1.2) * l) * .7, smax(r - .40 * l, np.abs(q[..., 1] - .10 * l) - .12 * l, .004)))
        return d
    # the tail ends in a mason's trowel, with fresh plaster on it
    E = V(*Q[-1]); TD = (E - V(*Q[-3])); TD = TD / np.linalg.norm(TD); FR_ = frame(TD); tq = lambda p: (p - E) @ FR_
    grip = lambda p: (lambda q: smax(np.hypot(q[..., 0], q[..., 1]) - .036 - .010 * np.cos((q[..., 2] - .05) * 28), np.abs(q[..., 2] - .055) - .085, .010))(tq(p)); ferr = lambda p: (lambda q: np.minimum(smax(np.hypot(q[..., 0], q[..., 1]) - .034, np.abs(q[..., 2] - .150) - .016, .004), chain(q, [(0, 0, .150), (0, .055, .190), (0, .060, .230), (0, .012, .262)], [.012, .012, .012, .012], .006)))(tq(p))
    blade2 = lambda q: np.maximum(np.maximum(np.abs(q[..., 0]) - .118 * np.where(q[..., 2] < .31, np.clip((q[..., 2] - .20) / .11, 0, 1) * .45 + .55, np.clip((.545 - q[..., 2]) / .235, 0, 1)), .205 - q[..., 2]), q[..., 2] - .545); blade = lambda p: (lambda q: smax(blade2(q) * .85, np.abs(q[..., 1]) - .0075, .004))(tq(p)); plaster = lambda p: (lambda q: smax(smax(blade2(q) * .85 + .022 + .010 * np.sin(q[..., 0] * 70) * np.sin(q[..., 2] * 60), q[..., 1] - .040 - .010 * np.sin(q[..., 2] * 50 + q[..., 0] * 40) + 2.5 * ((q[..., 2] - .37) ** 2 + q[..., 0] ** 2), .012), .004 - q[..., 1], .004))(tq(p))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .42, 0)), ("head", 1, (0, .60, .50)), ("arm_l", 1, LF[0]), ("arm_r", 1, (-.150, .420, .200)), ("leg_l", 1, LH[0]), ("leg_r", 1, (-.140, .390, -.420)), ("tail_1", 1, (0, .36, -.62)), ("tail_2", 7, (.20, .135, -1.18)), ("tongue", 2, (0, .682, .94))]
    def soft(v): z = v[:, 2]; h = ss(.42, .58, z); t = 1 - ss(-.86, -.56, z); t2 = 1 - ss(-1.32, -1.10, z + .35 * np.clip(.3 - v[:, 0], 0, 1) - .10); return {"head": h, "tail_1": t * (1 - t2), "tail_2": t * t2, "body": np.clip(1 - h - t, 0, 1)}
    W = ((-.27, .03, -1.48), (.80, .92, 1.03)); Hh = ((-.25, .55, .42), (.25, .94, 1.03)); G = ((-.55, -.005, -.60), (.55, .54, .46)); E0 = tuple(map(float, E - .30)); T_ = (tuple(map(float, E + V(-.20, -.16, -.30))), tuple(map(float, E + V(.62, .62, .34))))
    P = {"skin": (hide, *W, .0110, soft), "leg": (legs, *G, .0085, lambda v: {"arm_l": ((v[:, 2] > -.1) & (v[:, 0] > 0)) * 1., "arm_r": ((v[:, 2] > -.1) & (v[:, 0] <= 0)) * 1., "leg_l": ((v[:, 2] <= -.1) & (v[:, 0] > 0)) * 1., "leg_r": ((v[:, 2] <= -.1) & (v[:, 0] <= 0)) * 1.}), "jaw": (jaw, *Hh, .0068, "head"), "smile": (smile, *Hh, .0050, "head"), "nares": (nares, (-.05, .72, .97), (.05, .76, 1.01), .0036, "head"), "tongue": (tongue, (-.06, .65, .93), (.06, .76, 1.14), .0040, "tongue"),
         "tile": (painted(solid(tile, *W, .0072)), 0, 0, 0, soft), "tile_b": (crowned(solid(cap_t, *Hh, .0055)), 0, 0, 0, "head"), "finial": (finial, (-.07, .10, -1.2), (.18, .86, .50), .0058, soft), "grip": (grip, *T_, .0060, "tail_2"), "steel": (ferr, *T_, .0055, "tail_2"), "blade": (blade, *T_, .0055, "tail_2"), "plaster": (plaster, *T_, .0062, "tail_2")}
    legw = P["leg"][4]; P["claw"] = (claws, *G, .0055, legw); P["chip"] = (broken(solid(cuffs, *G, .0068)), 0, 0, 0, legw); tile_sheet(OUT / "azuleju_tiles.png")
    look = dict(eye=(.106, .800, .046, .050), iris=((22, 92, 170), (120, 224, 240)), ink=(48, 24, 40), pupil="slit", lid=((214, 120, 88, 255), .52), tilt=-.006, mouth=(1., "none"), depth=(.60, .98))
    make("azuleju", B, P, (head, (-.160, .160), (.735, .862), look, "head", .0050))

# ---- Trionca: a jaguar that is the whole parade --------------------------
def trionca():
    trunk = lambda p: chain(p, [(0, .900, .420), (0, .850, .100), (0, .845, -.200), (0, .880, -.520)], [.245, .235, .205, .215], .10); neck = lambda p: cap(p, (0, .980, .430), (0, 1.200, .620), .205, .165)
    skull = lambda p: smin(ell(p, (0, 1.290, .680), (.212, .178, .190)), smin(ell(sx(p), (.055, 1.205, .850), (.080, .068, .078)), smin(ell(p, (0, 1.160, .815), (.085, .062, .085)), cap(p, (0, 1.300, .800), (0, 1.245, .895), .070, .058), .03), .03), .05); ears = lambda p: smax(ell(sx(p), (.158, 1.452, .640), (.066, .070, .036)), -9., .001); inner = lambda p: ell(sx(p), (.160, 1.450, .668), (.044, .048, .014))
    LF, LH = [(.150, .820, .420), (.180, .520, .400), (.175, .260, .440), (.180, .080, .440)], [(.145, .820, -.500), (.185, .540, -.440), (.180, .300, -.590), (.185, .080, -.540)]; paw = lambda c: [(c[0] + x, .046, c[2] + .085 + z) for x, z in ((-.055, -.010), (-.019, .014), (.019, .014), (.055, -.010))]
    legs = lambda p: smin(np.minimum(rope(sx(p), LF, [.165, .115, .082, .076], .04, 5), rope(sx(p), LH, [.185, .135, .080, .074], .04, 5)), np.minimum.reduce([ell(sx(p), c, (.034, .044, .066)) for c in paw(LF[-1]) + paw(LH[-1])]), .025); claws = lambda p: np.minimum.reduce([cap(sx(p), (x, .030, z + .058), (x, .010, z + .092), .012, .003) for x, y, z in paw(LF[-1]) + paw(LH[-1])])
    body = lambda p: smin(smin(smin(trunk(p), neck(p), .09), skull(p), .06), legs(p), .06); TP = [(0, .930, -.680), (0, .800, -.900), (.04, .660, -1.080), (.14, .720, -1.250), (.22, .950, -1.300), (.20, 1.180, -1.230), (.12, 1.330, -1.130)]; TR = [.085, .068, .058, .054, .050, .045, .038]; tail = lambda p: rope(p, TP, TR, .02, 6)
    pale = paint(body, lambda p: np.minimum.reduce([np.maximum(p[..., 1] - .760 + .30 * np.abs(p[..., 0]) - .10 * np.sin(p[..., 2] * 3), np.abs(p[..., 0]) - .15), np.maximum(np.minimum(np.hypot(np.abs(p[..., 0]) - .050, (p[..., 1] - 1.175) * 1.1) - .088, np.hypot(np.abs(p[..., 0]) - .078, (p[..., 1] - 1.392) * 1.5) - .040), .70 - p[..., 2]), np.maximum(np.hypot(p[..., 0], p[..., 1] - .97) - .125, .35 - p[..., 2])]), .0070)
    nose = lambda p: smin(ell(p, (0, 1.262, .945), (.042, .026, .022)), cap(p, (0, 1.250, .948), (0, 1.205, .930), .009, .006), .012); smile = lambda p: np.maximum(np.abs(body(p)) - .0095, np.abs(np.hypot(np.abs(p[..., 0]) - .046, p[..., 1] - 1.205) - .046) - .0050 + 9 * ((p[..., 1] > 1.200) | (p[..., 2] < .82))); fang = lambda p: cap(sx(p), (.050, 1.168, .905), (.050, 1.122, .915), .0135, .003); whisk = lambda p: union(p, *[lambda q, i=i: cap(sx(q), (.105, 1.200 + .016 * i, .885), (.280, 1.215 + .050 * i, .835), .0055, .0018) for i in (-1, 0, 1)])
    # rosettes: each one is drawn like a ring of light bulbs round a speaker
    rng = np.random.default_rng(12); C = []
    def out_to(o, d): lo, hi = 0., .7; d = d / np.linalg.norm(d); f = lambda k: body((o + d * k)[None])[0]; return next((o + d * k for k in np.linspace(0, .7, 141) if f(k) > 0), o)
    for z in np.arange(-.64, .60, .128):
        for n, a in enumerate((.62, 1.12, 1.62, 2.10)): C.append((out_to(V(0, .87, z + .064 * (n % 2)), V(np.sin(a), np.cos(a), 0)), .049))
    for x, y, z in ((.18, .60, .40), (.18, .50, .40), (.18, .62, -.44), (.18, .50, -.46)): C += [(out_to(V(x - .02, y, z), V(np.sin(a), 0, np.cos(a))), .030) for a in (.3, 1.4, 2.5)]
    C += [(out_to(V(.18, y, z), V(np.sin(a), 0, np.cos(a))), .016) for y, z in ((.38, .42), (.30, .43), (.22, .44), (.38, -.52), (.30, -.58), (.21, -.56)) for a in (.1, 1.2, 2.3)] + [(out_to(V(0, 1.12, .55), V(np.sin(a), b, .15)), .034) for a in (.7, 1.25) for b in (.15, .7)]
    def rosette(p):
        q = sx(p); d = FAR(p)
        for i, (c, r) in enumerate(C):
            e = q - c
            if np.abs(e).max(-1).min() > .09: continue
            l = L(e); w = np.sin(np.arctan2(e[..., 1], e[..., 2] + e[..., 0]) * 2.5 + i * 1.7); d = np.minimum(d, l - r if r < .02 else np.maximum(np.abs(l - r) - .0145, (.10 - np.abs(w)) * .05))
        z = p[..., 2]; face_ = np.minimum.reduce([np.hypot(np.abs(p[..., 0]) - x, p[..., 1] - y) - r for x, y, r in ((.030, 1.425, .013), (.072, 1.448, .014), (0, 1.455, .013), (.118, 1.430, .012), (.165, 1.360, .012), (.185, 1.300, .013), (.172, 1.240, .012))]) + 9 * (z < .60); return np.minimum(d, face_)
    spots = lambda p: np.maximum(np.abs(body(p)) - .0072, rosette(p)); bulbs = lambda p: np.minimum.reduce([smax(L(sx(p) - c) - .0215, -9., .001) for c, r in C if r > .04 and c[1] < 1.02])
    TQ = np.array(smooth(TP, 6)); tspots = lambda p: np.maximum(np.abs(tail(p)) - .0068, np.minimum.reduce([(lambda t, q: np.abs(q @ t) - .021)(((V(*TQ[i + 1]) - V(*TQ[i - 1])) / np.linalg.norm(V(*TQ[i + 1]) - V(*TQ[i - 1]))).astype(np.float32), p - V(*TQ[i])) + 9 * (L(p - V(*TQ[i])) > .11) for i in range(6, len(TQ) - 2, 4)]))
    ME = V(*TQ[-1]); MD = ME - V(*TQ[-3]); MF = frame(MD); mq = lambda p: (p - ME) @ MF; micg = lambda p: (lambda q: smax(np.hypot(q[..., 0], q[..., 1]) - .036 - .10 * np.clip(q[..., 2] - .02, 0, .2), np.abs(q[..., 2] - .055) - .075, .006))(mq(p)); micb = lambda p: (lambda q: L(q - V(0, 0, .185)) - .074 + .0035 * np.maximum(np.sin(q[..., 0] * 260) * np.sin(q[..., 1] * 260), np.sin(q[..., 2] * 260) * .8))(mq(p)); micr = lambda p: (lambda q: np.hypot(np.hypot(q[..., 0], q[..., 1]) - .072, q[..., 2] - .160) - .0115)(mq(p))
    # the sound truck on its back
    ZC = -.140; wall = lambda p: block(sx(p), (.305, 1.150, ZC), (.082, .240, .385), .022); hull = lambda p: np.minimum(block(p, (0, 1.160, ZC), (.245, .180, .350), .02), block(p, (0, 1.405, ZC), (.410, .026, .420), .014)); trim = lambda p: np.minimum.reduce([block(sx(p), (.306, y, ZC), (.090, .013, .392), .006) for y in (.915, 1.150, 1.383)] + [block(sx(p), (.380, 1.150, ZC + z), (.016, .240, .013), .006) for z in (-.375, -.127, .127, .375)] + [block(sx(p), (x, 1.150, ZC + z), (.011, .240, .012), .006) for x in (.232, .376) for z in (-.380, .380)])
    CP = [(s, y, ZC + z) for s in (1, -1) for y in (1.030, 1.266) for z in (-.253, 0, .253)]; MX = lambda s: np.stack([V(0, 0, -s), V(0, 1, 0), V(s, 0, 0)], 1); rim_ = lambda p: (lambda r: np.minimum(np.hypot(r - .100, p[..., 2] - .004) - .0125, np.maximum(np.abs(r - .052) - .008, np.abs(p[..., 2] - .003) - .008)))(np.hypot(p[..., 0], p[..., 1])); cone_ = lambda p: (lambda r: np.maximum(np.abs(p[..., 2] + .020 - .24 * r) - .006, r - .098))(np.hypot(p[..., 0], p[..., 1])); dome_ = lambda p: smax(L(p - V(0, 0, -.022)) - .046, -.02 - p[..., 2], .004)
    lo, hi = (-.13, -.13, -.04), (.13, .13, .04); at = [((s * .388, y, z), MX(s)) for s, y, z in CP]; rims, cones, domes = (inst(solid(f, lo, hi, .0050, .4), at) for f in (rim_, cone_, dome_))
    def rail(p):
        q = np.stack([np.abs(p[..., 0]), p[..., 1], np.abs(p[..., 2] - ZC)], -1); d = np.minimum.reduce([cap(q, (.390, y, 0), (.390, y, .400), .0085) for y in (1.510, 1.580)] + [cap(q, (0, y, .400), (.390, y, .400), .0085) for y in (1.510, 1.580)] + [cap(q, (x, 1.42, z), (x, 1.590, z), .0095) for x, z in ((.390, .400), (.390, .200), (.390, 0), (.195, .400), (0, .400))]); return d
    rig = lambda p: np.minimum.reduce([rope(p, [(m * .360, 1.42, ZC - .30), (m * .375, 1.80, ZC - .30), (m * .200, 1.985, ZC - .28), (0, 2.030, ZC - .27)], [.014] * 4, .001, 6) for m in (-1, 1)] + [rope(p, [(m * .325, 1.42, ZC - .30), (m * .335, 1.78, ZC - .30), (m * .180, 1.935, ZC - .28), (0, 1.975, ZC - .27)], [.011] * 4, .001, 6) for m in (-1, 1)] + [cap(sx(p), (.360, y, ZC - .30), (.328, y + .06, ZC - .30), .008) for y in (1.50, 1.62, 1.74)])
    LA = [(m * x, y, ZC - .25) for m, x, y in ((-1, .350, 1.800), (-1, .205, 1.945), (0, 0, 1.990), (1, .205, 1.945), (1, .350, 1.800))]; can = lambda p: np.minimum.reduce([(lambda q: smax(np.hypot(q[..., 0], q[..., 1]) - .046 - .12 * np.clip(q[..., 2], 0, .1), np.abs(q[..., 2] - .035) - .060, .006))(np.stack([p[..., 0] - x, *turn(p[..., 1] - y, p[..., 2] - z, -.35)], -1)) for x, y, z in LA]); lit = lambda k: (lambda p: np.minimum.reduce([(lambda q: smax(L(q - V(0, 0, .060)) - .056, .080 - q[..., 2], .004))(np.stack([p[..., 0] - x, *turn(p[..., 1] - y, p[..., 2] - z, -.35)], -1)) for i, (x, y, z) in enumerate(LA) if i % 3 == k]))
    HQ = lambda p: sx(p) - V(.215, 1.485, ZC + .28); horn = lambda p: (lambda q: smax(np.abs(np.hypot(q[..., 0], q[..., 1]) - np.interp(q[..., 2], [-.10, .02, .14, .22, .26], [.030, .038, .068, .112, .142]).astype(np.float32)) - .010, np.abs(q[..., 2] - .08) - .180, .004) * .75)(HQ(p)); hornb = lambda p: (lambda q: np.minimum(np.hypot(np.hypot(q[..., 0], q[..., 1]) - .143, q[..., 2] - .258) - .0125, L(q - V(0, 0, .09)) - .036))(HQ(p))
    # ribbons for wishes: a mane of them, and more along the rail
    rb = {k: [] for k in range(4)}; n = 0
    for ring_, (o, d, rad, cnt, l) in enumerate(((V(0, 1.215, .575), V(0, .55, .80), .205, 17, .34), (V(0, 1.110, .500), V(0, .60, .78), .232, 19, .40), (V(0, .985, .430), V(0, .70, .70), .255, 15, .36))):
        F_ = frame(d)
        for i in range(cnt):
            a = (i + .5 * ring_) * 2 * np.pi / cnt; e = F_[:, 0] * np.sin(a) + F_[:, 1] * np.cos(a)
            if np.cos(a) < -.35: continue          # none under the throat, where they would hang in the air
            back = -F_[:, 2]; g = V(0, -1, 0); L_ = l * rng.uniform(.8, 1.15); p0 = o + e * rad * .92; p1 = p0 + e * .07 + back * .05; p2 = p1 + e * .05 * (e[1] > -.3) + back * L_ * .35 + g * L_ * .18; p3 = p2 + back * L_ * .22 + g * L_ * .42 + e * .02
            if p3[1] > 1.36 and abs(p3[0]) < .12: p3 = p3 + V(np.sign(e[0] + 1e-3) * .10, 0, 0)
            rb[n % 4].append((smooth([tuple(map(float, q)) for q in (p0, p1, p2, p3)], 4), tuple(map(float, np.cross(back, e))))); n += 1
    for i, z in enumerate(np.linspace(-.36, .36, 9)):
        for m in (1, -1): x = m * .400; rb[(i + (m > 0)) % 4].append((smooth([(x, 1.585, ZC + z), (x + m * .030, 1.520, ZC + z - .01), (x + m * .045, 1.410, ZC + z - .03 * np.sin(i * 2.1)), (x + m * .040, 1.300 - .04 * (i % 3), ZC + z - .05)], 4), (0, 0, 1)))
    def tapes(k):
        got = []
        for s, side in rb[k]: a = np.array(s); f = lambda p, s=s, side=side: tape(p, s, [.021] * len(s), side) - .0062; got.append(solid(f, tuple(a.min(0) - .04), tuple(a.max(0) + .04), .0062, .35))
        return inst_all(got)
    def inst_all(ms): vs, ns, ts, c = [], [], [], 0; [(vs.append(m[0]), ns.append(m[1]), ts.append(m[2] + sum(len(x) for x in vs[:-1]))) for m in ms]; return np.concatenate(vs), np.concatenate(ns), np.concatenate(ts)
    anklet = lambda p: np.minimum.reduce([ring(sx(p), y, r, .013, (.178, z)) for y, r, z in ((.225, .083, .440), (.195, .083, .440), (.245, .083, -.575))]); bells = lambda p: np.minimum.reduce([L(sx(p) - V(.178 + .094 * np.sin(a), .180, .440 + .094 * np.cos(a))) - .0215 for a in np.arange(8) * np.pi / 4])
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .85, 0)), ("head", 1, (0, 1.08, .52)), ("arm_l", 1, (.150, .84, .42)), ("arm_r", 1, (-.150, .84, .42)), ("leg_l", 1, (.145, .84, -.50)), ("leg_r", 1, (-.145, .84, -.50)), ("tail_1", 1, (0, .93, -.68)), ("tail_2", 7, (.18, .84, -1.29)), ("truck", 1, (0, 1.0, ZC)), ("cones", 9, (0, 1.150, ZC)), ("rig", 9, (0, 1.42, ZC - .30)), ("ear_l", 2, (.15, 1.40, .64)), ("ear_r", 2, (-.15, 1.40, .64)), ("mane", 2, (0, 1.10, .50))]
    def soft(v):
        x, y, z = v.T; h = ss(1.05, 1.22, y + .55 * (z - .55)) * (z > .25); l = (1 - ss(.58, .82, y)) * ss(.02, .09, np.abs(x)); f = z > -.05; return {"head": h, "arm_l": l * f * (x > 0), "arm_r": l * f * (x <= 0), "leg_l": l * ~f * (x > 0), "leg_r": l * ~f * (x <= 0), "body": np.clip(1 - h - l, 0, 1)}
    wag = lambda v: (lambda k: {"tail_1": 1 - k, "tail_2": k})(ss(-1.18, -1.30, v[:, 2]) * (v[:, 1] > .60) + (v[:, 1] > .95) * (v[:, 2] < -1.05) * (1 - ss(-1.18, -1.30, v[:, 2]))); mane = lambda v: (lambda t: {"truck": t, "mane": 1 - t})((np.abs(v[:, 0]) > .385) * (v[:, 2] < .30) * (v[:, 1] > 1.20) * 1.)
    W = ((-.38, -.005, -.78), (.38, 1.54, .98)); H = ((-.25, 1.08, .55), (.25, 1.54, .98)); T_ = ((-.10, .58, -1.40), (.32, 1.42, -.60)); M_ = tuple(map(float, ME - .10 + V(0, 0, 0))), tuple(map(float, ME + V(.10, .34, .34))); M_ = (tuple(map(float, np.minimum(ME, ME + MF[:, 2] * .27) - .10)), tuple(map(float, np.maximum(ME, ME + MF[:, 2] * .27) + .10))); K = ((-.42, .88, -.58), (.42, 1.45, .29)); U = ((-.42, 1.40, -.57), (.42, 1.61, .29)); X = ((-.44, 1.40, -.50), (.44, 2.08, -.22))
    P = {"fur": (body, *W, .0115, soft), "tail": (tail, *T_, .0090, wag), "tspot": (tspots, *T_, .0072, wag), "pale": (pale, *W, .0088, soft), "spot": (spots, *W, .0068, soft), "bulb": (bulbs, (-.30, .60, -.75), (.30, 1.05, .65), .0068, soft), "ear": (ears, (-.24, 1.37, .59), (.24, 1.54, .69), .0062, "ear_"), "inner": (inner, (-.22, 1.39, .64), (.22, 1.51, .70), .0052, "ear_"), "nose": (nose, (-.06, 1.18, .90), (.06, 1.30, .98), .0045, "head"), "smile": (smile, *H, .0048, "head"), "fang": (fang, (-.08, 1.10, .87), (.08, 1.20, .95), .0040, "head"), "whisker": (whisk, (-.30, 1.13, .81), (.30, 1.30, .91), .0042, "head"), "claw": (claws, (-.28, -.005, -.55), (.28, .06, .68), .0055, soft), 
         "wall": (wall, *K, .0095, "truck"), "hull": (hull, (-.43, .96, -.58), (.43, 1.45, .30), .0095, "truck"), "trim": (trim, *K, .0068, "truck"), "rim": (rims, 0, 0, 0, "truck"), "cone": (cones, 0, 0, 0, "truck"), "dust": (domes, 0, 0, 0, "truck"), "rail": (rail, *U, .0062, "truck"), "rig": (rig, *X, .0062, "rig"), "can": (can, (-.44, 1.72, -.50), (.44, 2.08, -.22), .0062, "rig"), **{f"lamp_{'abc'[k]}": (lit(k), (-.44, 1.68, -.44), (.44, 2.08, -.20), .0062, "rig") for k in range(3)}, "horn": (horn, (-.40, 1.32, .00), (.40, 1.66, .43), .0068, "truck"), "hornrim": (hornb, (-.40, 1.32, .10), (.40, 1.66, .43), .0060, "truck"),
         **{f"wish_{'abcd'[k]}": (tapes(k), 0, 0, 0, mane) for k in range(4)}, "anklet": (anklet, (-.29, .17, -.68), (.29, .27, .55), .0062, soft), "bell": (bells, (-.31, .15, .32), (.31, .21, .56), .0058, soft), "mic": (micg, *M_, .0055, "tail_2"), "micball": (micb, *M_, .0048, "tail_2"), "micring": (micr, *M_, .0048, "tail_2")}
    look = dict(eye=(.098, 1.318, .047, .044), iris=((220, 90, 20), (255, 232, 96)), ink=(44, 20, 34), lid=((226, 150, 48, 255), .42), tilt=-.012, mouth=(1., "none"), depth=(.62, 1.0))
    make("trionca", B, P, (skull, (-.180, .180), (1.255, 1.385), look, "head", .0080), .32)

# ---- Escadario: steps that go nowhere, and a door that should stay shut --
def escadario():
    PT = smooth([(.55, .150, -1.75), (.05, .150, -1.50), (-.42, .160, -1.08), (-.30, .170, -.58), (.22, .200, -.32), (.42, .420, .08), (.10, .760, .34), (-.24, 1.080, .16), (-.16, 1.420, -.14), (.06, 1.700, .02), (.06, 1.800, .22)], 12); Q = np.array(PT); S = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(Q, axis=0), axis=1))]); N = 19; ST = np.linspace(.0, S[-1] - .16, N); at = lambda s: np.array([np.interp(s, S, Q[:, i]) for i in range(3)], np.float32)
    roll = np.interp(ST, [0, S[-1] * .5, S[-1] * .72, S[-1]], [0, .10, -.42, 0]); PL = []
    for s, r in zip(ST, roll): F = frame(at(s + .06) - at(s - .06)); flat_ = frame((F[0, 2], F[1, 2] * .55, F[2, 2])); c, n = np.cos(r), np.sin(r); PL.append((at(s), flat_ @ np.array([[c, -n, 0], [n, c, 0], [0, 0, 1]], np.float32)))
    wide = np.interp(np.arange(N), [0, 4, 12, N - 1], [.62, 1., 1., .82]); SZ = [np.diag([w, .75 + .25 * w, 1.]).astype(np.float32) for w in wide]; places = [(c, R @ z) for (c, R), z in zip(PL, SZ)]
    tread = lambda p: np.minimum(block(p, (0, .062, .010), (.330, .022, .135), .010), block(p, (0, .030, .004), (.316, .016, .122), .006)) + .003 * np.sin(p[..., 0] * 37) * np.sin(p[..., 2] * 43); riser = lambda p: block(p, (0, -.040, .0), (.302, .070, .108), .010)
    def motif(p): u = ((p[..., 0] / .120 + .5) % 1 - .5) * .120; y = p[..., 1] + .040; return np.maximum(np.minimum(np.abs(np.abs(u) + np.abs(y) - .043) - .0070, np.hypot(u, y) - .015), np.maximum(np.abs(np.abs(p[..., 2]) - .109) - .0045, np.abs(p[..., 0]) - .292))
    crack_ = lambda p: np.maximum(np.abs(p[..., 1] - .062) - .024, np.maximum(np.abs(p[..., 0] - .10 - .03 * np.sin(p[..., 2] * 60)) - .005, np.abs(p[..., 2]) - .147)); moss = lambda p: smax(np.abs(p[..., 1] - .084) - .013, np.hypot((p[..., 0] + .21) / 1.5, p[..., 2] - .02) - .075 - .016 * np.sin(np.arctan2(p[..., 2], p[..., 0] + .21) * 5), .010); bolt = lambda p: L(sx(p) - V(.312, -.030, 0)) - .030
    LO, HI = (-.36, -.13, -.16), (.36, .11, .17); mk = lambda f, h, k=.35: solid(f, LO, HI, h, k); by = lambda k, m: inst(m, [q for i, q in enumerate(places) if i % 4 == k]); RI = mk(riser, .010, .10); some = lambda m, f: inst(m, [q for i, q in enumerate(places) if f(i)])
    # wrought-iron railings for legs; on the part that rears up they hang like ribs
    legs, tips = [], []
    for i, ((c, R), z) in enumerate(zip(PL, SZ)):
        for m in (1, -1):
            o = c + R @ (V(m * .312, -.030, 0) * z[0, 0] * V(1, 1, 1)); side = R[:, 0] * m; up_, fw = R[:, 1], R[:, 2]
            if c[1] < .34 or (i < 10 and c[1] < .5): w = np.sin(i * 1.3 + m) * .10; a = o + side * .10 + V(0, .16, 0); b = o + side * (.27) + V(0, .10, 0) + fw * w * .5; e = V(*(o + side * .33 + fw * w)); e[1] = .012; pts = [o, a, b, e]
            else: l = .30 + .05 * np.sin(i * 2.1 + m); pts = [o, o + side * .13 + fw * .06 + up_ * .05, o + side * .17 + fw * .19 - V(0, .06, 0), o + side * .06 + fw * (l + .02) - V(0, .20, 0)]
            legs.append([tuple(map(float, q)) for q in pts])
    def grow(items, f, h, pad=.05):
        got = [solid(lambda p, x=x: f(p, x), tuple(np.array(x).min(0) - pad), tuple(np.array(x).max(0) + pad), h, .35) for x in items]; n = np.cumsum([0] + [len(m[0]) for m in got]); return np.concatenate([m[0] for m in got]), np.concatenate([m[1] for m in got]), np.concatenate([m[2] + k for m, k in zip(got, n)])
    iron = grow(legs, lambda p, x: np.minimum(rope(p, x, [.020, .019, .017, .004], .004, 6), np.minimum(L(p - V(*x[1])) - .030, L(p - V(*x[2])) - .026)), .0072)
    # the head: the front door of a house that is not there
    c, R = PL[-1]; HF = frame((-.02, -.10, 1.)); HO = V(*c) + V(-.02, .06, .10); hq = lambda p: (p - HO) @ HF; arch = lambda q, w, h: np.where(q[..., 1] > h - w, np.hypot(q[..., 0], q[..., 1] - h + w) - w, np.abs(q[..., 0]) - w)
    jamb = lambda p: (lambda q: smax(np.maximum(np.abs(arch(q, .262, .860)) - .046, -.0 - q[..., 1]), np.abs(q[..., 2]) - .085, .010))(hq(p)); stoop = lambda p: (lambda q: np.minimum(block(q, (0, -.020, .02), (.375, .040, .165), .012), block(q, (0, .885, .025), (.090, .070, .090), .014)))(hq(p)); void = lambda p: (lambda q: np.maximum(np.maximum(arch(q, .235, .833), -q[..., 1]), np.abs(q[..., 2] + .030) - .022))(hq(p)); house = lambda p: (lambda q: smax(np.maximum(arch(q, .345, .960) + .012 * np.sin(q[..., 1] * 31) * np.sin(q[..., 0] * 40 + 1), .02 - q[..., 1]), np.abs(q[..., 2] + .085) - .055, .012))(hq(p))
    brick = lambda p: (lambda q: np.maximum(np.maximum(np.abs(house(p)) - .008, np.minimum(np.hypot(q[..., 0] + .27, q[..., 1] - .78) - .085, np.hypot(q[..., 0] - .30, q[..., 1] - .13) - .080) + .015 * np.sin(q[..., 0] * 90) * np.sin(q[..., 1] * 80)), np.minimum(.5 - np.abs(((q[..., 1] / .036) % 1) - .5), .9) * .036 * -1 + .005))(hq(p)); roof = lambda p: (lambda q: (lambda a, r: smax(np.abs(r - .400 - .014 * np.abs(np.sin(a * 9))) - .020, np.maximum(np.abs(q[..., 2] + .045) - .125, .06 - (q[..., 1] - .600)), .008))(np.arctan2(q[..., 0], q[..., 1] - .600), np.hypot(q[..., 0], q[..., 1] - .600)))(hq(p))
    # two leaves: one shut, one ajar with fingers round its edge
    def leaf_door(p, open_, part):
        q = hq(p); s = -1 if open_ else 1; x = q[..., 0] * s; u, w = x - .232, q[..., 2] - .045; ang = -1.22 if open_ else 0.; u, w = u * np.cos(ang) + w * np.sin(ang), -u * np.sin(ang) + w * np.cos(ang); f = np.stack([u, q[..., 1], w], -1); board_ = smax(np.maximum(np.maximum(arch(np.stack([f[..., 0] + .232, f[..., 1], f[..., 2]], -1), .232, .830), .012 - f[..., 1]), np.maximum(-.232 - f[..., 0], f[..., 0])), np.abs(f[..., 2]) - .017, .004)
        if part == 0: return board_
        if part == 1: return np.maximum(board_ - .010, np.maximum(-np.minimum.reduce([block(f, (-.112, y, 0), (.074, h, .1), .012) for y, h in ((.150, .100), (.410, .115))] + [np.maximum(np.maximum(arch(np.stack([f[..., 0] + .232, f[..., 1], f[..., 2]], -1), .190, .788), .570 - f[..., 1]), np.maximum(-.195 - f[..., 0], f[..., 0] + .035))]), -9.))
        return np.minimum(np.hypot(np.hypot(f[..., 0] + .200, f[..., 1] - .395) - .026, f[..., 2] - .034) - .0075, L(f - V(-.200, .420, .026)) - .013)
    door = lambda k: (lambda p: np.minimum(leaf_door(p, False, k), leaf_door(p, True, k))) ; wold = lambda q: tuple(map(float, HO + HF @ V(*q)))
    EY = [(-.110, .545, .040, .046), (-.050, .665, .040, .031), (-.175, .655, .030, .024), (-.045, .455, .030, .026), (-.165, .420, .030, .031), (-.095, .335, .030, .022), (-.180, .270, .020, .017), (-.060, .235, .020, .020), (-.120, .150, .020, .013), (-.110, .750, .020, .015)]; eye = lambda p: np.minimum.reduce([(lambda q: smax(L((q - V(x, y, .0)) * V(1, 1.12, 1)) - r, -9., .001))(hq(p) + V(0, 0, .010)) for x, y, _, r in EY]); pupil = lambda p: np.minimum.reduce([(lambda q: L((q - V(x - r * .10, y - r * .10, r * .74)) * V(1.6, .8, 1)) - r * .50)(hq(p) + V(0, 0, .010)) for x, y, _, r in EY])
    EDGE = V(.232 - .232 * np.cos(1.22), 0, .045 + .232 * np.sin(1.22)); FI = [(.520, .00), (.482, .012), (.446, .010), (.412, -.004)]; fingers = lambda p: (lambda q: np.minimum.reduce([rope(q, [(.085, y - .015, .080), (EDGE[0] + .035, y + .012, EDGE[2] - .020), (EDGE[0] - .008, y + .010, EDGE[2] + .034), (EDGE[0] + .052 + o, y - .022, EDGE[2] + .046), (EDGE[0] + .088 + o, y - .062, EDGE[2] - .002)], [.013, .015, .016, .013, .004], .004, 5) for y, o in FI]))(hq(p) * V(-1, 1, 1))
    lampq = lambda p: hq(p) - V(-.400, .560, .060); arm_ = lambda p: (lambda q: np.minimum.reduce([rope(q, [(.105, -.02, -.06), (.05, .13, .0), (.0, .175, .02), (.0, .118, .02)], [.011, .010, .009, .008], .003, 5), smax((lambda r, y: r - .070 * (1 - np.clip((y - .060) / .055, 0, 1)) - .010)(np.maximum(np.abs(q[..., 0]), np.abs(q[..., 2] - .02)), q[..., 1]), np.abs(q[..., 1] - .085) - .028, .003), block(q, (0, -.095, .02), (.042, .010, .042), .003)] + [cap(q, (a * .060, .060, .02 + b * .060), (a * .036, -.090, .02 + b * .036), .0068) for a in (-1, 1) for b in (-1, 1)]))(lampq(p)); flame_ = lambda p: (lambda q: ell(q, (0, -.020, .02), (.027, .050, .027)))(lampq(p))
    plate = lambda p: (lambda q: smax(np.hypot(q[..., 0] / .062, (q[..., 1] - .880) / .044) * .044 - .044, np.abs(q[..., 2] - .118) - .010, .003))(hq(p)); G0 = glyph("0", .052, "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 0); number = lambda p: (lambda q: np.maximum(G0(q[..., 0], q[..., 1] - .880), np.abs(q[..., 2] - .128) - .004))(hq(p))
    KN = 6; anchors = [tuple(map(float, at(S[-1] * k / KN))) for k in range(KN)]; B = [("root", None, (0, 0, 0)), ("body", 0, (0, .15, -.4))] + [(f"seg_{k}", 1, anchors[k]) for k in range(KN)]
    B += [("rise", 1, anchors[3])]; B[5] = ("seg_3", 8, anchors[3]); B[6] = ("seg_4", 5, anchors[4]); B[7] = ("seg_5", 6, anchors[5])
    order = {b[0]: b for b in B}; B = [order["root"], order["body"], order["seg_0"], order["seg_1"], order["seg_2"], ("seg_3", 1, anchors[3]), ("seg_4", 5, anchors[4]), ("seg_5", 6, anchors[5]), ("head", 7, tuple(map(float, HO))), ("door", 8, wold((-.232, .40, .045))), ("eyes", 8, wold((-.11, .5, 0)))]
    centres = np.array([q[0] for q in PL])
    def ride(v):
        k = np.concatenate([np.argmin(((v[i:i + 4096, None] - centres[None]) ** 2).sum(-1), 1) for i in range(0, len(v), 4096)]); t = np.clip(ST[k] / S[-1] * KN - .0, 0, KN - 1.001); i = np.floor(t).astype(int); f = ss(.25, .75, t - i); return {f"seg_{j}": (i == j) * (1 - f) + (i == j - 1) * f for j in range(KN)}
    HB = np.array([wold((x, y, z)) for x in (-.52, .46) for y in (-.09, 1.06) for z in (-.20, .34)]); D = (tuple(HB.min(0)), tuple(HB.max(0))); ajar = lambda v: (lambda o: {"door": o * 1., "head": 1. - o})(((v - HO) @ HF)[:, 0] < -.004)
    P = {"tread": (inst(mk(tread, .0085, .25), places), 0, 0, 0, ride), "riser_a": (by(0, RI), 0, 0, 0, ride), "riser_b": (by(1, RI), 0, 0, 0, ride), "riser_c": (by(2, RI), 0, 0, 0, ride), "riser_d": (by(3, RI), 0, 0, 0, ride), "motif": (inst(mk(motif, .0062, .25), places), 0, 0, 0, ride), "crack": (some(mk(crack_, .0062, .4), lambda i: i % 3 == 1), 0, 0, 0, ride), "moss": (some(mk(moss, .0080, .35), lambda i: i % 3 != 1), 0, 0, 0, ride), "bolt": (inst(mk(bolt, .0070, .4), places), 0, 0, 0, ride), "iron": (iron, 0, 0, 0, ride),
         "jamb": (jamb, *D, .0085, "head"), "stoop": (stoop, *D, .0085, "head"), "void": (void, *D, .0100, "head"), "house": (house, *D, .0100, "head"), "brick": (brick, *D, .0062, "head"), "roof": (roof, *D, .0085, "head"), "leaf": (door(0), *D, .0068, ajar), "panel": (door(1), *D, .0062, ajar), "knob": (door(2), *D, .0050, ajar), "finger": (fingers, *D, .0055, "door"), "eye": (eye, *D, .0055, "eyes"), "pupil": (pupil, *D, .0045, "eyes"), "lantern": (arm_, *D, .0052, "head"), "flame": (flame_, *D, .0058, "head"), "plate": (plate, *D, .0050, "head"), "number": (number, *D, .0036, "head")}
    make("escadario", B, P, None, .35)

ALL = ("berimbico", "tabuleira", "varalti", "azuleju", "trionca", "escadario")
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: globals()[n]()

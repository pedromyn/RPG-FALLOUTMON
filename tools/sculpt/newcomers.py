"""Sculpts Brollibat, Cobblekit, Lamperon and Basinback into godot/showcase/<name>.glb with a face sheet each.
Usage: python tools/sculpt/newcomers.py [name ...]
"""
from monsters import *
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import distance_transform_edt as edt

def smooth(pts, n=5):
    """More points along a curve through the given ones."""
    P = np.array(pts, np.float32); Q = np.concatenate([[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]); out = []
    for i in range(1, len(Q) - 2):
        for t in np.arange(n) / n: a, b, c, d = Q[i - 1:i + 3]; out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - 3 * c + d - a) * t ** 3))
    return [tuple(map(float, q)) for q in out + [P[-1]]]
def rope(p, pts, radii, k=.03, n=5): q = smooth(pts, n); return chain(p, q, np.interp(np.linspace(0, 1, len(q)), np.linspace(0, 1, len(radii)), radii).tolist(), k)

def glyph(text, size, font="/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc", bold=6):
    """A letter as a flat shape: a function of (u, v), v up, centred on 0. size is its height."""
    n = 400; im = Image.new("L", (n * 2, n * 2)); d = ImageDraw.Draw(im); d.text((n, n), text, font=ImageFont.truetype(font, n), fill=255, anchor="mm", stroke_width=bold)
    a = np.asarray(im) > 127; r = np.argwhere(a); mid = (r.min(0) + r.max(0)) / 2; k = size / (r.max(0) - r.min(0))[0]; sd = (edt(~a) - edt(a)).astype(np.float32) * k
    def f(u, v): i, j = (np.clip(np.round(c).astype(int), 0, n * 2 - 1) for c in (mid[0] - v / k, mid[1] + u / k)); return sd[i, j]
    return f

def paint_(f, region, t=.006): return lambda p: np.maximum(np.abs(f(p)) - t, region(p))

# ---- Cobblekit: a garden statue of a kitten that woke up ----------------
def cobblekit():
    block = lambda p, c, h, r: (lambda q: np.minimum(q.max(-1), 0) + L(np.maximum(q, 0)) - r)(np.abs(p - V(*c)) - V(*h) + r)
    skull = lambda p: smin(smax(ell(p, (0, .665, .03), (.300, .225, .240)), np.abs(p[..., 1] - .66) - .200, .05), ell(p, (0, .585, .185), (.130, .075, .085)), .05)
    def ear(p, m):
        q = (p - V(m * .195, .905, .0)); q = np.stack([q[..., 0] * m, q[..., 1], q[..., 2]], -1); x, y = turn(q[..., 0], q[..., 1], -.20)
        return smax(np.maximum(np.abs(x) * .87 + (y - .145) * .5, -.12 - y), np.abs(q[..., 2] + .01) - .048, .022)
    chip = lambda p: L((p - V(-.268, 1.045, .0)) * V(1, 1, .8)) - .075 + .012 * np.sin(p[..., 0] * 90) * np.sin(p[..., 1] * 80 + 1)
    def ears(p): return smax(np.minimum(ear(p, 1), ear(p, -1)), -chip(p), .006)
    def inner(p):
        d = np.full(p.shape[:-1], 9., np.float32)
        for m in (-1, 1):
            q = p - V(m * .195, .905, .0); x, y = turn(q[..., 0] * m, q[..., 1], -.20); d = np.minimum(d, np.maximum(np.maximum(np.abs(x) * .87 + (y - .085) * .5, -.045 - y), np.abs(q[..., 2] - .036) - .008))
        return np.maximum(d, -chip(p))
    torso = lambda p: smax(ell(p, (0, .285, -.03), (.215, .260, .225)), .035 - p[..., 1], .03)
    def arms(p):                                   # one paw on the ground, the other up and beckoning
        left = smin(cap(p, (.105, .33, .12), (.115, .08, .175), .062, .062), block(p, (.115, .050, .190), (.068, .050, .085), .036), .03)
        up = smin(chain(p, [(-.115, .34, .10), (-.270, .385, .150), (-.352, .560, .190)], [.066, .064, .058], .03), smin(ell(p, (-.350, .655, .215), (.076, .072, .070)), ell(p, (-.345, .640, .275), (.066, .050, .046)), .03), .03); return np.minimum(left, up)
    # half rough stone, half glazed china, joined with gold
    def seam(p): y, z = p[..., 1], p[..., 2]; return .020 + .030 * (np.abs(((y * 7.3 + z * 2.2) % 1) - .5) * 4 - 1) + .014 * (np.abs(((y * 17.1 - z * 3.1) % 1) - .5) * 4 - 1)
    china = lambda p: p[..., 0] - seam(p)          # negative on the china side
    legs = lambda p: smin(ell(sx(p), (.180, .140, -.06), (.095, .130, .145)), block(sx(p), (.195, .045, .050), (.062, .045, .105), .036), .03)
    def body(p): return smin(smin(smin(skull(p), torso(p), .05), arms(p), .025), legs(p), .025)
    T = [(0, .10, -.24), (.10, .11, -.34), (.215, .19, -.37), (.265, .31, -.35), (.225, .42, -.33)]
    def tail(p):                                   # five loose cobbles that follow each other
        d = np.full(p.shape[:-1], 9., np.float32)
        for (x, y, z), r in zip(T, (.080, .074, .068, .060, .048)): d = np.minimum(d, smax(L((p - V(x, y, z)) * V(1, 1.12, 1)) - r, np.abs(p[..., 1] - y) - r * .82, .02))
        return d
    toes = lambda p: np.minimum(np.minimum(*[np.maximum(np.abs(np.abs(p[..., 0]) - .115 - dx) - .0055, np.maximum(np.abs(body(p)) - .007, np.maximum(.238 - p[..., 2], p[..., 1] - .070))) for dx in (-.024, .024)]), np.maximum(np.abs(body(p)) - .007, np.minimum(*[np.maximum(np.abs(np.abs(p[..., 0]) - .195 - dx) - .0055, np.maximum(.120 - p[..., 2], p[..., 1] - .066)) for dx in (-.022, .022)]) + 9 * (p[..., 2] > .165)))
    def carved(p):                                 # tabby stripes, cut into the stone
        x, y, z = np.abs(p[..., 0]), p[..., 1], p[..., 2]; m = np.minimum(np.abs(x) - .011, np.abs(x - .060) - .010); m = np.maximum(m, np.maximum(.790 - y + x * .3, -.02 - z))
        side = np.maximum(np.minimum(np.abs(y - .655 - (x - .2) * .3) - .009, np.abs(y - .600 - (x - .2) * .3) - .009), .238 - x); side = np.maximum(side, np.abs(z - .06) - .10)
        back = np.maximum(np.minimum(np.abs(y - .22) - .011, np.minimum(np.abs(y - .31) - .011, np.abs(y - .40) - .011)), np.maximum(z + .10, x - .16)); return np.maximum(np.abs(body(p)) - .006, np.minimum(np.minimum(m, side), back))
    def seams(p):                                  # old cracks somebody filled with gold
        d = np.full(p.shape[:-1], 9., np.float32)
        for pts in ([(.300, .80, .15), (.215, .775, .20), (.205, .710, .24), (.265, .640, .22), (.300, .600, .10)], [(-.10, .45, .22), (-.045, .385, .24), (-.085, .300, .24), (-.020, .230, .24), (-.040, .16, .24)], [(-.265, .22, .06), (-.27, .17, -.02), (-.25, .10, -.06)]):
            for a, b in zip(pts, pts[1:]): d = np.minimum(d, cap(p, V(*a) , V(*b), .050) + .0415)
        flat = np.full(p.shape[:-1], 9., np.float32)
        for pts, ax in (([(.300, .80), (.215, .775), (.205, .710), (.265, .640), (.300, .600)], (0, 1)), ([(-.10, .45), (-.045, .385), (-.085, .300), (-.020, .230), (-.040, .16)], (0, 1))):
            for a, b in zip(pts, pts[1:]):
                a, b = V(*a), V(*b); q = p[..., :2] - a; f = np.clip((q @ (b - a)) / ((b - a) @ (b - a)), 0, 1); flat = np.minimum(flat, L(q - f[..., None] * (b - a)) - .0075)
        return np.maximum(np.maximum(flat, np.abs(body(p)) - .0065), .02 - p[..., 2])
    lump = lambda p, a: .012 * np.sin(p[..., 0] * 47 + a) * np.sin(p[..., 2] * 53 + 1) + .008 * np.sin(p[..., 0] * 90 + p[..., 2] * 71)
    def moss(p):                                   # on the good ear, the crown and the back
        top = np.maximum(skull(p) - .020, np.maximum(L((p - V(.085, .90, -.07)) * V(1, 1, .85)) - .185, .800 - p[..., 1] - .45 * np.clip(-p[..., 2], 0, .3)) + lump(p, 0) * 1.6)
        back = np.maximum(torso(p) - .022, L(p - V(-.05, .42, -.24)) - .155 + lump(p, 2) * 1.6); return np.minimum(top, back) - .0030 * np.sin(p[..., 0] * 75) * np.sin(p[..., 1] * 70) * np.sin(p[..., 2] * 72)
    collar = lambda p: smin(ring(p, .462, .165, .024, (0, .035)), ring(p, .432, .172, .016, (0, .035)), .01)
    bell = lambda p: np.maximum(L(p - V(0, .395, .248)) - .050, -(np.maximum(np.minimum(np.abs(p[..., 1] - .378) - .0055, np.hypot(p[..., 0], p[..., 1] - .372) - .011), .24 - p[..., 2])))
    stem = lambda p: chain(p, [(.060, .870, -.05), (.070, .945, -.045), (.060, 1.005, -.03)], [.008, .007, .006])
    def flower(k):
        def f(p):
            q = p - V(.060, 1.015, -.022); y, z = turn(q[..., 1], q[..., 2], .9); r = np.hypot(q[..., 0], z); a = np.arctan2(z, q[..., 0])
            return L(q) - .017 if k else smax(r - .034 - .016 * np.cos(a * 5), np.abs(y - r * .2) - .008, .006)
        return f
    nose = lambda p: ell(p, (0, .625, .265), (.026, .018, .016))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .08, 0)), ("head", 1, (0, .47, .02)), ("arm_l", 1, (.105, .33, .12)), ("arm_r", 1, (-.105, .33, .12)), ("leg_l", 0, (.18, .16, -.04)), ("leg_r", 0, (-.18, .16, -.04)), ("tail_1", 1, (0, .10, -.22)), ("tail_2", 7, (.18, .16, -.36)), ("ear_l", 2, (.19, .85, 0)), ("ear_r", 2, (-.19, .85, 0))]
    joint = paint_(lambda p: np.minimum(body(p), 9.), lambda p: np.abs(china(p)) * .8 - .0085, .0085)
    spots = paint_(body, lambda p: np.maximum(np.minimum(np.minimum(L((p - V(-.200, .840, .10)) * V(1, 1.15, .8)) - .130, L((p - V(-.24, .22, -.10)) * V(1, 1, .8)) - .105), 9.) + .010 * np.sin(p[..., 1] * 50) * np.sin(p[..., 2] * 44), china(p) + .014), .0062)
    dark = paint_(body, lambda p: np.maximum(np.minimum(L((p - V(-.12, .42, -.24)) * V(1, .9, 1)) - .100, L(p - V(-.15, .80, -.17)) - .085) + .010 * np.sin(p[..., 1] * 44 + 1) * np.sin(p[..., 0] * 50), china(p) + .014), .0062)
    pads = lambda p: np.minimum.reduce([ell(p, c, r) for c, r in (((-.345, .625, .318), (.026, .020, .010)), ((-.383, .655, .306), (.013, .014, .010)), ((-.347, .668, .312), (.013, .014, .010)), ((-.311, .655, .306), (.013, .014, .010)))])
    nails = paint_(body, lambda p: np.maximum(np.minimum(*[np.abs(p[..., 0] + .195 - dx) - .0055 for dx in (-.022, .022)]), np.maximum(.120 - p[..., 2], p[..., 1] - .066)), .006)
    whisk = lambda p: np.minimum.reduce([cap(p, (-.165, .600 + .014 * i, .235), (-.330, .600 + .045 * i, .170), .0055, .0022) for i in (-1, 0, 1)])
    KC = V(.030, .190, .285); kc = lambda p: tilt_(p, KC, -.22, .16); fu = glyph("福", .118)
    koban = lambda p: (lambda q: smax(np.hypot(q[..., 0] / .092, q[..., 1] / .138) * .092 - .092, np.abs(q[..., 2]) - .013, .006))(kc(p))
    rimk = lambda p: (lambda q: (lambda e: np.maximum(np.minimum(np.abs(e + .010) - .0050, fu(q[..., 0], q[..., 1])), np.abs(q[..., 2] - .013) - .0045))(np.hypot(q[..., 0] / .092, q[..., 1] / .138) * .092 - .092))(kc(p))
    bow_ = lambda p: (lambda x, y: np.maximum(np.maximum(np.abs(y) - .016 - .30 * np.clip(x - .02, 0, .08), x - .095), np.abs(p[..., 2] - .215 + .5 * x) - .020))(np.abs(p[..., 0]), p[..., 1] - .448)
    limbs = [("arm_", arms, .03, lambda v: (v[:, 2] > .04) * ((v[:, 1] < .40) | (v[:, 0] < -.24) & (arms(v) < .012)) * 1.), ("leg_", legs, .03, lambda v: (v[:, 1] < .30) * (np.abs(v[:, 0]) > .1) * 1.)]
    whole = ((-.45, -.01, -.29), (.34, .92, .34))
    split_tail = lambda lo: (lambda p: np.where((p[..., 0] > .155) == lo, tail(p), 9.))
    P = {"stone": (lambda p: np.maximum(body(p), -china(p)), *whole, .0085, "skin"), "china": (lambda p: np.maximum(body(p), china(p)), *whole, .0085, "skin"), "ear": (lambda p: np.maximum(ears(p), -p[..., 0]), (.0, .76, -.08), (.38, 1.13, .07), .0075, "ear_l"), "ear_c": (lambda p: np.maximum(ears(p), p[..., 0]), (-.38, .76, -.08), (.0, 1.13, .07), .0075, "ear_r"),
         "joint": (joint, *whole, .0060, "skin"), "patch": (spots, *whole, .0070, "skin"), "ink": (dark, *whole, .0070, "skin"), "pad": (pads, (-.41, .59, .28), (-.28, .70, .34), .0042, "arm_r"), "nail": (nails, (-.25, .0, .08), (-.14, .09, .18), .0045, "skin"), "whisker": (whisk, (-.36, .53, .15), (-.15, .67, .26), .0038, "head"),
         "koban": (koban, (-.09, .03, .20), (.15, .35, .36), .0055, "body"), "stamp": (rimk, (-.09, .03, .20), (.15, .35, .37), .0034, "body"), "ribbon": (bow_, (-.11, .38, .13), (.11, .51, .25), .0050, "body"), "tail_a": (split_tail(False), (-.10, .0, -.45), (.19, .22, -.14), .0075, "tail_1"), "tail_b": (split_tail(True), (.12, .08, -.46), (.35, .50, -.26), .0075, "tail_2"),
         "inner": (inner, (-.34, .80, .02), (.34, 1.04, .06), .0055, "ear_"), "collar": (collar, (-.21, .39, -.17), (.21, .50, .25), .006, "body"), "bell": (bell, (-.060, .335, .18), (.060, .455, .31), .004, "body"),
         "carved": (lambda p: np.maximum(carved(p), -china(p) + .012), *whole, .0062, "skin"), "toes": (toes, (.02, .0, .08), (.28, .09, .30), .0045, "skin"), "gold": (lambda p: np.maximum(seams(p), -china(p)), (-.31, .13, .0), (.31, .83, .32), .0055, "skin"), "moss": (lambda p: smax(moss(p), .010 - china(p), .01), (-.25, .22, -.34), (.38, 1.12, .20), .0085, "skin"),
         "stem": (stem, (.03, .85, -.08), (.10, 1.03, .0), .0035, "head"), "petal": (flower(0), (-.01, .95, -.09), (.13, 1.08, .05), .0045, "head"), "pollen": (flower(1), (.03, .985, -.05), (.09, 1.045, .01), .0045, "head"), "nose": (nose, (-.035, .60, .24), (.035, .65, .29), .004, "head")}
    look = dict(eye=(.132, .680, .058, .066), iris=((40, 120, 80), (206, 246, 130)), ink=(62, 54, 60), cheek=(.222, .588, (240, 170, 150)), mouth=(.588, "cat"), grin=.028)
    build("cobblekit", B, P, dict(core=lambda p: np.minimum(torso(p), skull(p)), limbs=limbs, neck=(.42, .54)), (skull, (-.25, .25), (.52, .80), look, "head", .0075))

# ---- Lamperon: a heron that carries a street lamp -----------------------
def lamperon():
    N = [(0, 1.10, .14), (0, 1.27, .235), (0, 1.44, .205), (0, 1.62, .100), (0, 1.76, .060), (0, 1.88, .10)]
    head = lambda p: ell(p, (0, 1.90, .12), (.150, .135, .165))
    neck = lambda p: rope(p, N, [.125, .085, .064, .056, .058, .075], .05)
    torso = lambda p: smin(ell(p, (0, 1.05, -.02), (.215, .200, .310)), cap(p, (0, 1.02, -.20), (0, .93, -.48), .120, .030), .10)
    def body(p): return smin(smin(torso(p), neck(p), .09), smin(head(p), cap(p, (0, 1.95, .0), (0, 2.02, -.17), .060, .008), .05), .05)
    def beak(p):
        up = cap(p, (0, 1.892, .24), (0, 1.845, .60), .046, .008); return smax(up, -(np.abs(p[..., 1] - 1.892 + (p[..., 2] - .24) * .13 + .012) - .0035), .003)
    def wings(p):                                  # folded, with three rows of feathers
        q = sx(p); y, z = turn(q[..., 1] - 1.08, q[..., 2] + .10, -.22); row = np.clip(np.floor((-z + .22) / .17), 0, 3); f = (-z + .22) / .17 - row
        edge = .016 * f + .012 * np.abs(np.sin(y * 34)) * f; return smax(ell(np.stack([q[..., 0], y, z], -1), (.165, 0, -.02), (.085, .165, .40)) - edge, .10 - q[..., 0], .02)
    def tips(p):
        q = sx(p); d = np.full(p.shape[:-1], 9., np.float32)
        for i, (y, z, l) in enumerate(((1.02, -.38, .30), (.96, -.34, .27), (1.07, -.40, .26))): d = np.minimum(d, ell(np.stack([q[..., 0], *turn(q[..., 1] - y, q[..., 2] - z, -.32)], -1), (.155 + .012 * i, 0, -.10), (.020, .045, l)))
        return d
    def plume(p):                                  # a pale bib that ends in long points
        x, y = p[..., 0], p[..., 1]; k = np.abs((x / .046) % 1 - .5) * 2; low = .93 + 7. * x * x + .085 * (1 - k); wide = .022 + .085 * np.clip((1.50 - y) / .30, 0, 1) ** .8
        return smax(smax(body(p) - .013 - .006 * k, np.maximum(np.abs(x) - wide, low - y) * .8, .008), .02 - p[..., 2], .01)
    def legs(p):                                   # cast-iron posts
        q = sx(p); d = cap(q, (.085, .92, -.02), (.090, .06, .0), .0185)
        for y, r in ((.88, .036), (.50, .038), (.47, .030), (.53, .030), (.10, .034)): d = np.minimum(d, L((q - V(.0865 + .0, y, -.01)) * V(1, 1.5, 1)) - r)
        for a in (-.55, 0., .55): d = np.minimum(d, cap(q, (.090, .045, .0), (.090 + .15 * np.sin(a), .018, .15 * np.cos(a)), .020, .012))
        return np.minimum(d, cap(q, (.090, .045, .0), (.090, .018, -.09), .018, .011))
    collar = lambda p: (lambda y, z: np.minimum(np.hypot(np.hypot(p[..., 0], z) - .064, y) - .020, np.hypot(np.hypot(p[..., 0], z) - .064, y - .042) - .014))(*turn(p[..., 1] - 1.655, p[..., 2] - .086, -.42))
    # the lamp: four panes under a pointed roof, standing on the crown
    sq = lambda p, r: np.maximum(np.abs(p[..., 0]), np.abs(p[..., 2] - .06)) - r
    wide = lambda y: .078 + .040 * (y - 2.09) / .20
    def frame(p):
        y = p[..., 1]; d = np.maximum(np.hypot(p[..., 0], p[..., 2] - .06) - .048 - .03 * np.clip((2.04 - y) / .04, 0, 1), np.abs(y - 2.045) - .035); d = np.minimum(d, np.maximum(sq(p, .092), np.abs(y - 2.085) - .012)); d = np.minimum(d, np.maximum(sq(p, .132), np.abs(y - 2.295) - .011))
        q = np.stack([np.abs(p[..., 0]) - wide(y), np.abs(p[..., 2] - .06) - wide(y)], -1); d = np.minimum(d, np.maximum(np.abs(q).max(-1) - .0095, np.abs(y - 2.19) - .11))
        roof = np.maximum(sq(p, .140 * (1 - np.clip((y - 2.305) / .125, 0, 1)) + .012), np.abs(y - 2.362) - .062); d = np.minimum(d, roof); return np.minimum(d, np.minimum(L(p - V(0, 2.440, .06)) - .024, cap(p, (0, 2.45, .06), (0, 2.50, .06), .011, .004)))
    glass = lambda p: np.maximum(sq(p, 0) - wide(p[..., 1]) + .006, np.abs(p[..., 1] - 2.19) - .10)
    flame = lambda p: smin(ell(p, (0, 2.165, .06), (.040, .052, .040)), cap(p, (0, 2.19, .06), (.006, 2.255, .06), .026, .004), .02)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .92, 0)), ("head", 1, (0, 1.70, .08)), ("arm_l", 1, (.13, 1.12, .10)), ("arm_r", 1, (-.13, 1.12, .10)), ("leg_l", 0, (.085, .92, -.02)), ("leg_r", 0, (-.085, .92, -.02)), ("tail_1", 1, (0, 1.02, -.40)), ("lantern", 2, (0, 1.835, .575))]
    # a tail of stained glass, spread like a peacock's, and a small lantern carried in the beak
    FC = V(0, 1.02, -.40); FA = np.linspace(-1.32, 1.32, 9); FL = [.70 + .20 * np.cos(a) for a in FA]
    def pane_(p, i): q = tilt_(p, FC, .20); a = -FA[i]; x, y = q[..., 0] * np.cos(a) + q[..., 1] * np.sin(a), -q[..., 0] * np.sin(a) + q[..., 1] * np.cos(a); u = np.clip((y - .20) / (FL[i] - .20), 0, 1); w = .115 * np.sin(np.pi * u ** 1.5 * .93 + .05) ** .7 + .004; return x, y, np.maximum(np.abs(x) - w, np.maximum(.20 - y, y - FL[i])) * .85, q[..., 2] + .10 * y * y + .012 * (i % 2)
    def leads(p):
        d = np.full(p.shape[:-1], 9., np.float32)
        for i in range(9): x, y, e, z = pane_(p, i); l = FL[i]; d = np.minimum(d, np.minimum(np.maximum(np.minimum(np.abs(e) - .0085, np.maximum(np.minimum(np.abs(np.hypot(x, y - l + .125) - .062) - .0060, np.minimum(np.abs(np.abs(y - l + .30 - np.abs(x) * .7)) - .0055, np.abs(y - l + .42 - np.abs(x) * .7) - .0055)), e)), np.abs(z) - .012), np.maximum(np.abs(x) - .010, np.maximum(np.abs(z) - .012, np.maximum(y - .24, -y)))))
        return np.minimum(d, L((p - FC) * V(1, 1, .9)) - .070)
    def glaze(k):                                  # 0 to 2: three colours of glass, 3: the lit eye of each feather
        def f(p):
            d = np.full(p.shape[:-1], 9., np.float32)
            for i in range(9):
                x, y, e, z = pane_(p, i); l = FL[i]; eye = np.hypot(x, y - l + .125) - .060; v_ = y - l + .30 - np.abs(x) * .7; band = np.where(v_ > 0, 0, np.where(v_ > -.12, 1, 2)); c = (band + i) % 3
                d = np.minimum(d, np.maximum(eye if k == 3 else np.maximum(np.where(c == k, e, np.maximum(e, .004)), -eye), np.abs(z) - .0055))
            return d
        return f
    LC = V(0, 1.655, .575)
    def carry(p):                                  # six-sided, with a post at each corner
        q = p - LC; x, y, z = q[..., 0], q[..., 1], q[..., 2]; six = np.maximum(np.abs(x), np.abs(x) * .5 + np.abs(z) * .866); corner = ((np.arctan2(x, z) / (np.pi / 3) + .5) % 1 - .5) * .055
        return np.minimum.reduce([np.hypot(np.hypot(x, y - .150) - .036, z) - .0075, np.maximum(six - .070 * np.clip((.118 - y) / .055, 0, 1) - .006, np.abs(y - .088) - .030), np.maximum(six - .062, np.abs(y + .078) - .012), np.maximum(np.maximum(np.abs(six - .050) - .006, np.abs(y) - .072), np.abs(corner) - .008), L(q - V(0, -.100, 0)) - .013])
    glow_ = lambda p: ell(p - LC, (0, -.005, 0), (.036, .052, .036))
    F = ((-.17, 1.98, -.10), (.17, 2.52, .22))
    P = {"feather": (body, (-.25, .80, -.54), (.25, 2.07, .36), .0098, "skin"), "beak": (beak, (-.06, 1.82, .20), (.06, 1.96, .63), .0055, "head"), "wing": (wings, (-.28, .84, -.56), (.28, 1.32, .36), .0085, "arm_"), "quill": (tips, (-.21, .68, -.86), (.21, 1.20, -.10), .0075, "arm_"), "plume": (plume, (-.15, .86, .0), (.15, 1.54, .40), .0065, "body"),
         "leg": (legs, (-.25, -.005, -.12), (.25, .96, .18), .0062, "leg_"), "iron": (frame, *F, .0052, "head"), "collar": (collar, (-.09, 1.58, -.02), (.09, 1.76, .19), .005, "skin"), "pane": (glass, *F, .0070, "head"), **{n: (g, (-.98, .80, -.62), (.98, 1.98, .06), h, "tail_1") for n, g, h in (("lead", leads, .0072), ("amber", glaze(0), .0080), ("teal", glaze(1), .0080), ("rose", glaze(2), .0080), ("eyes", glaze(3), .0070))}, "lantern": (carry, (-.09, 1.53, .48), (.09, 1.86, .67), .0045, "lantern"), "wick": (glow_, (-.05, 1.58, .52), (.05, 1.72, .63), .0055, "lantern"), "lamp": (flame, (-.06, 2.09, .0), (.06, 2.28, .12), .0055, "head")}
    look = dict(eye=(.074, 1.925, .036, .044), iris=((150, 84, 20), (255, 224, 110)), ink=(26, 28, 48), lash=2, cheek=(.108, 1.868, (255, 160, 130)), mouth=(1.86, "none"), depth=(.12, .40))
    build("lamperon", B, P, dict(core=lambda v: np.zeros(len(v)), limbs=[], neck=(1.28, 1.72)), (head, (-.135, .135), (1.82, 1.99), look, "head", .003))

# ---- Basinback: an old tortoise with a broken fountain for a shell ------
def basinback():
    C = V(0, 0, -.10); rad = lambda p: np.hypot(p[..., 0], p[..., 2] - C[2]); ang = lambda p: np.arctan2(p[..., 0], p[..., 2] - C[2])
    head = lambda p: smin(ell(p, (0, .50, .72), (.200, .175, .195)), ell(p, (0, .435, .80), (.150, .090, .140)), .05)
    neck = lambda p: cap(p, (0, .34, .34), (0, .47, .66), .150, .115)
    belly = lambda p: smax(ell(p, (0, .34, -.10), (.50, .24, .56)), .10 - p[..., 1], .04)
    fore = lambda p: cap(sx(p), (.38, .30, .26), (.46, .10, .36), .135, .130)
    hind = lambda p: cap(sx(p), (.36, .28, -.46), (.44, .10, -.54), .130, .125)
    def feet(p, d): return smax(d, .004 - p[..., 1], .02)
    tail = lambda p: cap(p, (0, .28, -.60), (0, .16, -.86), .080, .018)
    def skin(p):
        d = smin(smin(head(p), neck(p), .06), belly(p), .06); d = smin(d, feet(p, fore(p)), .04); d = smin(d, feet(p, hind(p)), .04); return smin(d, tail(p), .05)
    def claws(p):
        q = sx(p); d = np.full(p.shape[:-1], 9., np.float32)
        for x, z in ((.46, .36), (.44, -.54)):
            for a in (-.5, 0., .5): d = np.minimum(d, ell(q, (x + .125 * np.sin(a), .035, z + .125 * np.cos(a)), (.030, .032, .034)))
        return d
    beakline = lambda p: ell(p, (0, .455, .925), (.055, .035, .030))
    bite = lambda p, c, r: L(p - V(*c)) - r + .016 * np.sin(p[..., 0] * 37 + 1) * np.sin(p[..., 1] * 41) + .012 * np.sin(p[..., 2] * 53)
    hurt = lambda p: np.minimum(np.minimum(bite(p, (.46, .76, .28), .170), bite(p, (-.60, .74, -.26), .120)), bite(p, (-.20, 1.17, .02), .125))
    def basin(p):
        y, r, a = p[..., 1], rad(p), ang(p); flute = .013 * np.cos(a * 18) * np.clip(1 - np.abs(y - .52) / .12, 0, 1); out = .50 + .115 * np.clip((y - .38) / .26, 0, 1) ** .7
        d = smax(r - out - flute, np.abs(y - .52) - .150, .02); d = smin(d, np.hypot(r - .612, y - .672) - .036, .012); d = smax(d, -np.maximum(r - .545, .555 - y), .012); return smax(d, -hurt(p), .008)
    def column(p):
        y, r, a = p[..., 1], rad(p), ang(p); prof = .085 + .030 * np.cos((y - .55) * 15) + .05 * np.clip((.62 - y) / .08, 0, 1); d = smax(r - prof, np.abs(y - .78) - .26, .01)
        k = np.clip((y - .98) / .13, 0, 1); bowl = smax(r - .10 - .205 * k ** .55 - .008 * np.cos(a * 12) * k, np.abs(y - 1.045) - .065, .01); bowl = smin(bowl, np.hypot(r - .305, y - 1.108) - .021, .008); bowl = smax(bowl, -np.maximum(r - .262, 1.055 - y), .008)
        d = smin(d, smax(bowl, -hurt(p), .008), .02); bud = smin(cap(p, C + V(0, 1.03, 0), C + V(0, 1.18, 0), .040, .032), ell(p, C + V(0, 1.235, 0), (.062, .072, .062)), .02); return smin(d, bud, .015)
    def petals(p):                                 # carved leaves round the foot of the bowl
        a, r = ang(p), rad(p); q = np.abs(((a / (2 * np.pi)) * 9) % 1 - .5) * 2 * np.pi / 9 * r; t = np.clip((p[..., 1] - .66) / .15, 0, 1); return smax(np.abs(r - .100 - .055 * t * t) - .014, np.maximum(q - .036 * np.sqrt(np.clip(1 - t, 0, 1)) , np.abs(p[..., 1] - .735) - .075), .006)
    crack = lambda f: (lambda p: np.maximum(np.abs(f(p)) - .0065, np.where(p[..., 1] < .70, np.minimum(*[np.abs(((ang(p) - a + np.pi) % (2 * np.pi)) - np.pi + .06 * np.sin(p[..., 1] * 46 + a) + .04 * np.sin(p[..., 1] * 21)) * .55 - .0085 * np.clip((p[..., 1] - .36) / .2, 0, 1) for a in (1.75, -.55)]), 9.)))
    lump = lambda p, a: .020 * np.sin(p[..., 0] * 19 + a) * np.sin(p[..., 2] * 23 + 1) + .012 * np.sin(p[..., 0] * 41 + p[..., 2] * 37)
    def moss(p):
        stone = np.minimum(basin(p), column(p)); w = np.minimum(np.minimum(L(p - V(-.42, .70, .24)) - .23, L(p - V(.36, .68, -.46)) - .27), np.minimum(L(p - V(.17, 1.12, -.22)) - .16, L(p - V(-.10, .56, -.42)) - .20))
        return np.maximum(stone - .020 + .004 * np.sin(p[..., 0] * 52) * np.sin(p[..., 1] * 47) * np.sin(p[..., 2] * 50), np.maximum(w + lump(p, 0) * 2, .52 - p[..., 1] + lump(p, 2)))
    def spots(p):                                  # worn, darker scales on the neck and legs
        d = np.full(p.shape[:-1], 9., np.float32); q = sx(p)
        for c, r in (((.52, .24, .33), .050), ((.58, .16, .40), .034), ((.50, .30, .22), .030), ((.49, .22, -.53), .045), ((.54, .14, -.60), .034), ((.13, .41, .46), .030), ((.115, .63, .66), .030), ((.06, .665, .72), .022)): d = np.minimum(d, L(q - V(*c)) - r)
        return np.maximum(np.abs(skin(p)) - .006, d)
    water = lambda p: np.minimum(np.maximum(rad(p) - .550, np.abs(p[..., 1] - .600) - .050), np.maximum(rad(p) - .266, np.abs(p[..., 1] - 1.075) - .022))
    def falls(p):                                  # the fountain runs again once the tortoise is well
        y, r, a = p[..., 1], rad(p), ang(p); d = np.full(p.shape[:-1], 9., np.float32); q = p - C
        for b in np.arange(5) * 2 * np.pi / 5 + .3:
            s = V(np.sin(b), 0, np.cos(b)); pts = [s * .300 + V(0, 1.105, 0), s * .370 + V(0, 1.10, 0), s * .425 + V(0, 1.00, 0), s * .455 + V(0, .82, 0), s * .465 + V(0, .64, 0)]; d = np.minimum(d, rope(q, pts, [.030, .032, .030, .028, .036], .02, 4))
        for b in np.arange(4) * np.pi / 2: s = V(np.sin(b), 0, np.cos(b)); d = np.minimum(d, rope(q, [V(0, 1.29, 0), s * .045 + V(0, 1.38, 0), s * .110 + V(0, 1.36, 0), s * .155 + V(0, 1.24, 0), s * .170 + V(0, 1.09, 0)], [.018, .020, .018, .016, .020], .01, 4))
        return d
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .30, -.10)), ("head", 1, (0, .42, .46)), ("arm_l", 1, (.38, .30, .26)), ("arm_r", 1, (-.38, .30, .26)), ("leg_l", 1, (.36, .28, -.46)), ("leg_r", 1, (-.36, .28, -.46)), ("tail_1", 1, (0, .28, -.60))]
    near = lambda v: (v[:, 1] < .42) * (np.abs(v[:, 0]) > .22) * 1.
    limbs = [("arm_", lambda p: np.minimum(fore(p), claws(p)), .06, lambda v: near(v) * (v[:, 2] > 0)), ("leg_", lambda p: np.minimum(hind(p), claws(p)), .06, lambda v: near(v) * (v[:, 2] < -.2)), ("tail_1", tail, .06, lambda v: (v[:, 2] < -.62) * 1.), ("head", lambda p: np.minimum(head(p), cap(p, (0, .42, .50), (0, .47, .66), .150, .115)), .10, lambda v: (v[:, 2] > .38) * (np.abs(v[:, 0]) < .26) * 1.)]
    S = ((-.68, .34, -.80), (.68, 1.34, .60))
    P = {"skin": (skin, (-.64, -.01, -.90), (.64, .72, .98), .0125, "skin"), "spot": (spots, (-.64, .06, -.72), (.64, .72, .86), .0080, "skin"), "claw": (claws, (-.62, -.002, -.60), (.62, .08, .54), .0070, "skin"), "beak": (beakline, (-.07, .41, .87), (.07, .50, .97), .005, "head"),
         "basin": (basin, *S, .0125, "body"), "column": (column, (-.35, .50, -.45), (.35, 1.33, .25), .0088, "body"), "petal": (petals, (-.22, .64, -.32), (.22, .83, .12), .0055, "body"), "crack": (crack(basin), S[0], (.68, .72, .60), .0080, "body"), "moss": (moss, *S, .0120, "body"),
         "water": (water, (-.60, .53, -.70), (.60, 1.12, .50), .0120, "body"), "falls": (falls, (-.54, .60, -.64), (.54, 1.44, .44), .0085, "body")}
    look = dict(eye=(.112, .535, .046, .052), iris=((60, 110, 120), (190, 240, 214)), ink=(52, 48, 52), lid=((112, 150, 128, 255), .12), tilt=-.012, cheek=(.150, .450, (242, 160, 140)), mouth=(.408, "wide"), grin=.036, depth=(.72, 1.05))
    build("basinback", B, P, dict(core=lambda p: np.minimum(belly(p), neck(p)), limbs=limbs, neck=(9., 10.)), (head, (-.180, .180), (.365, .630), look, "head", .004))

if __name__ == "__main__":
    for n in sys.argv[1:] or ("cobblekit", "lamperon", "basinback"): globals()[n]()

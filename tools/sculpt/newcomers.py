"""Sculpts Brollibat, Cobblekit, Lamperon and Basinback into godot/showcase/<name>.glb with a face sheet each.
Usage: python tools/sculpt/newcomers.py [name ...]
"""
from monsters import *

def smooth(pts, n=5):
    """More points along a curve through the given ones."""
    P = np.array(pts, np.float32); Q = np.concatenate([[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]); out = []
    for i in range(1, len(Q) - 2):
        for t in np.arange(n) / n: a, b, c, d = Q[i - 1:i + 3]; out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - 3 * c + d - a) * t ** 3))
    return [tuple(map(float, q)) for q in out + [P[-1]]]
def rope(p, pts, radii, k=.03, n=5): q = smooth(pts, n); return chain(p, q, np.interp(np.linspace(0, 1, len(q)), np.linspace(0, 1, len(radii)), radii).tolist(), k)

# ---- Brollibat: a bat whose wings are a torn umbrella -------------------
def brollibat():
    head = lambda p: smin(ell(p, (0, .82, .03), (.250, .215, .220)), ell(sx(p), (.13, .755, .10), (.105, .080, .095)), .05)
    def fur(p):
        d = head(p); a = np.arctan2(p[..., 0], p[..., 2])
        return smin(d, cap(p, (0, 1.00, .10), (.03, 1.075, .155), .040, .008), .04) - .004 * np.sin(a * 14) * np.clip((.74 - p[..., 1]) * 8, 0, 1)
    def ears(p):
        q = sx(p) - V(.205, .985, -.01); x, y = turn(q[..., 0], q[..., 1], -.42); k = np.clip((y + .10) / .40, 0, 1); w = .118 * (1 - k ** 1.7)
        return smax(np.maximum(np.abs(x) - w, np.abs(y - .10) - .20) * .8, np.abs(q[..., 2] + 1.6 * x * x - .012) - .024 * (1 - .5 * k), .022)
    def inner(p):
        q = sx(p) - V(.205, .985, -.01); x, y = turn(q[..., 0], q[..., 1], -.42); k = np.clip((y + .06) / .31, 0, 1)
        return smax(np.maximum(np.abs(x) - .076 * (1 - k ** 1.6), np.abs(y - .095) - .155) * .8, np.abs(q[..., 2] + 1.6 * x * x - .022) - .022 * (1 - .4 * k), .012)
    def torso(p):
        q = p - V(0, .53, 0); a = np.arctan2(q[..., 0], q[..., 2]); return ell(p, (0, .53, 0), (.165, .185, .150)) - .006 * np.abs(np.sin(a * 6 + q[..., 1] * 9))
    ruff = lambda p: (lambda q, a: np.hypot(np.hypot(q[..., 0], q[..., 2]) - .135 - .020 * np.abs(np.sin(a * 5.5)), q[..., 1] + .020 * np.abs(np.sin(a * 5.5))) - .046)(p - V(0, .665, .02), np.arctan2(p[..., 0], p[..., 2] - .02))
    feet = lambda p: np.minimum(cap(sx(p), (.070, .40, .04), (.075, .345, .075), .038, .034), np.minimum(cap(sx(p), (.055, .335, .09), (.050, .300, .125), .016, .006), cap(sx(p), (.095, .335, .09), (.100, .300, .125), .016, .006)))
    A0, A1, N = 1.02, -.80, 4                       # the fan of each wing: from up to down, in four panels
    def fan(p):
        q = sx(p); x, y = q[..., 0] - .10, q[..., 1] - .64; r = np.hypot(x, y); a = np.arctan2(y, x); k = (A0 - a) / (A0 - A1) * N; f = k - np.floor(k)
        rim = .80 * (1 - .20 * np.sin(np.pi * np.clip(f, 0, 1)) ** .8) * (1 - .10 * np.clip(k / N, 0, 1))
        z = p[..., 2] + .06 + .30 * r * r - .035 * np.sin(np.pi * f)      # every panel bellies out a little between its ribs
        return r, rim, k, z
    def panel(odd):
        def f(p):
            r, rim, k, z = fan(p); d = np.maximum(np.maximum(r - rim, .05 - r), np.maximum(-k, k - N) * .32 * np.maximum(r, .1))
            i = np.clip(np.floor(k), 0, N - 1); g = np.abs(k - i - .5) - .5; other = np.where(i % 2 == odd, g, -g) * .45 * np.maximum(r, .05) * 1.0
            tear = np.maximum(np.abs(k - 2.55) * .45 * np.maximum(r, .1) - .10 * (r - .50), .50 - r)      # a rip in the third panel of the left wing
            tear = np.where(p[..., 0] > 0, tear, 9.); return smax(np.maximum(np.maximum(d, other), -tear), np.abs(z) - .0095, .005)
        return f
    def hem(p):
        r, rim, k, z = fan(p); return np.maximum(np.maximum(np.abs(r - rim + .030) - .010, np.maximum(-k, k - N) * .32 * np.maximum(r, .1)), np.maximum(np.abs(z) - .0135, -np.where(p[..., 0] > 0, np.maximum(np.abs(k - 2.55) * .45 * r - .10 * (r - .50), .50 - r), 9.)))
    def patch_(p):                                 # sewn cloth on the right wing
        r, rim, k, z = fan(p); u, v = (k - 1.5) * .26, r - .47; return np.maximum(np.where(p[..., 0] < 0, np.maximum(np.abs(u + v * .25), np.abs(v - u * .25)) - .068, 9.), np.abs(z) - .0140)
    def ribs(p):
        q = sx(p); d = np.full(p.shape[:-1], 9., np.float32)
        for i in range(N + 1):
            a = A0 - (A0 - A1) * i / N; R = .82 * (1 - .10 * i / N); pts = []
            for t in np.linspace(0, 1, 7): r = R * t; pts.append((.10 + r * np.cos(a), .64 + r * np.sin(a), -.06 - .30 * r * r + .012))
            for u, v in zip(pts, pts[1:]): d = np.minimum(d, cap(q, u, v, .0105))
            d = np.minimum(d, L(q - V(*pts[-1])) - .020)
        return d
    H = [(0, .44, -.08), (0, .30, -.13), (0, .13, -.14), (0, .055, -.09), (0, .050, -.01), (0, .105, .04)]
    handle = lambda p: rope(p, H, [.034, .031, .031, .033, .033, .028], .02)
    band = lambda p: np.minimum(cap(p, (0, .305, -.129), (0, .270, -.132), .038), L(p - V(0, .118, .046)) - .034)
    def cap_(p):                                   # the top of the umbrella, worn as a hat
        q = p - V(0, .985, -.035); a = np.arctan2(q[..., 0], q[..., 2]); r = np.hypot(q[..., 0], q[..., 2]); f = np.abs(np.sin(a * 3)); R = .165 + .016 * f
        return smax(np.abs(q[..., 1] - .085 + .62 * r ** 1.25 + .012 * f * (r / .16) ** 2) * .85 - .012, r - R, .008)
    tip = lambda p: np.minimum(cap(p, (0, 1.06, -.035), (0, 1.155, -.035), .017, .011), L(p - V(0, 1.075, -.035)) - .027)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .50, 0)), ("head", 1, (0, .69, 0)), ("wing_l", 1, (.10, .64, -.06)), ("wing_r", 1, (-.10, .64, -.06)), ("ear_l", 2, (.20, .93, -.01)), ("ear_r", 2, (-.20, .93, -.01)), ("tail", 1, (0, .44, -.08)), ("leg_l", 1, (.07, .40, .04)), ("leg_r", 1, (-.07, .40, .04))]
    W = ((-.96, .02, -.34), (.96, 1.40, .05))
    P = {"fur": (fur, (-.32, .58, -.24), (.32, 1.11, .31), .009, "head"), "ear": (ears, (-.46, .82, -.12), (.46, 1.34, .08), .0075, "ear_"), "inner": (inner, (-.44, .86, -.08), (.44, 1.30, .08), .006, "ear_"), "torso": (torso, (-.20, .32, -.18), (.20, .74, .18), .009, "body"),
         "ruff": (ruff, (-.23, .58, -.19), (.23, .74, .23), .0075, "body"), "feet": (feet, (-.14, .28, -.02), (.14, .45, .15), .0055, "leg_"), "panel_a": (panel(0), *W, .0095, "wing_"), "panel_b": (panel(1), *W, .0095, "wing_"), "hem": (hem, *W, .0080, "wing_"), "patch": (patch_, *W, .0080, "wing_"), "rib": (ribs, *W, .0075, "wing_"),
         "handle": (handle, (-.05, .0, -.19), (.05, .50, .09), .0065, "tail"), "band": (band, (-.05, .06, -.18), (.05, .36, .10), .0055, "tail"), "hat": (cap_, (-.21, .90, -.24), (.21, 1.11, .17), .0068, "head"), "tip": (tip, (-.04, 1.03, -.08), (.04, 1.18, .02), .005, "head")}
    look = dict(eye=(.112, .815, .062, .076), iris=((30, 80, 130), (120, 236, 226)), ink=(34, 30, 58), lash=1, cheek=(.190, .735, (255, 146, 158)), mouth=(.740, "cat"), fang=(-.022, .022), grin=.034)
    build("brollibat", B, P, dict(core=lambda v: np.zeros(len(v)), limbs=[], neck=(.6, .7)), (head, (-.235, .235), (.665, .935), look, "head", .004))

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
    arms = lambda p: smin(cap(sx(p), (.105, .33, .12), (.115, .08, .175), .062, .062), block(sx(p), (.115, .050, .190), (.068, .050, .085), .036), .03)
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
    bell = lambda p: np.maximum(L(p - V(0, .405, .225)) - .034, -(np.maximum(np.abs(p[..., 1] - .393) - .0045, .215 - p[..., 2])))
    stem = lambda p: chain(p, [(.060, .870, -.05), (.070, .945, -.045), (.060, 1.005, -.03)], [.008, .007, .006])
    def flower(k):
        def f(p):
            q = p - V(.060, 1.015, -.022); y, z = turn(q[..., 1], q[..., 2], .9); r = np.hypot(q[..., 0], z); a = np.arctan2(z, q[..., 0])
            return L(q) - .017 if k else smax(r - .034 - .016 * np.cos(a * 5), np.abs(y - r * .2) - .008, .006)
        return f
    nose = lambda p: ell(p, (0, .625, .265), (.026, .018, .016))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .08, 0)), ("head", 1, (0, .47, .02)), ("arm_l", 1, (.105, .33, .12)), ("arm_r", 1, (-.105, .33, .12)), ("leg_l", 0, (.18, .16, -.04)), ("leg_r", 0, (-.18, .16, -.04)), ("tail_1", 1, (0, .10, -.22)), ("tail_2", 7, (.18, .16, -.36)), ("ear_l", 2, (.19, .85, 0)), ("ear_r", 2, (-.19, .85, 0))]
    limbs = [("arm_", arms, .03, lambda v: (v[:, 2] > .04) * (v[:, 1] < .40) * 1.), ("leg_", legs, .03, lambda v: (v[:, 1] < .30) * (np.abs(v[:, 0]) > .1) * 1.)]
    whole = ((-.34, -.01, -.29), (.34, .92, .31))
    split_tail = lambda lo: (lambda p: np.where((p[..., 0] > .155) == lo, tail(p), 9.))
    P = {"stone": (body, *whole, .0095, "skin"), "ear": (ears, (-.38, .76, -.08), (.38, 1.13, .07), .0075, "ear_"), "tail_a": (split_tail(False), (-.10, .0, -.45), (.19, .22, -.14), .0075, "tail_1"), "tail_b": (split_tail(True), (.12, .08, -.46), (.35, .50, -.26), .0075, "tail_2"),
         "inner": (inner, (-.34, .80, .02), (.34, 1.04, .06), .0055, "ear_"), "collar": (collar, (-.21, .39, -.17), (.21, .50, .25), .006, "body"), "bell": (bell, (-.045, .36, .18), (.045, .45, .27), .004, "body"),
         "carved": (carved, *whole, .0062, "skin"), "toes": (toes, (-.28, .0, .08), (.28, .09, .30), .0045, "skin"), "gold": (seams, (-.31, .13, .0), (.31, .83, .32), .0055, "skin"), "moss": (moss, (-.25, .22, -.34), (.38, 1.12, .20), .0085, "skin"),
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
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .92, 0)), ("head", 1, (0, 1.70, .08)), ("arm_l", 1, (.13, 1.12, .10)), ("arm_r", 1, (-.13, 1.12, .10)), ("leg_l", 0, (.085, .92, -.02)), ("leg_r", 0, (-.085, .92, -.02))]
    F = ((-.17, 1.98, -.10), (.17, 2.52, .22))
    P = {"feather": (body, (-.25, .80, -.54), (.25, 2.07, .36), .0098, "skin"), "beak": (beak, (-.06, 1.82, .20), (.06, 1.96, .63), .0055, "head"), "wing": (wings, (-.28, .84, -.56), (.28, 1.32, .36), .0085, "arm_"), "quill": (tips, (-.21, .68, -.86), (.21, 1.20, -.10), .0075, "arm_"), "plume": (plume, (-.15, .86, .0), (.15, 1.54, .40), .0065, "body"),
         "leg": (legs, (-.25, -.005, -.12), (.25, .96, .18), .0062, "leg_"), "iron": (frame, *F, .0052, "head"), "collar": (collar, (-.09, 1.58, -.02), (.09, 1.76, .19), .005, "skin"), "pane": (glass, *F, .0070, "head"), "lamp": (flame, (-.06, 2.09, .0), (.06, 2.28, .12), .0055, "head")}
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
    for n in sys.argv[1:] or ("brollibat", "cobblekit", "lamperon", "basinback"): globals()[n]()

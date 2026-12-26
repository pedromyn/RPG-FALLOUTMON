"""Sculpts Kilnip, a pup of charcoal that sleeps in the pot it was fired in, and Delfang, a hound of mended porcelain.
Both come from one hound and go to godot/showcase/<name>.glb with a face sheet each.
Usage: python tools/sculpt/kilnip.py [name ...]
"""
from ruined import crackle, rough
from seaside import *

EMBER = ((190, 40, 20), (255, 214, 80))
def locks(L_, k=.012):
    """Flames: each is (root, middle, tip, thickness)."""
    def f(p):
        d = FAR(p)
        for a, b, c, w in L_:
            m = (V(*a) + V(*c)) / 2; r = np.linalg.norm(V(*a) - V(*c)) / 2 + np.linalg.norm(V(*b) - m) * .6 + w + .04; near = L(p - m) < r
            if near.any(): d = np.where(near, smin(d, chain(p, smooth([a, b, c], 4), np.interp(np.linspace(0, 1, 9), [0, .35, 1], [w * .85, w, .004]).tolist(), .008), k), d)
        return d
    return f
def limbs_skin(core, limbs, neck, tail=None):
    """Weights: limbs (left and right by side) near their shape, then a tail behind z, then the head above the neck."""
    def f(v):
        rest = np.ones(len(v), np.float32); out = {}; c = core(v); side = ss(-.02, .02, v[:, 0])
        for n, g, k, mask in limbs: a = rest * np.clip(.5 + (c - g(v) - k * .3) / k, 0, 1) * mask(v); out[n + "l"] = a * side; out[n + "r"] = a * (1 - side); rest = rest - a
        if tail: a = rest * np.clip((tail[1] - v[:, 2]) / (tail[1] - tail[2]), 0, 1); out[tail[0]] = a; rest = rest - a
        h = ss(*neck, v[:, 1]); out["head"] = rest * h; out["body"] = rest * (1 - h); return out
    return f

# ---- The hound: charcoal, with a clay mask and a mane that burns --------
def hound(name, change=None, warp=None):
    """change gets the shapes the hound is made of, and returns the parts to replace (None takes one away) and what differs in the face."""
    head = lambda p: smin(smin(ell(p, (0, .930, .330), (.200, .175, .185)), ell(p, (0, .870, .510), (.100, .078, .125)), .06), ell(sx(p), (.095, .865, .400), (.090, .075, .090)), .05)
    torso = lambda p: smin(smin(ell(p, (0, .590, .130), (.195, .215, .200)), ell(p, (0, .600, -.260), (.150, .155, .180)), .12), smin(cap(p, (0, .60, .10), (0, .60, -.26), .140), cap(p, (0, .66, .16), (0, .88, .26), .145, .125), .06), .08)
    fore = lambda p: smin(chain(sx(p), [(.130, .60, .150), (.150, .36, .120), (.148, .08, .170)], [.092, .062, .058], .03), ell(sx(p), (.148, .050, .205), (.072, .050, .095)), .03)
    hind = lambda p: smin(smin(ell(tilt(sx(p), (.130, .470, -.290), -.30), (0, 0, 0), (.080, .165, .125)), chain(sx(p), [(.140, .38, -.27), (.150, .235, -.425), (.148, .08, -.345)], [.075, .052, .050], .03), .04), ell(sx(p), (.148, .048, -.310), (.068, .048, .090)), .03)
    ears = lambda p: (lambda q: smax(np.maximum(np.hypot(q[..., 0], q[..., 2] * 1.5) - .078 * np.clip(1 - q[..., 1] / .300, 0, 1) ** .8, -q[..., 1] - .04), -ell(q, (0, .070, .060), (.038, .130, .040)), .01) * .85)(tilt(sx(p), (.120, 1.045, .290), -.12, .30))
    core = lambda p: smin(torso(p), head(p), .06); base = lambda p: smin(smin(smin(core(p), fore(p), .06), hind(p), .06), ears(p), .03); web = crackle(18, 90, (-.25, .0, -.50), (.25, .85, .40), .0058)
    veins = lambda p: np.maximum(web(p), -.034 - .030 * np.sin(p[..., 2] * 13 + p[..., 1] * 9) * np.sin(p[..., 1] * 12 + 2) - .018 * np.abs(p[..., 1] - .4) + np.where(p[..., 1] > .80, 9., 0) + .030)
    coal = lambda p: smax(base(p) + rough(p, .0025, 1.2), -np.maximum(web(p), np.where(p[..., 1] > .80, 9., -.02)), .004); hot = lambda p: np.maximum(base(p) + .010, np.where(p[..., 1] > .80, 9., -1.))
    # the mask: a fired clay face, broken at one corner and mended
    edge_ = lambda p: np.maximum.reduce([.862 - .16 * np.abs(p[..., 0]) - p[..., 1] + .30 * np.clip(p[..., 2] - .47, 0, 1), np.abs(p[..., 0]) - .180, .300 - p[..., 2]]); chip = lambda p: (L(p - V(.150, 1.080, .420)) - .070 + rough(p, .010, 1.5))
    mask = lambda p: smax(smax(np.abs(head(p) - .010) - .015, edge_(p), .012), -chip(p), .005); patt = lambda p: np.maximum(np.abs(mask(p)) - .0045, np.minimum.reduce([np.maximum(np.abs(np.abs(p[..., 0]) - .022 - .25 * np.clip(p[..., 1] - 1.0, 0, 1)) - .0075, np.abs(p[..., 1] - 1.015) - .065), np.maximum(np.abs(np.hypot(np.abs(p[..., 0]) - .100, p[..., 1] - .960) - .086) - .0065, p[..., 1] - .925)]))
    horns = lambda p: rope(sx(p), [(.055, 1.090, .400), (.075, 1.170, .410), (.070, 1.235, .455)], [.030, .022, .004], .006, 4)
    nose = lambda p: ell(p, (0, .915, .630), (.036, .025, .022)); fang = lambda p: cap(sx(p), (.052, .845, .585), (.054, .790, .590), .017, .003)
    claw = lambda p: np.minimum.reduce([cap(sx(p), (x + dx, .034, z), (x + dx * 1.2, .012, z + .052), .019, .003) for x, z in ((.148, .275), (.148, -.245)) for dx in (-.040, 0, .040)])
    rng = np.random.default_rng(2); F = []
    for ring_, (c, r, n, l, w) in enumerate((((0, .930, .215), .175, 13, .27, .062), ((0, .830, .110), .195, 13, .30, .066), ((0, .740, .000), .150, 9, .26, .056))):
        for i in range(n):
            a = np.pi * (-.80 + 1.60 * i / (n - 1)); o = V(np.sin(a), np.cos(a), 0); s = V(*c) + o * r; g = o * .62 + V(0, .42, -.72); k = l * rng.uniform(.8, 1.2); F.append((tuple(s), tuple(s + g * k * .55 - V(0, .03, 0)), tuple(s + g * k + V(0, .07, 0)), w))
    TL = [((0, .68, -.40), (0, .80, -.62), (0, 1.12, -.60), .085), ((0, .72, -.46), (.02, .74, -.74), (.05, 1.00, -.86), .080), ((0, .68, -.44), (-.05, .66, -.70), (-.07, .84, -.92), .066), ((.0, .74, -.45), (.07, .90, -.60), (.13, 1.12, -.68), .058), ((0, .74, -.45), (-.08, .88, -.58), (-.15, 1.08, -.62), .055)]
    FT = [((m * .185, .10 + .03 * i, z - .02 - .02 * i), (m * .230, .18 + .03 * i, z - .075), (m * .225, .28 + .05 * i, z - .115), .030) for m in (-1, 1) for z in (.165, -.345) for i in range(2)]
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .56, 0)), ("head", 1, (0, .84, .22)), ("leg_l", 0, (.14, .54, 0)), ("leg_r", 0, (-.14, .54, 0)), ("tail_1", 1, (0, .68, -.42)), ("ear_l", 2, (.12, 1.05, .29)), ("ear_r", 2, (-.12, 1.05, .29))]
    def skin(v): h = ss(.72, .90, v[:, 1] + .35 * (v[:, 2] - .15)) * (v[:, 2] > -.02); l = np.clip((.46 - v[:, 1]) / .14, 0, 1) * (1 - h); s = ss(-.02, .02, v[:, 0]); s = np.where(v[:, 2] > -.06, s, 1 - s); return {"head": h, "leg_l": l * s, "leg_r": l * (1 - s), "body": 1 - h - l}
    P = {"coal": (coal, (-.28, -.01, -.52), (.28, 1.38, .66), .0085, skin), "ember": (hot, (-.27, .0, -.51), (.27, .82, .42), .0110, skin), "shard": (mask, (-.21, .80, .28), (.21, 1.14, .67), .0062, "head"), "pattern": (patt, (-.21, .82, .28), (.21, 1.12, .67), .0050, "head"), "horn": (horns, (-.11, 1.05, .37), (.11, 1.25, .48), .0052, "head"), "nose": (nose, (-.05, .88, .60), (.05, .95, .66), .0042, "head"), "cream": (fang, (-.08, .78, .56), (.08, .87, .61), .0042, "head"), "claw": (claw, (-.22, .0, -.26), (.22, .06, .34), .0048, skin),
         "blaze": (locks(F), (-.52, .50, -.38), (.52, 1.50, .30), .0095, lambda v: (lambda h: {"head": h, "body": 1 - h})(ss(.02, .16, v[:, 2]))), "blaze_b": (locks(TL), (-.24, .58, -1.0), (.24, 1.16, -.34), .0088, "tail_1"), "blaze_c": (locks(FT), (-.27, .06, -.50), (.27, .36, .20), .0070, skin)}
    look = dict(eye=(.092, .960, .042, .050), iris=EMBER, ink=(44, 18, 20), mouth=(.85, "none"), depth=(.30, .70))
    on, area = (lambda p: head(p) - .025), ((-.150, .150), (.895, 1.030))
    if change:
        new, diff = change(dict(head=head, mask=mask, ears=ears, core=core, limbs=lambda p: np.minimum(fore(p), hind(p)), base=base, web=web, coal=coal, F=F, TL=TL, skin=skin, P=P))
        P = {k: v for k, v in {**P, **new}.items() if v}; on, area = diff.pop("on", on), diff.pop("patch", area); look.update(diff)
    if name: make(name, B, P, (on, *area, look, "head", .003), warp=warp)
def grown(legs=0., head=1., neck=0.):
    """A warp: longer or shorter legs, a bigger or smaller head, and a longer neck."""
    H = V(0, .84, .22); alone = ("shard", "pattern", "horn", "nose", "cream", "cream_b", "face", "head", "ear_l", "ear_r", "pot", "pot_b", "pot_c", "pattern_b", "blaze_h", "ember_b")
    def f(v, part):
        y = v[:, 1].copy(); k = np.ones(len(v), np.float32) if part in alone else ss(.70, .86, y + .35 * (v[:, 2] - .15)) * ss(-.06, .10, v[:, 2])
        v = v + (v - H) * ((head - 1) * k)[:, None] + V(0, 1, .45)[None] * (neck * k)[:, None]
        v[:, 1] += np.interp(y, [.09, .44], [0, legs]); return v.astype(np.float32)
    return f

# ---- Delfang: fired porcelain, mended with gold, burning blue -----------------
def delfang():
    def change(h):
        base, mask, skin = h["base"], h["mask"], h["skin"]; swirl = lambda x, y: (lambda r, a: np.maximum(np.abs(((r - .0085 * a) / .0534 + .5) % 1 - .5) * .0534 - .0075, r - .100))(np.hypot(x, y), np.arctan2(y, x))
        blue = lambda p: np.maximum(np.maximum(np.abs(base(p)) - .0055, np.minimum(swirl(p[..., 2] + .290, p[..., 1] - .520), swirl(p[..., 2] - .160, p[..., 1] - .600))), .10 - np.abs(p[..., 0]))
        socks = lambda p: np.maximum(np.abs(base(p)) - .0055, np.minimum(np.abs(p[..., 1] - .135) - .012, np.abs(p[..., 1] - .175) - .005))
        flick = lambda p: np.maximum(np.abs(mask(p)) - .0045, np.minimum.reduce([L((p - V(0, 1.030, .47)) * V(1, .55, .2)) - .017, np.maximum(np.abs(np.hypot(np.abs(p[..., 0]) - .100, p[..., 1] - .960) - .090) - .0070, p[..., 1] - .935), np.maximum(np.abs(np.hypot(np.abs(p[..., 0]) - .062, p[..., 1] - 1.045) - .026) - .0055, .030 - np.abs(p[..., 0]))]))
        gold = lambda p: np.maximum(np.abs(base(p)) - .004, np.maximum(h["web"](p) + .001, .35 * np.clip(p[..., 1] - .74 - .02 * np.sin(p[..., 0] * 20), 0, 1) - .010 + .03 * np.sin(p[..., 2] * 8 + p[..., 1] * 5 + p[..., 0] * 6)))
        T = [((0, .68, -.40), (m * .10, .74, -.64), (m * .30, 1.10 + .10 * (m == 0), -.74), .078) for m in (-1, 0, 1)] + [((0, .70, -.42), (m * .05, .84, -.62), (m * .15, 1.22, -.66), .055) for m in (-1, 1)]; G = ((-.27, .0, -.51), (.27, .84, .42))
        return {"coal": (base, *h["P"]["coal"][1:]), "ember": None, "gold": (gold, *G, .0056, skin), "pattern_c": (blue, *G, .0056, skin), "pattern_d": (socks, (-.25, .10, -.50), (.25, .20, .30), .0052, skin), "pattern": (flick, *h["P"]["pattern"][1:]), "blaze_b": (locks(T), (-.44, .58, -.94), (.44, 1.36, -.34), .0090, "tail_1")}, dict(iris=((24, 78, 200), (150, 240, 255)), ink=(20, 26, 66))
    hound("delfang", change, grown(legs=.10, neck=.03))

# ---- Kilnip: a pup that sleeps in the pot it was fired in --------------------
def kilnip():
    def change(h):
        f = h["head"]; C = V(0, 1.060, .270); q_ = lambda p: tilt(p, C, -.22, .10); prof = lambda y: np.interp(y, [-.07, 0, .10, .18, .215, .25], [.200, .222, .205, .150, .140, .168]).astype(np.float32); an = lambda q: np.arctan2(q[..., 0], q[..., 2]); d = lambda q: (np.hypot(q[..., 0], q[..., 2]) - prof(q[..., 1])) * .85
        low = lambda q: -.030 + .022 * np.abs(((an(q) * 5 / np.pi + .3) % 1) * 2 - 1) - .030 * np.clip(-np.cos(an(q)), 0, 1); bite = lambda q: L(q - V(.150, .245, .085)) - .078 + rough(q, .010, 1.4); seam = crackle(5, 16, (-.24, -.06, -.24), (.24, .26, .24), .0050); crack = lambda q: np.maximum(seam(q), np.sin(an(q) * 2 + 2) * .06 - .02)
        pot = lambda p: (lambda q: smax(smax(smax(np.abs(d(q) + .012) - .014, np.maximum(low(q) - q[..., 1], q[..., 1] - .245), .006), -bite(q), .004), -crack(q), .003))(q_(p)); cuts = lambda q: np.maximum(.004 - bite(q), .004 - crack(q))
        glaze = lambda p: (lambda q: smax(np.abs(d(q) - .004) - .008, np.maximum(np.maximum(.120 - .030 * np.sin(an(q) * 4 + 1) - .022 * np.sin(an(q) * 7) - q[..., 1], q[..., 1] - .250), cuts(q)), .006))(q_(p)); patt = lambda p: (lambda q: np.maximum(np.maximum(np.abs(d(q) - .002) - .0055, cuts(q)), np.minimum(np.abs(q[..., 1] - .020) - .006, np.abs(q[..., 1] - .055 - .014 * (np.abs(((an(q) * 9 / np.pi) % 1) - .5) * 4 - 1)) - .006)))(q_(p))
        out = lambda a, r, y: tuple(map(float, C + V(r * np.sin(a), y, r * np.cos(a) - .22 * y))); fire = [(out(a, .05, .14), out(a, .10, .30), out(a + .3, .11 + .03 * (i % 2), .44 + .07 * (i % 3)), .056) for i, a in enumerate(np.linspace(0, 2 * np.pi, 8)[:-1])] + [(out(0, 0, .14), out(0, .0, .36), out(1, .03, .62), .080)]
        flop = lambda p: (lambda q: smax(ell(q, (.085, -.045, 0), (.115, .062, .045)), -ell(q, (.090, -.050, .040), (.085, .038, .022)), .006))(tilt(sx(p), (.170, .985, .290), 0, -.75))
        body = lambda p: smin(smin(f(p), smin(h["core"](p), h["limbs"](p), .06), .03), flop(p), .02); cut = lambda p: np.where(p[..., 1] > .80, 9., -.02)
        M = [((.150 * np.sin(a), .770 + .05 * np.cos(a), .10 + .14 * np.cos(a)), (.235 * np.sin(a), .735, .08 + .20 * np.cos(a)), (.300 * np.sin(a), .770 + .05 * (i % 2), .02 + .22 * np.cos(a)), .052) for i, a in enumerate(np.linspace(0, 2 * np.pi, 14)[:-1])]
        T = [((0, .66, -.38), (0, .78, -.60), (0, 1.00, -.52), .078), ((0, .68, -.40), (.05, .72, -.64), (.08, .93, -.64), .058), ((0, .68, -.40), (-.05, .70, -.62), (-.09, .88, -.60), .054)]
        muzzle = lambda p: np.maximum(np.abs(body(p)) - .0060, np.maximum.reduce([ell(p, (0, .845, .54), (.105, .070, .17)), .40 - p[..., 2]])); brows = lambda p: np.maximum(np.abs(body(p)) - .0060, np.maximum(L((sx(p) - V(.066, 1.012, 0)) * V(1, 1.3, 0)) - .017, .30 - p[..., 2])); O = ((-.27, .96, -.02), (.27, 1.35, .53))
        return {"coal": (lambda p: smax(body(p) + rough(p, .0025, 1.2), -np.maximum(h["web"](p), cut(p)), .004), (-.36, -.01, -.52), (.36, 1.14, .66), .0085, h["skin"]), "shard": None, "horn": None, "pattern": None, "blaze_c": None, "cream_b": (lambda p: np.minimum(muzzle(p), brows(p)), (-.12, .76, .28), (.12, 1.04, .68), .0052, "head"),
                "pot": (pot, *O, .0066, "head"), "pot_b": (glaze, *O, .0062, "head"), "pot_c": (patt, *O, .0050, "head"), "blaze_h": (locks(fire, .02), (-.24, 1.10, -.10), (.24, 1.75, .50), .0088, "head"), "blaze": (locks(M, .02), (-.36, .60, -.26), (.36, .92, .40), .0085, "body"), "blaze_b": (locks(T, .02), (-.18, .56, -.76), (.18, 1.05, -.30), .0085, "tail_1")}, dict(eye=(.098, .952, .052, .058), cheek=(.155, .892, (255, 120, 80)), ink=(255, 150, 60), on=body, patch=((-.185, .185), (.868, 1.022)))
    hound("kilnip", change, grown(legs=-.15, head=1.26, neck=-.02))

if __name__ == "__main__":
    for n in sys.argv[1:] or ("kilnip", "delfang"): globals()[n]()

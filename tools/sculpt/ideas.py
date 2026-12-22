"""Design ideas for Kilnip, for myn to choose from: the ember hound and its variations. Each is a real model in godot/showcase/<name>.glb with a face sheet.
Delete the ones that are not chosen, and this file once the choice is built into Kilnip's own script.
Usage: python tools/sculpt/ideas.py [name ...]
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
def kilnip_hound(): hound("kilnip_hound")

def grown(legs=0., head=1., neck=0.):
    """A warp: longer or shorter legs, a bigger or smaller head, and a longer neck."""
    H = V(0, .84, .22); alone = ("shard", "pattern", "horn", "nose", "cream", "cream_b", "face", "head", "ear_l", "ear_r", "pot", "pot_b", "pot_c", "pattern_b", "blaze_h", "ember_b")
    def f(v, part):
        y = v[:, 1].copy(); k = np.ones(len(v), np.float32) if part in alone else ss(.70, .86, y + .35 * (v[:, 2] - .15)) * ss(-.06, .10, v[:, 2])
        v = v + (v - H) * ((head - 1) * k)[:, None] + V(0, 1, .45)[None] * (neck * k)[:, None]
        v[:, 1] += np.interp(y, [.09, .44], [0, legs]); return v.astype(np.float32)
    return f

# ---- 1: fired porcelain, mended with gold, burning blue -----------------
def kilnip_porcelain():
    def change(h):
        base, mask, skin = h["base"], h["mask"], h["skin"]; swirl = lambda x, y: (lambda r, a: np.maximum(np.abs(((r - .0085 * a) / .0534 + .5) % 1 - .5) * .0534 - .0075, r - .100))(np.hypot(x, y), np.arctan2(y, x))
        blue = lambda p: np.maximum(np.maximum(np.abs(base(p)) - .0055, np.minimum(swirl(p[..., 2] + .290, p[..., 1] - .520), swirl(p[..., 2] - .160, p[..., 1] - .600))), .10 - np.abs(p[..., 0]))
        socks = lambda p: np.maximum(np.abs(base(p)) - .0055, np.minimum(np.abs(p[..., 1] - .135) - .012, np.abs(p[..., 1] - .175) - .005))
        flick = lambda p: np.maximum(np.abs(mask(p)) - .0045, np.minimum.reduce([L((p - V(0, 1.030, .47)) * V(1, .55, .2)) - .017, np.maximum(np.abs(np.hypot(np.abs(p[..., 0]) - .100, p[..., 1] - .960) - .090) - .0070, p[..., 1] - .935), np.maximum(np.abs(np.hypot(np.abs(p[..., 0]) - .062, p[..., 1] - 1.045) - .026) - .0055, .030 - np.abs(p[..., 0]))]))
        gold = lambda p: np.maximum(np.abs(base(p)) - .004, np.maximum(h["web"](p) + .001, .35 * np.clip(p[..., 1] - .74 - .02 * np.sin(p[..., 0] * 20), 0, 1) - .010 + .03 * np.sin(p[..., 2] * 8 + p[..., 1] * 5 + p[..., 0] * 6)))
        T = [((0, .68, -.40), (m * .10, .74, -.64), (m * .30, 1.10 + .10 * (m == 0), -.74), .078) for m in (-1, 0, 1)] + [((0, .70, -.42), (m * .05, .84, -.62), (m * .15, 1.22, -.66), .055) for m in (-1, 1)]; G = ((-.27, .0, -.51), (.27, .84, .42))
        return {"coal": (base, *h["P"]["coal"][1:]), "ember": None, "gold": (gold, *G, .0056, skin), "pattern_c": (blue, *G, .0056, skin), "pattern_d": (socks, (-.25, .10, -.50), (.25, .20, .30), .0052, skin), "pattern": (flick, *h["P"]["pattern"][1:]), "blaze_b": (locks(T), (-.44, .58, -.94), (.44, 1.36, -.34), .0090, "tail_1")}, dict(iris=((24, 78, 200), (150, 240, 255)), ink=(20, 26, 66))
    hound("kilnip_porcelain", change, grown(legs=.10, neck=.03))

# ---- 2: a pup that sleeps in the pot it was fired in --------------------
def kilnip_pup():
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
    hound("kilnip_pup", change, grown(legs=-.15, head=1.26, neck=-.02))

# ---- 3: the old hunter: a broken mask, great horns and a mane down its back
def kilnip_hunter():
    def change(h):
        f, mask = h["head"], h["mask"]; gone = lambda p: L((p - V(.150, .985, .450)) * V(1, .85, .7)) - .118 + rough(p, .012, 1.4); seam = crackle(17, 26, (-.2, .82, .30), (.2, 1.14, .66), .0036); web = crackle(23, 40, (-.05, .82, .25), (.24, 1.14, .60), .0058); bare = lambda p: np.maximum(gone(p) - .02, .10 - p[..., 2])
        m2 = lambda p: smax(smax(mask(p), -gone(p), .004), -np.maximum(seam(p), .03 * np.sin(p[..., 0] * 30 + 1)), .003); coal = lambda p: smax(h["coal"](p), -np.maximum(web(p), np.maximum(bare(p), .03 - p[..., 0])), .004); hotface = lambda p: np.maximum(f(p) + .010, np.maximum(bare(p), .02 - p[..., 0]))
        patt = lambda p: np.maximum(np.maximum(np.abs(m2(p)) - .0045, .008 - gone(p)), np.minimum.reduce([np.maximum(np.abs(p[..., 0] + .022 + i * .030) - .0085 + .03 * np.abs(p[..., 1] - 1.0 + .012 * i), np.abs(p[..., 1] - 1.005 + .012 * i) - .080 + .016 * i) for i in range(2)] + [np.maximum(np.abs(p[..., 1] - .880 - .35 * (-.10 - p[..., 0])) - .008, p[..., 0] + .055)]))
        horns = lambda p: rope(sx(p), [(.075, 1.065, .345), (.150, 1.190, .270), (.285, 1.250, .200), (.385, 1.370, .220), (.365, 1.500, .300)], [.050, .046, .038, .026, .004], .01, 6); prong = lambda p: np.minimum(rope(sx(p), [(.270, 1.245, .205), (.300, 1.330, .130), (.285, 1.430, .110)], [.030, .022, .003], .01, 4), rope(sx(p), [(.160, 1.200, .265), (.150, 1.290, .300), (.170, 1.360, .340)], [.028, .019, .003], .01, 4))
        both = lambda p: smin(horns(p), prong(p), .015); rings = lambda p: np.abs(horns(p) - .003) - .006 + np.where((np.abs(((sx(p)[..., 0] + .9 * sx(p)[..., 1]) / .050) % 1 - .5) < .16) & (sx(p)[..., 0] < .30) & (prong(p) > .012), 0., .02)
        F, T = ([(a, tuple(V(*b) + V(0, -.03, -.03)), tuple(V(*c) + (V(*c) - V(*a)) * .32 + V(0, -.05 - k, -.05 - k)), w) for a, b, c, w in h[n]] for n, k in (("F", 0), ("TL", .06)))
        fang = lambda p: np.minimum(cap(sx(p), (.058, .850, .575), (.062, .755, .585), .022, .003), cap(sx(p), (.080, .845, .535), (.084, .800, .540), .015, .003)); X = ((-.44, 1.0, .05), (.44, 1.53, .40))
        return {"coal": (coal, *h["P"]["coal"][1:]), "ember_b": (hotface, (.0, .80, .10), (.24, 1.12, .62), .0080, "head"), "shard": (m2, *h["P"]["shard"][1:3], .0052, "head"), "pattern": (patt, *h["P"]["pattern"][1:]), "horn": (both, *X, .0062, "head"), "pattern_b": (rings, *X, .0052, "head"),
                "blaze": (locks(F), (-.62, .44, -.62), (.62, 1.62, .30), .0100, h["P"]["blaze"][4]), "blaze_b": (locks(T), (-.32, .50, -1.22), (.32, 1.34, -.34), .0092, "tail_1"), "cream": (fang, (-.11, .74, .50), (.11, .88, .62), .0042, "head")}, dict(eye=(.092, .962, .044, .044), iris=((190, 20, 16), (255, 190, 60)), lid=((40, 20, 24, 255), .34), tilt=-.016)
    hound("kilnip_hunter", change, grown(legs=.20, head=.92, neck=.05))

# ---- 4: the potter: the hound on two legs, in an apron, with its work ---
def kilnip_potter():
    D = V(0, .085, -.300); got = {}; hound(None, lambda h: (got.update(h), ({}, {}))[1]); f0, P0 = got["head"], got["P"]; up = lambda f: (lambda p: f(p - D)); box = lambda k: [tuple(map(float, V(*c) + D)) for c in P0[k][1:3]]
    head, ears = up(f0), up(got["ears"]); torso = lambda p: smin(ell(p, (0, .570, -.01), (.172, .225, .145)), cap(p, (0, .70, -.01), (0, .90, .0), .118, .115), .06)
    arm = lambda p: chain(sx(p), [(.145, .720, .0), (.290, .590, .040), (.170, .560, .235)], [.074, .060, .056], .03); paw = lambda p: smin(ell(sx(p), (.155, .565, .262), (.060, .062, .060)), np.minimum.reduce([cap(sx(p), (.150, .565 + y, .285), (.108, .585 + y, .355), .028, .024) for y in (-.030, .012, .050)]), .015)
    leg = lambda p: smin(chain(sx(p), [(.100, .420, -.02), (.140, .270, .050), (.138, .150, -.045), (.138, .060, .010)], [.100, .066, .050, .050], .03), ell(sx(p), (.138, .050, .060), (.070, .050, .100)), .03)
    core = lambda p: smin(torso(p), head(p), .06); base = lambda p: smin(smin(smin(core(p), smin(arm(p), paw(p), .02), .03), leg(p), .05), ears(p), .03); web = crackle(4, 110, (-.34, .0, -.20), (.34, .86, .36), .0056); hi = lambda p: np.where(p[..., 1] > .90, 9., -.02)
    coal = lambda p: smax(base(p) + rough(p, .0025, 1.2), -np.maximum(web(p), hi(p)), .004); hot = lambda p: np.maximum(base(p) + .010, hi(p))
    # leather apron, tied at the back, with wet clay on it
    sk = lambda p: smin(torso(p), np.hypot(p[..., 0], p[..., 2] * 1.12) - .150 - .16 * np.clip(.52 - p[..., 1], 0, 1), .05); shape = lambda p: np.where(p[..., 1] > .545, np.abs(p[..., 0]) - .108 - .10 * np.clip(.66 - p[..., 1], 0, .2), np.abs(p[..., 0]) - .235 + .10 * np.clip(.40 - p[..., 1], 0, 1))
    apron = lambda p: smax(np.abs(sk(p) - .024) - .010, np.maximum.reduce([shape(p), .245 + .5 * p[..., 0] ** 2 - p[..., 1], p[..., 1] - .755, -.03 - p[..., 2]]), .008)
    straps = lambda p: np.minimum(np.maximum(np.abs(torso(p) - .016) - .010, np.maximum(np.abs(np.abs(p[..., 0]) - .092) - .020, np.maximum(.735 - p[..., 1], p[..., 1] - .90))), np.maximum(np.abs(torso(p) - .012) - .010, np.maximum(np.abs(p[..., 1] - .520) - .018, p[..., 2] - .02)))
    knot = lambda p: np.minimum.reduce([ell(p, (0, .520, -.165), (.026, .024, .022)), cap(sx(p), (0, .52, -.165), (.080, .555, -.185), .010, .024), cap(sx(p), (0, .52, -.165), (.050, .420, -.180), .010, .020)])
    pocket = lambda p: np.maximum(np.abs(sk(p) - .040) - .010, np.maximum(np.maximum(np.abs(p[..., 0] - .100) - .055, np.abs(p[..., 1] - .385) - .048), -p[..., 2])); zt = next(z for z in np.linspace(.40, 0, 500) if sk(V(.10, .43, z)[None])[0] < .044)
    tools_ = lambda p: np.minimum(cap(p, (.080, .385, zt - .012), (.074, .490, zt + .010), .012, .012), cap(p, (.122, .385, zt - .016), (.130, .468, zt + .004), .011, .011)); tip = lambda p: np.minimum(ell(p, (.073, .505, zt + .014), (.020, .028, .010)), L(p - V(.131, .478, zt + .006)) - .018)
    smear = lambda p: np.maximum(np.abs(apron(p)) - .0055, np.minimum.reduce([L((p - V(x, y, 0)) * V(1, 1, 0)) - r + rough(p, .010, 1.2) for x, y, r in ((-.110, .400, .046), (-.060, .330, .028), (-.150, .320, .020), (.030, .700, .024))]))
    # the pot it is making, still burning inside
    kr = lambda y: np.interp(y, [.500, .520, .580, .640, .690, .715, .745], [.070, .092, .128, .122, .080, .076, .100]).astype(np.float32); kd = lambda p: (np.hypot(p[..., 0], p[..., 2] - .385) - kr(p[..., 1])) * .85; ka = lambda p: np.arctan2(p[..., 0], p[..., 2] - .385)
    pot = lambda p: smax(smax(kd(p), np.maximum(.500 - p[..., 1], p[..., 1] - .745), .008), -np.maximum(kd(p) + .020, .66 - p[..., 1]), .005); potg = lambda p: smax(np.abs(kd(p) - .003) - .008, np.maximum(.668 - .020 * np.sin(ka(p) * 5) - .012 * np.sin(ka(p) * 8 + 1) - p[..., 1], p[..., 1] - .748), .006)
    potp = lambda p: np.maximum(np.abs(kd(p)) - .0055, np.minimum(np.abs(p[..., 1] - .532) - .006, np.abs(p[..., 1] - .600 - .016 * (np.abs(((ka(p) * 7 / np.pi) % 1) - .5) * 4 - 1)) - .0075)); fire = [((.02 * m, .690, .385), (.05 * m, .780, .390), (.03 * m + .01, .840 + .06 * (m == 0), .390), .036) for m in (-1, 0, 1)]
    claw = lambda p: np.minimum.reduce([cap(sx(p), (.138 + dx, .034, .140), (.138 + dx * 1.2, .012, .196), .020, .003) for dx in (-.042, 0, .042)])
    F = [(tuple(V(*a) + D), tuple(V(*b) + D + V(0, -.02, .05)), tuple(V(*c) + D + V(0, -.05, .08)), w) for a, b, c, w in got["F"][:26]]; T = [((0, .44, -.12), (0, .42, -.36), (0, .74, -.46), .080), ((0, .46, -.14), (.05, .48, -.40), (.10, .70, -.56), .062), ((0, .46, -.14), (-.05, .50, -.36), (-.10, .78, -.40), .058)]
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .42, 0)), ("head", 1, (0, .90, -.03)), ("leg_l", 0, (.10, .42, -.02)), ("leg_r", 0, (-.10, .42, -.02)), ("tail_1", 1, (0, .45, -.12)), ("ear_l", 2, (.12, 1.13, -.01)), ("ear_r", 2, (-.12, 1.13, -.01))]      # no arm bones: both paws hold the pot
    skin = limbs_skin(core, [("leg_", leg, .06, lambda v: (v[:, 1] < .42) * 1.)], (.86, .96)); X = ((-.38, -.01, -.22), (.38, 1.46, .42)); K = ((-.27, .22, -.05), (.27, .78, .30)); Q = ((-.15, .48, .23), (.15, .77, .54))
    P = {"coal": (coal, *X, .0085, skin), "ember": (hot, (-.37, .0, -.21), (.37, .92, .42), .0110, skin), "apron": (apron, *K, .0068, "body"), "apron_b": (straps, (-.22, .47, -.20), (.22, .92, .18), .0062, "body"), "apron_c": (knot, (-.12, .38, -.22), (.12, .59, -.12), .0055, "body"), "apron_d": (pocket, (.03, .32, .0), (.17, .45, .30), .0052, "body"), "clay_b": (smear, *K, .0055, "body"), "horn_b": (tools_, (.05, .36, .0), (.16, .51, .32), .0042, "body"), "gold": (tip, (.04, .45, .0), (.16, .54, .32), .0042, "body"),
         "clay": (pot, *Q, .0062, "body"), "glaze": (potg, *Q, .0058, "body"), "pattern_c": (potp, *Q, .0048, "body"), "blaze_h": (locks(fire, .015), (-.11, .64, .28), (.11, .94, .47), .0062, "body"), "claw": (claw, (-.22, .0, .11), (.22, .06, .21), .0048, "leg_"),
         **{k: (up(P0[k][0]), *box(k), *P0[k][3:]) for k in ("shard", "pattern", "horn", "nose", "cream")}, "blaze": (locks(F), (-.55, .62, -.62), (.55, 1.56, .02), .0095, "head"), "blaze_b": (locks(T), (-.22, .30, -.68), (.22, .84, -.06), .0085, "tail_1")}
    make("kilnip_potter", B, P, (lambda p: head(p) - .025, (-.150, .150), (.980, 1.115), dict(eye=(.092, 1.045, .042, .050), iris=EMBER, ink=(44, 18, 20), mouth=(.85, "none"), depth=(.0, .40)), "head", .003))

ALL = ("kilnip_hound", "kilnip_porcelain", "kilnip_pup", "kilnip_hunter", "kilnip_potter")
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: globals()[n]()

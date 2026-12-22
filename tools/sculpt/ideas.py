"""Design ideas for Kilnip, for myn to choose from: fire monsters. Each is a real model in godot/showcase/<name>.glb with a face sheet.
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

# ---- A: a hound of charcoal, with a clay mask and a mane that burns ----
def kilnip_hound():
    head = lambda p: smin(smin(ell(p, (0, .930, .330), (.200, .175, .185)), ell(p, (0, .870, .510), (.100, .078, .125)), .06), ell(sx(p), (.095, .865, .400), (.090, .075, .090)), .05)
    torso = lambda p: smin(smin(ell(p, (0, .590, .130), (.195, .215, .200)), ell(p, (0, .600, -.260), (.150, .155, .180)), .12), smin(cap(p, (0, .60, .10), (0, .60, -.26), .140), cap(p, (0, .66, .16), (0, .88, .26), .145, .125), .06), .08)
    fore = lambda p: smin(chain(sx(p), [(.130, .60, .150), (.150, .36, .120), (.148, .08, .170)], [.092, .062, .058], .03), ell(sx(p), (.148, .050, .205), (.072, .050, .095)), .03)
    hind = lambda p: smin(smin(ell(tilt(sx(p), (.130, .470, -.290), -.30), (0, 0, 0), (.080, .165, .125)), chain(sx(p), [(.140, .38, -.27), (.150, .235, -.425), (.148, .08, -.345)], [.075, .052, .050], .03), .04), ell(sx(p), (.148, .048, -.310), (.068, .048, .090)), .03)
    ears = lambda p: (lambda q: smax(np.maximum(np.hypot(q[..., 0], q[..., 2] * 1.5) - .078 * np.clip(1 - q[..., 1] / .300, 0, 1) ** .8, -q[..., 1] - .04), -ell(q, (0, .070, .060), (.038, .130, .040)), .01) * .85)(tilt(sx(p), (.120, 1.045, .290), -.12, .30))
    core = lambda p: smin(torso(p), head(p), .06); base = lambda p: smin(smin(smin(core(p), fore(p), .06), hind(p), .06), ears(p), .03); web = crackle(11, 90, (-.25, .0, -.50), (.25, .85, .40), .0058)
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
    make("kilnip_hound", B, P, (lambda p: head(p) - .025, (-.150, .150), (.895, 1.030), look, "head", .003))

# ---- B: a phoenix made of the pots that cracked in its own fire ---------
def kilnip_phoenix():
    head = lambda p: ell(p, (0, 1.080, .090), (.190, .172, .180)); torso = lambda p: smin(ell(tilt(p, (0, .650, -.010), .22), (0, 0, 0), (.215, .275, .225)), cap(p, (0, .82, .04), (0, 1.0, .08), .130, .115), .08); base = lambda p: smin(torso(p), head(p), .05)
    web = crackle(23, 46, (-.24, .38, -.28), (.24, .98, .28), .0072); pot = lambda p: smax(base(p), -np.maximum(web(p), p[..., 1] - .98), .005); hot = lambda p: np.maximum(base(p) + .012, p[..., 1] - .97)
    a_ = lambda p: np.arctan2(p[..., 0], p[..., 2]); bands = lambda p: np.maximum(np.maximum(np.abs(base(p)) - .0055, np.minimum.reduce([np.abs(p[..., 1] - .865) - .010, np.abs(p[..., 1] - .800) - .006, np.abs(p[..., 1] - .500) - .009, np.abs(p[..., 1] - .650 - .045 * (np.abs(((a_(p) * 9 / np.pi) % 1) - .5) * 4 - 1)) - .012])), .006 - web(p))
    glaze = lambda p: smax(np.abs(head(p) - .004) - .010, 1.110 - .055 * np.abs(np.sin(a_(p) * 3.5)) - .10 * np.clip(-p[..., 2], 0, 1) * 2 - p[..., 1], .008)
    beak = lambda p: smin(smax(ell(p, (0, 1.060, .270), (.052, .040, .100)), 1.045 - p[..., 1], .008), cap(p, (0, 1.055, .345), (0, 1.010, .362), .018, .003), .015); beak2 = lambda p: smax(ell(p, (0, 1.040, .255), (.040, .026, .075)), p[..., 1] - 1.040, .005)
    # feathers: sherds of plates and bowls, hung on fire. three rows on each wing
    FE = []
    for r, (n, a0, a1, l0, l1, w, s0, s1) in enumerate(((4, -.10, .75, .20, .24, .062, .06, .24), (5, -.42, .92, .33, .42, .074, .12, .36), (6, -.80, 1.02, .46, .64, .080, .16, .48))):
        for i in range(n): t = i / (n - 1); a = a0 + (a1 - a0) * t; FE.append((r, i, V(.150 + (s0 + (s1 - s0) * t) * .62, .770 + .30 * (s0 + (s1 - s0) * t) * (a > -.5), -.080 - .028 * r - .05 * t), a, l0 + (l1 - l0) * np.sin(np.pi * (.18 + .70 * t)), w))
    def fq(p, f): r, i, c, a, l, w = f; q = sx(p) - c.astype(np.float32); y, x = turn(q[..., 0], q[..., 1], a); return x, y, q[..., 2] + .16 * np.clip(y, 0, 1), l, w
    def sherds(k):
        def f(p):
            d = FAR(p)
            for F_ in FE:
                if (F_[0] + F_[1]) % 2 != k: continue
                x, y, z, l, w = fq(p, F_); j = F_[1] * 1.7 + F_[0]; y0 = .05 * l; e = np.maximum.reduce([np.abs(x) - w * (.62 + .38 * np.clip(y / (l * .55), 0, 1)), y0 - y + .12 * x, (y - l) + .55 * np.abs(x + .025 * np.sin(j)) + .18 * x * np.cos(j * 2)]); d = np.minimum(d, smax(e * .85, np.abs(z + 1.8 * x * x) - .010, .004))
            return d
        return f
    rims = lambda p: np.minimum.reduce([(lambda x, y, z, l, w: np.maximum(np.maximum(np.abs(np.abs(y - l * .70) - .016) - .0055, np.abs(x) - w * .80), np.abs(z + 1.8 * x * x) - .0135))(*fq(p, F_)) for F_ in FE])
    W_ = []
    for F_ in FE:
        r, i, c, a, l, w = F_; o = V(np.cos(a), np.sin(a), -.16)
        for m in (-1, 1): s = V(m, 1, 1); W_.append((tuple((c + o * l * .02 - V(0, 0, .085)) * s), tuple((c + o * l * .62 - V(0, .018, .125)) * s), tuple((c + o * (l + .10 + .03 * (i % 2)) + V(0, .055, -.115)) * s), w * .86))
    CR = [((0, 1.225, .10), (0, 1.40, .06), (0, 1.58, -.10), .050), ((.05, 1.215, .06), (.10, 1.36, .0), (.13, 1.47, -.15), .042), ((-.05, 1.215, .06), (-.10, 1.36, .0), (-.13, 1.47, -.15), .042), ((0, 1.21, -.02), (0, 1.32, -.12), (0, 1.40, -.28), .044)]
    TA = [((m * .03 * i, .46, -.20), (m * .13 * i, .28, -.52), (m * .26 * i, .40 + .05 * (i % 2), -.95 + .10 * i), .070 - .008 * i) for m in (-1, 1) for i in (1, 2)] + [((0, .47, -.20), (0, .27, -.60), (0, .52, -1.10), .078)]
    TE = [V(*t[2]) for t in TA]; disk = lambda p: np.minimum.reduce([(lambda q: smax(smax(np.hypot(q[..., 0], q[..., 1]) - .085 + .018 * np.sin(np.arctan2(q[..., 0], q[..., 1]) * 3 + i), np.abs(q[..., 2] - 1.6 * (q[..., 0] ** 2 + q[..., 1] ** 2)) - .010, .004), -(L(q - V(.07, .05, 0)) - .030), .003))(tilt(p, tuple(c + V(0, -.05, .06)), -.5, 0)) for i, c in enumerate(TE)]); diskr = lambda p: np.minimum.reduce([(lambda q: np.maximum(np.minimum(np.abs(np.hypot(q[..., 0], q[..., 1]) - .052) - .006, np.hypot(q[..., 0], q[..., 1]) - .020), np.abs(q[..., 2] - 1.6 * (q[..., 0] ** 2 + q[..., 1] ** 2)) - .0135))(tilt(p, tuple(c + V(0, -.05, .06)), -.5, 0)) for c in TE])
    legs = lambda p: smin(chain(sx(p), [(.095, .44, .0), (.105, .24, -.03), (.105, .05, .02)], [.052, .026, .022], .02), np.minimum.reduce([chain(sx(p), [(.105, .040, .02), (.105 + .10 * np.sin(a), .030, .02 + .10 * np.cos(a)), (.105 + .145 * np.sin(a), .006, .02 + .145 * np.cos(a))], [.022, .019, .004], .005) for a in (-.6, 0, .6, np.pi)]), .015)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .45, 0)), ("head", 1, (0, .94, .07)), ("wing_l", 1, (.16, .78, -.08)), ("wing_r", 1, (-.16, .78, -.08)), ("leg_l", 0, (.1, .42, 0)), ("leg_r", 0, (-.1, .42, 0)), ("tail_1", 1, (0, .46, -.20))]
    X = ((-.92, .28, -.34), (.92, 1.42, .02)); TB = ((-.66, .18, -1.18), (.66, .62, -.12))
    P = {"clay": (pot, (-.25, .34, -.28), (.25, 1.28, .30), .0078, rise(.88, 1.0)), "ember": (hot, (-.24, .35, -.27), (.24, .99, .27), .0105, "body"), "pattern": (bands, (-.25, .40, -.28), (.25, .90, .28), .0055, "body"), "glaze": (glaze, (-.22, 1.0, -.12), (.22, 1.28, .30), .0065, "head"), "horn": (beak, (-.07, .99, .16), (.07, 1.11, .39), .0050, "head"), "claw": (beak2, (-.06, 1.0, .17), (.06, 1.05, .34), .0048, "head"), "coal": (legs, (-.27, -.005, -.14), (.27, .50, .19), .0062, "leg_"),
         "shard": (sherds(0), *X, .0072, "wing_"), "shard_b": (sherds(1), *X, .0072, "wing_"), "gold": (rims, *X, .0058, "wing_"), "blaze": (locks(W_, .02), (-1.02, .24, -.50), (1.02, 1.56, .0), .0100, "wing_"), "blaze_b": (locks(CR), (-.18, 1.16, -.31), (.18, 1.60, .16), .0078, "head"), "blaze_c": (locks(TA, .03), (-.62, .18, -1.14), (.62, .58, -.12), .0095, "tail_1"), "shard_c": (disk, *TB, .0068, "tail_1"), "gold_b": (diskr, *TB, .0055, "tail_1")}
    look = dict(eye=(.098, 1.105, .044, .054), iris=EMBER, ink=(52, 20, 20), lash=2, cheek=(.135, 1.035, (255, 120, 80)), mouth=(1.0, "none"), depth=(.10, .35))
    make("kilnip_phoenix", B, P, (lambda p: head(p) - .016, (-.165, .165), (.995, 1.185), look, "head", .003))

# ---- C: a djinn that moved into a broken jar ----------------------------
def kilnip_djinn():
    rad = lambda p: np.hypot(p[..., 0], p[..., 2]); a_ = lambda p: np.arctan2(p[..., 0], p[..., 2]); prof = lambda y: np.interp(y, [0, .04, .16, .30, .42, .50, .56, .62], [.150, .175, .265, .315, .300, .255, .235, .255]).astype(np.float32)
    lipj = lambda p: .600 + .022 * np.sin(a_(p) * 5 + 1) + .016 * np.sin(a_(p) * 13) - .150 * np.exp(-((a_(p) - .95) / .28) ** 2) - .06 * np.exp(-((a_(p) + 2.2) / .3) ** 2); solid = lambda p: smax((rad(p) - prof(p[..., 1])) * .85, np.maximum(-p[..., 1], p[..., 1] - lipj(p)), .008); web = crackle(31, 30, (-.33, .02, -.33), (.33, .62, .33), .0066)
    jar = lambda p: smax(smax(solid(p), -(np.maximum((rad(p) - prof(p[..., 1]) + .030) * .85, .05 - p[..., 1])), .006), -np.maximum(web(p), np.sin(a_(p) * 2 + 1) * .05 - .02), .004); hot = lambda p: np.maximum(np.abs((rad(p) - prof(p[..., 1])) * .85 + .020) - .007, np.maximum(.05 - p[..., 1], p[..., 1] - lipj(p) + .02))
    glaze = lambda p: smax(np.abs((rad(p) - prof(p[..., 1])) * .85 - .003) - .009, np.maximum(.440 - .050 * np.sin(a_(p) * 4) - .035 * np.sin(a_(p) * 7 + 2) - p[..., 1], p[..., 1] - lipj(p) + .004), .008); patt = lambda p: np.maximum(np.maximum(np.abs((rad(p) - prof(p[..., 1])) * .85) - .0055, .004 - np.maximum(web(p), np.sin(a_(p) * 2 + 1) * .05 - .02)), np.minimum.reduce([np.abs(p[..., 1] - .095) - .008, np.abs(p[..., 1] - .345) - .007, np.abs(p[..., 1] - .220 - .050 * (np.abs(((a_(p) * 8 / np.pi) % 1) - .5) * 4 - 1)) - .013]))
    head = lambda p: smin(ell(p, (0, 1.130, .060), (.225, .190, .195)), ell(sx(p), (.110, 1.070, .110), (.100, .085, .095)), .05); torso = lambda p: smin(ell(p, (0, .820, .0), (.185, .150, .135)), cap(p, (0, .82, 0), (0, .60, .0), .120, .135), .06); body = lambda p: smin(torso(p), head(p), .05)
    arm = lambda p: chain(sx(p), [(.160, .870, .010), (.315, .800, .060), (.380, .890, .200)], [.066, .058, .070], .03); fist = lambda p: smin(ell(sx(p), (.390, .960, .245), (.092, .088, .080)), np.minimum.reduce([chain(sx(p), [(.390 + x, 1.010, .270), (.390 + x * 1.25, 1.075, .300), (.390 + x * 1.15, 1.100, .355)], [.034, .031, .024], .006) for x in (-.060, -.004, .054)] + [chain(sx(p), [(.315, .945, .260), (.275, .985, .310), (.292, 1.030, .345)], [.034, .029, .022], .006)]), .018)
    limbs = lambda p: smin(arm(p), fist(p), .03); base = lambda p: smin(body(p), limbs(p), .04); w2 = crackle(41, 90, (-.50, .55, -.25), (.50, 1.12, .42), .0056); near = lambda p: p[..., 1] - 1.00 - np.clip(np.abs(p[..., 0]) - .24, 0, 1)
    coal = lambda p: smax(base(p), -np.maximum(w2(p), near(p)), .004); inner = lambda p: np.maximum(base(p) + .010, near(p))
    claw = lambda p: np.minimum.reduce([cap(sx(p), (.390 + x * 1.15, 1.106, .362), (.390 + x * .95, 1.090, .418), .022, .003) for x in (-.060, -.004, .054)] + [cap(sx(p), (.292, 1.036, .352), (.310, 1.045, .400), .020, .003)])
    cuff = lambda p: (lambda q: smax(np.abs(np.hypot(q[..., 0], q[..., 2]) - .076) - .014, np.abs(q[..., 1]) - .032, .006))(tilt(sx(p), (.352, .846, .135), .95, -.25))
    horns = lambda p: rope(sx(p), [(.120, 1.265, .080), (.225, 1.350, .070), (.285, 1.460, .100), (.255, 1.570, .140)], [.058, .050, .034, .005], .01, 5); hring = lambda p: np.abs(horns(p) - .003) - .007 + np.where(np.abs(((sx(p)[..., 1] + .5 * sx(p)[..., 0]) / .062) % 1 - .5) < .20, 0., .02)
    fang = lambda p: cap(sx(p), (.050, 1.030, .235), (.053, 1.078, .250), .017, .003); earsd = lambda p: (lambda q: ell(q, (.085, 0, 0), (.115, .040, .024)))(tilt(sx(p), (.185, 1.120, .040), 0, .35))
    rng = np.random.default_rng(6); HR = []
    for i, (x, z, l, w) in enumerate(((0, .10, .46, .074), (.085, .06, .40, .066), (-.085, .06, .40, .066), (.045, -.05, .50, .070), (-.045, -.05, .50, .070), (.130, -.05, .33, .058), (-.130, -.05, .33, .058), (0, -.12, .40, .066), (.09, -.12, .30, .054), (-.09, -.12, .30, .054))): HR.append(((x, 1.270 - 1.2 * x * x - .5 * max(-z, 0), z), (x * 1.5 + .02 * (-1) ** i, 1.30 + l * .48, z - .05), (x * 1.25 + .05 * (-1) ** i, 1.29 + l, z - .13), w))
    WS = [((.150 * np.sin(a), .52, .150 * np.cos(a)), (.235 * np.sin(a + .15), .640, .235 * np.cos(a + .15)), (.225 * np.sin(a + .45), .740 + .06 * (i % 3), .225 * np.cos(a + .45)), .062) for i, a in enumerate(np.linspace(0, 2 * np.pi, 12)[:-1])]
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .58, 0)), ("head", 1, (0, .97, .03)), ("arm_l", 1, (.17, .87, .01)), ("arm_r", 1, (-.17, .87, .01)), ("ear_l", 2, (.185, 1.12, .04)), ("ear_r", 2, (-.185, 1.12, .04))]
    skin = limbs_skin(body, [("arm_", limbs, .06, lambda v: np.abs(v[:, 0]) > .13)], (.94, 1.02)); J = ((-.34, -.01, -.34), (.34, .66, .34))
    P = {"clay": (jar, *J, .0075, "root"), "ember": (hot, *J, .0095, "root"), "glaze": (glaze, *J, .0068, "root"), "pattern": (patt, *J, .0056, "root"), "coal": (coal, (-.52, .55, -.20), (.52, 1.34, .42), .0080, skin), "ember_b": (inner, (-.50, .56, -.18), (.50, 1.22, .40), .0100, skin), "claw": (claw, (-.48, 1.0, .31), (.48, 1.14, .43), .0048, "arm_"), "horn": (horns, (-.35, 1.20, .0), (.35, 1.59, .17), .0060, "head"), "pattern_b": (hring, (-.35, 1.26, .0), (.35, 1.53, .17), .0052, "head"), "glaze_b": (cuff, (-.46, .74, .02), (.46, .95, .25), .0055, "arm_"), "cream": (fang, (-.08, 1.0, .20), (.08, 1.09, .28), .0042, "head"), "coal_b": (earsd, (-.40, 1.08, .0), (.40, 1.26, .08), .0055, "ear_"),
         "blaze": (locks(HR, .025), (-.24, 1.16, -.33), (.24, 1.84, .20), .0088, "head"), "blaze_b": (locks(WS, .02), (-.32, .44, -.32), (.32, .90, .32), .0085, "body")}
    look = dict(eye=(.102, 1.150, .056, .062), iris=EMBER, ink=(60, 10, 18), brow=((255, 190, 70), 1.228, .020, .020), mouth=(1.045, "wide"), grin=.045, depth=(.05, .35))
    make("kilnip_djinn", B, P, (head, (-.190, .190), (1.000, 1.250), look, "head", .003))

ALL = ("kilnip_hound", "kilnip_phoenix", "kilnip_djinn")
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: globals()[n]()

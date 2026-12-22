"""Sculpts Ramophone, a ram grown together with a gramophone, into godot/showcase/ramophone.glb with a face sheet.
Usage: python tools/sculpt/ramophone.py      (needs numpy, scipy, pillow and fast-simplification)
"""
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

if __name__ == "__main__": ramophone()

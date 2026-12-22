"""Sculpts the armour that the soldiers rivet onto the monsters they chain, into godot/showcase/<name>_armour.glb.
It is worn over the monster's own model and uses the same bones, so taking it off shows the free monster underneath.
Usage: python tools/sculpt/harness.py [tinhorn] [sodger] [cobblekit]
"""
from seaside import *

def crust(f, off, region, t=.012, k=.010): return lambda p: smax(np.abs(f(p) - off) - t, region(p), k)      # a plate that floats over the surface of f
def hazard(plate, region, w=.085): return paint(plate, lambda p: np.maximum(region(p), (np.abs(((p[..., 0] + p[..., 1]) / w) % 1 - .5) - .25) * w * .7), .005)
def dots(points, r=.017):
    def f(p):
        d = FAR(p)
        for c in points: d = np.minimum(d, L(p - V(*c)) - r)
        return d
    return f
def onto(f, off, rays):                            # finds where rays from a centre leave the surface: (centre, direction) pairs
    out = []
    for c, d in rays:
        c, d = V(*c), V(*d) / np.linalg.norm(d); lo, hi = 0., 1.
        for _ in range(22): m = (lo + hi) / 2; lo, hi = (m, hi) if f((c + d * m)[None])[0] < off else (lo, m)
        out.append(c + d * lo)
    return out
def collar(y, r, w): return lambda p: smax(np.abs(np.hypot(p[..., 0], p[..., 2]) - r) - w * .45, np.abs(p[..., 1] - y) - w, .010)
def padlock(y, z): return (lambda p: block(p, (0, y, z), (.046, .040, .022), .012)), (lambda p: np.maximum(np.hypot(np.hypot(p[..., 0], p[..., 1] - y - .040) - .029, p[..., 2] - z) - .0095, y + .03 - p[..., 1])), (lambda p: np.minimum(np.hypot(p[..., 0], p[..., 1] - y - .006) - .0105, np.maximum(np.abs(p[..., 0]) - .0050, np.abs(p[..., 1] - y + .010) - .016)) + np.maximum(np.abs(p[..., 2] - z - .022) - .004, 0) * 9)
def leash(x, y, z, n): return lambda p: chained(p, [V(x + .012 * i + .012 * np.sin(i * .9), y - .044 * i, z + .010 * i) for i in range(n)], .0110, .029)
def studs(y, r, n): return [(r * np.sin(a), y, r * np.cos(a)) for a in np.arange(n) * 2 * np.pi / n + .3]
def shoulder(c, r): return lambda p: smax(np.abs(ell(sx(p), c, r)) - .011, c[1] - .028 - p[..., 1], .008)
def spike(c, d, r=.030): return lambda p: cap(sx(p), c, tuple(V(*c) + V(*d)), r, .004)

def tinhorn():
    head = lambda p: ell(p, (0, .80, .03), (.270, .215, .235)); can = lambda p: np.hypot(p[..., 0], p[..., 2]) - .284
    face = lambda p: np.maximum(p[..., 1] - .925 - .10 * np.abs(p[..., 0]), .03 - p[..., 2])
    helm = crust(head, .026, lambda p: np.maximum(.665 - p[..., 1], -face(p))); ridge = lambda p: smax(np.abs(head(p) - .045) - .020, np.maximum(np.abs(p[..., 0]) - .026, np.maximum(.80 - p[..., 1], np.abs(p[..., 2] + .055) - .065)), .008)
    front = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .165, np.abs(p[..., 1] - .365) - .125), -p[..., 2])
    chest = crust(can, .022, front); bands = lambda p: np.minimum(smax(np.abs(can(p) - .016) - .013, np.abs(p[..., 1] - .170) - .026, .008), smax(np.abs(can(p) - .016) - .013, np.abs(p[..., 1] - .565) - .024, .008))
    def tusks(p):                                  # steel sleeves that turn the horn into a ram
        d = np.minimum(cap(p, (0, 1.055, .300), (0, 1.105, .332), .072, .068), cap(p, (0, 1.165, .350), (0, 1.195, .350), .062, .062)); q = sx(p)
        return np.minimum(d, chain(q, [(.118, 1.300, .328), (.160, 1.385, .318), (.118, 1.560, .330)], [.044, .040, .003], .01))
    body, bow, hole = padlock(.590, .345)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .13, 0)), ("head", 1, (0, .62, 0)), ("arm_l", 1, (.25, .43, .09)), ("arm_r", 1, (-.25, .43, .09)), ("leg_l", 0, (.12, .15, .02)), ("leg_r", 0, (-.12, .15, .02)), ("lid", 1, (0, .62, -.285))]
    rivets = onto(can, .034, [((x and 0, y, 0), (np.sin(a), 0, np.cos(a))) for a in (-.44, .44) for y in (.270, .460) for x in (1,)]); crown = onto(head, .038, [((0, .80, .03), d) for d in ((.9, .42, .32), (-.9, .42, .32), (.42, .78, .62), (-.42, .78, .62), (.95, .1, -.4), (-.95, .1, -.4))])
    make("tinhorn_armour", B, {
        "plate": (helm, (-.33, .64, -.24), (.33, 1.07, .31), .0085, "head"), "ridge": (ridge, (-.04, .78, -.28), (.04, 1.09, .05), .0070, "head"), "guard": (tusks, (-.22, .97, .22), (.22, 1.58, .43), .0070, "head"), "chest": (chest, (-.20, .22, .15), (.20, .51, .34), .0075, "body"),
        "band": (bands, (-.33, .13, -.33), (.33, .60, .33), .0080, "body"), "hazard": (hazard(chest, lambda p: np.maximum(front(p) + .014, np.abs(p[..., 1] - .285) - .036)), (-.20, .22, .20), (.20, .36, .34), .0060, "body"), "collar": (collar(.625, .300, .030), (-.33, .58, -.33), (.33, .67, .33), .0080, "body"),
        "shoulder": (shoulder((.330, .440, .110), (.105, .100, .110)), (-.45, .39, -.02), (.45, .56, .24), .0075, "arm_"), "spike": (spike((.380, .505, .110), (.065, .085, 0)), (-.48, .47, .07), (.48, .61, .15), .0060, "arm_"),
        "rivet": (dots(rivets + studs(.170, .312, 10)), (-.34, .14, -.34), (.34, .49, .36), .0055, "body"), "stud": (dots([tuple(c) for c in crown]), (-.34, .72, -.18), (.34, 1.06, .30), .0055, "head"),
        "lock": (body, (-.055, .54, .31), (.055, .64, .38), .0045, "body"), "bow": (bow, (-.05, .61, .33), (.05, .68, .36), .0040, "body"), "keyhole": (hole, (-.02, .555, .355), (.02, .62, .375), .0026, "body"), "chain": (leash(.215, .585, .245, 11), (.14, .08, .20), (.44, .64, .42), .0060, "body")})

def sodger():
    skull = lambda p: smin(ell(p, (0, .70, .02), (.300, .235, .245)), ell(p, (0, .625, .205), (.125, .085, .110)), .07); torso = lambda p: ell(p, (0, .33, 0), (.315, .30, .275)); core = lambda p: smin(skull(p), torso(p), .06)
    snout = lambda p: ell(p, (0, .628, .215), (.150, .108, .150))
    def cage(p):                                   # an iron muzzle
        q = p - V(0, .628, .20); a = np.arctan2(q[..., 1], q[..., 0]); bars = np.minimum(np.abs(np.sin(a * 3)) * np.hypot(q[..., 0], q[..., 1]) / 3 - .0095, np.abs(q[..., 2] - .095) - .0095); return smax(np.abs(snout(p) - .010) - .010, np.maximum(np.minimum(bars, np.abs(q[..., 2] - .012) - .016), .004 - q[..., 2]), .005)
    strap = crust(skull, .012, lambda p: np.maximum(np.abs(p[..., 1] - .625) - .026, np.maximum(p[..., 2] - .19, -.10 - p[..., 2])), .009, .006)
    front = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .185, np.abs(p[..., 1] - .310) - .130), .02 - p[..., 2]); chest = crust(torso, .024, front)
    rear = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .205, np.abs(p[..., 1] - .47) - .175), p[..., 2] + .06); saddle = crust(core, .150, rear, .014)
    fins = lambda p: smax(np.abs(core(p) - .195) - .050, np.maximum(rear(p) + .035, np.abs(np.abs(p[..., 0]) - .105) - .013), .008)
    cuffs = lambda p: (lambda q: smax(np.abs(cap(q, (.285, .345, .130), (.325, .225, .205), .098, .100)) - .010, np.abs((q - V(.305, .285, .167)) @ V(.27, -.81, .51)) - .036, .008))(sx(p))
    body, bow, hole = padlock(.462, .335)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .10, 0)), ("head", 1, (0, .54, 0)), ("arm_l", 1, (.26, .43, .08)), ("arm_r", 1, (-.26, .43, .08)), ("leg_l", 0, (.16, .12, .03)), ("leg_r", 0, (-.16, .12, .03)), ("tail_1", 1, (0, .18, -.22)), ("ear_l", 2, (.24, .85, .02)), ("ear_r", 2, (-.24, .85, .02))]
    rivets = onto(torso, .037, [((0, .31, 0), d) for d in ((.52, .33, .8), (-.52, .33, .8), (.52, -.38, .8), (-.52, -.38, .8))]) + onto(core, .166, [((0, .47, -.02), d) for d in ((.34, .30, -.8), (-.34, .30, -.8), (.36, -.32, -.8), (-.36, -.32, -.8))])
    make("sodger_armour", B, {
        "cage": (cage, (-.18, .50, .18), (.18, .76, .40), .0055, "head"), "strap": (strap, (-.36, .58, -.12), (.36, .67, .24), .0070, "head"), "chest": (chest, (-.22, .16, .0), (.22, .46, .33), .0080, "body"), "hazard": (hazard(chest, lambda p: np.maximum(front(p) + .014, np.abs(p[..., 1] - .235) - .036)), (-.22, .17, .05), (.22, .30, .33), .0062, "body"),
        "plate": (saddle, (-.24, .27, -.50), (.24, .67, .0), .0085, "body"), "ridge": (fins, (-.15, .28, -.56), (.15, .66, .0), .0070, "body"), "collar": (collar(.505, .302, .030), (-.34, .46, -.34), (.34, .55, .34), .0080, "body"),
        "shoulder": (shoulder((.285, .430, .085), (.125, .115, .125)), (-.43, .38, -.06), (.43, .57, .23), .0078, "arm_"), "spike": (spike((.345, .505, .085), (.060, .090, 0), .032), (-.45, .47, .04), (.45, .62, .13), .0060, "arm_"), "guard": (cuffs, (-.46, .16, .02), (.46, .40, .32), .0075, "arm_"),
        "rivet": (dots([tuple(c) for c in rivets] + [c for c in studs(.505, .316, 12) if c[2] < .28]), (-.35, .15, -.50), (.35, .68, .35), .0058, "body"), "lock": (body, (-.055, .41, .30), (.055, .51, .37), .0045, "body"), "bow": (bow, (-.05, .48, .32), (.05, .55, .35), .0040, "body"), "keyhole": (hole, (-.02, .43, .345), (.02, .49, .365), .0026, "body"),
        "chain": (leash(.205, .470, .255, 9), (.13, .06, .20), (.40, .53, .42), .0060, "body")})

def cobblekit():
    skull = lambda p: smin(smax(ell(p, (0, .665, .03), (.300, .225, .240)), np.abs(p[..., 1] - .66) - .200, .05), ell(p, (0, .585, .185), (.130, .075, .085)), .05); torso = lambda p: smax(ell(p, (0, .285, -.03), (.215, .260, .225)), .035 - p[..., 1], .03); legs = lambda p: ell(sx(p), (.180, .140, -.06), (.095, .130, .145))
    hull = lambda p: smin(torso(p), legs(p), .04)
    face = lambda p: np.maximum(p[..., 1] - .775 - .12 * np.abs(p[..., 0]), .045 - p[..., 2]); ears = lambda p: block(sx(p), (.200, .93, .0), (.125, .16, .062), .02)
    helm = crust(skull, .026, lambda p: np.maximum(np.maximum(.545 - p[..., 1], -face(p)), -ears(p))); brow = lambda p: smax(np.abs(skull(p) - .045) - .016, np.maximum(np.abs(p[..., 0]) - .024, np.maximum(.775 - p[..., 1], -.12 - p[..., 2])), .008)
    flank = lambda p: np.maximum(np.maximum(np.abs(p[..., 1] - .235) - .150, p[..., 2] - .055), -.30 - p[..., 2]); barrel = crust(hull, .036, lambda p: np.maximum(flank(p), .045 - np.abs(p[..., 0])), .012)
    spine = lambda p: smax(np.abs(hull(p) - .055) - .024, np.maximum(np.abs(p[..., 0]) - .040, np.maximum(np.abs(p[..., 1] - .28) - .13, p[..., 2] + .05)), .010)
    cuffs = lambda p: smax(np.abs(cap(sx(p), (.105, .33, .12), (.115, .08, .175), .082, .082)) - .011, np.abs(p[..., 1] - .170) - .042, .008)
    body, bow, hole = padlock(.392, .250)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .08, 0)), ("head", 1, (0, .47, .02)), ("arm_l", 1, (.105, .33, .12)), ("arm_r", 1, (-.105, .33, .12)), ("leg_l", 0, (.18, .16, -.04)), ("leg_r", 0, (-.18, .16, -.04)), ("tail_1", 1, (0, .10, -.22)), ("tail_2", 7, (.18, .16, -.36)), ("ear_l", 2, (.19, .85, 0)), ("ear_r", 2, (-.19, .85, 0))]
    crown = onto(skull, .038, [((0, .665, .03), d) for d in ((.95, .22, .06), (-.95, .22, .06), (.95, -.25, -.1), (-.95, -.25, -.1), (.30, .8, .75), (-.30, .8, .75))]); rivets = onto(hull, .048, [((s * .10, .235, -.05), (s, u, z)) for s in (-1, 1) for u, z in ((.50, .22), (.50, -.60), (-.32, .30), (-.32, -.60))])
    neck = lambda p: smax(np.abs(np.hypot(p[..., 0], p[..., 2] - .035) - .208) - .014, np.abs(p[..., 1] - .447) - .034, .010)
    make("cobblekit_armour", B, {
        "plate": (helm, (-.35, .52, -.26), (.35, .92, .33), .0085, "head"), "ridge": (brow, (-.04, .75, -.14), (.04, .95, .34), .0065, "head"), "chest": (barrel, (-.33, .06, -.32), (.33, .41, .08), .0085, "body"), "guard": (spine, (-.06, .13, -.36), (.06, .43, -.02), .0070, "body"), "hazard": (hazard(barrel, lambda p: np.maximum(np.maximum(flank(p) + .014, .06 - np.abs(p[..., 0])), np.abs(p[..., 1] - .155) - .034)), (-.33, .11, -.32), (.33, .20, .08), .0062, "body"),
        "band": (cuffs, (-.22, .10, .02), (.22, .24, .28), .0070, "arm_"), "collar": (neck, (-.24, .40, -.20), (.24, .49, .27), .0072, "body"), "stud": (dots([tuple(c) for c in crown], .016), (-.37, .55, -.05), (.37, .92, .31), .0052, "head"), "rivet": (dots([tuple(c) for c in rivets], .016), (-.36, .06, -.34), (.36, .48, .12), .0055, "body"),
        "lock": (body, (-.055, .34, .21), (.055, .44, .29), .0045, "body"), "bow": (bow, (-.05, .41, .235), (.05, .48, .265), .0040, "body"), "keyhole": (hole, (-.02, .36, .262), (.02, .42, .28), .0026, "body"), "chain": (leash(.155, .415, .185, 8), (.09, .06, .13), (.34, .47, .33), .0058, "body")})

if __name__ == "__main__":
    for n in sys.argv[1:] or ("tinhorn", "sodger", "cobblekit"): globals()[n]()
